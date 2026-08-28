//-----------------------------------------------------
// Finale Soldiers AutoSpawn
//-----------------------------------------------------
// Plain-text, per-map spawn point list. Works on any map, not just Cold Front.
// .txt, not .cfg - it has no special engine meaning here (that's only for
// files under this addon's own cfg/ root, auto-exec'd at load), it's just
// data read/written via FileToString/StringToFile. Every other addon under
// ems/ on this machine uses .txt too (even ones with a "cfg" subfolder name),
// so matching that instead of standing out as the one exception.
// File: ems/finale_soldier/<mapname>.txt - one line per soldier:
//   <type> <origin.x> <origin.y> <origin.z> <angles.x> <angles.y> <angles.z> [finale]
// The trailing "finale" token is optional and marks a FinaleSpawn point (see below).
// Lines starting with // are comments and are ignored.
//
// Workflow:
//   !cfmark <rifle|sniper|mg|shotgun>  - saves a point at your position straight to the .txt, immediately
//   !cfmarkfinale <rifle|sniper|mg|shotgun> - same, but tagged as a FinaleSpawn point (see below)
//   !cfmarkremove              - removes the saved point nearest to you (must be within 100 units), and its spawned soldier if any
//   !cfmarklist                - lists the .txt's current points
//   !cfmarkclear                - wipes every saved point for this map
//   !cfautospawn                - spawn every non-finale saved point right now (manual re-trigger)
//   !cfautospawn off/on         - disable/enable AutoSpawn for the CURRENT map only (see below)
//   !cffinalespawn               - manually trigger FinaleSpawn's saved points right now (for testing without the real event)
//   !cffinalespawn off/on       - disable/enable FinaleSpawn for the CURRENT map only (see below)
//   !cfinfo                     - shows AutoSpawn/FinaleSpawn on/off status and saved point counts for the CURRENT map
//   !cfdebug off/on             - hide/show debug-tagged console traces (normal information stays visible)
//   !cfhelp                     - reprints this command list
//
// Both off/on toggles are mute switches, not deletes: saved marks are left
// untouched on disk, so flipping back on respawns the same points with
// nothing to re-mark or restore. They're separate switches (not one) because
// a map's reinforcement squad doesn't always ride the FinaleSpawn path - Cold
// Stream (c13m4_cutthroatcreek)'s default points have no "finale" tag (see
// FINALE_DEFAULT_POINTS below) since that map's finale-vehicle trigger range
// was too unreliable to gate on, so its reinforcements are plain AutoSpawn
// points instead. Disabling reinforcements there means !cfautospawn off, not
// !cffinalespawn off - check FINALE_DEFAULT_POINTS if unsure which a given
// map uses.
//
// Both toggles read/write ONE shared config file: ems/finale_soldier/
// campaign_config.txt, one line per map: "<mapname>=<word1>,<word2>", words
// are "autospawn" and/or "finalespawn" (any order, comma-separated, no
// spaces). A map's line is exhaustive - only the words present are enabled,
// leaving a word out turns that feature off for that map. A map not listed
// in the file at all defaults to BOTH enabled (today's behavior, unchanged).
// An empty value ("c2m5_concert=") means both off. This file is meant to be
// hand-edited directly (e.g. to configure every campaign at once without
// loading into each map) as much as set via the in-game !cfautospawn/
// !cffinalespawn off/on commands - both paths read and write the exact same
// file, so they can never drift out of sync with each other. Lines starting
// with // are comments and are ignored; a malformed line (missing "=", or an
// unrecognized word) is skipped with a console debug warning naming the line
// and the problem - it never blocks the rest of the file from loading. A
// clean load also prints a one-line "N map(s) configured, 0 errors" summary.
// All of this goes to the dedicated server console only (printl), never
// player chat - deliberately unobtrusive, and safe on a cold map load before
// any player has even connected yet.
// The .txt is also read automatically on every map load AND every round
// restart (OnGameEvent_round_start_post_nav - fires after real survivors
// have settled, not the earlier round_start), so it autospawns with no
// commands at all. You can hand-edit or delete lines directly in the .txt.
//
// FinaleSpawn (Feature 2): points saved with !cfmarkfinale are held back at
// round start - they only spawn when the map's rescue vehicle/chopper becomes
// ready to board (OnGameEvent_finale_vehicle_ready), simulating reinforcements
// arriving for the extraction. They are removed again when the vehicle leaves
// (OnGameEvent_finale_vehicle_leaving), simulating them boarding with the
// survivors instead of standing there through the escape cutscene. These two
// event names were confirmed live on 2026-07-11 - console still prints
// "[CF AutoSpawn][DEBUG] ..." on every finale_* event for visibility.
//
// Some finales (Dark Carnival's stadium chopper) randomly pick between
// multiple possible extraction points. Mark every possible spot with
// !cfmarkfinale. For maps listed in FINALE_SIDE_DETECTORS, the real side is
// detected exactly - by hooking the vanilla map's own logic_relay OnTrigger
// output for each candidate side, verified against the map's own compiled
// entity data, no guessing involved (see CHANGELOG for how Dark Carnival's
// were verified). Every other map has only one real rescue spot, so every
// !cfmarkfinale point just spawns immediately, the instant the vehicle is
// ready - no proximity guessing, no waiting on anyone to get close first.
// An earlier version used a survivor-proximity heuristic (closest mark to
// the team wins, polling until confident) as a fallback for maps without an
// exact detector, but that's no longer needed now that exact detection is
// confirmed working, and it delayed the spawn if the team was scattered.

if ( !( "cf_autospawn" in getroottable() ) )
	::cf_autospawn <- null;

::cf_autospawn =
{
	cache = {},
	spawn_queue = [],

	// Retries spent on the point currently at the head of spawn_queue.
	// A spawn can be REFUSED rather than fail - the slot budget, or (v1.5.2)
	// the survivor roster not being built yet in the first seconds of a map -
	// and a refused point has to stay queued and come back, or a marked
	// soldier silently goes missing for the round. Reset on every accepted
	// spawn and every queue reset.
	queue_retries = 0,

	queue_retry_limit = 20,

	// Perf 2026-07-24: see LoadCampaignConfig's own comment - a short TTL
	// cache, not a permanent one, so a disk hand-edit still shows up within
	// about a second instead of needing a map restart.
	campaign_config_cache = null,
	campaign_config_cache_time = 0.0,
	CAMPAIGN_CONFIG_CACHE_TTL = 1.0,
	finale_spawned = false,
	finale_despawn_pending = false,
	finale_mortal_watch_active = false,

	// v1.7.0 boarding-watch state: the last-resort net described on
	// UpdateFinaleFollowerStall.
	finale_stall_samples = null,
	finale_stall_since = 0.0,

	FINALE_CLUSTER_TOLERANCE = 1500,

	// Exact per-map finale-side detection, for random-pick finales where the
	// generic survivor-proximity guess can't fully disambiguate (see
	// SpawnFinaleSaved). Only add a map here once its relay names/anchors are
	// confirmed against the map's own compiled entity data (BSP entity lump),
	// not guessed - see CHANGELOG for how Dark Carnival's were verified.
	// relays: {side -> vanilla logic_relay targetname whose OnTrigger output
	//   only actually fires for the side the map randomly picked}.
	// anchors: {side -> a reference Vector on that side}, used only to decide
	//   which of the user's own !cfmarkfinale points belong to the detected
	//   side once it's known.
	FINALE_SIDE_DETECTORS =
	{
		c2m5_concert =
		{
			relays = { left = "stadium_exit_left_relay", right = "stadium_exit_right_relay" }
			anchors = { left = Vector( -1146.87, 2666.87, 48.0 ), right = Vector( -3418.0, 3008.0, -4.57 ) }
		}
	},
	detected_finale_side = null,
	side_detector_hooked = false,

	// Shared between the load-time "Loaded" announce and !cfhelp, so the two
	// can never drift out of sync with each other.
	HELP_TEXT = "Access: local server host or configured Admin System admins only. Commands: !cfmark <rifle|sniper|mg|shotgun>, !cfmarkfinale <rifle|sniper|mg|shotgun>, !cfmarklist, !cfmarkremove, !cfmarkclear, !cfmarkvehicle, !cfmarkvehicleclear, !cfautospawn, !cfautospawn off/on, !cffinalespawn, !cffinalespawn off/on, !cfshowmarks, !cfshowmarks off/on, !cfdelete, !cfammo, !cfmortal, !cfnorevive, !cfslots, !cfslots <number|auto>, !cfreserve, !cfreserve <number|auto>, !cfdebug off/on, !cfmenu, !cfnumpad, !cfwelcome, !cfinfo, !cfhelp.",

	// Out-of-the-box FinaleSpawn points, one entry per known map, in the same
	// plain-text line format as the live .txt ("type x y z px py pz finale").
	// LoadMarks() writes one of these out to ems/finale_soldier/<map>.txt the
	// FIRST time that file doesn't exist yet (fresh install, never marked
	// before) so the addon has working FinaleSpawn reinforcements out of the
	// box with zero setup. After that first write it's a normal .txt like any
	// other - !cfmarkclear/!cfmarkremove/hand-edits all stick and are never
	// overwritten, since this table is only ever consulted when the file is
	// still missing. Sourced from "default finale spawns/<map>.txt" in the
	// project root (2026-07-12).
	FINALE_DEFAULT_POINTS =
	{
		c2m5_concert = "sniper -3567.26 2847.79 -68.3343 0 -10.7199 0 finale\nrifle -3538.6 3184.27 -82.6657 0 -109.059 0 finale\nmg -3626.98 3011.01 -38.4757 0 -1.03011 0 finale\nsniper -1244.99 2475.64 -29.5115 0 -24.276 0 finale\nrifle -982.89 2765.13 -38.6416 0 -108.866 0 finale\nmg -1022.49 2586.74 7.62234 0 -173.814 0 finale\n",
		c8m5_rooftop = "mg 7503.66 8540.29 6056.03 0 179.366 0 finale\nrifle 7405.97 8778.42 6056.03 0 -154.279 0 finale\nsniper 7329.5 8519.31 6056.03 0 179.204 0 finale\n",
		c3m4_plantation = "mg 1394.27 4185.79 -18.7675 0 -81.8338 0 finale\nrifle 1715.85 4195.84 -22.0232 0 -96.8577 0 finale\nsniper 1518.48 4214.42 -17.7674 0 -80.686 0 finale\n",
		c4m5_milltown_escape = "sniper -7261.26 7599.62 128.031 0 -6.6904 0 finale\nrifle -7111.95 7440.64 115.094 0 -3.61318 0 finale\nmg -7114.16 7860.57 113.924 0 -5.77379 0 finale\n",
		c5m5_bridge = "rifle 7615.23 3674.61 168.031 0 -13.3143 0 finale\nmg 7756 3580.23 176.031 0 -0.674292 0 finale\nsniper 7643.19 3370.33 176.031 0 2.01015 0 finale\n",
		c10m5_houseboat = "mg 2824.21 -4967 -219.969 0 83.2466 0 finale\nrifle 2488.84 -4964.7 -219.969 0 91.7578 0 finale\nsniper 2873.27 -5204.19 -171.969 0 86.4241 0 finale\n",
		c12m5_cornfield = "rifle 7221.51 632.825 199.046 0 157.263 0 finale\nsniper 7312.46 398.67 196.719 0 178.279 0 finale\nmg 7114.34 424 196.719 0 157.756 0 finale\n",
		c13m4_cutthroatcreek = "rifle -1231.4 4687.45 468.031 0 -47.6639 0\nsniper -1230.63 4881.5 468.031 0 -29.6592 0\nmg -1096.03 5025.97 316.031 0 -86.4889 0\n",
		c14m2_lighthouse = "mg -4814.27 4983.25 -93.6109 0 -7.37344 0 finale\nsniper -4837.86 5759.82 -92.9688 0 -44.0727 0 finale\nrifle -4200.81 5087.78 -91.786 0 -11.6604 0 finale\nmg -4507.79 5962.18 -44.9688 0 -57.6097 0 finale\n"
	},

	// Default hand-placed FinaleSpawn vehicle-arrival anchors (see
	// LoadVehicleAnchorOverrides below and GetVehicleAnchor's own comment)
	// for the specific maps this addon's own history already found the
	// generic boarding-trigger-floor auto-detection imperfect on: Cold
	// Stream's cornfield finale, The Parish's bridge convoy (a soldier could
	// get trapped somewhere its BOT_CMD_MOVE walk couldn't escape), and Hard
	// Rain's milltown escape boat (overlaps the soldier with the hull).
	// Deliberately only these 3 maps, not every finale - every other map's
	// generic detection is already working fine, and a hand-placed anchor
	// here is a targeted fix for a confirmed problem, not a blanket
	// override. Sourced from "default finale spawns/vehicle_anchors.txt" in
	// the project root. Same one-time seed-on-first-load pattern
	// LoadCampaignConfig already uses for campaign_config.txt - see
	// LoadVehicleAnchorOverrides for where this gets written to the real
	// file.
	DEFAULT_VEHICLE_ANCHORS =
	{
		c12m5_cornfield = "7297.55 524.715 250.124 0 -152.401 0",
		c5m5_bridge = "7460.58 3638.3 201.98 0 -69.171 0",
		c4m5_milltown_escape = "-7274.1 7689.97 142.031 0 2.20898 0"
	},

	function MapName()
	{
		return Director.GetMapName();
	},

	function CfgPath( map )
	{
		return "finale_soldier/" + map + ".txt";
	},

	function CampaignConfigPath()
	{
		return "finale_soldier/campaign_config.txt";
	},

	// One shared, hand-editable file covering both AutoSpawn and FinaleSpawn,
	// per map: "<mapname>=<word1>,<word2>", words are "autospawn"/
	// "finalespawn". A map's line is exhaustive - a feature is enabled only
	// if its word is present. A map not listed at all defaults to BOTH
	// enabled (unchanged from stock behavior). Kept separate from the per-map
	// .txt (which holds the actual soldier points) so toggling this never
	// touches saved marks - flip a feature back on and the same points spawn
	// again with nothing to re-mark or restore.
	//
	// Malformed lines (missing "=", unrecognized word) are skipped with a
	// console warning naming the line/problem, never blocking the rest of
	// the file - one typo shouldn't cost every other campaign its config. A
	// clean load also prints a short "N map(s) configured, M error(s)"
	// summary. Console only (printl), never player chat - this can run
	// before any player has connected on a cold map load, and is meant to be
	// unobtrusive either way.
	//
	// Perf 2026-07-24: this was originally documented as deliberately
	// uncached ("small and checked infrequently - round start, vehicle-ready
	// event, manual commands"), written before !cfmenu's live dynamic labels
	// (GetDynamicLabel, cf_textmenu.nut) existed - those call
	// IsFeatureEnabledForMap() (below), which called this, on EVERY HUD
	// redraw while the AutoSpawn/FinaleSpawn Toggle menu is open, turning
	// "infrequent" into "as fast as VSLib redraws the HUD," a real
	// FileToString + full re-parse + printl on every single frame that
	// happens. Short TTL cache instead of the two extremes (permanent cache
	// vs. no cache): CAMPAIGN_CONFIG_CACHE_TTL (1s) is far below "checked
	// infrequently" so a hand-edit still lands within about a second, but
	// comfortably eats an open menu's redraw rate. A live !cfautospawn/
	// !cffinalespawn off/on toggle (SetFeatureEnabledForMap) updates the
	// cache immediately itself rather than waiting out the TTL, so a
	// player's own command still feels instant.
	function LoadCampaignConfig()
	{
		local now = Time();
		if ( cf_autospawn.campaign_config_cache != null
			&& ( now - cf_autospawn.campaign_config_cache_time ) < cf_autospawn.CAMPAIGN_CONFIG_CACHE_TTL )
			return cf_autospawn.campaign_config_cache;

		local config = {};
		local contents = FileToString( cf_autospawn.CampaignConfigPath() );

		// First run ever: seed one explicit line per built-in default map
		// ("autospawn,finalespawn" - today's implicit default, made
		// visible), same one-time-write-then-never-again trick LoadMarks
		// already uses for FINALE_DEFAULT_POINTS. Reusing that table's keys
		// (instead of a separate hardcoded map list) keeps the two seed
		// lists from drifting apart. Toggle commands (!cfautospawn/
		// !cffinalespawn off/on) can only flip the map you're CURRENTLY
		// standing on - this seed lets you hand-edit multiple maps' state
		// at once from the file without having to travel to each one.
		if ( contents == null )
		{
			local text = "";
			foreach ( map, _ in cf_autospawn.FINALE_DEFAULT_POINTS )
				text += map + "=autospawn,finalespawn\n";

			StringToFile( cf_autospawn.CampaignConfigPath(), text );
			contents = text;

			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] No campaign_config.txt found - seeded default (9 built-in maps, everything on) to ems/finale_soldier/campaign_config.txt." );
		}

		local totalMaps = 0;
		local errorCount = 0;

		if ( contents != null )
		{
			local lineNum = 0;
			foreach ( rawLine in split( contents, "\n" ) )
			{
				lineNum++;
				local line = rawLine.tolower();

				if ( line.len() < 2 || line.slice( 0, 2 ) == "//" )
					continue;

				local parts = split( line, "=" );
				if ( parts.len() < 1 || parts[0].len() == 0 )
				{
					cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] campaign_config.txt line " + lineNum + " (\"" + rawLine + "\") missing a map name/\"=\" - skipping." );
					errorCount++;
					continue;
				}

				local mapName = parts[0];
				local valuePart = ( parts.len() > 1 ) ? parts[1] : "";
				local features = {};

				if ( valuePart.len() > 0 )
				{
					foreach ( word in split( valuePart, "," ) )
					{
						if ( word == "autospawn" || word == "finalespawn" )
							features[ word ] <- true;
						else if ( word.len() > 0 )
						{
							cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] campaign_config.txt line " + lineNum + ": unrecognized value \"" + word + "\" for map \"" + mapName + "\" - ignoring that value." );
							errorCount++;
						}
					}
				}

				config[ mapName ] <- features;
				totalMaps++;
			}
		}

		cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] campaign_config.txt loaded: " + totalMaps + " map(s) configured, " + errorCount + " error(s)." );

		cf_autospawn.campaign_config_cache <- config;
		cf_autospawn.campaign_config_cache_time <- now;
		return config;
	},

	function IsFeatureEnabledForMap( feature, map )
	{
		local config = cf_autospawn.LoadCampaignConfig();
		if ( !( map in config ) )
			return true;

		return ( feature in config[ map ] );
	},

	function SetFeatureEnabledForMap( feature, map, enabled )
	{
		local config = cf_autospawn.LoadCampaignConfig();

		local features;
		if ( map in config )
			features = config[ map ];
		else
			// Wasn't listed yet - expand the implicit "both enabled" default
			// into an explicit line before applying this one change, so
			// flipping one feature off doesn't silently also turn the other
			// one off.
			features = { autospawn = true, finalespawn = true };

		if ( enabled )
			features[ feature ] <- true;
		else if ( feature in features )
			delete features[ feature ];

		config[ map ] <- features;

		local text = "";
		foreach ( m, feats in config )
		{
			local words = [];
			foreach ( key, _ in feats )
				words.append( key );

			local wordList = "";
			foreach ( i, word in words )
				wordList += ( i > 0 ? "," : "" ) + word;

			text += m + "=" + wordList + "\n";
		}

		StringToFile( cf_autospawn.CampaignConfigPath(), text );

		// Refresh the cache immediately with the value just written, instead
		// of waiting out CAMPAIGN_CONFIG_CACHE_TTL - a player's own toggle
		// command should never feel delayed by the perf cache above it.
		cf_autospawn.campaign_config_cache <- config;
		cf_autospawn.campaign_config_cache_time <- Time();
	},

	// v1.2.8: marks can now optionally save a specific weapon choice, not
	// just class - a "weapon" token was inserted before "finale" in the
	// line format: "type x y z ax ay az [weapon] [finale]". Backward
	// compatible with every pre-v1.2.8 saved file (and the FINALE_DEFAULT_
	// POINTS seed blobs, never rewritten to the new format): the literal
	// token "finale" at index 7 is unambiguous - a real weapon classname
	// never equals that string - so an old-format line with no weapon field
	// at all still parses exactly as before (weapon stays null = random).
	function ParseLine( line )
	{
		if ( line.len() < 2 || line.slice( 0, 2 ) == "//" )
			return null;

		local parts = split( line, " " );
		if ( parts.len() < 7 )
			return null;

		local weapon = null;
		local finale = false;
		if ( parts.len() > 7 )
		{
			if ( parts[7] == "finale" )
			{
				// Old-format line: no weapon field, just the finale flag.
				finale = true;
			}
			else
			{
				// New-format line: parts[7] is the weapon choice ("random"
				// is stored explicitly by FormatLine below, but is treated
				// identically to "not present" here - both mean null/random).
				weapon = ( parts[7] == "random" ) ? null : parts[7];
				if ( parts.len() > 8 && parts[8] == "finale" )
					finale = true;
			}
		}

		return {
			type = cf_soldier_spawner.NormalizeType( parts[0] ),
			origin = Vector( parts[1].tofloat(), parts[2].tofloat(), parts[3].tofloat() ),
			angles = QAngle( parts[4].tofloat(), parts[5].tofloat(), parts[6].tofloat() ),
			finale = finale,
			weapon = weapon
		};
	},

	function FormatLine( point )
	{
		local line = point.type + " " + point.origin.x + " " + point.origin.y + " " + point.origin.z
			+ " " + point.angles.x + " " + point.angles.y + " " + point.angles.z;
		// Always written going forward (even "random") so a re-saved file
		// never needs the old ambiguous no-weapon-field form again - see
		// ParseLine's comment for why old files without it still work fine.
		line += " " + ( ( ( "weapon" in point ) && point.weapon != null ) ? point.weapon : "random" );
		if ( ( "finale" in point ) && point.finale )
			line += " finale";
		return line;
	},

	// Reads the .txt fresh from disk (so hand-edits are picked up) unless a
	// cached copy already exists for this map and forceReload isn't set.
	function LoadMarks( map, forceReload = false )
	{
		if ( !forceReload && ( map in cf_autospawn.cache ) )
			return cf_autospawn.cache[ map ];

		local points = [];
		local contents = FileToString( cf_autospawn.CfgPath( map ) );
		if ( contents == null && ( map in cf_autospawn.FINALE_DEFAULT_POINTS ) )
		{
			contents = cf_autospawn.FINALE_DEFAULT_POINTS[ map ];
			StringToFile( cf_autospawn.CfgPath( map ), contents );
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] No saved .txt found for " + map + " - seeded default FinaleSpawn points to ems/finale_soldier/" + map + ".txt." );
		}

		if ( contents != null )
		{
			foreach ( line in split( contents, "\n" ) )
			{
				local point = cf_autospawn.ParseLine( line );
				if ( point != null )
					points.append( point );
			}
		}

		cf_autospawn.cache[ map ] <- points;
		return points;
	},

	function SaveMarks( map, points )
	{
		local text = "";
		foreach ( point in points )
			text += cf_autospawn.FormatLine( point ) + "\n";

		StringToFile( cf_autospawn.CfgPath( map ), text );
		cf_autospawn.cache[ map ] <- points;
	},

	function VehicleAnchorCfgPath()
	{
		return "finale_soldier/vehicle_anchors.txt";
	},

	// Per-map hand-tuned override for FinaleSpawn's vehicle-arrival anchor
	// (see GetVehicleAnchor). The generic boarding-trigger-floor detection
	// works well on most maps but is real-world confirmed imperfect on
	// others - Hard Rain's milltown escape boat overlaps the soldier with
	// the hull, The Parish's bridge convoy sometimes traps one soldier
	// somewhere its BOT_CMD_MOVE walk can't escape (live-tested 2026-07-21).
	// This table lets a map get an exact, hand-placed anchor instead
	// (!cfmarkvehicle) without needing per-map code - the same "mark a spot,
	// save it to a plain-text file" pattern this whole addon already uses
	// for soldier spawn points, just for the vehicle-arrival spot instead.
	// Also the answer for custom maps: a custom finale's rescue vehicle
	// won't have a hand-verified detector or necessarily a clean generic
	// trigger match either - marking it directly always works regardless.
	//
	// One line per key: "<key> x y z px py pz". key is the plain map name,
	// or "<map>:<side>" for a multi-spot finale - see
	// CurrentVehicleAnchorKey(). Whether soldiers crouch here is decided
	// automatically at spawn time by a real clearance trace (see
	// cf_soldier_spawner.NeedsCrouchAt), not stored per mark - a manual
	// crouch tag was tried and live-tested 2026-07-21 as not what the user
	// wanted ("crouching should be automatic... when they are on a vehicle
	// that is not suitable for standing up"), removed in favor of the trace.
	//
	// Always reads fresh from disk, no cache - same reasoning as
	// LoadCampaignConfig (small file, checked only at FinaleSpawn trigger
	// time, a hand-edit or a fresh !cfmarkvehicle should take effect
	// immediately without a map restart).
	//
	// FIRST time this file doesn't exist yet (fresh install, nobody has ever
	// !cfmarkvehicle'd anything): seed DEFAULT_VEHICLE_ANCHORS to the real
	// file immediately, same one-time-write-then-never-again trick
	// LoadCampaignConfig already uses for campaign_config.txt - so Cold
	// Stream/The Parish/Hard Rain get a working hand-placed anchor out of
	// the box with zero setup, visible and hand-editable on disk from the
	// very first load, not just an in-memory fallback. After that first
	// write it's a normal .txt like any other - !cfmarkvehicle/
	// !cfmarkvehicleclear/hand-edits all stick and are never overwritten,
	// since this table is only ever consulted when the file is still
	// missing.
	function LoadVehicleAnchorOverrides()
	{
		local overrides = {};
		local contents = FileToString( cf_autospawn.VehicleAnchorCfgPath() );

		if ( contents == null )
		{
			local text = "";
			foreach ( map, line in cf_autospawn.DEFAULT_VEHICLE_ANCHORS )
				text += map + " " + line + "\n";

			StringToFile( cf_autospawn.VehicleAnchorCfgPath(), text );
			contents = text;

			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] No vehicle_anchors.txt found - seeded default hand-placed anchors (Cold Stream, The Parish, Hard Rain) to ems/finale_soldier/vehicle_anchors.txt." );
		}

		foreach ( rawLine in split( contents, "\n" ) )
		{
			if ( rawLine.len() < 2 || rawLine.slice( 0, 2 ) == "//" )
				continue;

			local parts = split( rawLine, " " );
			if ( parts.len() < 7 )
				continue;

			overrides[ parts[0] ] <-
			{
				origin = Vector( parts[1].tofloat(), parts[2].tofloat(), parts[3].tofloat() ),
				angles = QAngle( parts[4].tofloat(), parts[5].tofloat(), parts[6].tofloat() )
			};
		}

		return overrides;
	},

	function SaveVehicleAnchorOverrides( overrides )
	{
		local text = "";
		foreach ( key, entry in overrides )
		{
			text += key + " " + entry.origin.x + " " + entry.origin.y + " " + entry.origin.z
				+ " " + entry.angles.x + " " + entry.angles.y + " " + entry.angles.z + "\n";
		}
		StringToFile( cf_autospawn.VehicleAnchorCfgPath(), text );
	},

	// The override table's key is the plain map name for a normal
	// single-spot finale, or "<map>:<side>" for a map listed in
	// FINALE_SIDE_DETECTORS (Dark Carnival's random left/right chopper,
	// etc.) - a single map-wide override can't be correct on a map with
	// more than one real rescue spot, the SAME reason FINALE_SIDE_DETECTORS
	// itself exists instead of one anchor Vector per map.
	//
	// Returns null when the current map has multiple possible spots and the
	// real one hasn't actually fired yet (cf_autospawn.detected_finale_side
	// still null) - there's no way to know which side a mark taken right
	// now would even belong to, so callers must refuse to mark/clear in
	// that state rather than silently guessing wrong.
	function CurrentVehicleAnchorKey()
	{
		local map = cf_autospawn.MapName();
		if ( !( map in cf_autospawn.FINALE_SIDE_DETECTORS ) )
			return map;

		if ( cf_autospawn.detected_finale_side == null )
			return null;

		return map + ":" + cf_autospawn.detected_finale_side;
	},

	function MarkVehicleAnchor( owner )
	{
		// Dead callers are allowed, like every other command in this addon.
		// The position is resolved by GetCommandOrigin, which gives your feet
		// while alive and the ground point under your view once you are not.
		if ( owner == null )
			return;
		if ( !owner.IsSurvivor() )
		{
			cf_soldier_spawner.PrivatePrint( owner, "Only a survivor can save a mark." );
			return;
		}

		local key = cf_autospawn.CurrentVehicleAnchorKey();
		if ( key == null )
		{
			cf_soldier_spawner.Print( "This map has multiple possible rescue spots and the real one hasn't been detected yet - mark once the vehicle has actually arrived, not before." );
			return;
		}

		local overrides = cf_autospawn.LoadVehicleAnchorOverrides();
		local anchorOrigin = cf_soldier_spawner.GetCommandOrigin( owner );
		if ( anchorOrigin == null )
			return;
		overrides[ key ] <- { origin = anchorOrigin, angles = cf_soldier_spawner.GetCommandAngles( owner ) };
		cf_autospawn.SaveVehicleAnchorOverrides( overrides );

		cf_soldier_spawner.Print( "Saved a FinaleSpawn vehicle-arrival anchor for " + key
			+ " - soldiers will now spawn exactly here instead of the auto-detected boarding trigger. Crouching (if needed) is detected automatically, nothing to specify." );
	},

	function ClearVehicleAnchor()
	{
		local key = cf_autospawn.CurrentVehicleAnchorKey();
		if ( key == null )
		{
			cf_soldier_spawner.Print( "This map has multiple possible rescue spots and the real one hasn't been detected yet - nothing to clear until the vehicle has actually arrived." );
			return;
		}

		local overrides = cf_autospawn.LoadVehicleAnchorOverrides();
		if ( !( key in overrides ) )
		{
			cf_soldier_spawner.Print( "No vehicle-arrival anchor override saved for " + key + " - already using auto-detection." );
			return;
		}

		delete overrides[ key ];
		cf_autospawn.SaveVehicleAnchorOverrides( overrides );
		cf_soldier_spawner.Print( "Cleared the vehicle-arrival anchor override for " + key + " - back to auto-detection." );
	},

	// forcedWeapon (v1.2.8): null (default) saves the mark as random, same
	// as before. A specific weapon classname saves that exact choice -
	// used by the textmenu's per-class weapon-choice mark submenus (see
	// cf_textmenu.nut's "markweapon"/"markweaponfinale" commands).
	function Mark( owner, soldierType, finale = false, forcedWeapon = null )
	{
		// Dead callers are allowed, like every other command in this addon.
		// The position is resolved by GetCommandOrigin, which gives your feet
		// while alive and the ground point under your view once you are not.
		if ( owner == null )
			return;
		if ( !owner.IsSurvivor() )
		{
			cf_soldier_spawner.PrivatePrint( owner, "Only a survivor can save a mark." );
			return;
		}

		if ( !cf_soldier_spawner.IsValidTypeToken( soldierType ) )
		{
			cf_soldier_spawner.Print( "Invalid soldier type \"" + soldierType + "\". Use rifle, sniper, mg, or shotgun." );
			return;
		}

		local markOrigin = cf_soldier_spawner.GetCommandOrigin( owner );
		if ( markOrigin == null )
			return;

		local map = cf_autospawn.MapName();
		local points = cf_autospawn.LoadMarks( map );
		local point = {
			type = cf_soldier_spawner.NormalizeType( soldierType ),
			origin = markOrigin,
			angles = cf_soldier_spawner.GetCommandAngles( owner ),
			finale = finale,
			weapon = forcedWeapon
		};
		points.append( point );
		cf_autospawn.SaveMarks( map, points );

		local label = finale ? " (FinaleSpawn)" : "";
		cf_soldier_spawner.Print( "Saved " + point.type + " spawn #" + points.len() + label + " for " + map + " to ems/finale_soldier/" + map + ".txt." );
	},

	function ListMarks()
	{
		local map = cf_autospawn.MapName();
		local points = cf_autospawn.LoadMarks( map, true );

		local regularPoints = [];
		local finalePoints = [];
		foreach ( point in points )
		{
			if ( ( "finale" in point ) && point.finale )
				finalePoints.append( point );
			else
				regularPoints.append( point );
		}

		cf_soldier_spawner.Print( "Saved points for " + map + ": " + points.len() + " total ("
			+ regularPoints.len() + " AutoSpawn, " + finalePoints.len() + " FinaleSpawn)." );

		printl( "-- AutoSpawn marks (" + regularPoints.len() + ") --" );
		for ( local i = 0; i < regularPoints.len(); i++ )
		{
			local point = regularPoints[i];
			printl( "  [" + i + "] " + point.type + " origin=" + point.origin + " angles=" + point.angles );
		}

		printl( "-- FinaleSpawn marks (" + finalePoints.len() + ") --" );
		for ( local i = 0; i < finalePoints.len(); i++ )
		{
			local point = finalePoints[i];
			printl( "  [" + i + "] " + point.type + " origin=" + point.origin + " angles=" + point.angles );
		}
	},

	// Quick status check, distinct from ListMarks(): on/off + counts only, no
	// per-point coordinate dump - ListMarks stays the tool for that.
	function ShowInfo()
	{
		local map = cf_autospawn.MapName();
		local autospawnOn = cf_autospawn.IsFeatureEnabledForMap( "autospawn", map );
		local finalespawnOn = cf_autospawn.IsFeatureEnabledForMap( "finalespawn", map );

		local points = cf_autospawn.LoadMarks( map, true );
		local autoCount = 0;
		local finaleCount = 0;
		foreach ( point in points )
		{
			if ( ( "finale" in point ) && point.finale )
				finaleCount++;
			else
				autoCount++;
		}

		local vehicleAnchorKey = cf_autospawn.CurrentVehicleAnchorKey();
		local vehicleOverrides = cf_autospawn.LoadVehicleAnchorOverrides();
		local vehicleAnchorText;
		if ( vehicleAnchorKey == null )
			vehicleAnchorText = "side not detected yet";
		else
		{
			local isMarked = ( vehicleAnchorKey in vehicleOverrides );
			// Crouch is always live-computed (a real clearance trace, see
			// NeedsCrouchAt), never stored per mark - shown here for
			// visibility only, not read from the override file.
			local anchor = cf_autospawn.GetVehicleAnchor();
			local crouchNote = ( anchor != null && anchor.needsCrouch ) ? " (crouching)" : "";
			vehicleAnchorText = isMarked
				? ( "marked" + crouchNote + " (" + vehicleAnchorKey + ")" )
				: ( "auto-detected" + crouchNote );
		}

		cf_soldier_spawner.Print( "CF AutoSpawn info for " + map + ": AutoSpawn "
			+ ( autospawnOn ? "ON" : "OFF" ) + " (" + autoCount + " point(s)), FinaleSpawn "
			+ ( finalespawnOn ? "ON" : "OFF" ) + " (" + finaleCount + " point(s)), vehicle anchor "
			+ vehicleAnchorText + ", Mortal "
			+ ( cf_soldier_spawner.mortal_mode ? "ON" : "OFF" ) + ", No-revive "
			+ ( cf_soldier_spawner.no_revive_mode ? "ON" : "OFF" ) + ", Unlimited ammo "
			+ ( cf_soldier_spawner.ammo_mode == "unlimited" ? "ON" : "OFF" ) + "." );
	},

	function ClearMarks()
	{
		local map = cf_autospawn.MapName();
		cf_autospawn.SaveMarks( map, [] );
		cf_soldier_spawner.Print( "Cleared every saved autospawn point for " + map + "." );
	},

	function RemoveNearestMark( owner, maxDistance = 500 )
	{
		if ( owner == null )
			return;
		if ( !owner.IsSurvivor() )
		{
			cf_soldier_spawner.PrivatePrint( owner, "Only a survivor can remove a mark." );
			return;
		}

		local map = cf_autospawn.MapName();
		local points = cf_autospawn.LoadMarks( map, true );
		if ( points.len() == 0 )
		{
			cf_soldier_spawner.Print( "No saved points to remove." );
			return;
		}

		// "Nearest to me" - and once you are dead, nearest to what you are
		// looking at, since your body is no longer where you are.
		local origin = cf_soldier_spawner.GetCommandOrigin( owner );
		if ( origin == null )
			return;
		local nearestIndex = 0;
		local nearestDistSqr = ( points[0].origin - origin ).LengthSqr();

		for ( local i = 1; i < points.len(); i++ )
		{
			local distSqr = ( points[i].origin - origin ).LengthSqr();
			if ( distSqr < nearestDistSqr )
			{
				nearestDistSqr = distSqr;
				nearestIndex = i;
			}
		}

		local maxDistanceSqr = maxDistance * maxDistance;
		if ( nearestDistSqr > maxDistanceSqr )
		{
			local distance = sqrt( nearestDistSqr );
			cf_soldier_spawner.Print( "Nearest saved point is " + distance.tointeger() + " units away - walk within " + maxDistance + " units of it to remove it." );
			return;
		}

		local removed = points[ nearestIndex ];
		points.remove( nearestIndex );
		cf_autospawn.SaveMarks( map, points );

		local distance = sqrt( nearestDistSqr );
		local removedSource = ( ( "finale" in removed ) && removed.finale ) ? "finale" : "auto";
		local soldierRemoved = cf_soldier_spawner.RemoveNearestSoldierAt( removed.origin, 40000, removedSource );

		local message = "Removed " + removed.type + " mark #" + nearestIndex + " (" + distance.tointeger() + " units away)";
		message += soldierRemoved ? " and its spawned soldier." : " (no spawned soldier was standing there).";
		message += " " + points.len() + " point(s) left.";
		cf_soldier_spawner.Print( message );
	},

	// On a truly fresh map load (not a restart), round_start_post_nav can
	// still fire before any real survivor has actually connected/spawned in
	// yet. cf_soldier_spawner.SpawnAtPosition needs a real survivor to stage
	// the admin-method spawn against, so wait for one instead of firing on a
	// blind fixed delay that worked for warm restarts but not a cold start.
	function SpawnSavedWhenReady( attemptsLeft = 15 )
	{
		if ( attemptsLeft > 0 )
		{
			if ( cf_soldier_spawner.GetSpawnOwner() == null )
			{
				EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.SpawnSavedWhenReady(" + ( attemptsLeft - 1 ) + ")", 1.0 );
				return;
			}

			// Live-confirmed 2026-07-29 (The Last Stand finale, console.log):
			// round_start_post_nav calls CleanupAllSpawned() immediately before
			// this, but CleanupSoldier removes each old soldier through a
			// 0.1s-deferred Kill input - so on a same-map restart the PREVIOUS
			// round's soldiers were still occupying real player slots when the
			// first replacement spawn fired in the very same frame. With no free
			// slot the engine reused the human survivor's own entity for the
			// request (logged as "The engine tried to reuse an existing survivor")
			// and then backfilled an extra roster bot onto character 4, leaving two
			// entities on that character. That doubled state is what made every
			// following spawn that round come back on the wrong character.
			//
			// Wait the dying soldiers out first. The attempt budget still applies,
			// so if one of them can never be removed (a mortal soldier taken over
			// by a human, which CleanupSoldier refuses to touch) this proceeds
			// anyway rather than skipping AutoSpawn for the round.
			if ( cf_soldier_spawner.CountPendingSoldierOrphans() > 0 )
			{
				EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.SpawnSavedWhenReady(" + ( attemptsLeft - 1 ) + ")", 0.2 );
				return;
			}
		}

		cf_autospawn.SpawnSaved();
	},

	// Only spawns non-finale points - FinaleSpawn points are held back until
	// the map's rescue vehicle is ready (see SpawnFinaleSaved below).
	function SpawnSaved()
	{
		local map = cf_autospawn.MapName();

		if ( !cf_autospawn.IsFeatureEnabledForMap( "autospawn", map ) )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] AutoSpawn disabled for " + map + " (campaign_config.txt) - skipping." );
			return;
		}

		local points = cf_autospawn.LoadMarks( map, true );

		local regularPoints = [];
		foreach ( point in points )
		{
			if ( !( ( "finale" in point ) && point.finale ) )
				regularPoints.append( point );
		}

		if ( regularPoints.len() == 0 )
			return;

		if ( cf_autospawn.spawn_queue.len() > 0 )
		{
			cf_soldier_spawner.Print( "AutoSpawn is already placing soldiers." );
			return;
		}

		// Soldiers spawn one at a time (cf_soldier_spawner only allows a single
		// spawn in flight), so queue the rest and drain it as spawn_busy clears.
		cf_autospawn.spawn_queue = clone regularPoints;
		cf_autospawn.queue_retries = 0;
		printl( "[CF Finale Soldiers] AutoSpawn placing " + cf_autospawn.spawn_queue.len() + " saved soldier(s) for " + map + "..." );
		cf_autospawn.ProcessSpawnQueue();
	},

	// Exact detection for maps listed in FINALE_SIDE_DETECTORS. Hooks the
	// vanilla map's own OnTrigger output on each candidate side's logic_relay
	// via ConnectOutput - only the side the map's own random-pick logic
	// actually enabled will ever fire its relay, so whichever one calls back
	// first IS the real answer, no guessing involved. Verified against Dark
	// Carnival's own compiled entity data (BSP entity lump) - see CHANGELOG.
	// Guarded by side_detector_hooked so a same-map restart (which does NOT
	// recreate these entities or reset this VM) doesn't stack a second
	// ConnectOutput onto the same relay.
	function HookFinaleSideDetector()
	{
		if ( cf_autospawn.side_detector_hooked )
			return;

		local map = cf_autospawn.MapName();
		if ( !( map in cf_autospawn.FINALE_SIDE_DETECTORS ) )
			return;

		cf_autospawn.side_detector_hooked = true;
		local detector = cf_autospawn.FINALE_SIDE_DETECTORS[ map ];

		foreach ( side, relayName in detector.relays )
		{
			local relay = Entities.FindByName( null, relayName );
			if ( relay == null )
			{
				cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] FinaleSpawn side-detector: relay \"" + relayName + "\" not found on " + map + "." );
				continue;
			}

			relay.ValidateScriptScope();
			local scope = relay.GetScriptScope();
			scope.cf_finale_relay_side <- side;
			scope.CFOnFinaleSideRelay <- function()
			{
				cf_autospawn.detected_finale_side = this.cf_finale_relay_side;
				cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] FinaleSpawn: exact side detected via relay - " + this.cf_finale_relay_side + "." );
			};
			relay.ConnectOutput( "OnTrigger", "CFOnFinaleSideRelay" );
		}
	},

	function GatherPointsNear( points, anchor, toleranceUnits )
	{
		local toleranceSqr = toleranceUnits * toleranceUnits;
		local result = [];
		foreach ( point in points )
		{
			if ( ( point.origin - anchor ).LengthSqr() <= toleranceSqr )
				result.append( point );
		}
		return result;
	},

	// FinaleSpawn (Feature 2): spawns only the !cfmarkfinale points, tagged
	// source "finale" so they can be told apart from regular AutoSpawn/manual
	// soldiers and swept away as a group once the vehicle leaves. Guarded by
	// finale_spawned so a map that fires its vehicle-ready event more than
	// once (e.g. a false-alarm chopper call) doesn't stack duplicate squads.
	//
	// Exact path: if this map has a known relay-based side detector, only
	// spawn once the relay has actually told us which side - if it hasn't
	// fired yet, don't guess, just wait for the real vehicle_ready/relay
	// combination on a later call (there's no polling here; the relay is
	// confirmed live to always fire at or before vehicle_ready, so this
	// isn't expected to ever stay unset for long).
	//
	// Every other map has only one real rescue spot, so every saved point
	// spawns immediately - no proximity guessing, no waiting for anyone to
	// get close. An earlier version used a survivor-proximity heuristic
	// (closest mark wins, poll until confident) as a fallback here, but with
	// exact detection confirmed working, it was just adding a delay for no
	// benefit - removed.
	function SpawnFinaleSaved()
	{
		if ( cf_autospawn.finale_spawned )
			return;

		local map = cf_autospawn.MapName();

		if ( !cf_autospawn.IsFeatureEnabledForMap( "finalespawn", map ) )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] FinaleSpawn disabled for " + map + " (campaign_config.txt) - skipping." );
			return;
		}

		local points = cf_autospawn.LoadMarks( map, true );

		local allFinalePoints = [];
		foreach ( point in points )
		{
			if ( ( "finale" in point ) && point.finale )
				allFinalePoints.append( point );
		}

		if ( allFinalePoints.len() == 0 )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] FinaleSpawn triggered but no !cfmarkfinale points saved for " + map + "." );
			return;
		}

		local winningPoints = allFinalePoints;
		local hasExactDetector = ( map in cf_autospawn.FINALE_SIDE_DETECTORS );
		if ( hasExactDetector )
		{
			if ( cf_autospawn.detected_finale_side == null )
			{
				cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] FinaleSpawn: map has an exact side detector but no side has fired yet - not spawning." );
				return;
			}

			local anchor = cf_autospawn.FINALE_SIDE_DETECTORS[ map ].anchors[ cf_autospawn.detected_finale_side ];
			winningPoints = cf_autospawn.GatherPointsNear( allFinalePoints, anchor, cf_autospawn.FINALE_CLUSTER_TOLERANCE );

			if ( winningPoints.len() == 0 )
			{
				cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] FinaleSpawn: exact side detected (" + cf_autospawn.detected_finale_side
					+ ") but no !cfmarkfinale points are near its anchor - nothing to spawn." );
				return;
			}
		}

		cf_autospawn.finale_spawned = true;
		foreach ( point in winningPoints )
			cf_autospawn.spawn_queue.append( point );

		printl( "[CF Finale Soldiers] FinaleSpawn: reinforcements arriving - placing " + winningPoints.len() + " soldier(s)." );
		cf_autospawn.ProcessSpawnQueue();
	},

	// Removes every currently-spawned FinaleSpawn soldier as a group, simulating
	// them boarding the rescue vehicle with the survivors instead of standing
	// around through the escape cutscene.
	function DespawnFinale()
	{
		cf_soldier_spawner.RemoveAllBySource( "finale" );
		cf_autospawn.finale_spawned = false;
	},

	// FinaleSpawn's "arriving with the vehicle" anchor. Returns
	// { origin = Vector, needsCrouch = bool } or null if no anchor can be
	// determined - callers must fall back to spawning directly at the
	// marked point in that case rather than guessing a location.
	//
	// Checks a per-map hand-tuned override first (!cfmarkvehicle - see
	// LoadVehicleAnchorOverrides), for maps where the generic detection
	// below is known imperfect (Hard Rain, The Parish - live-tested
	// 2026-07-21) or for any custom map, whose rescue vehicle this addon
	// has never seen and can't safely generic-detect. Falls back to
	// cf_soldier_spawner.FindRescueTrigger() (the same boarding-trigger
	// lookup the mortal-soldier boarding watch already relies on) when no
	// override is saved.
	function GetVehicleAnchor()
	{
		// CurrentVehicleAnchorKey() returning null here (multi-spot map,
		// side not detected yet) just means "no override to check" - fall
		// straight through to generic detection below, same as any map with
		// no override saved at all. SpawnFinaleSaved's own detector gate
		// already refuses to queue anything for a multi-spot map before its
		// side fires, so in practice this function is never even called in
		// that state - this is a defensive fallback, not the normal path.
		local key = cf_autospawn.CurrentVehicleAnchorKey();
		if ( key != null )
		{
			local overrides = cf_autospawn.LoadVehicleAnchorOverrides();
			if ( key in overrides )
			{
				local entry = overrides[ key ];
				return { origin = entry.origin, needsCrouch = cf_soldier_spawner.NeedsCrouchAt( entry.origin ) };
			}
		}

		local trigger = cf_soldier_spawner.FindRescueTrigger();
		if ( trigger == null )
			return null;

		// trigger.GetOrigin() is the boarding trigger volume's own CENTER,
		// not the floor - on a hovering vehicle (chopper) that center sits
		// roughly mid-cabin height, spawning a soldier waist/chest-deep in
		// the vehicle's model. A ground-snap trace (v1.2.8.7's first attempt)
		// overshot the other way: whenever the vehicle model itself has
		// solid collision, the downward trace hits the ROOF before it ever
		// reaches real ground, landing soldiers standing on top of the
		// vehicle instead of inside/beside it.
		//
		// Use the trigger's own floor instead - no trace at all. The
		// boarding trigger's bottom bound IS the exact spot a real
		// survivor's feet touch when boarding (that's what the trigger's
		// touch check is built around), so it's the one reference guaranteed
		// to match "where survivors go in" on any vehicle shape without
		// needing to know anything about that vehicle's specific geometry.
		// Real-world result varies by map though (Hard Rain's boat overlaps
		// vs. Swamp Fever's boat working cleanly, both via this exact same
		// generic formula) - that variance is what the override above is
		// for.
		local origin = trigger.GetOrigin();
		local mins = origin + NetProps.GetPropVector( trigger, "m_Collision.m_vecMins" );
		local anchorOrigin = Vector( origin.x, origin.y, mins.z + cf_soldier_spawner.floor_offset );

		// Low-clearance vehicle (Blood Harvest's farmhouse-finale truck,
		// live-tested 2026-07-21 - real survivors auto-crouch to board it
		// too): a real upward trace from the anchor floor, not a guess from
		// the trigger's own bounding-box height (tried first, worked for the
		// auto-detected case but had no equivalent for a hand-marked
		// !cfmarkvehicle override with no trigger to measure - replaced with
		// this trace so both paths get the same automatic, no-manual-flag
		// behavior, see NeedsCrouchAt).
		local needsCrouch = cf_soldier_spawner.NeedsCrouchAt( anchorOrigin );

		return { origin = anchorOrigin, needsCrouch = needsCrouch };
	},

	function ProcessSpawnQueue()
	{
		if ( cf_autospawn.spawn_queue.len() == 0 )
		{
			printl( "[CF Finale Soldiers] AutoSpawn finished placing saved soldiers." );
			return;
		}

		if ( cf_soldier_spawner.spawn_busy )
		{
			EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.ProcessSpawnQueue()", 0.25 );
			return;
		}

		// Head of the queue is not consumed until the spawn is accepted - see
		// queue_retries.
		local point = cf_autospawn.spawn_queue[0];
		local isFinale = ( "finale" in point ) && point.finale;
		local source = isFinale ? "finale" : "auto";

		// FinaleSpawn reinforcements arrive WITH the rescue vehicle: spawn at
		// its boarding trigger and walk to the marked point, instead of
		// appearing directly on the mark. Plain AutoSpawn points are
		// untouched - only the vehicle-tied FinaleSpawn path makes sense to
		// route through the vehicle's actual arrival spot. Falls back to the
		// original direct-spawn behavior if the vehicle's trigger can't be
		// identified on this map.
		// v1.2.8: pass the mark's saved weapon choice (null = random, same
		// as before if this mark predates the weapon-choice feature or was
		// saved as "Random") straight through as SpawnAtPosition's
		// forcedWeapon - the same mechanism already used for defib-revival
		// weapon persistence and the manual-spawn weapon-choice menu.
		local markedWeapon = ( "weapon" in point ) ? point.weapon : null;
		local vehicleAnchor = isFinale ? cf_autospawn.GetVehicleAnchor() : null;
		local accepted = false;
		if ( vehicleAnchor != null )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] FinaleSpawn: spawning " + point.type + " at vehicle anchor " + vehicleAnchor.origin
				+ ( vehicleAnchor.needsCrouch ? " (crouching)" : "" ) + ", walking to post " + point.origin + "." );
			accepted = cf_soldier_spawner.SpawnAtPosition( point.type, vehicleAnchor.origin, point.angles, null, source, point.origin, vehicleAnchor.needsCrouch, false, false, markedWeapon );
		}
		else
		{
			accepted = cf_soldier_spawner.SpawnAtPosition( point.type, point.origin, point.angles, null, source, null, false, false, false, markedWeapon );
		}

		if ( !accepted )
		{
			cf_autospawn.queue_retries++;
			if ( cf_autospawn.queue_retries <= cf_autospawn.queue_retry_limit )
			{
				cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] spawn refused for a " + point.type
					+ " mark - keeping it queued, retry " + cf_autospawn.queue_retries + "/"
					+ cf_autospawn.queue_retry_limit + "." );
				EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.ProcessSpawnQueue()", 0.5 );
				return;
			}

			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] spawn still refused for a " + point.type
				+ " mark after " + cf_autospawn.queue_retry_limit + " retries - skipping it for this round." );
			cf_autospawn.spawn_queue.remove( 0 );
			cf_autospawn.queue_retries = 0;
			EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.ProcessSpawnQueue()", 0.3 );
			return;
		}

		cf_autospawn.spawn_queue.remove( 0 );
		cf_autospawn.queue_retries = 0;
		EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.ProcessSpawnQueue()", 0.3 );
	},

	// Vehicle leaving can race the one queue item already removed from
	// spawn_queue but still inside the asynchronous soldier setup path. Sweep
	// once immediately, then wait for that in-flight setup and sweep again.
	function FinishFinaleDespawnWhenReady()
	{
		if ( !cf_autospawn.finale_despawn_pending )
			return;

		if ( cf_autospawn.spawn_queue.len() > 0 || cf_soldier_spawner.spawn_busy )
		{
			EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.FinishFinaleDespawnWhenReady()", 0.1 );
			return;
		}

		cf_autospawn.finale_despawn_pending = false;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] FinaleSpawn queue stopped - running final post-leaving sweep." );
		cf_autospawn.DespawnFinale();
	},

	// v1.2.7.1 boarding watch. While mortal soldiers (team 2) are alive
	// during the boarding window, the engine's own departure check can never
	// pass - they count as unboarded survivors and are permanently stationary.
	// This poll watches the REAL survivors instead: the moment every alive
	// non-soldier team-2 survivor is inside the boarding trigger (or none
	// are left alive - a wipe), it converts all live mortal soldiers to
	// immortal team 4, taking them off the roster in the instant between
	// "team ready to leave" and the engine's departure check. Until that
	// moment the soldiers stay fully damageable and killable.
	//
	// Fallback: if the map's boarding trigger can't be identified
	// (FindRescueTrigger returns null - unknown custom finale layouts,
	// c2m5 before its side relay fires), convert immediately at the first
	// poll tick. That degrades exactly to v1.2.7's live-tested behavior
	// (invulnerable from vehicle-ready onward) instead of risking a
	// permanently blocked escape.
	//
	// The self-rescheduling EntFire chain is safe across script reloads:
	// a reload resets finale_mortal_watch_active to false, so a stale
	// scheduled call self-terminates on its first check.
	function StartMortalBoardingWatch()
	{
		if ( cf_autospawn.finale_mortal_watch_active )
			return;

		cf_autospawn.finale_stall_samples = null;
		cf_autospawn.finale_stall_since = 0.0;
		cf_autospawn.finale_mortal_watch_active = true;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] boarding watch started - mortal soldiers stay damageable until the real survivors board." );
		cf_autospawn.MortalBoardingWatchThink();
	},

	// v1.7.0 last-resort net, and the price of letting followers stay on team 2
	// through an escape this addon cannot see the shape of.
	//
	// The failure it guards against is narrow but unrecoverable: on a map with
	// no identifiable boarding volume and no entire-team gate at the escape,
	// the engine's own departure check is "every survivor inside the rescue
	// vehicle", a follower counts as one of those survivors, and if that
	// follower physically cannot get there - stuck on geometry, shut behind
	// something, dead-ended by a nav gap - nothing else in this addon would
	// ever notice and the campaign would never end.
	//
	// A timer from vehicle-ready is the obvious net and is wrong: a gauntlet
	// finale declares the vehicle ready at the START of the run (Necro Virus
	// Facility fires FinaleEscapeVehicleReadyForSurvivors 3.1 seconds after the
	// scan-room button), so any timeout short enough to be useful would fire
	// mid-gauntlet and reintroduce the exact bug this version removes.
	//
	// What actually distinguishes "waiting in the chopper" from "still playing"
	// is that the real survivors have STOPPED MOVING. A team fighting for its
	// life moves constantly, even standing its ground; a team sitting in a
	// rescue vehicle waiting on a straggler does not move at all. So the clock
	// only runs while no conscious real survivor has drifted more than
	// finale_follower_stall_move from where this pass first sampled them, and
	// any real movement anywhere resets it. Deliberately does NOT re-sample
	// while stalled - slow drift has to accumulate against the original
	// position rather than being forgiven a little at a time.
	//
	// Returns true exactly once the stall has held for
	// finale_follower_stall_convert seconds.
	function UpdateFinaleFollowerStall()
	{
		local now = Time();
		local samples = {};
		local moved = false;
		local anyConscious = false;

		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( !cf_soldier_spawner.IsRealProgressionSurvivor( player ) )
				continue;

			anyConscious = true;
			local id = player.GetPlayerUserId();
			local origin = player.GetOrigin();
			samples[id] <- origin;

			if ( cf_autospawn.finale_stall_samples == null
				|| !( id in cf_autospawn.finale_stall_samples ) )
			{
				moved = true;
				continue;
			}

			local driftSqr = ( origin - cf_autospawn.finale_stall_samples[id] ).LengthSqr();
			if ( driftSqr > cf_soldier_spawner.finale_follower_stall_move * cf_soldier_spawner.finale_follower_stall_move )
				moved = true;
		}

		// Nobody conscious to measure. That is a wipe, which the caller has its
		// own branch for - never let it read as a stall.
		if ( !anyConscious )
			moved = true;

		if ( moved )
		{
			cf_autospawn.finale_stall_samples = samples;
			cf_autospawn.finale_stall_since = now;
			return false;
		}

		if ( ( now - cf_autospawn.finale_stall_since ) < cf_soldier_spawner.finale_follower_stall_convert )
			return false;

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] boarding watch: no real survivor has moved more than "
			+ cf_soldier_spawner.finale_follower_stall_move + " units for "
			+ cf_soldier_spawner.finale_follower_stall_convert
			+ "s with the vehicle ready - treating that as the team waiting to leave and taking the followers off the roster." );
		return true;
	},

	// The whole decision body is wrapped in try/catch: an uncaught script
	// error here kills this function AND the EntFire reschedule at the
	// bottom, permanently stopping the watch while mortal team-2 soldiers
	// keep blocking the engine's departure check - a stuck escape. That is
	// not hypothetical: the first live test of this watch died exactly that
	// way ("the index 'GetBoundingMins' does not exist" - a method missing
	// from L4D2's VScript API) and the chopper never left. On any error,
	// fail safe: convert the mortal soldiers immediately (v1.2.7's
	// live-proven behavior) instead of leaving the finale blocked.
	function MortalBoardingWatchThink()
	{
		if ( !cf_autospawn.finale_mortal_watch_active )
			return;

		try
		{
			if ( !cf_soldier_spawner.HasLiveMortalSoldiers() )
			{
				// Nothing left to convert (none spawned mortal, or all died
				// fighting). Keep polling anyway: the FinaleSpawn queue may
				// still be creating mortal soldiers asynchronously right after
				// vehicle-ready, and a converted-then-toggled state can't recur
				// (conversion clears each soldier's cached flag permanently).
				EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.MortalBoardingWatchThink()", 0.25 );
				return;
			}

			local trigger = cf_soldier_spawner.FindRescueTrigger();
			if ( trigger == null )
			{
				// v1.7.0. This branch used to convert the WHOLE squad on the
				// first tick, which is v1.2.7's behavior and correct for a
				// soldier holding a post - MakeStationary means it can never
				// board, so nothing is lost by taking it off the roster early.
				// Applied to a follower it was destructive: a follower is a
				// team-2 survivor bot that native AI walks into the rescue by
				// itself, and team 4 costs it its nameplate, its follow AI and
				// its orders for the rest of the map.
				//
				// So the posted soldiers convert, the followers are left alone
				// and watched. Three things end the wait, in descending order of
				// how much they mean: the map's own entire-team gate is handled
				// reversibly by the progression bypass (see
				// FindBlockingEntireTeamTrigger), a wipe converts immediately,
				// and the stall net below covers the one case nothing else can
				// see - a real team parked in a rescue vehicle this addon cannot
				// locate, waiting on a follower that will never arrive.
				//
				// Re-tested every tick rather than latched after one pass:
				// SpawnFinaleSaved runs immediately before this watch starts and
				// fills its squad through an ASYNCHRONOUS queue, so posted
				// FinaleSpawn soldiers routinely appear several ticks after the
				// first one - a one-shot pass would convert nothing and then
				// leave every one of them on team 2 blocking the escape. The
				// conversion is idempotent (it clears each soldier's mortal flag,
				// so a second pass skips it), and the guard in front of it means
				// neither the call nor its log line repeats for nothing.
				if ( cf_soldier_spawner.HasLiveMortalSoldiers( true ) )
				{
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] boarding watch: no rescue trigger identified on this map - converting the soldiers holding a post now; followers stay on team 2 and board with you." );
					cf_soldier_spawner.ConvertLiveMortalSoldiers( "vehicle ready, trigger unknown - posted soldiers only", false );
				}

				if ( cf_soldier_spawner.AreAllRealSurvivorsDownOrDead() )
				{
					cf_autospawn.finale_mortal_watch_active = false;
					cf_soldier_spawner.ConvertLiveMortalSoldiers( "vehicle ready, trigger unknown - every real survivor is down or dead" );
					return;
				}

				if ( cf_autospawn.UpdateFinaleFollowerStall() )
				{
					cf_autospawn.finale_mortal_watch_active = false;
					cf_soldier_spawner.ConvertLiveMortalSoldiers( "vehicle ready, trigger unknown - the real team has not moved for "
						+ cf_soldier_spawner.finale_follower_stall_convert + "s" );
					return;
				}

				EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.MortalBoardingWatchThink()", 0.25 );
				return;
			}

			if ( cf_soldier_spawner.AreAllRealSurvivorsAboard( trigger ) )
			{
				cf_autospawn.finale_mortal_watch_active = false;
				cf_soldier_spawner.ConvertLiveMortalSoldiers( "all real survivors aboard" );
				return;
			}
		}
		catch ( error )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] boarding watch ERROR: " + error + " - converting mortal soldiers now so the escape can't be blocked." );
			cf_autospawn.finale_mortal_watch_active = false;
			try
			{
				cf_soldier_spawner.ConvertLiveMortalSoldiers( "boarding watch error - immediate fallback" );
			}
			catch ( innerError )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] boarding watch: fallback conversion ALSO failed: " + innerError );
			}
			return;
		}

		EntFire( "worldspawn", "RunScriptCode", "cf_autospawn.MortalBoardingWatchThink()", 0.25 );
	},

	function IsChatCommand( cmd )
	{
		switch ( cmd )
		{
		case "!cfmark":
		case "/cfmark":
		case "!cfmarkfinale":
		case "/cfmarkfinale":
		case "!cfmarklist":
		case "/cfmarklist":
		case "!cfmarkclear":
		case "/cfmarkclear":
		case "!cfmarkremove":
		case "/cfmarkremove":
		case "!cfmarkvehicle":
		case "/cfmarkvehicle":
		case "!cfmarkvehicleclear":
		case "/cfmarkvehicleclear":
		case "!cfautospawn":
		case "/cfautospawn":
		case "!cffinalespawn":
		case "/cffinalespawn":
		case "!cfinfo":
		case "/cfinfo":
		case "!cfhelp":
		case "/cfhelp":
			return true;
		}

		return false;
	},

	events =
	{
		function OnGameEvent_player_say( params )
		{
			if ( !( "userid" in params ) || !( "text" in params ) )
				return;

			local owner = GetPlayerFromUserID( params["userid"] );
			local text = params["text"].tolower();
			local parts = split( text, " " );
			local cmd = parts[0];
			if ( !cf_autospawn.IsChatCommand( cmd ) )
				return;
			if ( !cf_soldier_spawner.HasCommandAccess( owner ) )
				return;

			switch ( cmd )
			{
			case "!cfmark":
			case "/cfmark":
				cf_autospawn.Mark( owner, parts.len() > 1 ? parts[1] : "rifle" );
				break;
			case "!cfmarkfinale":
			case "/cfmarkfinale":
				cf_autospawn.Mark( owner, parts.len() > 1 ? parts[1] : "rifle", true );
				break;
			case "!cfmarklist":
			case "/cfmarklist":
				cf_autospawn.ListMarks();
				break;
			case "!cfmarkclear":
			case "/cfmarkclear":
				cf_autospawn.ClearMarks();
				break;
			case "!cfmarkremove":
			case "/cfmarkremove":
				cf_autospawn.RemoveNearestMark( owner );
				break;
			case "!cfmarkvehicle":
			case "/cfmarkvehicle":
				cf_autospawn.MarkVehicleAnchor( owner );
				break;
			case "!cfmarkvehicleclear":
			case "/cfmarkvehicleclear":
				cf_autospawn.ClearVehicleAnchor();
				break;
			case "!cfautospawn":
			case "/cfautospawn":
				if ( parts.len() > 1 && ( parts[1] == "off" || parts[1] == "disable" ) )
				{
					cf_autospawn.SetFeatureEnabledForMap( "autospawn", cf_autospawn.MapName(), false );
					cf_soldier_spawner.Print( "AutoSpawn disabled for " + cf_autospawn.MapName() + " - saved points are untouched, this only mutes spawning." );
				}
				else if ( parts.len() > 1 && ( parts[1] == "on" || parts[1] == "enable" ) )
				{
					cf_autospawn.SetFeatureEnabledForMap( "autospawn", cf_autospawn.MapName(), true );
					cf_soldier_spawner.Print( "AutoSpawn enabled for " + cf_autospawn.MapName() + "." );
				}
				else
				{
					cf_autospawn.SpawnSaved();
				}
				break;
			case "!cffinalespawn":
			case "/cffinalespawn":
				if ( parts.len() > 1 && ( parts[1] == "off" || parts[1] == "disable" ) )
				{
					cf_autospawn.SetFeatureEnabledForMap( "finalespawn", cf_autospawn.MapName(), false );
					cf_soldier_spawner.Print( "FinaleSpawn disabled for " + cf_autospawn.MapName() + " - saved points are untouched, this only mutes spawning." );
				}
				else if ( parts.len() > 1 && ( parts[1] == "on" || parts[1] == "enable" ) )
				{
					cf_autospawn.SetFeatureEnabledForMap( "finalespawn", cf_autospawn.MapName(), true );
					cf_soldier_spawner.Print( "FinaleSpawn enabled for " + cf_autospawn.MapName() + "." );
				}
				else
				{
					// Manual test trigger - bypasses waiting for the real vehicle-ready
					// event so FinaleSpawn points can be verified without reaching the
					// actual finale.
					cf_autospawn.finale_spawned = false;
					cf_autospawn.SpawnFinaleSaved();
				}
				break;
			case "!cfinfo":
			case "/cfinfo":
				cf_autospawn.ShowInfo();
				break;
			case "!cfhelp":
			case "/cfhelp":
				cf_soldier_spawner.Print( cf_autospawn.HELP_TEXT );
				break;
			}
		},

		// round_start_post_nav fires after the Director's nav-based round setup
		// is done and the real survivors have settled - unlike plain round_start,
		// which fires too early and races the real survivors' own initial
		// player_spawn events. That race was silently stealing the character-slot
		// match our spawner relies on, so the "soldier" ended up as a plain,
		// unconfigured bot: default model, default AI wandering, not stationary.
		// Fires on a fresh map load's first round AND every same-map restart
		// (mp_restart_game / restart vote).
		//
		// This is the single, sole place any previously spawned soldier
		// (manual, auto, or finale) actually gets killed and cleaned up -
		// deliberately not at round_end, since a soldier vanishing the instant
		// the team dies looks jarring. round_start_post_nav already reliably
		// fires on every restart flavor (fresh map load and same-map restart
		// alike), so one cleanup call here is enough; no round_end kill needed.
		// The real bug that made FinaleSpawn's squad look like it "was already
		// there" on restart was the old round_end handler only forgetting its
		// spawned[] bookkeeping without ever killing the entities - the custom
		// team 4 holdout bots aren't reliably removed by the engine's own
		// restart, so they just kept standing there.
		function OnGameEvent_round_start_post_nav( params )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] round_start_post_nav fired - calling CleanupAllSpawned()." );
			// v1.6.10: this handler is the one thing that says a round is really
			// running, so it is what lifts the stand-down every per-tick soldier
			// think starts under. Set BEFORE the cleanup below, so a soldier
			// spawned this round gets a working guard think from its very first
			// tick. See round_active.
			cf_soldier_spawner.round_active = true;
			cf_soldier_spawner.CleanupAllSpawned();
			cf_autospawn.HookFinaleSideDetector();
			cf_autospawn.spawn_queue = [];
			cf_autospawn.queue_retries = 0;
			cf_autospawn.finale_spawned = false;
			cf_autospawn.finale_despawn_pending = false;
			cf_autospawn.finale_mortal_watch_active = false;
			cf_autospawn.SpawnSavedWhenReady();
			// Soldiers that were following a player when the last map ended
			// come back with them. Kicked off after the marked layout above so
			// AutoSpawn's own points get the free player slots first - a
			// carried follower is a bonus, a missing marked soldier is a hole
			// in the map's defences. Both drain through the same one-at-a-time
			// spawner and each waits the other out via spawn_busy, so the
			// ordering here is a priority, not a race.
			//
			// Nothing is restored until a player_transitioned also confirms
			// this was a real campaign progression rather than a directly
			// loaded map. The flag below says the destructive cleanup above is
			// done; the two arrive in either order and whichever is second
			// starts the restore. See RestoreCarriedFollowers.
			cf_soldier_spawner.carryover_round_ready = true;
			cf_soldier_spawner.RestoreCarriedFollowers();
		},

		// ProcessSpawnQueue drains cf_autospawn.spawn_queue one soldier at a
		// time via a self-rescheduling EntFire (~0.3s apart) - if the team
		// wipes mid-drain (e.g. 1 of 3 finale soldiers placed so far), that
		// EntFire chain doesn't know the round just ended and keeps firing,
		// spawning the rest of the squad during the death/fade-to-black
		// window. cf_soldier_spawner's own round_end cleanup already ran by
		// then, so those stragglers went uncleaned until the next restart's
		// cleanup. Clearing the queue here stops the chain immediately -
		// ProcessSpawnQueue's own len()==0 check makes its next scheduled
		// call a no-op instead of spawning another straggler. (SpawnFinaleSaved
		// itself no longer has a retry loop that could outlive a round
		// transition - it decides instantly now - so there's nothing else to
		// guard against here.)
		function OnGameEvent_round_end( params )
		{
			cf_autospawn.spawn_queue = [];
			cf_autospawn.queue_retries = 0;
			cf_autospawn.finale_despawn_pending = false;
			cf_autospawn.finale_mortal_watch_active = false;
		},

		// FinaleSpawn (Feature 2). Event names confirmed live 2026-07-11.
		// Params are dumped in full here - if either event actually carries a
		// usable location/entity field (the map's chosen chopper/boat, its
		// door, etc.), that would replace the survivor-majority proximity
		// heuristic in SpawnFinaleSaved with an exact match instead of a guess.
		function OnGameEvent_finale_vehicle_ready( params )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] finale_vehicle_ready fired. params:" );
			foreach ( key, value in params )
				cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG]   " + key + " = " + value );

			// Spawn the finale squad (mortal if the toggle is on - v1.2.7.1),
			// then start the boarding watch: mortal soldiers stay damageable
			// through the whole boarding fight and only turn immortal once
			// every real survivor is inside the boarding trigger, so the
			// engine's departure check can pass. See StartMortalBoardingWatch.
			cf_autospawn.finale_despawn_pending = false;
			cf_autospawn.SpawnFinaleSaved();
			cf_autospawn.StartMortalBoardingWatch();
		},

		function OnGameEvent_finale_vehicle_leaving( params )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] finale_vehicle_leaving fired. params:" );
			foreach ( key, value in params )
				cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG]   " + key + " = " + value );
			cf_autospawn.spawn_queue = [];
			cf_autospawn.queue_retries = 0;
			cf_autospawn.finale_mortal_watch_active = false;
			cf_autospawn.finale_despawn_pending = true;
			cf_autospawn.DespawnFinale();
			// v1.7.1: and then the followers, whatever spawned them - DespawnFinale
			// only takes the FinaleSpawn squad. See RemoveEscapedFollowers for why
			// this moment is the safe one and why a soldier still on the survivor
			// team is deliberately left standing.
			cf_soldier_spawner.RemoveEscapedFollowers();
			cf_autospawn.FinishFinaleDespawnWhenReady();
		},

		function OnGameEvent_finale_start( params )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] finale_start fired." );
		},

		function OnGameEvent_finale_win( params )
		{
			cf_soldier_spawner.DebugLog( "[CF AutoSpawn][DEBUG] finale_win fired." );
		}
	}
}

__CollectEventCallbacks( ::cf_autospawn.events, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener );

if ( !( "CFMarkAutoSpawn" in getroottable() ) )
	::CFMarkAutoSpawn <- null;
::CFMarkAutoSpawn = function( soldierType = "rifle" )
{
	cf_autospawn.Mark( cf_soldier_spawner.GetSpawnOwner(), soldierType );
}

if ( !( "CFMarkFinaleSpawn" in getroottable() ) )
	::CFMarkFinaleSpawn <- null;
::CFMarkFinaleSpawn = function( soldierType = "rifle" )
{
	cf_autospawn.Mark( cf_soldier_spawner.GetSpawnOwner(), soldierType, true );
}

if ( !( "CFListAutoSpawn" in getroottable() ) )
	::CFListAutoSpawn <- null;
::CFListAutoSpawn = function()
{
	cf_autospawn.ListMarks();
}

if ( !( "CFClearAutoSpawn" in getroottable() ) )
	::CFClearAutoSpawn <- null;
::CFClearAutoSpawn = function()
{
	cf_autospawn.ClearMarks();
}

if ( !( "CFRemoveNearestAutoSpawn" in getroottable() ) )
	::CFRemoveNearestAutoSpawn <- null;
::CFRemoveNearestAutoSpawn = function()
{
	cf_autospawn.RemoveNearestMark( cf_soldier_spawner.GetSpawnOwner() );
}

if ( !( "CFRunAutoSpawn" in getroottable() ) )
	::CFRunAutoSpawn <- null;
::CFRunAutoSpawn = function()
{
	cf_autospawn.SpawnSaved();
}

if ( !( "CFRunFinaleSpawn" in getroottable() ) )
	::CFRunFinaleSpawn <- null;
::CFRunFinaleSpawn = function()
{
	cf_autospawn.finale_spawned = false;
	cf_autospawn.SpawnFinaleSaved();
}

if ( !( "CFMarkVehicleAnchor" in getroottable() ) )
	::CFMarkVehicleAnchor <- null;
::CFMarkVehicleAnchor = function()
{
	cf_autospawn.MarkVehicleAnchor( cf_soldier_spawner.GetSpawnOwner() );
}

if ( !( "CFClearVehicleAnchor" in getroottable() ) )
	::CFClearVehicleAnchor <- null;
::CFClearVehicleAnchor = function()
{
	cf_autospawn.ClearVehicleAnchor();
}

cf_soldier_spawner.LogBanner( "autospawn", "AutoSpawn loaded. " + cf_autospawn.HELP_TEXT );
