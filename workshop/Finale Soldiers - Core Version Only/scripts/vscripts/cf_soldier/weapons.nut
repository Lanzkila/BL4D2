//-----------------------------------------------------
// Finale Soldiers - weapons
//-----------------------------------------------------
// Which weapon a soldier carries and how it is kept: the per-class roll, the
// per-weapon clip/reserve lookup, giving and restoring the one weapon that
// belongs to a soldier instance, destroying inventory in place so nothing
// drops as a world pickup, recovering the one weapon when something outside
// this addon takes it away, and the unlimited / finite ammunition modes.
//
// A shared service rather than a combat concern: lifecycle, defib, and
// movement all call in here, which is why it stays separate from combat.nut.
// Reads WEAPON_AMMO, soldier_configs, and ammo_mode from the controller.
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Picks the weapon a newly spawned soldier of this type will carry for
// its whole life (until death/revival - see RecordDeadSoldier/
// SpawnManualDefibReplacement/RestoreDefibrillatedSoldier, which all
// thread the ORIGINAL roll back through instead of calling this again).
// Every class has a "weapons" pool as of v1.2.8; the config.weapon
// fallback below is now unreachable in practice, kept only as a defensive
// no-op for a config that somehow lacks a pool.
cf_soldier_spawner.PickWeaponForType <- function( soldierType, config )
{
	if ( "weapons" in config && config.weapons.len() > 0 )
		return config.weapons[ RandomInt( 0, config.weapons.len() - 1 ) ];
	return config.weapon;
}

// Per-weapon clip/reserve, falling back to the class's own flat
// clip/reserve fields (mg's path) if the weapon isn't in WEAPON_AMMO.
cf_soldier_spawner.GetAmmoForWeapon <- function( weaponName, config )
{
	if ( weaponName != null && weaponName in cf_soldier_spawner.WEAPON_AMMO )
		return cf_soldier_spawner.WEAPON_AMMO[ weaponName ];
	return {
		clip = ( "clip" in config ) ? config.clip : 30,
		reserve = ( "reserve" in config ) ? config.reserve : 0
	};
}

//-----------------------------------------------------
// Who runs out of ammunition (v2.3.0)
//-----------------------------------------------------
// Does THIS soldier have an unlimited supply right now?
//
// Before v2.3.0 this was a single global question - ammo_mode - and the answer
// to "no" was that the soldier was deleted. It is now per soldier, because the
// two roles are not in the same situation at all:
//
//   following   - travels with the player, is handed to native survivor AI on
//                 team 2, and can reach an ammo pile or a dropped weapon. It
//                 runs dry like any other survivor bot.
//   holding a post - cannot walk anywhere. CFSoldierGuardThink treats every
//                 position that is not its post as an error to correct, so it
//                 has no route to a resupply and no survivor-like end state.
//                 It keeps the unlimited supply it has always had.
//
// A reinforcement is covered by the first branch: help.nut starts it with
// ToggleSoldierFollow, so cf_soldier_following is true for its whole life.
//
// The delay is the whole reason post_resupply_delay exists. `go` and `defend`
// stop the follow BEFORE issuing their move order (see IssueSoldierMoveOrder),
// so an ordered soldier is stationary by this test the instant the order is
// given - and without a delay, `all defend` would be a free squad-wide
// resupply button usable mid-fight.
//
// A null scope answers "unlimited". That is the pre-v2.3.0 answer, and the
// only soldiers that reach it are ones we cannot identify well enough to put
// on a survivor-like path anyway.
cf_soldier_spawner.SoldierHasUnlimitedAmmo <- function( scope )
{
	if ( cf_soldier_spawner.ammo_mode == "unlimited" )
		return true;
	if ( !cf_soldier_spawner.stationary_unlimited_ammo )
		return false;
	if ( scope == null )
		return true;

	if ( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] )
		return false;

	local resupplyAt = ( "cf_soldier_post_resupply_at" in scope )
		? scope["cf_soldier_post_resupply_at"] : 0.0;
	return Time() >= resupplyAt;
}

// RRM's weapon-state record for a weapon, as { uid, state }, or nulls.
//
// Deliberately NOT team gated, and deliberately bot-only, for the reasons
// spelled out at the call site in MaintainSoldierReloadCompatibility: RRM's
// thinker walks team 2 but its game-event handlers walk every carrier, so a
// team-4 weapon has live state too.
cf_soldier_spawner.FindSoldierReloadState <- function( player, weapon )
{
	local found = { uid = null, state = null };

	if ( player == null || !player.IsValid() || !IsPlayerABot( player ) )
		return found;
	if ( weapon == null || !weapon.IsValid() )
		return found;
	if ( !( "g_RealisticReloadMagazineActive" in getroottable() )
		|| !( "g_WeaponState" in getroottable() )
		|| typeof( ::g_WeaponState ) != "table" )
		return found;
	if ( !weapon.ValidateScriptScope() )
		return found;

	local weaponScope = weapon.GetScriptScope();
	if ( weaponScope == null || !( "u_weapon_id" in weaponScope ) )
		return found;

	found.uid = weaponScope["u_weapon_id"];
	if ( found.uid in ::g_WeaponState )
		found.state = ::g_WeaponState[found.uid];
	return found;
}

// Has this weapon genuinely nothing left to fire?
//
// Three sources, and all three have to be empty, because with Unlimited Ammo
// off they are not interchangeable:
//
//   m_iClip1  - what is in the weapon
//   m_iAmmo   - the engine's reserve for this ammo type
//   RRM reserve_bullets - the magazine pool Realistic Reload Magazine keeps
//                 for a team-2 carrier. With unlimited on, this addon tops
//                 that pool back up (see MaintainSoldierReloadCompatibility);
//                 with it off, the pool IS the soldier's remaining supply.
//
// Reading only the first two would holster a soldier that RRM still has
// magazines for, which is the exact shape of the v2.2.3/v2.2.4 weapon-cycling
// bug seen from the other side.
//
// A weapon whose props cannot be read answers "not dry". Never let an
// unreadable netprop take a soldier's weapon away.
cf_soldier_spawner.SoldierWeaponIsDry <- function( player, weapon )
{
	if ( player == null || !player.IsValid() || weapon == null || !weapon.IsValid() )
		return false;

	try
	{
		if ( NetProps.GetPropInt( weapon, "m_iClip1" ) > 0 )
			return false;

		local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
		if ( ammoType >= 0 && NetProps.GetPropIntArray( player, "m_iAmmo", ammoType ) > 0 )
			return false;
	}
	catch ( error )
	{
		return false;
	}

	local rrm = cf_soldier_spawner.FindSoldierReloadState( player, weapon );
	if ( rrm.state != null && typeof( rrm.state ) == "table"
		&& ( "reserve_bullets" in rrm.state ) && rrm.state["reserve_bullets"] > 0 )
		return false;

	return true;
}

// v1.2.8: takes the resolved weapon classname directly (the specific
// weapon THIS soldier instance was given) instead of re-deriving it from
// config.weapon, which no longer exists on pooled classes. Ammo comes
// from GetAmmoForWeapon (per-weapon), not config.clip/config.reserve.
cf_soldier_spawner.PrepareWeapon <- function( player, weaponName, config )
{
	// Resolve the entity through the inventory, not GetActiveWeapon. The engine
	// can retain a valid active handle after a contested pickup moved that exact
	// weapon into another survivor's inventory; preparing that orphan would
	// make this soldier appear armed while it has nothing it can fire.
	local weapon = cf_soldier_spawner.FindSoldierWeapon( player, weaponName );
	if ( weapon == null || !weapon.IsValid() )
		return;

	local ammo = cf_soldier_spawner.GetAmmoForWeapon( weaponName, config );
	NetProps.SetPropInt( weapon, "m_iClip1", ammo.clip );

	local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
	if ( ammoType >= 0 )
		NetProps.SetPropIntArray( player, "m_iAmmo", ammo.reserve, ammoType );

	// Keep the exact entity handle as well as its classname. On death the
	// engine may already have detached the weapon from m_hMyWeapons by the
	// time player_death reaches VScript, but this handle still identifies
	// only the weapon that belonged to this soldier.
	if ( player.ValidateScriptScope() )
		player.GetScriptScope().rawset( "cf_soldier_weapon_entity", weapon );
}

// Reload-compatibility diagnostics. Prints one [CFRRMDIAG] line per soldier
// whenever ANY tracked value changes, and nothing at all while the state is
// steady, so a long session produces a readable transition log instead of a
// per-tick flood. Gated behind the existing !cfdebug on toggle.
//
// This exists because the visible symptom - a soldier cycling weapons after
// sustained firing - has several candidate causes that cannot be told apart
// from source alone: an engine-reserve tug of war between this addon's
// unlimited ammo and RRM's finite magazine pool, a stale RRM is_reloading
// latch, or a genuinely absent active weapon. The line carries the exact
// fields that discriminate them.
cf_soldier_spawner.LogSoldierReloadDiagnostics <- function( player, scope, weapon, rrmState, weaponUid, disabledOnEntry, tag )
{
	if ( !cf_soldier_spawner.debug_enabled )
		return;
	if ( player == null || !player.IsValid() || scope == null )
		return;

	local activeWeapon = NetProps.GetPropEntity( player, "m_hActiveWeapon" );
	local activeName = ( activeWeapon != null && activeWeapon.IsValid() ) ? activeWeapon.GetClassname() : "none";
	local activeIndex = ( activeWeapon != null && activeWeapon.IsValid() ) ? activeWeapon.GetEntityIndex() : -1;
	local weaponName = ( weapon != null && weapon.IsValid() ) ? weapon.GetClassname() : "none";
	local weaponIndex = ( weapon != null && weapon.IsValid() ) ? weapon.GetEntityIndex() : -1;
	// Kept purely as evidence. This is the slot the compatibility layer used to
	// read, and the exp4 capture proved it empty for every soldier class except
	// the M60 - see FindSoldierWeapon and the exp5 devlog entry.
	local slotZero = NetProps.GetPropEntityArray( player, "m_hMyWeapons", 0 );
	local slotZeroName = ( slotZero != null && slotZero.IsValid() ) ? slotZero.GetClassname() : "none";

	local clip = -1;
	local reserve = -1;
	local inReload = -1;
	if ( weapon != null && weapon.IsValid() )
	{
		clip = NetProps.GetPropInt( weapon, "m_iClip1" );
		inReload = NetProps.GetPropInt( weapon, "m_bInReload" );
		local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
		if ( ammoType >= 0 )
			reserve = NetProps.GetPropIntArray( player, "m_iAmmo", ammoType );
	}

	// The number HandleSoldierAmmo will write into m_iAmmo on this same tick
	// under unlimited ammo. Logged next to RRM's reserve_bullets because the
	// two disagreeing is the tug of war hypothesis in one glance.
	local fsTarget = -1;
	if ( cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope ) && weaponName != "none" )
	{
		// WEAPON_AMMO is keyed by classname and covers every weapon a soldier
		// can be issued, so the per-class config fallback is never needed here.
		local ammo = cf_soldier_spawner.GetAmmoForWeapon( weaponName, {} );
		fsTarget = ammo.reserve;
		if ( fsTarget < ammo.clip )
			fsTarget = ammo.clip * 4;
	}

	local endTime = "absent";
	local isReloading = "-";
	local decremented = "-";
	local lastClip = "-";
	local threshold = "-";
	local reserveBullets = "-";
	if ( rrmState != null && typeof( rrmState ) == "table" )
	{
		if ( "reload_end_time" in rrmState )
			endTime = "" + rrmState["reload_end_time"];
		if ( "is_reloading" in rrmState )
			isReloading = "" + rrmState["is_reloading"];
		if ( "has_decremented_mag" in rrmState )
			decremented = "" + rrmState["has_decremented_mag"];
		if ( "last_clip" in rrmState )
			lastClip = "" + rrmState["last_clip"];
		if ( "bot_reload_threshold" in rrmState )
			threshold = "" + rrmState["bot_reload_threshold"];
		if ( "reserve_bullets" in rrmState )
			reserveBullets = "" + rrmState["reserve_bullets"];
	}

	local snapshot = "team=" + NetProps.GetPropInt( player, "m_iTeamNum" )
		+ " active=" + activeName + "#" + activeIndex
		+ " weapon=" + weaponName + "#" + weaponIndex
		+ " slot0=" + slotZeroName
		+ " clip=" + clip
		+ " engineReserve=" + reserve
		+ " fsTarget=" + fsTarget
		+ " inReload=" + inReload
		+ " disabledIn=" + disabledOnEntry
		+ " disabled=" + NetProps.GetPropInt( player, "m_afButtonDisabled" )
		+ " forced=" + NetProps.GetPropInt( player, "m_afButtonForced" )
		+ " buttons=" + player.GetButtonMask()
		+ " uid=" + ( ( weaponUid == null ) ? "none" : "" + weaponUid )
		+ " reloadEndTime=" + endTime
		+ " isReloading=" + isReloading
		+ " hasDecremented=" + decremented
		+ " lastClip=" + lastClip
		+ " threshold=" + threshold
		+ " reserveBullets=" + reserveBullets;

	// Only a change is worth a line. The previous snapshot lives on the
	// soldier's own scope, so two soldiers never suppress each other.
	if ( ( "cf_soldier_rrm_diag" in scope ) && scope["cf_soldier_rrm_diag"] == snapshot )
		return;
	scope["cf_soldier_rrm_diag"] <- snapshot;

	printl( "[CFRRMDIAG] entIndex=" + player.GetEntityIndex() + " at=" + tag + " " + snapshot );
}

// Restore the exact Realistic Reload Magazine threshold that existed before
// this soldier temporarily took ownership of it. RRM keys magazine state to
// the weapon entity, not the carrier, so leaving our exemption on a dropped
// weapon would also exempt an ordinary survivor bot that picked it up later.
// Every access is feature-detected: with RRM absent this only clears a stale
// reload-disable bit and otherwise changes nothing.
cf_soldier_spawner.ReleaseSoldierReloadCompatibility <- function( player, scope = null )
{
	if ( player == null || !player.IsValid() )
		return;

	if ( scope == null )
	{
		if ( !player.ValidateScriptScope() )
			return;
		scope = player.GetScriptScope();
	}
	if ( scope == null || !( "cf_soldier_bot" in scope ) )
		return;

	if ( ( "cf_soldier_rrm_uid" in scope )
		&& ( "cf_soldier_rrm_state" in scope )
		&& ( "cf_soldier_rrm_reload_threshold" in scope )
		&& ( "g_WeaponState" in getroottable() )
		&& typeof( ::g_WeaponState ) == "table" )
	{
		local weaponUid = scope["cf_soldier_rrm_uid"];
		if ( weaponUid in ::g_WeaponState )
		{
			local currentState = ::g_WeaponState[weaponUid];
			local savedState = scope["cf_soldier_rrm_state"];
			// Do not write an old threshold into a new state table that RRM
			// rebuilt for a recycled/reconfigured weapon UID.
			if ( currentState == savedState && typeof( currentState ) == "table" )
				currentState["bot_reload_threshold"] = scope["cf_soldier_rrm_reload_threshold"];
		}
	}

	foreach ( key in [ "cf_soldier_rrm_weapon", "cf_soldier_rrm_uid",
		"cf_soldier_rrm_state", "cf_soldier_rrm_reload_threshold" ] )
	{
		if ( key in scope )
			delete scope[key];
	}

	local disabledButtons = NetProps.GetPropInt( player, "m_afButtonDisabled" );
	if ( ( disabledButtons & 8192 ) != 0 )
		NetProps.SetPropInt( player, "m_afButtonDisabled", disabledButtons & (~8192) );
}

// Finale Soldiers owns normal reload decisions for its own one-primary bots.
// RRM and L4B2 Extended for RRM both suppress BUTTON_RELOAD above an early-
// reload threshold. A normal survivor can switch to its sidearm in response;
// a standing soldier deliberately has no sidearm, so native AI can loop on an
// unavailable slot and eventually remain weaponless with reload still blocked.
//
// Keep RRM's magazine accounting intact and opt out only this weapon from its
// bot reload suppression by raising that one state entry's threshold to the
// configured full clip. The guard think repeats this because RRM legitimately
// rebuilds/resets the threshold after reload and pickup events. Ordinary bots,
// other weapons and every unrelated disabled-button bit remain untouched.
cf_soldier_spawner.MaintainSoldierReloadCompatibility <- function( player, scope = null )
{
	if ( player == null || !player.IsValid() )
		return;

	if ( scope == null )
	{
		if ( !player.ValidateScriptScope() )
			return;
		scope = player.GetScriptScope();
	}
	if ( scope == null || !( "cf_soldier_bot" in scope ) )
		return;

	// m_hMyWeapons is NOT slot indexed for a Finale Soldier. The engine fills it
	// in acquisition order, the native pistol lands at index 0, and
	// DestroySoldierInventoryWeapons kills that pistol without compacting the
	// array - so index 0 is left EMPTY while the soldier's rifle sits at a
	// higher index. The exp4 capture proved it: 2464 of 2890 diagnostic lines
	// read "slot0=none" while the soldier was visibly holding a rifle, and the
	// only class that ever appeared at index 0 was the M60 - the one weapon the
	// live report says was never affected. Reading index 0 made this entire
	// compatibility layer a no-op for exactly the weapons that break.
	//
	// FindSoldierWeapon is the established resolver for "the one weapon this
	// soldier owns": active weapon first, then a scan of the inventory array.
	local disabledOnEntry = NetProps.GetPropInt( player, "m_afButtonDisabled" );
	local weaponName = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : null;
	local primary = ( weaponName != null ) ? cf_soldier_spawner.FindSoldierWeapon( player, weaponName ) : null;
	if ( primary == null || !primary.IsValid() )
	{
		// A soldier whose rolled classname is unknown here, or that is holding
		// something it picked up, still gets its active weapon looked at.
		primary = NetProps.GetPropEntity( player, "m_hActiveWeapon" );
	}
	// Resolving RRM's state for this soldier's weapon is deliberately NOT team
	// gated. RRM's per-tick thinker only walks team 2, but its weapon_reload
	// and weapon_fire game-event handlers walk every carrier, so a team-4
	// immortal soldier's weapon has live RRM state that needs the schema
	// repair below. Ownership of the threshold and reserve is a separate,
	// team-2-only decision made further down.
	//
	// v2.3.0: the lookup itself moved to FindSoldierReloadState so the
	// depletion test can ask the same question without duplicating it. The
	// gates and the answer are unchanged.
	local reload = cf_soldier_spawner.FindSoldierReloadState( player, primary );
	local rrmState = reload.state;
	local weaponUid = reload.uid;

	// RRM's item_pickup initializer builds a state table without this member,
	// while its weapon_reload handler assigns it with the existing-slot
	// operator. That assignment throws, and it throws AFTER the same handler
	// has already latched is_reloading=true, so the weapon is left permanently
	// marked as reloading. RRM's own thinker self-heals the schema, but only
	// for team 2 - which is why an immortal team-4 soldier accumulates the
	// exception and carries the stale latch with it. Repair the schema on
	// whatever team this soldier is on, and only for its own weapon.
	if ( rrmState != null && typeof( rrmState ) == "table"
		&& !( "reload_end_time" in rrmState ) )
		rrmState["reload_end_time"] <- 0.0;

	// Unlimited Ammo has to reach RRM's own magazine pool on EVERY team, for the
	// same reason the schema repair does: RRM's weapon_fire handler is not team
	// filtered, and on each completed reload it subtracts a full magazine from
	// reserve_bullets and writes the remainder straight into m_iAmmo. Only RRM's
	// team-2 thinker ever tops that pool back up.
	//
	// Live-reported immediately after v2.2.3: an immortal team-4 soldier drained
	// its RRM pool to zero and then fought HandleSoldierAmmo for the engine
	// reserve netprop on every tick, which is the weapon-cycling symptom this
	// whole line of work exists to remove. The capture is unambiguous - 823 of
	// 1175 team-4 lines had engineReserve disagreeing with reserveBullets, and
	// reserveBullets bottomed out at 0 for the rifle, Scout, AWP, SG552, AK-47
	// and hunting rifle. Pressing E made the soldier a team-2 follower, the
	// refill below started running, and the soldier recovered - exactly the
	// asymmetry reported.
	//
	// Ownership of bot_reload_threshold stays team-2 only further down: that
	// member is read solely by RRM's team-2 thinker, so claiming it on team 4
	// would take responsibility for a value nothing there consults.
	if ( rrmState != null && typeof( rrmState ) == "table"
		&& cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope )
		&& ( "reserve_bullets" in rrmState ) && ( "max_clip" in rrmState )
		&& primary.GetClassname() != "weapon_rifle_m60" )
	{
		// The M60 is excluded deliberately. RRM gives it zero reserve magazines,
		// Finale Soldiers replaces it outright when its belt runs out, and a
		// vanilla M60 cannot reload from reserve ammunition at all.
		local primaryName = primary.GetClassname();
		local reserveTarget = rrmState["max_clip"] * 4;
		if ( primaryName in cf_soldier_spawner.WEAPON_AMMO )
		{
			local ammo = cf_soldier_spawner.WEAPON_AMMO[primaryName];
			reserveTarget = ammo.reserve;
			if ( reserveTarget < ammo.clip )
				reserveTarget = ammo.clip * 4;
		}
		if ( reserveTarget > 0 && rrmState["reserve_bullets"] < reserveTarget )
			rrmState["reserve_bullets"] = reserveTarget;
	}

	// RRM/L4B2 manage survivor bots on team 2. Immortal posted soldiers stay on
	// team 4 and already use Finale Soldiers' original weapon path unchanged,
	// so nothing below this point may claim their magazine state.
	local ownableState = ( NetProps.GetPropInt( player, "m_iTeamNum" ) == 2 ) ? rrmState : null;

	local ownsCurrentState = ( "cf_soldier_rrm_weapon" in scope )
		&& scope["cf_soldier_rrm_weapon"] == primary
		&& ( "cf_soldier_rrm_uid" in scope )
		&& scope["cf_soldier_rrm_uid"] == weaponUid
		&& ( "cf_soldier_rrm_state" in scope )
		&& scope["cf_soldier_rrm_state"] == ownableState;
	if ( ( "cf_soldier_rrm_weapon" in scope ) && !ownsCurrentState )
		cf_soldier_spawner.ReleaseSoldierReloadCompatibility( player, scope );

	if ( ownableState != null && typeof( ownableState ) == "table"
		&& ( "max_clip" in ownableState ) && ( "bot_reload_threshold" in ownableState ) )
	{
		if ( !( "cf_soldier_rrm_weapon" in scope ) )
		{
			scope["cf_soldier_rrm_weapon"] <- primary;
			scope["cf_soldier_rrm_uid"] <- weaponUid;
			scope["cf_soldier_rrm_state"] <- ownableState;
			scope["cf_soldier_rrm_reload_threshold"] <- ownableState["bot_reload_threshold"];
		}
		ownableState["bot_reload_threshold"] = ownableState["max_clip"];
	}

	local disabledButtons = NetProps.GetPropInt( player, "m_afButtonDisabled" );
	if ( ( disabledButtons & 8192 ) != 0 )
		NetProps.SetPropInt( player, "m_afButtonDisabled", disabledButtons & (~8192) );

	// Snapshot AFTER this pass has written, so a line that still shows
	// engineReserve disagreeing with reserveBullets is a real disagreement
	// rather than a mid-pass reading. Silent unless something moved.
	cf_soldier_spawner.LogSoldierReloadDiagnostics( player, scope, primary, rrmState, weaponUid,
		disabledOnEntry, "maintain" );
}

// Destroy inventory entities in place instead of calling DropItem first.
// DropItem creates a world pickup during native survivor conversion, which
// is the source of the loose pistols seen whenever soldiers are spawned.
cf_soldier_spawner.DestroySoldierInventoryWeapons <- function( player )
{
	if ( player == null || !player.IsValid() )
		return;

	cf_soldier_spawner.ReleaseSoldierReloadCompatibility( player );

	if ( player.ValidateScriptScope() )
	{
		local scope = player.GetScriptScope();
		if ( "cf_soldier_weapon_entity" in scope )
		{
			local trackedWeapon = scope["cf_soldier_weapon_entity"];
			if ( trackedWeapon != null && trackedWeapon.IsValid() )
				trackedWeapon.Kill();
			delete scope["cf_soldier_weapon_entity"];
		}
		// The dry-fire pistol is killed by the slot sweep below like anything
		// else in the inventory; drop the key with it so a later pass does not
		// find a handle to a destroyed entity and reason about it.
		if ( "cf_soldier_dry_sidearm" in scope )
			delete scope["cf_soldier_dry_sidearm"];
	}

	for ( local slot = 0; slot < 5; slot++ )
	{
		local heldWeapon = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( heldWeapon != null && heldWeapon.IsValid() )
			heldWeapon.Kill();
	}
}

// player_death is global, so keep the destructive path behind the same
// bot-and-soldier identity boundary used everywhere else. Never scan by
// proximity or classname: that could remove a real survivor's deliberately
// dropped weapon or a normal map pickup near the corpse.
cf_soldier_spawner.DestroyDeadSoldierWeapons <- function( player )
{
	if ( player == null || !player.IsValid() || !IsPlayerABot( player )
		|| !player.ValidateScriptScope() )
		return;

	local scope = player.GetScriptScope();
	if ( !( "cf_soldier_bot" in scope ) )
		return;

	cf_soldier_spawner.DestroySoldierInventoryWeapons( player );
}

// The defibrillator can return the bot with a normal survivor weapon (or
// no primary weapon at all). Clear every survivor inventory slot before
// restoring the one weapon belonging to this soldier instance; otherwise
// GiveItem can fail because the rebuilt survivor already occupies slot 0.
cf_soldier_spawner.RestoreSoldierWeapon <- function( player, weaponName, config )
{
	cf_soldier_spawner.DestroySoldierInventoryWeapons( player );
	player.GiveItem( weaponName );
	cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
}

// The class config behind a soldier's scope, or null if it has none or names
// a class that no longer exists. Saves every caller repeating the same two
// lookups, and keeps the "unknown class" answer in one place.
cf_soldier_spawner.GetSoldierConfigForScope <- function( scope )
{
	if ( scope == null || !( "cf_soldier_type" in scope ) )
		return null;

	local soldierType = scope["cf_soldier_type"];
	if ( !( soldierType in cf_soldier_spawner.soldier_configs ) )
		return null;

	return cf_soldier_spawner.soldier_configs[ soldierType ];
}

// Every weapon this soldier's class considers its own - the same pool
// PickWeaponForType rolls from, so "any rifle" for a Rifle Class soldier means
// exactly the four rifles it could have spawned with, and nothing else. There
// is deliberately no wider notion of "a rifle": an SMG is not one of the four,
// and a class that should accept one wants it added to its pool rather than
// inferred from the classname here.
cf_soldier_spawner.GetSoldierClassWeapons <- function( config )
{
	if ( ( "weapons" in config ) && config.weapons.len() > 0 )
		return config.weapons;
	return ( "weapon" in config ) ? [ config.weapon ] : [];
}

// Second-choice weapons a disarmed follower of this class will settle for -
// see weapons_fallback in the class config. Empty for a class that has no
// lesser version of what it carries.
cf_soldier_spawner.GetSoldierFallbackWeapons <- function( config )
{
	if ( ( "weapons_fallback" in config ) && config.weapons_fallback.len() > 0 )
		return config.weapons_fallback;
	return [];
}

// [External-addon provenance: Left 4 Bots 2 Workshop 3022416274,
// left4bots_ai.nut::BotThink_Pickup/BotUpdatePickupToSearch, inspected
// 2026-09-02.]
//
// The exp7 live trace caught Special Class holding a loaded Grenade Launcher
// and then trading it for Scouts #706/#602/#705/#709. L4B2 retains an active
// pickup in MoveEnt even after its search table changes (its source explicitly
// says it will "stick to it"), while its preference scan can add Scout again
// whenever its inventory reader fails to recognise this team-4 primary.
//
// Block that one observed out-of-class intermediate at every L4B2 boundary:
// filter Scout from this follower's primary preferences, remove it from the
// current search, and cancel a Scout pickup MOVE. If the close-range pickup won
// the race already, drop the Scout so the normal tracked-weapon reclaim below
// can recover the Grenade Launcher. The original per-bot preference object is
// retained by reference and restored when following ends. Marksman Class exits
// before any of this because Scout is in its configured weapon pool.
cf_soldier_spawner.RejectOutOfClassFollowerPrimary <- function( player, scope, config, trackedWeapon )
{
	if ( player == null || !player.IsValid() || scope == null || config == null
		|| !( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] ) )
		return false;

	local scoutName = "weapon_sniper_scout";
	foreach ( wanted in cf_soldier_spawner.GetSoldierClassWeapons( config ) )
	{
		if ( wanted == scoutName )
			return false;
	}
	foreach ( wanted in cf_soldier_spawner.GetSoldierFallbackWeapons( config ) )
	{
		if ( wanted == scoutName )
			return false;
	}

	local scoutId = null;
	if ( ( "Left4Utils" in getroottable() )
		&& ( "WeaponId" in ::Left4Utils )
		&& ( "weapon_sniper_scout" in ::Left4Utils.WeaponId ) )
		scoutId = ::Left4Utils.WeaponId.weapon_sniper_scout;

	if ( scoutId != null )
	{
		if ( ( "WeaponsToSearch" in scope )
			&& typeof( scope["WeaponsToSearch"] ) == "table"
			&& scoutId in scope["WeaponsToSearch"] )
			delete scope["WeaponsToSearch"][ scoutId ];

		if ( ( "WeapPref" in scope )
			&& ( typeof( scope["WeapPref"] ) == "array" || typeof( scope["WeapPref"] ) == "table" )
			&& scope["WeapPref"].len() > 0 )
		{
			local primaryPrefs = scope["WeapPref"][0];
			if ( typeof( primaryPrefs ) == "array" || typeof( primaryPrefs ) == "table" )
			{
				local filtered = {};
				local removedScout = false;
				foreach ( tier, list in primaryPrefs )
				{
					if ( typeof( list ) != "array" )
					{
						filtered[tier] <- list;
						continue;
					}

					local filteredTier = [];
					foreach ( index, preference in list )
					{
						if ( index > 0 && preference == scoutId )
						{
							removedScout = true;
							continue;
						}
						filteredTier.append( preference );
					}
					filtered[tier] <- filteredTier;
				}

				if ( removedScout )
				{
					if ( !( "cf_soldier_l4b_primary_preferences" in scope ) )
						scope["cf_soldier_l4b_primary_preferences"] <- primaryPrefs;
					scope["WeapPref"][0] = filtered;
				}
			}
		}

		local moveTarget = ( "MoveEnt" in scope ) ? scope["MoveEnt"] : null;
		local constants = getconsttable();
		if ( moveTarget != null && moveTarget.IsValid()
			&& moveTarget.GetClassname() == scoutName
			&& ( "MoveType" in scope )
			&& ( "AI_MOVE_TYPE" in constants )
			&& ( "Pickup" in constants["AI_MOVE_TYPE"] )
			&& scope["MoveType"] == constants["AI_MOVE_TYPE"].Pickup
			&& ( "BotMoveReset" in scope )
			&& typeof( scope["BotMoveReset"] ) == "function" )
			scope.BotMoveReset();
	}

	local heldScout = cf_soldier_spawner.FindSoldierWeapon( player, scoutName );
	if ( heldScout == null || !heldScout.IsValid() )
		return false;

	player.DropItem( "weapon_sniper_scout" );
	local expectedName = ( trackedWeapon != null && trackedWeapon.IsValid() )
		? trackedWeapon.GetClassname()
		: ( ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : "class weapon" );
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
		+ " rejected out-of-class Scout and retained " + expectedName + "." );
	return true;
}

// The class-appropriate primary this soldier is holding, or null.
//
// includeFallback decides which question is being asked, and both are needed:
//
//   false - "is it carrying a weapon it actually wants?" Used to decide
//           whether to go looking, and to know when a trade-up is finished.
//   true  - "is it carrying anything of its class at all?" Used to decide
//           whether it counts as unarmed, and to adopt whatever it found.
//
// A follower holding an SMG is armed but still shopping; the two answers
// differ for exactly that soldier, which is the whole point.
//
// v2.3.0 adds requireAmmo, a third question that only the errand scan asks:
// "is it carrying a class weapon it can actually FIRE?" A dry rifle is still a
// rifle by the two tests above, so without this a depleted follower would look
// fully armed and never go looking for ammunition or a replacement. Off by
// default, because every other caller is asking about ownership - which weapon
// belongs to this soldier - and that question is not affected by how much is
// left in it.
cf_soldier_spawner.FindHeldClassWeapon <- function( player, config, includeFallback = true, requireAmmo = false )
{
	local pool = cf_soldier_spawner.GetSoldierClassWeapons( config );
	local fallback = includeFallback
		? cf_soldier_spawner.GetSoldierFallbackWeapons( config ) : [];
	if ( pool.len() == 0 && fallback.len() == 0 )
		return null;

	for ( local slot = 0; slot < 5; slot++ )
	{
		local held = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( held == null || !held.IsValid() )
			continue;
		if ( requireAmmo && cf_soldier_spawner.SoldierWeaponIsDry( player, held ) )
			continue;

		local classname = held.GetClassname();
		foreach ( wanted in pool )
		{
			if ( classname == wanted )
				return held;
		}
		foreach ( wanted in fallback )
		{
			if ( classname == wanted )
				return held;
		}
	}
	return null;
}

// Release the per-bot primary choice this addon temporarily installs in Left
// 4 Bots 2 while a soldier is following. Preserve an earlier `use` command if
// one existed before Finale Soldiers took ownership; an adopted survivor can
// outlive this addon's identity, so simply leaving our value behind would make
// that ordinary bot keep the soldier's last weapon preference forever.
cf_soldier_spawner.ReleaseLeft4BotsPrimaryChoice <- function( scope )
{
	if ( scope == null )
		return;

	if ( "cf_soldier_l4b_primary_preferences" in scope )
	{
		if ( ( "WeapPref" in scope )
			&& ( typeof( scope["WeapPref"] ) == "array" || typeof( scope["WeapPref"] ) == "table" )
			&& scope["WeapPref"].len() > 0 )
			scope["WeapPref"][0] = scope["cf_soldier_l4b_primary_preferences"];
		delete scope["cf_soldier_l4b_primary_preferences"];
	}

	if ( !( "cf_soldier_l4b_primary_captured" in scope ) )
		return;

	if ( ( "UseWeapons" in scope ) && typeof( scope["UseWeapons"] ) == "table" )
	{
		local choices = scope["UseWeapons"];
		if ( ( "cf_soldier_l4b_primary_had_value" in scope )
			&& scope["cf_soldier_l4b_primary_had_value"] )
			choices[0] <- scope["cf_soldier_l4b_primary_previous"];
		else if ( 0 in choices )
			delete choices[0];
	}

	// L4B2 rebuilds this table in its inventory-manager pass. Clearing the old
	// scan result makes the restored choice take effect on that pass instead of
	// leaving one already-selected soldier weapon queued in the meantime.
	if ( ( "WeaponsToSearch" in scope ) && typeof( scope["WeaponsToSearch"] ) == "table" )
		scope["WeaponsToSearch"].clear();

	delete scope["cf_soldier_l4b_primary_captured"];
	delete scope["cf_soldier_l4b_primary_had_value"];
	if ( "cf_soldier_l4b_primary_previous" in scope )
		delete scope["cf_soldier_l4b_primary_previous"];
	if ( "cf_soldier_l4b_primary_id" in scope )
		delete scope["cf_soldier_l4b_primary_id"];
}

// [External-addon provenance: Left 4 Bots 2 Workshop 3022416274,
// left4bots_ai.nut::BotUpdatePickupToSearch, inspected 2026-09-01.]
//
// L4B2 stores the primary selected by its `use` command in UseWeapons[0]. Its
// inventory scan offers no competing primary while that value matches the gun
// already held. The live exp5 trace showed the exact conflict this prevents:
// Rifle Class equipped a loaded SMG or AK, then an independently-created Scout
// replaced it; our class scan rejected the Scout and armed the soldier again,
// and the pair repeated around the same weapon pile.
//
// Apply L4B2's own per-bot choice contract to the class-approved weapon Finale
// Soldiers has already adopted. No L4B2 globals or user settings are changed,
// ordinary survivor bots are untouched, and every access is feature-detected.
// If the class weapon disappears, retain its last approved ID: L4B2 then seeks
// only that weapon instead of choosing an out-of-class intermediate. A valid
// scavenged replacement updates the choice on the same guard pass.
cf_soldier_spawner.MaintainLeft4BotsPrimaryChoice <- function( player, scope, weapon )
{
	local following = scope != null && ( "cf_soldier_following" in scope )
		&& scope["cf_soldier_following"];
	if ( !following )
	{
		cf_soldier_spawner.ReleaseLeft4BotsPrimaryChoice( scope );
		return;
	}

	if ( player == null || !player.IsValid() || weapon == null || !weapon.IsValid() )
		return;
	if ( !( "Left4Utils" in getroottable() )
		|| !( "UseWeapons" in scope )
		|| typeof( scope["UseWeapons"] ) != "table" )
		return;

	local weaponId = null;
	try
	{
		weaponId = ::Left4Utils.GetWeaponId( weapon );
	}
	catch ( error )
	{
		return;
	}
	if ( weaponId == null || weaponId <= 0 )
		return;

	local choices = scope["UseWeapons"];
	if ( ( "cf_soldier_l4b_primary_id" in scope )
		&& scope["cf_soldier_l4b_primary_id"] == weaponId
		&& ( 0 in choices ) && choices[0] == weaponId )
		return;

	if ( !( "cf_soldier_l4b_primary_captured" in scope ) )
	{
		scope["cf_soldier_l4b_primary_captured"] <- true;
		scope["cf_soldier_l4b_primary_had_value"] <- ( 0 in choices );
		if ( scope["cf_soldier_l4b_primary_had_value"] )
			scope["cf_soldier_l4b_primary_previous"] <- choices[0];
	}

	choices[0] <- weaponId;
	scope["cf_soldier_l4b_primary_id"] <- weaponId;
	if ( ( "WeaponsToSearch" in scope ) && typeof( scope["WeaponsToSearch"] ) == "table" )
		scope["WeaponsToSearch"].clear();

	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
		+ " locked Left 4 Bots 2 primary choice to " + weapon.GetClassname() + " (id=" + weaponId + ")." );
}

// A follower that has armed itself keeps what it found. Rewrites the two keys
// that define which weapon belongs to this soldier instance, so everything
// downstream follows without knowing a swap happened.
//
// cf_soldier_weapon is read live rather than captured at spawn - by the
// cross-map carryover write, RecordDeadSoldier, the defib restore, and the
// adopted-soldier loadout check - so updating it here is enough for a
// scavenged weapon to survive death, revival and the trip to the next chapter.
// The per-weapon ammo table, the unlimited-ammo top-up and the laser sight bit
// are all keyed off the same value and follow for free.
//
// Followers only. A soldier holding a post keeps the weapon it was issued for
// its whole life, which is the long-standing rule and the reason nothing else
// in this addon ever lets a soldier's weapon change.
cf_soldier_spawner.AdoptScavengedSoldierWeapon <- function( player, scope, config )
{
	if ( !cf_soldier_spawner.follower_weapon_scavenge )
		return null;
	if ( !( ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"] ) )
		return null;

	local found = cf_soldier_spawner.FindHeldClassWeapon( player, config );
	if ( found == null )
		return null;

	local previous = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : null;
	local previousEntity = ( "cf_soldier_weapon_entity" in scope ) ? scope["cf_soldier_weapon_entity"] : null;
	local classname = found.GetClassname();

	scope["cf_soldier_weapon"] <- classname;
	scope.rawset( "cf_soldier_weapon_entity", found );

	// A weapon taken off the floor brings its own upgrades and nothing else.
	//
	// cf_soldier_has_laser is a permanent scope flag and UpdateSoldierLaserSight
	// re-asserts it onto whichever weapon the soldier is holding at the time.
	// That is right for the entity churn this addon causes itself - a refill, a
	// defib restore and a disarm recovery all destroy and recreate the same
	// issued weapon - but a scavenged replacement is a different weapon that was
	// never upgraded. Live-reported 2026-09-02: a follower emptied a laser-sighted
	// primary, armed itself from the floor, and the replacement arrived wearing a
	// laser sight it never picked up.
	//
	// Read the adopted weapon's own bit instead, and clear the scan throttle so a
	// soldier still standing at an upgrade box can earn one again honestly on the
	// next pass. Re-adopting the SAME entity - a soldier taking its own dropped
	// weapon back after a pin - is not a swap and keeps what that weapon carries.
	if ( found != previousEntity )
	{
		local earned = false;
		try
		{
			earned = ( NetProps.GetPropInt( found, "m_upgradeBitVec" )
				& cf_soldier_spawner.UPGRADE_LASER_SIGHT ) != 0;
		}
		catch ( error )
		{
			// A modded weapon entity may not carry the upgrade field at all.
			// Treat that as no laser rather than keeping one it cannot show.
		}
		scope["cf_soldier_has_laser"] <- earned;
		scope["cf_soldier_next_laser_check"] <- 0.0;
	}

	if ( previous != classname )
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
			+ " armed itself with a " + classname + " (was carrying a " + previous + ")." );

	return found;
}

// Did this soldier's weapon cease to exist, as opposed to being lying on the
// floor or in somebody's hands? The engine destroys a weapon it discards - a
// dry M60 is the one case that matters - and there is then nothing in the
// world to walk back to, which is a different problem from being disarmed.
//
// Stricter than FindDroppedSoldierWeapon, which also returns null for a weapon
// somebody is carrying. That difference is the whole point: a carried weapon
// is gone from this soldier but still exists, and the soldier can go and find
// another one instead of being handed a replacement.
cf_soldier_spawner.IsSoldierWeaponDestroyed <- function( scope, weaponName )
{
	if ( !( "cf_soldier_weapon_entity" in scope ) )
		return true;

	local tracked = scope["cf_soldier_weapon_entity"];
	if ( tracked == null || !tracked.IsValid() )
		return true;

	// Pointing at something else entirely means the original is gone too.
	return tracked.GetClassname() != weaponName;
}

// Is this soldier's weapon missing because it SPENT itself, rather than
// because something took it?
//
// Only one weapon can do this. L4D2 discards an M60 the moment its belt runs
// out, because it cannot reload from reserve, and under unlimited ammo this
// addon has always answered that with a fresh one. The distinction matters
// because every other cause is a disarm, and a disarm is dealt with by walking
// back to the weapon or finding another - neither of which makes any sense for
// a weapon that spent itself.
//
// Two shapes of the same event, because the engine is not consistent about
// which one you see on a given pass:
//
//   the weapon no longer exists at all - already cleaned up
//   the weapon is on the ground with an empty clip - a spent belt, mid-cleanup
//
// A LOADED M60 on the ground is something else entirely: an outside addon
// dropped it, and it is retrieved like any other weapon. The drop addons leave
// a bot's clip untouched, so the two are reliably distinguishable.
cf_soldier_spawner.IsSoldierAmmoRefill <- function( scope, weaponName )
{
	if ( !cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope ) || weaponName != "weapon_rifle_m60" )
		return false;

	if ( cf_soldier_spawner.IsSoldierWeaponDestroyed( scope, weaponName ) )
		return true;

	local dropped = cf_soldier_spawner.FindDroppedSoldierWeapon( scope, weaponName );
	if ( dropped == null )
		return false; // exists, but somebody is carrying it - that is a theft

	try { return NetProps.GetPropInt( dropped, "m_iClip1" ) <= 0; }
	catch ( error ) { return false; }
}

cf_soldier_spawner.FindSoldierWeapon <- function( player, weaponName )
{
	// Inventory membership is the ownership boundary. GetActiveWeapon may keep
	// returning a valid entity after another survivor won a same-tick Use race
	// for that loose weapon. Accepting that active-only handle prevents missing-
	// weapon recovery forever and leaves the loser with an invisible gun.
	for ( local slot = 0; slot < 5; slot++ )
	{
		local heldWeapon = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( heldWeapon != null && heldWeapon.IsValid() && heldWeapon.GetClassname() == weaponName )
			return heldWeapon;
	}

	return null;
}

//-----------------------------------------------------
// Losing the weapon to another addon
//-----------------------------------------------------
// A soldier is meant to carry exactly one weapon for its whole life, and this
// addon is careful never to let one become a world pickup (see
// DestroySoldierInventoryWeapons). Other addons are not bound by that. The
// drop-on-immobilization family - "Current Item Drop on Immobilization" is the
// one this was written against - listens for pins, incapacitation and ledge
// grabs and calls DropItem on the victim. Our soldiers pass its filter: it
// gates on IsSurvivor() only, so bot-ness and team 4 do not exempt them.
//
// The visible result is not "an unarmed soldier". A survivor model takes its
// whole animation set from the active weapon, so a survivor holding NOTHING
// has no activity to play at all and T-poses, sliding along its move vector.
// Live-reported 2026-08-11 for stationary and following soldiers alike.
//
// Worth noting that the drop addon already solves this for real players and
// simply cannot for ours: its default blacklist is "pistol,pistol_magnum",
// i.e. it deliberately never takes your sidearm, so a human always keeps
// something in hand. A soldier is given one weapon and no sidearm, so there is
// nothing left to fall back to. EnsureSoldierStopgapSidearm restores exactly
// the invariant that blacklist assumes.
//
// Three steps, in order, none of which involve walking anywhere:
//
//   1. EnsureSoldierStopgapSidearm - a pistol the instant the hands are empty.
//      Ends the T-pose in the same tick and takes all urgency out of 2 and 3.
//   2. TryReclaimDroppedSoldierWeapon - hand the soldier back the exact entity
//      it dropped, in place, if it is still lying within arm's reach.
//   3. RegrantSoldierWeapon - destroy the dropped entity and issue a fresh one
//      carrying the ammo the dropped one had.
//
// Deliberately NOT a walk-to-and-collect errand. That is a real option and the
// primitives exist (see errands.nut), but a stationary soldier's entire
// movement model is the walk-back state machine in CFSoldierGuardThink, which
// treats every position that is not its post as an error to correct - it
// issues its own competing BOT_CMD_MOVE, counts distance-to-post progress for
// stall detection, and hard-teleports home when that stalls. Retrieval on foot
// needs that machine taught a second, temporary destination, and none of this
// bug needs it: DropItem throws the weapon a short distance in front of the
// player, so a soldier pinned at its post is already standing over it.

// A soldier with no usable weapon T-poses. Give it a pistol the moment that
// happens, and remember the entity so the same pistol can be taken back once
// the real weapon returns (a soldier carries one weapon, not a weapon and a
// sidearm). Utility items such as a first-aid kit do not count as weapons here:
// an emptied M60 disappears while those items remain in the inventory.
//
// Held off for weapon_stopgap_after_ticks passes, because "no weapon in
// inventory" is not only the drop case. L4D2 discards an M60 the moment it
// runs dry - it cannot reload from reserve - so under unlimited ammo an MG
// soldier is briefly weaponless every time it empties a belt, and has been
// since long before any of this existed. Recovery puts the weapon back on the
// very next pass in that case, so issuing a pistol on sight would add a
// visible sidearm flash and a weapon-switch animation to a routine reload.
// One pass of grace costs nothing (the guard think runs at 0.05s while a
// soldier is pinned, which is the case that actually matters) and keeps the
// pistol for the situations where the weapon really is not coming straight
// back.
// A follower remains native team-2 AI while scavenging. If it starts healing,
// let that committed action finish; switching to the stopgap pistol every
// guard tick cancels the heal and makes the AI retry forever.
cf_soldier_spawner.SoldierIsActivelyUsingFirstAid <- function( player )
{
	if ( player == null || !player.IsValid() )
		return false;

	local active = player.GetActiveWeapon();
	if ( active == null || !active.IsValid() || active.GetClassname() != "weapon_first_aid_kit" )
		return false;

	try { return ( player.GetButtonMask() & cf_soldier_spawner.IN_ATTACK ) != 0; }
	catch ( error ) { return false; }
}

cf_soldier_spawner.EnsureSoldierStopgapSidearm <- function( player, scope )
{
	local missingTicks = ( "cf_soldier_missing_weapon_ticks" in scope )
		? scope["cf_soldier_missing_weapon_ticks"] : 0;
	if ( missingTicks < cf_soldier_spawner.weapon_stopgap_after_ticks )
		return;
	if ( cf_soldier_spawner.SoldierIsActivelyUsingFirstAid( player ) )
		return;

	if ( ( "cf_soldier_stopgap_weapon" in scope ) && scope["cf_soldier_stopgap_weapon"] != null
		&& scope["cf_soldier_stopgap_weapon"].IsValid() )
	{
		player.SwitchToItem( scope["cf_soldier_stopgap_weapon"].GetClassname() );
		return;
	}

	for ( local slot = 0; slot < 5; slot++ )
	{
		local held = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( held == null || !held.IsValid() )
			continue;
		local classname = held.GetClassname();
		if ( classname == "weapon_pistol" || classname == "weapon_pistol_magnum" )
		{
			scope["cf_soldier_stopgap_weapon"] <- held;
			player.SwitchToItem( classname );
			return;
		}
	}

	player.GiveItem( "pistol" );

	local given = cf_soldier_spawner.FindSoldierWeapon( player, "weapon_pistol" );
	scope["cf_soldier_stopgap_weapon"] <- ( given != null && given.IsValid() ) ? given : null;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
		+ " lost its weapon to something outside this addon - gave it a stopgap pistol." );
}

// Take the stopgap pistol back once the soldier is holding its own weapon
// again. Killed by the recorded handle rather than by scanning again: the
// sidearm-only scan above records the exact entity it adopted or created.
cf_soldier_spawner.ClearSoldierStopgapSidearm <- function( player, scope )
{
	if ( !( "cf_soldier_stopgap_weapon" in scope ) )
		return;

	local pistol = scope["cf_soldier_stopgap_weapon"];
	if ( pistol != null && pistol.IsValid() )
		pistol.Kill();

	delete scope["cf_soldier_stopgap_weapon"];
}

//-----------------------------------------------------
// Running dry (v2.3.0)
//-----------------------------------------------------
// The pistol a soldier switches to when its own weapon is empty.
//
// Deliberately a SECOND key rather than a reuse of cf_soldier_stopgap_weapon,
// and the distinction is not cosmetic. The stopgap pistol covers empty HANDS,
// and HandleSoldierAmmo destroys it the moment the soldier is holding its own
// weapon again. A soldier with a dry rifle IS holding its own weapon - so
// routing this through the stopgap key would grant a pistol and destroy it on
// alternating passes, forever.
//
// The empty primary is kept, not dropped. It is still the weapon that belongs
// to this soldier (cf_soldier_weapon, the cross-map carryover, the defib
// restore and the laser bit are all keyed off it), and finding ammunition has
// to be able to bring it back into use.
cf_soldier_spawner.EnsureSoldierDrySidearm <- function( player, scope )
{
	if ( cf_soldier_spawner.SoldierIsActivelyUsingFirstAid( player ) )
		return;

	if ( ( "cf_soldier_dry_sidearm" in scope ) && scope["cf_soldier_dry_sidearm"] != null
		&& scope["cf_soldier_dry_sidearm"].IsValid() )
	{
		// Already carrying one. Make sure it is what the soldier is actually
		// holding - the engine re-selects a weapon on a reload, a team change
		// and a BOT_CMD_RESET, and an empty rifle in hand is the T-pose-
		// adjacent state this exists to prevent.
		local active = player.GetActiveWeapon();
		if ( active != null && active.IsValid()
			&& cf_soldier_spawner.SoldierWeaponIsDry( player, active ) )
			player.SwitchToItem( "weapon_pistol" );
		return;
	}

	// Never take a sidearm off something else. A soldier that already has a
	// pistol from any source - the stopgap path, an outside addon, ManaCat's
	// inventory sync - adopts that one instead of stacking a second.
	for ( local slot = 0; slot < 5; slot++ )
	{
		local held = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( held == null || !held.IsValid() )
			continue;
		local classname = held.GetClassname();
		if ( classname == "weapon_pistol" || classname == "weapon_pistol_magnum" )
		{
			scope["cf_soldier_dry_sidearm"] <- held;
			player.SwitchToItem( classname );
			return;
		}
	}

	player.GiveItem( "pistol" );

	local given = cf_soldier_spawner.FindSoldierWeapon( player, "weapon_pistol" );
	scope["cf_soldier_dry_sidearm"] <- ( given != null && given.IsValid() ) ? given : null;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
		+ " ran its " + ( ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : "weapon" )
		+ " dry - switched to a pistol." );
}

// Retire the dry-fire pistol once the soldier has something to shoot again.
// Killed by the recorded handle, never by classname - the same rule the rest
// of this file follows, and the reason a pistol picked up from elsewhere is
// adopted above rather than duplicated.
cf_soldier_spawner.ClearSoldierDrySidearm <- function( player, scope, switchTo = null )
{
	if ( !( "cf_soldier_dry_sidearm" in scope ) )
		return;

	// Switch away BEFORE destroying it, or the engine picks the soldier's next
	// weapon for it at the moment the pistol disappears. Same ordering the
	// stopgap retirement uses.
	if ( switchTo != null )
		player.SwitchToItem( switchTo );

	local pistol = scope["cf_soldier_dry_sidearm"];
	if ( pistol != null && pistol.IsValid() )
		pistol.Kill();

	delete scope["cf_soldier_dry_sidearm"];
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
		+ " has ammunition again - put the pistol away." );
}

// The soldier's own weapon, lying on the floor where something else dropped
// it, or null. Identified only by the entity handle recorded in PrepareWeapon
// - never by classname or proximity, which would happily match a real
// survivor's deliberately dropped gun or an ordinary map pickup.
cf_soldier_spawner.FindDroppedSoldierWeapon <- function( scope, weaponName )
{
	if ( !( "cf_soldier_weapon_entity" in scope ) )
		return null;

	local dropped = scope["cf_soldier_weapon_entity"];
	if ( dropped == null || !dropped.IsValid() )
		return null;
	if ( dropped.GetClassname() != weaponName )
		return null;

	// A carried weapon is parented to whoever is holding it, so a null move
	// parent is what distinguishes one on the floor from one already picked up
	// by somebody else. Same test IsValidErrandPickup uses.
	if ( dropped.GetMoveParent() != null )
		return null;

	return dropped;
}

// Why FindDroppedSoldierWeapon came back empty, for the debug log only.
// "carried clip=-1" is the symptom of a dropped weapon that could not be
// identified, and therefore could not be cleaned up - the difference between
// a handle that went stale on our side and a weapon somebody else walked off
// with decides which of those is worth fixing, and guessing between them once
// already cost a build.
cf_soldier_spawner.DescribeMissingDroppedWeapon <- function( scope, weaponName )
{
	if ( !( "cf_soldier_weapon_entity" in scope ) )
		return "never tracked";

	local dropped = scope["cf_soldier_weapon_entity"];
	if ( dropped == null )
		return "handle null";
	if ( !dropped.IsValid() )
		return "handle invalid - the entity was destroyed";
	if ( dropped.GetClassname() != weaponName )
		return "handle points at a " + dropped.GetClassname();
	if ( dropped.GetMoveParent() != null )
		return "somebody else is carrying it";

	return "unknown";
}

// Hand the dropped entity straight back with a Use input fired from the
// soldier onto it. No aim, no button emulation, no move order - the same
// primitive RunErrandPickup uses for a medkit, and the same one the drop addon
// itself uses to give a weapon back to a player who walks over it.
//
// Returns true while the attempt is still in flight. The engine moves the item
// into the inventory on its own tick, so success is never known here; it is
// confirmed by the next pass finding the weapon in inventory. If it has not
// landed by weapon_reclaim_window the caller gives up and re-issues instead,
// so a Use that never registers cannot leave a soldier on a pistol forever.
cf_soldier_spawner.TryReclaimDroppedSoldierWeapon <- function( player, scope, weaponName, now )
{
	local dropped = cf_soldier_spawner.FindDroppedSoldierWeapon( scope, weaponName );
	if ( dropped == null )
		return false;

	local range = cf_soldier_spawner.weapon_reclaim_range;
	if ( ( dropped.GetOrigin() - player.GetOrigin() ).LengthSqr() > range * range )
		return false;

	if ( !( "cf_soldier_reclaim_until" in scope ) || scope["cf_soldier_reclaim_until"] <= 0.0 )
		scope["cf_soldier_reclaim_until"] <- now + cf_soldier_spawner.weapon_reclaim_window;
	else if ( now >= scope["cf_soldier_reclaim_until"] )
		return false;

	local nextUse = ( "cf_soldier_reclaim_next_use" in scope ) ? scope["cf_soldier_reclaim_next_use"] : 0.0;
	if ( now >= nextUse )
	{
		scope["cf_soldier_reclaim_next_use"] <- now + cf_soldier_spawner.weapon_reclaim_use_cooldown;
		DoEntFire( "!self", "Use", "", 0, player, dropped );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
			+ " is reclaiming its dropped " + weaponName + " in place." );
	}

	return true;
}

// Last resort: destroy whatever is left of the old weapon and issue a fresh
// one. RestoreSoldierWeapon clears the whole inventory first, which is what
// removes both the dropped entity (held by the same cf_soldier_weapon_entity
// handle) and the stopgap pistol in one pass.
//
// Ammo is carried over from the dropped entity rather than reset, so getting
// pinned is not a free reload. The drop addon writes a bot's reserve onto the
// weapon as m_iExtraPrimaryAmmo and leaves a bot's clip alone, so the values
// read here are the real ones. Under unlimited ammo this hardly matters - the
// reserve is topped back up on the next pass anyway - but under
// remove_on_empty it is the difference between an honest recovery and an
// exploit, and it is also what lets a genuinely dry weapon stay dry and
// retire the soldier through the normal depletion path.
cf_soldier_spawner.RegrantSoldierWeapon <- function( player, scope, weaponName, config )
{
	local carriedClip = -1;
	local carriedReserve = -1;

	local dropped = cf_soldier_spawner.FindDroppedSoldierWeapon( scope, weaponName );
	// Read the reason NOW, while the scope still describes the weapon that was
	// lost. RestoreSoldierWeapon below deletes cf_soldier_weapon_entity and
	// PrepareWeapon writes the replacement into it, so asking afterwards would
	// describe the new weapon and report nothing useful.
	local missingReason = ( dropped == null )
		? cf_soldier_spawner.DescribeMissingDroppedWeapon( scope, weaponName ) : null;

	// Whether the old weapon is about to be destroyed, which is NOT the same
	// question as whether FindDroppedSoldierWeapon found it. That one refuses
	// a weapon somebody else is holding, so it is never taken back out of
	// their hands by the Use handover; DestroySoldierInventoryWeapons has no
	// such scruple and kills the tracked entity wherever it is.
	//
	// That difference is deliberate and confirmed wanted (2026-08-11): a
	// soldier's weapon is not part of the map's loot, and a survivor who picks
	// one up loses it when the soldier is re-armed. It only ever affects a
	// weapon this addon created and handed to a soldier. Recorded here because
	// the log used to claim nothing was destroyed in exactly this case, which
	// was the reverse of the truth.
	local trackedWillDie = ( "cf_soldier_weapon_entity" in scope )
		&& scope["cf_soldier_weapon_entity"] != null
		&& scope["cf_soldier_weapon_entity"].IsValid();

	if ( dropped != null )
	{
		try
		{
			carriedClip = NetProps.GetPropInt( dropped, "m_iClip1" );
			carriedReserve = NetProps.GetPropInt( dropped, "m_iExtraPrimaryAmmo" );
		}
		catch ( error )
		{
			// Both are standard weapon fields, but never let a modded weapon
			// entity turn a recovery into no weapon at all - fall through to
			// the fresh loadout below.
			carriedClip = -1;
			carriedReserve = -1;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] could not read carried ammo off a dropped "
				+ weaponName + ": " + error );
		}
	}

	cf_soldier_spawner.RestoreSoldierWeapon( player, weaponName, config );
	player.SwitchToItem( weaponName );

	// Unlimited ammo restores a full loadout by design (this is also the
	// long-standing behaviour for an emptied M60, generalised to every class),
	// so only remove_on_empty needs the carried values written back.
	if ( !cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope ) && carriedClip >= 0 )
	{
		local weapon = cf_soldier_spawner.FindSoldierWeapon( player, weaponName );
		if ( weapon != null && weapon.IsValid() )
		{
			NetProps.SetPropInt( weapon, "m_iClip1", carriedClip );
			local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
			if ( ammoType >= 0 && carriedReserve >= 0 )
				NetProps.SetPropIntArray( player, "m_iAmmo", carriedReserve, ammoType );
		}
	}

	local outcome;
	if ( missingReason == null )
		outcome = "carried clip=" + carriedClip + ", reserve=" + carriedReserve + "; old one destroyed";
	else if ( trackedWillDie )
		outcome = "no ammo carried over, old one destroyed anyway - " + missingReason;
	else
		outcome = "no ammo carried over and NOTHING DESTROYED - " + missingReason;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
		+ " was re-issued a fresh " + weaponName + " (" + outcome + ")." );
}

// Everything above, in order, for one soldier that has no weapon this tick.
// Returns true once the soldier is holding its own weapon again or is still
// trying; false means recovery is switched off or genuinely could not run, and
// the caller falls back to its own missing-weapon handling.
//
// The pinned/incapacitated gate exists because the drop addon's whole point is
// that being immobilized costs you your weapon. Recovering the primary the
// instant it is taken would make it a no-op against soldiers; recovering it on
// release keeps the intent and still fixes the bug, because the stopgap pistol
// above has already dealt with the T-pose. weapon_recovery_while_pinned turns
// that off for anyone who would rather the soldier were never disarmed at all.
cf_soldier_spawner.RecoverMissingSoldierWeapon <- function( player, scope, weaponName, config, now )
{
	if ( !cf_soldier_spawner.weapon_recovery )
		return false;

	// An ammo refill is answered on this very pass and never involves a
	// pistol. Handled before anything else for that reason: there is no
	// window to cover, so covering one only produces a visible sidearm flash
	// and a weapon-switch animation every time an MG soldier empties a belt.
	//
	// Live-reported 2026-08-11: "when the belt ran out, i have a glimpse of t
	// pose then he switched to pistol then fresh m60". Both halves of that are
	// this function arriving too late. weapon_stopgap_after_ticks was meant to
	// hold the pistol back long enough for the refill to win the race, which
	// was the wrong shape of fix - it made the pistol late instead of making
	// the refill early, and left the empty-handed passes in between showing as
	// a T-pose.
	if ( cf_soldier_spawner.IsSoldierAmmoRefill( scope, weaponName ) )
	{
		cf_soldier_spawner.RegrantSoldierWeapon( player, scope, weaponName, config );
		scope["cf_soldier_reclaim_until"] <- 0.0;
		scope["cf_soldier_recovery_since"] <- 0.0;
		return true;
	}

	cf_soldier_spawner.EnsureSoldierStopgapSidearm( player, scope );

	// A follower is disarmed the way a real survivor is: it keeps the pistol
	// and goes and finds a weapon, rather than being handed a replacement.
	// Nothing is destroyed and nothing is issued here - UpdateFollowerErrands
	// walks it to a class-appropriate weapon, and AdoptScavengedSoldierWeapon
	// records whatever it comes back holding.
	//
	// It was worth checking whether native AI would just do this on its own,
	// since a follower is an ordinary team-2 survivor bot. It does not.
	// Probe-tested 2026-08-11 with recovery disabled for followers: "doesn't
	// pick up the weapon when after pinned just remained pistol even i lead
	// them to the dropped gun". Consistent with why the medkit errand had to
	// be written at all, and with Left 4 Bots 2's own pickup AI never running
	// on our soldiers - it loses the think slot to CFSoldierGuardThink.
	//
	// A follower that never finds a weapon keeps the pistol indefinitely. That
	// is the intended end state, not a failure: it is what a survivor does.
	// follower_errands is part of the condition because the errand system is
	// what does the scavenging. Without it there is nothing to walk the
	// follower to a weapon, and leaving it on the pistol would be a permanent
	// disarm rather than a survivor-like one - so it falls back to the
	// stationary behaviour and gets its weapon handed back instead. This also
	// covers the guard think switching follower errands off for the rest of
	// the session after an error, which would otherwise strand every follower.
	// A dry M60 under unlimited ammo is a REFILL, not a disarm, and must never
	// be answered by sending a follower shopping. L4D2 discards an M60 when
	// its belt runs out because it cannot reload from reserve, and "weapon
	// missing" is the only signal that reaches us - identical to what an
	// outside addon dropping it looks like. Without this test a Special Class
	// follower loses its M60 permanently the first time it empties one, since
	// almost no map has another lying about for it to find.
	//
	// Nothing to do with the drop addon: this fires with that addon disabled
	// too, and is the only way a soldier's weapon goes missing without one.
	// Keyed off the literal classname for the third time in this file - the
	// quirk belongs to the M60, not to Special Class, which can just as easily
	// be carrying a grenade launcher.
	//
	// Reinforcements temporarily use follower movement, but UpdateFollowerErrands
	// deliberately rejects cf_soldier_help_temp so they cannot carry map loot
	// away when they withdraw. Sending one through the follower branch here
	// therefore reports success forever while no errand can ever replace its
	// pistol. Let a helper continue into the posted-soldier reclaim/reissue path:
	// it first takes back the exact dropped entity, then restores its issued
	// class weapon if that entity is out of reach, destroyed, or being carried.
	local following = ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"];
	local temporaryHelp = ( "cf_soldier_help_temp" in scope ) && scope["cf_soldier_help_temp"];
	if ( following && !temporaryHelp && cf_soldier_spawner.follower_weapon_scavenge
		&& cf_soldier_spawner.follower_errands )
	{
		// Still reports success: the caller's remove_on_empty give-up must not
		// retire a follower that is deliberately walking around with a pistol.
		local followerTicks = ( "cf_soldier_missing_weapon_ticks" in scope )
			? scope["cf_soldier_missing_weapon_ticks"] : 0;
		if ( followerTicks > cf_soldier_spawner.weapon_stopgap_after_ticks )
			scope["cf_soldier_missing_weapon_ticks"] = cf_soldier_spawner.weapon_stopgap_after_ticks;

		scope["cf_soldier_reclaim_until"] <- 0.0;
		scope["cf_soldier_recovery_since"] <- 0.0;
		return true;
	}

	// Latched rather than read raw, because "pinned" is not one state - it is
	// five separate attacker props, and a Special Infected handing the
	// survivor from one to another passes through a moment where none of them
	// are set. A Charger is the case that shows it: m_carryAttacker clears on
	// the slam and m_pummelAttacker is set as the pummel begins, and this
	// think runs at 0.05s while a soldier is pinned, so a single frame in
	// between was enough for recovery to fire and hand the weapon back mid-
	// Charger. Live-reported 2026-08-11: "the weapon drops but the weapon goes
	// back to them when charger starts smashing them."
	//
	// weapon_recovery_pin_grace is deliberately far longer than that handoff
	// and far shorter than anything a player would read as a delay.
	local immobilized = player.IsIncapacitated() || player.IsHangingFromLedge()
		|| cf_soldier_spawner.GetPinnedAttacker( player ) != null;
	if ( immobilized )
		scope["cf_soldier_pin_seen"] <- now;

	local pinSeen = ( "cf_soldier_pin_seen" in scope ) ? scope["cf_soldier_pin_seen"] : 0.0;
	local pinnedRecently = pinSeen > 0.0
		&& ( now - pinSeen ) < cf_soldier_spawner.weapon_recovery_pin_grace;

	if ( !cf_soldier_spawner.weapon_recovery_while_pinned && ( immobilized || pinnedRecently ) )
	{
		// Not a failure - hold the recovery until the soldier is back on its
		// feet, and let nothing age while it waits.
		//
		// v1.6.9: the missing-weapon count is frozen here, at the point where
		// it has already done its one job of releasing the stopgap pistol.
		// Letting it run through a pin broke two separate things, because the
		// guard think ticks at 0.05s while a soldier is pinned: the give-up
		// below fired about two seconds into any pin, so recovery stood down
		// before it had attempted anything even once and the soldier kept the
		// pistol for good; and the remove_on_empty branch in the caller then
		// retired that soldier as "out of ammunition" for the crime of having
		// been held by a Hunter. Both live-reported 2026-08-11, and both were
		// intermittent for the same reason - a pin shorter than two seconds
		// recovered normally.
		local missingTicks = ( "cf_soldier_missing_weapon_ticks" in scope )
			? scope["cf_soldier_missing_weapon_ticks"] : 0;
		if ( missingTicks > cf_soldier_spawner.weapon_stopgap_after_ticks )
			scope["cf_soldier_missing_weapon_ticks"] = cf_soldier_spawner.weapon_stopgap_after_ticks;

		scope["cf_soldier_reclaim_until"] <- 0.0;
		scope["cf_soldier_recovery_since"] <- 0.0;
		return true;
	}

	// Failsafe. Every path below claims the weapon is on its way back, which
	// makes the caller's own give-up branches unreachable for as long as
	// recovery is running, so it needs an end of its own. Measured in seconds
	// of ACTIVE attempting, from the first pass on which recovery was allowed
	// to do something - not in passes, which vary between 0.05s and 0.25s
	// depending on what the soldier is doing, and not across a pin, which is
	// waiting rather than failing.
	if ( !( "cf_soldier_recovery_since" in scope ) || scope["cf_soldier_recovery_since"] <= 0.0 )
		scope["cf_soldier_recovery_since"] <- now;
	else if ( ( now - scope["cf_soldier_recovery_since"] ) > cf_soldier_spawner.weapon_recovery_give_up_time )
		return false;

	// Taking back the exact entity the soldier dropped is always allowed. It
	// carries whatever ammunition was left in it, so it creates nothing.
	if ( cf_soldier_spawner.TryReclaimDroppedSoldierWeapon( player, scope, weaponName, now ) )
		return true;

	// ISSUING a replacement is not, while this soldier's ammunition is finite.
	//
	// This is the other half of post_resupply_delay, and without it the delay
	// does nothing. A soldier whose weapon is spent and GONE - a dry M60 is the
	// ordinary case, since L4D2 discards one that cannot reload - reaches this
	// point as "weapon missing", and RegrantSoldierWeapon would hand it a fresh
	// one with a full loadout: the destroyed original leaves no carried clip
	// value to write back, so the carried-values branch in that function cannot
	// help here. `Miller go` on a dry soldier would then be an instant free
	// resupply, which is precisely what the delay exists to prevent. The same
	// reasoning covers a reinforcement, which is on finite ammunition for its
	// whole life and is meant to finish on a pistol rather than a free M60.
	//
	// Reports success for the same reason the follower branch above does: the
	// soldier is deliberately walking around with a pistol and nothing
	// downstream should read that as a failed recovery. The missing-weapon
	// count is frozen where it has already released the stopgap pistol, so
	// nothing ages while the soldier waits.
	if ( !cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope ) )
	{
		local waitingTicks = ( "cf_soldier_missing_weapon_ticks" in scope )
			? scope["cf_soldier_missing_weapon_ticks"] : 0;
		if ( waitingTicks > cf_soldier_spawner.weapon_stopgap_after_ticks )
			scope["cf_soldier_missing_weapon_ticks"] = cf_soldier_spawner.weapon_stopgap_after_ticks;

		scope["cf_soldier_reclaim_until"] <- 0.0;
		scope["cf_soldier_recovery_since"] <- 0.0;
		return true;
	}

	cf_soldier_spawner.RegrantSoldierWeapon( player, scope, weaponName, config );
	scope["cf_soldier_reclaim_until"] <- 0.0;
	return true;
}

//-----------------------------------------------------
// v2.3.0: QueueRemoveDepletedSoldier / RemoveDepletedSoldier are GONE.
//-----------------------------------------------------
// Deleting a soldier was the whole of the old remove_on_empty behaviour, and
// it is replaced by the pistol-and-re-arm path below. The functions are not
// kept as a switchable alternative on purpose:
//
//   - Their only route out was CleanupSoldier's teleport-to-(0,0,-10000)-then-
//     Kill, which is the path with the crash history (the 2026-07-18 mortal
//     team-2 crash, and the v1.6.9 spectator-body crash). Running a routine,
//     every-round event through it is exactly the kind of traffic it should
//     never see.
//   - Nothing can reach the state any more. Finite ammunition applies only to
//     soldiers that are following, and one that runs dry now keeps its weapon,
//     carries a pistol, and goes looking - which is what a survivor bot does
//     and what the feature was asked for.
//
// The chat line that announced a removal goes with them.

cf_soldier_spawner.HandleSoldierAmmo <- function( player, scope )
{
	if ( !( "cf_soldier_type" in scope ) )
		return true;

	local soldierType = scope["cf_soldier_type"];
	if ( !( soldierType in cf_soldier_spawner.soldier_configs ) )
		return true;

	local config = cf_soldier_spawner.soldier_configs[ soldierType ];
	// v1.2.8: the per-instance rolled weapon (see PickWeaponForType).
	local weaponName = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : cf_soldier_spawner.PickWeaponForType( soldierType, config );
	local weapon = cf_soldier_spawner.FindSoldierWeapon( player, weaponName );
	cf_soldier_spawner.RejectOutOfClassFollowerPrimary( player, scope, config, weapon );

	// The weapon this soldier is supposed to have is not the weapon it has -
	// but a follower is allowed to arm itself, so before treating that as a
	// loss, check whether it has simply found something else of its own class.
	// Returns null for a stationary soldier, which never changes weapon.
	if ( weapon == null || !weapon.IsValid() )
	{
		local scavenged = cf_soldier_spawner.AdoptScavengedSoldierWeapon( player, scope, config );
		if ( scavenged != null )
		{
			weapon = scavenged;
			weaponName = scope["cf_soldier_weapon"];
		}
	}

	// L4B2 has its own primary preference scan for survivor bots. Keep that
	// optional layer pointed at the same class-approved weapon this function is
	// maintaining, or the two addons can swap a Rifle follower back and forth
	// between its SMG/rifle and an out-of-class Scout near a crowded weapon pile.
	cf_soldier_spawner.MaintainLeft4BotsPrimaryChoice( player, scope, weapon );

	if ( weapon == null || !weapon.IsValid() )
	{
		// Counted before anything is attempted, and reset only when the weapon
		// is actually back in inventory. It is read by two people now: the
		// stopgap sidearm, which waits a pass so an emptied M60 does not flash
		// a pistol on every belt, and the remove_on_empty give-up below.
		if ( !( "cf_soldier_missing_weapon_ticks" in scope ) )
			scope["cf_soldier_missing_weapon_ticks"] <- 0;
		scope["cf_soldier_missing_weapon_ticks"] = scope["cf_soldier_missing_weapon_ticks"] + 1;

		// Recovery runs first and covers every class. The M60 branch below
		// used to be the only handling here, and it keys off "my weapon is
		// missing" - which an outside addon dropping the weapon satisfies
		// exactly as well as an empty-M60 discard does. That is why a pinned
		// Special Class soldier came back holding a SECOND M60 while the
		// first one lay on the floor, and why every other class simply stood
		// there with empty hands. RegrantSoldierWeapon destroys the old
		// entity before issuing a new one, which is the right answer to both
		// causes at once.
		if ( cf_soldier_spawner.RecoverMissingSoldierWeapon( player, scope, weaponName, config, Time() ) )
			return true;

		// Everything from here down is the pre-recovery behaviour, reached
		// only when weapon_recovery is switched off.
		//
		// Keyed off the literal weapon classname (not soldierType=="mg")
		// since v1.2.8 - Special Class can now hold a grenade launcher
		// instead of the M60, which doesn't have this quirk.
		if ( cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope ) && weaponName == "weapon_rifle_m60" )
		{
			// The M60 is discarded by L4D2 when empty because it cannot reload
			// from reserve ammo. Give this MG soldier a fresh M60 instead.
			player.GiveItem( weaponName );
			cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
			scope["cf_soldier_missing_weapon_ticks"] = 0;
			return true;
		}

		// v2.3.0: a soldier on finite ammunition whose weapon is gone for good
		// - the classic case being a follower's M60, which L4D2 discards the
		// moment its belt ends and which is not replaced any more - keeps the
		// stopgap pistol EnsureSoldierStopgapSidearm already gave it and is
		// left to the errand scan, which walks it to any weapon of its class.
		// Special Class carries a weapons_fallback list of rifles and SMGs for
		// exactly this, because almost no map has a spare M60.
		//
		// Nothing is removed and nothing is handed back. This used to be where
		// a depleted soldier was deleted; see the note above the deleted
		// QueueRemoveDepletedSoldier for why that is gone.
		return true;
	}

	scope["cf_soldier_missing_weapon_ticks"] = 0;

	// Asked once, here, because three separate decisions below turn on it: the
	// stopgap retirement must not switch a soldier back onto an empty weapon,
	// the unlimited top-up must run before the dryness is acted on, and the
	// pistol itself is granted or retired by it.
	local unlimited = cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope );
	local dry = cf_soldier_spawner.SoldierWeaponIsDry( player, weapon );

	// The soldier is holding its own weapon again. Make it the active one
	// before retiring the stopgap pistol, or the engine picks the soldier's
	// next weapon for it at the moment the pistol is destroyed.
	//
	// Not while the weapon is dry. The stopgap pistol covers empty hands, and
	// switching to an empty rifle to retire it would put the soldier back on a
	// weapon it cannot fire - EnsureSoldierDrySidearm below would then have to
	// switch it straight off again, and the two would trade the active weapon
	// back and forth every pass. A dry soldier keeps whatever sidearm it has;
	// EnsureSoldierDrySidearm adopts it rather than issuing a second.
	if ( ( "cf_soldier_stopgap_weapon" in scope ) && !dry )
	{
		player.SwitchToItem( weaponName );
		cf_soldier_spawner.ClearSoldierStopgapSidearm( player, scope );
	}
	if ( "cf_soldier_reclaim_until" in scope )
		scope["cf_soldier_reclaim_until"] <- 0.0;
	if ( "cf_soldier_recovery_since" in scope )
		scope["cf_soldier_recovery_since"] <- 0.0;

	// Keep the tracked handle pointing at the weapon the soldier is ACTUALLY
	// holding, re-asserted every pass rather than written once and trusted.
	//
	// PrepareWeapon used to be the only writer, and it only runs at spawn, on
	// a defib restore, and on a refill. Anything that swaps a soldier's weapon
	// entity between those - a shop addon handing out a gun, another bot
	// manager rebuilding an inventory - left the handle pointing at a
	// destroyed entity, and cf_soldier_weapon_entity is the ONLY way the
	// dropped weapon is ever identified: DestroySoldierInventoryWeapons kills
	// it by handle and nothing here scans by classname or proximity, because
	// that would delete a real survivor's dropped gun or a map pickup lying
	// beside the soldier.
	//
	// A stale handle therefore reads as "there was nothing to clean up", which
	// is how a soldier could be re-issued a fresh weapon while the one it
	// dropped stayed on the floor. Live-reported 2026-08-11; the recoveries
	// that did this are the ones logging "carried clip=-1".
	//
	// Same cheap re-assert UpdateSoldierLaserSight does for the upgrade bit,
	// and for the same reason: the weapon entity underneath is routinely
	// destroyed and recreated.
	if ( !( "cf_soldier_weapon_entity" in scope ) || scope["cf_soldier_weapon_entity"] != weapon )
		scope.rawset( "cf_soldier_weapon_entity", weapon );

	local clipAmmo = NetProps.GetPropInt( weapon, "m_iClip1" );
	local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
	local reserveAmmo = 0;
	if ( ammoType >= 0 )
		reserveAmmo = NetProps.GetPropIntArray( player, "m_iAmmo", ammoType );

	if ( unlimited )
	{
		local ammo = cf_soldier_spawner.GetAmmoForWeapon( weaponName, config );
		local reserveTarget = ammo.reserve;
		if ( reserveTarget < ammo.clip )
			reserveTarget = ammo.clip * 4;

		if ( ammoType >= 0 && reserveAmmo < reserveTarget )
			NetProps.SetPropIntArray( player, "m_iAmmo", reserveTarget, ammoType );

		// L4D2's M60 cannot perform a normal reserve-ammo reload. Once its
		// clip is depleted, replace only that MG soldier's M60 with a fresh one.
		if ( weaponName == "weapon_rifle_m60" && clipAmmo <= 0 )
		{
			weapon.Kill();
			player.GiveItem( weaponName );
			cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
		}

		// v2.3.0: this is also where a soldier that stopped following gets its
		// supply back, post_resupply_delay seconds after it took up the post -
		// SoldierHasUnlimitedAmmo is what starts returning true. The reserve
		// write above has already happened, so the weapon is loaded again by
		// the time the pistol is put away.
		cf_soldier_spawner.ClearSoldierDrySidearm( player, scope, weaponName );
		return true;
	}

	// Finite ammunition, and the weapon is spent. Keep it - it is still this
	// soldier's weapon, and finding ammunition has to be able to bring it back
	// into use - and fight on with a pistol, the way a survivor bot does.
	//
	// The errand scan is what re-arms it from here. It asks FindHeldClassWeapon
	// with requireAmmo, so a dry primary reads as "unarmed" and the existing
	// scavenge and trade-up machinery takes over untouched: the soldier walks
	// to any weapon of its class, settles for its class's weapons_fallback if
	// that is all there is, and trades up the moment a real one is in reach.
	if ( dry )
	{
		cf_soldier_spawner.EnsureSoldierDrySidearm( player, scope );
		return true;
	}

	// Loaded again - reloaded from reserve, restocked at a pile, or holding a
	// weapon it scavenged. Switch back to it before the pistol is destroyed.
	cf_soldier_spawner.ClearSoldierDrySidearm( player, scope, weaponName );

	return true;
}

//-----------------------------------------------------
// Laser sight pickup
//-----------------------------------------------------
// Gives a soldier the laser sight upgrade from a real upgrade_laser_sight box
// standing within laser_pickup_radius of it. See that field and
// UPGRADE_LASER_SIGHT in the controller for why this is proximity-based rather
// than granted outright.
//
// Two separate jobs, deliberately in one function so the throttle covers both:
//
//   1. Once a soldier has earned the upgrade, cf_soldier_has_laser records it
//      and the bit is re-asserted cheaply from then on. That is what survives
//      a weapon swap, an ammo refresh, or a defib revival - all of which hand
//      the soldier a fresh weapon entity with a clear m_upgradeBitVec.
//   2. A soldier without it scans for a nearby box, throttled to
//      laser_check_interval because the scan walks every box on the map.
//
// Setting a bit that native AI already set is a no-op, so a follower that
// picked one up on its own is simply confirmed here rather than fought.
cf_soldier_spawner.UpdateSoldierLaserSight <- function( player, scope, now )
{
	if ( !( "cf_soldier_type" in scope ) )
		return;

	local hasLaser = ( "cf_soldier_has_laser" in scope ) && scope["cf_soldier_has_laser"];

	if ( !hasLaser )
	{
		local nextCheck = ( "cf_soldier_next_laser_check" in scope ) ? scope["cf_soldier_next_laser_check"] : 0.0;
		if ( now < nextCheck )
			return;
		scope["cf_soldier_next_laser_check"] <- now + cf_soldier_spawner.laser_check_interval;

		local origin = player.GetOrigin();
		local radiusSqr = cf_soldier_spawner.laser_pickup_radius * cf_soldier_spawner.laser_pickup_radius;
		for ( local box; box = Entities.FindByClassname( box, "upgrade_laser_sight" ); )
		{
			if ( box == null || !box.IsValid() )
				continue;
			if ( ( box.GetOrigin() - origin ).LengthSqr() > radiusSqr )
				continue;

			hasLaser = true;
			scope["cf_soldier_has_laser"] <- true;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
				+ " picked up laser sights from a nearby upgrade box." );
			break;
		}

		if ( !hasLaser )
			return;
	}

	// Re-assert every pass rather than only on the tick it was earned: the
	// weapon entity the bit lives on is routinely destroyed and recreated.
	local weaponName = ( "cf_soldier_weapon" in scope ) ? scope["cf_soldier_weapon"] : null;
	local weapon = ( weaponName != null )
		? cf_soldier_spawner.FindSoldierWeapon( player, weaponName )
		: player.GetActiveWeapon();
	if ( weapon == null || !weapon.IsValid() )
		return;

	try
	{
		local upgrades = NetProps.GetPropInt( weapon, "m_upgradeBitVec" );
		if ( ( upgrades & cf_soldier_spawner.UPGRADE_LASER_SIGHT ) == 0 )
			NetProps.SetPropInt( weapon, "m_upgradeBitVec", upgrades | cf_soldier_spawner.UPGRADE_LASER_SIGHT );
	}
	catch ( error )
	{
		// m_upgradeBitVec is the standard upgrade field, but a modded or
		// unusual weapon entity may not carry it. Never let that kill the
		// guard think - a soldier without lasers is a cosmetic loss.
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] laser upgrade write failed on entIndex="
			+ player.GetEntityIndex() + ": " + error );
	}
}
