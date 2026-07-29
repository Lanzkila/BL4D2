//-----------------------------------------------------
// Cold Front Soldier Spawner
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
	pending_spawns = [],
	setup_queue = {},
	spawn_snapshots = {},
	spawn_count = 0,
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
		]
	},
	// Debug-tagged console tracing is hidden by default and persisted in
	// settings.txt. Normal information, warnings, banners, and chat output do
	// not pass through this gate. Use !cfdebug on/off to change it.
	debug_enabled = false,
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

	// Picks the weapon a newly spawned soldier of this type will carry for
	// its whole life (until death/revival - see RecordDeadSoldier/
	// SpawnManualDefibReplacement/RestoreDefibrillatedSoldier, which all
	// thread the ORIGINAL roll back through instead of calling this again).
	// Every class has a "weapons" pool as of v1.2.8; the config.weapon
	// fallback below is now unreachable in practice, kept only as a defensive
	// no-op for a config that somehow lacks a pool.
	function PickWeaponForType( soldierType, config )
	{
		if ( "weapons" in config && config.weapons.len() > 0 )
			return config.weapons[ RandomInt( 0, config.weapons.len() - 1 ) ];
		return config.weapon;
	},

	// Per-weapon clip/reserve, falling back to the class's own flat
	// clip/reserve fields (mg's path) if the weapon isn't in WEAPON_AMMO.
	function GetAmmoForWeapon( weaponName, config )
	{
		if ( weaponName != null && weaponName in cf_soldier_spawner.WEAPON_AMMO )
			return cf_soldier_spawner.WEAPON_AMMO[ weaponName ];
		return {
			clip = ( "clip" in config ) ? config.clip : 30,
			reserve = ( "reserve" in config ) ? config.reserve : 0
		};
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
	],

	function PickSoldierDisplayName()
	{
		local pool = cf_soldier_spawner.soldier_display_names;
		local used = {};

		foreach ( soldier in cf_soldier_spawner.spawned )
		{
			if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
				continue;
			local scope = soldier.GetScriptScope();
			if ( "cf_soldier_display_name" in scope )
				used[ scope["cf_soldier_display_name"] ] <- true;
		}

		// Also avoid a corpse that's still lying around waiting on a
		// possible revival - a fresh spawn claiming its name would collide
		// the moment that corpse comes back.
		foreach ( key, saved in cf_soldier_spawner.dead_soldiers )
		{
			if ( "display_name" in saved )
				used[ saved.display_name ] <- true;
		}

		local candidates = [];
		foreach ( name in pool )
		{
			if ( !( name in used ) )
				candidates.append( name );
		}

		if ( candidates.len() > 0 )
			return candidates[ RandomInt( 0, candidates.len() - 1 ) ];

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] PickSoldierDisplayName: every name in the pool is already in use - falling back to a random pick, a duplicate is possible this time." );
		return pool[ RandomInt( 0, pool.len() - 1 ) ];
	},

	// Source's TextMsg user message (what ClientPrint sends) has a hard
	// 255-byte cap - anything longer is silently refused for the client
	// ("DLL_MessageEnd: Refusing to send user message TextMsg...N bytes...")
	// while printl()'s own console line still shows fine, since that's a
	// completely separate, always-successful path. That mismatch made two
	// real chat messages (the full !cfhelp command list, and the Mortal
	// Soldiers ON confirmation once it grew a second sentence) silently
	// vanish for players despite the server log showing them working
	// correctly. Split any message that could exceed the limit into
	// multiple whole-word chunks instead of relying on every message
	// string staying under budget forever.
	function SplitMessageForChat( message, maxLen )
	{
		if ( message.len() <= maxLen )
			return [ message ];

		local chunks = [];
		local current = "";
		foreach ( word in split( message, " " ) )
		{
			local candidate = ( current == "" ) ? word : ( current + " " + word );
			if ( candidate.len() > maxLen && current != "" )
			{
				chunks.append( current );
				current = word;
			}
			else
				current = candidate;
		}
		if ( current != "" )
			chunks.append( current );

		return chunks;
	},

	// Single gate for every console line explicitly tagged DEBUG,
	// ADMINDEBUG, GROUNDDEBUG, DEFIBDEBUG, DEBUGNEARBY, etc. Calls retain
	// their original message and timing; only emission is conditional.
	function DebugLog( message )
	{
		if ( cf_soldier_spawner.debug_enabled )
			printl( message );
	},

	// CancelCurrentScene does not reliably terminate a pickup response once
	// Source has instantiated it. Resolve only scripted scenes whose m_hOwner
	// is this validated soldier, then send their Cancel input so Source runs
	// CancelPlayback and clears the active speech event. Direct soldier WAVs
	// use ambient_generic and can never match this scan.
	//
	// This covers speech that Source routes through the scene system. It does
	// NOT cover the native fall scream - see StopNativeSoldierFallSounds, which
	// exists precisely because that one never creates a scene at all.
	function StopNativeSoldierScenes( player )
	{
		if ( player == null || !player.IsValid() || !IsPlayerABot( player )
			|| !player.ValidateScriptScope()
			|| !( "cf_soldier_bot" in player.GetScriptScope() ) )
			return 0;

		local stopped = 0;
		local scene = null;
		while ( ( scene = Entities.FindByClassname( scene, "instanced_scripted_scene" ) ) != null )
		{
			local owner = null;
			try
			{
				owner = NetProps.GetPropEntity( scene, "m_hOwner" );
			}
			catch ( error )
			{
				continue;
			}
			if ( owner != player )
				continue;

			DoEntFire( "!self", "Cancel", "", 0, null, scene );
			stopped++;
		}
		return stopped;
	},

	// Silences the native survivor fall scream on one soldier.
	//
	// Established by live trace 2026-07-28: during an entire long fall the
	// engine had ZERO instanced_scripted_scene entities in existence (owned=0
	// acted=0 other=0 for every tick of the drop), while the scream was clearly
	// audible. The scream is therefore not speech routed through the scene
	// system - it is a plain soundscript emitted straight onto the player, so
	// neither CancelCurrentScene nor StopNativeSoldierScenes can ever reach it.
	//
	// The names below are the survivor fall entries from the game's own
	// scripts/game_sounds_*.txt (all four L4D1 voices plus the L4D2 ledge-hang
	// variants and the generic Player.Fall), each "channel CHAN_VOICE,
	// soundlevel SNDLVL_85dB". StopSoundOn is the engine's own "Stop named
	// sound on Entity" script function; aiming it at the soldier entity keeps
	// this strictly soldier-scoped, so a real survivor screaming on the same
	// drop is untouched.
	//
	// Which voice a soldier screams with is not knowable up front (a soldier is
	// spawned as character 4 and then flipped to the blank character 8), so the
	// whole survivor set is swept rather than guessing one name.
	function StopNativeSoldierFallSounds( soldier, scope, now )
	{
		if ( !cf_soldier_spawner.native_fall_stop_supported )
			return false;
		if ( ( "cf_soldier_fall_mute_next" in scope ) && now < scope["cf_soldier_fall_mute_next"] )
			return false;

		// Sweep on every single tick for the opening moment of a fall (that is
		// when the scream actually starts and the only place latency can be
		// heard), then fall back to the cheaper interval for the rest of the
		// descent. cf_soldier_airborne_since is stamped by FallMuteThink.
		local bursting = ( "cf_soldier_airborne_since" in scope )
			&& scope["cf_soldier_airborne_since"] > 0.0
			&& ( now - scope["cf_soldier_airborne_since"] )
				<= cf_soldier_spawner.fall_mute_burst_window;
		scope.rawset( "cf_soldier_fall_mute_next",
			now + ( bursting ? 0.0 : cf_soldier_spawner.fall_mute_interval ) );

		foreach ( soundName in cf_soldier_spawner.native_fall_sounds )
		{
			try
			{
				StopSoundOn( soundName, soldier );
			}
			catch ( error )
			{
				// Older/limited VScript builds may not expose StopSoundOn.
				// Give up permanently instead of throwing every tick of every
				// fall - an unhandled error here would kill the guard think and
				// leave the soldier following the survivors around.
				cf_soldier_spawner.native_fall_stop_supported = false;
				printl( "[CF Finale Soldiers] StopSoundOn unavailable - the native fall"
					+ " scream cannot be muted in this build. Error: " + error );
				return false;
			}
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][FALLDEBUG] swept "
			+ cf_soldier_spawner.native_fall_sounds.len() + " native fall sounds on entIndex="
			+ soldier.GetEntityIndex() );
		return true;
	},

	// Keep voice handling soldier-scoped. These entities are real survivor
	// bots underneath their models, so muting globally would also silence the
	// actual survivor cast.
	function MaintainSoldierVoiceState( player )
	{
		if ( player == null || !player.IsValid() || !IsPlayerABot( player )
			|| !player.ValidateScriptScope() )
			return;

		local scope = player.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			return;

		// Direct WAV playback uses ambient_generic, so scene cancellation
		// cannot stop a custom soldier line. Only a future VCD mode opts out.
		if ( cf_soldier_spawner.voice_mode != "custom_vcd" )
		{
			DoEntFire( "!self", "CancelCurrentScene", "", 0, null, player );
			cf_soldier_spawner.StopNativeSoldierScenes( player );
		}
	},

	// Pickup concepts can start between guard-think ticks. Cancel immediately
	// on the pickup event, then twice more across the short response-start
	// window. Each retry resolves the userid again and revalidates the
	// cf_soldier_bot scope marker, so normal survivors are never touched.
	function CancelNativeSoldierSceneByUserId( userid )
	{
		local player = GetPlayerFromUserID( userid );
		cf_soldier_spawner.MaintainSoldierVoiceState( player );
	},

	function SuppressNativeSoldierPickupVoice( userid )
	{
		cf_soldier_spawner.CancelNativeSoldierSceneByUserId( userid );
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.CancelNativeSoldierSceneByUserId(" + userid + ")", 0.05 );
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.CancelNativeSoldierSceneByUserId(" + userid + ")", 0.20 );
	},
	function IsDirectSoldierVoiceEnabled()
	{
		return cf_soldier_spawner.voice_mode == "direct"
			&& ( "SpawnEntityFromTable" in getroottable() );
	},

	function ScheduleNextSoldierIdle( scope, now = null )
	{
		if ( now == null )
			now = Time();
		// Finale soldiers are mid-extraction, so they nag on a much tighter
		// cycle than a soldier idling at a normal guard post.
		local isFinaleSoldier = ( "cf_soldier_source" in scope )
			&& scope["cf_soldier_source"] == "finale";
		local minWait = isFinaleSoldier
			? cf_soldier_spawner.voice_finale_idle_min : cf_soldier_spawner.voice_idle_min;
		local maxWait = isFinaleSoldier
			? cf_soldier_spawner.voice_finale_idle_max : cf_soldier_spawner.voice_idle_max;
		scope.rawset( "cf_soldier_voice_next_idle", now
			+ minWait + RandomFloat( 0.0, maxWait - minWait ) );
	},

	function StopDirectSoldierVoice( soldier, scope )
	{
		if ( "cf_soldier_voice_ambient" in scope )
		{
			local ambient = scope["cf_soldier_voice_ambient"];
			if ( ambient != null && ambient.IsValid() )
			{
				DoEntFire( "!self", "StopSound", "", 0, null, ambient );
				DoEntFire( "!self", "Kill", "", 0.01, null, ambient );
			}
		}
		scope.rawset( "cf_soldier_voice_ambient", null );
		scope.rawset( "cf_soldier_voice_current_file", "" );
		scope.rawset( "cf_soldier_voice_busy_until", 0.0 );
	},

	function InitializeSoldierVoiceState( soldier, scope )
	{
		// A native defib can reuse the same entity and scope while its death
		// line is still active. Stop that line before installing fresh state.
		cf_soldier_spawner.StopDirectSoldierVoice( soldier, scope );
		scope.rawset( "cf_soldier_voice_ambient", null );
		scope.rawset( "cf_soldier_voice_current_file", "" );
		scope.rawset( "cf_soldier_voice_busy_until", 0.0 );
		scope.rawset( "cf_soldier_voice_had_visible_threats", false );
		scope.rawset( "cf_soldier_voice_pain_ready", 0.0 );
		cf_soldier_spawner.ScheduleNextSoldierIdle( scope );
	},

	// Plays a raw positional WAV from the soldier entity. priority lets a
	// pain/death/revive line replace that SAME soldier's lower-priority line,
	// while the squad-wide owner check still prevents cross-soldier overlap.
	function PlaySoldierVoice( soldier, category, priority = false )
	{
		if ( !cf_soldier_spawner.IsDirectSoldierVoiceEnabled()
			|| soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier )
			|| !soldier.ValidateScriptScope() || !( category in cf_soldier_spawner.voice_files ) )
			return false;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			return false;

		local entries = cf_soldier_spawner.voice_files[ category ];
		if ( entries.len() <= 0 )
			return false;

		local now = Time();
		local entityIndex = soldier.GetEntityIndex();
		local ownsGlobalLine = cf_soldier_spawner.voice_global_owner == entityIndex;
		if ( now < cf_soldier_spawner.voice_global_ready && !( priority && ownsGlobalLine ) )
			return false;
		if ( ( "cf_soldier_voice_busy_until" in scope )
			&& now < scope["cf_soldier_voice_busy_until"] && !priority )
			return false;

		if ( priority )
			cf_soldier_spawner.StopDirectSoldierVoice( soldier, scope );

		local pick = RandomInt( 0, entries.len() - 1 );
		local lastKey = "cf_soldier_voice_last_" + category;
		if ( entries.len() > 1 && ( lastKey in scope ) && scope[ lastKey ] == pick )
			pick = ( pick + RandomInt( 1, entries.len() - 1 ) ) % entries.len();

		local entry = entries[ pick ];
		local ambientVolume = ( cf_soldier_spawner.voice_volume * 10.0 ).tointeger();
		local ambientRadius = ( category == "finale" )
			? cf_soldier_spawner.voice_finale_radius
			: ( category == "fall" )
				? cf_soldier_spawner.voice_fall_radius
				: cf_soldier_spawner.voice_radius;
		local ambient = SpawnEntityFromTable( "ambient_generic", {
			message = entry.file,
			health = ambientVolume,
			SourceEntityName = soldier.GetName(),
			pitch = 100,
			pitchstart = 100,
			radius = ambientRadius,
			spawnflags = "32",
			origin = soldier.GetOrigin().ToKVString()
		} );
		if ( ambient == null || !ambient.IsValid() )
			return false;

		scope.rawset( lastKey, pick );
		scope.rawset( "cf_soldier_voice_ambient", ambient );
		scope.rawset( "cf_soldier_voice_current_file", entry.file );
		scope.rawset( "cf_soldier_voice_busy_until", now + entry.duration );
		cf_soldier_spawner.voice_global_owner = entityIndex;
		cf_soldier_spawner.voice_global_ready = now + entry.duration
			+ cf_soldier_spawner.voice_squad_gap;
		DoEntFire( "!self", "PlaySound", "", 0, null, ambient );
		DoEntFire( "!self", "Kill", "", entry.duration + 0.2, null, ambient );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][VOICEDEBUG] " + category
			+ " -> " + entry.file + " on entIndex=" + entityIndex );
		return true;
	},

	function UpdateSoldierVoiceThink( soldier, scope, now, atPost, isPinned, hazardThreat )
	{
		if ( !cf_soldier_spawner.IsDirectSoldierVoiceEnabled()
			|| soldier.IsDead() || soldier.IsDying() )
			return;

		local hasVisibleThreats = NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) != 0;
		local hadVisibleThreats = ( "cf_soldier_voice_had_visible_threats" in scope )
			&& scope["cf_soldier_voice_had_visible_threats"];
		scope.rawset( "cf_soldier_voice_had_visible_threats", hasVisibleThreats );
		if ( hasVisibleThreats && !hadVisibleThreats && !soldier.IsIncapacitated() )
			cf_soldier_spawner.PlaySoldierVoice( soldier, "contact" );

		if ( !( "cf_soldier_voice_next_idle" in scope ) )
			cf_soldier_spawner.ScheduleNextSoldierIdle( scope, now );
		if ( now < scope["cf_soldier_voice_next_idle"] )
			return;

		// Always advance the timer when it expires. A soldier that spent the
		// whole interval fighting should not blurt an idle line the instant the
		// last infected disappears.
		cf_soldier_spawner.ScheduleNextSoldierIdle( scope, now );
		if ( atPost && !hasVisibleThreats && !soldier.IsIncapacitated()
			&& !isPinned && hazardThreat == null )
		{
			// Finale rescue soldiers never fall back to generic idle chatter -
			// their whole reason for being there is the extraction, so the quiet
			// slot keeps urging the survivors toward the vehicle instead.
			local isFinaleSoldier = ( "cf_soldier_source" in scope )
				&& scope["cf_soldier_source"] == "finale";
			cf_soldier_spawner.PlaySoldierVoice( soldier, isFinaleSoldier ? "finale" : "idle" );
		}
	},

	function SetDebugLogs( enabled )
	{
		cf_soldier_spawner.debug_enabled = enabled;
		cf_soldier_spawner.SaveSettings();
		cf_soldier_spawner.Print( enabled
			? "Debug console logs: ON. Debug-tagged lines will be shown."
			: "Debug console logs: OFF. Debug-tagged lines are hidden; normal information still displays." );
	},

	function ShowDebugLogStatus()
	{
		cf_soldier_spawner.Print( "Debug console logs are "
			+ ( cf_soldier_spawner.debug_enabled ? "ON" : "OFF" )
			+ ". Use !cfdebug on or !cfdebug off." );
	},

	function ToggleDebugLogs()
	{
		cf_soldier_spawner.SetDebugLogs( !cf_soldier_spawner.debug_enabled );
	},

	function Print( message )
	{
		// 220 leaves headroom under the 255-byte cap for the "[CF Finale
		// Soldiers] " prefix (~23 bytes) ClientPrint adds to every chunk.
		local chunks = cf_soldier_spawner.SplitMessageForChat( message, 220 );

		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( player.IsSurvivor() && !IsPlayerABot( player ) )
			{
				foreach ( chunk in chunks )
					ClientPrint( player, 3, "\x04[CF Finale Soldiers]\x01 " + chunk );
			}
		}

		printl( "[CF Finale Soldiers] " + message );
	},

	function PrivatePrint( player, message )
	{
		if ( player == null || IsPlayerABot( player ) )
			return;

		ClientPrint( player, 3, "\x04[CF Finale Soldiers]\x01 " + message );
	},

	// Player-slot accounting for the spawn-failure messages. A soldier is a
	// real survivor bot, so it occupies one of the server's maxplayers
	// connected-player slots - that, not this addon, is what caps how many
	// can exist at once (see the same cap documented on the defib-replacement
	// path). maxplayers itself isn't readable from VScript, so the messages
	// report what IS knowable (slots currently in use) rather than guessing
	// a total.
	function CountPlayerSlotsInUse()
	{
		local result = { total = 0, soldiers = 0 };

		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( player == null || !player.IsValid() )
				continue;

			result.total++;
			if ( cf_soldier_spawner.IsSpawnedSoldier( player ) )
				result.soldiers++;
		}

		return result;
	},

	// Multiplayer command gate. The listen-server host always passes without
	// requiring another addon. If Admin System is mounted, its configured admins
	// pass too. A dedicated server with no Admin System has no local host, so
	// player-issued commands fail closed; server-console CF* functions still work.
	function HasCommandAccess( player )
	{
		if ( player == null || IsPlayerABot( player ) )
			return false;

		if ( Director.IsSinglePlayerGame() )
			return true;

		local host = GetListenServerHost();
		if ( host != null && host == player )
			return true;

		if ( "AdminSystem" in getroottable() && "IsAdmin" in AdminSystem )
		{
			try
			{
				// AdminSystem.IsAdmin prints its own private denial message.
				return AdminSystem.IsAdmin( player );
			}
			catch ( error )
			{
				printl( "[CF Finale Soldiers] Admin System access check failed closed: " + error );
			}
		}

		cf_soldier_spawner.PrivatePrint(
			player,
			"Only the local server host or a configured Admin System admin can use Finale Soldiers commands."
		);
		return false;
	},

	function IsSpawnerChatCommand( text )
	{
		switch ( text )
		{
		case "!cfrifle":
		case "/cfrifle":
		case "!cfsniper":
		case "/cfsniper":
		case "!cfmg":
		case "/cfmg":
		case "!cfshotgun":
		case "/cfshotgun":
		case "!cfremove":
		case "/cfremove":
		case "!cfammo":
		case "/cfammo":
		case "!cfmortal":
		case "/cfmortal":
		case "!cfdebug":
		case "/cfdebug":
		case "!cfdebug on":
		case "/cfdebug on":
		case "!cfdebug show":
		case "/cfdebug show":
		case "!cfdebug off":
		case "/cfdebug off":
		case "!cfdebug hide":
		case "/cfdebug hide":
		case "!cfwelcome":
		case "/cfwelcome":
		case "!cfdebugnearby":
		case "/cfdebugnearby":
			return true;
		}

		return false;
	},

	// Logs a load banner ("Finale Soldiers loaded...", "AutoSpawn loaded...")
	// straight to the dedicated server console every script load, and caches
	// the text for on-demand chat replay (see ShowWelcomeMessage). Unlike
	// Print()'s ClientPrint loop, printl() doesn't need a connected survivor
	// to exist yet, so - unlike the old chat-announce path this replaced -
	// there's no cold-start race to wait out here: it can log immediately,
	// every time, no retry loop needed.
	function LogBanner( key, message )
	{
		cf_soldier_spawner.banner_messages[ key ] <- message;
		printl( "[CF Finale Soldiers] " + message );
	},

	// !cfwelcome (chat): reprints the cached banner text on demand, same as
	// !cfhelp reprints the command list. Chat never gets the banner
	// automatically - only when a player asks for it.
	function ShowWelcomeMessage()
	{
		foreach ( key, message in cf_soldier_spawner.banner_messages )
			cf_soldier_spawner.Print( message );
	},

	function SetAmmoMode( mode )
	{
		if ( mode == "unlimited" )
		{
			cf_soldier_spawner.ammo_mode = "unlimited";
			cf_soldier_spawner.SaveSettings();
			cf_soldier_spawner.Print( "Unlimited ammo: ON. Soldiers won't run dry." );
			return;
		}

		cf_soldier_spawner.ammo_mode = "remove_on_empty";
		cf_soldier_spawner.SaveSettings();
		cf_soldier_spawner.Print( "Unlimited ammo: OFF. Soldiers disappear once out of ammo." );
	},

	function ToggleAmmoMode()
	{
		if ( cf_soldier_spawner.ammo_mode == "unlimited" )
			cf_soldier_spawner.SetAmmoMode( "remove_on_empty" );
		else
			cf_soldier_spawner.SetAmmoMode( "unlimited" );
	},

	// Flips every eligible LIVE soldier's vulnerability to match a new
	// !cfmortal toggle state, in place - not just future spawns (which
	// already always read the live cf_soldier_spawner.mortal_mode value at
	// spawn time). Only sets the per-soldier scope flag; CFSoldierGuardThink
	// already re-asserts m_iTeamNum from that same flag every 0.25s (its
	// existing knockback/pin recovery mechanism), so the actual team change
	// follows automatically within one guard tick - no netprop write needed
	// here.
	//
	// Skips a soldier that is currently IsIncapacitated(): converting an
	// incapped mortal (team 2) soldier back to immortal team 4 would strand
	// it permanently incapped AND permanently invulnerable - nothing in this
	// addon has ever had to revive/recover an incapped team-4 bot, because
	// team 4 was never damageable before mortal mode existed, so no such
	// recovery path exists.
	//
	// A skipped soldier isn't just left alone, though - its scope's
	// cf_soldier_mortal_pending is set to the target mode it owes. Guard-
	// think (CFSoldierGuardThink, same 0.25s per-soldier tick that already
	// self-corrects team from cf_soldier_mortal) checks that pending value
	// every tick and applies it the instant the soldier is no longer
	// incapacitated (revived or dies), so it catches up to the LAST toggle
	// issued while it was down automatically, rather than only resyncing
	// whenever the next unrelated toggle happens to reach it. Toggling
	// repeatedly while still down just overwrites the pending target each
	// time - only the value at the moment it resolves matters, same as
	// how a soldier still mid-spawn already always uses the live setting.
	//
	// Two-pass scan (tracked spawned[] + orphan entity-scope fallback) -
	// same pattern every other sweep in this addon uses, for the identical
	// reason: a restart re-executes the scripts and wipes spawned[], but
	// real engine-level player entities survive untouched.
	function ApplyMortalModeToLiveSoldiers( enabled )
	{
		local appliedCount = 0;
		local skippedIncapCount = 0;

		local ApplyToSoldier = function( soldier )
		{
			if ( !IsPlayerABot( soldier ) || soldier.IsDead() )
				return false;

			if ( soldier.IsIncapacitated() )
			{
				if ( soldier.ValidateScriptScope() )
				{
					local scope = soldier.GetScriptScope();
					scope["cf_soldier_mortal_pending"] <- enabled;
				}
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ApplyMortalModeToLiveSoldiers: soldier entIndex=" + soldier.GetEntityIndex() + " is incapacitated - deferring to " + enabled + " once it's revived or dies." );
				return null;
			}

			if ( soldier.ValidateScriptScope() )
			{
				local scope = soldier.GetScriptScope();

				// Turning mortal fully OFF always wins outright, and clears
				// any stale distance-suspend flag - there's no "resume"
				// left to auto-apply once the user explicitly wants this
				// soldier immortal, regardless of distance.
				if ( !enabled )
				{
					scope["cf_soldier_mortal"] <- false;
					if ( "cf_soldier_distance_suspended" in scope )
						delete scope["cf_soldier_distance_suspended"];
				}
				else
				{
					// Turning mortal back ON used to force
					// cf_soldier_mortal true unconditionally here,
					// completely ignoring mortal_distance_suspend/_resume -
					// live-reported bug: a soldier already distance-
					// suspended (far from the real team, team 4) went
					// straight back to vulnerable team 2 on a plain
					// !cfmortal off/on cycle, even while still just as far
					// away. Re-check distance right here instead of
					// trusting the enable flag blindly: if still beyond
					// mortal_distance_suspend, stay immortal/team 4 and
					// mark it distance-suspended so CFSoldierGuardThink's
					// own resume check picks it up automatically once
					// actually back in range - exactly like an untouched
					// auto-suspend would behave.
					local nearestSqr = cf_soldier_spawner.NearestRealSurvivorDistanceSqr( soldier );
					local suspendSqr = cf_soldier_spawner.mortal_distance_suspend * cf_soldier_spawner.mortal_distance_suspend;
					if ( nearestSqr != null && nearestSqr > suspendSqr )
					{
						scope["cf_soldier_mortal"] <- false;
						scope["cf_soldier_distance_suspended"] <- true;
					}
					else
					{
						scope["cf_soldier_mortal"] <- true;
						if ( "cf_soldier_distance_suspended" in scope )
							scope["cf_soldier_distance_suspended"] <- false;
					}
				}

				if ( "cf_soldier_mortal_pending" in scope )
					delete scope["cf_soldier_mortal_pending"];
			}
			return true;
		}

		foreach ( soldier in cf_soldier_spawner.spawned )
		{
			if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
				continue;

			local result = ApplyToSoldier( soldier );
			if ( result == true )
				appliedCount++;
			else if ( result == null )
				skippedIncapCount++;
		}

		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
				continue;
			if ( !( "cf_soldier_bot" in player.GetScriptScope() ) )
				continue;
			if ( cf_soldier_spawner.spawned.find( player ) != null )
				continue;

			local result = ApplyToSoldier( player );
			if ( result == true )
				appliedCount++;
			else if ( result == null )
				skippedIncapCount++;
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ApplyMortalModeToLiveSoldiers( " + enabled + " ): applied to " + appliedCount + ", skipped " + skippedIncapCount + " incapacitated." );
	},

	// Same ems/finale_soldier/ folder cf_autospawn.nut already uses for its
	// own persisted state (campaign_config.txt) - one shared plain-text file
	// for all global toggles (mortal mode, unlimited ammo, debug logs), plain
	// "key=value" lines. Global (not per-map): both are player preferences,
	// not per-campaign FinaleSpawn/AutoSpawn settings.
	function SettingsPath()
	{
		return "finale_soldier/settings.txt";
	},

	// Reads persisted toggles so they survive a map change/restart, which
	// re-executes this whole script and would otherwise reset them
	// back to their hardcoded defaults (mortal off, ammo unlimited). A
	// missing/malformed individual key falls back to that field's existing
	// default. Missing file entirely (fresh install, never toggled) gets
	// eagerly seeded with those same defaults right here - same
	// write-on-first-read trick cf_autospawn.nut's LoadCampaignConfig()
	// already uses for campaign_config.txt - so settings.txt (with its
	// explanatory "//" comment) exists on disk from the very first addon
	// load, not only after the first real toggle.
	function LoadSettings()
	{
		local result = { mortal = false, ammo = "unlimited", debug = false };
		local contents = FileToString( cf_soldier_spawner.SettingsPath() );
		if ( contents == null )
		{
			cf_soldier_spawner.mortal_mode = result.mortal;
			cf_soldier_spawner.ammo_mode = result.ammo;
			cf_soldier_spawner.debug_enabled = result.debug;
			cf_soldier_spawner.SaveSettings();
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] No settings.txt found - seeded default (mortal off, unlimited ammo on) to ems/finale_soldier/settings.txt." );
			return result;
		}

		foreach ( rawLine in split( contents, "\n" ) )
		{
			local line = rawLine.tolower();
			if ( line.len() < 2 || line.slice( 0, 2 ) == "//" )
				continue;

			local parts = split( line, "=" );
			if ( parts.len() < 2 )
				continue;

			local key = parts[0];
			local value = parts[1];

			if ( key == "mortal" )
				result.mortal = ( value == "on" );
			else if ( key == "unlimitedammo" )
				result.ammo = ( value == "on" ) ? "unlimited" : "remove_on_empty";
			else if ( key == "debuglogs" )
				result.debug = ( value == "on" );
		}

		return result;
	},

	// Writes all current settings every time any one changes - simpler
	// and safer than a read-modify-write on a 2-key file, and both values
	// already live on this same table. The unlimitedammo line is preceded by
	// a "//" comment explaining what "off" actually does in-game (a soldier
	// disappearing, not just running dry) - not obvious from the key name
	// alone to someone hand-editing the file. LoadSettings() already skips
	// any line starting with "//", matching the comment convention every
	// other .cfg/.txt file in this addon already uses (see cf_autospawn.nut's
	// ParseLine).
	function SaveSettings()
	{
		local text = "mortal=" + ( cf_soldier_spawner.mortal_mode ? "on" : "off" ) + "\n";
		text += "// unlimitedammo off means a soldier disappears once its ammo is depleted, instead of staying disarmed\n";
		text += "unlimitedammo=" + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "on" : "off" ) + "\n";
		text += "// debuglogs controls only lines explicitly tagged DEBUG; normal information remains visible\n";
		text += "debuglogs=" + ( cf_soldier_spawner.debug_enabled ? "on" : "off" ) + "\n";
		StringToFile( cf_soldier_spawner.SettingsPath(), text );
	},

	function SetMortalMode( enabled )
	{
		cf_soldier_spawner.mortal_mode = enabled;
		cf_soldier_spawner.ApplyMortalModeToLiveSoldiers( enabled );
		cf_soldier_spawner.SaveSettings();
		if ( enabled )
			cf_soldier_spawner.Print( "Mortal soldiers: ON. Soldiers can now be damaged and killed by infected." );
		else
			cf_soldier_spawner.Print( "Mortal soldiers: OFF. Soldiers are invulnerable again." );
	},

	function ToggleMortalMode()
	{
		cf_soldier_spawner.SetMortalMode( !cf_soldier_spawner.mortal_mode );
	},

	function NormalizeType( soldierType )
	{
		if ( soldierType == null )
			return "rifle";

		local normalized = soldierType.tolower();
		if ( normalized == "marksman" || normalized == "sniper" )
			return "sniper";
		if ( normalized == "machinegunner" || normalized == "gunner" || normalized == "m60" || normalized == "mg" )
			return "mg";
		if ( normalized == "shotgun" || normalized == "shotgunner" )
			return "shotgun";
		return "rifle";
	},

	// Unlike NormalizeType (which defaults anything unrecognized to rifle, for
	// callers that only ever pass a known-good literal), this rejects typed
	// chat input that isn't actually one of the three soldier types/aliases -
	// used by !cfmark/!cfmarkfinale so e.g. "!cfmark asdf" doesn't silently
	// save a rifle mark.
	function IsValidTypeToken( soldierType )
	{
		if ( soldierType == null )
			return false;

		local normalized = soldierType.tolower();
		return normalized == "rifle"
			|| normalized == "sniper" || normalized == "marksman"
			|| normalized == "mg" || normalized == "machinegunner" || normalized == "gunner" || normalized == "m60"
			|| normalized == "shotgun" || normalized == "shotgunner";
	},

	function GetSpawnOwner()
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
	},

	function IsSpawnedSoldier( player )
	{
		if ( player == null || !player.IsValid() )
			return false;

		if ( !IsPlayerABot( player ) )
			return false;

		if ( cf_soldier_spawner.spawned.find( player ) != null )
			return true;

		if ( player.ValidateScriptScope() )
		{
			local scope = player.GetScriptScope();
			if ( "cf_soldier_bot" in scope )
				return true;
		}

		return false;
	},

	function CaptureSurvivorState()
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
	},

	function RestorePreSpawnPlayer( userid, spawnData, player )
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
	},

	function RestoreAccidentallyTeleportedSurvivors( spawnData )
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
	},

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
	function NeedsCrouchAt( origin )
	{
		local clearanceTrace =
		{
			start = origin + Vector( 0, 0, 4 ),
			end = origin + Vector( 0, 0, cf_soldier_spawner.standing_clearance_required ),
			mask = 16387
		};
		TraceLine( clearanceTrace );

		return ( "fraction" in clearanceTrace ) && clearanceTrace.fraction < 1.0;
	},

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
	function SnapDefibRevivalToGround( origin )
	{
		// Range history: 56 -> 200 -> 512 units, each widened after live-test
		// evidence showed the previous range wasn't enough (console.log
		// SLIDEDEBUG captures, 2026-07-23 - one real revival was observed
		// ~95 units above true ground, 56 units only partially corrected
		// it). Settled on 512 to exactly match GetForwardSpawnOrigin's own
		// downward trace range below - that function verifies a fresh,
		// unconfirmed spawn point (owner position + 120 units forward) the
		// exact same way, and has never been reported as landing on a wrong
		// surface for a normal admin spawn. This starts from an
		// ALREADY-REAL revival position (not a guessed one), so matching
		// that already-proven range here carries no more risk than it
		// already carries there - it's the same trace this codebase
		// already trusts, just applied to a second spawn scenario.
		local groundTrace =
		{
			start = origin + Vector( 0, 0, 8 ),
			end = origin - Vector( 0, 0, 512 ),
			mask = 16387
		};
		TraceLine( groundTrace );

		if ( "pos" in groundTrace )
			return groundTrace.pos + Vector( 0, 0, cf_soldier_spawner.floor_offset );

		return origin;
	},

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
	function TraceStoppedOnSomething( trace )
	{
		if ( ( "hit" in trace ) && trace.hit )
			return true;

		return ( "fraction" in trace ) && trace.fraction < 1.0;
	},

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
	function GroundSpawnPoint( point, searchDown, headroom = 96 )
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
	},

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
	function GetForwardSpawnOrigin( owner )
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
	},

	function PreparePassingStyleSpawn()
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
	},

	function ResetPassingSurvivorCharacters()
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
	},

	function TrackTemporarySurvivorCharacter( player, replacementCharacter )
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
	},

	function GetAdminStagingTransform( owner )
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
	},

	function DebugLogAdminSpawnState( tag )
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
	},

	function PrepareAdminStyleExtraBotSpawn()
	{
		cf_soldier_spawner.l4d1_behavior = Convars.GetFloat( "sb_l4d1_survivor_behavior" ).tointeger();
		Convars.SetValue( "sb_l4d1_survivor_behavior", 0 );

		cf_soldier_spawner.DebugLogAdminSpawnState( "1_prepare_entry" );

		cf_soldier_spawner.admin_borrowed_bot = null;
		cf_soldier_spawner.admin_spawn_safe = false;

		local survivorSet = Director.GetSurvivorSet();
		if ( survivorSet == 1 )
		{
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
								NetProps.SetPropInt( player, "m_survivorCharacter", 4 );
								humanVacated = true;
								cf_soldier_spawner.character4_expected_holder = player.GetPlayerUserId();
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

				// Every remaining outcome of this block is established safe: a
				// real char4 holder vacated (proven for months), the human
				// vacated onto character 4 (proven hands-safe), a bot
				// transiently borrowed (crash-safe, cosmetic snap accepted), or
				// nobody at all on character 0 (a momentary gap, confirmed safe
				// by the very first test of the day). No remaining case in this
				// block should refuse to fire.
				cf_soldier_spawner.admin_spawn_safe = true;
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
	},

	function MarkExtraBotSpawned()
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
	},

	function ResetTemporarySurvivorCharacters()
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
	},

	function ExpireSpawn( id )
	{
		for ( local i = 0; i < cf_soldier_spawner.pending_spawns.len(); i++ )
		{
			if ( cf_soldier_spawner.pending_spawns[i].id == id )
			{
				cf_soldier_spawner.pending_spawns.remove( i );
				if ( cf_soldier_spawner.spawn_extra_count > 0 )
					cf_soldier_spawner.spawn_extra_count--;
				cf_soldier_spawner.allow_npc_spawn = ( cf_soldier_spawner.pending_spawns.len() > 0 );
				local key = id.tostring();
				if ( key in cf_soldier_spawner.spawn_snapshots )
					delete cf_soldier_spawner.spawn_snapshots[ key ];
				cf_soldier_spawner.ResetTemporarySurvivorCharacters();
				cf_soldier_spawner.ResetPassingSurvivorCharacters();
				cf_soldier_spawner.spawn_busy = false;
				// Live-reported 2026-07-27: the old wording ("Could not create an
				// independent extra soldier bot. No survivor was converted.")
				// described internals and read like a crash, when the real cause
				// is almost always the server's maxplayers slot cap - the engine
				// simply had no free player slot, so no player_spawn ever came
				// back inside the 2.0s window armed at the bottom of the spawn
				// path. Say that instead.
				local slots = cf_soldier_spawner.CountPlayerSlotsInUse();
				cf_soldier_spawner.Print( "Soldier not created - no free player slot ("
					+ slots.total + " in use, " + slots.soldiers + " soldier(s)). Each soldier uses one slot,"
					+ " so the server's maxplayers caps the total." );
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ExpireSpawn: id=" + id
					+ " timed out after 2.0s with no confirming player_spawn - slots in use=" + slots.total
					+ ", soldiers=" + slots.soldiers + ". Rolled back, nothing converted." );
				return;
			}
		}
	},

	function IsValidEnemyTarget( target )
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
	},

	function GetSafeEntityProp( entity, propName )
	{
		try
		{
			return NetProps.GetPropEntity( entity, propName );
		}
		catch ( error )
		{
			return null;
		}
	},

	function GetPinnedAttacker( survivor )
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
	},

	function GetTargetAimPoints( target )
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
	},

	function TraceVisibleAimPoint( observer, target, aimPoint )
	{
		local trace =
		{
			start = observer.EyePosition(),
			end = aimPoint,
			mask = 1174421507, // TRACE_MASK_SHOT
			ignore = observer
		};

		if ( !TraceLine( trace ) )
			return null;

		if ( !( "hit" in trace ) || !trace.hit )
			return aimPoint;

		// The previous combat build treated every hit as an obstruction. A
		// correct shot trace normally hits the target itself, which is visible.
		if ( ( "enthit" in trace ) && trace.enthit == target )
			return ( "pos" in trace ) ? trace.pos : aimPoint;

		if ( ( "fraction" in trace ) && trace.fraction >= 0.995 )
			return aimPoint;

		return null;
	},

	function GetVisibleAimPoint( observer, target )
	{
		if ( observer == null || !observer.IsValid() || !cf_soldier_spawner.IsValidEnemyTarget( target ) )
			return null;

		local points = cf_soldier_spawner.GetTargetAimPoints( target );
		foreach ( point in points )
		{
			local visiblePoint = cf_soldier_spawner.TraceVisibleAimPoint( observer, target, point );
			if ( visiblePoint != null )
				return visiblePoint;
		}

		return null;
	},

	function IsTargetVisible( observer, target )
	{
		return cf_soldier_spawner.GetVisibleAimPoint( observer, target ) != null;
	},
	// Returns the closest live entity for a real hazard classname. Dynamic
	// Molotov/gascan fire uses inferno, while active Spitter pools use
	// insect_swarm. Spatial detection fixes the old IsOnFire/FL_ONFIRE dead end:
	// the soldier can react before (or without) being marked as burning. An
	// optional vertical limit prevents a floor below from counting as nearby.
	function FindNearestHazardEntity( origin, classname, radius, maxVerticalDelta = null )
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
	},

	// A Tank merely existing somewhere nearby is not enough. Treat it as
	// chasing this soldier when it is visible and either already in immediate
	// punch pressure or moving substantially toward this soldier. Once acquired,
	// retain that state briefly so tiny velocity/direction changes do not make
	// the guard think alternate between Tank combat and return-to-post orders.
	function FindChasingTank( soldier, scope, now )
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
	},

	// Returns one currently actionable threat. Only logically-mortal soldiers
	// need self-preservation; normal team-4 soldiers cannot be harmed or chased.
	function EvaluateHazardThreat( soldier, scope )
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
	},

	// Builds a ground-verified short escape path. Try the direct away vector
	// first, then fan around obstacles instead of sending a bot into a wall or
	// blindly over a ledge. Event-only fallbacks sidestep according to entity
	// parity so a whole squad does not stack on one point.
	function GetHazardDodgeDestination( soldier, sourceOrigin, distance )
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
	},

	function ReleaseTankMoveFire( soldier, scope )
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
	},

	// Press the real weapon input during a Tank dodge only when native AI already
	// has its eyes close to the visible Tank. This preserves real muzzle flash,
	// ammo, reload, and weapon cadence without manually snapping aim left/right.
	function FireTankWeaponWhileMoving( soldier, target, scope )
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
	},

	function CancelHazardCommands( soldier, scope )
	{
		cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );
		local hadMove = ( "cf_soldier_hazard_move_active" in scope ) && scope.cf_soldier_hazard_move_active;
		if ( hadMove )
			CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

		scope.cf_soldier_hazard_move_active <- false;
		scope.cf_soldier_hazard_move_until <- 0.0;
		scope.cf_soldier_hazard_destination <- null;
	},

	// Returns true while hazard behavior owns this tick. Environmental danger
	// gets one short hop and then a neutral hold until it clears. A chasing Tank
	// gets the same brief dodge; native survivor AI still owns target selection
	// and aim, while real attack input is held only during that short Tank MOVE.
	// This avoids the competing aim commands that caused left/right whipping.
	// Once false is returned, normal
	// return-to-post logic resumes with the return latch still set.
	function HandleHazardBehavior( soldier, scope, threat, now )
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
	},

	function AddNearestCandidate( candidates, target, distanceSqr, limit = 16 )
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
	},

	function FindFirstVisibleCandidate( observer, candidates )
	{
		foreach ( candidate in candidates )
		{
			if ( cf_soldier_spawner.IsTargetVisible( observer, candidate.entity ) )
				return candidate.entity;
		}

		return null;
	},

	function FindVisiblePinnedThreat( observer, maxRange = 5000 )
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

		return cf_soldier_spawner.FindFirstVisibleCandidate( observer, candidates );
	},

	function NormalizeAngleDelta( angle )
	{
		while ( angle > 180.0 )
			angle -= 360.0;
		while ( angle < -180.0 )
			angle += 360.0;
		return angle;
	},

	function AimSoldierAtTarget( soldier, target, urgent = false, aimPoint = null )
	{
		if ( soldier == null || !soldier.IsValid() || !cf_soldier_spawner.IsValidEnemyTarget( target ) )
			return;

		if ( aimPoint == null )
			aimPoint = cf_soldier_spawner.GetVisibleAimPoint( soldier, target );
		if ( aimPoint == null )
			return;

		local direction = aimPoint - soldier.EyePosition();
		if ( direction.LengthSqr() < 1.0 )
			return;

		local flatLength = sqrt( direction.x * direction.x + direction.y * direction.y );
		local desiredPitch = -atan2( direction.z, flatLength ) * 57.2957795;
		local desiredYaw = atan2( direction.y, direction.x ) * 57.2957795;
		local currentAngles = soldier.EyeAngles();
		local maxStep = urgent ? 180.0 : 90.0;
		local pitchDelta = cf_soldier_spawner.NormalizeAngleDelta( desiredPitch - currentAngles.x );
		local yawDelta = cf_soldier_spawner.NormalizeAngleDelta( desiredYaw - currentAngles.y );

		if ( pitchDelta > maxStep ) pitchDelta = maxStep;
		else if ( pitchDelta < -maxStep ) pitchDelta = -maxStep;
		if ( yawDelta > maxStep ) yawDelta = maxStep;
		else if ( yawDelta < -maxStep ) yawDelta = -maxStep;

		soldier.SnapEyeAngles( QAngle( currentAngles.x + pitchDelta, currentAngles.y + yawDelta, 0 ) );
	},

	function IsWeaponReloading( soldier, weapon )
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
	},

	function GetTargetDamageScale( target, urgent )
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
	},

	function FireExpertAssist( soldier, target, config, scope, aimPoint, urgent )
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
	},

	// v1.2.8: takes the resolved weapon classname directly (the specific
	// weapon THIS soldier instance was given) instead of re-deriving it from
	// config.weapon, which no longer exists on pooled classes. Ammo comes
	// from GetAmmoForWeapon (per-weapon), not config.clip/config.reserve.
	function PrepareWeapon( player, weaponName, config )
	{
		local weapon = player.GetActiveWeapon();
		if ( weapon == null || !weapon.IsValid() )
			return;

		local ammo = cf_soldier_spawner.GetAmmoForWeapon( weaponName, config );
		NetProps.SetPropInt( weapon, "m_iClip1", ammo.clip );

		local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
		if ( ammoType >= 0 )
			NetProps.SetPropIntArray( player, "m_iAmmo", ammo.reserve, ammoType );

		// Keep the exact entity handle as well as its classname. On death the
		// engine may already have detached the weapon from m_hMyWeapons by the
		// time player_death reaches VScript, but this handle still identifies
		// only the weapon that belonged to this soldier.
		if ( player.ValidateScriptScope() )
			player.GetScriptScope().rawset( "cf_soldier_weapon_entity", weapon );
	},

	// Destroy inventory entities in place instead of calling DropItem first.
	// DropItem creates a world pickup during native survivor conversion, which
	// is the source of the loose pistols seen whenever soldiers are spawned.
	function DestroySoldierInventoryWeapons( player )
	{
		if ( player == null || !player.IsValid() )
			return;

		if ( player.ValidateScriptScope() )
		{
			local scope = player.GetScriptScope();
			if ( "cf_soldier_weapon_entity" in scope )
			{
				local trackedWeapon = scope["cf_soldier_weapon_entity"];
				if ( trackedWeapon != null && trackedWeapon.IsValid() )
					trackedWeapon.Kill();
				delete scope["cf_soldier_weapon_entity"];
			}
		}

		for ( local slot = 0; slot < 5; slot++ )
		{
			local heldWeapon = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
			if ( heldWeapon != null && heldWeapon.IsValid() )
				heldWeapon.Kill();
		}
	},

	// player_death is global, so keep the destructive path behind the same
	// bot-and-soldier identity boundary used everywhere else. Never scan by
	// proximity or classname: that could remove a real survivor's deliberately
	// dropped weapon or a normal map pickup near the corpse.
	function DestroyDeadSoldierWeapons( player )
	{
		if ( player == null || !player.IsValid() || !IsPlayerABot( player )
			|| !player.ValidateScriptScope() )
			return;

		local scope = player.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			return;

		cf_soldier_spawner.DestroySoldierInventoryWeapons( player );
	},

	// The defibrillator can return the bot with a normal survivor weapon (or
	// no primary weapon at all). Clear every survivor inventory slot before
	// restoring the one weapon belonging to this soldier instance; otherwise
	// GiveItem can fail because the rebuilt survivor already occupies slot 0.
	function RestoreSoldierWeapon( player, weaponName, config )
	{
		cf_soldier_spawner.DestroySoldierInventoryWeapons( player );
		player.GiveItem( weaponName );
		cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
	},


	function FindSoldierWeapon( player, weaponName )
	{
		local activeWeapon = player.GetActiveWeapon();
		if ( activeWeapon != null && activeWeapon.IsValid() && activeWeapon.GetClassname() == weaponName )
			return activeWeapon;

		for ( local slot = 0; slot < 5; slot++ )
		{
			local heldWeapon = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
			if ( heldWeapon != null && heldWeapon.IsValid() && heldWeapon.GetClassname() == weaponName )
				return heldWeapon;
		}

		return null;
	},

	function QueueRemoveDepletedSoldier( soldier )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			return;

		local scope = soldier.GetScriptScope();
		if ( ( "cf_soldier_removing" in scope ) && scope["cf_soldier_removing"] )
			return;

		scope["cf_soldier_removing"] = true;
		local entityIndex = soldier.GetEntityIndex();
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.RemoveDepletedSoldier(" + entityIndex + ")", 0.01 );
	},

	function RemoveDepletedSoldier( entityIndex )
	{
		for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
		{
			local soldier = cf_soldier_spawner.spawned[i];
			if ( soldier == null || !soldier.IsValid() )
			{
				cf_soldier_spawner.spawned.remove( i );
				continue;
			}

			if ( soldier.GetEntityIndex() != entityIndex )
				continue;

			cf_soldier_spawner.CleanupSoldier( soldier );
			cf_soldier_spawner.spawned.remove( i );
			cf_soldier_spawner.Print( "A soldier ran out of ammunition and was removed." );
			return;
		}
	},

	function HandleSoldierAmmo( player, scope )
	{
		if ( !( "cf_soldier_type" in scope ) )
			return true;

		local soldierType = scope["cf_soldier_type"];
		if ( !( soldierType in cf_soldier_spawner.soldier_configs ) )
			return true;

		local config = cf_soldier_spawner.soldier_configs[ soldierType ];
		// v1.2.8: the per-instance rolled weapon (see PickWeaponForType).
		local weaponName = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : cf_soldier_spawner.PickWeaponForType( soldierType, config );
		local weapon = cf_soldier_spawner.FindSoldierWeapon( player, weaponName );
		if ( weapon == null || !weapon.IsValid() )
		{
			// Keyed off the literal weapon classname (not soldierType=="mg")
			// since v1.2.8 - Special Class can now hold a grenade launcher
			// instead of the M60, which doesn't have this quirk.
			if ( cf_soldier_spawner.ammo_mode == "unlimited" && weaponName == "weapon_rifle_m60" )
			{
				// The M60 is discarded by L4D2 when empty because it cannot reload
				// from reserve ammo. Give this MG soldier a fresh M60 instead.
				player.GiveItem( weaponName );
				cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
				scope["cf_soldier_missing_weapon_ticks"] = 0;
				return true;
			}

			if ( cf_soldier_spawner.ammo_mode == "remove_on_empty" )
			{
				scope["cf_soldier_missing_weapon_ticks"] = scope["cf_soldier_missing_weapon_ticks"] + 1;
				if ( scope["cf_soldier_missing_weapon_ticks"] >= 5 )
				{
					cf_soldier_spawner.QueueRemoveDepletedSoldier( player );
					return false;
				}
			}
			return true;
		}

		scope["cf_soldier_missing_weapon_ticks"] = 0;
		local clipAmmo = NetProps.GetPropInt( weapon, "m_iClip1" );
		local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
		local reserveAmmo = 0;
		if ( ammoType >= 0 )
			reserveAmmo = NetProps.GetPropIntArray( player, "m_iAmmo", ammoType );

		if ( cf_soldier_spawner.ammo_mode == "unlimited" )
		{
			local ammo = cf_soldier_spawner.GetAmmoForWeapon( weaponName, config );
			local reserveTarget = ammo.reserve;
			if ( reserveTarget < ammo.clip )
				reserveTarget = ammo.clip * 4;

			if ( ammoType >= 0 && reserveAmmo < reserveTarget )
				NetProps.SetPropIntArray( player, "m_iAmmo", reserveTarget, ammoType );

			// L4D2's M60 cannot perform a normal reserve-ammo reload. Once its
			// clip is depleted, replace only that MG soldier's M60 with a fresh one.
			if ( weaponName == "weapon_rifle_m60" && clipAmmo <= 0 )
			{
				weapon.Kill();
				player.GiveItem( weaponName );
				cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
			}

			return true;
		}

		if ( cf_soldier_spawner.ammo_mode == "remove_on_empty" && clipAmmo <= 0 && reserveAmmo <= 0 )
		{
			cf_soldier_spawner.QueueRemoveDepletedSoldier( player );
			return false;
		}

		return true;
	},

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
	function ClearReviveLinks( soldier )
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
	},

	// Returns true only after the soldier has remained in a real standing state
	// continuously for the configured settle window. This gates hard teleports,
	// not ordinary BOT_CMD_MOVE walk-back: an airborne soldier is still allowed
	// to fall naturally and, once landed, can walk home exactly as before.
	function UpdateReturnTeleportReadiness( soldier, scope, now, isPinned )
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
	},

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
	function MakeStationary( player, postOrigin = null, patientStallTimeout = false, deferThink = false )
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
			if ( !onGround )
				cf_soldier_spawner.StopNativeSoldierFallSounds( self, this, now );

			local atPost = ( "cf_soldier_hold_origin" in this )
				&& ( ( self.GetOrigin() - this.cf_soldier_hold_origin ).LengthSqr()
					<= ( cf_soldier_spawner.displacement_tolerance * cf_soldier_spawner.displacement_tolerance ) );
			cf_soldier_spawner.UpdateSoldierVoiceThink( self, this, now, atPost, isPinned, hazardThreat );
			local canTeleportHome = cf_soldier_spawner.UpdateReturnTeleportReadiness( self, this, now, isPinned );
			local desiredMoveType = ( onGround && atPost && !isPinned && !hazardNeedsMovement ) ? 0 : 2;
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
			if ( ( "cf_soldier_mortal" in this ) && this.cf_soldier_mortal && !self.IsIncapacitated()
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
			// Core v2.9.6: distance suspension may prevent native bot catch-up
			// only while the soldier is grounded and settled. If a protected
			// soldier is punched, flung, or falls, restore its saved mortal state
			// before impact so team 4 cannot swallow legitimate fall damage. Once
			// it lands and passes the same 0.75-second standing gate used by hard
			// return teleports, distance protection can resume automatically.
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
	},

	// The overhead survivor label is driven by survivor-character presentation,
	// independently of whether the player model itself is drawable. Clear that
	// identity during the same bot-only conversion window as EF_NODRAW. Keep the
	// current team untouched: team transitions can initialize unwanted survivor
	// AI behavior, and are not needed to remove the Bill/Francis/Zoey/Louis label.
	function SuppressSpawnedBotNameplate( player, spawnData )
	{
		if ( player == null || !player.IsValid() || !IsPlayerABot( player ) || spawnData == null )
			return;
		if ( !player.ValidateScriptScope() )
			return;

		local scope = player.GetScriptScope();
		if ( "cf_soldier_spawn_previous_character" in scope )
			return;

		scope.rawset( "cf_soldier_spawn_previous_character",
			NetProps.GetPropInt( player, "m_survivorCharacter" ) );
		scope.rawset( "cf_soldier_spawn_previous_glow",
			NetProps.GetPropInt( player, "m_bSurvivorGlowEnabled" ) );
		NetProps.SetPropInt( player, "m_survivorCharacter", 8 );
		NetProps.SetPropInt( player, "m_bSurvivorGlowEnabled", 0 );
	},

	// Core v2.9.5 / standalone v1.3.2 stable: info_l4d1_survivor_spawn creates a stock
	// Bill/Francis/Zoey/Louis bot before SetupSoldier can apply the soldier
	// model, name, weapon, team, and position. Hide only that newly confirmed
	// BOT during the existing ~0.1-second setup window so clients never render
	// the conversion identity. EF_NODRAW is intentionally short-lived here on
	// a brand-new entity; it is not the old multi-second defib-animation hiding
	// technique that discarded useful interpolation history.
	function ConcealSpawnedBot( player, spawnData )
	{
		if ( player == null || !player.IsValid() || !IsPlayerABot( player ) || spawnData == null )
			return;
		if ( !player.ValidateScriptScope() )
			return;

		local EF_NODRAW = 32;
		local effects = NetProps.GetPropInt( player, "m_fEffects" );
		local scope = player.GetScriptScope();
		scope.rawset( "cf_soldier_spawn_conceal_id", spawnData.id );
		scope.rawset( "cf_soldier_spawn_added_nodraw", ( effects & EF_NODRAW ) == 0 );
		cf_soldier_spawner.SuppressSpawnedBotNameplate( player, spawnData );
		if ( ( effects & EF_NODRAW ) == 0 )
			NetProps.SetPropInt( player, "m_fEffects", effects | EF_NODRAW );

		// Setup normally reveals at ~0.1s. This independent guard makes an
		// interrupted queue/setup self-healing instead of leaving an invisible
		// survivor entity behind indefinitely.
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.RevealSpawnedBotByUserId(" + player.GetPlayerUserId()
			+ "," + spawnData.id + ")", 0.5 );
	},

	function RevealSpawnedBot( player, spawnId = null, restorePresentation = false )
	{
		if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
			return;

		local scope = player.GetScriptScope();
		if ( !( "cf_soldier_spawn_conceal_id" in scope ) )
			return;
		if ( spawnId != null && scope["cf_soldier_spawn_conceal_id"] != spawnId )
			return;

		// Normal setup has already finalized character 8/glow 0, so it only
		// clears the saved values. Failure paths opt in to restoring the native
		// survivor presentation before making the entity visible again.
		if ( restorePresentation )
		{
			if ( "cf_soldier_spawn_previous_character" in scope )
				NetProps.SetPropInt( player, "m_survivorCharacter", scope["cf_soldier_spawn_previous_character"] );
			if ( "cf_soldier_spawn_previous_glow" in scope )
				NetProps.SetPropInt( player, "m_bSurvivorGlowEnabled", scope["cf_soldier_spawn_previous_glow"] );
		}

		if ( ( "cf_soldier_spawn_added_nodraw" in scope )
			&& scope["cf_soldier_spawn_added_nodraw"] )
		{
			local EF_NODRAW = 32;
			local effects = NetProps.GetPropInt( player, "m_fEffects" );
			NetProps.SetPropInt( player, "m_fEffects", effects & ~EF_NODRAW );
		}

		delete scope["cf_soldier_spawn_conceal_id"];
		if ( "cf_soldier_spawn_added_nodraw" in scope )
			delete scope["cf_soldier_spawn_added_nodraw"];
		if ( "cf_soldier_spawn_previous_character" in scope )
			delete scope["cf_soldier_spawn_previous_character"];
		if ( "cf_soldier_spawn_previous_glow" in scope )
			delete scope["cf_soldier_spawn_previous_glow"];
	},

	function RevealSpawnedBotByUserId( userid, spawnId )
	{
		cf_soldier_spawner.RevealSpawnedBot( GetPlayerFromUserID( userid ), spawnId, true );
	},

	function SetupQueuedSoldier( userid )
	{
		local key = userid.tostring();
		if ( !( key in cf_soldier_spawner.setup_queue ) )
		{
			cf_soldier_spawner.spawn_busy = false;
			return;
		}

		local spawnData = cf_soldier_spawner.setup_queue[ key ];
		delete cf_soldier_spawner.setup_queue[ key ];
		cf_soldier_spawner.SetupSoldier( userid, spawnData );
	},

	function SetupSoldier( userid, spawnData )
	{
		local player = GetPlayerFromUserID( userid );
		if ( player == null || !player.IsValid() || !player.IsSurvivor() )
		{
			if ( player != null && player.IsValid() )
				cf_soldier_spawner.RevealSpawnedBot( player, spawnData.id, true );
			local failedKey = spawnData.id.tostring();
			if ( failedKey in cf_soldier_spawner.spawn_snapshots )
				delete cf_soldier_spawner.spawn_snapshots[ failedKey ];
			cf_soldier_spawner.spawn_busy = false;
			return;
		}

		// Absolute safety boundary: only a true bot may receive soldier team,
		// weapon, movement, or think-function changes. If L4D1 reused a human
		// survivor entity, restore it and cancel this spawn instead.
		if ( !IsPlayerABot( player ) )
		{
			cf_soldier_spawner.RevealSpawnedBot( player, spawnData.id, true );
			cf_soldier_spawner.RestorePreSpawnPlayer( userid, spawnData, player );
			local humanGuardKey = spawnData.id.tostring();
			if ( humanGuardKey in cf_soldier_spawner.spawn_snapshots )
				delete cf_soldier_spawner.spawn_snapshots[ humanGuardKey ];
			cf_soldier_spawner.ResetTemporarySurvivorCharacters();
			cf_soldier_spawner.ResetPassingSurvivorCharacters();
			cf_soldier_spawner.spawn_busy = false;
			cf_soldier_spawner.Print( "Cancelled a soldier setup that targeted a real player." );
			return;
		}

		local soldierType = cf_soldier_spawner.NormalizeType( spawnData.soldier_type );
		local config = cf_soldier_spawner.soldier_configs[ soldierType ];

		// Mortal mode is read once, at spawn time, and cached on the soldier
		// itself (scope flag below) rather than re-read from the live global
		// setting every tick - so toggling !cfmortal mid-round only changes
		// soldiers spawned from this point on, never soldiers already standing.
		//
		// v1.2.7.1: FinaleSpawn squads honor the mortal toggle again (v1.2.7
		// forced them immortal). The boarding-roster deadlock that forced
		// v1.2.7's restriction is now handled by cf_autospawn's boarding
		// watch instead: mortal soldiers stay team 2 and damageable through
		// the whole boarding fight, and are converted to team 4 only once
		// every real survivor is inside the boarding trigger - see
		// ConvertLiveMortalSoldiers for the full design and its two
		// live-failed predecessors.
		local spawnSource = ( "source" in spawnData ) ? spawnData.source : "manual";
		local isMortal = cf_soldier_spawner.mortal_mode;
		local initialTeam = isMortal ? 2 : 4;
		NetProps.SetPropInt( player, "m_iTeamNum", initialTeam );
		NetProps.SetPropInt( player, "m_iInitialTeamNum", initialTeam );
		if ( spawnData.origin != null )
			player.SetOrigin( spawnData.origin );
		if ( spawnData.angles != null )
			player.SetAngles( spawnData.angles );

		NetProps.SetPropInt( player, "m_bSurvivorGlowEnabled", 0 );
		NetProps.SetPropInt( player, "m_survivorCharacter", 8 );
		local displayName = cf_soldier_spawner.PickSoldierDisplayName();
		SetFakeClientConVarValue( player, "name", displayName );
		// Mirror Mike's distinct response identity without borrowing any stock
		// survivor identity or voice bank.
		player.SetContext( "who", "CFSoldier", -1 );
		player.SetContext( "cfsoldier", "1", -1 );
		player.SetModel( config.model );
		player.__KeyValueFromString( "targetname", "cf_spawned_" + soldierType + "_" + spawnData.id );
		// v1.2.8: roll (or reuse, for a defib-revival replacement that must
		// keep its original weapon - see SpawnAtPosition's forcedWeapon param
		// and RecordDeadSoldier/SpawnManualDefibReplacement/
		// RestoreDefibrillatedSoldier) the specific weapon this instance
		// carries for its whole life.
		local pickedWeapon = ( ( "weapon" in spawnData ) && spawnData.weapon != null )
			? spawnData.weapon
			: cf_soldier_spawner.PickWeaponForType( soldierType, config );
		if ( player.ValidateScriptScope() )
		{
			local scope = player.GetScriptScope();
			scope["cf_soldier_bot"] <- true;
			scope["cf_soldier_mortal"] <- isMortal;
			scope["cf_soldier_type"] <- soldierType;
			scope["cf_soldier_source"] <- spawnSource;
			scope["cf_soldier_display_name"] <- displayName;
			scope["cf_soldier_weapon"] <- pickedWeapon;
			scope["cf_soldier_missing_weapon_ticks"] <- 0;
			scope["cf_soldier_removing"] <- false;
			scope["cf_soldier_next_assist_shot"] <- 0.0;
		}

		// Install the soldier-only response guard before GiveItem. Inventory
		// changes can trigger native survivor pickup speech immediately.
		cf_soldier_spawner.MaintainSoldierVoiceState( player );
		cf_soldier_spawner.DestroySoldierInventoryWeapons( player );
		player.GiveItem( pickedWeapon );
		cf_soldier_spawner.PrepareWeapon( player, pickedWeapon, config );
		local postOrigin = ( "postOrigin" in spawnData ) ? spawnData.postOrigin : null;
		local patientWalkIn = ( "patientWalkIn" in spawnData ) ? spawnData.patientWalkIn : false;
		local deferThink = ( "deferThink" in spawnData ) ? spawnData.deferThink : false;
		cf_soldier_spawner.MakeStationary( player, postOrigin, patientWalkIn, deferThink );

		// FinaleSpawn's vehicle-arrival crouch: some rescue vehicles (Blood
		// Harvest's farm truck) have low clearance that even real survivors
		// auto-crouch to fit under. Force the same duck posture for the
		// brief window the soldier stands at/near the vehicle - released
		// automatically once it reaches its real post, see
		// CFSoldierGuardThink's atPost branch. Only ever set alongside
		// postOrigin (the vehicle-arrival path); plain AutoSpawn/manual
		// spawns never set spawnData.crouch.
		if ( ( "crouch" in spawnData ) && spawnData.crouch && player.ValidateScriptScope() )
		{
			NetProps.SetPropInt( player, "m_afButtonForced",
				NetProps.GetPropInt( player, "m_afButtonForced" ) | cf_soldier_spawner.IN_DUCK );
			player.GetScriptScope().cf_soldier_forced_duck <- true;
		}

		if ( cf_soldier_spawner.spawned.find( player ) == null )
			cf_soldier_spawner.spawned.append( player );

		// The fall-scream sweep polls faster than any soldier's own guard think
		// can, so it needs its own entity - created on first spawn and shared by
		// every soldier from then on.
		cf_soldier_spawner.EnsureFallMuteThinker();

		// Run the same narrow guard once more after setup. This catches a delayed
		// engine relocation without changing normal survivor movement.
		cf_soldier_spawner.RestoreAccidentallyTeleportedSurvivors( spawnData );

		// Reveal only after the soldier model, identity, position, loadout, and
		// stationary guard are all ready. The stock survivor never contributes a
		// rendered frame during the native-to-soldier conversion.
		cf_soldier_spawner.RevealSpawnedBot( player, spawnData.id );
		if ( !( ( "suppressSpawnVoice" in spawnData ) && spawnData.suppressSpawnVoice ) )
		{
			// Finale rescue squads get the evac-urgency bank; the squad gap in
			// PlaySoldierVoice still keeps it to one speaker per arrival.
			local spawnVoice = ( ( "source" in spawnData ) && spawnData.source == "finale" )
				? "finale" : "spawn";
			cf_soldier_spawner.PlaySoldierVoice( player, spawnVoice );
		}

		local spawnKey = spawnData.id.tostring();
		if ( spawnKey in cf_soldier_spawner.spawn_snapshots )
			delete cf_soldier_spawner.spawn_snapshots[ spawnKey ];

		cf_soldier_spawner.spawn_busy = false;
		printl( "[CF Finale Soldiers] Spawned soldier bot: " + displayName + " (" + config.name + ")." );
	},

	// postOrigin: if given, the soldier physically spawns at origin/angles
	// (e.g. the finale rescue vehicle's boarding spot, or - v1.2.2 - a
	// manual-defib replacement's actual death location) but its real post is
	// postOrigin - it walks there via the existing walk-back-to-post state
	// machine (see MakeStationary). null (default, every non-FinaleSpawn,
	// non-defib-revival caller) means "spawn and hold right here," unchanged
	// from before.
	// crouch: forces a duck posture while at origin, released on arrival at
	// postOrigin - for a low-clearance vehicle spot (see GetVehicleAnchor).
	// patientWalkIn: which stall-teleport timeout the postOrigin walk uses -
	// see MakeStationary's own comment. false (default) keeps the vehicle-
	// arrival caller's existing short timeout; the manual-defib-replacement
	// path (v1.2.2) passes true for the same patient timeout the native
	// defib-revival path uses.
	// deferThink: see MakeStationary's own comment - true for the manual-
	// defib-replacement path (v1.2.2+defibdebug), so it doesn't start
	// walking from its raw spawn point before StartReplacementGetUp gets a
	// chance to hide and correct it.
	// forcedWeapon (v1.2.8): null (default) lets SetupSoldier roll a fresh
	// weapon from the type's pool. A defib-revival replacement passes the
	// original soldier's saved weapon here instead, so it keeps the SAME
	// weapon it originally rolled rather than re-rolling on every death -
	// see SpawnManualDefibReplacement.
	// suppressSpawnVoice: true only for a hidden manual-defib replacement;
	// FinishReplacementGetUp supplies its revive line after it is visible.
	function SpawnAtPosition( soldierType, origin, angles, owner = null, source = "manual", postOrigin = null, crouch = false, patientWalkIn = false, deferThink = false, forcedWeapon = null, suppressSpawnVoice = false )
	{
		if ( cf_soldier_spawner.spawn_busy )
		{
			cf_soldier_spawner.Print( "A soldier is already being created. Try again in a moment." );
			return;
		}

		if ( owner == null )
			owner = cf_soldier_spawner.GetSpawnOwner();

		local normalizedType = cf_soldier_spawner.NormalizeType( soldierType );
		local config = cf_soldier_spawner.soldier_configs[ normalizedType ];
		local spawnMethod = ( Director.GetSurvivorSet() == 1 ) ? "admin" : "passing";

		cf_soldier_spawner.spawn_count++;
		local spawnData =
		{
			id = cf_soldier_spawner.spawn_count,
			soldier_type = normalizedType,
			method = spawnMethod,
			character = config.character,
			origin = origin,
			angles = angles,
			source = source,
			postOrigin = postOrigin,
			crouch = crouch,
			patientWalkIn = patientWalkIn,
			deferThink = deferThink,
			weapon = forcedWeapon,
			suppressSpawnVoice = suppressSpawnVoice
		};

		cf_soldier_spawner.pending_spawns.append( spawnData );
		cf_soldier_spawner.pending_type = normalizedType;
		cf_soldier_spawner.pending_origin = spawnData.origin;
		cf_soldier_spawner.pending_angles = spawnData.angles;
		cf_soldier_spawner.spawn_extra_count++;
		cf_soldier_spawner.allow_npc_spawn = true;
		cf_soldier_spawner.spawn_busy = true;

		local spawnKey = spawnData.id.tostring();
		cf_soldier_spawner.spawn_snapshots[ spawnKey ] <- cf_soldier_spawner.CaptureSurvivorState();
		local spawnCharacter = config.character;
		local spawnerOrigin = spawnData.origin;
		local spawnerAngles = spawnData.angles;
		if ( spawnMethod == "admin" )
		{
			local staging = cf_soldier_spawner.GetAdminStagingTransform( owner );
			spawnerOrigin = staging.origin;
			spawnerAngles = staging.angles;
			cf_soldier_spawner.PrepareAdminStyleExtraBotSpawn();
			// If the character-0 fallback just borrowed a bot (0-3 roster, no
			// real character-4 holder to vacate - see that function's
			// admin_borrowed_bot comment), override the pre-computed staging
			// above with THAT bot's real position instead. The pre-computed
			// staging can land on the human (their only match for "character 0
			// or 4" at the moment it ran, before the borrow happened) - live-
			// confirmed 2026-07-20 as present in every failing test today. Left
			// untouched (null) for the classic vacate branch, which already
			// stages correctly via the call above.
			if ( cf_soldier_spawner.admin_borrowed_bot != null && cf_soldier_spawner.admin_borrowed_bot.IsValid() )
			{
				spawnerOrigin = cf_soldier_spawner.admin_borrowed_bot.GetOrigin();
				spawnerAngles = cf_soldier_spawner.admin_borrowed_bot.GetAngles();
			}
			spawnCharacter = 4;
		}
		else
		{
			cf_soldier_spawner.PreparePassingStyleSpawn();
		}

		// Live-confirmed 2026-07-20: firing SpawnSurvivor(4) with nobody
		// genuinely holding character 4 doesn't just fail quietly - it reaches
		// for the connected human directly and forcibly relocates/snaps them,
		// independent of m_survivorCharacter or where the spawner was staged
		// (three separate same-day attempts at fixing this via character-slot
		// or staging tricks all failed, the last one making it visibly worse -
		// a full teleport instead of a snap). PrepareAdminStyleExtraBotSpawn
		// sets admin_spawn_safe only when a real character-4 assignment exists
		// this round (a genuine vacate or a genuine bot borrow). Refuse to ever
		// create the spawner entity or fire the native call at all when that's
		// false, instead of letting it run and disturb the human - same
		// bookkeeping rollback as the "spawner failed to create" case below.
		if ( spawnMethod == "admin" && !cf_soldier_spawner.admin_spawn_safe )
		{
			cf_soldier_spawner.pending_spawns.remove( cf_soldier_spawner.pending_spawns.len() - 1 );
			cf_soldier_spawner.spawn_extra_count--;
			cf_soldier_spawner.allow_npc_spawn = ( cf_soldier_spawner.pending_spawns.len() > 0 );
			if ( spawnKey in cf_soldier_spawner.spawn_snapshots )
				delete cf_soldier_spawner.spawn_snapshots[ spawnKey ];
			cf_soldier_spawner.ResetTemporarySurvivorCharacters();
			cf_soldier_spawner.spawn_busy = false;
			// Distinct cause from the slot-cap timeout in ExpireSpawn, so it no
			// longer shares that message: here the spawn was refused up front
			// because no survivor character slot 4 was safely free this round,
			// and firing anyway would yank a real player around.
			cf_soldier_spawner.Print( "Soldier spawn skipped - survivor character slot 4 is busy right now."
				+ " Try again in a moment." );
			return;
		}

		local spawnName = "cf_soldier_spawner_" + spawnData.id;
		local spawner = SpawnEntityFromTable( "info_l4d1_survivor_spawn", {
			targetname = spawnName,
			character = spawnCharacter,
			origin = spawnerOrigin.ToKVString(),
			angles = spawnerAngles.ToKVString()
		} );

		if ( spawner == null || !spawner.IsValid() )
		{
			cf_soldier_spawner.pending_spawns.remove( cf_soldier_spawner.pending_spawns.len() - 1 );
			cf_soldier_spawner.spawn_extra_count--;
			cf_soldier_spawner.allow_npc_spawn = ( cf_soldier_spawner.pending_spawns.len() > 0 );
			if ( spawnKey in cf_soldier_spawner.spawn_snapshots )
				delete cf_soldier_spawner.spawn_snapshots[ spawnKey ];
			cf_soldier_spawner.ResetTemporarySurvivorCharacters();
			cf_soldier_spawner.ResetPassingSurvivorCharacters();
			cf_soldier_spawner.spawn_busy = false;
			cf_soldier_spawner.Print( "Soldier spawn failed - the map could not create the spawner entity,"
				+ " usually its entity limit." );
			return;
		}

		if ( spawnMethod == "admin" )
			cf_soldier_spawner.DebugLog( "[CF Soldier Spawner][ADMINDEBUG] 3_firing_spawnsurvivor requestedCharacter=" + spawnCharacter
				+ " spawnerOrigin=" + spawnerOrigin + " spawnerAngles=" + spawnerAngles );
		DoEntFire( "!self", "SpawnSurvivor", "", 0, null, spawner );
		DoEntFire( "!self", "Kill", "", 0.1, null, spawner );
		if ( spawnMethod == "admin" )
			EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.DebugLogAdminSpawnState(\"4_shortly_after_spawnsurvivor\")", 0.2 );
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ExpireSpawn(" + spawnData.id + ")", 2.0 );
	},

	// forcedWeapon (v1.2.8): null (default) rolls a random weapon from the
	// type's pool, same as before. A specific weapon classname spawns that
	// exact weapon instead - used by the textmenu's per-class weapon-choice
	// submenus (see cf_textmenu.nut's "spawnweapon" command).
	function SpawnFromOwner( owner, soldierType = "rifle", forcedWeapon = null )
	{
		if ( owner == null || !owner.IsSurvivor() || owner.IsDead() || owner.IsDying() )
		{
			cf_soldier_spawner.Print( "No living survivor found to spawn from." );
			return;
		}

		cf_soldier_spawner.SpawnAtPosition( soldierType, cf_soldier_spawner.GetForwardSpawnOrigin( owner ), owner.GetAngles(), owner, "manual", null, false, false, false, forcedWeapon );
	},

	function Spawn( soldierType = "rifle", forcedWeapon = null )
	{
		cf_soldier_spawner.SpawnFromOwner( cf_soldier_spawner.GetSpawnOwner(), soldierType, forcedWeapon );
	},

	function CleanupSoldier( soldier )
	{
		if ( soldier == null || !soldier.IsValid() )
			return;

		// A team-2 mortal soldier may have been taken over by a human. This is
		// the central cleanup safety boundary for every caller: never unlink,
		// move, rename, re-team, or kill a real player.
		if ( !IsPlayerABot( soldier ) )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CleanupSoldier refused a human-controlled entity." );
			return;
		}

		cf_soldier_spawner.DestroySoldierInventoryWeapons( soldier );

		// Defensive: a soldier can be force-removed (mark removal, ammo
		// depletion, round cleanup) while a real player happens to be mid
		// pull-up/revive on it - unlink both sides first so that player's
		// weapon-switch doesn't get stuck (see ClearReviveLinks).
		cf_soldier_spawner.ClearReviveLinks( soldier );

		// A live mortal soldier MUST be converted back to an immortal team-4
		// bot before the teleport-and-delayed-kill below. This reverses the
		// earlier "preserve a mortal soldier's team so its removal reads as
		// a genuine team-2 death" change, for two live-confirmed reasons:
		//
		// 1. (2026-07-18, crash) A team-2 soldier is damageable again, so
		//    the teleport to cleanup_origin (0,0,-10000) hurt and INCAPPED
		//    it as a real survivor during the 0.1s before the Kill fired -
		//    console.log showed every survivor bot reacting to it
		//    ("SURVIVORBOT ... will not help incap (Survivor,[0 0 -10000]):
		//    UNREACHABLE via NAV") - and then the Kill deleted a team-2
		//    survivor entity the engine was actively tracking. That's the
		//    same operation class that crashed the finale
		//    teleport-then-delete build. Repro: !cfmortal on -> !cfrifle ->
		//    !cfremove -> !cfrifle again -> crashes most attempts (timing-
		//    dependent, occasionally survives).
		//
		// 2. The team preservation never bought anything: the v1.2.7
		//    investigation live-tested BOTH variants (team-4 removal and
		//    preserved-team-2 scripted kill) and NEITHER resolves the finale
		//    roster - only a genuine infected-kill death or an alive team-4
		//    conversion does, and v1.2.7.1's boarding watch handles the
		//    finale case via conversion before any sweep can reach a live
		//    mortal soldier. So cleanup can always use the team-4 removal
		//    path every build since v1.2.x has proven safe.
		//
		// The scope flag is cleared too, so anything that inspects the
		// entity during its final 0.1s sees a plain immortal soldier.
		if ( soldier.ValidateScriptScope() )
		{
			local scope = soldier.GetScriptScope();
			cf_soldier_spawner.StopDirectSoldierVoice( soldier, scope );
			cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );
			if ( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] )
				scope["cf_soldier_mortal"] = false;
		}

		AddThinkToEnt( soldier, null );
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
		NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
		NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );
		NetProps.SetPropVector( soldier, "m_vecAbsVelocity", Vector() );
		soldier.SetVelocity( Vector( 0, 0, 0 ) );
		soldier.SetOrigin( cf_soldier_spawner.cleanup_origin );
		soldier.__KeyValueFromString( "targetname", "" );
		soldier.SetContext( "who", "", 0 );
		SetFakeClientConVarValue( soldier, "name", "Survivor" );
		NetProps.SetPropInt( soldier, "m_bSurvivorGlowEnabled", 1 );
		NetProps.SetPropInt( soldier, "m_survivorCharacter", 8 );
		soldier.SetModel( "models/survivors/survivor_biker.mdl" );
		DoEntFire( "!self", "Kill", "", 0.1, null, soldier );
	},

	// Deliberately does NOT touch character4_freed - unlike every other field
	// reset here, that flag must survive a manual !cfremove. This function is
	// ALSO called from RemoveAll() (a manual command, not a round boundary) -
	// live-confirmed 2026-07-19 that resetting the flag here caused
	// !cfremove -> respawn to re-run the whole vacate/claim dance mid-round
	// even though the round never actually changed, corrupting Bill's own
	// hands/viewmodel on the second spawn. character4_freed is reset only at
	// genuine round boundaries - see OnGameEvent_round_end below and
	// CleanupAllSpawned() (called from cf_autospawn.nut's own
	// round_start_post_nav hook).
	function ResetSpawnState()
	{
		cf_soldier_spawner.ResetTemporarySurvivorCharacters();
		cf_soldier_spawner.ResetPassingSurvivorCharacters();
		cf_soldier_spawner.allow_npc_spawn = false;
		cf_soldier_spawner.spawn_busy = false;
		cf_soldier_spawner.pending_type = "rifle";
		cf_soldier_spawner.pending_origin = null;
		cf_soldier_spawner.pending_angles = null;
		cf_soldier_spawner.pending_spawns = [];
		cf_soldier_spawner.setup_queue = {};
		cf_soldier_spawner.spawn_snapshots = {};
		cf_soldier_spawner.spawn_extra_count = 0;
		cf_soldier_spawner.spawn_extra_done = 0;
	},

	function GetSoldierSource( soldier )
	{
		if ( soldier.ValidateScriptScope() )
		{
			local scope = soldier.GetScriptScope();
			if ( "cf_soldier_source" in scope )
				return scope["cf_soldier_source"];
		}

		return "manual";
	},

	// !cfremove: only clears manually spawned soldiers (!cfrifle/!cfsniper/!cfmg/!cfshotgun).
	// Autospawned soldiers are left alone - remove those with !cfmarkremove instead.
	function RemoveAll()
	{
		local removedCount = 0;

		for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
		{
			local soldier = cf_soldier_spawner.spawned[i];
			if ( soldier == null || !soldier.IsValid() )
			{
				cf_soldier_spawner.spawned.remove( i );
				continue;
			}

			if ( cf_soldier_spawner.GetSoldierSource( soldier ) != "manual" )
				continue;

			cf_soldier_spawner.CleanupSoldier( soldier );
			cf_soldier_spawner.spawned.remove( i );
			removedCount++;
		}

		cf_soldier_spawner.ResetSpawnState();
		cf_soldier_spawner.Print( "Removed " + removedCount + " manually spawned soldier(s)." );
	},

	// Removes every currently-spawned soldier matching sourceFilter, regardless
	// of position. Used by FinaleSpawn to sweep its whole squad away as a group
	// once the rescue vehicle leaves.
	function RemoveAllBySource( sourceFilter )
	{
		local removedCount = 0;

		for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
		{
			local soldier = cf_soldier_spawner.spawned[i];
			if ( soldier == null || !soldier.IsValid() )
			{
				cf_soldier_spawner.spawned.remove( i );
				continue;
			}

			if ( cf_soldier_spawner.GetSoldierSource( soldier ) != sourceFilter )
				continue;

			// v1.2.7.1: a finale soldier can now die as a mortal (team 2)
			// survivor before the vehicle-leaving sweep reaches it. Leave
			// that corpse alone - its team-2 death already resolved its
			// roster slot, and deleting a team-2 entity the finale's
			// tracking has registered is the exact operation that crashed
			// the game in the teleport-then-delete build. The corpse is
			// swept safely by the next round_start_post_nav cleanup (or
			// discarded with the map when the campaign ends). Alive
			// soldiers here are always team 4 by now (the boarding watch
			// converts them before vehicle_leaving can even fire), so
			// removing them is the same live-proven path as ever.
			if ( soldier.IsDead() && soldier.ValidateScriptScope() )
			{
				local scope = soldier.GetScriptScope();
				if ( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] )
				{
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] RemoveAllBySource: leaving dead mortal soldier entIndex=" + soldier.GetEntityIndex() + " untouched (corpse deletion mid-finale is unsafe)." );
					cf_soldier_spawner.spawned.remove( i );
					continue;
				}
			}

			cf_soldier_spawner.CleanupSoldier( soldier );
			cf_soldier_spawner.spawned.remove( i );
			removedCount++;
		}

		return removedCount;
	},

	// Kills every currently-tracked soldier (manual, auto, and finale alike)
	// instead of just forgetting them, PLUS any orphaned soldier this script
	// instance never knew about in the first place. Confirmed via console.log
	// (director_base_addon.nut reloading 200+ times in one session) that this
	// server's restart flow fully re-executes the addon's scripts on every
	// restart, not just true map loads - so cf_soldier_spawner.spawned always
	// starts fresh and empty, with zero memory of anything the PREVIOUS script
	// instance spawned. Those old soldier bot entities are unaffected by a
	// script reload though (they're real engine-level players, not script
	// state) and are left standing with no tracking at all. Iterating spawned[]
	// alone can never catch these - fall back to scanning every current player
	// for the cf_soldier_bot flag in its own entity script scope (same check
	// IsSpawnedSoldier already does), since that scope data is attached to the
	// entity itself and survives a script reload even though this table does not.
	function CleanupAllSpawned()
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CleanupAllSpawned: " + cf_soldier_spawner.spawned.len() + " tracked entry(ies)." );

		for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
		{
			local soldier = cf_soldier_spawner.spawned[i];
			local valid = ( soldier != null && soldier.IsValid() );
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG]   [" + i + "] valid=" + valid
				+ ( valid ? ( " entIndex=" + soldier.GetEntityIndex() + " origin=" + soldier.GetOrigin() ) : "" ) );

			if ( valid )
				cf_soldier_spawner.CleanupSoldier( soldier );
		}

		cf_soldier_spawner.spawned = [];

		local orphanCount = 0;
		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
				continue;

			if ( "cf_soldier_bot" in player.GetScriptScope() )
			{
				orphanCount++;
				cf_soldier_spawner.CleanupSoldier( player );
			}
		}

		if ( orphanCount > 0 )
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CleanupAllSpawned: also found " + orphanCount + " orphaned soldier(s) via entity script scope (survived a script reload)." );

		cf_soldier_spawner.ResetSpawnState();
		// Genuine round boundary (called from cf_autospawn.nut's
		// round_start_post_nav) - safe to let character 4 be re-evaluated for
		// the new round.
		cf_soldier_spawner.character4_freed = false;
		cf_soldier_spawner.character4_expected_holder = null;
		cf_soldier_spawner.character4_classic_vacated = false;
	},

	function RemoveNearestSoldierAt( origin, maxDistanceSqr = 40000, sourceFilter = null ) // within 200 units
	{
		local nearestIndex = null;
		local nearestDistSqr = maxDistanceSqr;

		for ( local i = 0; i < cf_soldier_spawner.spawned.len(); i++ )
		{
			local soldier = cf_soldier_spawner.spawned[i];
			if ( soldier == null || !soldier.IsValid() )
				continue;

			if ( sourceFilter != null && cf_soldier_spawner.GetSoldierSource( soldier ) != sourceFilter )
				continue;

			local distSqr = ( soldier.GetOrigin() - origin ).LengthSqr();
			if ( distSqr < nearestDistSqr )
			{
				nearestDistSqr = distSqr;
				nearestIndex = i;
			}
		}

		if ( nearestIndex == null )
			return false;

		cf_soldier_spawner.CleanupSoldier( cf_soldier_spawner.spawned[ nearestIndex ] );
		cf_soldier_spawner.spawned.remove( nearestIndex );
		return true;
	},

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
	function FindRescueTrigger()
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

		local candidate = null;
		for ( local trigger; trigger = Entities.FindByClassname( trigger, "trigger_multiple" ); )
		{
			try
			{
				if ( NetProps.GetPropInt( trigger, "m_iEntireTeam" ) != 2 || NetProps.GetPropInt( trigger, "m_bAllowIncapTouch" ) != 0 )
					continue;

				if ( candidate != null )
					return null;

				candidate = trigger;
			}
			catch ( error ) {}
		}

		return candidate;
	},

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
	function IsInsideTriggerBounds( trigger, player, pad )
	{
		local origin = trigger.GetOrigin();
		local mins = origin + NetProps.GetPropVector( trigger, "m_Collision.m_vecMins" );
		local maxs = origin + NetProps.GetPropVector( trigger, "m_Collision.m_vecMaxs" );
		local p = player.GetOrigin();
		return p.x >= mins.x - pad && p.x <= maxs.x + pad
			&& p.y >= mins.y - pad && p.y <= maxs.y + pad
			&& p.z >= mins.z - pad && p.z <= maxs.z + pad;
	},

	// Diagnostic-only, kept around from the earlier trigger-based progression
	// investigation - still useful for eyeballing exactly what's nearby (and,
	// for trigger_multiple, its m_iEntireTeam/m_bAllowIncapTouch flags and who's
	// standing inside) when a new map's progression gate needs identifying.
	// func_button/prop_dynamic (real point entities) are distance-filtered;
	// trigger_multiple is reported map-wide since its GetOrigin() is commonly
	// (0,0,0) for a brush entity regardless of where the brush actually sits.
	function DebugNearbyTriggers( owner )
	{
		if ( owner == null || !owner.IsValid() )
			return;
		if ( !cf_soldier_spawner.debug_enabled )
		{
			cf_soldier_spawner.Print( "Debug logs are OFF. Use !cfdebug on before !cfdebugnearby." );
			return;
		}

		local origin = owner.GetOrigin();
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
	},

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
	function IsRealProgressionSurvivor( player )
	{
		if ( player == null || !player.IsValid() || player.IsDead() || player.IsIncapacitated() )
			return false;
		if ( NetProps.GetPropInt( player, "m_iTeamNum" ) != 2 )
			return false;
		if ( player.ValidateScriptScope() && ( "cf_soldier_bot" in player.GetScriptScope() ) )
			return false;
		return true;
	},

	function ResetProgressionBypass()
	{
		cf_soldier_spawner.progression_bypass_until = 0.0;
		cf_soldier_spawner.progression_bypass_reason = "";
		cf_soldier_spawner.progression_bypass_reason_since = 0.0;
		cf_soldier_spawner.progression_scan_next = 0.0;
		cf_soldier_spawner.progression_hook_scan_next = 0.0;
		cf_soldier_spawner.progression_finale_started = false;
		cf_soldier_spawner.progression_vehicle_ready = false;
	},

	function IsProgressionBypassActive()
	{
		return cf_soldier_spawner.mortal_mode
			&& Time() < cf_soldier_spawner.progression_bypass_until;
	},

	// Apply the temporary team-4 state immediately instead of waiting for each
	// soldier's next guard tick. The per-soldier cf_soldier_mortal flag is NOT
	// changed, so normal team 2 vulnerability returns automatically afterward.
	function ApplyProgressionBypassTeamNow()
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

			// Preserve the existing safety behavior: team-changing a downed soldier
			// can strand it, and changing teams during an active pin makes the
			// attacker unable to finish the fight naturally.
			if ( soldier.IsIncapacitated() || cf_soldier_spawner.GetPinnedAttacker( soldier ) != null )
				continue;

			NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
			NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );
		}
	},

	function ArmProgressionBypass( reason, duration )
	{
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
	},

	function GetProgressionEntityName( entity )
	{
		if ( entity == null || !entity.IsValid() )
			return "";
		try
		{
			return NetProps.GetPropString( entity, "m_iName" ).tolower();
		}
		catch ( error ) {}
		return "";
	},

	// Direct button/finale classes are always considered progression uses.
	// Generic props/doors are included only when their targetname strongly
	// suggests a map event, avoiding immortality flicker on ordinary pickups.
	function IsLikelyProgressionUseEntity( entity, classnameHint = null )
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
	},

	function HandleProgressionUseEvent( params, isActualUse )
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
		if ( cf_soldier_spawner.progression_finale_started && classname.tolower() == "trigger_finale" )
			return;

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
		if ( isActualUse && classname.tolower() == "trigger_finale" )
		{
			cf_soldier_spawner.progression_finale_started = true;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] progression: trigger_finale used - latching finale-started (native finale_start may not fire on gauntlet finales); radio-proximity pre-arm now disabled." );
		}
	},

	function IsAnyRealSurvivorNearFinaleRadio()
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
	},

	function AreAllRealSurvivorsInsideProgressionTrigger( trigger )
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
	},

	function HasEligibleMortalSoldierOutsideTrigger( trigger )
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
			if ( soldier.IsIncapacitated() || cf_soldier_spawner.GetPinnedAttacker( soldier ) != null )
				continue;

			if ( !cf_soldier_spawner.IsInsideTriggerBounds( trigger, soldier, 24 ) )
				return true;
		}
		return false;
	},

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
	function FindBlockingEntireTeamTrigger()
	{
		// Finale rescue boarding already has its own safer permanent conversion
		// path in cf_autospawn. Never compete with it once the vehicle is ready.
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
	},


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
	function HookProgressionEntireTeamTriggers()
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
	},

	// Called from every soldier guard, but globally throttled so the map scan
	// runs only once per 0.1 seconds regardless of soldier count.
	function UpdateProgressionBypass()
	{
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
	},

	// True while at least one alive mortal soldier exists anywhere - the
	// entity-scope scan (not just spawned[]) for the usual script-reload
	// reason: restarts wipe spawned[] but not real player entities.
	function HasLiveMortalSoldiers()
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
			if ( !IsPlayerABot( player ) || player.IsDead() )
				continue;

			return true;
		}

		return false;
	},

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
	function AreAllRealSurvivorsAboard( trigger )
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
	},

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
	function AreAllRealSurvivorsDownOrDead()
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
	},

	// Squared distance from `soldier` to the nearest alive real survivor
	// (team 2, not one of our own soldiers) - null if none exist (a wipe),
	// since there's no real-team reference point to measure against then.
	// Used only for the mortal_distance_suspend/_resume dodge below - unlike
	// AreAllRealSurvivorsDownOrDead this deliberately does NOT exclude
	// incapacitated survivors, since a downed-but-alive teammate is still a
	// real position the engine's catchup mechanic cares about.
	function NearestRealSurvivorDistanceSqr( soldier )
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
	},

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
	function ConvertLiveMortalSoldiers( reason )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] converting live mortal soldiers back to immortal team 4 (" + reason + ")." );
		local convertedCount = 0;

		local ConvertMortalSoldier = function( soldier )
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
			scope["cf_soldier_mortal"] <- false;
			NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
			NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );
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

			if ( ConvertMortalSoldier( soldier ) )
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

			if ( ConvertMortalSoldier( player ) )
				convertedCount++;
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] converted " + convertedCount + " live mortal soldier(s) to team 4." );
	},

	// Capture everything the native defibrillator path does not preserve. The
	// hold transform is the soldier's assigned post, not its death/corpse
	// location, so a revived soldier returns to the same mark even if it was
	// killed while displaced by a pin or knockback.
	function RecordDeadSoldier( userid )
	{
		local soldier = GetPlayerFromUserID( userid );
		if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier ) || !soldier.ValidateScriptScope() )
			return;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			return;
		if ( !( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] ) )
			return;

		local soldierType = ( "cf_soldier_type" in scope ) ? scope["cf_soldier_type"] : "rifle";
		if ( !( soldierType in cf_soldier_spawner.soldier_configs ) )
			soldierType = "rifle";

		local key = userid.tostring();
		if ( key in cf_soldier_spawner.dead_soldiers )
			delete cf_soldier_spawner.dead_soldiers[ key ];

		cf_soldier_spawner.dead_soldiers[ key ] <-
		{
			soldier_type = soldierType,
			// GetPlayerName() reads the entity's real underlying player name,
			// not the SetFakeClientConVarValue override SetupSoldier applies -
			// confirmed unreliable (live-reported 2026-07-22: "it always says
			// rifleman no matter who died"). Each soldier's own random
			// display name (Sgt./Cpl./Pvt. + surname, see
			// soldier_display_names/PickSoldierDisplayName) is cached on the
			// scope at spawn specifically so it survives a death/revival
			// cycle intact instead of being re-rolled - fall back to the
			// type's role name only for a soldier that somehow predates this
			// scope key (e.g. a build without it still running mid-round).
			display_name = ( "cf_soldier_display_name" in scope ) ? scope["cf_soldier_display_name"] : cf_soldier_spawner.soldier_configs[ soldierType ].name,
			source = ( "cf_soldier_source" in scope ) ? scope["cf_soldier_source"] : "manual",
			origin = ( "cf_soldier_hold_origin" in scope ) ? scope["cf_soldier_hold_origin"] : soldier.GetOrigin(),
			angles = ( "cf_soldier_hold_angles" in scope ) ? scope["cf_soldier_hold_angles"] : soldier.GetAngles(),
			death_origin = soldier.GetOrigin(),
			// v1.2.8: same persistence pattern as display_name above - a
			// revived soldier must keep the SAME weapon it originally
			// rolled, not re-roll on every revival.
			weapon = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : cf_soldier_spawner.PickWeaponForType( soldierType, cf_soldier_spawner.soldier_configs[ soldierType ] )
		};

		// Confirmed live 2026-07-22: this DOES control the native "Your
		// Target: X" prompt shown while aiming a defibrillator at this
		// corpse. Kept generic ("Soldier") here specifically for the aim
		// prompt only - saved.display_name above still independently tracks
		// the real type-specific name (Rifleman/Marksman/Machinegunner) for
		// everything else (chat messages, the revived replacement's actual
		// name), so this does not affect that.
		SetFakeClientConVarValue( soldier, "name", "Soldier" );

		// A dead player entity must not keep running the stationary guard. Apart
		// from doing pointless work, that think can move/re-team the backing
		// entity while the corpse and native death-model state are settling.
		AddThinkToEnt( soldier, null );
		cf_soldier_spawner.EnsureDefibFallbackThinker();

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] recorded dead mortal soldier userid=" + userid
			+ " type=" + soldierType + " for possible defibrillator restoration." );
	},

	// Returns a lower-is-better score when the recorded death position is
	// both close enough to use a defibrillator on and inside a forgiving aim
	// cone. The corpse lies near the floor, so score its torso rather than its
	// exact origin; this matches where a player naturally points the paddles.
	function ScoreManualDefibTarget( reviver, saved )
	{
		local deathOrigin = ( "death_origin" in saved ) ? saved.death_origin : saved.origin;
		local center = deathOrigin + Vector( 0, 0, 24 );
		local eyeOrigin = reviver.EyePosition();
		local toBody = center - eyeOrigin;
		local maxRange = cf_soldier_spawner.defib_fallback_range;
		if ( toBody.LengthSqr() > maxRange * maxRange )
			return null;

		local forward = reviver.EyeAngles().Forward();
		local along = toBody.x * forward.x + toBody.y * forward.y + toBody.z * forward.z;
		if ( along < 0 )
			return null;

		local perpendicular = toBody - forward * along;
		local tolerance = 40.0 + along * 0.25;
		local perpendicularDistance = perpendicular.Length();
		if ( perpendicularDistance > tolerance )
			return null;

		return perpendicularDistance / tolerance + toBody.Length() / maxRange;
	},

	function FindManualDefibTarget( reviver )
	{
		local bestKey = null;
		local bestScore = null;

		foreach ( key, saved in cf_soldier_spawner.dead_soldiers )
		{
			if ( key in cf_soldier_spawner.pending_manual_defibs )
				continue;
			if ( ( "native_defib_started" in saved ) && saved.native_defib_started )
				continue;

			local soldier = GetPlayerFromUserID( key.tointeger() );
			if ( soldier == null || !soldier.IsValid() || !( soldier.IsDead() || soldier.IsDying() ) )
				continue;

			local score = cf_soldier_spawner.ScoreManualDefibTarget( reviver, saved );
			if ( score != null && ( bestScore == null || score < bestScore ) )
			{
				bestScore = score;
				bestKey = key;
			}
		}

		return bestKey;
	},

	// FindManualDefibTarget's tight aim-cone scoring is right for deciding
	// which corpse a hold should LOCK ONTO in the first place, but re-running
	// that same precision check every 0.05s tick for the whole
	// defibrillator_use_duration hold (~3s) means ordinary aim wobble can
	// silently cancel an in-progress hold with no feedback - live-reported
	// 2026-07-22 as "sometimes doesn't work, have to defib 2x or 3x." Native
	// L4D2's own revive/defib doesn't require perfect stillness for its whole
	// duration either. Used to CONTINUE (and to confirm at completion) an
	// already-locked hold instead: same target, still dead, still in range -
	// no aim-cone re-check.
	function IsManualDefibHoldStillValid( reviver, targetKey )
	{
		if ( !( targetKey in cf_soldier_spawner.dead_soldiers ) )
			return false;
		if ( targetKey in cf_soldier_spawner.pending_manual_defibs )
			return false;

		local saved = cf_soldier_spawner.dead_soldiers[ targetKey ];
		if ( ( "native_defib_started" in saved ) && saved.native_defib_started )
			return false;

		local soldier = GetPlayerFromUserID( targetKey.tointeger() );
		if ( soldier == null || !soldier.IsValid() || !( soldier.IsDead() || soldier.IsDying() ) )
			return false;

		local deathOrigin = ( "death_origin" in saved ) ? saved.death_origin : saved.origin;
		local maxRange = cf_soldier_spawner.defib_fallback_range;
		return ( reviver.EyePosition() - deathOrigin ).LengthSqr() <= ( maxRange * maxRange );
	},

	function RemoveRecordedSoldierDeathModel( saved )
	{
		local deathOrigin = ( "death_origin" in saved ) ? saved.death_origin : saved.origin;
		local nearest = null;
		local nearestDistance = null;

		for ( local body; body = Entities.FindByClassname( body, "survivor_death_model" ); )
		{
			if ( NetProps.GetPropInt( body, "m_nCharacterType" ) != 8 )
				continue;

			local distance = ( body.GetOrigin() - deathOrigin ).LengthSqr();
			if ( nearestDistance == null || distance < nearestDistance )
			{
				nearest = body;
				nearestDistance = distance;
			}
		}

		if ( nearest != null && nearest.IsValid()
			&& nearestDistance <= cf_soldier_spawner.defib_fallback_range * cf_soldier_spawner.defib_fallback_range )
			nearest.Kill();
	},

	function ConsumeManualDefibrillator( reviver, weapon )
	{
		if ( reviver == null || !reviver.IsValid() || weapon == null || !weapon.IsValid() )
			return;

		reviver.DropItem( weapon.GetClassname() );
		if ( weapon.IsValid() )
			weapon.Kill();
	},

	// Native defib body selection and direct ReviveByDefib both fail for this
	// duplicated extra-bot entity. DefibFallbackThink first requires the real
	// primary attack to remain held for defibrillator_use_duration, allowing
	// the engine's normal progress bar and weapon animation to finish. Only
	// then do we recreate the soldier through the proven spawn pipeline.
	function ManualDefibSoldier( reviver, key, heldWeapon = null )
	{
		if ( !( key in cf_soldier_spawner.dead_soldiers ) )
			return false;
		if ( key in cf_soldier_spawner.pending_manual_defibs )
			return false;
		if ( cf_soldier_spawner.spawn_busy )
			return false;
		if ( reviver == null || !reviver.IsValid() )
			return false;

		local soldier = GetPlayerFromUserID( key.tointeger() );
		if ( soldier == null || !soldier.IsValid() || !( soldier.IsDead() || soldier.IsDying() ) || !IsPlayerABot( soldier ) )
			return false;

		local weapon = heldWeapon;
		if ( weapon == null || !weapon.IsValid() )
		{
			local activeWeapon = reviver.GetActiveWeapon();
			if ( activeWeapon != null && activeWeapon.IsValid()
				&& activeWeapon.GetClassname() == "weapon_defibrillator" )
				weapon = activeWeapon;
			else
				weapon = null; // The engine may have consumed it exactly at completion.
		}
		else if ( weapon.GetClassname() != "weapon_defibrillator" )
			return false;

		// Free the old dead entity's player slot BEFORE requesting a new one.
		// Live-confirmed 2026-07-22: spawning the replacement while the old
		// corpse still occupies a connected-player slot fails outright
		// ("cannot create a soldier anymore") once the server is already at
		// its maxplayers cap (e.g. 14 soldiers + 4 survivors on maxplayers
		// 18) - there's no headroom for a 15th slot to exist even briefly.
		// CleanupSoldier is the same, long-proven removal path this addon has
		// always used to actually free a slot (team-4 teleport + delayed
		// Kill) - safe to call on an already-dead entity too, since the
		// crash class documented on CleanupSoldier's own comment is
		// specifically about a still-ALIVE team-2 entity taking damage
		// during its teleport window, which doesn't apply here (soldier is
		// already confirmed dead above). Its own 0.1s Kill delay is why the
		// actual spawn is deferred to SpawnManualDefibReplacement below
		// instead of firing immediately in the same tick.
		// Captured BEFORE CleanupSoldier, which teleports the corpse to team
		// 4 as part of freeing its slot (see that call's own comment) - this
		// is the soldier's real death location, used below (v1.2.2) so the
		// replacement spawns here and walks back to its post instead of
		// popping into existence already standing there.
		local deathOrigin = soldier.GetOrigin();
		local deathAngles = soldier.GetAngles();

		local oldIndex = cf_soldier_spawner.spawned.find( soldier );
		if ( oldIndex != null )
			cf_soldier_spawner.spawned.remove( oldIndex );
		cf_soldier_spawner.CleanupSoldier( soldier );

		cf_soldier_spawner.pending_manual_defibs[ key ] <-
		{
			spawn_id = null,
			soldier_type = null,
			display_name = null,
			reviver_userid = reviver.GetPlayerUserId(),
			weapon = weapon,
			death_origin = deathOrigin,
			death_angles = deathAngles
		};
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.SpawnManualDefibReplacement(\"" + key + "\")", 0.2 );
		return true;
	},

	// Runs once the old corpse's slot has genuinely had time to free (see
	// ManualDefibSoldier's own comment on the 0.2s delay vs CleanupSoldier's
	// 0.1s Kill) - only now is it safe to request the replacement.
	function SpawnManualDefibReplacement( key )
	{
		if ( !( key in cf_soldier_spawner.pending_manual_defibs ) )
			return;
		if ( !( key in cf_soldier_spawner.dead_soldiers ) )
		{
			delete cf_soldier_spawner.pending_manual_defibs[ key ];
			return;
		}

		local pending = cf_soldier_spawner.pending_manual_defibs[ key ];
		local saved = cf_soldier_spawner.dead_soldiers[ key ];
		local reviver = GetPlayerFromUserID( pending.reviver_userid );
		if ( reviver == null || !reviver.IsValid() )
		{
			delete cf_soldier_spawner.pending_manual_defibs[ key ];
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] manual defib replacement cancelled - reviver disconnected before the old slot finished freeing." );
			return;
		}

		local config = cf_soldier_spawner.soldier_configs[ cf_soldier_spawner.NormalizeType( saved.soldier_type ) ];
		local displayName = ( "display_name" in saved ) ? saved.display_name : config.name;

		// v1.2.2: spawn at the real death location (captured by
		// ManualDefibSoldier before the old corpse was cleaned up) and walk
		// to the actual post (saved.origin) via postOrigin, same as the
		// native defib-revival path - instead of spawning already standing
		// on the post directly. Falls back to saved.origin itself if the
		// death location was somehow never captured, matching the old
		// direct-spawn behavior exactly in that edge case.
		// v1.2.2+defibdebug: verify-then-create, matching how every OTHER
		// spawn in this file already works (GetForwardSpawnOrigin ground-
		// traces a fresh point BEFORE ever spawning a soldier there - a
		// normal !cfrifle admin spawn has never shown this bug because of
		// exactly that). death_origin is the one spawn point in this whole
		// file that was never verified before being used to place an
		// entity - corrected here, before SpawnAtPosition, instead of only
		// after the fact in StartReplacementGetUp (kept below too, as a
		// defensive second check, but this is the real fix: the entity
		// should never exist at an unverified position even briefly).
		local rawSpawnOrigin = ( "death_origin" in pending ) ? pending.death_origin : saved.origin;
		local spawnOrigin = cf_soldier_spawner.SnapDefibRevivalToGround( rawSpawnOrigin );
		local spawnAngles = ( "death_angles" in pending ) ? pending.death_angles : saved.angles;

		local beforeSpawnId = cf_soldier_spawner.spawn_count;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] old slot freed for userid=" + key + "; spawning the replacement soldier." );
		// v1.2.8: pass the original saved.weapon through as forcedWeapon so
		// this replacement keeps the exact weapon it originally rolled
		// instead of re-rolling from the pool on every revival.
		cf_soldier_spawner.SpawnAtPosition( saved.soldier_type, spawnOrigin, spawnAngles, reviver, saved.source, saved.origin, false, true, true, ( "weapon" in saved ) ? saved.weapon : null, true );
		local spawnId = cf_soldier_spawner.spawn_count;
		if ( spawnId <= beforeSpawnId )
		{
			delete cf_soldier_spawner.pending_manual_defibs[ key ];
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] manual defib replacement spawn call did not queue - aborting." );
			return;
		}

		pending.spawn_id = spawnId;
		pending.soldier_type = cf_soldier_spawner.NormalizeType( saved.soldier_type );
		pending.display_name = displayName;
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ConfirmReplacementDefib(" + key + ")", 0.1 );
	},

	// A live survivor's animation state machine immediately overrides a direct
	// SetSequence call. Freeze the replacement while a non-solid visual
	// surrogate plays the bundled Defib_Revive sequence, then reveal the live
	// bot with a freshly deployed weapon when that sequence finishes.
	//
	// v1.2.3 experimental: the live bot used to be hidden by adding EF_NODRAW
	// to m_fEffects. The captured failing walk proved its authoritative
	// sequence/cycle, velocity, movetype, and grounded state were all healthy;
	// only the client's rendered pose was frozen. Source removes non-visible
	// entities from its interpolation path, so parking the live player under
	// EF_NODRAW for the whole surrogate animation discarded the client history
	// its later walk/climb presentation needed. Hide it with zero-alpha
	// TransColor instead: it remains a visible/interpolated client entity while
	// the surrogate is shown, but contributes no pixels. Preserve and restore
	// its exact prior render mode/color so this handoff has no lasting state.
	function StartReplacementGetUp( player )
	{
		if ( player == null || !player.IsValid() || !IsPlayerABot( player )
			|| player.IsDead() || player.IsDying() || !player.ValidateScriptScope() )
			return;

		AddThinkToEnt( player, null );
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = player } );
		local sequence = player.LookupSequence( "Defib_Revive" );
		if ( sequence < 0 )
		{
			cf_soldier_spawner.FinishReplacementGetUp( player.GetPlayerUserId() );
			return;
		}

		local duration = player.GetSequenceDuration( sequence );
		if ( duration < 0.25 || duration > 5.0 )
			duration = 2.0;

		local userid = player.GetPlayerUserId();
		// v1.2.2+defibdebug: same ground-snap as the native path - see
		// SnapDefibRevivalToGround's own comment. This replacement bot just
		// spawned at the corpse's own death location
		// (SpawnManualDefibReplacement), which can be slightly elevated the
		// same way a native revival can be.
		local rawGetUpOrigin = player.GetOrigin();
		local getUpOrigin = cf_soldier_spawner.SnapDefibRevivalToGround( rawGetUpOrigin );
		player.SetOrigin( getUpOrigin );
		local getUpAngles = player.GetAngles();
		local visual = SpawnEntityFromTable( "prop_dynamic_override", {
			targetname = "cf_soldier_defib_getup_" + userid,
			origin = getUpOrigin.ToKVString(),
			angles = getUpAngles.ToKVString(),
			model = player.GetModelName(),
			DefaultAnim = "Defib_Revive",
			solid = 0,
			spawnflags = ( 1 << 7 )
		} );
		if ( visual == null || !visual.IsValid() )
		{
			cf_soldier_spawner.FinishReplacementGetUp( userid );
			return;
		}

		local scope = player.GetScriptScope();
		scope.rawset( "cf_soldier_defib_getup_visual", visual );
		scope.rawset( "cf_soldier_defib_getup_origin", getUpOrigin );
		scope.rawset( "cf_soldier_defib_getup_angles", getUpAngles );
		scope.rawset( "cf_soldier_defib_previous_render_mode", NetProps.GetPropInt( player, "m_nRenderMode" ) );
		scope.rawset( "cf_soldier_defib_previous_render_color", NetProps.GetPropInt( player, "m_clrRender" ) );
		scope.rawset( "CFDefibGetUpWaitThink", function()
		{
			if ( self == null || !self.IsValid() || self.IsDead() || self.IsDying() )
				return -1;

			self.SetOrigin( this.cf_soldier_defib_getup_origin );
			self.SetAngles( this.cf_soldier_defib_getup_angles );
			NetProps.SetPropVector( self, "m_vecAbsVelocity", Vector() );
			self.SetVelocity( Vector( 0, 0, 0 ) );
			return 0.05;
		} );

		player.__KeyValueFromInt( "rendermode", 1 ); // kRenderTransColor
		player.__KeyValueFromString( "rendercolor", "0 0 0 0" );
		cf_soldier_spawner.DestroySoldierInventoryWeapons( player );

		AddThinkToEnt( player, "CFDefibGetUpWaitThink" );
		DoEntFire( "!self", "SetAnimation", "Defib_Revive", 0.0, null, visual );
		DoEntFire( "!self", "Kill", "", duration + 0.5, null, visual );
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.FinishReplacementGetUp(" + userid + ")", duration );
	},

	function FinishReplacementGetUp( userid )
	{
		local player = GetPlayerFromUserID( userid );
		if ( player == null || !player.IsValid() || !IsPlayerABot( player )
			|| player.IsDead() || player.IsDying() )
			return;

		AddThinkToEnt( player, null );
		local soldierType = "rifle";
		local weaponName = null;
		if ( player.ValidateScriptScope() )
		{
			local scope = player.GetScriptScope();
			if ( "cf_soldier_type" in scope )
				soldierType = cf_soldier_spawner.NormalizeType( scope["cf_soldier_type"] );
			// v1.2.8: SetupSoldier already rolled/reused the correct weapon
			// for this replacement (via SpawnAtPosition's forcedWeapon, fed
			// from saved.weapon) - read it back instead of re-deriving from
			// config.weapon, which no longer exists on pooled classes.
			if ( "cf_soldier_weapon" in scope )
				weaponName = scope["cf_soldier_weapon"];
			if ( "cf_soldier_defib_getup_visual" in scope )
			{
				local visual = scope["cf_soldier_defib_getup_visual"];
				if ( visual != null && visual.IsValid() )
					visual.Kill();
			}
			if ( "cf_soldier_defib_previous_render_color" in scope )
				NetProps.SetPropInt( player, "m_clrRender", scope["cf_soldier_defib_previous_render_color"] );
			if ( "cf_soldier_defib_previous_render_mode" in scope )
				NetProps.SetPropInt( player, "m_nRenderMode", scope["cf_soldier_defib_previous_render_mode"] );
			local slots = [
				"cf_soldier_defib_getup_origin", "cf_soldier_defib_getup_angles",
				"cf_soldier_defib_getup_visual",
				"cf_soldier_defib_previous_render_mode", "cf_soldier_defib_previous_render_color",
				"CFDefibGetUpWaitThink"
			];
			foreach ( slotName in slots )
			{
				if ( slotName in scope )
					delete scope[ slotName ];
			}
		}

		local config = cf_soldier_spawner.soldier_configs[ soldierType ];
		if ( weaponName == null )
			weaponName = cf_soldier_spawner.PickWeaponForType( soldierType, config );
		cf_soldier_spawner.RestoreSoldierWeapon( player, weaponName, config );
		player.SwitchToItem( weaponName );
		cf_soldier_spawner.PlaySoldierVoice( player, "revive", true );

		// v1.2.2: used to call MakeStationary(player) here with no
		// postOrigin - harmless back when this soldier always spawned
		// already standing on its post (nothing to walk to), but now that
		// SpawnManualDefibReplacement spawns it at the real death location
		// with postOrigin set, re-running MakeStationary bare here would
		// silently re-anchor cf_soldier_hold_origin to wherever the get-up
		// animation happened to freeze it (the death location) and discard
		// the walk-in state entirely - the soldier would just stand there
		// forever instead of ever walking to post. That original
		// MakeStationary call (from SetupSoldier, at spawn time) already set
		// up everything correctly and is still intact in scope - detaching
		// its think (line ~3615 above) doesn't clear the closure itself, so
		// simply re-attaching it by name resumes the exact same, still-
		// correct walk-back-to-post state instead of re-initializing it.
		AddThinkToEnt( player, "CFSoldierGuardThink" );
	},
	function ConfirmReplacementDefib( userid, attempt = 0 )
	{
		local key = userid.tostring();
		if ( !( key in cf_soldier_spawner.pending_manual_defibs ) )
			return;
		if ( !( key in cf_soldier_spawner.dead_soldiers ) )
		{
			delete cf_soldier_spawner.pending_manual_defibs[ key ];
			return;
		}

		local pending = cf_soldier_spawner.pending_manual_defibs[ key ];
		local saved = cf_soldier_spawner.dead_soldiers[ key ];
		local replacementName = "cf_spawned_" + pending.soldier_type + "_" + pending.spawn_id;
		local replacement = Entities.FindByName( null, replacementName );
		if ( replacement != null && replacement.IsValid() && IsPlayerABot( replacement )
			&& !replacement.IsDead() && !replacement.IsDying() )
		{
			local oldSoldier = GetPlayerFromUserID( userid );
			if ( oldSoldier != null && oldSoldier.IsValid() && !IsPlayerABot( oldSoldier ) )
			{
				local replacementIndex = cf_soldier_spawner.spawned.find( replacement );
				if ( replacementIndex != null )
					cf_soldier_spawner.spawned.remove( replacementIndex );
				cf_soldier_spawner.CleanupSoldier( replacement );
				delete cf_soldier_spawner.pending_manual_defibs[ key ];
				delete cf_soldier_spawner.dead_soldiers[ key ];
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] replacement defib cancelled because the dead soldier is now human-controlled." );
				return;
			}

			local reviver = GetPlayerFromUserID( pending.reviver_userid );
			cf_soldier_spawner.ConsumeManualDefibrillator( reviver, pending.weapon );
			cf_soldier_spawner.RemoveRecordedSoldierDeathModel( saved );

			if ( oldSoldier != null && oldSoldier.IsValid() && IsPlayerABot( oldSoldier ) )
			{
				local oldIndex = cf_soldier_spawner.spawned.find( oldSoldier );
				if ( oldIndex != null )
					cf_soldier_spawner.spawned.remove( oldIndex );
				cf_soldier_spawner.CleanupSoldier( oldSoldier );
			}
			// CleanupSoldier synchronously releases the old client's name before
			// its delayed removal, so the replacement can now inherit it exactly.
			SetFakeClientConVarValue( replacement, "name", pending.display_name );
			// The replacement's own SetupSoldier call already rolled and cached a
			// FRESH random name on its scope before this override - sync that
			// slot to match what's actually being shown, so a second death/
			// revival of this same soldier keeps its original inherited name
			// instead of drifting back to that discarded fresh roll.
			if ( replacement.ValidateScriptScope() )
				replacement.GetScriptScope().rawset( "cf_soldier_display_name", pending.display_name );

			delete cf_soldier_spawner.pending_manual_defibs[ key ];
			delete cf_soldier_spawner.dead_soldiers[ key ];
			local config = cf_soldier_spawner.soldier_configs[ pending.soldier_type ];
			cf_soldier_spawner.StartReplacementGetUp( replacement );
			printl( "[CF Finale Soldiers] Defibrillated soldier restored: " + pending.display_name + " (" + config.name + ")." );
			return;
		}

		if ( attempt < 30 )
		{
			EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ConfirmReplacementDefib(" + userid + ", " + ( attempt + 1 ) + ")", 0.1 );
			return;
		}

		delete cf_soldier_spawner.pending_manual_defibs[ key ];
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] replacement defib spawn timed out; the defibrillator and body were left untouched." );
	},

	function DefibFallbackThink()
	{
		// Perf 2026-07-24: this thinker is created once on the first soldier
		// death and NEVER detached (EnsureDefibFallbackThinker has no matching
		// stop/remove), so before this fix it scanned every player + read
		// button/weapon state 20x/sec (0.05s tick) for the rest of the map,
		// even for the common case of zero corpses and zero in-progress
		// holds - e.g. a soldier died once early, got revived, and no one
		// ever dies again for the rest of the round. Nothing below this
		// point does anything unless at least one corpse or one in-progress
		// hold exists, so skip the whole scan and fall back to a slower,
		// harmless idle tick instead - resumes full 0.05s precision the
		// instant either collection is non-empty again.
		if ( cf_soldier_spawner.dead_soldiers.len() == 0 && cf_soldier_spawner.defib_fallback_holds.len() == 0 )
			return 0.25;

		for ( local reviver; reviver = Entities.FindByClassname( reviver, "player" ); )
		{
			local userid = reviver.GetPlayerUserId();
			local pressKey = userid.tostring();
			if ( reviver == null || !reviver.IsValid() || !reviver.IsSurvivor()
				|| reviver.IsDead() || reviver.IsDying() || reviver.IsIncapacitated() )
			{
				if ( pressKey in cf_soldier_spawner.defib_fallback_holds )
					delete cf_soldier_spawner.defib_fallback_holds[ pressKey ];
				continue;
			}

			local pressed = ( reviver.GetButtonMask() & 1 ) != 0; // IN_ATTACK
			local weapon = reviver.GetActiveWeapon();
			local targetKey = cf_soldier_spawner.FindManualDefibTarget( reviver );

			if ( pressKey in cf_soldier_spawner.defib_fallback_holds )
			{
				local hold = cf_soldier_spawner.defib_fallback_holds[ pressKey ];
				local duration = Convars.GetFloat( "defibrillator_use_duration" );
				if ( duration <= 0.0 )
					duration = 3.0;

				if ( Time() - hold.started_at >= duration )
				{
					delete cf_soldier_spawner.defib_fallback_holds[ pressKey ];
					local weaponStillHeld = weapon != null && weapon.IsValid()
						&& weapon.GetClassname() == "weapon_defibrillator";
					// A valid held weapon requires IN_ATTACK to still be down. If
					// the engine consumed it exactly at completion, allow the saved
					// handle to be null and avoid charging a second item. Uses the
					// loose in-range check (not FindManualDefibTarget's tight
					// aim-cone) so a hold that's been dead-on for the whole duration
					// doesn't fail right at the finish line over minor aim drift on
					// this last tick specifically.
					local stillValid = cf_soldier_spawner.IsManualDefibHoldStillValid( reviver, hold.target_key );
					// DIAGNOSTIC 2026-07-22 (temporary): live-reported "sometimes 1
					// defib works, sometimes needs 2" - weaponStillHeld==false here
					// means the NATIVE engine already consumed this defibrillator's
					// charge on its own at hold-completion, independent of whatever
					// our manual system does next. Logging every completion
					// unconditionally to see exactly which combination is occurring
					// when a defib gets "wasted."
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold completed for target=" + hold.target_key
						+ " reviver=" + reviver.GetPlayerUserId()
						+ " pressed=" + pressed + " weaponStillHeld=" + weaponStillHeld
						+ " stillValid=" + stillValid );
					if ( stillValid && ( pressed || !weaponStillHeld ) )
					{
						local revived = cf_soldier_spawner.ManualDefibSoldier( reviver, hold.target_key, hold.weapon );
						cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] ManualDefibSoldier returned " + revived
							+ ( weaponStillHeld ? "" : " (native engine had already consumed the defib charge before this call)" ) );
					}
					else
					{
						cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold completed but did NOT attempt revival - stillValid=" + stillValid + " pressed=" + pressed + " weaponStillHeld=" + weaponStillHeld );
					}
					continue;
				}

				// Mid-hold: only precise aim is required to START a hold
				// (targetKey above still uses FindManualDefibTarget's tight
				// cone) - continuing one just needs the same target to still be
				// a valid, in-range corpse, not pixel-perfect aim maintained for
				// the full ~3s duration. See IsManualDefibHoldStillValid's own
				// comment for why the stricter check was cancelling holds on
				// ordinary aim wobble.
				//
				// Dropped the `weapon != hold.weapon` exact-entity-reference
				// check too - live-confirmed 2026-07-22 (console.log:
				// "sameWeapon=false" while pressed=true and stillValid=true)
				// that GetActiveWeapon() can return a different weapon
				// REFERENCE for what's still functionally the same held
				// defibrillator (plausible with several corpses' worth of
				// dropped items nearby causing a pickup/reindex), cancelling
				// an otherwise-valid hold the player never actually released.
				// "Still holding a defibrillator" is now sufficient to
				// continue, same leniency already applied to aim/range above.
				if ( !pressed || weapon == null || !weapon.IsValid()
					|| weapon.GetClassname() != "weapon_defibrillator"
					|| !cf_soldier_spawner.IsManualDefibHoldStillValid( reviver, hold.target_key ) )
				{
					// DIAGNOSTIC 2026-07-22 (temporary): a hold cancelled here means
					// the player has to re-hold with the SAME still-equipped
					// defibrillator (no item consumed yet) - distinct from a
					// completed-but-failed hold at the block above, which DOES
					// consume/waste an item. Logging which specific condition
					// broke it to see if this path is still firing despite the
					// looser IsManualDefibHoldStillValid check.
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold CANCELLED mid-progress for target=" + hold.target_key
						+ " reviver=" + reviver.GetPlayerUserId()
						+ " pressed=" + pressed
						+ " weaponValid=" + ( weapon != null && weapon.IsValid() )
						+ " sameWeapon=" + ( weapon == hold.weapon )
						+ " stillValid=" + cf_soldier_spawner.IsManualDefibHoldStillValid( reviver, hold.target_key ) );
					delete cf_soldier_spawner.defib_fallback_holds[ pressKey ];
				}
				continue;
			}

			if ( pressed && weapon != null && weapon.IsValid()
				&& weapon.GetClassname() == "weapon_defibrillator" && targetKey != null )
			{
				cf_soldier_spawner.defib_fallback_holds[ pressKey ] <-
				{
					target_key = targetKey,
					started_at = Time(),
					weapon = weapon
				};
			}
		}

		return 0.05;
	},

	// Polls every tracked soldier for FL_ONGROUND at 0.05s and sweeps the
	// native fall sounds off any that are airborne. Exists purely to beat the
	// scream to the punch - see the fall_mute_thinker field comment for why the
	// soldier's own guard think is too slow for this one job. Everything else
	// about a fall (the custom line, the height gate) stays in the guard think.
	function FallMuteThink()
	{
		if ( !cf_soldier_spawner.native_fall_stop_supported )
			return 0.5;

		local now = Time();
		foreach ( soldier in cf_soldier_spawner.spawned )
		{
			if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier )
				|| !soldier.ValidateScriptScope() )
				continue;

			local scope = soldier.GetScriptScope();
			if ( !( "cf_soldier_bot" in scope ) )
				continue;

			if ( ( NetProps.GetPropInt( soldier, "m_fFlags" ) & 1 ) != 0 )
			{
				// Grounded - clear the burst stamp so the next fall gets its
				// own full-rate window instead of inheriting a stale one.
				if ( ( "cf_soldier_airborne_since" in scope )
					&& scope["cf_soldier_airborne_since"] > 0.0 )
					scope.rawset( "cf_soldier_airborne_since", 0.0 );
				continue;
			}

			if ( !( "cf_soldier_airborne_since" in scope )
				|| scope["cf_soldier_airborne_since"] <= 0.0 )
			{
				scope.rawset( "cf_soldier_airborne_since", now );
				// Clear any throttle left over from a previous fall so this
				// one is swept on its very first airborne tick.
				scope.rawset( "cf_soldier_fall_mute_next", 0.0 );
			}

			cf_soldier_spawner.StopNativeSoldierFallSounds( soldier, scope, now );
		}

		return 0.05;
	},

	function EnsureFallMuteThinker()
	{
		local thinker = cf_soldier_spawner.fall_mute_thinker;
		if ( thinker == null || !thinker.IsValid() )
			thinker = Entities.FindByName( null, "cf_soldier_fall_mute_thinker" );
		if ( thinker == null || !thinker.IsValid() )
			thinker = SpawnEntityFromTable( "info_target", { targetname = "cf_soldier_fall_mute_thinker" } );
		if ( thinker == null || !thinker.IsValid() || !thinker.ValidateScriptScope() )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] could not create fall-mute thinker - the native fall scream will only be swept from the guard think." );
			return;
		}

		cf_soldier_spawner.fall_mute_thinker = thinker;
		local scope = thinker.GetScriptScope();
		scope.rawset( "CFFallMuteThink", function()
		{
			return cf_soldier_spawner.FallMuteThink();
		} );
		AddThinkToEnt( thinker, "CFFallMuteThink" );
	},

	function EnsureDefibFallbackThinker()
	{
		local thinker = cf_soldier_spawner.defib_fallback_thinker;
		if ( thinker == null || !thinker.IsValid() )
			thinker = Entities.FindByName( null, "cf_soldier_defib_fallback_thinker" );
		if ( thinker == null || !thinker.IsValid() )
			thinker = SpawnEntityFromTable( "info_target", { targetname = "cf_soldier_defib_fallback_thinker" } );
		if ( thinker == null || !thinker.IsValid() || !thinker.ValidateScriptScope() )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] could not create defibrillator fallback thinker." );
			return;
		}

		cf_soldier_spawner.defib_fallback_thinker = thinker;
		local scope = thinker.GetScriptScope();
		scope.rawset( "CFDefibFallbackThink", function()
		{
			return cf_soldier_spawner.DefibFallbackThink();
		} );
		AddThinkToEnt( thinker, "CFDefibFallbackThink" );
	},

	// defibrillator_used fires at the resurrection boundary. Run after a short
	// delay so the engine finishes rebuilding the survivor first, then reapply
	// every piece of soldier state that native resurrection resets: identity,
	// team, assigned post, model, weapon, tracking, and guard think.
	function RestoreDefibrillatedSoldier( userid, attempt = 0 )
	{
		local key = userid.tostring();
		if ( !( key in cf_soldier_spawner.dead_soldiers ) )
			return;

		local player = GetPlayerFromUserID( userid );
		if ( player == null || !player.IsValid() || player.IsDead() || player.IsDying() || !player.IsSurvivor() )
		{
			if ( attempt < 5 )
				EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.RestoreDefibrillatedSoldier(" + userid + ", " + ( attempt + 1 ) + ")", 0.1 );
			else
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] defibrillator restoration timed out for userid=" + userid + "." );
			return;
		}

		// A mortal soldier can be taken over by a human while dead. Never apply
		// bot-only model, inventory, movement, or team changes to a real player.
		if ( !IsPlayerABot( player ) )
		{
			delete cf_soldier_spawner.dead_soldiers[ key ];
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] refused defibrillator restoration for human-controlled userid=" + userid + "." );
			return;
		}

		local saved = cf_soldier_spawner.dead_soldiers[ key ];
		local soldierType = cf_soldier_spawner.NormalizeType( saved.soldier_type );
		local config = cf_soldier_spawner.soldier_configs[ soldierType ];
		// v1.2.8: reuse the originally-rolled weapon (see RecordDeadSoldier)
		// instead of re-rolling on every native-defib revival.
		local weaponName = ( "weapon" in saved ) ? saved.weapon : cf_soldier_spawner.PickWeaponForType( soldierType, config );
		local isMortal = cf_soldier_spawner.mortal_mode;
		local desiredTeam = isMortal ? 2 : 4;

		NetProps.SetPropInt( player, "m_iTeamNum", desiredTeam );
		NetProps.SetPropInt( player, "m_iInitialTeamNum", desiredTeam );
		NetProps.SetPropInt( player, "m_bSurvivorGlowEnabled", 0 );
		NetProps.SetPropInt( player, "m_survivorCharacter", 8 );
		// Always restores directly to the soldier's real post (never the
		// vehicle - see RecordDeadSoldier's comment), so any forced-crouch
		// left over from a vehicle-arrival walk-in that was still in
		// progress when this soldier died, or forced Tank-fire input from a
		// dodge interrupted by death, must never survive onto the revived one.
		// Cleared unconditionally here (not just the scope flags below) since
		// ReviveByDefib may preserve the underlying entity/NetProps across the
		// revival, not just its script scope.
		NetProps.SetPropInt( player, "m_afButtonForced",
			NetProps.GetPropInt( player, "m_afButtonForced" ) & ~( cf_soldier_spawner.IN_DUCK | cf_soldier_spawner.IN_ATTACK ) );
		// v1.2.2+defibdebug: correct a slightly-elevated revival position
		// down onto real ground before anything else runs - see
		// SnapDefibRevivalToGround's own comment for why this is a narrow,
		// safe correction and not the old removed SnapOriginToGround.
		{
			local groundedOrigin = cf_soldier_spawner.SnapDefibRevivalToGround( player.GetOrigin() );
			player.SetOrigin( groundedOrigin );
		}
		// v1.2.2: no longer teleports to saved.origin (the post) here -
		// native ReviveByDefib already stands the player back up wherever
		// its corpse actually was (same as a real survivor revival), and
		// MakeStationary below is now given saved.origin as postOrigin so
		// it walks back to post via the existing walk-back-to-post state
		// machine instead of popping there directly. Velocity is still
		// zeroed since any residual death/ragdoll physics shouldn't carry
		// into the walk.
		NetProps.SetPropVector( player, "m_vecAbsVelocity", Vector() );
		player.SetVelocity( Vector( 0, 0, 0 ) );
		local displayName = ( "display_name" in saved ) ? saved.display_name : config.name;
		SetFakeClientConVarValue( player, "name", displayName );
		player.SetContext( "who", "CFSoldier", -1 );
		player.SetContext( "cfsoldier", "1", -1 );
		player.SetModel( config.model );
		player.__KeyValueFromString( "targetname", "cf_spawned_" + soldierType + "_defib_" + userid );

		if ( player.ValidateScriptScope() )
		{
			local scope = player.GetScriptScope();
			// ReviveByDefib may preserve the old entity scope instead of replacing
			// it. rawset safely handles both cases; clear the old guard-only slots
			// before MakeStationary creates its fresh post/think state below.
			scope.rawset( "cf_soldier_bot", true );
			scope.rawset( "cf_soldier_mortal", isMortal );
			scope.rawset( "cf_soldier_type", soldierType );
			scope.rawset( "cf_soldier_source", saved.source );
			scope.rawset( "cf_soldier_display_name", displayName );
			scope.rawset( "cf_soldier_weapon", weaponName );
			scope.rawset( "cf_soldier_missing_weapon_ticks", 0 );
			scope.rawset( "cf_soldier_removing", false );
			scope.rawset( "cf_soldier_next_assist_shot", 0.0 );

			local oldGuardSlots = [
				"cf_soldier_hold_origin",
				"cf_soldier_hold_angles",
				"cf_soldier_had_rescue_target",
				"cf_soldier_return_last_distSqr",
				"cf_soldier_return_stall_ticks",
				"cf_soldier_return_teleport_ready_since",
				"cf_soldier_was_returning",
				"cf_soldier_last_move_issue_time",
				"cf_soldier_ledge_first_seen",
				"cf_soldier_ledge_rescue_attempted",
				// cf_soldier_walkin_pending/patient are always reset fresh by
				// MakeStationary below regardless (it's called with a real
				// postOrigin now - v1.2.2 - so a stale leftover value here
				// would get overwritten immediately either way). Still
				// listed for defensive consistency with the rest of this
				// list. cf_soldier_forced_duck is different: it's only ever
				// set/cleared by SetupSoldier/CFSoldierGuardThink, never by
				// MakeStationary itself, so it genuinely needs this explicit
				// stale-scope cleanup in case ReviveByDefib preserved the old
				// entity scope with it still true (see the m_afButtonForced
				// clear above for the matching NetProp-level cleanup).
				"cf_soldier_walkin_pending",
				"cf_soldier_walkin_patient",
				"cf_soldier_tank_fire_forced",
				"cf_soldier_forced_duck",
				"CFSoldierGuardThink"
			];
			foreach ( slotName in oldGuardSlots )
			{
				if ( slotName in scope )
					delete scope[ slotName ];
			}
		}

		cf_soldier_spawner.RestoreSoldierWeapon( player, weaponName, config );
		// true (patientWalkIn) - see MakeStationary's own comment on why a
		// defib-revival walk gets the patient timeout, not the shorter one
		// tuned for the vehicle-arrival gap-jump case.
		cf_soldier_spawner.MakeStationary( player, saved.origin, true );
		cf_soldier_spawner.PlaySoldierVoice( player, "revive", true );
		if ( cf_soldier_spawner.spawned.find( player ) == null )
			cf_soldier_spawner.spawned.append( player );

		delete cf_soldier_spawner.dead_soldiers[ key ];
		printl( "[CF Finale Soldiers] Defibrillated soldier restored: " + displayName + " (" + config.name + ")." );
	},

	events =
	{
		function OnGameEvent_entered_spit( params )
		{
			if ( !( "userid" in params ) )
				return;

			local soldier = GetPlayerFromUserID( params["userid"] );
			if ( soldier == null || !cf_soldier_spawner.IsSpawnedSoldier( soldier ) || !soldier.ValidateScriptScope() )
				return;

			// Guard the event with the same floor-aware pool check used by guard
			// think. If the engine ever reports entered_spit through thin stacked
			// geometry, it must not bypass the vertical filter and move a soldier
			// standing safely on the floor above.
			local acid = cf_soldier_spawner.FindNearestHazardEntity( soldier.GetOrigin(), "insect_swarm",
				cf_soldier_spawner.hazard_acid_radius, cf_soldier_spawner.hazard_acid_vertical_tolerance );
			if ( acid == null )
				return;

			// The live-proven event extends the window on genuine same-floor re-entry.
			soldier.GetScriptScope().rawset( "cf_soldier_acid_until",
				Time() + cf_soldier_spawner.hazard_acid_event_memory );
		},

		function OnGameEvent_player_hurt( params )
		{
			if ( !( "userid" in params ) )
				return;

			local soldier = GetPlayerFromUserID( params["userid"] );
			if ( soldier == null || !cf_soldier_spawner.IsSpawnedSoldier( soldier ) || !soldier.ValidateScriptScope() )
				return;

			// Pain concepts can start on the same frame as this event.
			cf_soldier_spawner.MaintainSoldierVoiceState( soldier );
			local scope = soldier.GetScriptScope();
			local damage = ( "dmg_health" in params ) ? params["dmg_health"] : 0;
			local healthAfter = ( "health" in params ) ? params["health"] : 1;
			local now = Time();
			if ( damage > 0 && healthAfter > 0
				&& ( !( "cf_soldier_voice_pain_ready" in scope )
					|| now >= scope["cf_soldier_voice_pain_ready"] ) )
			{
				scope.rawset( "cf_soldier_voice_pain_ready",
					now + cf_soldier_spawner.voice_pain_cooldown );
				local painCategory = ( damage >= 25 || healthAfter <= 30 )
					? "pain_heavy" : "pain_light";
				cf_soldier_spawner.PlaySoldierVoice( soldier, painCategory, true );
			}

			if ( !( "weapon" in params ) )
				return;

			local weapon = params["weapon"].tostring().tolower();
			if ( weapon != "inferno" && weapon != "entityflame"
				&& weapon != "env_fire" && weapon != "molotov" && weapon != "molotov_projectile" )
				return;

			// player_hurt's weapon value identifies real fire damage. This catches
			// fire sources whose helper entity is absent or has a misleading origin.
			soldier.GetScriptScope().rawset( "cf_soldier_fire_until",
				Time() + cf_soldier_spawner.hazard_fire_event_memory );
		},
		function OnGameEvent_item_pickup( params )
		{
			if ( "userid" in params )
				cf_soldier_spawner.SuppressNativeSoldierPickupVoice( params.userid );
		},

		function OnGameEvent_ammo_pickup( params )
		{
			if ( "userid" in params )
				cf_soldier_spawner.SuppressNativeSoldierPickupVoice( params.userid );
		},

		function OnGameEvent_weapon_given( params )
		{
			if ( "userid" in params )
				cf_soldier_spawner.SuppressNativeSoldierPickupVoice( params.userid );
		},

		function OnGameEvent_player_death( params )
		{
			if ( "userid" in params )
			{
				local player = GetPlayerFromUserID( params["userid"] );
				cf_soldier_spawner.MaintainSoldierVoiceState( player );
				cf_soldier_spawner.PlaySoldierVoice( player, "death", true );
				cf_soldier_spawner.RecordDeadSoldier( params["userid"] );
				cf_soldier_spawner.DestroyDeadSoldierWeapons( player );
			}
		},

		function OnGameEvent_defibrillator_used( params )
		{
			if ( !( "subject" in params ) )
				return;

			local subject = params["subject"];
			local subjectKey = subject.tostring();
			if ( subjectKey in cf_soldier_spawner.dead_soldiers )
			{
				cf_soldier_spawner.dead_soldiers[ subjectKey ].rawset( "native_defib_started", true );
				EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.RestoreDefibrillatedSoldier(" + subject + ")", 0.1 );
			}
		},

		function OnGameEvent_player_spawn( params )
		{
			CFEnsureVSLibNotifications();
			if ( "userid" in params )
			{
				local dbgPlayer = GetPlayerFromUserID( params["userid"] );
				cf_soldier_spawner.DebugLog( "[CF Soldier Spawner][ADMINDEBUG] player_spawn fired userid=" + params["userid"]
					+ " allow_npc_spawn=" + cf_soldier_spawner.allow_npc_spawn
					+ " pending_spawns=" + cf_soldier_spawner.pending_spawns.len()
					+ " playerFound=" + ( dbgPlayer != null )
					+ ( ( dbgPlayer != null ) ? ( " isBot=" + IsPlayerABot( dbgPlayer ) + " character=" + NetProps.GetPropInt( dbgPlayer, "m_survivorCharacter" ) + " entIndex=" + dbgPlayer.GetEntityIndex() ) : "" ) );
			}
			if ( !( "userid" in params ) || !cf_soldier_spawner.allow_npc_spawn )
				return;

			local player = GetPlayerFromUserID( params["userid"] );
			if ( player == null || !player.IsSurvivor() )
				return;

			if ( cf_soldier_spawner.pending_spawns.len() <= 0 )
				return;

			local spawnData = cf_soldier_spawner.pending_spawns[0];
			local spawnKey = spawnData.id.tostring();
			if ( cf_soldier_spawner.RestorePreSpawnPlayer( params["userid"], spawnData, player ) )
			{
				cf_soldier_spawner.pending_spawns.remove( 0 );
				if ( cf_soldier_spawner.spawn_extra_count > 0 )
					cf_soldier_spawner.spawn_extra_count--;
				cf_soldier_spawner.allow_npc_spawn = false;
				delete cf_soldier_spawner.spawn_snapshots[ spawnKey ];
				cf_soldier_spawner.ResetTemporarySurvivorCharacters();
				cf_soldier_spawner.ResetPassingSurvivorCharacters();
				cf_soldier_spawner.spawn_busy = false;
				cf_soldier_spawner.Print( "The engine tried to reuse an existing survivor, so the spawn was cancelled safely." );
				return;
			}

			local character = NetProps.GetPropInt( player, "m_survivorCharacter" );
			local expectedCharacter = ( spawnData.method == "admin" ) ? 4 : spawnData.character;
			if ( character != expectedCharacter )
				return;

			// This is now proven to be the newly-created entity for our pending
			// request. Conceal bots before admin relocation or the delayed setup;
			// never hide a human if another addon/engine path reused one.
			if ( IsPlayerABot( player ) )
				cf_soldier_spawner.ConcealSpawnedBot( player, spawnData );

			cf_soldier_spawner.pending_spawns.remove( 0 );
			if ( cf_soldier_spawner.spawn_extra_count > 0 )
				cf_soldier_spawner.spawn_extra_count--;
			cf_soldier_spawner.spawn_extra_done++;
			cf_soldier_spawner.allow_npc_spawn = ( cf_soldier_spawner.pending_spawns.len() > 0 );

			if ( spawnData.method == "admin" )
			{
				cf_soldier_spawner.MarkExtraBotSpawned();

				// The admin-path spawner is staged on Bill's current transform. Move
				// only the newly confirmed bot to the final soldier position immediately,
				// before it can overlap or push the real survivor.
				if ( IsPlayerABot( player ) )
				{
					player.SetOrigin( spawnData.origin );
					player.SetAngles( spawnData.angles );
					NetProps.SetPropVector( player, "m_vecAbsVelocity", Vector() );
					player.SetVelocity( Vector( 0, 0, 0 ) );
				}
			}

			// Last-resort safety only. With the staging transform above, this should
			// normally do nothing because Bill never leaves his existing position.
			// L4D1 campaigns can move Bill's existing player entity onto the
			// temporary character-4 spawn. Restore only a survivor that was actually
			// displaced to this soldier's intended position.
			cf_soldier_spawner.RestoreAccidentallyTeleportedSurvivors( spawnData );

			// Deliberately never switch the new bot to team 2. A brief survivor-team
			// transition initializes follow/warp behavior that persists after the bot
			// returns to team 4 and is the source of v4's erratic movement.

			cf_soldier_spawner.setup_queue[ params["userid"].tostring() ] <- spawnData;
			EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.SetupQueuedSoldier(" + params["userid"] + ")", 0.1 );
		},


		// use_target is the pre-use hint (often fires while the survivor is merely
		// aiming at a usable radio/button), while player_use confirms the actual
		// +USE press. Listening to both gives instant controls a pre-armed roster
		// bypass and still covers custom use entities that provide no proximity
		// opportunity.
		function OnGameEvent_use_target( params )
		{
			cf_soldier_spawner.HandleProgressionUseEvent( params, false );
		},

		function OnGameEvent_player_use( params )
		{
			cf_soldier_spawner.HandleProgressionUseEvent( params, true );
		},

		function OnGameEvent_finale_start( params )
		{
			cf_soldier_spawner.progression_finale_started = true;
			cf_soldier_spawner.progression_bypass_until = 0.0;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] progression bypass: finale started - radio proximity bypass disabled, mortal combat resumes." );
		},

		function OnGameEvent_finale_vehicle_ready( params )
		{
			cf_soldier_spawner.progression_vehicle_ready = true;
			cf_soldier_spawner.progression_bypass_until = 0.0;
		},

		function OnGameEvent_finale_vehicle_leaving( params )
		{
			cf_soldier_spawner.progression_bypass_until = 0.0;
		},

		function OnGameEvent_round_start_post_nav( params )
		{
			cf_soldier_spawner.ResetProgressionBypass();
			cf_soldier_spawner.HookProgressionEntireTeamTriggers();
			EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.HookProgressionEntireTeamTriggers()", 0.2 );
		},

		function OnGameEvent_player_say( params )
		{
			if ( !( "userid" in params ) || !( "text" in params ) )
				return;

			local owner = GetPlayerFromUserID( params["userid"] );
			local text = params["text"].tolower();
			if ( !cf_soldier_spawner.IsSpawnerChatCommand( text ) )
				return;
			if ( !cf_soldier_spawner.HasCommandAccess( owner ) )
				return;

			switch ( text )
			{
			case "!cfrifle":
			case "/cfrifle":
				cf_soldier_spawner.SpawnFromOwner( owner, "rifle" );
				break;
			case "!cfsniper":
			case "/cfsniper":
				cf_soldier_spawner.SpawnFromOwner( owner, "sniper" );
				break;
			case "!cfmg":
			case "/cfmg":
				cf_soldier_spawner.SpawnFromOwner( owner, "mg" );
				break;
			case "!cfshotgun":
			case "/cfshotgun":
				cf_soldier_spawner.SpawnFromOwner( owner, "shotgun" );
				break;
			case "!cfremove":
			case "/cfremove":
				cf_soldier_spawner.RemoveAll();
				break;
			case "!cfammo":
			case "/cfammo":
				cf_soldier_spawner.ToggleAmmoMode();
				break;
			case "!cfmortal":
			case "/cfmortal":
				cf_soldier_spawner.ToggleMortalMode();
				break;
			case "!cfdebug":
			case "/cfdebug":
				cf_soldier_spawner.ShowDebugLogStatus();
				break;
			case "!cfdebug on":
			case "/cfdebug on":
			case "!cfdebug show":
			case "/cfdebug show":
				cf_soldier_spawner.SetDebugLogs( true );
				break;
			case "!cfdebug off":
			case "/cfdebug off":
			case "!cfdebug hide":
			case "/cfdebug hide":
				cf_soldier_spawner.SetDebugLogs( false );
				break;
			case "!cfwelcome":
			case "/cfwelcome":
				cf_soldier_spawner.ShowWelcomeMessage();
				break;
			case "!cfdebugnearby":
			case "/cfdebugnearby":
				cf_soldier_spawner.DebugNearbyTriggers( owner );
				break;
			}
		},

		// Round-start-only cleanup (no kill here) retried now that the actual
		// stray-soldier causes have been found and fixed separately in
		// cf_autospawn.nut: a spawn_queue that kept draining past round_end,
		// and a SpawnFinaleSaved() retry loop that could survive a round
		// transition and fire late (see finale_decision_epoch). The original
		// test of this round-start-only approach was inconclusive - captured
		// log was from a fresh map load (0 tracked entries, correctly expected
		// there), never an actual restart-after-spawn - not a real failure of
		// this mechanism. Soldiers vanishing right at round/team death looked
		// jarring, so cleanup is solely OnGameEvent_round_start_post_nav in
		// cf_autospawn.nut again, which reliably fires on every restart flavor.
		// Only reset spawn-machinery bookkeeping here, in case a spawn was
		// still mid-flight when the round ended, so it doesn't get stuck busy.
		function OnGameEvent_round_end( params )
		{
			cf_soldier_spawner.ResetProgressionBypass();
			cf_soldier_spawner.ResetSpawnState();
			// Genuine round boundary - safe to let character 4 be re-evaluated
			// for the new round.
			cf_soldier_spawner.character4_freed = false;
			cf_soldier_spawner.character4_expected_holder = null;
			cf_soldier_spawner.character4_classic_vacated = false;
			cf_soldier_spawner.dead_soldiers = {};
			cf_soldier_spawner.defib_fallback_holds = {};
			cf_soldier_spawner.pending_manual_defibs = {};
			cf_soldier_spawner.voice_global_ready = 0.0;
			cf_soldier_spawner.voice_global_owner = -1;
		}
	}
}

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

cf_soldier_spawner.LogBanner( "soldier", "Finale Soldiers Core 2.9.8 stable loaded: spawned soldiers use direct positional custom WAV voices for spawn, idle, contact, pain, death, and revival; native survivor scenes remain muted and normal survivors remain voiced. Multiplayer chat/menu commands are restricted to the local server host and configured Admin System admins; dedicated servers without Admin System deny player-issued commands while server-console CF* functions remain available. Hard return-to-post teleports wait until a thrown or falling soldier has landed and remained standing for 0.75 seconds, and mortal distance protection yields while airborne so real fall damage still applies before protection can resume after landing; spawn model conversion stays hidden, native sidearms are removed without drops, and soldier weapons disappear on death. Mortal soldiers ignore cross-floor Tanks, dodge only very close or short-range approaching same-ground Tanks, and fire real weapons while moving before returning to post. Stationary Rifle, Marksman, Shotgun, and Special Class bots fight infected. Unlimited ammo is " + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "ON" : "OFF" ) + " (saved from last toggle); use !cfammo to toggle. Mortal mode is " + ( cf_soldier_spawner.mortal_mode ? "ON" : "OFF" ) + " (saved from last toggle; soldiers are " + ( cf_soldier_spawner.mortal_mode ? "vulnerable" : "invulnerable" ) + "); use !cfmortal to toggle. Debug logs are " + ( cf_soldier_spawner.debug_enabled ? "ON" : "OFF" ) + " (saved); use !cfdebug on/off. Manual spawn: !cfrifle, !cfsniper, !cfmg, !cfshotgun, !cfremove. Soldier appearance comes from a separately installed Model Pack - enable exactly one in the Add-ons list." );
