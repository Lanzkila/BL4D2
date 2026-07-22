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
// Chat commands: !cfrifle, !cfsniper, !cfmg, !cfremove, !cfammo, !cfmortal, !cfwelcome
// !cfremove only clears these manually spawned soldiers - AutoSpawn's own
// soldiers (cf_autospawn.nut) are removed separately with !cfmarkremove.
// Console functions: CFSpawnRifle(), CFSpawnSniper(), CFSpawnMG(), CFRemoveSoldiers(), CFToggleUnlimitedAmmo(), CFToggleMortalSoldiers()

// v2.0: the Core ships no soldier models of its own - a separately-shipped
// Model Pack addon (e.g. "Finale Soldiers - Default US Military Model" or
// "Finale Soldiers - Canadian Military Model") supplies the actual .mdl/
// materials files. Only ONE Model Pack should be enabled at a time - they
// intentionally share this same file path with each other (see below), so
// switching your look is done by enabling a different Model Pack addon in
// the L4D2 Add-ons list, not by an in-game command.
//
// Path is "models/survivors/..." (not a "finale_soldiers"-namespaced path)
// deliberately: these .mdl files were never recompiled from source (no
// .qc/SMDs exist for them in this project), and a compiled .mdl's internal
// name is baked in at compile time - Source's MDLCache resolves the
// companion .vvd (vertex/mesh data) using that BAKED name, not the file's
// actual location in the VPK. Relocating these to a new path once produced
// "MDLCache: Failed load of .VVD data for survivors/soldier_rifle.mdl"
// (confirmed live via console.log) - the model loaded, but silently had no
// mesh, so the soldier's weapon and AI worked while its body rendered
// invisible. This is why every Model Pack must keep using this exact path.
//
// (A named-pack, multi-Model-Pack-selector system exists as an experimental
// v2.1 build for a future third-party pack that compiles its own model at
// its own unique path - see that build's own note for why it's not this
// line. Every pack that exists today is a same-path override of this exact
// list and doesn't need it.)
local CF_SOLDIER_MODELS = [
	"models/survivors/survivor_namvet.mdl",
	"models/survivors/survivor_teenangst.mdl",
	"models/survivors/survivor_biker.mdl",
	"models/survivors/survivor_manager.mdl",
	"models/survivors/soldier_rifle.mdl",
	"models/survivors/soldier_sniper.mdl",
	"models/survivors/soldier_mg.mdl"
];

// Wrapped in try/catch: PrecacheModel() on a path that doesn't exist in any
// mounted VPK (e.g. no Model Pack addon is actually installed) can throw
// rather than just log - this runs at script-load time, so an unguarded
// throw here would silently abort the whole script before ::cf_soldier_spawner
// and every chat command below it are even defined (same failure class as
// the QAngle/Vector crash documented in vpk_mod_versioning - a runtime error
// aborting a handler before it reaches the real logic further down).
foreach ( model in CF_SOLDIER_MODELS )
{
	try
	{
		if ( !IsModelPrecached( model ) )
			PrecacheModel( model );
	}
	catch ( error )
	{
		printl( "[CF Finale Soldiers] Failed to precache " + model + " - is a Model Pack addon actually installed? Error: " + error );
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
	ammo_mode = "unlimited",
	// When true, newly spawned soldiers are placed on the real survivor team
	// (2) instead of the holdout team (4) - infected can see and damage them
	// like any other survivor, health bar included. Read once at spawn time
	// and cached per-soldier (see SetupSoldier's cf_soldier_mortal scope
	// flag) so flipping this mid-round only affects soldiers spawned after
	// the change, never soldiers already standing.
	mortal_mode = false,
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
	// real headway before giving up on the walk and teleporting home.
	// Ported from the standalone line's v1.2.8.5: 8 ticks (~1.6s) was too
	// impatient in practice - a soldier taking a longer real path (around a
	// railing, through a doorway, down a flight of stairs) can go several
	// seconds without shrinking its straight-line distance to post at all
	// while still genuinely walking there, and got teleported mid-walk
	// instead of allowed to arrive. Raised to give the bot's own pathing a
	// fair chance before concluding it's actually stuck (fell somewhere
	// unreachable - deep water, off a tall ledge with no way to climb back
	// up, wedged on geometry) rather than just taking a while.
	walkback_progress_margin = 20,
	walkback_stall_ticks = 30,

	soldier_configs =
	{
		rifle =
		{
			character = 6,
			name = "Rifleman",
			model = "models/survivors/soldier_rifle.mdl",
			weapon = "weapon_rifle",
			clip = 50,
			reserve = 360,
			combat_range = 3200,
			assist_damage = 24.0,
			assist_interval = 0.09
		},
		sniper =
		{
			character = 5,
			name = "Marksman",
			model = "models/survivors/soldier_sniper.mdl",
			weapon = "weapon_sniper_military",
			clip = 30,
			reserve = 180,
			combat_range = 5000,
			assist_damage = 78.0,
			assist_interval = 0.28
		},
		mg =
		{
			character = 7,
			name = "Machinegunner",
			model = "models/survivors/soldier_mg.mdl",
			weapon = "weapon_rifle_m60",
			clip = 150,
			reserve = 0,
			combat_range = 2800,
			assist_damage = 20.0,
			assist_interval = 0.06
		}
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
				printl( "[CF Finale Soldiers][DEBUG] ApplyMortalModeToLiveSoldiers: soldier entIndex=" + soldier.GetEntityIndex() + " is incapacitated - deferring to " + enabled + " once it's revived or dies." );
				return null;
			}

			if ( soldier.ValidateScriptScope() )
			{
				local scope = soldier.GetScriptScope();
				scope["cf_soldier_mortal"] <- enabled;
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

		printl( "[CF Finale Soldiers][DEBUG] ApplyMortalModeToLiveSoldiers( " + enabled + " ): applied to " + appliedCount + ", skipped " + skippedIncapCount + " incapacitated." );
	},

	// Ported from the standalone line's v1.2.8.6 - see that line's own
	// history for the full "why" (ems/finale_soldier/ folder reuse,
	// write-on-first-read seed, "//"-comment convention). One shared
	// settings.txt for both toggles this addon has (mortal mode, unlimited
	// ammo), global not per-map - both are player preferences.
	function SettingsPath()
	{
		return "finale_soldier/settings.txt";
	},

	function LoadSettings()
	{
		local result = { mortal = false, ammo = "unlimited" };
		local contents = FileToString( cf_soldier_spawner.SettingsPath() );
		if ( contents == null )
		{
			cf_soldier_spawner.mortal_mode = result.mortal;
			cf_soldier_spawner.ammo_mode = result.ammo;
			cf_soldier_spawner.SaveSettings();
			printl( "[CF Finale Soldiers][DEBUG] No settings.txt found - seeded default (mortal off, unlimited ammo on) to ems/finale_soldier/settings.txt." );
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
		}

		return result;
	},

	function SaveSettings()
	{
		local text = "mortal=" + ( cf_soldier_spawner.mortal_mode ? "on" : "off" ) + "\n";
		text += "// unlimitedammo off means a soldier disappears once its ammo is depleted, instead of staying disarmed\n";
		text += "unlimitedammo=" + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "on" : "off" ) + "\n";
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
			|| normalized == "mg" || normalized == "machinegunner" || normalized == "gunner" || normalized == "m60";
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

	function GetForwardSpawnOrigin( owner )
	{
		local eyeAngles = owner.EyeAngles();
		local forward = eyeAngles.Forward();
		local desired = owner.GetOrigin() + forward * 120;

		// Ported from the standalone line's v1.8.3 (which settled here after
		// v1.8.0/v1.8.1 tried narrowing this mask and adding a ground-re-snap
		// elsewhere - neither fixed the reported float, and the re-snap
		// actively corrupted a FinaleSpawn origin on complex geometry
		// elsewhere in MakeStationary). This trace itself never changed -
		// the real fix is MakeStationary's onGround-gated movetype below.
		local groundTrace =
		{
			start = desired + Vector( 0, 0, 96 ),
			end = desired - Vector( 0, 0, 512 ),
			mask = 16387
		};
		TraceLine( groundTrace );

		if ( "pos" in groundTrace )
			return groundTrace.pos + Vector( 0, 0, cf_soldier_spawner.floor_offset );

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
			if ( character < 5 || character > 7 )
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
		printl( "[CF Soldier Spawner][ADMINDEBUG] " + tag + " character4_freed=" + cf_soldier_spawner.character4_freed
			+ " character4_expected_holder=" + cf_soldier_spawner.character4_expected_holder
			+ " survivorSet=" + Director.GetSurvivorSet() );
		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( !player.IsSurvivor() )
				continue;

			printl( "[CF Soldier Spawner][ADMINDEBUG] " + tag + " entIndex=" + player.GetEntityIndex()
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
					printl( "[CF Finale Soldiers][DEBUG] PrepareAdminStyleExtraBotSpawn: character 4 drifted from its expected state (external interference) - re-running the vacate/claim logic." );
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
						// netprop, since their client entity isn't recreated - ported
						// from the standalone line's live-confirmed 2026-07-21 fix
						// (see that line's own history for the full ADMINDEBUG log
						// evidence). Blindly parking them on 8 like a bot/NPC holder
						// (the pre-fix code below) reproduced the exact
						// hands-disappearing bug humanVacated's char-4 target (not 8)
						// was chosen to avoid in the first place. Recognize this as
						// ALREADY vacated instead - same expected_holder bookkeeping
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
				// Ported from the standalone line's v1.2.7.9 (2026-07-20),
				// itself the end of a multi-attempt investigation (full trail in
				// DEVLOG/CHANGELOG): humanVacated lands a human holding
				// character 0 ON character 4 permanently, matching them AS this
				// roster's Bill - reusing the pre-session "artificial-claim
				// fallback" mechanism, proven hands/viewmodel-safe by a full
				// 2026-07-19 live-test pass, rather than moving them off to
				// character 8 (tried and rejected - caused a viewmodel hands
				// bug, since only humans have first-person view to desync).
				// botTransientBorrow: a bot holding character 0 gets a TRANSIENT
				// claim onto character 4 (TrackTemporarySurvivorCharacter,
				// restored ~0.25s later) rather than a permanent move - two
				// permanent targets (4 and 8) were both tried and BOTH crashed
				// admin_system.nut's third-party !kick command
				// (GetSurvivorCharacter()>3 check) when that bot was later
				// kicked, proving the crash trigger is any character value >3 on
				// a bot, not specific to 4. Per explicit user decision,
				// crash-safety was prioritized over the transient claim's known,
				// accepted cosmetic tradeoff (the bot Bill may visibly snap its
				// aim/position when a non-Bill human spawns a soldier - per
				// DEVLOG's original 2026-07-12 finding, no claim duration avoids
				// this, the reset fires synchronously off the netprop write
				// itself, so this isn't chased further). Landing a HUMAN on
				// character 4 does not carry the same crash risk:
				// admin_system.nut's kick-crash check only runs in its
				// steamid=="BOT" branch - a human target's real SteamID always
				// takes the separate "kickid" branch, which never checks
				// character.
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
				cf_soldier_spawner.Print( "Could not create an independent extra soldier bot. No survivor was converted." );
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

		local weapon = cf_soldier_spawner.FindSoldierWeapon( soldier, config );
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

	function PrepareWeapon( player, config )
	{
		local weapon = player.GetActiveWeapon();
		if ( weapon == null || !weapon.IsValid() )
			return;

		if ( "clip" in config )
			NetProps.SetPropInt( weapon, "m_iClip1", config.clip );

		if ( "reserve" in config )
		{
			local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
			if ( ammoType >= 0 )
				NetProps.SetPropIntArray( player, "m_iAmmo", config.reserve, ammoType );
		}
	},


	function FindSoldierWeapon( player, config )
	{
		local activeWeapon = player.GetActiveWeapon();
		if ( activeWeapon != null && activeWeapon.IsValid() && activeWeapon.GetClassname() == config.weapon )
			return activeWeapon;

		for ( local slot = 0; slot < 5; slot++ )
		{
			local heldWeapon = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
			if ( heldWeapon != null && heldWeapon.IsValid() && heldWeapon.GetClassname() == config.weapon )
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
		local weapon = cf_soldier_spawner.FindSoldierWeapon( player, config );
		if ( weapon == null || !weapon.IsValid() )
		{
			if ( cf_soldier_spawner.ammo_mode == "unlimited" && soldierType == "mg" )
			{
				// The M60 is discarded by L4D2 when empty because it cannot reload
				// from reserve ammo. Give this MG soldier a fresh M60 instead.
				player.GiveItem( config.weapon );
				cf_soldier_spawner.PrepareWeapon( player, config );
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
			local reserveTarget = config.reserve;
			if ( reserveTarget < config.clip )
				reserveTarget = config.clip * 4;

			if ( ammoType >= 0 && reserveAmmo < reserveTarget )
				NetProps.SetPropIntArray( player, "m_iAmmo", reserveTarget, ammoType );

			// L4D2's M60 cannot perform a normal reserve-ammo reload. Once its
			// clip is depleted, replace only that MG soldier's M60 with a fresh one.
			if ( config.weapon == "weapon_rifle_m60" && clipAmmo <= 0 )
			{
				weapon.Kill();
				player.GiveItem( config.weapon );
				cf_soldier_spawner.PrepareWeapon( player, config );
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
	function MakeStationary( player )
	{
		if ( !player.ValidateScriptScope() )
			return;

		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = player } );

		// Ported from the standalone line's v1.8.2/v1.8.3: no ground-re-snap
		// here (v1.8.2 briefly added one, v1.8.3 removed it after it locked
		// a soldier's post underground on complex geometry) - trust the
		// origin as-is, same as the walkback-knockback-recovery reference.
		local scope = player.GetScriptScope();
		scope["cf_soldier_hold_origin"] <- player.GetOrigin();
		scope["cf_soldier_had_rescue_target"] <- false;
		scope["cf_soldier_return_last_distSqr"] <- -1.0;
		scope["cf_soldier_return_stall_ticks"] <- 0;
		scope["cf_soldier_was_returning"] <- false;
		scope["cf_soldier_ledge_first_seen"] <- 0.0;
		scope["cf_soldier_ledge_rescue_attempted"] <- false;
		scope["CFSoldierGuardThink"] <- function()
		{
			// A mortal soldier can be taken over by a human. Detach immediately:
			// none of the stationary movement/state machinery may touch a player.
			if ( !IsPlayerABot( self ) )
			{
				printl( "[CF Finale Soldiers][DEBUG] Soldier bot was taken over by a human - detaching guard think." );
				AddThinkToEnt( self, null );
				return -1;
			}

			local now = Time();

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
				if ( this.cf_soldier_ledge_first_seen <= 0.0 )
				{
					this.cf_soldier_ledge_first_seen = now;
					this.cf_soldier_ledge_rescue_attempted = false;
					printl( "[CF Finale Soldiers][DEBUG] Soldier entered ledge-hang state." );
				}

				if ( !this.cf_soldier_ledge_rescue_attempted && ( now - this.cf_soldier_ledge_first_seen >= 2.0 ) )
				{
					printl( "[CF Finale Soldiers][DEBUG] Soldier self-rescuing from ledge-hang via ReviveFromIncap()." );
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
					printl( "[CF Finale Soldiers][DEBUG] ReviveFromIncap did not clear the hang flag - resuming guard anyway." );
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
				printl( "[CF Finale Soldiers][DEBUG] Soldier exited ledge-hang state (resolved cleanly)." );
				this.cf_soldier_ledge_first_seen = 0.0;
				this.cf_soldier_ledge_rescue_attempted = false;
				this.cf_soldier_hold_origin = self.GetOrigin();
				this.cf_soldier_return_last_distSqr = -1.0;
				this.cf_soldier_return_stall_ticks = 0;
			}

			// If a Hunter/Smoker/Jockey/Charger is actively pinning THIS
			// soldier (not another survivor), let it happen exactly like it
			// would for a real survivor - no fighting it. Ported from the
			// standalone line's v1.2.8.4: previously this hard-froze the
			// soldier back to its post every 0.05s DURING the pin itself,
			// which visibly fought the attacker's own carry animation (a
			// stutter/rubber-band "displacement" effect reported for
			// Charger charges). Now the pin is left completely alone while
			// active (movetype gate below forces MOVETYPE_WALK for it, same
			// as any other off-post state, so there's nothing stopping the
			// native carry/drag from moving the entity); once the pin ends,
			// the soldier is simply off-post and the walk-back-to-post
			// state machine picks it up and walks it home the same way - no
			// separate recovery code needed. This also means Jockey rides
			// now drag the soldier like a real survivor instead of staying
			// frozen in place - an accepted side effect of unifying the
			// recovery path.
			local isPinned = cf_soldier_spawner.GetPinnedAttacker( self ) != null;

			// Movement lock, re-decided every tick instead of forced
			// permanently. Ported from the standalone line's v1.8.2 (in turn
			// ported from the walkback-knockback-recovery experiment,
			// confirmed live by the user: "the moment I spawn a soldier it
			// stays on the ground"). The old permanent MOVETYPE_NONE forced
			// the instant a soldier spawned, before gravity ever got a
			// chance to settle it onto the real floor - baking in any float
			// in the computed spawn origin forever, and forcing every later
			// correction to be a hard teleport since nothing could ever fall
			// further under MOVETYPE_NONE. Now: only freeze solid
			// (MOVETYPE_NONE) once the soldier is ACTUALLY resting on the
			// ground (native FL_ONGROUND), already at its post, AND not
			// currently pinned - gravity gets to do its job first. Any
			// other tick (still falling, mid-knockback, being pinned,
			// walking back to post) runs MOVETYPE_WALK so there's something
			// for gravity/pathing/the native pin-carry to actually act on.
			// Cold Front's own soldiers fight fine under either movetype
			// while grounded, so this doesn't affect combat.
			local onGround = ( NetProps.GetPropInt( self, "m_fFlags" ) & 1 ) != 0;
			local atPost = ( "cf_soldier_hold_origin" in this )
				&& ( ( self.GetOrigin() - this.cf_soldier_hold_origin ).LengthSqr()
					<= ( cf_soldier_spawner.displacement_tolerance * cf_soldier_spawner.displacement_tolerance ) );
			local desiredMoveType = ( onGround && atPost && !isPinned ) ? 0 : 2;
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
				this.cf_soldier_mortal <- this.cf_soldier_mortal_pending;
				delete this["cf_soldier_mortal_pending"];
				printl( "[CF Finale Soldiers][DEBUG] CFSoldierGuardThink: resolved deferred mortal toggle for entIndex=" + self.GetEntityIndex() + " to " + this.cf_soldier_mortal + "." );
			}

			local desiredTeam = ( ( "cf_soldier_mortal" in this ) && this.cf_soldier_mortal ) ? 2 : 4;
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

			// While actively pinned, don't try to walk back yet - the native
			// carry/drag is in full control of the soldier's position right
			// now, and issuing a BOT_CMD_MOVE order at the same time would
			// just fight it pointlessly. Reset the stall tracker here too,
			// so the walk-back that starts the instant the pin ends begins
			// fresh instead of possibly reading as already-stalled from
			// distance changes that happened during the drag.
			if ( isPinned )
			{
				this.cf_soldier_return_last_distSqr = -1.0;
				this.cf_soldier_return_stall_ticks = 0;
				return 0.05;
			}

			// Return-to-post, ported from the standalone line's v1.8.2 (in
			// turn ported from the walkback-knockback-recovery experiment)
			// in place of the old hard-teleport displacement correction +
			// separate leash nudge (both removed - this single state
			// machine replaces them). Once already at post, just release
			// any leftover move order so native combat AI stays free to
			// fight. Otherwise, as long as nothing is actively engaging the
			// soldier (reads the engine's own m_hasVisibleThreats, never
			// interrupts a real firefight), walk it back with a real
			// BOT_CMD_MOVE order instead of teleporting - this is what
			// makes a Boomer explosion/Charger fling/Tank punch recovery
			// look like a walk-back instead of a pop. Only falls back to a
			// hard teleport if that walk genuinely stalls (fell somewhere
			// unreachable - deep water, off a tall ledge with no way to
			// climb back up, wedged on geometry) for about 6s, so a soldier
			// is never left stranded off-post forever, but a normal longer
			// route (stairs, around a railing) isn't mistaken for being
			// stuck.
			if ( atPost )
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

			if ( NetProps.GetPropInt( self, "m_hasVisibleThreats" ) )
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
			local marginSqr = cf_soldier_spawner.walkback_progress_margin * cf_soldier_spawner.walkback_progress_margin;
			if ( this.cf_soldier_return_last_distSqr >= 0 && distSqr >= this.cf_soldier_return_last_distSqr - marginSqr )
				this.cf_soldier_return_stall_ticks++;
			else
				this.cf_soldier_return_stall_ticks = 0;
			this.cf_soldier_return_last_distSqr = distSqr;

			if ( this.cf_soldier_return_stall_ticks >= cf_soldier_spawner.walkback_stall_ticks )
			{
				self.SetOrigin( this.cf_soldier_hold_origin );
				NetProps.SetPropVector( self, "m_vecAbsVelocity", Vector() );
				self.SetVelocity( Vector( 0, 0, 0 ) );
				CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = self } );
				this.cf_soldier_was_returning = false;
				this.cf_soldier_return_last_distSqr = -1.0;
				this.cf_soldier_return_stall_ticks = 0;
				return 0.2;
			}

			this.cf_soldier_was_returning = true;
			CommandABot( { cmd = DirectorScript.BOT_CMD_MOVE, pos = this.cf_soldier_hold_origin, bot = self } );
			return 0.2;
		}

		AddThinkToEnt( player, "CFSoldierGuardThink" );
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
		if ( player == null || !player.IsSurvivor() )
		{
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
		SetFakeClientConVarValue( player, "name", config.name );
		player.SetContext( "who", "Unknown", -1 );
		player.SetModel( config.model );
		player.__KeyValueFromString( "targetname", "cf_spawned_" + soldierType + "_" + spawnData.id );
		if ( player.ValidateScriptScope() )
		{
			local scope = player.GetScriptScope();
			scope["cf_soldier_bot"] <- true;
			scope["cf_soldier_mortal"] <- isMortal;
			scope["cf_soldier_type"] <- soldierType;
			scope["cf_soldier_source"] <- spawnSource;
			scope["cf_soldier_missing_weapon_ticks"] <- 0;
			scope["cf_soldier_removing"] <- false;
			scope["cf_soldier_next_assist_shot"] <- 0.0;
		}

		local activeWeapon = player.GetActiveWeapon();
		if ( activeWeapon != null && activeWeapon.IsValid() )
		{
			player.DropItem( activeWeapon.GetClassname() );
			activeWeapon.Kill();
		}

		player.GiveItem( config.weapon );
		cf_soldier_spawner.PrepareWeapon( player, config );
		cf_soldier_spawner.MakeStationary( player );

		if ( cf_soldier_spawner.spawned.find( player ) == null )
			cf_soldier_spawner.spawned.append( player );

		// Run the same narrow guard once more after setup. This catches a delayed
		// engine relocation without changing normal survivor movement.
		cf_soldier_spawner.RestoreAccidentallyTeleportedSurvivors( spawnData );

		local spawnKey = spawnData.id.tostring();
		if ( spawnKey in cf_soldier_spawner.spawn_snapshots )
			delete cf_soldier_spawner.spawn_snapshots[ spawnKey ];

		cf_soldier_spawner.spawn_busy = false;
		printl( "[CF Finale Soldiers] Spawned soldier bot: " + config.name + "." );
	},

	function SpawnAtPosition( soldierType, origin, angles, owner = null, source = "manual" )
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
			source = source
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
			cf_soldier_spawner.Print( "Could not create an independent extra soldier bot. No survivor was converted." );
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
			cf_soldier_spawner.Print( "Failed to create the survivor spawner entity." );
			return;
		}

		if ( spawnMethod == "admin" )
			printl( "[CF Soldier Spawner][ADMINDEBUG] 3_firing_spawnsurvivor requestedCharacter=" + spawnCharacter
				+ " spawnerOrigin=" + spawnerOrigin + " spawnerAngles=" + spawnerAngles );
		DoEntFire( "!self", "SpawnSurvivor", "", 0, null, spawner );
		DoEntFire( "!self", "Kill", "", 0.1, null, spawner );
		if ( spawnMethod == "admin" )
			EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.DebugLogAdminSpawnState(\"4_shortly_after_spawnsurvivor\")", 0.2 );
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ExpireSpawn(" + spawnData.id + ")", 2.0 );
	},

	function SpawnFromOwner( owner, soldierType = "rifle" )
	{
		if ( owner == null || !owner.IsSurvivor() || owner.IsDead() || owner.IsDying() )
		{
			cf_soldier_spawner.Print( "No living survivor found to spawn from." );
			return;
		}

		cf_soldier_spawner.SpawnAtPosition( soldierType, cf_soldier_spawner.GetForwardSpawnOrigin( owner ), owner.GetAngles(), owner );
	},

	function Spawn( soldierType = "rifle" )
	{
		cf_soldier_spawner.SpawnFromOwner( cf_soldier_spawner.GetSpawnOwner(), soldierType );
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
			printl( "[CF Finale Soldiers][DEBUG] CleanupSoldier refused a human-controlled entity." );
			return;
		}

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

	// !cfremove: only clears manually spawned soldiers (!cfrifle/!cfsniper/!cfmg).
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
					printl( "[CF Finale Soldiers][DEBUG] RemoveAllBySource: leaving dead mortal soldier entIndex=" + soldier.GetEntityIndex() + " untouched (corpse deletion mid-finale is unsafe)." );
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
		printl( "[CF Finale Soldiers][DEBUG] CleanupAllSpawned: " + cf_soldier_spawner.spawned.len() + " tracked entry(ies)." );

		for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
		{
			local soldier = cf_soldier_spawner.spawned[i];
			local valid = ( soldier != null && soldier.IsValid() );
			printl( "[CF Finale Soldiers][DEBUG]   [" + i + "] valid=" + valid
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
			printl( "[CF Finale Soldiers][DEBUG] CleanupAllSpawned: also found " + orphanCount + " orphaned soldier(s) via entity script scope (survived a script reload)." );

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

	// True once every alive REAL survivor (team 2, not one of our soldiers)
	// is inside the boarding trigger. An incapped survivor outside the
	// trigger keeps this false - mirroring the engine, which also waits for
	// an incapped straggler to either get rescued or bleed out before the
	// vehicle can leave (m_bAllowIncapTouch is 0 on these triggers). If NO
	// real survivor is left alive at all this returns true as well: the
	// round is a wipe either way, and converting the soldiers to team 4
	// then means a lone mortal soldier can't hold the failed-finale state
	// open after the actual team is gone.
	function AreAllRealSurvivorsAboard( trigger )
	{
		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( player == null || !player.IsValid() )
				continue;
			if ( NetProps.GetPropInt( player, "m_iTeamNum" ) != 2 )
				continue;
			if ( player.IsDead() )
				continue;
			if ( player.ValidateScriptScope() && ( "cf_soldier_bot" in player.GetScriptScope() ) )
				continue;

			if ( !cf_soldier_spawner.IsInsideTriggerBounds( trigger, player, 24 ) )
				return false;
		}

		// No alive real survivor outside the trigger - either everyone
		// boarded, or nobody's left alive (wipe); convert in both cases.
		return true;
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
		printl( "[CF Finale Soldiers][DEBUG] converting live mortal soldiers back to immortal team 4 (" + reason + ")." );
		local convertedCount = 0;

		local ConvertMortalSoldier = function( soldier )
		{
			if ( !IsPlayerABot( soldier ) )
				return false;

			if ( soldier.IsDead() )
			{
				printl( "[CF Finale Soldiers][DEBUG]   mortal soldier entIndex=" + soldier.GetEntityIndex()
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
			printl( "[CF Finale Soldiers][DEBUG]   converted mortal soldier entIndex=" + soldier.GetEntityIndex()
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

		printl( "[CF Finale Soldiers][DEBUG] converted " + convertedCount + " live mortal soldier(s) to team 4." );
	},

	events =
	{
		function OnGameEvent_player_spawn( params )
		{
			CFEnsureVSLibNotifications();
			if ( "userid" in params )
			{
				local dbgPlayer = GetPlayerFromUserID( params["userid"] );
				printl( "[CF Soldier Spawner][ADMINDEBUG] player_spawn fired userid=" + params["userid"]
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

		function OnGameEvent_player_say( params )
		{
			if ( !( "userid" in params ) || !( "text" in params ) )
				return;

			local owner = GetPlayerFromUserID( params["userid"] );
			local text = params["text"].tolower();
			local parts = split( text, " " );
			local cmd = parts[0];
			switch ( cmd )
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
			case "!cfwelcome":
			case "/cfwelcome":
				cf_soldier_spawner.ShowWelcomeMessage();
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
			cf_soldier_spawner.ResetSpawnState();
			// Genuine round boundary - safe to let character 4 be re-evaluated
			// for the new round.
			cf_soldier_spawner.character4_freed = false;
			cf_soldier_spawner.character4_expected_holder = null;
			cf_soldier_spawner.character4_classic_vacated = false;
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

__CollectEventCallbacks( ::cf_soldier_spawner.events, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener );

// Restores the last saved !cfmortal / !cfammo toggles for this fresh script
// load (new map, restart) - ported from the standalone line's v1.2.8.6, see
// that line's own history for the full "why" (silent in chat on restore,
// only visible in console via the banner below).
local savedSettings = cf_soldier_spawner.LoadSettings();
cf_soldier_spawner.mortal_mode = savedSettings.mortal;
cf_soldier_spawner.ammo_mode = savedSettings.ammo;

cf_soldier_spawner.LogBanner( "soldier", "Finale Soldiers loaded: stationary rifleman, marksman, and machinegunner bots that fight off infected. Unlimited ammo is " + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "ON" : "OFF" ) + " (saved from last toggle); use !cfammo to toggle. Mortal mode is " + ( cf_soldier_spawner.mortal_mode ? "ON" : "OFF" ) + " (saved from last toggle; soldiers are " + ( cf_soldier_spawner.mortal_mode ? "vulnerable" : "invulnerable" ) + "); use !cfmortal to toggle. Manual spawn: !cfrifle, !cfsniper, !cfmg, !cfremove. Soldier appearance comes from a separately installed Model Pack - enable exactly one (Default US Military or Canadian Military) in the Add-ons list." );
