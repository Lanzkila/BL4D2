//-----------------------------------------------------
// Finale Soldiers - voice
//-----------------------------------------------------
// Everything about how a soldier sounds: direct positional custom WAV
// playback, suppression of the native survivor scene/pickup/fall lines that
// would otherwise speak over them, per-soldier voice state and idle
// scheduling, and the non-player fall-mute thinker.
//
// Reads voice_* tuning and the voice_files table from the controller. The
// controller precaches every WAV in voice_files during its init tail, so no
// playback here ever triggers a late precache.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

// CancelCurrentScene does not reliably terminate a pickup response once
// Source has instantiated it. Resolve only scripted scenes whose m_hOwner
// is this validated soldier, then send their Cancel input so Source runs
// CancelPlayback and clears the active speech event. Direct soldier WAVs
// use ambient_generic and can never match this scan.
//
// This covers speech that Source routes through the scene system. It does
// NOT cover the native fall scream - see StopNativeSoldierFallSounds, which
// exists precisely because that one never creates a scene at all.
cf_soldier_spawner.StopNativeSoldierScenes <- function( player )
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
}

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
cf_soldier_spawner.StopNativeSoldierFallSounds <- function( soldier, scope, now )
{
	if ( !cf_soldier_spawner.native_fall_stop_supported )
		return false;
	if ( ( "cf_soldier_fall_mute_next" in scope ) && now < scope["cf_soldier_fall_mute_next"] )
		return false;

	// Both "there is nothing to mute" tests live here rather than at the call
	// sites. They were duplicated in FallMuteThink and CFSoldierGuardThink, and
	// the guard think copy was missed when the settle test was added - which
	// left exactly one sweep per spawn still firing. One decision point, both
	// callers covered.
	//
	// 1. Frozen solid at post. MakeStationary only applies MOVETYPE_NONE once
	//    the soldier is already resting on the floor, and the engine stops
	//    refreshing FL_ONGROUND under it, so a perfectly stationary soldier
	//    otherwise reads as airborne on most ticks. Nothing can fall further
	//    under MOVETYPE_NONE.
	if ( NetProps.GetPropInt( soldier, "m_MoveType" ) == 0 )
		return false;

	// 1b. Dead. A corpse cannot emit a fall scream, and it reads as permanently
	//     airborne - no FL_ONGROUND, movetype not frozen - so without this it
	//     is swept every fall_mute_interval for as long as it stays in
	//     spawned[]. Live-reported 2026-07-30: the spam starts the moment a
	//     soldier dies and only stops on !cfremove, which is what clears the
	//     array. RecordDeadSoldier is what normally drops a dead soldier from
	//     spawned[], but it returns early for a soldier that is not currently
	//     cf_soldier_mortal - and mortal is cleared while distance-suspended -
	//     so an immortal or suspended soldier's corpse lingers there. Guarding
	//     here fixes the sweep regardless of how the corpse got left behind.
	if ( soldier.IsDead() || soldier.IsDying() )
		return false;

	// 2. Still settling from the spawn placement. A soldier is placed
	//    floor_offset units above ground and gravity drops it - airborne by
	//    FL_ONGROUND, far too slow and brief for the engine to emit a scream.
	//    The speed escape hatch keeps a spawn aimed off a ledge covered, since
	//    that really does fall before ever touching down.
	if ( !( ( "cf_soldier_fall_mute_settled" in scope ) && scope["cf_soldier_fall_mute_settled"] )
		&& NetProps.GetPropVector( soldier, "m_vecAbsVelocity" ).z
			> -cf_soldier_spawner.fall_mute_min_fall_speed )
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

	// The state that led here, so a log can be read back to find out WHY a
	// sweep fired instead of having to guess. Every sweep costs 37 engine calls
	// and, on a survivor set that does not precache the whole fall bank, 17
	// "SV_StartSound ... not precached" lines - so any sweep that was not a
	// real fall is worth finding. Only built when debug logging is on.
	if ( cf_soldier_spawner.debug_enabled )
	{
		local flags = NetProps.GetPropInt( soldier, "m_fFlags" );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][FALLDEBUG] swept "
			+ cf_soldier_spawner.native_fall_sounds.len() + " native fall sounds on entIndex="
			+ soldier.GetEntityIndex()
			+ " onGround=" + ( ( flags & 1 ) != 0 )
			+ " movetype=" + NetProps.GetPropInt( soldier, "m_MoveType" )
			+ " vz=" + NetProps.GetPropVector( soldier, "m_vecAbsVelocity" ).z
			+ " incap=" + soldier.IsIncapacitated()
			+ " hanging=" + soldier.IsHangingFromLedge()
			+ " dying=" + soldier.IsDying()
			+ " settled=" + ( ( "cf_soldier_fall_mute_settled" in scope )
				&& scope["cf_soldier_fall_mute_settled"] )
			+ " atPost=" + ( ( "cf_soldier_hold_origin" in scope )
				? ( soldier.GetOrigin() - scope["cf_soldier_hold_origin"] ).Length().tointeger()
				: -1 ) );
	}
	return true;
}

// Keep voice handling soldier-scoped. These entities are real survivor
// bots underneath their models, so muting globally would also silence the
// actual survivor cast.
cf_soldier_spawner.MaintainSoldierVoiceState <- function( player )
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
}

// Pickup concepts can start between guard-think ticks. Cancel immediately
// on the pickup event, then twice more across the short response-start
// window. Each retry resolves the userid again and revalidates the
// cf_soldier_bot scope marker, so normal survivors are never touched.
cf_soldier_spawner.CancelNativeSoldierSceneByUserId <- function( userid )
{
	local player = GetPlayerFromUserID( userid );
	cf_soldier_spawner.MaintainSoldierVoiceState( player );
}

cf_soldier_spawner.SuppressNativeSoldierPickupVoice <- function( userid )
{
	cf_soldier_spawner.CancelNativeSoldierSceneByUserId( userid );
	EntFire( "worldspawn", "RunScriptCode",
		"cf_soldier_spawner.CancelNativeSoldierSceneByUserId(" + userid + ")", 0.05 );
	EntFire( "worldspawn", "RunScriptCode",
		"cf_soldier_spawner.CancelNativeSoldierSceneByUserId(" + userid + ")", 0.20 );
}

cf_soldier_spawner.IsDirectSoldierVoiceEnabled <- function()
{
	return cf_soldier_spawner.voice_mode == "direct"
		&& ( "SpawnEntityFromTable" in getroottable() );
}

cf_soldier_spawner.ScheduleNextSoldierIdle <- function( scope, now = null )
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
}

cf_soldier_spawner.StopDirectSoldierVoice <- function( soldier, scope )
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
}

cf_soldier_spawner.InitializeSoldierVoiceState <- function( soldier, scope )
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
}

// Plays a raw positional WAV from the soldier entity.
//
// Two independent gates, deliberately kept separate:
//
//   priority   - per-soldier. Lets a pain/death/revive/acknowledgement line
//                replace that SAME soldier's currently-playing line.
//   squad lock - cross-soldier. voice_global_ready/_owner allow only one
//                soldier in the squad to speak at a time, so ambient chatter
//                from six soldiers doesn't pile up.
//
// Categories listed in voice_squad_lock_exempt skip the squad lock entirely
// and never claim it - see that field for why follow/hold need it. They still
// honor `priority` against their own soldier, which is what makes re-pressing
// E cut the previous acknowledgement on that same soldier.
cf_soldier_spawner.PlaySoldierVoice <- function( soldier, category, priority = false )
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
	local squadLockExempt = category in cf_soldier_spawner.voice_squad_lock_exempt;
	if ( !squadLockExempt
		&& now < cf_soldier_spawner.voice_global_ready && !( priority && ownsGlobalLine ) )
		return false;
	if ( ( "cf_soldier_voice_busy_until" in scope )
		&& now < scope["cf_soldier_voice_busy_until"] && !priority )
		return false;

	if ( priority )
		cf_soldier_spawner.StopDirectSoldierVoice( soldier, scope );

	// An exempt line that just cut this soldier's own ordinary line has to
	// hand the squad lock back. Without this, the lock would stay held for
	// the remaining duration of a line that is no longer audible, silencing
	// the rest of the squad on behalf of nothing - which is the very
	// cross-soldier dependency the exemption exists to remove.
	if ( squadLockExempt && priority && ownsGlobalLine )
	{
		cf_soldier_spawner.voice_global_ready = now;
		cf_soldier_spawner.voice_global_owner = -1;
	}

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
	// cf_soldier_voice_busy_until above is still set for an exempt line, so
	// the soldier's own non-priority chatter stays out of its way. Only the
	// SQUAD-wide claim is skipped.
	if ( !squadLockExempt )
	{
		cf_soldier_spawner.voice_global_owner = entityIndex;
		cf_soldier_spawner.voice_global_ready = now + entry.duration
			+ cf_soldier_spawner.voice_squad_gap;
	}
	DoEntFire( "!self", "PlaySound", "", 0, null, ambient );
	DoEntFire( "!self", "Kill", "", entry.duration + 0.2, null, ambient );
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][VOICEDEBUG] " + category
		+ " -> " + entry.file + " on entIndex=" + entityIndex );
	return true;
}

cf_soldier_spawner.UpdateSoldierVoiceThink <- function( soldier, scope, now, atPost, isPinned, hazardThreat )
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
}

// Polls every tracked soldier for FL_ONGROUND at 0.05s and sweeps the
// native fall sounds off any that are airborne. Exists purely to beat the
// scream to the punch - see the fall_mute_thinker field comment for why the
// soldier's own guard think is too slow for this one job. Everything else
// about a fall (the custom line, the height gate) stays in the guard think.
cf_soldier_spawner.FallMuteThink <- function()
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

		// Whether an airborne soldier is worth sweeping at all is
		// StopNativeSoldierFallSounds' decision, so both call sites agree - see
		// the two guards at the top of it. What this loop decides is the
		// bookkeeping, and for that a soldier frozen solid at post must count
		// as grounded: otherwise cf_soldier_airborne_since gets stamped the
		// moment it freezes and never cleared, and the next REAL fall would
		// then compute bursting = false and be throttled to fall_mute_interval
		// instead of sweeping every tick - which is precisely the latency the
		// 0.05s thinker exists to avoid. The movetype test therefore appears
		// both here and in the sweep, for two different reasons.
		if ( ( NetProps.GetPropInt( soldier, "m_fFlags" ) & 1 ) != 0
			|| NetProps.GetPropInt( soldier, "m_MoveType" ) == 0 )
		{
			// Grounded - clear the burst stamp so the next fall gets its
			// own full-rate window instead of inheriting a stale one.
			if ( ( "cf_soldier_airborne_since" in scope )
				&& scope["cf_soldier_airborne_since"] > 0.0 )
				scope.rawset( "cf_soldier_airborne_since", 0.0 );
			// First time this soldier is seen resting on the floor since it
			// spawned. Before this it is still settling into place and cannot
			// have built up enough fall speed to scream.
			scope.rawset( "cf_soldier_fall_mute_settled", true );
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
}

cf_soldier_spawner.EnsureFallMuteThinker <- function()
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
}
