//-----------------------------------------------------
// Finale Soldiers - veteran AI: revive teams
//-----------------------------------------------------
// Phases C and D of docs/FEATURE_VETERAN_AI.md.
//
//   C  VeteranSquadThink           a coordinator thinker (its OWN entity, 5 Hz)
//                                  that collects downed victims and available
//                                  helpers and writes a role into each helper's
//                                  scope: one reviver per victim, then up to two
//                                  guards. It commands nothing itself.
//      UpdateVeteranFollowerRole   runs inside the helper's own guard think (one
//                                  think per entity) and carries the role out
//   D  GetVeteranVictimDanger      acid / fire / Tank awareness: wait at a
//                                  stand-off point, never past the victim's
//                                  bleed-out budget, and never walk a reviver
//                                  into a Tank
//
// A reviver or guard that cannot get there (nav it cannot path, left behind) is
// teleported next to the victim after veteran_revive_stuck_time, the same way a
// stuck follower is brought to its owner.
//
// Behaviour only: nothing here deals damage. Only followers and help!
// reinforcements leave their position; a posted soldier never leaves its post
// for a revive and guards from where it stands. A help! reinforcement can be a
// reviver or a guard but never a victim, because it dies instead of going down.
//
// UNVERIFIED, decided by the first live run (each is logged under !cfdebug):
//   - whether native survivor AI starts the revive on its own once the helper is
//     adjacent with no threat (the reviver is handed to native AI and
//     m_reviveTarget is watched for veteran_revive_native_wait seconds)
//   - the fallback, a forced IN_USE through m_afButtonForced with BOT_CMD_MOVE
//     held on the victim, which is modelled on the addon's own forced-button
//     code but has never been exercised on a revive. Verify by: running with the
//     native wait set very high / very low and reading the [VETERAN] revive lines.
//   - the Tank's current target: no NetProp is verified (m_lookatPlayer is
//     UNVERIFIED), so the Tank's heading and speed are used, as FindChasingTank does.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

cf_soldier_spawner.veteran_squad_thinker <- null;
cf_soldier_spawner.veteran_assign_log <- {};

cf_soldier_spawner.EnsureVeteranThinker <- function()
{
	if ( !cf_soldier_spawner.VeteranFlag( "veteran_revive_teams" ) )
		return;

	local thinker = cf_soldier_spawner.veteran_squad_thinker;
	if ( thinker == null || !thinker.IsValid() )
		thinker = Entities.FindByName( null, "cf_soldier_veteran_thinker" );
	if ( thinker == null || !thinker.IsValid() )
		thinker = SpawnEntityFromTable( "info_target", { targetname = "cf_soldier_veteran_thinker" } );
	if ( thinker == null || !thinker.IsValid() || !thinker.ValidateScriptScope() )
	{
		cf_soldier_spawner.DebugLog( "[VETERAN] could not create the squad thinker - revive teams are off." );
		return;
	}

	cf_soldier_spawner.veteran_squad_thinker = thinker;
	local scope = thinker.GetScriptScope();
	scope.rawset( "CFSoldierVeteranThink", function()
	{
		return cf_soldier_spawner.VeteranSquadThink();
	} );
	AddThinkToEnt( thinker, "CFSoldierVeteranThink" );
}

// Rotates a flat direction by degrees.
cf_soldier_spawner.VeteranRotateFlat <- function( direction, degrees )
{
	local radians = degrees * 0.0174532925;
	local cosine = cos( radians );
	local sine = sin( radians );
	return Vector( direction.x * cosine - direction.y * sine,
		direction.x * sine + direction.y * cosine, 0 );
}

cf_soldier_spawner.VeteranFlatDirection <- function( from, to )
{
	local direction = to - from;
	direction.z = 0;
	local length = sqrt( direction.x * direction.x + direction.y * direction.y );
	if ( length < 1.0 )
		return null;
	return Vector( direction.x / length, direction.y / length, 0 );
}

// A point on the floor near a wanted position, or null.
cf_soldier_spawner.VeteranGroundPoint <- function( point )
{
	local grounded = cf_soldier_spawner.GroundDefendCandidate( point, 160 );
	if ( grounded == null )
		grounded = cf_soldier_spawner.GroundSpawnPoint( point, 160, 64 );
	return grounded;
}

//-----------------------------------------------------
// Budget and hazards (Phase D)
//-----------------------------------------------------

// Seconds of life a downed survivor has left, from health over the live decay
// rate, so it follows whatever difficulty mod is installed.
cf_soldier_spawner.GetVeteranBleedBudget <- function( victim )
{
	local decay = 0.0;
	try { decay = Convars.GetFloat( "survivor_incap_decay_rate" ); }
	catch ( error ) { decay = 0.0; }
	if ( decay == null || decay <= 0.0 )
		return 9999.0;

	return victim.GetHealth() / decay;
}

cf_soldier_spawner.GetVeteranReviveDuration <- function()
{
	local duration = 5.0;
	try
	{
		local live = Convars.GetFloat( "survivor_revive_duration" );
		if ( live != null && live > 0.0 )
			duration = live;
	}
	catch ( error ) {}
	return duration;
}

// A Tank is heading for an entity when it is already inside the chase distance,
// or moving fast enough toward it - the same test FindChasingTank applies.
cf_soldier_spawner.VeteranTankHeadingToward <- function( tank, entity )
{
	local toEntity = entity.GetOrigin() - tank.GetOrigin();
	toEntity.z = 0;
	local distance = sqrt( toEntity.x * toEntity.x + toEntity.y * toEntity.y );
	if ( distance <= cf_soldier_spawner.tank_chase_close_distance )
		return true;
	if ( distance < 1.0 )
		return true;

	local velocity = Vector();
	try { velocity = tank.GetVelocity(); }
	catch ( error ) { return false; }

	local speed = sqrt( velocity.x * velocity.x + velocity.y * velocity.y );
	if ( speed < cf_soldier_spawner.tank_chase_min_speed )
		return false;

	local dot = ( velocity.x * toEntity.x + velocity.y * toEntity.y ) / ( speed * distance );
	return dot >= cf_soldier_spawner.tank_chase_min_dot;
}

cf_soldier_spawner.FindVeteranTankNear <- function( origin, radius )
{
	local best = null;
	local bestSqr = radius * radius;
	for ( local tank; tank = Entities.FindByClassname( tank, "player" ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( tank ) )
			continue;

		local isTank = false;
		try { isTank = NetProps.GetPropInt( tank, "m_zombieClass" ) == 8; }
		catch ( error ) { isTank = false; }
		if ( !isTank )
			continue;

		local distanceSqr = ( tank.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr <= bestSqr )
		{
			best = tank;
			bestSqr = distanceSqr;
		}
	}
	return best;
}

// How bad the ground around a victim is right now.
//   { mode = "go" | "hold", kind, origin, radius, tank }
// "hold" means do not walk in yet. Acid and fire hold only while the victim's
// bleed-out budget still covers travel, the live revive duration and a margin;
// past that the revive happens anyway, from the side with the least acid.
cf_soldier_spawner.GetVeteranVictimDanger <- function( victim, nearestHelperDistance )
{
	local origin = victim.GetOrigin();
	local acid = cf_soldier_spawner.FindNearestHazardEntity( origin, "insect_swarm",
		cf_soldier_spawner.hazard_acid_radius, cf_soldier_spawner.hazard_acid_vertical_tolerance );
	local fire = cf_soldier_spawner.FindNearestHazardEntity( origin, "inferno", cf_soldier_spawner.hazard_fire_radius );

	local hazard = null;
	local kind = "none";
	local radius = 0.0;
	if ( acid != null )
	{
		hazard = acid;
		kind = "acid";
		radius = cf_soldier_spawner.hazard_acid_radius;
	}
	if ( fire != null && ( hazard == null
		|| ( fire.GetOrigin() - origin ).LengthSqr() < ( hazard.GetOrigin() - origin ).LengthSqr() ) )
	{
		hazard = fire;
		kind = "fire";
		radius = cf_soldier_spawner.hazard_fire_radius;
	}

	if ( hazard != null )
	{
		local remaining = cf_soldier_spawner.GetVeteranBleedBudget( victim );
		// Ordinary run speed is about 220 units per second.
		local needed = nearestHelperDistance / 220.0 + cf_soldier_spawner.GetVeteranReviveDuration() + 2.0;
		if ( remaining - needed > cf_soldier_spawner.veteran_hazard_margin )
			return { mode = "hold", kind = kind, origin = hazard.GetOrigin(), radius = radius, tank = null };

		return { mode = "go", kind = kind + "-outlasts", origin = hazard.GetOrigin(), radius = radius, tank = null };
	}

	local tank = cf_soldier_spawner.FindVeteranTankNear( origin, cf_soldier_spawner.veteran_tank_scan_radius );
	if ( tank != null )
	{
		local distance = ( tank.GetOrigin() - origin ).Length();
		if ( distance <= cf_soldier_spawner.veteran_tank_hold_radius
			|| cf_soldier_spawner.VeteranTankHeadingToward( tank, victim ) )
			return { mode = "hold", kind = "tank", origin = null, radius = 0.0, tank = tank };

		return { mode = "go", kind = "tank-busy", origin = null, radius = 0.0, tank = tank };
	}

	return { mode = "go", kind = "none", origin = null, radius = 0.0, tank = null };
}

// The side of a victim with the least acid or fire on it, for a revive that has
// to happen through a hazard.
cf_soldier_spawner.FindVeteranLeastHazardApproach <- function( victim, helper )
{
	local origin = victim.GetOrigin();
	local best = null;
	local bestScore = 99999999.0;

	for ( local slot = 0; slot < 8; slot++ )
	{
		local angle = ( slot * 6.2831853 ) / 8.0;
		local point = Vector( origin.x + cos( angle ) * 70.0, origin.y + sin( angle ) * 70.0, origin.z );
		local hazards = 0;
		for ( local acid; acid = Entities.FindByClassnameWithin( acid, "insect_swarm", point, 110.0 ); )
			hazards++;
		for ( local flame; flame = Entities.FindByClassnameWithin( flame, "inferno", point, 110.0 ); )
			hazards++;

		local grounded = cf_soldier_spawner.GroundSpawnPoint( point, 96, 48 );
		if ( grounded == null )
			continue;

		local score = hazards * 100000.0 + ( grounded - helper.GetOrigin() ).Length();
		if ( score < bestScore )
		{
			best = grounded;
			bestScore = score;
		}
	}

	return best;
}

// A stand-off point just outside a hazard, on the helper's side of it.
cf_soldier_spawner.GetVeteranStandoffPoint <- function( hazardOrigin, radius, fromPosition, offsetDegrees )
{
	local direction = cf_soldier_spawner.VeteranFlatDirection( hazardOrigin, fromPosition );
	if ( direction == null )
		direction = Vector( 1, 0, 0 );
	direction = cf_soldier_spawner.VeteranRotateFlat( direction, offsetDegrees );

	local distance = radius + cf_soldier_spawner.veteran_hazard_standoff;
	return cf_soldier_spawner.VeteranGroundPoint( hazardOrigin + direction * distance );
}

//-----------------------------------------------------
// Threat direction and guard points (Phase C)
//-----------------------------------------------------

// Flat direction from the victim toward the nearest enemy within 900 units, or
// null. Guards stand on that side so the victim is never between a guard and
// the thing it is shooting at.
cf_soldier_spawner.GetVeteranThreatDirection <- function( victim )
{
	local origin = victim.GetOrigin();
	local best = null;
	local bestSqr = 900.0 * 900.0;

	for ( local common; common = Entities.FindByClassnameWithin( common, "infected", origin, 900.0 ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( common ) )
			continue;
		local distanceSqr = ( common.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr < bestSqr )
		{
			best = common;
			bestSqr = distanceSqr;
		}
	}

	for ( local special; special = Entities.FindByClassname( special, "player" ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( special ) )
			continue;
		local distanceSqr = ( special.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr < bestSqr )
		{
			best = special;
			bestSqr = distanceSqr;
		}
	}

	if ( best == null )
		return null;
	return cf_soldier_spawner.VeteranFlatDirection( origin, best.GetOrigin() );
}

//-----------------------------------------------------
// Collecting victims and helpers
//-----------------------------------------------------

// Commons within 800 units of a point, capped, for sizing the guard team.
cf_soldier_spawner.CountVeteranCommonsNear <- function( origin )
{
	local count = 0;
	for ( local common; common = Entities.FindByClassnameWithin( common, "infected", origin, 800.0 ); )
	{
		if ( cf_soldier_spawner.IsValidEnemyTarget( common ) )
			count++;
		if ( count >= 30 )
			break;
	}
	return count;
}

// A floor point next to a victim for a soldier that cannot walk there. Tries
// eight spots around it so one blocked spot does not cancel the teleport.
cf_soldier_spawner.GetVeteranTeleportPoint <- function( victim, radius, seed )
{
	local origin = victim.GetOrigin();
	for ( local attempt = 0; attempt < 8; attempt++ )
	{
		local angle = ( ( attempt + seed ) % 8 ) * 0.7853982;
		local point = Vector( origin.x + cos( angle ) * radius, origin.y + sin( angle ) * radius, origin.z );
		local grounded = cf_soldier_spawner.VeteranGroundPoint( point );
		if ( grounded != null && fabs( grounded.z - origin.z ) <= 72.0 )
			return grounded;
	}
	return null;
}

cf_soldier_spawner.GetVeteranOwnerId <- function( entity )
{
	if ( cf_soldier_spawner.IsSpawnedSoldier( entity ) )
	{
		if ( entity.ValidateScriptScope() )
		{
			local scope = entity.GetScriptScope();
			if ( ( "cf_soldier_follow_owner" in scope ) && ( "cf_soldier_following" in scope ) && scope.cf_soldier_following )
				return scope.cf_soldier_follow_owner;
		}
		return -1;
	}

	if ( !IsPlayerABot( entity ) )
		return entity.GetPlayerUserId();
	return -1;
}

// Downed or ledge-hanging, alive, not pinned (Phase A owns pins) and never a
// help! reinforcement. Sorted: human, black-and-white, bot, soldier.
cf_soldier_spawner.CollectVeteranVictims <- function()
{
	local victims = [];
	for ( local victim; victim = Entities.FindByClassname( victim, "player" ); )
	{
		if ( victim == null || !victim.IsValid() || victim.IsDead() )
			continue;

		local isSoldier = cf_soldier_spawner.IsSpawnedSoldier( victim );
		if ( !isSoldier && !victim.IsSurvivor() )
			continue;

		local down = false;
		try { down = victim.IsIncapacitated() || victim.IsHangingFromLedge(); }
		catch ( error ) { down = false; }
		if ( !down )
			continue;

		local kind = cf_soldier_spawner.GetVeteranVictimKind( victim );
		if ( kind == "reinforcement" )
			continue;
		if ( cf_soldier_spawner.GetPinningInfected( victim ) != null )
			continue;

		local priority = 100.0;
		if ( kind == "human" )
			priority = 400.0;
		else if ( kind == "bot" )
			priority = 200.0;

		try
		{
			if ( NetProps.GetPropInt( victim, "m_bIsOnThirdStrike" ) != 0 )
				priority += 100.0;
		}
		catch ( error ) {}

		victims.append( { victim = victim, kind = kind, priority = priority, rank = priority } );
	}

	return victims;
}

// Followers and reinforcements that are free to help: on their feet, not pinned,
// not leaving, not already on a pin rescue. A posted soldier is never a helper.
cf_soldier_spawner.CollectVeteranHelpers <- function()
{
	local helpers = [];
	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || soldier.IsDead() || soldier.IsDying() )
			continue;
		if ( !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_following" in scope ) || !scope.cf_soldier_following )
			continue;
		if ( ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving )
			continue;
		if ( ( "cf_soldier_vet_engaged" in scope ) && scope.cf_soldier_vet_engaged )
			continue;
		if ( soldier.IsIncapacitated() || cf_soldier_spawner.GetPinningInfected( soldier ) != null )
			continue;
		if ( NetProps.GetPropInt( soldier, "m_iTeamNum" ) != 2 )
			continue;

		helpers.append( { soldier = soldier, scope = scope, owner = ( ( "cf_soldier_follow_owner" in scope ) ? scope.cf_soldier_follow_owner : -1 ) } );
	}
	return helpers;
}

// Same owner is always eligible. Anyone else only when order_all_soldiers is on,
// or when the victim belongs to nobody a human owns (a survivor bot or soldier).
cf_soldier_spawner.IsVeteranHelperEligible <- function( helper, victimEntry, victimOwner )
{
	if ( helper.owner == victimOwner && victimOwner != -1 )
		return true;
	if ( cf_soldier_spawner.order_all_soldiers )
		return true;
	return victimEntry.kind != "human";
}

cf_soldier_spawner.TakeNearestVeteranHelper <- function( helpers, taken, victimEntry, victimOwner, range )
{
	local origin = victimEntry.victim.GetOrigin();
	local rangeSqr = range * range;
	local bestIndex = -1;
	local bestSqr = rangeSqr;

	for ( local i = 0; i < helpers.len(); i++ )
	{
		if ( taken[i] || !helpers[i].soldier.IsValid() )
			continue;
		if ( !cf_soldier_spawner.IsVeteranHelperEligible( helpers[i], victimEntry, victimOwner ) )
			continue;

		local distanceSqr = ( helpers[i].soldier.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr < bestSqr )
		{
			bestIndex = i;
			bestSqr = distanceSqr;
		}
	}

	if ( bestIndex < 0 )
		return null;

	taken[bestIndex] = true;
	return helpers[bestIndex];
}

cf_soldier_spawner.WriteVeteranRole <- function( helper, now, role, victim, mode, point, kind )
{
	local scope = helper.scope;
	scope.cf_soldier_vet_role <- role;
	scope.cf_soldier_vet_victim <- victim;
	scope.cf_soldier_vet_mode <- mode;
	scope.cf_soldier_vet_point <- point;
	scope.cf_soldier_vet_kind <- kind;
	scope.cf_soldier_vet_role_at <- now;
}

//-----------------------------------------------------
// The coordinator
//-----------------------------------------------------

// Clears every role (a flag turned off, or nobody is down). The helpers release
// themselves, each with one RESET, on their next guard tick.
cf_soldier_spawner.ClearVeteranRoles <- function()
{
	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		local scope = soldier.GetScriptScope();
		if ( ( "cf_soldier_vet_role" in scope ) && scope.cf_soldier_vet_role != null )
			scope.cf_soldier_vet_role <- null;
	}
}

cf_soldier_spawner.VeteranSquadThink <- function()
{
	if ( !cf_soldier_spawner.round_active )
		return 1.0;

	if ( !cf_soldier_spawner.VeteranFlag( "veteran_revive_teams" ) )
	{
		cf_soldier_spawner.ClearVeteranRoles();
		return 1.0;
	}

	local now = Time();
	local victims = cf_soldier_spawner.CollectVeteranVictims();
	if ( victims.len() == 0 )
	{
		cf_soldier_spawner.ClearVeteranRoles();
		return 0.4;
	}

	local helpers = cf_soldier_spawner.CollectVeteranHelpers();
	if ( helpers.len() == 0 )
	{
		cf_soldier_spawner.ClearVeteranRoles();
		return 0.4;
	}

	// Victim priority: kind first, nearest helper as the tiebreak.
	foreach ( entry in victims )
	{
		local nearest = 99999.0;
		foreach ( helper in helpers )
		{
			local distance = ( helper.soldier.GetOrigin() - entry.victim.GetOrigin() ).Length();
			if ( distance < nearest )
				nearest = distance;
		}
		entry.nearest <- nearest;
		entry.rank = entry.priority - nearest / 1000.0;
	}
	victims.sort( function( a, b )
	{
		if ( a.rank > b.rank ) return -1;
		if ( a.rank < b.rank ) return 1;
		return 0;
	} );

	local taken = [];
	foreach ( helper in helpers )
		taken.append( false );

	local plans = [];
	// Pass 1: every victim gets a reviver before any victim gets a second helper.
	// A victim somebody is already reviving (a native bot, a person) keeps them
	// and is given guards only.
	foreach ( entry in victims )
	{
		local victimOwner = cf_soldier_spawner.GetVeteranOwnerId( entry.victim );
		local danger = cf_soldier_spawner.GetVeteranVictimDanger( entry.victim, entry.nearest );
		local reviver = null;
		local alreadyRevived = false;
		local current = cf_soldier_spawner.GetSafeEntityProp( entry.victim, "m_reviveOwner" );
		if ( current != null && current.IsValid() && !current.IsDead() )
			alreadyRevived = true;

		if ( !alreadyRevived )
		{
			reviver = cf_soldier_spawner.TakeNearestVeteranHelper( helpers, taken, entry, victimOwner,
				cf_soldier_spawner.veteran_revive_range );
			// Nobody close: an eligible follower is still sent and brought in by the
			// stuck teleport, so a victim left out of everyone's range is not abandoned.
			if ( reviver == null && cf_soldier_spawner.veteran_revive_far_help )
				reviver = cf_soldier_spawner.TakeNearestVeteranHelper( helpers, taken, entry, victimOwner, 1000000.0 );
		}

		// A Tank closing on the chosen reviver blocks the walk in even when it is
		// busy with nobody else.
		if ( reviver != null && danger.kind == "tank-busy" && danger.tank != null
			&& cf_soldier_spawner.VeteranTankHeadingToward( danger.tank, reviver.soldier ) )
			danger = { mode = "hold", kind = "tank", origin = null, radius = 0.0, tank = danger.tank };

		local horde = cf_soldier_spawner.CountVeteranCommonsNear( entry.victim.GetOrigin() ) >= cf_soldier_spawner.veteran_horde_threshold;
		local maxGuards = horde ? cf_soldier_spawner.veteran_guard_count_horde : cf_soldier_spawner.veteran_guard_count;
		plans.append( { entry = entry, owner = victimOwner, danger = danger, reviver = reviver, guards = [],
			maxGuards = maxGuards, horde = horde } );
	}

	// Pass 2: guards, one per victim per round, up to plan.maxGuards each - two by
	// default so two or three soldiers come per victim, three when a horde is near
	// it. Leftover helpers keep escorting their owner.
	for ( local round = 0; round < cf_soldier_spawner.veteran_guard_count_horde; round++ )
	{
		foreach ( plan in plans )
		{
			if ( plan.guards.len() >= plan.maxGuards )
				continue;

			local guard = cf_soldier_spawner.TakeNearestVeteranHelper( helpers, taken, plan.entry, plan.owner,
				cf_soldier_spawner.veteran_revive_range );
			if ( guard != null )
				plan.guards.append( guard );
		}
	}

	// Write the roles. Helpers not named stay unassigned and release themselves.
	local assigned = {};
	foreach ( plan in plans )
	{
		local victim = plan.entry.victim;
		local danger = plan.danger;
		local threatDirection = cf_soldier_spawner.GetVeteranThreatDirection( victim );

		if ( plan.reviver != null )
		{
			local helper = plan.reviver;
			local point = null;
			if ( danger.mode == "hold" && danger.origin != null )
				point = cf_soldier_spawner.GetVeteranStandoffPoint( danger.origin, danger.radius, helper.soldier.GetOrigin(), 0.0 );
			else if ( danger.mode == "go" && ( danger.kind == "acid-outlasts" || danger.kind == "fire-outlasts" ) )
				point = cf_soldier_spawner.FindVeteranLeastHazardApproach( victim, helper.soldier );

			cf_soldier_spawner.WriteVeteranRole( helper, now, "reviver", victim, danger.mode, point, danger.kind );
			assigned[ helper.soldier.GetEntityIndex() ] <- true;
		}

		local slot = 0;
		foreach ( guard in plan.guards )
		{
			local offset = ( slot == 0 ) ? 35.0 : -35.0;
			local point = null;
			if ( danger.mode == "hold" && danger.origin != null )
			{
				point = cf_soldier_spawner.GetVeteranStandoffPoint( danger.origin, danger.radius,
					guard.soldier.GetOrigin(), ( slot == 0 ) ? 40.0 : -40.0 );
			}
			else if ( danger.mode == "go" )
			{
				local direction = threatDirection;
				if ( direction == null )
					direction = cf_soldier_spawner.VeteranFlatDirection( victim.GetOrigin(), guard.soldier.GetOrigin() );
				if ( direction != null )
				{
					direction = cf_soldier_spawner.VeteranRotateFlat( direction, offset );
					point = cf_soldier_spawner.VeteranGroundPoint(
						victim.GetOrigin() + direction * cf_soldier_spawner.veteran_guard_ring_radius );
				}
			}

			cf_soldier_spawner.WriteVeteranRole( guard, now, "guard", victim, danger.mode, point, danger.kind );
			assigned[ guard.soldier.GetEntityIndex() ] <- true;
			slot++;
		}

		cf_soldier_spawner.LogVeteranAssignment( plan );
	}

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		if ( soldier.GetEntityIndex() in assigned )
			continue;
		local scope = soldier.GetScriptScope();
		if ( ( "cf_soldier_vet_role" in scope ) && scope.cf_soldier_vet_role != null )
			scope.cf_soldier_vet_role <- null;
	}

	return 0.2;
}

// One line per change of assignment, not per tick.
cf_soldier_spawner.LogVeteranAssignment <- function( plan )
{
	if ( !cf_soldier_spawner.debug_enabled )
		return;

	local signature = ( plan.reviver != null ? plan.reviver.soldier.GetEntityIndex() : -1 ) + "/"
		+ plan.guards.len() + "/" + plan.horde + "/" + plan.danger.mode + "/" + plan.danger.kind;
	local key = plan.entry.victim.GetEntityIndex().tostring();
	if ( ( key in cf_soldier_spawner.veteran_assign_log ) && cf_soldier_spawner.veteran_assign_log[key] == signature )
		return;
	cf_soldier_spawner.veteran_assign_log[key] <- signature;

	cf_soldier_spawner.DebugLog( "[VETERAN] revive: victim=" + plan.entry.kind + " ent " + plan.entry.victim.GetEntityIndex()
		+ " reviver=" + ( plan.reviver != null ? plan.reviver.soldier.GetEntityIndex().tostring() : "none (already being revived)" )
		+ " guards=" + plan.guards.len() + "/" + plan.maxGuards + " horde=" + plan.horde + " mode=" + plan.danger.mode + " danger=" + plan.danger.kind
		+ " budget=" + cf_soldier_spawner.GetVeteranBleedBudget( plan.entry.victim ).tointeger() + "s" );
}

//-----------------------------------------------------
// Carrying a role out, inside the helper's own guard think
//-----------------------------------------------------

// Clears both sides of a revive link this helper owns, with ClearReviveLinks
// semantics (m_reviveOwner / m_reviveTarget / m_flProgressBarDuration), and only
// the sides that actually point at each other.
cf_soldier_spawner.ClearVeteranReviveLink <- function( reviver, victim )
{
	try
	{
		if ( victim != null && victim.IsValid()
			&& cf_soldier_spawner.GetSafeEntityProp( victim, "m_reviveOwner" ) == reviver )
		{
			NetProps.SetPropEntity( victim, "m_reviveOwner", null );
			NetProps.SetPropFloat( victim, "m_flProgressBarDuration", 0 );
		}
		if ( reviver.IsValid() && ( victim == null
			|| cf_soldier_spawner.GetSafeEntityProp( reviver, "m_reviveTarget" ) == victim ) )
		{
			NetProps.SetPropEntity( reviver, "m_reviveTarget", null );
			NetProps.SetPropFloat( reviver, "m_flProgressBarDuration", 0 );
		}
	}
	catch ( error ) {}
}

cf_soldier_spawner.ReleaseVeteranUse <- function( soldier, scope )
{
	if ( !( ( "cf_soldier_vet_use_forced" in scope ) && scope.cf_soldier_vet_use_forced ) )
		return;

	try
	{
		local buttons = NetProps.GetPropInt( soldier, "m_afButtonForced" );
		NetProps.SetPropInt( soldier, "m_afButtonForced", buttons & ~cf_soldier_spawner.IN_USE );
	}
	catch ( error ) {}
	scope.cf_soldier_vet_use_forced <- false;
}

// Ends a role: the held Use, any revive link this soldier owns, then one RESET
// that hands the soldier back to native following.
cf_soldier_spawner.ReleaseVeteranRole <- function( soldier, scope )
{
	scope.cf_soldier_vet_role <- null;
	if ( !( ( "cf_soldier_vet_role_engaged" in scope ) && scope.cf_soldier_vet_role_engaged ) )
		return;

	local victim = ( "cf_soldier_vet_victim" in scope ) ? scope.cf_soldier_vet_victim : null;
	cf_soldier_spawner.ReleaseVeteranUse( soldier, scope );
	cf_soldier_spawner.ClearVeteranReviveLink( soldier, victim );
	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
	scope.cf_soldier_vet_role_engaged <- false;
	scope.cf_soldier_vet_native <- true;
	cf_soldier_spawner.DebugLog( "[VETERAN] role released: entIndex=" + soldier.GetEntityIndex() );
}

// A latched move: re-issued when the destination moves or on a slow beat, never
// per tick.
cf_soldier_spawner.VeteranMoveTo <- function( soldier, scope, now, destination, refresh )
{
	local last = ( "cf_soldier_vet_move_at" in scope ) ? scope.cf_soldier_vet_move_at : -100.0;
	local lastDestination = ( "cf_soldier_vet_move_dest" in scope ) ? scope.cf_soldier_vet_move_dest : null;
	local sameSpot = lastDestination != null && ( lastDestination - destination ).LengthSqr() < 3600.0;
	local native = ( "cf_soldier_vet_native" in scope ) && scope.cf_soldier_vet_native;

	if ( sameSpot && !native && ( now - last ) < refresh )
		return;
	if ( ( now - last ) < 0.5 )
		return;

	CommandABot( { cmd = DirectorScript.BOT_CMD_MOVE, pos = destination, bot = soldier } );
	scope.cf_soldier_vet_move_at <- now;
	scope.cf_soldier_vet_move_dest <- destination;
	scope.cf_soldier_vet_native <- false;
}

cf_soldier_spawner.VeteranHandToNative <- function( soldier, scope, now )
{
	if ( ( "cf_soldier_vet_native" in scope ) && scope.cf_soldier_vet_native )
		return;

	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
	scope.cf_soldier_vet_native <- true;
	scope.cf_soldier_vet_native_at <- now;
}

// The reviver is next to the victim. Native AI gets veteran_revive_native_wait
// seconds to start the revive; if it does not, a held Use takes over.
cf_soldier_spawner.VeteranRunRevive <- function( soldier, scope, now, victim )
{
	local adjacentAt = ( "cf_soldier_vet_adj_at" in scope ) ? scope.cf_soldier_vet_adj_at : -1.0;
	if ( adjacentAt < 0.0 )
	{
		scope.cf_soldier_vet_adj_at <- now;
		scope.cf_soldier_vet_started <- false;
		scope.cf_soldier_vet_use_since <- -1.0;
		adjacentAt = now;
		cf_soldier_spawner.VeteranHandToNative( soldier, scope, now );
		cf_soldier_spawner.DebugLog( "[VETERAN] revive: entIndex=" + soldier.GetEntityIndex()
			+ " adjacent to ent " + victim.GetEntityIndex() + " - handed to native AI m_reviveTarget="
			+ cf_soldier_spawner.GetSafeEntityProp( soldier, "m_reviveTarget" ) );
	}

	local started = cf_soldier_spawner.GetSafeEntityProp( soldier, "m_reviveTarget" ) == victim
		|| cf_soldier_spawner.GetSafeEntityProp( victim, "m_reviveOwner" ) == soldier;
	if ( started )
	{
		if ( !( ( "cf_soldier_vet_started" in scope ) && scope.cf_soldier_vet_started ) )
		{
			scope.cf_soldier_vet_started <- true;
			cf_soldier_spawner.DebugLog( "[VETERAN] revive: entIndex=" + soldier.GetEntityIndex()
				+ " native AI started the revive after " + ( now - adjacentAt ) + "s" );
		}
		return;
	}

	local useForced = ( "cf_soldier_vet_use_forced" in scope ) && scope.cf_soldier_vet_use_forced;
	if ( !useForced && ( now - adjacentAt ) < cf_soldier_spawner.veteran_revive_native_wait )
		return;

	// Fallback (UNVERIFIED): hold the bot on the victim with a move order, face
	// the victim, and hold Use. Script aim is allowed here only because a
	// BOT_CMD_MOVE is active and no BOT_CMD_ATTACK is in flight.
	if ( !useForced )
	{
		local toSoldier = cf_soldier_spawner.VeteranFlatDirection( victim.GetOrigin(), soldier.GetOrigin() );
		local holdPoint = ( toSoldier != null ) ? victim.GetOrigin() + toSoldier * 45.0 : victim.GetOrigin();
		cf_soldier_spawner.VeteranMoveTo( soldier, scope, now, holdPoint, 2.0 );
		scope.cf_soldier_vet_use_since <- now;
		cf_soldier_spawner.DebugLog( "[VETERAN] revive: entIndex=" + soldier.GetEntityIndex()
			+ " native AI did not start the revive within " + cf_soldier_spawner.veteran_revive_native_wait
			+ "s - falling back to a held Use (UNVERIFIED method)" );
	}

	cf_soldier_spawner.SnapSoldierAimToPoint( soldier, victim.GetOrigin() + Vector( 0, 0, 24 ), 30.0 );
	try
	{
		local buttons = NetProps.GetPropInt( soldier, "m_afButtonForced" );
		NetProps.SetPropInt( soldier, "m_afButtonForced", buttons | cf_soldier_spawner.IN_USE );
		scope.cf_soldier_vet_use_forced <- true;
	}
	catch ( error ) {}

	local useSince = ( "cf_soldier_vet_use_since" in scope ) ? scope.cf_soldier_vet_use_since : now;
	if ( now - useSince > cf_soldier_spawner.GetVeteranReviveDuration() + 3.0 )
	{
		cf_soldier_spawner.ReleaseVeteranUse( soldier, scope );
		cf_soldier_spawner.ClearVeteranReviveLink( soldier, victim );
		scope.cf_soldier_vet_adj_at <- -1.0;
		cf_soldier_spawner.DebugLog( "[VETERAN] revive: entIndex=" + soldier.GetEntityIndex()
			+ " held Use did not revive ent " + victim.GetEntityIndex() + " - abandoned, will retry" );
	}
}

// Runs inside a follower's guard think. Returns true while the soldier holds a
// role, so the rest of the follow tick (stuck recovery, errands) is skipped: a
// guard standing off from the owner on purpose must not be "recovered" back to
// the owner's side.
cf_soldier_spawner.UpdateVeteranFollowerRole <- function( soldier, scope, now, hazardThreat, canTeleport )
{
	local role = ( "cf_soldier_vet_role" in scope ) ? scope.cf_soldier_vet_role : null;
	local roleAt = ( "cf_soldier_vet_role_at" in scope ) ? scope.cf_soldier_vet_role_at : -100.0;
	local victim = ( "cf_soldier_vet_victim" in scope ) ? scope.cf_soldier_vet_victim : null;
	local active = role != null && ( now - roleAt ) <= 1.0 && victim != null && victim.IsValid() && !victim.IsDead();
	if ( !active )
	{
		cf_soldier_spawner.ReleaseVeteranRole( soldier, scope );
		return false;
	}

	local engaged = ( "cf_soldier_vet_role_engaged" in scope ) && scope.cf_soldier_vet_role_engaged;
	if ( !engaged )
	{
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		cf_soldier_spawner.ReleaseVeteranHorde( soldier, scope );
		scope.cf_soldier_vet_role_engaged <- true;
		scope.cf_soldier_vet_native <- true;
		scope.cf_soldier_vet_adj_at <- -1.0;
		scope.cf_soldier_vet_move_at <- -100.0;
		scope.cf_soldier_vet_move_dest <- null;
		scope.cf_soldier_vet_use_forced <- false;
		scope.cf_soldier_vet_prog_best <- 99999.0;
		scope.cf_soldier_vet_prog_at <- now;
		cf_soldier_spawner.DebugLog( "[VETERAN] role: entIndex=" + soldier.GetEntityIndex() + " is a " + role
			+ " for ent " + victim.GetEntityIndex() + " mode=" + scope.cf_soldier_vet_mode
			+ " danger=" + scope.cf_soldier_vet_kind );
	}

	local origin = soldier.GetOrigin();
	local mode = scope.cf_soldier_vet_mode;
	local point = scope.cf_soldier_vet_point;

	// A Tank chasing this helper: dodge with the existing destination helper, on a
	// slow beat, and let the role movement resume afterwards.
	if ( hazardThreat != null && hazardThreat.kind == "tank" )
	{
		local lastKite = ( "cf_soldier_vet_kite_at" in scope ) ? scope.cf_soldier_vet_kite_at : -100.0;
		if ( now - lastKite >= 1.0 )
		{
			local destination = cf_soldier_spawner.GetHazardDodgeDestination( soldier, hazardThreat.source, 450.0 );
			if ( destination != null )
			{
				cf_soldier_spawner.ReleaseVeteranUse( soldier, scope );
				CommandABot( { cmd = DirectorScript.BOT_CMD_MOVE, pos = destination, bot = soldier } );
				scope.cf_soldier_vet_kite_at <- now;
				scope.cf_soldier_vet_move_at <- now + 1.0;
				scope.cf_soldier_vet_native <- false;
				scope.cf_soldier_vet_adj_at <- -1.0;
				cf_soldier_spawner.DebugLog( "[VETERAN] kite: entIndex=" + soldier.GetEntityIndex() + " dodging a chasing Tank" );
			}
		}
		return true;
	}

	// No progress toward the destination for veteran_revive_stuck_time seconds:
	// the helper is stuck or cannot path there. Bring it in. Never while the squad
	// is deliberately holding for a hazard or a Tank.
	if ( mode == "go" && cf_soldier_spawner.UpdateVeteranRoleProgress( soldier, scope, now, victim, role, point, canTeleport ) )
		return true;

	if ( mode == "hold" || role == "guard" )
	{
		// Stand-off or guard point. No point means native AI holds where it is
		// (a Tank hold): the soldier fights from here.
		if ( point == null )
		{
			cf_soldier_spawner.ReleaseVeteranUse( soldier, scope );
			cf_soldier_spawner.VeteranHandToNative( soldier, scope, now );
			return true;
		}

		local distance = ( point - origin ).Length();
		if ( distance > cf_soldier_spawner.veteran_revive_adjacent )
		{
			// Arrived soldiers are handed to native AI, so only a drift past 250
			// units pulls one back to its point.
			local native = ( "cf_soldier_vet_native" in scope ) && scope.cf_soldier_vet_native;
			if ( !native || distance > 250.0 )
				cf_soldier_spawner.VeteranMoveTo( soldier, scope, now, point, 1.5 );
		}
		else
		{
			cf_soldier_spawner.VeteranHandToNative( soldier, scope, now );
		}
		return true;
	}

	// Reviver, clear to go.
	local destination = ( point != null ) ? point : victim.GetOrigin();
	local victimDistance = ( victim.GetOrigin() - origin ).Length();
	if ( victimDistance > cf_soldier_spawner.veteran_revive_adjacent )
	{
		scope.cf_soldier_vet_adj_at <- -1.0;
		cf_soldier_spawner.ReleaseVeteranUse( soldier, scope );
		cf_soldier_spawner.VeteranMoveTo( soldier, scope, now, destination, 1.5 );
		return true;
	}

	cf_soldier_spawner.VeteranRunRevive( soldier, scope, now, victim );
	return true;
}

// Tracks how close the helper has got to where its role wants it. When that
// stops improving, teleports it to a floor point beside the victim (reviver) or
// to its guard point, through the same TeleportSoldierTo and settle gate a stuck
// follower uses. Returns true on the tick it teleports.
cf_soldier_spawner.UpdateVeteranRoleProgress <- function( soldier, scope, now, victim, role, point, canTeleport )
{
	local destination = ( role == "reviver" || point == null ) ? victim.GetOrigin() : point;
	local distance = ( destination - soldier.GetOrigin() ).Length();
	local arrived = distance <= cf_soldier_spawner.veteran_revive_adjacent;
	if ( arrived )
	{
		scope.cf_soldier_vet_prog_best <- distance;
		scope.cf_soldier_vet_prog_at <- now;
		return false;
	}

	local best = ( "cf_soldier_vet_prog_best" in scope ) ? scope.cf_soldier_vet_prog_best : 99999.0;
	if ( distance < best - cf_soldier_spawner.veteran_revive_stuck_margin )
	{
		scope.cf_soldier_vet_prog_best <- distance;
		scope.cf_soldier_vet_prog_at <- now;
		return false;
	}

	local progressAt = ( "cf_soldier_vet_prog_at" in scope ) ? scope.cf_soldier_vet_prog_at : now;
	local stuckTime = ( role == "guard" ) ? cf_soldier_spawner.veteran_guard_stuck_time : cf_soldier_spawner.veteran_revive_stuck_time;
	if ( now - progressAt < stuckTime )
		return false;

	if ( role == "guard" && cf_soldier_spawner.CountVeteranCommonsNear( soldier.GetOrigin() ) >= cf_soldier_spawner.veteran_horde_threshold )
		return false;

	local lastTeleport = ( "cf_soldier_vet_tp_at" in scope ) ? scope.cf_soldier_vet_tp_at : -100.0;
	if ( !canTeleport || cf_soldier_spawner.progression_vehicle_leaving
		|| now - lastTeleport < cf_soldier_spawner.veteran_revive_teleport_cooldown )
		return false;

	local target = ( role == "reviver" || point == null )
		? cf_soldier_spawner.GetVeteranTeleportPoint( victim, 60.0, soldier.GetEntityIndex() )
		: point;
	if ( target == null )
		return false;

	cf_soldier_spawner.DebugLog( "[VETERAN] teleport: entIndex=" + soldier.GetEntityIndex() + " made no progress as a " + role
		+ " for " + ( now - progressAt ) + "s at " + distance.tointeger() + " units from its destination - bringing it to "
		+ target );

	cf_soldier_spawner.TeleportSoldierTo( soldier, scope, target );
	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
	scope.cf_soldier_vet_tp_at <- now;
	scope.cf_soldier_vet_native <- true;
	scope.cf_soldier_vet_move_at <- -100.0;
	scope.cf_soldier_vet_move_dest <- null;
	scope.cf_soldier_vet_prog_best <- 99999.0;
	scope.cf_soldier_vet_prog_at <- now;
	return true;
}
