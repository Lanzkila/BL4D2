//-----------------------------------------------------
// Finale Soldiers - help
//-----------------------------------------------------
// "help!" - a reinforcement call. A squad that was not on the map a moment ago
// arrives out of sight, falls in with the caller for a minute, then pulls out
// to where the survivors started the map and is gone.
//
// v1.8.6-exp6 replaced the original design (which pulled EXISTING soldiers off
// their posts) with soldiers created for the call. v1.8.6-exp7 changed what
// they do once they arrive: they FOLLOW the caller rather than holding a ring.
// A ring is a defensive position and this is an escort - a squad that moves
// with you is worth more than a squad standing where you were a minute ago,
// and native survivor AI already knows how to travel with a player, fight on
// the way, and pick them up.
//
// The illusion is the feature, and it is carried by four rules:
//
//   1. NOBODY SEES THEM ARRIVE. Spawn points are chosen out of every living
//      survivor's line of sight, then they walk in.
//   2. THEY ARE NOT YOURS. E does not take one, no order reaches one, they
//      never travel to the next chapter, and !cffollowstop leaves them alone.
//      Their whole job is one minute of help.
//   3. THEY WITHDRAW ON FOOT, back toward where the survivors started this map
//      - the opening saferoom on an ordinary chapter - and are removed there,
//      or as soon as they are far enough away that nobody can watch them go.
//   4. NOTHING KILLS THEM ON THE WAY OUT. The moment their window ends they
//      are made immortal, because a reinforcement cut down while withdrawing
//      leaves a body the player will try to defibrillate, and a squad that was
//      never theirs should not be able to cost them a defibrillator.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Per-caller cooldown, keyed by userid. Session-scoped: a map change reloads
// the script and clears it, which is correct - the fight it was throttling is
// over.
//
// REQUESTED 2026-08-27: the cooldown must not run while the squad is still out.
// It used to be stamped at the moment of the call, so most of help_cooldown was
// spent alongside the squad's own help_duration and the caller could call again
// almost as soon as the last man walked off. The clock now starts when the
// squad's job ENDS - the first withdrawal, or the last member leaving by any
// other route. Between the call and that moment the entry holds a worst-case
// value (arrive timeout + hold + cooldown) so the caller is never let through
// while their squad is still on the map; the real value replaces it as soon as
// the squad is done.
cf_soldier_spawner.help_cooldowns <- {};

// Squads whose cooldown clock has already been started, so a five-man squad
// withdrawing over several seconds does not restart it five times - and a
// straggler revived long after the rest have gone cannot restart it at all.
// Cleared with the squad in ForgetHelpGroupIfEmpty.
cf_soldier_spawner.help_cooldown_started <- {};

// The shared thinker that watches every reinforcement currently on the map.
// One entity for all of them, deliberately NOT a think added to each soldier:
// a soldier already carries CFSoldierGuardThink, an entity can only hold one
// think, and a second addon adding its own to our soldiers is a conflict this
// project has already been bitten by (see the Left 4 Bots 2 note in DEVLOG).
cf_soldier_spawner.help_thinker <- null;

// Reinforcements waiting to be created, and the roster snapshot that identifies
// them once they are. SpawnAtPosition is asynchronous and returns a bool, not
// an entity, so a reinforcement is recognised as "a soldier that was not on the
// roster when the call was made, standing on one of the arrival points that
// call reserved" - see AdoptNewReinforcements.
cf_soldier_spawner.help_spawn_queue <- [];
cf_soldier_spawner.help_known_entities <- {};
cf_soldier_spawner.help_queue_draining <- false;
cf_soldier_spawner.help_pending <- [];

// One call is one squad, and a squad leaves together.
//
// LIVE-REPORTED 2026-08-19 (v1.8.6-exp9): "sometimes the other 1 or 2 keeps
// following you longer then unfollows you". The window used to be per soldier,
// counted from the moment that soldier personally reached the caller - and they
// reach the caller at different times, because the spawn queue creates them
// seconds apart, they arrive from different hidden points, and one that stops
// to fight joins up late. Five soldiers ended up with five expiry times and the
// squad dribbled away one man at a time.
//
// The clock now belongs to the CALL, not to the soldier: the first man to join
// up starts it for everybody, and everybody withdraws on it. Keyed by a
// per-session call number that each reinforcement carries in its own scope.
cf_soldier_spawner.help_groups <- {};
cf_soldier_spawner.help_next_group <- 1;

// The checkpoint volumes reinforcements will not enter - see
// RefreshCheckpointVolumes.
cf_soldier_spawner.help_checkpoint_volumes <- [];
cf_soldier_spawner.help_checkpoint_scan_next <- 0.0;

// Tri-state for the path query used only by new reinforcement arrivals. A
// build can expose GetNavAreasInRadius but not every newer nav helper, so this
// is separate from defend_nav_available and degrades once, with one log, if
// NavAreaBuildPath is missing.
cf_soldier_spawner.help_nav_path_available <- null;

// When this squad's window ends, or 0.0 while nobody has joined up yet.
cf_soldier_spawner.GetHelpGroupExpiry <- function( groupKey )
{
	if ( groupKey == null || !( groupKey in cf_soldier_spawner.help_groups ) )
		return 0.0;
	return cf_soldier_spawner.help_groups[groupKey];
}

// Starts the squad's window. Only the first caller of this per squad has any
// effect - a second man joining up does not extend or restart it, or the last
// straggler would keep the whole squad out for another full minute.
cf_soldier_spawner.StartHelpGroupWindow <- function( groupKey, expiry )
{
	if ( groupKey == null )
		return;
	if ( ( groupKey in cf_soldier_spawner.help_groups )
		&& cf_soldier_spawner.help_groups[groupKey] > 0.0 )
		return;

	cf_soldier_spawner.help_groups[groupKey] <- expiry;
}

// Drops a squad's entry once its last member is gone, so the table does not
// accumulate one key per call for the whole map.
cf_soldier_spawner.ForgetHelpGroupIfEmpty <- function( groupKey )
{
	if ( groupKey == null || !( groupKey in cf_soldier_spawner.help_groups ) )
		return;

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_help_active" in scope ) || !scope.cf_soldier_help_active )
			continue;
		if ( ( "cf_soldier_help_group" in scope ) && scope.cf_soldier_help_group == groupKey )
			return;
	}

	delete cf_soldier_spawner.help_groups[groupKey];
	if ( groupKey in cf_soldier_spawner.help_cooldown_started )
		delete cf_soldier_spawner.help_cooldown_started[groupKey];
}

// Starts the caller's cooldown, counted from now. Once per squad: the first
// call wins and every later one is a no-op, so the clock measures time since
// the squad's job ended rather than time since the last man to leave.
cf_soldier_spawner.StartHelpCooldown <- function( groupKey, ownerUserId )
{
	if ( ownerUserId == null )
		return;
	if ( groupKey != null )
	{
		if ( groupKey in cf_soldier_spawner.help_cooldown_started )
			return;
		cf_soldier_spawner.help_cooldown_started[groupKey] <- true;
	}

	cf_soldier_spawner.help_cooldowns[ ownerUserId.tostring() ] <-
		Time() + cf_soldier_spawner.help_cooldown;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] squad " + groupKey
		+ " is done - caller=" + ownerUserId + " cooldown "
		+ cf_soldier_spawner.help_cooldown + "s starts now." );
}

// The same, but only once nothing of this squad is left on the map. Covers the
// squads that end without a withdrawal at all: every man killed, or a call that
// never put anybody on the map because the slot budget refused it.
cf_soldier_spawner.StartHelpCooldownIfSquadGone <- function( groupKey, ownerUserId )
{
	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_help_active" in scope ) || !scope.cf_soldier_help_active )
			continue;
		if ( ( "cf_soldier_help_group" in scope ) && scope.cf_soldier_help_group == groupKey )
			return;
	}

	cf_soldier_spawner.StartHelpCooldown( groupKey, ownerUserId );
}

//-----------------------------------------------------
// The saferoom is not for them
//-----------------------------------------------------
// REQUESTED 2026-08-22: reinforcements should not follow the survivors into the
// end saferoom - they should stay outside. They were never part of the map
// progression anyway, so a squad crowding into the checkpoint reads wrong: the
// people who came to help you are not evacuating with you.
//
// The volume is the chapter transition - info_changelevel, the entity the
// progression machinery in finale.nut already sweeps for its own reasons - so
// nothing has to be identified per map. Only that: v1.8.8-exp2 removed the
// entire-team trigger volumes this originally also used, because those are
// lifts, doors and mid-map events rather than the end of anything.
//
// Testing a point against one is not obvious, and the answer is already in this
// codebase: GetBoundingMins/GetBoundingMaxs do NOT exist in L4D2's VScript
// (confirmed live, see IsInsideTriggerBounds), and a brush entity's GetOrigin()
// is commonly (0,0,0), so neither the usual bounds call nor a proximity test
// works. What does work is reading m_Collision.m_vecMins/m_vecMaxs off the
// trigger and adding them to its origin, which is exactly what
// IsInsideTriggerBounds does for a player. This is that test for a bare point.
cf_soldier_spawner.IsPointInsideTrigger <- function( trigger, point, pad )
{
	try
	{
		local origin = trigger.GetOrigin();
		local mins = origin + NetProps.GetPropVector( trigger, "m_Collision.m_vecMins" );
		local maxs = origin + NetProps.GetPropVector( trigger, "m_Collision.m_vecMaxs" );
		return point.x >= mins.x - pad && point.x <= maxs.x + pad
			&& point.y >= mins.y - pad && point.y <= maxs.y + pad
			&& point.z >= mins.z - pad && point.z <= maxs.z + pad;
	}
	catch ( error ) {}

	return false;
}

// The checkpoint volumes on this map, rebuilt periodically rather than per
// query: the scan is a handful of entity sweeps and the answer only changes
// when the map does.
cf_soldier_spawner.RefreshCheckpointVolumes <- function( now )
{
	if ( now < cf_soldier_spawner.help_checkpoint_scan_next )
		return;

	cf_soldier_spawner.help_checkpoint_scan_next = now + cf_soldier_spawner.help_checkpoint_scan;
	cf_soldier_spawner.help_checkpoint_volumes = [];

	// SAFEROOMS ONLY - the chapter transition, and nothing else.
	//
	// v1.8.8-exp1 also took the entire-team trigger_multiple/trigger_once
	// volumes from the progression machinery, on the reasoning that a
	// reinforcement has no business riding your elevator either. Corrected by
	// request 2026-08-22: those gates are used by lifts, doors and mid-map
	// events all over a campaign, and breaking off at one is premature - the
	// squad still has a minute of work to do and the map is not over.
	//
	// A chapter transition is the one volume that genuinely means "the
	// survivors are leaving and the reinforcements are not". info_changelevel
	// is what L4D2 uses; trigger_changelevel is the stock Source name and is
	// swept as well, since a sweep for a classname the map does not contain
	// simply finds nothing.
	foreach ( classname in [ "info_changelevel", "trigger_changelevel" ] )
	{
		for ( local trigger; trigger = Entities.FindByClassname( trigger, classname ); )
		{
			if ( trigger != null && trigger.IsValid() )
				cf_soldier_spawner.help_checkpoint_volumes.append( trigger );
		}
	}
}

// Is this point inside a checkpoint volume?
cf_soldier_spawner.IsInsideCheckpoint <- function( point )
{
	if ( !cf_soldier_spawner.help_avoid_checkpoint )
		return false;

	foreach ( trigger in cf_soldier_spawner.help_checkpoint_volumes )
	{
		if ( trigger == null || !trigger.IsValid() )
			continue;
		if ( cf_soldier_spawner.IsPointInsideTrigger( trigger, point, cf_soldier_spawner.help_checkpoint_pad ) )
			return true;
	}

	return false;
}

//-----------------------------------------------------
// Lethal map volumes
//-----------------------------------------------------

// Active trigger_hurt brushes are never reinforcement approaches. The map may
// filter one to survivors, infected, or something custom; deliberately do not
// try to reverse that mapper-owned filter graph here. Rejecting an otherwise
// harmless hurt brush can shorten a squad, while accepting a survivor-filtered
// one kills a newly spawned team-2 bot before recovery can run.
cf_soldier_spawner.CollectActiveHelpHurtTriggers <- function()
{
	local triggers = [];

	for ( local trigger; trigger = Entities.FindByClassname( trigger, "trigger_hurt" ); )
	{
		if ( trigger == null || !trigger.IsValid() )
			continue;

		// m_bDisabled is not exposed consistently on every trigger build. A
		// missing prop is treated as enabled: spawn safety must fail closed.
		try
		{
			if ( NetProps.GetPropInt( trigger, "m_bDisabled" ) != 0 )
				continue;
		}
		catch ( error ) {}

		triggers.append( trigger );
	}

	return triggers;
}

cf_soldier_spawner.IsHelpPointClearOfHurtTriggers <- function( point, triggers )
{
	foreach ( trigger in triggers )
	{
		if ( trigger == null || !trigger.IsValid() )
			continue;
		if ( cf_soldier_spawner.IsPointInsideTrigger( trigger, point,
			cf_soldier_spawner.help_hurt_trigger_pad ) )
			return false;
	}

	return true;
}

//-----------------------------------------------------
// Reachable survivor approaches
//-----------------------------------------------------

// Build once per help call, then reuse the caller's area for every candidate.
// [ENGINE/SOURCE] This exact call shape is the current L4D2 VScript binding and
// is also the form used by the installed Left4DHooks VScript wrapper.
cf_soldier_spawner.BuildHelpReachabilityContext <- function( anchor, radius )
{
	local context = {
		anchor = anchor,
		anchorArea = null,
		maxPathLength = radius * cf_soldier_spawner.help_nav_path_factor,
		fallback = false
	};

	if ( cf_soldier_spawner.help_nav_path_available == false )
	{
		context.fallback = true;
		return context;
	}

	try
	{
		context.anchorArea = NavMesh.GetNearestNavArea( anchor,
			cf_soldier_spawner.help_nav_area_search, false, true );
		cf_soldier_spawner.help_nav_path_available = true;
	}
	catch ( error )
	{
		cf_soldier_spawner.help_nav_path_available = false;
		context.fallback = true;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] nav path query is unavailable"
			+ " - arrival safety is using the same-floor fallback for this session." );
	}

	return context;
}

cf_soldier_spawner.IsHelpPointReachable <- function( point, context )
{
	if ( context == null )
		return false;

	if ( context.fallback )
		return fabs( point.z - context.anchor.z )
			<= cf_soldier_spawner.help_nav_fallback_z_span;

	if ( context.anchorArea == null )
		return false;

	try
	{
		local goalArea = NavMesh.GetNearestNavArea( point,
			cf_soldier_spawner.help_nav_area_search, false, true );
		if ( goalArea == null )
			return false;

		// Direction matters on one-way drops: prove that a bot at the candidate
		// can travel to the caller, not merely that the caller could reach it.
		return NavMesh.NavAreaBuildPath( goalArea, context.anchorArea, context.anchor,
			context.maxPathLength, 2, false );
	}
	catch ( error )
	{
		if ( cf_soldier_spawner.help_nav_path_available != false )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] NavAreaBuildPath failed"
				+ " - arrival safety is using the same-floor fallback for this session." );
		}
		cf_soldier_spawner.help_nav_path_available = false;
		context.fallback = true;
		return fabs( point.z - context.anchor.z )
			<= cf_soldier_spawner.help_nav_fallback_z_span;
	}
}

//-----------------------------------------------------
// Out of sight
//-----------------------------------------------------

// Can any living survivor see this point right now?
//
// TRACE_MASK_SHOT from each survivor's eye to chest height at the point, the
// same mask the combat code uses for "can this soldier hit that". A trace that
// reaches means somebody would watch a man appear out of nothing there.
//
// Deliberately NOT a view-cone test. Whether the point is behind the player's
// back this instant is worthless: they turn around. Real occlusion - a wall, a
// container, a corner - still hides the arrival a second later.
cf_soldier_spawner.IsHiddenFromSurvivors <- function( point )
{
	local chest = point + Vector( 0, 0, cf_soldier_spawner.defend_sample_height );

	for ( local survivor; survivor = Entities.FindByClassname( survivor, "player" ); )
	{
		if ( !survivor.IsValid() || !survivor.IsSurvivor() )
			continue;
		if ( survivor.IsDead() || survivor.IsDying() )
			continue;

		// LIVE-EVIDENCE 2026-08-19: every withdrawal ended `reachedHome=true`
		// with `hidden=false`, even at travelled=5598 and farAway=true - a
		// sightline no player had. Our own soldiers are IsSurvivor() too, so a
		// squad of five withdrawing together could always see EACH OTHER, and
		// any posted soldier with a sightline counted as well. `hidden` was
		// therefore false permanently, the out-of-sight exit could never fire,
		// and every reinforcement trekked the whole way to the map start.
		//
		// Only a real survivor can blow the illusion. A soldier watching
		// another soldier leave is not somebody noticing anything.
		if ( cf_soldier_spawner.IsSpawnedSoldier( survivor ) )
			continue;

		local trace =
		{
			start = survivor.EyePosition(),
			end = chest,
			mask = 1174421507, // TRACE_MASK_SHOT
			ignore = survivor
		};
		TraceLine( trace );

		if ( !cf_soldier_spawner.TraceStoppedOnSomething( trace ) )
			return false;
	}

	return true;
}

// Standable positions around `anchor` that nobody can see.
//
// Candidates come from the same nav-mesh-or-traced-ring search the defend order
// uses, so this inherits its map-independence: where the nav mesh answers,
// arrivals can come from a stairwell, a side room or a rooftop without this
// addon knowing anything about the map.
//
// The legacy 1,000-unit search excludes the first 400 units around the caller.
// Keeping that fixed when a configured radius is only 500 leaves a 100-unit
// annulus; live testing found only 2-5 of 6 requested positions despite dozens
// of nav areas inside the radius. Preserve the old exclusion at ordinary and
// large radii, but give a small radius half of its area back to the hidden-point
// search. Occlusion, grounding, checkpoint and spacing checks still apply.
cf_soldier_spawner.GetHelpSpawnMinDistance <- function( radius )
{
	local scaled = radius * 0.5;
	return ( scaled < cf_soldier_spawner.help_spawn_min )
		? scaled : cf_soldier_spawner.help_spawn_min;
}

// Tanks that the real survivor team cannot see yet. A help soldier is a real
// survivor bot too; placing one beside a staged Tank can reveal or engage it
// before the team reaches that encounter. Tanks already visible to a real
// survivor are omitted because the call is then joining an encounter already
// in progress rather than starting one from behind the map.
cf_soldier_spawner.CollectHiddenHelpTanks <- function()
{
	local origins = [];

	for ( local tank; tank = Entities.FindByClassname( tank, "player" ); )
	{
		if ( tank == null || !tank.IsValid() || tank.IsDead() || tank.IsDying() )
			continue;

		try
		{
			if ( NetProps.GetPropInt( tank, "m_iTeamNum" ) != 3
				|| NetProps.GetPropInt( tank, "m_zombieClass" ) != 8 )
				continue;
		}
		catch ( error )
		{
			continue;
		}

		if ( cf_soldier_spawner.IsHiddenFromSurvivors( tank.GetOrigin() ) )
			origins.append( tank.GetOrigin() );
	}

	return origins;
}

cf_soldier_spawner.IsHelpPointClearOfTanks <- function( point, tankOrigins )
{
	local clearanceSqr = cf_soldier_spawner.help_tank_spawn_clearance
		* cf_soldier_spawner.help_tank_spawn_clearance;

	foreach ( origin in tankOrigins )
	{
		if ( ( point - origin ).LengthSqr() < clearanceSqr )
			return false;
	}

	return true;
}

cf_soldier_spawner.FindHiddenSpots <- function( anchor, radius, wanted, minDistance,
	maxRise = null, preferFar = false, avoidHiddenTanks = false,
	avoidHurtTriggers = false, requireReachable = false, exhaustive = false )
{
	local raw = cf_soldier_spawner.CollectDefendNavPoints( anchor, radius );
	local fromNav = ( raw != null && raw.len() > 0 );
	if ( !fromNav )
		raw = cf_soldier_spawner.CollectDefendRingPoints( anchor, radius );

	local searchDown = fromNav ? 128 : 512;
	local minSqr = minDistance * minDistance;
	local tankOrigins = avoidHiddenTanks
		? cf_soldier_spawner.CollectHiddenHelpTanks() : [];
	local hurtTriggers = avoidHurtTriggers
		? cf_soldier_spawner.CollectActiveHelpHurtTriggers() : [];
	local reachability = requireReachable
		? cf_soldier_spawner.BuildHelpReachabilityContext( anchor, radius ) : null;

	// A help call is infrequent and needs the whole configured radius: scan
	// every nav area until the squad is full. Withdrawal searches run from the
	// thinker and retain the established bounded sample.
	local searchPoints = exhaustive
		? raw : cf_soldier_spawner.ThinDefendCandidates( raw, cf_soldier_spawner.defend_candidate_cap );

	// Sort before the expensive traces/path builds so the scan can stop as soon
	// as it has the nearest (or farthest, for withdrawal) valid spaced set.
	if ( searchPoints.len() > 1 )
	{
		searchPoints.sort( function ( a, b )
		{
			local aSqr = ( a - anchor ).LengthSqr();
			local bSqr = ( b - anchor ).LengthSqr();
			if ( aSqr < bSqr )
				return preferFar ? 1 : -1;
			if ( aSqr > bSqr )
				return preferFar ? -1 : 1;
			return 0;
		} );
	}

	local found = [];
	foreach ( point in searchPoints )
	{
		if ( found.len() >= wanted )
			break;

		if ( ( point - anchor ).LengthSqr() < minSqr )
			continue;

		// LIVE-EVIDENCE 2026-08-19: a withdrawal was sent to a hidden point 300
		// units ABOVE the soldier, which it could not path to at all. It walked
		// at it for minutes, oscillating between 320 and 860 units away, never
		// stalling long enough for the walk-back teleport and never arriving.
		// A caller that needs somewhere walkable passes a height limit.
		if ( maxRise != null && fabs( point.z - anchor.z ) > maxRise )
			continue;

		local grounded = cf_soldier_spawner.GroundDefendCandidate( point, searchDown );
		if ( grounded == null )
			continue;
		if ( !cf_soldier_spawner.IsHiddenFromSurvivors( grounded ) )
			continue;
		// Never arrive from, or hide in, the saferoom.
		if ( cf_soldier_spawner.IsInsideCheckpoint( grounded ) )
			continue;
		if ( avoidHiddenTanks
			&& !cf_soldier_spawner.IsHelpPointClearOfTanks( grounded, tankOrigins ) )
			continue;
		if ( avoidHurtTriggers
			&& !cf_soldier_spawner.IsHelpPointClearOfHurtTriggers( grounded, hurtTriggers ) )
			continue;
		if ( requireReachable
			&& !cf_soldier_spawner.IsHelpPointReachable( grounded, reachability ) )
			continue;

		// Two reinforcements materialising in the same doorway is as bad as one
		// materialising in view.
		local clear = true;
		foreach ( already in found )
		{
			if ( ( grounded - already ).LengthSqr()
				< ( cf_soldier_spawner.help_spawn_spacing * cf_soldier_spawner.help_spawn_spacing ) )
			{
				clear = false;
				break;
			}
		}
		if ( clear )
			found.append( grounded );
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] hidden search: source=" + ( fromNav ? "nav" : "ring" )
		+ " radius=" + radius + " min=" + minDistance + " wanted=" + wanted + " found=" + found.len()
		+ ( avoidHiddenTanks ? " hiddenTanks=" + tankOrigins.len() : "" )
		+ ( avoidHurtTriggers ? " hurtTriggers=" + hurtTriggers.len() : "" )
		+ ( requireReachable ? " reachable=true" : "" )
		+ ( exhaustive ? " exhaustive=true" : "" )
		+ ( preferFar ? " (farthest first)" : "" ) );
	return found;
}

//-----------------------------------------------------
// Creating the squad
//-----------------------------------------------------

// Every soldier entity index currently on the roster. Taken before a call is
// queued so the reinforcements it creates can be told apart from everything
// else afterwards.
cf_soldier_spawner.SnapshotSoldierRoster <- function()
{
	local known = {};
	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier != null && soldier.IsValid() )
			known[ soldier.GetEntityIndex().tostring() ] <- true;
	}
	return known;
}

// Drains the spawn queue one soldier at a time.
//
// One at a time is not a choice: cf_soldier_spawner.spawn_busy serialises
// soldier creation, and a second SpawnAtPosition while the first is still
// running is refused outright. This is the same EntFire-retry drain
// cf_autospawn.ProcessSpawnQueue uses to place a whole marked layout.
//
// The re-entry guard matters as much as the retry: an uncaught error in a
// self-rescheduling EntFire loop kills the loop permanently, and two loops
// running at once would fight over the same queue.
cf_soldier_spawner.CancelPendingHelpRequests <- function()
{
	cf_soldier_spawner.help_spawn_queue = [];
	cf_soldier_spawner.help_pending = [];
	cf_soldier_spawner.help_known_entities = {};
	cf_soldier_spawner.help_queue_draining = false;
}

cf_soldier_spawner.DrainHelpSpawnQueue <- function()
{
	// A delayed EntFire from a call made just before a round boundary must not
	// submit another survivor request during the restart. round_active starts
	// false after every script reload and is lowered by every known end event.
	if ( !cf_soldier_spawner.round_active )
	{
		cf_soldier_spawner.CancelPendingHelpRequests();
		return;
	}

	if ( cf_soldier_spawner.help_spawn_queue.len() == 0 )
	{
		cf_soldier_spawner.help_queue_draining = false;
		return;
	}

	if ( cf_soldier_spawner.spawn_busy )
	{
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.DrainHelpSpawnQueue()", 0.25 );
		return;
	}

	local request = cf_soldier_spawner.help_spawn_queue[0];
	cf_soldier_spawner.help_spawn_queue.remove( 0 );

	local owner = GetPlayerFromUserID( request.ownerUserId );
	if ( owner == null || !owner.IsValid() )
	{
		// That caller left mid-arrival, so their remaining arrivals are
		// pointless - but the queue is shared, and a second player's call may
		// be sitting behind theirs.
		//
		// STATIC AUDIT 2026-08-19: this used to clear the whole queue, which
		// silently cancelled somebody else's reinforcements because a different
		// player disconnected. Only this caller's requests are dropped now, and
		// the drain continues for whatever is left.
		for ( local i = cf_soldier_spawner.help_spawn_queue.len() - 1; i >= 0; i-- )
		{
			if ( cf_soldier_spawner.help_spawn_queue[i].ownerUserId == request.ownerUserId )
				cf_soldier_spawner.help_spawn_queue.remove( i );
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] caller " + request.ownerUserId
			+ " is gone - dropped their remaining arrivals, "
			+ cf_soldier_spawner.help_spawn_queue.len() + " still queued." );
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.DrainHelpSpawnQueue()", 0.35 );
		return;
	}

	// suppressSpawnVoice: a reinforcement announcing itself from behind a wall
	// before anybody has seen it defeats the whole arrival.
	local spawned = cf_soldier_spawner.SpawnAtPosition( request.soldierType, request.origin,
		request.angles, owner, "manual", null, false, false, false, null, true );

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] spawn at " + request.origin
		+ " accepted=" + spawned + " remaining=" + cf_soldier_spawner.help_spawn_queue.len() );

	EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.DrainHelpSpawnQueue()", 0.35 );
}

// Any soldier on the roster that was not there when the call was made, and is
// standing on one of that call's arrival points, is a reinforcement. Tag it and
// put it on the caller.
//
// Following is the whole behaviour: ToggleSoldierFollow hands the soldier to
// native survivor AI (team 2 + BOT_CMD_RESET), which already knows how to
// travel with a player, fight on the way and pick them up. Nothing here steers
// it, and the walk in from its hidden arrival point is native pathing rather
// than a move order - which also means it never goes through the walk-back
// state machine on the way in.
//
// Runs from the help thinker rather than from the spawn itself because soldier
// setup is asynchronous - the entity exists before its scope is finished.
cf_soldier_spawner.AdoptNewReinforcements <- function()
{
	if ( cf_soldier_spawner.help_pending.len() == 0 )
		return;

	local pending = cf_soldier_spawner.help_pending[0];
	local owner = GetPlayerFromUserID( pending.ownerUserId );

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;

		local key = soldier.GetEntityIndex().tostring();
		if ( key in cf_soldier_spawner.help_known_entities )
			continue;

		cf_soldier_spawner.help_known_entities[key] <- true;

		if ( pending.arrivals.len() == 0 )
			continue;

		// "New since the call" is not enough on its own: a soldier the player
		// spawns by hand while reinforcements are walking in is also new, and
		// adopting it would quietly delete their soldier a minute later. A
		// reinforcement is also standing on one of the arrival points this call
		// reserved, so that is what actually identifies it.
		local matched = -1;
		local bestSqr = cf_soldier_spawner.help_adopt_radius * cf_soldier_spawner.help_adopt_radius;
		local origin = soldier.GetOrigin();
		foreach ( index, arrival in pending.arrivals )
		{
			local distanceSqr = ( origin - arrival ).LengthSqr();
			if ( distanceSqr <= bestSqr )
			{
				bestSqr = distanceSqr;
				matched = index;
			}
		}

		if ( matched < 0 )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] a new soldier appeared that is not"
				+ " one of ours (entIndex=" + soldier.GetEntityIndex() + ") - left alone." );
			continue;
		}

		pending.arrivals.remove( matched );

		local scope = soldier.GetScriptScope();
		// Tagged BEFORE the follow toggle: that toggle refreshes the cross-map
		// carryover record, which must already know this soldier never travels.
		scope["cf_soldier_help_temp"] <- true;
		scope["cf_soldier_help_active"] <- true;
		scope["cf_soldier_help_owner"] <- pending.ownerUserId;
		scope["cf_soldier_help_group"] <- pending.groupKey;
		scope["cf_soldier_help_called"] <- Time();
		scope["cf_soldier_help_leaving"] <- false;
		// A reinforcement dies outright rather than going down - see
		// ApplyInstantDeathOnIncap. Stamped here, on the one path that decides a
		// soldier IS a reinforcement, and nowhere else: a soldier the player
		// spawned and posted themselves keeps the ordinary survivor rules, so it
		// can still be picked up off the floor. Applied BEFORE the follow toggle
		// below, which is what makes this soldier damageable team 2 in the first
		// place.
		cf_soldier_spawner.ApplyInstantDeathOnIncap( soldier );

		if ( owner != null && owner.IsValid() )
		{
			cf_soldier_spawner.ToggleSoldierFollow( soldier, owner, false );
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] reinforcement entIndex="
				+ soldier.GetEntityIndex() + " is moving in on the caller." );
		}
	}

	// Finished, or old enough that the spawns it was waiting for are never
	// coming (refused by the slot budget, or the caller left).
	if ( pending.arrivals.len() == 0
		|| ( Time() - pending.created ) >= cf_soldier_spawner.help_pending_timeout )
	{
		// If the spawns never came - refused by the slot budget - there is no
		// squad to end, and nothing else would ever replace the worst-case
		// hold stamped at call time.
		cf_soldier_spawner.StartHelpCooldownIfSquadGone( pending.groupKey, pending.ownerUserId );
		cf_soldier_spawner.help_pending.remove( 0 );
	}
}

// A help squad belongs to the original caller for cooldown and group-lifetime
// purposes, but it still has useful work to do if that caller dies. Pick one
// ordinary survivor for the whole squad to fall in with so six reinforcements
// do not split across six independently-nearest targets.
//
// Humans are preferred over survivor bots, matching the player's expectation
// that a called squad stays with the remaining players. Within each group an
// on-foot survivor is preferred over somebody incapacitated or hanging, while
// a downed survivor remains eligible when nobody better exists so the soldiers
// can stay and attempt the native survivor-AI rescue.
cf_soldier_spawner.FindHelpReplacementLeader <- function()
{
	local best = null;
	local bestScore = 999;
	local bestIndex = 99999;

	for ( local candidate; candidate = Entities.FindByClassname( candidate, "player" ); )
	{
		if ( candidate == null || !candidate.IsValid() || !candidate.IsSurvivor() )
			continue;
		if ( candidate.IsDead() || candidate.IsDying() )
			continue;
		if ( cf_soldier_spawner.IsSpawnedSoldier( candidate ) )
			continue;

		local score = IsPlayerABot( candidate ) ? 2 : 0;
		if ( candidate.IsIncapacitated() || candidate.IsHangingFromLedge() )
			score++;

		local index = candidate.GetEntityIndex();
		if ( best == null || score < bestScore || ( score == bestScore && index < bestIndex ) )
		{
			best = candidate;
			bestScore = score;
			bestIndex = index;
		}
	}

	return best;
}

// The movement target is deliberately separate from cf_soldier_help_owner.
// The latter is the immutable caller identity used by the squad key and
// cooldown; this one may temporarily point at a replacement survivor.
cf_soldier_spawner.GetHelpFollowLeader <- function( scope )
{
	if ( scope == null || !( "cf_soldier_follow_owner" in scope ) )
		return null;

	local leader = GetPlayerFromUserID( scope["cf_soldier_follow_owner"] );
	if ( leader == null || !leader.IsValid() || !leader.IsSurvivor() )
		return null;
	if ( leader.IsDead() || leader.IsDying() || cf_soldier_spawner.IsSpawnedSoldier( leader ) )
		return null;
	return leader;
}

// Keeps an active reinforcement attached to a living ordinary survivor.
// Called from both lifecycle polling and the fast follower-owner-loss branch:
// the former notices a revived original caller and returns the squad, while the
// latter prevents the ordinary auto-release path from parking it on the spot.
//
// Returns true when this was an active help soldier and the owner-loss case was
// handled. No group window is changed here; a transfer inherits the call's
// existing expiry and keeps cf_soldier_help_owner unchanged for cooldowns.
cf_soldier_spawner.MaintainHelpFollowTarget <- function( soldier, scope )
{
	if ( soldier == null || !soldier.IsValid() || scope == null )
		return false;
	if ( !( "cf_soldier_help_active" in scope ) || !scope.cf_soldier_help_active )
		return false;
	if ( ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving )
		return true;

	local originalUserId = ( "cf_soldier_help_owner" in scope )
		? scope["cf_soldier_help_owner"] : -1;
	local original = GetPlayerFromUserID( originalUserId );
	local leader = null;
	if ( original != null && original.IsValid() && original.IsSurvivor()
		&& !original.IsDead() && !original.IsDying()
		&& !cf_soldier_spawner.IsSpawnedSoldier( original ) )
	{
		leader = original;
	}
	else
	{
		leader = cf_soldier_spawner.FindHelpReplacementLeader();
	}

	// Nobody on the real survivor team remains alive. The squad has no mission
	// to inherit, so its withdrawal begins now instead of waiting out the help
	// window while standing beside its dead caller.
	if ( leader == null )
	{
		if ( !soldier.IsIncapacitated() && !soldier.IsHangingFromLedge() )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex="
				+ soldier.GetEntityIndex() + " has no living ordinary survivor to support - withdrawing now." );
			cf_soldier_spawner.BeginHelpWithdrawal( soldier, scope );
		}
		return true;
	}

	local leaderUserId = leader.GetPlayerUserId();
	local currentlyFollowing = ( "cf_soldier_following" in scope ) && scope.cf_soldier_following;
	local currentUserId = ( "cf_soldier_follow_owner" in scope ) ? scope["cf_soldier_follow_owner"] : -1;
	if ( currentlyFollowing && currentUserId == leaderUserId )
		return true;

	if ( !currentlyFollowing )
	{
		cf_soldier_spawner.ToggleSoldierFollow( soldier, leader, false );
	}
	else
	{
		// Native survivor AI follows the survivor group rather than one entity,
		// but this userid drives join checks and stuck recovery. Reset once on
		// the transition so native navigation immediately re-evaluates the living
		// group instead of carrying stale intent from the dead caller.
		scope["cf_soldier_follow_owner"] <- leaderUserId;
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		NetProps.SetPropInt( soldier, "m_iTeamNum", 2 );
		NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 2 );
		cf_soldier_spawner.SyncManaCatInventory( soldier );
		NetProps.SetPropInt( soldier, "m_MoveType", 2 );
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
		+ ( leaderUserId == originalUserId ? " returned to its revived caller userid="
			: " transferred from its unavailable caller to survivor userid=" )
		+ leaderUserId + "; original caller remains userid=" + originalUserId + "." );
	return true;
}

// Is this soldier standing on something that carries it - a lift, an elevator,
// a moving platform?
//
// REQUESTED 2026-08-22: "when the helper soldier gets in with the lift and it
// takes longer time then hits timeout, then just let them wait until they can
// walk and despawn again."
//
// A reinforcement being carried cannot walk away, and a soldier that vanishes
// out of a moving lift in front of the survivors is exactly what this feature
// exists to avoid. The clocks still run - the timeout is not the problem - but
// the REMOVAL waits until the soldier is back on its feet, and then it walks to
// cover and goes from there.
//
// m_hGroundEntity is what it is standing on. Worldspawn is the map itself;
// anything whose classname begins with func_ is a brush entity that can carry a
// player - an elevator, a moving platform, a train, a lift floor. That prefix
// test is deliberately narrow: a prop_physics or a car would also be a
// non-world ground entity, and freezing a withdrawal because a soldier stepped
// onto a parked car is the opposite of what this is for.
cf_soldier_spawner.IsRidingPlatform <- function( soldier )
{
	try
	{
		local ground = NetProps.GetPropEntity( soldier, "m_hGroundEntity" );
		if ( ground == null || !ground.IsValid() )
			return false;

		local classname = ground.GetClassname();
		return classname.len() > 5 && classname.slice( 0, 5 ) == "func_";
	}
	catch ( error ) {}

	return false;
}

//-----------------------------------------------------
// Leaving
//-----------------------------------------------------

// The window is over: the reinforcement stops following, becomes immortal, and
// starts walking back to where the survivors began the map.
//
// Immortal REGARDLESS of mortal mode, and that is the point of doing it here.
// A reinforcement cut down on the way out leaves a body the player will try to
// defibrillate, and a squad that was never theirs should not be able to cost
// them a defibrillator or a rescue. Once it is withdrawing it is finished being
// part of the fight.
//
// Ordering matters. ToggleSoldierFollow's stop path re-derives the mortal state
// from the global setting and re-teams the soldier, so the immortal state and
// the team-4 handover are applied AFTER it - and the move order is issued last,
// because a BOT_CMD_RESET after a move order would cancel the move.
cf_soldier_spawner.BeginHelpWithdrawal <- function( soldier, scope )
{
	// Use the survivor the squad was most recently supporting for its break-off
	// direction. Cooldown ownership below still uses the immutable original
	// caller userid.
	local owner = cf_soldier_spawner.GetHelpFollowLeader( scope );
	if ( owner == null && ( "cf_soldier_help_owner" in scope ) )
		owner = GetPlayerFromUserID( scope["cf_soldier_help_owner"] );

	scope["cf_soldier_help_leaving"] <- true;
	scope["cf_soldier_help_leave_started"] <- Time();

	// The squad's job is over the moment it breaks off - whether the hold ran
	// out or a checkpoint ended it early - so this is where the caller's
	// cooldown begins. The walk out is not part of the help.
	cf_soldier_spawner.StartHelpCooldown(
		( "cf_soldier_help_group" in scope ) ? scope["cf_soldier_help_group"] : null,
		( "cf_soldier_help_owner" in scope ) ? scope["cf_soldier_help_owner"] : null );

	// Hand back anything picked up HERE, at the moment of breaking off, rather
	// than wherever the squad happens to vanish.
	//
	// By request, and it is the better place for it: this spot is beside the
	// player, in the fight they were called to, and they watched it land. The
	// despawn happens somewhere deliberately out of sight and possibly most of
	// a map away, which is the worst place to leave a first aid kit somebody
	// is owed.
	cf_soldier_spawner.ReturnHelpSoldierItems( soldier, scope );

	if ( ( "cf_soldier_following" in scope ) && scope.cf_soldier_following )
		cf_soldier_spawner.ToggleSoldierFollow( soldier, owner, false );

	cf_soldier_spawner.ResolveMortalStateForSoldier( soldier, scope, false );
	NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
	NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );
	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
	cf_soldier_spawner.ApplySoldierGlow( soldier );

	// Somewhere out of sight, as far off as the search can find - NOT the place
	// the survivors started the map.
	//
	// LIVE-REPORTED 2026-08-22: "there are some maps where they are just pacing,
	// even if we are far away from them - they are just there pacing", and the
	// log agrees: a whole squad was sent to the map start at (-9880, 12240, 73)
	// and not one of them ever logged a finish. Walking the length of a chapter
	// is a long time to be exposed to every way a route can fail - a door that
	// shut behind the players, a lift, a one-way drop, a nav seam - and none of
	// those failures look like anything except a soldier pacing.
	//
	// The saferoom was always scenery rather than mechanism. What the withdrawal
	// actually needs is somewhere the player cannot see, and the map start is a
	// far more expensive way of arriving at that than simply looking for cover.
	local hidden = cf_soldier_spawner.FindHiddenSpots( soldier.GetOrigin(),
		cf_soldier_spawner.help_exit_search_radius, cf_soldier_spawner.help_exit_search_wanted,
		cf_soldier_spawner.help_exit_search_min, cf_soldier_spawner.help_exit_rise, true );
	local home = ( hidden.len() > 0 ) ? hidden[0] : null;

	// Last resort: walk directly AWAY from the caller.
	//
	// STATIC AUDIT 2026-08-19: with no map start captured and no hidden spot
	// found - a small map, a tight room, no queryable nav mesh - `home` stayed
	// null, no move order was ever issued, and the soldier simply stood where
	// it broke off. It could not reach a destination it did not have, the
	// out-of-sight exit needs 5000 units it was never going to cover standing
	// still, and the progress watchdog measured progress toward nothing. It was
	// immortal and stationary beside the player until the 240s backstop.
	//
	// A direction away from the caller always exists, so this always produces
	// something to walk at, and walking away is the whole point of a withdrawal.
	if ( home == null && owner != null && owner.IsValid() )
	{
		local origin = soldier.GetOrigin();
		local dx = origin.x - owner.GetOrigin().x;
		local dy = origin.y - owner.GetOrigin().y;
		local length = sqrt( dx * dx + dy * dy );
		if ( length < 1.0 )
		{
			// Standing on the caller: any direction will do.
			dx = 1.0;
			dy = 0.0;
			length = 1.0;
		}

		local step = cf_soldier_spawner.help_exit_walk_away / length;
		home = cf_soldier_spawner.GroundSpawnPoint(
			Vector( origin.x + dx * step, origin.y + dy * step, origin.z ), 256 );
		if ( home != null )
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
				+ " has nowhere to withdraw to - walking away from the caller instead." );
	}

	scope["cf_soldier_help_home"] <- home;
	// Whether the move order actually took. SendSoldierToPoint refuses a
	// soldier that is incapacitated or hanging, so this can be false even
	// though the withdrawal has begun - and something has to re-issue it once
	// the soldier is back on its feet.
	scope["cf_soldier_help_order_issued"] <- false;
	// Progress watchdog: a withdrawal that stops getting closer is over,
	// whether or not the soldier is technically still walking. See HelpThink.
	scope["cf_soldier_help_best_sqr"] <- ( home != null )
		? ( soldier.GetOrigin() - home ).LengthSqr() : 0.0;
	scope["cf_soldier_help_progress_time"] <- Time();
	// Where the withdrawal began, so "have they actually gone anywhere yet" is
	// answerable - see the departure gate in HelpThink.
	scope["cf_soldier_help_leave_origin"] <- soldier.GetOrigin();

	if ( home != null )
	{
		scope["cf_soldier_help_order_issued"] <-
			cf_soldier_spawner.SendSoldierToPoint( soldier, owner, home, false );

		// A withdrawal MARCHES. cf_soldier_walkin_pending, which
		// SendSoldierToPoint sets, is what tells the guard think to skip its
		// combat pause.
		//
		// v1.8.6-exp18 cleared this flag so a withdrawing soldier would stop and
		// fight like a soldier holding a post. LIVE-REPORTED 2026-08-22, that is
		// worse: "they are stationary when firing, and when the horde is
		// consistently spawning they will not stop until they can freely move -
		// they just got stuck there". A stop-and-fight rule has no answer to an
		// endless stream, because the condition to resume never arrives. Even
		// being immortal did not help - it only meant they stood there forever
		// instead of dying.
		//
		// So the flag stays set and the soldier keeps walking, and the fighting
		// is done WHILE moving instead - see UpdateHelpWithdrawalCombat, which
		// shares go/defend's moving aim, real weapon input and shove pulses.
		scope["cf_soldier_walkin_pending"] <- true;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
		+ " withdrawing to " + home + " (immortal from here)." );
}

// Removes a reinforcement from the map.
//
// CleanupSoldier is the removal path with this addon's entire crash history
// baked into it - team-4 conversion, weapon destruction, revive-link unlink,
// teleport and delayed kill, plus refusals for adopted, spectator-benched and
// human-controlled entities. Nothing here reimplements any of that.
// Puts anything a reinforcement is carrying back on the map before it is
// removed.
//
// LIVE-EVIDENCE 2026-08-19: reinforcements were still picking weapons up after
// the errand gate went in, and the console log says why - Left 4 Bots 2 is
// running, with pickups_wep_always 1, pickups_scan_radius 400 and
// pickups_pick_range 90. A reinforcement is a real team-2 survivor bot (that is
// what lets it follow), so L4B2 adopts it and runs its own pickup logic on it.
// Our errand gate closes OUR layer and cannot close anyone else's.
//
// Fighting another addon for control of the same bot every tick is the class of
// conflict this project has already lost once (see the Left 4 Bots 2 note
// earlier in DEVLOG). So the pickup is left alone and the DESPAWN is made
// non-destructive instead: CleanupSoldier kills all five inventory slots, and
// anything that came off the map goes back onto it first.
//
// The soldier's own issued weapon is deliberately NOT returned - it was created
// for the soldier and leaves with it, which is what every other removal path in
// this addon already does. Only things it did not arrive with are put back.
//
// [UNVERIFIED] Spawning a weapon entity by classname is standard practice for
// L4D2 VScript but this addon has never done it before, so every spawn is
// wrapped and logged. A failure costs nothing that was not already about to be
// destroyed.
cf_soldier_spawner.ReturnHelpSoldierItems <- function( soldier, scope )
{
	if ( !cf_soldier_spawner.help_return_items )
		return;

	// HELPER SOLDIERS ONLY, checked here as well as by the call sites.
	//
	// Both callers are already reachable only for a reinforcement - one is the
	// withdrawal, the other the removal that follows it, and both are driven by
	// HelpThink walking soldiers that carry cf_soldier_help_active. This guard
	// is the belt to that braces: an ordinary follower, a marked AutoSpawn
	// soldier or a manual spawn must never have its weapon duplicated onto the
	// floor, and a future caller added in the wrong place must fail closed
	// rather than quietly littering the map with copies of soldier weapons.
	if ( soldier == null || !soldier.IsValid() || scope == null )
		return;
	if ( !( "cf_soldier_help_temp" in scope ) || !scope.cf_soldier_help_temp )
		return;

	local issued = ( "cf_soldier_weapon_entity" in scope ) ? scope["cf_soldier_weapon_entity"] : null;
	local origin = soldier.GetOrigin() + Vector( 0, 0, 8 );
	local angles = QAngle( 0, 0, 0 );
	local returned = 0;

	for ( local slot = 0; slot < 5; slot++ )
	{
		local held = NetProps.GetPropEntityArray( soldier, "m_hMyWeapons", slot );
		if ( held == null || !held.IsValid() )
			continue;
		if ( issued != null && issued.IsValid() && held == issued )
			continue;

		local classname = held.GetClassname();
		// A pistol is issued too, and a soldier that lost its primary is handed
		// one by the disarm recovery - neither came off the map.
		if ( classname == "weapon_pistol" || classname == "weapon_pistol_magnum" )
			continue;

		try
		{
			local dropped = SpawnEntityFromTable( classname, { origin = origin, angles = angles } );
			if ( dropped != null && dropped.IsValid() )
			{
				// LIVE-REPORTED 2026-08-19: "they dropped it but they are still
				// carrying it though". Spawning the replacement without taking
				// the original away is a COPY, not a drop - the soldier walked
				// off still holding it, and the held one was only destroyed
				// later by the cleanup. Killing it here makes this a transfer:
				// one item, now on the floor instead of in its hands.
				//
				// Only ever after a confirmed spawn. If the spawn failed, the
				// soldier keeps what it is holding rather than having it
				// destroyed with nothing put back.
				held.Kill();
				returned++;
			}
		}
		catch ( error ) {}
	}

	if ( returned > 0 )
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] handed back " + returned
			+ " item(s) at " + origin + " - out of the soldier's hands and onto the floor." );
}

cf_soldier_spawner.RemoveHelpSoldier <- function( soldier, scope )
{
	// HELPER SOLDIERS ONLY, checked here as well as by the call site.
	//
	// Structurally this is already unreachable for anything else: HelpThink and
	// the manual RemoveAll path both require cf_soldier_help_active, and that
	// flag is set in exactly one place - one line after cf_soldier_help_temp,
	// when a reinforcement is adopted. This
	// guard is the belt to that braces, and it is worth having because of what
	// the function does: a manual or AutoSpawn soldier run through it would
	// have its corpse deleted and its entity retired out from under the player.
	// A future caller wired up in the wrong place fails closed instead.
	if ( soldier == null || !soldier.IsValid() || scope == null )
		return;
	if ( !( "cf_soldier_help_temp" in scope ) || !scope.cf_soldier_help_temp )
		return;

	if ( ( "cf_soldier_following" in scope ) && scope.cf_soldier_following )
	{
		local owner = ( "cf_soldier_help_owner" in scope )
			? GetPlayerFromUserID( scope["cf_soldier_help_owner"] ) : null;
		cf_soldier_spawner.ToggleSoldierFollow( soldier, owner, false );
	}

	local groupKey = ( "cf_soldier_help_group" in scope ) ? scope["cf_soldier_help_group"] : null;
	scope["cf_soldier_help_active"] <- false;

	// Any forced attack or shove has to come off before the entity goes, or the
	// bit is left set on a body the engine is about to retire.
	cf_soldier_spawner.ReleaseMarchEngagement( soldier, scope );
	if ( ( "cf_soldier_help_shove_forced" in scope ) && scope.cf_soldier_help_shove_forced )
	{
		try
		{
			local buttons = NetProps.GetPropInt( soldier, "m_afButtonForced" );
			NetProps.SetPropInt( soldier, "m_afButtonForced", buttons & ~cf_soldier_spawner.IN_ATTACK2 );
		}
		catch ( error ) {}
		scope.cf_soldier_help_shove_forced <- false;
	}

	// A second sweep, and normally a no-op: the withdrawal already handed
	// everything back where the squad broke off. This one only catches what a
	// soldier picked up AFTERWARDS, on the walk out, since another addon can
	// still make it grab things the whole way (see ReturnHelpSoldierItems).
	// Without it those would be destroyed by the cleanup below.
	cf_soldier_spawner.ReturnHelpSoldierItems( soldier, scope );

	local index = cf_soldier_spawner.spawned.find( soldier );
	cf_soldier_spawner.CleanupSoldier( soldier );
	if ( index != null )
		cf_soldier_spawner.spawned.remove( index );

	// Nothing of this squad left: whatever ended it, the caller's cooldown
	// starts here if a withdrawal has not already started it.
	cf_soldier_spawner.StartHelpCooldownIfSquadGone( groupKey,
		( "cf_soldier_help_owner" in scope ) ? scope["cf_soldier_help_owner"] : null );
	cf_soldier_spawner.ForgetHelpGroupIfEmpty( groupKey );
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] reinforcement removed." );
	cf_soldier_spawner.RefreshCarryoverRecord();
}

//-----------------------------------------------------
// Fighting on the way out
//-----------------------------------------------------

// A withdrawing reinforcement fights WITHOUT stopping.
//
// LIVE-REPORTED 2026-08-22: "I don't like that they are stationary when firing,
// because when the horde is consistently spawning they will not stop until they
// can freely move - they just got stuck there... I want them running while
// shoving or firing for as long as they can until they can hide or cannot be
// seen, so that they can despawn."
//
// Every stop-and-fight rule has the same hole: it resumes on a condition an
// endless stream never satisfies. Immortality did not save them either - it
// only meant they stood in the horde forever instead of dying in it.
//
// So neither mechanism that stops a soldier is used here. The combat pause is
// skipped and BOT_CMD_ATTACK is never issued. v2.0.3 stable shares the ordered-
// soldier moving-combat path instead: BOT_CMD_MOVE remains active, one latched
// visible target is steered smoothly, and the real weapon is pressed only once
// aligned. This is intentionally not the old two-authority aim path - there is
// no simultaneous native attack command fighting the scripted eye turn.
//
// The shove is the other half, and it is what actually unsticks a soldier: a
// wall of common infected is a physical obstacle, and a body pushed aside is
// worth more to a soldier trying to leave than a body shot. Pressed for a single
// think tick at a time, on an interval, so it reads as a shove rather than a
// held button. Go and defend soldiers now use the same shove path.
cf_soldier_spawner.UpdateHelpWithdrawalCombat <- function( soldier, scope, now )
{
	// Stable v2.0.3: withdrawal and go/defend share one moving-combat
	// implementation. The help thinker samples it at 0.1s; the guard thinker
	// keeps issuing the unchanged BOT_CMD_MOVE and never pauses for combat.
	cf_soldier_spawner.UpdateMarchEngagement( soldier, scope, now );
}

// A reinforcement that died is taken off the map completely - body, defib
// record and player slot.
//
// REQUESTED 2026-08-22: "when the helper soldiers are dead, remove them, like
// delete them from existence." Until now a dead one was simply dropped from the
// help system and left where it fell: a corpse the player could defibrillate
// back into a soldier that was never theirs, and a bot still holding one of the
// server's player slots for the rest of the map.
//
// This is the operation with the worst crash history in this addon, so it is
// staged rather than immediate, and every step is the one already proven
// elsewhere:
//
//   1. WAIT. Nothing is touched for help_dead_settle seconds after death. The
//      engine is still finishing a death on that tick - spawning the death
//      model, running its own handlers - and the v1.5.8 crash was deleting an
//      entity the engine still held references to. Time is the cheapest
//      protection available and costs nothing here.
//   2. Drop the dead_soldiers record, so the defibrillator machinery stops
//      offering it. Deleting that key is what every other end-of-life path in
//      defib.nut already does.
//   3. Kill the corpse, matched the same way RestoreDefibrillatedSoldier
//      matches one: nearest survivor_death_model to where it fell, and only a
//      character-8 body, which is what a soldier is. A real survivor's corpse
//      is never a candidate.
//   4. CleanupSoldier and drop it from the roster, which is the same removal
//      !cfremove uses and carries all of its guards - adopted bodies, benched
//      spectator entities and human-controlled entities all refuse there.
cf_soldier_spawner.RemoveDeadHelpSoldier <- function( soldier, scope )
{
	// HELPER SOLDIERS ONLY, checked here as well as by the call site.
	//
	// Structurally this is already unreachable for anything else: the only
	// caller is HelpThink, which skips every soldier without
	// cf_soldier_help_active, and that flag is set in exactly one place - one
	// line after cf_soldier_help_temp, when a reinforcement is adopted. This
	// guard is the belt to that braces, and it is worth having because of what
	// the function does: a manual or AutoSpawn soldier run through it would
	// have its corpse deleted and its entity retired out from under the player.
	// A future caller wired up in the wrong place fails closed instead.
	if ( soldier == null || !soldier.IsValid() || scope == null )
		return;
	if ( !( "cf_soldier_help_temp" in scope ) || !scope.cf_soldier_help_temp )
		return;

	local groupKey = ( "cf_soldier_help_group" in scope ) ? scope["cf_soldier_help_group"] : null;
	scope["cf_soldier_help_active"] <- false;

	// The defibrillator record, so nothing offers to bring it back.
	local userid = null;
	try { userid = soldier.GetPlayerUserId(); } catch ( error ) {}
	if ( userid != null )
	{
		local key = userid.tostring();
		if ( key in cf_soldier_spawner.dead_soldiers )
		{
			delete cf_soldier_spawner.dead_soldiers[ key ];
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] dropped the defib record for a dead reinforcement." );
		}
	}

	// The corpse.
	local origin = ( "cf_soldier_help_dead_origin" in scope ) ? scope["cf_soldier_help_dead_origin"] : soldier.GetOrigin();
	local nearest = null;
	local nearestSqr = cf_soldier_spawner.help_dead_body_radius * cf_soldier_spawner.help_dead_body_radius;
	for ( local body; body = Entities.FindByClassname( body, "survivor_death_model" ); )
	{
		if ( body == null || !body.IsValid() )
			continue;

		local character = null;
		try { character = NetProps.GetPropInt( body, "m_nCharacterType" ); }
		catch ( error ) { continue; }
		// Character 8 is what a soldier is. A real survivor's body can never be
		// picked up by this.
		if ( character != 8 )
			continue;

		local distanceSqr = ( body.GetOrigin() - origin ).LengthSqr();
		if ( distanceSqr <= nearestSqr )
		{
			nearestSqr = distanceSqr;
			nearest = body;
		}
	}

	if ( nearest != null && nearest.IsValid() )
	{
		DoEntFire( "!self", "Kill", "", 0.0, null, nearest );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] removed the body of a dead reinforcement." );
	}

	// The entity and its slot.
	local index = cf_soldier_spawner.spawned.find( soldier );
	cf_soldier_spawner.CleanupSoldier( soldier );
	if ( index != null )
		cf_soldier_spawner.spawned.remove( index );

	// A squad wiped out never withdraws, so the last death is what ends it.
	cf_soldier_spawner.StartHelpCooldownIfSquadGone( groupKey,
		( "cf_soldier_help_owner" in scope ) ? scope["cf_soldier_help_owner"] : null );
	cf_soldier_spawner.ForgetHelpGroupIfEmpty( groupKey );
	cf_soldier_spawner.RefreshCarryoverRecord();
}

//-----------------------------------------------------
// The watcher
//-----------------------------------------------------

cf_soldier_spawner.EnsureHelpThinker <- function()
{
	local thinker = cf_soldier_spawner.help_thinker;
	if ( thinker == null || !thinker.IsValid() )
		thinker = Entities.FindByName( null, "cf_soldier_help_thinker" );
	if ( thinker == null || !thinker.IsValid() )
		thinker = SpawnEntityFromTable( "info_target", { targetname = "cf_soldier_help_thinker" } );
	if ( thinker == null || !thinker.IsValid() || !thinker.ValidateScriptScope() )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] could not create the help thinker -"
			+ " reinforcements would arrive and never leave." );
		return;
	}

	cf_soldier_spawner.help_thinker = thinker;
	local scope = thinker.GetScriptScope();
	scope.rawset( "CFSoldierHelpThink", function()
	{
		return cf_soldier_spawner.HelpThink();
	} );
	AddThinkToEnt( thinker, "CFSoldierHelpThink" );
}

// Owns the whole life of a reinforcement after it is created:
//
//   adopt     a newly spawned body becomes a reinforcement and follows
//   join up   reaching the caller starts its window
//   help      help_duration seconds of following and fighting
//   withdraw  immortal, released, walking back to the map start
//   remove    at the start, once nobody can see it go, or on the backstop
//
// Iterated backwards because removal mutates cf_soldier_spawner.spawned.
cf_soldier_spawner.HelpThink <- function()
{
	// Keep asynchronous adoption and reinforcement lifecycle work out of the
	// engine-owned restart/transition window. Round-start cleanup owns the old
	// bodies; this thinker resumes only after round_start_post_nav.
	if ( !cf_soldier_spawner.round_active )
		return 1.0;

	cf_soldier_spawner.AdoptNewReinforcements();

	local now = Time();
	cf_soldier_spawner.RefreshCheckpointVolumes( now );
	local watching = 0;
	// Firing on the move is aim-gated, so it has to be sampled far more often
	// than the once-every-half-second this thinker idles at.
	local leaving_any = false;

	for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
	{
		local soldier = cf_soldier_spawner.spawned[i];
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_help_active" in scope ) || !scope.cf_soldier_help_active )
			continue;

		// A reinforcement that died is taken off the map completely, after a
		// settling delay - see RemoveDeadHelpSoldier for why nothing happens on
		// the tick of the death itself.
		if ( soldier.IsDead() || soldier.IsDying() )
		{
			if ( !cf_soldier_spawner.help_remove_dead )
			{
				scope["cf_soldier_help_active"] <- false;
				continue;
			}

			if ( !( "cf_soldier_help_dead_since" in scope ) || scope["cf_soldier_help_dead_since"] <= 0.0 )
			{
				scope["cf_soldier_help_dead_since"] <- now;
				scope["cf_soldier_help_dead_origin"] <- soldier.GetOrigin();
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
					+ " died - removing it in " + cf_soldier_spawner.help_dead_settle + "s." );
				continue;
			}

			if ( ( now - scope["cf_soldier_help_dead_since"] ) >= cf_soldier_spawner.help_dead_settle )
			{
				cf_soldier_spawner.RemoveDeadHelpSoldier( soldier, scope );
				watching--;
			}
			continue;
		}

		watching++;
		if ( ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving )
		{
			local home = ( "cf_soldier_help_home" in scope ) ? scope["cf_soldier_help_home"] : null;
			leaving_any = true;
			cf_soldier_spawner.UpdateHelpWithdrawalCombat( soldier, scope, now );

			// The move order can fail to take - SendSoldierToPoint refuses a
			// soldier that is incapacitated or hanging - and a withdrawal with
			// no order in flight is a soldier standing still until a timeout
			// removes it. Retried here for as long as it is on its feet and has
			// somewhere to go.
			if ( home != null && ( !( "cf_soldier_help_order_issued" in scope ) || !scope["cf_soldier_help_order_issued"] )
				&& !soldier.IsIncapacitated() && !soldier.IsHangingFromLedge() )
			{
				local reviveOwner = ( "cf_soldier_help_owner" in scope )
					? GetPlayerFromUserID( scope["cf_soldier_help_owner"] ) : null;
				scope["cf_soldier_help_order_issued"] <-
					cf_soldier_spawner.SendSoldierToPoint( soldier, reviveOwner, home, false );
				if ( scope["cf_soldier_help_order_issued"] )
				{
					scope["cf_soldier_help_progress_time"] <- now;
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
						+ " is up again - withdrawal order issued." );
				}
			}
			local reachedHome = ( home != null )
				&& ( soldier.GetOrigin() - home ).LengthSqr()
					<= ( cf_soldier_spawner.help_arrive_radius * cf_soldier_spawner.help_arrive_radius );

			// Out of the story: unseen, and not standing on top of anybody.
			//
			// This rule has been through three shapes. exp7 used distance alone
			// and ended every withdrawal within seconds, because a soldier
			// walking back while the players push forward separates at both
			// speeds at once. exp8 required distance AND unseen, which fixed
			// that but made the distance the binding constraint: at 5000 units
			// a reinforcement had to trek most of a map before it could leave,
			// and LIVE-REPORTED 2026-08-19 it did exactly that - persistently
			// walking to the saferoom even when the player had long since lost
			// sight of it.
			//
			// Unseen is the thing that actually matters, so the distance is now
			// only a sanity margin - enough that nobody vanishes from behind a
			// pillar two feet away. The departure gate below still guarantees
			// the squad is watched leaving before any of this can fire.
			local hidden = cf_soldier_spawner.IsHiddenFromSurvivors( soldier.GetOrigin() );
			local nearestSqr = cf_soldier_spawner.NearestRealSurvivorDistanceSqr( soldier );
			local farAway = nearestSqr != null
				&& nearestSqr >= ( cf_soldier_spawner.help_despawn_distance * cf_soldier_spawner.help_despawn_distance );
			local outOfSight = hidden && farAway;

			// The backstop, for a route that is locked or a nav seam it cannot
			// cross. Even here it waits for a moment nobody is looking, for up
			// to help_exit_grace, rather than blinking out in front of the
			// player - and only stops waiting once that grace is spent too.
			local leaving = now - scope["cf_soldier_help_leave_started"];
			// A soldier being carried cannot leave, so it is not removed while it
			// is being carried - but its clock is NOT paused.
			//
			// REQUESTED 2026-08-22, correcting exp2: "it should timeout
			// regardless, but don't despawn then and there - it should despawn
			// when they can walk and hide again." The timeout is not the
			// problem; disappearing out of a lift in front of the survivors is.
			// So the timers run normally and only the REMOVAL waits.
			if ( cf_soldier_spawner.IsRidingPlatform( soldier ) )
			{
				if ( !( "cf_soldier_help_riding" in scope ) || !scope.cf_soldier_help_riding )
				{
					scope.cf_soldier_help_riding <- true;
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
						+ " is being carried - it will not disappear until it can walk away." );
				}
				continue;
			}

			// Back on its feet. Whatever the clock says, it now gets somewhere
			// to walk to and has to be out of sight before it goes: a soldier
			// stepping off a lift has usually been carried into plain view, and
			// the whole rule is that nobody watches one vanish.
			if ( ( "cf_soldier_help_riding" in scope ) && scope.cf_soldier_help_riding )
			{
				scope.cf_soldier_help_riding <- false;

				local rideOwner = ( "cf_soldier_help_owner" in scope )
					? GetPlayerFromUserID( scope["cf_soldier_help_owner"] ) : null;
				local cover = cf_soldier_spawner.FindHiddenSpots( soldier.GetOrigin(),
					cf_soldier_spawner.help_exit_search_radius, cf_soldier_spawner.help_exit_search_wanted,
					cf_soldier_spawner.help_exit_search_min, cf_soldier_spawner.help_exit_rise, true );

				if ( cover.len() > 0 )
				{
					home = cover[0];
					scope["cf_soldier_help_home"] <- home;
					scope["cf_soldier_help_best_sqr"] <- ( soldier.GetOrigin() - home ).LengthSqr();
					scope["cf_soldier_help_order_issued"] <-
						cf_soldier_spawner.SendSoldierToPoint( soldier, rideOwner, home, false );
				}

				// The backstop is treated as already spent - the time really did
				// pass - so being unseen is the only thing left to satisfy,
				// with the usual grace before it goes regardless.
				scope["cf_soldier_help_progress_time"] <- now;
				scope["cf_soldier_help_leave_started"] <- now - cf_soldier_spawner.help_exit_timeout;
				leaving = cf_soldier_spawner.help_exit_timeout;
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
					+ " can walk again - heading for cover before it goes." );
			}

			local gaveUp = ( leaving >= cf_soldier_spawner.help_exit_timeout )
				&& ( hidden || leaving >= ( cf_soldier_spawner.help_exit_timeout + cf_soldier_spawner.help_exit_grace ) );

			// LIVE-REPORTED 2026-08-19: "1 soldier just keeps walking back and
			// forth, not teleporting... even if I go far away he is still
			// stuck". Its target was somewhere it could not path to, so it
			// never arrived; it kept moving, so the walk-back stall detector
			// never matured either; and with the player nearby the out-of-sight
			// exit could not fire. Nothing was left but the 240s backstop.
			//
			// So progress, not motion, decides. A withdrawal that has not got
			// meaningfully closer to its destination for help_exit_stuck
			// seconds is finished - waiting for an unseen moment first, then
			// leaving anyway once the grace is spent, exactly like the backstop.
			// A withdrawal with no destination at all cannot make progress
			// toward one, so the elapsed time IS the no-progress time. Without
			// this the soldier would sit out the full backstop - see the last
			// resort in BeginHelpWithdrawal for how it gets here.
			// Fighting is not being stuck. A withdrawing soldier that has
			// stopped to deal with something in its way is making the progress
			// that matters, so the no-progress clock is held while it can see a
			// threat - otherwise the swarm it stopped for would be what removed
			// it, twenty seconds later.
			if ( NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) )
				scope["cf_soldier_help_progress_time"] <- now;

			local stuckFor = ( home == null ) ? leaving : 0.0;
			if ( home != null )
			{
				local distanceSqr = ( soldier.GetOrigin() - home ).LengthSqr();
				local margin = cf_soldier_spawner.help_exit_progress_margin
					* cf_soldier_spawner.help_exit_progress_margin;
				if ( distanceSqr < scope["cf_soldier_help_best_sqr"] - margin )
				{
					scope["cf_soldier_help_best_sqr"] <- distanceSqr;
					scope["cf_soldier_help_progress_time"] <- now;
				}
				stuckFor = now - scope["cf_soldier_help_progress_time"];
			}

			local stuck = ( stuckFor >= cf_soldier_spawner.help_exit_stuck )
				&& ( hidden || stuckFor >= ( cf_soldier_spawner.help_exit_stuck + cf_soldier_spawner.help_exit_grace ) );

			// A squad should be SEEN leaving. Until it has been walking for
			// help_withdraw_min_time and has actually covered
			// help_withdraw_min_distance, the quiet exits are held back - so a
			// reinforcement cannot duck behind the nearest crate two seconds
			// after breaking off and be gone.
			//
			// LIVE-REPORTED 2026-08-19: "they only hide in some parts then
			// disappears... I really want them at least to be seen walking
			// back." With no map start captured the fallback destination was a
			// few hundred units away, so reaching it - and ending the
			// withdrawal - took seconds.
			//
			// The hard backstop is deliberately NOT gated on this: it exists
			// for a soldier that cannot leave at all, and that case must stay
			// bounded no matter what.
			//
			// Neither is reachedHome, and that exemption was missing for one
			// build. Arriving at the destination IS the ending, however short
			// the walk to it was - and when the caller is near the start of the
			// map that walk is genuinely short. Without the exemption a squad
			// that withdrew 300 units into the saferoom, exactly as intended,
			// would stand there until the 240s backstop, because it could never
			// travel the 700 units the gate wanted. The gate is about stopping
			// a departure ending QUIETLY too early, not about delaying arrival.
			local travelled = ( "cf_soldier_help_leave_origin" in scope )
				? ( soldier.GetOrigin() - scope["cf_soldier_help_leave_origin"] ).Length() : 99999.0;
			local departed = ( leaving >= cf_soldier_spawner.help_withdraw_min_time )
				&& ( travelled >= cf_soldier_spawner.help_withdraw_min_distance );

			if ( reachedHome || gaveUp || ( departed && ( outOfSight || stuck ) ) )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] withdrawal finished: entIndex="
					+ soldier.GetEntityIndex() + " reachedHome=" + reachedHome
					+ " outOfSight=" + outOfSight + " gaveUp=" + gaveUp + " stuck=" + stuck
					+ " hidden=" + hidden + " farAway=" + farAway
					+ " leaving=" + leaving.tointeger() + "s noProgress=" + stuckFor.tointeger() + "s"
					+ " travelled=" + travelled.tointeger() );
				cf_soldier_spawner.RemoveHelpSoldier( soldier, scope );
				watching--;
			}
			continue;
		}

		cf_soldier_spawner.MaintainHelpFollowTarget( soldier, scope );
		if ( ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving )
		{
			leaving_any = true;
			continue;
		}

		local groupKey = ( "cf_soldier_help_group" in scope ) ? scope["cf_soldier_help_group"] : null;
		local expires = cf_soldier_spawner.GetHelpGroupExpiry( groupKey );

		if ( expires <= 0.0 )
		{
			// The squad's window starts when the FIRST of them reaches the
			// caller, and every man in that call withdraws on it. Per-soldier
			// clocks were tried first and produced a squad that dribbled away
			// one at a time, because they arrive seconds apart - see the
			// help_groups comment at the top of this file.
			//
			// The give-up timer covers a call where nobody can reach the caller
			// at all; it is measured from this soldier's own creation, so the
			// first man to time out starts the window the same way the first
			// man to arrive would.
			local owner = cf_soldier_spawner.GetHelpFollowLeader( scope );
			local joined = false;
			if ( owner != null && owner.IsValid() )
			{
				joined = ( soldier.GetOrigin() - owner.GetOrigin() ).LengthSqr()
					<= ( cf_soldier_spawner.help_join_radius * cf_soldier_spawner.help_join_radius );
			}

			local giveUp = ( now - scope["cf_soldier_help_called"] ) >= cf_soldier_spawner.help_arrive_timeout;
			if ( joined || giveUp )
			{
				cf_soldier_spawner.StartHelpGroupWindow( groupKey, now + cf_soldier_spawner.help_duration );
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
					+ ( joined ? " joined the caller" : " could not reach the caller" )
					+ " - squad " + groupKey + " helping for " + cf_soldier_spawner.help_duration + "s." );
			}
			continue;
		}

		// The saferoom is not for them. The moment the caller steps into a
		// checkpoint - or the soldier itself would - the squad's job is over
		// and it breaks off early, whatever the clock says. They were never
		// part of the map progression, and a squad crowding into the
		// checkpoint behind you reads wrong.
		if ( !( ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving )
			&& cf_soldier_spawner.help_avoid_checkpoint )
		{
			local callerInside = false;
			local owner = cf_soldier_spawner.GetHelpFollowLeader( scope );
			if ( owner != null && owner.IsValid() )
				callerInside = cf_soldier_spawner.IsInsideCheckpoint( owner.GetOrigin() );

			if ( callerInside || cf_soldier_spawner.IsInsideCheckpoint( soldier.GetOrigin() ) )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
					+ " is at a checkpoint - breaking off rather than going in." );
				if ( !soldier.IsIncapacitated() && !soldier.IsHangingFromLedge() )
				{
					scope["cf_soldier_help_down_since"] <- 0.0;
					cf_soldier_spawner.BeginHelpWithdrawal( soldier, scope );
					continue;
				}
			}
		}

		if ( now < expires )
			continue;

		// LIVE-REPORTED 2026-08-22: a reinforcement that was incapacitated when
		// the squad's window ended "just stood there" after being revived, and
		// stayed down forever if it was not.
		//
		// The withdrawal used to run on the clock regardless of the soldier's
		// state. It released the follow, set team 4 and made the soldier
		// immortal - and then SendSoldierToPoint refused it, because that
		// function will not command an incapacitated bot. The result was an
		// immortal team-4 body with no move order: revived it stood still
		// because nothing ever issued one, and left alone it could not even
		// bleed out, because immortal is immortal.
		//
		// A soldier that is down is therefore not converted at all. It stays a
		// mortal follower, so the player can revive it exactly like any other
		// survivor, and its withdrawal begins when it is back on its feet.
		if ( soldier.IsIncapacitated() || soldier.IsHangingFromLedge() )
		{
			if ( !( "cf_soldier_help_down_since" in scope ) || scope["cf_soldier_help_down_since"] <= 0.0 )
			{
				scope["cf_soldier_help_down_since"] <- now;
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
					+ " is down as its window ends - holding the withdrawal until it is up again." );
			}

			// Nobody came. The squad has gone and a body cannot be left lying
			// there for the rest of the map, so it is removed - preferring a
			// moment nobody is looking, then regardless once the grace is up.
			local downFor = now - scope["cf_soldier_help_down_since"];
			if ( downFor >= cf_soldier_spawner.help_down_grace
				&& ( cf_soldier_spawner.IsHiddenFromSurvivors( soldier.GetOrigin() )
					|| downFor >= ( cf_soldier_spawner.help_down_grace + cf_soldier_spawner.help_exit_grace ) ) )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] entIndex=" + soldier.GetEntityIndex()
					+ " was never picked up - removing after " + downFor.tointeger() + "s down." );
				cf_soldier_spawner.RemoveHelpSoldier( soldier, scope );
				watching--;
			}
			continue;
		}

		// Back on its feet, or never down. Either way the withdrawal starts now.
		scope["cf_soldier_help_down_since"] <- 0.0;
		cf_soldier_spawner.BeginHelpWithdrawal( soldier, scope );
	}

	if ( leaving_any )
		return cf_soldier_spawner.help_leave_think_interval;

	return ( watching > 0 || cf_soldier_spawner.help_spawn_queue.len() > 0 )
		? cf_soldier_spawner.help_think_interval : 1.0;
}

//-----------------------------------------------------
// The shout
//-----------------------------------------------------

// Makes the caller actually say it out loud when they type help!.
//
// Typing a distress call and having nobody hear it is the one part of this
// command that reads as a console command rather than a person shouting. The
// survivor's own voice is used - the same line the radial vocalizer plays - so
// teammates hear it positionally and it costs this addon no audio at all.
//
// SpeakResponseConcept is the response-rules entry point on a player. It is not
// something this addon has used before, so it is wrapped and the outcome
// logged, and it is a tunable string rather than a literal: if this build's
// concept name is spelt differently, or the author prefers a different line,
// it changes in one place.
//
// A dead or incapacitated caller is skipped. A body that fell somewhere else
// shouting from the floor is not what was asked for, and an incapacitated
// survivor already has its own automatic calls for help.
cf_soldier_spawner.VocalizeHelpCall <- function( owner )
{
	if ( !cf_soldier_spawner.help_call_vocalize )
		return;
	if ( owner == null || !owner.IsValid() )
		return;
	if ( owner.IsDead() || owner.IsDying() || owner.IsIncapacitated() )
		return;

	try
	{
		DoEntFire( "!self", "SpeakResponseConcept", cf_soldier_spawner.help_call_concept,
			0.0, null, owner );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] caller vocalized "
			+ cf_soldier_spawner.help_call_concept );
	}
	catch ( error )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] the caller could not vocalize -"
			+ " this build may not accept SpeakResponseConcept." );
	}
}

//-----------------------------------------------------
// The call
//-----------------------------------------------------

// How long until this caller may call again, in whole seconds, or 0 when they
// may call now.
cf_soldier_spawner.HelpCooldownRemaining <- function( owner )
{
	local key = owner.GetPlayerUserId().tostring();
	if ( !( key in cf_soldier_spawner.help_cooldowns ) )
		return 0;

	local remaining = cf_soldier_spawner.help_cooldowns[key] - Time();
	return ( remaining > 0.0 ) ? ( remaining.tointeger() + 1 ) : 0;
}

// Is a squad this player called still DOING ITS JOB - as opposed to walking
// away, which is not part of the help?
//
// LIVE-REPORTED 2026-08-27: with reinforcements still visibly withdrawing, a
// second help! was refused with "already with you" even though the cooldown had
// already started. It had: BeginHelpWithdrawal starts the clock. The test was
// the wrong one - it counted every reinforcement on the map, and a squad on its
// way out is one this addon has already finished charging for.
//
// The condition is therefore the clock itself: a squad whose cooldown has not
// started yet is one still helping. Nothing else can drift away from what the
// refusal message claims, because it is the same fact the cooldown is keyed on.
cf_soldier_spawner.HasHelpSquadOut <- function( owner )
{
	local userid = owner.GetPlayerUserId();
	foreach ( pending in cf_soldier_spawner.help_pending )
	{
		if ( pending.ownerUserId == userid
			&& !( pending.groupKey in cf_soldier_spawner.help_cooldown_started ) )
			return true;
	}

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_help_active" in scope ) || !scope.cf_soldier_help_active )
			continue;
		if ( !( "cf_soldier_help_owner" in scope ) || scope["cf_soldier_help_owner"] != userid )
			continue;

		local groupKey = ( "cf_soldier_help_group" in scope ) ? scope["cf_soldier_help_group"] : null;
		if ( groupKey == null || !( groupKey in cf_soldier_spawner.help_cooldown_started ) )
			return true;
	}

	return false;
}

// "help!" - a squad that was not on the map arrives out of sight, falls in with
// the caller for a minute, then withdraws and is gone.
cf_soldier_spawner.HandleHelpCommand <- function( owner )
{
	if ( owner == null || !owner.IsValid() )
		return;

	if ( !cf_soldier_spawner.round_active )
	{
		cf_soldier_spawner.PrivatePrint( owner,
			"Reinforcements are unavailable while the round is ending or restarting." );
		return;
	}

	// A dead caller gets nothing. The squad falls in on the caller and follows
	// them, so there is no one to fall in on: the arrivals would walk to a
	// corpse, and the shout itself is already skipped for the dead (see
	// VocalizeHelpCall). Checked before the cooldown so a call from the grave
	// costs the caller nothing once they are back on their feet.
	// Incapacitated is deliberately allowed - a survivor on the floor is
	// exactly who needs reinforcements.
	if ( owner.IsDead() || owner.IsDying() )
	{
		cf_soldier_spawner.PrivatePrint( owner, "No reinforcements for the dead - get revived first." );
		return;
	}

	local waiting = cf_soldier_spawner.HelpCooldownRemaining( owner );
	if ( waiting > 0 )
	{
		// While the squad is still out the stored value is the worst-case hold,
		// not a real countdown (see help_cooldowns), so it is not quoted at the
		// caller - the number would only shrink the moment the squad is done.
		if ( cf_soldier_spawner.HasHelpSquadOut( owner ) )
			cf_soldier_spawner.PrivatePrint( owner, "Your reinforcements are already with you." );
		else
			cf_soldier_spawner.PrivatePrint( owner, "No reinforcements available yet - " + waiting + "s." );
		return;
	}

	local anchor = cf_soldier_spawner.GetCommandOrigin( owner );
	if ( anchor == null )
	{
		cf_soldier_spawner.PrivatePrint( owner, "Couldn't work out where you are standing." );
		return;
	}

	// Arrival points first: with nowhere out of sight to come from, the call
	// fails rather than spawning a squad in front of the player. The cooldown
	// is not spent on it.
	local arrivalMin = cf_soldier_spawner.GetHelpSpawnMinDistance(
		cf_soldier_spawner.help_spawn_radius );
	local arrivals = cf_soldier_spawner.FindHiddenSpots( anchor, cf_soldier_spawner.help_spawn_radius,
		cf_soldier_spawner.help_squad_size, arrivalMin, null, false, true, true, true, true );
	if ( arrivals.len() == 0 )
	{
		cf_soldier_spawner.PrivatePrint( owner, "No covered approach to your position - reinforcements can't reach you here." );
		return;
	}

	local angles = cf_soldier_spawner.GetCommandAngles( owner );
	local ownerUserId = owner.GetPlayerUserId();

	// Every soldier already on the map, so the ones this call creates can be
	// told apart from them afterwards.
	cf_soldier_spawner.help_known_entities = cf_soldier_spawner.SnapshotSoldierRoster();
	// One call, one squad, one clock - see help_groups.
	local groupKey = cf_soldier_spawner.help_next_group.tostring();
	cf_soldier_spawner.help_next_group++;
	cf_soldier_spawner.help_pending.append( { ownerUserId = ownerUserId, anchor = anchor,
		arrivals = clone arrivals, created = Time(), groupKey = groupKey } );

	foreach ( arrival in arrivals )
	{
		cf_soldier_spawner.help_spawn_queue.append( {
			ownerUserId = ownerUserId,
			origin = arrival,
			angles = angles,
			soldierType = cf_soldier_spawner.help_squad_types[
				RandomInt( 0, cf_soldier_spawner.help_squad_types.len() - 1 ) ] } );
	}

	// A hold, not the cooldown: it only has to outlast the squad, and the real
	// cooldown replaces it the moment the squad is done - see help_cooldowns.
	cf_soldier_spawner.help_cooldowns[ ownerUserId.tostring() ] <- Time()
		+ cf_soldier_spawner.help_arrive_timeout + cf_soldier_spawner.help_duration
		+ cf_soldier_spawner.help_cooldown;

	cf_soldier_spawner.EnsureHelpThinker();
	if ( !cf_soldier_spawner.help_queue_draining )
	{
		cf_soldier_spawner.help_queue_draining = true;
		cf_soldier_spawner.DrainHelpSpawnQueue();
	}

	// Out loud, in the survivor's own voice, before the private confirmation -
	// the shout is the thing the soldiers are answering.
	cf_soldier_spawner.VocalizeHelpCall( owner );
	cf_soldier_spawner.PrivatePrint( owner, "Standby - reinforcements are moving to your position." );
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][HELP] call: caller=" + ownerUserId
		+ " anchor=" + anchor + " arrivals=" + arrivals.len()
		+ " requested=" + cf_soldier_spawner.help_squad_size
		+ " radius=" + cf_soldier_spawner.help_spawn_radius.tointeger()
		+ " hold=" + cf_soldier_spawner.help_duration + "s cooldown=" + cf_soldier_spawner.help_cooldown + "s" );
}
