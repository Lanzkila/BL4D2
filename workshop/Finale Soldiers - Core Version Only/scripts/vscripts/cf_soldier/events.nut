//-----------------------------------------------------
// Finale Soldiers - events
//-----------------------------------------------------
// The engine entry layer: all 20 OnGameEvent_* handlers, kept in one table
// because this is the one place the game calls INTO the addon rather than the
// addon calling out.
//
// The controller init tail runs
//   __CollectEventCallbacks( ::cf_soldier_spawner.events, "OnGameEvent_", ... )
// which requires this file to have been included first. That is the only hard
// ordering constraint in the whole module split, and it fails loudly ("the
// index \x27events\x27 does not exist") rather than silently - see plan §7 and R5.
//
// Handlers stay thin on purpose: each one validates the event, confirms the
// entity is one of ours via IsSpawnedSoldier, and delegates. The behavior
// lives in the module that owns it, not here.
//
// Attaches to the cf_soldier_spawner root-table object; include order among
// the modules themselves does not matter (see docs/REFACTOR_MODULE_PLAN.md).

cf_soldier_spawner.events <-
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
		if ( damage > 0 )
			scope.rawset( "cf_soldier_heal_at", now + cf_soldier_spawner.mortal_post_heal_delay );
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
			cf_soldier_spawner.BeginHumanBillDeath( params["userid"] );
		}
	},

	function OnGameEvent_defibrillator_begin( params )
	{
		// The semantic event gives us the exact corpse the native trace chose,
		// which is more precise than the fallback thinker's aim scan. Route its
		// saved display name before the progress bar is shown. When the native
		// character-8 lookup reports the live representative instead of the
		// corpse (the bug this build fixes), `subject` is NOT in dead_soldiers.
		// Leave the fallback thinker's active alias alone in that case; its next
		// tick clears the alias when no recorded corpse is being aimed at.
		local targetKey = ( "subject" in params ) ? params["subject"].tostring() : null;
		if ( targetKey != null && ( targetKey in cf_soldier_spawner.dead_soldiers ) )
			cf_soldier_spawner.UpdateDefibHudNames( targetKey );
	},

	function OnGameEvent_defibrillator_interrupted( params )
	{
		cf_soldier_spawner.UpdateDefibHudNames( null );
	},

	function OnGameEvent_defibrillator_used_fail( params )
	{
		cf_soldier_spawner.UpdateDefibHudNames( null );
	},

	function OnGameEvent_defibrillator_used( params )
	{
		if ( !( "subject" in params ) )
			return;

		local subject = params["subject"];
		local subjectKey = subject.tostring();
		cf_soldier_spawner.UpdateDefibHudNames( null );
		cf_soldier_spawner.FinishHumanBillDefib( subject );
		if ( subjectKey in cf_soldier_spawner.dead_soldiers )
		{
			cf_soldier_spawner.dead_soldiers[ subjectKey ].rawset( "native_defib_started", true );
			// v1.5.5: `userid` on this event is whoever USED the paddles, as
			// distinct from `subject`, who was revived. Passed through as the
			// fallback follow owner for a soldier whose original owner is no
			// longer around - see ResumeFollowAfterRevival.
			local reviverUserid = ( "userid" in params ) ? params["userid"] : -1;
			EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.RestoreDefibrillatedSoldier(" + subject + ", 0, " + reviverUserid + ")", 0.1 );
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
		// v1.5.11: every survivor spawn - ours, the engine's, a teammate the
		// transition is still restoring - stamps the roster as active. The
		// carryover restore waits for this to go quiet before it does anything,
		// so it can no longer fire into the middle of the engine rebuilding the
		// team. Deliberately BEFORE the allow_npc_spawn gate below: the spawns
		// that matter most here are the ones the addon did not ask for.
		if ( "userid" in params )
		{
			local rosterPlayer = GetPlayerFromUserID( params["userid"] );
			if ( rosterPlayer != null && rosterPlayer.IsValid() && rosterPlayer.IsSurvivor() )
				cf_soldier_spawner.carryover_roster_activity = Time();
			cf_soldier_spawner.FinishHumanBillDefib( params["userid"] );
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
		{
			// Live-confirmed 2026-07-29 (The Last Stand finale, console.log):
			// this used to be a bare `return`, which silently ABANDONED a bot
			// the engine had already created for our own request. The
			// RestorePreSpawnPlayer call above has already proven this entity
			// is not one of the pre-spawn survivors, so nothing else owns it -
			// yet it was never tagged, tracked, concealed or removed. It kept a
			// real player slot for the rest of the session and survived every
			// later round restart. Three stacked up that way (6 -> 7 -> 8 slots
			// in use) until spawns genuinely had no slot left, while !cfremove
			// correctly reported "Removed 0" because nothing was ever
			// registered - and ExpireSpawn then blamed maxplayers, which was
			// true of the count but not of the cause.
			//
			// Hand it to the deferred discard check instead of dropping it. The
			// character read here cannot be trusted to be final either (the same
			// log shows one entity reading character 6 at this event and 5 a
			// fifth of a second later), which is the other reason that check
			// waits before acting.
			if ( IsPlayerABot( player ) && !cf_soldier_spawner.IsSpawnedSoldier( player ) )
			{
				local mismatchKey = spawnData.id.tostring() + ":" + player.GetEntityIndex();
				if ( !( mismatchKey in cf_soldier_spawner.mismatched_spawn_bots ) )
				{
					cf_soldier_spawner.mismatched_spawn_bots[ mismatchKey ] <- true;
					// v1.5.8: 0.25s -> 0.5s. The character read at this event is
					// not final (the note above records one entity reading 6 here
					// and 5 a fifth of a second later), and the 2026-08-08 capture
					// shows the engine taking three separate attempts to answer a
					// single request - characters 0, then 2, then 4. The discard
					// decision is only as good as how settled the entity is when
					// it runs, so give it longer to settle. Nothing is left
					// dangling by the wait: DiscardMismatchedSpawnBot now acts on
					// the entity whether or not the request is still pending.
					EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.DiscardMismatchedSpawnBot("
						+ spawnData.id + "," + params["userid"] + "," + player.GetEntityIndex() + ")", 0.5 );
				}
			}

			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] player_spawn: spawn id=" + spawnData.id
				+ " expected character " + expectedCharacter + " but the new entity reported " + character
				+ " (userid=" + params["userid"] + ", entIndex=" + player.GetEntityIndex()
				+ ", isBot=" + IsPlayerABot( player ) + ")." );
			return;
		}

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
		// v1.7.0-exp4: the native event is proof, unlike a +use that the map may
		// have refused - clearing the provisional flag makes this latch permanent
		// so HandleProgressionUseEvent can never withdraw it.
		cf_soldier_spawner.progression_finale_started_by_use = false;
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
		// The escape is committed. Close every asynchronous reinforcement entry
		// before the cinematic/transition can carry a late survivor request.
		cf_soldier_spawner.round_active = false;
		cf_soldier_spawner.CancelPendingHelpRequests();
		cf_soldier_spawner.progression_bypass_until = 0.0;
		// v1.7.1: latched here rather than read from cf_autospawn, so movement.nut
		// does not have to reach across modules for it.
		cf_soldier_spawner.progression_vehicle_leaving = true;
	},

	function OnGameEvent_finale_win( params )
	{
		cf_soldier_spawner.round_active = false;
		cf_soldier_spawner.CancelPendingHelpRequests();
	},

	function OnGameEvent_map_transition( params )
	{
		cf_soldier_spawner.round_active = false;
		cf_soldier_spawner.CancelPendingHelpRequests();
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

		// !cfslots / !cfreserve carry a numeric argument, so they are matched
		// on their first word instead of by the exact-string switch below.
		if ( cf_soldier_spawner.IsSlotBudgetChatCommand( text ) )
		{
			if ( cf_soldier_spawner.HasCommandAccess( owner ) )
				cf_soldier_spawner.HandleSlotChatCommand( text );
			return;
		}

		// "<name> go" carries no !cf prefix at all - you address a soldier by
		// the name on its own nameplate - so it is matched against the live
		// roster instead of the exact-string switch below. IsSoldierGoChatCommand
		// only answers true when the words before "go" really do name a soldier
		// that exists right now, so ordinary chat ending in "go" falls through.
		if ( cf_soldier_spawner.IsSoldierGoChatCommand( text ) )
		{
			if ( cf_soldier_spawner.HasCommandAccess( owner ) )
				cf_soldier_spawner.HandleSoldierGoCommand( owner, text );
			return;
		}

		// "all defend" / "all defend 500" - matched on the live roster for the
		// same reason "<name> go" is, and carrying its radius as an argument
		// the exact-string switch could not spell either way.
		if ( cf_soldier_spawner.IsSoldierDefendChatCommand( text ) )
		{
			if ( cf_soldier_spawner.HasCommandAccess( owner ) )
				cf_soldier_spawner.HandleSoldierDefendCommand( owner, text );
			return;
		}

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
		// v1.5.26: report-only. The `kill` and `team` forms were removed after
		// both were tested deliberately and both crashed the game - see
		// ReclaimRetiredBodies for the full result.
		case "!cfreclaim":
		case "/cfreclaim":
			cf_soldier_spawner.ReclaimRetiredBodies( owner );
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
		case "!cfdebugglow":
		case "/cfdebugglow":
			cf_soldier_spawner.DebugGlowState( owner );
			break;
		case "!cfdebugwitch":
		case "/cfdebugwitch":
			cf_soldier_spawner.DebugWitchState( owner );
			break;
		case "!cffollowstop":
		case "/cffollowstop":
			cf_soldier_spawner.HandleFollowStopCommand( owner );
			break;
		case "!cforderall":
		case "/cforderall":
			cf_soldier_spawner.ToggleOrderAllMode();
			break;
		case "!cfnorevive":
		case "/cfnorevive":
			cf_soldier_spawner.ToggleNoReviveMode();
			break;
		case "help!":
			cf_soldier_spawner.HandleHelpCommand( owner );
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
	// Fires only for a survivor who actually carried over from the previous
	// map, never on a fresh load - which is precisely what tells a campaign
	// progression apart from someone loading a map directly. Without this
	// gate, a squad saved on c8m2_subway came back after manually loading
	// c8m1_apartment, because the restore only knew the map name had changed
	// (live-reported 2026-08-04).
	//
	// Fires once per transitioning player, so this can run several times on a
	// multiplayer server; RestoreCarriedFollowers is idempotent - it claims
	// and clears the stored record on the first pass.
	function OnGameEvent_player_transitioned( params )
	{
		// v1.5.13: stamped so the conceal log can report how early a carried
		// follower became recognisable relative to arriving - the number that
		// says whether hiding the conversion is actually worth anything.
		if ( cf_soldier_spawner.carryover_transition_time <= 0.0 )
			cf_soldier_spawner.carryover_transition_time = Time();

		if ( !cf_soldier_spawner.carryover_transitioned )
		{
			cf_soldier_spawner.carryover_transitioned = true;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] carryover: player_transitioned into "
				+ Director.GetMapName() + " - a genuine campaign progression." );
		}
		cf_soldier_spawner.RestoreCarriedFollowers();
	}

	function OnGameEvent_round_end( params )
	{
		// v1.6.10: FIRST, before any of the bookkeeping below. In versus this is
		// the instant the engine starts moving every survivor-team player to
		// SPECTATOR for the scoreboard, and our soldiers are survivor-team
		// players. Everything the addon does to a soldier per tick - the team
		// re-assert above all - has to stop here, or it spends the whole
		// scoreboard writing m_iTeamNum against the engine on bodies the engine
		// is carrying into the next round. See round_active.
		cf_soldier_spawner.round_active = false;
		cf_soldier_spawner.CancelPendingHelpRequests();

		// Belt and braces only. The cross-map record is kept current by
		// RefreshCarryoverRecord on every follow change, precisely because
		// this event was live-proven NOT to fire on a co-op map transition
		// (c1m2_streets -> c1m3_mall, three followers, zero round_end lines in
		// the log). Refreshing again here is harmless and idempotent - it
		// runs before the resets below, while soldiers are still standing.
		cf_soldier_spawner.RefreshCarryoverRecord();

		// v1.6.10-exp4: and immediately after the record is safe, take the whole
		// squad off the survivor team while it is still LIVE. Three builds have
		// now crashed on a versus round restart, the last of them while doing
		// nothing to the benched bodies at all, which says the problem is a
		// survivor-team soldier existing across the restart rather than anything
		// done to it afterwards. See RetireSquadAtRoundEnd.
		cf_soldier_spawner.RetireSquadAtRoundEnd();

		cf_soldier_spawner.ResetProgressionBypass();
		cf_soldier_spawner.ResetSpawnState();
		// Genuine round boundary - safe to let character 4 be re-evaluated
		// for the new round.
		cf_soldier_spawner.character4_freed = false;
		cf_soldier_spawner.character4_expected_holder = null;
		cf_soldier_spawner.character4_human_vacated_userid = null;
		cf_soldier_spawner.character4_classic_vacated = false;
		cf_soldier_spawner.dead_soldiers = {};
		cf_soldier_spawner.human_bill_defib_records = {};
		// v1.5.13: REVEAL, then clear - never clear alone. RevealCarriedFollower
		// keys off this table, so emptying it first would make every pending
		// reveal a no-op and strand an invisible, solid survivor, which is the
		// one outcome this path exists to avoid. Keys are collected before
		// iterating because revealing deletes from the table it walks.
		local concealedUserids = [];
		foreach ( concealedKey, ignored in cf_soldier_spawner.carryover_concealed )
			concealedUserids.append( concealedKey.tointeger() );
		foreach ( concealedUserid in concealedUserids )
			cf_soldier_spawner.RevealCarriedFollower( concealedUserid, true );
		cf_soldier_spawner.carryover_concealed = {};
		cf_soldier_spawner.carryover_transition_time = 0.0;
		cf_soldier_spawner.defib_fallback_holds = {};
		cf_soldier_spawner.pending_manual_defibs = {};
		cf_soldier_spawner.voice_global_ready = 0.0;
		cf_soldier_spawner.voice_global_owner = -1;
	}
}
