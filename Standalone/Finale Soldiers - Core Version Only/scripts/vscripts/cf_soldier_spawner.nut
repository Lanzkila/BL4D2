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
// Chat commands: !cfrifle, !cfsniper, !cfmg, !cfshotgun, !cfremove, !cfammo, !cfmortal, !cfdebug off/on, !cfwelcome
// !cfremove only clears these manually spawned soldiers - AutoSpawn's own
// soldiers (cf_autospawn.nut) are removed separately with !cfmarkremove.
// Console functions include CFSpawnRifle(), CFRemoveSoldiers(), CFToggleUnlimitedAmmo(), CFToggleMortalSoldiers(), and CFSetDebugLogs().
//
//-----------------------------------------------------
// This file is the CONTROLLER. Behavior lives in cf_soldier/.
//-----------------------------------------------------
// All 163 functions sit on the ::cf_soldier_spawner root-table object, exactly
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

	direct_hidden_survivors = [],

	direct_hidden_data = {},

	floor_offset = 4,

	// How much vertical clearance above a floor point counts as "enough to
	// stand" - see NeedsCrouchAt. Comfortably below a normal standing hull
	// and comfortably above a duck hull; not empirically tuned against this
	// specific engine's exact hull heights, a starting point.
	standing_clearance_required = 68,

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

	progression_vehicle_ready = false,

	progression_finale_near_distance = 650,

	progression_use_grace = 1.5,

	progression_trigger_grace = 0.75,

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

	// How far in front of the player a soldier can be and still be a follow
	// candidate. Short on purpose - E is shared with real interactions.
	follow_use_range = 120,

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
IncludeScript( "cf_soldier/movement" );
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
// The slot ceiling is a property of the server, not the map, so a map
// change must not make the addon forget it and go back to filling every
// player slot with soldiers until it re-learns the hard way.
cf_soldier_spawner.slot_ceiling = savedSettings.slot_ceiling;
cf_soldier_spawner.slot_ceiling_source = savedSettings.slot_ceiling_source;
cf_soldier_spawner.slot_reserve_override = savedSettings.slot_reserve;

cf_soldier_spawner.LogBanner( "soldier", "Finale Soldiers Core 3.0.4 stable loaded: spawned soldiers use direct positional custom WAV voices for spawn, idle, contact, pain, death, and revival; native survivor scenes remain muted and normal survivors remain voiced. Multiplayer chat/menu commands are restricted to the local server host and configured Admin System admins; dedicated servers without Admin System deny player-issued commands while server-console CF* functions remain available. Hard return-to-post teleports wait until a thrown or falling soldier has landed and remained standing for 0.75 seconds, and mortal distance protection yields while airborne so real fall damage still applies before protection can resume after landing; spawn model conversion stays hidden, native sidearms are removed without drops, and soldier weapons disappear on death. Mortal soldiers ignore cross-floor Tanks, dodge only very close or short-range approaching same-ground Tanks, and fire real weapons while moving before returning to post. Stationary Rifle, Marksman, Shotgun, and Special Class bots fight infected. Unlimited ammo is " + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "ON" : "OFF" ) + " (saved from last toggle); use !cfammo to toggle. Mortal mode is " + ( cf_soldier_spawner.mortal_mode ? "ON" : "OFF" ) + " (saved from last toggle; soldiers are " + ( cf_soldier_spawner.mortal_mode ? "vulnerable" : "invulnerable" ) + "); use !cfmortal to toggle. Debug logs are " + ( cf_soldier_spawner.debug_enabled ? "ON" : "OFF" ) + " (saved); use !cfdebug on/off. Manual spawn: !cfrifle, !cfsniper, !cfmg, !cfshotgun, !cfremove. Aim at a soldier and press E to make it follow you - a follower is handed to native survivor AI, travels with you to the next map at the health it ended the last one on, and keeps the round alive while it can still revive you; !cffollowstop sends them all back to holding position. Soldiers take laser sights from a nearby upgrade box. A follower glows blue like a survivor bot wherever the game allows teammate outlines (never on Expert or Realism). Soldier appearance comes from a separately installed Model Pack - enable exactly one in the Add-ons list." );


