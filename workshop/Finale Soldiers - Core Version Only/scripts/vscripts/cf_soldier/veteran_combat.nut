//-----------------------------------------------------
// Finale Soldiers - veteran AI: fighting judgement
//-----------------------------------------------------
// Phases B, E and F of docs/FEATURE_VETERAN_AI.md. Behaviour only: nothing here
// deals damage or touches FireExpertAssist. Soldiers act through the real
// weapon (native fire after a latched BOT_CMD_ATTACK) and the existing shove
// (IN_ATTACK2 through m_afButtonForced, the PulseMarchShove mechanism).
//
//   B  UpdateVeteranPostCombat      posted soldiers: specials first, Boomer rule,
//                                   shot-rate diagnostics
//   E  VeteranCrowdDefense          posted soldiers and followers: shove and
//                                   shoot instead of idling while being hit
//   F  UpdateVeteranHordeFire       followers: spread targets, prefer the commons
//                                   closest to the person being protected
//
// Native AI keeps aim authority throughout; no command is re-issued per tick.
// Every command is latched and refreshed on rescue_command_refresh, or issued
// once per new target. Every entry point is gated at its call site by
// VeteranFlag, so with the master switch off the v2.7.1 paths are untouched.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

cf_soldier_spawner.VeteranFlag <- function( name )
{
	return cf_soldier_spawner.veteran_ai_enabled && ( name in cf_soldier_spawner )
		&& cf_soldier_spawner[name];
}

// Smallest distance from a point to any living survivor or spawned soldier.
cf_soldier_spawner.VeteranNearestFriendlyDistance <- function( origin )
{
	local best = 99999.0;
	for ( local friendly; friendly = Entities.FindByClassname( friendly, "player" ); )
	{
		if ( friendly == null || !friendly.IsValid() || friendly.IsDead() )
			continue;
		if ( !friendly.IsSurvivor() && !cf_soldier_spawner.IsSpawnedSoldier( friendly ) )
			continue;

		local distance = ( friendly.GetOrigin() - origin ).Length();
		if ( distance < best )
			best = distance;
	}
	return best;
}

// Samples this soldier's own firing and health once per guard tick. "Firing" is
// a clip decrease on the same weapon OR the engine's own attack button, never
// either alone: another addon switching the active weapon (the shop addon on the
// test server) changes the clip arbitrarily, so a decrease on a different weapon
// is ignored, and unlimited ammo can restore a clip before this runs.
cf_soldier_spawner.UpdateVeteranFireState <- function( soldier, scope, now )
{
	if ( ( "cf_soldier_vet_fire_checked" in scope ) && scope.cf_soldier_vet_fire_checked == now )
		return;
	scope.cf_soldier_vet_fire_checked <- now;
	if ( !( "cf_soldier_vet_fire_at" in scope ) )
		scope.cf_soldier_vet_fire_at <- now;

	local weapon = soldier.GetActiveWeapon();
	if ( weapon != null && weapon.IsValid() )
	{
		local clip = -1;
		try { clip = NetProps.GetPropInt( weapon, "m_iClip1" ); }
		catch ( error ) { clip = -1; }

		local lastClip = ( "cf_soldier_vet_clip_last" in scope ) ? scope.cf_soldier_vet_clip_last : clip;
		local lastWeapon = ( "cf_soldier_vet_clip_weapon" in scope ) ? scope.cf_soldier_vet_clip_weapon : null;
		if ( clip >= 0 && lastWeapon == weapon && clip < lastClip )
		{
			scope.cf_soldier_vet_fire_at <- now;
			local shots = ( "cf_soldier_vet_shots" in scope ) ? scope.cf_soldier_vet_shots : 0;
			scope.cf_soldier_vet_shots <- shots + ( lastClip - clip );
		}
		scope.cf_soldier_vet_clip_last <- clip;
		scope.cf_soldier_vet_clip_weapon <- weapon;
	}

	try
	{
		if ( ( soldier.GetButtonMask() & cf_soldier_spawner.IN_ATTACK ) != 0 )
			scope.cf_soldier_vet_fire_at <- now;
	}
	catch ( error ) {}

	local health = soldier.GetHealth();
	local lastHealth = ( "cf_soldier_vet_hp_last" in scope ) ? scope.cf_soldier_vet_hp_last : health;
	if ( health < lastHealth )
	{
		scope.cf_soldier_vet_hurt_at <- now;
		scope.cf_soldier_vet_hurt_amount <- lastHealth - health;
	}
	scope.cf_soldier_vet_hp_last <- health;
}

// Phase B diagnostic: shots per second while threats are visible, from clip
// deltas, so the hold-still fire rate can be measured before it is blamed.
cf_soldier_spawner.LogVeteranShotRate <- function( soldier, scope, now )
{
	if ( !cf_soldier_spawner.debug_enabled )
		return;

	local threats = false;
	try { threats = NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) != 0; }
	catch ( error ) { threats = false; }

	local shots = ( "cf_soldier_vet_shots" in scope ) ? scope.cf_soldier_vet_shots : 0;
	if ( !threats )
	{
		scope.cf_soldier_vet_rate_start <- -1.0;
		return;
	}

	local started = ( "cf_soldier_vet_rate_start" in scope ) ? scope.cf_soldier_vet_rate_start : -1.0;
	if ( started < 0.0 )
	{
		scope.cf_soldier_vet_rate_start <- now;
		scope.cf_soldier_vet_rate_shots <- shots;
		return;
	}

	if ( now - started < 5.0 )
		return;

	local fired = shots - scope.cf_soldier_vet_rate_shots;
	cf_soldier_spawner.DebugLog( "[VETERAN] shots: entIndex=" + soldier.GetEntityIndex()
		+ " fired=" + fired + " over=" + ( now - started ) + "s threats=visible" );
	scope.cf_soldier_vet_rate_start <- now;
	scope.cf_soldier_vet_rate_shots <- shots;
}

// One RESET for a command this module issued, then forget it.
cf_soldier_spawner.ReleaseVeteranCommand <- function( soldier, scope, key )
{
	local commanded = ( ( key + "_cmd" ) in scope ) ? scope[key + "_cmd"] : null;
	if ( commanded != null )
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

	scope[key + "_cmd"] <- null;
	scope[key + "_cmd_time"] <- 0.0;
}

// Latched ATTACK: commanded once per new target (no sooner than minRetarget
// after the last command) and refreshed on rescue_command_refresh. Returns true
// when a command went out.
cf_soldier_spawner.IssueVeteranAttack <- function( soldier, scope, now, key, target, minRetarget )
{
	local commanded = ( ( key + "_cmd" ) in scope ) ? scope[key + "_cmd"] : null;
	local commandedAt = ( ( key + "_cmd_time" ) in scope ) ? scope[key + "_cmd_time"] : 0.0;

	local issue = false;
	if ( commanded == null )
		issue = true;
	else if ( target != commanded && ( now - commandedAt ) >= minRetarget )
		issue = true;
	else if ( ( now - commandedAt ) >= cf_soldier_spawner.rescue_command_refresh )
		issue = true;

	if ( !issue )
		return false;

	CommandABot( { cmd = DirectorScript.BOT_CMD_ATTACK, target = target, bot = soldier } );
	scope[key + "_cmd"] <- target;
	scope[key + "_cmd_time"] <- now;
	return true;
}

//-----------------------------------------------------
// Phase E - crowd defence
//-----------------------------------------------------

cf_soldier_spawner.GetVeteranCrowd <- function( soldier, scope, now )
{
	local origin = soldier.GetOrigin();
	local crowdSqr = cf_soldier_spawner.veteran_crowd_radius * cf_soldier_spawner.veteran_crowd_radius;
	local count = 0;
	local nearest = null;
	local nearestSqr = 99999999.0;

	for ( local common; common = Entities.FindByClassnameWithin( common, "infected", origin, 150.0 ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( common ) )
			continue;

		local distanceSqr = ( common.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr <= crowdSqr )
			count++;
		if ( distanceSqr < nearestSqr )
		{
			nearest = common;
			nearestSqr = distanceSqr;
		}
	}

	local hurt = ( "cf_soldier_vet_hurt_at" in scope )
		&& ( now - scope.cf_soldier_vet_hurt_at ) <= cf_soldier_spawner.veteran_crowd_hurt_window;

	return {
		count = count,
		nearest = nearest,
		nearestDistance = ( nearest != null ) ? sqrt( nearestSqr ) : 99999.0,
		hurt = hurt && nearest != null,
		pressure = count >= cf_soldier_spawner.veteran_crowd_count || ( hurt && nearest != null )
	};
}

// A soldier being hit by commons while it fires nothing shoves and shoots
// instead of idling. Shoves use the existing moving-combat pulse, which already
// enforces move_combat_shove_interval, so a shove cannot lock. A posted soldier
// also gets a latched real-weapon attack on the nearest common; a follower is
// left to native AI for aim and fire and only gets the shove, because its fire
// is native already. A soldier that is reloading shoves readily.
// Returns true while the response is active.
cf_soldier_spawner.VeteranCrowdDefense <- function( soldier, scope, now, posted )
{
	if ( ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving )
		return false;

	cf_soldier_spawner.UpdateVeteranFireState( soldier, scope, now );
	cf_soldier_spawner.ReleaseMarchShove( soldier, scope );

	local crowd = cf_soldier_spawner.GetVeteranCrowd( soldier, scope, now );

	// DLBE divides common damage by 10 only where IsSurvivor() is true. Whether a
	// posted team-4 soldier counts is UNVERIFIED: log the damage per common hit so
	// a real run can measure it. Debug only, rate-limited per soldier.
	if ( cf_soldier_spawner.debug_enabled && posted && crowd.hurt
		&& ( "cf_soldier_vet_hurt_amount" in scope ) )
	{
		local lastLog = ( "cf_soldier_vet_hit_log_at" in scope ) ? scope.cf_soldier_vet_hit_log_at : -100.0;
		if ( now - lastLog >= 2.0 )
		{
			scope.cf_soldier_vet_hit_log_at <- now;
			cf_soldier_spawner.DebugLog( "[VETERAN] common hit: entIndex=" + soldier.GetEntityIndex()
				+ " posted damage=" + scope.cf_soldier_vet_hurt_amount
				+ " team=" + NetProps.GetPropInt( soldier, "m_iTeamNum" )
				+ " commons=" + crowd.count );
		}
	}

	local weapon = soldier.GetActiveWeapon();
	local reloading = ( weapon != null && weapon.IsValid() )
		&& cf_soldier_spawner.IsWeaponReloading( soldier, weapon );
	local firing = ( now - ( ( "cf_soldier_vet_fire_at" in scope ) ? scope.cf_soldier_vet_fire_at : -100.0 ) )
		< cf_soldier_spawner.veteran_crowd_idle_window;
	local shoveReady = crowd.nearest != null && crowd.nearestDistance <= cf_soldier_spawner.move_combat_shove_range;

	local respond = ( crowd.pressure && !firing ) || ( reloading && shoveReady );
	if ( respond )
		scope.cf_soldier_vet_crowd_until <- now + 0.6;
	else if ( ( "cf_soldier_vet_crowd_until" in scope ) && now < scope.cf_soldier_vet_crowd_until )
		respond = crowd.nearest != null;

	if ( !respond )
	{
		cf_soldier_spawner.ReleaseVeteranCommand( soldier, scope, "cf_soldier_vet_crowd" );
		return false;
	}

	if ( cf_soldier_spawner.ShouldPulseMarchShove( soldier, scope, crowd.nearest, now ) )
	{
		cf_soldier_spawner.PulseMarchShove( soldier, scope, crowd.nearest, now );
		cf_soldier_spawner.DebugLog( "[VETERAN] crowd: entIndex=" + soldier.GetEntityIndex()
			+ " shove commons=" + crowd.count + " reloading=" + reloading );
	}

	if ( posted && !reloading && crowd.nearest != null )
		cf_soldier_spawner.IssueVeteranAttack( soldier, scope, now, "cf_soldier_vet_crowd", crowd.nearest, 0.5 );

	return true;
}

//-----------------------------------------------------
// Phase B - posted marksmanship
//-----------------------------------------------------

// Class priority for a visible special. Charger and Hunter first, more so when
// one is already close to somebody, then Smoker and Spitter at range, then
// Jockey. A Boomer within veteran_boomer_clearance of anyone is never a target.
// The Tank is not handled here: the hazard layer and native AI own it.
cf_soldier_spawner.GetVeteranSpecialRank <- function( special, friendlyDistance )
{
	local zombieClass = -1;
	try { zombieClass = NetProps.GetPropInt( special, "m_zombieClass" ); }
	catch ( error ) { return null; }

	if ( zombieClass == 3 || zombieClass == 6 )
		return ( friendlyDistance < 700.0 ) ? 350.0 : 300.0;
	if ( zombieClass == 1 || zombieClass == 4 )
		return 200.0;
	if ( zombieClass == 5 )
		return 100.0;
	if ( zombieClass == 2 )
		return ( friendlyDistance <= cf_soldier_spawner.veteran_boomer_clearance ) ? null : 150.0;

	return null;
}

cf_soldier_spawner.UpdateVeteranPostSpecial <- function( soldier, scope, now )
{
	cf_soldier_spawner.ReleaseMarchShove( soldier, scope );

	local origin = soldier.GetOrigin();
	local rangeSqr = cf_soldier_spawner.veteran_special_range * cf_soldier_spawner.veteran_special_range;
	local ranked = [];
	local boomerClose = null;

	for ( local special; special = Entities.FindByClassname( special, "player" ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( special ) )
			continue;

		local distanceSqr = ( special.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr > rangeSqr )
			continue;

		local zombieClass = -1;
		try { zombieClass = NetProps.GetPropInt( special, "m_zombieClass" ); }
		catch ( error ) { continue; }

		// A Boomer in shove range is shoved whatever is near it.
		if ( zombieClass == 2 && boomerClose == null
			&& distanceSqr <= cf_soldier_spawner.move_combat_shove_range * cf_soldier_spawner.move_combat_shove_range )
			boomerClose = special;

		local rank = cf_soldier_spawner.GetVeteranSpecialRank( special,
			cf_soldier_spawner.VeteranNearestFriendlyDistance( special.GetOrigin() ) );
		if ( rank == null )
			continue;

		local entry = { entity = special, rank = rank - sqrt( distanceSqr ) / 1000.0 };
		local inserted = false;
		for ( local i = 0; i < ranked.len(); i++ )
		{
			if ( entry.rank > ranked[i].rank )
			{
				ranked.insert( i, entry );
				inserted = true;
				break;
			}
		}
		if ( !inserted )
			ranked.append( entry );
		if ( ranked.len() > 5 )
			ranked.remove( 5 );
	}

	if ( boomerClose != null && cf_soldier_spawner.ShouldPulseMarchShove( soldier, scope, boomerClose, now ) )
	{
		cf_soldier_spawner.PulseMarchShove( soldier, scope, boomerClose, now );
		cf_soldier_spawner.DebugLog( "[VETERAN] special: entIndex=" + soldier.GetEntityIndex() + " shoved a Boomer in range" );
		return true;
	}

	// First clear shot in rank order.
	local pick = null;
	foreach ( entry in ranked )
	{
		local solution = cf_soldier_spawner.GetAimSolution( soldier, entry.entity );
		if ( solution.point != null )
		{
			pick = entry;
			break;
		}
	}

	local latched = ( "cf_soldier_vet_sp_target" in scope ) ? scope.cf_soldier_vet_sp_target : null;
	local latchUntil = ( "cf_soldier_vet_sp_until" in scope ) ? scope.cf_soldier_vet_sp_until : 0.0;
	local since = ( "cf_soldier_vet_sp_since" in scope ) ? scope.cf_soldier_vet_sp_since : 0.0;
	local latchedRank = ( "cf_soldier_vet_sp_rank" in scope ) ? scope.cf_soldier_vet_sp_rank : 0.0;
	local latchedHeld = latched != null && cf_soldier_spawner.IsValidEnemyTarget( latched ) && now < latchUntil;

	local target = null;
	if ( latchedHeld )
	{
		// The latch is ridden through brief occlusion, same as the pin latch, and
		// replaced only by a clearly better special after a short hold.
		local latchedSolution = cf_soldier_spawner.GetAimSolution( soldier, latched );
		if ( latchedSolution.point != null )
			scope.cf_soldier_vet_sp_until <- now + cf_soldier_spawner.rescue_target_grace;

		if ( pick != null && pick.entity != latched
			&& ( now - since ) >= cf_soldier_spawner.veteran_pin_switch_hold
			&& pick.rank >= latchedRank + 40.0 )
			target = pick;
		else
			target = { entity = latched, rank = latchedRank };
	}
	else
	{
		target = pick;
	}

	if ( target == null )
	{
		scope.cf_soldier_vet_sp_target <- null;
		scope.cf_soldier_vet_sp_until <- 0.0;
		cf_soldier_spawner.ReleaseVeteranCommand( soldier, scope, "cf_soldier_vet_sp" );
		return false;
	}

	if ( target.entity != latched )
	{
		scope.cf_soldier_vet_sp_target <- target.entity;
		scope.cf_soldier_vet_sp_until <- now + cf_soldier_spawner.rescue_target_grace;
		scope.cf_soldier_vet_sp_since <- now;
		scope.cf_soldier_vet_sp_rank <- target.rank;
		cf_soldier_spawner.DebugLog( "[VETERAN] special: entIndex=" + soldier.GetEntityIndex()
			+ " chose ent " + target.entity.GetEntityIndex() + " rank=" + target.rank.tointeger() );
	}

	cf_soldier_spawner.IssueVeteranAttack( soldier, scope, now, "cf_soldier_vet_sp", target.entity, 0.5 );
	return true;
}

// Phase B diagnostic (debug only): a posted soldier that has threats in view and
// has fired nothing for veteran_idle_log_after seconds reports what is nearest
// to it and whether it can actually be shot, so "it stands there" can be told
// apart from "everything it can see is behind something".
cf_soldier_spawner.LogVeteranIdle <- function( soldier, scope, now )
{
	if ( !cf_soldier_spawner.debug_enabled )
		return;

	local threats = false;
	try { threats = NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) != 0; }
	catch ( error ) { threats = false; }
	if ( !threats )
		return;

	local idleFor = now - scope.cf_soldier_vet_fire_at;
	if ( idleFor < cf_soldier_spawner.veteran_idle_log_after )
		return;

	local lastLog = ( "cf_soldier_vet_idle_log_at" in scope ) ? scope.cf_soldier_vet_idle_log_at : -100.0;
	if ( now - lastLog < cf_soldier_spawner.veteran_idle_log_interval )
		return;
	scope.cf_soldier_vet_idle_log_at <- now;

	local origin = soldier.GetOrigin();
	local nearest = null;
	local nearestSqr = 99999999.0;
	local commons = 0;
	for ( local common; common = Entities.FindByClassnameWithin( common, "infected", origin, 1500.0 ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( common ) )
			continue;
		commons++;
		local distanceSqr = ( common.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr < nearestSqr )
		{
			nearest = common;
			nearestSqr = distanceSqr;
		}
	}
	for ( local special; special = Entities.FindByClassname( special, "player" ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( special ) )
			continue;
		local distanceSqr = ( special.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr < nearestSqr )
		{
			nearest = special;
			nearestSqr = distanceSqr;
		}
	}

	local what = "nothing within range";
	if ( nearest != null )
	{
		local solution = cf_soldier_spawner.GetAimSolution( soldier, nearest );
		what = nearest.GetClassname() + " " + sqrt( nearestSqr ).tointeger() + " units, "
			+ ( solution.point != null ? "clear shot" : ( solution.blocker != null ? "blocked by a common" : "no line" ) );
	}

	local weapon = soldier.GetActiveWeapon();
	local clip = -1;
	local reloading = false;
	if ( weapon != null && weapon.IsValid() )
	{
		try { clip = NetProps.GetPropInt( weapon, "m_iClip1" ); }
		catch ( error ) { clip = -1; }
		reloading = cf_soldier_spawner.IsWeaponReloading( soldier, weapon );
	}

	local commanded = ( "cf_soldier_vet_sp_cmd" in scope ) ? scope.cf_soldier_vet_sp_cmd : null;
	cf_soldier_spawner.DebugLog( "[VETERAN] idle: entIndex=" + soldier.GetEntityIndex() + " posted, threats visible, no shot for "
		+ idleFor.tointeger() + "s; nearest " + what + "; commons within 1500=" + commons
		+ " clip=" + clip + " reloading=" + reloading + " attackOrder=" + ( commanded != null ) );
}

// Called by the guard think for a posted soldier standing at its post with no
// pin to rescue. Crowd pressure outranks the special: a soldier being hit is
// dealt with first. Returns true when the guard think should run again soon.
cf_soldier_spawner.UpdateVeteranPostCombat <- function( soldier, scope, now )
{
	local engaged = false;
	cf_soldier_spawner.UpdateVeteranFireState( soldier, scope, now );

	if ( cf_soldier_spawner.VeteranFlag( "veteran_crowd_defense" ) )
		engaged = cf_soldier_spawner.VeteranCrowdDefense( soldier, scope, now, true );

	if ( !engaged && cf_soldier_spawner.VeteranFlag( "veteran_stationary_marksman" ) )
		engaged = cf_soldier_spawner.UpdateVeteranPostSpecial( soldier, scope, now );
	else if ( engaged )
	{
		// The crowd response owns the single attack command; drop the special's.
		scope.cf_soldier_vet_sp_target <- null;
		scope.cf_soldier_vet_sp_until <- 0.0;
	}

	if ( cf_soldier_spawner.VeteranFlag( "veteran_stationary_marksman" ) )
	{
		cf_soldier_spawner.LogVeteranShotRate( soldier, scope, now );
		cf_soldier_spawner.LogVeteranIdle( soldier, scope, now );
	}

	local threats = false;
	try { threats = NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) != 0; }
	catch ( error ) { threats = false; }

	return engaged || threats;
}

//-----------------------------------------------------
// Phase F - horde fire
//-----------------------------------------------------

cf_soldier_spawner.veteran_horde_claims <- {};

cf_soldier_spawner.ReleaseVeteranHorde <- function( soldier, scope )
{
	scope.cf_soldier_vet_horde_target <- null;
	scope.cf_soldier_vet_horde_until <- 0.0;
	cf_soldier_spawner.ReleaseVeteranCommand( soldier, scope, "cf_soldier_vet_horde" );
}

cf_soldier_spawner.PurgeVeteranHordeClaims <- function( now )
{
	local expired = [];
	foreach ( key, claim in cf_soldier_spawner.veteran_horde_claims )
	{
		if ( claim.until < now )
			expired.append( key );
	}
	foreach ( key in expired )
		delete cf_soldier_spawner.veteran_horde_claims[key];
}

// During a horde a follower or reinforcement fires on the commons closest to the
// person it protects (the owner, or the downed victim it is guarding) instead of
// the ones closest to itself, and two soldiers do not claim the same common.
// A target is commanded once and kept until it dies or leaves the lane, so the
// bot gets to finish its acquire-settle-fire cycle instead of restarting it.
cf_soldier_spawner.UpdateVeteranHordeFire <- function( soldier, scope, now, owner, hazardThreat )
{
	if ( ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving )
		return false;

	local protectee = owner;
	local roleAt = ( "cf_soldier_vet_role_at" in scope ) ? scope.cf_soldier_vet_role_at : -100.0;
	if ( ( now - roleAt ) <= 1.0 && ( "cf_soldier_vet_victim" in scope ) && scope.cf_soldier_vet_victim != null
		&& scope.cf_soldier_vet_victim.IsValid() )
		protectee = scope.cf_soldier_vet_victim;

	if ( hazardThreat != null || protectee == null || !protectee.IsValid() || protectee.IsDead() )
	{
		cf_soldier_spawner.ReleaseVeteranHorde( soldier, scope );
		scope.cf_soldier_vet_horde_active <- false;
		return false;
	}

	local origin = soldier.GetOrigin();
	local count = 0;
	for ( local common; common = Entities.FindByClassnameWithin( common, "infected", origin,
		cf_soldier_spawner.veteran_horde_radius ); )
	{
		if ( cf_soldier_spawner.IsValidEnemyTarget( common ) )
			count++;
		if ( count >= 30 )
			break;
	}

	// Hysteresis, so a horde hovering at the threshold does not flap the command.
	local active = ( "cf_soldier_vet_horde_active" in scope ) && scope.cf_soldier_vet_horde_active;
	if ( count >= cf_soldier_spawner.veteran_horde_threshold )
		active = true;
	else if ( count < cf_soldier_spawner.veteran_horde_threshold - 3 )
		active = false;
	scope.cf_soldier_vet_horde_active <- active;

	if ( !active )
	{
		cf_soldier_spawner.ReleaseVeteranHorde( soldier, scope );
		return false;
	}

	local current = ( "cf_soldier_vet_horde_target" in scope ) ? scope.cf_soldier_vet_horde_target : null;
	local until = ( "cf_soldier_vet_horde_until" in scope ) ? scope.cf_soldier_vet_horde_until : 0.0;
	if ( current != null && cf_soldier_spawner.IsValidEnemyTarget( current ) && now < until )
	{
		if ( cf_soldier_spawner.GetAimSolution( soldier, current ).point != null )
			scope.cf_soldier_vet_horde_until <- now + 1.2;
		return true;
	}

	// A fresh pick is spaced out so the target cannot churn.
	local lastCommand = ( "cf_soldier_vet_horde_cmd_time" in scope ) ? scope.cf_soldier_vet_horde_cmd_time : 0.0;
	if ( now - lastCommand < 0.4 )
		return false;

	cf_soldier_spawner.PurgeVeteranHordeClaims( now );
	local protecteeOrigin = protectee.GetOrigin();
	local ranked = [];
	for ( local common; common = Entities.FindByClassnameWithin( common, "infected", origin, 700.0 ); )
	{
		if ( !cf_soldier_spawner.IsValidEnemyTarget( common ) )
			continue;

		local index = common.GetEntityIndex();
		if ( index in cf_soldier_spawner.veteran_horde_claims
			&& cf_soldier_spawner.veteran_horde_claims[index].by != soldier.GetEntityIndex() )
			continue;

		local distance = ( common.GetOrigin() - protecteeOrigin ).Length();
		local entry = { entity = common, distance = distance };
		local inserted = false;
		for ( local i = 0; i < ranked.len(); i++ )
		{
			if ( distance < ranked[i].distance )
			{
				ranked.insert( i, entry );
				inserted = true;
				break;
			}
		}
		if ( !inserted )
			ranked.append( entry );
		if ( ranked.len() > 6 )
			ranked.remove( 6 );
	}

	foreach ( entry in ranked )
	{
		if ( cf_soldier_spawner.GetAimSolution( soldier, entry.entity ).point == null )
			continue;

		cf_soldier_spawner.veteran_horde_claims[ entry.entity.GetEntityIndex() ] <- {
			by = soldier.GetEntityIndex(),
			until = now + 1.5
		};
		scope.cf_soldier_vet_horde_target <- entry.entity;
		scope.cf_soldier_vet_horde_until <- now + 1.2;
		CommandABot( { cmd = DirectorScript.BOT_CMD_ATTACK, target = entry.entity, bot = soldier } );
		scope.cf_soldier_vet_horde_cmd <- entry.entity;
		scope.cf_soldier_vet_horde_cmd_time <- now;
		local lastLog = ( "cf_soldier_vet_horde_log_at" in scope ) ? scope.cf_soldier_vet_horde_log_at : -100.0;
		if ( now - lastLog >= cf_soldier_spawner.veteran_horde_log_interval )
		{
			scope.cf_soldier_vet_horde_log_at <- now;
			cf_soldier_spawner.DebugLog( "[VETERAN] horde: entIndex=" + soldier.GetEntityIndex()
				+ " commons=" + count + " target " + entry.distance.tointeger() + " units from the protected survivor" );
		}
		return true;
	}

	return false;
}
