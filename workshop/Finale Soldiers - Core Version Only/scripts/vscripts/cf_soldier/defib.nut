//-----------------------------------------------------
// Finale Soldiers - defib
//-----------------------------------------------------
// Bringing a dead soldier back. Two paths, because the engine only handles
// one of them reliably:
//
//   native      defibrillator_used fires -> RestoreDefibrillatedSoldier
//               rebuilds the soldier identity onto the resurrected survivor
//   fallback    extra survivor bodies can fail the engine own target lookup
//               before that event ever fires, so DefibFallbackThink watches
//               for a real defibrillator primary-attack aimed at a recorded
//               body and drives the spawn pipeline directly
//
// A mortal soldier is a normal team-2 survivor while alive, so the engine
// rebuilds it with stock presentation after a defib. RecordDeadSoldier keeps
// the soldier identity OUTSIDE the entity script scope while it is dead,
// keyed by the userid that both player_death and defibrillator_used.subject
// carry - that is what survives the native resurrection reset.
//
// Top consumer in the addon: touches nine of the ten modules (plan §6).
// Reads dead_soldiers, pending_manual_defibs, defib_fallback_* from the
// controller.
//
// Attaches to the cf_soldier_spawner root-table object; include order does
// not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Capture everything the native defibrillator path does not preserve. The
// hold transform is the soldier's assigned post, not its death/corpse
// location, so a revived soldier returns to the same mark even if it was
// killed while displaced by a pin or knockback.
// The installed server's rescue candidate predicates accept only team 2.
// Keep the dead body on team 4: no respawn, removal, teleport, character swap,
// or spectator transition. The recorded-body defib fallback is team-independent.
// Recheck the exact entity because delayed work must never touch a replacement
// player or a human who has taken over the slot.
cf_soldier_spawner.ExcludeDeadSoldierFromRescue <- function( soldier )
{
	if ( !cf_soldier_spawner.round_active || soldier == null || !soldier.IsValid()
		|| !IsPlayerABot( soldier ) || !( soldier.IsDead() || soldier.IsDying() ) )
		return;
	local key = soldier.GetPlayerUserId().tostring();
	if ( !( key in cf_soldier_spawner.dead_soldiers ) )
		return;
	local saved = cf_soldier_spawner.dead_soldiers[ key ];
	if ( !( "entity" in saved ) || saved.entity != soldier )
		return;
	if ( NetProps.GetPropInt( soldier, "m_iTeamNum" ) != 4 )
		NetProps.SetPropInt( soldier, "m_iTeamNum", 4 );
	if ( NetProps.GetPropInt( soldier, "m_iInitialTeamNum" ) != 4 )
		NetProps.SetPropInt( soldier, "m_iInitialTeamNum", 4 );
}

cf_soldier_spawner.RecordDeadSoldier <- function( userid )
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
		entity = soldier,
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
		// Same persistence reasoning as display_name and weapon above: the
		// originally assigned post must survive a death/revival cycle, or a
		// revived AutoSpawn soldier loses the association with its !cfmark
		// point and !cfmarkremove can no longer find it (see
		// RemoveNearestSoldierAt). Distinct from `origin` directly above,
		// which is the CURRENT post and may have been re-parked by a follow.
		spawn_post = ( "cf_soldier_spawn_post" in scope ) ? scope["cf_soldier_spawn_post"]
			: ( ( "cf_soldier_hold_origin" in scope ) ? scope["cf_soldier_hold_origin"] : soldier.GetOrigin() ),
		angles = ( "cf_soldier_hold_angles" in scope ) ? scope["cf_soldier_hold_angles"] : soldier.GetAngles(),
		death_origin = soldier.GetOrigin(),
		// v1.2.8: same persistence pattern as display_name above - a
		// revived soldier must keep the SAME weapon it originally
		// rolled, not re-roll on every revival.
		weapon = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : cf_soldier_spawner.PickWeaponForType( soldierType, cf_soldier_spawner.soldier_configs[ soldierType ] ),
		// v1.5.5: a soldier that died mid-follow resumes following the same
		// player once revived - see ResumeFollowAfterRevival. Both slots are
		// still intact on the scope at death (nothing in the death path
		// clears them), and both revival paths clear them again before
		// re-applying, so these are the only surviving copy of the
		// soldier's follow intent while it is dead.
		was_following = ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"],
		follow_owner = ( "cf_soldier_follow_owner" in scope ) ? scope["cf_soldier_follow_owner"] : -1,
		// v1.5.15: adoption survives death. ReviveByDefib may replace the
		// entity scope outright, and an adopted soldier that came back without
		// this flag would be killable again by !cfremove - which crashes the
		// game, because the engine owns that body. Kept out here with the rest
		// of the identity for exactly the same reason everything else is.
		adopted = ( "cf_soldier_adopted" in scope ) && scope["cf_soldier_adopted"],
		adopted_previous_model = ( "cf_soldier_adopted_previous_model" in scope )
			? scope["cf_soldier_adopted_previous_model"] : null,
		adopted_previous_character = ( "cf_soldier_adopted_previous_character" in scope )
			? scope["cf_soldier_adopted_previous_character"] : null,
		// v2.3.3-exp1: an earned laser sight survives death the way the name,
		// the weapon and the post already do. ReviveByDefib may replace the
		// entity scope outright, so the flag cannot be left to survive on its
		// own - it is restored explicitly with the rest of the identity.
		has_laser = ( "cf_soldier_has_laser" in scope ) && scope["cf_soldier_has_laser"]
	};

	// Confirmed live 2026-07-22: this DOES control the native "Your
	// Target: X" prompt shown while aiming a defibrillator at this
	// corpse. Kept generic ("Soldier") here specifically for the aim
	// prompt only - saved.display_name above still independently tracks
	// the real type-specific name (Rifleman/Marksman/Machinegunner) for
	// everything else (chat messages, the revived replacement's actual
	// name), so this does not affect that.
	// A defib HUD alias can be active for one frame when the death event
	// arrives (the native character-8 lookup and the fallback thinker run on
	// different event/think boundaries). Do not let that temporary alias become
	// the dead soldier's saved display identity or get restored onto its corpse.
	if ( "cf_soldier_defib_hud_original_name" in scope )
		delete scope[ "cf_soldier_defib_hud_original_name" ];
	if ( "cf_soldier_defib_hud_name" in scope )
		delete scope[ "cf_soldier_defib_hud_name" ];
	SetFakeClientConVarValue( soldier, "name", "Soldier" );
	scope.rawset( "cf_soldier_defib_hud_name", "Soldier" );

	// A dead player entity must not keep running the stationary guard. Apart
	// from doing pointless work, that think can move/re-team the backing
	// entity while the corpse and native death-model state are settling.
	AddThinkToEnt( soldier, null );
	cf_soldier_spawner.EnsureDefibFallbackThinker();

	cf_soldier_spawner.ExcludeDeadSoldierFromRescue( soldier );
	// Retain the corpse record for this chapter's defib, but save only living
	// followers for progression. Do not wait for the two-second health poll.
	if ( cf_soldier_spawner.round_active )
		cf_soldier_spawner.RefreshCarryoverRecord();
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] recorded dead mortal soldier userid=" + userid
		+ " type=" + soldierType + " for possible defibrillator restoration." );
}

// The native defibrillator prompt resolves a corpse through the survivor
// character slot. Every addon soldier intentionally shares character 8, so
// that lookup can land on the first LIVE soldier (for example Sgt. Fletcher)
// instead of the corpse the player is actually aiming at (for example Pvt.
// Whitfield). The name sent through SetFakeClientConVarValue is what the prompt
// displays (confirmed live 2026-07-22), so while a target is being selected we
// temporarily alias the first/lowest live character-8 representative AND the
// recorded dead bodies to the selected soldier's saved display name. This
// keeps the native lookup and its existing character-8 workaround intact,
// while making whichever character-8 entity the engine chooses present the
// correct name.
//
// The fake-client name is global, not per reviver. If multiple players aim at
// different corpses at the same time, the target selected by the first active
// attack (or, while aiming, the first survivor entity scan) wins for that
// frame. The normal generic name is restored as soon as no defib target is
// active, and the real saved name is restored on revival.
cf_soldier_spawner.UpdateDefibHudNames <- function( targetKey = null )
{
	local hudName = "Soldier";
	local normalizedTargetKey = targetKey != null ? targetKey.tostring() : null;
	if ( normalizedTargetKey != null && ( normalizedTargetKey in cf_soldier_spawner.dead_soldiers ) )
	{
		local saved = cf_soldier_spawner.dead_soldiers[ normalizedTargetKey ];
		if ( "display_name" in saved && saved.display_name != null && saved.display_name != "" )
			hudName = saved.display_name;
	}

	// The reported bug consistently points at the first/lowest LIVE
	// character-8 candidate. Select that representative explicitly. Dead
	// bodies are kept out of this scan because the native prompt's mistaken
	// lookup is the live roster entity, not the corpse the player is aiming at.
	local nativeRepresentative = null;
	local nativeRepresentativeEntityIndex = 999999;
	for ( local player; player = Entities.FindByClassname( player, "player" ); )
	{
		if ( player == null || !player.IsValid() || !IsPlayerABot( player )
			|| !cf_soldier_spawner.IsSpawnedSoldier( player )
			|| player.IsDead() || player.IsDying()
			|| NetProps.GetPropInt( player, "m_iTeamNum" ) != 2 )
			continue;

		local playerKey = player.GetPlayerUserId().tostring();
		if ( playerKey in cf_soldier_spawner.pending_manual_defibs )
			continue;
		if ( NetProps.GetPropInt( player, "m_survivorCharacter" ) != 8 )
			continue;

		local entityIndex = player.GetEntityIndex();
		if ( entityIndex < nativeRepresentativeEntityIndex )
		{
			nativeRepresentativeEntityIndex = entityIndex;
			nativeRepresentative = player;
		}
	}

	local aliasTargets = [];
	if ( nativeRepresentative != null )
		aliasTargets.append( nativeRepresentative );
	foreach ( key, saved in cf_soldier_spawner.dead_soldiers )
	{
		if ( key in cf_soldier_spawner.pending_manual_defibs )
			continue;
		local soldier = GetPlayerFromUserID( key.tointeger() );
		if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier )
			|| !cf_soldier_spawner.IsSpawnedSoldier( soldier )
			|| !( soldier.IsDead() || soldier.IsDying() ) )
			continue;
		if ( aliasTargets.find( soldier ) == null )
			aliasTargets.append( soldier );
	}

	if ( normalizedTargetKey == null )
	{
		// Restore every temporary live alias. A scope marker is used instead of
		// the saved soldier display name because the representative may be a
		// different soldier from the corpse being defibrillated.
		for ( local player; player = Entities.FindByClassname( player, "player" ); )
		{
			if ( player == null || !player.IsValid() || !IsPlayerABot( player )
				|| !cf_soldier_spawner.IsSpawnedSoldier( player ) )
				continue;

			local playerKey = player.GetPlayerUserId().tostring();
			local isRecordedDead = ( playerKey in cf_soldier_spawner.dead_soldiers )
				&& ( player.IsDead() || player.IsDying() );
			if ( !player.ValidateScriptScope() )
				continue;

			local scope = player.GetScriptScope();
			if ( "cf_soldier_defib_hud_original_name" in scope )
			{
				local originalName = scope[ "cf_soldier_defib_hud_original_name" ];
				if ( originalName != null && originalName != "" )
					SetFakeClientConVarValue( player, "name", originalName );
				delete scope[ "cf_soldier_defib_hud_original_name" ];
			}
			else if ( !isRecordedDead && "cf_soldier_defib_hud_name" in scope )
			{
				// Clean up an exp1 alias if a map was hot-reloaded without the
				// original-name marker introduced by exp2.
				local displayName = ( "cf_soldier_display_name" in scope )
					? scope[ "cf_soldier_display_name" ] : "Soldier";
				SetFakeClientConVarValue( player, "name", displayName );
			}
			if ( "cf_soldier_defib_hud_name" in scope )
				delete scope[ "cf_soldier_defib_hud_name" ];

			// Dead records deliberately keep the generic corpse name after any
			// live representative alias has been restored.
			if ( isRecordedDead )
			{
				SetFakeClientConVarValue( player, "name", "Soldier" );
				scope.rawset( "cf_soldier_defib_hud_name", "Soldier" );
			}
		}
		return;
	}

	foreach ( soldier in aliasTargets )
	{
		if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
			continue;

		local scope = soldier.GetScriptScope();
		if ( !( "cf_soldier_defib_hud_original_name" in scope ) )
		{
			local originalName = null;
			// If an older build left only the current-name marker, m_szNetname
			// is already the alias. Prefer the cached real display identity in
			// that case so a hot reload cannot make the alias permanent.
			if ( !( "cf_soldier_defib_hud_name" in scope ) )
			{
				try
				{
					originalName = NetProps.GetPropString( soldier, "m_szNetname" );
				}
				catch ( error ) {}
			}
			if ( ( originalName == null || originalName == "" )
				&& ( "cf_soldier_display_name" in scope ) )
				originalName = scope[ "cf_soldier_display_name" ];
			if ( originalName == null || originalName == "" )
				originalName = "Soldier";
			scope.rawset( "cf_soldier_defib_hud_original_name", originalName );
		}

		local currentName = ( "cf_soldier_defib_hud_name" in scope )
			? scope[ "cf_soldier_defib_hud_name" ] : null;
		if ( currentName != hudName )
			SetFakeClientConVarValue( soldier, "name", hudName );
		scope.rawset( "cf_soldier_defib_hud_name", hudName );
	}
}

// The admin-style L4D1 spawn path temporarily uses character 4 as the safe
// SpawnSurvivor slot and permanently parks a human Bill there. The engine's
// death-model/defibrillator lookup still uses Bill's original character 0 on
// some L4D1 survivor-set paths, so the dead human can be left with a body that
// no survivor entity resolves. Restore the original identity only while the
// player is dead. This leaves the proven live spawn workaround untouched and
// gives native defib the same character on both sides of its lookup.
//
// The death model can be created just after player_death, so the first pass
// stores the death origin and retries briefly while aligning any nearby model
// whose character is 0 or 4. Character 8 is always an addon soldier and is
// deliberately excluded from this human path.
cf_soldier_spawner.BeginHumanBillDeath <- function( userid )
{
	if ( cf_soldier_spawner.character4_human_vacated_userid == null
		|| cf_soldier_spawner.character4_human_vacated_userid != userid )
		return;

	local player = GetPlayerFromUserID( userid );
	if ( player == null || !player.IsValid() || IsPlayerABot( player )
		|| !player.IsSurvivor() || !( player.IsDead() || player.IsDying() ) )
		return;

	local character = NetProps.GetPropInt( player, "m_survivorCharacter" );
	if ( character != 4 )
		return;

	local key = userid.tostring();
	cf_soldier_spawner.human_bill_defib_records[ key ] <-
	{
		death_origin = player.GetOrigin(),
		player_aligned = false,
		body_aligned = false,
		body_entindex = -1
	};
	cf_soldier_spawner.NormalizeHumanBillDeath( userid, 0 );
}

cf_soldier_spawner.NormalizeHumanBillDeath <- function( userid, attempt = 0 )
{
	local key = userid.tostring();
	if ( !( key in cf_soldier_spawner.human_bill_defib_records ) )
		return;

	local player = GetPlayerFromUserID( userid );
	if ( player == null || !player.IsValid() || IsPlayerABot( player )
		|| !player.IsSurvivor() )
	{
		delete cf_soldier_spawner.human_bill_defib_records[ key ];
		return;
	}
	if ( !player.IsDead() && !player.IsDying() )
	{
		// A rescue/defib may have completed between retries. Do not rewrite a
		// live player's character here; the record is no longer needed.
		delete cf_soldier_spawner.human_bill_defib_records[ key ];
		return;
	}

	local saved = cf_soldier_spawner.human_bill_defib_records[ key ];
	local deathOrigin = saved.death_origin;
	local nearest = null;
	local nearestCharacter = null;
	local nearestDistance = null;
	local maxDistance = 512.0;

	for ( local body; body = Entities.FindByClassname( body, "survivor_death_model" ); )
	{
		if ( body == null || !body.IsValid() )
			continue;

		local bodyCharacter = null;
		try
		{
			bodyCharacter = NetProps.GetPropInt( body, "m_nCharacterType" );
		}
		catch ( error )
		{
			continue;
		}

		if ( bodyCharacter != 0 && bodyCharacter != 4 )
			continue;

		local distance = ( body.GetOrigin() - deathOrigin ).LengthSqr();
		if ( distance > maxDistance * maxDistance )
			continue;
		if ( nearestDistance == null || distance < nearestDistance )
		{
			nearest = body;
			nearestCharacter = bodyCharacter;
			nearestDistance = distance;
		}
	}

	local playerCharacter = NetProps.GetPropInt( player, "m_survivorCharacter" );
	if ( playerCharacter == 4 )
	{
		try
		{
			NetProps.SetPropInt( player, "m_survivorCharacter", 0 );
			saved.player_aligned = true;
		}
		catch ( error )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] could not restore human Bill userid="
				+ userid + " to character 0 while dead (" + error + ")." );
		}
	}

	if ( nearest != null && nearest.IsValid() && nearestCharacter == 4 )
	{
		try
		{
			NetProps.SetPropInt( nearest, "m_nCharacterType", 0 );
			saved.body_aligned = true;
			saved.body_entindex = nearest.GetEntityIndex();
		}
		catch ( error )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] could not restore Bill death-model character to 0 for userid="
				+ userid + " (" + error + ")." );
		}
	}
	else if ( nearest != null && nearest.IsValid() )
	{
		saved.body_aligned = true;
		saved.body_entindex = nearest.GetEntityIndex();
	}

	// Do not let a later soldier spawn claim the dead player back onto
	// character 4 before the body is defibrillated. The next live spawn attempt
	// will run the normal claim path again and re-establish the proven holder.
	cf_soldier_spawner.character4_expected_holder = null;
	cf_soldier_spawner.character4_freed = false;
	cf_soldier_spawner.character4_classic_vacated = false;

	if ( !saved.body_aligned && attempt < 10 )
	{
		EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.NormalizeHumanBillDeath(" + userid + ", "
			+ ( attempt + 1 ) + ")", 0.05 );
		return;
	}

	if ( !saved.body_aligned )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] human Bill userid=" + userid
			+ " was restored to character 0, but no nearby death model was found after the retry window." );
	}
	else
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] normalized human Bill userid=" + userid
			+ " to character 0 for native defib (death-model entIndex=" + saved.body_entindex + ")." );
	}
}

cf_soldier_spawner.FinishHumanBillDefib <- function( userid )
{
	local key = userid.tostring();
	if ( !( key in cf_soldier_spawner.human_bill_defib_records ) )
		return;

	local player = GetPlayerFromUserID( userid );
	if ( player != null && player.IsValid() && !player.IsDead() && !player.IsDying() )
	{
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] human Bill userid=" + userid
			+ " is alive after defibrillator resolution; keeping character 0 until the next soldier spawn." );
		delete cf_soldier_spawner.human_bill_defib_records[ key ];
	}
}

// Can this player be handed a follower right now? Mirrors the two ways
// CFSoldierGuardThink's own follow branch decides an owner has been lost
// (died, or gone from the server), plus incapacitated - a soldier assigned to
// a downed owner would have nothing sensible to walk toward.
cf_soldier_spawner.CanOwnFollower <- function( player )
{
	return player != null && player.IsValid() && player.IsSurvivor()
		&& !player.IsDead() && !player.IsDying() && !player.IsIncapacitated();
}

// v1.5.5. Follow is deliberately not part of what the revival paths restore
// on their own: both bring a soldier back holding position, because a
// preserved-but-stale follow flag would have it chasing a userid that may no
// longer exist (see RestoreDefibrillatedSoldier's oldGuardSlots comment).
// A soldier that was genuinely following when it died gets that follow
// RE-APPLIED here instead, from the copy RecordDeadSoldier saved outside the
// entity scope.
//
// Called last on both paths, after the guard think is attached and post state
// is settled, so ToggleSoldierFollow's team-2 + BOT_CMD_RESET handoff is the
// final thing to touch the bot rather than being overwritten by the restore
// that would otherwise follow it.
//
// Only re-follows an owner who can actually be followed. Applying it to a
// dead or absent owner would just make the guard think's own lost-owner
// branch auto-release on the very next tick, which re-parks the soldier's
// post at the corpse - strictly worse than leaving it holding position.
// Falls back to the reviver, who is by definition standing right there and
// is usually who the player means anyway.
//
// HasCommandAccess is deliberately NOT re-checked: this is not a new follow
// request, it is the continuation of one that was already granted. It also
// prints its own denial message, which would be noise on a revival nobody
// asked a permission question about.
cf_soldier_spawner.ResumeFollowAfterRevival <- function( soldier, wasFollowing, ownerUserid, reviverUserid )
{
	if ( !wasFollowing )
		return;
	if ( soldier == null || !soldier.IsValid() || !IsPlayerABot( soldier )
		|| soldier.IsDead() || soldier.IsDying() || !soldier.ValidateScriptScope() )
		return;

	// ToggleSoldierFollow is a toggle - calling it on a soldier already
	// flagged as following would STOP it instead. Both revival paths reach
	// here with the flag clear (the native one deletes the slot, the
	// fallback spawns an entirely fresh bot), so this only guards the case
	// of a future caller reaching this helper from somewhere else.
	local scope = soldier.GetScriptScope();
	if ( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] )
		return;

	local owner = ( ownerUserid >= 0 ) ? GetPlayerFromUserID( ownerUserid ) : null;
	if ( !cf_soldier_spawner.CanOwnFollower( owner ) )
	{
		owner = ( reviverUserid >= 0 ) ? GetPlayerFromUserID( reviverUserid ) : null;
		// A soldier can now be the reviver itself (see cf_soldier/errands.nut),
		// and a soldier is a perfectly valid survivor by every test
		// CanOwnFollower makes. Following one is not a sensible fallback
		// though: the leader would be a bot that is itself following somebody,
		// so refuse it and leave the revived soldier holding position instead.
		if ( owner != null && owner.IsValid() && owner.ValidateScriptScope()
			&& ( "cf_soldier_bot" in owner.GetScriptScope() ) )
			owner = null;
		if ( !cf_soldier_spawner.CanOwnFollower( owner ) )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] revived soldier was following userid=" + ownerUserid
				+ ", but neither that owner nor the reviver (userid=" + reviverUserid
				+ ") can be followed right now - left holding position instead." );
			return;
		}
	}

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] revived soldier resuming follow on userid=" + owner.GetPlayerUserId()
		+ " (original owner userid=" + ownerUserid + ")." );
	cf_soldier_spawner.ToggleSoldierFollow( soldier, owner );
}

// Returns a lower-is-better score when the recorded death position is
// both close enough to use a defibrillator on and inside a forgiving aim
// cone. The corpse lies near the floor, so score its torso rather than its
// exact origin; this matches where a player naturally points the paddles.
cf_soldier_spawner.ScoreManualDefibTarget <- function( reviver, saved )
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
}

cf_soldier_spawner.FindManualDefibTarget <- function( reviver )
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
}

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
cf_soldier_spawner.IsManualDefibHoldStillValid <- function( reviver, targetKey )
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
}

// v1.5.6. "Is this player still holding a defibrillator" answered from the
// INVENTORY rather than from GetActiveWeapon().
//
// Live-confirmed 2026-08-08 (console.log, c8m2_subway): a hold was cancelled
// mid-progress with pressed=true, a valid weapon, and a still-valid target -
// every logged condition passing - which leaves the active weapon's classname
// as the only thing that can have failed, and sameWeapon=false alongside it.
// Four lines later the engine logged `Bad sequence ... v_molotov.mdl`, in a
// window where a third-party shop addon was handing out items. Something
// switched the player's active weapon out from under an in-progress defib.
//
// The defibrillator does not leave the inventory when that happens, so this
// keeps answering yes through a switch the player never asked for, while
// still answering no the moment the item is genuinely gone (thrown, dropped,
// or consumed by the engine's own use).
cf_soldier_spawner.FindCarriedDefibrillator <- function( player )
{
	if ( player == null || !player.IsValid() )
		return null;

	// m_hMyWeapons is the engine's own per-player weapon array. L4D2 gives a
	// survivor five slots (primary, secondary, throwable, item, pills); the
	// defibrillator lives in the item slot, but scan all of them rather than
	// hard-coding an index another addon could have shuffled.
	for ( local i = 0; i < 5; i++ )
	{
		local carried = NetProps.GetPropEntityArray( player, "m_hMyWeapons", i );
		if ( carried != null && carried.IsValid()
			&& carried.GetClassname() == "weapon_defibrillator" )
			return carried;
	}

	return null;
}

// v1.5.7. The engine's OWN progress bar, read straight off the player.
//
// This is the answer to "why does tap-cancel-tap fail on a real survivor but
// used to work on a soldier": a real survivor's defib is timed by exactly one
// clock, the engine's, and that clock resets when the attack is released. A
// soldier corpse had two - the engine's, and this addon's parallel one - and
// only one of them was listening to the button. Reading the engine's bar
// removes the second clock entirely rather than trying to keep it in sync.
//
// m_flProgressBarStartTime / m_flProgressBarDuration are what drive the
// on-screen bar for every timed survivor action. Returns null when no bar is
// running right now, which is NOT the same as the props being unavailable -
// availability is decided once and cached on engine_progress_props_ok, so a
// build where these cannot be read falls back to the accumulated-held-time
// timer instead of failing.
//
// Caveat worth knowing: this bar is shared with the player's other timed
// actions (healing, reviving a teammate). A hold only exists while IN_ATTACK
// is down, a defibrillator is carried, and the aim is on a recorded soldier
// corpse, so an overlap is not realistically reachable - but if one ever
// happened, the bar being mirrored would be the wrong action's.
cf_soldier_spawner.ReadEngineUseProgress <- function( player )
{
	if ( cf_soldier_spawner.engine_progress_props_ok == false )
		return null;
	if ( player == null || !player.IsValid() )
		return null;

	local startTime = 0.0;
	local duration = 0.0;
	try
	{
		startTime = NetProps.GetPropFloat( player, "m_flProgressBarStartTime" );
		duration = NetProps.GetPropFloat( player, "m_flProgressBarDuration" );
	}
	catch ( error )
	{
		if ( cf_soldier_spawner.engine_progress_props_ok == null )
			printl( "[CF Finale Soldiers] Engine progress-bar netprops are not readable on this build ("
				+ error + ") - defibrillator holds will use the addon's own timer instead." );
		cf_soldier_spawner.engine_progress_props_ok = false;
		return null;
	}

	if ( cf_soldier_spawner.engine_progress_props_ok == null )
	{
		cf_soldier_spawner.engine_progress_props_ok = true;
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] engine progress-bar netprops are readable - defibrillator holds will mirror the game's own bar." );
	}

	// No bar running: both fields sit at zero (or the start time is stale
	// from a finished action, which the duration test catches).
	if ( duration <= 0.0 || startTime <= 0.0 )
		return null;

	local elapsed = Time() - startTime;
	if ( elapsed < 0.0 )
		return null;

	return { start_time = startTime, duration = duration, elapsed = elapsed };
}

cf_soldier_spawner.RemoveRecordedSoldierDeathModel <- function( saved )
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
}

cf_soldier_spawner.ConsumeManualDefibrillator <- function( reviver, weapon )
{
	if ( reviver == null || !reviver.IsValid() || weapon == null || !weapon.IsValid() )
		return;

	reviver.DropItem( weapon.GetClassname() );
	if ( weapon.IsValid() )
		weapon.Kill();
}

// Native defib body selection and direct ReviveByDefib both fail for this
// duplicated extra-bot entity. DefibFallbackThink first requires the real
// primary attack to remain held for defibrillator_use_duration, allowing
// the engine's normal progress bar and weapon animation to finish. Only
// then do we recreate the soldier through the proven spawn pipeline.
cf_soldier_spawner.ManualDefibSoldier <- function( reviver, key, heldWeapon = null )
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

	// v1.5.15 refused this path for an ADOPTED soldier, on the reasoning that
	// such a body is an ordinary team-2 survivor the engine's own defibrillator
	// lookup resolves, so the native defibrillator_used path would handle it.
	//
	// v1.5.20: that was wrong, and the cost was a soldier that could not be
	// revived at all. Live-captured 2026-08-08 - the hold completes, the engine
	// consumes the charge, this function refuses, and defibrillator_used never
	// fires. Two charges spent on one body and nothing came back. An adopted
	// body is no more resolvable by the native lookup than any other soldier's,
	// which is precisely why this fallback exists.
	//
	// It is safe to run now for the reason the refusal was written in the first
	// place: CleanupSoldier no longer kills an adopted body, it retires it -
	// stripped, hidden and held out of the world. So this path proceeds, the
	// old body is retired rather than deleted, and the replacement is an
	// ordinary addon-spawned soldier that carries no engine ownership at all
	// and can later be removed normally.
	//
	// The one thing that does NOT happen is the slot being freed. The retired
	// body keeps it, so on a server with no headroom the replacement spawn can
	// be refused - a revival that fails to appear, rather than a crash.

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
	//
	// v1.5.6: the RECORDED death position wins over the dead entity's current
	// one. Live-reported 2026-08-08: "randomly when you defib the soldier they
	// teleport at least 300-500 units from its body, sometimes it teleports
	// the body to the reviver."
	//
	// A dead player entity is not pinned to where it died - it can slide,
	// settle, or be relocated by the engine while the corpse lies there, and
	// GetOrigin() reports where the ENTITY is now, not where the body the
	// player is aiming at is. Everything else in this path already agrees on
	// the recorded position instead: ScoreManualDefibTarget and
	// IsManualDefibHoldStillValid both aim-test and range-test against
	// saved.death_origin, and RemoveRecordedSoldierDeathModel finds the
	// visible survivor_death_model near it. Spawning the replacement anywhere
	// else meant the revival could appear a long way from the body the player
	// had the paddles on. Falls back to the live origin only for a record that
	// somehow predates the field.
	local savedRecord = cf_soldier_spawner.dead_soldiers[ key ];
	local liveOrigin = soldier.GetOrigin();
	local deathOrigin = ( "death_origin" in savedRecord ) ? savedRecord.death_origin : liveOrigin;
	// Angles stay off the live entity: the record's `angles` field is the
	// soldier's POST facing, not the direction its body came to rest in, and
	// which way a revived soldier happens to face matters far less than
	// where it stands.
	local deathAngles = soldier.GetAngles();
	local originDriftSqr = ( liveOrigin - deathOrigin ).LengthSqr();
	if ( originDriftSqr > 4096 ) // 64 units
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] dead entity for userid=" + key + " has drifted "
			+ sqrt( originDriftSqr ).tointeger() + " units from its recorded death position ("
			+ liveOrigin + " vs " + deathOrigin + ") - reviving at the recorded one, which is where the body is." );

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
		death_angles = deathAngles,
		was_following = ( "was_following" in savedRecord ) && savedRecord.was_following,
		follow_owner = ( "follow_owner" in savedRecord ) ? savedRecord.follow_owner : -1
	};
	EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.SpawnManualDefibReplacement(\"" + key + "\")", 0.2 );
	return true;
}

// Runs once the old corpse's slot has genuinely had time to free (see
// ManualDefibSoldier's own comment on the 0.2s delay vs CleanupSoldier's
// 0.1s Kill) - only now is it safe to request the replacement.
cf_soldier_spawner.SpawnManualDefibReplacement <- function( key )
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
	// bypassSlotBudget: the old corpse's slot was freed by ManualDefibSoldier
	// moments ago (see its comment on the 0.2s delay), so this replacement is
	// reusing a slot rather than claiming a new one. Letting the infected
	// reserve refuse it would mean a defibrillator that quietly does nothing
	// mid-horde - exactly when the reserve is most in use.
	// v1.5.27: come back on the same health a real survivor does.
	//
	// The two revival paths disagreed. The NATIVE one never touches health, so
	// the engine applies its own defibrillator value and a soldier revived that
	// way already matches a survivor. This fallback builds a whole replacement
	// body instead, and passed no health at all - so it arrived at full, which
	// is both inconsistent with the other path and better than the game gives
	// anyone else.
	//
	// Read from the engine rather than hardcoded, so a server that tunes
	// defibrillator_health gets soldiers that follow it. Falls back to 50, the
	// stock value, if the convar cannot be read on this build.
	local reviveHealth = 50.0;
	try
	{
		local configured = Convars.GetFloat( "defibrillator_health" );
		if ( configured != null && configured > 0.0 )
			reviveHealth = configured;
	}
	catch ( error ) {}

	cf_soldier_spawner.SpawnAtPosition( saved.soldier_type, spawnOrigin, spawnAngles, reviver, saved.source, saved.origin, false, true, true, ( "weapon" in saved ) ? saved.weapon : null, true, true, null, null, reviveHealth.tointeger() );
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
}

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
cf_soldier_spawner.StartReplacementGetUp <- function( player )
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
}

cf_soldier_spawner.FinishReplacementGetUp <- function( userid )
{
	local player = GetPlayerFromUserID( userid );
	if ( player == null || !player.IsValid() || !IsPlayerABot( player )
		|| player.IsDead() || player.IsDying() )
		return;

	AddThinkToEnt( player, null );
	local soldierType = "rifle";
	local weaponName = null;
	// v1.5.5: parked on this scope by ConfirmReplacementDefib - see there for
	// why it cannot be read from the pending/dead records at this point.
	local resumeFollow = false;
	local followOwner = -1;
	local followReviver = -1;
	if ( player.ValidateScriptScope() )
	{
		local scope = player.GetScriptScope();
		if ( "cf_soldier_defib_resume_follow" in scope )
			resumeFollow = scope["cf_soldier_defib_resume_follow"];
		if ( "cf_soldier_defib_follow_owner" in scope )
			followOwner = scope["cf_soldier_defib_follow_owner"];
		if ( "cf_soldier_defib_reviver" in scope )
			followReviver = scope["cf_soldier_defib_reviver"];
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
			"CFDefibGetUpWaitThink",
			// v1.5.5 handoff slots, already read into locals above. Cleared
			// with the rest of the get-up scaffolding so a LATER death of
			// this same soldier re-derives its follow intent from the fresh
			// RecordDeadSoldier snapshot rather than from this stale copy.
			"cf_soldier_defib_resume_follow", "cf_soldier_defib_follow_owner",
			"cf_soldier_defib_reviver"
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
	cf_soldier_spawner.SyncManaCatInventory( player );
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
	// v1.5.5: last, deliberately - ToggleSoldierFollow's team-2 +
	// BOT_CMD_RESET handoff has to be the final thing applied to this bot,
	// and the guard think it hands over to has to already be attached.
	cf_soldier_spawner.ResumeFollowAfterRevival( player, resumeFollow, followOwner, followReviver );
}

cf_soldier_spawner.ConfirmReplacementDefib <- function( userid, attempt = 0 )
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
		{
			local replacementScope = replacement.GetScriptScope();
			replacementScope.rawset( "cf_soldier_display_name", pending.display_name );
			// v1.5.5: the follow intent has to be parked on the replacement's
			// own scope here, because both the pending_manual_defibs and
			// dead_soldiers records are deleted immediately below while the
			// get-up animation still has ~2s to run - and FinishReplacementGetUp,
			// which is where the follow can finally be re-applied, is handed
			// only the replacement's userid, not this key. Read back and
			// cleared there.
			replacementScope.rawset( "cf_soldier_defib_resume_follow",
				( "was_following" in pending ) && pending.was_following );
			replacementScope.rawset( "cf_soldier_defib_follow_owner",
				( "follow_owner" in pending ) ? pending.follow_owner : -1 );
			replacementScope.rawset( "cf_soldier_defib_reviver", pending.reviver_userid );
		}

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
}

cf_soldier_spawner.DefibFallbackThink <- function()
{
	// Reassert after the death event has settled. Native revival is left alone
	// as soon as the body becomes alive; ordinary survivors are never recorded.
	foreach ( key, saved in cf_soldier_spawner.dead_soldiers )
	{
		if ( "entity" in saved )
			cf_soldier_spawner.ExcludeDeadSoldierFromRescue( saved.entity );
	}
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
	{
		cf_soldier_spawner.UpdateDefibHudNames( null );
		return 0.25;
	}

	local hudPressedTargetKey = null;
	local hudAimTargetKey = null;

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
		local hasDefibWeapon = weapon != null && weapon.IsValid()
			&& weapon.GetClassname() == "weapon_defibrillator";
		// Once a fallback hold has started, keep routing that hold's target
		// through aim wobble. The progress path deliberately allows a small
		// amount of aim drift, and the HUD name should not flicker back to the
		// generic fallback during that grace window.
		local hudTargetKey = targetKey;
		if ( pressKey in cf_soldier_spawner.defib_fallback_holds )
			hudTargetKey = cf_soldier_spawner.defib_fallback_holds[ pressKey ].target_key;
		if ( hasDefibWeapon && hudTargetKey != null )
		{
			if ( hudAimTargetKey == null )
				hudAimTargetKey = hudTargetKey;
			if ( pressed && hudPressedTargetKey == null )
				hudPressedTargetKey = hudTargetKey;
		}

		if ( pressKey in cf_soldier_spawner.defib_fallback_holds )
		{
			local hold = cf_soldier_spawner.defib_fallback_holds[ pressKey ];
			local duration = Convars.GetFloat( "defibrillator_use_duration" );
			if ( duration <= 0.0 )
				duration = 3.0;

			// Mid-hold: only precise aim is required to START a hold (targetKey
			// above still uses FindManualDefibTarget tight cone) - continuing one
			// just needs the same target to still be a valid, in-range corpse, not
			// pixel-perfect aim maintained for the full ~3s. See
			// IsManualDefibHoldStillValid own comment for why the stricter check
			// was cancelling holds on ordinary aim wobble.
			//
			// v1.5.6: the active-weapon classname test is gone, replaced by the
			// inventory scan - see FindCarriedDefibrillator for the live evidence
			// that an outside weapon switch was killing otherwise good holds.
			local carriedDefib = cf_soldier_spawner.FindCarriedDefibrillator( reviver );
			local holdStillValid = cf_soldier_spawner.IsManualDefibHoldStillValid( reviver, hold.target_key );

			local blockedReason = null;
			if ( !pressed )
				blockedReason = "attack released";
			else if ( !holdStillValid )
				blockedReason = "target no longer a valid in-range corpse";

			// The defibrillator leaving the inventory mid-hold, while the attack
			// is still down and the corpse is still a valid target, is not a
			// failure - it is the NATIVE engine finishing its own use and spending
			// the charge. That is the most common way a real revival ends (three
			// of the five captured on 2026-08-08), so it completes immediately
			// here rather than counting as a blocked tick. Letting our own timer
			// keep running after the game has already paid for the revival is part
			// of what made this feel invented rather than driven by the engine.
			local engineConsumed = ( blockedReason == null ) && ( carriedDefib == null );

			if ( blockedReason != null )
			{
				// v1.5.6: a blocked tick does not cancel outright. Both remaining
				// conditions are sampled 20x/sec and have been seen to blink for a
				// single tick with the player doing nothing - IN_ATTACK reading low
				// across a weapon switch (live-confirmed 2026-08-08), the corpse
				// settling. Native L4D2 own defib does not abort on one bad frame
				// either. The block has to PERSIST: at 0.05s per tick that is a
				// fifth of a second, far below any deliberate release.
				hold.blocked_ticks++;
				if ( hold.blocked_ticks < cf_soldier_spawner.defib_hold_grace_ticks )
				{
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold BLOCKED but tolerated (" + hold.blocked_ticks
						+ "/" + cf_soldier_spawner.defib_hold_grace_ticks + ") for target=" + hold.target_key
						+ " reviver=" + reviver.GetPlayerUserId() + " reason=" + blockedReason
						+ " heldProgress=" + hold.progress + "/" + duration );
					continue;
				}

				// A hold cancelled here consumes nothing - the player still has the
				// defibrillator and can start again. Distinct from a completion,
				// which does spend it.
				//
				// v1.5.6: logs the active weapon CLASSNAME and the specific blocking
				// reason. The old line printed four conditions that all came back
				// passing on a cancelled hold - the one that could actually have
				// failed was the only one not printed.
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold CANCELLED mid-progress for target=" + hold.target_key
					+ " reviver=" + reviver.GetPlayerUserId()
					+ " reason=" + blockedReason
					+ " afterBlockedTicks=" + hold.blocked_ticks
					+ " heldProgress=" + hold.progress + "/" + duration
					+ " pressed=" + pressed
					+ " activeWeapon=" + ( ( weapon != null && weapon.IsValid() ) ? weapon.GetClassname() : "none" )
					+ " sameWeapon=" + ( weapon == hold.weapon )
					+ " carriesDefib=" + ( carriedDefib != null )
					+ " stillValid=" + holdStillValid );
				delete cf_soldier_spawner.defib_fallback_holds[ pressKey ];
				continue;
			}

			// Progress is ACCUMULATED HELD TIME, not wall clock since the hold
			// started. Live-reported 2026-08-08: "I defib then cancel, defib then
			// cancel, and it revives him anyway - I never finished the bar."
			// Confirmed in that session log against target=16, which shows four
			// full cancel cycles and then a completion. The elapsed test was
			// Time() - hold.started_at >= duration, so wall time kept accruing
			// through every tolerated blocked tick and through the gaps between
			// taps: tapping the attack key for three seconds earned exactly the
			// same credit as holding it. Only healthy ticks add time now, so a
			// hold that is not being held makes no progress at all.
			local now = Time();
			hold.blocked_ticks = 0;

			// v1.5.7: when the engine is running its own progress bar, THAT is
			// the timer - mirrored, not raced. See ReadEngineUseProgress. The
			// accumulated-held-time timer below it stays as the fallback for
			// the case the whole fallback path exists to cover: the engine
			// failing to resolve a soldier's body at all, where there is no
			// native bar to mirror because the engine never started one.
			local engineBar = cf_soldier_spawner.ReadEngineUseProgress( reviver );
			if ( engineBar != null )
			{
				if ( !hold.saw_engine_bar )
				{
					hold.saw_engine_bar = true;
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold for target=" + hold.target_key
						+ " picked up the engine's own progress bar (duration=" + engineBar.duration
						+ ") - mirroring it instead of timing this hold independently." );
				}
				hold.progress = engineBar.elapsed;
				duration = engineBar.duration;
			}
			else if ( hold.saw_engine_bar && !engineConsumed )
			{
				// The bar was running and has stopped, while the attack is
				// still down and the corpse is still valid. The engine ended
				// its own use this tick. If it had COMPLETED, the charge would
				// be gone and engineConsumed would have caught it above, so
				// this is the engine cancelling - which is exactly the signal
				// that used to be missing. Nothing left to mirror.
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold CANCELLED for target=" + hold.target_key
					+ " reviver=" + reviver.GetPlayerUserId()
					+ " - the engine dropped its own progress bar at " + hold.progress + "/" + duration
					+ " with the charge unspent." );
				delete cf_soldier_spawner.defib_fallback_holds[ pressKey ];
				continue;
			}
			else if ( !engineConsumed )
			{
				// No native bar to mirror: accumulate HELD time. A starved
				// think (level load, a long hitch) must not award the whole
				// gap as though the player had held through it.
				local delta = now - hold.last_tick;
				if ( delta < 0.0 || delta > 0.5 )
					delta = 0.0;
				hold.progress += delta;
			}
			hold.last_tick = now;

			if ( !engineConsumed && hold.progress < duration )
				continue;

			delete cf_soldier_spawner.defib_fallback_holds[ pressKey ];

			// Reaching here means the attack was down and the target was valid on
			// this very tick, so the old stillValid/pressed guard that used to
			// wrap the revival is now structurally guaranteed and is gone with it.
			local weaponStillHeld = weapon != null && weapon.IsValid()
				&& weapon.GetClassname() == "weapon_defibrillator";
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] hold completed for target=" + hold.target_key
				+ " reviver=" + reviver.GetPlayerUserId()
				+ " via=" + ( engineConsumed ? "native charge consumed" : "held the full duration" )
				+ " timing=" + ( hold.saw_engine_bar ? "engine bar" : "addon held-time fallback" )
				+ " heldProgress=" + hold.progress + "/" + duration
				+ " wallClock=" + ( now - hold.started_at )
				+ " weaponStillHeld=" + weaponStillHeld
				+ " activeWeapon=" + ( ( weapon != null && weapon.IsValid() ) ? weapon.GetClassname() : "none" )
				+ " carriesDefib=" + ( carriedDefib != null ) );
			local revived = cf_soldier_spawner.ManualDefibSoldier( reviver, hold.target_key, hold.weapon );
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEFIBDEBUG] ManualDefibSoldier returned " + revived
				+ ( engineConsumed ? " (native engine had already consumed the defib charge before this call)" : "" ) );
			continue;
		}

		if ( pressed && weapon != null && weapon.IsValid()
			&& weapon.GetClassname() == "weapon_defibrillator" && targetKey != null )
		{
			cf_soldier_spawner.defib_fallback_holds[ pressKey ] <-
			{
				target_key = targetKey,
				started_at = Time(),
				weapon = weapon,
				// v1.5.6: accumulated HELD time, and the timestamp of the last tick
				// that counted, so progress can only be earned while the hold is
				// actually healthy - see the accrual comment above.
				progress = 0.0,
				last_tick = Time(),
				// v1.5.7: set once this hold has seen the engine's own progress
				// bar, which both switches the timing authority to it and makes
				// the bar later disappearing a meaningful cancel signal rather
				// than just an absence.
				saw_engine_bar = false,
				// v1.5.6: consecutive ticks this hold has spent blocked, reset
				// to zero the moment it is healthy again - see the grace
				// window in the mid-hold branch above.
				blocked_ticks = 0
			};
		}
	}

	cf_soldier_spawner.UpdateDefibHudNames( hudPressedTargetKey != null
		? hudPressedTargetKey : hudAimTargetKey );
	return 0.05;
}

cf_soldier_spawner.EnsureDefibFallbackThinker <- function()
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
}

// defibrillator_used fires at the resurrection boundary. Run after a short
// delay so the engine finishes rebuilding the survivor first, then reapply
// every piece of soldier state that native resurrection resets: identity,
// team, assigned post, model, weapon, tracking, and guard think.
// reviverUserid (v1.5.5): defibrillator_used.userid, carried through every
// retry so ResumeFollowAfterRevival has a fallback owner if the soldier's
// original one is gone. Defaults to -1 for any caller that does not have it.
cf_soldier_spawner.RestoreDefibrillatedSoldier <- function( userid, attempt = 0, reviverUserid = -1 )
{
	local key = userid.tostring();
	if ( !( key in cf_soldier_spawner.dead_soldiers ) )
		return;

	local player = GetPlayerFromUserID( userid );
	if ( player == null || !player.IsValid() || player.IsDead() || player.IsDying() || !player.IsSurvivor() )
	{
		if ( attempt < 5 )
			EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.RestoreDefibrillatedSoldier(" + userid + ", " + ( attempt + 1 ) + ", " + reviverUserid + ")", 0.1 );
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
	// v1.5.5: captured before the record is deleted at the end of this
	// function, and applied only once everything else below has settled.
	local wasFollowing = ( "was_following" in saved ) && saved.was_following;
	local followOwner = ( "follow_owner" in saved ) ? saved.follow_owner : -1;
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
	// Native ReviveByDefib clears a survivor's revive count - a defibrillated
	// survivor comes back fresh, not black and white - so a soldier brought back
	// under !cfnorevive has to be re-stamped or it quietly regains the ability
	// to go down. See ApplyInstantDeathOnIncap.
	if ( cf_soldier_spawner.no_revive_mode )
		cf_soldier_spawner.ApplyInstantDeathOnIncap( player );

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
		// Restored explicitly rather than left to a preserved scope, for the
		// same reason as every other rawset here: ReviveByDefib may or may not
		// keep the old scope, and a soldier that came back without its
		// originally assigned post would be invisible to !cfmarkremove.
		// Older saved records predate this key, so fall back to the post.
		scope.rawset( "cf_soldier_spawn_post",
			( "spawn_post" in saved ) ? saved.spawn_post : saved.origin );
		scope.rawset( "cf_soldier_display_name", displayName );
		scope.rawset( "cf_soldier_weapon", weaponName );
		// See RecordDeadSoldier: restored explicitly because a preserved scope is
		// not guaranteed. UpdateSoldierLaserSight re-stamps the bit onto the
		// replacement weapon on its next pass.
		if ( ( "has_laser" in saved ) && saved.has_laser )
			scope.rawset( "cf_soldier_has_laser", true );
		// v1.5.15: re-flag an adopted soldier, whether or not ReviveByDefib
		// kept the old scope. Without this the revived body looks like an
		// ordinary spawned soldier to CleanupSoldier, which would kill an
		// entity the engine owns - see ReleaseAdoptedSoldier.
		if ( ( "adopted" in saved ) && saved.adopted )
		{
			scope.rawset( "cf_soldier_adopted", true );
			if ( ( "adopted_previous_model" in saved ) && saved.adopted_previous_model != null )
				scope.rawset( "cf_soldier_adopted_previous_model", saved.adopted_previous_model );
			if ( ( "adopted_previous_character" in saved ) && saved.adopted_previous_character != null )
				scope.rawset( "cf_soldier_adopted_previous_character", saved.adopted_previous_character );
		}
		scope.rawset( "cf_soldier_missing_weapon_ticks", 0 );
		scope.rawset( "cf_soldier_removing", false );
		scope.rawset( "cf_soldier_next_assist_shot", 0.0 );

		local oldGuardSlots = [
			// Temporary native-defib HUD alias markers. A replacement gets a
			// fresh displayed name below; neither marker may leak into its new
			// soldier identity or make the alias restoration run later.
			"cf_soldier_defib_hud_original_name",
			"cf_soldier_defib_hud_name",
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
			// Follow toggle (E-key) state, cleared for the identical reason
			// as cf_soldier_forced_duck directly above: MakeStationary never
			// writes any of these, so a preserved scope would bring a dead
			// follower back still flagged as following - chasing an owner
			// userid that may no longer even be on the server, from a post
			// this revival just re-derived.
			//
			// v1.5.5: still cleared unconditionally here. A soldier that was
			// genuinely following gets it RE-APPLIED at the very end of this
			// function from the record RecordDeadSoldier saved outside the
			// scope, once the owner has been re-verified as someone who can
			// still be followed - see ResumeFollowAfterRevival. Clearing
			// first is what makes that re-apply a clean start rather than a
			// toggle on top of stale state.
			"cf_soldier_following",
			"cf_soldier_follow_owner",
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
	// Same lazily-created shared thinker as the spawn path - a revived
	// soldier is a follow candidate again, and this may be the only live
	// soldier left if every other one died. Its own stale follow state was
	// already cleared with the other guard slots above.
	cf_soldier_spawner.EnsureFollowInputThinker();
	// v1.5.5: last, deliberately - MakeStationary above has just rebuilt this
	// soldier's post and guard think, and ToggleSoldierFollow's team-2 +
	// BOT_CMD_RESET handoff has to be the final thing applied on top of that
	// rather than being overwritten by it.
	cf_soldier_spawner.ResumeFollowAfterRevival( player, wasFollowing, followOwner, reviverUserid );

	delete cf_soldier_spawner.dead_soldiers[ key ];
	printl( "[CF Finale Soldiers] Defibrillated soldier restored: " + displayName + " (" + config.name + ")." );
}
