//-----------------------------------------------------
// Finale Soldiers - commands
//-----------------------------------------------------
// The player-facing control surface: who is allowed to issue commands, which
// chat strings count as ours, the ammo and mortal mode toggles, and the
// settings file those two toggles persist through across map loads.
//
// LoadSettings is called by the controller init tail, so this module must be
// attached before the tail runs - which it always is, since every
// IncludeScript sits above the tail in cf_soldier_spawner.nut.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Dedicated-server administrator list. FileToString/StringToFile paths are
// relative to left4dead2/ems/, matching every other persisted Finale Soldiers
// file. The file stays server-owned and is never sent to connecting clients.
cf_soldier_spawner.AdminListPath <- function()
{
	return "finale_soldier/finale_admins.txt";
}

cf_soldier_spawner.IsAdminListWhitespace <- function( character )
{
	// ASCII space plus tab/newline/form-feed/carriage-return. split( "\n" )
	// removes line feeds, but treating the whole ASCII whitespace range alike
	// keeps CRLF and hand-edited padding harmless.
	return character == 32 || ( character >= 9 && character <= 13 );
}

cf_soldier_spawner.TrimAdminListLine <- function( line )
{
	local start = 0;
	local finish = line.len();
	while ( start < finish && cf_soldier_spawner.IsAdminListWhitespace( line[start] ) )
		start++;
	while ( finish > start && cf_soldier_spawner.IsAdminListWhitespace( line[finish - 1] ) )
		finish--;
	return line.slice( start, finish );
}

cf_soldier_spawner.StripAdminListBom <- function( line )
{
	// Depending on how this engine exposes a UTF-8 file to Squirrel, the BOM
	// may appear as one decoded code point or as its three original bytes.
	if ( line.len() > 0 && line[0] == 0xFEFF )
		return line.slice( 1 );
	if ( line.len() >= 3 && line[0] == 0xEF && line[1] == 0xBB && line[2] == 0xBF )
		return line.slice( 3 );
	return line;
}

// Accepts only a complete Steam2 ID. The universe prefix is normalized so
// STEAM_0 and STEAM_1 entries identify the same account; no substring or
// account-number-only match can authorize a player.
cf_soldier_spawner.NormalizeSteam2Id <- function( value )
{
	if ( value == null || value.len() < 11 )
		return null;

	local prefix = value.slice( 0, 8 );
	if ( prefix != "STEAM_0:" && prefix != "STEAM_1:" )
		return null;
	if ( value[8] != '0' && value[8] != '1' )
		return null;
	if ( value[9] != ':' )
		return null;
	for ( local index = 10; index < value.len(); index++ )
	{
		if ( value[index] < '0' || value[index] > '9' )
			return null;
	}

	return "STEAM_1:" + value.slice( 8 );
}

cf_soldier_spawner.GetPlayerSteam2Id <- function( player )
{
	try
	{
		return cf_soldier_spawner.NormalizeSteam2Id( player.GetNetworkIDString() );
	}
	catch ( error )
	{
		printl( "[CF Finale Soldiers] Could not resolve a valid Steam2 ID; command access denied." );
	}
	return null;
}

cf_soldier_spawner.IsBuiltInAdmin <- function( normalizedPlayerId )
{
	try
	{
		// Deliberately read on every authorization attempt. All callers are
		// event-driven or E-key edge-detected, and a saved server-side edit
		// should take effect without this addon keeping its own stale cache.
		local contents = FileToString( cf_soldier_spawner.AdminListPath() );
		if ( contents == null )
			return false;

		local lineNumber = 0;
		foreach ( rawLine in split( contents, "\n" ) )
		{
			lineNumber++;
			local line = rawLine;
			if ( lineNumber == 1 )
				line = cf_soldier_spawner.StripAdminListBom( line );
			line = cf_soldier_spawner.TrimAdminListLine( line );
			if ( line.len() == 0 || ( line.len() >= 2 && line.slice( 0, 2 ) == "//" ) )
				continue;

			local configuredId = cf_soldier_spawner.NormalizeSteam2Id( line );
			if ( configuredId == null )
			{
				// Report the location, never the configured text or any Steam ID.
				printl( "[CF Finale Soldiers] Ignoring malformed finale_admins.txt line "
					+ lineNumber + "." );
				continue;
			}
			if ( configuredId == normalizedPlayerId )
				return true;
		}
	}
	catch ( error )
	{
		printl( "[CF Finale Soldiers] Could not read finale_admins.txt; command access denied." );
	}

	return false;
}

// Seed a commented, deny-all template during controller load, never from the
// authorization path. FileToString may also return null for an empty file; in
// that case replacing it with comments preserves the same deny-all result.
cf_soldier_spawner.EnsureAdminListTemplate <- function()
{
	try
	{
		if ( FileToString( cf_soldier_spawner.AdminListPath() ) != null )
			return;

		StringToFile(
			cf_soldier_spawner.AdminListPath(),
			"// Finale Soldiers administrators\n"
			+ "// Add one Steam2 ID per line. Example: STEAM_1:0:12345678\n"
		);
	}
	catch ( error )
	{
		printl( "[CF Finale Soldiers] Could not create finale_admins.txt; dedicated-server commands remain denied." );
	}
}

// Multiplayer command gate. A single-player human and the listen-server host
// pass automatically. Dedicated-server humans must have a valid engine-owned
// Steam2 identity and may then pass through either the built-in list or the
// optional Admin System bridge. Server-console CF* functions remain separate.
cf_soldier_spawner.HasCommandAccess <- function( player )
{
	if ( player == null || !player.IsValid() || IsPlayerABot( player ) )
		return false;

	if ( Director.IsSinglePlayerGame() )
		return true;

	local host = GetListenServerHost();
	if ( host != null && host == player )
		return true;

	local normalizedPlayerId = cf_soldier_spawner.GetPlayerSteam2Id( player );
	if ( normalizedPlayerId != null && cf_soldier_spawner.IsBuiltInAdmin( normalizedPlayerId ) )
		return true;

	if ( normalizedPlayerId != null
		&& "AdminSystem" in getroottable() && "IsAdmin" in AdminSystem )
	{
		try
		{
			// Admin System rebuilds its root table whenever its additive
			// director_base_addon entry point runs. On the second execution in
			// a round this can replace an already-loaded Admins table with an
			// empty one after OnRoundStart has passed. Ask Admin System to reload
			// its own configured file only when that reset-empty state is seen;
			// its IsAdmin function remains the authorization authority.
			if ( "Admins" in AdminSystem && AdminSystem.Admins.len() == 0
				&& "LoadAdmins" in AdminSystem )
			{
				AdminSystem.LoadAdmins();
			}

			// AdminSystem.IsAdmin expects the VSLib.Player wrapper its own chat
			// triggers receive, not the raw engine player returned by
			// GetPlayerFromUserID. Passing the raw entity makes IsAdmin throw on
			// its first wrapper-only call (IsServerHost) and denies every admin.
			// Admin System bundles VSLib; a missing/broken wrapper still reaches
			// the fail-closed catch below.
			if ( AdminSystem.IsAdmin( ::VSLib.Player( player ) ) )
				return true;
		}
		catch ( error )
		{
			printl( "[CF Finale Soldiers] Admin System access check failed closed: " + error );
		}
	}

	cf_soldier_spawner.PrivatePrint(
		player,
		"Only the local server host or an administrator listed in ems/finale_soldier/finale_admins.txt (or recognized by Admin System) can use Finale Soldiers commands."
	);
	return false;
}

cf_soldier_spawner.IsSpawnerChatCommand <- function( text )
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
	// v1.5.25: this allow-list gates the dispatch switch in events.nut - a
	// command missing from here is silently dropped before it is ever reached,
	// with no error and no output, which is exactly how the first build of
	// !cfreclaim behaved. Any new command needs an entry in BOTH places.
	case "!cfreclaim":
	case "/cfreclaim":
	case "!cfmortal":
	case "/cfmortal":
	case "!cfnorevive":
	case "/cfnorevive":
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
	case "!cfdebugglow":
	case "/cfdebugglow":
	case "!cfdebugwitch":
	case "/cfdebugwitch":
	case "!cffollowstop":
	case "/cffollowstop":
	case "!cforderall":
	case "/cforderall":
	// The distress call carries no !cf prefix on purpose: it is meant to be
	// typed the way a person shouts for help, and "help!" is not a word
	// ordinary chat ends up saying by accident the way "go" is.
	case "help!":
		return true;
	}

	return false;
}

// v2.3.0 renamed the "off" mode from remove_on_empty to finite, because it no
// longer removes anything. "remove_on_empty" is still accepted here so a
// settings.txt or a console call written against an older build keeps working -
// it names the same mode, not the old behaviour, and there is no way back to
// the old behaviour by design (see the note where the removal path used to be,
// in weapons.nut).
cf_soldier_spawner.SetAmmoMode <- function( mode )
{
	if ( mode == "unlimited" )
	{
		cf_soldier_spawner.ammo_mode = "unlimited";
		cf_soldier_spawner.SaveSettings();
		cf_soldier_spawner.Print( "Unlimited ammo: ON. Soldiers won't run dry." );
		return;
	}

	cf_soldier_spawner.ammo_mode = "finite";
	cf_soldier_spawner.SaveSettings();
	cf_soldier_spawner.Print( "Unlimited ammo: OFF. Followers and reinforcements run out and fight on with a pistol until they find ammo or another weapon of their class; soldiers holding a post are unaffected." );
}

cf_soldier_spawner.ToggleAmmoMode <- function()
{
	if ( cf_soldier_spawner.ammo_mode == "unlimited" )
		cf_soldier_spawner.SetAmmoMode( "finite" );
	else
		cf_soldier_spawner.SetAmmoMode( "unlimited" );
}

// Sets scope.cf_soldier_mortal to match `enabled` for one soldier, honoring
// mortal_distance_suspend on the way.
//
// Turning mortal fully OFF always wins outright, and clears any stale
// distance-suspend flag - there's no "resume" left to auto-apply once the
// user explicitly wants this soldier immortal, regardless of distance.
//
// Turning mortal back ON used to force cf_soldier_mortal true
// unconditionally, completely ignoring mortal_distance_suspend/_resume -
// live-reported bug: a soldier already distance-suspended (far from the real
// team, team 4) went straight back to vulnerable team 2 on a plain !cfmortal
// off/on cycle, even while still just as far away. Distance is re-checked
// here instead of trusting the enable flag blindly: if still beyond
// mortal_distance_suspend, stay immortal/team 4 and mark it
// distance-suspended so CFSoldierGuardThink's own resume check picks it up
// automatically once actually back in range - exactly like an untouched
// auto-suspend would behave.
//
// Extracted from ApplyMortalModeToLiveSoldiers so ToggleSoldierFollow's
// stop-follow path can reuse it: a follower that stops has been holding a
// forced-mortal state and has to rejoin the global setting, and it hits the
// identical far-from-the-team case the bug above describes.
cf_soldier_spawner.ResolveMortalStateForSoldier <- function( soldier, scope, enabled )
{
	if ( !enabled )
	{
		scope["cf_soldier_mortal"] <- false;
		if ( "cf_soldier_distance_suspended" in scope )
			delete scope["cf_soldier_distance_suspended"];
		return;
	}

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
cf_soldier_spawner.ApplyMortalModeToLiveSoldiers <- function( enabled )
{
	local appliedCount = 0;
	local skippedIncapCount = 0;

	local ApplyToSoldier = function( soldier )
	{
		if ( !IsPlayerABot( soldier ) || soldier.IsDead() )
			return false;

		// A soldier currently following a player owns its own forced-mortal
		// state until it stops (see ToggleSoldierFollow, which forces mortal
		// on at follow start and restores the global setting on stop). A
		// global !cfmortal toggle must never override that mid-follow - the
		// follower would go immortal team 4 while walking around with the
		// player, which is exactly the state follow exists to avoid. It picks
		// the current setting back up on its own the moment follow ends, via
		// ResolveMortalStateForSoldier. Tested here inside ApplyToSoldier
		// rather than in either caller loop below, so the orphan-entity scan
		// gets the same skip as the tracked spawned[] scan.
		if ( soldier.ValidateScriptScope() )
		{
			local followScope = soldier.GetScriptScope();
			if ( ( "cf_soldier_following" in followScope ) && followScope.cf_soldier_following )
				return false;
		}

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
			cf_soldier_spawner.ResolveMortalStateForSoldier( soldier, scope, enabled );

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
}

// Same ems/finale_soldier/ folder cf_autospawn.nut already uses for its
// own persisted state (campaign_config.txt) - one shared plain-text file
// for all global toggles (mortal mode, unlimited ammo, debug logs), plain
// "key=value" lines. Global (not per-map): both are player preferences,
// not per-campaign FinaleSpawn/AutoSpawn settings.
cf_soldier_spawner.SettingsPath <- function()
{
	return "finale_soldier/settings.txt";
}

// Digits-only integer parse for the settings file, which is plain text a
// host may hand-edit, and for the numeric chat commands below.
// tointeger() on a non-numeric string throws, and a throw inside
// LoadSettings would abort the whole settings load, so anything that is
// not a run of digits (including "auto", the documented way to say "no
// value") comes back as null and leaves that field on its default.
cf_soldier_spawner.ParseSettingsCount <- function( value )
{
	if ( value == null || value.len() == 0 )
		return null;

	foreach ( character in value )
	{
		if ( character < '0' || character > '9' )
			return null;
	}

	return value.tointeger();
}

// Bound length before integer conversion so huge hand-edited values cannot overflow.
cf_soldier_spawner.ParsePostRecoverySetting <- function( value, maximum )
{
	if ( value == null || value.len() == 0 || value.len() > 4 )
		return null;
	local count = cf_soldier_spawner.ParseSettingsCount( value );
	return ( count == null || count > maximum ) ? null : count;
}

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
cf_soldier_spawner.LoadSettings <- function()
{
	local result = { mortal = false, ammo = "unlimited", debug = false, order_all = false,
		mortal_post_heal_cap = null, mortal_post_revive_delay = null, mortal_post_heal_delay = null,
		mortal_post_heal_rate = null,
		no_revive = false, follower_ammo_errand = null, reinforcement_ammo_errand = null,
		grenade_launcher_resupply = null,
		ammo_errand_defaults_version = null,
		help_squad_size = null, help_spawn_radius = null,
		help_duration = null, help_cooldown = null,
		slot_ceiling = null, slot_ceiling_source = "learned", slot_reserve = null };
	local helpSquadSizeFound = false;
	local helpSpawnRadiusFound = false;
	local contents = FileToString( cf_soldier_spawner.SettingsPath() );
	if ( contents == null )
	{
		cf_soldier_spawner.mortal_mode = result.mortal;
		cf_soldier_spawner.ammo_mode = result.ammo;
		cf_soldier_spawner.debug_enabled = result.debug;
		cf_soldier_spawner.order_all_soldiers = result.order_all;
		cf_soldier_spawner.no_revive_mode = result.no_revive;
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
			result.ammo = ( value == "on" ) ? "unlimited" : "finite";
		else if ( key == "debuglogs" )
			result.debug = ( value == "on" );
		else if ( key == "orderall" )
			result.order_all = ( value == "on" );
		else if ( key == "stationaryselfreviveseconds" )
			result.mortal_post_revive_delay = cf_soldier_spawner.ParsePostRecoverySetting( value, 3600 );
		else if ( key == "stationaryselfhealdelay" )
			result.mortal_post_heal_delay = cf_soldier_spawner.ParsePostRecoverySetting( value, 3600 );
		else if ( key == "stationaryselfhealrate" )
		{
			// 0 would silently stop healing; the cap setting is the off switch.
			local rate = cf_soldier_spawner.ParsePostRecoverySetting( value, 100 );
			result.mortal_post_heal_rate = ( rate == null || rate < 1 ) ? null : rate;
		}
		else if ( key == "stationaryselfheal" )
			result.mortal_post_heal_cap = cf_soldier_spawner.ParsePostRecoverySetting( value, 100 );
		else if ( key == "norevive" )
			result.no_revive = ( value == "on" );
		// v2.3.0-exp1. Null rather than false when absent, so an untouched
		// settings.txt leaves the script's own default in place instead of
		// silently overwriting it with "off".
		else if ( key == "followerammoerrand" )
			result.follower_ammo_errand = ( value == "on" );
		else if ( key == "reinforcementammoerrand" )
			result.reinforcement_ammo_errand = ( value == "on" );
		else if ( key == "grenadelauncherresupply" )
			result.grenade_launcher_resupply = ( value == "on" );
		else if ( key == "ammoerranddefaultsversion" )
			result.ammo_errand_defaults_version = cf_soldier_spawner.ParseSettingsCount( value );
		// Whole seconds, digits only - ParseSettingsCount returns null for
		// anything else and that field keeps its built-in default rather than
		// throwing and aborting the whole settings load.
		else if ( key == "helpsquadsize" )
		{
			helpSquadSizeFound = true;
			result.help_squad_size = cf_soldier_spawner.ParseSettingsCount( value );
		}
		else if ( key == "helpspawnradius" )
		{
			helpSpawnRadiusFound = true;
			result.help_spawn_radius = cf_soldier_spawner.ParseSettingsCount( value );
		}
		else if ( key == "helpduration" )
			result.help_duration = cf_soldier_spawner.ParseSettingsCount( value );
		else if ( key == "helpcooldown" )
			result.help_cooldown = cf_soldier_spawner.ParseSettingsCount( value );
		else if ( key == "slotceiling" )
			result.slot_ceiling = cf_soldier_spawner.ParseSettingsCount( value );
		else if ( key == "slotceilingsource" )
			result.slot_ceiling_source = ( value == "manual" ) ? "manual" : "learned";
		else if ( key == "infectedreserve" )
			result.slot_reserve = cf_soldier_spawner.ParseSettingsCount( value );
	}

	// Existing settings files may predate either reinforcement setting. Append
	// normalized values in one write instead of rewriting the whole file,
	// preserving custom comments and any settings owned by a newer build. A
	// valid appended value also wins over an older malformed duplicate next load.
	local normalizedHelpSquadSize = result.help_squad_size;
	if ( normalizedHelpSquadSize == null )
		normalizedHelpSquadSize = cf_soldier_spawner.help_squad_size;
	else if ( normalizedHelpSquadSize < 1 )
		normalizedHelpSquadSize = 1;
	else if ( normalizedHelpSquadSize > 20 )
		normalizedHelpSquadSize = 20;

	local normalizedHelpSpawnRadius = result.help_spawn_radius;
	if ( normalizedHelpSpawnRadius == null )
		normalizedHelpSpawnRadius = cf_soldier_spawner.help_spawn_radius.tointeger();
	else if ( normalizedHelpSpawnRadius < 500 )
		normalizedHelpSpawnRadius = 500;
	else if ( normalizedHelpSpawnRadius > 4000 )
		normalizedHelpSpawnRadius = 4000;

	local settingsMigrated = false;
	local migratedContents = contents;
	// exp1 wrote both ammo errands OFF into every new settings file. exp2 made
	// the code defaults ON after live testing proved native AI never restocks
	// these soldiers, but a persisted exp1 value still overrode that default.
	// The generated exp1 comment identifies that legacy shape. Migrate it once,
	// then stamp a version so a later deliberate OFF edit stays OFF.
	local legacyAmmoErrandDefaults = result.ammo_errand_defaults_version == null
		&& result.follower_ammo_errand == false
		&& result.reinforcement_ammo_errand == false
		&& contents.find( "Both off by default: native survivor AI may already do this on its own" ) != null;
	if ( result.ammo_errand_defaults_version == null )
	{
		if ( migratedContents.len() > 0 && migratedContents.slice( migratedContents.len() - 1 ) != "\n" )
			migratedContents += "\n";
		if ( legacyAmmoErrandDefaults )
		{
			result.follower_ammo_errand = true;
			result.reinforcement_ammo_errand = true;
			migratedContents += "// migrated from exp1's obsolete ammo-errand defaults; both are on by default now\n";
			migratedContents += "followerammoerrand=on\n";
			migratedContents += "reinforcementammoerrand=on\n";
		}
		migratedContents += "ammoerranddefaultsversion=2\n";
		settingsMigrated = true;
	}
	if ( result.grenade_launcher_resupply == null )
	{
		result.grenade_launcher_resupply = false;
		if ( migratedContents.len() > 0 && migratedContents.slice( migratedContents.len() - 1 ) != "\n" )
			migratedContents += "\n";
		migratedContents += "// off keeps Grenade Launcher ammunition map-limited; on lets followers refill it at ammo piles\n";
		migratedContents += "grenadelauncherresupply=off\n";
		settingsMigrated = true;
	}
	if ( !helpSquadSizeFound || normalizedHelpSquadSize != result.help_squad_size )
	{
		result.help_squad_size = normalizedHelpSquadSize;
		if ( migratedContents.len() > 0 && migratedContents.slice( migratedContents.len() - 1 ) != "\n" )
			migratedContents += "\n";
		migratedContents += "// helpsquadsize is how many soldiers a help! call requests (1-20; 5 by default)\n";
		migratedContents += "helpsquadsize=" + normalizedHelpSquadSize + "\n";
		settingsMigrated = true;
	}
	if ( !helpSpawnRadiusFound || normalizedHelpSpawnRadius != result.help_spawn_radius )
	{
		result.help_spawn_radius = normalizedHelpSpawnRadius;
		if ( migratedContents.len() > 0 && migratedContents.slice( migratedContents.len() - 1 ) != "\n" )
			migratedContents += "\n";
		migratedContents += "// helpspawnradius is the farthest a hidden help! arrival may be from the caller (500-4000; 1000 by default)\n";
		migratedContents += "helpspawnradius=" + normalizedHelpSpawnRadius + "\n";
		settingsMigrated = true;
	}
	if ( result.mortal_post_heal_cap == null )
	{
		result.mortal_post_heal_cap = cf_soldier_spawner.mortal_post_heal_cap;
		migratedContents += "\n// stationaryselfheal: 0 disables; 1-100 permanent HP cap (default 80). 1 HP/sec after stationaryselfhealdelay seconds without damage.\n";
		migratedContents += "stationaryselfheal=" + result.mortal_post_heal_cap + "\n";
		settingsMigrated = true;
	}
	if ( result.mortal_post_revive_delay == null )
	{
		result.mortal_post_revive_delay = cf_soldier_spawner.mortal_post_revive_delay;
		migratedContents += "\n// stationaryselfreviveseconds: 0 disables self-revive; 1-3600 seconds (default 5). Human/bot revive cancellation restarts the full wait.\n";
		migratedContents += "stationaryselfreviveseconds=" + result.mortal_post_revive_delay.tointeger() + "\n";
		settingsMigrated = true;
	}
	if ( result.mortal_post_heal_delay == null )
	{
		result.mortal_post_heal_delay = cf_soldier_spawner.mortal_post_heal_delay;
		migratedContents += "\n// stationaryselfhealdelay: 0-3600 damage-free seconds before healing (default 10); 0 removes the wait, healing stays 1 HP/sec.\n";
		migratedContents += "stationaryselfhealdelay=" + result.mortal_post_heal_delay.tointeger() + "\n";
		settingsMigrated = true;
	}
	if ( result.mortal_post_heal_rate == null )
	{
		result.mortal_post_heal_rate = cf_soldier_spawner.mortal_post_heal_rate;
		migratedContents += "\n// stationaryselfhealrate: 1-100 HP restored per second once healing starts (default 1).\n";
		migratedContents += "stationaryselfhealrate=" + result.mortal_post_heal_rate + "\n";
		settingsMigrated = true;
	}
	if ( settingsMigrated )
	{
		try
		{
			StringToFile( cf_soldier_spawner.SettingsPath(), migratedContents );
		}
		catch ( error )
		{
			printl( "[CF Finale Soldiers] Could not migrate settings.txt: " + error );
		}
	}

	return result;
}

// Writes all current settings every time any one changes - simpler
// and safer than a read-modify-write on a 2-key file, and both values
// already live on this same table. The unlimitedammo line is preceded by
// a "//" comment explaining what "off" actually does in-game, and which
// soldiers it reaches - neither is obvious from the key name alone to
// someone hand-editing the file. LoadSettings() already skips
// any line starting with "//", matching the comment convention every
// other .cfg/.txt file in this addon already uses (see cf_autospawn.nut's
// ParseLine).
cf_soldier_spawner.SaveSettings <- function()
{
	local text = "mortal=" + ( cf_soldier_spawner.mortal_mode ? "on" : "off" ) + "\n";
	text += "// stationaryselfheal: 0 disables; 1-100 permanent HP cap (default 80). 1 HP/sec after stationaryselfhealdelay seconds without damage.\n";
	text += "stationaryselfheal=" + cf_soldier_spawner.mortal_post_heal_cap + "\n";
	text += "// stationaryselfreviveseconds: 0 disables self-revive; 1-3600 seconds (default 5). Human/bot revive cancellation restarts the full wait.\n";
	text += "stationaryselfreviveseconds=" + cf_soldier_spawner.mortal_post_revive_delay.tointeger() + "\n";
	text += "// stationaryselfhealdelay: 0-3600 damage-free seconds before healing (default 10); 0 removes the wait, healing stays 1 HP/sec.\n";
	text += "stationaryselfhealdelay=" + cf_soldier_spawner.mortal_post_heal_delay.tointeger() + "\n";
	text += "// stationaryselfhealrate: 1-100 HP restored per second once healing starts (default 1).\n";
	text += "stationaryselfhealrate=" + cf_soldier_spawner.mortal_post_heal_rate + "\n";
	text += "// unlimitedammo off means a following soldier or a help! reinforcement runs out of ammunition and\n";
	text += "// fights on with a pistol until it finds an ammo pile or a weapon of its class; a soldier holding\n";
	text += "// a post keeps an unlimited supply either way, because it can never walk to a resupply\n";
	text += "unlimitedammo=" + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "on" : "off" ) + "\n";
	text += "// debuglogs controls only lines explicitly tagged DEBUG; normal information remains visible\n";
	text += "debuglogs=" + ( cf_soldier_spawner.debug_enabled ? "on" : "off" ) + "\n";
	text += "// orderall on lets go/defend orders reach every soldier on the map, not only the ones following you\n";
	text += "orderall=" + ( cf_soldier_spawner.order_all_soldiers ? "on" : "off" ) + "\n";
	text += "// norevive on means a soldier that runs out of health dies on the spot instead of going down;\n";
	text += "// its body is still left behind and can still be defibrillated. help! reinforcements ignore this\n";
	text += "// setting and always die outright.\n";
	text += "norevive=" + ( cf_soldier_spawner.no_revive_mode ? "on" : "off" ) + "\n";
	text += "// followerammoerrand and reinforcementammoerrand let a soldier that has run out walk to a map\n";
	text += "// ammo pile and restock. Both are on by default; set either off to disable that errand.\n";
	text += "// Only relevant with unlimitedammo off.\n";
	text += "followerammoerrand=" + ( cf_soldier_spawner.follower_ammo_errand ? "on" : "off" ) + "\n";
	text += "reinforcementammoerrand=" + ( cf_soldier_spawner.reinforcement_ammo_errand ? "on" : "off" ) + "\n";
	text += "// Grenade Launcher ammunition stays map-limited by default: off makes a dry launcher seek another\n";
	text += "// weapon, preferring a Grenade Launcher or M60 before a rifle/SMG fallback. Set on to refill at piles.\n";
	text += "grenadelauncherresupply=" + ( cf_soldier_spawner.grenade_launcher_resupply ? "on" : "off" ) + "\n";
	text += "ammoerranddefaultsversion=2\n";
	text += "// helpsquadsize is how many soldiers a help! call requests (1-20; 5 by default). The map's\n";
	text += "// hidden approaches and the player-slot budget can still make fewer arrive.\n";
	text += "helpsquadsize=" + cf_soldier_spawner.help_squad_size + "\n";
	text += "// helpspawnradius is the farthest a hidden help! arrival may be from the caller\n";
	text += "// (500-4000 units; 1000 by default). Larger searches can make soldiers take longer to arrive.\n";
	text += "helpspawnradius=" + cf_soldier_spawner.help_spawn_radius.tointeger() + "\n";
	text += "// helpduration is how many seconds a help! reinforcement holds its position once it arrives,\n";
	text += "// and helpcooldown is how long a player waits between calls. Whole seconds.\n";
	text += "helpduration=" + cf_soldier_spawner.help_duration.tointeger() + "\n";
	text += "helpcooldown=" + cf_soldier_spawner.help_cooldown.tointeger() + "\n";
	text += "// slotceiling is this server's maxplayers, which VScript cannot read: auto means not known yet,\n";
	text += "// and it is filled in automatically the first time a soldier spawn fails for lack of a slot\n";
	text += "slotceiling=" + ( cf_soldier_spawner.slot_ceiling == null ? "auto" : cf_soldier_spawner.slot_ceiling.tostring() ) + "\n";
	text += "slotceilingsource=" + cf_soldier_spawner.slot_ceiling_source + "\n";
	text += "// infectedreserve is how many player slots soldiers leave free for special infected and the Tank;\n";
	text += "// auto derives it from z_max_player_zombies, 0 disables the reserve entirely\n";
	text += "infectedreserve=" + ( cf_soldier_spawner.slot_reserve_override == null ? "auto" : cf_soldier_spawner.slot_reserve_override.tostring() ) + "\n";
	StringToFile( cf_soldier_spawner.SettingsPath(), text );
}

//-----------------------------------------------------
// Player-slot budget commands (!cfslots, !cfreserve)
//-----------------------------------------------------
// See the slot_ceiling block in cf_soldier_spawner.nut for why this
// exists at all: soldiers and infected share one maxplayers pool, and
// soldiers filling it stops the director spawning special infected and
// Tanks. These two commands are the manual override for both halves of
// the budget - what the pool size is, and how much of it stays free.

cf_soldier_spawner.ShowSlotStatus <- function()
{
	local budget = cf_soldier_spawner.GetSlotBudget();
	local slots = budget.slots;

	cf_soldier_spawner.Print( "Player slots in use: " + slots.total
		+ ( budget.ceiling == null ? "" : "/" + budget.ceiling )
		+ " - " + slots.humans + " human(s), " + slots.survivor_bots + " survivor bot(s), "
		+ slots.soldiers + " soldier(s), " + slots.infected + " infected." );

	if ( budget.ceiling == null )
	{
		cf_soldier_spawner.Print( "Server slot total (maxplayers) is not known yet, so soldier spawns are not"
			+ " capped by this addon. It is learned automatically the first time a spawn fails for lack of"
			+ " a slot, or set now with !cfslots <number>." );
	}
	else
	{
		cf_soldier_spawner.Print( "Slot total is " + budget.ceiling
			+ " (" + cf_soldier_spawner.slot_ceiling_source + "); " + budget.free + " free, "
			+ ( budget.spare < 0 ? 0 : budget.spare ) + " of those available to soldiers." );
	}

	cf_soldier_spawner.Print( "Infected reserve: " + cf_soldier_spawner.GetInfectedSlotReserve()
		+ " slot(s)" + ( cf_soldier_spawner.slot_reserve_override == null ? " (auto, from z_max_player_zombies)" : " (set with !cfreserve)" )
		+ ". Infected and Tanks are player-slot bots too - with no slot free the director spawns none." );
}

// !cfslots <number> declares maxplayers directly; !cfslots auto forgets it
// and lets a failed spawn re-learn it. A declared value is never
// overwritten by the self-heal in GetSlotBudget.
cf_soldier_spawner.SetSlotCeiling <- function( value )
{
	if ( value == null )
	{
		cf_soldier_spawner.slot_ceiling = null;
		cf_soldier_spawner.slot_ceiling_source = "learned";
		cf_soldier_spawner.SaveSettings();
		cf_soldier_spawner.Print( "Server slot total cleared - soldier spawns are uncapped again until a"
			+ " failed spawn re-learns it." );
		return;
	}

	if ( value < 1 )
	{
		cf_soldier_spawner.Print( "Slot total must be at least 1, or 'auto' to forget it." );
		return;
	}

	cf_soldier_spawner.slot_ceiling = value;
	cf_soldier_spawner.slot_ceiling_source = "manual";
	cf_soldier_spawner.SaveSettings();
	cf_soldier_spawner.Print( "Server slot total set to " + value + ". Soldiers can use it minus "
		+ cf_soldier_spawner.GetInfectedSlotReserve() + " slot(s) reserved for infected."
		+ " Type !cfslots on its own for the full breakdown." );
}

// !cfreserve <number> / !cfreserve auto. 0 is allowed and means the old
// pre-budget behavior: soldiers may take every remaining slot, and the
// director gets whatever is left, which may be nothing.
cf_soldier_spawner.SetInfectedSlotReserve <- function( value )
{
	if ( value == null )
	{
		cf_soldier_spawner.slot_reserve_override = null;
		cf_soldier_spawner.SaveSettings();
		cf_soldier_spawner.Print( "Infected slot reserve back to auto: "
			+ cf_soldier_spawner.GetInfectedSlotReserve() + " slot(s), from z_max_player_zombies." );
		return;
	}

	if ( value < 0 )
	{
		cf_soldier_spawner.Print( "Infected slot reserve cannot be negative. Use 0 to disable it, or 'auto'." );
		return;
	}

	cf_soldier_spawner.slot_reserve_override = value;
	cf_soldier_spawner.SaveSettings();
	if ( value == 0 )
		cf_soldier_spawner.Print( "Infected slot reserve disabled. Soldiers may now fill every player slot,"
			+ " which can stop special infected and finale Tanks from spawning at all." );
	else
		cf_soldier_spawner.Print( "Infected slot reserve set to " + value + " player slot(s)." );
}

// Match half of the pair below, kept separate so the caller can run the
// normal HasCommandAccess gate between recognizing the command and acting
// on it, exactly like every other command path in this addon.
cf_soldier_spawner.IsSlotBudgetChatCommand <- function( text )
{
	local parts = split( text, " " );
	if ( parts.len() == 0 )
		return false;

	switch ( parts[0] )
	{
	case "!cfslots":
	case "/cfslots":
	case "!cfreserve":
	case "/cfreserve":
		return true;
	}

	return false;
}

// These two take a numeric argument, so they are matched on the first
// word the way cf_autospawn.nut already matches !cfmark <type>, rather
// than through IsSpawnerChatCommand's exact-string switch (which cannot
// enumerate numbers). Returns true when the text was ours and handled.
cf_soldier_spawner.HandleSlotChatCommand <- function( text )
{
	local parts = split( text, " " );
	if ( parts.len() == 0 )
		return false;

	local command = parts[0];
	local isReserve = ( command == "!cfreserve" || command == "/cfreserve" );
	if ( !isReserve && command != "!cfslots" && command != "/cfslots" )
		return false;

	if ( parts.len() < 2 )
	{
		cf_soldier_spawner.ShowSlotStatus();
		return true;
	}

	local argument = parts[1];
	local parsed = cf_soldier_spawner.ParseSettingsCount( argument );
	if ( parsed == null && argument != "auto" )
	{
		cf_soldier_spawner.Print( "Usage: " + command + " <number>, or " + command
			+ " auto. With no argument it just reports the current slot budget." );
		return true;
	}

	if ( isReserve )
		cf_soldier_spawner.SetInfectedSlotReserve( parsed );
	else
		cf_soldier_spawner.SetSlotCeiling( parsed );
	return true;
}

cf_soldier_spawner.SetMortalMode <- function( enabled )
{
	cf_soldier_spawner.mortal_mode = enabled;
	cf_soldier_spawner.ApplyMortalModeToLiveSoldiers( enabled );
	cf_soldier_spawner.SaveSettings();
	if ( enabled )
		cf_soldier_spawner.Print( "Mortal soldiers: ON. Soldiers can now be damaged and killed by infected." );
	else
		cf_soldier_spawner.Print( "Mortal soldiers: OFF. Soldiers are invulnerable again." );
}

cf_soldier_spawner.ToggleMortalMode <- function()
{
	cf_soldier_spawner.SetMortalMode( !cf_soldier_spawner.mortal_mode );
}

// !cfnorevive - whether a soldier goes down or dies when its health runs out.
// See the no_revive_mode block in cf_soldier_spawner.nut for what each state
// means, and ApplyInstantDeathOnIncap for how the death itself is produced.
cf_soldier_spawner.SetNoReviveMode <- function( enabled )
{
	cf_soldier_spawner.no_revive_mode = enabled;
	cf_soldier_spawner.ApplyNoReviveToLiveSoldiers( enabled );
	cf_soldier_spawner.SaveSettings();
	if ( enabled )
		cf_soldier_spawner.Print( "No-revive soldiers: ON. A soldier that runs out of health dies on the spot instead of going down - its body can still be defibrillated, and nobody leaves their post to pick it up." );
	else
		cf_soldier_spawner.Print( "No-revive soldiers: OFF. Soldiers go down and can be picked up again." );
}

cf_soldier_spawner.ToggleNoReviveMode <- function()
{
	cf_soldier_spawner.SetNoReviveMode( !cf_soldier_spawner.no_revive_mode );
}

// Applies the toggle to soldiers ALREADY standing, in both directions.
//
// Unlike ApplyMortalModeToLiveSoldiers this needs no deferral for an
// incapacitated soldier and takes no risk on one: it writes a single netprop
// and never re-teams anything, so there is no state a soldier can be in where
// the write is unsafe. A soldier already on the floor when the toggle is turned
// on simply stays there - the revive count is read when a soldier goes down,
// not while it is down - and it will die outright the next time instead.
//
// help! reinforcements are skipped in BOTH directions. They are always
// no-revive regardless of this setting, so turning it off must not quietly
// hand a called-in squad the ability to be picked up.
cf_soldier_spawner.ApplyNoReviveToLiveSoldiers <- function( enabled )
{
	local appliedCount = 0;
	local skippedHelpCount = 0;

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_bot" in scope ) )
			continue;

		if ( ( "cf_soldier_help_temp" in scope ) && scope["cf_soldier_help_temp"] )
		{
			skippedHelpCount++;
			continue;
		}

		cf_soldier_spawner.ApplyInstantDeathOnIncap( soldier, enabled );
		appliedCount++;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ApplyNoReviveToLiveSoldiers( " + enabled
		+ " ): applied to " + appliedCount + ", skipped " + skippedHelpCount + " reinforcement(s), which are always no-revive." );
}

// !cforderall - how far an order reaches. See the order_all_soldiers block in
// cf_soldier_spawner.nut for what each state means and why the ON state is
// deliberately map-wide.
cf_soldier_spawner.SetOrderAllMode <- function( enabled )
{
	cf_soldier_spawner.order_all_soldiers = enabled;
	cf_soldier_spawner.SaveSettings();
	if ( enabled )
		cf_soldier_spawner.Print( "Order all soldiers: ON. go/defend orders now reach every soldier on the map, not only the ones following you." );
	else
		cf_soldier_spawner.Print( "Order all soldiers: OFF. go/defend orders reach only the soldiers following you; soldiers holding a post stay where they are." );
}

cf_soldier_spawner.ToggleOrderAllMode <- function()
{
	cf_soldier_spawner.SetOrderAllMode( !cf_soldier_spawner.order_all_soldiers );
}

//-----------------------------------------------------
// Who an order may reach
//-----------------------------------------------------

// One rule for every order form, so "<name> go", "<name> defend", "all go" and
// "all defend" can never disagree about who they are allowed to move.
//
// The source allow-list is the same "manual"/"auto" gate FindFollowTarget and
// the name lookup already apply, and it is checked FIRST so !cforderall can
// never reach a FinaleSpawn soldier - one that walks away from the rescue
// vehicle can leave the "everyone aboard" check unsatisfiable and hang the end
// of the map, and that is true however much authority the caller has.
//
// Incapacitated and ledge-hanging soldiers are refused as well. A move order
// against a crawling body is not carried out, and counting one would report an
// order that never happened - the errand system already gates on exactly this
// pair for the same reason.
// Everything about a soldier that decides whether it can take ANY order at
// all, before the question of who is allowed to give it. Split out because the
// distress call (cf_soldier/help.nut) applies its own ownership rule on top of
// exactly this state test, and the two must never drift apart.
cf_soldier_spawner.IsSoldierOrderReady <- function( soldier )
{
	if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier )
		|| !soldier.ValidateScriptScope() )
		return false;
	if ( soldier.IsDead() || soldier.IsDying() || soldier.IsIncapacitated()
		|| soldier.IsHangingFromLedge() )
		return false;

	// A help! reinforcement takes no orders at all. It has one job for one
	// minute and then it leaves, and an order given to it would be carried out
	// by a soldier that is about to be removed from under the caller.
	local scope = soldier.GetScriptScope();
	if ( ( "cf_soldier_help_temp" in scope ) && scope.cf_soldier_help_temp )
		return false;

	local soldierSource = cf_soldier_spawner.GetSoldierSource( soldier );
	return soldierSource == "manual" || soldierSource == "auto";
}

cf_soldier_spawner.IsSoldierCommandable <- function( soldier, owner )
{
	if ( !cf_soldier_spawner.IsSoldierOrderReady( soldier ) )
		return false;

	if ( cf_soldier_spawner.order_all_soldiers )
		return true;

	if ( owner == null || !owner.IsValid() )
		return false;

	local scope = soldier.GetScriptScope();
	if ( !( "cf_soldier_following" in scope ) || !scope.cf_soldier_following )
		return false;

	return ( "cf_soldier_follow_owner" in scope )
		&& scope.cf_soldier_follow_owner == owner.GetPlayerUserId();
}

// Everyone an "all" order may move: the caller's own followers by default, or
// every soldier on the map once !cforderall is on.
cf_soldier_spawner.CollectOrderableSoldiers <- function( owner )
{
	local squad = [];
	if ( owner == null || !owner.IsValid() )
		return squad;

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( cf_soldier_spawner.IsSoldierCommandable( soldier, owner ) )
			squad.append( soldier );
	}

	return squad;
}

// Why an "all" order found nobody - the two states have different answers, and
// "no soldiers are following you" is actively misleading once !cforderall is on.
cf_soldier_spawner.DescribeEmptyOrderSquad <- function()
{
	if ( cf_soldier_spawner.order_all_soldiers )
		return "There are no soldiers out there to command.";

	return "No soldiers are following you. Use !cforderall to command soldiers holding a post as well.";
}

// Why a soldier that was named by name cannot take the order. Only ever called
// for a soldier the caller successfully named, so it always ends in the one
// thing they can do about it.
cf_soldier_spawner.DescribeUncommandableSoldier <- function( soldier, displayName )
{
	if ( soldier.IsIncapacitated() || soldier.IsHangingFromLedge() )
		return displayName + " is down and cannot take an order right now.";

	if ( !cf_soldier_spawner.order_all_soldiers )
		return displayName + " is holding a post, not following you. Use !cforderall to command soldiers holding a post as well.";

	return displayName + " can't take that order right now.";
}

// !cffollowstop - releases every soldier following the caller at once. The
// escape hatch for a follower that ended up somewhere awkward to re-aim at,
// since the only other way to stop one is to look right at it and press E.
//
// The count/no-op reporting lives here rather than in the events.nut switch
// so that case stays a single call like every other one - the switch has no
// precedent for declaring a local inside a case.
cf_soldier_spawner.HandleFollowStopCommand <- function( owner )
{
	local released = cf_soldier_spawner.StopAllFollowingForOwner( owner );
	if ( released > 0 )
		cf_soldier_spawner.PrivatePrint( owner, released + " soldier(s) are holding position." );
	else
		cf_soldier_spawner.PrivatePrint( owner, "No soldiers are following you." );
}

//-----------------------------------------------------
// Follow toggle (E-key) input path
//-----------------------------------------------------

// Resolves a player's aim into the one soldier they are looking at, or null.
//
// MANUAL AND AUTOSPAWN SOLDIERS. cf_soldier_spawner.spawned holds EVERY
// soldier regardless of origin: SetupSoldier appends unconditionally, so
// AutoSpawn and FinaleSpawn soldiers sit in the same array as manual ones.
// (The pre-split build's own comment here claimed this array was manual-only
// and was simply wrong - its follow toggle would have grabbed autospawned
// soldiers too.) The source is therefore checked explicitly below, per
// soldier, rather than inferred from the roster.
//
// "finale" is excluded permanently, and this is not a tuning decision: a
// FinaleSpawn soldier that walks away from the rescue vehicle can leave the
// "everyone aboard" check unsatisfiable, which hangs the end of the map (the
// same class of failure documented on MakeStationary and
// AreAllRealSurvivorsAboard).
//
// Borrowing an AutoSpawn soldier does NOT disturb its saved mark. The points
// live in ems/finale_soldier/<map>.txt and nothing in the follow path writes
// that file - only the live soldier's cf_soldier_hold_origin moves. Telling it
// to hold parks it where it stands, exactly like a manual spawn, and the next
// round restart respawns the whole marked layout from the .txt as usual.
//
// The player must actually be AIMING at the soldier, not merely standing near
// one: candidates are filtered by follow_aim_dot (an eye-forward cone) and
// the winner is whichever soldier is closest to the crosshair, NOT whichever
// is physically nearest. An earlier version selected by distance and only
// line-of-sight traced, which fired the toggle whenever a soldier happened to
// be beside the player regardless of view direction.
//
// Each soldier is tested at three heights (eye, chest, torso - the same
// spread GetTargetAimPoints already uses for combat targeting) so aiming
// anywhere on the body counts, not just dead-center mass.
//
// The surviving candidate still gets a visibility trace, so a real usable
// entity (door, button, item) between the player and the soldier wins and
// follow never fires - deferring correctly to the real interaction.
cf_soldier_spawner.FindFollowTarget <- function( reviver )
{
	if ( reviver == null || !reviver.IsValid() )
		return null;

	local eyeOrigin = reviver.EyePosition();
	local forward = reviver.EyeAngles().Forward();
	local rangeSqr = cf_soldier_spawner.follow_use_range * cf_soldier_spawner.follow_use_range;

	local best = null;
	local bestDot = null;
	local bestPoint = null;
	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier )
			|| soldier.IsDead() || soldier.IsDying() || soldier.IsIncapacitated() )
			continue;

		// A help! reinforcement is not yours to keep. It already follows the
		// caller for its own window and then leaves, and letting E toggle it
		// would either strand it holding a post it is about to be deleted from,
		// or hand the player a soldier that vanishes a minute later.
		if ( soldier.ValidateScriptScope() )
		{
			local helpScope = soldier.GetScriptScope();
			if ( ( "cf_soldier_help_temp" in helpScope ) && helpScope.cf_soldier_help_temp )
				continue;
		}

		// Allow-list, not a deny-list, so an unrecognised source can never
		// become followable by accident. The three real tokens are "manual",
		// "auto" and "finale" - see RemoveAllBySource's callers in
		// cf_textmenu.nut, which enumerates all three.
		local soldierSource = cf_soldier_spawner.GetSoldierSource( soldier );
		if ( soldierSource != "manual" && soldierSource != "auto" )
			continue;

		local origin = soldier.GetOrigin();
		local points = [ soldier.EyePosition(), origin + Vector( 0, 0, 52 ), origin + Vector( 0, 0, 38 ) ];
		foreach ( point in points )
		{
			local toTarget = point - eyeOrigin;
			if ( toTarget.LengthSqr() > rangeSqr )
				continue;

			local length = toTarget.Length();
			if ( length < 0.1 )
				continue;

			local dot = ( toTarget.x * forward.x + toTarget.y * forward.y + toTarget.z * forward.z ) / length;
			if ( dot < cf_soldier_spawner.follow_aim_dot )
				continue;
			if ( best != null && dot <= bestDot )
				continue;

			best = soldier;
			bestDot = dot;
			bestPoint = point;
		}
	}

	if ( best == null )
		return null;

	local trace =
	{
		start = eyeOrigin,
		end = bestPoint,
		mask = 1174421507, // TRACE_MASK_SHOT
		ignore = reviver
	};
	if ( !TraceLine( trace ) )
		return null;
	if ( ( "hit" in trace ) && trace.hit
		&& !( ( "enthit" in trace ) && trace.enthit == best )
		&& !( ( "fraction" in trace ) && trace.fraction >= 0.995 ) )
		return null;

	return best;
}

// Follow toggle (E-key) input polling. Same lazily-created, never-detached
// info_target thinker pattern as EnsureDefibFallbackThinker and
// EnsureFallMuteThinker - see FollowInputThink for what it actually does.
cf_soldier_spawner.EnsureFollowInputThinker <- function()
{
	local thinker = cf_soldier_spawner.follow_input_thinker;
	if ( thinker == null || !thinker.IsValid() )
		thinker = Entities.FindByName( null, "cf_soldier_follow_input_thinker" );
	if ( thinker == null || !thinker.IsValid() )
		thinker = SpawnEntityFromTable( "info_target", { targetname = "cf_soldier_follow_input_thinker" } );
	if ( thinker == null || !thinker.IsValid() || !thinker.ValidateScriptScope() )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] could not create follow input thinker." );
		return;
	}

	cf_soldier_spawner.follow_input_thinker = thinker;
	local scope = thinker.GetScriptScope();
	scope.rawset( "CFFollowInputThink", function()
	{
		return cf_soldier_spawner.FollowInputThink();
	} );
	AddThinkToEnt( thinker, "CFFollowInputThink" );
}

// Polls every live human survivor's +use button for a RISING EDGE aimed at a
// soldier, and toggles follow on the hit.
//
// The edge is what follow_use_prev_pressed exists for. GetButtonMask()
// reports a button that is currently down, not a press event - without the
// per-userid previous state below, holding E re-toggles follow on and off
// every poll tick instead of once per press.
//
// A miss must be completely silent. E is shared with every real interaction
// in the game, so FindFollowTarget returning null falls through untouched and
// reviving, healing, and using real objects keep working normally. The press
// is never consumed either way - nothing here writes back to the button mask.
//
// HasCommandAccess is deliberately checked AFTER FindFollowTarget, even
// though that is the more expensive call: it prints its own denial message,
// and checking it first would nag a non-admin on every E press anywhere on
// the map. Behind the aim test it can only fire when someone actually aimed
// at a soldier and pressed E - a real attempt, which deserves the answer.
cf_soldier_spawner.FollowInputThink <- function()
{
	if ( cf_soldier_spawner.spawned.len() == 0 )
		return 0.25;

	// Keeps the carryover record's health field honest. A follower's health
	// changes with no event this addon can hang a write on - infected damage it
	// and native survivor AI heals it - so the record is polled up to date
	// instead. RefreshCarryoverRecord returns immediately when nothing changed.
	//
	// Gated on carryover_restored, which means this map load has already made
	// its restore decision. Before that point the file still holds the PREVIOUS
	// map's squad and this map's soldiers do not exist yet, so a refresh would
	// overwrite the record with nothing moments before the restore reads it.
	if ( cf_soldier_spawner.carryover_restored )
	{
		local now = Time();
		if ( now - cf_soldier_spawner.carryover_poll_time >= cf_soldier_spawner.carryover_poll_interval )
		{
			cf_soldier_spawner.carryover_poll_time = now;
			cf_soldier_spawner.RefreshCarryoverRecord();
		}
	}

	for ( local reviver; reviver = Entities.FindByClassname( reviver, "player" ); )
	{
		if ( reviver == null || !reviver.IsValid() || IsPlayerABot( reviver )
			|| reviver.IsDead() || reviver.IsDying() || reviver.IsIncapacitated() )
			continue;

		local pressKey = reviver.GetPlayerUserId().tostring();
		local pressed = ( reviver.GetButtonMask() & cf_soldier_spawner.IN_USE ) != 0;
		local wasPressed = ( pressKey in cf_soldier_spawner.follow_use_prev_pressed )
			&& cf_soldier_spawner.follow_use_prev_pressed[ pressKey ];
		cf_soldier_spawner.follow_use_prev_pressed[ pressKey ] <- pressed;

		if ( !pressed || wasPressed )
			continue;

		local target = cf_soldier_spawner.FindFollowTarget( reviver );
		if ( target == null )
			continue;
		if ( !cf_soldier_spawner.HasCommandAccess( reviver ) )
			continue;

		cf_soldier_spawner.ToggleSoldierFollow( target, reviver );
	}

	return 0.1;
}

//-----------------------------------------------------
// "<name> go" order - move a soldier to the caller's crosshair
//-----------------------------------------------------

// Folds a display name down to a comparable token: lowercased, with the rank
// abbreviation's period dropped, so "Sgt. Miller", "sgt. miller" and
// "sgt miller" all resolve to the same soldier. split() drops the separators
// it matches, which is exactly the period removal wanted here - the space that
// followed it survives because it is part of the second piece.
cf_soldier_spawner.NormalizeSoldierName <- function( value )
{
	if ( value == null )
		return "";

	local pieces = split( strip( value.tolower() ), "." );
	local out = "";
	foreach ( piece in pieces )
		out += piece;
	return strip( out );
}

// Every live soldier whose display name matches `name`, either in full
// ("sgt. miller") or by surname alone ("miller") - typing the rank every time
// is a nuisance in the middle of a fight, and the name pool has no repeated
// surnames, so the short form is unambiguous in practice. Returns an array
// because a duplicate name is still possible in principle (see
// PickSoldierDisplayName's last-resort fallback), and an order aimed at two
// soldiers at once must be refused rather than guessed at.
//
// Same source allow-list as FindFollowTarget, for the same reason: a
// FinaleSpawn soldier that walks away from the rescue vehicle can leave the
// "everyone aboard" check unsatisfiable and hang the end of the map. An
// unrecognised source fails closed.
// The name the game actually draws over a soldier, which is NOT always the name
// this addon picked for it. When two soldiers end up with the same name, the
// engine dedups the second one's DISPLAYED name with a "(1)" prefix - live
// observed as "(1)Cpl. Nguyen" - while both entity scopes still hold the plain
// "Cpl. Nguyen" that PickSoldierDisplayName handed out. m_szNetname is that
// displayed string (see DescribePlayerForDebug), and the netprop read is
// wrapped for the same reason it is there: an engine build without the prop
// must not turn name resolution into an error.
cf_soldier_spawner.GetSoldierNetname <- function( soldier )
{
	try
	{
		return NetProps.GetPropString( soldier, "m_szNetname" );
	}
	catch ( error ) {}

	return null;
}

// Resolves a typed name to soldiers, in three tiers, best first:
//
//   1. the DISPLAYED name (m_szNetname) exactly - "(1)sgt. miller"
//   2. the addon's own display name exactly      - "sgt. miller"
//   3. the surname alone                         - "miller"
//
// Only the best non-empty tier is returned, and that ordering is what makes a
// duplicated name addressable at all. With two "Sgt. Miller"s on the map, the
// engine has already made their displayed names unique, so typing what is
// actually written over one of them ("(1)Sgt. Miller") wins on tier 1 and
// resolves to exactly that soldier - while "Sgt. Miller" resolves to the one
// whose displayed name really is "Sgt. Miller", because it too is an exact
// tier-1 hit and the duplicate is not.
//
// Without the tiers, both soldiers matched every form of the name, every order
// was refused as ambiguous, and neither could ever be commanded - which is
// exactly the state a rare duplicate would have left them in.
//
// Tier 3 stays deliberately loose (typing a rank mid-fight is a nuisance) and
// therefore stays ambiguous for a duplicate: "miller go" with two Millers is
// refused, and the caller is shown both displayed names to pick from.
//
// Returns an array because a refusal has to be able to say what it was torn
// between; the source allow-list is the same "manual"/"auto" gate as
// FindFollowTarget, so a FinaleSpawn soldier is never addressable.
cf_soldier_spawner.CollectSoldierNameMatches <- function( name )
{
	local tiers = { netname = [], display = [], surname = [] };

	local wanted = cf_soldier_spawner.NormalizeSoldierName( name );
	if ( wanted == "" )
		return tiers;

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier )
			|| soldier.IsDead() || soldier.IsDying() || !soldier.ValidateScriptScope() )
			continue;

		local soldierSource = cf_soldier_spawner.GetSoldierSource( soldier );
		if ( soldierSource != "manual" && soldierSource != "auto" )
			continue;

		local netname = cf_soldier_spawner.NormalizeSoldierName(
			cf_soldier_spawner.GetSoldierNetname( soldier ) );
		if ( netname != "" && netname == wanted )
		{
			tiers.netname.append( soldier );
			continue;
		}

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_display_name" in scope ) )
			continue;

		local normalized = cf_soldier_spawner.NormalizeSoldierName( scope["cf_soldier_display_name"] );
		if ( normalized == "" )
			continue;

		if ( normalized == wanted )
		{
			tiers.display.append( soldier );
			continue;
		}

		local bits = split( normalized, " " );
		if ( bits.len() > 1 && bits[ bits.len() - 1 ] == wanted )
			tiers.surname.append( soldier );
	}

	return tiers;
}

// The best non-empty tier for a name as typed. Tier order is what makes an
// engine-deduplicated name addressable: with two "Sgt. Miller"s, only the
// original's DISPLAYED name is literally "Sgt. Miller", so it wins tier 1
// while the duplicate (displayed "(1)Sgt. Miller") does not.
cf_soldier_spawner.FindSoldiersByName <- function( name )
{
	local tiers = cf_soldier_spawner.CollectSoldierNameMatches( name );
	if ( tiers.netname.len() > 0 )
		return tiers.netname;
	if ( tiers.display.len() > 0 )
		return tiers.display;
	return tiers.surname;
}

// Every soldier that carries this name at all, ignoring the engine's duplicate
// prefix entirely - the two "Sgt. Miller"s both answer to "miller" and to
// "sgt. miller" here, and the trailing number picks between them.
//
// Deliberately NOT tiered: tiering exists to break a tie by the displayed name,
// and the number is doing that job instead. Tiering here would hide the
// duplicate behind the original and make "sgt. miller1" resolve to nothing.
cf_soldier_spawner.FindSoldiersByBaseName <- function( baseName )
{
	local tiers = cf_soldier_spawner.CollectSoldierNameMatches( baseName );
	local matches = [];
	foreach ( soldier in tiers.netname )
		matches.append( soldier );
	foreach ( soldier in tiers.display )
		matches.append( soldier );
	foreach ( soldier in tiers.surname )
		matches.append( soldier );
	return matches;
}

// What to call a soldier when talking to the player about it: the name the
// game draws over it, so a "(1)" duplicate prefix is visible in the answer and
// the caller can retype it exactly. Falls back to the addon's own name.
cf_soldier_spawner.DescribeSoldierName <- function( soldier )
{
	local netname = cf_soldier_spawner.GetSoldierNetname( soldier );
	if ( netname != null && netname != "" )
		return netname;

	if ( soldier != null && soldier.IsValid() && soldier.ValidateScriptScope() )
	{
		local scope = soldier.GetScriptScope();
		if ( "cf_soldier_display_name" in scope )
			return scope["cf_soldier_display_name"];
	}

	return "Soldier";
}

// Splits "sgt. miller go" into its target token ("sgt. miller"), or null when
// the line does not end in " go" at all. Recognition only - whether that token
// names anything is IsSoldierGoChatCommand's question.
cf_soldier_spawner.ParseGoChatCommand <- function( text )
{
	local trimmed = strip( text.tolower() );
	if ( trimmed.len() < 4 )
		return null;
	if ( trimmed.slice( trimmed.len() - 3 ) != " go" )
		return null;

	local target = strip( trimmed.slice( 0, trimmed.len() - 3 ) );
	if ( target == "" )
		return null;

	return target;
}

// This command has no !cf prefix - the whole point is that you address a
// soldier by name the way you would address a person - so it cannot go in
// IsSpawnerChatCommand's exact-string switch, and it is matched on the live
// roster instead: a line is only ours when the words before "go" actually name
// a soldier that exists right now (or the whole squad). Ordinary chat that
// happens to end in "go" - "ok lets go" - names nobody and falls straight
// through to normal chat, unhandled.
cf_soldier_spawner.IsSoldierGoChatCommand <- function( text )
{
	local target = cf_soldier_spawner.ParseGoChatCommand( text );
	if ( target == null )
		return false;

	if ( target == "all" || target == "squad" || target == "everyone" )
		return true;

	if ( cf_soldier_spawner.FindSoldiersByName( target ).len() > 0 )
		return true;

	// "miller1" names nothing by itself; it is the base name plus a duplicate
	// number, and the line is still ours as long as the base names someone.
	local suffix = cf_soldier_spawner.SplitDuplicateSuffix( target );
	return suffix != null && cf_soldier_spawner.FindSoldiersByBaseName( suffix.baseName ).len() > 0;
}

// Reads the engine's duplicate number off a soldier's DISPLAYED name: 0 for an
// ordinary name, 1 for "(1)Sgt. Miller", 2 for "(2)Sgt. Miller", and so on.
//
// The engine will not tolerate two identically named players, so when
// PickSoldierDisplayName's last-resort fallback repeats a name the second
// soldier is displayed with a "(N)" prefix. That number is the only thing
// telling the two apart, and it is what the typed "miller1" form selects.
//
// Anything that is not a complete "(digits)" prefix reads as 0, so a name that
// merely starts with a bracket can never be mistaken for a duplicate marker.
cf_soldier_spawner.GetNetnameDuplicateIndex <- function( soldier )
{
	local netname = cf_soldier_spawner.GetSoldierNetname( soldier );
	if ( netname == null || netname.len() < 3 || netname[0] != 40 ) // '('
		return 0;

	local close = -1;
	for ( local i = 1; i < netname.len(); i++ )
	{
		local character = netname[i];
		if ( character == 41 ) // ')'
		{
			close = i;
			break;
		}
		if ( character < 48 || character > 57 ) // not a digit
			return 0;
	}

	if ( close <= 1 )
		return 0;

	return netname.slice( 1, close ).tointeger();
}

// Splits a trailing number off a typed name: "miller1" -> base "miller",
// index 1. Returns null when there is no trailing number, or when the token is
// nothing but digits.
//
// This exists so a duplicate can be addressed WITHOUT typing the engine's
// bracket form. "(1)Sgt. Miller go" still works, but nobody should have to
// type punctuation the game put there; "miller1 go" means the same thing.
cf_soldier_spawner.SplitDuplicateSuffix <- function( wanted )
{
	local end = wanted.len();
	local digitStart = end;
	while ( digitStart > 0 )
	{
		local character = wanted[ digitStart - 1 ];
		if ( character < 48 || character > 57 )
			break;
		digitStart--;
	}

	if ( digitStart == end || digitStart == 0 )
		return null;

	local baseName = strip( wanted.slice( 0, digitStart ) );
	if ( baseName == "" )
		return null;

	// Key is "baseName", not "base": `base` is a reserved word in Squirrel and
	// using it - as a parameter, a local, or a table key - is a compile error
	// that takes the whole module down with it (live: exp3 failed to include).
	return { baseName = baseName, index = wanted.slice( digitStart ).tointeger() };
}

// How the caller is told to type each candidate when a name really is
// ambiguous: the plain name for the original, name + number for a duplicate.
cf_soldier_spawner.DescribeSoldierOrderToken <- function( soldier, baseName )
{
	local index = cf_soldier_spawner.GetNetnameDuplicateIndex( soldier );
	return ( index > 0 ) ? ( baseName + index ) : baseName;
}

// Turns a typed name into exactly one soldier, or into the reason it could not.
// Returns a table: { soldier = <ent> } on success, { message = "..." } otherwise.
//
// Order of attempts, and why:
//
//   1. The name as typed. Covers every ordinary case, and still accepts the
//      engine's own "(1)sgt. miller" form for anyone who types what they see.
//   2. If that name matched several soldiers, the one WITHOUT a duplicate
//      number wins - "miller" means the original. Refusing here instead would
//      make the common form useless the moment a duplicate exists.
//   3. If the name matched nothing, a trailing number is split off and used to
//      select among the base name's soldiers - "miller1" is the soldier the
//      engine displays as "(1)Sgt. Miller".
//
// Step 1 runs before the number is ever considered, so a soldier whose real
// name ends in a digit would still be found by its own name rather than being
// read as "base name plus duplicate number".
cf_soldier_spawner.ResolveSoldierForOrder <- function( name )
{
	local matches = cf_soldier_spawner.FindSoldiersByName( name );

	if ( matches.len() == 1 )
		return { soldier = matches[0] };

	if ( matches.len() > 1 )
	{
		local originals = [];
		foreach ( candidate in matches )
		{
			if ( cf_soldier_spawner.GetNetnameDuplicateIndex( candidate ) == 0 )
				originals.append( candidate );
		}

		if ( originals.len() == 1 )
			return { soldier = originals[0] };

		// No un-numbered candidate (the original died, leaving only duplicates),
		// or somehow several: name every option in the form that selects it, so
		// the answer is something the caller can retype directly.
		local options = "";
		foreach ( index, candidate in matches )
		{
			options += ( index > 0 ? ", " : "" )
				+ cf_soldier_spawner.DescribeSoldierOrderToken( candidate, name );
		}
		return { message = "More than one soldier answers to \"" + name + "\". Say " + options + "." };
	}

	local suffix = cf_soldier_spawner.SplitDuplicateSuffix( name );
	if ( suffix == null )
		return { message = "No soldier called \"" + name + "\" is out there." };

	local baseMatches = cf_soldier_spawner.FindSoldiersByBaseName( suffix.baseName );
	if ( baseMatches.len() == 0 )
		return { message = "No soldier called \"" + suffix.baseName + "\" is out there." };

	foreach ( candidate in baseMatches )
	{
		if ( cf_soldier_spawner.GetNetnameDuplicateIndex( candidate ) == suffix.index )
			return { soldier = candidate };
	}

	if ( baseMatches.len() == 1 )
		return { message = "There is only one \"" + suffix.baseName + "\" - just say \"" + suffix.baseName + " go\"." };

	local options = "";
	foreach ( index, candidate in baseMatches )
	{
		options += ( index > 0 ? ", " : "" )
			+ cf_soldier_spawner.DescribeSoldierOrderToken( candidate, suffix.baseName );
	}
	return { message = "There is no \"" + name + "\". Say " + options + "." };
}

// "<name> go" / "all go": the named soldier (or every soldier following the
// caller) stops following, walks to whatever the caller's crosshair is on, and
// holds that spot.
//
// The destination is GetForwardSpawnOrigin - the same ground-traced,
// backed-off-the-surface crosshair point a manual !cfrifle spawn uses - so an
// ordered soldier lands somewhere it can actually stand, and a caller who is
// dead and spectating can still direct the squad by looking.
cf_soldier_spawner.HandleSoldierGoCommand <- function( owner, text )
{
	if ( owner == null || !owner.IsValid() )
		return;

	local target = cf_soldier_spawner.ParseGoChatCommand( text );
	if ( target == null )
		return;

	local destination = cf_soldier_spawner.GetForwardSpawnOrigin( owner );
	if ( destination == null )
	{
		cf_soldier_spawner.PrivatePrint( owner, "Couldn't work out where you are looking." );
		return;
	}

	if ( target == "all" || target == "squad" || target == "everyone" )
	{
		local sent = cf_soldier_spawner.SendAllFollowingToPoint( owner, destination );
		if ( sent > 0 )
			cf_soldier_spawner.PrivatePrint( owner, sent + " soldier(s) are moving to your crosshair." );
		else
			cf_soldier_spawner.PrivatePrint( owner, cf_soldier_spawner.DescribeEmptyOrderSquad() );
		return;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GO] command: target=\"" + target
		+ "\" destination=" + destination + " caller=" + owner.GetPlayerUserId() );

	local resolved = cf_soldier_spawner.ResolveSoldierForOrder( target );
	if ( !( "soldier" in resolved ) )
	{
		cf_soldier_spawner.PrivatePrint( owner, resolved.message );
		return;
	}

	local soldier = resolved.soldier;
	local displayName = cf_soldier_spawner.DescribeSoldierName( soldier );

	// Naming a soldier resolves it wherever it is standing, so the reason it
	// cannot be moved is explained here rather than by pretending the name
	// matched nothing.
	if ( !cf_soldier_spawner.IsSoldierCommandable( soldier, owner ) )
	{
		cf_soldier_spawner.PrivatePrint( owner,
			cf_soldier_spawner.DescribeUncommandableSoldier( soldier, displayName ) );
		return;
	}

	if ( cf_soldier_spawner.SendSoldierToPoint( soldier, owner, destination ) )
		cf_soldier_spawner.PrivatePrint( owner, displayName + " is moving to your crosshair." );
	else
		cf_soldier_spawner.PrivatePrint( owner, displayName + " can't take that order right now." );
}

//-----------------------------------------------------
// "all defend" order - cover the area around the caller's crosshair
//-----------------------------------------------------

// Splits "all defend 500" into { target = "all", radius = 500.0 }, or null
// when the line is not a defend order at all. A missing number comes back as
// a null radius and the caller applies the default.
//
// The number is taken off the END first, before the " defend" suffix is
// checked, because that is the only place it can appear: the target is a
// soldier's own name and a name is never followed by anything but the verb.
// Only whole numbers are read - "500.5" leaves a "." where a space is
// required and simply stops the line being a command, which is the right
// answer for a typo.
cf_soldier_spawner.ParseDefendChatCommand <- function( text )
{
	local trimmed = strip( text.tolower() );
	local radius = null;

	local end = trimmed.len();
	local digitStart = end;
	while ( digitStart > 0 )
	{
		local character = trimmed[ digitStart - 1 ];
		if ( character < 48 || character > 57 ) // not a digit
			break;
		digitStart--;
	}

	if ( digitStart < end && digitStart > 0 && trimmed[ digitStart - 1 ] == 32 ) // space
	{
		radius = trimmed.slice( digitStart ).tofloat();
		trimmed = strip( trimmed.slice( 0, digitStart ) );
	}

	if ( trimmed.len() < 8 ) // shortest possible: "x defend"
		return null;
	if ( trimmed.slice( trimmed.len() - 7 ) != " defend" )
		return null;

	local target = strip( trimmed.slice( 0, trimmed.len() - 7 ) );
	if ( target == "" )
		return null;

	return { target = target, radius = radius };
}

// Same recognition rule as "<name> go" and for the same reason: the order
// carries no !cf prefix, so it cannot live in IsSpawnerChatCommand's
// exact-string switch and is matched against the live roster instead. A line
// is only ours when the words before "defend" really do name a soldier that
// exists right now, or the whole squad - so ordinary chat that happens to end
// in "defend" ("we should all defend") names nobody and falls straight through.
cf_soldier_spawner.IsSoldierDefendChatCommand <- function( text )
{
	local parsed = cf_soldier_spawner.ParseDefendChatCommand( text );
	if ( parsed == null )
		return false;

	if ( parsed.target == "all" || parsed.target == "squad" || parsed.target == "everyone" )
		return true;

	if ( cf_soldier_spawner.FindSoldiersByName( parsed.target ).len() > 0 )
		return true;

	local suffix = cf_soldier_spawner.SplitDuplicateSuffix( parsed.target );
	return suffix != null && cf_soldier_spawner.FindSoldiersByBaseName( suffix.baseName ).len() > 0;
}

// "all defend" / "all defend 500" / "<name> defend": hold the area around
// whatever the caller's crosshair is on, rather than the point itself.
//
// The difference from "all go" is only in WHERE each soldier is sent. Every
// soldier gets its own position, chosen for what it can see of the area, what
// it has to stand behind and how high it is - see cf_soldier/defend.nut - and
// from there on the order is the ordinary "go" order, so the walking, the
// fighting on the way and the holding afterwards are all unchanged.
//
// The anchor is where the CALLER is standing - GetCommandOrigin - not the
// crosshair "go" uses. The two orders answer different questions: "go" is
// "stand over there", so it needs a point you can pick at a distance, while
// "defend" is "hold the ground I am on", so the ground it means is your own.
// GetCommandOrigin also carries the whole command surface's rule for a caller
// who is down - "where you are, or once you are dead, where you are looking" -
// so a dead, spectating caller can still name an area to defend by looking at
// it.
cf_soldier_spawner.HandleSoldierDefendCommand <- function( owner, text )
{
	if ( owner == null || !owner.IsValid() )
		return;

	local parsed = cf_soldier_spawner.ParseDefendChatCommand( text );
	if ( parsed == null )
		return;

	local radius = ( parsed.radius != null ) ? parsed.radius : cf_soldier_spawner.defend_default_radius;
	// Clamped rather than refused: a mistyped radius should still produce a
	// sane order. Too small and every soldier ends up on the anchor anyway;
	// too large and the search spends its whole budget on ground nobody is
	// defending.
	if ( radius < cf_soldier_spawner.defend_min_radius )
		radius = cf_soldier_spawner.defend_min_radius;
	if ( radius > cf_soldier_spawner.defend_max_radius )
		radius = cf_soldier_spawner.defend_max_radius;

	local anchor = cf_soldier_spawner.GetCommandOrigin( owner );
	if ( anchor == null )
	{
		cf_soldier_spawner.PrivatePrint( owner, "Couldn't work out where you are standing." );
		return;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFEND] command: target=\"" + parsed.target
		+ "\" radius=" + radius + " anchor=" + anchor + " caller=" + owner.GetPlayerUserId() );

	local squad = [];
	if ( parsed.target == "all" || parsed.target == "squad" || parsed.target == "everyone" )
	{
		squad = cf_soldier_spawner.CollectOrderableSoldiers( owner );
		if ( squad.len() == 0 )
		{
			cf_soldier_spawner.PrivatePrint( owner, cf_soldier_spawner.DescribeEmptyOrderSquad() );
			return;
		}
	}
	else
	{
		local resolved = cf_soldier_spawner.ResolveSoldierForOrder( parsed.target );
		if ( !( "soldier" in resolved ) )
		{
			cf_soldier_spawner.PrivatePrint( owner, resolved.message );
			return;
		}

		if ( !cf_soldier_spawner.IsSoldierCommandable( resolved.soldier, owner ) )
		{
			cf_soldier_spawner.PrivatePrint( owner, cf_soldier_spawner.DescribeUncommandableSoldier(
				resolved.soldier, cf_soldier_spawner.DescribeSoldierName( resolved.soldier ) ) );
			return;
		}

		squad.append( resolved.soldier );
	}

	local sent = cf_soldier_spawner.SendSquadToDefend( owner, squad, anchor, radius );
	if ( sent > 0 )
		cf_soldier_spawner.PrivatePrint( owner, sent + " soldier(s) are taking up positions covering "
			+ radius.tointeger() + " units around you." );
	else
		cf_soldier_spawner.PrivatePrint( owner, "Nobody could take that order right now." );
}
