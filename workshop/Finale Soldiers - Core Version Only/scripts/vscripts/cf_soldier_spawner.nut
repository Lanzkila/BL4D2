//-----------------------------------------------------
// Cold Front Soldier Spawner - Core
//-----------------------------------------------------
// Hybrid build:
// - L4D2 survivor sets keep v3's native Passing-survivor spawn path.
// - L4D1 survivor sets use the Admin System / VSLib extra-bot allocation path.
// - Every soldier stays on holdout team 4 from birth, preserving v3 combat AI,
//   unless mortal mode is on (!cfmortal), which spawns them on the real
//   survivor team (2) instead - shootable/killable like a normal survivor,
//   but still locked to their marked spot by the same guard-think that
//   already resists knockback/pins for immortal soldiers.
// Chat commands: !cfrifle, !cfsniper, !cfmg, !cfshotgun, !cfremove, !cfammo, !cfmortal, !cfnorevive, !cfdebug off/on, !cfwelcome
// !cfremove only clears these manually spawned soldiers - AutoSpawn's own
// soldiers (cf_autospawn.nut) are removed separately with !cfmarkremove.
// Console functions include CFSpawnRifle(), CFRemoveSoldiers(), CFToggleUnlimitedAmmo(), CFToggleMortalSoldiers(), and CFSetDebugLogs().
//
//-----------------------------------------------------
// This file is the CONTROLLER. Behavior lives in cf_soldier/.
//-----------------------------------------------------
// All behavior functions sit on the ::cf_soldier_spawner root-table object,
// as they did when this was one 7,500-line file. Nothing about the public
// surface changed - every call is still cf_soldier_spawner.Foo( ... ), and
// every call resolves against the root table at call time, which is why the
// include order below is free and why mutual dependencies between modules are
// harmless.
//
// This file, in order:
//   1. soldier model precache and the VSLib notifications shim
//   2. the state table - all 123 data fields, the single source of truth.
//      Modules declare NO state; they read and write cf_soldier_spawner.<field>
//   3. the IncludeScript chain
//   4. guarded ::CF* global entry points
//   5. the init tail, which is the ONE place order actually matters
//
// Where behavior lives:
//   util        logging, chat splitting, debug toggles, display names, type
//               normalization, slot/orphan counting, small math, safe props
//   voice       custom WAV playback, native scene/fall muting, idle
//               scheduling, per-soldier voice state, fall-mute thinker
//   commands    access control, chat-command matching, ammo/mortal modes,
//               settings load/save
//   weapons     selection, ammo tables, give/restore/destroy, depleted removal
//   combat      target validity/visibility, aim points, hazard + Tank
//               detection, dodge destinations, aiming, expert-assist fire
//   placement   ground/crouch tracing, forward spawn origin, survivor state
//               capture/restore, character-4 juggling, admin-style staging
//   lifecycle   spawn/setup/conceal/reveal, cleanup, every removal variant,
//               rollback/expiry, and IsSpawnedSoldier (the identity boundary)
//   movement    MakeStationary and the CFSoldierGuardThink closure, return
//               teleport readiness, revive-link clearing.  HIGHEST RISK FILE
//   finale      progression bypass, rescue trigger discovery, boarding
//               checks, live-mortal conversion
//   defib       death recording, manual defib targeting, replacement spawn,
//               get-up sequence, native restore, fallback thinker
//   events      the events table with all 17 OnGameEvent_* handlers
//
// VPK packing: every file under scripts/vscripts/cf_soldier/ must be packed.
// A missing module is a PARTIAL load - the table exists but some functions do
// not, which surfaces as "the index 'X' does not exist" at first use rather
// than at load time. Verify the packed file list before any release build.
//
// See docs/REFACTOR_MODULE_PLAN.md for the split rationale and constraints.

// Core ships no soldier models of its own. A separately installed Model Pack
// supplies the actual .mdl/material files. Enable exactly one Model Pack at a
// time: each current pack intentionally overrides these same compiled paths.
//
// These paths cannot be namespaced without recompiling the models from their
// missing source assets: Source's MDLCache resolves each companion .vvd using
// the internal name baked into the compiled .mdl.
local CF_SOLDIER_MODELS = [
	"models/survivors/survivor_namvet.mdl",
	"models/survivors/survivor_teenangst.mdl",
	"models/survivors/survivor_biker.mdl",
	"models/survivors/survivor_manager.mdl",
	"models/survivors/soldier_rifle.mdl",
	"models/survivors/soldier_sniper.mdl",
	"models/survivors/soldier_mg.mdl"
];

// A missing Model Pack can make PrecacheModel throw during script load.
// Keep the command system alive and print a useful normal warning instead.
foreach ( model in CF_SOLDIER_MODELS )
{
	try
	{
		if ( !IsModelPrecached( model ) )
			PrecacheModel( model );
	}
	catch ( error )
	{
		printl( "[CF Finale Soldiers] Failed to precache " + model
			+ " - is a Model Pack addon installed? Error: " + error );
	}
}

if ( !( "CFEnsureVSLibNotifications" in getroottable() ) )
	::CFEnsureVSLibNotifications <- null;
::CFEnsureVSLibNotifications = function()
{
	if ( !( "VSLib" in getroottable() ) || !( "EasyLogic" in ::VSLib ) || !( "Notifications" in ::VSLib.EasyLogic ) )
		return;

	local notifications = ::VSLib.EasyLogic.Notifications;
	if ( !( "OnLeaveSafeArea" in notifications ) )
		notifications.OnLeaveSafeArea <- {};
	if ( !( "OnSurvivorsLeftStartArea" in notifications ) )
		notifications.OnSurvivorsLeftStartArea <- {};
	if ( !( "OnLeftConcertStage" in notifications ) )
		notifications.OnLeftConcertStage <- {};
}
CFEnsureVSLibNotifications();
EntFire( "worldspawn", "RunScriptCode", "CFEnsureVSLibNotifications()", 0.1 );

//-----------------------------------------------------
// 2. STATE TABLE - 123 data fields, the single source of truth
//-----------------------------------------------------
// No module declares state. Every module reads and writes these through
// cf_soldier_spawner.<field>. Fields are grouped by the module that primarily
// uses them in docs/REFACTOR_MODULE_PLAN.md §5.1, but the declarations
// themselves deliberately stay here - splitting data away from the one state
// table is the duplicate-state failure the split exists to avoid.
//
// voice_files in particular is read by the init precache loop at the bottom of
// this file, so it must be present before any module loads.

if ( !( "cf_soldier_spawner" in getroottable() ) )
	::cf_soldier_spawner <- null;

::cf_soldier_spawner =
{
	allow_npc_spawn = false,

	spawn_busy = false,

	pending_type = "rifle",

	pending_origin = null,

	pending_angles = null,

	spawn_extra_count = 0,

	spawn_extra_done = 0,

	spawned = [],

	// Mortal soldiers are normal team-2 survivors while alive, so the engine
	// rebuilds them with normal survivor presentation/loadout after a defib.
	// Keep the soldier identity outside the entity's script scope while it is
	// dead, keyed by the userid carried by both player_death and
	// defibrillator_used.subject. This survives any scope/think reset performed
	// by the native resurrection path.
	dead_soldiers = {},

	// Extra survivor bodies can fail the engine's native defibrillator target
	// lookup before defibrillator_used ever fires. A dedicated, non-player
	// thinker watches for a real defibrillator primary-attack aimed at one of
	// the recorded bodies, then uses the addon's already-proven spawn pipeline
	// to create the replacement soldier. Keeping the thinker off player
	// entities avoids replacing any think function installed by another addon.
	defib_fallback_thinker = null,

	defib_fallback_holds = {},

	pending_manual_defibs = {},

	defib_fallback_range = 160,

	// v1.5.6: consecutive blocked 0.05s ticks a defibrillator hold tolerates
	// before it is actually cancelled - a fifth of a second. Every condition
	// the hold checks is sampled 20x/sec and has been seen to blink for a
	// single tick with the player doing nothing wrong (an outside weapon
	// switch dropping IN_ATTACK, the item slot re-indexing). Cancelling on
	// the first bad tick is what produced the long-standing "I have to defib
	// him twice" report; see DefibFallbackThink's mid-hold branch.
	defib_hold_grace_ticks = 4,

	// v1.5.29: how far from the player a returning carried-over follower is
	// placed. Close enough to read as "it came back with you", far enough not to
	// spawn inside the player. See GetCarryoverSpawnOrigin.
	carryover_spawn_distance = 64,

	// v1.5.25: every adopted body retired this map, kept so the experimental
	// !cfreclaim command has something to act on. Entries are never removed on
	// success - a reclaim that works leaves an invalid handle, which the command
	// skips - because the point is to be able to try again after one attempt
	// crashes and the map reloads.
	retired_bodies = [],

	// v1.5.7: whether this build has been able to read the engine's own
	// progress-bar netprops off a player. null = not yet attempted, true =
	// readable (the fallback mirrors the game's real bar), false = not
	// available on this engine build, so the accumulated-held-time timer is
	// used instead. Decided once, on the first read, and logged either way.
	engine_progress_props_ok = null,

	// Follow toggle (E-key): same lazily-created, never-detached info_target
	// thinker pattern as defib_fallback_thinker above, for the same reason -
	// the poll has to run even when no individual soldier is thinking, and it
	// must never replace a think function some other addon installed on a
	// player entity. One thinker is shared by every soldier and every player.
	// See EnsureFollowInputThinker/FollowInputThink in commands.nut.
	follow_input_thinker = null,

	// Cross-map follower carryover queue, drained one soldier per spawn by
	// RestoreCarriedFollowers. Held here rather than passed through the
	// EntFire retry chain because RunScriptCode can only carry literals - an
	// array cannot survive that round trip. null means no restore in flight.
	//
	// The RECORD itself is not here and deliberately not in this table at all:
	// it lives in ems/finale_soldier/followers.txt, because this whole table is
	// reassigned on every script load and a live test proved the script VM does
	// not survive a campaign map transition. See RefreshCarryoverRecord.
	carryover_pending = null,
	carryover_report = null,
	carryover_report_id = 0,

	// Both must be true before a carried record may be restored, and they can
	// arrive in either order - whichever handler is second does the work.
	//
	// carryover_transitioned is the one that matters. Live-tested 2026-08-04:
	// a record saved on c8m2_subway was restored after manually loading
	// c8m1_apartment, because "the map name differs" is true of ANY map change -
	// a new campaign, a console map command, restarting from the first chapter.
	// player_transitioned only ever fires for a survivor who actually carried
	// over from the previous map, so it is what separates a real campaign
	// progression from someone simply loading a different map.
	//
	// carryover_round_ready guards the other direction: round_start_post_nav
	// destroys every soldier on the map, so restoring before it has run would
	// spawn a squad only to have it cleaned up moments later.
	carryover_transitioned = false,

	carryover_round_ready = false,

	// v1.6.10-exp7: which restore chain is the live one. Bumped every time a
	// real caller enters RestoreCarriedFollowers; a self-reschedule carrying an
	// older token returns immediately. round_start_post_nav and one
	// player_transitioned per transitioning survivor all call in, and before
	// this each left a self-rescheduling chain of its own running to the end of
	// the restore - five at once in the 2026-08-11 capture. They shared the
	// pending queue so they never duplicated a soldier, but each had its own
	// attempt counter and the first to run out discarded everyone's records.
	carryover_chain = 0,

	// v1.6.10: false unless round_start_post_nav has confirmed a round is
	// actually running. Every per-tick think this addon installs stands down
	// while it is false.
	//
	// A versus round does not reload the map. The engine ends the round, moves
	// every survivor-team player to SPECTATOR, shows the scoreboard, reloads the
	// scripts twice and starts the next round on the same map - and our soldier
	// bots, which are real connected players, ride through all of it. The engine
	// owns them completely for that whole window, while the guard think was
	// still running on every one of them, re-asserting m_iTeamNum back to 2
	// every 0.25s against the engine's own SPECTATOR write (live-captured
	// 2026-08-11: "Switching Survivor Bot 'Cpl. Bishop' from team 2 to
	// SPECTATOR" for all three followers, then a crash on the next round).
	//
	// Team writes on a body the engine is carrying across a boundary are the
	// exact operation class this addon has already crashed on five times - see
	// ReleaseAdoptedSoldier for the full account.
	//
	// STARTS FALSE, and that is the important half. Setting it at round_end
	// alone would have been undone seconds later by the script reload the
	// restart performs, which rebuilds this whole table - and the captured log
	// shows the first reload of a versus restart is NOT followed by a
	// round_start_post_nav, so the thinks would have come straight back up on
	// spectator bodies for the rest of the scoreboard. Standing down by default
	// and waiting to be told a round has begun is the only form of this that
	// survives its own reload. Nothing this addon does is meaningful before
	// round_start_post_nav anyway: that handler owns cleanup, AutoSpawn
	// placement and the carryover restore alike.
	round_active = false,

	// One restore per map load, and this flag is what enforces it. Reset for
	// free on every load, because this whole table is reassigned then.
	//
	// Without it the feature ate itself, live-reported 2026-08-04: a restored
	// follower toggles follow, which rewrites the record - now stamped with the
	// CURRENT map. Any later pass reads that back, sees a same-map record
	// (legitimate for a wipe restart) and restores it again, and each round of
	// that writes a longer record. Two followers became three, four, five, six.
	//
	// Several passes are normal and expected: round_start_post_nav and
	// player_transitioned both start one, and each leaves a retry chain in
	// flight. Exactly one may claim the record; the rest must find the door
	// shut.
	carryover_restored = false,

	// v1.5.11: the last time ANY survivor raised player_spawn, and how long the
	// roster has to stay quiet before a carryover restore is allowed to run.
	//
	// A following soldier is a team-2 survivor, so the engine carries it across a
	// chapter like any teammate and restores its name, health, team and character
	// into a player slot on the new map. Live-captured 2026-08-08: the restore
	// fired before that had happened, the engine put the transitioned soldier's
	// state into the very bot it created for our request, we rejected it on the
	// wrong character, and a SECOND soldier was then built - two soldiers with
	// one name between them, which the game disambiguated as "(1)Pvt. Whitfield".
	// Waiting for quiet lets the engine finish, after which AdoptCarriedFollower
	// can see the carried-over soldier and take it over instead of duplicating it.
	carryover_roster_activity = 0.0,
	carryover_roster_settle = 1.5,

	// v1.6.10-exp8: the settle wait a record pays AFTER one has already been
	// placed, and why it is so much shorter.
	//
	// The 1.5s above is waiting for one specific thing: the engine finishing its
	// post-transition rebuild of the survivor roster. Once a soldier has actually
	// been placed, that rebuild is demonstrably over - so every later record was
	// re-paying a debt that had already been settled. Worse, it re-paid it
	// because of ITS OWN predecessor: placing a soldier raises player_spawn,
	// which re-stamps carryover_roster_activity, so each soldier made the next
	// one wait a fresh 1.5s. Four followers cost four full waits.
	//
	// Live-reported 2026-08-11 as "much slower now" against -exp7. Half of that
	// was this and half was -exp7 itself: before it, five concurrent retry chains
	// were polling the same queue, so the restore advanced roughly five times per
	// 0.5s tick. That speed was an accident of the bug, and collapsing to one
	// chain made the real cadence visible for the first time.
	//
	// The full wait is still paid by the FIRST record, which is the one that can
	// actually be harmed - adoption cannot see a carried body until the roster is
	// quiet, and acting early is what produced the duplicate-soldier bug twice.
	carryover_roster_settle_after_first = 0.3,

	// True once this map load's restore has placed at least one soldier, by
	// adoption or by spawn. Only ever read to pick between the two settle
	// windows above.
	carryover_placed_any = false,

	// v1.5.13: entities concealed while waiting to adopt them, keyed by userid,
	// and the counter that gives each conceal its own id. Ids are NEGATIVE so
	// they can never collide with a real spawn id (see ConcealCarriedFollower).
	carryover_concealed = {},
	carryover_conceal_seq = 0,
	// How long a conceal may last before it is undone no matter what. The
	// failure this guards is an invisible-but-solid survivor standing in a
	// doorway, which is worse than the cosmetic problem concealment solves.
	carryover_conceal_timeout = 15.0,
	// Time() of the last player_transitioned, so the log can say how early a
	// carried follower became recognisable relative to arriving.
	carryover_transition_time = 0.0,

	// Last text RefreshCarryoverRecord actually wrote. The refresh is now also
	// driven by a poll (followers take damage and heal without any follow event
	// to hang a write on), so most calls find nothing changed - comparing here
	// keeps that poll from rewriting an identical file every couple of seconds.
	// null means "unknown, write whatever is built next".
	carryover_last_text = null,

	// Throttle for that poll, in FollowInputThink. Health does not need to be
	// caught the frame it changes; it needs to be right by the time the map
	// ends, and a map cannot end within this window of the last poll.
	carryover_poll_time = 0.0,

	carryover_poll_interval = 2.0,

	// Rising-edge state for the +use poll, keyed by userid string. Without it
	// a HELD E key re-toggles follow every single poll tick instead of once
	// per press - the poll samples a button that stays down, not an event.
	follow_use_prev_pressed = {},

	pending_spawns = [],

	setup_queue = {},

	spawn_snapshots = {},

	// Keyed "<spawn id>:<entity index>" while a deferred DiscardMismatchedSpawnBot
	// check is armed for a bot the engine created on the wrong character slot,
	// so repeated player_spawn events for the same entity only ever arm it once.
	mismatched_spawn_bots = {},

	spawn_count = 0,

	//-------------------------------------------------
	// Player-slot budget (see GetSlotBudget in util)
	//-------------------------------------------------
	// A soldier is a real connected player, and so is every AI special
	// infected and every Tank - they all come out of the same maxplayers
	// pool. Common infected and the Witch are ordinary NPCs and cost
	// nothing here. Fill the pool with soldiers and the director simply
	// stops spawning special infected, silently; at a finale that includes
	// the Tank the map is waiting on, which can stall a campaign outright.
	// So soldier spawns keep a reserve of slots free instead of taking the
	// pool down to zero.

	// Total connected-player slots this server has (maxplayers). Not
	// readable from VScript at all, so it is either learned (the first
	// spawn that times out with no free slot proves the ceiling is exactly
	// the number of slots in use at that moment) or declared by the host
	// with !cfslots N. null = not known yet, and the budget check is
	// skipped entirely - unknown must never block a spawn that the engine
	// would have accepted.
	slot_ceiling = null,

	// "learned" or "manual" - only affects what !cfslots reports, and
	// whether a later observation is allowed to correct the value. A
	// learned ceiling self-heals upward whenever more slots than that are
	// seen in use (the timeout it was learned from had some other cause);
	// a host-declared one is left exactly as typed.
	slot_ceiling_source = "learned",

	// Slots held back for infected. null = derive from the director's own
	// z_max_player_zombies (clamped by slot_reserve_min/max, plus one for
	// the Tank); a number = exactly that many, set with !cfreserve N.
	slot_reserve_override = null,

	// Clamp applied to the derived reserve. z_max_player_zombies defaults
	// to 8 but coop rarely runs that many at once, so reserving all of it
	// costs soldiers for no gain; 0 of it risks a finale Tank that can
	// never spawn. One extra slot is added on top for the Tank itself.
	slot_reserve_min = 2,

	slot_reserve_max = 6,

	// AutoSpawn/FinaleSpawn fire every saved point in one batch, so a full
	// server would otherwise print one refusal line per point. Chat gets
	// one line per this many seconds; the debug log always gets all of them.
	slot_refusal_print_interval = 5.0,

	slot_refusal_print_time = 0.0,

	cleanup_origin = Vector( 0, 0, -10000 ),

	l4d1_behavior = 1,

	extra_bills = [],

	extra_bills_data = {},

	// Set once per round the first time an admin-path spawn needs character 4
	// - see PrepareAdminStyleExtraBotSpawn's comment for why this is
	// permanent (never restored) instead of claimed-and-given-back per spawn.
	character4_freed = false,

	// null = nobody should currently hold character 4 (the vacate case); a
	// userid = that specific player should still hold it (the artificial-claim
	// fallback case). Re-verified on every spawn attempt so external
	// interference with character 4 (e.g. a broken third-party plugin) gets
	// detected and self-healed instead of silently breaking future spawns -
	// see PrepareAdminStyleExtraBotSpawn's drift-check comment.
	character4_expected_holder = null,

	// The human-Bill spawn workaround moves a player who was originally on
	// character 0 onto character 4 so SpawnSurvivor(4) has a safe holder. Keep
	// the userid of that specific human so a later death can put the dead
	// identity back on its original character before native defib resolution.
	// Null means no human was moved by this addon this round.
	character4_human_vacated_userid = null,

	// Set by PrepareAdminStyleExtraBotSpawn to whichever BOT it just borrowed
	// onto character 4 - null if nobody was genuinely assigned. Read right
	// after by SpawnAtPosition to stage the spawner at THAT SAME player's
	// position instead of computing staging beforehand from a stale search
	// that can land on the human. Only ever set when a real assignment
	// happened - see the "safe to fire" note on admin_spawn_safe below for why
	// this must never be set for cosmetic/staging-only purposes.
	admin_borrowed_bot = null,

	// Recomputed fresh on every admin-path spawn attempt by
	// PrepareAdminStyleExtraBotSpawn. True only when a REAL character-4
	// assignment exists this round (a genuine vacated holder, a genuine
	// transient bot borrow this call, or the classic roster's proven
	// steady-state after its one-time vacate). SpawnAtPosition refuses to fire
	// SpawnSurvivor at all when this is false - live-confirmed 2026-07-20 that
	// firing it with nobody genuinely on character 4 doesn't just fail
	// quietly, it reaches for the connected human and forcibly moves/snaps
	// them regardless of staging position, m_survivorCharacter, or anything
	// else script-controlled. See PrepareAdminStyleExtraBotSpawn's comment.
	admin_spawn_safe = false,

	// Persists across the whole round once a genuine classic-roster vacate has
	// happened (character4_freed alone can't be trusted for this - it also
	// goes permanently true on the OTHER, unsafe dead-end path, see
	// PrepareAdminStyleExtraBotSpawn). Reset alongside character4_freed at
	// every genuine round boundary and on drift recovery.
	character4_classic_vacated = false,

	// Deferred records for a human Bill death while the spawn workaround owns
	// character 4. The death model may appear a tick after player_death, so the
	// defib module keeps the death origin while it aligns both identities.
	human_bill_defib_records = {},

	direct_hidden_survivors = [],

	direct_hidden_data = {},

	floor_offset = 4,

	// How much vertical clearance above a floor point counts as "enough to
	// stand" - see NeedsCrouchAt.
	//
	// Was 68 through v2.3.4-exp2, chosen as "comfortably below a normal
	// standing hull" and explicitly never tuned against real hull heights. That
	// margin is the bug. A standing survivor hull is about 71-72 units tall, so
	// a 69- or 70-unit gap passed the test, no crouch was forced, and the
	// soldier stood there with its head inside the ceiling - which is exactly
	// what the exp2 live test produced on top of a bank of filing cabinets,
	// while the same build crouched correctly in a lower room nearby.
	//
	// exp5 shipped 74 - the hull plus a margin - on the reasoning that crouching
	// where a survivor could just barely stand is the harmless direction to be
	// wrong in. Live-reported on exp5, once the crouch itself finally worked:
	// it is not harmless, it is visible. Soldiers were crouching in spots a
	// survivor stands in normally, which is what a margin ON TOP of the hull
	// buys - every ceiling between 71 and 74 units up.
	//
	// 72 is the hull with a single unit of slack and nothing else, so the test
	// now answers the same question the player is judging it by: could a
	// survivor stand here.
	standing_clearance_required = 72,

	// Release threshold, used only in the standing-up direction (see
	// UpdateLowCeilingCrouch). Without it a soldier sitting on exactly the
	// boundary - a doorway lintel, a sloped ceiling - would duck and stand
	// alternately as it shifted a unit either way, since the crouch is
	// re-evaluated several times a second. Four units of hysteresis is enough
	// to settle that and small enough that it never keeps a soldier crouched in
	// a room it plainly fits in.
	standing_clearance_release = 76,

	// How far above a floor point MeasureStandingClearance traces. Only a
	// measurement range - it does not decide anything on its own - so it is
	// generous enough that a logged headroom figure is useful for a gap well
	// above the threshold rather than saturating at it.
	clearance_probe_height = 96,

	// How often a soldier re-tests the ceiling above it (UpdateLowCeilingCrouch).
	// A ceiling does not move, so this only has to keep up with the soldier's
	// own walking speed, and each test costs a trace.
	low_ceiling_check_interval = 0.4,

	// How long after a low-ceiling duck is forced the soldier is kept on a
	// simulated movetype so the duck can actually be applied - see the
	// desiredMoveType decision in CFSoldierGuardThink - and, for the same
	// window, held on the point the duck was decided for so the mid-air duck
	// lift is cancelled rather than baked in. Raised from 0.5 in v2.3.4-exp4:
	// it now has to cover a real fall to the floor, not just a button press.
	low_ceiling_settle_time = 1.5,

	// [SETTLEDEBUG] window: how long after a soldier is made stationary its
	// position, ground state, movetype, forced-duck bit and measured headroom
	// are logged, and how often within it. Debug-only.
	settle_debug_window = 3.0,

	settle_debug_interval = 0.4,

	// How far SnapSpawnToFloor looks down to close a placement's floor_offset
	// hover. Four times the offset it is correcting and no more - it must not be
	// able to find a different surface.
	spawn_snap_search = 16,

	// Stuck-in-geometry recovery (UpdateSuspendedRecovery). How long a soldier
	// must be motionless in mid-air, off its post, before it is treated as
	// embedded in world geometry rather than in flight. Long enough that no
	// launch apex, no lift ride and no knockback arc reaches it.
	suspended_recovery_time = 2.0,

	// The speed below which "in mid-air" counts as motionless, in any axis
	// combined. A thrown, falling or carried soldier is always well above this.
	suspended_recovery_speed = 8.0,

	// Manual spawn (!cfrifle etc.) placement - see GetForwardSpawnOrigin.
	// How far down the crosshair line a spawn point is looked for. Generous
	// on purpose: the soldier should land wherever the player is actually
	// aiming, across a room or a street, not at a fixed short distance.
	manual_spawn_aim_range = 4096,

	// Pulled back along the aim line from whatever the crosshair hit, so the
	// soldier is never created flush against/inside a wall or prop face
	// (a standing survivor hull is 32 units wide, so half of it plus slack).
	manual_spawn_surface_backoff = 32,

	// Smallest horizontal separation kept from the spawning player - stops
	// an aim straight down at your own feet from spawning a soldier inside
	// you (the aim line legitimately hits ground half a hull away there).
	manual_spawn_min_distance = 48,

	// Downward floor search under the aimed point. Deeper than the 512 used
	// by the other ground traces in this file because a distant crosshair
	// point can legitimately sit high up a wall with its real floor well
	// below it - a shorter search would just miss and fall back.
	manual_spawn_ground_search = 1024,

	// How far ABOVE the crosshair point that downward search starts. Small
	// on purpose - see GroundSpawnPoint. The 96 the other ground traces in
	// this file use would start above any slab thinner than 96 units and
	// land the soldier on its roof when the player aimed at its underside.
	manual_spawn_ground_headroom = 8,

	// Used only when the crosshair yields nothing groundable (aimed at sky,
	// or at a surface with no floor under it within the search). This is the
	// pre-crosshair fixed-distance behavior, kept verbatim as the safety net.
	manual_spawn_fallback_distance = 120,

	// Standard Source engine player flag (FL_DUCKING = 1<<1, "player is fully
	// crouched"). Read straight off VSLib's own flag table in the Admin System
	// install on this machine, where IsDucking() is this flag and nothing else -
	// so unlike the button bits below, this one is not an assumption.
	//
	// This is the flag the engine's FinishDuck sets, and the one the animation
	// state, the movement speed code and native bot locomotion all read. Writing
	// m_Local.m_bDucked without it produces a ducked collision hull that nothing
	// downstream knows about - which is why a soldier spawned crouching walked
	// slowly when told to follow, and kept crouch-walk speed after standing up.
	FL_DUCKING = 2,

	// Standard Source engine in_buttons.h bits (IN_ATTACK = 1<<0,
	// IN_DUCK = 1<<2), unchanged
	// across every Source/L4D game - not something this codebase has
	// verified empirically before, unlike most other engine assumptions in
	// this file. Used for FinaleSpawn's vehicle-arrival auto-crouch (see
	// GetVehicleAnchor's needsCrouch and SetupSoldier) via the SAME
	// m_afButtonForced netprop VSLib's ForceButton()/UnforceButton() already
	// use elsewhere on this server (admin_system's own vslib/player.nut) -
	// live-test this specifically before trusting it.
	IN_ATTACK = 1,

	IN_DUCK = 4,

	// IN_ATTACK2 = 1<<11, the shove. Same standard in_buttons.h bit and the
	// same m_afButtonForced mechanism as IN_ATTACK above, and it carries the
	// same caveat: forced buttons are the least empirically verified engine
	// assumption in this file. Used by moving go/defend soldiers and withdrawing
	// help! reinforcements to push common infected out of their route.
	IN_ATTACK2 = 2048,

	// IN_USE = 1<<5, read (not forced) off GetButtonMask() by
	// FollowInputThink. Unlike the two above this is a READ, so the
	// m_afButtonForced caveat doesn't apply - the risk here was whether
	// GetButtonMask() exposes the bit at all, since cf_textmenu.nut
	// documents this engine's mask as only reliably carrying "movement,
	// attack, and similar actions." Confirmed live by the Heavy MG work,
	// which mounts a gun off this same constant.
	IN_USE = 32,

	ammo_mode = "unlimited",

	// v1.3.5: soldiers retain a distinct, blank response-rule identity so
	// native survivor scenes never leak through, then play their own WAVs
	// directly from the soldier entity. Direct playback needs no VCD because
	// these masked characters do not need facial or choreographed scenes.
	voice_mode = "direct",

	voice_volume = 1.0,

	// Twice the VSLib all-map helper's 1250-unit radius. This keeps the line
	// positional while reducing the heavy falloff that made near-full-scale
	// masters still sound quiet at normal guard-post distances.
	voice_radius = 2500,

	// Finale lines fight the rescue vehicle's engine loop and the finale music
	// bed, so they need far more carrying power than a guard-post line.
	// ambient_generic turns radius into a sound level (roughly
	// ATTN_TO_SNDLVL(1000/radius)), and that level raises loudness at every
	// distance, not just the audible cutoff - the WAV masters themselves are
	// already at the 0 dBFS ceiling with volume pinned to 10, so this is the
	// only remaining lever. 6000 lands near the engine's practical maximum.
	voice_finale_radius = 6000,

	// A fall yelp competes directly with the native survivor scream, which is
	// one of the loudest things a survivor ever emits. 4500 was tried first
	// and live-reported as clearly quieter than the native line, so this now
	// matches voice_finale_radius - the level this project already found to
	// sit near the engine's practical maximum. The WAV masters carry the rest
	// (the fall bank is cut hotter than every other category, see voice_files).
	voice_fall_radius = 6000,

	// How often StopNativeSoldierFallSounds re-sweeps once a fall is already
	// well underway. The sweep is a fixed 37 engine calls, so it is throttled
	// rather than run on every tick for the whole descent.
	fall_mute_interval = 0.2,

	// Downward speed at which FallMuteThink will sweep a soldier that has not
	// yet settled onto the floor since spawning. Only that pre-settle window
	// consults this; a soldier that has already touched down sweeps the instant
	// it leaves the ground, so knockback and ledge drops gain no latency.
	//
	// Exists because a spawning soldier is placed slightly above ground and
	// gravity drops it a few units - airborne by FL_ONGROUND, but far too slow
	// and brief for the engine to emit a fall scream, so the sweep there was
	// pure waste (7 of 35 sweeps in one live session, 2026-07-30). The gate is
	// speed rather than a flat skip so a crosshair spawn aimed off a ledge,
	// which really does fall and scream before ever touching the floor, is
	// still muted: at 800 u/s^2 gravity this is passed in well under 0.2s.
	fall_mute_min_fall_speed = 150.0,

	// For this long after a soldier leaves the ground the sweep runs on EVERY
	// fall-mute tick instead of at fall_mute_interval. The scream is emitted
	// right at the start of a fall, so the opening moment is the only part
	// where sweep latency is actually audible - see fall_mute_thinker.
	fall_mute_burst_window = 0.6,

	// Dedicated 0.05s thinker used only for fall-scream muting.
	//
	// Live-reported 2026-07-28: with the sweep driven purely from
	// CFSoldierGuardThink, a short burst of the native scream was audible
	// before being cut off. That is guard-think latency, not a failure of the
	// mute - a soldier standing at its post only thinks every 0.2-0.25s, so up
	// to a quarter second of scream could play before the first sweep ran.
	// AddThinkToEnt allows exactly one think function per entity and the
	// soldier's is already CFSoldierGuardThink, so the faster poll lives on its
	// own entity, the same arrangement the defibrillator fallback already uses.
	fall_mute_thinker = null,

	// Cleared permanently the first time StopSoundOn throws, so an engine
	// build without that function costs one warning instead of an error on
	// every tick of every fall.
	native_fall_stop_supported = true,

	// Every survivor fall entry in the game's own scripts/game_sounds_*.txt:
	// the four L4D1 voices (NamVet/Biker/Manager/TeenGirl, each with long-fall
	// and FallShort variants), the L4D2 ledge-hang releases, and the generic
	// Player.Fall. Swept as a set because a soldier's effective voice is not
	// knowable up front - see StopNativeSoldierFallSounds.
	native_fall_sounds = [
		"Player.Fall",
		"Player.NamVet_Fall01", "Player.NamVet_Fall02",
		"Player.NamVet_Fall03", "Player.NamVet_Fall04",
		"Player.NamVet_FallShort01", "Player.NamVet_FallShort02",
		"Player.NamVet_FallShort03",
		"Player.Biker_Fall01", "Player.Biker_Fall02", "Player.Biker_Fall03",
		"Player.Biker_FallShort01", "Player.Biker_FallShort02",
		"Player.Biker_FallShort03",
		"Player.Manager_Fall01", "Player.Manager_Fall02", "Player.Manager_Fall03",
		"Player.Manager_FallShort01", "Player.Manager_FallShort02",
		"Player.Manager_FallShort03", "Player.Manager_FallShort04",
		"Player.TeenGirl_Fall01", "Player.TeenGirl_Fall02", "Player.TeenGirl_Fall03",
		"Player.TeenGirl_FallShort01", "Player.TeenGirl_FallShort02",
		"Player.TeenGirl_FallShort03",
		"Gambler_LedgeHangFall01", "Gambler_LedgeHangFall02", "Gambler_LedgeHangFall03",
		"Mechanic_LedgeHangFall01", "Mechanic_LedgeHangFall02",
		"Mechanic_LedgeHangFall03", "Mechanic_LedgeHangFall04",
		"Mechanic_LedgeHangFall05",
		"Producer_LedgeHangFall01", "Producer_LedgeHangFall02"
	],

	// Downward m_vecAbsVelocity.z (units/s) a soldier must cross while airborne
	// before it counts as a real fall worth screaming about.
	//
	// Vertical speed is used as a stand-in for drop height, which is not known
	// up front (a Tank punch or Charger fling has no predictable trajectory to
	// trace against). Under the default sv_gravity 800 the two are directly
	// related by h = v^2 / 1600, so this threshold IS a height gate:
	//
	//     -250 ->   39 units   -400 ->  100 units   -550 -> 189 units
	//     -700 ->  306 units   -750 ->  352 units   -800 -> 400 units
	//
	// The first pass used -250 and was live-reported as far too sensitive:
	// 39 units is a curb, so soldiers yelped stepping off crates and low
	// ledges. -750 is about five player heights (a player is 72 units), which
	// reads as a genuine long drop. A fall that never reaches this speed now
	// stays silent by design, and the native scream is muted either way, so a
	// short hop produces no fall voice at all.
	voice_fall_velocity_threshold = -750.0,

	// One squad-wide line at a time, plus a short breathing gap.
	voice_squad_gap = 1.25,

	voice_global_ready = 0.0,

	voice_global_owner = -1,

	// Categories exempt from the squad-wide lock above, played per-soldier
	// and fully independently of each other.
	//
	// The lock exists to stop AMBIENT chatter turning into a wall of noise -
	// idle, contact and pain fire on their own schedules, so without it a
	// six-soldier squad talks over itself constantly. A follow/hold
	// acknowledgement is not ambient: it is a direct answer to a button the
	// player just pressed, one line per press, and the player needs to hear
	// the specific soldier they aimed at. Under the lock, toggling a second
	// soldier while the first was still speaking dropped the second line
	// silently - the press looked like it did nothing.
	//
	// Exempt categories also do NOT claim the lock on the way out, so an
	// acknowledgement never suppresses the squad's ordinary chatter either.
	// Cutting off the SAME soldier's previous line is unaffected and still
	// wanted - that is the `priority` flag, which is per-soldier.
	voice_squad_lock_exempt =
	{
		follow = true,
		hold = true
	},

	voice_idle_min = 45.0,

	voice_idle_max = 90.0,

	// Finale rescue soldiers cycle their evac lines far more often - the
	// extraction is the whole point, so they keep pushing survivors aboard.
	// The existing squad-wide voice_squad_gap still keeps overlapping
	// soldiers from talking over each other.
	voice_finale_idle_min = 10.0,

	voice_finale_idle_max = 18.0,

	voice_pain_cooldown = 4.0,

	voice_files =
	{
		spawn = [
			{ file = "finale_soldiers/voice/spawn_01.wav", duration = 1.906 },
			{ file = "finale_soldiers/voice/spawn_02.wav", duration = 2.074 },
			{ file = "finale_soldiers/voice/spawn_03.wav", duration = 2.205 }
		],
		// Finale rescue arrivals only - AutoSpawn tags those spawns with
		// source "finale". Manual and regular AutoSpawn keep the generic
		// spawn bank above.
		finale = [
			{ file = "finale_soldiers/voice/finale_01.wav", duration = 1.525 },
			{ file = "finale_soldiers/voice/finale_02.wav", duration = 1.874 },
			{ file = "finale_soldiers/voice/finale_03.wav", duration = 1.890 }
		],
		idle = [
			{ file = "finale_soldiers/voice/idle_01.wav", duration = 1.828 },
			{ file = "finale_soldiers/voice/idle_02.wav", duration = 1.035 },
			{ file = "finale_soldiers/voice/idle_03.wav", duration = 1.012 },
			{ file = "finale_soldiers/voice/idle_04.wav", duration = 1.284 },
			{ file = "finale_soldiers/voice/idle_05.wav", duration = 1.645 },
			{ file = "finale_soldiers/voice/idle_06.wav", duration = 1.057 }
		],
		contact = [
			{ file = "finale_soldiers/voice/contact_01.wav", duration = 0.901 },
			{ file = "finale_soldiers/voice/contact_02.wav", duration = 1.175 },
			{ file = "finale_soldiers/voice/contact_03.wav", duration = 1.079 },
			{ file = "finale_soldiers/voice/contact_04.wav", duration = 1.166 }
		],
		pain_light = [
			{ file = "finale_soldiers/voice/pain_light_01.wav", duration = 3.370 },
			{ file = "finale_soldiers/voice/pain_light_02.wav", duration = 2.620 },
			{ file = "finale_soldiers/voice/pain_light_03.wav", duration = 1.416 },
			{ file = "finale_soldiers/voice/pain_light_04.wav", duration = 1.514 }
		],
		pain_heavy = [
			{ file = "finale_soldiers/voice/pain_heavy_01.wav", duration = 1.757 },
			{ file = "finale_soldiers/voice/pain_heavy_02.wav", duration = 1.662 },
			{ file = "finale_soldiers/voice/pain_heavy_03.wav", duration = 1.844 },
			{ file = "finale_soldiers/voice/pain_heavy_04.wav", duration = 1.717 }
		],
		// Fires once at the start of a real fall (see voice_fall_velocity_threshold
		// in CFSoldierGuardThink). Cut hotter than every other category - about
		// -6.6 to -7.2 LUFS at -0.2 dBTP, roughly 3 LU above the finale bank -
		// because it competes head-on with the native survivor scream, which the
		// first pass (-9 LUFS) was live-reported as noticeably quieter than.
		// That is the practical ceiling for these takes: pushing the limiter
		// past +12 dB buys under 0.2 LU and only adds distortion.
		fall = [
			{ file = "finale_soldiers/voice/fall_01.wav", duration = 2.140 },
			{ file = "finale_soldiers/voice/fall_02.wav", duration = 2.000 },
			{ file = "finale_soldiers/voice/fall_03.wav", duration = 2.190 }
		],
		death = [
			{ file = "finale_soldiers/voice/death_01.wav", duration = 2.608 },
			{ file = "finale_soldiers/voice/death_02.wav", duration = 3.247 },
			{ file = "finale_soldiers/voice/death_03.wav", duration = 1.953 },
			{ file = "finale_soldiers/voice/death_04.wav", duration = 3.298 }
		],
		revive = [
			{ file = "finale_soldiers/voice/revive_01.wav", duration = 3.700 },
			{ file = "finale_soldiers/voice/revive_02.wav", duration = 3.745 },
			{ file = "finale_soldiers/voice/revive_03.wav", duration = 3.492 }
		],
		// Follow toggle (E-key) acknowledgements - the only feedback that the
		// press registered at all, since the toggle is silent to everything
		// else. Played at priority so a queued idle line can't swallow the
		// confirmation the player is waiting on. See ToggleSoldierFollow.
		follow = [
			{ file = "finale_soldiers/voice/follow_01.wav", duration = 1.636 },
			{ file = "finale_soldiers/voice/follow_02.wav", duration = 1.298 },
			{ file = "finale_soldiers/voice/follow_03.wav", duration = 1.446 }
		],
		hold = [
			{ file = "finale_soldiers/voice/hold_01.wav", duration = 1.773 },
			{ file = "finale_soldiers/voice/hold_02.wav", duration = 1.282 },
			{ file = "finale_soldiers/voice/hold_03.wav", duration = 1.308 }
		]
	},

	// Debug-tagged console tracing is hidden by default and persisted in
	// settings.txt. Normal information, warnings, banners, and chat output do
	// not pass through this gate. Use !cfdebug on/off to change it.
	debug_enabled = false,

	// Cached answer to "should a following soldier be glowing right now"
	// (GetSurvivorGlowState), with the Time() it was computed. The lookup
	// walks every player entity and reads two convars, and every soldier's
	// 0.25s guard think asks for it, so it is computed at most once a second
	// and shared by all of them.
	survivor_glow_cache = null,

	survivor_glow_cache_time = 0.0,

	// When true, newly spawned soldiers are placed on the real survivor team
	// (2) instead of the holdout team (4) - infected can see and damage them
	// like any other survivor, health bar included. Read once at spawn time
	// and cached per-soldier (see SetupSoldier's cf_soldier_mortal scope
	// flag) so flipping this mid-round only affects soldiers spawned after
	// the change, never soldiers already standing.
	mortal_mode = false,

	//-------------------------------------------------
	// No-revive mode (!cfnorevive)
	//-------------------------------------------------
	// OFF (default): a damageable soldier that runs out of health goes down
	// like a survivor - it lies there bleeding out and can be picked up.
	//
	// ON: it dies on the spot instead. The body is still left behind and can
	// still be defibrillated, so this removes the going-down step, not the
	// second chance. What it is for is the trip: an incapacitated soldier is
	// somebody native AI sends every survivor bot on the map to reach, and a
	// posted soldier is usually nowhere near the rest of the team.
	//
	// Reinforcements called in with help! are NOT governed by this and die
	// outright either way - see ApplyInstantDeathOnIncap.
	//
	// Server-wide and persisted, like mortal_mode and ammo_mode. Unlike
	// mortal_mode it is NOT cached per soldier at spawn: the toggle reaches
	// soldiers already standing, because the netprop it writes can be taken
	// back again, and a soldier already out of the player's sight would
	// otherwise keep rules the player has just changed their mind about.
	no_revive_mode = false,

	//-------------------------------------------------
	// Order scope (!cforderall)
	//-------------------------------------------------
	// OFF: every order form - "<name> go", "<name> defend", "all go",
	// "all defend" - reaches only the soldiers currently following the caller.
	// A soldier holding a post is left exactly where it was put, which is what
	// a marked post means, and naming one says so rather than moving it.
	//
	// ON: an order reaches ANY soldier this addon spawned, following or not,
	// anywhere on the map - "all defend" becomes a relief column of every
	// soldier on the map converging on the caller. FinaleSpawn soldiers are
	// still never addressable: one that leaves the rescue vehicle can leave
	// the "everyone aboard" check unsatisfiable and hang the end of a map.
	//
	// Deliberately map-wide with no distance leash. It was offered bounded and
	// the wider rule was chosen on purpose; a saved AutoSpawn mark is never
	// rewritten by an order, so a round restart rebuilds the marked layout
	// from disk however far the squad was walked.
	//
	// Server-wide and persisted, like mortal_mode and ammo_mode.
	order_all_soldiers = false,

	// Preemptive dodge for the engine's own bot-catchup teleport (see
	// walkback_teleport_distance's comment - a mortal soldier is a real
	// team-2 bot, and team-2 stragglers are the ones that mechanic warps).
	// Team 4 is invisible to it (proven by every immortal build - team-4
	// soldiers have never been yanked this way), so instead of only cleaning
	// up after the engine teleports a mortal soldier, convert it to team 4
	// BEFORE it drifts that far, then convert it back once safely close
	// again. Two thresholds (suspend farther out than resume) so a soldier
	// hovering right at one boundary doesn't flap team back and forth every
	// tick - see the suspend/resume block in CFSoldierGuardThink.
	//
	// NOT calibrated against the engine's actual trigger distance - that
	// distance isn't exposed or documented anywhere this project has found
	// (only walkback_teleport_distance=1500 is known, and that's this
	// addon's OWN "not real physics" cutoff for cleaning up after a jump
	// already happened, not the engine's real trigger point). These are
	// conservative starting guesses pending live tuning - if the soldier
	// still gets caught by the engine teleport before suspending, lower
	// mortal_distance_suspend; if it flickers team back and forth, widen the
	// gap between the two values.
	mortal_distance_suspend = 3000,

	mortal_distance_resume = 2200,

	// Supply-free escape for an actually immortal soldier held by an SI.
	// Disable here for compatibility; mortal soldiers never use pin escape.
	immortal_pin_escape_enabled = true,
	immortal_pin_escape_delay = 2.0,
	// Supply-free incap revival for mortal post guards only, after release from SI.
	mortal_post_self_help_enabled = true,
	mortal_post_revive_delay = 5.0,
	mortal_post_heal_cap = 80,
	mortal_post_heal_delay = 10.0,
	mortal_post_heal_rate = 1,

	// Temporary team-roster bypass for map progression. Mortal soldiers stay
	// logically mortal in cf_soldier_mortal, but are placed on team 4 for a
	// very short window while a real survivor uses a finale/button or while
	// every real survivor is already inside an entire-team trigger_multiple/trigger_once.
	// This prevents stationary soldiers elsewhere on the map from satisfying
	// the engine's definition of an additional survivor who must also be
	// present. The guard think restores team 2 automatically when the window
	// expires. Incapacitated or actively pinned soldiers are deliberately not
	// converted, matching the existing mortal safety rules.
	progression_bypass_until = 0.0,

	progression_bypass_reason = "",

	// When the CURRENT reason started continuously re-arming (reset whenever
	// the reason changes, or whenever a previous window is found to have
	// already lapsed - see ArmProgressionBypass). Needed because the 0.1s
	// poll in UpdateProgressionBypass re-arms every single tick for as long
	// as its underlying condition holds true (a real survivor near/inside a
	// progression object) - for a STATIONARY soldier that condition can
	// never resolve on its own, so a player simply lingering near a radio/
	// button/entire-team trigger after already using it kept pushing
	// progression_bypass_until forward forever. Live-reported 2026-07-23 on
	// The Parish bridge: pressed the radio and the bridge-lower control
	// fine, but the soldier never reverted to mortal afterward unless the
	// player physically walked far enough away to leave the area entirely
	// (which then triggered the UNRELATED mortal_distance_suspend dodge
	// instead - two different systems, easy to mistake for one).
	progression_bypass_reason_since = 0.0,

	// Hard ceiling on continuous re-arming for the SAME reason - see
	// progression_bypass_reason_since's comment. Any legitimate button
	// press/trigger-satisfy interaction resolves within a couple of
	// seconds; there's no native "did the map's own check already succeed"
	// signal available to check directly, so this trusts elapsed time
	// instead. Deliberately longer than every individual grace duration
	// below (0.35/0.6/0.75/1.5s) so a normal one-shot interaction is never
	// cut short mid-window, just long enough to stop an indefinite lingering
	// player from holding a soldier immortal forever.
	progression_bypass_max_continuous = 3.0,

	progression_scan_next = 0.0,

	progression_hook_scan_next = 0.0,

	progression_finale_started = false,

	// v1.7.0-exp4: true when progression_finale_started was set by a +use on a
	// trigger_finale rather than by the native finale_start event. A press can be
	// refused by the map, so that latch is provisional and a later press may
	// withdraw it - see HandleProgressionUseEvent.
	progression_finale_started_by_use = false,

	progression_vehicle_ready = false,

	// v1.7.1: the rescue vehicle has physically departed, which is a later and
	// much stronger signal than progression_vehicle_ready - on a gauntlet finale
	// the vehicle is announced ready at the START of the run. Nothing about a
	// soldier can block anything once this is true, and a leader standing in a
	// departing chopper is no longer a position worth walking to.
	progression_vehicle_leaving = false,

	progression_finale_near_distance = 650,

	progression_use_grace = 1.5,

	progression_trigger_grace = 0.75,

	// v1.7.0 boarding-watch stall net - see UpdateFinaleFollowerStall for what
	// these mean and why a plain timeout from vehicle-ready is not usable.
	// 96 units is a little over a survivor's own width, so ordinary shuffling
	// and shove-jostling inside a rescue vehicle still reads as stopped, while
	// any real step counts as movement. 45 seconds is far longer than any lull
	// in a fight and far shorter than a stuck escape is tolerable.
	finale_follower_stall_move = 96,

	finale_follower_stall_convert = 45.0,

	banner_messages = {},

	// How far a soldier may drift from its held spot before being corrected,
	// and how long a drift beyond that must persist before the correction
	// snaps it back. A tight instant-snap (the old behavior) fires even on
	// tiny per-tick jitter and, after a real knockback (Boomer explosion,
	// Tank punch), yanks the soldier back over its whole flung distance on
	// the very next think tick - visually a "disappear here, reappear
	// there" pop. This absorbs harmless jitter entirely and turns a real
	// knockback into a brief, deliberate recovery beat instead of an
	// instant teleport.
	displacement_tolerance = 24,

	displacement_grace = 0.4,

	// How much real progress (squared units) counts as "still making
	// headway" per walk-back check, and how many consecutive checks of no
	// real headway before giving up on the walk and teleporting home. 8
	// ticks (~1.6s) was too impatient in practice - a soldier taking a
	// longer real path (around a railing, through a doorway, down a flight
	// of stairs) can go several seconds without shrinking its straight-line
	// distance to post at all while still genuinely walking there, and got
	// teleported mid-walk instead of allowed to arrive. Raised to give the
	// bot's own pathing a fair chance before concluding it's actually stuck
	// (fell somewhere unreachable - deep water, off a tall ledge with no
	// way to climb back up, wedged on geometry) rather than just taking a
	// while.
	//
	// v1.2.1: raised again (30 ticks/~6s -> 45/~9s, margin 20 -> 30 units)
	// per explicit user request for more patience before giving up and
	// teleporting - same reasoning as the original increase above, just
	// further in the same direction. NOT yet live-tested at this new value.
	walkback_progress_margin = 30,

	walkback_stall_ticks = 45,

	// Shorter stall timeout for FinaleSpawn's initial vehicle-to-post walk
	// ONLY (see cf_soldier_walkin_pending) - not the patient timeout used
	// for ordinary combat-knockback recovery. Live-tested 2026-07-21: some
	// maps have a jump-required gap between the vehicle and a soldier's post
	// (Hard Rain milltown escape's boat) that a commanded bot won't cross,
	// stalling until the existing teleport fallback saves it - the user
	// confirmed even real survivors are known to teleport across this exact
	// same gap, so a quicker teleport here matches the map's own behavior
	// rather than fighting it. Deliberately kept shorter than
	// walkback_stall_ticks (same ~60% ratio as before the v1.2.1 patience
	// increase) - a shorter value there was already found (before this
	// project's v1.2.1) to mistake a real, longer in-combat recovery route
	// for being stuck, but the vehicle-to-post gap-jump case genuinely still
	// needs a quicker bailout than ordinary combat recovery does.
	walkback_stall_ticks_initial_walkin = 27,

	// Any single displacement beyond this is never real in-game physics -
	// Boomer explosion/Charger fling/Tank punch all stay within a few
	// hundred units. Beyond it, something external (another addon's own
	// info_l4d1_survivor_spawn hook, an engine bot-catchup teleport, etc.)
	// yanked the soldier clear across the map - live-confirmed 2026-07-20 on
	// Cold Stream, all 3 AutoSpawn soldiers silently relocated to the exact
	// same distant point (the real team's own location) right after spawn,
	// ~14000 units from their marks. Walking a "recovery" back over a
	// distance like that is never the right look - see the teleport check
	// in CFSoldierGuardThink's walk-back block. Set well above any realistic
	// FinaleSpawn vehicle-to-mark walk-in distance too, so that legitimate
	// new behavior isn't short-circuited by this safety net.
	walkback_teleport_distance = 1500,

	// Core v2.9.6: hard return teleports wait until native throw/fall physics
	// have ended and the soldier has remained grounded for this settle window.
	return_teleport_settle_time = 0.75,

	// FL_ONGROUND can briefly coexist with landing or bounce velocity; keep
	// treating that as airborne recovery until vertical motion is negligible.
	return_teleport_vertical_speed = 16.0,

	// v1.2.1: user-reported the walk-back/walk-in looked stutter-stepping -
	// stop-and-go instead of a continuous walk like a real survivor bot.
	// Root cause per this addon's own history (see the "issue the move
	// order only once" revert further down this file): CFSoldierGuardThink
	// re-issued CommandABot(BOT_CMD_MOVE) to the SAME destination on every
	// single guard-think tick (~0.2s) while off-post - cf_npc_script.nut's
	// own warning about BOT_CMD_MOVE flags exactly this as "a movement-goal
	// tug-of-war with the bot's own pathing decisions," which reads as
	// visible stutter: the bot's pathing gets restarted/recomputed 5x a
	// second instead of being left to run to completion.
	//
	// Going all the way to "issue once and never again" was already tried
	// and made things measurably worse, not better (live-tested 2026-07-21:
	// soldiers stopped moving entirely partway through a walk on Hard Rain,
	// and wandered off post instead of settling on Blood Harvest after a
	// stall-teleport) - that's the one thing NOT to repeat here. This is a
	// middle ground instead: keep re-issuing as a periodic safety net (so a
	// silently-dropped order still gets refreshed and a genuinely stuck bot
	// still hits the stall-teleport fallback below, both unchanged), just
	// far less often - once per this interval instead of every tick - so
	// the bot's own pathing gets a real, uninterrupted stretch to actually
	// move smoothly between refreshes. Distance/stall sampling in the
	// walk-back block still runs every guard-think tick regardless (that
	// tracking is independent of how often the move ORDER itself gets
	// resent), so this doesn't loosen the existing stuck-detection at all.
	// NOT yet live-tested - the safe middle ground is a reasoned guess
	// given this addon's own documented history in this exact spot, not a
	// proven fix; if it still stutters or (worse) reintroduces the
	// stops-moving-entirely failure mode, that's the first thing to check.
	walkback_move_reissue_interval = 1.0,

	//-------------------------------------------------
	// Follow toggle (E-key) tuning
	//-------------------------------------------------
	// There is deliberately no movement tuning here - no follow radius, no
	// ring spacing, no move-reissue interval. A follower is handed straight to
	// native survivor AI (team 2 + BOT_CMD_RESET, see ToggleSoldierFollow) and
	// is never given a movement order at all, the same way Cold Front's own
	// follower NPC works in cf_npc_script.nut. Three separate attempts to steer
	// followers per-tick were tried and all failed - the follow branch in
	// CFSoldierGuardThink records what each one broke. What is left below is
	// only target selection for the E-key press itself, plus the marksmanship
	// layer, and neither commands the bot.

	// "<name> go" order: how far apart the squad spreads around the aim point
	// when more than one soldier is sent to it at once, and how many slots that
	// ring is divided into before it wraps. Bots stack and shove when several
	// are commanded to a single position - see SendAllFollowingToPoint.
	go_order_ring_spacing = 56,
	go_order_ring_slots = 6,

	//-------------------------------------------------
	// "all defend" order tuning
	//-------------------------------------------------
	// See cf_soldier/defend.nut for the whole search. Everything below either
	// bounds how much work one order does in a single frame, or expresses what
	// makes a position worth standing in.

	// How much ground the squad is being asked to cover, when the order does
	// not say. "all defend 500" overrides it; anything outside the bounds is
	// clamped rather than refused.
	defend_default_radius = 1000.0,
	defend_min_radius = 200.0,
	defend_max_radius = 4000.0,

	// Search budget. The whole search runs in the frame the order is typed, so
	// the candidate count has to be bounded - a dense map returns several
	// hundred nav areas within 1000 units. Candidates are thinned to the cap
	// and scored cheaply, then only the finalists are measured properly.
	defend_candidate_cap = 96,
	defend_finalists = 20,

	// Fallback candidate ring, used only when this build has no queryable nav
	// mesh: three rings of this many points around the anchor.
	defend_ring_slots = 12,

	// The points the squad is being asked to watch: two rings of this many,
	// ground-traced and raised to chest height so a clear line to one is a
	// clear line to a body rather than to the floor in front of it.
	defend_sample_slots = 8,
	defend_sample_height = 48,

	// How far above or below the anchor a sample point may ground and still
	// count. "Cover this area" means the area aimed at, not the sewer under it
	// - without this a spot overlooking a stairwell scores for ground nobody
	// asked about.
	defend_sample_z_span = 300.0,

	// How far above or below the anchor a CANDIDATE may sit. Generous upward
	// so rooftops and gantries stay in play; the coverage test is what
	// actually rejects a high spot that cannot see the area. This is a cost
	// guard, not a judgement.
	defend_candidate_rise = 768.0,
	defend_candidate_drop = 384.0,

	// A position that can see less than this fraction of the area is not a
	// defensive position at all - it is a blind spot with a good view of a
	// wall - and is dropped however good the rest of its score is.
	defend_min_coverage = 0.3,

	// Hard cover immediately around a spot: eight short traces at this height
	// and this reach. The ideal is the fraction of them that should be blocked
	// - about three of eight, which is a corner. Nothing blocked is an open
	// field, everything blocked is a cupboard, and the score falls away from
	// the ideal in both directions.
	defend_cover_height = 40,
	defend_cover_probe = 56.0,
	defend_cover_ideal = 0.375,

	// Eye height the coverage traces are fired from - a standing soldier's,
	// not the floor's.
	defend_eye_height = 62,

	// How much height above the anchor counts as full marks for high ground.
	// Roughly a two-storey rooftop.
	defend_height_reference = 256.0,

	// What the score is made of. Coverage dominates on purpose: high ground
	// and a corner to stand in are worth something, but only for a position
	// that can actually see the area. The random term exists so the same order
	// twice on the same map does not produce the same tableau, and so two
	// soldiers do not fight over spots that differ by a rounding error.
	defend_weight_coverage = 1.0,
	defend_weight_cover = 0.35,
	defend_weight_height = 0.3,
	defend_weight_random = 0.25,

	// How far apart the squad is kept. A soldier is only pushed off a spot by
	// another soldier already standing this close to it, never by its score.
	defend_spread_min = 200.0,

	//-------------------------------------------------
	// The Witch
	//-------------------------------------------------
	// LIVE-REPORTED 2026-08-26 on this branch, against a working v1.8.4: a
	// provoked Witch stops attacking the player who startled her. Not yet
	// root-caused. The one thing this addon does that can take her attention
	// is shoot at her, and the branch gave soldiers far more reasons to do it
	// than v1.8.4 had - marching soldiers engage on the way, defend spreads
	// them around the caller, and reinforcements walk in past her.
	//
	// v1.6.6 already decided a Witch is never worth shooting to clear a firing
	// lane (see IsShootableBlocker): starting that fight costs more than the
	// pin it would end. This applies the same rule to every targeting path.
	// ON restores the old behaviour, and that is the test that tells the two
	// apart: if she still ignores the player with every soldier refusing to
	// fire, soldier aggro was never the mechanism.
	shoot_witches = false,

	// Throttle for the debug line printed when a Witch is passed over, so a
	// soldier evaluating targets several times a second does not fill the log.
	witch_skip_log_interval = 3.0,
	witch_skip_log_time = 0.0,

	//-------------------------------------------------
	// Fighting while under an order
	//-------------------------------------------------
	// LIVE-REPORTED 2026-08-19: an ordered soldier walked to its position
	// without ever shooting, and a crowd of commons around it left it standing
	// there until it died. The move order is itself the cause - a commanded
	// bot restarts its acquire-settle-fire cycle on every new command, and the
	// walk re-issues one every second - so native combat AI never reaches the
	// fire step. See UpdateMarchEngagement in cf_soldier/combat.nut.
	//
	// Turn this off first if ordered soldiers start wandering off-route. The
	// moving-combat path never replaces BOT_CMD_MOVE, but it does steer the eyes
	// while the bot is navigating and is deliberately experimental.
	order_engage_enabled = true,

	// How far from a marching soldier an infected has to be before it is worth
	// stopping for. Deliberately not huge - the soldier has somewhere to be,
	// and anything further away is a problem for wherever it is going.
	order_engage_radius = 500.0,

	// How long one acquired target is held through ordinary occlusion. Same
	// idea, and nearly the same value, as rescue_target_grace: a pinner or a
	// common flickers in and out of a clean aim line as bodies animate, and
	// dropping the engagement on one bad tick is what made an earlier build
	// sweep left and right without firing.
	order_engage_grace = 0.75,

	// Smooth eye turn per combat sample. BOT_CMD_ATTACK is deliberately absent:
	// it cancels the march and was the reason firing meant standing still.
	move_fire_aim_step = 45.0,

	// Shared by go, defend and a withdrawing help! squad. A shove is a single
	// guard-think pulse, never a held input.
	move_combat_shove_range = 110.0,
	move_combat_shove_interval = 1.2,

	// Stable moving-fire probe cadence. Only emits while !cfdebug is on; clip decreases
	// bypass the throttle so a weapon-accepted firing pulse is never hidden.
	move_fire_probe_interval = 0.5,

	//-------------------------------------------------
	// "help!" reinforcement call tuning
	//-------------------------------------------------
	// See cf_soldier/help.nut. The call creates a NEW squad rather than moving
	// soldiers that are already placed: it arrives out of sight, forms a ring
	// around the caller, holds, then withdraws somewhere hidden and is removed.
	//
	// help_squad_size, help_spawn_radius, help_duration and help_cooldown are persisted in
	// ems/finale_soldier/settings.txt and can be hand-edited there; everything
	// else here is source-tuned.

	// How many reinforcements a call brings, and what they carry. Fewer arrive
	// when the map cannot offer that many hidden approaches, or when the player
	// slot budget refuses the spawn - soldiers share maxplayers with special
	// infected and the Tank.
	help_squad_size = 5,
	help_squad_types = [ "rifle", "rifle", "shotgun", "sniper", "mg" ],

	// Where they come from: a standable position within help_spawn_radius of
	// the caller that NO living survivor can see, and no closer than
	// help_spawn_min so nobody appears on top of the player. Two arrivals are
	// kept help_spawn_spacing apart - two men materialising in one doorway is
	// as bad as one materialising in view.
	help_spawn_radius = 1000.0,
	help_spawn_min = 400.0,
	help_spawn_spacing = 100.0,
	// Brush bounds are tested at a candidate's feet. The same 24-unit margin
	// used by progression touch approximations keeps a standing hull clear of
	// an enabled trigger_hurt instead of merely keeping its origin outside.
	help_hurt_trigger_pad = 24.0,
	// Current team-2 path query. The generous path length allows a real route
	// around cover while still rejecting disconnected floors inside the radius.
	help_nav_area_search = 256.0,
	help_nav_path_factor = 4.0,
	// Compatibility-only fallback when this engine build lacks NavAreaBuildPath.
	help_nav_fallback_z_span = 192.0,

	// Never let a reinforcement become the first survivor bot to appear beside
	// a staged Tank the real team cannot see yet. This is source-tuned rather
	// than a settings knob: it is a safety boundary, not arrival style.
	help_tank_spawn_clearance = 1000.0,

	// Where they go afterwards: the furthest hiding place the search can find
	// nearby - see BeginHelpWithdrawal. They used to walk back to where the
	// survivors started the map, which was scenery rather than mechanism and
	// cost a cross-chapter route that live-reported as pacing whenever any part
	// of it failed.
	//
	// They are removed once they are genuinely unseen and at least this far
	// from every living survivor - see the withdrawal branch of HelpThink.
	//
	// This is a sanity margin, not the real test. Being unseen is what matters;
	// the distance only stops a soldier vanishing from behind a pillar two feet
	// away. v1.8.6-exp8 set it to 5000 as a correction to an earlier bug and
	// that turned out to be a forced march - live-reported, reinforcements
	// persistently walked to the saferoom long after the player had lost sight
	// of them - so it is back to a margin.
	help_despawn_distance = 800.0,

	// The backstop for a reinforcement that can neither reach the start nor
	// get out of sight - a locked route, a nav seam. Without it, one bad
	// withdrawal leaves a permanent extra soldier holding a player slot.
	// Generous, because the walk back is now expected to actually happen.
	//
	// help_exit_grace is how much longer it will wait past that for a moment
	// nobody is looking, rather than blinking out in front of the player.
	help_exit_timeout = 240.0,
	help_exit_grace = 30.0,

	// A withdrawal that has not got at least help_exit_progress_margin closer
	// to its destination in this long is over, whether or not the soldier is
	// still moving.
	//
	// LIVE-REPORTED 2026-08-19: a reinforcement sent to a point it could not
	// path to walked at it for minutes - oscillating, so the walk-back stall
	// detector never matured, and with the player nearby the out-of-sight exit
	// could not fire either. Progress is the honest test; motion is not.
	help_exit_stuck = 20.0,
	help_exit_progress_margin = 64.0,

	// How far above or below itself a withdrawing soldier will accept a
	// fallback hiding place. The point it walks to has to be somewhere it can
	// actually reach on foot, and a nav area three storeys up is not.
	help_exit_rise = 200.0,

	// The fallback hiding place, for a map whose start was never captured.
	// Searched wide, from a long way out, and the FARTHEST candidate wins.
	//
	// LIVE-REPORTED 2026-08-19: the old search took the first hidden point
	// inside the ordinary spawn radius, so the squad ducked behind the nearest
	// cover a few hundred units away and was gone. A withdrawal is supposed to
	// look like leaving, which means walking.
	help_exit_search_radius = 2500.0,
	help_exit_search_min = 900.0,
	help_exit_search_wanted = 6,

	// How far a reinforcement walks directly away from the caller when it has
	// nowhere else to withdraw to - no map start captured and nothing hidden
	// found. A direction away always exists, so this is the fallback that
	// cannot itself fail, and walking away is what a withdrawal is.
	help_exit_walk_away = 900.0,

	// Reinforcements will not follow the survivors into the end saferoom. The
	// volume is the chapter transition and nothing else: exp1 also used the
	// entire-team gates the progression machinery tracks, and those turn out to
	// be lifts, doors and mid-map events all over a campaign, where breaking off
	// is premature. The moment the caller steps into the transition, or the
	// soldier itself would, the squad breaks off early and leaves instead.
	//
	// They were never part of the map progression, so a squad crowding into the
	// saferoom behind the survivors reads wrong. The pad is how far outside a
	// volume still counts as "at the door".
	help_avoid_checkpoint = true,
	help_checkpoint_pad = 48.0,
	help_checkpoint_scan = 5.0,

	// Fighting on the way out, without stopping. See UpdateHelpWithdrawalCombat
	// for why nothing here is allowed to halt the soldier: a stop-and-fight
	// rule resumes on a condition an endless horde never satisfies, which is
	// the failure this replaces.
	//
	// Uses the same moving-combat path as go/defend: keep BOT_CMD_MOVE, smoothly
	// steer one latched target, press the real weapon only once aligned, and
	// pulse shove at anything close enough to block the route.
	help_fight_while_leaving = true,
	help_leave_engage_radius = 600.0,

	// Moving fire and one-tick shoves need a faster sample than the help thinker
	// uses while idle.
	help_leave_think_interval = 0.1,

	// A dead reinforcement is removed from the map entirely - body, defib record
	// and player slot - rather than left lying there as a corpse the player can
	// defibrillate back into a soldier that was never theirs.
	//
	// The settle delay is the safety margin, and it is not optional: deleting an
	// entity the engine is still finishing a death on is the exact operation
	// behind this addon's worst crash history. help_dead_body_radius is how far
	// from where it fell the matching corpse may be, and only a character-8 body
	// is ever a candidate, so a real survivor's corpse can never be taken.
	help_remove_dead = true,
	help_dead_settle = 2.0,
	help_dead_body_radius = 300.0,

	// How long a reinforcement that was incapacitated when its squad left waits
	// to be picked up before it is removed. It stays a mortal follower for that
	// whole time, so it can be revived exactly like any other survivor, and its
	// withdrawal begins the moment it is back on its feet.
	//
	// Long enough to be a real chance to help the man who came to help you,
	// short enough that a body is not left lying there for the rest of the map.
	// The usual out-of-sight preference applies before it is taken away.
	help_down_grace = 45.0,

	// A withdrawal cannot end QUIETLY - out of sight, or given up on as
	// unreachable - until it has lasted this long AND the soldier has covered
	// this much ground. Without it a squad ducks behind the nearest cover a
	// couple of seconds after breaking off and the player never sees it leave.
	//
	// Two exemptions, both deliberate. Actually reaching the destination ends
	// the withdrawal however short the walk was, because that IS the ending and
	// a caller standing near the map start makes it a short one. And the hard
	// backstop ignores everything, because a soldier that cannot leave at all
	// still has to be removed.
	help_withdraw_min_time = 8.0,
	help_withdraw_min_distance = 700.0,

	// Whether typing help! also makes the caller shout it out loud, in their own
	// survivor voice, and which response concept to use. PlayerHelp is the
	// concept behind the radial vocalizer's own "Help!" line.
	//
	// A tunable string rather than a literal because response concept names are
	// build-specific: if this one is spelt differently here, or a different
	// line suits better, it changes in one place. Turn the whole thing off if
	// another addon already vocalizes on chat.
	help_call_vocalize = true,
	help_call_concept = "PlayerHelp",

	// Whether a reinforcement puts what it is carrying back on the map when it
	// despawns. On by default, because the alternative is a squad that quietly
	// takes supplies away with it.
	//
	// This exists because another addon can make our soldiers pick things up
	// whatever we do: the live evidence is Left 4 Bots 2's pickups_* system
	// acting on them, since a reinforcement is a genuine survivor bot. Rather
	// than fight it for control, the despawn is made non-destructive. Turn this
	// off if returned items ever duplicate.
	help_return_items = true,

	// How close to the caller counts as having joined up, which is what starts
	// the hold window. Generous, because native following keeps a loose
	// formation rather than a fixed distance.
	help_join_radius = 400.0,

	// Active help! soldiers use the ordinary follower no-progress recovery but
	// must not inherit its 500-unit activation gate. A reinforcement can be
	// visibly stuck near the team and never start that clock until the caller
	// walks much farther away. At 200 units the soldier is clearly outside a
	// useful close formation, while the existing 8-second, no-threat, grounded
	// and no-progress gates still prevent a normal pathing delay from popping.
	help_follow_stuck_distance = 200.0,

	// How long a reserved ring position waits for the spawn that was supposed
	// to fill it before it is released.
	help_pending_timeout = 30.0,

	// How close a newly created soldier has to be to one of the arrival
	// points a call reserved before it is treated as that call's
	// reinforcement. Without this test a soldier the player spawns by hand
	// while reinforcements are walking in would be adopted - and deleted a
	// minute later.
	help_adopt_radius = 250.0,

	// How long a reinforcement helps once it has actually reached the caller,
	// and how long that caller waits before calling again. Counted from the
	// join-up rather than from the call, so one that spawned 900 units away
	// does not spend its window walking in.
	//
	// Both are overwritten at load by settings.txt, so these are the values a
	// fresh install starts with rather than the last word.
	help_duration = 60.0,
	help_cooldown = 90.0,

	// Close enough to the map start to count as home, and the point at which a
	// reinforcement that has not reached the caller starts its window anyway.
	// Without the timeout, one that can never get there - a closed door, a nav
	// seam - would stay on the map forever holding a player slot.
	//
	// The arrival radius is deliberately loose: a saferoom is a room, and the
	// captured start point is one position inside it rather than a doorway to
	// hit exactly.
	help_arrive_radius = 200.0,
	help_arrive_timeout = 45.0,

	// How often the shared help thinker checks arrivals and expiries. It idles
	// at one second when nobody is answering a call.
	help_think_interval = 0.5,

	// How far in front of the player a soldier can be and still be a follow
	// candidate. Short on purpose - E is shared with real interactions.
	follow_use_range = 120,

	//-------------------------------------------------
	// Follower stuck recovery
	//-------------------------------------------------
	// The one piece of movement rescue a follower has - see
	// UpdateFollowerStuckRecovery for why it exists and the four gates it has
	// to pass. A stationary soldier has had stall detection and a teleport home
	// since v1.2.x; a follower had nothing until v1.6.4, so anything native
	// pathing could not finish (a saferoom door closed behind it, a lift, a nav
	// seam) stranded it for good.
	follower_stuck_recovery = true,

	// How far from the leader counts as genuinely separated. Inside this the
	// soldier is simply walking and is never considered stuck, however long it
	// takes. Set well beyond the spacing native flocking normally keeps.
	follow_stuck_distance = 500.0,

	// How long it must stay separated with no progress AND nothing visible to
	// fight before it is brought in. Long on purpose: a follower legitimately
	// falls behind fighting, taking a detour, or waiting out a Charger, and
	// none of those should ever end in a teleport.
	follow_stuck_time = 8.0,

	//-------------------------------------------------
	// Follower errands (medkit pickup / defibrillator use)
	//-------------------------------------------------
	// See cf_soldier/errands.nut for the whole design, including why this is
	// implemented here rather than left to Left 4 Bots 2, which already does
	// both and cannot reach our soldiers.
	//
	// This is the ONE place a follower is ever given a movement order, against
	// the hands-off rule the follow branch of CFSoldierGuardThink otherwise
	// enforces absolutely. Every value below exists to keep that exception
	// small: short leash, short timeout, cancelled by any fight. If followers
	// ever start stuttering, walking off, or freezing again, turn this off
	// first - it is the newest thing that commands them.
	follower_errands = true,

	// The defibrillator half specifically, separable because it is the only
	// part that holds a forced attack input down (see RunErrandDefib).
	follower_errand_defib = true,

	// How far a follower will look for an item, and how close it has to get
	// before using it. Both taken from Left 4 Bots 2's own live-proven
	// defaults on this server (pickups_scan_radius 400, pickups_pick_range 90)
	// rather than guessed - the engine's own player_use_radius is 96, so 90 is
	// comfortably inside the distance at which a Use actually registers.
	errand_scan_radius = 400.0,
	errand_use_range = 90.0,

	// A follower only looks for something to do this often - the scan walks a
	// couple of classname lists, and there is no reason to do it every tick.
	// Halved from 1.0 after a live session read as hesitant: this is the delay
	// between finishing one errand and noticing the next thing to do, and it
	// is paid in full every time somebody dies. The completion paths in
	// UpdateFollowerErrands bypass it entirely (they re-scan on the very next
	// tick), so this now only governs going from genuinely idle to busy.
	errand_scan_interval = 0.5,

	// Gap between Use presses on the same item, and how many are tried before
	// giving up on it. The engine moves the item into the inventory on its own
	// tick, so a press is never confirmed on the tick it happens.
	errand_use_cooldown = 0.8,
	errand_max_use_attempts = 4,

	// After any failed or abandoned errand, the soldier stops looking for this
	// long. Without it a permanently unreachable item is re-selected on the
	// very next scan, forever.
	errand_retry_delay = 10.0,

	// Hard cap on how long a follower may be under an errand's move order.
	// Geometric distance is not nav reachability: a medkit across a gap or
	// behind a locked door is close enough to select and impossible to reach.
	errand_move_timeout = 8.0,

	// Extra time on top of errand_move_timeout once a body has been reached,
	// covering the defibrillator's own hold duration.
	errand_defib_hold_allowance = 8.0,

	// A follower never runs an errand that would take it further than this
	// from its leader.
	errand_owner_max_separation = 1200.0,

	// Body search, both values from Left 4 Bots 2's deads_scan_radius and
	// deads_scan_maxaltdiff. The altitude limit matters more than the radius:
	// a body one floor up is a short straight-line distance away and cannot be
	// walked to at all.
	errand_defib_scan_radius = 1200.0,
	errand_defib_max_altitude = 320.0,

	// What a follower will walk over to collect, kept as two SEPARATE lists
	// rather than one combined list, because the choice between them is a
	// priority decision and not a distance one - see UpdateFollowerErrands.
	// Searching both at once is exactly what made soldiers take a
	// defibrillator that happened to be a step nearer than a first aid kit,
	// with nobody dead to use it on (live-reported 2026-08-10).
	//
	// Deliberately only the two medkit-slot items exist here at all: a soldier
	// carries ONE weapon for its entire life (see PickWeaponForType and
	// cf_soldier_weapon), so it must never pick up a primary, a sidearm, a
	// throwable or an upgrade.
	errand_medkit_classnames = [
		"weapon_first_aid_kit",
		"weapon_first_aid_kit_spawn"
	],

	errand_defib_pickup_classnames = [
		"weapon_defibrillator",
		"weapon_defibrillator_spawn"
	],

	// The same two as inventory classnames - what a *_spawn dispenses, and
	// what GetCarriedErrandItem matches against a held item.
	errand_slot_classnames = [
		"weapon_first_aid_kit",
		"weapon_defibrillator"
	],

	//-------------------------------------------------
	// Pills, throwables and reachable pickups (v2.7.0)
	//-------------------------------------------------
	// Followers used to ignore pills and throwables entirely, and sometimes ran
	// far for a kit they could not reach (down into a basement). Live-reported
	// 2026-10-03. The medkit/defib errand now shares one reachability filter
	// (altitude, line of sight, per-item ignore list) with the two new
	// categories below.

	// Pain pills and adrenaline occupy the same inventory slot, so a follower
	// only goes for one while that slot is empty. Separable from the medkit half
	// because it is a different slot and a different judgement call.
	// Whether a help! reinforcement runs the item errands (kits, defibrillator,
	// pills, throwables, laser box) while it follows the caller. Safe to leave on
	// because a reinforcement puts everything it picked up back on the map when it
	// withdraws (help_return_items). Separate from reinforcement_ammo_errand, which
	// is about ammo piles and is saved in settings.txt. Turn off if returned items
	// ever duplicate.
	reinforcement_item_errand = true,

	follower_errand_pills = true,

	// Throwables. Vanilla survivor bots do not throw grenades, and Left 4 Bots
	// 2's throw logic cannot run on soldiers (our guard think owns the only think
	// slot). A follower may therefore carry a throwable it never uses; the
	// pickup is for the player's benefit and for parity with real bots, which
	// also collect them. Turn off to leave throwables on the floor.
	follower_errand_throwables = true,

	// What a follower walks to for each category, as world classnames (a *_spawn
	// is a dispenser, so both forms are searched) ...
	errand_pills_classnames = [
		"weapon_pain_pills",
		"weapon_pain_pills_spawn",
		"weapon_adrenaline",
		"weapon_adrenaline_spawn"
	],

	errand_throwable_classnames = [
		"weapon_molotov",
		"weapon_molotov_spawn",
		"weapon_pipe_bomb",
		"weapon_pipe_bomb_spawn",
		"weapon_vomitjar",
		"weapon_vomitjar_spawn"
	],

	// ... and as inventory classnames, what GetCarriedErrandItem matches against
	// to decide the slot is full. Matched by classname over m_hMyWeapons, never by
	// slot index: slot 0 is empty for our soldiers.
	errand_pills_slot_classnames = [
		"weapon_pain_pills",
		"weapon_adrenaline"
	],

	errand_throwable_slot_classnames = [
		"weapon_molotov",
		"weapon_pipe_bomb",
		"weapon_vomitjar"
	],

	// Reachability, applied to every pickup the soldier selects (medkit, defib,
	// pills, throwables, ammo). Geometric distance is not nav reachability: an
	// item on the floor below is a short straight line away and cannot be
	// walked to, so anything further than this above or below is skipped. Same
	// idea as errand_defib_max_altitude and errand_weapon_max_altitude.
	// Lowered from 200 in exp5: an L4D2 floor is roughly 128-170 units, so 200
	// still allowed a full flight up or down. Counters and shelves are well
	// under 120.
	errand_pickup_max_altitude = 120.0,

	// Line-of-sight mask for the "can the soldier see it" test, Left 4 Bots 2's
	// own tracemask_pickups. Seeing the item stops a soldier selecting one
	// behind a wall or under a floor that the altitude test alone lets through.
	errand_pickup_trace_mask = 134242379,

	// A pickup that timed out or ran out of Use presses is ignored for this
	// long, on its own. This replaces the blanket errand_retry_delay pause for
	// pickups, which also stopped the soldier taking a perfectly good second
	// item standing next to the one that failed.
	errand_item_ignore_time = 10.0,

	// Short pause after a failed pickup before the next scan, so the soldier
	// does not re-run the scan every tick, but picks the next item promptly.
	errand_pickup_retry_delay = 1.0,

	// Doors (v2.7.0). A closed ordinary door on the same floor no longer
	// hides an item; the soldier opens it with a Use on the way. If the door is
	// still closed after errand_door_max_uses presses it is locked or needs a
	// button, and the item is ignored for errand_door_ignore_time (longer than the
	// normal ignore, since a door rarely opens by itself within seconds) instead of
	// being retried. errand_door_check_interval throttles the door trace.
	errand_door_max_uses = 3,
	errand_door_ignore_time = 30.0,
	errand_door_check_interval = 0.5,

	// Laser sight upgrade boxes (v2.7.0). The laser is granted by proximity,
	// within laser_pickup_radius of a box, so a follower that never walked near
	// one never got it and the player had to lead the squad over by hand
	// (live-reported 2026-10-03). A follower without the upgrade now walks to a
	// box within errand_laser_search_radius, subject to the same altitude, line
	// of sight, ignore-list and fight rules as every other pickup.
	follower_errand_laser = true,
	errand_laser_classnames = [
		"upgrade_laser_sight"
	],
	errand_laser_search_radius = 500.0,

	// When a pickup yields. m_hasVisibleThreats goes true for a common infected
	// anywhere in sight, which starved these errands, and exp1's "any live common
	// within 300 units" still stopped a soldier standing next to an infected that
	// was not doing anything (live-reported 2026-10-03). A pickup now yields only
	// while the soldier is actually FIGHTING - it fired, shoved or lost health
	// within errand_fight_hold_time seconds - or while a witch or a live special
	// infected is within errand_threat_radius, since those are hazards and not
	// idle zombies.
	errand_threat_radius = 300.0,
	errand_fight_hold_time = 1.5,

	// Debug only (!cfdebug): how often a soldier may report which gate refused a
	// nearby pickup. Added for the exp1 report "they only pick it up when very
	// near", where a refused item left nothing in the log to say why.
	errand_reject_report_interval = 3.0,

	//-------------------------------------------------
	// Ammo depletion (v2.3.0)
	//-------------------------------------------------
	// With Unlimited Ammo OFF, a soldier that empties its weapon keeps it,
	// switches to a pistol, and re-arms itself the way a survivor bot does -
	// instead of the pre-v2.3.0 behaviour, which deleted it outright.
	//
	// Who this applies to is deliberately NOT everyone. A soldier holding a
	// post cannot walk anywhere: its whole movement model is the walk-back
	// state machine in CFSoldierGuardThink, which treats every position that
	// is not its post as an error to correct. It therefore has no way to reach
	// an ammo pile or a replacement weapon, and the only end states available
	// to it are "stands there with a pistol forever" or "is deleted" - the
	// second of which routes a routine, every-round event through
	// CleanupSoldier's teleport-then-Kill path, which is the one with the
	// crash history (see that function's own v1.7.18 comment).
	//
	// So finite ammunition is a FOLLOWER rule. Followers and reinforcements
	// are handed to native survivor AI on team 2, travel with the player, and
	// can reach both piles and dropped weapons; a posted soldier keeps the
	// unlimited supply it has always had. Set this false to put posted
	// soldiers back on finite ammunition too - they will end up on a pistol
	// permanently, which is why it is not the default.
	stationary_unlimited_ammo = true,

	// Seconds a soldier must have been holding a post before its unlimited
	// supply resumes.
	//
	// This exists because `go` and `defend` both stop the follow first (see
	// IssueSoldierMoveOrder, which calls ToggleSoldierFollow before issuing
	// the move), so an ordered soldier is stationary by this rule's reckoning.
	// Without a delay, `all defend` would top up the entire squad instantly,
	// mid-fight, on a command the player issues freely - a free resupply
	// button. Long enough that it cannot be used as one, short enough that
	// genuinely posting a soldier and walking away resupplies it.
	//
	// Set to 0.0 to resupply the moment a soldier stops following.
	post_resupply_delay = 15.0,

	// A follower may walk to a map ammo pile to refill, as an ordinary errand.
	//
	// ON since v2.3.0-exp2. It shipped off in exp1 as a probe, on the
	// possibility that native AI would restock a follower on its own - it is an
	// ordinary team-2 survivor bot, and real survivor bots do use piles.
	//
	// The exp1 log settles it: three followers ran dry and every one of them
	// held the same weapon entity at engineReserve=0 for the rest of the
	// session, thousands of diagnostic lines, without ever restocking. Native
	// AI does not do this for our soldiers, for the same reason Left 4 Bots 2's
	// pickup AI never runs on them - CFSoldierGuardThink owns the think slot.
	// Same answer the weapon scavenge errand got when it was probe-tested on
	// 2026-08-11, and it is now two for two.
	follower_ammo_errand = true,

	// The same, for a temporary help! reinforcement.
	//
	// Separate from the above because reinforcements are otherwise banned from
	// every errand (see UpdateFollowerErrands), and for a good reason: they
	// despawn after help_duration and CleanupSoldier destroys their inventory,
	// so anything they carry away is permanently removed from the map. Ammo is
	// the one exception where that objection does not apply - it is CONSUMED
	// at the pile, not carried - which is why this is allowed to exist at all
	// and why it is scoped to ammo alone.
	reinforcement_ammo_errand = true,

	// OFF by default: Grenade Launcher ammunition is a limited Special-class
	// resource. A dry launcher uses the replacement-weapon errand instead of an
	// ammo pile, preferring another Grenade Launcher or M60 before the class's
	// rifle/SMG fallbacks. settings.txt may opt back into pile replenishment.
	grenade_launcher_resupply = false,

	// Map ammo piles, in the same two shapes every other errand target takes.
	// weapon_ammo is the loose pile placed in most saferooms and finale
	// arenas; weapon_ammo_spawn is the dispenser form.
	errand_ammo_classnames = [
		"weapon_ammo",
		"weapon_ammo_spawn"
	],

	// How far a soldier will walk for a pile. Wider than errand_scan_radius,
	// which is the "take it because it is on the way" figure for medical
	// supplies, and the same distance a disarmed follower will walk for a
	// weapon - restocking and re-arming are the same size of problem, and both
	// are still bounded by errand_weapon_owner_max_separation from the leader.
	// The use press itself reuses errand_use_range like every other pickup.
	errand_ammo_search_radius = 700.0,

	//-------------------------------------------------
	// Laser sight pickup
	//-------------------------------------------------
	// A soldier holding a post can never walk to an upgrade box, so it would
	// never benefit from one no matter how close the map put it. Rather than
	// granting lasers outright (a straight buff unrelated to what the map
	// actually provides), a soldier takes the upgrade from a real
	// upgrade_laser_sight box that is genuinely within reach of its post.
	//
	// Followers may well pick one up natively too - they are team-2 survivor
	// bots and native AI grabs boxes it walks over - so this mostly matters
	// for stationary soldiers, and is harmless when native AI got there first
	// (setting an already-set bit is a no-op).
	//
	// Standard Source upgrade bits on the WEAPON's m_upgradeBitVec:
	// incendiary ammo 1, explosive ammo 2, laser sight 4. Only the laser bit
	// is ever set here - ammo upgrades are a consumable the map hands out
	// deliberately and are left alone.
	UPGRADE_LASER_SIGHT = 4,

	// Generous enough to cover a box sitting on the table a post is guarding,
	// but not so wide that a soldier upgrades from a box in the next room.
	laser_pickup_radius = 250,

	// The scan walks every upgrade_laser_sight on the map, so it is throttled
	// hard rather than run every guard tick. A soldier that already has the
	// upgrade skips the scan entirely and only re-asserts the bit, which is
	// what makes a weapon swap or ammo refresh keep its laser.
	laser_check_interval = 2.0,

	// Getting a soldier's one weapon back when another addon takes it away -
	// see the "Losing the weapon to another addon" section in
	// cf_soldier/weapons.nut for what this is fixing and why it does not send
	// the soldier walking after it.
	//
	// The off switch is here because this is the newest thing that touches a
	// soldier's inventory outside spawn and defib, and because it is the part
	// most likely to argue with a future drop/pickup addon. Off restores the
	// pre-v1.6.8 behaviour exactly, M60 quirk included.
	weapon_recovery = true,

	// A disarmed FOLLOWER keeps the stopgap pistol and goes and finds a weapon
	// of its own class, instead of being handed a replacement the way a
	// stationary soldier is. This is the survivor-like half of the drop-addon
	// compatibility: a follower is a team-2 survivor bot travelling with you,
	// so it loses its rifle and has to re-arm itself like anybody else.
	//
	// Off makes a follower recover exactly like a soldier holding a post -
	// instant replacement on release, no walking, no scavenging.
	//
	// Native AI does NOT do this on its own, which was worth establishing
	// before writing an errand for it: probe-tested 2026-08-11 with recovery
	// simply disabled for followers, and a disarmed follower led directly to
	// its own dropped gun ignored it and kept the pistol.
	follower_weapon_scavenge = true,

	// A follower will walk this far for a weapon - far wider than
	// errand_scan_radius, because a follower with only a pistol has lost the
	// thing it exists for and is worth walking a long way for.
	//
	// 800 was the medkit figure and it was hopeless here, which the debug log
	// settled outright (2026-08-11): led toward a map's weapon spawns, a
	// disarmed follower reported the nearest one of its class sitting between
	// 4000 and 4700 units away, over and over, while succeeding instantly on a
	// weapon dropped at its feet. A weapon is a thing you walk across a room
	// or two for; a medkit is a thing you take because it is on the way.
	//
	// This is only half the bound. FindErrandWeapon also refuses anything that
	// is not within errand_weapon_owner_max_separation of the follow leader,
	// so a wide radius means "notice the weapon you have led me to", not
	// "abandon you and go shopping". See that function for why both are
	// needed, and note the leash is deliberately the LARGER of the two: a
	// follower that may walk this far must be allowed to end up that far from
	// its leader, or the trip is cancelled partway every time.
	//
	// Settled at 700 on the author's judgement from watching it play, after
	// 3000, 2000 and 1000 all read as too far in game. Set by how far a
	// soldier SHOULD be willing to walk rather than by what the search can
	// technically reach - whether the walk looks silly is the only measure
	// that matters here, and it is not a question a log can answer.
	//
	// The consequence, stated plainly: a follower now only fetches a weapon in
	// roughly the same room. Anything further is left where it lies until you
	// walk it closer. That is the intent, not a shortfall.
	//
	// Worth knowing if this is ever revisited: 800 was the original figure and
	// was live-reported as failing, which is what sent it to 3000. That was a
	// misdiagnosis - the debug log later showed the refusals naming the leash
	// to the follow leader (1200 at the time), not this radius, and raising
	// the leash is what actually fixed it. So a small radius here is not the
	// thing that was broken, and going back to one is safe. If it does turn
	// out too tight, the same debug line reports the candidate's distance
	// against this value and will say so outright.
	//
	// Also note this is now well below errand_weapon_owner_max_separation, so
	// the leash no longer constrains anything in practice - it stays as the
	// backstop that keeps the two bounds correctly ordered.
	errand_weapon_scan_radius = 700.0,

	// How long a follower stops looking after giving up on a weapon. Far
	// shorter than errand_retry_delay, which is the medkit figure: a long
	// blackout is right for an item a soldier merely wants, and wrong for one
	// it cannot fight without. Ten seconds of not looking is long enough to be
	// walked straight past another weapon of its class, live-reported
	// 2026-08-11 as a follower ignoring rifles when led to them from a
	// distance while succeeding instantly on one at its feet.
	errand_weapon_retry_delay = 2.0,

	// How often an UNARMED follower looks for a weapon, and how fast it
	// retries a pickup press that did not register. Both are the item figures
	// (errand_scan_interval 0.5, errand_use_cooldown 0.8) cut down, because
	// what reads as sensible deliberation over a first aid kit reads as a
	// soldier standing over a rifle doing nothing. Live-reported 2026-08-11:
	// "he still have to think, like a few seconds 1-1.5 then he then picks it
	// up" - which is those two figures plus the follow branch's own 0.2s tick.
	//
	// The retry cooldown matters most: the engine moves a pickup into the
	// inventory on its own tick, so a press fired the instant the soldier
	// arrives can land a fraction early and do nothing at all.
	errand_weapon_scan_interval = 0.15,
	errand_weapon_use_cooldown = 0.25,

	// How many pickup presses a weapon errand gets before giving up on that
	// weapon. Higher than errand_max_use_attempts because the budget and the
	// retry cooldown only mean anything together: four presses at the item
	// cooldown is 3.2 seconds of trying, four at errand_weapon_use_cooldown
	// would be one second, and the engine's own pickup tick needs room to land
	// in. This keeps the real duration roughly where it always was.
	errand_weapon_max_use_attempts = 12,

	// How wide the debug-only "what did it refuse" sweep looks. Small on
	// purpose: the question it answers is about something standing right next
	// to the soldier that it would not take, not about the whole level.
	errand_weapon_reject_report_radius = 1500.0,

	// How far a follower may end up from its leader for a WEAPON errand,
	// against errand_owner_max_separation for everything else.
	//
	// The item figure was inherited without being re-asked and was the last of
	// this feature's borrowed numbers to be caught (2026-08-11): the debug log
	// showed weapons sitting well inside the search radius and outside the
	// 1200-unit leash, over and over, including a Grenade Launcher a Special
	// Class soldier actively wanted. Being unarmed is worth more rope than
	// fetching a first aid kit is - but not much more, once the search itself
	// came down to room scale. 900 keeps the ordering that matters (a leash
	// wider than the walk, so a follower is never cancelled partway for going
	// exactly as far as it was allowed) without being generous in absolute
	// terms.
	//
	// Used in two places that must agree - the candidate filter in
	// FindErrandWeapon and the in-progress cancel in UpdateFollowerErrands.
	// Raising one alone would only move where the trip is abandoned.
	errand_weapon_owner_max_separation = 900.0,

	// How far above or below itself a follower will consider a weapon.
	//
	// Geometric distance is not nav reachability: a weapon one floor down is a
	// couple of hundred units away in a straight line and cannot be walked to
	// at all. Without this the follower sets off, fails, gives up, and tries
	// again - live-reported 2026-08-11 as "sometimes it scans under the floor
	// so it rans first".
	//
	// Started at 320, matching errand_defib_max_altitude, which has covered
	// the defibrillator errand since v1.6.4 and should have been applied here
	// when the weapon search was written. Tightened to 200 by the author:
	// still clears a short flight of stairs, a ramp or a tabletop within one
	// room, and refuses a storey more reliably than 320 did.
	errand_weapon_max_altitude = 200.0,

	// How far the debug-only "where is the nearest one actually" sweep looks.
	// Deliberately a fixed distance rather than a multiple of the scan radius:
	// it exists to answer whether a weapon was just out of reach or genuinely
	// absent, and that question does not get bigger when the radius does.
	errand_weapon_probe_radius = 6000.0,

	// How often an unarmed follower may explain itself in the debug log. It
	// has a reason to be doing nothing on every scan - infected in sight,
	// somebody down, nothing in range - and at errand_scan_interval that would
	// print twice a second for as long as it stayed unarmed.
	errand_weapon_report_interval = 5.0,

	// And this long before giving up on one. Longer than errand_move_timeout
	// for the same reason, and it still ends: geometric distance is not nav
	// reachability, and a weapon across a gap is close enough to select and
	// impossible to walk to.
	errand_weapon_move_timeout = 12.0,

	// Whether the primary comes back while the soldier is still pinned, down
	// or hanging. Off by default: taking your weapon away when you are
	// immobilized is the entire point of the addon this compatibility exists
	// for, and returning it instantly would make that a no-op against
	// soldiers. The stopgap pistol is issued immediately either way, so the
	// T-pose is fixed regardless of this setting - all this decides is whether
	// a pinned soldier holds a sidearm or its rifle.
	weapon_recovery_while_pinned = false,

	// How long after the last frame of being pinned recovery keeps waiting.
	//
	// Being pinned is five separate attacker netprops, not one state, and a
	// Special Infected passing the survivor from one hold to another goes
	// through a frame where none of them are set - a Charger's carry clears on
	// the slam before its pummel is set. Without this the soldier was handed
	// its weapon back in the middle of a Charger. Long enough to cover any
	// such handoff, short enough that a real release is not visibly delayed.
	//
	// Note this does NOT cover a Tank punch, which is not a pin at all - the
	// soldier is knocked back but never held, so recovery is free to act
	// immediately and the weapon is back before the stopgap pistol is even
	// issued. That is the recovery policy working as written ("once the
	// soldier is on its feet"), not a gap in this grace period.
	weapon_recovery_pin_grace = 1.0,

	// How close the dropped weapon has to be for the in-place Use handover.
	// Same 90 as errand_use_range and for the same reason: the engine's own
	// player_use_radius is 96. Beyond this the weapon is re-issued instead -
	// DropItem throws it a short distance in front of the player, so this is
	// only missed when a Charger carried the soldier away from where it fell.
	weapon_reclaim_range = 90.0,

	// How long the handover is given to land before falling back to a fresh
	// weapon, and the gap between Use presses inside that window. The engine
	// moves an item into inventory on its own tick, so a press is never
	// confirmed on the tick it happens - the same reason errand_use_cooldown
	// exists. Shorter than the errand values because the soldier is standing
	// on the weapon rather than walking to it.
	weapon_reclaim_window = 1.5,
	weapon_reclaim_use_cooldown = 0.3,

	// How many passes a soldier is allowed to be empty-handed before it is
	// given the stopgap pistol. One pass of grace, because "no weapon in
	// inventory" is also what a dry M60 looks like - the engine discards it,
	// recovery puts it back on the next pass, and a pistol in between would be
	// a visible sidearm flash on every belt under unlimited ammo.
	weapon_stopgap_after_ticks = 2,

	// When recovery stops insisting. It reports success on every pass while it
	// is working, which suppresses the ammo mode's own give-up handling, so it
	// needs an end: this many seconds of ACTIVELY trying and still ending up
	// empty-handed, and recovery stands down so remove_on_empty is free to
	// retire the soldier.
	//
	// v1.6.9: seconds, and only counted while recovery is allowed to act. It
	// was passes, counted continuously, which the guard think's own 0.05s
	// pinned tick rate turned into a two-second fuse on every pin - see the
	// hold branch in RecoverMissingSoldierWeapon for what that broke.
	weapon_recovery_give_up_time = 10.0,

	// Eye-forward dot product a candidate must clear. The player must be
	// AIMING at the soldier, not merely standing near one: the first version
	// selected purely by proximity plus a line-of-sight trace and fired the
	// toggle constantly by accident whenever a soldier happened to be beside
	// the player, regardless of view direction. 0.96 is a tight cone.
	follow_aim_dot = 0.96,

	// v1.2.9 experimental: mortal soldiers briefly leave their post to avoid
	// real ground hazards and a Tank that is close or moving toward them.
	// The dodge is deliberately burst-based: a MOVE command is released after
	// a short hop so native gunfire can resume, then the existing walk-back
	// state machine returns the soldier to cf_soldier_hold_origin. A cooldown
	// permits another hop during a persistent pool/chase without trapping the
	// bot in the continuous MOVE state that suppressed combat in the abandoned
	// first hazard-dodge experiment.
	// v1.3.0 keeps that proven cycle but preserves stationary Tank fire longer:
	// unconditional dodge pressure begins at 300 units and approaching pressure
	// is capped at 450. Acid keeps its horizontal radius but rejects pools more
	// than 72 vertical units away, preventing cross-floor reactions.
	// v1.3.1 narrows unconditional Tank pressure to 150 units, rejects Tanks more
	// than 96 vertical units from the soldier, and presses real IN_ATTACK only
	// during the 0.45-second Tank MOVE when native aim is already on the target.
	// The approach-sensitive 450-unit scan and the proven acid/fire behavior stay.
	hazard_fire_radius = 240,

	hazard_acid_radius = 250,

	hazard_acid_vertical_tolerance = 72,

	hazard_environment_dodge_distance = 340,

	hazard_tank_dodge_distance = 230,

	hazard_dodge_cooldown = 2.0,

	hazard_move_burst_duration = 0.70,

	hazard_tank_dodge_cooldown = 3.5,

	hazard_tank_move_burst_duration = 0.45,

	tank_move_fire_min_dot = 0.86,

	hazard_fire_event_memory = 1.5,

	hazard_acid_event_memory = 3.0,

	tank_chase_close_distance = 150,

	tank_chase_scan_distance = 450,

	tank_chase_vertical_tolerance = 96,

	tank_chase_min_speed = 45,

	tank_chase_min_dot = 0.35,

	tank_chase_grace = 1.0,

	// How long a stationary soldier keeps an acquired pinned-survivor attacker
	// after it stops being traceable. A pinner spends most of the pin behind the
	// survivor it is holding, so the trace flickers constantly; without this the
	// engagement ended and restarted several times a second and the soldier
	// never got past re-aiming. Long enough to ride out that flicker, short
	// enough that a genuinely finished pin releases the bot promptly.
	// See AcquireRescueTarget in cf_soldier/combat.nut.
	rescue_target_grace = 1.25,

	// v1.6.6: how often a stationary soldier re-asserts BOT_CMD_ATTACK on the
	// attacker it is already engaging. v1.6.5 commanded once per target, which
	// fixed the 20 Hz command spam that stopped soldiers firing at all, but left
	// nothing to restore rescue priority when a horde pulls native AI off the
	// order. Must stay comfortably longer than the bot's own acquire-settle-fire
	// cycle or the v1.6.5 symptom comes straight back.
	rescue_command_refresh = 1.0,

	// v1.6.7: during a pinned-survivor rescue, a soldier shoots the attacker
	// through any common infected standing in the firing lane instead of
	// clearing the lane first.
	//
	// This shipped first as a Marksman-only rule, on the reasoning that only
	// sniper rifles penetrate commons in the base game and no class should be
	// better than the weapon it holds. Both were built and compared live on
	// 2026-08-11 and the author chose all-class penetration: on Expert a pinned
	// survivor is incapped long before a Rifle or Shotgun soldier can dismantle
	// a horde, so weapon realism was costing the feature its whole point.
	// A deliberate, tested departure from weapon behaviour - not an oversight.
	//
	// Set false to restore lane-clearing for every class. Only the rescue branch
	// reads this; ordinary combat is untouched and still native AI's business.
	rescue_penetrate_commons = true,

	// Veteran AI (v2.8.0 experimental run, docs/FEATURE_VETERAN_AI.md). Master
	// switch plus one flag per phase; every new branch is gated as
	// veteran_ai_enabled && <flag>. With the master off every code path is the
	// v2.7.1 path. Behaviour only - none of these add damage (see the damage
	// rule in the feature doc). Debug lines use the [VETERAN] tag.
	veteran_ai_enabled = true,
	// Phase A: scored pin emergencies, pinned soldiers get rescued too, and
	// followers / help! reinforcements latch onto a pinner with their real weapon.
	veteran_pin_priority = true,
	// Phase B-F flags. Reserved now so the gating exists from the first build.
	veteran_stationary_marksman = true,
	veteran_revive_teams = true,
	veteran_revive_hazard_wait = true,
	veteran_crowd_defense = true,
	veteran_horde_fire = true,

	// Phase A tuning. A follower joins a pin rescue only inside this range.
	veteran_pin_follower_range = 1200.0,
	// The emergency scan is shared by every soldier within this window.
	veteran_pin_scan_interval = 0.05,
	// A latched pin can only be replaced by a higher-scoring one after it has
	// been held this long, so two simultaneous pins cannot flap the target.
	veteran_pin_switch_hold = 0.5,
	// ...and the challenger must beat the latched pin's score by this margin.
	veteran_pin_switch_margin = 10.0,
	// Followers re-issue a changed target (blocker vs pinner) no faster than this.
	veteran_pin_retarget_min = 0.5,
	// Per-soldier rate limit for [VETERAN] pin log lines.
	veteran_pin_log_interval = 2.0,

	// Phase B: a posted soldier prioritises a visible special inside this range.
	veteran_special_range = 1500.0,
	// A Boomer within this distance of any survivor or soldier is never shot:
	// it is shoved when inside shove range and otherwise left to pass.
	veteran_boomer_clearance = 200.0,
	// Phase E: melee pressure is this many commons inside veteran_crowd_radius,
	// or health lost within veteran_crowd_hurt_window with a common nearby,
	// combined with no shot fired for veteran_crowd_idle_window.
	veteran_crowd_count = 3,
	veteran_crowd_radius = 90.0,
	veteran_crowd_hurt_window = 1.0,
	veteran_crowd_idle_window = 0.8,
	// Phase F: a horde is this many commons within veteran_horde_radius.
	veteran_horde_threshold = 10,
	veteran_horde_radius = 800.0,
	// Phase C: helpers further than this from a downed victim are not used.
	veteran_revive_range = 2500.0,
	// A reviver this close to the victim is handed to native AI to start the revive.
	veteran_revive_adjacent = 90.0,
	// If native AI has not started the revive this long after adjacency, fall
	// back to a held Use press (UNVERIFIED method, see veteran_revive.nut).
	veteran_revive_native_wait = 3.0,
	// Guards stand this far from the victim, between it and the nearest threat.
	veteran_guard_ring_radius = 150.0,
	// Phase D: a hazard wait must leave at least this much of the victim's
	// bleed-out budget after travel and revive time, otherwise revive anyway.
	veteran_hazard_margin = 3.0,
	// Stand-off distance outside a hazard radius.
	veteran_hazard_standoff = 80.0,
	// A Tank this close to the victim blocks starting a revive; one beyond
	// veteran_tank_hold_radius that is not heading for the victim or reviver
	// is treated as busy elsewhere.
	veteran_tank_scan_radius = 600.0,
	veteran_tank_hold_radius = 350.0,
	// A reviver or guard that makes less than veteran_revive_stuck_margin units of
	// progress toward its destination for veteran_revive_stuck_time seconds is
	// teleported next to the victim (survivor bots and people do get left behind
	// somewhere nav cannot reach). Not while the squad is deliberately holding
	// for acid, fire or a Tank. One teleport per soldier per cooldown.
	veteran_revive_stuck_time = 6.0,
	// Guards fight and get shoved in a horde, so they need longer than a reviver
	// before a stall counts as stuck, and are never teleported while a horde is
	// near them.
	veteran_guard_stuck_time = 15.0,
	veteran_revive_stuck_margin = 40.0,
	veteran_revive_teleport_cooldown = 10.0,
	// With nobody inside veteran_revive_range, an eligible follower is still sent
	// as the reviver and brought in by the teleport above.
	veteran_revive_far_help = true,
	// A downed survivor gets one reviver plus this many guards, so two or three
	// soldiers come, not the whole squad. A horde near the victim raises it.
	veteran_guard_count = 2,
	veteran_guard_count_horde = 3,
	// [VETERAN] horde lines are rate-limited per soldier to this many seconds.
	veteran_horde_log_interval = 5.0,
	// A posted soldier with visible threats and no shot for this long is logged
	// (debug only), with what it is looking at, to find why it idles.
	veteran_idle_log_after = 1.5,
	veteran_idle_log_interval = 3.0,

	// v1.2.8: every class (including Special/mg, per explicit user
	// instruction 2026-07-24 extending its own earlier "hold" - see
	// [[finale_soldiers_machinegunner_hold]]) now has a "weapons" pool
	// instead of one fixed "weapon" string. A soldier either rolls randomly
	// from its class's pool (chat commands, AutoSpawn/FinaleSpawn) or the
	// player picks a specific one from the textmenu's per-class weapon
	// submenu (see cf_textmenu.nut's spawn_rifle/spawn_marksman/
	// spawn_shotgun/spawn_special menus and the "spawnweapon" command).
	// clip/reserve come from WEAPON_AMMO (per-weapon, since ammo type
	// differs within a class - see that table's own comment).
	soldier_configs =
	{
		rifle =
		{
			character = 6,
			name = "Rifle Class",
			model = "models/survivors/soldier_rifle.mdl",
			weapons = [ "weapon_rifle", "weapon_rifle_ak47", "weapon_rifle_desert", "weapon_rifle_sg552" ],
			// Second-choice weapons a disarmed FOLLOWER of this class will
			// settle for, and trade up from the moment one of the four above
			// is within reach. Never rolled at spawn - PickWeaponForType only
			// ever reads "weapons" - and never used by a soldier holding a
			// post, which keeps the weapon it was issued for its whole life.
			//
			// Only Rifle Class needs one. The Marksman and Shotgun pools
			// already span both weapon tiers on their own (a hunting rifle and
			// a pump shotgun are tier-1 and both are spawn loadouts), and
			// Special Class has no tier-1 equivalent of an M60 to settle for.
			weapons_fallback = [ "weapon_smg", "weapon_smg_silenced", "weapon_smg_mp5" ],
			combat_range = 3200,
			assist_damage = 24.0,
			assist_interval = 0.09
		},
		sniper =
		{
			character = 5,
			name = "Marksman Class",
			model = "models/survivors/soldier_sniper.mdl",
			// v1.2.8: 4 weapons per explicit user list/correction - Hunting
			// Rifle, Military Sniper, Scout, AWP.
			weapons = [ "weapon_hunting_rifle", "weapon_sniper_military", "weapon_sniper_scout", "weapon_sniper_awp" ],
			combat_range = 5000,
			assist_damage = 78.0,
			assist_interval = 0.28
		},
		// New in v1.2.8. No dedicated model exists yet - reuses soldier_rifle.mdl
		// per explicit user instruction until a real Shotgun Class model is made.
		// L4D2 live-test fix (2026-07-25): character 9 is outside the native
		// info_l4d1_survivor_spawn range. The L4D2 passing-style path timed out
		// before player_spawn, while L4D1 worked because its admin path always
		// overrides the request to character 4. Share Rifle Class's proven slot 6,
		// matching the model already shared by these two classes. Soldier identity
		// is stored separately in cf_soldier_type, and repeated Rifle spawns already
		// prove that character slots do not need to be unique per soldier instance.
		shotgun =
		{
			character = 6,
			name = "Shotgun Class",
			model = "models/survivors/soldier_rifle.mdl",
			weapons = [ "weapon_pumpshotgun", "weapon_shotgun_chrome", "weapon_autoshotgun", "weapon_shotgun_spas" ],
			// New tuning, no prior shotgun class to inherit from - short
			// range/high burst, a first guess pending live-test feedback.
			combat_range = 1800,
			assist_damage = 45.0,
			assist_interval = 0.15
		},
		mg =
		{
			character = 7,
			name = "Special Class",
			model = "models/survivors/soldier_mg.mdl",
			// v1.2.8: now pooled too (M60 + Grenade Launcher), per explicit
			// user instruction - this supersedes the earlier "don't touch
			// mg" hold, since the user is now the one directing the change.
			// The M60-can't-reload-from-reserve quirk (HandleSoldierAmmo)
			// is keyed off the literal weapon classname, not soldierType,
			// so it correctly only applies when THIS pick is the M60, not
			// when it's the grenade launcher.
			weapons = [ "weapon_rifle_m60", "weapon_grenade_launcher" ],
			// Special Class has no lesser version of what it carries, so a
			// disarmed FOLLOWER of this class settles for rifle-class weapons
			// instead and trades up the moment an M60 or a Grenade Launcher is
			// within reach. Requested 2026-08-11, and it is what makes taking
			// an M60 off a follower survivor-like rather than a special case:
			// without a fallback list the only alternatives were handing it a
			// free M60 or leaving it on a pistol for the chapter, because
			// almost no map has a spare M60 lying about.
			weapons_fallback = [
				"weapon_rifle", "weapon_rifle_ak47", "weapon_rifle_desert", "weapon_rifle_sg552",
				"weapon_smg", "weapon_smg_silenced", "weapon_smg_mp5"
			],
			combat_range = 2800,
			assist_damage = 20.0,
			assist_interval = 0.06
		}
	},

	// v1.2.8: per-weapon clip/reserve for every classname referenced by any
	// soldier_configs "weapons" pool above. Values are standard L4D2 default
	// ammo per weapon classname - NOT re-verified against a local weapon
	// script (none exists in this project), so this is the first thing to
	// sanity-check live if a soldier's reload cadence looks wrong.
	WEAPON_AMMO =
	{
		weapon_rifle = { clip = 30, reserve = 360 },
		weapon_rifle_ak47 = { clip = 30, reserve = 360 },
		weapon_rifle_desert = { clip = 30, reserve = 360 },
		weapon_rifle_sg552 = { clip = 30, reserve = 360 },
		weapon_hunting_rifle = { clip = 15, reserve = 90 },
		weapon_sniper_military = { clip = 15, reserve = 90 },
		weapon_sniper_scout = { clip = 10, reserve = 40 },
		weapon_sniper_awp = { clip = 10, reserve = 30 },
		weapon_pumpshotgun = { clip = 8, reserve = 32 },
		weapon_shotgun_chrome = { clip = 8, reserve = 32 },
		weapon_autoshotgun = { clip = 10, reserve = 40 },
		weapon_shotgun_spas = { clip = 10, reserve = 40 },
		weapon_rifle_m60 = { clip = 150, reserve = 0 },
		// Tier-1 SMGs. Not spawn loadouts for any class - see the "weapons"
		// pools above, which is what PickWeaponForType rolls from - but a
		// disarmed Rifle Class follower will settle for one until it finds a
		// real rifle (weapons_fallback), and it needs correct ammunition while
		// it carries one.
		weapon_smg = { clip = 50, reserve = 650 },
		weapon_smg_silenced = { clip = 50, reserve = 650 },
		weapon_smg_mp5 = { clip = 50, reserve = 650 },
		// Break-action single-shot - clip is always 1, a handful of spare
		// grenades carried in reserve.
		weapon_grenade_launcher = { clip = 1, reserve = 6 }
	},

	// Individual display names, independent of soldier type/role - request
	// 2026-07-22: "instead of just Machinegunner, Rifleman, Marksman, have
	// different random names instead... Sgt something or Cpl something."
	// Picked once at spawn (PickSoldierDisplayName, called from SetupSoldier)
	// and kept on the entity's own scope for its whole life, including
	// across a defib revival (RecordDeadSoldier/ConfirmReplacementDefib
	// already thread a saved display_name through that same path - reusing
	// it here needs no changes there beyond what already reads scope).
	// Collision-checked against every currently-alive AND currently-dead
	// (awaiting revival) soldier - live-reported 2026-07-22 that a naive
	// random pick produced a duplicate ("(1)Cpl. Nguyen" - the engine's own
	// auto-dedup prefix, confirming two soldiers really did share a name).
	// Pool is comfortably larger than the observed max roster (24 names vs
	// 14 soldiers) so collision-avoidance should always have room, with a
	// last-resort fallback to a plain random pick only if every single name
	// is somehow already claimed.
	soldier_display_names =
	[
		"Sgt. Miller", "Cpl. Johnson", "Pvt. Davis", "Sgt. Reyes", "Cpl. Bishop",
		"Pvt. Coleman", "Sgt. Walsh", "Cpl. Ortiz", "Pvt. Grant", "Sgt. Hendricks",
		"Cpl. Foster", "Pvt. Marsh", "Sgt. Doyle", "Cpl. Nguyen", "Pvt. Sullivan",
		"Sgt. Ramirez", "Cpl. Blake", "Pvt. Chambers", "Sgt. Kowalski", "Cpl. Adams",
		"Pvt. Reeves", "Sgt. Fletcher", "Cpl. Vance", "Pvt. Whitfield"
	]
}

//-----------------------------------------------------
// 3. MODULES
//-----------------------------------------------------
// Order among these is irrelevant. Every internal call is written
// cf_soldier_spawner.Foo( ... ) and resolved against the root table when the
// call executes, so a module may reference a function that has not been
// attached yet at include time. Listed in dependency-ish order for reading
// only, util first as the universal sink.
//
// events is last on purpose: __CollectEventCallbacks in the init tail below
// reads ::cf_soldier_spawner.events, so that table must already be attached.

IncludeScript( "cf_soldier/util" );
IncludeScript( "cf_soldier/voice" );
IncludeScript( "cf_soldier/commands" );
IncludeScript( "cf_soldier/weapons" );
IncludeScript( "cf_soldier/combat" );
IncludeScript( "cf_soldier/placement" );
IncludeScript( "cf_soldier/lifecycle" );
IncludeScript( "cf_soldier/finale" );
IncludeScript( "cf_soldier/defib" );
IncludeScript( "cf_soldier/errands" );
IncludeScript( "cf_soldier/movement" );
IncludeScript( "cf_soldier/defend" );
IncludeScript( "cf_soldier/help" );
IncludeScript( "cf_soldier/veteran" );
IncludeScript( "cf_soldier/veteran_combat" );
IncludeScript( "cf_soldier/veteran_revive" );
IncludeScript( "cf_soldier/events" );

//-----------------------------------------------------
// 4. GLOBAL ENTRY POINTS
//-----------------------------------------------------
// Server-console functions, and the path dedicated servers without Admin
// System use when player-issued chat commands are denied. Each one only calls
// into the table at runtime, so these are safe to declare here regardless of
// which modules have attached.

if ( !( "CFSpawnSoldier" in getroottable() ) )
	::CFSpawnSoldier <- null;
::CFSpawnSoldier = function( soldierType = "rifle" )
{
	cf_soldier_spawner.Spawn( soldierType );
}

if ( !( "CFSpawnRifle" in getroottable() ) )
	::CFSpawnRifle <- null;
::CFSpawnRifle = function()
{
	cf_soldier_spawner.Spawn( "rifle" );
}

if ( !( "CFSpawnSniper" in getroottable() ) )
	::CFSpawnSniper <- null;
::CFSpawnSniper = function()
{
	cf_soldier_spawner.Spawn( "sniper" );
}

if ( !( "CFSpawnMG" in getroottable() ) )
	::CFSpawnMG <- null;
::CFSpawnMG = function()
{
	cf_soldier_spawner.Spawn( "mg" );
}

if ( !( "CFSpawnShotgun" in getroottable() ) )
	::CFSpawnShotgun <- null;
::CFSpawnShotgun = function()
{
	cf_soldier_spawner.Spawn( "shotgun" );
}

if ( !( "CFRemoveSoldiers" in getroottable() ) )
	::CFRemoveSoldiers <- null;
::CFRemoveSoldiers = function()
{
	cf_soldier_spawner.RemoveAll();
}

if ( !( "CFToggleUnlimitedAmmo" in getroottable() ) )
	::CFToggleUnlimitedAmmo <- null;
::CFToggleUnlimitedAmmo = function()
{
	cf_soldier_spawner.ToggleAmmoMode();
}

if ( !( "CFSetUnlimitedAmmo" in getroottable() ) )
	::CFSetUnlimitedAmmo <- null;
::CFSetUnlimitedAmmo = function( enabled = true )
{
	cf_soldier_spawner.SetAmmoMode( enabled ? "unlimited" : "remove_on_empty" );
}

if ( !( "CFToggleMortalSoldiers" in getroottable() ) )
	::CFToggleMortalSoldiers <- null;
::CFToggleMortalSoldiers = function()
{
	cf_soldier_spawner.ToggleMortalMode();
}

if ( !( "CFSetMortalSoldiers" in getroottable() ) )
	::CFSetMortalSoldiers <- null;
::CFSetMortalSoldiers = function( enabled = true )
{
	cf_soldier_spawner.SetMortalMode( enabled );
}

if ( !( "CFSetDebugLogs" in getroottable() ) )
	::CFSetDebugLogs <- null;
::CFSetDebugLogs = function( enabled = true )
{
	cf_soldier_spawner.SetDebugLogs( enabled );
}

if ( !( "CFToggleDebugLogs" in getroottable() ) )
	::CFToggleDebugLogs <- null;
::CFToggleDebugLogs = function()
{
	cf_soldier_spawner.ToggleDebugLogs();
}

if ( !( "CFShowDebugLogStatus" in getroottable() ) )
	::CFShowDebugLogStatus <- null;
::CFShowDebugLogStatus = function()
{
	cf_soldier_spawner.ShowDebugLogStatus();
}

// Player-slot budget, for a dedicated server console where chat commands
// are unavailable. CFSetSlotCeiling( null ) / CFSetInfectedReserve( null )
// are the console spelling of "auto".
if ( !( "CFShowSlotStatus" in getroottable() ) )
	::CFShowSlotStatus <- null;
::CFShowSlotStatus = function()
{
	cf_soldier_spawner.ShowSlotStatus();
}

if ( !( "CFSetSlotCeiling" in getroottable() ) )
	::CFSetSlotCeiling <- null;
::CFSetSlotCeiling = function( total = null )
{
	cf_soldier_spawner.SetSlotCeiling( total );
}

if ( !( "CFSetInfectedReserve" in getroottable() ) )
	::CFSetInfectedReserve <- null;
::CFSetInfectedReserve = function( slots = null )
{
	cf_soldier_spawner.SetInfectedSlotReserve( slots );
}


//-----------------------------------------------------
// 5. INIT TAIL - must stay last, and must stay in this order
//-----------------------------------------------------
// The only real ordering constraints in the whole addon:
//   a. voice WAV precache      reads cf_soldier_spawner.voice_files
//   b. __CollectEventCallbacks REQUIRES cf_soldier/events attached
//   c. LoadSettings + restore  REQUIRES cf_soldier/commands attached
//   d. LogBanner               reads the values (c) just restored
// Both (b) and (c) fail loudly ("the index 'X' does not exist") rather than
// silently, so a broken include chain cannot ship quietly.

// Precache every raw soldier WAV while the director script is initializing.
// sound.cache makes the files resolvable; this entity-table pass registers
// them before the first soldier speaks instead of making ambient_generic do a
// late, first-use precache inside !cfrifle/!cfsniper/etc.
foreach ( voiceCategory, entries in cf_soldier_spawner.voice_files )
{
	foreach ( entry in entries )
	{
		PrecacheEntityFromTable( {
			classname = "ambient_generic",
			message = entry.file
		} );
	}
}

__CollectEventCallbacks( ::cf_soldier_spawner.events, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener );

// Restores the last saved !cfmortal / !cfammo toggles for this fresh script
// load (new map, restart). Sets the fields directly rather than going
// through SetMortalMode()/SetAmmoMode() - there are no soldiers spawned yet
// to apply mortal mode to, re-writing the file with the same values it was
// just read from would be a pointless disk write on every single map load,
// AND SetMortalMode()/SetAmmoMode() both chat-announce via Print() - a
// restore on load must stay silent in chat, only ever visible in console via
// the load banner below (LogBanner -> printl only). Chat only ever hears
// about the current state when a player actually types !cfmortal/!cfammo
// (or !cfwelcome replays the console banner on request).
local savedSettings = cf_soldier_spawner.LoadSettings();
cf_soldier_spawner.mortal_mode = savedSettings.mortal;
cf_soldier_spawner.ammo_mode = savedSettings.ammo;
cf_soldier_spawner.debug_enabled = savedSettings.debug;
cf_soldier_spawner.order_all_soldiers = savedSettings.order_all;
cf_soldier_spawner.no_revive_mode = savedSettings.no_revive;
if ( savedSettings.mortal_post_revive_delay != null )
	cf_soldier_spawner.mortal_post_revive_delay = savedSettings.mortal_post_revive_delay.tofloat();
if ( savedSettings.mortal_post_heal_delay != null )
	cf_soldier_spawner.mortal_post_heal_delay = savedSettings.mortal_post_heal_delay.tofloat();
if ( savedSettings.mortal_post_heal_rate != null )
	cf_soldier_spawner.mortal_post_heal_rate = savedSettings.mortal_post_heal_rate;
if ( savedSettings.mortal_post_heal_cap != null )
	cf_soldier_spawner.mortal_post_heal_cap = savedSettings.mortal_post_heal_cap;
if ( savedSettings.follower_ammo_errand != null )
	cf_soldier_spawner.follower_ammo_errand = savedSettings.follower_ammo_errand;
if ( savedSettings.reinforcement_ammo_errand != null )
	cf_soldier_spawner.reinforcement_ammo_errand = savedSettings.reinforcement_ammo_errand;
if ( savedSettings.grenade_launcher_resupply != null )
	cf_soldier_spawner.grenade_launcher_resupply = savedSettings.grenade_launcher_resupply;
// Hand-edited numeric settings are clamped rather than trusted: a squad size
// below one cannot produce a call, a spawn radius below 500 leaves too little
// hidden search area even with the adaptive inner exclusion, and oversized
// searches add needless work.
if ( savedSettings.help_squad_size != null )
	cf_soldier_spawner.help_squad_size = ( savedSettings.help_squad_size < 1 ) ? 1
		: ( ( savedSettings.help_squad_size > 20 ) ? 20 : savedSettings.help_squad_size );
if ( savedSettings.help_spawn_radius != null )
	cf_soldier_spawner.help_spawn_radius = ( savedSettings.help_spawn_radius < 500 ) ? 500.0
		: ( ( savedSettings.help_spawn_radius > 4000 ) ? 4000.0 : savedSettings.help_spawn_radius.tofloat() );
if ( savedSettings.help_duration != null )
	cf_soldier_spawner.help_duration = ( savedSettings.help_duration < 5 ) ? 5.0
		: ( ( savedSettings.help_duration > 600 ) ? 600.0 : savedSettings.help_duration.tofloat() );
if ( savedSettings.help_cooldown != null )
	cf_soldier_spawner.help_cooldown = ( savedSettings.help_cooldown < 0 ) ? 0.0
		: ( ( savedSettings.help_cooldown > 3600 ) ? 3600.0 : savedSettings.help_cooldown.tofloat() );
// The slot ceiling is a property of the server, not the map, so a map
// change must not make the addon forget it and go back to filling every
// player slot with soldiers until it re-learns the hard way.
cf_soldier_spawner.slot_ceiling = savedSettings.slot_ceiling;
cf_soldier_spawner.slot_ceiling_source = savedSettings.slot_ceiling_source;
cf_soldier_spawner.slot_reserve_override = savedSettings.slot_reserve;
cf_soldier_spawner.EnsureAdminListTemplate();

cf_soldier_spawner.LogBanner( "soldier", "Finale Soldiers Core 4.8.0 loaded: veteran AI: pinned players, bots, followers, reinforcements and posted soldiers are rescued in order of urgency, and followers and reinforcements commit their real weapon to the pinner; posted soldiers take specials first (never shooting a Boomer beside the team), and shove and shoot instead of idling while commons hit them, as followers and reinforcements also shove; when someone is down, one follower or reinforcement revives and two stand guard (three when a horde is near) between the victim and the nearest threat, and a reviver stuck somewhere it cannot path to is brought in after six seconds (a guard after fifteen, and never in a horde), waiting at the edge of Spitter acid, fire or a Tank unless the victim's bleed-out time says to go anyway; followers and reinforcements spread their fire during a horde toward the commons closest to the person they protect; following soldiers and help! reinforcements pick up pain pills, adrenaline and throwables beside them and skip pickups they cannot reach (altitude, line of sight, per-item ignore list), a pickup yields only to an actual fight, followers walk to a nearby laser sight box and open ordinary doors on the way to an item (a door that will not open is given up on) or a close special infected or witch, and !cfdebug reports why a nearby pickup was refused; mortal post guards regenerate permanent HP (1 per second by default; stationaryselfhealrate, 1-100) after a configurable damage-free wait (stationaryselfhealdelay, default 10 seconds); stationaryselfheal in EMS settings sets the cap (80 default, 0 off). Black-and-white guards recover to 100, reset to 1 normal HP, then regenerate to the cap. Mortal post self-revival uses stationaryselfreviveseconds (default 5, 0 off); human or bot revive cancellation restarts its full wait. immortal soldiers escape SI pins after two seconds without supplies by dealing lethal damage to their current captor; mortal pin behavior is unchanged. Dead soldiers are excluded from rescue closets and require a defibrillator during the chapter; only living followers carry into the next chapter. Spawned soldiers use direct positional custom WAV voices for spawn, idle, contact, pain, death, and revival; native survivor scenes remain muted and normal survivors remain voiced. Multiplayer chat/menu commands are restricted to the local server host, Steam2 IDs listed in ems/finale_soldier/finale_admins.txt, and admins recognized by optional Admin System; unlisted dedicated-server players are denied while server-console CF* functions remain available. Soldiers crouch wherever the ceiling is too low to stand under - at spawn, on arrival, and on any teleport home - instead of being placed with their heads in it, a soldier that has to duck is created already ducked instead of being asked to crouch after the fact, and every soldier is placed on the floor rather than dropped the last few units onto it. A soldier driven up into a low ceiling and left hanging motionless in the geometry is recovered to its post after two seconds instead of staying stuck there for the rest of the map. Hard return-to-post teleports wait until a thrown or falling soldier has landed and remained standing for 0.75 seconds, and mortal distance protection yields while airborne so real fall damage still applies before protection can resume after landing; spawn model conversion stays hidden, native sidearms are removed without drops, and soldier weapons disappear on death. Mortal soldiers ignore cross-floor Tanks, dodge only very close or short-range approaching same-ground Tanks, and fire real weapons while moving before returning to post. Stationary Rifle, Marksman, Shotgun, and Special Class bots fight infected. A Witch is never a target for any of them - set shoot_witches back on in the script to restore the old behaviour. Use !cfdebugwitch with debug logs on to report what a Witch is doing and who is standing near her. Unlimited ammo is " + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "ON" : "OFF" ) + " (saved from last toggle); use !cfammo to toggle. With it OFF, only soldiers travelling with you run out: a follower or a help! reinforcement that empties its weapon keeps that weapon, fights on with a pistol, and re-arms itself the way a survivor bot does - a Rifle soldier settles for an SMG until a real rifle is within reach, Special Class settles for a rifle or SMG until a usable M60 or Grenade Launcher is within reach, and a Marksman or Shotgun soldier waits for one of its own. A soldier holding a post never runs out, because it can never walk to a resupply; a soldier ordered to hold one gets that supply back fifteen seconds later, so go and defend are not a free refill. Nothing is ever removed for running dry. A dry ordinary primary also walks to a map ammo pile and restocks there, which native survivor AI will not do for it. M60s never use piles: an empty belt is discarded and the Special soldier seeks a usable M60 or Grenade Launcher before rifle/SMG fallback. Grenade Launchers also skip piles by default; set grenadelauncherresupply=on in settings.txt to allow launcher refills. Loose empty weapons are ignored during replacement. Mortal mode is " + ( cf_soldier_spawner.mortal_mode ? "ON" : "OFF" ) + " (saved from last toggle; soldiers are " + ( cf_soldier_spawner.mortal_mode ? "vulnerable" : "invulnerable" ) + "); use !cfmortal to toggle. Debug logs are " + ( cf_soldier_spawner.debug_enabled ? "ON" : "OFF" ) + " (saved); use !cfdebug on/off. Manual spawn: !cfrifle, !cfsniper, !cfmg, !cfshotgun, !cfremove. Aim at a soldier and press E to make it follow you - a follower is handed to native survivor AI, travels with you to the next map at the health it ended the last one on, and keeps the round alive while it can still revive you; !cffollowstop sends them all back to holding position. Say a soldier's own name in chat followed by the word go - for example Sgt. Miller go, or just Miller go - and that soldier stops following you, walks to whatever your crosshair is on, and holds that spot; all go sends every soldier currently following you at once, spread around the point. It works on a soldier holding a post as well, so it doubles as an order to reposition. If two soldiers ever end up sharing a name, a trailing number picks between them: Miller go for the first and Miller1 go for the second. Soldiers take laser sights from a nearby upgrade box, and a weapon picked up off the floor keeps only the sights it came with. A sight a soldier earned travels with it to the next chapter and survives a defibrillator revival. A follower glows blue like a survivor bot wherever the game allows teammate outlines (never on Expert or Realism). A follower that dies and is defibrillated comes back following you again, instead of returning to the post it held before it started following. A defibrillator hold on a soldier's body mirrors the game's own progress bar, so it starts, cancels and completes exactly like reviving a real survivor. A following soldier now steps out of formation to collect a first aid kit or defibrillator it walks past, instead of only taking one it happens to touch, and uses a defibrillator it is carrying on any dead survivor - player, bot or soldier. A follower prefers a first aid kit when nobody is dead and a defibrillator when somebody is, falling back to the other only when its first choice is nowhere to be found, and trades a carried first aid kit for a defibrillator when there is a body to revive. Optional shopping is cancelled by a fight, while mandatory ammo and weapon resupply continues through visible infected; rescuing a downed or pinned survivor still takes priority. Errands never apply to a soldier holding a post. A follower that gets separated from you and stops making progress with nothing to fight - shut out by a saferoom door, stuck on geometry - is brought to your side after 8 seconds. A soldier holding a post that sees a survivor pinned now commits to that attacker until the pin ends and lets its own aim do the work, instead of re-deciding several times a second and firing nothing, and shoots through a wall of common infected to reach that attacker rather than giving up on the rescue and shoots that attacker straight through any commons standing in the firing lane. A soldier that has its weapon taken away by another addon - the drop-on-immobilization mods that disarm a survivor whenever a Special Infected pins them - is handed a pistol immediately so it is never left standing unarmed in a T-pose, and takes its own weapon back off the ground once it is on its feet again, or is issued a fresh one carrying the same ammunition when the dropped one is out of reach. An ordinary E-key follower instead keeps the pistol and goes and finds a weapon of its own class - any rifle, any sniper, any shotgun, an M60 or a Grenade Launcher - taking it off the floor or out of a weapon spawner and keeping it for good, and a Rifle Class follower will settle for an SMG until a real rifle is within reach. A temporary help! reinforcement keeps formation and, once released, reclaims its issued primary or receives the same issued weapon again if it is unavailable. A follower now stays on the survivor team for the whole finale escape - it keeps its name, its outline and its native AI, and it boards the rescue vehicle with you instead of going quiet the moment the vehicle is announced; only the soldiers holding a post are taken off the boarding roster early, and only on a map whose boarding volume this addon cannot identify. Say the words all defend in chat and every soldier following you takes up its own firing position covering the ground around YOU - 1000 units of it by default, or say all defend 500 for a tighter perimeter. Each position is picked for what it can actually see of that area, with a preference for high ground and for a corner to stand in rather than the open, so the squad spreads out over rooftops, balconies and cover instead of stacking on one spot; it works on any map, using the map's own navigation mesh where the engine exposes it and a traced ring search where it does not. A soldier's own name followed by defend sends that one soldier the same way. Orders reach only the soldiers currently following you, so a soldier holding a post stays where it was put; !cforderall lifts that and lets every order - named or all - reach every soldier on the map, turning all defend into a relief column of the whole force converging on you. It is server-wide, saved from the last toggle, and it is currently " + ( cf_soldier_spawner.order_all_soldiers ? "ON" : "OFF" ) + ". Type help! in chat to call reinforcements - a dead player cannot call, and the refusal costs no cooldown; your survivor shouts it out loud in their own voice - a squad that was not on the map uses the nearest valid hidden approaches within " + cf_soldier_spawner.help_spawn_radius.tointeger() + " units, scans the complete radius until the requested squad is filled, rejects active damage volumes and approaches without a survivor-team route to the caller, avoids appearing beside a Tank the real team cannot see, and falls in with you, following and fighting as survivor bots do without the addon forcing map doors open. If the original caller dies or disconnects, the squad transfers to another living human survivor, otherwise a living survivor bot; it returns if the caller revives, and withdraws immediately if no ordinary survivor remains alive. The squad helps for 60 seconds from the moment the first of them reaches you and they all leave together, turning immortal, breaking off, and moves off to find cover you cannot see, and is gone the moment it is genuinely out of your sight. It keeps moving while firing at infected and shoving close bodies out of its path on the walk out. They never break formation to collect a first aid kit, a defibrillator or an unrelated map weapon the way an ordinary follower does, while recovery of their own issued primary after immobilization remains enabled, so nothing they were sent to help with leaves with them. They cannot be taken with E, take no orders, and never travel to the next chapter; soldiers already on the map are never touched by the call. Hold time and the 90 second cooldown are editable in ems/finale_soldier/settings.txt, and the cooldown is counted from the moment the squad breaks off rather than from the call, so it never runs while the squad is still with you. A soldier walking to any ordered position keeps running while aiming and firing at infected within 500 units, and shoves close bodies out of its path, so go and defend orders do not leave it standing stale inside a crowd. A reinforcement called in with help! that runs out of health dies outright instead of going down, so nobody leaves their post and no survivor bot crosses the map to pick up a squad that was leaving anyway. Every other soldier - manual, AutoSpawn, FinaleSpawn, posted or following - goes down and can be picked up as before unless you turn on !cfnorevive, which makes them die on the spot too; their bodies are still left behind and can still be defibrillated. It is server-wide, saved from the last toggle, and it is currently " + ( cf_soldier_spawner.no_revive_mode ? "ON" : "OFF" ) + ". Soldier appearance comes from a separately installed Model Pack - enable exactly one in the Add-ons list." );
