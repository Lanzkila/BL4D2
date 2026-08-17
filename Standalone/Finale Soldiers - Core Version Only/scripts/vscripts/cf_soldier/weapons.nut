//-----------------------------------------------------
// Finale Soldiers - weapons
//-----------------------------------------------------
// Which weapon a soldier carries and how it is kept: the per-class roll, the
// per-weapon clip/reserve lookup, giving and restoring the one weapon that
// belongs to a soldier instance, destroying inventory in place so nothing
// drops as a world pickup, recovering the one weapon when something outside
// this addon takes it away, and the unlimited-ammo / remove-when-empty modes.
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
cf_soldier_spawner.FindHeldClassWeapon <- function( player, config, includeFallback = true )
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
	local classname = found.GetClassname();

	scope["cf_soldier_weapon"] <- classname;
	scope.rawset( "cf_soldier_weapon_entity", found );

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
	if ( cf_soldier_spawner.ammo_mode != "unlimited" || weaponName != "weapon_rifle_m60" )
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

// A soldier with literally nothing in its hands T-poses. Give it a pistol the
// moment that happens, and remember the entity so the same pistol can be taken
// back once the real weapon returns (a soldier carries one weapon, not a
// weapon and a sidearm).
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
cf_soldier_spawner.EnsureSoldierStopgapSidearm <- function( player, scope )
{
	local missingTicks = ( "cf_soldier_missing_weapon_ticks" in scope )
		? scope["cf_soldier_missing_weapon_ticks"] : 0;
	if ( missingTicks < cf_soldier_spawner.weapon_stopgap_after_ticks )
		return;

	if ( ( "cf_soldier_stopgap_weapon" in scope ) && scope["cf_soldier_stopgap_weapon"] != null
		&& scope["cf_soldier_stopgap_weapon"].IsValid() )
		return;

	for ( local slot = 0; slot < 5; slot++ )
	{
		local held = NetProps.GetPropEntityArray( player, "m_hMyWeapons", slot );
		if ( held != null && held.IsValid() )
			return;
	}

	player.GiveItem( "pistol" );

	local given = player.GetActiveWeapon();
	scope["cf_soldier_stopgap_weapon"] <- ( given != null && given.IsValid() ) ? given : null;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][DEBUG] entIndex=" + player.GetEntityIndex()
		+ " lost its weapon to something outside this addon - gave it a stopgap pistol." );
}

// Take the stopgap pistol back once the soldier is holding its own weapon
// again. Killed by the recorded handle rather than by scanning for
// "weapon_pistol": the same rule the rest of this file follows about never
// identifying a soldier's inventory by classname or proximity.
cf_soldier_spawner.ClearSoldierStopgapSidearm <- function( player, scope )
{
	if ( !( "cf_soldier_stopgap_weapon" in scope ) )
		return;

	local pistol = scope["cf_soldier_stopgap_weapon"];
	if ( pistol != null && pistol.IsValid() )
		pistol.Kill();

	delete scope["cf_soldier_stopgap_weapon"];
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
	if ( cf_soldier_spawner.ammo_mode != "unlimited" && carriedClip >= 0 )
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
	local following = ( "cf_soldier_following" in scope ) && scope["cf_soldier_following"];
	if ( following && cf_soldier_spawner.follower_weapon_scavenge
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

	if ( cf_soldier_spawner.TryReclaimDroppedSoldierWeapon( player, scope, weaponName, now ) )
		return true;

	cf_soldier_spawner.RegrantSoldierWeapon( player, scope, weaponName, config );
	scope["cf_soldier_reclaim_until"] <- 0.0;
	return true;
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
		if ( cf_soldier_spawner.ammo_mode == "unlimited" && weaponName == "weapon_rifle_m60" )
		{
			// The M60 is discarded by L4D2 when empty because it cannot reload
			// from reserve ammo. Give this MG soldier a fresh M60 instead.
			player.GiveItem( weaponName );
			cf_soldier_spawner.PrepareWeapon( player, weaponName, config );
			scope["cf_soldier_missing_weapon_ticks"] = 0;
			return true;
		}

		if ( cf_soldier_spawner.ammo_mode == "remove_on_empty"
			&& scope["cf_soldier_missing_weapon_ticks"] >= 5 )
		{
			cf_soldier_spawner.QueueRemoveDepletedSoldier( player );
			return false;
		}
		return true;
	}

	scope["cf_soldier_missing_weapon_ticks"] = 0;

	// The soldier is holding its own weapon again. Make it the active one
	// before retiring the stopgap pistol, or the engine picks the soldier's
	// next weapon for it at the moment the pistol is destroyed.
	if ( "cf_soldier_stopgap_weapon" in scope )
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
