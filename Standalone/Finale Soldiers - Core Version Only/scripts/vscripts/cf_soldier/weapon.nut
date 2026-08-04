//-----------------------------------------------------
// Finale Soldiers - weapons
//-----------------------------------------------------
// Which weapon a soldier carries and how it is kept: the per-class roll, the
// per-weapon clip/reserve lookup, giving and restoring the one weapon that
// belongs to a soldier instance, destroying inventory in place so nothing
// drops as a world pickup, and the unlimited-ammo / remove-when-empty modes.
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

// v1.2.8: takes the resolved weapon classname directly (the specific
// weapon THIS soldier instance was given) instead of re-deriving it from
// config.weapon, which no longer exists on pooled classes. Ammo comes
// from GetAmmoForWeapon (per-weapon), not config.clip/config.reserve.
cf_soldier_spawner.PrepareWeapon <- function( player, weaponName, config )
{
	local weapon = player.GetActiveWeapon();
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

// Destroy inventory entities in place instead of calling DropItem first.
// DropItem creates a world pickup during native survivor conversion, which
// is the source of the loose pistols seen whenever soldiers are spawned.
cf_soldier_spawner.DestroySoldierInventoryWeapons <- function( player )
{
	if ( player == null || !player.IsValid() )
		return;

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

cf_soldier_spawner.FindSoldierWeapon <- function( player, weaponName )
{
	local activeWeapon = player.GetActiveWeapon();
	if ( activeWeapon != null && activeWeapon.IsValid() && activeWeapon.GetClassname() == weaponName )
		return activeWeapon;

	for ( local slot = 0; slot < 5; slot++ )
	{
		local heldWeapon = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( heldWeapon != null && heldWeapon.IsValid() && heldWeapon.GetClassname() == weaponName )
			return heldWeapon;
	}

	return null;
}

cf_soldier_spawner.QueueRemoveDepletedSoldier <- function( soldier )
{
	if ( soldier == null || !soldier.IsValid() || !soldier.ValidateScriptScope() )
		return;

	local scope = soldier.GetScriptScope();
	if ( ( "cf_soldier_removing" in scope ) && scope["cf_soldier_removing"] )
		return;

	scope["cf_soldier_removing"] = true;
	local entityIndex = soldier.GetEntityIndex();
	EntFire( "worldspawn", "RunScriptCode", "cf_soldier_spawner.RemoveDepletedSoldier(" + entityIndex + ")", 0.01 );
}

cf_soldier_spawner.RemoveDepletedSoldier <- function( entityIndex )
{
	for ( local i = cf_soldier_spawner.spawned.len() - 1; i >= 0; i-- )
	{
		local soldier = cf_soldier_spawner.spawned[i];
		if ( soldier == null || !soldier.IsValid() )
		{
			cf_soldier_spawner.spawned.remove( i );
			continue;
		}

		if ( soldier.GetEntityIndex() != entityIndex )
			continue;

		cf_soldier_spawner.CleanupSoldier( soldier );
		cf_soldier_spawner.spawned.remove( i );
		cf_soldier_spawner.Print( "A soldier ran out of ammunition and was removed." );
		return;
	}
}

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
	if ( weapon == null || !weapon.IsValid() )
	{
		// Keyed off the literal weapon classname (not soldierType=="mg")
		// since v1.2.8 - Special Class can now hold a grenade launcher
		// instead of the M60, which doesn't have this quirk.
		if ( cf_soldier_spawner.ammo_mode == "unlimited" && weaponName == "weapon_rifle_m60" )
		{
			// The M60 is discarded by L4D2 when empty because it cannot reload
			// from reserve ammo. Give this MG soldier a fresh M60 instead.
			player.GiveItem( weaponName );
			cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
			scope["cf_soldier_missing_weapon_ticks"] = 0;
			return true;
		}

		if ( cf_soldier_spawner.ammo_mode == "remove_on_empty" )
		{
			scope["cf_soldier_missing_weapon_ticks"] = scope["cf_soldier_missing_weapon_ticks"] + 1;
			if ( scope["cf_soldier_missing_weapon_ticks"] >= 5 )
			{
				cf_soldier_spawner.QueueRemoveDepletedSoldier( player );
				return false;
			}
		}
		return true;
	}

	scope["cf_soldier_missing_weapon_ticks"] = 0;
	local clipAmmo = NetProps.GetPropInt( weapon, "m_iClip1" );
	local ammoType = NetProps.GetPropInt( weapon, "m_iPrimaryAmmoType" );
	local reserveAmmo = 0;
	if ( ammoType >= 0 )
		reserveAmmo = NetProps.GetPropIntArray( player, "m_iAmmo", ammoType );

	if ( cf_soldier_spawner.ammo_mode == "unlimited" )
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

		return true;
	}

	if ( cf_soldier_spawner.ammo_mode == "remove_on_empty" && clipAmmo <= 0 && reserveAmmo <= 0 )
	{
		cf_soldier_spawner.QueueRemoveDepletedSoldier( player );
		return false;
	}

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
