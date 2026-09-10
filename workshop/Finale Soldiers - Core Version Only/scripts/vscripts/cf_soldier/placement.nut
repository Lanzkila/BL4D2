//-----------------------------------------------------
// Finale Soldiers - placement
//-----------------------------------------------------
// Deciding WHERE a soldier appears and keeping the real survivors unharmed
// while it gets there. Two spawn styles live here: the L4D2 native
// Passing-survivor path and the L4D1 Admin System / VSLib extra-bot path,
// plus the shared geometry work both need.
//
//   geometry     crosshair-forward origin, ground snap, crouch clearance,
//                trace interpretation, defib revival ground snap
//   survivors    pre-spawn state capture/restore, accidental-teleport
//                recovery, temporary character tracking and reset
//   character 4  the juggling the extra-bot path requires, including the
//                duplicate-holder reduction added by 0dfa910
//
// Reads the manual_spawn_*, floor_offset, standing_clearance_required, and
// character4_* fields from the controller. Bidirectional with lifecycle.nut
// (10 calls out, 19 in) - per plan §6 that is safe and is not de-cycled,
// because every call resolves against the root table at call time.
//
// Attaches to the cf_soldier_spawner root-table object; include order does
// not matter (see docs/REFACTOR_MODULE_PLAN.md).

cf_soldier_spawner.GetSpawnOwner <- function()
{
	local fallback = null;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !player.IsSurvivor() || player.IsDead() || player.IsDying() )
			continue;

		if ( fallback == null )
			fallback = player;

		if ( !IsPlayerABot( player ) )
			return player;
	}

	return fallback;
}

cf_soldier_spawner.CaptureSurvivorState <- function()
{
	local snapshot = {};
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
			continue;

		local userid = player.GetPlayerUserId();
		if ( userid == 0 )
			continue;

		snapshot[ userid.tostring() ] <-
		{
			entity_index = player.GetEntityIndex(),
			team = NetProps.GetPropInt( player, "m_iTeamNum" ),
			initial_team = NetProps.GetPropInt( player, "m_iInitialTeamNum" ),
			character = NetProps.GetPropInt( player, "m_survivorCharacter" ),
			glow = NetProps.GetPropInt( player, "m_bSurvivorGlowEnabled" ),
			// L4D1 survivor sets never move the real Bill out of the way of the
			// admin-spawn character-4 request (unlike the L4D2 branch, which
			// shifts an existing character-4 player to 8). When the engine
			// reuses Bill's entity for that request instead of making a new
			// one, it also relocates him to the spawn point. Capture origin and
			// angles here so RestorePreSpawnPlayer can put him back.
			origin = player.GetOrigin(),
			angles = player.GetAngles()
		};
	}

	return snapshot;
}

cf_soldier_spawner.RestorePreSpawnPlayer <- function( userid, spawnData, player )
{
	local spawnKey = spawnData.id.tostring();
	if ( !( spawnKey in cf_soldier_spawner.spawn_snapshots ) )
		return false;

	local userKey = userid.tostring();
	local snapshot = cf_soldier_spawner.spawn_snapshots[ spawnKey ];
	local saved = null;

	// The engine can reuse a survivor entity while changing the userid seen by
	// player_spawn. Match the original entity index as a fallback so a human
	// survivor can never slip through and be configured as a soldier.
	if ( userKey in snapshot )
	{
		saved = snapshot[ userKey ];
	}
	else
	{
		local playerEntityIndex = player.GetEntityIndex();
		foreach ( snapshotKey, candidate in snapshot )
		{
			if ( ( "entity_index" in candidate ) && candidate.entity_index == playerEntityIndex )
			{
				saved = candidate;
				break;
			}
		}
	}

	if ( saved == null )
		return false;
	NetProps.SetPropInt( player, "m_iTeamNum", saved.team );
	NetProps.SetPropInt( player, "m_iInitialTeamNum", saved.initial_team );
	NetProps.SetPropInt( player, "m_survivorCharacter", saved.character );
	NetProps.SetPropInt( player, "m_bSurvivorGlowEnabled", saved.glow );

	// Undo the position/angle move the engine made when it reused this
	// player's entity for the admin-spawn request instead of creating a
	// new one. This is what stops Bill (or whoever got reused) from
	// staying teleported at the soldier's intended spawn point.
	if ( "origin" in saved )
		player.SetOrigin( saved.origin );
	if ( "angles" in saved )
		player.SetAngles( saved.angles );
	NetProps.SetPropVector( player, "m_vecAbsVelocity", Vector() );
	player.SetVelocity( Vector( 0, 0, 0 ) );
	return true;
}

cf_soldier_spawner.RestoreAccidentallyTeleportedSurvivors <- function( spawnData )
{
	local spawnKey = spawnData.id.tostring();
	if ( !( spawnKey in cf_soldier_spawner.spawn_snapshots ) || spawnData.origin == null )
		return;

	local snapshot = cf_soldier_spawner.spawn_snapshots[ spawnKey ];
	local nearSpawnDistanceSqr = 96 * 96;
	local meaningfulMoveDistanceSqr = 64 * 64;

	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
			continue;

		local userid = player.GetPlayerUserId();
		if ( userid == 0 )
			continue;

		local userKey = userid.tostring();
		if ( !( userKey in snapshot ) )
			continue;

		local saved = snapshot[ userKey ];
		if ( !( "origin" in saved ) || !( "angles" in saved ) )
			continue;

		local currentOrigin = player.GetOrigin();
		local movedDistanceSqr = ( currentOrigin - saved.origin ).LengthSqr();
		local spawnDistanceSqr = ( currentOrigin - spawnData.origin ).LengthSqr();

		// Only rewind an existing survivor that was genuinely displaced onto
		// the new soldier's spawn point. Normal nearby players are untouched.
		if ( movedDistanceSqr < meaningfulMoveDistanceSqr || spawnDistanceSqr > nearSpawnDistanceSqr )
			continue;

		player.SetOrigin( saved.origin );
		player.SetAngles( saved.angles );
		NetProps.SetPropVector( player, "m_vecAbsVelocity", Vector() );
		player.SetVelocity( Vector( 0, 0, 0 ) );
	}
}

// FinaleSpawn's vehicle-arrival crouch (Blood Harvest's low-clearance
// farmhouse truck, etc.) - a real upward trace from the floor at a given
// point, NOT a guess based on the boarding trigger's own bounding-box
// height. That earlier approach only worked when there actually was an
// auto-detected trigger to measure, so a hand-marked !cfmarkvehicle
// override (no trigger reference at all) had no way to know it needed
// crouching short of a manual tag on the mark command itself - live-
// tested 2026-07-21 and found not useful/intended by the user ("crouching
// should be automatic... they should crouch when they are on a vehicle
// that is not suitable for standing up"). A real trace works identically
// for BOTH an auto-detected trigger anchor and a hand-marked override,
// no per-map data or manual flag needed either way.
cf_soldier_spawner.NeedsCrouchAt <- function( origin )
{
	return cf_soldier_spawner.MeasureStandingClearance( origin )
		< cf_soldier_spawner.standing_clearance_required;
}

// How much headroom there actually is above a floor point, in units, capped at
// clearance_probe_height.
//
// Split out of NeedsCrouchAt in v2.3.4-exp3 for two reasons, both from the live
// log of exp2. The crouch itself was confirmed working - `entIndex=5 has no
// standing clearance at (..., 491.05) - crouching`, and the matching stand-up
// on the way out - while the same build left soldiers standing with their heads
// in the ceiling on top of a bank of filing cabinets in a different room.
//
// 1. The old test traced only as far as the threshold, so a failure told us
//    nothing about how much room there really was. It now measures, and
//    UpdateLowCeilingCrouch logs the number, so the next report carries the
//    actual gap instead of another guess.
// 2. The threshold it is compared against was too low - see
//    standing_clearance_required.
//
// The trace starts floor_offset-ish above the point for the same reason the old
// one did: a placement resting a unit or two inside the floor should not read
// as a ceiling. That offset is included in the returned figure, so the result is
// clearance measured from the soldier's feet.
cf_soldier_spawner.MeasureStandingClearance <- function( origin )
{
	local probe = cf_soldier_spawner.clearance_probe_height;
	local start = origin + Vector( 0, 0, 4 );
	local clearanceTrace =
	{
		start = start,
		end = start + Vector( 0, 0, probe ),
		mask = 16387
	};
	TraceLine( clearanceTrace );

	if ( !( "fraction" in clearanceTrace ) )
		return 4.0 + probe;

	return 4.0 + ( clearanceTrace.fraction * probe );
}

// Low-ceiling posture, live-reported 2026-09-02: soldiers in a room with a
// ceiling low enough to walk under but too low to stand up in "teleport their
// head into the ceiling and stop functioning ... it looks like a barnacle got
// them."
//
// That description is a standing hull placed where a standing hull does not
// fit. Every soldier placement in this addon - the spawn itself, the walk-back
// teleport home, the stall recovery, the follower stuck recovery - sets an
// origin at FLOOR level and leaves the posture alone, so under a normal
// ceiling the hull has room and under a low one it ends up intersecting the
// ceiling brush. The engine's own stuck resolution then pushes the entity UP
// out of the solid it is embedded in, which is exactly the "hoisted into the
// ceiling, dangling, dead to all input" the report describes.
//
// The fix is the posture the game itself uses for the same problem, and the
// one the vehicle-arrival path (SetupSoldier's cf_soldier_forced_duck) has
// used since v1.2: duck. A duck hull fits under the clearance NeedsCrouchAt
// rejects, so the soldier stands in the low room the way a player does rather
// than being placed into the ceiling above it.
//
// Held state, not a one-shot: the soldier can WALK into a low-ceiling area
// long after it spawned, and must stand back up on the way out. The scope flag
// records that this module - not the vehicle-arrival path - owns the IN_DUCK
// bit right now, so the release only ever clears a duck this function forced.
// Removes the hover a spawn is placed with.
//
// Every placement in this addon adds floor_offset (4 units) so a body is never
// created a fraction inside the floor, and every one of them then relies on
// gravity to close that gap. That is the "he is actually floating in air then
// fixes on the floor" half of the exp4 report: the drop is real, it is just
// normally over within a tick or two. Where a standing hull does not fit, the
// settle never happens and the hover is what is left on screen.
//
// A survivor or a Special Infected is not dropped in - it is placed on the
// ground. This closes the gap at the moment of placement instead: a short trace
// straight down from the spawn point, and the body goes one unit above whatever
// it finds. The search is deliberately tiny - it is correcting a known 4-unit
// offset, not looking for a floor - so it cannot find a lower surface the way
// the v1.8.3 SnapOriginToGround did (see GetForwardSpawnOrigin's comment). If
// there is nothing within that range, or the point is buried, the original is
// returned untouched.
cf_soldier_spawner.SnapSpawnToFloor <- function( origin )
{
	local snapTrace =
	{
		start = origin,
		end = origin - Vector( 0, 0, cf_soldier_spawner.spawn_snap_search ),
		mask = 16387
	};
	TraceLine( snapTrace );

	if ( ( "startsolid" in snapTrace ) && snapTrace.startsolid )
		return origin;

	if ( !cf_soldier_spawner.TraceStoppedOnSomething( snapTrace ) || !( "pos" in snapTrace ) )
		return origin;

	return snapTrace.pos + Vector( 0, 0, 1 );
}

// Put the soldier in the ducked state outright, rather than asking it to duck.
//
// m_afButtonForced | IN_DUCK is a REQUEST. The engine reads it during movement
// simulation and runs a duck transition, and that transition is what has caused
// every float in this release series: with nothing underfoot it offsets the
// origin upward instead of shrinking the hull downward, and a soldier whose
// standing hull is already intersecting a ceiling never gets a grounded tick in
// which to run the transition safely at all. Live-reported after exp4: "every
// time we spawn the soldier he is actually floating in air then fixes on the
// floor when there is enough headroom - when there isn't, the fix on the floor
// doesn't apply so it stays floating."
//
// The engine's own duck state is a set of fields, and writing them directly sets
// the END state with no transition to run: the hull is ducked from the first
// frame the body exists, exactly the way a survivor or a Special Infected is
// spawned already standing rather than dropped in and settled. The button is
// still set alongside it, because the button is what KEEPS the posture across
// the engine's own movement updates; this just means the posture does not have
// to be acquired in mid-air first.
//
// Every write is individually guarded. These netprop paths are the least
// empirically verified assumption in this file (the same caveat IN_DUCK itself
// carries), and a wrong path name raises rather than returning null - which,
// inside SetupSoldier, would abort a spawn. A miss here costs the direct state
// and leaves the button behaving exactly as it did in exp4.
cf_soldier_spawner.ApplySoldierDuckState <- function( soldier, ducked )
{
	local applied = 0;

	try
	{
		NetProps.SetPropInt( soldier, "m_Local.m_bDucked", ducked ? 1 : 0 );
		applied++;
	}
	catch ( error ) {}

	try
	{
		NetProps.SetPropInt( soldier, "m_Local.m_bDucking", 0 );
		applied++;
	}
	catch ( error ) {}

	// A duck transition in flight would otherwise finish on the next movement
	// update and undo the state just written.
	try
	{
		NetProps.SetPropFloat( soldier, "m_Local.m_flDucktime", 0.0 );
		applied++;
	}
	catch ( error ) {}

	// FL_DUCKING, and this is the one that was missing for nine builds.
	//
	// m_Local.m_bDucked and its neighbours are the duck's own bookkeeping. The
	// flag on m_fFlags is the DECLARATION - it is what the engine's own
	// FinishDuck sets, and it is what everything downstream reads to answer "is
	// this player crouched": the animation state, the movement speed code, and
	// native bot locomotion. VSLib's IsDucking() checks exactly this flag and
	// nothing else, which is what identified the omission.
	//
	// Without it the hull is ducked but nothing downstream knows: the speed
	// logic never matches the posture, so a soldier spawned crouching walks
	// slowly when it is told to follow, and keeps walking as though crouched
	// after it stands up. Merged onto the exp6 base as the single fix exp10
	// contributed that exp6 lacked.
	try
	{
		local flags = NetProps.GetPropInt( soldier, "m_fFlags" );
		NetProps.SetPropInt( soldier, "m_fFlags", ducked
			? ( flags | cf_soldier_spawner.FL_DUCKING )
			: ( flags & ~cf_soldier_spawner.FL_DUCKING ) );
		applied++;
	}
	catch ( error ) {}

	return applied;
}

cf_soldier_spawner.UpdateLowCeilingCrouch <- function( soldier, scope, origin )
{
	local clearance = cf_soldier_spawner.MeasureStandingClearance( origin );
	local ducked = ( "cf_soldier_lowceiling_duck" in scope ) && scope.cf_soldier_lowceiling_duck;
	// Asymmetric on purpose: a standing soldier ducks below the requirement, and
	// a ducked one only stands up once it has clear room above that, so a
	// soldier on the boundary cannot oscillate. See standing_clearance_release.
	local needsCrouch = ducked
		? ( clearance < cf_soldier_spawner.standing_clearance_release )
		: ( clearance < cf_soldier_spawner.standing_clearance_required );

	if ( needsCrouch == ducked )
		return needsCrouch;

	// A duck in mid-air moves the body; a duck on the ground shrinks it. Source
	// keeps the feet planted when there is ground under them and shrinks the
	// hull from the top, but with nothing underfoot it offsets the ORIGIN by the
	// hull difference instead - the soldier rises. That is what exp1 shipped,
	// because it ducked before the soldier had settled, and it is the floating
	// the author reported.
	//
	// exp3 answered it by refusing to touch the button until FL_ONGROUND. That
	// is worse, and the exp3 live test shows why: a soldier placed where a
	// STANDING hull does not fit is pushed out of the ceiling by the engine on
	// the spot, so it is never on the ground, so the duck that would have made
	// it fit is never applied. It hangs there permanently. exp1 ducked too
	// early; exp3 ducked too late.
	//
	// The duck is applied whenever it is decided, airborne or not, and the lift
	// it may cause is CORRECTED instead of avoided: the point this decision was
	// made for is recorded as an anchor, and the guard think re-asserts it every
	// tick until the soldier is standing on the ground again or the window
	// expires (see the low-ceiling anchor block in CFSoldierGuardThink). The
	// soldier ducks, is snapped back to the floor point it was meant to occupy,
	// and settles there in a hull that fits.

	// The vehicle-arrival crouch owns the bit for its first tick and releases
	// it itself (CFSoldierGuardThink). Never clear a duck this module did not
	// set, and never fight that one while it is still in force.
	if ( !needsCrouch && ( "cf_soldier_forced_duck" in scope ) && scope.cf_soldier_forced_duck )
		return needsCrouch;

	local forced = NetProps.GetPropInt( soldier, "m_afButtonForced" );
	NetProps.SetPropInt( soldier, "m_afButtonForced", needsCrouch
		? ( forced | cf_soldier_spawner.IN_DUCK )
		: ( forced & ~cf_soldier_spawner.IN_DUCK ) );

	// The button asks; this sets. See ApplySoldierDuckState - without it the
	// posture has to be acquired through a transition, and a transition run in
	// mid-air moves the body instead of resizing it.
	local duckStateWrites = cf_soldier_spawner.ApplySoldierDuckState( soldier, needsCrouch );

	scope["cf_soldier_lowceiling_duck"] <- needsCrouch;
	// Where the soldier is supposed to be standing while this posture change
	// settles. Only a duck needs it - an unduck lowers the body if anything,
	// and a soldier standing up has room by definition.
	if ( needsCrouch )
		scope["cf_soldier_lowceiling_anchor"] <- origin;
	else if ( "cf_soldier_lowceiling_anchor" in scope )
		delete scope["cf_soldier_lowceiling_anchor"];
	// The freeze-solid movetype gate reads this: a soldier told to duck has to
	// stay on MOVETYPE_WALK long enough for the duck to actually be simulated,
	// or it would be frozen mid-stand under the ceiling it was ducking to fit.
	scope["cf_soldier_lowceiling_since"] <- needsCrouch ? Time() : 0.0;

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + soldier.GetEntityIndex()
		+ ( needsCrouch ? " has no standing clearance at " : " has standing clearance again at " )
		+ origin + " - headroom=" + clearance + " of " + cf_soldier_spawner.standing_clearance_required
		+ " needed (probe " + cf_soldier_spawner.clearance_probe_height + "), duckStateWrites="
		+ duckStateWrites + ", ducking="
		+ ( ( NetProps.GetPropInt( soldier, "m_fFlags" ) & cf_soldier_spawner.FL_DUCKING ) != 0 )
		+ " - " + ( needsCrouch ? "crouching." : "standing up." ) );

	return needsCrouch;
}

// Every soldier teleport goes through here so none of them can drop a standing
// hull into a ceiling - see UpdateLowCeilingCrouch. The posture is decided for
// the DESTINATION, and applied by the first grounded pass after the soldier has
// settled there; it is deliberately NOT forced on the tick of the move, because
// a duck applied in mid-air lifts the body rather than shrinking it.
//
// Velocity is zeroed for the same reason each of the call sites already did it
// individually: a teleport that keeps its old momentum immediately walks the
// soldier back off the point it was just recovered to. Re-issuing the bot
// command is left to the caller, which knows what the soldier should do next.
cf_soldier_spawner.TeleportSoldierTo <- function( soldier, scope, origin )
{
	// Posture for the DESTINATION, set before the body is moved there, so the
	// hull that arrives is the hull that fits. exp1 did this with the forced
	// button and floated the soldier, because the button starts a transition;
	// ApplySoldierDuckState writes the end state instead, which is safe to do
	// with the soldier still in the air (see UpdateLowCeilingCrouch).
	if ( cf_soldier_spawner.MeasureStandingClearance( origin )
		< cf_soldier_spawner.standing_clearance_required )
		cf_soldier_spawner.ApplySoldierDuckState( soldier, true );

	soldier.SetOrigin( origin );
	NetProps.SetPropVector( soldier, "m_vecAbsVelocity", Vector() );
	soldier.SetVelocity( Vector( 0, 0, 0 ) );

	// Bookkeeping for the destination: sets the button, records the anchor the
	// guard think holds until the soldier has settled, and logs the headroom.
	cf_soldier_spawner.UpdateLowCeilingCrouch( soldier, scope, origin );
}

// v1.2.2+defibdebug: user observed a defibbed soldier is sometimes
// slightly elevated - or noticeably higher, matching the "floats up the
// wall" seen in their screen recording - from the moment of revival,
// unlike a real survivor's own defib which always stands back up
// exactly on the ground. Theory: whatever position native ReviveByDefib
// (or, for the manual-fallback path, the corpse's own last position)
// leaves the entity at isn't always exactly ground-level, and nothing
// currently corrects that before the walk-back state machine (which
// assumes a normal, grounded starting point) takes over.
//
// This is DELIBERATELY NOT the old SnapOriginToGround (removed in
// v1.8.3, see GetForwardSpawnOrigin's own comment below) - that traced
// up to 512 units down from a never-before-verified point 120 units in
// front of the player, and live-testing found it could land on a LOWER,
// WRONG surface on complex geometry, locking a soldier's saved mark
// underground. This is a much narrower correction: max 56 units down
// from a position that's already roughly correct (an actual revival
// point, not a guessed one), matching a normal standing-hull-to-floor
// distance. If no floor is found that close, the original origin is
// returned untouched rather than guessing any further down.
cf_soldier_spawner.SnapDefibRevivalToGround <- function( origin )
{
	// Range history: 56 -> 200 -> 512 -> 128 units. The widening to 512 was
	// justified by matching GetForwardSpawnOrigin's range, on the reasoning
	// that this starts from an already-real revival position rather than a
	// guessed one and so carried no extra risk. Live-reported 2026-08-08:
	// it does. A defibbed soldier was landing "at least 300-500 units" from
	// its own body, and sometimes next to the reviver instead.
	//
	// Two separate faults, both fixed here.
	//
	// 1. `"pos" in groundTrace` was never a hit test. The comment on
	//    TraceStoppedOnSomething directly below this function spells this
	//    out - TraceLine fills `pos` with the trace's END POINT whether or
	//    not anything was hit, so a corpse lying over a gap, a stairwell, or
	//    a railing edge with no floor inside the trace range returned
	//    `origin - 512` and the revival was teleported the full range
	//    straight down. That is exactly the class of bug this same file
	//    already fixed once for the crosshair spawn (soldiers created
	//    hanging in the sky, 2026-07-27); this call site was simply never
	//    updated to use the real test.
	//
	// 2. Even on a genuine hit, 512 units is not a correction, it is a
	//    relocation. The evidence that motivated widening past 56 was a
	//    revival ~95 units above true ground, so 128 covers the real case
	//    with margin. Anything further down is a DIFFERENT surface - the
	//    floor below a walkway, the ground under a bridge - and the corpse's
	//    own position is the better answer.
	local groundTrace =
	{
		start = origin + Vector( 0, 0, 8 ),
		end = origin - Vector( 0, 0, 128 ),
		mask = 16387
	};
	TraceLine( groundTrace );

	if ( !cf_soldier_spawner.TraceStoppedOnSomething( groundTrace ) )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] defib revival ground snap found no floor within 128 units of "
			+ origin + " - leaving the revival where the body actually is." );
		return origin;
	}

	return groundTrace.pos + Vector( 0, 0, cf_soldier_spawner.floor_offset );
}

// Did this trace actually stop on something, or did it run its full
// length through open air?
//
// This exists because the "pos" in trace test used everywhere else in
// this file is NOT a hit test - TraceLine fills "pos" with the trace's
// END POINT whether or not anything was hit, so "pos" is present every
// time. That never mattered for the old traces (a short downward trace
// from a point 120 units in front of a standing player essentially
// always finds a floor), but it broke the crosshair spawn immediately:
// aiming at the sky produced a spawn point 1024 units below the sky
// hit, in mid-air, and the no-floor fallback never ran because the miss
// looked exactly like a hit (live-tested 2026-07-27 - soldiers were
// created hanging in the sky, visible as ShowMarks labels with nothing
// under them). "hit" is the real answer and is already trusted by
// TraceVisibleAimPoint in this file; "fraction" is the backstop.
cf_soldier_spawner.TraceStoppedOnSomething <- function( trace )
{
	if ( ( "hit" in trace ) && trace.hit )
		return true;

	return ( "fraction" in trace ) && trace.fraction < 1.0;
}

// Grounds a candidate spawn point: traces straight down from headroom
// units above it and returns the floor hit + floor_offset, or null when
// there is no floor within searchDown. Same downward trace form and mask
// (16387) GetForwardSpawnOrigin has always used, with a real hit test
// (see TraceStoppedOnSomething) so "no floor here" is distinguishable
// from "floor found".
//
// headroom is how far ABOVE the point the trace starts, and it is the
// whole reason this takes a parameter rather than hardcoding 96 the way
// every other ground trace in this file does. The legacy fixed-forward
// path keeps 96: that point sits at the player's own feet height 120
// units ahead, so a generous head start is what lets it find the top of
// a step or a slope it is standing partway into.
//
// The crosshair path must NOT use 96. Live test 2026-07-27, from the
// [SPAWNAIM] log: aiming at the UNDERSIDE of a slab (aim hit z=1279.97)
// produced a spawn at z=1316.03 - on top of that slab - and again
// z=479.97 -> z=500.03. A 96-unit head start begins above any slab
// thinner than 96 units, so the downward trace lands on its roof instead
// of the floor under the player's crosshair. That is the reported
// floating soldier, and it is why the no-floor fallback never ran: a
// floor WAS found, just the wrong one, above the aim point. A small
// headroom keeps the trace below whatever was actually aimed at while
// still absorbing a point resting a unit or two inside the floor.
// v1.5.29. Where a CARRIED-OVER follower comes back, as distinct from where a
// manually spawned one goes.
//
// The restore used GetForwardSpawnOrigin, the crosshair placement. That is
// right for !cfrifle, which is a deliberate "put one there" - it was made to
// follow the crosshair on purpose in v1.3.8. It is wrong for a squad returning
// on its own: nobody is aiming to place anything, so whatever the player
// happened to be looking at when the queue fired is where the soldier appeared.
// Live-reported 2026-08-08: leave the saferoom before the queue finishes and
// the remaining soldiers materialise wherever you were pointing, at range.
//
// A returning follower should simply turn up next to you. Candidates are tried
// BEHIND the player first, then to either side, then in front - behind is
// usually the open ground already walked through, and is the least likely to
// put a body in the way of where the player is going.
//
// Each candidate must be on real ground and reachable in a straight line from
// the player, so a soldier cannot be placed through a wall or inside scenery.
// If none qualify - a tight corner, a lift, a doorway - the player's own
// position is used, which is always valid: the two overlap for a moment and the
// engine pushes them apart, which is far better than a body in the geometry.
cf_soldier_spawner.GetCarryoverSpawnOrigin <- function( owner )
{
	local ownerOrigin = owner.GetOrigin();

	// Flattened, so a player looking at the floor or the sky still gets a
	// sensible ring of candidates around them rather than one pushed into the
	// ground or the ceiling.
	local forward = owner.EyeAngles().Forward();
	local flat = Vector( forward.x, forward.y, 0 );
	if ( flat.Length() < 0.01 )
		flat = Vector( 1, 0, 0 );
	flat.Norm();
	local side = Vector( -flat.y, flat.x, 0 );

	local distance = cf_soldier_spawner.carryover_spawn_distance;
	local candidates = [
		ownerOrigin - flat * distance,
		ownerOrigin + side * distance,
		ownerOrigin - side * distance,
		ownerOrigin + flat * distance
	];

	foreach ( candidate in candidates )
	{
		local grounded = cf_soldier_spawner.GroundSpawnPoint( candidate, 128 );
		if ( grounded == null )
			continue;

		// Chest height on both ends: a straight line at floor level would clip
		// every kerb and step, and reject perfectly good ground.
		local reachTrace =
		{
			start = ownerOrigin + Vector( 0, 0, 40 ),
			end = grounded + Vector( 0, 0, 40 ),
			mask = 1174421507, // TRACE_MASK_SHOT
			ignore = owner
		};
		TraceLine( reachTrace );
		if ( cf_soldier_spawner.TraceStoppedOnSomething( reachTrace ) )
			continue; // something solid in between - almost certainly a wall

		return grounded;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: no clear spot around the player for a returning"
		+ " follower - placing it on the player's own position and letting the engine separate them." );
	return ownerOrigin;
}

cf_soldier_spawner.GroundSpawnPoint <- function( point, searchDown, headroom = 96 )
{
	local groundTrace =
	{
		start = point + Vector( 0, 0, headroom ),
		end = point - Vector( 0, 0, searchDown ),
		mask = 16387
	};
	TraceLine( groundTrace );

	// Started inside geometry: the point is buried in a surface rather
	// than hovering above one. Retry from a full standing height up -
	// the one case where climbing ABOVE the point is the right answer,
	// since the surface it is buried in is what it should stand on.
	if ( ( "startsolid" in groundTrace ) && groundTrace.startsolid && headroom < 96 )
	{
		groundTrace =
		{
			start = point + Vector( 0, 0, 96 ),
			end = point - Vector( 0, 0, searchDown ),
			mask = 16387
		};
		TraceLine( groundTrace );
	}

	// Still (or already) inside solid: buried too deep to ground here.
	// Let the caller fall back instead of returning a point in a brush.
	if ( ( "startsolid" in groundTrace ) && groundTrace.startsolid )
		return null;

	if ( cf_soldier_spawner.TraceStoppedOnSomething( groundTrace ) && ( "pos" in groundTrace ) )
		return groundTrace.pos + Vector( 0, 0, cf_soldier_spawner.floor_offset );

	return null;
}

// Manual-spawn placement (!cfrifle and friends). This used to be a blind
// fixed point 120 units along the player's eye vector: the soldier never
// actually appeared under the crosshair, only vaguely in front of the
// player, so aiming at a spot across the room placed it nowhere near
// there (user report, 2026-07-27).
//
// The real aim line is traced first now, the same way a shot is
// (TRACE_MASK_SHOT - the mask TraceVisibleAimPoint in this file already
// uses for "what is this entity actually looking at"), so whatever the
// crosshair is on - near floor, distant ledge, far wall, a prop - is
// what the soldier is placed at, at any distance up to
// manual_spawn_aim_range.
//
// Every property the old code's placement rested on is kept: the point
// returned is still always a verified downward-traced floor point plus
// floor_offset, and when the aimed point cannot be grounded at all the
// old fixed-distance result is returned unchanged, so this can never
// place worse than before. (Historical note kept from the old form: the
// single-trace mask 16387 ground snap is deliberate - v1.8.0/v1.8.1's
// narrower mask plus a ground-re-snap safety net, SnapOriginToGround,
// fixed no float and actively corrupted good FinaleSpawn origins on
// complex rooftop geometry; the real float fix is MakeStationary's
// onGround-gated movetype.)
// Where a command a PLAYER issued should act from, and which way it should
// face. Every command that used to read owner.GetOrigin()/GetAngles() directly
// goes through these two instead.
//
// Alive, both are exactly what they always were: your feet and your body
// angles. Dead, neither means anything - the body is where you fell and its
// angles are whatever they were left at, and nothing drives either any more.
// What you still control while spectating is the view, so a dead caller acts
// on the ground point under it, the same point !cfrifle spawns a soldier at.
// One rule for the whole command surface: "where you are, or once you are
// dead, where you are looking."
//
// Deliberately not gated on who may issue commands - HasCommandAccess already
// owns that. This is only about resolving a position once someone is allowed.
cf_soldier_spawner.GetCommandOrigin <- function( owner )
{
	if ( owner == null || !owner.IsValid() )
		return null;

	if ( !owner.IsDead() && !owner.IsDying() )
		return owner.GetOrigin();

	// Already grounded, already backed off surfaces, and already falls back to
	// a fixed point in front when nothing is aimed at - see the function below.
	return cf_soldier_spawner.GetForwardSpawnOrigin( owner );
}

cf_soldier_spawner.GetCommandAngles <- function( owner )
{
	if ( owner == null || !owner.IsValid() )
		return QAngle( 0, 0, 0 );

	if ( !owner.IsDead() && !owner.IsDying() )
		return owner.GetAngles();

	// Yaw only: pitch and roll off a spectator view would tip whatever this
	// angle is applied to, and a soldier stands upright regardless.
	return QAngle( 0, owner.EyeAngles().y, 0 );
}

cf_soldier_spawner.GetForwardSpawnOrigin <- function( owner )
{
	local ownerOrigin = owner.GetOrigin();
	local forward = owner.EyeAngles().Forward();
	local eyeOrigin = owner.EyePosition();

	local aimTrace =
	{
		start = eyeOrigin,
		end = eyeOrigin + forward * cf_soldier_spawner.manual_spawn_aim_range,
		mask = 1174421507, // TRACE_MASK_SHOT
		ignore = owner
	};
	TraceLine( aimTrace );

	local aimed = null;
	if ( cf_soldier_spawner.TraceStoppedOnSomething( aimTrace ) && ( "fraction" in aimTrace ) )
	{
		// Back off the hit surface along the aim line so a soldier aimed
		// at a wall stands in front of it instead of inside it.
		local reach = cf_soldier_spawner.manual_spawn_aim_range * aimTrace.fraction
			- cf_soldier_spawner.manual_spawn_surface_backoff;
		if ( reach < 0 )
			reach = 0;
		aimed = eyeOrigin + forward * reach;

		// Keep a minimum horizontal gap from the spawner - aiming down at
		// your own feet otherwise resolves to a point inside your hull.
		local flatX = aimed.x - ownerOrigin.x;
		local flatY = aimed.y - ownerOrigin.y;
		if ( sqrt( flatX * flatX + flatY * flatY ) < cf_soldier_spawner.manual_spawn_min_distance )
		{
			local outX = forward.x;
			local outY = forward.y;
			local outLength = sqrt( outX * outX + outY * outY );
			if ( outLength < 0.001 )
			{
				// Aimed dead straight up or down: the aim vector carries no
				// usable horizontal direction, so use the body facing.
				local bodyForward = owner.GetAngles().Forward();
				outX = bodyForward.x;
				outY = bodyForward.y;
				outLength = sqrt( outX * outX + outY * outY );
			}
			if ( outLength >= 0.001 )
			{
				local push = cf_soldier_spawner.manual_spawn_min_distance / outLength;
				aimed = Vector( ownerOrigin.x + outX * push, ownerOrigin.y + outY * push, aimed.z );
			}
		}
	}

	if ( aimed != null )
	{
		local grounded = cf_soldier_spawner.GroundSpawnPoint( aimed,
			cf_soldier_spawner.manual_spawn_ground_search,
			cf_soldier_spawner.manual_spawn_ground_headroom );
		if ( grounded != null )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][SPAWNAIM] crosshair spawn point=" + grounded
				+ " aimHit=" + aimTrace.pos + " backedOff=" + aimed + " aimFraction=" + aimTrace.fraction
				+ " distanceFromOwner=" + ( grounded - ownerOrigin ).Length() );
			return grounded;
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][SPAWNAIM] crosshair point=" + aimed
			+ " has no floor within " + cf_soldier_spawner.manual_spawn_ground_search
			+ " units - falling back to the fixed forward distance." );
	}
	else
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][SPAWNAIM] crosshair hit nothing within "
			+ cf_soldier_spawner.manual_spawn_aim_range
			+ " units - falling back to the fixed forward distance." );

	// Nothing aimed at (sky, or beyond range), or nothing to stand on
	// under it: the original fixed-distance behavior, unchanged.
	local desired = ownerOrigin + forward * cf_soldier_spawner.manual_spawn_fallback_distance;
	local fallback = cf_soldier_spawner.GroundSpawnPoint( desired, 512 );
	if ( fallback != null )
		return fallback;

	// The fixed forward point has no floor under it either (aimed out over
	// a ledge or a chasm). The spawning player is themselves standing on
	// something, so ground directly under THEM instead - the soldier ends
	// up at the player's feet rather than hanging in the air. Only if even
	// that finds nothing does the old raw offset stand as a last resort.
	local atOwner = cf_soldier_spawner.GroundSpawnPoint( ownerOrigin, 512 );
	if ( atOwner != null )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][SPAWNAIM] no floor under the fixed forward point either"
			+ " - grounding at the spawning player's own position instead: " + atOwner );
		return atOwner;
	}

	return desired + Vector( 0, 0, 8 );
}

cf_soldier_spawner.PreparePassingStyleSpawn <- function()
{
	cf_soldier_spawner.l4d1_behavior = Convars.GetFloat( "sb_l4d1_survivor_behavior" ).tointeger();
	Convars.SetValue( "sb_l4d1_survivor_behavior", 0 );
	cf_soldier_spawner.direct_hidden_survivors = [];
	cf_soldier_spawner.direct_hidden_data = {};

	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
			continue;

		local character = NetProps.GetPropInt( player, "m_survivorCharacter" );
		// v1.2.8 replaced a hardcoded 5-7 range with this dynamic set.
		// Keep it dynamic even though Shotgun now shares Rifle's supported
		// character 6: future classes and shared slots stay covered without
		// another hand-maintained range.
		local isOneOfOurs = false;
		foreach ( typeKey, typeConfig in cf_soldier_spawner.soldier_configs )
		{
			if ( typeConfig.character == character )
			{
				isOneOfOurs = true;
				break;
			}
		}
		if ( !isOneOfOurs )
			continue;

		local entIndex = player.GetEntityIndex();
		cf_soldier_spawner.direct_hidden_survivors.append( player );
		cf_soldier_spawner.direct_hidden_data[ entIndex ] <- character;
		NetProps.SetPropInt( player, "m_survivorCharacter", 8 );
	}

	EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ResetPassingSurvivorCharacters()", 0.25 );
}

cf_soldier_spawner.ResetPassingSurvivorCharacters <- function()
{
	foreach ( survivor in cf_soldier_spawner.direct_hidden_survivors )
	{
		if ( survivor == null || !survivor.IsValid() )
			continue;

		local entIndex = survivor.GetEntityIndex();
		if ( entIndex in cf_soldier_spawner.direct_hidden_data )
			NetProps.SetPropInt( survivor, "m_survivorCharacter", cf_soldier_spawner.direct_hidden_data[ entIndex ] );
	}

	cf_soldier_spawner.direct_hidden_survivors = [];
	cf_soldier_spawner.direct_hidden_data = {};
	Convars.SetValue( "sb_l4d1_survivor_behavior", cf_soldier_spawner.l4d1_behavior );
}

cf_soldier_spawner.TrackTemporarySurvivorCharacter <- function( player, replacementCharacter )
{
	if ( player == null || !player.IsValid() )
		return;

	local entIndex = player.GetEntityIndex();
	if ( !( entIndex in cf_soldier_spawner.extra_bills_data ) )
	{
		cf_soldier_spawner.extra_bills.append( player );
		cf_soldier_spawner.extra_bills_data[ entIndex ] <-
		{
			character = NetProps.GetPropInt( player, "m_survivorCharacter" )
		};
	}

	NetProps.SetPropInt( player, "m_survivorCharacter", replacementCharacter );
}

cf_soldier_spawner.GetAdminStagingTransform <- function( owner )
{
	// info_l4d1_survivor_spawn can briefly reuse the existing Bill slot in
	// L4D1 campaigns. Spawn the temporary bot at that survivor's current
	// transform, then move only the newly confirmed bot to the requested
	// soldier position. This prevents the real player from visibly moving.
	local botFallback = null;

	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
			continue;

		local character = NetProps.GetPropInt( player, "m_survivorCharacter" );
		if ( character != 0 && character != 4 )
			continue;

		local transform =
		{
			origin = player.GetOrigin(),
			angles = player.GetAngles()
		};

		// Prioritize a human Bill because that is the player the engine must
		// never pull to the soldier's final spawn location.
		if ( !IsPlayerABot( player ) )
			return transform;

		if ( botFallback == null )
			botFallback = transform;
	}

	if ( botFallback != null )
		return botFallback;

	return {
		origin = owner.GetOrigin(),
		angles = owner.GetAngles()
	};
}

cf_soldier_spawner.DebugLogAdminSpawnState <- function( tag )
{
	cf_soldier_spawner.DebugLog( "[CF Soldier Spawner][ADMINDEBUG] " + tag + " character4_freed=" + cf_soldier_spawner.character4_freed
		+ " character4_expected_holder=" + cf_soldier_spawner.character4_expected_holder
		+ " survivorSet=" + Director.GetSurvivorSet() );
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !player.IsSurvivor() )
			continue;

		cf_soldier_spawner.DebugLog( "[CF Soldier Spawner][ADMINDEBUG] " + tag + " entIndex=" + player.GetEntityIndex()
			+ " isBot=" + IsPlayerABot( player ) + " character=" + NetProps.GetPropInt( player, "m_survivorCharacter" )
			+ " isSpawnedSoldier=" + cf_soldier_spawner.IsSpawnedSoldier( player )
			+ " userid=" + player.GetPlayerUserId() );
	}
}

// Live-confirmed 2026-07-29 (The Last Stand finale, console.log): a same-map
// restart can leave TWO entities holding survivor character 4 at once - the
// human, still parked there by the humanVacated bookkeeping below, PLUS an
// extra roster bot the engine backfilled onto the same character when it
// found no free player slot for the round's first soldier spawn. The drift
// check below passed every time (the expected holder really was still on 4,
// which is all it ever looked at), so the vacate block was skipped and
// SpawnSurvivor(4) fired into that doubled state - and the engine answered by
// creating each new bot on some other free character (5, 6, 7) instead of the
// 4 we asked for, which the confirmation path then rejected and abandoned.
//
// Reduce it back to at most one holder before anything else reads the state.
// A human holder is always the one kept: moving a human off character 4 is
// exactly what the humanVacated path exists to avoid (it reproduced the
// disappearing-hands bug). Otherwise the first bot holder is kept, so the
// classic Mike-style vacate below still sees precisely what it has always
// seen. In every normal round only one entity holds character 4 at all and
// this returns immediately without touching anything.
cf_soldier_spawner.DeduplicateCharacterFourHolders <- function()
{
	local holders = [];
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
			continue;

		if ( NetProps.GetPropInt( player, "m_survivorCharacter" ) == 4 )
			holders.append( player );
	}

	if ( holders.len() < 2 )
		return;

	local keep = null;
	foreach ( holder in holders )
	{
		if ( !IsPlayerABot( holder ) )
		{
			keep = holder;
			break;
		}
	}

	if ( keep == null )
		keep = holders[0];

	foreach ( holder in holders )
	{
		if ( holder == keep )
			continue;

		// Bots only. A second HUMAN on character 4 is never this addon's to
		// move - leave it and let the existing admin_spawn_safe checks refuse
		// the spawn instead of yanking a real player's character out.
		if ( !IsPlayerABot( holder ) )
			continue;

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] DeduplicateCharacterFourHolders: entIndex="
			+ holder.GetEntityIndex() + " (userid=" + holder.GetPlayerUserId() + ") was a duplicate"
			+ " character-4 holder - parking it on 8, same as the classic vacate does." );
		NetProps.SetPropInt( holder, "m_survivorCharacter", 8 );
	}
}

cf_soldier_spawner.PrepareAdminStyleExtraBotSpawn <- function()
{
	cf_soldier_spawner.l4d1_behavior = Convars.GetFloat( "sb_l4d1_survivor_behavior" ).tointeger();
	Convars.SetValue( "sb_l4d1_survivor_behavior", 0 );

	cf_soldier_spawner.DebugLogAdminSpawnState( "1_prepare_entry" );

	cf_soldier_spawner.admin_borrowed_bot = null;
	cf_soldier_spawner.admin_spawn_safe = false;

	local survivorSet = Director.GetSurvivorSet();
	if ( survivorSet == 1 )
	{
		// Must run before the drift check and the vacate block below - both
		// of them assume at most one entity holds character 4.
		cf_soldier_spawner.DeduplicateCharacterFourHolders();

		// Character 4 only ever needs to be vacated ONCE per round,
		// permanently - not claimed-and-restored on every single spawn the
		// way this function used to (2026-07-19 findings). User pointed at
		// the actual proof this works: Cold Front's own NPC "Mike", who
		// replaces Bill on cf_m3_evac, is never observed aim/position
		// snapping when this addon spawns a soldier near him - because
		// cf_npc_script.nut's NPCPostSpawn() moves Mike from character 4 to
		// 8 exactly once, at his own creation, and NEVER restores him to 4
		// afterward. Every soldier spawn on that map after Mike joins finds
		// nobody on character 4 at all, so nothing is ever touched again.
		//
		// Drift self-heal (2026-07-19, live-confirmed): character4_freed
		// alone is a one-shot "did we ever handle this" flag, not a live
		// truth, and can't detect if something ELSE changes character 4
		// mid-round after we've already committed. Confirmed happening
		// live: a broken third-party SourceMod plugin
		// (l4d_survivor_bot_select.smx - its own console output reports
		// "SetHumanSpec Signature broken", a gamedata/signature mismatch on
		// this server, unrelated to this project) triggered a fresh
		// player_spawn on the human's own entity mid-round while attempting
		// a failed bot-switch, resetting their m_survivorCharacter straight
		// back to 0 - the exact player character4_expected_holder had just
		// claimed onto 4. Every spawn after that requested a character
		// nobody held, failing outright ("Could not create an independent
		// extra soldier bot"). Fix: remember WHO we committed as the
		// character-4 answer (null = "nobody should hold it", a userid =
		// "this specific player should still hold it") and re-verify that
		// expectation on every spawn attempt, not just once. A mismatch
		// means something external changed it - re-run the full vacate/
		// claim logic fresh instead of trusting the stale flag. In normal
		// play (nothing external ever touches character 4 again after the
		// one-time vacate) this check passes every time and is a pure
		// no-op, so it doesn't reintroduce the original per-spawn
		// disruption bug - it only ever acts when reality has drifted.
		local driftDetected = false;
		if ( cf_soldier_spawner.character4_freed )
		{
			local expected = cf_soldier_spawner.character4_expected_holder;
			if ( expected == null )
			{
				// Expected nobody on character 4. If anyone is, that's drift.
				for ( local player; player = Entities.FindByClassname( player, "player" ); )
				{
					if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
						continue;

					if ( NetProps.GetPropInt( player, "m_survivorCharacter" ) == 4 )
					{
						driftDetected = true;
						break;
					}
				}
			}
			else
			{
				// Expected a specific player to still hold character 4.
				local holder = GetPlayerFromUserID( expected );
				if ( holder == null || !holder.IsValid() || NetProps.GetPropInt( holder, "m_survivorCharacter" ) != 4 )
					driftDetected = true;
			}

			if ( driftDetected )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] PrepareAdminStyleExtraBotSpawn: character 4 drifted from its expected state (external interference) - re-running the vacate/claim logic." );
				cf_soldier_spawner.character4_freed = false;
				cf_soldier_spawner.character4_classic_vacated = false;
			}
		}

		if ( !cf_soldier_spawner.character4_freed )
		{
			local vacated = false;
			for ( local player; player = Entities.FindByClassname( player, "player" ); )
			{
				if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
					continue;

				if ( NetProps.GetPropInt( player, "m_survivorCharacter" ) == 4 )
				{
					// A HUMAN already sitting on character 4 here is never a
					// genuine classic-roster NPC holder (Mike etc.) - it's this
					// same function's own humanVacated write from an earlier
					// !cffinalespawn/!cfrifle etc., surviving a map restart. A
					// restart reloads the whole VScript VM (character4_freed
					// resets to false, wiping our memory of the earlier vacate)
					// but does NOT reset the player's own m_survivorCharacter
					// netprop, since their client entity isn't recreated - live-
					// confirmed 2026-07-21 from an ADMINDEBUG log showing
					// character=4 on a human immediately after a post-restart
					// player_spawn, with character4_freed already back to false.
					// Blindly parking them on 8 like a bot/NPC holder (the
					// pre-fix code below) reproduced the exact hands-disappearing
					// bug humanVacated's char-4 target (not 8) was chosen to
					// avoid in the first place. Recognize this as ALREADY
					// vacated instead - same expected_holder bookkeeping
					// humanVacated itself would have produced, no netprop write
					// needed since they're already exactly where it wants them.
					if ( !IsPlayerABot( player ) )
					{
						vacated = true;
						cf_soldier_spawner.character4_expected_holder = player.GetPlayerUserId();
						cf_soldier_spawner.character4_human_vacated_userid = player.GetPlayerUserId();
						cf_soldier_spawner.character4_classic_vacated = true;
						break;
					}

					// Permanent - deliberately NOT TrackTemporarySurvivorCharacter,
					// which schedules a restore. Matches Mike: moved once, never
					// put back.
					NetProps.SetPropInt( player, "m_survivorCharacter", 8 );
					vacated = true;
					cf_soldier_spawner.character4_expected_holder = null;
					cf_soldier_spawner.character4_classic_vacated = true;
					break;
				}
			}

			// Nobody naturally holds character 4 at all (a survivor set that
			// doesn't use the classic L4D1 4-7 assignment) - SpawnSurvivor(4)
			// needs SOMEONE holding it to succeed at all (confirmed live
			// 2026-07-19: every spawn failed outright with nobody on it, in
			// an unrelated test).
			//
			// MUST match character==0 specifically here, same as
			// GetAdminStagingTransform's own selection - live-confirmed
			// 2026-07-19 that grabbing "whichever player happens to be
			// first in entity order" instead broke BOTH things at once: it
			// consistently grabbed the human (who is almost always entity
			// index 1, e.g. the listen-server host) regardless of which
			// character they were actually playing, corrupting their
			// identity/HUD/hands to Bill's even when they'd chosen
			// Zoey/Louis/Francis - and it staged the spawner entity at a
			// DIFFERENT player's position than the one actually claimed
			// (GetAdminStagingTransform independently picks whoever holds
			// character 0), which is very likely why SpawnSurvivor then
			// failed to create anything every single time. Matching the
			// same character==0 criterion here keeps staging and claiming
			// looking at the same player, exactly like the original
			// baseline did before this function existed.
			//
			// TRANSIENT, not permanent (re-applied 2026-07-20, 3rd attempt -
			// SCOPE NARROWED from the first two same-day attempts). History:
			// attempt 1 (this same transient/bot-only borrow) DID fix the
			// confirmed crash-to-desktop cleanly, but was shipped alongside
			// no coverage for "the human plays Bill directly" - that
			// combination left character 4 empty and reproduced the
			// pre-2026-07-19 camera-snap. Attempt 2 added a "borrow ANY other
			// bot" fallback for that case, which correctly put a bot on
			// character 4 (confirmed in the ADMINDEBUG log) but
			// SpawnSurvivor(4) STILL refused to create anything, and the
			// human STILL snapped - proving "who holds character 4" is not
			// the actual mechanism when the human is on character 0, and
			// attempt 2's theory was wrong. Both were reverted the same day
			// per user decision, back to the original permanent-park design,
			// to restore a known-working baseline while this was
			// re-investigated properly instead of guessed at a third time.
			//
			// THIS ATTEMPT deliberately targets ONLY the confirmed,
			// root-caused crash (a THIRD-PARTY addon's own !kick command,
			// admin_system.nut's KickCmd, calls SetTeam() on any kicked bot
			// with GetSurvivorCharacter() > 3, assuming it's a genuine
			// classic-roster survivor - which trips the moment this function
			// permanently parks a bot on character 4) - NOT the separate,
			// still-unsolved "human plays Bill directly" case, which is
			// intentionally left as a known, deferred limitation for this
			// round rather than attempting another blind fix for it. Borrows
			// the character-0 BOT (never the human - a bot has no camera to
			// disturb, matching this file's own established finding
			// elsewhere that bot-slot claims are invisible while human-slot
			// claims are not) via the existing TrackTemporarySurvivorCharacter/
			// ResetTemporarySurvivorCharacters pair already used below for the
			// non-L4D1-survivorSet branch, restoring them back to character 0
			// shortly after SpawnSurvivor fires - so a kick issued any real
			// time later sees their normal character again, not 4.
			// character4_freed is deliberately left false when this path is
			// taken (see below) so it re-borrows fresh on every subsequent
			// spawn this round, the same way PreparePassingStyleSpawn already
			// does per-spawn for L4D2 sets - nothing is left behind for a
			// one-shot flag to describe. If character 0 is held by a human
			// (playing Bill directly), this deliberately does NOT borrow them
			// and does NOT fall back to any other bot either - the mint fails
			// exactly like the original baseline always did in that case,
			// same known guard-message/no-spawn limitation as before, until
			// that case is properly root-caused rather than guessed at again.
			//
			// admin_borrowed_bot / admin_spawn_safe (attempts 4-6, 2026-07-20,
			// SUPERSEDED - kept as history, do not re-attempt what this
			// describes). Attempt 4 recorded which bot got borrowed so
			// SpawnAtPosition could re-stage the spawner at that bot's real
			// position instead of the human's - reasoning that every failing
			// attempt that day had staged at the human. Attempt 5 found that
			// fix never even engaged (character4_freed permanently skips the
			// whole block after spawn 1, so admin_borrowed_bot stayed null on
			// every later spawn). Attempt 6 added a second, unconditional
			// fallback that grabbed ANY bot purely for staging even when
			// nobody was genuinely borrowed - and this made things WORSE:
			// live-tested, the human was forcibly TELEPORTED to that bot's
			// position, not just snapped. This proved staging position was
			// never the real mechanism either - SpawnSurvivor(4), when NOBODY
			// is genuinely holding character 4, reaches for the connected
			// human directly (independent of m_survivorCharacter, independent
			// of staging position) and forcibly relocates them to wherever
			// the spawner was created. No script-side staging or
			// character-slot trick can prevent this once that call fires with
			// nobody real on character 4. The only safe fix left: never fire
			// it at all in that state - see admin_spawn_safe below and
			// SpawnAtPosition's pre-flight check.
			// Character 0 on this server plays the exact same role the
			// classic roster's character 4 plays (this server's own "Bill
			// slot").
			//
			// humanVacated: human on character 0 -> land them ON character 4
			// permanently (unchanged since v1.2.7.7 - proven hands-safe).
			// Does not expose the kick-crash: admin_system.nut's KickCmd only
			// checks GetSurvivorCharacter()>3 in its steamid=="BOT" branch; a
			// human target's real SteamID always takes the separate "kickid"
			// branch instead, which never checks character.
			//
			// botTransientBorrow: TRANSIENT again (2026-07-20, REVERTED from
			// v1.2.7.8's permanent character-8 vacate, that version's
			// "botVacated"). v1.2.7.8 tried the
			// same permanent-vacate pattern used for the human, moving the
			// bot to character 8 instead of 4 - reasoning that character 8
			// has run in the classic vacate branch for months with zero
			// crash reports. Live-tested 2026-07-20: it ALSO crashes on kick,
			// identically to character 4. This proves the crash trigger is
			// simply "any character value > 3 on a bot", not something
			// specific to the number 4 - there is no unused number to hide
			// behind (0-3 are all genuinely in use by this roster's real
			// survivors). With every permanent target now confirmed unsafe,
			// and per explicit user decision (crash-safety over the bot's
			// cosmetic snap - this only affects a BOT's visible orientation,
			// never a real player's experience, unlike the human case above
			// which stays fully fixed), reverted to the transient
			// claim-then-restore this session's crash fix originally used:
			// TrackTemporarySurvivorCharacter(player,4), restored ~0.25s
			// later. Known tradeoff, not a bug: the bot Bill may visibly
			// snap its aim/position when a non-Bill human spawns a soldier -
			// per DEVLOG's original 2026-07-12 finding, no claim duration
			// avoids this (the reset fires synchronously off the netprop
			// write itself), so this is accepted rather than chased further.
			local humanVacated = false;
			local botTransientBorrow = false;
			if ( !vacated )
			{
				for ( local player; player = Entities.FindByClassname( player, "player" ); )
				{
					if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
						continue;

					if ( NetProps.GetPropInt( player, "m_survivorCharacter" ) == 0 )
					{
						if ( !IsPlayerABot( player ) )
						{
							// A human Bill that has already died was deliberately
							// returned to character 0 by the defib identity fix, so a
							// permanent vacate is wrong here - it would park the dead
							// player's identity on character 4 and leave the death model
							// unmatchable for a native defib.
							//
							// v1.8.9: this branch used to `continue`, which meant a dead
							// human Bill blocked EVERY soldier spawn for the rest of the
							// map - nobody else holds character 0, so the loop ran out and
							// admin_spawn_safe stayed false (live log 2026-08-25,
							// nanningcity m4: the player died, arrived on the next map
							// spectating with no body at all, and every spawn answered
							// "slot 4 is busy" forever). Borrow the slot the same TRANSIENT
							// way the character-0 bot case below does instead: claim 4,
							// fire the spawn, restore character 0 a fraction of a second
							// later, then re-run the death normalization so a pending body
							// stays aligned.
							if ( player.IsDead() || player.IsDying() )
							{
								local deadUserid = player.GetPlayerUserId();
								cf_soldier_spawner.TrackTemporarySurvivorCharacter( player, 4 );
								cf_soldier_spawner.character4_expected_holder = null;
								botTransientBorrow = true;
								cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] PrepareAdminStyleExtraBotSpawn: dead human character-0 holder userid="
									+ deadUserid + " lent character 4 transiently - character 0 and any pending defib body are restored right after the spawn." );
								EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.NormalizeHumanBillDeath(" + deadUserid + ", 0)", 0.30 );
								break;
							}
							NetProps.SetPropInt( player, "m_survivorCharacter", 4 );
							humanVacated = true;
							cf_soldier_spawner.character4_expected_holder = player.GetPlayerUserId();
							cf_soldier_spawner.character4_human_vacated_userid = player.GetPlayerUserId();
							break;
						}

						cf_soldier_spawner.TrackTemporarySurvivorCharacter( player, 4 );
						cf_soldier_spawner.character4_expected_holder = null;
						botTransientBorrow = true;
						break;
					}
				}
			}

			if ( botTransientBorrow )
				EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ResetTemporarySurvivorCharacters()", 0.25 );
			else if ( vacated || humanVacated )
			{
				cf_soldier_spawner.character4_freed = true;
				cf_soldier_spawner.character4_classic_vacated = true;
			}
			// else: nobody at all currently holds character 0 (momentary
			// gap, e.g. right after a kick before the engine refills the
			// slot) - deliberately leave character4_freed false, so the next
			// spawn attempt re-evaluates fresh instead of being stuck (this
			// was the original bug this whole investigation started from).

			// Three of the four outcomes are established safe: a real char4
			// holder vacated (proven for months), the human vacated onto
			// character 4 (proven hands-safe), or a bot transiently borrowed
			// (crash-safe, cosmetic snap accepted).
			//
			// The fourth - nobody at all on character 0 - is NOT safe, and
			// v1.5.2 stops firing on it. It was previously read as a
			// momentary post-kick gap and allowed through. The real case that
			// reaches here is the survivor roster not existing YET: on the
			// first seconds of a map entered by a genuine campaign
			// transition, the human is in but the teammate bots have not been
			// created, so no non-soldier survivor holds character 0 or 4 at
			// all. Live-crashed 2026-08-06, Dam It Complete orchard ->
			// campground, three separate CTDs, log evidence in this order:
			//
			//   1_prepare_entry      character4_freed=false holder=(null)
			//   3_firing_spawnsurvivor requestedCharacter=4
			//   player_spawn: expected character 4 but the new entity
			//                 reported 2 / 0 / 3   (userids 49, 50, 51)
			//   DiscardMismatchedSpawnBot: removing entIndex=2 character=2
			//   <crash, 0xC0000005 execute at a garbage address, ~10s later>
			//
			// SpawnSurvivor(4) fired into an empty roster does not fail: the
			// engine answers by creating the map's own transitioning
			// teammates, each of which then trips the wrong-character
			// mismatch path and gets removed as a suspected leak. Removing a
			// survivor the engine is mid-way through building leaves it
			// holding a freed entity, and the crash lands a few seconds later
			// in native code. The successful transitions in the same session
			// all logged character4_freed=true - a real holder existed to
			// vacate, so the spawn was answered normally.
			//
			// The same reasoning the "never fire it at all in that state"
			// note above already applies to the human-yanking case; the empty
			// roster is that same state, and simply was not covered. Refusing
			// costs a rolled-back spawn and a retry - RestoreCarriedFollowers
			// and SpawnSavedWhenReady both already own retry chains, and by
			// the time they come back the roster exists.
			cf_soldier_spawner.admin_spawn_safe = ( vacated || humanVacated || botTransientBorrow );
			if ( !cf_soldier_spawner.admin_spawn_safe )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] PrepareAdminStyleExtraBotSpawn: no non-soldier survivor"
					+ " holds character 0 or 4 - the roster is not built yet (or a momentary gap). Refusing to fire"
					+ " SpawnSurvivor into it; the caller's retry chain will re-evaluate." );
			}
		}
		else
		{
			// Nothing ran this call (already handled on an earlier spawn this
			// round) - only safe to fire SpawnSurvivor again without re-doing
			// any work if that earlier handling was a genuine permanent
			// vacate (real char4 holder, or the human onto character 4). The
			// bot case is deliberately excluded here - it's transient and
			// never sets character4_freed, so it always re-runs fresh above.
			cf_soldier_spawner.admin_spawn_safe = cf_soldier_spawner.character4_classic_vacated;
		}

		cf_soldier_spawner.DebugLogAdminSpawnState( "2_after_claim_loop" );
	}
	else
	{
		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( !player.IsSurvivor() || cf_soldier_spawner.IsSpawnedSoldier( player ) )
				continue;

			if ( NetProps.GetPropInt( player, "m_survivorCharacter" ) == 4 )
				cf_soldier_spawner.TrackTemporarySurvivorCharacter( player, 8 );
		}

		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ResetTemporarySurvivorCharacters()", 0.20 );
	}
}

cf_soldier_spawner.MarkExtraBotSpawned <- function()
{
	if ( Director.GetSurvivorSet() == 1 )
	{
		foreach ( survivor in cf_soldier_spawner.extra_bills )
		{
			if ( survivor == null || !survivor.IsValid() )
				continue;

			local entIndex = survivor.GetEntityIndex();
			if ( entIndex in cf_soldier_spawner.extra_bills_data )
			{
				// Keep the official VSLib character-slot transition, but never
				// rewind a survivor's world position or view angles.
				NetProps.SetPropInt( survivor, "m_survivorCharacter", 0 );
			}
		}
	}

	Convars.SetValue( "sb_l4d1_survivor_behavior", cf_soldier_spawner.l4d1_behavior );
}

cf_soldier_spawner.ResetTemporarySurvivorCharacters <- function()
{
	foreach ( survivor in cf_soldier_spawner.extra_bills )
	{
		if ( survivor == null || !survivor.IsValid() )
			continue;

		local entIndex = survivor.GetEntityIndex();
		if ( entIndex in cf_soldier_spawner.extra_bills_data )
		{
			local saved = cf_soldier_spawner.extra_bills_data[ entIndex ];
			NetProps.SetPropInt( survivor, "m_survivorCharacter", saved.character );
		}
	}

	cf_soldier_spawner.extra_bills = [];
	cf_soldier_spawner.extra_bills_data = {};
	Convars.SetValue( "sb_l4d1_survivor_behavior", cf_soldier_spawner.l4d1_behavior );
}
