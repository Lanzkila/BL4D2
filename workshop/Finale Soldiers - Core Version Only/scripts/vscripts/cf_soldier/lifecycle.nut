//-----------------------------------------------------
// Finale Soldiers - lifecycle
//-----------------------------------------------------
// A soldier from request to removal:
//
//   request     Spawn, SpawnFromOwner, SpawnAtPosition
//   conversion  ConcealSpawnedBot / RevealSpawnedBot bracket the ~0.1s
//               window where the stock survivor bot becomes a soldier, so
//               clients never render the conversion identity
//   setup       SetupSoldier and its queued form apply model, name,
//               weapon, team, and position
//   failure     RollbackSpawn, ExpireSpawn, DiscardMismatchedSpawnBot
//   removal     CleanupSoldier, RemoveAll, RemoveAllBySource,
//               RemoveNearestSoldierAt, CleanupAllSpawned, ResetSpawnState
//
// IsSpawnedSoldier is the identity boundary every destructive path in the
// addon checks before touching a player entity; it lives here because that
// identity is what this module creates and destroys.
//
// Bidirectional with placement.nut (19 calls out, 10 in) and called by
// events, defib, movement, and finale. Per plan §6 none of that is
// de-cycled - every call resolves against the root table at call time.
//
// Attaches to the cf_soldier_spawner root-table object; include order does
// not matter (see docs/REFACTOR_MODULE_PLAN.md).

// ManaCat Extended Items Skin Pack records survivor inventories under the
// response-criteria `who` value. Its player_spawn handler runs while a new bot
// still has a stock survivor identity; SetupSoldier changes that identity to
// CFSoldier afterwards, and ManaCat's player_death handler then indexes the new
// key without checking that it exists. Resave once the soldier identity and
// weapon are final so that optional addon's death archive has the key it reads.
// Every boundary is guarded because Finale Soldiers must not depend on ManaCat.
cf_soldier_spawner.SyncManaCatInventory <- function( player )
{
	if ( player == null || !player.IsValid() )
		return;
	if ( !( "manacat_rng_item" in getroottable() )
		|| !( "inv_save" in ::manacat_rng_item ) )
		return;

	try
	{
		::manacat_rng_item.inv_save( player.GetPlayerUserId() );
	}
	catch ( error )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][COMPAT] ManaCat inventory sync failed: " + error );
	}
}

cf_soldier_spawner.IsSpawnedSoldier <- function( player )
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
}

// Rolls one still-pending spawn request back to the exact state the spawn
// path started from, then reports `message` (pass null to stay silent).
// Returns true only if the request was actually still pending - callers can
// use that to tell "I rolled it back" from "something already resolved it".
// Extracted verbatim from ExpireSpawn so the mismatched-character discard
// path below can undo a request identically instead of duplicating the
// bookkeeping and drifting out of sync with it.
cf_soldier_spawner.RollbackSpawn <- function( id, message )
{
	for ( local i = 0; i < cf_soldier_spawner.pending_spawns.len(); i++ )
	{
		if ( cf_soldier_spawner.pending_spawns[i].id != id )
			continue;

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
		if ( message != null )
			cf_soldier_spawner.Print( message );
		return true;
	}

	return false;
}

cf_soldier_spawner.ExpireSpawn <- function( id )
{
	// Live-reported 2026-07-27: the old wording ("Could not create an
	// independent extra soldier bot. No survivor was converted.")
	// described internals and read like a crash, when the real cause
	// is almost always the server's maxplayers slot cap - the engine
	// simply had no free player slot, so no player_spawn ever came
	// back inside the 2.0s window armed at the bottom of the spawn
	// path. Say that instead.
	local slots = cf_soldier_spawner.CountPlayerSlotsInUse();
	if ( !cf_soldier_spawner.RollbackSpawn( id, "Soldier not created - no free player slot ("
		+ slots.total + " in use, " + slots.soldiers + " soldier(s)). Each soldier uses one slot,"
		+ " so the server's maxplayers caps the total." ) )
		return;

	// The only moment maxplayers is observable: the engine took the request
	// and produced nothing, so the slots in use right now ARE the ceiling.
	// Recording it lets every later spawn be refused up front, with the
	// infected reserve intact, instead of burning another 2.0s timeout -
	// and, more importantly, instead of the director losing its own slots.
	cf_soldier_spawner.LearnSlotCeiling( slots.total );

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] ExpireSpawn: id=" + id
		+ " timed out after 2.0s with no confirming player_spawn - slots in use=" + slots.total
		+ ", soldiers=" + slots.soldiers + ". Rolled back, nothing converted." );
}

// Deferred half of the wrong-character-slot rescue armed by
// OnGameEvent_player_spawn. See the long comment at that call site for the
// live case this exists for: the engine creates a real bot for our request
// but puts it on a character we did not ask for, and the confirmation path
// cannot accept it - so it has to be removed rather than left standing on a
// player slot nobody tracks.
//
// Runs 0.25s later, not inline, for one reason: only by then is it knowable
// whether this entity was really ours. If some other player_spawn confirmed
// the request in the meantime, the entity below is a stranger (an engine
// roster backfill that merely landed inside our 2.0s window) and must be
// left completely alone.
// v1.5.10 diagnostic. One line describing everything that distinguishes one
// survivor entity from another, so two of them can be compared side by side in
// the log rather than by eye in-game.
//
// Exists for the 2026-08-08 report that the leaked bot carries "the same name
// and health as the soldier". Nothing in the spawn path should apply either to
// a rejected entity - the name goes on with SetFakeClientConVarValue and the
// health with the carryover restore, both targeting the entity that was
// actually claimed - so if they really do match, something is writing to the
// wrong entity and that is its own bug.
//
// m_szNetname is the DISPLAYED name (what SetFakeClientConVarValue changes);
// GetPlayerName() reads the underlying client name and is known unreliable for
// soldiers (see RecordDeadSoldier). Both are printed because the difference
// between them is itself informative. The netprop read is wrapped because an
// engine build without it must not turn a diagnostic into an error.
cf_soldier_spawner.DescribePlayerForDebug <- function( player )
{
	if ( player == null || !player.IsValid() )
		return "<invalid>";

	local netname = "<unreadable>";
	try
	{
		netname = NetProps.GetPropString( player, "m_szNetname" );
	}
	catch ( error ) {}

	return "entIndex=" + player.GetEntityIndex()
		+ " userid=" + player.GetPlayerUserId()
		+ " netname=\"" + netname + "\""
		+ " clientName=\"" + player.GetPlayerName() + "\""
		+ " team=" + NetProps.GetPropInt( player, "m_iTeamNum" )
		+ " character=" + NetProps.GetPropInt( player, "m_survivorCharacter" )
		+ " health=" + player.GetHealth() + "/" + player.GetMaxHealth()
		+ " isBot=" + IsPlayerABot( player )
		+ " isSpawnedSoldier=" + cf_soldier_spawner.IsSpawnedSoldier( player )
		+ " inSpawnedList=" + ( cf_soldier_spawner.spawned.find( player ) != null )
		+ " model=" + player.GetModelName();
}

cf_soldier_spawner.DiscardMismatchedSpawnBot <- function( spawnId, userid, entIndex )
{
	local mismatchKey = spawnId.tostring() + ":" + entIndex;
	if ( mismatchKey in cf_soldier_spawner.mismatched_spawn_bots )
		delete cf_soldier_spawner.mismatched_spawn_bots[ mismatchKey ];

	local stillPending = false;
	foreach ( pending in cf_soldier_spawner.pending_spawns )
	{
		if ( pending.id == spawnId )
		{
			stillPending = true;
			break;
		}
	}

	// v1.5.8: this used to `return` here, and that was the leak.
	//
	// Live-captured 2026-08-08 (c8m2_subway -> c8m3_sewers, one human and no
	// survivor bots): the request for character 4 was answered first by
	// userid=8/entIndex=2 reporting character 0, then 2 - rejected both times,
	// deferred discard armed - and then by userid=9/entIndex=3 on character 4,
	// which was accepted and became the soldier. That acceptance removed the
	// request from pending_spawns, so when this check fired 0.25s later it
	// found nothing pending and returned. userid=8 was never removed and never
	// rolled back: an untracked survivor bot holding a real player slot, which
	// is the v1.3.9 leak arriving through a different door. The player saw a
	// duplicate survivor standing next to the restored soldier.
	//
	// "No longer pending" has two meanings and they need opposite handling:
	// the request was CANCELLED (nothing to clean up), or a DIFFERENT entity
	// SATISFIED it - in which case this entity is definitively garbage. The
	// early return treated both as the former. The removal decision is made
	// below on the entity's own merits either way; only the rollback, which
	// genuinely does need a live request, is now conditional on stillPending.
	local player = GetPlayerFromUserID( userid );
	if ( player == null || !player.IsValid() || player.GetEntityIndex() != entIndex )
		return;

	// Same safety boundary CleanupSoldier enforces, checked up front so a
	// human who somehow reached this path is never touched at all.
	if ( !IsPlayerABot( player ) || !player.IsSurvivor() )
		return;

	// Something adopted it as a real soldier after the mismatch - it is
	// tracked now, so it is no longer a leak and must not be removed here.
	if ( cf_soldier_spawner.IsSpawnedSoldier( player ) )
		return;

	// A bot standing on survivor character 0-3 is a member of the map's own
	// roster, never a leak of ours, and removing one is a crash (v1.5.2).
	//
	// This path only ever wanted the bots the ENGINE created on a character
	// nobody asked for: v1.3.9's live case answered a character-4 request with
	// characters 5, 6 and 7, and those really were ours and really did hold a
	// player slot for the rest of the session. 0-3 is the opposite situation -
	// it is the roster itself. On a genuine campaign transition the engine
	// re-creates the teammates over several ticks, each raising player_spawn
	// with a character we did not request, and every one of them looked exactly
	// like a leak to the test above. Live-crashed 2026-08-06 on Dam It Complete:
	// entIndex=2 character=2 was removed here, mid-transition, and the game
	// died on a freed entity about ten seconds later. See
	// PrepareAdminStyleExtraBotSpawn for the upstream refusal that stops the
	// spawn being fired into that window in the first place; this is the net
	// underneath it, because "never delete a survivor the engine owns" has to
	// hold even if some other path ever fires a request at the wrong moment.
	//
	// The request is still rolled back - it genuinely was not satisfied - so
	// bookkeeping is identical, minus the removal.
	// v1.5.8 narrows this from "character 0-3 is protected" to "every real
	// survivor identity is protected", because removal now runs in cases the
	// early return above used to shield it from, and getting this wrong is a
	// crash rather than a leak.
	//
	// 0-7 is the full set of survivor identities across both casts - 0-3 the
	// L4D2 four, 4-7 the L4D1 four - and a bot standing on any of them is a
	// member of the map's own roster. The old test only covered 0-3, which
	// happened to be enough while the early return was doing most of the
	// work, but is not a safe basis for a removal that now fires more often.
	// The control run on 2026-08-08 makes the risk concrete: with the three
	// survivor bots present, the SAME character-4 request was answered by
	// three separate rejects on characters 3, 1 and 2 (userids 24, 25, 26) -
	// every one of them a real teammate. Removing one of those is precisely
	// the crash of 2026-08-06 on Dam It Complete.
	//
	// What is left to remove is character 8 and anything outside the valid
	// range: 8 is this addon's own soldier marker (see
	// SuppressSpawnedBotNameplate) and is never a roster identity, which is
	// exactly what the leaked entity was reading by the time it was caught.
	// A future leak that parks itself on a roster character will be left
	// alone and logged rather than removed - a slot held is recoverable, a
	// deleted teammate is not.
	// v1.5.9: REMOVAL IS OFF. Do not turn it back on without reading this.
	//
	// v1.5.8 widened the protected range from 0-3 to 0-7 and let removal run
	// even when the request had already been satisfied, on the reasoning that
	// character 8 is this addon's own marker and never a roster identity, so
	// an entity wearing it must be ours to delete. It removed exactly the
	// right entity - the live capture shows it correctly identifying
	// userid=8/entIndex=2/character=8 as the leak - and the game crashed to
	// desktop moments later. Dump left4dead2_crash_202608 8081840_1.mdmp:
	// 0xC0000005 at address 0x2, a dereference through a freed pointer, in
	// native code that VScript cannot produce by itself.
	//
	// That is the same death as 2026-08-06 on Dam It Complete, and together
	// the two cases say something the first one alone did not: the survivor
	// character is NOT the discriminator. That entity was on 8, outside every
	// roster identity, and deleting it still killed the game. What actually
	// matters is that the ENGINE created it and is still holding references
	// to it across the transition - the roster, the transition bookkeeping,
	// whatever else. Any character-based test is guessing at the wrong thing.
	//
	// So the leak is detected and logged, and deliberately left standing. It
	// costs a player slot until the next round boundary, which is recoverable
	// and visible in !cfslots. A crash is neither.
	//
	// The real fix is upstream and is not a removal at all: do not let the
	// mismatch happen. The engine only answers a character-4 request with the
	// wrong character while it is still placing its own survivors - with a
	// full roster it answers correctly on the first try, same map, same
	// session. Gating the carryover restore until the roster has settled
	// would mean no reject is ever created and nothing ever needs deleting.
	local mismatchCharacter = NetProps.GetPropInt( player, "m_survivorCharacter" );
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] DiscardMismatchedSpawnBot: spawn id=" + spawnId
			+ " found an engine-created bot on survivor character " + mismatchCharacter + " (userid=" + userid
			+ ", entIndex=" + entIndex + ", requestStillPending=" + stillPending + ")."
			+ ( ( mismatchCharacter >= 0 && mismatchCharacter <= 7 )
				? " That is one of the map's own survivors."
				: " That is very likely a leaked slot of ours - see this function's own comment for why it is still not removed." )
			+ ( stillPending ? " Rolling the request back." : " The request was already satisfied by another entity." ) );

		// v1.5.10: the leftover and every tracked soldier, described the same
		// way on adjacent lines. Team is the field to read first - a soldier
		// earns its nameplate, health bar and HUD panel slot by being on team
		// 2, and the leaked bot is missing from the HUD, so the expectation is
		// that these two differ there. Name and health are printed to settle
		// whether they genuinely match the soldier's or only appear to.
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][LEAKDEBUG] leftover : "
			+ cf_soldier_spawner.DescribePlayerForDebug( player ) );
		foreach ( tracked in cf_soldier_spawner.spawned )
		{
			if ( tracked != null && tracked.IsValid() )
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][LEAKDEBUG] soldier  : "
					+ cf_soldier_spawner.DescribePlayerForDebug( tracked ) );
		}

		if ( stillPending )
			cf_soldier_spawner.RollbackSpawn( spawnId, "Soldier not created - the game was still placing its own survivors."
				+ " Try again in a moment." );
		return;
	}
}

// The overhead survivor label is driven by survivor-character presentation,
// independently of whether the player model itself is drawable. Clear that
// identity during the same bot-only conversion window as EF_NODRAW. Keep the
// current team untouched: team transitions can initialize unwanted survivor
// AI behavior, and are not needed to remove the Bill/Francis/Zoey/Louis label.
cf_soldier_spawner.SuppressSpawnedBotNameplate <- function( player, spawnData )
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
}

// v1.3.2 stable: info_l4d1_survivor_spawn creates a stock
// Bill/Francis/Zoey/Louis bot before SetupSoldier can apply the soldier
// model, name, weapon, team, and position. Hide only that newly confirmed
// BOT during the existing ~0.1-second setup window so clients never render
// the conversion identity. EF_NODRAW is intentionally short-lived here on
// a brand-new entity; it is not the old multi-second defib-animation hiding
// technique that discarded useful interpolation history.
cf_soldier_spawner.ConcealSpawnedBot <- function( player, spawnData )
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
}

cf_soldier_spawner.RevealSpawnedBot <- function( player, spawnId = null, restorePresentation = false )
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
}

cf_soldier_spawner.RevealSpawnedBotByUserId <- function( userid, spawnId )
{
	cf_soldier_spawner.RevealSpawnedBot( GetPlayerFromUserID( userid ), spawnId, true );
}

cf_soldier_spawner.SetupQueuedSoldier <- function( userid )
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
}

cf_soldier_spawner.SetupSoldier <- function( userid, spawnData )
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
	// v1.6.10-exp2: one caller overrides the global toggle, and it does so to
	// AVOID a write rather than to make one. A carried-over body adopted with no
	// follow owner - the versus round where the human is on the infected team -
	// arrives on team 2 and is going to hold a post rather than follow. A
	// stationary soldier is normally team 4, and writing that onto a body the
	// engine carried across a map change is the operation class behind every
	// crash on ReleaseAdoptedSoldier's list. Mortal means the post is held on
	// team 2 instead, so the line below writes the team the body already has.
	// See AdoptCarriedFollower.
	if ( ( "forceMortal" in spawnData ) && spawnData.forceMortal != null )
		isMortal = spawnData.forceMortal;
	local initialTeam = isMortal ? 2 : 4;
	NetProps.SetPropInt( player, "m_iTeamNum", initialTeam );
	NetProps.SetPropInt( player, "m_iInitialTeamNum", initialTeam );
	// !cfnorevive, read live rather than cached on the scope: unlike mortal
	// mode this toggle also reaches soldiers already standing (see
	// ApplyNoReviveToLiveSoldiers), so there is no per-soldier state to keep in
	// step with it. A reinforcement gets the same stamp again a moment later
	// from AdoptNewReinforcements, which is what makes it unconditional there.
	if ( cf_soldier_spawner.no_revive_mode )
		cf_soldier_spawner.ApplyInstantDeathOnIncap( player );
	// Close the placement hover before anything else reads the origin, so the
	// soldier is put ON the floor rather than dropped the last few units onto
	// it. spawnData.origin itself is updated, because later re-asserts (the
	// post-setup guard below, the events.nut relocation guard) all compare
	// against it and would otherwise lift the body back up.
	if ( spawnData.origin != null )
		spawnData.origin = cf_soldier_spawner.SnapSpawnToFloor( spawnData.origin );

	// Spawn posture, decided and applied BEFORE the body is placed - the whole
	// point of doing it here rather than leaving it to the guard think. A
	// soldier whose standing hull does not fit where it is being put never gets
	// a clean tick in which to duck afterwards: the engine pushes it out of the
	// ceiling first, it never touches the ground, and it hangs there. Written as
	// state rather than requested as a button so no transition runs in mid-air
	// (see ApplySoldierDuckState); the guard think sets the button and the
	// anchor a moment later and keeps the posture from then on.
	if ( spawnData.origin != null
		&& cf_soldier_spawner.MeasureStandingClearance( spawnData.origin )
			< cf_soldier_spawner.standing_clearance_required )
		cf_soldier_spawner.ApplySoldierDuckState( player, true );

	if ( spawnData.origin != null )
		player.SetOrigin( spawnData.origin );
	if ( spawnData.angles != null )
		player.SetAngles( spawnData.angles );

	// No outline on a freshly spawned soldier: it is guarding a post, not
	// following anyone. The blue survivor glow is a follower-only presentation
	// and is applied by ApplySoldierGlow once the E-key toggle (or a restored
	// carryover follow state) puts it in follow mode.
	NetProps.SetPropInt( player, "m_bSurvivorGlowEnabled", 0 );
	NetProps.SetPropInt( player, "m_survivorCharacter", 8 );
	// A carried-over follower brings its own name back rather than rolling a
	// new one - same persistence rule the defib path already follows for name
	// and weapon. Only the cross-map restore supplies one; every other caller
	// leaves it null and gets a fresh roll.
	local displayName = ( ( "displayName" in spawnData ) && spawnData.displayName != null )
		? spawnData.displayName
		: cf_soldier_spawner.PickSoldierDisplayName();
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

		// v2.3.3-exp1: a laser sight the soldier already owned travels with it.
		// Both restores that rebuild a soldier from a record - the cross-map
		// carryover and the defibrillator replacement - hand the flag in here,
		// because the body and its scope are new and UpdateSoldierLaserSight has
		// nothing else to read. It re-stamps the bit onto the issued weapon on
		// its next pass, exactly as it does after any other weapon churn.
		if ( ( "laser" in spawnData ) && spawnData.laser )
			scope["cf_soldier_has_laser"] <- true;
	}

	// Install the soldier-only response guard before GiveItem. Inventory
	// changes can trigger native survivor pickup speech immediately.
	cf_soldier_spawner.MaintainSoldierVoiceState( player );
	cf_soldier_spawner.DestroySoldierInventoryWeapons( player );
	player.GiveItem( pickedWeapon );
	cf_soldier_spawner.PrepareWeapon( player, pickedWeapon, config );
	cf_soldier_spawner.SyncManaCatInventory( player );
	local postOrigin = ( "postOrigin" in spawnData ) ? spawnData.postOrigin : null;
	local patientWalkIn = ( "patientWalkIn" in spawnData ) ? spawnData.patientWalkIn : false;
	local deferThink = ( "deferThink" in spawnData ) ? spawnData.deferThink : false;
	cf_soldier_spawner.MakeStationary( player, postOrigin, patientWalkIn, deferThink );

	// The post this soldier was originally ASSIGNED, recorded once and never
	// rewritten afterwards. cf_soldier_hold_origin cannot serve this purpose:
	// it is the soldier's CURRENT post and moves whenever the soldier is
	// legitimately re-parked - stopping a follow rewrites it to wherever the
	// soldier is standing at the time.
	//
	// For an AutoSpawn/FinaleSpawn soldier this is the saved !cfmark point,
	// which is what !cfmarkremove has to match a soldier against. Without it,
	// removing the mark of a soldier you had borrowed deleted the point from
	// the .txt and left the soldier alive with nothing left to remove it (see
	// RemoveNearestSoldierAt). Taken from hold_origin rather than recomputed so
	// it agrees exactly with MakeStationary's own postOrigin-or-current-origin
	// decision, ground snapping included.
	if ( player.ValidateScriptScope() )
	{
		local postScope = player.GetScriptScope();
		if ( "cf_soldier_hold_origin" in postScope )
			postScope["cf_soldier_spawn_post"] <- postScope["cf_soldier_hold_origin"];
	}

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

	// Low-ceiling spawn. The vehicle crouch above is a per-map arrival case;
	// this is the general one - a soldier placed anywhere a standing hull does
	// not fit (a crawlspace, a vent, a low store room) would otherwise be
	// created with its head inside the ceiling. The guard think re-decides this
	// every so often as the soldier moves (UpdateLowCeilingCrouch).
	//
	// A soldier is airborne at this instant - it is placed floor_offset above
	// the floor and gravity settles it - so this call records the decision and
	// the first grounded guard pass applies it. Forcing the duck here directly
	// is what left exp2's soldiers floating: a mid-air duck offsets the origin
	// upward instead of shrinking the hull.
	else if ( player.ValidateScriptScope() )
	{
		cf_soldier_spawner.UpdateLowCeilingCrouch( player, player.GetScriptScope(), player.GetOrigin() );
	}

	if ( cf_soldier_spawner.spawned.find( player ) == null )
		cf_soldier_spawner.spawned.append( player );

	// The fall-scream sweep polls faster than any soldier's own guard think
	// can, so it needs its own entity - created on first spawn and shared by
	// every soldier from then on.
	cf_soldier_spawner.EnsureFallMuteThinker();

	// Same pattern, same reason: the follow toggle polls a player's +use
	// button, not a soldier's state, so it cannot live on a soldier's own
	// guard think. Created here on first spawn (there is nothing to follow
	// before one exists) and shared by every soldier and player from then on.
	cf_soldier_spawner.EnsureFollowInputThinker();

	// Veteran AI revive-team coordinator (Phase C): its own entity, never a soldier's
	// think. A no-op unless veteran_ai_enabled and veteran_revive_teams are on.
	cf_soldier_spawner.EnsureVeteranThinker();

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

	// Cross-map carryover: this soldier was following someone when the last
	// map ended, so put it straight back into follow rather than making the
	// player re-recruit its whole squad every safehouse. Applied here, at the
	// very end, so the soldier is fully live first - ToggleSoldierFollow flips
	// its team and resets its AI, which must happen after MakeStationary has
	// built the guard state it is overriding.
	if ( ( "followOwner" in spawnData ) && spawnData.followOwner != null
		&& spawnData.followOwner.IsValid() )
	{
		cf_soldier_spawner.ToggleSoldierFollow( player, spawnData.followOwner,
			!( "carryoverReport" in spawnData ) || spawnData.carryoverReport == null );
	}

	// Carried health, applied last of all - after the team writes, the model
	// swap, the loadout and the follow toggle, every one of which touches a
	// freshly created player entity and any of which could reasonably reset it.
	// Clamped against the body's own maximum rather than a hardcoded 100, and
	// never below 1: a zero would spawn a soldier that is already a corpse.
	if ( ( "health" in spawnData ) && spawnData.health != null )
	{
		local maxHealth = player.GetMaxHealth();
		local carried = spawnData.health;
		if ( maxHealth > 0 && carried > maxHealth )
			carried = maxHealth;
		if ( carried < 1 )
			carried = 1;

		player.SetHealth( carried );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: " + displayName
			+ " restored to " + carried + "/" + maxHealth + " HP (recorded "
			+ spawnData.health + ")." );
	}

	local spawnKey = spawnData.id.tostring();
	if ( spawnKey in cf_soldier_spawner.spawn_snapshots )
		delete cf_soldier_spawner.spawn_snapshots[ spawnKey ];

	cf_soldier_spawner.spawn_busy = false;
	if ( ( "carryoverReport" in spawnData ) && spawnData.carryoverReport != null )
		spawnData.carryoverReport.soldiers.append( player );
	printl( "[CF Finale Soldiers] Spawned soldier bot: " + displayName + " (" + config.name + ")." );
}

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
// forcedDisplayName: null (default) rolls a fresh name. The cross-map
// carryover path passes the soldier's original one, so a squad keeps its names
// across a transition or a restart instead of being re-rolled strangers.
// followOwner: a player this soldier should start following the moment it is
// set up. Only the cross-map carryover path passes one (see
// RestoreCarriedFollowers) - it cannot call ToggleSoldierFollow itself because
// the spawn is asynchronous and the entity does not exist yet. Carried through
// spawnData and applied at the end of SetupSoldier, exactly like crouch and
// weapon, rather than by polling for the new soldier afterwards.
// forcedHealth: null (default) leaves the fresh body's own full health alone.
// The cross-map carryover path passes the health the soldier ended the last
// map on, and only for a genuine transition - see RestoreCarriedFollowers.
cf_soldier_spawner.SpawnAtPosition <- function( soldierType, origin, angles, owner = null, source = "manual", postOrigin = null, crouch = false, patientWalkIn = false, deferThink = false, forcedWeapon = null, suppressSpawnVoice = false, bypassSlotBudget = false, followOwner = null, forcedDisplayName = null, forcedHealth = null, forcedLaser = false, carryoverReport = null )
{
	if ( cf_soldier_spawner.spawn_busy )
	{
		cf_soldier_spawner.Print( "A soldier is already being created. Try again in a moment." );
		return false;
	}

	// Slot budget. Soldiers, AI special infected and Tanks all come out of
	// the same maxplayers pool, and a full pool makes the director stop
	// spawning infected silently - at a finale, that includes the Tank the
	// map is waiting on. Refuse here, before anything is queued, rather
	// than let soldiers take the last slots. Skipped entirely while the
	// ceiling is unknown (see GetSlotBudget) and for the defib replacement,
	// which has already freed the slot it is about to reuse.
	if ( !bypassSlotBudget )
	{
		local budget = cf_soldier_spawner.GetSlotBudget();
		if ( budget.blocked )
		{
			local message = "Soldier not spawned - " + budget.reserve
				+ " player slot(s) stay reserved for special infected and the Tank ("
				+ budget.slots.total + "/" + budget.ceiling + " in use, "
				+ budget.slots.soldiers + " soldier(s), " + budget.slots.infected
				+ " infected). Use !cfremove, raise maxplayers, or lower the reserve with !cfreserve.";

			// AutoSpawn/FinaleSpawn fire a whole batch of points at once, so
			// chat is throttled while the debug log keeps every occurrence.
			local now = Time();
			if ( now - cf_soldier_spawner.slot_refusal_print_time >= cf_soldier_spawner.slot_refusal_print_interval )
			{
				cf_soldier_spawner.slot_refusal_print_time = now;
				cf_soldier_spawner.Print( message );
			}
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] slot budget refused a "
				+ source + " spawn: " + message );
			return false;
		}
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
		suppressSpawnVoice = suppressSpawnVoice,
		followOwner = followOwner,
		displayName = forcedDisplayName,
		health = forcedHealth,
		laser = forcedLaser,
		carryoverReport = carryoverReport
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
		return false;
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
		return false;
	}

	if ( spawnMethod == "admin" )
		cf_soldier_spawner.DebugLog( "[CF Soldier Spawner][ADMINDEBUG] 3_firing_spawnsurvivor requestedCharacter=" + spawnCharacter
			+ " spawnerOrigin=" + spawnerOrigin + " spawnerAngles=" + spawnerAngles );
	DoEntFire( "!self", "SpawnSurvivor", "", 0, null, spawner );
	DoEntFire( "!self", "Kill", "", 0.1, null, spawner );
	if ( spawnMethod == "admin" )
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.DebugLogAdminSpawnState(\"4_shortly_after_spawnsurvivor\")", 0.2 );
	EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.ExpireSpawn(" + spawnData.id + ")", 2.0 );
	return true;
}

// forcedWeapon (v1.2.8): null (default) rolls a random weapon from the
// type's pool, same as before. A specific weapon classname spawns that
// exact weapon instead - used by the textmenu's per-class weapon-choice
// submenus (see cf_textmenu.nut's "spawnweapon" command).
// owner is whoever the soldier is placed FROM - the crosshair traced by
// GetForwardSpawnOrigin is theirs. The chat and menu paths pass the player who
// issued the command; Spawn() below passes GetSpawnOwner()'s pick instead,
// which is why the two refusals are worded differently. A message about the
// team is wrong when only one person was ever checked.
//
// v1.5.3: a DEAD owner is allowed. The old guard refused, on the reasoning
// that a dead player has no meaningful aim to trace - which the Admin System
// addon this project takes its permission model from disproves: every one of
// its spawn commands (MeleeCmd, ParticleCmd, BarrelCmd, ...) traces
// EyePosition() along EyeAngles().Forward() with TRACE_MASK_SHOT, the same two
// calls GetForwardSpawnOrigin makes, and none of them checks alive at all -
// only IsPrivileged. A dead player's eye transform still follows the spectator
// view. So the guard was stricter than the addon it was modelled on, for no
// reason anybody had tested.
//
// Incapacitated players were always allowed through here (IsIncapacitated is
// neither IsDead nor IsDying) and are unchanged.
cf_soldier_spawner.SpawnFromOwner <- function( owner, soldierType = "rifle", forcedWeapon = null )
{
	// Only Spawn() can produce this: nobody on the server is alive to spawn
	// from. A player-issued command always has an owner.
	if ( owner == null )
	{
		cf_soldier_spawner.Print( "No living survivor found to spawn from." );
		return;
	}

	if ( !owner.IsSurvivor() )
	{
		cf_soldier_spawner.PrivatePrint( owner, "Only a survivor can spawn a soldier." );
		return;
	}

	// Shared with every other command that acts from the caller - see
	// GetCommandAngles. A living owner keeps the exact angles this has always
	// passed; a dead one is faced by eye yaw, since nothing drives a body's
	// angles once you are dead.
	local spawnAngles = cf_soldier_spawner.GetCommandAngles( owner );
	local isDeadOwner = owner.IsDead() || owner.IsDying();

	if ( isDeadOwner )
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] SpawnFromOwner: owner userid="
			+ owner.GetPlayerUserId() + " is dead - spawning from the spectator view (eye="
			+ owner.EyePosition() + ", yaw=" + owner.EyeAngles().y + ")." );

	cf_soldier_spawner.SpawnAtPosition( soldierType, cf_soldier_spawner.GetForwardSpawnOrigin( owner ), spawnAngles, owner, "manual", null, false, false, false, forcedWeapon );
}

cf_soldier_spawner.Spawn <- function( soldierType = "rifle", forcedWeapon = null )
{
	cf_soldier_spawner.SpawnFromOwner( cf_soldier_spawner.GetSpawnOwner(), soldierType, forcedWeapon );
}

// v1.5.15. An ADOPTED soldier must never be killed.
//
// Adoption (v1.5.11) takes over an entity the ENGINE created and carried across
// a chapter change. It is a real transitioned survivor that the engine still
// holds references to - which is exactly the thing v1.5.8 deleted and crashed
// on. Adoption quietly made that entity reachable by every ordinary removal
// path: !cfremove, mark removal, round cleanup, and the defibrillator fallback
// freeing a slot. Live-reported 2026-08-08, twice: !cfremove after a chapter
// change, and defibbing an adopted soldier - both CTD, both
// 0xC0000005 at address 0x2, the same freed-pointer dereference.
//
// So removal releases it instead: strip the soldier identity, hand the entity
// back to the engine as the survivor bot it always was, and let it live. The
// player loses the ability to delete that particular body, which is a fair
// price for not crashing, and the slot was never ours to reclaim anyway.
cf_soldier_spawner.ReleaseAdoptedSoldier <- function( soldier )
{
	if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
		return;

	local scope = soldier.GetScriptScope();
	cf_soldier_spawner.StopDirectSoldierVoice( soldier, scope );
	cf_soldier_spawner.ReleaseTankMoveFire( soldier, scope );
	cf_soldier_spawner.ReleaseMarchEngagement( soldier, scope );
	// This engine-owned body survives the soldier identity. Restore any L4B2
	// primary choice that existed before Finale Soldiers temporarily locked it.
	cf_soldier_spawner.ReleaseLeft4BotsPrimaryChoice( scope );
	// An adopted body stays alive forever (see this function's own comment), so
	// a forced attack input left set by an errand would never be released by
	// anything else - it would stand there firing for the rest of the map.
	cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
	cf_soldier_spawner.ClearReviveLinks( soldier );
	AddThinkToEnt( soldier, null );

	// v1.5.16: the soldier's weapon has to go with the soldier identity.
	// Live-reported 2026-08-08 - a released soldier stood there as Francis with
	// a rifle floating through his chest. The weapon was issued to a soldier
	// model and stays bone-merged to bones the restored survivor model does not
	// have, so it renders in the wrong place. The v1.5.15 release path returned
	// before CleanupSoldier's own DestroySoldierInventoryWeapons ever ran, which
	// is what left it behind. The bot picks a weapon back up on its own.
	cf_soldier_spawner.DestroySoldierInventoryWeapons( soldier );

	// Same rename CleanupSoldier applies to any soldier it retires. Without it
	// the released survivor keeps standing there called "Cpl. Nguyen", which is
	// the other half of what made this look half-converted.
	SetFakeClientConVarValue( soldier, "name", "Survivor" );

	// v1.5.18: this used to hand the entity back as a VISIBLE survivor, which
	// was not what "remove" means to anyone. Live-reported 2026-08-08: a
	// survivor standing in the saferoom called "Survivor", holding a first aid
	// kit, never picking up a weapon. That is not a removal, it is a leftover.
	//
	// So it now gets EVERY step of CleanupSoldier's normal removal except the
	// final Kill - the one operation that crashes on a body the engine owns.
	// Identity stripped, handed off the survivor team, velocity zeroed, and
	// parked at cleanup_origin far below the map, exactly as a normal soldier
	// is in the 0.1s before it is deleted. The difference is that this one is
	// never deleted; it simply stays parked out of the world.
	//
	// Visually that is a removal: the soldier disappears when you remove it and
	// nothing is left standing. What it does not do is give the player slot
	// back, because reclaiming that slot requires the Kill. `!cfslots` will
	// keep counting it until the map changes.
	CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
	// TEAM 4. DO NOT CHANGE THIS TO SPECTATOR. Twice tried, twice crashed.
	//
	// The temptation: a retired body on team 4 still counts as a survivor, so
	// removing carried-over soldiers leaves the four-survivor roster full and
	// the game restores only one bot. Live 2026-08-08, after removing two:
	// "3/31 - 1 human(s), 2 survivor bot(s), 0 soldier(s)" on a server with no
	// real bots. The retired bodies had simply moved from the soldier column to
	// the survivor column. It is a real problem and it looks trivially fixable
	// by moving them off the survivor team.
	//
	// It is not. Both attempts ended in 0xC0000005 at address 0x2:
	//
	//   v1.5.21  moved every retired body to spectator. Crashed on
	//            defibrillate-then-remove. Diagnosis at the time was that the
	//            defibrillator path retires a CORPSE, and moving a dead player
	//            to spectator was the unsupported transition.
	//   v1.5.23  moved only LIVE bodies, corpses left on team 4. Crashed on the
	//            same sequence, with the final retirement logged against a live
	//            entity. That killed the corpse-specific theory.
	//
	// What both share is changing the TEAM of a body the engine created and
	// carried across a chapter change. That is the operation to avoid, exactly
	// as Kill is - and it is unsafe on a live body and a corpse alike.
	//
	// The roster limitation therefore stands: retired bodies occupy survivor
	// places until the map changes. Any future attempt needs a mechanism that
	// is not a team write and not a Kill, and it needs to be justified by more
	// than "the roster count looks wrong", because the cost of being wrong here
	// is the player's session.
	NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
	NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );
	NetProps.SetPropVector( soldier, "m_vecAbsVelocity", Vector() );
	soldier.SetVelocity( Vector( 0, 0, 0 ) );
	soldier.SetOrigin( cf_soldier_spawner.cleanup_origin );

	// Belt and braces on top of the parking spot: if anything ever teleports a
	// stray survivor back into play, it must not reappear as a visible body.
	local EF_NODRAW = 32;
	NetProps.SetPropInt( soldier, "m_fEffects",
		NetProps.GetPropInt( soldier, "m_fEffects" ) | EF_NODRAW );

	// v1.5.19: and the glow with it. EF_NODRAW hides the MODEL, not the
	// teammate outline the client draws through walls from this prop - which
	// is why a retired soldier showed up live on 2026-08-08 as a blue survivor
	// silhouette floating across the map with no body attached to it. Zeroing
	// this is normally forbidden on a live soldier, because the same prop
	// carries the nameplate and the over-head health bar; on a retired body
	// losing all three is exactly the point.
	NetProps.SetPropInt( soldier, "m_bSurvivorGlowEnabled", 0 );

	soldier.SetContext( "who", "", 0 );
	soldier.SetContext( "cfsoldier", "", 0 );
	soldier.__KeyValueFromString( "targetname", "" );

	// v1.5.17: deliberately does NOT remove this soldier from
	// cf_soldier_spawner.spawned. CleanupSoldier has never touched that array -
	// every caller owns its own list bookkeeping - and removing it here broke
	// exactly that contract. RemoveAll walks `spawned` backwards by index and
	// calls spawned.remove(i) itself right after CleanupSoldier, so a release
	// that had already removed the entry left it deleting the wrong element,
	// or none: with a single soldier, len went 1 -> 0 inside CleanupSoldier and
	// the caller's own remove(0) threw "idx out of range" (live-reported
	// 2026-08-08, with i=0 and removedCount=0 in the callstack locals). The
	// throw aborted the loop, which is why the removal reported 0 and left the
	// soldier standing.

	// v1.5.20: cf_soldier_adopted is deliberately NOT in this list and must
	// never be added to it. It is the only thing standing between this entity
	// and a Kill, and CleanupSoldier can be called on the same body more than
	// once - the defibrillator path alone calls it twice. Clearing the flag on
	// the first pass would send the second pass down the normal path and
	// delete a body the engine owns, which is the crash this whole mechanism
	// exists to prevent. A retired body stays flagged for the rest of the map.
	foreach ( slotName in [ "cf_soldier_bot", "cf_soldier_mortal",
		"cf_soldier_following", "cf_soldier_follow_owner", "cf_soldier_hold_origin",
		"cf_soldier_hold_angles", "CFSoldierGuardThink",
		"cf_soldier_adopted_previous_model", "cf_soldier_adopted_previous_character" ] )
	{
		if ( slotName in scope )
			delete scope[ slotName ];
	}

	// v1.5.19: parking it once is not enough. The engine rescues survivors it
	// considers stranded or out of bounds, and a body at -10000 qualifies, so
	// it was being warped back into the level and then walked around by native
	// AI - invisible, but shoving, blocking and glowing. Live-reported
	// 2026-08-08 as "a weird invisible soldier sliding along the path".
	//
	// A keeper think re-asserts the whole retirement a couple of times a
	// second, so however the entity gets moved it is put straight back. This
	// is the same freeze pattern the defibrillator get-up already uses, and it
	// is attached AFTER the scope cleanup above so nothing deletes it.
	scope.rawset( "CFRetiredSoldierKeepThink", function()
	{
		if ( self == null || !self.IsValid() )
			return -1;

		// v1.6.10-exp3: benched at a round end. Re-asserting team 4 onto a
		// SPECTATOR body is the crash this whole mechanism exists to avoid, and
		// a retired body is as exposed to it as a live one - it is still a
		// connected player, so the round end takes it through the same move.
		// Detach for good; there is no state in which it becomes a soldier
		// again, so waking up on it is only another chance to write to it.
		if ( NetProps.GetPropInt( self, "m_iTeamNum" ) == 1 )
		{
			cf_soldier_spawner.DisownRoundCarriedSoldier( self );
			return -1;
		}

		// v1.6.10: nothing is running yet. Stand down until the next round
		// starts rather than re-asserting anything mid-handover.
		if ( !cf_soldier_spawner.round_active )
			return 1.0;

		local NODRAW = 32;
		NetProps.SetPropInt( self, "m_fEffects",
			NetProps.GetPropInt( self, "m_fEffects" ) | NODRAW );
		NetProps.SetPropInt( self, "m_bSurvivorGlowEnabled", 0 );
		// v1.5.24: team 4, always - see the retirement above for why spectator
		// is a closed dead end rather than an untried idea.
		NetProps.SetPropInt( self, "m_iTeamNum", 4 );
		NetProps.SetPropVector( self, "m_vecAbsVelocity", Vector() );
		self.SetVelocity( Vector( 0, 0, 0 ) );
		self.SetOrigin( cf_soldier_spawner.cleanup_origin );
		return 0.5;
	} );
	AddThinkToEnt( soldier, "CFRetiredSoldierKeepThink" );

	// v1.5.25: remembered so !cfreclaim has something to act on.
	if ( cf_soldier_spawner.retired_bodies.find( soldier ) == null )
		cf_soldier_spawner.retired_bodies.append( soldier );

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] retired an adopted soldier (entIndex="
		+ soldier.GetEntityIndex() + ") - stripped, hidden and parked at " + cf_soldier_spawner.cleanup_origin
		+ " with no Kill, because the engine owns that body and deleting it crashes the game."
		+ " Its player slot stays used until the map changes; see ReleaseAdoptedSoldier." );
}

// v1.5.25. EXPERIMENTAL, opt-in, and expected to be able to crash the game.
//
// Retired bodies keep their survivor roster place until the map changes, so
// removing carried-over soldiers can leave the game restoring fewer bots than
// expected. Two attempts to fix that automatically both crashed
// (0xC0000005 at 0x2) - see ReleaseAdoptedSoldier for the full account - and
// the conclusion was that neither a Kill nor a team write is safe on a body the
// engine carried across a chapter change.
//
// v1.5.26: BOTH DESTRUCTIVE FORMS ARE GONE. The question they existed to answer
// has been answered, deliberately and in isolation, and the answer is no.
//
// Tested live 2026-08-08, one operation per session, on two parked bodies:
//
//   !cfreclaim team   crashed immediately. 0xC0000005 at 0x2.
//   !cfreclaim kill   crashed immediately. 0xC0000005 at 0x2.
//
// Both printed their "completed" line before dying, which is not survival - the
// kill is a 0.1s delayed EntFire and the team write lands its damage a tick
// later, so the script finishes and the engine dies immediately after. The
// player could not type a follow-up command in either case.
//
// That closes it. A body the engine carried across a chapter change cannot be
// deleted and cannot be re-teamed, and the roster place it occupies cannot be
// recovered by any means available to VScript. Five crashes across five builds
// (v1.5.8, v1.5.15, v1.5.21, v1.5.23, and these two tests) all say the same
// thing. The limitation is permanent unless some entirely different mechanism
// turns up, and it is not worth another session to re-confirm.
//
// What remains is the report-only form: how many bodies are parked and what
// state each is in, touching nothing.
//
//   !cfreclaim   report what is parked and what it is on
//
// UNDOCUMENTED on purpose, like !cfdebugnearby and !cfdebugglow. It answers a
// troubleshooting question - "why did only one survivor bot come back after I
// removed my soldiers" - and nothing more. Listing it in COMMANDS.txt or the
// workshop description would advertise a limitation most players will never
// meet, and point them at a command that cannot do anything about it.
cf_soldier_spawner.ReclaimRetiredBodies <- function( requester )
{
	local live = [];
	foreach ( body in cf_soldier_spawner.retired_bodies )
	{
		if ( body != null && body.IsValid() )
			live.append( body );
	}

	if ( live.len() == 0 )
	{
		cf_soldier_spawner.PrivatePrint( requester, "No retired soldier bodies are parked on this map." );
		return;
	}

	cf_soldier_spawner.PrivatePrint( requester, live.len()
		+ " retired body/bodies parked. Each one holds a player slot and a survivor roster place until the map changes." );
	foreach ( body in live )
	{
		cf_soldier_spawner.PrivatePrint( requester, "  entIndex=" + body.GetEntityIndex()
			+ " team=" + NetProps.GetPropInt( body, "m_iTeamNum" )
			+ " character=" + NetProps.GetPropInt( body, "m_survivorCharacter" )
			+ " isSurvivor=" + body.IsSurvivor() );
	}
	cf_soldier_spawner.PrivatePrint( requester, "Nothing can reclaim these - deleting or re-teaming one crashes the game. They clear on the next map." );
}

// immediateKill (v1.6.10-exp4): the Kill below is normally deferred 0.1s so the
// teleport and the team write land first and the removal is never seen. The
// round-end retirement passes true instead, because that 0.1s is a race it
// cannot afford: the engine benches every survivor to SPECTATOR within a few
// frames of the round ending, and a Kill that arrives after the bench is the
// crash this whole area exists to avoid. Nobody is watching a body vanish
// during a round end anyway.
cf_soldier_spawner.CleanupSoldier <- function( soldier, immediateKill = false )
{
	if ( soldier == null || !soldier.IsValid() )
		return;

	// v1.6.10-exp3: before even the adopted check, because this one outranks it.
	// A body the engine benched at a round end is past every removal path we
	// have - ReleaseAdoptedSoldier included, which writes team 4 and then keeps
	// a think re-writing it. Everything below this point either commands the
	// bot, re-teams it or deletes it, and all three crash on a spectator body.
	// This is the guard that would have prevented the v1.6.9 crash at source.
	if ( NetProps.GetPropInt( soldier, "m_iTeamNum" ) == 1 )
	{
		cf_soldier_spawner.DisownRoundCarriedSoldier( soldier );
		return;
	}

	// v1.5.15: before anything else, and before the human check below, because
	// this entity is not ours to destroy no matter who is driving it.
	if ( soldier.ValidateScriptScope() )
	{
		local adoptScope = soldier.GetScriptScope();
		if ( ( "cf_soldier_adopted" in adoptScope ) && adoptScope["cf_soldier_adopted"] )
		{
			cf_soldier_spawner.ReleaseAdoptedSoldier( soldier );
			return;
		}
	}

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
		cf_soldier_spawner.ReleaseMarchEngagement( soldier, scope );
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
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
	DoEntFire( "!self", "Kill", "", immediateKill ? 0.0 : 0.1, null, soldier );
}

// v1.6.10-exp4. Retires the whole squad at round_end, while every soldier is
// still a LIVE team-2 survivor.
//
// This is the change three failed builds converged on. v1.6.9, -exp2 and -exp3
// all crashed identically - 0xC0000005, EIP 0, the same three server.dll return
// addresses - and -exp3 crashed while doing essentially nothing at the boundary
// at all: the four bodies were disowned without a single write to them, and the
// game still died about half a second later. Whatever is wrong is therefore not
// an operation this addon performs after the round ends. It is already wrong by
// the time the round ends.
//
// The dumps say what kind of wrong. In all three the faulting call is a virtual
// call through a pointer that is not an object: 0xBA411B20 and 0x9FC10010 are
// not even mapped in their dumps, and v1.6.9's 0x34E70010 is mapped but its
// first dword is 0x3FB85AA8 - a float, not a code pointer. Meanwhile EBX holds
// the same real server object in all three, vtable server.dll+0x663074. That is
// the shape of the engine walking a list of survivors and finding one entry that
// no longer refers to anything.
//
// A soldier is a survivor-team player that this addon put there by writing
// m_iTeamNum directly. That is the only way VScript can do it and it is what
// every follower has always been, but it means the engine's own team bookkeeping
// was never told - and a versus round restart re-enumerates exactly that
// bookkeeping, because it does NOT reload the map. The one configuration with
// positive evidence of surviving a versus round restart is a squad that was
// never on the survivor team: five team-4 holdouts came through one earlier in
// the same campaign and were cleaned up afterwards with no crash.
//
// So the squad leaves the survivor team before the round ends rather than after.
// At this moment each soldier is still live, still team 2, and the ordinary
// removal path - the one that has run on every !cfremove and every round start
// since v1.2.x without incident - applies to it normally.
//
// Anything already benched is past that and is only let go of. The team each
// soldier is found on is still logged either way.
//
// v1.6.10-exp5: the ordering this depended on is now CONFIRMED. Four separate
// versus round ends in the -exp4 capture, four soldiers each, every one of them
// "team=2 following=true - still live, removing normally" and zero already
// benched. round_end fires before the engine's own SPECTATOR switch, with room
// to spare, and the versus crash did not recur. This is no longer an assumption.
//
// Gated by InPlaceRoundRestartMode - a campaign is not exposed to the crash and
// has its own established handling that this must not override.
// v1.6.10-exp5. Is this a mode where a round restart hands the SAME player
// entities to the next round, so the engine re-enumerates a survivor list this
// addon has written into directly with m_iTeamNum?
//
// Versus and scavenge restart that way and that is what the round-end
// retirement exists for. A campaign wipe also keeps the bodies, but it is not
// exposed to the crash - it has never produced it in any version - and it has
// its own established handling that predates all of this: the soldiers stay
// standing through the wipe and round_start_post_nav destroys them, which is
// both what looks right and what gives their player slots back.
//
// v1.6.10-exp6: this is now the single gate for BOTH versus-only behaviours -
// the round-end retirement and the orphan-sweep disown. -exp5 gated only the
// first and left the second running everywhere, which cost a campaign four
// player slots per wipe. See the orphan loop in CleanupAllSpawned.
//
// Written as "everything EXCEPT the campaign modes" rather than a list of versus
// modes on purpose. The two failures are not equal - getting it wrong towards
// versus handling costs a cosmetic vanish and some slots, getting it wrong away
// from it costs the player's session - so an unrecognised mode, a mutation, or
// an unreadable convar all fall on the versus side.
cf_soldier_spawner.InPlaceRoundRestartMode <- function()
{
	local gamemode = null;
	try { gamemode = Convars.GetStr( "mp_gamemode" ); } catch ( error ) {}

	if ( gamemode == null )
		return true;

	local mode = gamemode.tolower();
	return !( mode == "coop" || mode == "realism" );
}

cf_soldier_spawner.RetireSquadAtRoundEnd <- function()
{
	if ( !cf_soldier_spawner.InPlaceRoundRestartMode() )
	{
		local gamemode = "<unreadable>";
		try { gamemode = Convars.GetStr( "mp_gamemode" ); } catch ( error ) {}
		if ( cf_soldier_spawner.spawned.len() > 0 )
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] round end: leaving "
				+ cf_soldier_spawner.spawned.len() + " soldier(s) standing - mp_gamemode=" + gamemode
				+ " reloads the map on a restart, so there is no survivor list to go stale and no reason"
				+ " to make them vanish as the team goes down. round_start_post_nav cleans them up." );
		return;
	}

	local retired = 0;
	local benched = 0;

	for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
	{
		local soldier = cf_soldier_spawner.spawned[i];
		if ( soldier == null || !soldier.IsValid() )
		{
			cf_soldier_spawner.spawned.remove( i );
			continue;
		}

		local team = NetProps.GetPropInt( soldier, "m_iTeamNum" );
		local following = false;
		if ( soldier.ValidateScriptScope() )
		{
			local scope = soldier.GetScriptScope();
			following = ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"];
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] round end: retiring entIndex="
			+ soldier.GetEntityIndex() + " team=" + team + " following=" + following
			+ ( ( team == 1 ) ? " - ALREADY BENCHED, letting go instead." : " - still live, removing normally." ) );

		if ( team == 1 )
		{
			cf_soldier_spawner.DisownRoundCarriedSoldier( soldier );
			benched++;
		}
		else
		{
			cf_soldier_spawner.CleanupSoldier( soldier, true );
			retired++;
		}

		cf_soldier_spawner.spawned.remove( i );
	}

	if ( retired > 0 || benched > 0 )
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] round end: " + retired
			+ " soldier(s) removed while still live, " + benched + " already benched and let go."
			+ " The squad returns from the carryover record." );
}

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
cf_soldier_spawner.ResetSpawnState <- function()
{
	// Invalidate delayed restoration callbacks across a same-map reset.
	cf_soldier_spawner.carryover_chain++;
	cf_soldier_spawner.carryover_report = null;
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
	cf_soldier_spawner.mismatched_spawn_bots = {};
	cf_soldier_spawner.spawn_extra_count = 0;
	cf_soldier_spawner.spawn_extra_done = 0;
}

cf_soldier_spawner.GetSoldierSource <- function( soldier )
{
	if ( soldier.ValidateScriptScope() )
	{
		local scope = soldier.GetScriptScope();
		if ( "cf_soldier_source" in scope )
			return scope["cf_soldier_source"];
	}

	return "manual";
}

// !cfremove clears soldiers created through the manual spawn pipeline. That
// includes a help! squad because reinforcement creation deliberately reuses
// SpawnAtPosition with source="manual". Active reinforcements must still leave
// through RemoveHelpSoldier: it ends their group and replaces the temporary
// arrival+duration+cooldown lock with the configured real cooldown. Generic
// CleanupSoldier skips that bookkeeping and produced a live-reported 191s wait
// after removing a squad configured for a 30s cooldown.
// Autospawned soldiers are left alone - remove those with !cfmarkremove instead.
cf_soldier_spawner.RemoveAll <- function()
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

		if ( soldier.ValidateScriptScope() )
		{
			local scope = soldier.GetScriptScope();
			if ( ( "cf_soldier_help_temp" in scope ) && scope.cf_soldier_help_temp
				&& ( "cf_soldier_help_active" in scope ) && scope.cf_soldier_help_active )
			{
				// RemoveHelpSoldier owns its spawned[] entry, cooldown and group
				// cleanup. Continue so this reverse loop does not remove the same
				// roster index a second time.
				cf_soldier_spawner.RemoveHelpSoldier( soldier, scope );
				removedCount++;
				continue;
			}
		}

		cf_soldier_spawner.CleanupSoldier( soldier );
		cf_soldier_spawner.spawned.remove( i );
		removedCount++;
	}

	cf_soldier_spawner.ResetSpawnState();
	cf_soldier_spawner.Print( "Removed " + removedCount + " manually spawned soldier(s)." );
}

// v1.7.1. Sweeps away the FOLLOWERS once the rescue vehicle has left, whatever
// spawned them - the counterpart to RemoveAllBySource below, which only ever
// takes the FinaleSpawn squad.
//
// Cosmetic, and the author asked for it by name. A follower that made it into
// the chopper has been converted to team 4 by the boarding watch a moment
// earlier, so the vehicle neither carries it nor counts it as rescued: it is
// just a bot standing in a volume that then flies away, and it drops out. The
// one left behind is no better - the stuck recovery used to teleport it up to
// the departing leader (gated off in the same version) and it fell from there.
// Removing them instead is tidier than either.
//
// Why this is safe, given that deleting a soldier mid-finale is the operation
// with the worst crash history in this addon:
//
//   TIMING. This runs on finale_vehicle_leaving, which is AFTER the engine has
//   committed to departing - not at "all real survivors aboard", which is the
//   window before the decision is locked and is where the teleport-then-delete
//   build died. It is the same moment RemoveAllBySource has been safely deleting
//   FinaleSpawn soldiers since v1.2.x.
//
//   TEAM. Only team-4 bodies are touched. A soldier still on the survivor team
//   is one the boarding watch deliberately left alone (a map whose escape volume
//   could not be identified - see ConvertLiveMortalSoldiers), and deleting a
//   team-2 entity the finale's tracking has registered is precisely the
//   forbidden operation. Those are skipped and swept by round_start_post_nav
//   like any other leftover, which means on such a map the squad stays standing
//   through the outro. Accepted: making it uniform would need a team write on a
//   body that may already be registered as boarded, and v1.7.0 stopped doing
//   that on purpose.
//
// CleanupSoldier owns the rest of the safety: it disowns a benched (team 1)
// body rather than killing it, refuses outright on an adopted carried-over
// body, and defers the Kill so nothing is seen vanishing.
cf_soldier_spawner.RemoveEscapedFollowers <- function()
{
	local removedCount = 0;
	local leftOnSurvivorTeam = 0;

	for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
	{
		local soldier = cf_soldier_spawner.spawned[i];
		if ( soldier == null || !soldier.IsValid() )
		{
			cf_soldier_spawner.spawned.remove( i );
			continue;
		}

		if ( !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] ) )
			continue;

		if ( NetProps.GetPropInt( soldier, "m_iTeamNum" ) == 2 )
		{
			leftOnSurvivorTeam++;
			continue;
		}

		cf_soldier_spawner.CleanupSoldier( soldier );
		cf_soldier_spawner.spawned.remove( i );
		removedCount++;
	}

	if ( removedCount > 0 || leftOnSurvivorTeam > 0 )
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] escape sweep: removed " + removedCount
			+ " follower(s) as the rescue vehicle left; left " + leftOnSurvivorTeam
			+ " still on the survivor team untouched (removing one of those mid-finale is unsafe)." );

	return removedCount;
}

// Removes every currently-spawned soldier matching sourceFilter, regardless
// of position. Used by FinaleSpawn to sweep its whole squad away as a group
// once the rescue vehicle leaves.
cf_soldier_spawner.RemoveAllBySource <- function( sourceFilter, preserveSurvivorTeam = true )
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

		// Automatic departure sweeps must not touch team-2 bodies registered
		// by the rescue logic. Menu removal uses ordinary cleanup outside that
		// window, like !cfremove. Keep skipped bodies tracked for later cleanup.
		if ( NetProps.GetPropInt( soldier, "m_iTeamNum" ) == 2
			&& ( preserveSurvivorTeam || cf_soldier_spawner.progression_vehicle_ready
				|| cf_soldier_spawner.progression_vehicle_leaving ) )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] RemoveAllBySource: retaining rescue-protected soldier entIndex=" + soldier.GetEntityIndex() );
			if ( !preserveSurvivorTeam )
				cf_soldier_spawner.Print( "Skipped a soldier protected by the rescue sequence; retained for round cleanup." );
			continue;
		}

		if ( soldier.ValidateScriptScope() )
		{
			local scope = soldier.GetScriptScope();
			if ( ( "cf_soldier_help_temp" in scope ) && scope.cf_soldier_help_temp
				&& ( "cf_soldier_help_active" in scope ) && scope.cf_soldier_help_active )
			{
				// Dedicated help cleanup owns its roster entry and cooldown.
				cf_soldier_spawner.RemoveHelpSoldier( soldier, scope );
				removedCount++;
				continue;
			}
		}

		cf_soldier_spawner.CleanupSoldier( soldier );
		cf_soldier_spawner.spawned.remove( i );
		removedCount++;
	}

	return removedCount;
}

// v1.6.10. Was this leftover soldier body on the survivor team when the round
// boundary hit?
//
// It matters because that is exactly the class of body the engine takes
// ownership of. A versus round does not reload the map: the engine ends the
// round, moves every survivor-team player to SPECTATOR, reloads the scripts and
// starts the next round with those same player entities still connected. A
// team-4 holdout soldier is never part of that - the engine has no interest in
// it, it simply keeps standing there, and the ordinary destructive cleanup has
// removed those safely since v1.2.x. A team-2 soldier IS part of it, and
// deleting or re-teaming one is the operation that has now crashed this addon
// six times (see ReleaseAdoptedSoldier for the first five).
//
// Three signals, any one of which is enough, because by the time the sweep runs
// the engine has already moved the body off team 2:
//
//   cf_soldier_following   a follower is forced mortal/team 2 for as long as it
//                          follows - see ToggleSoldierFollow.
//   cf_soldier_mortal      a stationary soldier under !cfmortal is team 2 too.
//   team 1 or 2 now        spectator (where the round end just put it) or still
//                          survivor, whatever the scope happens to say.
cf_soldier_spawner.WasSurvivorTeamSoldierBody <- function( soldier )
{
	if ( soldier == null || !soldier.IsValid() )
		return false;

	local team = NetProps.GetPropInt( soldier, "m_iTeamNum" );
	if ( team == 1 || team == 2 )
		return true;

	if ( !soldier.ValidateScriptScope() )
		return false;

	local scope = soldier.GetScriptScope();
	if ( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] )
		return true;
	if ( ( "cf_soldier_mortal" in scope ) && scope["cf_soldier_mortal"] )
		return true;

	return false;
}

// v1.6.10-exp3. Stops owning a soldier body that a round boundary has taken out
// of play, doing the absolute minimum to the entity: the think comes off and
// our scope markers are deleted. Nothing else. No Kill, no team write, no
// teleport, no rename, and - the one that matters most - no bot command.
//
// THE RULE THIS ENFORCES: once the engine has moved a soldier to SPECTATOR at a
// round end, that body is finished. It is not ours, it is not coming back, and
// every operation this addon knows how to perform on a soldier is now unsafe on
// it.
//
// Two builds were needed to establish that, and both crashed identically -
// 0xC0000005 with EIP at 0, and byte-for-byte the same three server.dll return
// addresses (0x23c516 / 0x247423 / 0x335f35):
//
//   v1.6.9    CleanupSoldier ran its ordinary removal on the spectator bodies:
//             a bot reset, m_iTeamNum written from SPECTATOR to 4, and a
//             delayed Kill.
//   -exp2     ReclaimRoundCarriedSoldier took them back over instead. No Kill
//             and no cleanup team write at all - but MakeStationary rebuilt and
//             re-attached the guard think, and the think's own team re-assert
//             then wrote m_iTeamNum 2 onto a SPECTATOR body a fraction of a
//             second later. Same crash, from the opposite direction.
//
// The captured -exp2 log is what settles the design question underneath it. All
// four reclaims completed and logged, and the round-2 roster the engine built
// alongside them was four BRAND NEW survivor bots (entIndex 13-16, characters
// 2/0/3/1) - it did not reuse the soldier bodies at entIndex 5-8 and never
// intended to. There was nothing to reclaim. A body the engine benched at the
// round end stays benched for the rest of the map, so the only correct thing to
// do with it is let go of it.
//
// The squad still comes back: the carryover record is intact and
// RestoreCarriedFollowers spawns it fresh through the ordinary path, on new
// bodies that are actually in the round.
//
// Deliberately NOT called here: CancelSoldierErrand and MakeStationary, both of
// which issue CommandABot, and ReleaseAdoptedSoldier, which writes a team and
// keeps a think writing it. A latched forced-attack button is left set on
// purpose - a spectator has no weapon and no body to fire it with, so it does
// nothing, and clearing it is not worth one more write to an entity in this
// state.
cf_soldier_spawner.DisownRoundCarriedSoldier <- function( soldier )
{
	if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
		return false;

	local scope = soldier.GetScriptScope();
	local following = ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"];

	// Pure netprop clears on both sides of a revive link, and the one thing here
	// worth doing: it protects a REAL player who happened to be mid-revive on
	// this soldier when the round ended from being left with a stuck progress
	// bar and weapon switch.
	cf_soldier_spawner.ClearReviveLinks( soldier );
	AddThinkToEnt( soldier, null );

	foreach ( slotName in [ "cf_soldier_bot", "cf_soldier_mortal",
		"cf_soldier_following", "cf_soldier_follow_owner", "cf_soldier_hold_origin",
		"cf_soldier_hold_angles", "CFSoldierGuardThink", "CFRetiredSoldierKeepThink" ] )
	{
		if ( slotName in scope )
			delete scope[ slotName ];
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] round carryover: disowned a soldier body"
		+ " (entIndex=" + soldier.GetEntityIndex() + " team="
		+ NetProps.GetPropInt( soldier, "m_iTeamNum" ) + ", was "
		+ ( following ? "following" : "holding a post" )
		+ ") - the round boundary benched it and the engine built a fresh roster without it."
		+ " Killing, re-teaming or commanding it from here crashes the game; the squad comes back"
		+ " through the carryover record instead." );
	return true;
}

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
//
// v1.6.10: "kills" is no longer unconditional - a leftover body that rode a
// round boundary on the survivor team is let go of, not deleted. See the orphan
// loop below and DisownRoundCarriedSoldier.
cf_soldier_spawner.CleanupAllSpawned <- function()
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
	local disownedCount = 0;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
			continue;

		if ( "cf_soldier_bot" in player.GetScriptScope() )
		{
			orphanCount++;

			// v1.6.10. An orphan is by definition a body that outlived the
			// script instance that made it, which on a versus round restart
			// means the engine carried it through the round end. If it was on
			// the survivor team when that happened, the engine owns it and the
			// destructive cleanup below - a team write and a delayed Kill - is
			// the exact sequence that crashed the game on 2026-08-11, one round
			// after three followers reached the safe room (0xC0000005, EIP 0,
			// a call through a freed object's vtable).
			//
			// A team-4 holdout orphan is untouched by any of that and still
			// takes the ordinary path, which has removed them safely since
			// v1.2.x and is what stops them accumulating across restarts.
			//
			// v1.6.10-exp6: AND ONLY IN A MODE THAT NEEDS IT. Live-reported
			// 2026-08-11 against -exp5: after a campaign wipe the player was
			// told "no free player slot (9 in use, 0 soldier(s))" and the squad
			// came back as duplicate Bills. The four soldiers had been disowned
			// by this sweep, and a campaign restart hands the bodies straight
			// back to the survivor team on stock characters - so they returned
			// as ordinary bots holding four of the nine slots, with nothing left
			// tracking them and no way to get the slots back until the map
			// changed. Killing them here is the behaviour every version before
			// v1.6.10 had, it is proven safe in a campaign, and the slot budget
			// depends on it.
			if ( cf_soldier_spawner.InPlaceRoundRestartMode()
				&& cf_soldier_spawner.WasSurvivorTeamSoldierBody( player )
				&& cf_soldier_spawner.DisownRoundCarriedSoldier( player ) )
			{
				disownedCount++;
				continue;
			}

			cf_soldier_spawner.CleanupSoldier( player );
		}
	}

	if ( orphanCount > 0 )
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] CleanupAllSpawned: also found " + orphanCount
			+ " orphaned soldier(s) via entity script scope (survived a script reload); " + disownedCount
			+ " of them rode a round boundary on the survivor team and were disowned rather than killed." );

	cf_soldier_spawner.ResetSpawnState();
	// Genuine round boundary (called from cf_autospawn.nut's
	// round_start_post_nav) - safe to let character 4 be re-evaluated for
	// the new round.
	cf_soldier_spawner.character4_freed = false;
	cf_soldier_spawner.character4_expected_holder = null;
	cf_soldier_spawner.character4_human_vacated_userid = null;
	cf_soldier_spawner.character4_classic_vacated = false;
	cf_soldier_spawner.human_bill_defib_records = {};
}

// Matches a soldier against `origin` by the BEST of two positions: where it is
// standing now, and the post it was originally assigned at spawn
// (cf_soldier_spawn_post, see SetupSoldier).
//
// Current position alone was the original test and is not sufficient. A
// soldier can legitimately be standing a long way from its assigned post -
// follow it with the E key, then tell it to hold, and it is re-parked wherever
// you left it. !cfmarkremove then deleted the saved point from the .txt but
// could not find the soldier that belonged to it, leaving it alive and
// orphaned with no mark and no way to remove it short of a round restart.
//
// Assigned post alone is not sufficient either: a soldier knocked off its post
// by a Charger, or one still walking in from a rescue vehicle, should still be
// removable by standing where it actually is. Taking the nearer of the two
// covers both without widening the radius, which would risk deleting a
// different soldier that merely happens to stand closer.
cf_soldier_spawner.RemoveNearestSoldierAt <- function( origin, maxDistanceSqr = 40000, sourceFilter = null ) // within 200 units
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

		// Defensive "in this" read, same convention as every other scope field:
		// a soldier spawned by an older build has no such key.
		if ( soldier.ValidateScriptScope() )
		{
			local soldierScope = soldier.GetScriptScope();
			if ( "cf_soldier_spawn_post" in soldierScope )
			{
				local postDistSqr = ( soldierScope["cf_soldier_spawn_post"] - origin ).LengthSqr();
				if ( postDistSqr < distSqr )
					distSqr = postDistSqr;
			}
		}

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
}

//-----------------------------------------------------
// Cross-map follower carryover
//-----------------------------------------------------
// A soldier you walked into the safehouse comes with you to the next map.
//
// Persisted to a FILE, not to a root-table global. The first version used the
// create-only-if-missing root-table pattern that Cold Front's own follower NPC
// uses (::cf_npc_script_data), on the assumption the script VM survives a
// campaign transition. Live-tested 2026-08-04, c1m2 -> c1m3_mall: it does not.
// The table came back empty, nothing carried over, and because the empty case
// returned silently there was nothing in the log to say so either way.
//
// ems/finale_soldier/ is the same folder, and StringToFile/FileToString the
// same mechanism, that AutoSpawn's marks and campaign_config already use. A
// map transition, a full restart and a session change are all survivable, and
// none of that is in doubt.
//
// The record is one line, in the same plain-text spirit as the marks file so
// it can be inspected or deleted by hand:
//
//     <mapname>|<type>;<weapon>;<name>;<health>|<type>;<weapon>;<name>;<health>|...
//
// The leading map name is what tells a genuine transition from a same-map
// restart: round_start_post_nav fires on both, and respawning a squad after a
// wipe would conjure soldiers out of nowhere.

cf_soldier_spawner.CarryoverPath <- function()
{
	return "finale_soldier/followers.txt";
}

// Clears the stored record. Called as soon as it is claimed, so a wipe or a
// restart part-way through the respawn chain can never replay it, and nothing
// leaks into an unrelated session.
cf_soldier_spawner.ClearCarryover <- function()
{
	StringToFile( cf_soldier_spawner.CarryoverPath(), "" );
	cf_soldier_spawner.carryover_last_text = "";
}

// Rewrites the stored record from live state. Called whenever the set of
// followers CHANGES - a follow toggle, or a follower dying - rather than once
// at the end of the map.
//
// That is not a stylistic choice. The first version snapshotted at round_end,
// and live-tested 2026-08-04 on c1m2_streets -> c1m3_mall with three soldiers
// following: round_end never fired at all (zero occurrences in the log), so
// nothing was ever written and the restore correctly found an empty record.
// A co-op map transition does not raise it. Writing on change instead removes
// the dependency on any map-end event existing - by the time the map ends the
// file already describes reality, however the map happened to end.
//
// The map name written alongside is what tells a genuine transition from a
// same-map restart: round_start_post_nav fires on both, and respawning a squad
// after a wipe would conjure soldiers out of nowhere.
//
// Only ACTIVE followers are recorded. A soldier left holding position stays
// behind and is cleaned up normally, which is the whole distinction: you took
// these ones with you.
//
// Also called on a 2-second poll from FollowInputThink, because health travels
// in the record now and health changes with no event to hang a write on - a
// follower takes damage, and native survivor AI heals and revives it. Without
// the poll the stored health would be whatever it was at the last follow
// toggle, which is almost always full. Repeat calls that build identical text
// return without writing or logging, so the poll is nearly free.
//
// Always writes a real change, including the empty case - releasing your last
// follower has to clear the record, or it would carry over regardless.
// Deliberately NOT called from CleanupSoldier for that reason:
// round_start_post_nav destroys every soldier immediately before the restore
// reads the file, and a refresh in that path would blank it first. The poll
// stays behind carryover_restored for exactly the same reason.
cf_soldier_spawner.RefreshCarryoverRecord <- function()
{
	local parts = [];

	foreach ( soldier in cf_soldier_spawner.spawned )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;
		if ( soldier.IsDead() || soldier.IsDying() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_following" in scope ) || !scope.cf_soldier_following )
			continue;
		// A help! reinforcement follows the caller for its window, but it must
		// never travel to the next chapter - it is a squad that was never on
		// the roster and it is removed at the end of its own timer.
		if ( ( "cf_soldier_help_temp" in scope ) && scope.cf_soldier_help_temp )
			continue;

		local soldierType = ( "cf_soldier_type" in scope ) ? scope["cf_soldier_type"] : "rifle";
		if ( !( soldierType in cf_soldier_spawner.soldier_configs ) )
			soldierType = "rifle";

		// The rolled weapon and the rolled name both travel with the soldier,
		// for the same reason they already survive a defib: an identity a
		// player has fought alongside should not be re-rolled just because the
		// map changed. Live-reported 2026-08-04 - two followers came through a
		// transition with different names, because only type and weapon were
		// being carried.
		local weapon = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : null;
		if ( weapon == null )
			weapon = "-";
		local displayName = ( "cf_soldier_display_name" in scope ) ? scope["cf_soldier_display_name"] : null;
		if ( displayName == null )
			displayName = "-";

		// Health travels too, so a squad that fought its way to the safehouse
		// arrives on the next map in the state you left it in rather than being
		// silently topped up. Only meaningful under !cfmortal - an immortal
		// soldier is team 4, infected cannot touch it, and this is always full.
		// Written raw; the clamp against the new body's real maximum belongs at
		// the receiving end (see SetupSoldier), not here.
		local health = soldier.GetHealth();

		// The laser sight travels for the same reason the name and the weapon do:
		// a real survivor keeps their sights through a saferoom, and a soldier that
		// earned one at an upgrade box should walk into the next chapter with it
		// rather than silently arriving bare. Written as 1/0, read back by index -
		// a record from an older build is simply short by one field.
		local laser = ( ( "cf_soldier_has_laser" in scope ) && scope["cf_soldier_has_laser"] ) ? "1" : "0";

		// Fields are ";" separated, NOT space: a display name is "Sgt. Miller"
		// and splitting those on space would lose half of it.
		parts.append( soldierType + ";" + weapon + ";" + displayName + ";" + health + ";" + laser );
	}

	local text = "";
	if ( parts.len() > 0 )
	{
		text = Director.GetMapName();
		foreach ( part in parts )
			text += "|" + part;
	}

	// Nothing changed since the last write. Silent return, before the log line
	// as well as the write: the health poll (see FollowInputThink) calls this
	// every couple of seconds and a squad standing still would otherwise fill
	// the debug log and rewrite an identical file forever.
	if ( cf_soldier_spawner.carryover_last_text != null
		&& text == cf_soldier_spawner.carryover_last_text )
		return;

	// Logged for every real change, including the zero case. The first version
	// only logged when it found something, which is exactly why the failed live
	// test produced no evidence either way.
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: refresh on "
		+ Director.GetMapName() + " - " + parts.len() + " follower(s)." );

	if ( parts.len() == 0 )
	{
		cf_soldier_spawner.ClearCarryover();
		return;
	}

	StringToFile( cf_soldier_spawner.CarryoverPath(), text + "\n" );
	cf_soldier_spawner.carryover_last_text = text;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: wrote " + text
		+ " to ems/" + cf_soldier_spawner.CarryoverPath() + "." );
}

// Reads just the map name off the stored record, without consuming it or
// logging. RestoreCarriedFollowers needs to know whether this is the same map
// before it decides whether to wait for a transition, and it must be able to
// ask that on every retry pass without filling the log.
cf_soldier_spawner.PeekCarryoverMap <- function()
{
	local contents = FileToString( cf_soldier_spawner.CarryoverPath() );
	if ( contents == null || contents.len() == 0 )
		return null;

	local text = strip( contents );
	if ( text.len() == 0 )
		return null;

	local fields = split( text, "|" );
	if ( fields.len() < 2 )
		return null;

	return strip( fields[0] );
}

// Parses the stored record. Returns null when there is nothing usable, and
// says why in the debug log every time - the silent empty return of the first
// version is what made the failed live test impossible to diagnose.
//
// The map name is NOT judged here; that decision belongs to
// RestoreCarriedFollowers, which weighs it against whether a transition
// happened. See PeekCarryoverMap.
cf_soldier_spawner.LoadCarryover <- function()
{
	local contents = FileToString( cf_soldier_spawner.CarryoverPath() );
	if ( contents == null || contents.len() == 0 )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: no stored record - nothing to restore." );
		return null;
	}

	local text = strip( contents );
	if ( text.len() == 0 )
		return null;

	local fields = split( text, "|" );
	if ( fields.len() < 2 )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: malformed record " + text + " - discarding." );
		cf_soldier_spawner.ClearCarryover();
		return null;
	}

	local savedMap = strip( fields[0] );
	local records = [];
	for ( local i = 1; i < fields.len(); i++ )
	{
		local entry = strip( fields[i] );
		if ( entry.len() == 0 )
			continue;
		// ";" is the current field separator. An older record used a space and
		// carried no name; it still parses rather than being thrown away, so a
		// squad saved by a previous build survives the upgrade.
		local bits = split( entry, ( entry.find( ";" ) != null ) ? ";" : " " );
		if ( bits.len() == 0 )
			continue;

		// Health is the newest field, so a record written by a build that
		// predates it is short by one and reads back as null - which means
		// "spawn at full health", exactly the old behavior. Same forward
		// compatibility the name field got when it was added.
		local health = null;
		if ( bits.len() > 3 )
		{
			local raw = strip( bits[3] );
			// tointeger() throws on anything non-numeric, and a hand-edited
			// file is an explicitly supported way to use this format. A bad
			// value costs that soldier its carried health, not the restore.
			try
			{
				local parsed = raw.tointeger();
				if ( parsed > 0 )
					health = parsed;
			}
			catch ( error )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: unreadable health \""
					+ raw + "\" - that soldier returns at full health." );
			}
		}

		records.append( {
			soldier_type = cf_soldier_spawner.NormalizeType( strip( bits[0] ) ),
			weapon = ( bits.len() > 1 && strip( bits[1] ) != "-" ) ? strip( bits[1] ) : null,
			display_name = ( bits.len() > 2 && strip( bits[2] ) != "-" ) ? strip( bits[2] ) : null,
			health = health,
			// Newest field of all, so a record written by any earlier build is short
			// by one and reads back as "no laser" - the behavior those builds had.
			laser = ( bits.len() > 4 && strip( bits[4] ) == "1" )
		} );
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: loaded " + records.len()
		+ " follower(s) saved on " + savedMap + ", now on " + Director.GetMapName() + "." );

	if ( records.len() == 0 )
	{
		cf_soldier_spawner.ClearCarryover();
		return null;
	}

	return records;
}

// Resolves who carried-over soldiers should follow on the new map.
//
// Deliberately not by userid: a userid does not survive a map transition, so a
// recorded one would resolve to nobody or, worse, to a different player. The
// first live human survivor is correct for a single-player game and is the
// same group-not-individual approximation native following already makes.
cf_soldier_spawner.ResolveCarryoverOwner <- function()
{
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() || IsPlayerABot( player ) )
			continue;
		if ( !player.IsSurvivor() || player.IsDead() )
			continue;
		return player;
	}

	return null;
}

// Respawns the recorded followers one at a time and hands each straight back
// into follow. Called from round_start_post_nav after CleanupAllSpawned.
//
// The queue lives in cf_soldier_spawner.carryover_pending rather than being
// passed through the EntFire string, because RunScriptCode can only carry
// literals - an array cannot survive the round trip.
//
// Carried soldiers are re-created as source "manual" regardless of what they
// were. An AutoSpawn soldier's mark belongs to the map it was saved on and
// means nothing here; making it manual keeps it out of the new map's marked
// layout (which spawns in full alongside it) and leaves it removable with
// !cfremove like any other hand-placed soldier.
// v1.5.11. Take over a follower the ENGINE already carried across, instead of
// spawning a second copy of it.
//
// The carryover file was designed on the assumption that soldiers do not
// survive a chapter change. That holds for one holding a post - it is on team 4
// and the engine does not transition it - but it is false for a follower, which
// is on team 2 and is a teammate as far as the engine is concerned. Live-proven
// 2026-08-08: on arrival the engine restored the previous chapter's soldier -
// name "Pvt. Whitfield", 42/100 HP, team 2, character 8, exactly as it ended the
// last map - into a player slot, while the restore was busy building another
// one. Two soldiers, one name, the game disambiguating the second as
// "(1)Pvt. Whitfield". That leftover was never a stray bot, which is also why
// deleting it in v1.5.8 crashed the game on a freed pointer.
//
// Identified by an untracked survivor bot sitting on character 8 - no roster
// identity, so not a real teammate - preferring one that also still carries the
// display name the record remembers. v1.5.11 required that name and v1.6.10-exp2
// demoted it to a preference; see the function body for the versus capture that
// forced the change.
//
// Everything after that is the ordinary setup path. SetupSoldier applies model,
// identity, weapon, health, post and follow to whatever entity it is handed, so
// adoption is the normal spawn minus the request for a new body. `owner` may be
// null, which adopts the body as a soldier holding a post rather than a
// follower - the versus round where the human is playing infected.
cf_soldier_spawner.AdoptCarriedFollower <- function( record, owner )
{
	local wanted = ( ( "display_name" in record ) && record.display_name != null )
		? record.display_name : null;

	// v1.6.10-exp2: THE NAME IS NO LONGER REQUIRED, and requiring it is what
	// made this whole path dead in versus.
	//
	// Live-captured 2026-08-11 on c8m2_subway -> c8m3_sewers: four followers
	// transitioned across and every one of them arrived called "Survivor" -
	// "Survivor", "(1)Survivor", "(2)Survivor", "(3)Survivor" in the round-end
	// team switch. The engine restores a transitioned survivor's character,
	// health and team; the NAME is ours, written with SetFakeClientConVarValue,
	// and it does not survive the map change. So did the model. Matching on the
	// name meant nothing was ever recognised - zero conceals and zero adoptions
	// in the entire log - and the restore fell through to its no-owner drop,
	// leaving four stray survivors wearing stock models with blank nameplates.
	//
	// What DOES survive is character 8, which the same log shows settling on
	// every one of them (player_spawn reports character 3, then 8, for each
	// userid in turn). No stock survivor uses it and no other addon has reason
	// to, so an untracked survivor bot sitting on character 8 is one of ours by
	// construction. The name is now a PREFERENCE rather than a requirement: it
	// still picks the right body out of several when it survived - a co-op
	// transition, where it has always worked - and a character-8 body with the
	// wrong name is accepted rather than abandoned.
	local adopted = null;
	local fallback = null;
	for ( local candidate; candidate = Entities.FindByClassname( candidate, "player" ); )
	{
		if ( candidate == null || !candidate.IsValid() || !candidate.IsSurvivor()
			|| !IsPlayerABot( candidate ) )
			continue;
		if ( cf_soldier_spawner.IsSpawnedSoldier( candidate ) )
			continue;
		if ( cf_soldier_spawner.spawned.find( candidate ) != null )
			continue;
		if ( NetProps.GetPropInt( candidate, "m_survivorCharacter" ) != 8 )
			continue;

		local netname = null;
		try
		{
			netname = NetProps.GetPropString( candidate, "m_szNetname" );
		}
		catch ( error ) {}

		if ( wanted != null && netname == wanted )
		{
			adopted = candidate;
			break;
		}

		// First character-8 body that nothing else claimed. Records are drained
		// one per pass and SetupSoldier flags each adopted body as ours, so the
		// next record's sweep cannot pick the same one twice.
		if ( fallback == null )
			fallback = candidate;
	}

	if ( adopted == null )
		adopted = fallback;

	if ( adopted == null )
		return false;

	local normalizedType = cf_soldier_spawner.NormalizeType( record.soldier_type );
	local config = cf_soldier_spawner.soldier_configs[ normalizedType ];

	// v1.6.10-exp2: no owner means nobody to follow, which in versus is the
	// whole first round of every chapter - the human is on the infected team.
	// The soldier is set up exactly as normal and simply holds the post it
	// arrived on, and the player takes it back with E next round when they are
	// a survivor again. forceMortal keeps that post on team 2, the team the
	// body already arrived on, rather than writing team 4 over an engine-carried
	// body - see SetupSoldier.
	local holdingOnly = ( owner == null || !owner.IsValid() );

	// Same shape SpawnAtPosition builds, so SetupSoldier cannot tell the
	// difference. origin/angles are the entity's own, because adoption must
	// leave it exactly where the engine put it - it is already standing in the
	// saferoom with the team. suppressSpawnVoice because this soldier did not
	// just arrive; it walked in with you.
	cf_soldier_spawner.spawn_count++;
	local spawnData =
	{
		id = cf_soldier_spawner.spawn_count,
		soldier_type = normalizedType,
		method = ( Director.GetSurvivorSet() == 1 ) ? "admin" : "passing",
		character = config.character,
		origin = adopted.GetOrigin(),
		angles = adopted.GetAngles(),
		source = "manual",
		postOrigin = null,
		crouch = false,
		patientWalkIn = false,
		deferThink = false,
		weapon = ( "weapon" in record ) ? record.weapon : null,
		suppressSpawnVoice = true,
		followOwner = holdingOnly ? null : owner,
		forceMortal = holdingOnly ? true : null,
		displayName = wanted,
		health = ( "health" in record ) ? record.health : null,
		laser = ( "laser" in record ) ? record.laser : false,
		carryoverReport = cf_soldier_spawner.carryover_report
	};

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: adopting the "
		+ ( holdingOnly ? "carried soldier as a post holder (no human survivor to follow this round)"
			: "follower the engine already carried across" )
		+ " (entIndex=" + adopted.GetEntityIndex() + " userid=" + adopted.GetPlayerUserId()
		+ " name=\"" + ( ( wanted != null ) ? wanted : "?" ) + "\") instead of spawning a second one." );
	// v1.5.15: recorded BEFORE SetupSoldier overwrites them, so releasing this
	// entity later can hand it back looking like the survivor it was. The flag
	// itself is what keeps every removal path from killing an entity the
	// engine owns - see ReleaseAdoptedSoldier.
	if ( adopted.ValidateScriptScope() )
	{
		local adoptScope = adopted.GetScriptScope();
		adoptScope.rawset( "cf_soldier_adopted", true );
		adoptScope.rawset( "cf_soldier_adopted_previous_model", adopted.GetModelName() );
		adoptScope.rawset( "cf_soldier_adopted_previous_character",
			NetProps.GetPropInt( adopted, "m_survivorCharacter" ) );
	}

	local adoptedUserid = adopted.GetPlayerUserId();
	cf_soldier_spawner.SetupSoldier( adoptedUserid, spawnData );
	// v1.5.13: visible again, now that it looks like a soldier. Deliberately
	// WITHOUT restorePresentation - SetupSoldier has just written the soldier's
	// own character and glow, and restoring the stock survivor values saved at
	// conceal time would undo exactly that.
	cf_soldier_spawner.RevealCarriedFollower( adoptedUserid, false );
	// v1.5.12: SetupSoldier's own weapon write can be undone moments later by
	// the engine restoring this survivor's transitioned inventory - see
	// EnsureAdoptedSoldierLoadout. Only the adoption path needs this; a
	// normally spawned soldier has no transitioned inventory to be given back.
	EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.EnsureAdoptedSoldierLoadout("
		+ adoptedUserid + ",0)", 0.5 );
	return true;
}

// v1.5.13. Hide a carried-over follower for the few seconds between the engine
// putting it down as an ordinary survivor and the addon converting it back into
// a soldier - the same trick the normal spawn path already uses, applied to the
// adoption window.
//
// Deliberately NOT ConcealSpawnedBot: that one schedules its own reveal 0.5s
// later, which is right for a ~0.1s conversion and far too short here, where the
// wait for the roster to settle is measured in seconds. The scope keys are the
// same ones, though, so RevealSpawnedBot handles the undo either way.
//
// Conceal ids are negative, from a counter of their own, so they can never
// collide with a spawn id and cause SetupSoldier's own reveal to fire early.
// v1.5.14. Hiding the player does not hide what it is holding: a weapon or item
// is its own entity, bone-merged onto the player, and keeps drawing after
// EF_NODRAW is set on the body. Live-reported 2026-08-08 - the squad was
// correctly invisible, with their guns floating in the saferoom.
//
// Only weapons this function actually changed are recorded, and only those are
// put back, exactly like the player's own cf_soldier_spawn_added_nodraw flag -
// a weapon that was already hidden by something else must stay that way.
//
// Re-runnable on purpose. The engine wipes and rebuilds an adopted survivor's
// inventory during this very window (v1.5.12 proved it: every slot empty a
// moment after setup), so weapons that did not exist at conceal time can appear
// mid-window and need hiding too.
cf_soldier_spawner.HideCarriedFollowerWeapons <- function( player )
{
	if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
		return;

	local EF_NODRAW = 32;
	local scope = player.GetScriptScope();
	if ( !( "cf_soldier_conceal_hidden_weapons" in scope ) )
		scope.rawset( "cf_soldier_conceal_hidden_weapons", [] );

	local hidden = scope["cf_soldier_conceal_hidden_weapons"];
	for ( local slot = 0; slot < 5; slot++ )
	{
		local held = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( held == null || !held.IsValid() )
			continue;

		local effects = NetProps.GetPropInt( held, "m_fEffects" );
		if ( ( effects & EF_NODRAW ) != 0 )
			continue; // already invisible - not ours to reveal later

		NetProps.SetPropInt( held, "m_fEffects", effects | EF_NODRAW );
		hidden.append( held );
	}
}

cf_soldier_spawner.RestoreCarriedFollowerWeapons <- function( player )
{
	if ( player == null || !player.IsValid() || !player.ValidateScriptScope() )
		return;

	local scope = player.GetScriptScope();
	if ( !( "cf_soldier_conceal_hidden_weapons" in scope ) )
		return;

	local EF_NODRAW = 32;
	foreach ( held in scope["cf_soldier_conceal_hidden_weapons"] )
	{
		// Most of these are legitimately gone by now - SetupSoldier destroys
		// the inventory it inherits, and the engine destroys its own copies
		// while rebuilding. Only what still exists needs putting back.
		if ( held == null || !held.IsValid() )
			continue;

		local effects = NetProps.GetPropInt( held, "m_fEffects" );
		NetProps.SetPropInt( held, "m_fEffects", effects & ~EF_NODRAW );
	}

	delete scope["cf_soldier_conceal_hidden_weapons"];
}

cf_soldier_spawner.ConcealCarriedFollower <- function( player )
{
	if ( player == null || !player.IsValid() || !IsPlayerABot( player )
		|| !player.ValidateScriptScope() )
		return;

	local scope = player.GetScriptScope();
	if ( "cf_soldier_spawn_conceal_id" in scope )
		return; // already concealed by this or any other path

	cf_soldier_spawner.carryover_conceal_seq++;
	local concealId = -cf_soldier_spawner.carryover_conceal_seq;
	local userid = player.GetPlayerUserId();

	local EF_NODRAW = 32;
	local effects = NetProps.GetPropInt( player, "m_fEffects" );
	scope.rawset( "cf_soldier_spawn_conceal_id", concealId );
	scope.rawset( "cf_soldier_spawn_added_nodraw", ( effects & EF_NODRAW ) == 0 );
	scope.rawset( "cf_soldier_spawn_previous_character",
		NetProps.GetPropInt( player, "m_survivorCharacter" ) );
	scope.rawset( "cf_soldier_spawn_previous_glow",
		NetProps.GetPropInt( player, "m_bSurvivorGlowEnabled" ) );
	if ( ( effects & EF_NODRAW ) == 0 )
		NetProps.SetPropInt( player, "m_fEffects", effects | EF_NODRAW );

	cf_soldier_spawner.carryover_concealed[ userid.tostring() ] <- concealId;
	// v1.5.14: the body alone is not enough - see HideCarriedFollowerWeapons.
	cf_soldier_spawner.HideCarriedFollowerWeapons( player );

	local sinceTransition = Time() - cf_soldier_spawner.carryover_transition_time;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: concealed a carried follower (userid=" + userid
		+ " entIndex=" + player.GetEntityIndex() + ") " + sinceTransition
		+ "s after the transition - hidden until it is converted back into a soldier." );

	// Unconditional backstop. If adoption never happens - record dropped, out
	// of attempts, anything - this still runs and puts the survivor back
	// exactly as the engine left it. An invisible, solid survivor blocking a
	// saferoom door is a worse bug than the one being fixed here.
	EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.RevealCarriedFollower("
		+ userid + ",true)", cf_soldier_spawner.carryover_conceal_timeout );
}

// restorePresentation: true puts the stock survivor identity back (the abort
// path), false leaves the soldier presentation SetupSoldier has just applied
// alone and only makes the entity visible again (the adoption path).
cf_soldier_spawner.RevealCarriedFollower <- function( userid, restorePresentation = false )
{
	local key = userid.tostring();
	if ( !( key in cf_soldier_spawner.carryover_concealed ) )
		return;

	local concealId = cf_soldier_spawner.carryover_concealed[ key ];
	delete cf_soldier_spawner.carryover_concealed[ key ];

	local player = GetPlayerFromUserID( userid );
	if ( player == null || !player.IsValid() )
		return;

	// v1.5.14: before the body, so nothing is briefly visible holding an
	// invisible gun. Anything SetupSoldier has already destroyed is skipped.
	cf_soldier_spawner.RestoreCarriedFollowerWeapons( player );
	cf_soldier_spawner.RevealSpawnedBot( player, concealId, restorePresentation );
}

// Sweep the pending records against the survivors currently on the map and hide
// any that are already recognisable, as early as they become recognisable.
//
// Matched on the display name ALONE, unlike AdoptCarriedFollower's stricter
// name + character 8 + untracked test. That is the whole point: character 8 is
// the LAST thing the engine settles, so waiting for it would mean concealing at
// the moment we adopt, hiding nothing. The name arrives with the transitioned
// client state, earlier. A random "Sgt./Cpl./Pvt. + surname" is not something a
// real teammate can be called, so the name on its own is still unambiguous - and
// the entity must be an untracked survivor bot regardless.
cf_soldier_spawner.ConcealCarriedFollowerCandidates <- function( pending )
{
	if ( pending == null || pending.len() == 0 )
		return;

	for ( local candidate; candidate = Entities.FindByClassname( candidate, "player" ); )
	{
		if ( candidate == null || !candidate.IsValid() || !candidate.IsSurvivor()
			|| !IsPlayerABot( candidate ) )
			continue;
		if ( cf_soldier_spawner.IsSpawnedSoldier( candidate ) )
			continue;
		if ( cf_soldier_spawner.spawned.find( candidate ) != null )
			continue;

		local netname = null;
		try
		{
			netname = NetProps.GetPropString( candidate, "m_szNetname" );
		}
		catch ( error ) { continue; }

		// v1.6.10-exp2: character 8 is now a match on its own, because on a
		// versus chapter transition the name is the one thing that does NOT
		// come across - all four followers arrived called "Survivor" in the
		// 2026-08-11 capture, so the name sweep below hid nothing at all and
		// the stock-survivor phase was on screen for the entire round.
		//
		// The comment above is still right that character 8 settles late, which
		// is why the name test is kept ahead of it rather than replaced: where
		// the name survives it hides the body sooner. Where it does not, this
		// hides it from the moment the engine settles the character, which is
		// still far better than not at all. Adoption applies exactly the same
		// two tests, so anything hidden here is something adoption will claim.
		if ( NetProps.GetPropInt( candidate, "m_survivorCharacter" ) == 8 )
		{
			cf_soldier_spawner.ConcealCarriedFollower( candidate );
			if ( candidate.GetPlayerUserId().tostring() in cf_soldier_spawner.carryover_concealed )
				cf_soldier_spawner.HideCarriedFollowerWeapons( candidate );
			continue;
		}

		if ( netname == null )
			continue;

		foreach ( record in pending )
		{
			if ( !( "display_name" in record ) || record.display_name == null )
				continue;
			if ( record.display_name != netname )
				continue;

			// No-ops if this one is already hidden.
			cf_soldier_spawner.ConcealCarriedFollower( candidate );

			// v1.5.14: run EVERY pass, not just on the first conceal. The
			// engine rebuilds this survivor's inventory during the window, so
			// a weapon that did not exist a moment ago can appear already
			// visible on a body that is not - which is the floating gun.
			if ( candidate.GetPlayerUserId().tostring() in cf_soldier_spawner.carryover_concealed )
				cf_soldier_spawner.HideCarriedFollowerWeapons( candidate );
			break;
		}
	}
}

// v1.5.12. Re-assert an adopted soldier's loadout after the engine has finished
// restoring the transitioned survivor's own inventory.
//
// SetupSoldier clears the inventory and gives the soldier its weapon, which is
// correct and sufficient for a bot the engine created seconds ago with nothing
// in its hands. An ADOPTED soldier is not that: it is a survivor that
// transitioned, and the engine restores the inventory it crossed the map with -
// on its own schedule, which can land after our setup has already run. The
// result live-reported 2026-08-08: a soldier holding the first aid kit it
// carried across, with no primary at all, standing in front of a Smoker without
// drawing anything, because there was nothing to draw.
//
// Re-asserting once is not enough when the collision is a race, so this repeats
// briefly and then stops. It only ever acts on an entity already confirmed to be
// one of ours, and only ever restores the weapon that soldier's own scope
// already says it should be carrying.
cf_soldier_spawner.EnsureAdoptedSoldierLoadout <- function( userid, attempt = 0 )
{
	local player = GetPlayerFromUserID( userid );
	if ( player == null || !player.IsValid() || !IsPlayerABot( player )
		|| player.IsDead() || player.IsDying() || !player.ValidateScriptScope() )
		return;
	if ( !cf_soldier_spawner.IsSpawnedSoldier( player ) )
		return;

	local scope = player.GetScriptScope();
	if ( !( "cf_soldier_weapon" in scope ) )
		return;

	local weaponName = scope["cf_soldier_weapon"];
	local soldierType = cf_soldier_spawner.NormalizeType(
		( "cf_soldier_type" in scope ) ? scope["cf_soldier_type"] : "rifle" );
	local config = cf_soldier_spawner.soldier_configs[ soldierType ];

	if ( cf_soldier_spawner.FindSoldierWeapon( player, weaponName ) == null )
	{
		// Logged with the whole inventory, because "what did the engine put
		// back, and when" is the only open question left about this path.
		local carried = "";
		for ( local slot = 0; slot < 5; slot++ )
		{
			local held = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
			carried += " [" + slot + "]="
				+ ( ( held != null && held.IsValid() ) ? held.GetClassname() : "-" );
		}
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] adopted soldier userid=" + userid
			+ " is missing its " + weaponName + " on pass " + attempt + " - inventory was:" + carried
			+ ". Re-issuing it." );
		cf_soldier_spawner.RestoreSoldierWeapon( player, weaponName, config );
	}

	// Cheap and idempotent, so it runs on every pass rather than only after a
	// re-issue: the engine can also leave the soldier holding the right weapon
	// but with the medkit still selected, which looks identical in game.
	player.SwitchToItem( weaponName );

	if ( attempt < 5 )
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.EnsureAdoptedSoldierLoadout("
			+ userid + "," + ( attempt + 1 ) + ")", 0.5 );
}

// One completion note, after asynchronous setup has had time to finish.
// Count only successfully configured, still-living bodies from this restore.
cf_soldier_spawner.AnnounceCarryoverSummary <- function( reportId, attempts = 60 )
{
	local report = cf_soldier_spawner.carryover_report;
	if ( report == null || report.id != reportId || !cf_soldier_spawner.round_active )
		return;
	if ( cf_soldier_spawner.spawn_busy && attempts > 0 )
	{
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.AnnounceCarryoverSummary(" + reportId + "," + ( attempts - 1 ) + ")", 0.05 );
		return;
	}
	local restored = 0;
	local following = 0;
	foreach ( soldier in report.soldiers )
	{
		if ( soldier == null || !soldier.IsValid() || soldier.IsDead()
			|| !cf_soldier_spawner.IsSpawnedSoldier( soldier ) || !soldier.ValidateScriptScope() )
			continue;
		restored++;
		local scope = soldier.GetScriptScope();
		if ( ( "cf_soldier_following" in scope ) && scope.cf_soldier_following )
			following++;
	}
	cf_soldier_spawner.carryover_report = null;
	if ( restored == report.total && following == restored )
		cf_soldier_spawner.Print( following == 1 ? "1 soldier is now following you."
			: "All " + following + " soldiers are now following you." );
	else if ( restored == report.total )
		cf_soldier_spawner.Print( "Squad restored: " + restored + " total, " + following + " following you." );
	else
		cf_soldier_spawner.Print( "Squad restoration incomplete: " + restored + " of " + report.total + " restored; " + following + " following you." );
}

cf_soldier_spawner.FinishCarryoverRestore <- function()
{
	cf_soldier_spawner.carryover_pending = null;
	if ( cf_soldier_spawner.carryover_report != null )
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.AnnounceCarryoverSummary(" + cf_soldier_spawner.carryover_report.id + ")", 0.05 );
}

// chainToken (v1.6.10-exp7): null from a real caller - round_start_post_nav and
// player_transitioned - and the chain's own token on every self-reschedule.
//
// Live-reported 2026-08-11: a campaign wipe restart sometimes brought back only
// two of four soldiers. The capture shows why, twice over:
//
//   carryover: respawned a rifle follower ... 2 left to place.
//   carryover: out of attempts with 2 follower(s) still unplaced - dropping them.
//
// First, there was never one retry chain. player_transitioned fires once per
// transitioning survivor and round_start_post_nav fires too, and each started
// its own chain that then re-scheduled itself forever - the log shows five
// identical "still settling" lines per tick. They all share carryover_pending,
// so they were not duplicating soldiers, but each carried its own attempt
// counter and ANY one of them reaching zero threw away the whole remaining
// queue. Records were dropped at 9245 while another chain was still placing a
// soldier at 9251.
//
// Second, the budget was being spent on success. Each placement raises
// player_spawn, which re-stamps carryover_roster_activity, so the next record
// waits the full 1.5s settle again - about four passes per soldier, plus the
// spawn itself. Twenty passes does not cover four soldiers, and the two that
// fell off the end were simply the last two in the queue.
//
// So: exactly one chain lives at a time, and the budget limits FUTILE waiting
// rather than total work - a pass that actually placed a soldier hands the next
// one a full allowance, because the queue demonstrably moved.
// Resume promptly once setup and roster settling finish. Keep one token-owned
// chain and a wall-clock deadline: faster polling must not shorten retries.
cf_soldier_spawner.CarryoverSpawnIsBusy <- function()
{
	return cf_soldier_spawner.spawn_busy
		|| cf_soldier_spawner.pending_spawns.len() > 0
		|| cf_soldier_spawner.setup_queue.len() > 0
		|| cf_soldier_spawner.extra_bills.len() > 0
		|| cf_soldier_spawner.direct_hidden_survivors.len() > 0
		|| cf_soldier_spawner.CountPendingSoldierOrphans( true ) > 0;
}

cf_soldier_spawner.ContinueCarryoverRestore <- function( chainToken, deadline = null )
{
	if ( chainToken != cf_soldier_spawner.carryover_chain
		|| !cf_soldier_spawner.round_active || !cf_soldier_spawner.carryover_round_ready
		|| cf_soldier_spawner.carryover_pending == null )
		return;

	if ( deadline == null )
		deadline = Time() + 10.0;
	local settle = cf_soldier_spawner.carryover_placed_any
		? cf_soldier_spawner.carryover_roster_settle_after_first
		: cf_soldier_spawner.carryover_roster_settle;
	if ( cf_soldier_spawner.CarryoverSpawnIsBusy()
		|| Time() - cf_soldier_spawner.carryover_roster_activity < settle )
	{
		if ( Time() >= deadline )
		{
			cf_soldier_spawner.Print( "Squad restoration stopped while the survivor roster was busy." );
			cf_soldier_spawner.FinishCarryoverRestore();
			return;
		}
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.ContinueCarryoverRestore(" + chainToken + "," + deadline + ")", 0.05 );
		return;
	}
	cf_soldier_spawner.RestoreCarriedFollowers( 20, chainToken );
}

// Setup marks each adopted body before the next lookup. Bound work per pass
// and yield before another batch so large squads cannot monopolize a frame.
cf_soldier_spawner.AdoptCarryoverBatch <- function( pending, owner )
{
	local count = 0;
	while ( pending.len() > 0 && count < 4 )
	{
		if ( !cf_soldier_spawner.AdoptCarriedFollower( pending[0], owner ) )
			break;
		pending.remove( 0 );
		cf_soldier_spawner.carryover_placed_any = true;
		count++;
	}
	return count;
}

cf_soldier_spawner.RestoreCarriedFollowers <- function( attemptsLeft = 20, chainToken = null )
{
	if ( chainToken == null )
	{
		// A real caller. Supersede whatever was in flight rather than running
		// alongside it; the queue is shared, so the newest chain picks up
		// exactly where the old one had got to.
		cf_soldier_spawner.carryover_chain++;
		chainToken = cf_soldier_spawner.carryover_chain;
	}
	else if ( chainToken != cf_soldier_spawner.carryover_chain )
	{
		// Superseded. Silent - this fires several times per restore by design.
		return;
	}

	if ( !cf_soldier_spawner.round_active )
		return;

	local pending = cf_soldier_spawner.carryover_pending;
	if ( pending == null )
	{
		// Already claimed this map load, so this is a leftover retry chain or
		// a second player_transitioned. Stop here - re-reading the record now
		// would find the one the RESTORED followers have since written, whose
		// map is this map, and restore it all over again. See
		// carryover_restored for the runaway that caused.
		if ( cf_soldier_spawner.carryover_restored )
			return;

		// round_start_post_nav must have run first in every case - it destroys
		// every soldier on the map, so restoring before it would spawn a squad
		// only to have it cleaned up moments later.
		if ( !cf_soldier_spawner.carryover_round_ready )
		{
			if ( attemptsLeft > 0 )
			{
				EntFire( "worldspawn", "RunScriptCode",
					"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + "," + chainToken + ")", 0.5 );
			}
			return;
		}

		local savedMap = cf_soldier_spawner.PeekCarryoverMap();
		if ( savedMap == null )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: no stored record - nothing to restore." );
			// Latch even here. Nothing arrived from the previous map, but the
			// player may well recruit soldiers on THIS one, and that writes a
			// record stamped with this map. A retry chain still in flight must
			// not wake up later and mistake it for a squad to restore.
			cf_soldier_spawner.carryover_restored = true;
			return;
		}

		// Two legitimate ways to arrive here, and they need different proof:
		//
		//   SAME map    the round restarted - a team wipe, or a restart vote.
		//               The squad was with you when it went wrong and should
		//               still be with you when it starts again. No transition
		//               happens on a restart, so requiring one would lose them
		//               exactly when the player most expects them back.
		//   OTHER map   only trustworthy once player_transitioned confirms a
		//               real campaign progression. "The map name differs" is
		//               equally true of a new campaign or a console map
		//               command, which is how a squad saved on c8m2_subway
		//               once came back on a hand-loaded c8m1_apartment.
		if ( savedMap != Director.GetMapName() && !cf_soldier_spawner.carryover_transitioned )
		{
			if ( attemptsLeft > 0 )
			{
				EntFire( "worldspawn", "RunScriptCode",
					"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + "," + chainToken + ")", 0.5 );
				return;
			}

			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: record saved on " + savedMap
				+ " but nobody transitioned into " + Director.GetMapName()
				+ " - this map was loaded directly. Discarding." );
			cf_soldier_spawner.ClearCarryover();
			cf_soldier_spawner.carryover_restored = true;
			return;
		}

		pending = cf_soldier_spawner.LoadCarryover();
		if ( pending == null )
		{
			// Malformed or empty - LoadCarryover has already cleared it. Latch
			// too, so no retry chain comes back to a record written later on
			// this same map.
			cf_soldier_spawner.carryover_restored = true;
			return;
		}

		// Carried health belongs to the OTHER-map case only. On a same-map
		// restart - a wipe or a restart vote - the real survivors all begin
		// again at full health, and a squad coming back on 34 HP from the fight
		// that just killed everyone would be a punishment for restarting rather
		// than continuity. Dropped here, once at claim time, because the queue
		// is drained one soldier per pass and the map comparison is only
		// available in this block.
		if ( savedMap == Director.GetMapName() )
		{
			foreach ( record in pending )
				record.health = null;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: same-map restart - squad returns at full health." );
		}

		// Claimed. Clear the file and latch the door shut for this map load,
		// both before a single soldier is spawned - the moment one comes back
		// and starts following it rewrites the record, and nothing after this
		// point may treat that as something to restore.
		cf_soldier_spawner.ClearCarryover();
		cf_soldier_spawner.carryover_restored = true;
		cf_soldier_spawner.carryover_pending = pending;

		cf_soldier_spawner.carryover_placed_any = false;
	}

	if ( pending.len() == 0 )
	{
		cf_soldier_spawner.FinishCarryoverRestore();
		return;
	}

	if ( cf_soldier_spawner.carryover_report == null )
	{
		cf_soldier_spawner.carryover_report_id++;
		cf_soldier_spawner.carryover_report = {
			id = cf_soldier_spawner.carryover_report_id,
			total = pending.len(),
			soldiers = []
		};
	}

	// Same waits SpawnSavedWhenReady performs, for the same reasons: a spawn
	// needs a real survivor to stage against, and the previous round's
	// soldiers are removed through a deferred Kill, so they can still be
	// holding player slots in this very frame.
	local owner = cf_soldier_spawner.ResolveCarryoverOwner();
	if ( attemptsLeft > 0 )
	{
		// v1.5.11: wait for the survivor roster to stop changing before doing
		// anything at all. The engine restores transitioned teammates - which
		// includes a following soldier, a team-2 survivor - over several ticks
		// after arrival, and acting mid-rebuild is what produced the duplicate
		// (see AdoptCarriedFollower). Quiet also means adoption can actually
		// SEE the carried-over soldier; run any earlier and it does not exist
		// yet, and the restore would spawn a second one exactly as before.
		// v1.5.13: hide anything already recognisable before waiting again, so
		// the stock-survivor phase is not on screen for the whole settle.
		cf_soldier_spawner.ConcealCarriedFollowerCandidates( pending );

		// v1.6.10-exp8: the full wait is the first record's alone. Once one
		// soldier is down, the engine's roster rebuild is over by definition and
		// the only thing still re-stamping the clock is our own spawns. See
		// carryover_roster_settle_after_first.
		local settleNeeded = cf_soldier_spawner.carryover_placed_any
			? cf_soldier_spawner.carryover_roster_settle_after_first
			: cf_soldier_spawner.carryover_roster_settle;

		local rosterQuietFor = Time() - cf_soldier_spawner.carryover_roster_activity;
		if ( rosterQuietFor < settleNeeded )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: survivor roster still settling ("
				+ rosterQuietFor + "s quiet, needs " + settleNeeded
				+ "s) - waiting before restoring." );
			EntFire( "worldspawn", "RunScriptCode",
				"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + "," + chainToken + ")", 0.5 );
			return;
		}

	}

	// The record is NOT consumed until the spawn is actually accepted (v1.5.2).
	// It used to be removed first, which was harmless while the only refusals
	// were rare; now that a spawn is deliberately refused while the survivor
	// roster is still being built after a transition - the common case for the
	// very first restore pass - consuming first would silently lose a follower
	// on exactly the map change the feature exists for.
	local record = pending[0];

	// v1.5.11: adopt before spawning. If the engine already carried this
	// follower across, taking it over consumes the record without creating a
	// second body - and without needing a single player slot, which also means
	// it cannot be refused by the slot budget on a full server.
	//
	// v1.6.10-exp2: and before the owner/slot gate below, not after it, because
	// adoption needs neither. The gate used to run first and time out into the
	// no-owner drop, which on a versus chapter change threw away four records
	// while the four bodies they described were standing in the saferoom - see
	// the drop below.
	// Adoption also calls SetupSoldier, which releases spawn_busy. Never let
	// it run over another request's temporary survivor-character state.
	if ( cf_soldier_spawner.CarryoverSpawnIsBusy() )
	{
		cf_soldier_spawner.ContinueCarryoverRestore( chainToken );
		return;
	}

	if ( cf_soldier_spawner.AdoptCarryoverBatch( pending, owner ) > 0 )
	{
		if ( pending.len() > 0 )
			EntFire( "worldspawn", "RunScriptCode",
				"cf_soldier_spawner.ContinueCarryoverRestore(" + chainToken + ")", 0.05 );
		else
			cf_soldier_spawner.FinishCarryoverRestore();
		return;
	}

	if ( attemptsLeft > 0 )
	{
		if ( owner == null || cf_soldier_spawner.GetSpawnOwner() == null )
		{
			EntFire( "worldspawn", "RunScriptCode",
				"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + "," + chainToken + ")", 0.5 );
			return;
		}
	}

	// Reached only when there is nothing to adopt either - no body came across
	// and there is no human survivor to stage a fresh spawn against. Spawning
	// genuinely needs an owner (SpawnAtPosition places relative to one), so
	// there is nothing left to do with these records.
	if ( owner == null )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: no live human survivor to follow and"
			+ " nothing carried across to adopt - dropping " + pending.len() + " record(s)." );
		cf_soldier_spawner.FinishCarryoverRestore();
		return;
	}

	local accepted = cf_soldier_spawner.SpawnAtPosition(
		record.soldier_type,
		// v1.5.29: near the player, not at the crosshair - see
		// GetCarryoverSpawnOrigin.
		cf_soldier_spawner.GetCarryoverSpawnOrigin( owner ),
		owner.GetAngles(),
		owner,
		"manual",
		null, false, false, false,
		record.weapon,
		false, false,
		owner,
		( "display_name" in record ) ? record.display_name : null,
		( "health" in record ) ? record.health : null,
		( "laser" in record ) ? record.laser : false,
		cf_soldier_spawner.carryover_report );

	// Refused, not failed. The roster-not-built refusal is expected on the
	// first pass after a transition and clears itself within a second or two,
	// so wait and come back with the record still in hand rather than dropping
	// a follower. Bounded by the same attempt budget as every other wait here.
	if ( !accepted )
	{
		if ( attemptsLeft > 0 )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: spawn refused for a "
				+ record.soldier_type + " follower - keeping the record and retrying ("
				+ ( attemptsLeft - 1 ) + " attempt(s) left)." );
			EntFire( "worldspawn", "RunScriptCode",
				"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + "," + chainToken + ")", 0.5 );
			return;
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: out of attempts with "
			+ pending.len() + " follower(s) still unplaced - dropping them." );
		// v1.6.10-exp8: and say so. This is the failure the author reported as
		// "only 2 spawns" - it used to happen in complete silence, which is why
		// it read as random rather than as something giving up.
		cf_soldier_spawner.Print( pending.len() + " soldier(s) could not be brought back - no free player slot."
			+ " Use !cfslots to see what is using them." );
		cf_soldier_spawner.FinishCarryoverRestore();
		return;
	}

	pending.remove( 0 );
	cf_soldier_spawner.carryover_placed_any = true;

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: respawned a " + record.soldier_type
		+ " follower on " + Director.GetMapName() + " at "
		+ ( ( ( "health" in record ) && record.health != null ) ? record.health + " HP" : "full health" )
		+ ", " + pending.len() + " left to place." );

	if ( pending.len() > 0 )
	{
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.ContinueCarryoverRestore(" + chainToken + ")", 0.05 );
	}
	else
	{
		cf_soldier_spawner.FinishCarryoverRestore();
	}
}
