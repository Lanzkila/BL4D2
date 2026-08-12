//-----------------------------------------------------
// Finale Soldiers - combat
//-----------------------------------------------------
// Everything a stationary soldier does about things trying to kill it:
// deciding what counts as a target, tracing which part of that target is
// actually visible, aiming, expert-assist fire, and the hazard/Tank threat
// model that produces a dodge destination and the fire-while-moving burst.
//
// Targeting is deliberately NOT a separate module (plan §4): FindChasingTank
// and EvaluateHazardThreat are edited together with AcquireRescueTarget and
// FireExpertAssist, so splitting them would just spread one concern.
//
// Reads the hazard_* and tank_* tuning fields from the controller and the
// cf_soldier_hazard_* / cf_soldier_tank_* entity-scope fields it owns.
// movement.nut is the main caller, driving these from CFSoldierGuardThink.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

cf_soldier_spawner.IsValidEnemyTarget <- function( target )
{
	if ( target == null || !target.IsValid() )
		return false;

	local classname = target.GetClassname();
	if ( classname == "player" )
	{
		return NetProps.GetPropInt( target, "m_iTeamNum" ) == 3 && !target.IsDead() && !target.IsDying();
	}

	if ( classname == "infected" || classname == "witch" )
		return target.GetHealth() > 0;

	return false;
}

cf_soldier_spawner.GetPinnedAttacker <- function( survivor )
{
	if ( survivor == null || !survivor.IsValid() || !survivor.IsSurvivor() || survivor.IsDead() )
		return null;

	local attackerProps = [
		"m_pounceAttacker",
		"m_tongueOwner",
		"m_jockeyAttacker",
		"m_pummelAttacker",
		"m_carryAttacker"
	];

	foreach ( propName in attackerProps )
	{
		local attacker = cf_soldier_spawner.GetSafeEntityProp( survivor, propName );
		if ( cf_soldier_spawner.IsValidEnemyTarget( attacker ) )
			return attacker;
	}

	return null;
}

cf_soldier_spawner.GetTargetAimPoints <- function( target )
{
	local points = [];
	if ( target == null || !target.IsValid() )
		return points;

	local origin = target.GetOrigin();
	local classname = target.GetClassname();

	if ( classname == "player" )
	{
		// Try the exposed head first, then upper chest and torso. Pinned
		// attackers are often partly hidden by the survivor they are holding.
		points.append( target.EyePosition() );
		points.append( origin + Vector( 0, 0, 52 ) );
		points.append( origin + Vector( 0, 0, 38 ) );
		return points;
	}

	if ( classname == "witch" )
	{
		points.append( origin + Vector( 0, 0, 52 ) );
		points.append( origin + Vector( 0, 0, 38 ) );
		return points;
	}

	// Common infected vary in pose and animation, so test several torso
	// heights instead of tracing only to a single eye point.
	points.append( origin + Vector( 0, 0, 44 ) );
	points.append( origin + Vector( 0, 0, 32 ) );
	points.append( origin + Vector( 0, 0, 20 ) );
	return points;
}

// A blocked shot is not automatically a lost cause. Common infected are
// bodies a soldier can shoot its way through in about a second; geometry,
// a Witch, and a survivor are not. v1.6.6 - a Witch is deliberately NOT
// shootable here: opening fire on one to clear a firing lane starts a much
// worse fight than the pin it was trying to end.
cf_soldier_spawner.IsShootableBlocker <- function( entity )
{
	if ( entity == null || !entity.IsValid() )
		return false;

	return entity.GetClassname() == "infected" && entity.GetHealth() > 0;
}

// Traces one aim point and reports the outcome in full: the world point when
// the shot is clear, and otherwise WHAT stopped it. Returns
// { point, blocker, blockerPoint, targetPoint } - point is null on a blocked
// trace, blocker is set only for something worth shooting to clear the lane,
// and targetPoint is the point on the target this trace was aiming for, kept
// so a penetrating weapon can still fire at it through the blocker.
cf_soldier_spawner.TraceAimPoint <- function( observer, target, aimPoint )
{
	local result = { point = null, blocker = null, blockerPoint = null, targetPoint = aimPoint };
	local trace =
	{
		start = observer.EyePosition(),
		end = aimPoint,
		mask = 1174421507, // TRACE_MASK_SHOT
		ignore = observer
	};

	if ( !TraceLine( trace ) )
		return result;

	if ( !( "hit" in trace ) || !trace.hit )
	{
		result.point = aimPoint;
		return result;
	}

	// The previous combat build treated every hit as an obstruction. A
	// correct shot trace normally hits the target itself, which is visible.
	if ( ( "enthit" in trace ) && trace.enthit == target )
	{
		result.point = ( "pos" in trace ) ? trace.pos : aimPoint;
		return result;
	}

	if ( ( "fraction" in trace ) && trace.fraction >= 0.995 )
	{
		result.point = aimPoint;
		return result;
	}

	if ( ( "enthit" in trace ) && cf_soldier_spawner.IsShootableBlocker( trace.enthit ) )
	{
		result.blocker = trace.enthit;
		result.blockerPoint = ( "pos" in trace ) ? trace.pos : null;
	}

	return result;
}

cf_soldier_spawner.TraceVisibleAimPoint <- function( observer, target, aimPoint )
{
	return cf_soldier_spawner.TraceAimPoint( observer, target, aimPoint ).point;
}

// Full firing solution for one target: a clear aim point if there is one,
// otherwise the common infected standing in the way and where the shot would
// hit it. A clear shot at ANY of the target's aim points wins outright - the
// blocker is only reported when every point is blocked.
cf_soldier_spawner.GetAimSolution <- function( observer, target )
{
	local solution = { point = null, blocker = null, blockerPoint = null, targetPoint = null };
	if ( observer == null || !observer.IsValid() || !cf_soldier_spawner.IsValidEnemyTarget( target ) )
		return solution;

	local points = cf_soldier_spawner.GetTargetAimPoints( target );
	foreach ( point in points )
	{
		local traced = cf_soldier_spawner.TraceAimPoint( observer, target, point );
		if ( traced.point != null )
		{
			solution.point = traced.point;
			solution.blocker = null;
			solution.blockerPoint = null;
			solution.targetPoint = traced.point;
			return solution;
		}

		// Keep the first blocker found. The aim points are ordered head-first,
		// so this is the body standing in front of the most valuable shot.
		if ( solution.blocker == null && traced.blocker != null && traced.blockerPoint != null )
		{
			solution.blocker = traced.blocker;
			solution.blockerPoint = traced.blockerPoint;
			solution.targetPoint = traced.targetPoint;
		}
	}

	return solution;
}

// Unchanged meaning: a point only when the shot is genuinely clear. Tank
// chase acquisition and IsTargetVisible both depend on that strictness, so
// they are deliberately NOT given the blocker-aware behavior - a Tank behind
// a crowd is not a Tank this soldier needs to dodge yet.
cf_soldier_spawner.GetVisibleAimPoint <- function( observer, target )
{
	return cf_soldier_spawner.GetAimSolution( observer, target ).point;
}

cf_soldier_spawner.IsTargetVisible <- function( observer, target )
{
	return cf_soldier_spawner.GetVisibleAimPoint( observer, target ) != null;
}

// Returns the closest live entity for a real hazard classname. Dynamic
// Molotov/gascan fire uses inferno, while active Spitter pools use
// insect_swarm. Spatial detection fixes the old IsOnFire/FL_ONFIRE dead end:
// the soldier can react before (or without) being marked as burning. An
// optional vertical limit prevents a floor below from counting as nearby.
cf_soldier_spawner.FindNearestHazardEntity <- function( origin, classname, radius, maxVerticalDelta = null )
{
	local nearest = null;
	local nearestSqr = radius * radius;
	for ( local hazard; hazard = Entities.FindByClassnameWithin( hazard, classname, origin, radius ); )
	{
		if ( hazard == null || !hazard.IsValid() )
			continue;

		local hazardOrigin = hazard.GetOrigin();
		if ( maxVerticalDelta != null )
		{
			local verticalDelta = hazardOrigin.z - origin.z;
			if ( verticalDelta > maxVerticalDelta || verticalDelta < -maxVerticalDelta )
				continue;
		}

		local distanceSqr = ( hazardOrigin - origin ).LengthSqr();
		if ( nearest == null || distanceSqr < nearestSqr )
		{
			nearest = hazard;
			nearestSqr = distanceSqr;
		}
	}
	return nearest;
}

// A Tank merely existing somewhere nearby is not enough. Treat it as
// chasing this soldier when it is visible and either already in immediate
// punch pressure or moving substantially toward this soldier. Once acquired,
// retain that state briefly so tiny velocity/direction changes do not make
// the guard think alternate between Tank combat and return-to-post orders.
cf_soldier_spawner.FindChasingTank <- function( soldier, scope, now )
{
	if ( soldier == null || !soldier.IsValid() )
		return null;

	local origin = soldier.GetOrigin();
	local closeSqr = cf_soldier_spawner.tank_chase_close_distance * cf_soldier_spawner.tank_chase_close_distance;
	local scanSqr = cf_soldier_spawner.tank_chase_scan_distance * cf_soldier_spawner.tank_chase_scan_distance;
	local best = null;
	local bestSqr = scanSqr;

	for ( local tank; tank = Entities.FindByClassname( tank, "player" ); )
	{
		if ( tank == null || !tank.IsValid() || tank.IsDead() || tank.IsDying() )
			continue;
		if ( NetProps.GetPropInt( tank, "m_iTeamNum" ) != 3 )
			continue;

		local isTank = false;
		try { isTank = NetProps.GetPropInt( tank, "m_zombieClass" ) == 8; }
		catch ( error ) { isTank = false; }
		if ( !isTank )
			continue;

		local tankOrigin = tank.GetOrigin();
		local verticalDelta = tankOrigin.z - origin.z;
		if ( verticalDelta > cf_soldier_spawner.tank_chase_vertical_tolerance
			|| verticalDelta < -cf_soldier_spawner.tank_chase_vertical_tolerance )
			continue;

		local toSoldier = origin - tankOrigin;
		local distanceSqr = toSoldier.LengthSqr();
		if ( distanceSqr > scanSqr || distanceSqr >= bestSqr )
			continue;
		if ( !cf_soldier_spawner.IsTargetVisible( soldier, tank ) )
			continue;

		local chasing = distanceSqr <= closeSqr;
		if ( !chasing )
		{
			local velocity = Vector();
			try { velocity = tank.GetVelocity(); }
			catch ( error ) { velocity = Vector(); }

			local flatSpeedSqr = velocity.x * velocity.x + velocity.y * velocity.y;
			local flatDistanceSqr = toSoldier.x * toSoldier.x + toSoldier.y * toSoldier.y;
			local minSpeedSqr = cf_soldier_spawner.tank_chase_min_speed * cf_soldier_spawner.tank_chase_min_speed;
			if ( flatSpeedSqr >= minSpeedSqr && flatDistanceSqr > 1.0 )
			{
				local approachDot = ( velocity.x * toSoldier.x + velocity.y * toSoldier.y )
					/ sqrt( flatSpeedSqr * flatDistanceSqr );
				chasing = approachDot >= cf_soldier_spawner.tank_chase_min_dot;
			}
		}

		if ( chasing )
		{
			best = { entity = tank, origin = tankOrigin, distanceSqr = distanceSqr };
			bestSqr = distanceSqr;
		}
	}

	if ( best != null )
	{
		scope.cf_soldier_tank_chase_target <- best.entity;
		scope.cf_soldier_tank_chase_until <- now + cf_soldier_spawner.tank_chase_grace;
		return best;
	}

	// The engine's Tank velocity changes sharply while it attacks, paths, or
	// brushes geometry. Keep the same nearby Tank latched for one second so
	// those normal fluctuations cannot cause combat/return command flapping.
	local chaseUntil = ( "cf_soldier_tank_chase_until" in scope )
		? scope.cf_soldier_tank_chase_until : 0.0;
	local latchedTank = ( "cf_soldier_tank_chase_target" in scope )
		? scope.cf_soldier_tank_chase_target : null;
	if ( now < chaseUntil && latchedTank != null && latchedTank.IsValid()
		&& !latchedTank.IsDead() && !latchedTank.IsDying() )
	{
		local stillTank = false;
		try
		{
			stillTank = NetProps.GetPropInt( latchedTank, "m_iTeamNum" ) == 3
				&& NetProps.GetPropInt( latchedTank, "m_zombieClass" ) == 8;
		}
		catch ( error ) { stillTank = false; }
		if ( stillTank )
		{
			local tankOrigin = latchedTank.GetOrigin();
			local verticalDelta = tankOrigin.z - origin.z;
			if ( verticalDelta <= cf_soldier_spawner.tank_chase_vertical_tolerance
				&& verticalDelta >= -cf_soldier_spawner.tank_chase_vertical_tolerance )
			{
				return { entity = latchedTank, origin = tankOrigin,
					distanceSqr = ( tankOrigin - origin ).LengthSqr() };
			}
		}
	}

	scope.cf_soldier_tank_chase_target <- null;
	scope.cf_soldier_tank_chase_until <- 0.0;
	return best;
}

// Returns one currently actionable threat. Only logically-mortal soldiers
// need self-preservation; normal team-4 soldiers cannot be harmed or chased.
cf_soldier_spawner.EvaluateHazardThreat <- function( soldier, scope )
{
	if ( soldier == null || !soldier.IsValid() || soldier.IsDead() || soldier.IsDying() )
		return null;
	if ( !( "cf_soldier_mortal" in scope ) || !scope.cf_soldier_mortal )
		return null;

	local now = Time();
	local origin = soldier.GetOrigin();
	local fire = cf_soldier_spawner.FindNearestHazardEntity( origin, "inferno", cf_soldier_spawner.hazard_fire_radius );
	local attachedFlame = cf_soldier_spawner.FindNearestHazardEntity( origin, "entityflame", cf_soldier_spawner.hazard_fire_radius * 0.5 );
	if ( attachedFlame != null && ( fire == null
		|| ( attachedFlame.GetOrigin() - origin ).LengthSqr() < ( fire.GetOrigin() - origin ).LengthSqr() ) )
		fire = attachedFlame;

	local fireStamped = ( "cf_soldier_fire_until" in scope ) && now < scope.cf_soldier_fire_until;
	if ( fire != null || fireStamped )
	{
		return {
			kind = "fire",
			source = ( fire != null ) ? fire.GetOrigin() : null,
			target = null
		};
	}

	local acid = cf_soldier_spawner.FindNearestHazardEntity( origin, "insect_swarm",
		cf_soldier_spawner.hazard_acid_radius, cf_soldier_spawner.hazard_acid_vertical_tolerance );
	local acidStamped = ( "cf_soldier_acid_until" in scope ) && now < scope.cf_soldier_acid_until;
	if ( acid != null || acidStamped )
	{
		return {
			kind = "acid",
			source = ( acid != null ) ? acid.GetOrigin() : null,
			target = null
		};
	}

	local tankThreat = cf_soldier_spawner.FindChasingTank( soldier, scope, now );
	if ( tankThreat != null )
	{
		return {
			kind = "tank",
			source = tankThreat.origin,
			target = tankThreat.entity
		};
	}

	return null;
}

// Builds a ground-verified short escape path. Try the direct away vector
// first, then fan around obstacles instead of sending a bot into a wall or
// blindly over a ledge. Event-only fallbacks sidestep according to entity
// parity so a whole squad does not stack on one point.
cf_soldier_spawner.GetHazardDodgeDestination <- function( soldier, sourceOrigin, distance )
{
	local origin = soldier.GetOrigin();
	local away = Vector();
	if ( sourceOrigin != null )
		away = origin - sourceOrigin;
	else
	{
		local forward = soldier.EyeAngles().Forward();
		away = ( soldier.GetEntityIndex() % 2 == 0 )
			? Vector( -forward.y, forward.x, 0 )
			: Vector( forward.y, -forward.x, 0 );
	}

	away.z = 0;
	local flatLength = sqrt( away.x * away.x + away.y * away.y );
	if ( flatLength < 1.0 )
	{
		local fallback = soldier.EyeAngles().Forward();
		away = Vector( -fallback.x, -fallback.y, 0 );
		flatLength = sqrt( away.x * away.x + away.y * away.y );
	}
	if ( flatLength < 1.0 )
		return null;

	away.x /= flatLength;
	away.y /= flatLength;
	local turns = [ 0.0, 35.0, -35.0, 70.0, -70.0, 110.0, -110.0, 180.0 ];
	foreach ( degrees in turns )
	{
		local radians = degrees * 0.0174532925;
		local cosine = cos( radians );
		local sine = sin( radians );
		local direction = Vector(
			away.x * cosine - away.y * sine,
			away.x * sine + away.y * cosine,
			0 );
		local desired = origin + direction * distance;
		local groundTrace =
		{
			start = desired + Vector( 0, 0, 96 ),
			end = desired - Vector( 0, 0, 160 ),
			mask = 16387,
			ignore = soldier
		};
		TraceLine( groundTrace );
		if ( !( "pos" in groundTrace ) )
			continue;

		local destination = groundTrace.pos + Vector( 0, 0, cf_soldier_spawner.floor_offset );
		local heightDelta = destination.z - origin.z;
		if ( heightDelta > 72 || heightDelta < -96 )
			continue;

		local pathTrace =
		{
			start = origin + Vector( 0, 0, 36 ),
			end = destination + Vector( 0, 0, 36 ),
			mask = 16387,
			ignore = soldier
		};
		TraceLine( pathTrace );
		if ( ( "fraction" in pathTrace ) && pathTrace.fraction < 0.72 )
			continue;

		return destination;
	}

	return null;
}

cf_soldier_spawner.ReleaseTankMoveFire <- function( soldier, scope )
{
	local forced = ( "cf_soldier_tank_fire_forced" in scope ) && scope.cf_soldier_tank_fire_forced;
	if ( !forced )
		return;

	if ( soldier != null && soldier.IsValid() )
	{
		try
		{
			local buttons = NetProps.GetPropInt( soldier, "m_afButtonForced" );
			NetProps.SetPropInt( soldier, "m_afButtonForced", buttons & ~cf_soldier_spawner.IN_ATTACK );
		}
		catch ( error ) {}
	}
	scope.cf_soldier_tank_fire_forced <- false;
}

// Press the real weapon input during a Tank dodge only when native AI already
// has its eyes close to the visible Tank. This preserves real muzzle flash,
// ammo, reload, and weapon cadence without manually snapping aim left/right.
cf_soldier_spawner.FireTankWeaponWhileMoving <- function( soldier, target, scope )
{
	local shouldFire = false;
	if ( soldier != null && soldier.IsValid() && cf_soldier_spawner.IsValidEnemyTarget( target ) )
	{
		local aimPoint = cf_soldier_spawner.GetVisibleAimPoint( soldier, target );
		if ( aimPoint != null )
		{
			local direction = aimPoint - soldier.EyePosition();
			local directionLengthSqr = direction.LengthSqr();
			if ( directionLengthSqr > 1.0 )
			{
				local forward = soldier.EyeAngles().Forward();
				local aimDot = ( forward.x * direction.x
					+ forward.y * direction.y
					+ forward.z * direction.z ) / sqrt( directionLengthSqr );
				if ( aimDot >= cf_soldier_spawner.tank_move_fire_min_dot )
				{
					local weapon = soldier.GetActiveWeapon();
					if ( weapon != null && weapon.IsValid() )
					{
						local clipAmmo = 0;
						try { clipAmmo = NetProps.GetPropInt( weapon, "m_iClip1" ); }
						catch ( error ) { clipAmmo = 0; }
						shouldFire = clipAmmo > 0 && !cf_soldier_spawner.IsWeaponReloading( soldier, weapon );
					}
				}
			}
		}
	}

	if ( !shouldFire )
	{
		cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );
		return;
	}

	local alreadyForced = ( "cf_soldier_tank_fire_forced" in scope ) && scope.cf_soldier_tank_fire_forced;
	if ( alreadyForced )
		return;

	try
	{
		local buttons = NetProps.GetPropInt( soldier, "m_afButtonForced" );
		if ( ( buttons & cf_soldier_spawner.IN_ATTACK ) != 0 )
			return;
		scope.cf_soldier_tank_fire_forced <- true;
		NetProps.SetPropInt( soldier, "m_afButtonForced", buttons | cf_soldier_spawner.IN_ATTACK );
	}
	catch ( error ) { scope.cf_soldier_tank_fire_forced <- false; }
}

cf_soldier_spawner.CancelHazardCommands <- function( soldier, scope )
{
	cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );
	local hadMove = ( "cf_soldier_hazard_move_active" in scope ) && scope.cf_soldier_hazard_move_active;
	if ( hadMove )
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

	scope.cf_soldier_hazard_move_active <- false;
	scope.cf_soldier_hazard_move_until <- 0.0;
	scope.cf_soldier_hazard_destination <- null;
}

// Returns true while hazard behavior owns this tick. Environmental danger
// gets one short hop and then a neutral hold until it clears. A chasing Tank
// gets the same brief dodge; native survivor AI still owns target selection
// and aim, while real attack input is held only during that short Tank MOVE.
// This avoids the competing aim commands that caused left/right whipping.
// Once false is returned, normal
// return-to-post logic resumes with the return latch still set.
cf_soldier_spawner.HandleHazardBehavior <- function( soldier, scope, threat, now )
{
	local moving = ( "cf_soldier_hazard_move_active" in scope )
		&& scope.cf_soldier_hazard_move_active
		&& now < scope.cf_soldier_hazard_move_until;

	if ( ( "cf_soldier_hazard_move_active" in scope ) && scope.cf_soldier_hazard_move_active && !moving )
	{
		cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
		scope.cf_soldier_hazard_move_active = false;
		scope.cf_soldier_hazard_destination = null;
	}

	local nextDodge = ( "cf_soldier_hazard_next_dodge" in scope ) ? scope.cf_soldier_hazard_next_dodge : 0.0;
	if ( threat != null && !moving && now >= nextDodge )
	{
		local isTankThreat = threat.kind == "tank";
		local distance = ( threat.kind == "tank" )
			? cf_soldier_spawner.hazard_tank_dodge_distance
			: cf_soldier_spawner.hazard_environment_dodge_distance;
		local moveDuration = isTankThreat
			? cf_soldier_spawner.hazard_tank_move_burst_duration
			: cf_soldier_spawner.hazard_move_burst_duration;
		local dodgeCooldown = isTankThreat
			? cf_soldier_spawner.hazard_tank_dodge_cooldown
			: cf_soldier_spawner.hazard_dodge_cooldown;
		local destination = cf_soldier_spawner.GetHazardDodgeDestination( soldier, threat.source, distance );
		if ( destination != null )
		{
			// A Tank MOVE can replace the prior destination directly. Avoiding an
			// extra RESET here preserves native aim/fire until the hop begins; the
			// RESET when the burst expires still releases movement normally.
			if ( !isTankThreat )
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
			CommandABot( { cmd = DirectorScript.BOT_CMD_MOVE, pos = destination, bot = soldier } );
			scope.cf_soldier_hazard_move_active <- true;
			scope.cf_soldier_hazard_move_until <- now + moveDuration;
			scope.cf_soldier_hazard_destination <- destination;
			scope.cf_soldier_hazard_next_dodge <- now + dodgeCooldown;
			scope.cf_soldier_hazard_return_pending <- true;
			scope.cf_soldier_was_returning = false;
			scope.cf_soldier_return_last_distSqr = -1.0;
			scope.cf_soldier_return_stall_ticks = 0;
			moving = true;
			printl( "[CF Finale Soldiers][HAZARD] entIndex=" + soldier.GetEntityIndex()
				+ " dodging " + threat.kind + " to " + destination + "." );
		}
		else
		{
			// Retry soon, but do not run a costly ground fan every think tick.
			scope.cf_soldier_hazard_next_dodge <- now + 0.5;
		}
	}

	if ( moving )
	{
		if ( threat != null && threat.kind == "tank" )
			cf_soldier_spawner.FireTankWeaponWhileMoving( soldier, threat.target, scope );
		else
			cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );
		return true;
	}

	cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );

	if ( threat != null )
	{
		scope.cf_soldier_return_last_distSqr = -1.0;
		scope.cf_soldier_return_stall_ticks = 0;
		// No BOT_CMD_ATTACK, manual eye-angle writes, or damage assist here.
		// With the short MOVE released above, the survivor bot's native combat
		// behavior gets an uninterrupted window to track and fire at the Tank.
		return true;
	}

	return false;
}

cf_soldier_spawner.AddNearestCandidate <- function( candidates, target, distanceSqr, limit = 16 )
{
	local entry = { entity = target, distance = distanceSqr };
	local inserted = false;

	for ( local i = 0; i < candidates.len(); i++ )
	{
		if ( distanceSqr < candidates[i].distance )
		{
			candidates.insert( i, entry );
			inserted = true;
			break;
		}
	}

	if ( !inserted && candidates.len() < limit )
		candidates.append( entry );

	if ( candidates.len() > limit )
		candidates.remove( limit );
}

// Returns { entity, solution } for the best attacker this soldier can act on,
// candidates being nearest-first. A clear shot always wins; an attacker walled
// off by common infected is taken only when nothing better exists, because
// shooting the wall is slower than shooting the pinner.
cf_soldier_spawner.FindFirstEngageableCandidate <- function( observer, candidates )
{
	local blocked = null;

	foreach ( candidate in candidates )
	{
		local solution = cf_soldier_spawner.GetAimSolution( observer, candidate.entity );
		if ( solution.point != null )
			return { entity = candidate.entity, solution = solution };

		if ( blocked == null && solution.blocker != null )
			blocked = { entity = candidate.entity, solution = solution };
	}

	return blocked;
}

cf_soldier_spawner.FindPinnedRescueTarget <- function( observer, maxRange = 5000 )
{
	local origin = observer.GetOrigin();
	local maxRangeSqr = maxRange * maxRange;
	local candidates = [];

	for ( local survivor; survivor = Entities.FindByClassname( survivor, "player" ); )
	{
		if ( !survivor.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( survivor ) || survivor.IsDead() )
			continue;

		local attacker = cf_soldier_spawner.GetPinnedAttacker( survivor );
		if ( attacker == null )
			continue;

		local distanceSqr = ( attacker.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr <= maxRangeSqr )
			cf_soldier_spawner.AddNearestCandidate( candidates, attacker, distanceSqr, 8 );
	}

	return cf_soldier_spawner.FindFirstEngageableCandidate( observer, candidates );
}

// Latched wrapper around FindPinnedRescueTarget. Live-reported 2026-08-11: a
// stationary soldier with a pinned survivor in plain sight sweeps left and
// right without firing until the survivor goes down.
//
// Root cause is not target selection quality, it is target CHURN. A pinner is
// mostly behind the survivor it is holding, so GetVisibleAimPoint flickers
// between a visible point and null from tick to tick as both bodies animate.
// The rescue branch re-picked from scratch every 0.05s, so one occluded tick
// dropped the target entirely, issued BOT_CMD_RESET, and the next tick issued
// BOT_CMD_ATTACK again. A commanded bot restarts its acquire-settle-fire cycle
// on every new command, so at 20 Hz it never reached the fire step - it only
// ever re-aimed. That is the observed "undecided" sweep.
//
// Same shape of fix, and the same tuning idea, as FindChasingTank's own chase
// latch: hold the acquired attacker for rescue_target_grace so ordinary
// occlusion cannot end the engagement.
//
// v1.6.6, live-reported 2026-08-11: with a horde up, or after a Boomer pulls a
// crowd onto the pinned survivor, the rescue "sometimes has trouble". A wall of
// common infected between soldier and pinner blocked every aim point, so the
// engagement was not merely unshootable for a tick - it ended. The latch ran
// out, BOT_CMD_RESET fired, and the pin stopped being a priority at exactly the
// moment it mattered most. Blocked-by-commons is now a first-class outcome:
// the engagement is held, and the caller shoots the body in the way.
//
// Returns { entity, aimPoint, blocker, blockerPoint }:
//   aimPoint    - clear shot at the attacker, or null
//   blocker     - the common infected standing in the firing lane, or null
//   blockerPoint- where the shot lands on that blocker
// All three can be null on a tick the attacker is behind real geometry; the
// engagement still holds until the latch expires.
cf_soldier_spawner.AcquireRescueTarget <- function( observer, scope, now )
{
	local latched = ( "cf_soldier_rescue_target" in scope ) ? scope.cf_soldier_rescue_target : null;
	local latchUntil = ( "cf_soldier_rescue_until" in scope ) ? scope.cf_soldier_rescue_until : 0.0;

	// Prefer the latched attacker while it is still a live threat, so a second
	// pinned survivor elsewhere cannot steal aim mid-engagement.
	if ( latched != null && cf_soldier_spawner.IsValidEnemyTarget( latched ) && now < latchUntil )
	{
		local solution = cf_soldier_spawner.GetAimSolution( observer, latched );
		// A shootable wall counts as live contact, same as a clear shot - the
		// soldier is working on the problem either way.
		if ( solution.point != null || solution.blocker != null )
			scope.cf_soldier_rescue_until <- now + cf_soldier_spawner.rescue_target_grace;
		return { entity = latched, aimPoint = solution.point, blocker = solution.blocker,
			blockerPoint = solution.blockerPoint, targetPoint = solution.targetPoint };
	}

	local found = cf_soldier_spawner.FindPinnedRescueTarget( observer, 5000 );
	if ( found == null )
	{
		scope.cf_soldier_rescue_target <- null;
		scope.cf_soldier_rescue_until <- 0.0;
		return null;
	}

	scope.cf_soldier_rescue_target <- found.entity;
	scope.cf_soldier_rescue_until <- now + cf_soldier_spawner.rescue_target_grace;
	return { entity = found.entity, aimPoint = found.solution.point,
		blocker = found.solution.blocker, blockerPoint = found.solution.blockerPoint,
		targetPoint = found.solution.targetPoint };
}

// AimSoldierAtTarget lived here until v1.6.5. It was the combat-aim entry
// point - snap this soldier's eyes at an enemy every tick - and its only
// remaining caller was the pinned-survivor rescue branch, where it was half
// the cause of the reported left/right sweeping: script aim and native bot aim
// pulling the same head in two directions while a BOT_CMD_ATTACK was also in
// effect. Deleted rather than left unused, because "aim the soldier at an
// enemy from script" is now a mistake by construction: whenever a soldier is
// commanded onto a target, native AI owns the eyes. SnapSoldierAimToPoint
// below is the surviving, non-combat half and is unchanged.

// Turns the soldier's eyes toward a world point by at most maxStep degrees on
// each axis this tick. Used by the errand layer to face a
// survivor_death_model, which is not an enemy at all.
cf_soldier_spawner.SnapSoldierAimToPoint <- function( soldier, aimPoint, maxStep )
{
	if ( soldier == null || !soldier.IsValid() || aimPoint == null )
		return;

	local direction = aimPoint - soldier.EyePosition();
	if ( direction.LengthSqr() < 1.0 )
		return;

	local flatLength = sqrt( direction.x * direction.x + direction.y * direction.y );
	local desiredPitch = -atan2( direction.z, flatLength ) * 57.2957795;
	local desiredYaw = atan2( direction.y, direction.x ) * 57.2957795;
	local currentAngles = soldier.EyeAngles();
	local pitchDelta = cf_soldier_spawner.NormalizeAngleDelta( desiredPitch - currentAngles.x );
	local yawDelta = cf_soldier_spawner.NormalizeAngleDelta( desiredYaw - currentAngles.y );

	if ( pitchDelta > maxStep ) pitchDelta = maxStep;
	else if ( pitchDelta < -maxStep ) pitchDelta = -maxStep;
	if ( yawDelta > maxStep ) yawDelta = maxStep;
	else if ( yawDelta < -maxStep ) yawDelta = -maxStep;

	soldier.SnapEyeAngles( QAngle( currentAngles.x + pitchDelta, currentAngles.y + yawDelta, 0 ) );
}

cf_soldier_spawner.IsWeaponReloading <- function( soldier, weapon )
{
	try
	{
		if ( NetProps.GetPropInt( weapon, "m_bInReload" ) != 0 )
			return true;
	}
	catch ( error ) {}

	try
	{
		if ( NetProps.GetPropInt( soldier, "m_bInReload" ) != 0 )
			return true;
	}
	catch ( error ) {}

	return false;
}

cf_soldier_spawner.GetTargetDamageScale <- function( target, urgent )
{
	local scale = urgent ? 1.45 : 1.0;
	if ( target == null || !target.IsValid() )
		return scale;

	if ( target.GetClassname() == "player" )
	{
		try
		{
			// Tank is zombie class 8. Keep soldiers highly accurate without
			// turning a stationary squad into an instant Tank delete button.
			if ( NetProps.GetPropInt( target, "m_zombieClass" ) == 8 )
				scale *= 0.38;
		}
		catch ( error ) {}
	}
	else if ( target.GetClassname() == "witch" )
	{
		scale *= 0.65;
	}

	return scale;
}

cf_soldier_spawner.FireExpertAssist <- function( soldier, target, config, scope, aimPoint, urgent )
{
	if ( soldier == null || !soldier.IsValid() || !cf_soldier_spawner.IsValidEnemyTarget( target ) )
		return;
	if ( aimPoint == null )
		return;

	// v1.2.8: rifle/sniper/shotgun now roll one of several weapons per
	// spawn (see PickWeaponForType/soldier scope "cf_soldier_weapon") -
	// use the ACTUAL weapon this instance was given, not config.weapon
	// (which no longer exists on those three classes' configs at all).
	local weaponName = ( "cf_soldier_weapon" in scope ) ? scope.cf_soldier_weapon : cf_soldier_spawner.PickWeaponForType( null, config );
	local weapon = cf_soldier_spawner.FindSoldierWeapon( soldier, weaponName );
	// Fall back to whatever is actually in the soldier's hands. FindSoldierWeapon
	// matches on classname, so a server-side addon that hands a soldier a
	// different gun (a shop/buy menu, an admin give) used to silently disable
	// assist fire outright - the branch simply returned and the pinned survivor
	// went down with a soldier watching. A live weapon with ammo is enough here:
	// the assist is aimed hitscan damage, it does not depend on which model.
	if ( weapon == null || !weapon.IsValid() )
		weapon = soldier.GetActiveWeapon();
	if ( weapon == null || !weapon.IsValid() )
		return;
	if ( cf_soldier_spawner.IsWeaponReloading( soldier, weapon ) )
		return;

	local clipAmmo = NetProps.GetPropInt( weapon, "m_iClip1" );
	if ( clipAmmo <= 0 )
		return;

	local now = Time();
	local nextShot = ( "cf_soldier_next_assist_shot" in scope ) ? scope.cf_soldier_next_assist_shot : 0.0;
	if ( now < nextShot )
		return;

	local interval = ( "assist_interval" in config ) ? config.assist_interval : 0.10;
	local damage = ( "assist_damage" in config ) ? config.assist_damage : 20.0;
	scope.cf_soldier_next_assist_shot = now + interval;

	// This is the key behavior borrowed from the supplied sentry source:
	// use the real weapon for animation/reloading, but guarantee the aimed
	// hitscan damage instead of trusting survivor-bot spread and reactions.
	damage *= cf_soldier_spawner.GetTargetDamageScale( target, urgent );
	target.TakeDamage( damage, 2, soldier ); // DMG_BULLET
}
