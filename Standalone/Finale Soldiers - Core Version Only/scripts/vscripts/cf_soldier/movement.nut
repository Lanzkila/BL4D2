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
	scope["cf_soldier_hold_origin"] <- holdOrigin;
	scope["cf_soldier_hold_angles"] <- player.GetAngles();
	scope["cf_soldier_had_rescue_target"] <- false;
	scope["cf_soldier_return_last_distSqr"] <- -1.0;
	scope["cf_soldier_return_stall_ticks"] <- 0;
	scope["cf_soldier_return_teleport_ready_since"] <- 0.0;
	scope["cf_soldier_was_returning"] <- false;
	scope["cf_soldier_last_move_issue_time"] <- 0.0;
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
	scope["CFSoldierGuardThink"] <- function()
	{
		// A mortal soldier can be taken over by a human. Detach immediately:
		// none of the stationary movement/state machinery may touch a player.
		if ( !IsPlayerABot( self ) )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] Soldier bot was taken over by a human - detaching guard think." );
			AddThinkToEnt( self, null );
			return -1;
		}

		// Silence only this soldier's native survivor scenes. Re-registering
		// also restores its g_rr rule after a response-scope rebuild.
		cf_soldier_spawner.MaintainSoldierVoiceState( self );

		// Keep the follower outline in step with the game: a difficulty change
		// mid-round, or a follow state that came back from a defibrillator
		// revival or a map carryover rather than from the E-key toggle.
		cf_soldier_spawner.ApplySoldierGlow( self );

		local now = Time();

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
			this.cf_soldier_hold_origin = self.GetOrigin();
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
		}

		// If a Hunter/Smoker/Jockey/Charger is actively pinning THIS
		// soldier (not another survivor), let it happen exactly like it
		// would for a real survivor - no fighting it. Previous versions
		// hard-froze the soldier back to its post every 0.05s DURING
		// the pin itself, which visibly fought the attacker's own carry
		// animation (a stutter/rubber-band "displacement" effect - the
		// user specifically reported this for Charger charges). Now the
		// pin is left completely alone while active (movetype gate
		// below forces MOVETYPE_WALK for it, same as any other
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
				local nearestSqr = cf_soldier_spawner.NearestRealSurvivorDistanceSqr( self );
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
		// This does not endanger a finale: ConvertLiveMortalSoldiers still
		// takes every mortal soldier, followers included, off the boarding
		// roster when the rescue vehicle arrives.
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

		if ( !self.IsIncapacitated() && !isPinned && eligibleForDistanceDodge )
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
		cf_soldier_spawner.UpdateProgressionBypass();
		local progressionBypass = cf_soldier_spawner.IsProgressionBypassActive()
			&& !self.IsIncapacitated() && !isPinned;
		local desiredTeam = ( ( "cf_soldier_mortal" in this ) && this.cf_soldier_mortal && !progressionBypass ) ? 2 : 4;
		if ( NetProps.GetPropInt( self, "m_iTeamNum" ) != desiredTeam )
		{
			NetProps.SetPropInt( self, "m_iTeamNum", desiredTeam );
			NetProps.SetPropInt( self, "m_iInitialTeamNum", desiredTeam );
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
			if ( this.cf_soldier_had_rescue_target )
			{
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
				this.cf_soldier_had_rescue_target = false;
			}
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.05;
		}

		if ( self.IsIncapacitated() )
		{
			cf_soldier_spawner.CancelHazardCommands( self, this );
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
			local rescueTarget = cf_soldier_spawner.FindVisiblePinnedThreat( self, 5000 );
			if ( rescueTarget != null )
			{
				local aimPoint = cf_soldier_spawner.GetVisibleAimPoint( self, rescueTarget );
				if ( aimPoint != null )
				{
					cf_soldier_spawner.AimSoldierAtTarget( self, rescueTarget, true, aimPoint );
					CommandABot( { cmd = DirectorScript.BOT_CMD_ATTACK, target = rescueTarget, bot = self } );
					cf_soldier_spawner.FireExpertAssist( self, rescueTarget, combatConfig, this, aimPoint, true );
					this.cf_soldier_had_rescue_target = true;
					this.cf_soldier_return_last_distSqr = -1.0;
					this.cf_soldier_return_stall_ticks = 0;
					return 0.05;
				}
			}
			else if ( this.cf_soldier_had_rescue_target )
			{
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
				this.cf_soldier_had_rescue_target = false;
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
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: entIndex=" + self.GetEntityIndex()
					+ " lost its follow owner (died or left the server) - auto-releasing." );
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
		// Never interrupt a Tank/Charger launch or a long fall. Once the
		// soldier lands and remains standing for 0.75s, this fallback becomes
		// eligible again and still prevents genuine cross-map stranding.
		if ( distSqr > teleportThresholdSqr && canTeleportHome )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GROUNDDEBUG] entIndex=" + self.GetEntityIndex()
				+ " displaced " + sqrt( distSqr ).tointeger() + " units (beyond " + cf_soldier_spawner.walkback_teleport_distance
				+ ") - teleporting home instantly instead of walking: currentOrigin=" + self.GetOrigin()
				+ " -> holdOrigin=" + this.cf_soldier_hold_origin );
			self.SetOrigin( this.cf_soldier_hold_origin );
			NetProps.SetPropVector( self, "m_vecAbsVelocity", Vector() );
			self.SetVelocity( Vector( 0, 0, 0 ) );
			CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
			this.cf_soldier_was_returning = false;
			this.cf_soldier_return_last_distSqr = -1.0;
			this.cf_soldier_return_stall_ticks = 0;
			return 0.2;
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
			self.SetOrigin( this.cf_soldier_hold_origin );
			NetProps.SetPropVector( self, "m_vecAbsVelocity", Vector() );
			self.SetVelocity( Vector( 0, 0, 0 ) );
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
cf_soldier_spawner.ToggleSoldierFollow <- function( soldier, owner )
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
		scope["cf_soldier_mortal"] <- true;
		if ( "cf_soldier_distance_suspended" in scope )
			delete scope["cf_soldier_distance_suspended"];
		if ( "cf_soldier_mortal_pending" in scope )
			delete scope["cf_soldier_mortal_pending"];

		// Any hazard dodge still in flight owns a move order and a forced
		// attack input. Both have to go before native AI can be handed the
		// wheel, or the leftovers fight it.
		cf_soldier_spawner.CancelHazardCommands( soldier, scope );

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
		NetProps.SetPropInt( soldier, "m_MoveType", 2 );
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

		// Followers glow blue like the survivor bots, on the same terms the
		// game gives them (no outline on Expert/Realism) - see ApplySoldierGlow.
		// Applied here as well as in the guard think so the outline appears on
		// the key press itself rather than up to a tick later.
		cf_soldier_spawner.ApplySoldierGlow( soldier );

		cf_soldier_spawner.PlaySoldierVoice( soldier, "follow", true );
		cf_soldier_spawner.PrivatePrint( owner, "Soldier is now following you." );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ToggleSoldierFollow: entIndex=" + soldier.GetEntityIndex()
			+ " started following userid=" + ownerUserId + " - handed to native survivor AI (team 2 + reset)." );
		// The cross-map record is rewritten on every change rather than at map
		// end, because a co-op transition raises no round_end to hook. See
		// RefreshCarryoverRecord.
		cf_soldier_spawner.RefreshCarryoverRecord();
		return;
	}

	scope["cf_soldier_following"] <- false;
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

	// Back to guarding a post - drop the follower outline immediately.
	cf_soldier_spawner.ApplySoldierGlow( soldier );

	cf_soldier_spawner.PlaySoldierVoice( soldier, "hold", true );
	if ( owner != null && owner.IsValid() )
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

	local ownerUserId = owner.GetPlayerUserId();
	local released = 0;
	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_following" in scope ) || !scope.cf_soldier_following )
			continue;
		if ( !( "cf_soldier_follow_owner" in scope ) || scope.cf_soldier_follow_owner != ownerUserId )
			continue;

		cf_soldier_spawner.ToggleSoldierFollow( soldier, owner );
		released++;
	}
	return released;
}
