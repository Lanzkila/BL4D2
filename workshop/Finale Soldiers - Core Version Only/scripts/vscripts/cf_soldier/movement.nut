//-----------------------------------------------------
// Finale Soldiers - movement
//-----------------------------------------------------
// Keeping a soldier on its marked spot. This is the highest-risk file in the
// addon and the one to read first before changing anything here.
//
// MakeStationary installs CFSoldierGuardThink onto the soldier own script
// scope as a closure over MakeStationary locals, then binds it by string
// name with AddThinkToEnt. That closure is ~630 lines and runs every 0.25s on
// every soldier. It is where the project hardest-won fixes live:
//
//   - knockback / pin recovery and the walk-back-to-post state machine
//   - the hard return teleport, gated on landing plus 0.75s standing
//   - mortal distance suspend/resume, which yields while airborne so real
//     fall damage still applies
//   - the deferred mortal toggle resolution
//   - never leaving a soldier in a permanent MOVETYPE_NONE freeze
//
// Rules for this file:
//   1. MakeStationary and its closure are ONE unit. Never split them - the
//      closure captures MakeStationary locals (plan risk R2).
//   2. The string name "CFSoldierGuardThink" is resolved against the entity
//      script scope at think time, not against this file. defib.nut
//      re-installs it by that name after a replacement gets up; that is
//      correct and must keep working.
//
// Calls combat.nut for the threat model, voice.nut for fall/pain lines,
// finale.nut for progression state, and util.nut for logging.
//
// Attaches to the cf_soldier_spawner root-table object; include order does
// not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Reported live: after a soldier self-revives from a ledge-hang, a real
// player can permanently lose the ability to switch weapons. Root cause
// (confirmed via Left4Bots2's own CancelReviveAndThrowNade, which exists
// specifically to avoid this): a normal revive/pull-up interaction links
// the two players via m_reviveOwner (on the victim, pointing at whoever
// is helping) and m_reviveTarget (on the helper, pointing at the
// victim), plus m_flProgressBarDuration on both driving the revive UI -
// and weapon-switch is disabled on the helper for as long as their
// m_reviveTarget stays set. The engine only clears that link as part of
// a real, uninterrupted pull-up animation completing naturally. If our
// own script abruptly changes the soldier's state out from under a real
// player who happened to be mid pull-up on it (ReviveFromIncap(),
// CleanupSoldier(), etc.), that real player's own m_reviveTarget/
// m_flProgressBarDuration are never cleared, since the completion never
// happened the normal way - leaving their weapon-switch stuck forever.
// Call this before any such abrupt state change to defensively unlink
// both sides, exactly like Left4Bots2 does before cancelling its own
// bots' revive actions.
cf_soldier_spawner.ClearReviveLinks <- function( soldier )
{
	if ( soldier == null || !soldier.IsValid() )
		return;

	local reviver = NetProps.GetPropEntity( soldier, "m_reviveOwner" );
	if ( reviver != null && reviver.IsValid() )
	{
		NetProps.SetPropEntity( reviver, "m_reviveTarget", null );
		NetProps.SetPropFloat( reviver, "m_flProgressBarDuration", 0 );
	}

	NetProps.SetPropEntity( soldier, "m_reviveOwner", null );
	NetProps.SetPropFloat( soldier, "m_flProgressBarDuration", 0 );
}

// Returns true only after the soldier has remained in a real standing state
// continuously for the configured settle window. This gates hard teleports,
// not ordinary BOT_CMD_MOVE walk-back: an airborne soldier is still allowed
// to fall naturally and, once landed, can walk home exactly as before.
cf_soldier_spawner.UpdateReturnTeleportReadiness <- function( soldier, scope, now, isPinned )
{
	if ( soldier == null || !soldier.IsValid() || scope == null )
		return false;

	if ( !( "cf_soldier_return_teleport_ready_since" in scope ) )
		scope.cf_soldier_return_teleport_ready_since <- 0.0;

	local onGround = ( NetProps.GetPropInt( soldier, "m_fFlags" ) & 1 ) != 0;
	local velocity = NetProps.GetPropVector( soldier, "m_vecAbsVelocity" );
	local verticalSpeed = velocity.z;
	if ( verticalSpeed < 0.0 )
		verticalSpeed = -verticalSpeed;

	local standing = onGround
		&& verticalSpeed <= cf_soldier_spawner.return_teleport_vertical_speed
		&& !isPinned
		&& !soldier.IsIncapacitated()
		&& !soldier.IsHangingFromLedge();
	if ( !standing )
	{
		scope.cf_soldier_return_teleport_ready_since = 0.0;
		return false;
	}

	if ( scope.cf_soldier_return_teleport_ready_since <= 0.0 )
	{
		scope.cf_soldier_return_teleport_ready_since = now;
		return false;
	}

	return now - scope.cf_soldier_return_teleport_ready_since
		>= cf_soldier_spawner.return_teleport_settle_time;
}

// Motionless in mid-air, off-post: a soldier wedged inside world geometry.
//
// Live report, 2026-09-02 (follow-up on the low-ceiling report v2.3.4-exp1 was
// written for): the ceiling is NOT crouch height. It is "low enough to bump
// your head if you jump" - well above a standing hull, so NeedsCrouchAt reads
// it as clear and the crouch posture never applies. What actually happens is a
// stationary soldier being driven UPWARD (a Tank punch, a Charger, an
// explosion, a survivor standing on it - anything that would normally just
// throw it into the air) into a ceiling close enough overhead that the hull
// ends up embedded in the ceiling brush instead of arcing and landing.
//
// The lift is ordinary. What makes it permanent is this addon's own recovery
// gate. BOTH hard teleports home - the displaced one and the walk-back stall
// one - require canTeleportHome, and UpdateReturnTeleportReadiness only ever
// returns true for a soldier that is FL_ONGROUND. A soldier stuck inside the
// ceiling never touches ground again, so it is never eligible for the recovery
// built for exactly this, and it hangs there until the map ends: "they teleport
// their head into the ceiling and stop functioning ... it looks like a barnacle
// got them."
//
// Deliberately mechanism-agnostic, the same way UpdateFollowerStuckRecovery is:
// it does not try to identify what lifted the soldier or to detect ceilings.
// The signature of being stuck in solid is enough and is not something a
// healthy soldier ever produces - off its post, not on the ground, not pinned,
// not incapacitated, not ledge-hanging, and not actually moving in ANY axis for
// suspended_recovery_time. A thrown soldier has real velocity, a falling one
// has real velocity, and one at the apex of a launch has it again within a
// tick; only a wedged one sits still in mid-air for seconds.
//
// The recovery is the teleport the soldier was already owed, bypassing only the
// grounded gate that can never be satisfied from inside a brush.
cf_soldier_spawner.UpdateSuspendedRecovery <- function( soldier, scope, now, isPinned, onGround, atPost )
{
	if ( !( "cf_soldier_suspended_since" in scope ) )
		scope.cf_soldier_suspended_since <- 0.0;

	local suspect = !onGround && !atPost && !isPinned
		&& !soldier.IsIncapacitated()
		&& !soldier.IsHangingFromLedge()
		&& ( "cf_soldier_hold_origin" in scope );

	if ( suspect )
	{
		local velocity = NetProps.GetPropVector( soldier, "m_vecAbsVelocity" );
		if ( velocity.Length() > cf_soldier_spawner.suspended_recovery_speed )
			suspect = false;
	}

	if ( !suspect )
	{
		scope.cf_soldier_suspended_since = 0.0;
		return false;
	}

	if ( scope.cf_soldier_suspended_since <= 0.0 )
	{
		scope.cf_soldier_suspended_since = now;
		return false;
	}

	if ( ( now - scope.cf_soldier_suspended_since ) < cf_soldier_spawner.suspended_recovery_time )
		return false;

	// A follower's saved post can be a map behind it, so it goes to its leader
	// the same way UpdateFollowerStuckRecovery sends it. Everything else -
	// post-holder, ordered soldier, helper without a live owner - goes home.
	local destination = scope.cf_soldier_hold_origin;
	if ( ( "cf_soldier_following" in scope ) && scope.cf_soldier_following )
	{
		local ownerId = ( "cf_soldier_follow_owner" in scope ) ? scope.cf_soldier_follow_owner : -1;
		local owner = GetPlayerFromUserID( ownerId );
		if ( owner != null && owner.IsValid() && !owner.IsDead() )
			destination = cf_soldier_spawner.GetCarryoverSpawnOrigin( owner );
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] UpdateSuspendedRecovery: entIndex=" + soldier.GetEntityIndex()
		+ " has been motionless off the ground and off its post for " + cf_soldier_spawner.suspended_recovery_time
		+ "s at " + soldier.GetOrigin() + " - stuck in geometry, recovering to " + destination + "." );

	cf_soldier_spawner.TeleportSoldierTo( soldier, scope, destination );
	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

	scope.cf_soldier_suspended_since = 0.0;
	scope.cf_soldier_return_teleport_ready_since <- 0.0;
	return true;
}

// A follower that has stopped getting anywhere is brought to its leader.
//
// Live-reported 2026-08-10: arriving at a safehouse, one soldier of a squad
// regularly stays outside and will not come in until the player opens the door
// for it. Left 4 Bots 2 is configured here to close the saferoom door behind
// the team (close_saferoom_door = 1, behind_range 400) and its accounting does
// not know our soldiers exist, so a follower still on its way in gets shut out
// - but the door is only the case that was noticed. The real gap is more
// general: a STATIONARY soldier has had stall detection and a teleport home
// since v1.2.x, and a follower has never had any recovery at all. It is handed
// to native survivor AI and left alone, which is right almost always and
// leaves nothing whatsoever to rescue it when native pathing cannot finish the
// job - a closed door, a lift, a drop it will not take, a nav seam.
//
// Deliberately mechanism-agnostic. Rather than detect doors and open them,
// which would mean fighting another addon's deliberate behaviour and would
// only cover the one symptom, this notices "separated from the leader and
// getting no closer" and fixes it the way the walk-back machine already fixes
// a stuck stationary soldier.
//
// Four gates, all required, so an ordinary lagging follower is never yanked:
//
//   1. genuinely separated - inside follow_stuck_distance it is just walking
//   2. no real progress toward the leader for follow_stuck_time
//   3. nothing visible to fight; a follower holding a chokepoint is doing its
//      job, so any visible threat resets the timer rather than counting toward
//      it. This is what keeps a firefight from ever triggering a teleport.
//   4. grounded and settled, the same UpdateReturnTeleportReadiness gate hard
//      return teleports already use, so a thrown or falling soldier is never
//      caught mid-air
//
// Arrives beside the leader via GetCarryoverSpawnOrigin - the placement a
// returning squad already uses, which tries behind the player first and checks
// real ground and a clear line before accepting a spot.
cf_soldier_spawner.UpdateFollowerStuckRecovery <- function( soldier, scope, now, owner, canTeleport )
{
	if ( !cf_soldier_spawner.follower_stuck_recovery || soldier == null || !soldier.IsValid()
		|| scope == null || owner == null || !owner.IsValid() )
		return;

	// v1.7.1. Once the rescue vehicle has physically left, the leader is no longer
	// standing anywhere a soldier can usefully be brought to. This recovery walks a
	// left-behind follower to a spot beside its owner, and with the owner aboard a
	// departing chopper that spot is in mid-air - so the soldier teleports up next
	// to you and immediately falls out of the sky. Live-observed on Energy Crisis,
	// firing twice AFTER finale_win:
	//
	//   UpdateFollowerStuckRecovery: entIndex=8 made no progress toward its leader
	//   for 8s at 3997 units - bringing it in to (vector : (-6183.43 ...
	//
	// Purely cosmetic - the finale completes either way - but there is nothing this
	// can accomplish after the vehicle is gone, so it simply stops. Deliberately
	// keyed on vehicle_LEAVING and not on progression_vehicle_ready: a gauntlet
	// finale announces the vehicle ready at the start of the run, and switching the
	// recovery off for a whole gauntlet would strand a follower shut out by a door
	// for the entire escape - exactly the case this feature exists for.
	if ( cf_soldier_spawner.progression_vehicle_leaving )
		return;

	if ( !( "cf_soldier_follow_stuck_since" in scope ) )
	{
		scope["cf_soldier_follow_stuck_since"] <- 0.0;
		scope["cf_soldier_follow_stuck_distSqr"] <- -1.0;
	}

	local distSqr = ( soldier.GetOrigin() - owner.GetOrigin() ).LengthSqr();
	// A temporary help! soldier is spawned specifically to reach its caller,
	// and remains owned by that caller until withdrawal. The ordinary 500-unit
	// follower leash left a blind zone: a helper wedged 200-499 units away had
	// its no-progress clock reset forever, so walking farther away was the only
	// thing that finally made recovery eligible. Give active helpers a tighter
	// activation distance while preserving every other safety gate below and
	// leaving ordinary followers on their established anti-pop threshold.
	local activeHelp = ( "cf_soldier_help_active" in scope ) && scope.cf_soldier_help_active
		&& ( !( "cf_soldier_help_leaving" in scope ) || !scope.cf_soldier_help_leaving );
	local stuckDistance = activeHelp ? cf_soldier_spawner.help_follow_stuck_distance
		: cf_soldier_spawner.follow_stuck_distance;

	// An errand owns the soldier's movement on purpose and has its own timeout,
	// so it is left to finish or expire rather than being second-guessed here.
	local onErrand = ( "cf_soldier_errand_type" in scope ) && scope["cf_soldier_errand_type"] != null;

	if ( onErrand || distSqr < stuckDistance * stuckDistance
		|| NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) )
	{
		scope["cf_soldier_follow_stuck_since"] <- 0.0;
		scope["cf_soldier_follow_stuck_distSqr"] <- distSqr;
		return;
	}

	// Closing on the leader by any meaningful amount counts as progress and
	// restarts the clock. Same margin the walk-back stall detector uses.
	local margin = cf_soldier_spawner.walkback_progress_margin * cf_soldier_spawner.walkback_progress_margin;
	local previous = scope["cf_soldier_follow_stuck_distSqr"];
	if ( previous < 0 || distSqr < previous - margin )
	{
		scope["cf_soldier_follow_stuck_since"] <- now;
		scope["cf_soldier_follow_stuck_distSqr"] <- distSqr;
		return;
	}

	if ( scope["cf_soldier_follow_stuck_since"] <= 0.0 )
	{
		scope["cf_soldier_follow_stuck_since"] <- now;
		return;
	}

	if ( ( now - scope["cf_soldier_follow_stuck_since"] ) < cf_soldier_spawner.follow_stuck_time )
		return;

	if ( !canTeleport )
		return;

	local destination = cf_soldier_spawner.GetCarryoverSpawnOrigin( owner );
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] UpdateFollowerStuckRecovery: entIndex=" + soldier.GetEntityIndex()
		+ " made no progress toward its leader for " + cf_soldier_spawner.follow_stuck_time
		+ "s at " + sqrt( distSqr ).tointeger() + " units - bringing it in to " + destination + "." );

	cf_soldier_spawner.TeleportSoldierTo( soldier, scope, destination );
	// Native survivor AI has to re-read the world from the new position, the
	// same handover ToggleSoldierFollow performs when a follow starts.
	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

	scope["cf_soldier_follow_stuck_since"] <- 0.0;
	scope["cf_soldier_follow_stuck_distSqr"] <- -1.0;
}

// Guards the soldier's marked spawn spot instead of freezing it solid.
// Cold Front's own soldier_rifle/sniper/mg NPCs (cf_l4d1_bot_script.nut,
// the actual map's source for these same models) do NO manual
// targeting/aim/fire code at all - they just sit on team 4 and let the
// native holdout combat AI run, which is what gives them balanced CI/SI
// combat in the first place. Our old per-tick BOT_CMD_RESET/ATTACK
// puppeteering plus a hard MOVETYPE_NONE + SetOrigin freeze every 0.05s
// was replacing that native AI with a strictly worse hand-rolled one,
// and fighting its own attack/knockback state on top of that. This
// leaves combat to native AI entirely and only steps in for the one gap
// native AI won't cover on its own: pinned-survivor rescue priority.
// postOrigin, if given, is the soldier's real intended post - used by
// FinaleSpawn's vehicle-arrival path (cf_autospawn.ProcessSpawnQueue),
// where the soldier is actually spawned at the rescue vehicle's boarding
// trigger and needs to walk to its marked point instead of starting
// there, AND by RestoreDefibrillatedSoldier (v1.2.2), where a revived
// soldier stands back up wherever it died and needs to walk back to its
// post instead of teleporting there directly. Passing null (every other
// caller) keeps the original behavior: hold right where the soldier
// already stands. The walk itself needs no new code -
// CFSoldierGuardThink's existing walk-back-to-post state machine (built
// for knockback recovery) already walks a soldier to
// cf_soldier_hold_origin via BOT_CMD_MOVE whenever it isn't there yet,
// with the same stall-detect teleport fallback if the route is blocked.
//
// patientStallTimeout: which stall-teleport timeout the walk uses once
// postOrigin is given (ignored when postOrigin is null). Defaults false
// (the short walkback_stall_ticks_initial_walkin timeout) to keep the
// vehicle-arrival caller's exact existing behavior - that shorter
// timeout exists specifically for a known jump-required gap between
// some maps' rescue vehicle and the marked post (Hard Rain's boat).
// RestoreDefibrillatedSoldier passes true instead: a defib-revival walk
// has no such known gap-jump problem, and per explicit user request
// (the same one behind v1.2.1's general patience increase) it should
// get the same patient walkback_stall_ticks timeout as ordinary
// combat-knockback recovery, not the shorter vehicle-specific one.
// deferThink: v1.2.2+defibdebug. When true, every scope field below is
// still set up exactly as normal (hold_origin, walkin_pending/patient,
// the CFSoldierGuardThink closure itself all exist) but the closure is
// NOT attached yet - the caller is responsible for calling
// AddThinkToEnt(player, "CFSoldierGuardThink") itself once ready. Needed
// because SLIDEDEBUG evidence showed the manual-defib-fallback path's
// fresh replacement bot was ALREADY being walked via BOT_CMD_MOVE (from
// its raw, sometimes-elevated spawn point) for at least one visible tick
// BEFORE StartReplacementGetUp ever got a chance to hide it and correct
// its position - the two are separated by a real scheduled delay
// (SetupSoldier's own spawn-queue processing, then a separately
// scheduled ConfirmReplacementDefib poll), unlike the synchronous same-
// tick MakeStationary->hide sequence used elsewhere, so the guard-think
// needs to start deactivated rather than relying on a same-tick detach.
cf_soldier_spawner.MakeStationary <- function( player, postOrigin = null, patientStallTimeout = false, deferThink = false )
{
	if ( !player.ValidateScriptScope() )
		return;

	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = player } );
	cf_soldier_spawner.MaintainSoldierVoiceState( player );

	// Opens the [SETTLEDEBUG] window in CFSoldierGuardThink - see there.
	if ( player.ValidateScriptScope() )
	{
		local settleScope = player.GetScriptScope();
		settleScope["cf_soldier_settle_until"] <- Time() + cf_soldier_spawner.settle_debug_window;
		settleScope["cf_soldier_settle_last"] <- 0.0;
	}

	// v1.8.2 added a ground-re-snap trace here (SnapOriginToGround) as a
	// safety net against a float baked into the spawn origin. Live-tested
	// v1.8.2-era build: on complex geometry (a rooftop finale spawn
	// point) that re-snap trace found a LOWER surface than the real
	// floor and locked the post 24 units underground - the soldier could
	// never actually stand there, so it endlessly walked toward it,
	// stalled, teleported down, got pushed back up by real ground
	// collision, and repeated ("walking like crazy" on the same spot).
	// Removed entirely: trust whatever origin the soldier already has
	// (already ground-traced once by GetForwardSpawnOrigin for manual
	// spawns, or a previously-verified real player position for a
	// marked AutoSpawn/FinaleSpawn point) - the same as the proven
	// walkback-knockback-recovery reference, which never re-snaps here
	// either. MakeStationary's onGround-gated movetype below is what
	// actually prevents the float now: it only freezes once gravity has
	// settled the soldier for real, so a minor imprecision in the
	// original origin gets corrected by physics instead of a trace.
	local holdOrigin = ( postOrigin != null ) ? postOrigin : player.GetOrigin();
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GROUNDDEBUG] MakeStationary: entIndex=" + player.GetEntityIndex()
		+ " holdOrigin=" + holdOrigin + ( ( postOrigin != null ) ? " (vehicle-arrival walk-in)" : "" ) );

	local scope = player.GetScriptScope();
	cf_soldier_spawner.InitializeSoldierVoiceState( player, scope );
	// L4B2 attaches its bot think at player_spawn + 0.01s; this setup replaces
	// it at +0.1s. Normalize any reload-disable bit that short ownership window
	// left behind before the guard think takes over permanently.
	cf_soldier_spawner.MaintainSoldierReloadCompatibility( player, scope );
	scope["cf_soldier_hold_origin"] <- holdOrigin;
	scope["cf_soldier_hold_angles"] <- player.GetAngles();
	scope["cf_soldier_had_rescue_target"] <- false;
	// Pinned-survivor rescue latch (v1.6.5) - see AcquireRescueTarget and the
	// rescue branch in CFSoldierGuardThink.
	scope["cf_soldier_rescue_target"] <- null;
	scope["cf_soldier_rescue_until"] <- 0.0;
	scope["cf_soldier_rescue_commanded"] <- null;
	scope["cf_soldier_rescue_command_time"] <- 0.0;
	scope["cf_soldier_return_last_distSqr"] <- -1.0;
	scope["cf_soldier_return_stall_ticks"] <- 0;
	scope["cf_soldier_return_teleport_ready_since"] <- 0.0;
	scope["cf_soldier_was_returning"] <- false;
	scope["cf_soldier_last_move_issue_time"] <- 0.0;
	scope["cf_soldier_heal_health"] <- -1;
	scope["cf_soldier_heal_at"] <- Time() + cf_soldier_spawner.mortal_post_heal_delay;
	scope["cf_soldier_ledge_first_seen"] <- 0.0;
	scope["cf_soldier_ledge_rescue_attempted"] <- false;
	scope["cf_soldier_fire_until"] <- 0.0;
	scope["cf_soldier_acid_until"] <- 0.0;
	scope["cf_soldier_hazard_next_dodge"] <- 0.0;
	scope["cf_soldier_hazard_move_active"] <- false;
	scope["cf_soldier_hazard_move_until"] <- 0.0;
	scope["cf_soldier_hazard_destination"] <- null;
	scope["cf_soldier_hazard_return_pending"] <- false;
	scope["cf_soldier_tank_chase_target"] <- null;
	scope["cf_soldier_tank_chase_until"] <- 0.0;
	scope["cf_soldier_tank_fire_forced"] <- false;
	scope["cf_soldier_voice_was_falling"] <- false;
	// True for ANY walk-to-a-real-post (postOrigin given - vehicle
	// arrival or a defib revival) until it first reaches its post - see
	// this function's own header comment. Skips the ordinary combat-
	// pause branch in CFSoldierGuardThink (a soldier that hasn't even
	// reached its post yet shouldn't refuse to move until the map
	// "calms down"), same for both callers. Cleared the first time
	// atPost is true, so this never affects a later, ordinary knockback
	// recovery.
	scope["cf_soldier_walkin_pending"] <- ( postOrigin != null );
	// Which stall-teleport timeout this specific walk-in uses once
	// walkin_pending is true - see this function's own header comment
	// on patientStallTimeout. Always set fresh here regardless of
	// postOrigin, same as walkin_pending itself, so a stale value can
	// never leak from a previous walk.
	scope["cf_soldier_walkin_patient"] <- patientStallTimeout;
	// Deliberate "<name> go" order (SendSoldierToPoint) rather than a knockback
	// recovery. Declared here so the walk-back machinery can always read it.
	scope["cf_soldier_go_order"] <- false;
	scope["CFSoldierGuardThink"] <- function()
	{
		// v1.6.10-exp3: SPECTATOR outranks every other exit here, including the
		// human check below - that one calls CancelSoldierErrand, which issues a
		// bot command, and a benched body must not be commanded either. See the
		// full account on DisownRoundCarriedSoldier.
		if ( NetProps.GetPropInt( self, "m_iTeamNum" ) == 1 )
		{
			cf_soldier_spawner.DisownRoundCarriedSoldier( self );
			return -1;
		}

		// A mortal soldier can be taken over by a human. Detach immediately:
		// none of the stationary movement/state machinery may touch a player.
		if ( !IsPlayerABot( self ) )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] Soldier bot was taken over by a human - detaching guard think." );
			// Before anything else: an errand can be holding a forced attack
			// input down, and this is the last tick that will ever run on this
			// entity. Leaving it set would hand a real player a character that
			// fires by itself.
			cf_soldier_spawner.CancelSoldierErrand( self, this );
			cf_soldier_spawner.ReleaseSoldierReloadCompatibility( self, this );
			AddThinkToEnt( self, null );
			return -1;
		}

		// v1.6.10: no round is running as far as this addon knows, which between
		// a round_end and the next round_start_post_nav means the engine is
		// taking this body through the scoreboard and into the next round.
		// Touch NOTHING until then.
		//
		// In versus that window is the whole scoreboard, two script reloads and
		// the restart - none of which reloads the map, so this soldier is a live
		// connected player the entire time and this think keeps running on it.
		// What it used to do during that window was fight the engine: the team
		// re-assert further down wrote m_iTeamNum back to 2 every 0.25s while
		// the engine was moving the same body to SPECTATOR, and the errand,
		// glow, ammo and command paths all kept issuing orders to a bot the
		// engine had already taken back. A slow idle tick keeps the think
		// installed - so it resumes by itself when the next round starts on the
		// same map - without the entity being written to at all.
		if ( !cf_soldier_spawner.round_active )
			return 1.0;

		cf_soldier_spawner.MaintainSoldierReloadCompatibility( self, this );

		// Silence only this soldier's native survivor scenes. Re-registering
		// also restores its g_rr rule after a response-scope rebuild.
		cf_soldier_spawner.MaintainSoldierVoiceState( self );

		// Keep the follower outline in step with the game: a difficulty change
		// mid-round, or a follow state that came back from a defibrillator
		// revival or a map carryover rather than from the E-key toggle.
		cf_soldier_spawner.ApplySoldierGlow( self );

		local now = Time();
		cf_soldier_spawner.UpdateImmortalPinEscape( self, this, now );
		cf_soldier_spawner.UpdateMortalPostHeal( self, this, now );
		cf_soldier_spawner.UpdateMortalPostRevive( self, this, now );

		// FinaleSpawn's vehicle-arrival crouch (SetupSoldier's
		// cf_soldier_forced_duck) is only meant to prevent visual clipping
		// at the exact spawn instant (a low-clearance vehicle like Blood
		// Harvest's farmhouse truck), matching a real survivor's brief
		// duck-to-exit - NOT to be held for the whole walk to post.
		// Originally released at the atPost branch below (arrival at the
		// final mark), which meant the soldier duck-walked the ENTIRE
		// vehicle-to-post distance the whole way there - live-tested
		// 2026-07-21 and found to visibly struggle navigating out of
		// Blood Harvest specifically (the one map with crouch active),
		// consistent with Source's own significantly reduced duck move
		// speed fighting the walk-back state machine's pathing. Released
		// here instead, unconditionally on the very first guard-think
		// tick after spawn (before the walk to post even begins) - a
		// clean split between "don't clip into the vehicle at the
		// instant of spawning" and "walk normally afterward."
		if ( ( "cf_soldier_forced_duck" in this ) && this.cf_soldier_forced_duck )
		{
			NetProps.SetPropInt( self, "m_afButtonForced",
				NetProps.GetPropInt( self, "m_afButtonForced" ) & ~cf_soldier_spawner.IN_DUCK );
			this.cf_soldier_forced_duck = false;
		}

		// Low-ceiling posture. Unlike the vehicle-arrival duck above - a
		// one-off release at the spawn instant - this is held state that has
		// to be re-decided as the soldier moves: it can walk into a crawlspace
		// long after it spawned and must stand back up on the way out. See
		// UpdateLowCeilingCrouch for what the report this fixes looked like.
		// Placed above the ledge-hang and pin branches so it keeps running on
		// the ticks those return early from, and throttled because it costs a
		// trace and a ceiling does not move.
		if ( !( "cf_soldier_lowceiling_checked" in this ) )
			this.cf_soldier_lowceiling_checked <- 0.0;
		if ( now - this.cf_soldier_lowceiling_checked >= cf_soldier_spawner.low_ceiling_check_interval )
		{
			this.cf_soldier_lowceiling_checked = now;
			cf_soldier_spawner.UpdateLowCeilingCrouch( self, this, self.GetOrigin() );
		}

		// Hold the ducking soldier on the point the duck was decided for. A duck
		// applied with nothing underfoot raises the origin by the hull
		// difference instead of shrinking the hull downward, so without this the
		// soldier ducks and rises at the same time - the reported float. The
		// anchor is re-asserted every tick until the settle window expires, which
		// cancels the lift while leaving the duck itself in place.
		//
		// Only a REAL lift is corrected: more than floor_offset away from the
		// anchor point. exp5 writes the duck state directly before the body is
		// placed, so a normal spawn or teleport has no lift at all - just the
		// 1-unit gravity settle SnapSpawnToFloor leaves behind. Pinning that
		// settle too (the old onGround-gated test did, because a falling body
		// reads airborne) fights gravity for the whole window: the soldier hovers
		// a unit up, stays off-ground, and the freeze below - which needs
		// onGround - never engages until the window lapses. A ducked body held
		// airborne with a forced duck and a simulated movetype is what starts
		// the crouch-walk cycle the freeze then captures mid-stride. Small
		// settles fall through so the soldier grounds in a tick or two exactly
		// like a standing one; only a displacement no settle could explain is
		// pulled back.
		//
		// Deliberately short-lived and only ever active while ducking: it must
		// not become a second position lock competing with the walk-back
		// machine, and a soldier that is pinned or down is left entirely alone.
		if ( ( "cf_soldier_lowceiling_anchor" in this )
			&& ( now - this.cf_soldier_lowceiling_since ) < cf_soldier_spawner.low_ceiling_settle_time
			&& !self.IsIncapacitated() && !self.IsHangingFromLedge()
			&& cf_soldier_spawner.GetPinnedAttacker( self ) == null )
		{
			local settled = ( self.GetOrigin() - this.cf_soldier_lowceiling_anchor ).Length() <= cf_soldier_spawner.floor_offset;
			if ( !settled )
			{
				self.SetOrigin( this.cf_soldier_lowceiling_anchor );
				NetProps.SetPropVector( self, "m_vecAbsVelocity", Vector() );
				self.SetVelocity( Vector( 0, 0, 0 ) );
			}
		}

		// Spawn settle diagnostics. The low-ceiling reports have all turned on
		// exactly what this prints - is the body where the placement put it, is
		// it on the ground, is it frozen, and how much headroom is actually
		// there - and every round of them so far has been answered by inference
		// from a screenshot instead. Debug-only, a fixed short window after the
		// soldier is made stationary, and self-throttled.
		if ( cf_soldier_spawner.debug_enabled && ( "cf_soldier_settle_until" in this )
			&& now < this.cf_soldier_settle_until
			&& ( now - this.cf_soldier_settle_last ) >= cf_soldier_spawner.settle_debug_interval )
		{
			this.cf_soldier_settle_last = now;
			local settleOrigin = self.GetOrigin();
			local settleHold = ( "cf_soldier_hold_origin" in this ) ? this.cf_soldier_hold_origin : settleOrigin;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][SETTLEDEBUG] entIndex=" + self.GetEntityIndex()
				+ " origin=" + settleOrigin + " holdOrigin=" + settleHold
				+ " dz=" + ( settleOrigin.z - settleHold.z )
				+ " onGround=" + ( ( NetProps.GetPropInt( self, "m_fFlags" ) & 1 ) != 0 )
				+ " movetype=" + NetProps.GetPropInt( self, "m_MoveType" )
				+ " duckForced=" + ( ( NetProps.GetPropInt( self, "m_afButtonForced" ) & cf_soldier_spawner.IN_DUCK ) != 0 )
				+ " headroom=" + cf_soldier_spawner.MeasureStandingClearance( settleOrigin ) );
		}

		// A soldier is still IsSurvivor()==true under the hood, so it can
		// trigger the native "grab a ledge and hang" state just like a real
		// player who walks off an edge - and no real teammate is ever going to
		// notice and walk up to pull it back up. Checked first, before the
		// position lock below, so an active hang is never fought and renders
		// normally.
		//
		// Two earlier approaches failed: teleporting to m_hangStandPos plus
		// DisableLedgeHang never actually cleared the native hang flag (soldier
		// stayed "hanging" forever, confirmed live via console log), and
		// preventing the grab entirely via DisableLedgeHang at spawn worked but
		// gave up the natural hang animation the grab is supposed to have.
		// New lead: left4bots2 and the "Self Revive (When Incapped)" addon both
		// treat IsHangingFromLedge() as a sub-state of IsIncapacitated() (same
		// underlying flag family), and Self Revive resolves it by calling the
		// native _ent.ReviveFromIncap() - the actual "stand this player back
		// up" completion function, not a position hack. Try that here: wait a
		// couple seconds (so a real teammate's own pull-up gets a chance to
		// finish naturally without us cutting in), then call it once. If the
		// flag is STILL true a few seconds after that, give up gracefully and
		// resume guarding anyway rather than getting stuck here forever.
		if ( self.IsHangingFromLedge() )
		{
			this.cf_soldier_return_teleport_ready_since = 0.0;
			if ( this.cf_soldier_ledge_first_seen <= 0.0 )
			{
				this.cf_soldier_ledge_first_seen = now;
				this.cf_soldier_ledge_rescue_attempted = false;
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] Soldier entered ledge-hang state." );
			}

			if ( !this.cf_soldier_ledge_rescue_attempted && ( now - this.cf_soldier_ledge_first_seen >= 2.0 ) )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] Soldier self-rescuing from ledge-hang via ReviveFromIncap()." );
				// Unlink any real player who happened to be mid pull-up
				// on this soldier BEFORE forcing the state change, so
				// their own weapon-switch doesn't get stuck (see
				// ClearReviveLinks for the full explanation).
				cf_soldier_spawner.ClearReviveLinks( self );
				self.ReviveFromIncap();
				this.cf_soldier_ledge_rescue_attempted = true;
			}
			else if ( this.cf_soldier_ledge_rescue_attempted && ( now - this.cf_soldier_ledge_first_seen >= 5.0 ) )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ReviveFromIncap did not clear the hang flag - resuming guard anyway." );
				this.cf_soldier_ledge_first_seen = 0.0;
				this.cf_soldier_ledge_rescue_attempted = false;
				// An ordinary displaced post-holder adopts the safe pull-up spot as
				// its new post. A go/defend order already owns a deliberate destination;
				// replacing it here would make the ledge position look like arrival,
				// freeze the soldier there and clear the order later in this tick.
				if ( !( ( "cf_soldier_go_order" in this ) && this.cf_soldier_go_order ) )
					this.cf_soldier_hold_origin = self.GetOrigin();
				this.cf_soldier_return_last_distSqr = -1.0;
				this.cf_soldier_return_stall_ticks = 0;
				// Fall through to normal guarding below instead of returning.
			}
			else
			{
				return 0.1;
			}
		}
		else if ( ( "cf_soldier_ledge_first_seen" in this ) && this.cf_soldier_ledge_first_seen > 0.0 )
		{
			// Hang resolved cleanly - either ReviveFromIncap() actually worked this
			// time, or a real teammate finished a natural pull-up before we ever
			// had to self-rescue.
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] Soldier exited ledge-hang state (resolved cleanly)." );
			this.cf_soldier_ledge_first_seen = 0.0;
			this.cf_soldier_ledge_rescue_attempted = false;
			// Keep an in-flight go/defend destination so the ordinary walk-back
			// controller resumes the march below. Non-ordered soldiers retain the
			// original behavior and settle at their safe recovery position.
			if ( !( ( "cf_soldier_go_order" in this ) && this.cf_soldier_go_order ) )
				this.cf_soldier_hold_origin = self.GetOrigin();
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
		}

		// If a Hunter/Smoker/Jockey/Charger is actively pinning THIS
		// soldier (not another survivor), let movement happen exactly like it
		// would for a real survivor - no fighting it. Previous versions
		// hard-froze the soldier back to its post every 0.05s DURING
		// the pin itself, which visibly fought the attacker's own carry
		// animation (a stutter/rubber-band "displacement" effect - the
		// user specifically reported this for Charger charges). Now the
		// pin movement is left alone while active (immortal escape above bounds
		// its duration). The gate below forces MOVETYPE_WALK, same as any other
		// off-post state, so there's nothing stopping the native
		// carry/drag from moving the entity); once the pin ends, the
		// soldier is simply off-post and the existing walk-back-to-post
		// state machine (built for knockback recovery) picks it up and
		// walks it home the same way - no separate recovery code
		// needed. This also means Jockey rides now drag the soldier
		// like a real survivor instead of staying frozen in place -
		// an accepted side effect of unifying the recovery path.
		local isPinned = cf_soldier_spawner.GetPinnedAttacker( self ) != null;

		// Read by the movetype decision below and by the follow branch further
		// down.
		local following = ( "cf_soldier_following" in this ) && this.cf_soldier_following;

		local hazardThreat = cf_soldier_spawner.EvaluateHazardThreat( self, this );
		local hazardMovePending = ( "cf_soldier_hazard_move_active" in this )
			&& this.cf_soldier_hazard_move_active && now < this.cf_soldier_hazard_move_until;
		if ( !hazardMovePending )
			cf_soldier_spawner.ReleaseTankMoveFire( self, this );
		local hazardNeedsMovement = hazardThreat != null || hazardMovePending;

		// Movement lock, re-decided every tick instead of forced
		// permanently. v1.2.8.0/v1.2.8.1 forced MOVETYPE_NONE
		// unconditionally the instant a soldier spawned, before gravity
		// ever got a chance to settle it onto the real floor - baking
		// in any float in the computed spawn origin forever, and
		// forcing every later correction to be a hard teleport since
		// nothing could ever fall further under MOVETYPE_NONE.
		// Live-tested by the user: this still floated. Ported from the
		// walkback-knockback-recovery experiment instead (separately
		// confirmed live by the user - "the moment I spawn a soldier it
		// stays on the ground"): only freeze solid (MOVETYPE_NONE) once
		// the soldier is ACTUALLY resting on the ground (native
		// FL_ONGROUND), already at its post, AND not currently pinned -
		// gravity gets to do its job first, every tick, exactly like a
		// normal player falling to a landing spot. Any other tick
		// (still falling, mid-knockback, being pinned, walking back to
		// post) runs MOVETYPE_WALK so there's something for
		// gravity/pathing/the native pin-carry to actually act on. Cold
		// Front's own soldiers fight fine under either movetype while
		// grounded, so this doesn't affect combat.
		local onGround = ( NetProps.GetPropInt( self, "m_fFlags" ) & 1 ) != 0;

		// Custom fall yelp - fires once at the moment the soldier leaves
		// solid ground with real downward speed, matching the native
		// survivor "falling" bark's own timing (on the way down, not on
		// landing). The underlying survivor AI still queues its own
		// scripted-scene fall VO; MaintainSoldierVoiceState above cancels
		// that scene the same as every other soldier line, so this one is
		// mastered loud and wide-radius (voice_fall_radius) specifically
		// to win the case where the native line starts first anyway.
		//
		// Must stay BELOW onGround's declaration: a first attempt placed
		// this block up beside isPinned, where onGround does not exist yet.
		// Squirrel raised "the index 'onGround' does not exist" every tick,
		// which killed the whole guard think - so the soldier reverted to
		// plain survivor-bot AI and followed the player around instead of
		// holding its post. Live-reported 2026-07-28.
		local fallVelocity = NetProps.GetPropVector( self, "m_vecAbsVelocity" ).z;
		local isFalling = !onGround && !isPinned
			&& !self.IsHangingFromLedge() && !self.IsIncapacitated()
			&& fallVelocity < cf_soldier_spawner.voice_fall_velocity_threshold;
		// Defensive "in this" read for the same reason every other scope
		// field here uses one: a soldier spawned by a previous build has no
		// such field until MakeStationary runs again.
		local wasFalling = ( "cf_soldier_voice_was_falling" in this )
			&& this.cf_soldier_voice_was_falling;
		if ( isFalling && !wasFalling )
			cf_soldier_spawner.PlaySoldierVoice( self, "fall", true );
		this.cf_soldier_voice_was_falling <- isFalling;

		// Mute the native scream for as long as the soldier is off the
		// ground, not merely once at fall start: the engine picks its own
		// moment to emit, a long drop can outlast a single sweep, and a
		// ledge-hang release emits its own separate LedgeHangFall line.
		// Keyed on airborne rather than on isFalling so the sweep is already
		// running before the drop crosses the speed threshold our own line
		// waits for. Self-throttled to fall_mute_interval.
		// StopNativeSoldierFallSounds decides for itself whether there is
		// anything to mute - it skips a soldier frozen solid at post and one
		// still settling from its spawn placement. Both tests live there rather
		// than here, because keeping a copy at this call site is what left one
		// sweep per spawn still firing after the settle test was added.
		if ( !onGround )
			cf_soldier_spawner.StopNativeSoldierFallSounds( self, this, now );

		local atPost = ( "cf_soldier_hold_origin" in this )
			&& ( ( self.GetOrigin() - this.cf_soldier_hold_origin ).LengthSqr()
				<= ( cf_soldier_spawner.displacement_tolerance * cf_soldier_spawner.displacement_tolerance ) );
		cf_soldier_spawner.UpdateSoldierVoiceThink( self, this, now, atPost, isPinned, hazardThreat );
		local canTeleportHome = cf_soldier_spawner.UpdateReturnTeleportReadiness( self, this, now, isPinned );

		// Checked before anything else acts on the position: a soldier embedded
		// in world geometry can never satisfy canTeleportHome, so every recovery
		// below is closed to it until this one frees it. See its own header.
		if ( cf_soldier_spawner.UpdateSuspendedRecovery( self, this, now, isPinned, onGround, atPost ) )
		{
			this.cf_soldier_was_returning = false;
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.2;
		}
		// A soldier that starts following from a standstill is, for one
		// tick, still grounded AND still at its post - so without the
		// follow term this would freeze it solid (MOVETYPE_NONE) and the
		// follow branch's own BOT_CMD_MOVE would have nothing to act on.
		// Live-symptom when it was missing: the soldier acknowledged the
		// toggle correctly but never physically followed.
		//
		// Interacts with the MOVETYPE_NONE sweep guard added in 9d95b5a: a
		// follower is never frozen, so it keeps normal FL_ONGROUND behavior
		// and the fall-mute sweep continues to work on it unchanged. No
		// conflict, but re-read both when editing either.
		// A ducked post-holder freezes exactly like a standing one. exp1 kept a
		// soldier on MOVETYPE_WALK for a settle window after forcing the duck,
		// because forced buttons are only read while the player is simulated and
		// freezing on the same tick would have locked the standing hull into the
		// ceiling. exp5 made that reasoning obsolete: the duck state (and since
		// exp10/12 the FL_DUCKING declaration too) is written BEFORE the body is
		// placed, so the hull that arrives is already the hull that fits and
		// there is no transition left for the window to protect. What the window
		// does instead is keep the soldier mobile - simulated, with a forced
		// duck, held off the ground by the anchor above - for 1.5s, which is
		// what starts the crouch-walk cycle the freeze then captures mid-stride
		// (faint footsteps, frozen mid-stride, shove fixes it via a real walk
		// plus arrival RESET landing idle). The onGround term already gives a
		// settling body its tick or two of simulation, same as standing.
		local desiredMoveType = ( onGround && atPost && !isPinned && !hazardNeedsMovement && !following ) ? 0 : 2;
		if ( NetProps.GetPropInt( self, "m_MoveType" ) != desiredMoveType )
			NetProps.SetPropInt( self, "m_MoveType", desiredMoveType );

		// Some other addons (e.g. "Spawn L4D1/2 Survivors", and Admin
		// System's own extra-survivor spawn) watch player_spawn for any
		// bot created via info_l4d1_survivor_spawn - which is exactly how
		// our soldiers are made - and unconditionally flip an immortal
		// (team 4) soldier onto the survivor team (2), on the assumption
		// it's their own bot. Once that happens the soldier gets a HUD
		// health bar, infected AI starts attacking it, and - because it's
		// now a counted survivor that can never reach the rescue vehicle
		// (MakeStationary locks it at its post) - the finale's "everyone
		// aboard" check can never be satisfied and the map never ends.
		// Re-assert this soldier's OWN intended team every tick (4 for a
		// normal soldier, 2 if it was spawned under mortal mode - see
		// SetupSoldier's cf_soldier_mortal scope flag) so any external
		// flip is undone before it can matter, the same way the movetype
		// guard above undoes physics knockback. A mortal soldier is
		// re-asserted right back to team 2 rather than skipped, so this
		// same guard also recovers a mortal soldier if something else
		// ever knocked it onto some other team.
		//
		// A live !cfmortal toggle that caught this soldier while it was
		// incapacitated left a cf_soldier_mortal_pending target instead
		// of touching cf_soldier_mortal directly (see
		// ApplyMortalModeToLiveSoldiers) - applying it live would have
		// stranded an incapped soldier permanently incapped AND
		// permanently invulnerable, since no code path exists to revive
		// a team-4 bot. Resolve that pending target the instant this
		// soldier is no longer incapacitated (revived or dead), so it
		// catches up to the LAST toggle issued while it was down on its
		// own, instead of only resyncing whenever some later unrelated
		// toggle happens to reach it. The desiredTeam calculation right
		// below then acts on the now-current value in the same tick.
		if ( ( "cf_soldier_mortal_pending" in this ) && !self.IsIncapacitated() )
		{
			// Same distance-suspend guard as ApplyMortalModeToLiveSoldiers,
			// applied here too - a pending target of "true" resolving
			// blindly would have the identical bug: a soldier that went
			// down while already distance-suspended (far from the real
			// team) would come back up vulnerable the instant it's
			// revived, regardless of still being far away.
			if ( this.cf_soldier_mortal_pending )
			{
				// v1.5.28: a follower resolves straight to mortal, skipping the
				// distance test - see the follower exemption further down. This
				// is the same soldier coming back up from an incapacitation, and
				// it would otherwise be handed a suspension the moment it stood
				// up simply for being behind the team.
				local followingNow = ( "cf_soldier_following" in this ) && this.cf_soldier_following;
				local nearestSqr = followingNow ? null : cf_soldier_spawner.NearestRealSurvivorDistanceSqr( self );
				local suspendSqr = cf_soldier_spawner.mortal_distance_suspend * cf_soldier_spawner.mortal_distance_suspend;
				if ( nearestSqr != null && nearestSqr > suspendSqr )
				{
					this.cf_soldier_mortal <- false;
					this.cf_soldier_distance_suspended <- true;
				}
				else
				{
					this.cf_soldier_mortal <- true;
					this.cf_soldier_distance_suspended <- false;
				}
			}
			else
			{
				this.cf_soldier_mortal <- false;
				if ( "cf_soldier_distance_suspended" in this )
					delete this["cf_soldier_distance_suspended"];
			}
			delete this["cf_soldier_mortal_pending"];
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: resolved deferred mortal toggle for entIndex=" + self.GetEntityIndex() + " to " + this.cf_soldier_mortal + "." );
		}

		// A standing mortal soldier is a real, conscious team-2 survivor
		// to the engine - if every actual real survivor is down
		// (incapacitated or dead), this soldier alone keeps the engine
		// thinking someone's still up, blocking whatever native logic
		// depends on the whole team being down (same class of problem
		// already solved for the finale boarding check, see
		// AreAllRealSurvivorsAboard/ConvertLiveMortalSoldiers). Convert
		// in place the instant that happens, same way ConvertLiveMortal-
		// Soldiers does it, so the desiredTeam calc right below picks up
		// team 4 this same tick. Only fires for a soldier that is itself
		// still up (!self.IsIncapacitated()) - if this soldier is ALSO
		// down, the whole team (soldier included) is genuinely wiped and
		// native death/wipe handling already covers that case on its own.
		//
		// A FOLLOWER is deliberately exempt. It is a real survivor bot in
		// every other respect, and a squad walking with you that stays up
		// while the humans are down is not a stuck round - it is a rescue in
		// progress. Native AI revives downed survivors, so converting the one
		// unit capable of picking the team back up, purely to let the wipe
		// resolve faster, throws the round away. A follower that goes down
		// itself stops being exempt by the !IsIncapacitated() test above, so
		// once EVERYONE including the squad is down the round resolves
		// normally.
		//
		// This does not endanger a finale. v1.7.0 changed how, so the old
		// sentence here ("ConvertLiveMortalSoldiers takes every mortal soldier,
		// followers included, off the boarding roster when the rescue vehicle
		// arrives") no longer describes what happens: a follower now stays on
		// team 2 through the escape and boards under native AI like the survivor
		// bot it is. What keeps the finale unblockable is the layered set behind
		// it - the reversible entire-team progression bypass, the wipe branch,
		// the boarding watch's own all-aboard conversion, and its stall net.
		if ( ( "cf_soldier_mortal" in this ) && this.cf_soldier_mortal && !self.IsIncapacitated()
			&& !following
			&& cf_soldier_spawner.AreAllRealSurvivorsDownOrDead() )
		{
			this.cf_soldier_mortal <- false;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: entIndex=" + self.GetEntityIndex()
				+ " converted to immortal team 4 - every real survivor is incapacitated or dead, this soldier alone was blocking native round resolution." );
		}

		// Preemptive mortal_distance_suspend/_resume dodge - see that
		// field's own comment. Independent of the all-real-survivors-down
		// conversion just above: that one is a PERMANENT one-way flip
		// (roster/wipe reasons), this one is a temporary, reversible
		// toggle purely to stay ahead of the engine's own catchup-
		// teleport, and only acts on a soldier that wasn't already
		// converted for a different reason (cf_soldier_mortal already
		// false skips the suspend branch below on its own). Skipped
		// entirely while this soldier is itself incapacitated - same
		// reasoning as the mortal_pending defer above, converting a
		// downed mortal soldier to team 4 would strand it.
		//
		// Also skipped entirely while isPinned (a visible Hunter/Smoker/
		// Jockey/Charger is actively pinning this soldier right now) -
		// live-reported: a soldier being ridden by a Jockey that then
		// crossed mortal_distance_suspend got converted to immortal
		// team 4 MID-PIN, making it unkillable for the rest of that
		// attack (the Jockey rider could never finish it off). A pin in
		// progress means a real attacker already has its hooks in this
		// soldier - converting away from mortal there breaks that fight
		// outright, the same way the walk-back logic further below
		// already refuses to touch a pinned soldier for the identical
		// reason.
		//
		// Perf 2026-07-24: NearestRealSurvivorDistanceSqr() scans every
		// player on the map - its result is only ever read by the two
		// branches below, both of which require either an already-mortal
		// soldier (suspend branch) or an already-distance-suspended one
		// (resume branch). A soldier that is neither (the common case -
		// Mortal Soldiers off, or a soldier already permanently converted
		// team 4 by one of the round-resolution/boarding fixes above) can
		// never take either branch, so the scan was pure waste for it
		// every single guard tick. Gated on the same two flags the
		// branches below already check, so behavior is unchanged - only
		// the wasted scan for an ineligible soldier is skipped.
		local eligibleForDistanceDodge = ( ( "cf_soldier_mortal" in this ) && this.cf_soldier_mortal )
			|| ( ( "cf_soldier_distance_suspended" in this ) && this.cf_soldier_distance_suspended );

		// v1.3.3 stable follow-up: distance suspension is allowed to
		// prevent native bot catch-up only while the soldier is physically
		// grounded and settled. If a protected soldier is punched, flung, or
		// falls, restore its saved mortal state before impact so team 4 cannot
		// swallow legitimate fall damage. Once it lands and satisfies the same
		// 0.75-second standing gate used by hard return teleports, the ordinary
		// far-distance branch below can suspend it again automatically.
		local airborneDistanceSuspended = !canTeleportHome
			&& ( "cf_soldier_distance_suspended" in this )
			&& this.cf_soldier_distance_suspended
			&& !self.IsIncapacitated() && !isPinned;
		if ( airborneDistanceSuspended )
		{
			this.cf_soldier_mortal <- true;
			this.cf_soldier_distance_suspended <- false;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: entIndex=" + self.GetEntityIndex()
				+ " airborne while distance-suspended - restored mortal team 2 until grounded and settled." );
		}

		// v1.5.28: a FOLLOWER is never distance-suspended, and any suspension it
		// is carrying is undone here.
		//
		// The dodge below exists for a stationary soldier holding a post far
		// from the team: team 4 stops the engine trying to catch it up to the
		// group. A follower is the opposite case - it has been handed to native
		// survivor AI precisely so it travels with you, and being caught up is
		// what it is supposed to do. Suspending one turns it immortal for
		// exactly as long as it is lagging behind, which is when it is most
		// likely to be fighting something. Live-reported 2026-08-08: "when you
		// get so far away it becomes immortal, still using the stationary
		// soldiers' behaviour."
		//
		// ToggleSoldierFollow already clears the flag when follow starts, so
		// this catches the other order: a soldier suspended while holding, then
		// told to follow, or one that somehow acquires the flag afterwards.
		if ( following && ( "cf_soldier_distance_suspended" in this ) && this.cf_soldier_distance_suspended )
		{
			this.cf_soldier_mortal <- true;
			this.cf_soldier_distance_suspended <- false;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: entIndex=" + self.GetEntityIndex()
				+ " is following - cleared its distance suspension and restored mortal team 2." );
		}

		if ( !following && !self.IsIncapacitated() && !isPinned && eligibleForDistanceDodge )
		{
			local nearestSqr = cf_soldier_spawner.NearestRealSurvivorDistanceSqr( self );
			if ( nearestSqr != null )
			{
				local suspendSqr = cf_soldier_spawner.mortal_distance_suspend * cf_soldier_spawner.mortal_distance_suspend;
				local resumeSqr = cf_soldier_spawner.mortal_distance_resume * cf_soldier_spawner.mortal_distance_resume;

				if ( ( "cf_soldier_mortal" in this ) && this.cf_soldier_mortal
					&& !( ( "cf_soldier_distance_suspended" in this ) && this.cf_soldier_distance_suspended )
					&& nearestSqr > suspendSqr && canTeleportHome )
				{
					this.cf_soldier_mortal <- false;
					this.cf_soldier_distance_suspended <- true;
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: entIndex=" + self.GetEntityIndex()
						+ " distance-suspended mortal (" + sqrt( nearestSqr ).tointeger()
						+ " units from nearest real survivor) - converted to team 4 to dodge the engine's catchup teleport." );
				}
				else if ( ( "cf_soldier_distance_suspended" in this ) && this.cf_soldier_distance_suspended
					&& nearestSqr < resumeSqr )
				{
					this.cf_soldier_mortal <- true;
					this.cf_soldier_distance_suspended <- false;
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: entIndex=" + self.GetEntityIndex()
						+ " back within range (" + sqrt( nearestSqr ).tointeger()
						+ " units) - restored to mortal team 2." );
				}
			}
		}

		// Mortal mode remains the soldier's saved/logical state. Progression
		// bypass only overrides the actual team for a short window, then this
		// same calculation restores team 2 automatically. Never team-change a
		// downed or actively pinned soldier (same safety rule as the existing
		// mortal toggle and distance-suspend paths).
		// v1.7.0-exp2 adds the !following term, the second half of the rule on
		// ApplyProgressionBypassTeamNow: the immediate writer there skips
		// followers, and without the same test here the guard think would put
		// back on its next tick exactly what that function refused to do. A
		// follower's team must depend on nothing but its own follow state.
		cf_soldier_spawner.UpdateProgressionBypass();
		local progressionBypass = cf_soldier_spawner.IsProgressionBypassActive()
			&& !following && !self.IsIncapacitated() && !isPinned;
		local desiredTeam = ( ( "cf_soldier_mortal" in this ) && this.cf_soldier_mortal && !progressionBypass ) ? 2 : 4;
		if ( NetProps.GetPropInt( self, "m_iTeamNum" ) != desiredTeam )
		{
			NetProps.SetPropInt( self, "m_iTeamNum", desiredTeam );
			NetProps.SetPropInt( self, "m_iInitialTeamNum", desiredTeam );
			// A team netprop write does not make a survivor bot discard the AI
			// schedule it selected on the old team. Mirror the established follow
			// and finale handoffs: make the bot re-read its new team, then acquire
			// or release RRM ownership immediately instead of one guard tick later.
			CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
			cf_soldier_spawner.DebugLog( "[CFRRMDIAG] entIndex=" + self.GetEntityIndex()
				+ " at=teamchange team=" + desiredTeam + " botCmdReset=1" );
			cf_soldier_spawner.MaintainSoldierReloadCompatibility( self, this );
			if ( desiredTeam == 2 )
				cf_soldier_spawner.SyncManaCatInventory( self );
		}

		if ( !cf_soldier_spawner.HandleSoldierAmmo( self, this ) )
			return 0.25;

		// Runs for followers and stationary soldiers alike, and commands
		// nothing - it only writes an upgrade bit on the soldier's own weapon,
		// so it is safe on the hands-off follow path.
		cf_soldier_spawner.UpdateSoldierLaserSight( self, this, now );

		local soldierType = ( "cf_soldier_type" in this ) ? this.cf_soldier_type : "rifle";
		if ( !( soldierType in cf_soldier_spawner.soldier_configs ) )
			soldierType = "rifle";
		local combatConfig = cf_soldier_spawner.soldier_configs[ soldierType ];
		// Pins/incapacitation own locomotion completely. Release any hazard
		// command instead of letting a stale MOVE or ATTACK fight that state.
		if ( isPinned )
		{
			cf_soldier_spawner.CancelHazardCommands( self, this );
			cf_soldier_spawner.CancelSoldierErrand( self, this );
			if ( this.cf_soldier_had_rescue_target )
			{
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
				this.cf_soldier_had_rescue_target = false;
			}
			// Drop the rescue latch too, or this soldier resumes commanding a
			// stale attacker the moment its own pin ends.
			this.cf_soldier_rescue_target <- null;
			this.cf_soldier_rescue_until <- 0.0;
			this.cf_soldier_rescue_commanded <- null;
			this.cf_soldier_rescue_command_time <- 0.0;
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.05;
		}

		if ( self.IsIncapacitated() )
		{
			cf_soldier_spawner.CancelHazardCommands( self, this );
			cf_soldier_spawner.CancelSoldierErrand( self, this );
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.1;
		}

		// Both branches below COMMAND the bot - a dodge move order, or a
		// forced attack plus a snapped aim. Neither may touch a follower.
		//
		// A follower has been deliberately handed to native survivor AI (see
		// ToggleSoldierFollow and the follow branch further down), and these
		// two would take the wheel straight back: a Tank anywhere near, or any
		// survivor pinned anywhere in sight, would re-freeze it exactly the
		// way the per-tick follow orders used to. Native AI already dodges
		// Tanks and frees pinned teammates on its own - that is ordinary
		// survivor bot behavior, and it is the whole reason a follower is on
		// team 2 in the first place. These branches exist to cover the gap for
		// a STATIONARY soldier, which cannot reposition and whose native AI is
		// the team-4 holdout variant that does not prioritise a rescue.
		if ( !following )
		{
			// Hazard avoidance outranks rescue targeting while the soldier is in
			// immediate danger. Native survivor AI handles all Tank aiming and fire
			// between the handler's short dodge bursts.
			if ( cf_soldier_spawner.HandleHazardBehavior( self, this, hazardThreat, now ) )
				return 0.05;

			// A visible Hunter, Smoker, Jockey, or Charger currently pinning any
			// survivor is the one thing native AI won't prioritize on its own -
			// force it, same as before. Everything else is left to native AI.
			//
			// v1.6.5, live-reported 2026-08-11 ("aiming left and right, not
			// shooting... until the survivor gets incapped"). Three per-tick
			// behaviours here were fighting each other and each other's target:
			//
			//   1. the target was re-picked from scratch every 0.05s with no
			//      latch, so one occluded trace behind the held survivor ended
			//      the engagement (see AcquireRescueTarget)
			//   2. BOT_CMD_ATTACK was re-issued every tick, and a commanded bot
			//      restarts its acquire-settle-fire cycle on each new command,
			//      so it never got far enough to actually fire
			//   3. SnapEyeAngles ran every tick on top of that, so script aim
			//      and native aim pulled the same head in two directions
			//
			// Fixed the way the Tank path already was (HandleHazardBehavior's
			// own comment): latch the target, command the bot ONCE per target,
			// and let native AI own the eyes from there. Expert assist damage
			// stays - that is the part that closes a pin quickly, and it needs
			// only a traceable aim point, not control of the soldier's head.
			// Veteran AI Phase A: scored pin emergencies that include pinned soldiers.
			// Returns the AcquireRescueTarget shape, so the command and assist code below
			// is unchanged. With the flag off the v2.7.1 call runs exactly as before.
			local rescue = null;
			if ( cf_soldier_spawner.VeteranPinEnabled() )
			{
				rescue = cf_soldier_spawner.VeteranSelectPin( self, this, now, 5000.0,
					"cf_soldier_rescue_target", "cf_soldier_rescue_until" );
			}
			else
			{
				rescue = cf_soldier_spawner.AcquireRescueTarget( self, this, now );
			}
			if ( rescue != null )
			{
				// v1.6.6: re-assert on a slow beat as well as on a target change.
				// v1.6.5 commanded once per target and never again, which is
				// correct for a lone SI but leaves nothing to restore rescue
				// priority if native AI drops the order under horde pressure -
				// live-reported as "trouble rescuing when a horde is coming".
				// rescue_command_refresh is deliberately far longer than the
				// bot's own acquire-settle-fire cycle, so re-asserting cannot
				// bring back the 20 Hz command spam that caused the v1.6.5 sweep.
				local commanded = ( "cf_soldier_rescue_commanded" in this ) ? this.cf_soldier_rescue_commanded : null;
				local commandedAt = ( "cf_soldier_rescue_command_time" in this ) ? this.cf_soldier_rescue_command_time : 0.0;
				if ( commanded != rescue.entity
					|| ( now - commandedAt ) >= cf_soldier_spawner.rescue_command_refresh )
				{
					CommandABot( { cmd = DirectorScript.BOT_CMD_ATTACK, target = rescue.entity, bot = self } );
					this.cf_soldier_rescue_commanded <- rescue.entity;
					this.cf_soldier_rescue_command_time <- now;
				}

				// A clear shot goes to the attacker. Otherwise the assist goes
				// into whatever common infected is standing in the firing lane,
				// so the soldier opens the lane instead of standing there with
				// no legal target - which is what a real player does. Both null
				// means real geometry is in the way: keep the engagement, skip
				// this tick's shot.
				if ( rescue.aimPoint != null )
				{
					cf_soldier_spawner.FireExpertAssist( self, rescue.entity, combatConfig, this, rescue.aimPoint, true );
				}
				else if ( rescue.blocker != null && rescue.blockerPoint != null )
				{
					// v1.6.7: shoot the attacker through the wall rather than
					// dismantling the wall first. Live-reported 2026-08-11: with a horde
					// up, soldiers had to kill every common between them and the pinner
					// before the rescue could land, which on Expert is longer than a
					// pinned survivor has.
					//
					// A Marksman-only version of this was built first, since only sniper
					// rifles penetrate commons in the base game. Both were played and the
					// author picked all-class penetration outright - see
					// rescue_penetrate_commons for the reasoning and the off switch.
					local penetrates = ( "rescue_penetrate_commons" in cf_soldier_spawner )
						&& cf_soldier_spawner.rescue_penetrate_commons;
					if ( penetrates && rescue.targetPoint != null )
						cf_soldier_spawner.FireExpertAssist( self, rescue.entity, combatConfig, this, rescue.targetPoint, true );
					else
						cf_soldier_spawner.FireExpertAssist( self, rescue.blocker, combatConfig, this, rescue.blockerPoint, true );
				}

				this.cf_soldier_had_rescue_target = true;
				this.cf_soldier_return_last_distSqr = -1.0;
				this.cf_soldier_return_stall_ticks = 0;
				return 0.05;
			}
			else if ( this.cf_soldier_had_rescue_target )
			{
				// Only reached once the latch has fully expired, so a released
				// or killed pinner hands control back cleanly instead of the old
				// RESET/ATTACK flapping every other tick.
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
				this.cf_soldier_had_rescue_target = false;
				this.cf_soldier_rescue_commanded <- null;
				this.cf_soldier_rescue_command_time <- 0.0;
			}
		}

		// Follow toggle (E-key): deliberately skips the entire atPost/
		// walk-back/stall-teleport state machine below rather than reusing
		// it against a moving destination. That machine is tuned for a
		// STATIC post - stall detection compares distance progress
		// tick-to-tick with a small margin, and anything past
		// walkback_teleport_distance hard-teleports home - and both would
		// false-trigger constantly against a leader who keeps walking.
		// cf_soldier_hold_origin is left untouched for as long as follow is
		// active; ToggleSoldierFollow writes it once, on stop, so the
		// soldier's post is never lost and normal guarding resumes cleanly.
		if ( following )
		{
			local followOwnerId = ( "cf_soldier_follow_owner" in this ) ? this.cf_soldier_follow_owner : -1;
			local followOwner = GetPlayerFromUserID( followOwnerId );

			// Exactly two ways to lose an owner: they died, or they are gone
			// from the server (GetPlayerFromUserID returns null for a
			// disconnected player, and every read below would throw on it).
			//
			// An INCAPACITATED owner is deliberately not one of them. An
			// earlier version released followers after 3 seconds of the
			// leader being down (a since-deleted follow_owner_timeout field
			// and its incap_since scope timer), which made sense while
			// followers were leashed to a ring point around the leader - a
			// downed leader made that point meaningless. It is actively wrong
			// now: a follower is a team-2 survivor bot running native AI, and
			// reviving a downed survivor is something native AI does on its
			// own. Going down is the moment you most want the soldier to stay,
			// so releasing it there sent your rescuer back to its post instead.
			// If the owner bleeds out, IsDead() catches it a moment later.
			local followOwnerLost = followOwner == null || !followOwner.IsValid() || followOwner.IsDead();

			if ( followOwnerLost )
			{
				local activeHelp = ( "cf_soldier_help_active" in this ) && this.cf_soldier_help_active
					&& !( ( "cf_soldier_help_leaving" in this ) && this.cf_soldier_help_leaving );
				if ( activeHelp && cf_soldier_spawner.MaintainHelpFollowTarget( self, this ) )
					return cf_soldier_spawner.guard_think_interval;

				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: entIndex=" + self.GetEntityIndex()
					+ " lost its follow owner (died or left the server) - auto-releasing." );
				cf_soldier_spawner.CancelSoldierErrand( self, this );
				cf_soldier_spawner.ToggleSoldierFollow( self, null );
				// Falls through to the normal atPost/walk-back logic below
				// this same tick - cf_soldier_hold_origin was just set to
				// the soldier's current position, so it holds right here
				// instead of marching back across the map.
			}
			else
			{
				// HANDS OFF. A follower is commanded exactly once, by
				// ToggleSoldierFollow (team 2 + BOT_CMD_RESET), and then left
				// alone. Native survivor AI owns movement, target selection,
				// aiming, firing, shoving, repositioning, healing and reviving
				// from here on.
				//
				// Modelled directly on Cold Front's own follower NPC
				// (cf_npc_script.nut), which is proof the native AI is fully
				// capable on its own: it never issues a movement order to follow
				// anybody. Every attempt to steer a follower per-tick here made
				// things worse, in three distinct ways - ring positioning made it
				// stutter, a standing move order plus forced fire made it freeze
				// holding the trigger while commons ate it, and a combat "engage"
				// test made it plant itself wherever anything was visible. All
				// three were the same root cause: a commanded bot is not allowed
				// to think.
				//
				// Nothing is layered on top either. An expert-marksmanship pass
				// used to run here, adding guaranteed hitscan damage once native
				// AI had aimed. It was added while followers were still broken
				// and looked useless - but what actually fixed them was the
				// team-2 + BOT_CMD_RESET handover above, not the extra damage.
				// Once they were real survivor bots the damage layer was no
				// longer buying competence, only power, and it was the one part
				// of a follower that was not survivor-like: Cold Front's own
				// follower NPC gets no such help, and this addon elsewhere goes
				// out of its way to fire the REAL weapon rather than apply
				// silent damage (see FireTankWeaponWhileMoving). Removed.
				//
				// Stationary soldiers still have expert assist in the
				// pinned-survivor rescue branch above, which followers skip.
				// That one covers a gap native holdout AI genuinely has; this
				// one did not.
				//
				// Consequence worth knowing: native AI follows the survivor GROUP,
				// not one specific player. With a single human those are the same
				// thing. With several, a follower may drift toward a different
				// survivor - inherent to using native flocking, and the accepted
				// trade for behavior this good.
				//
				// The single, deliberate exception to HANDS OFF: errands. A
				// follower will step out of formation to take a first aid kit
				// or a defibrillator it is walking past, and to use a
				// defibrillator it is carrying on a dead survivor. Native AI
				// does neither - it only picks an item up when it happens to
				// touch it, which is the whole reported problem - and Left 4
				// Bots 2, which does both, cannot reach our soldiers because
				// this think function occupies the one think slot they have.
				// See cf_soldier/errands.nut.
				//
				// Wrapped because an uncaught error in a think function kills
				// that think permanently, and this one owns everything else a
				// soldier does. The errand layer is the newest and least
				// proven part of it, so it is the only part allowed to fail
				// without taking the soldier down with it: report it, switch
				// the feature off for the rest of the session, and carry on.
				// Nothing else in the follow branch can rescue a soldier that
				// native pathing has left behind - see this function's own
				// header comment. Runs before errands so a stuck soldier is
				// brought in rather than sent shopping from wherever it is
				// wedged.
				// Veteran AI Phase A: a pin emergency near a follower or help! reinforcement
				// gets a latched real-weapon attack on the pinner, then native following
				// resumes. The one scripted exception to HANDS OFF besides errands; no
				// assist damage. See UpdateVeteranFollowerPinRescue in cf_soldier/veteran.nut.
				if ( cf_soldier_spawner.VeteranPinEnabled()
					&& cf_soldier_spawner.UpdateVeteranFollowerPinRescue( self, this, now, hazardThreat ) )
					return 0.1;

				// Veteran AI Phases C-F. A revive role (one reviver, the others guard) carries
				// on from the squad thinker's assignment and holds the tick; crowd defence adds
				// shoves, and horde fire spreads targets. All behind their own flags; none
				// adds damage. See cf_soldier/veteran_revive.nut and veteran_combat.nut.
				if ( cf_soldier_spawner.VeteranFlag( "veteran_revive_teams" )
					&& cf_soldier_spawner.UpdateVeteranFollowerRole( self, this, now, hazardThreat, canTeleportHome ) )
					return 0.1;
				if ( cf_soldier_spawner.VeteranFlag( "veteran_crowd_defense" ) )
					cf_soldier_spawner.VeteranCrowdDefense( self, this, now, false );
				if ( cf_soldier_spawner.VeteranFlag( "veteran_horde_fire" ) )
					cf_soldier_spawner.UpdateVeteranHordeFire( self, this, now, followOwner, hazardThreat );

				if ( "UpdateFollowerStuckRecovery" in cf_soldier_spawner )
					cf_soldier_spawner.UpdateFollowerStuckRecovery( self, this, now, followOwner, canTeleportHome );

				if ( ( "UpdateFollowerErrands" in cf_soldier_spawner )
					&& cf_soldier_spawner.follower_errands )
				{
					try
					{
						cf_soldier_spawner.UpdateFollowerErrands( self, this, now, followOwner );
					}
					catch ( error )
					{
						cf_soldier_spawner.follower_errands = false;
						printl( "[CF Finale Soldiers] Follower errands disabled for the rest of this session after an error: " + error );
						cf_soldier_spawner.CancelSoldierErrand( self, this );
					}
				}
				return 0.2;
			}
		}

		if ( !( "cf_soldier_hold_origin" in this ) )
			return 0.25;


		// Return-to-post, ported from the walkback-knockback-recovery
		// experiment in place of the old hard-teleport displacement
		// correction + separate leash nudge (both removed - this single
		// state machine replaces them). Once already at post, just
		// release any leftover move order so native combat AI stays
		// free to fight. Otherwise, as long as nothing is actively
		// engaging the soldier (reads the engine's own
		// m_hasVisibleThreats, never interrupts a real firefight), walk
		// it back with a real BOT_CMD_MOVE order instead of teleporting -
		// this is what makes a Boomer explosion/Charger fling/Tank punch
		// recovery look like a walk-back instead of a pop. Only falls
		// back to a hard teleport if that walk genuinely stalls (fell
		// somewhere unreachable - deep water, off a tall ledge with no
		// way to climb back up, wedged on geometry) for about 6s, so a
		// soldier is never left stranded off-post forever, but a normal
		// longer route (stairs, around a railing) isn't mistaken for
		// being stuck.
		// Veteran AI Phases B and E: a posted soldier standing at its post, with no pin to
		// rescue, takes specials first (Boomer rule included) and shoves/shoots instead of
		// idling while commons hit it. Real weapon and shove only - no assist damage. The
		// tick is shortened while it is fighting so reactions are not 0.25 s late.
		if ( atPost && !this.cf_soldier_was_returning
			&& ( cf_soldier_spawner.VeteranFlag( "veteran_stationary_marksman" )
			|| cf_soldier_spawner.VeteranFlag( "veteran_crowd_defense" ) )
			&& cf_soldier_spawner.UpdateVeteranPostCombat( self, this, now ) )
			return 0.1;

		if ( atPost )
		{
			if ( this.cf_soldier_was_returning )
			{
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
				this.cf_soldier_was_returning = false;
			}
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			this.cf_soldier_hazard_return_pending = false;

			// The initial vehicle-to-post walk is over the moment the
			// soldier is confirmed at post - any FUTURE displacement
			// (real combat knockback) uses the ordinary, more patient
			// stall timeout, never the fast walk-in one.
			if ( ( "cf_soldier_walkin_pending" in this ) && this.cf_soldier_walkin_pending )
				this.cf_soldier_walkin_pending = false;

			// Whatever it was shooting at on the way, the march is over.
			cf_soldier_spawner.ReleaseMarchEngagement( self, this );

			// A "<name> go" order ends where it was aimed: from here on this
			// soldier is an ordinary post-holder again, teleport recovery and
			// all.
			if ( ( "cf_soldier_go_order" in this ) && this.cf_soldier_go_order )
			{
				this.cf_soldier_go_order = false;
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GO] arrived: entIndex=" + self.GetEntityIndex()
					+ " at " + self.GetOrigin() + " (ordered post " + this.cf_soldier_hold_origin + ")" );
			}

			return 0.25;
		}

		// This pause-for-combat branch was written for ordinary
		// knockback recovery (a soldier already settled at its post,
		// flung a few feet by a Boomer/Charger/etc.) - pausing there is
		// harmless since the return trip is short and letting native AI
		// fight first without a fight-vs-walk tug-of-war looks natural.
		// It does NOT belong on the FinaleSpawn vehicle-to-post walk-in
		// (cf_soldier_walkin_pending) - live-tested 2026-07-21 with the
		// director on (a real finale, infected constantly around):
		// soldiers never made progress toward their post at all, only
		// resuming "once it calmed down," effectively never during an
		// actual firefight. Native combat AI keeps fighting regardless
		// of a move order in flight (this addon's whole design already
		// leaves aiming/shooting entirely to native AI - see this
		// function's own top-level comments), so skipping this pause
		// during the initial walk-in just means the soldier marches to
		// its post WHILE defending itself, instead of refusing to move
		// until the map settles down - matching the user's explicit
		// intent for how these soldiers are meant to behave.
		//
		// CORRECTION, live-reported 2026-08-19 (v1.8.6-exp4): the claim
		// above that "native combat AI keeps fighting regardless of a
		// move order in flight" is WRONG, and was always a reasoned
		// guess rather than an observation. An ordered soldier does not
		// shoot on the way at all, and a crowd of commons around it
		// leaves it standing there until it dies. The re-issued move
		// order is itself the cause - a commanded bot restarts its
		// acquire-settle-fire cycle on every new command - which this
		// file already knew, in AcquireRescueTarget's header, about a
		// different symptom. Skipping the pause is still right (a
		// soldier that stops until the map calms down never arrives);
		// what it needed was a real engagement of its own, which is
		// UpdateMarchEngagement, called further down this branch.
		local walkingIn = ( "cf_soldier_walkin_pending" in this ) && this.cf_soldier_walkin_pending;
		local hazardReturn = ( "cf_soldier_hazard_return_pending" in this ) && this.cf_soldier_hazard_return_pending;
		local prioritizeReturn = walkingIn || hazardReturn;
		if ( NetProps.GetPropInt( self, "m_hasVisibleThreats" ) && !prioritizeReturn )
		{
			if ( this.cf_soldier_was_returning )
			{
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
				this.cf_soldier_was_returning = false;
			}
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.25;
		}

		local distSqr = ( self.GetOrigin() - this.cf_soldier_hold_origin ).LengthSqr();

		// A jump this large can't be real combat knockback - see
		// walkback_teleport_distance's own comment. Skip the walk
		// attempt entirely and go straight home instead of trying to
		// path a multi-thousand-unit "recovery."
		local teleportThresholdSqr = cf_soldier_spawner.walkback_teleport_distance * cf_soldier_spawner.walkback_teleport_distance;
		// EXCEPT on a deliberate "<name> go" order. That threshold exists to
		// recognise a displacement no real knockback could have caused, which
		// is a fair reading of a soldier that is suddenly 1500 units from a
		// post it never left on purpose - but an ordered soldier is far from
		// its new post precisely BECAUSE it was just given one, and popping it
		// there instantly is neither what was asked for nor safe (the aim point
		// can be across a gap, through a window, behind a locked door). It
		// walks instead; the stall fallback below still recovers it if the
		// point turns out to be unreachable.
		local goOrder = ( "cf_soldier_go_order" in this ) && this.cf_soldier_go_order;
		// Never interrupt a Tank/Charger launch or a long fall. Once the
		// soldier lands and remains standing for 0.75s, this fallback becomes
		// eligible again and still prevents genuine cross-map stranding.
		if ( distSqr > teleportThresholdSqr && canTeleportHome && !goOrder )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GROUNDDEBUG] entIndex=" + self.GetEntityIndex()
				+ " displaced " + sqrt( distSqr ).tointeger() + " units (beyond " + cf_soldier_spawner.walkback_teleport_distance
				+ ") - teleporting home instantly instead of walking: currentOrigin=" + self.GetOrigin()
				+ " -> holdOrigin=" + this.cf_soldier_hold_origin );
			cf_soldier_spawner.TeleportSoldierTo( self, this, this.cf_soldier_hold_origin );
			CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
			this.cf_soldier_was_returning = false;
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.2;
		}

		// Fight while MOVING (v2.0.3 stable). The old march engagement replaced
		// BOT_CMD_MOVE with BOT_CMD_ATTACK, so firing meant standing still and
		// a crowded bot could still fail to shoot. The shared moving-combat path
		// now keeps the move command, steers one latched target, presses the real
		// weapon and pulses shove. It returns true only to stop the navigation
		// watchdog counting crowd-clearing as a stuck route; walking continues
		// through the rest of this branch either way.
		local underOrders = goOrder || ( ( "cf_soldier_walkin_pending" in this ) && this.cf_soldier_walkin_pending );
		if ( underOrders && cf_soldier_spawner.UpdateMarchEngagement( self, this, now ) )
		{
			this.cf_soldier_return_stall_ticks = 0;
			this.cf_soldier_return_last_distSqr = -1.0;
		}

		local marginSqr = cf_soldier_spawner.walkback_progress_margin * cf_soldier_spawner.walkback_progress_margin;
		if ( this.cf_soldier_return_last_distSqr >= 0 && distSqr >= this.cf_soldier_return_last_distSqr - marginSqr )
			this.cf_soldier_return_stall_ticks++;
		else
			this.cf_soldier_return_stall_ticks = 0;
		this.cf_soldier_return_last_distSqr = distSqr;

		local isWalkingIn = ( "cf_soldier_walkin_pending" in this ) && this.cf_soldier_walkin_pending;
		local isPatientWalkIn = isWalkingIn && ( "cf_soldier_walkin_patient" in this ) && this.cf_soldier_walkin_patient;

		local stallTicksThreshold = ( isWalkingIn && !isPatientWalkIn )
			? cf_soldier_spawner.walkback_stall_ticks_initial_walkin
			: cf_soldier_spawner.walkback_stall_ticks;
		// A matured stall counter is only permission to teleport after native
		// physics and recovery have also reached a stable standing state.
		if ( this.cf_soldier_return_stall_ticks >= stallTicksThreshold && canTeleportHome )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GROUNDDEBUG] entIndex=" + self.GetEntityIndex()
				+ " walk-back STALLED, teleporting: currentOrigin=" + self.GetOrigin()
				+ " -> holdOrigin=" + this.cf_soldier_hold_origin );
			cf_soldier_spawner.TeleportSoldierTo( self, this, this.cf_soldier_hold_origin );
			CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
			this.cf_soldier_was_returning = false;
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.2;
		}

		// REVERTED 2026-07-21, same session: the "issue the move order
		// only once" change above was live-tested and made things
		// worse, not better - soldiers now stopped moving entirely
		// partway through a walk (Hard Rain milltown escape) and, after
		// arriving via a stall-teleport, wandered off their post
		// instead of settling (Blood Harvest). The theory that a fresh
		// move order every tick was cancelling in-progress jumps did not
		// hold up - whatever native behavior (combat AI reacting to
		// infected, a partially-consumed move order, etc.) can divert a
		// soldier mid-walk, continuously re-affirming the destination
		// every tick was actually load-bearing for keeping it committed
		// to walking at all, not the cause of the jump problem. Back to
		// re-issuing CommandABot(BOT_CMD_MOVE) every tick while off-post,
		// exactly as before this session's change - the jump-across-a-
		// gap issue (Hard Rain's boat) remains unsolved, not a regression
		// to chase again with this same theory.
		if ( !this.cf_soldier_was_returning )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GROUNDDEBUG] entIndex=" + self.GetEntityIndex()
				+ " walk-back STARTED: currentOrigin=" + self.GetOrigin()
				+ " -> holdOrigin=" + this.cf_soldier_hold_origin );
		}

		// v1.2.1: user-reported stutter-stepping (stop-and-go instead of
		// a continuous walk) - see walkback_move_reissue_interval's own
		// comment for the full reasoning. Still always issues on the
		// very first tick of a walk-back (this.cf_soldier_was_returning
		// still false here), matching the every-tick behavior's own
		// "load-bearing for keeping it committed to walking at all"
		// finding above - only the REPEAT re-issues while already
		// walking are throttled, never the initial one.
		local shouldIssueMove = !this.cf_soldier_was_returning
			|| ( now - this.cf_soldier_last_move_issue_time ) >= cf_soldier_spawner.walkback_move_reissue_interval;

		this.cf_soldier_was_returning = true;
		if ( shouldIssueMove )
		{
			CommandABot( { cmd = DirectorScript.BOT_CMD_MOVE, pos = this.cf_soldier_hold_origin, bot = self } );
			this.cf_soldier_last_move_issue_time = now;
		}

		// Diagnostic for the "<name> go" order only (v1.8.5-exp4), because the
		// author reported an ordered soldier standing still and the walk-back
		// path has too many gates to guess between: whether the order is even
		// reaching here, whether the bot is being commanded, whether it is
		// physically able to move, and whether it is making progress are four
		// different failures with one symptom. Throttled to one line per
		// second so a long walk cannot flood the log, and gated on the go flag
		// so ordinary knockback recovery logs nothing new.
		if ( goOrder )
		{
			local lastTrace = ( "cf_soldier_go_trace_time" in this ) ? this.cf_soldier_go_trace_time : 0.0;
			if ( now - lastTrace >= 1.0 )
			{
				this.cf_soldier_go_trace_time <- now;
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GO] walk: entIndex=" + self.GetEntityIndex()
					+ " distance=" + sqrt( distSqr ).tointeger()
					+ " origin=" + self.GetOrigin()
					+ " post=" + this.cf_soldier_hold_origin
					+ " team=" + NetProps.GetPropInt( self, "m_iTeamNum" )
					+ " moveType=" + NetProps.GetPropInt( self, "m_MoveType" )
					+ " velocity=" + NetProps.GetPropVector( self, "m_vecAbsVelocity" ).Length().tointeger()
					+ " issuedMove=" + shouldIssueMove
					+ " stallTicks=" + this.cf_soldier_return_stall_ticks + "/" + stallTicksThreshold
					+ " visibleThreats=" + NetProps.GetPropInt( self, "m_hasVisibleThreats" )
					+ " canTeleport=" + canTeleportHome );
			}
		}
		return 0.2;
	}

	if ( !deferThink )
		AddThinkToEnt( player, "CFSoldierGuardThink" );
}

//-----------------------------------------------------
// Follow toggle (E-key) state
//-----------------------------------------------------

// Starts or stops one soldier following `owner`, scoped entirely to that
// soldier - every other soldier is untouched. See CFSoldierGuardThink's
// cf_soldier_following branch for the actual per-tick movement, and
// ApplyMortalModeToLiveSoldiers' follower-skip for why a global !cfmortal
// toggle can never override this while active.
//
// A follower is forced mortal (team 2) on purpose. An immortal team-4 soldier
// walking beside the player is invisible to infected AI, which turns a squad
// into a wall nothing will engage; a follower that left its post is choosing
// to be part of the fight. The previous setting is restored on stop, through
// ResolveMortalStateForSoldier so a follower released far from the real team
// lands on distance-suspended rather than snapping back to vulnerable.
//
// cf_soldier_hold_origin is deliberately NOT touched on start - only on stop,
// where it is rewritten to wherever the soldier currently stands. That is
// what makes "press E again" mean "hold position HERE" rather than "walk all
// the way back to where you originally spawned."
//
// `owner` may be null when force-stopping a soldier whose leader
// disconnected/died (CFSoldierGuardThink's ownerLost path) - no chat
// confirmation is sent in that case.
//
// `announce` is false only for SendSoldierToPoint, which releases a follower
// as the first half of a "<name> go" order and plays its own acknowledgement
// once the soldier is actually walking - "holding position" is the wrong thing
// to say about a soldier that has just been sent somewhere else.
cf_soldier_spawner.ToggleSoldierFollow <- function( soldier, owner, announce = true )
{
	if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
		return;

	local scope = soldier.GetScriptScope();
	local nowFollowing = ( "cf_soldier_following" in scope ) && scope.cf_soldier_following;

	if ( !nowFollowing )
	{
		if ( owner == null || !owner.IsValid() )
			return;

		local ownerUserId = owner.GetPlayerUserId();

		scope["cf_soldier_following"] <- true;
		scope["cf_soldier_follow_owner"] <- ownerUserId;
		scope["cf_soldier_was_returning"] <- false;
		// v2.3.0: a follower is on finite ammunition from this moment, so the
		// pending post resupply is void. Cleared rather than left to expire,
		// because a stale future timestamp would keep SoldierHasUnlimitedAmmo
		// answering "no" for a soldier that has since been posted again.
		if ( "cf_soldier_post_resupply_at" in scope )
			delete scope["cf_soldier_post_resupply_at"];
		// Any "<name> go" order in flight is over the moment the soldier is
		// following again - see SendSoldierToPoint.
		scope["cf_soldier_go_order"] <- false;
		scope["cf_soldier_mortal"] <- true;
		if ( "cf_soldier_distance_suspended" in scope )
			delete scope["cf_soldier_distance_suspended"];
		if ( "cf_soldier_mortal_pending" in scope )
			delete scope["cf_soldier_mortal_pending"];

		// Any hazard dodge still in flight owns a move order and a forced
		// attack input. Both have to go before native AI can be handed the
		// wheel, or the leftovers fight it.
		cf_soldier_spawner.CancelHazardCommands( soldier, scope );
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		// Taking a marching soldier under direct command ends its fight too.
		cf_soldier_spawner.ReleaseMarchEngagement( soldier, scope );

		// Hand the soldier over to native survivor AI, exactly the way Cold
		// Front's own follower NPC does it in cf_npc_script.nut's
		// NPCJoinGroup: set the team FIRST, then reset the bot.
		//
		//     "BOT_CMD_RESET resets the AI to use current team's AI"
		//
		// That ordering is the entire trick, and missing it is what made
		// followers stand and stare. Writing m_iTeamNum alone leaves the bot
		// running the AI it was already using - team 4 holdout behavior, which
		// is "hold this spot and shoot what walks past" and has no concept of
		// following anyone. The soldier was team 2 but still thinking like a
		// turret. The RESET is what makes it re-read the team and start
		// behaving like a real survivor bot.
		//
		// Set here rather than leaving it to the guard think's own team
		// re-assert, because that runs on a later tick and would apply the
		// team change without the RESET that has to accompany it.
		NetProps.SetPropInt( soldier, "m_iTeamNum", 2 );
		NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 2 );
		cf_soldier_spawner.SyncManaCatInventory( soldier );
		NetProps.SetPropInt( soldier, "m_MoveType", 2 );
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
		cf_soldier_spawner.MaintainSoldierReloadCompatibility( soldier, scope );

		// Followers glow blue like the survivor bots, on the same terms the
		// game gives them (no outline on Expert/Realism) - see ApplySoldierGlow.
		// Applied here as well as in the guard think so the outline appears on
		// the key press itself rather than up to a tick later.
		cf_soldier_spawner.ApplySoldierGlow( soldier );

		cf_soldier_spawner.PlaySoldierVoice( soldier, "follow", true );
		if ( announce )
			cf_soldier_spawner.PrivatePrint( owner, "Soldier is now following you." );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ToggleSoldierFollow: entIndex=" + soldier.GetEntityIndex()
			+ " started following userid=" + ownerUserId + " - handed to native survivor AI (team 2 + reset)." );
		// The cross-map record is rewritten on every change rather than at map
		// end, because a co-op transition raises no round_end to hook. See
		// RefreshCarryoverRecord.
		cf_soldier_spawner.RefreshCarryoverRecord();
		return;
	}

	// Errands are a follower-only behavior, so a soldier going back to its post
	// takes no half-finished one with it - the move order and any forced attack
	// input have to be released before the team/reset handover below.
	cf_soldier_spawner.CancelSoldierErrand( soldier, scope );

	scope["cf_soldier_following"] <- false;
	scope["cf_soldier_go_order"] <- false;
	// v2.3.0: holding a post restores the unlimited supply a posted soldier has
	// always had - but not on the instant the order is given.
	//
	// `go` and `defend` both call this function to end the follow BEFORE they
	// issue their move order (see SendSoldierToPoint), so from here on this
	// soldier is "stationary" as far as SoldierHasUnlimitedAmmo is concerned.
	// Without a delay, `all defend` would be a free squad-wide resupply on a
	// command the player issues freely, mid-fight. post_resupply_delay is what
	// makes it a genuine posting rather than a button; set it to 0.0 to have
	// the supply come back immediately.
	scope["cf_soldier_post_resupply_at"] <- Time() + cf_soldier_spawner.post_resupply_delay;
	scope["cf_soldier_hold_origin"] <- soldier.GetOrigin();
	scope["cf_soldier_hold_angles"] <- soldier.GetAngles();
	scope["cf_soldier_return_last_distSqr"] <- -1.0;
	scope["cf_soldier_return_stall_ticks"] <- 0;
	scope["cf_soldier_was_returning"] <- false;
	scope["cf_soldier_walkin_pending"] <- false;
	cf_soldier_spawner.ResolveMortalStateForSoldier( soldier, scope, cf_soldier_spawner.mortal_mode );
	if ( "cf_soldier_mortal_pending" in scope )
		delete scope["cf_soldier_mortal_pending"];
	if ( "cf_soldier_follow_owner" in scope )
		delete scope["cf_soldier_follow_owner"];

	// Same team-then-reset ordering as the start path above, for the same
	// reason in reverse: the soldier is going back to guarding a post, so its
	// AI has to be re-read off whatever team the restored mortal state puts it
	// on. Without the reset it would keep running survivor-follow AI and
	// wander off instead of holding position.
	local restoredTeam = ( ( "cf_soldier_mortal" in scope ) && scope.cf_soldier_mortal ) ? 2 : 4;
	NetProps.SetPropInt( soldier, "m_iTeamNum", restoredTeam );
	NetProps.SetPropInt( soldier, "m_iInitialTeamNum", restoredTeam );
	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
	cf_soldier_spawner.MaintainSoldierReloadCompatibility( soldier, scope );

	// Back to guarding a post - drop the follower outline immediately.
	cf_soldier_spawner.ApplySoldierGlow( soldier );

	if ( announce )
		cf_soldier_spawner.PlaySoldierVoice( soldier, "hold", true );
	if ( announce && owner != null && owner.IsValid() )
		cf_soldier_spawner.PrivatePrint( owner, "Soldier is holding position." );
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ToggleSoldierFollow: entIndex=" + soldier.GetEntityIndex()
		+ " stopped following - new post=" + scope["cf_soldier_hold_origin"] );
	// Also refreshed on STOP, so releasing your last follower clears the
	// record instead of carrying a squad you deliberately left behind.
	cf_soldier_spawner.RefreshCarryoverRecord();
}

// Releases every soldier currently following `owner` - the !cffollowstop
// escape hatch, for when one ends up somewhere awkward to re-aim at.
cf_soldier_spawner.StopAllFollowingForOwner <- function( owner )
{
	if ( owner == null || !owner.IsValid() )
		return 0;

	local released = 0;
	foreach ( soldier in cf_soldier_spawner.CollectFollowersForOwner( owner ) )
	{
		cf_soldier_spawner.ToggleSoldierFollow( soldier, owner );
		released++;
	}
	return released;
}

//-----------------------------------------------------
// "<name> go" order
//-----------------------------------------------------

// Sends one soldier to `destination` and leaves it holding that spot.
//
// No new movement machinery: the destination is written into
// cf_soldier_hold_origin and the walk-back state machine in
// CFSoldierGuardThink - the same one that already walks a soldier back to its
// post after a Charger fling, and a FinaleSpawn soldier from the rescue
// vehicle to its post - does the actual walking. A post is a post however it
// was chosen, so an ordered soldier fights, recovers and holds exactly like
// any other post-holder once it arrives.
//
// A follower has to be released FIRST. The follow branch in the guard think
// returns long before the walk-back code, so a soldier that is still following
// would ignore the new hold origin completely; ToggleSoldierFollow also owns
// the team/BOT_CMD_RESET handover back to holdout AI, the mortal state
// restore, the glow and the cross-map record. It is called silently because
// this order plays its own acknowledgement.
//
// cf_soldier_walkin_pending is set for the same reason a FinaleSpawn walk-in
// sets it: it is what stops the combat-pause branch from parking a soldier
// mid-route until the map "calms down". Ordered soldiers march while fighting.
// The patient stall timeout goes with it - the route to a hand-picked point
// can be long and indirect, and a soldier taking the stairs is not stuck.
cf_soldier_spawner.SendSoldierToPoint <- function( soldier, owner, destination, announce = true )
{
	if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() || destination == null )
		return false;
	if ( soldier.IsDead() || soldier.IsDying() )
		return false;
	// A move order against a crawling body is not carried out, and counting it
	// would report an order that never happened. Same gate the errand runner
	// already applies before it commands a follower anywhere.
	if ( soldier.IsIncapacitated() || soldier.IsHangingFromLedge() )
		return false;

	local scope = soldier.GetScriptScope();

	local wasFollowing = ( "cf_soldier_following" in scope ) && scope.cf_soldier_following;
	if ( wasFollowing )
		cf_soldier_spawner.ToggleSoldierFollow( soldier, owner, false );

	// Any errand or hazard dodge in flight owns a move order of its own, and a
	// leftover order fights the one issued below.
	cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
	cf_soldier_spawner.CancelHazardCommands( soldier, scope );
	// A march engagement from a previous order would suppress this one's move
	// order on the very first tick.
	cf_soldier_spawner.ReleaseMarchEngagement( soldier, scope );

	scope["cf_soldier_hold_origin"] <- destination;
	scope["cf_soldier_hold_angles"] <- soldier.GetAngles();
	scope["cf_soldier_return_last_distSqr"] <- -1.0;
	scope["cf_soldier_return_stall_ticks"] <- 0;
	scope["cf_soldier_return_teleport_ready_since"] <- 0.0;
	scope["cf_soldier_walkin_pending"] <- true;
	scope["cf_soldier_walkin_patient"] <- true;
	scope["cf_soldier_go_order"] <- true;

	// UNFREEZE FIRST. A soldier holding a post is MOVETYPE_NONE (MakeStationary
	// freezes it once it is grounded and at post), and a bot that cannot move
	// has nothing to act a move order on. The guard think would raise the
	// movetype on its own next tick, but the order issued below would already
	// have been spent against a frozen entity by then.
	NetProps.SetPropInt( soldier, "m_MoveType", 2 ); // MOVETYPE_WALK

	CommandABot( { cmd = DirectorScript.BOT_CMD_MOVE, pos = destination, bot = soldier } );

	// Deliberately NOT setting cf_soldier_was_returning here. The guard think
	// treats a false value as "this is the first tick of a walk" and issues the
	// order immediately instead of waiting out walkback_move_reissue_interval;
	// setting it true made the first re-issue a full second late, on top of the
	// order above having been aimed at a still-frozen soldier.
	scope["cf_soldier_last_move_issue_time"] <- 0.0;
	scope["cf_soldier_heal_health"] <- -1;
	scope["cf_soldier_heal_at"] <- Time() + cf_soldier_spawner.mortal_post_heal_delay;

	if ( announce )
		cf_soldier_spawner.PlaySoldierVoice( soldier, "hold", true );

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GO] SendSoldierToPoint: entIndex=" + soldier.GetEntityIndex()
		+ " ordered to " + destination + " from " + soldier.GetOrigin()
		+ " distance=" + ( destination - soldier.GetOrigin() ).Length().tointeger()
		+ " team=" + NetProps.GetPropInt( soldier, "m_iTeamNum" )
		+ " moveType=" + NetProps.GetPropInt( soldier, "m_MoveType" )
		+ " onGround=" + ( ( NetProps.GetPropInt( soldier, "m_fFlags" ) & 1 ) != 0 )
		+ " wasFollowing=" + wasFollowing );
	// The soldier is no longer following, so the cross-map record must lose it
	// - same reasoning as ToggleSoldierFollow's own stop path.
	cf_soldier_spawner.RefreshCarryoverRecord();
	return true;
}

// "all go": every soldier `owner` is allowed to order takes the same order -
// the caller's own followers, or every soldier on the map once !cforderall is
// on (see IsSoldierCommandable).
//
// Each one is offset around the aim point rather than sent to the exact same
// spot. Bots stack and shove when several are commanded to one position, and
// the last thing an ordered squad should do is push each other off the point
// they were sent to. The offsets are ground-traced, and any that finds no
// floor falls back to the aim point itself.
//
// Only the first soldier answers out loud - the follow/hold categories are
// exempt from the squad-wide voice lock, so without this six soldiers would
// all acknowledge at once.
cf_soldier_spawner.SendAllFollowingToPoint <- function( owner, destination )
{
	if ( owner == null || !owner.IsValid() || destination == null )
		return 0;

	local sent = 0;
	foreach ( soldier in cf_soldier_spawner.CollectOrderableSoldiers( owner ) )
	{
		local spot = destination;
		if ( sent > 0 )
		{
			// 2*pi written out, matching the codebase's own degrees-to-radians
			// literal in FindHazardEscapePoint - no math constant is assumed.
			local angle = ( sent * 6.2831853 ) / cf_soldier_spawner.go_order_ring_slots;
			local offset = Vector( destination.x + cos( angle ) * cf_soldier_spawner.go_order_ring_spacing,
				destination.y + sin( angle ) * cf_soldier_spawner.go_order_ring_spacing,
				destination.z );
			// GroundSpawnPoint lifts by its own headroom before tracing down,
			// so the offset point is handed over flat.
			local grounded = cf_soldier_spawner.GroundSpawnPoint( offset, 128 );
			if ( grounded != null )
				spot = grounded;
		}

		if ( cf_soldier_spawner.SendSoldierToPoint( soldier, owner, spot, sent == 0 ) )
			sent++;
	}
	return sent;
}
