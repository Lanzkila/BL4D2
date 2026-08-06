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

	if ( !stillPending )
		return;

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
	local mismatchCharacter = NetProps.GetPropInt( player, "m_survivorCharacter" );
	if ( mismatchCharacter >= 0 && mismatchCharacter <= 3 )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] DiscardMismatchedSpawnBot: spawn id=" + spawnId
			+ " matched a bot on survivor character " + mismatchCharacter + " (userid=" + userid
			+ ", entIndex=" + entIndex + ") - that is one of the map's own survivors, not our leak."
			+ " Left alone; rolling the request back only." );
		cf_soldier_spawner.RollbackSpawn( spawnId, "Soldier not created - the game was still placing its own survivors."
			+ " Try again in a moment." );
		return;
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] DiscardMismatchedSpawnBot: spawn id=" + spawnId
		+ " left an untracked bot behind (userid=" + userid + ", entIndex=" + entIndex + ", character="
		+ NetProps.GetPropInt( player, "m_survivorCharacter" ) + ") - removing it and rolling the request back"
		+ " so it cannot hold a player slot for the rest of the session." );

	cf_soldier_spawner.CleanupSoldier( player );
	cf_soldier_spawner.RollbackSpawn( spawnId, "Soldier not created - the engine placed the new bot on the wrong"
		+ " survivor character slot, so it was removed instead of being left standing. Try again in a moment." );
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
	local initialTeam = isMortal ? 2 : 4;
	NetProps.SetPropInt( player, "m_iTeamNum", initialTeam );
	NetProps.SetPropInt( player, "m_iInitialTeamNum", initialTeam );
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
		cf_soldier_spawner.ToggleSoldierFollow( player, spawnData.followOwner );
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
cf_soldier_spawner.SpawnAtPosition <- function( soldierType, origin, angles, owner = null, source = "manual", postOrigin = null, crouch = false, patientWalkIn = false, deferThink = false, forcedWeapon = null, suppressSpawnVoice = false, bypassSlotBudget = false, followOwner = null, forcedDisplayName = null, forcedHealth = null )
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
		health = forcedHealth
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

cf_soldier_spawner.CleanupSoldier <- function( soldier )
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

// !cfremove: only clears manually spawned soldiers (!cfrifle/!cfsniper/!cfmg/!cfshotgun).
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

		cf_soldier_spawner.CleanupSoldier( soldier );
		cf_soldier_spawner.spawned.remove( i );
		removedCount++;
	}

	cf_soldier_spawner.ResetSpawnState();
	cf_soldier_spawner.Print( "Removed " + removedCount + " manually spawned soldier(s)." );
}

// Removes every currently-spawned soldier matching sourceFilter, regardless
// of position. Used by FinaleSpawn to sweep its whole squad away as a group
// once the rescue vehicle leaves.
cf_soldier_spawner.RemoveAllBySource <- function( sourceFilter )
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

		// Fields are ";" separated, NOT space: a display name is "Sgt. Miller"
		// and splitting those on space would lose half of it.
		parts.append( soldierType + ";" + weapon + ";" + displayName + ";" + health );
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
			health = health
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
cf_soldier_spawner.RestoreCarriedFollowers <- function( attemptsLeft = 20 )
{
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
					"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + ")", 0.5 );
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
					"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + ")", 0.5 );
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
	}

	if ( pending.len() == 0 )
	{
		cf_soldier_spawner.carryover_pending = null;
		return;
	}

	// Same waits SpawnSavedWhenReady performs, for the same reasons: a spawn
	// needs a real survivor to stage against, and the previous round's
	// soldiers are removed through a deferred Kill, so they can still be
	// holding player slots in this very frame.
	local owner = cf_soldier_spawner.ResolveCarryoverOwner();
	if ( attemptsLeft > 0 )
	{
		if ( owner == null || cf_soldier_spawner.GetSpawnOwner() == null
			|| cf_soldier_spawner.CountPendingSoldierOrphans() > 0
			|| cf_soldier_spawner.spawn_busy )
		{
			EntFire( "worldspawn", "RunScriptCode",
				"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + ")", 0.5 );
			return;
		}
	}

	if ( owner == null )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: no live human survivor to follow - dropping "
			+ pending.len() + " record(s)." );
		cf_soldier_spawner.carryover_pending = null;
		return;
	}

	// The record is NOT consumed until the spawn is actually accepted (v1.5.2).
	// It used to be removed first, which was harmless while the only refusals
	// were rare; now that a spawn is deliberately refused while the survivor
	// roster is still being built after a transition - the common case for the
	// very first restore pass - consuming first would silently lose a follower
	// on exactly the map change the feature exists for.
	local record = pending[0];

	local accepted = cf_soldier_spawner.SpawnAtPosition(
		record.soldier_type,
		cf_soldier_spawner.GetForwardSpawnOrigin( owner ),
		owner.GetAngles(),
		owner,
		"manual",
		null, false, false, false,
		record.weapon,
		false, false,
		owner,
		( "display_name" in record ) ? record.display_name : null,
		( "health" in record ) ? record.health : null );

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
				"cf_soldier_spawner.RestoreCarriedFollowers(" + ( attemptsLeft - 1 ) + ")", 0.5 );
			return;
		}

		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: out of attempts with "
			+ pending.len() + " follower(s) still unplaced - dropping them." );
		cf_soldier_spawner.carryover_pending = null;
		return;
	}

	pending.remove( 0 );

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: respawned a " + record.soldier_type
		+ " follower on " + Director.GetMapName() + " at "
		+ ( ( ( "health" in record ) && record.health != null ) ? record.health + " HP" : "full health" )
		+ ", " + pending.len() + " left to place." );

	if ( pending.len() > 0 )
	{
		EntFire( "worldspawn", "RunScriptCode",
			"cf_soldier_spawner.RestoreCarriedFollowers(" + attemptsLeft + ")", 0.6 );
	}
	else
	{
		cf_soldier_spawner.carryover_pending = null;
	}
}
