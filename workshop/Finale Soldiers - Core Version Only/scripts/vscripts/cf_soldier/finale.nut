//-----------------------------------------------------
// Finale Soldiers - finale
//-----------------------------------------------------
// Making the finale finish correctly while soldiers are standing in it.
//
//   trigger discovery   FindRescueTrigger, IsInsideTriggerBounds,
//                       FindBlockingEntireTeamTrigger, DebugNearbyTriggers
//   progression bypass  arm/reset/apply and the periodic scan that keeps a
//                       soldier from counting as a survivor who has not
//                       boarded, so the rescue can still complete
//   boarding checks     AreAllRealSurvivorsAboard / DownOrDead /
//                       InsideProgressionTrigger, radio proximity,
//                       nearest-survivor distance
//   conversion          ConvertLiveMortalSoldiers, HasLiveMortalSoldiers
//
// The distinction that runs through the whole module is real survivor vs
// soldier - IsRealProgressionSurvivor is the boundary, because every native
// progression check counts soldiers as survivors unless told otherwise.
//
// Reads the progression_* fields from the controller. Called by events,
// defib, and movement; calls util and lifecycle.
//
// Attaches to the cf_soldier_spawner root-table object; include order does
// not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Locates the map's actual boarding volume - the same generic detection
// VSLib (the library behind Admin System / "Spawn L4D1 Survivors") uses
// to know when a survivor has physically entered the rescue vehicle:
// four stock finales require named entities, while other maps are safe
// only when exactly one trigger_multiple matches VSLib's team/incap
// netprops. Dark Carnival has two possible rescue volumes, so it reuses
// AutoSpawn's exact relay-side result instead of guessing one.
//
// (Resurrected in v1.2.7.1. This function first shipped in the crashed
// teleport-then-delete build, where it was used to MOVE soldiers into
// the trigger; that use is still forbidden - see the conversion
// function's comment below. Here it's read-only: the boarding-watch
// only checks which REAL survivors are inside it.)
cf_soldier_spawner.FindRescueTrigger <- function()
{
	local map = Director.GetMapName();
	local targetName = null;

	switch ( map )
	{
	case "c1m4_atrium":
		targetName = "trigger_escape";
		break;

	case "c2m5_concert":
		if ( !( "cf_autospawn" in getroottable() ) || cf_autospawn == null || !( "detected_finale_side" in cf_autospawn ) )
			return null;

		if ( cf_autospawn.detected_finale_side == "left" )
			targetName = "stadium_exit_leftt_escape_trigger";
		else if ( cf_autospawn.detected_finale_side == "right" )
			targetName = "stadium_exit_right_escape_trigger";
		else
			return null;
		break;

	case "c7m3_port":
		targetName = "bridge_rescue";
		break;

	case "c10m5_houseboat":
		targetName = "trigger_boat";
		break;
	}

	// Exceptional maps must never fall through to an arbitrary generic
	// candidate if their named trigger is absent.
	if ( targetName != null )
		return Entities.FindByName( null, targetName );

	local candidates = [];
	for ( local trigger; trigger = Entities.FindByClassname( trigger, "trigger_multiple" ); )
	{
		try
		{
			if ( NetProps.GetPropInt( trigger, "m_iEntireTeam" ) != 2 || NetProps.GetPropInt( trigger, "m_bAllowIncapTouch" ) != 0 )
				continue;

			candidates.append( trigger );
		}
		catch ( error ) {}
	}

	if ( candidates.len() == 1 )
		return candidates[0];
	if ( candidates.len() == 0 )
		return null;

	// v1.7.0. More than one entire-team volume matched, which used to end the
	// search outright ("can't tell which one is the rescue - assume none").
	// That is the common shape of a CUSTOM finale, not a rare one: a campaign
	// re-uses the same whole-team gate pattern for an elevator, a scan room, a
	// door, and the escape itself. Two real examples, both read out of the
	// map's own compiled entity lump:
	//
	//   quarantine (Necro Virus Facility) - "scan room trigger multiple" plus
	//     an unnamed volume at the outro that fires the map's outro relay.
	//   ec05_quarry (Energy Crisis) - "trigger_elevator" plus
	//     "stadium_exit_right_escape_trigger", the actual boarding volume.
	//
	// A targetname is the one piece of evidence available that separates the
	// escape from the scenery, so ambiguity now falls through to a name test
	// before giving up. It only decides between candidates that ALREADY passed
	// the entire-team/incap test, and still returns null unless exactly one of
	// them is named like an escape - a wrong pick here would make the boarding
	// watch wait on a volume the survivors never enter, so a guess is worse
	// than no answer.
	local named = [];
	foreach ( trigger in candidates )
	{
		local name = cf_soldier_spawner.GetProgressionEntityName( trigger );
		if ( name == "" )
			continue;

		foreach ( keyword in [ "escape", "rescue", "boarding", "chopper", "heli", "extract" ] )
		{
			if ( name.find( keyword ) != null )
			{
				named.append( trigger );
				break;
			}
		}
	}

	// The boarding watch calls this every 0.25s, so both outcomes are logged
	// only when the answer actually changes - otherwise a map with no
	// identifiable volume writes four identical lines a second for the whole
	// escape and buries everything else in the log.
	if ( named.len() == 1 )
	{
		cf_soldier_spawner.LogRescueTriggerResult( "picked \""
			+ cf_soldier_spawner.GetProgressionEntityName( named[0] ) + "\" out of "
			+ candidates.len() + " entire-team volumes." );
		return named[0];
	}

	cf_soldier_spawner.LogRescueTriggerResult( candidates.len()
		+ " entire-team volumes matched and " + named.len()
		+ " are named like an escape - no single boarding volume can be identified on this map." );
	return null;
}

// See FindRescueTrigger's own comment - a per-result de-duplicating log, not a
// general throttle: a genuine change of answer still prints immediately.
cf_soldier_spawner.LogRescueTriggerResult <- function( message )
{
	if ( ( "rescue_trigger_last_log" in cf_soldier_spawner )
		&& cf_soldier_spawner.rescue_trigger_last_log == message )
		return;

	cf_soldier_spawner.rescue_trigger_last_log <- message;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] rescue trigger: " + message );
}

// Point-in-box test against the trigger's world-space bounds, padded
// outward. The engine's own boarding check is a touch (hull-overlap)
// test, which is more lenient than a point test on the player's feet
// origin - the padding keeps this approximation from being STRICTER
// than the engine's, which would deadlock the watch (engine says
// boarded, we say not, conversion never fires, vehicle never leaves).
//
// Bounds come from the m_Collision netprops, NOT entity methods:
// GetBoundingMins()/GetBoundingMaxs() do not exist in L4D2's VScript
// API (confirmed live - "the index 'GetBoundingMins' does not exist"
// aborted the whole watch chain and left team-2 soldiers blocking the
// escape). Any exception in here is the caller's problem to catch -
// see MortalBoardingWatchThink's fail-safe.
cf_soldier_spawner.IsInsideTriggerBounds <- function( trigger, player, pad )
{
	local origin = trigger.GetOrigin();
	local mins = origin + NetProps.GetPropVector( trigger, "m_Collision.m_vecMins" );
	local maxs = origin + NetProps.GetPropVector( trigger, "m_Collision.m_vecMaxs" );
	local p = player.GetOrigin();
	return p.x >= mins.x - pad && p.x <= maxs.x + pad
		&& p.y >= mins.y - pad && p.y <= maxs.y + pad
		&& p.z >= mins.z - pad && p.z <= maxs.z + pad;
}

// Diagnostic-only, kept around from the earlier trigger-based progression
// investigation - still useful for eyeballing exactly what's nearby (and,
// for trigger_multiple, its m_iEntireTeam/m_bAllowIncapTouch flags and who's
// standing inside) when a new map's progression gate needs identifying.
// func_button/prop_dynamic (real point entities) are distance-filtered;
// trigger_multiple is reported map-wide since its GetOrigin() is commonly
// (0,0,0) for a brush entity regardless of where the brush actually sits.
cf_soldier_spawner.DebugNearbyTriggers <- function( owner )
{
	if ( owner == null || !owner.IsValid() )
		return;
	if ( !cf_soldier_spawner.debug_enabled )
	{
		cf_soldier_spawner.Print( "Debug logs are OFF. Use !cfdebug on before !cfdebugnearby." );
		return;
	}

	local origin = cf_soldier_spawner.GetCommandOrigin( owner );
	if ( origin == null )
		return;
	local RANGE = 800;
	local rangeSqr = RANGE * RANGE;
	local found = 0;

	foreach ( classname in [ "func_button", "prop_dynamic" ] )
	{
		for ( local ent; ent = Entities.FindByClassname( ent, classname ); )
		{
			try
			{
				if ( ent == null || !ent.IsValid() )
					continue;
				if ( ( ent.GetOrigin() - origin ).LengthSqr() > rangeSqr )
					continue;

				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUGNEARBY] classname=" + classname + " name=\"" + ent.GetName() + "\" origin=" + ent.GetOrigin() );
				found++;
			}
			catch ( error )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUGNEARBY] error inspecting a " + classname + ": " + error );
			}
		}
	}

	for ( local trigger; trigger = Entities.FindByClassname( trigger, "trigger_multiple" ); )
	{
		try
		{
			if ( trigger == null || !trigger.IsValid() )
				continue;

			local entireTeam = -1;
			local allowIncapTouch = -1;
			try
			{
				entireTeam = NetProps.GetPropInt( trigger, "m_iEntireTeam" );
				allowIncapTouch = NetProps.GetPropInt( trigger, "m_bAllowIncapTouch" );
			}
			catch ( propError ) {}

			local ownerInside = false;
			try
			{
				ownerInside = cf_soldier_spawner.IsInsideTriggerBounds( trigger, owner, 24 );
			}
			catch ( boundsError ) {}

			local soldiersInside = 0;
			local soldiersOutside = 0;
			foreach ( soldier in cf_soldier_spawner.spawned )
			{
				if ( soldier == null || !soldier.IsValid() || soldier.IsDead() )
					continue;
				try
				{
					if ( cf_soldier_spawner.IsInsideTriggerBounds( trigger, soldier, 24 ) )
						soldiersInside++;
					else
						soldiersOutside++;
				}
				catch ( soldierBoundsError ) {}
			}

			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUGNEARBY] classname=trigger_multiple name=\"" + trigger.GetName()
				+ "\" origin=" + trigger.GetOrigin() + " m_iEntireTeam=" + entireTeam + " m_bAllowIncapTouch=" + allowIncapTouch
				+ " callerInside=" + ownerInside + " liveSoldiersInside=" + soldiersInside + " liveSoldiersOutside=" + soldiersOutside );
			found++;
		}
		catch ( error )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUGNEARBY] error inspecting a trigger_multiple: " + error );
		}
	}

	cf_soldier_spawner.Print( "cfdebugnearby: logged " + found + " func_button/prop_dynamic (within " + RANGE + " units) + trigger_multiple (map-wide) entities to console." );
}

// True only for actual, CONSCIOUS survivor players/bots, never one of
// this addon's stationary soldiers. Kept separate from IsSurvivor()
// because team-4 soldiers still report as survivor entities under the
// hood. Also excludes an incapacitated survivor, same as dead - applied
// here for consistency with the identical fix in AreAllRealSurvivorsAboard
// (same underlying native m_iEntireTeam mechanic): user-confirmed live
// that vanilla L4D2 does not wait for an incapacitated straggler to
// board/die before a whole-team check passes, and an incapacitated
// survivor can't press a button or walk through a gate anyway, so
// excluding them here can't wrongly skip a genuinely progression-
// relevant conscious survivor.
cf_soldier_spawner.IsRealProgressionSurvivor <- function( player )
{
	if ( player == null || !player.IsValid() || player.IsDead() || player.IsIncapacitated() )
		return false;
	if ( NetProps.GetPropInt( player, "m_iTeamNum" ) != 2 )
		return false;
	if ( player.ValidateScriptScope() && ( "cf_soldier_bot" in player.GetScriptScope() ) )
		return false;
	return true;
}

cf_soldier_spawner.ResetProgressionBypass <- function()
{
	cf_soldier_spawner.progression_bypass_until = 0.0;
	cf_soldier_spawner.progression_bypass_reason = "";
	cf_soldier_spawner.progression_bypass_reason_since = 0.0;
	cf_soldier_spawner.progression_scan_next = 0.0;
	cf_soldier_spawner.progression_hook_scan_next = 0.0;
	cf_soldier_spawner.progression_finale_started = false;
	cf_soldier_spawner.progression_finale_started_by_use = false;
	cf_soldier_spawner.progression_vehicle_ready = false;
	cf_soldier_spawner.progression_vehicle_leaving = false;
	// v1.7.0: a new map gets to report its own trigger search once, rather than
	// inheriting the previous map's de-duplication key.
	cf_soldier_spawner.rescue_trigger_last_log <- "";
}

// v1.7.0-exp1 dropped the mortal_mode test here and in ArmProgressionBypass,
// reasoning that a follower is on team 2 whatever the !cfmortal toggle says and
// so was the one soldier the bypass refused to help. **That was exactly
// backwards and it destroyed the followers it meant to protect** - see
// ApplyProgressionBypassTeamNow for the full account. -exp2 restores the test.
cf_soldier_spawner.IsProgressionBypassActive <- function()
{
	return cf_soldier_spawner.mortal_mode
		&& Time() < cf_soldier_spawner.progression_bypass_until;
}

// Apply the temporary team-4 state immediately instead of waiting for each
// soldier's next guard tick. The per-soldier cf_soldier_mortal flag is NOT
// changed, so normal team 2 vulnerability returns automatically afterward.
//
// v1.7.0-exp2: A FOLLOWER IS NEVER TOUCHED BY THE PROGRESSION BYPASS. This is
// the rule -exp1 was missing, and getting it wrong is what the author reported
// as "now it's buggy, keeps converting them! you destroyed the following
// soldiers."
//
// What -exp1 did: it dropped the mortal_mode gate on the bypass so that a
// follower - which is forced mortal/team 2 whatever the !cfmortal toggle says -
// would be covered by it. With Mortal Soldiers OFF, which is the author's own
// setting, that turned a system that had been completely inert into one running
// against the followers, and moving a follower to team 4 costs it precisely the
// name and AI this whole version exists to keep. It was self-defeating.
//
// The captured log shows it never even lapsed. Two reasons alternated at the
// poll rate on `quarantine`, before the finale had started:
//
//   progression bypass active: real survivor near finale radio ...
//   progression bypass active: all real survivors inside entire-team trigger ...
//   progression bypass active: real survivor near finale radio ...
//   ... 86 times
//
// and because the continuous-arm ceiling keyed its clock on the reason STRING,
// two alternating reasons reset that clock on every single poll and the 3-second
// cap could never engage. Followers sat on team 4 permanently. That ceiling is
// fixed in ArmProgressionBypass as well, but the ceiling was only ever the
// backstop - the rule below is the actual answer.
//
// And the rule is the same one the boarding watch already follows: the bypass
// exists for a soldier that CANNOT satisfy a whole-team volume, because
// MakeStationary locks it to its post. A follower can - native survivor AI walks
// it in with the team, and if it falls behind, the left-behind recovery brings it
// to the player. It never needed this, so it never gets it.
cf_soldier_spawner.ApplyProgressionBypassTeamNow <- function()
{
	for ( local soldier; soldier = Entities.FindByClassname( soldier, "player" ); )
	{
		if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier ) || soldier.IsDead() )
			continue;
		if ( !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			continue;
		if ( !( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] ) )
			continue;
		// v1.7.0-exp2, the rule this function's comment is about.
		if ( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] )
			continue;

		// Preserve the existing safety behavior: team-changing a downed soldier
		// can strand it, and changing teams during an active pin makes the
		// attacker unable to finish the fight naturally.
		if ( soldier.IsIncapacitated() || cf_soldier_spawner.GetPinnedAttacker( soldier ) != null )
			continue;

		NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
		NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );
	}
}

cf_soldier_spawner.ArmProgressionBypass <- function( reason, duration )
{
	// v1.7.0-exp2: mortal_mode restored - see IsProgressionBypassActive.
	if ( !cf_soldier_spawner.mortal_mode || !cf_soldier_spawner.HasLiveMortalSoldiers() )
		return false;

	local now = Time();
	local wasActive = now < cf_soldier_spawner.progression_bypass_until;

	// A genuinely NEW reason always starts a fresh continuous-arm timer.
	// A same-reason recurrence only counts as "new" if the gap since
	// the window last expired is itself bigger than the whole cap -
	// i.e. a real, much-later re-occurrence (player left and came back),
	// not the same lingering presence. Deliberately does NOT reset just
	// because wasActive is momentarily false: live-confirmed 2026-07-23
	// this was the actual bug - a short-lived reason (the 0.35s finale-
	// radio-proximity grace) is close enough to this addon's own
	// 0.1-0.25s poll interval that ordinary scheduling jitter can let
	// the window lapse by a hair between polls, which read as "a brand
	// new occurrence" every single time and reset the cap timer before
	// it could ever reach 3 seconds - the cap never actually engaged for
	// that specific reason, exactly the one seen repeating indefinitely
	// in a live console.log.
	//
	// v1.7.0-exp2 removed the `reason != previous` half of this test, so that
	// two alternating reasons could no longer reset the clock every poll and
	// hold the window open forever. **v1.7.0-exp3 PUTS IT BACK.** The removal
	// was correct in the abstract and wrong in practice, and the trade it made
	// is the wrong way round:
	//
	//   - what an unbounded window costs: a player lingering by a used radio
	//     keeps a soldier holding a post immortal for as long as they stand
	//     there. Cosmetic, and the shipped behaviour for months.
	//   - what a working ceiling cost: The Parish bridge (c5m5), live-reported
	//     2026-08-12 - "it converts back and now can't progress because it is
	//     still mortal all the way." A blocked campaign.
	//
	// The reason the ceiling looked necessary in -exp2 was the 86-line runaway
	// on `quarantine`, and that runaway was only DAMAGING because -exp1 had put
	// followers inside the bypass. With followers excluded (see
	// ApplyProgressionBypassTeamNow) an unbounded window can only ever reach a
	// soldier holding a post, which is exactly the pre-1.7.0 situation. The
	// follower exclusion is the real fix; this ceiling was a second, unrequested
	// change riding along with it, and it broke a map.
	if ( cf_soldier_spawner.progression_bypass_reason != reason
		|| ( !wasActive && ( now - cf_soldier_spawner.progression_bypass_until ) > cf_soldier_spawner.progression_bypass_max_continuous ) )
		cf_soldier_spawner.progression_bypass_reason_since = now;

	// Hard ceiling: once the SAME reason has been continuously re-
	// arming for longer than any legitimate interaction should ever
	// take, stop granting further extensions and let the window lapse
	// on its own - a player lingering near an already-used radio/
	// button/entire-team trigger should not keep a mortal soldier
	// permanently immortal. This only blocks NEW extensions; a window
	// already granted still runs out normally rather than being cut
	// short mid-flight.
	if ( now - cf_soldier_spawner.progression_bypass_reason_since > cf_soldier_spawner.progression_bypass_max_continuous )
		return false;

	local newUntil = now + duration;
	if ( newUntil > cf_soldier_spawner.progression_bypass_until )
		cf_soldier_spawner.progression_bypass_until = newUntil;

	if ( !wasActive || cf_soldier_spawner.progression_bypass_reason != reason )
	{
		cf_soldier_spawner.progression_bypass_reason = reason;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] progression bypass active: " + reason
			+ " - eligible mortal soldiers temporarily moved to team 4." );
	}

	cf_soldier_spawner.ApplyProgressionBypassTeamNow();
	return true;
}

cf_soldier_spawner.GetProgressionEntityName <- function( entity )
{
	if ( entity == null || !entity.IsValid() )
		return "";
	try
	{
		return NetProps.GetPropString( entity, "m_iName" ).tolower();
	}
	catch ( error ) {}
	return "";
}

// Direct button/finale classes are always considered progression uses.
// Generic props/doors are included only when their targetname strongly
// suggests a map event, avoiding immortality flicker on ordinary pickups.
cf_soldier_spawner.IsLikelyProgressionUseEntity <- function( entity, classnameHint = null )
{
	local classname = classnameHint;
	if ( classname == null || classname == "" )
	{
		if ( entity == null || !entity.IsValid() )
			return false;
		classname = entity.GetClassname();
	}
	classname = classname.tolower();

	if ( classname == "trigger_finale"
		|| classname == "func_button"
		|| classname == "func_button_timed"
		|| classname == "point_script_use_target"
		|| classname == "momentary_rot_button" )
		return true;

	local name = cf_soldier_spawner.GetProgressionEntityName( entity );
	if ( name == "" )
		return false;

	local possibleMapControl = classname == "prop_dynamic"
		|| classname == "prop_dynamic_override"
		|| classname == "prop_physics"
		|| classname == "prop_door_rotating"
		|| classname == "func_door"
		|| classname == "func_door_rotating"
		|| classname == "func_movelinear";
	if ( !possibleMapControl )
		return false;

	local keywords = [
		"radio", "finale", "button", "switch", "lever", "gate",
		"bridge", "door", "lift", "elevator", "generator", "crane",
		"event", "panic", "escape", "rescue"
	];
	foreach ( keyword in keywords )
	{
		if ( name.find( keyword ) != null )
			return true;
	}
	return false;
}

cf_soldier_spawner.HandleProgressionUseEvent <- function( params, isActualUse )
{
	if ( !( "targetid" in params ) )
		return;

	if ( isActualUse && ( "userid" in params ) )
	{
		local user = GetPlayerFromUserID( params["userid"] );
		if ( !cf_soldier_spawner.IsRealProgressionSurvivor( user ) )
			return;
	}

	local target = null;
	try { target = EntIndexToHScript( params["targetid"] ); }
	catch ( error ) { return; }
	if ( target == null || !target.IsValid() )
		return;

	local classname = ( "classname" in params ) ? params["classname"] : target.GetClassname();
	if ( !cf_soldier_spawner.IsLikelyProgressionUseEntity( target, classname ) )
		return;

	// Once the finale has already started, using its radio/props should not
	// make the soldiers immortal during the actual holdout fight.
	//
	// v1.7.0-exp4. That early-out used to be unconditional, and it turned one
	// refused button press into a permanently unstartable finale. Live-reported
	// 2026-08-12 on The Parish bridge: "I spawned the mortal soldier inside the
	// safehouse and it says wait for the survivors to trigger the lowering
	// bridge."
	//
	// The trap is that the latch below cannot tell a use that STARTED the finale
	// from a use the map REFUSED. A team-2 mortal soldier standing in the start
	// safe room is an unaccounted-for survivor, so trigger_finale answers "Wait
	// for the other survivors" - and the +use still fires as a game event, so the
	// latch sets anyway. From that moment the soldier is stranded: this early-out
	// blocks every retry from arming, and the radio-proximity pre-arm is disabled
	// too (it is gated on !progression_finale_started in UpdateProgressionBypass).
	// Nothing can ever move that soldier off team 2 again, so the answer is "wait
	// for the other survivors" forever. Nothing about the addon looks broken from
	// the outside; the soldier simply never converts again.
	//
	// So a real +use on a trigger_finale, while the only evidence the finale ever
	// started is an earlier +use of the same kind, is now read as what it plainly
	// is - the player trying again because the first attempt did nothing. The
	// latch is dropped, the pre-arm comes back, and this press gets its window.
	//
	// Narrow on purpose. It requires an ACTUAL press (an aim-hint cannot do it),
	// and it will not touch a latch backed by real evidence: the native
	// finale_start event clears progression_finale_started_by_use, and a ready
	// rescue vehicle is proof on its own. That keeps the c5m5 flood this latch was
	// written for suppressed for the case that actually mattered - a player
	// standing near a spent radio during the holdout, doing nothing.
	if ( cf_soldier_spawner.progression_finale_started && classname.tolower() == "trigger_finale" )
	{
		local latchIsOnlyAnEarlierPress = cf_soldier_spawner.progression_finale_started_by_use
			&& !cf_soldier_spawner.progression_vehicle_ready;
		if ( !isActualUse || !latchIsOnlyAnEarlierPress )
			return;

		cf_soldier_spawner.progression_finale_started = false;
		cf_soldier_spawner.progression_finale_started_by_use = false;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] progression: trigger_finale used AGAIN with no sign the finale ever started"
			+ " - the earlier press was refused (a mortal soldier in the safe room reads as a survivor who has not arrived)."
			+ " Dropping the finale-started latch and re-enabling the radio pre-arm so this press can convert the soldiers." );
	}

	local label = isActualUse ? "survivor used " : "survivor targeted ";
	cf_soldier_spawner.ArmProgressionBypass(
		label + classname,
		isActualUse ? cf_soldier_spawner.progression_use_grace : 0.6 );

	// An ACTUAL +use on a trigger_finale IS the finale starting - latch
	// that here as a fallback for the OnGameEvent_finale_start signal.
	// Live-confirmed 2026-07-23 on The Parish bridge (c5m5, a gauntlet
	// finale): the native finale_start game event never fired (console
	// showed "Initiating Gauntlet" and the escape genuinely began, yet
	// the "real survivor near finale radio" proximity pre-arm kept
	// flooding indefinitely afterward), so progression_finale_started
	// stayed false and the pre-arm never shut off. Because the soldier
	// spawns in the safehouse right next to the radio, "near the
	// soldier" == "near the radio" == perpetual re-arming, which the
	// continuous-arm cap then turned into a visible immortal/mortal
	// flicker every few seconds. This latch stops the proximity pre-arm
	// (gated behind !progression_finale_started in UpdateProgressionBypass)
	// the moment the finale is actually triggered - the arming above
	// still fired for THIS use, so triggering itself is never blocked;
	// only the post-trigger perpetual re-arm is. Deliberately keyed on a
	// real +use (isActualUse), not the mere aim-hint use_target, so
	// merely looking at the radio can't prematurely disable the pre-arm.
	//
	// v1.7.0-exp4 records HOW the latch was set. A +use is only ever a guess that
	// the finale started - the map may have refused the press outright - so it is
	// marked provisional here and the block above is allowed to withdraw it on the
	// next press. A latch from the native finale_start event is real evidence and
	// clears this flag, making it permanent.
	if ( isActualUse && classname.tolower() == "trigger_finale" )
	{
		cf_soldier_spawner.progression_finale_started = true;
		cf_soldier_spawner.progression_finale_started_by_use = true;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] progression: trigger_finale used - latching finale-started (native finale_start may not fire on gauntlet finales); radio-proximity pre-arm now disabled." );
	}
}

cf_soldier_spawner.IsAnyRealSurvivorNearFinaleRadio <- function()
{
	local maxSqr = cf_soldier_spawner.progression_finale_near_distance
		* cf_soldier_spawner.progression_finale_near_distance;

	for ( local finale; finale = Entities.FindByClassname( finale, "trigger_finale" ); )
	{
		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( !cf_soldier_spawner.IsRealProgressionSurvivor( player ) )
				continue;
			if ( ( player.GetOrigin() - finale.GetOrigin() ).LengthSqr() <= maxSqr )
				return true;
		}
	}
	return false;
}

cf_soldier_spawner.AreAllRealSurvivorsInsideProgressionTrigger <- function( trigger )
{
	local foundRealSurvivor = false;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !cf_soldier_spawner.IsRealProgressionSurvivor( player ) )
			continue;

		foundRealSurvivor = true;
		if ( !cf_soldier_spawner.IsInsideTriggerBounds( trigger, player, 24 ) )
			return false;
	}
	return foundRealSurvivor;
}

cf_soldier_spawner.HasEligibleMortalSoldierOutsideTrigger <- function( trigger )
{
	for ( local soldier; soldier = Entities.FindByClassname( soldier, "player" ); )
	{
		if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier ) || soldier.IsDead() )
			continue;
		if ( !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			continue;
		if ( !( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] ) )
			continue;
		// v1.7.0-exp2: a follower standing outside the volume is not a reason to
		// arm anything - the bypass would skip it anyway (see
		// ApplyProgressionBypassTeamNow), so counting it here only opened a
		// window that could not do any work and flooded the log doing it.
		if ( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] )
			continue;
		if ( soldier.IsIncapacitated() || cf_soldier_spawner.GetPinnedAttacker( soldier ) != null )
			continue;

		if ( !cf_soldier_spawner.IsInsideTriggerBounds( trigger, soldier, 24 ) )
			return true;
	}
	return false;
}

// 2026-07-24: info_changelevel added, live-reported bug. Everything
// above this point (round resolution, finale boarding, generic
// trigger_multiple/trigger_once gates - radios, bridges, gates) only
// ever covered the FINALE side of progression. The much more common
// case - an ordinary END-OF-CHAPTER safe room, not a finale - was never
// touched at all: user-reported that with Mortal Soldiers on and a
// soldier still alive, reaching an ordinary safehouse and closing the
// door does not advance to the next map. Root cause confirmed against
// Valve's own mapping docs: an ordinary chapter transition is NOT built
// on trigger_multiple/trigger_once at all - it's a completely separate
// entity classname, info_changelevel, and the native engine check is
// "every survivor standing inside this brush, checkpoint door closed."
// A stationary mortal soldier (locked to its post by MakeStationary,
// same reason it can never walk into the finale rescue vehicle either)
// permanently fails that native "every survivor inside" check the exact
// same way an unconverted mortal soldier permanently failed the finale
// boarding check before that fix existed - except every one of this
// addon's existing progression scans only ever looked at
// trigger_multiple/trigger_once, so info_changelevel was silently
// invisible to all of them until now.
//
// info_changelevel has no m_iEntireTeam property to gate on (unlike the
// generic trigger_multiple/trigger_once case) - by definition every
// info_changelevel on the map already IS a whole-team requirement, so it
// is scanned unconditionally instead (requiresEntireTeamFlag = false).
// m_bDisabled is also skipped for it below for the same reason true of
// m_iEntireTeam: not meaningfully applicable to this classname, and a
// failed property read must never silently exclude it the way it
// correctly does for an ordinary optional trigger.
cf_soldier_spawner.FindBlockingEntireTeamTrigger <- function()
{
	// Finale rescue boarding already has its own safer permanent conversion
	// path in cf_autospawn. Never compete with it once the vehicle is ready.
	//
	// v1.7.0-exp1 deleted this early-out so that an entire-team gate met during
	// a gauntlet escape would still be handled for the followers it had just
	// stopped converting. -exp2 puts it back, because followers are no longer
	// eligible for the bypass at all (see ApplyProgressionBypassTeamNow) and
	// posted soldiers are already permanently converted by the time the vehicle
	// is ready - so with followers out of scope there is nothing left for it to
	// do here except add risk and log noise. A follower that ends up outside the
	// outro volume is walked in by native AI, exactly as it boards the rescue.
	if ( cf_soldier_spawner.progression_vehicle_ready )
		return null;

	local triggerClasses = [
		{ classname = "trigger_multiple", requiresEntireTeamFlag = true },
		{ classname = "trigger_once", requiresEntireTeamFlag = true },
		{ classname = "info_changelevel", requiresEntireTeamFlag = false }
	];
	foreach ( entry in triggerClasses )
	{
		for ( local trigger; trigger = Entities.FindByClassname( trigger, entry.classname ); )
		{
			if ( entry.requiresEntireTeamFlag )
			{
				try
				{
					if ( NetProps.GetPropInt( trigger, "m_iEntireTeam" ) != 2 )
						continue;
				}
				catch ( error )
				{
					continue;
				}

				// m_bDisabled is not exposed consistently on every trigger build.
				// Treat a missing prop as unknown/enabled instead of discarding every
				// otherwise-valid trigger from the generic fallback.
				try
				{
					if ( NetProps.GetPropInt( trigger, "m_bDisabled" ) != 0 )
						continue;
				}
				catch ( error ) {}
			}

			if ( !cf_soldier_spawner.AreAllRealSurvivorsInsideProgressionTrigger( trigger ) )
				continue;
			if ( !cf_soldier_spawner.HasEligibleMortalSoldierOutsideTrigger( trigger ) )
				continue;
			return trigger;
		}
	}
	return null;
}

// Hook the earliest practical map-I/O signal for entire-team volumes. When
// the last real survivor enters, OnStartTouch is normally processed before
// the map consumes OnEntireTeamStartTouch. Moving eligible soldiers to team
// 4 inside this callback gives the native check the correct roster in that
// same interaction. The polling fallback below remains for already-touching
// players, unusual output order, and dynamically enabled triggers.
//
// info_changelevel included here too, same reasoning and same
// requiresEntireTeamFlag=false gating as FindBlockingEntireTeamTrigger's
// own comment above - if OnStartTouch turns out unsupported on this
// classname the hook attempt is harmless (ConnectOutput just never
// fires), and the 0.1s poll in FindBlockingEntireTeamTrigger already
// covers it regardless, same fallback relationship as every other
// trigger class here.
cf_soldier_spawner.HookProgressionEntireTeamTriggers <- function()
{
	local triggerClasses = [
		{ classname = "trigger_multiple", requiresEntireTeamFlag = true },
		{ classname = "trigger_once", requiresEntireTeamFlag = true },
		{ classname = "info_changelevel", requiresEntireTeamFlag = false }
	];
	foreach ( entry in triggerClasses )
	{
		for ( local trigger; trigger = Entities.FindByClassname( trigger, entry.classname ); )
		{
			if ( entry.requiresEntireTeamFlag )
			{
				try
				{
					if ( NetProps.GetPropInt( trigger, "m_iEntireTeam" ) != 2 )
						continue;
				}
				catch ( error )
				{
					continue;
				}
			}

			if ( !trigger.ValidateScriptScope() )
				continue;
			local scope = trigger.GetScriptScope();
			if ( ( "cf_progression_entireteam_hooked" in scope )
				&& scope["cf_progression_entireteam_hooked"] )
				continue;

			scope["CFProgressionEntireTeamStartTouch"] <- function()
			{
				try
				{
					// Restored in v1.7.0-exp2 alongside its twin in
					// FindBlockingEntireTeamTrigger - read that comment.
					if ( cf_soldier_spawner.progression_vehicle_ready )
						return;
					if ( !cf_soldier_spawner.AreAllRealSurvivorsInsideProgressionTrigger( self ) )
						return;
					if ( !cf_soldier_spawner.HasEligibleMortalSoldierOutsideTrigger( self ) )
						return;

					cf_soldier_spawner.ArmProgressionBypass(
						"entire-team trigger OnStartTouch",
						cf_soldier_spawner.progression_trigger_grace );
				}
				catch ( error )
				{
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] progression OnStartTouch hook error: " + error );
				}
			}
			trigger.ConnectOutput( "OnStartTouch", "CFProgressionEntireTeamStartTouch" );
			scope["cf_progression_entireteam_hooked"] <- true;
		}
	}
}

// Called from every soldier guard, but globally throttled so the map scan
// runs only once per 0.1 seconds regardless of soldier count.
cf_soldier_spawner.UpdateProgressionBypass <- function()
{
	// v1.7.0-exp2: restored, exactly as it was before -exp1 moved it.
	if ( !cf_soldier_spawner.mortal_mode )
	{
		cf_soldier_spawner.progression_bypass_until = 0.0;
		return;
	}

	local now = Time();
	if ( now >= cf_soldier_spawner.progression_hook_scan_next )
	{
		cf_soldier_spawner.progression_hook_scan_next = now + 5.0;
		cf_soldier_spawner.HookProgressionEntireTeamTriggers();
	}
	if ( now < cf_soldier_spawner.progression_scan_next )
		return;
	cf_soldier_spawner.progression_scan_next = now + 0.1;

	// Pre-arm before the instant +USE check. This is what makes a normal
	// finale radio reliable even if player_use itself arrives too late in the
	// same frame: approaching the trigger_finale has already removed the
	// stationary soldiers from the survivor roster.
	if ( !cf_soldier_spawner.progression_finale_started
		&& !cf_soldier_spawner.progression_vehicle_ready
		&& cf_soldier_spawner.IsAnyRealSurvivorNearFinaleRadio() )
	{
		cf_soldier_spawner.ArmProgressionBypass( "real survivor near finale radio", 0.35 );
	}

	local trigger = cf_soldier_spawner.FindBlockingEntireTeamTrigger();
	if ( trigger == null )
		return;

	if ( !cf_soldier_spawner.ArmProgressionBypass(
		"all real survivors inside entire-team trigger",
		cf_soldier_spawner.progression_trigger_grace ) )
		return;

	// REMOVED 2026-07-23, live-crash: this called EntFireByHandle() to
	// force the trigger to re-test for currently-touching entities right
	// after the team-4 writes above, in case changing the roster while
	// everyone's already standing inside doesn't synthesize a fresh touch
	// edge on its own. EntFireByHandle is not a valid global function on
	// this L4D2 VScript build ("the index 'EntFireByHandle' does not
	// exist") - live-confirmed crashing repeatedly during L4D1 campaign
	// radio calls specifically (the entire-team trigger_multiple path,
	// not the func_button path L4D2 maps use), aborting the WHOLE guard-
	// think tick early every time it fired (every ~0.1s poll for as long
	// as the blocking condition held) - the likely real cause of the
	// separately-reported audio stutter after triggering a finale, not
	// just console spam. This was always a minor edge-case nicety, not
	// core functionality - the OnStartTouch hook plus the repeated
	// ArmProgressionBypass calls already happening every poll while the
	// condition holds still cover the common case. Removed outright
	// rather than gambling on another unconfirmed API for a marginal
	// benefit.
}

// True while at least one alive mortal soldier exists anywhere - the
// entity-scope scan (not just spawned[]) for the usual script-reload
// reason: restarts wipe spawned[] but not real player entities.
// excludeFollowers (v1.7.0) narrows it to soldiers HOLDING A POST - the ones the
// boarding watch still has to convert by force on a map whose rescue volume it
// cannot identify. Kept as an argument on this function rather than a second
// near-identical scan, since every caller wants the same walk.
cf_soldier_spawner.HasLiveMortalSoldiers <- function( excludeFollowers = false )
{
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
			continue;

		local scope = player.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			continue;
		if ( !( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] ) )
			continue;
		if ( excludeFollowers && ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] )
			continue;
		if ( !IsPlayerABot( player ) || player.IsDead() )
			continue;

		return true;
	}

	return false;
}

// True once every CONSCIOUS real survivor (team 2, not one of our
// soldiers) is inside the boarding trigger. Live-corrected 2026-07-23:
// this used to also require an incapacitated survivor to be inside the
// trigger (or dead) before returning true, on the assumption that the
// native engine itself waits for an incapacitated straggler the same
// way it waits for a conscious one - user-confirmed live that vanilla
// L4D2 does NOT wait for this: the vehicle can leave and abandon a
// live-but-incapacitated straggler left behind, no death required. That
// assumption being wrong was the actual bug behind a live-reported
// stuck finale: with a mortal soldier alive and standing, and one real
// teammate incapacitated and left behind, the vehicle correctly ignores
// the incapacitated teammate (matching real engine behavior) but still
// waits on the mortal soldier, since the engine can't tell it apart
// from a real survivor - and this function was refusing to convert the
// soldier to team 4 until the ALREADY-IGNORED straggler either boarded
// or died, needlessly prolonging the exact block this whole system
// exists to remove. Now an incapacitated real survivor is treated the
// same as a dead one - skipped outright, never required to be inside
// the trigger. If NO real survivor is left conscious/alive at all this
// still returns true as well: the round is a wipe either way, and
// converting the soldiers to team 4 then means a lone mortal soldier
// can't hold the failed-finale state open after the actual team is gone.
cf_soldier_spawner.AreAllRealSurvivorsAboard <- function( trigger )
{
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() )
			continue;
		if ( NetProps.GetPropInt( player, "m_iTeamNum" ) != 2 )
			continue;
		if ( player.IsDead() || player.IsIncapacitated() )
			continue;
		if ( player.ValidateScriptScope() && ( "cf_soldier_bot" in player.GetScriptScope() ) )
			continue;

		if ( !cf_soldier_spawner.IsInsideTriggerBounds( trigger, player, 24 ) )
			return false;
	}

	// No conscious real survivor outside the trigger - either everyone
	// boarded, everyone left alive is incapacitated, or nobody's left
	// alive (wipe); convert in every case.
	return true;
}

// True once every real team-2 survivor (not one of our soldiers) is
// either incapacitated or dead - including the case where none are alive
// at all (a wipe). Same headcount problem as AreAllRealSurvivorsAboard
// above, applied to the whole-round "is the team down" case instead of
// just the finale boarding check: a mortal soldier left alive and
// standing counts as a conscious team-2 survivor to the engine, which
// blocks whatever native logic depends on "is anyone still up" (e.g. the
// round never resolving to a wipe) for as long as that soldier keeps
// fighting. This only reads state - CFSoldierGuardThink is what actually
// converts a soldier once this returns true.
cf_soldier_spawner.AreAllRealSurvivorsDownOrDead <- function()
{
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() )
			continue;
		if ( NetProps.GetPropInt( player, "m_iTeamNum" ) != 2 )
			continue;
		if ( player.ValidateScriptScope() && ( "cf_soldier_bot" in player.GetScriptScope() ) )
			continue;

		if ( player.IsDead() )
			continue;
		if ( !player.IsIncapacitated() )
			return false;
	}

	return true;
}

// Squared distance from `soldier` to the nearest alive real survivor
// (team 2, not one of our own soldiers) - null if none exist (a wipe),
// since there's no real-team reference point to measure against then.
// Used only for the mortal_distance_suspend/_resume dodge below - unlike
// AreAllRealSurvivorsDownOrDead this deliberately does NOT exclude
// incapacitated survivors, since a downed-but-alive teammate is still a
// real position the engine's catchup mechanic cares about.
cf_soldier_spawner.NearestRealSurvivorDistanceSqr <- function( soldier )
{
	local best = null;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() )
			continue;
		if ( NetProps.GetPropInt( player, "m_iTeamNum" ) != 2 )
			continue;
		if ( player.ValidateScriptScope() && ( "cf_soldier_bot" in player.GetScriptScope() ) )
			continue;
		if ( player.IsDead() )
			continue;

		local d = ( player.GetOrigin() - soldier.GetOrigin() ).LengthSqr();
		if ( best == null || d < best )
			best = d;
	}
	return best;
}

// A mortal soldier (team 2) is a real survivor, so one still alive at
// the finale counts toward the "everyone aboard" roster - and
// MakeStationary guarantees it can never walk into the boarding trigger
// itself, so left team 2 it would hold the rescue vehicle forever.
//
// History of failed approaches (2026-07-16/17), do NOT retry either:
// 1. Kill the soldier in place as a team-2 death - the finale roster
//    did not resolve the slot; campaign still wouldn't finish.
// 2. Teleport it into the boarding trigger volume, wait 0.3s for the
//    engine to register it as boarded, then delete the entity - live
//    testing showed the FinaleSpawn squad despawning right after spawn
//    and then a full game crash. Deleting a team-2 survivor entity the
//    finale director just registered as boarded is not survivable.
//
// The working approach (live-proven in v1.2.7) deletes NOTHING: an
// alive mortal soldier is simply converted back to an immortal team-4
// holdout soldier in place. Team 4 is invisible to the boarding roster
// (proven by every immortal build since v1.2.x - team-4 soldiers have
// never gated a finale), so the vehicle leaves normally while the
// soldier keeps fighting at its post, then gets swept by the same paths
// that always handled immortal soldiers (vehicle_leaving for finale
// squads, round_start_post_nav otherwise). A dead mortal soldier is
// left completely untouched - a genuine team-2 death already resolves
// its roster slot (confirmed live), and removing a player corpse
// mid-finale is exactly the kind of entity deletion the working
// approach exists to avoid.
//
// v1.2.7.1 changes only WHEN this runs, not what it does. v1.2.7 ran it
// the moment finale_vehicle_ready fired, which forced FinaleSpawn squads
// to always spawn immortal (their whole life IS the boarding window).
// Now cf_autospawn's boarding-watch defers it until every real survivor
// is actually inside the boarding trigger (or none are left alive), so
// mortal soldiers - including mortal FinaleSpawn squads - stay
// damageable and killable for the entire boarding fight, and the
// conversion happens in the instant between "team ready to leave" and
// "engine's own departure check", which our team-2 soldiers would
// otherwise fail forever. Maps where the trigger can't be identified
// fall back to converting at vehicle-ready, exactly v1.2.7's behavior.
//
// Scans BOTH cf_soldier_spawner.spawned AND every live "player" entity's
// own script scope, same two-pass pattern CleanupAllSpawned() already
// uses and for the identical confirmed reason: a restart (including a
// mid-finale team wipe) re-executes this addon's scripts, which resets
// the in-memory spawned[] array back to empty, but does NOT touch actual
// engine-level player entities - a mortal soldier that predates a restart
// can be standing on the map, alive, team 2, with zero tracking in
// spawned[]. Scanning spawned[] alone would silently miss it here.
// v1.7.0 adds includeFollowers, defaulting to the old all-inclusive behavior.
// Passing false converts only the soldiers HOLDING A POST, which is the whole
// point of the distinction: MakeStationary locks a posted soldier to its spot,
// so it can never walk into a boarding volume and has to be taken off the
// roster by force. A FOLLOWER has none of that - it is a team-2 survivor bot
// running native AI, and native AI drives it into the rescue vehicle by itself.
//
// Live-reported 2026-08-12 against "Necro Virus Facility" (map quarantine),
// with the same shape confirmed by source against "Energy Crisis" (ec05_quarry)
// - both are maps where FindRescueTrigger cannot single out a boarding volume,
// so the watch's immediate fallback converted the entire squad at vehicle-ready
// and the reporter watched their followers go quiet mid-run: no name (the
// nameplate and health bar are team-2 HUD elements), no follow AI, no orders
// obeyed, recoverable only by toggling hold and follow again. That is precisely
// this conversion landing on a soldier that never needed it.
cf_soldier_spawner.ConvertLiveMortalSoldiers <- function( reason, includeFollowers = true )
{
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] converting live mortal soldiers back to immortal team 4 (" + reason + ")"
		+ ( includeFollowers ? "." : " - followers excluded, they board on their own." ) );
	local convertedCount = 0;

	local ConvertMortalSoldier = function( soldier, convertFollowers )
	{
		if ( !IsPlayerABot( soldier ) )
			return false;

		if ( soldier.IsDead() )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG]   mortal soldier entIndex=" + soldier.GetEntityIndex()
				+ " is already dead - leaving it untouched (a real team-2 death resolves its roster slot on its own)." );
			return false;
		}

		// Clearing the cached mortal flag first makes every later path
		// (guard-think team re-assert, CleanupSoldier, repeat runs of this
		// scan) treat it as a plain immortal soldier from here on.
		local scope = soldier.GetScriptScope();
		local following = ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"];
		if ( following && !convertFollowers )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG]   mortal soldier entIndex=" + soldier.GetEntityIndex()
				+ " is following - left on team 2 with its name and native AI intact; it can reach the rescue on its own." );
			return false;
		}

		scope["cf_soldier_mortal"] <- false;
		NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
		NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );

		// v1.7.0. A team write on its own does not change which AI a bot is
		// running - ToggleSoldierFollow's own comment spells that out, and it is
		// why the follow handover is team-then-RESET rather than a team write
		// alone. Converting a follower without the reset left it on team 4 while
		// still running survivor-follow AI: no nameplate, no leader it is allowed
		// to follow, nothing to fall back on. The reset makes it re-read team 4
		// and hold where it stands like any other immortal soldier, which is at
		// least a soldier that fights. Only issued for a follower - a posted
		// soldier is already running the team-4 holdout AI this would re-select.
		if ( following )
			CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG]   converted mortal soldier entIndex=" + soldier.GetEntityIndex()
			+ " to team 4 - off the boarding roster, keeps fighting until the normal sweep." );
		return true;
	}

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] ) )
			continue;

		if ( ConvertMortalSoldier( soldier, includeFollowers ) )
			convertedCount++;
	}

	// Second pass: catch a mortal soldier that survived a restart with no
	// tracking left at all - same fallback CleanupAllSpawned() already
	// relies on (see that function's own comment for the full explanation).
	// First-pass conversions cleared their mortal flag, so they're
	// naturally skipped here.
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
			continue;

		local scope = player.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			continue;
		if ( !( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] ) )
			continue;

		if ( ConvertMortalSoldier( player, includeFollowers ) )
			convertedCount++;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] converted " + convertedCount + " live mortal soldier(s) to team 4." );
}
