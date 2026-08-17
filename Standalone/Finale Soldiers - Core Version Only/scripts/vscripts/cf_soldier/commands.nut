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
	case "!cffollowstop":
	case "/cffollowstop":
		return true;
	}

	return false;
}

cf_soldier_spawner.SetAmmoMode <- function( mode )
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
}

cf_soldier_spawner.ToggleAmmoMode <- function()
{
	if ( cf_soldier_spawner.ammo_mode == "unlimited" )
		cf_soldier_spawner.SetAmmoMode( "remove_on_empty" );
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
	local result = { mortal = false, ammo = "unlimited", debug = false,
		slot_ceiling = null, slot_ceiling_source = "learned", slot_reserve = null };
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
		else if ( key == "slotceiling" )
			result.slot_ceiling = cf_soldier_spawner.ParseSettingsCount( value );
		else if ( key == "slotceilingsource" )
			result.slot_ceiling_source = ( value == "manual" ) ? "manual" : "learned";
		else if ( key == "infectedreserve" )
			result.slot_reserve = cf_soldier_spawner.ParseSettingsCount( value );
	}

	return result;
}

// Writes all current settings every time any one changes - simpler
// and safer than a read-modify-write on a 2-key file, and both values
// already live on this same table. The unlimitedammo line is preceded by
// a "//" comment explaining what "off" actually does in-game (a soldier
// disappearing, not just running dry) - not obvious from the key name
// alone to someone hand-editing the file. LoadSettings() already skips
// any line starting with "//", matching the comment convention every
// other .cfg/.txt file in this addon already uses (see cf_autospawn.nut's
// ParseLine).
cf_soldier_spawner.SaveSettings <- function()
{
	local text = "mortal=" + ( cf_soldier_spawner.mortal_mode ? "on" : "off" ) + "\n";
	text += "// unlimitedammo off means a soldier disappears once its ammo is depleted, instead of staying disarmed\n";
	text += "unlimitedammo=" + ( cf_soldier_spawner.ammo_mode == "unlimited" ? "on" : "off" ) + "\n";
	text += "// debuglogs controls only lines explicitly tagged DEBUG; normal information remains visible\n";
	text += "debuglogs=" + ( cf_soldier_spawner.debug_enabled ? "on" : "off" ) + "\n";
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
