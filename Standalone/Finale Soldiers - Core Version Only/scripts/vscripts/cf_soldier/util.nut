//-----------------------------------------------------
// Finale Soldiers - util
//-----------------------------------------------------
// Universal, dependency-free helpers: console/chat logging and the debug
// toggle that gates it, chat-line splitting, the load banner, soldier
// display-name picking, spawn-type token normalization, player-slot and
// pending-orphan counting, and small math / safe netprop reads.
//
// Every other cf_soldier module calls into this one; this module calls
// nothing but the state table. Functions attach to the cf_soldier_spawner
// root-table object declared in cf_soldier_spawner.nut and are resolved at
// call time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

cf_soldier_spawner.PickSoldierDisplayName <- function()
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
}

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
cf_soldier_spawner.SplitMessageForChat <- function( message, maxLen )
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
}

// Single gate for every console line explicitly tagged DEBUG,
// ADMINDEBUG, GROUNDDEBUG, DEFIBDEBUG, DEBUGNEARBY, etc. Calls retain
// their original message and timing; only emission is conditional.
cf_soldier_spawner.DebugLog <- function( message )
{
	if ( cf_soldier_spawner.debug_enabled )
		printl( message );
}

cf_soldier_spawner.SetDebugLogs <- function( enabled )
{
	cf_soldier_spawner.debug_enabled = enabled;
	cf_soldier_spawner.SaveSettings();
	cf_soldier_spawner.Print( enabled
		? "Debug console logs: ON. Debug-tagged lines will be shown."
		: "Debug console logs: OFF. Debug-tagged lines are hidden; normal information still displays." );
}

cf_soldier_spawner.ShowDebugLogStatus <- function()
{
	cf_soldier_spawner.Print( "Debug console logs are "
		+ ( cf_soldier_spawner.debug_enabled ? "ON" : "OFF" )
		+ ". Use !cfdebug on or !cfdebug off." );
}

cf_soldier_spawner.ToggleDebugLogs <- function()
{
	cf_soldier_spawner.SetDebugLogs( !cf_soldier_spawner.debug_enabled );
}

cf_soldier_spawner.Print <- function( message )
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
}

cf_soldier_spawner.PrivatePrint <- function( player, message )
{
	if ( player == null || IsPlayerABot( player ) )
		return;

	ClientPrint( player, 3, "\x04[CF Finale Soldiers]\x01 " + message );
}

// Counts soldier bots that are still real, slot-occupying player entities.
// CleanupSoldier kills through a 0.1s-deferred Kill input and deliberately
// leaves the cf_soldier_bot scope flag in place, so a soldier that has been
// cleaned up but not yet destroyed still shows up here - which is exactly
// what callers that need to wait for slots to actually free up want to see.
cf_soldier_spawner.CountPendingSoldierOrphans <- function()
{
	local count = 0;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() )
			continue;

		if ( cf_soldier_spawner.IsSpawnedSoldier( player ) )
			count++;
	}

	return count;
}

// Player-slot accounting. A soldier is a real survivor bot, so it occupies
// one of the server's maxplayers connected-player slots - that, not this
// addon, is what caps how many can exist at once (see the same cap
// documented on the defib-replacement path). So does every AI special
// infected and every Tank, which is why `infected` is broken out here: the
// slot budget below has to know how much of the reserve the director is
// already using. Common infected and the Witch are ordinary NPCs, not
// players, and never appear in this count at all.
//
// maxplayers itself isn't readable from VScript, so this reports what IS
// knowable (slots currently in use, by category) rather than guessing a
// total; GetSlotBudget pairs it with the learned/declared ceiling.
cf_soldier_spawner.CountPlayerSlotsInUse <- function()
{
	local result = { total = 0, soldiers = 0, infected = 0, survivor_bots = 0, humans = 0 };

	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() )
			continue;

		result.total++;

		// Soldier first: a mortal soldier sits on the real survivor team
		// (2) and would otherwise be counted as an ordinary survivor bot.
		if ( cf_soldier_spawner.IsSpawnedSoldier( player ) )
			result.soldiers++;
		else if ( NetProps.GetPropInt( player, "m_iTeamNum" ) == 3 )
			result.infected++;
		else if ( IsPlayerABot( player ) )
			result.survivor_bots++;
		else
			result.humans++;
	}

	return result;
}

// How many player slots soldier spawns hold back for infected.
//
// The director's own z_max_player_zombies is the ceiling on concurrent
// special infected, so it is the honest source for this - but it defaults
// to 8 while coop rarely runs anywhere near that many at once, so
// reserving all of it would cost soldiers for nothing. Clamped to
// slot_reserve_min/max, plus one slot for the Tank, which is a separate
// player-slot bot of its own and is the one infected whose failure to
// spawn can stall a finale outright.
//
// !cfreserve N (slot_reserve_override) replaces the whole derivation with
// a flat number, including 0 for a host who would rather have soldiers.
cf_soldier_spawner.GetInfectedSlotReserve <- function()
{
	if ( cf_soldier_spawner.slot_reserve_override != null )
		return cf_soldier_spawner.slot_reserve_override;

	local zombies = 4;
	try
	{
		local configured = Convars.GetFloat( "z_max_player_zombies" );
		if ( configured != null )
			zombies = configured.tointeger();
	}
	catch ( error )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] z_max_player_zombies unreadable ("
			+ error + ") - using the default reserve instead." );
	}

	if ( zombies < cf_soldier_spawner.slot_reserve_min )
		zombies = cf_soldier_spawner.slot_reserve_min;
	else if ( zombies > cf_soldier_spawner.slot_reserve_max )
		zombies = cf_soldier_spawner.slot_reserve_max;

	return zombies + 1;
}

// The one place that decides whether another soldier fits.
//
//   free  = slots left before maxplayers is reached
//   spare = of those, how many are NOT owed to the infected reserve
//
// Infected already standing in the world are subtracted from the reserve
// rather than counted twice: mid-horde, half the reserve is typically
// already in use, and those slots free themselves the moment each infected
// dies. Only the still-unspawned remainder needs protecting.
//
// A null ceiling (nothing learned, nothing declared) returns blocked =
// false with null numbers. Not knowing maxplayers must never refuse a
// spawn the engine would have accepted - the whole feature is a guard
// against a known cap, not a guess at one.
cf_soldier_spawner.GetSlotBudget <- function()
{
	local slots = cf_soldier_spawner.CountPlayerSlotsInUse();
	local result =
	{
		slots = slots,
		reserve = cf_soldier_spawner.GetInfectedSlotReserve(),
		ceiling = cf_soldier_spawner.slot_ceiling,
		free = null,
		spare = null,
		blocked = false
	};

	if ( result.ceiling == null )
		return result;

	// Self-heal: a learned ceiling is an inference from one failed spawn,
	// and that spawn could have timed out for some other reason. Seeing
	// MORE slots in use than the learned ceiling proves it wrong, so raise
	// it to what is actually observed. A ceiling the host typed is left
	// alone - it is a statement, not an inference.
	if ( slots.total > result.ceiling && cf_soldier_spawner.slot_ceiling_source == "learned" )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] learned slot ceiling "
			+ result.ceiling + " is below the " + slots.total
			+ " slots actually in use - raising it to " + slots.total + "." );
		cf_soldier_spawner.slot_ceiling = slots.total;
		result.ceiling = slots.total;
		cf_soldier_spawner.SaveSettings();
	}

	result.free = result.ceiling - slots.total;
	if ( result.free < 0 )
		result.free = 0;

	local reserveNeeded = result.reserve - slots.infected;
	if ( reserveNeeded < 0 )
		reserveNeeded = 0;

	result.spare = result.free - reserveNeeded;
	result.blocked = ( result.spare < 1 );
	return result;
}

// Called from ExpireSpawn, the one moment the server's real slot count is
// observable: the engine accepted a spawn request and never produced a
// player, with `total` slots in use. That is the ceiling, exactly.
//
// Only ever learns from a spawn that genuinely failed, and never overrides
// a host-declared !cfslots value.
cf_soldier_spawner.LearnSlotCeiling <- function( total )
{
	if ( cf_soldier_spawner.slot_ceiling_source == "manual" )
		return;

	if ( cf_soldier_spawner.slot_ceiling == total )
		return;

	cf_soldier_spawner.slot_ceiling = total;
	cf_soldier_spawner.slot_ceiling_source = "learned";
	cf_soldier_spawner.SaveSettings();
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] learned the server's player-slot ceiling: "
		+ total + " (a spawn was accepted but never produced a player at that count)."
		+ " Future soldier spawns keep " + cf_soldier_spawner.GetInfectedSlotReserve()
		+ " slot(s) free for infected." );
}

// Logs a load banner ("Finale Soldiers loaded...", "AutoSpawn loaded...")
// straight to the dedicated server console every script load, and caches
// the text for on-demand chat replay (see ShowWelcomeMessage). Unlike
// Print()'s ClientPrint loop, printl() doesn't need a connected survivor
// to exist yet, so - unlike the old chat-announce path this replaced -
// there's no cold-start race to wait out here: it can log immediately,
// every time, no retry loop needed.
cf_soldier_spawner.LogBanner <- function( key, message )
{
	cf_soldier_spawner.banner_messages[ key ] <- message;
	printl( "[CF Finale Soldiers] " + message );
}

// !cfwelcome (chat): reprints the cached banner text on demand, same as
// !cfhelp reprints the command list. Chat never gets the banner
// automatically - only when a player asks for it.
cf_soldier_spawner.ShowWelcomeMessage <- function()
{
	foreach ( key, message in cf_soldier_spawner.banner_messages )
		cf_soldier_spawner.Print( message );
}

cf_soldier_spawner.NormalizeType <- function( soldierType )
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
}

// Unlike NormalizeType (which defaults anything unrecognized to rifle, for
// callers that only ever pass a known-good literal), this rejects typed
// chat input that isn't actually one of the three soldier types/aliases -
// used by !cfmark/!cfmarkfinale so e.g. "!cfmark asdf" doesn't silently
// save a rifle mark.
cf_soldier_spawner.IsValidTypeToken <- function( soldierType )
{
	if ( soldierType == null )
		return false;

	local normalized = soldierType.tolower();
	return normalized == "rifle"
		|| normalized == "sniper" || normalized == "marksman"
		|| normalized == "mg" || normalized == "machinegunner" || normalized == "gunner" || normalized == "m60"
		|| normalized == "shotgun" || normalized == "shotgunner";
}

// The value m_bSurvivorGlowEnabled should currently hold on a following
// soldier, so it presents like the stock survivor bots standing next to it.
//
// This mirrors the real survivors and does NOT gate on difficulty or game
// mode, which is the opposite of what this function did when it was written.
// Live-measured 2026-08-06 via !cfdebugglow, in Realism on Normal: the human
// and all three stock bots read m_bSurvivorGlowEnabled=1 while the game drew
// no outlines on any of them. So the CLIENT enforces the no-teammate-outline
// rule for Expert and Realism, and the prop stays 1 in every mode.
//
// That makes the convar gate this function used to carry actively harmful.
// The prop does not only drive the outline - it also drives the floating
// nameplate and the over-head health bar a held medkit/pills puts on a
// teammate. Zeroing it on Expert/Realism removed the soldier's name and
// health bar too, which the client would otherwise have kept, and those are
// the only readout a soldier's health has. Carrying 1 like a real survivor
// hands all three decisions back to the client: outline suppressed on
// Expert/Realism exactly as it is for the stock bots, name and health bar
// still drawn.
//
// Only live, non-soldier survivors are sampled - a dead one says nothing
// about how the team is presented - and any one of them reading non-zero is
// enough. With no reference survivor alive at all (a soldiers-only moment),
// default to 1, the value every observed survivor has had in every mode.
//
// Cached for a second: every soldier's 0.25s guard think asks for this, and
// the answer is identical for all of them.
cf_soldier_spawner.GetSurvivorGlowState <- function()
{
	// Time() restarts at 0 on a map change, so a cache stamped late in the
	// previous map would otherwise sit in the future and never expire.
	local now = Time();
	local age = now - cf_soldier_spawner.survivor_glow_cache_time;
	if ( cf_soldier_spawner.survivor_glow_cache != null && age >= 0.0 && age < 1.0 )
		return cf_soldier_spawner.survivor_glow_cache;

	local sawReference = false;
	local desired = 1;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() || !player.IsSurvivor() )
			continue;
		if ( player.IsDead() || player.IsDying() )
			continue;
		if ( cf_soldier_spawner.IsSpawnedSoldier( player ) )
			continue;

		if ( !sawReference )
		{
			sawReference = true;
			desired = 0;
		}

		if ( NetProps.GetPropInt( player, "m_bSurvivorGlowEnabled" ) != 0 )
		{
			desired = 1;
			break;
		}
	}

	cf_soldier_spawner.survivor_glow_cache = desired;
	cf_soldier_spawner.survivor_glow_cache_time = now;
	return desired;
}

// Applies that value to one soldier - but ONLY while it is following a
// player. A soldier guarding a post is scenery and keeps no outline; a
// follower is a squadmate moving with you, so it presents like the stock
// survivor bots do.
//
// Called from ToggleSoldierFollow (immediate feedback on the E-key press)
// and from every guard-think tick, so a follow state restored by a
// defibrillator revival or a map carryover reaches soldiers already standing.
// Spawn and defib restoration leave the prop at 0 themselves - neither state
// is "following" yet.
//
// A post-holding soldier is held at 0 deliberately, and that costs it the
// nameplate and over-head health bar as well as the outline. Followers are
// the ones you need to read at a glance; a soldier standing on its mark is
// meant to read as scenery.
cf_soldier_spawner.ApplySoldierGlow <- function( soldier )
{
	if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
		return;

	local scope = soldier.GetScriptScope();
	local following = ( "cf_soldier_following" in scope ) && scope.cf_soldier_following;
	local desired = following ? cf_soldier_spawner.GetSurvivorGlowState() : 0;
	if ( NetProps.GetPropInt( soldier, "m_bSurvivorGlowEnabled" ) != desired )
		NetProps.SetPropInt( soldier, "m_bSurvivorGlowEnabled", desired );
}

// !cfdebugglow: dumps what every survivor - real ones and soldiers - actually
// carries for the survivor-glow presentation, alongside the two convars that
// describe the current mode.
//
// Written to settle whether the server or the client enforces the "no
// teammate outlines on Expert/Realism" rule, since the client is where the
// outline, the floating nameplate and the over-head health bar are all
// decided and script cannot see which of them reads m_bSurvivorGlowEnabled.
// It answered that on 2026-08-06 - the client does, the prop stays 1 in every
// mode - which is why GetSurvivorGlowState above mirrors rather than gates.
// Kept for the next presentation question, and for confirming a mutation or
// another addon has not started clearing the prop server-side after all.
cf_soldier_spawner.DebugGlowState <- function( owner )
{
	if ( !cf_soldier_spawner.debug_enabled )
	{
		cf_soldier_spawner.Print( "Debug logs are OFF. Use !cfdebug on before !cfdebugglow." );
		return;
	}

	local difficulty = "<unreadable>";
	local gamemode = "<unreadable>";
	try { difficulty = Convars.GetStr( "z_difficulty" ); } catch ( error ) {}
	try { gamemode = Convars.GetStr( "mp_gamemode" ); } catch ( error ) {}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GLOWDEBUG] z_difficulty=" + difficulty
		+ " mp_gamemode=" + gamemode
		+ " mirrored_value=" + cf_soldier_spawner.GetSurvivorGlowState() );

	local counted = 0;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() || !player.IsSurvivor() )
			continue;

		local isSoldier = cf_soldier_spawner.IsSpawnedSoldier( player );
		local following = false;
		if ( isSoldier && player.ValidateScriptScope() )
		{
			local scope = player.GetScriptScope();
			following = ( "cf_soldier_following" in scope ) && scope.cf_soldier_following;
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][GLOWDEBUG] entIndex=" + player.GetEntityIndex()
			+ " soldier=" + ( isSoldier ? "yes" : "no" )
			+ " following=" + ( following ? "yes" : "no" )
			+ " bot=" + ( IsPlayerABot( player ) ? "yes" : "no" )
			+ " team=" + NetProps.GetPropInt( player, "m_iTeamNum" )
			+ " character=" + NetProps.GetPropInt( player, "m_survivorCharacter" )
			+ " glowEnabled=" + NetProps.GetPropInt( player, "m_bSurvivorGlowEnabled" )
			+ " health=" + player.GetHealth()
			+ " dead=" + ( player.IsDead() ? "yes" : "no" ) );
		counted++;
	}

	cf_soldier_spawner.Print( "cfdebugglow: logged " + counted
		+ " survivor(s) to console. Note what is drawn on screen (outline / name / health bar) alongside it." );
}

cf_soldier_spawner.GetSafeEntityProp <- function( entity, propName )
{
	try
	{
		return NetProps.GetPropEntity( entity, propName );
	}
	catch ( error )
	{
		return null;
	}
}

cf_soldier_spawner.NormalizeAngleDelta <- function( angle )
{
	while ( angle > 180.0 )
		angle -= 360.0;
	while ( angle < -180.0 )
		angle += 360.0;
	return angle;
}
