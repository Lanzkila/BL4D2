//-----------------------------------------------------
// Cold Front Soldier Spawner - follower errands
//-----------------------------------------------------
// Two things a FOLLOWER needs that nothing else on this server will do for it:
//
//   1. Walk the last few steps to a first aid kit or defibrillator and take
//      it. Native survivor bot AI only picks an item up when it happens to
//      pass within touching distance, so a follower marching past a medkit
//      two steps off its line leaves it lying there. Live-reported 2026-08-10.
//
//   2. Use a carried defibrillator on a dead survivor's body - a real
//      player's, a survivor bot's, or another soldier's.
//
// Why this is not just left to Left 4 Bots 2, which already implements both:
// L4D2 allows exactly ONE think function per entity. L4B2 registers our
// soldiers as ordinary bots on player_spawn + 0.01s and attaches its
// BotThink_Main; SetupSoldier runs at player_spawn + 0.1s and attaches
// CFSoldierGuardThink over the top of it. Ours wins, so a soldier is listed
// in L4B2's Bots table (its inventory manager, order queue and automation all
// still see it) while none of its per-bot AI - BotThink_Pickup,
// BotThink_Defib - ever runs. That is exactly the reported symptom. Rather
// than fight over the think slot, the two behaviors that actually matter are
// reimplemented here, so they work identically with L4B2 installed or absent.
// Mechanisms below follow L4B2's own proven implementation where noted.
//
// Deliberately FOLLOWERS ONLY. A stationary soldier is guarding a marked post,
// and its entire movement model is the walk-back state machine in
// CFSoldierGuardThink - stall detection, progress margin, teleport fallback.
// Sending one off to fetch something would false-trigger all three for no gain.
//
// Attaches to the cf_soldier_spawner root-table object; include order does not
// matter (see docs/REFACTOR_MODULE_PLAN.md).

//-----------------------------------------------------
// Inventory / world queries
//-----------------------------------------------------

// The medkit-slot item this survivor is carrying, or null. Scans every
// m_hMyWeapons slot instead of indexing the medkit slot directly - the same
// index-free pattern DestroySoldierInventoryWeapons and FindCarriedDefibrillator
// already use, so no inventory slot constant has to be assumed anywhere.
cf_soldier_spawner.GetCarriedErrandItem <- function( survivor )
{
	if ( survivor == null || !survivor.IsValid() )
		return null;

	for ( local slot = 0; slot < 5; slot++ )
	{
		local held = NetProps.GetPropEntityArray( survivor, "m_hMyWeapons", slot );
		if ( held == null || !held.IsValid() )
			continue;

		local classname = held.GetClassname();
		foreach ( wanted in cf_soldier_spawner.errand_slot_classnames )
		{
			if ( classname == wanted )
				return classname;
		}
	}
	return null;
}

// May this soldier use a map ammo pile for its current primary?
//
// M60 belts are always finite: an empty M60 is discarded and replaced, never
// replenished at a pile. Grenade Launcher ammunition is map-limited by default;
// its server setting can opt back into pile resupply. FindSoldierWeapon scans
// owned inventory, including an inactive primary, so an active pistol does not
// hide either special weapon here.
cf_soldier_spawner.SoldierAllowsAmmoPileResupply <- function( soldier )
{
	if ( soldier != null && soldier.IsValid() && soldier.ValidateScriptScope() )
	{
		local scope = soldier.GetScriptScope();
		if ( scope != null && ( "cf_soldier_weapon" in scope )
			&& scope["cf_soldier_weapon"] == "weapon_rifle_m60" )
			return false;
	}
	if ( cf_soldier_spawner.grenade_launcher_resupply )
		return true;
	return cf_soldier_spawner.FindSoldierWeapon( soldier, "weapon_grenade_launcher" ) == null;
}

// Can this world entity still be picked up right now?
//
// Both branches mirror Left 4 Bots 2's own IsValidPickup/SpawnerHasItems: a
// *_spawn entity is a dispenser with a remaining count, and a loose item on
// the floor is distinguished from one already in somebody's hands by its move
// parent (a carried weapon is parented to its holder).
cf_soldier_spawner.IsValidErrandPickup <- function( item )
{
	if ( item == null || !item.IsValid() )
		return false;

	if ( item.GetClassname().find( "_spawn" ) != null )
	{
		local remaining = 0;
		try { remaining = NetProps.GetPropInt( item, "m_itemCount" ); }
		catch ( error ) { return false; }
		return remaining > 0;
	}

	return item.GetMoveParent() == null;
}

// Nearest takeable item within `radius` from `classnames`, or null. The list is
// passed in rather than fixed because what a soldier is shopping for depends on
// what it is already carrying - see UpdateFollowerErrands.
//
// radius defaults to errand_scan_radius, the medical-supply figure, so every
// pre-v2.3.0 caller is unchanged. The ammo errand passes its own, because a
// pile is a thing a soldier walks a room for rather than a thing it takes
// because it is on the way.
cf_soldier_spawner.FindErrandPickup <- function( soldier, classnames, radius = null )
{
	local origin = soldier.GetOrigin();
	if ( radius == null )
		radius = cf_soldier_spawner.errand_scan_radius;
	local best = null;
	local bestDistSqr = radius * radius;

	foreach ( classname in classnames )
	{
		for ( local item; item = Entities.FindByClassnameWithin( item, classname, origin, radius ); )
		{
			if ( !cf_soldier_spawner.IsValidErrandPickup( item ) )
				continue;

			local distSqr = ( item.GetOrigin() - origin ).LengthSqr();
			if ( distSqr > bestDistSqr )
				continue;

			bestDistSqr = distSqr;
			best = item;
		}
	}
	return best;
}

// Every classname a disarmed follower of this class will walk to: the class's
// own weapon pool, plus the matching map weapon spawner for each. A spawner
// that does not exist on this map is simply never found, so listing both costs
// nothing and covers the two ways a weapon sits in a level.
//
// Built per call rather than cached: it depends on the soldier's class, it is
// only reached when a follower is actually unarmed, and the alternative is a
// second copy of the weapon pools that can drift out of step with the first.
// includeFallback adds the class's second-choice weapons. Off when the soldier
// already carries one of those and is only out looking for something better.
cf_soldier_spawner.GetErrandWeaponClassnames <- function( config, includeFallback = true )
{
	local wanted = [];
	foreach ( classname in cf_soldier_spawner.GetSoldierClassWeapons( config ) )
	{
		wanted.append( classname );
		wanted.append( classname + "_spawn" );
	}
	if ( includeFallback )
	{
		foreach ( classname in cf_soldier_spawner.GetSoldierFallbackWeapons( config ) )
		{
			wanted.append( classname );
			wanted.append( classname + "_spawn" );
		}
	}
	return wanted;
}

// Nearest weapon of this soldier's class it is allowed to go for, or null.
//
// Deliberately no OWNERSHIP test. Anything of the right class lying on the
// floor or sitting in a spawner counts - the weapon this soldier just dropped,
// another soldier's, one a player put down. Confirmed wanted 2026-08-11: a
// disarmed follower behaves like a survivor, and a survivor takes what it
// finds.
//
// Two DISTANCE bounds though, and they do different jobs.
//
// The radius from the SOLDIER is how far it is willing to walk. The radius
// from the OWNER is what stops it walking there at all if the weapon is
// nowhere near you - a follower that peels off across the map is the one thing
// followers must never do. That one is errand_weapon_owner_max_separation, and
// UpdateFollowerErrands cancels an in-progress weapon errand against the same
// figure: the two must agree, or a follower sets off for something it is never
// allowed to reach.
//
// Both are needed. With only the soldier bound, raising it far enough to
// notice a weapon you have led it to also lets it wander off after one behind
// it. With only the owner bound, a weapon beside you is chased from anywhere
// on the map. Together they mean: it will fetch a weapon that is near you, and
// it will not go far to do it.
//
// And a HEIGHT bound on top of both, because neither of them is a statement
// about whether the soldier can actually get there - see the altitude test in
// the loop below.

// True when another weapon errand has the winning claim on this loose entity.
// A weapon spawner is deliberately never reserved: each Use creates a separate
// weapon. A loose gun is one entity, and two soldiers firing Use on it during
// the same engine tick can both receive that entity as their active handle even
// though only one inventory owns it. The loser then has an invisible weapon it
// cannot fire. Entity index makes an inherited duplicate claim deterministic:
// the lower-index soldier keeps it and every other claimant stands down.
cf_soldier_spawner.IsErrandWeaponReservedForAnother <- function( soldier, item )
{
	if ( soldier == null || !soldier.IsValid() || item == null || !item.IsValid()
		|| item.GetClassname().find( "_spawn" ) != null )
		return false;

	local winner = soldier;
	for ( local candidate; candidate = Entities.FindByClassname( candidate, "player" ); )
	{
		if ( candidate == null || !candidate.IsValid() || candidate.IsDead() )
			continue;
		if ( !cf_soldier_spawner.IsSpawnedSoldier( candidate ) || !candidate.ValidateScriptScope() )
			continue;

		local candidateScope = candidate.GetScriptScope();
		if ( !( "cf_soldier_errand_type" in candidateScope )
			|| candidateScope["cf_soldier_errand_type"] != "weapon"
			|| !( "cf_soldier_errand_target" in candidateScope )
			|| candidateScope["cf_soldier_errand_target"] != item )
			continue;

		if ( candidate.GetEntityIndex() < winner.GetEntityIndex() )
			winner = candidate;
	}

	return winner != soldier;
}

cf_soldier_spawner.FindErrandWeapon <- function( soldier, config, owner, includeFallback = true, requireAmmo = false )
{
	local wanted = cf_soldier_spawner.GetErrandWeaponClassnames( config, includeFallback );
	if ( wanted.len() == 0 )
		return null;

	local origin = soldier.GetOrigin();
	local radius = cf_soldier_spawner.errand_weapon_scan_radius;
	local ownerOrigin = ( owner != null && owner.IsValid() ) ? owner.GetOrigin() : null;
	local ownerRadiusSqr = cf_soldier_spawner.errand_weapon_owner_max_separation
		* cf_soldier_spawner.errand_weapon_owner_max_separation;
	local preferredClassnames = {};
	foreach ( preferredName in cf_soldier_spawner.GetErrandWeaponClassnames( config, false ) )
		preferredClassnames[ preferredName ] <- true;
	local bestPreferred = null;
	local bestPreferredDistSqr = radius * radius;
	local bestFallback = null;
	local bestFallbackDistSqr = radius * radius;

	foreach ( classname in wanted )
	{
		for ( local item; item = Entities.FindByClassnameWithin( item, classname, origin, radius ); )
		{
			if ( !cf_soldier_spawner.IsValidErrandPickup( item ) )
				continue;
			if ( cf_soldier_spawner.IsErrandWeaponReservedForAnother( soldier, item ) )
				continue;

			// v2.3.0-exp7: a loose spent weapon is not a replacement. The
			// exp6 live trace caught Special Class repeatedly trading a loaded
			// Desert Rifle for its own empty Grenade Launcher #332, after which
			// L4B2 quite reasonably selected something else because the launcher
			// could not fire. That made the two selectors look indecisive around
			// a crowded weapon pile even though both were following their rules.
			//
			// Spawners are different: their visible entity is a dispenser, not
			// the weapon the soldier receives, so a non-empty one still supplies
			// a fresh usable copy. Unlimited-ammo soldiers retain the old scan;
			// their own top-up path can make a spent loose weapon usable.
			if ( requireAmmo && classname.find( "_spawn" ) == null )
			{
				local spent = cf_soldier_spawner.SoldierWeaponIsDry( soldier, item );
				// M60 reserve is not normally reloadable. Even if another held
				// rifle makes the shared ammo array non-zero, an empty loose M60
				// is still not a fireable pickup.
				if ( classname == "weapon_rifle_m60" )
				{
					try { spent = NetProps.GetPropInt( item, "m_iClip1" ) <= 0; }
					catch ( error ) { spent = false; }
				}
				if ( spent )
					continue;
			}

			local itemOrigin = item.GetOrigin();

			// Height difference before anything else, because geometric
			// distance is not nav reachability. A weapon on the floor below is
			// a short straight line away and cannot be walked to at all, and
			// the follower would set off, fail, and try again - live-reported
			// 2026-08-11 as "sometimes it scans under the floor so it rans
			// first". Same filter and the same reasoning as the defibrillator
			// errand's errand_defib_max_altitude, which exists for exactly
			// this and was never applied here.
			local altitude = itemOrigin.z - origin.z;
			if ( altitude < 0 )
				altitude = -altitude;
			if ( altitude > cf_soldier_spawner.errand_weapon_max_altitude )
				continue;

			local distSqr = ( itemOrigin - origin ).LengthSqr();
			// Never send a follower for something that is not also near you.
			if ( ownerOrigin != null
				&& ( itemOrigin - ownerOrigin ).LengthSqr() > ownerRadiusSqr )
				continue;

			// A class weapon always outranks a fallback. Distance chooses only
			// within one tier, so a nearby rifle cannot beat a farther M60 or
			// Grenade Launcher that is still inside the same safety bounds.
			if ( classname in preferredClassnames )
			{
				if ( distSqr > bestPreferredDistSqr )
					continue;
				bestPreferredDistSqr = distSqr;
				bestPreferred = item;
			}
			else
			{
				if ( distSqr > bestFallbackDistSqr )
					continue;
				bestFallbackDistSqr = distSqr;
				bestFallback = item;
			}
		}
	}
	return ( bestPreferred != null ) ? bestPreferred : bestFallback;
}

// Debug only: what was standing right next to the soldier that it would NOT
// take, and why. The other half of the same question - DescribeNearestClassWeapon
// can only report candidates that already passed validation, so a weapon
// rejected before that point is invisible to it, and "none of its class
// anywhere near" reads identically whether there was nothing there or
// something there we refused.
//
// Two ways a weapon fails: it is not one of this class's weapons at all (an
// SMG beside a Rifle Class soldier), or it is the right weapon but not a
// takeable one (an emptied spawner, or one still in somebody's hands). Both
// are reported, nearest first, because live-reported 2026-08-11 as "it didnt
// pick up the weapon near it" against a log showing nothing valid within
// thousands of units.
cf_soldier_spawner.DescribeRejectedWeapons <- function( soldier, config )
{
	local pool = cf_soldier_spawner.GetSoldierClassWeapons( config );
	local origin = soldier.GetOrigin();
	local radius = cf_soldier_spawner.errand_weapon_reject_report_radius;

	// Right-class rejects are tracked separately from wrong-class ones, and
	// reported first. The first version ranked purely by distance and was
	// useless for it: the soldier's own stopgap pistol sits at zero units and
	// won every time, so the log said "closest weapon it refused is a
	// weapon_pistol at 0 units" while the weapon actually being asked about
	// stood behind it, unmentioned. Nearest-of-everything is the wrong
	// question; "was there one of MY weapons I would not take" is the right
	// one.
	local classBest = null;
	local classBestDistSqr = radius * radius;
	local classBestNote = "";

	local best = null;
	local bestDistSqr = radius * radius;
	local bestNote = "";

	// Wildcard classname match. Source's classname lookup accepts a trailing
	// "*", which is how the whole weapon family is swept in one pass here
	// rather than against a hand-kept list that would go stale. Debug-only, so
	// if this build ever stops matching that way the cost is a missing log
	// line and nothing else.
	for ( local item; item = Entities.FindByClassnameWithin( item, "weapon_*", origin, radius ); )
	{
		if ( item == null || !item.IsValid() )
			continue;

		// Its own inventory is not a rejected pickup. Skipping it is what
		// stops the stopgap pistol at zero units masking everything else.
		if ( item.GetMoveParent() == soldier )
			continue;

		local classname = item.GetClassname();
		local baseName = classname;
		if ( baseName.find( "_spawn" ) != null )
			baseName = baseName.slice( 0, baseName.len() - 6 );

		local inPool = false;
		foreach ( wanted in pool )
		{
			if ( baseName == wanted )
			{
				inPool = true;
				break;
			}
		}

		local distSqr = ( item.GetOrigin() - origin ).LengthSqr();

		if ( inPool )
		{
			if ( cf_soldier_spawner.IsValidErrandPickup( item ) )
				continue; // valid: the ordinary scan already accounts for it

			if ( distSqr > classBestDistSqr )
				continue;

			classBestDistSqr = distSqr;
			classBest = classname;
			// Say which of the two it is rather than offering both, since the
			// answers point at completely different problems.
			classBestNote = ( item.GetMoveParent() != null )
				? "right class, but somebody is carrying it"
				: "right class, but its spawner is empty";
			continue;
		}

		if ( distSqr > bestDistSqr )
			continue;

		bestDistSqr = distSqr;
		best = classname;
		bestNote = "not a " + ( ( "name" in config ) ? config.name : "class" ) + " weapon";
	}

	local out = "";
	if ( classBest != null )
		out += "; nearest weapon of ITS OWN class that it refused is a " + classBest
			+ " at " + ( sqrt( classBestDistSqr ).tointeger() ) + " units - " + classBestNote;
	if ( best != null )
		out += "; nearest other weapon is a " + best + " at "
			+ ( sqrt( bestDistSqr ).tointeger() ) + " units - " + bestNote;

	return out;
}

// Debug only: how far away the nearest class weapon actually is, ignoring
// errand_weapon_scan_radius. The whole question when an unarmed follower does
// nothing is "was there one and we could not see it, or was there genuinely
// none" - and the ordinary scan cannot answer that, because it stops at the
// radius. Gated on debug_enabled because it sweeps a much wider area.
cf_soldier_spawner.DescribeNearestClassWeapon <- function( soldier, config, owner )
{
	if ( !cf_soldier_spawner.debug_enabled )
		return "";

	local wanted = cf_soldier_spawner.GetErrandWeaponClassnames( config );
	local origin = soldier.GetOrigin();
	local probe = cf_soldier_spawner.errand_weapon_probe_radius;
	local bestDistSqr = probe * probe;
	local best = null;

	foreach ( classname in wanted )
	{
		for ( local item; item = Entities.FindByClassnameWithin( item, classname, origin, probe ); )
		{
			if ( !cf_soldier_spawner.IsValidErrandPickup( item ) )
				continue;
			local distSqr = ( item.GetOrigin() - origin ).LengthSqr();
			if ( distSqr > bestDistSqr )
				continue;
			bestDistSqr = distSqr;
			best = item;
		}
	}

	if ( best == null )
		return " (none of its class anywhere near)"
			+ cf_soldier_spawner.DescribeRejectedWeapons( soldier, config );

	// The owner distance is reported alongside because there are now two
	// bounds a candidate can fail, and they want telling apart: too far to
	// walk to, or near enough but nowhere near the person being followed.
	local ownerNote = "";
	if ( owner != null && owner.IsValid() )
		ownerNote = ", " + ( best.GetOrigin() - owner.GetOrigin() ).Length().tointeger()
			+ " from you (leash "
			+ cf_soldier_spawner.errand_weapon_owner_max_separation.tointeger() + ")";

	// Height too, since a weapon on another floor is now refused outright and
	// would otherwise look identical in the log to one refused for distance.
	local altitude = best.GetOrigin().z - soldier.GetOrigin().z;
	if ( altitude < 0 )
		altitude = -altitude;
	ownerNote += ", " + altitude.tointeger() + " above or below (limit "
		+ cf_soldier_spawner.errand_weapon_max_altitude.tointeger() + ")";

	return " (nearest is a " + best.GetClassname() + " at "
		+ ( sqrt( bestDistSqr ).tointeger() ) + " units, scan radius is "
		+ cf_soldier_spawner.errand_weapon_scan_radius.tointeger() + ownerNote + ")";
}

// Nearest defibrillatable body within errand_defib_scan_radius, or null.
//
// The altitude filter is Left 4 Bots 2's deads_scan_maxaltdiff idea and exists
// because geometric distance is not reachability: a body on the floor above is
// a few hundred units away and completely unreachable by walking at it. The
// errand's own timeout would eventually give up anyway, but not before the
// soldier had spent it trying.
cf_soldier_spawner.FindErrandDeathModel <- function( soldier )
{
	local origin = soldier.GetOrigin();
	local radius = cf_soldier_spawner.errand_defib_scan_radius;
	local best = null;
	local bestDistSqr = radius * radius;

	for ( local body; body = Entities.FindByClassname( body, "survivor_death_model" ); )
	{
		if ( body == null || !body.IsValid() )
			continue;

		local bodyOrigin = body.GetOrigin();
		local altitude = bodyOrigin.z - origin.z;
		if ( altitude < 0 )
			altitude = -altitude;
		if ( altitude > cf_soldier_spawner.errand_defib_max_altitude )
			continue;

		local distSqr = ( bodyOrigin - origin ).LengthSqr();
		if ( distSqr > bestDistSqr )
			continue;

		bestDistSqr = distSqr;
		best = body;
	}
	return best;
}

// Is some other SOLDIER carrying a defibrillator? If so this one stays out of
// it, so two soldiers never converge on the same corpse.
//
// Deliberately soldiers only, not every survivor. Left 4 Bots 2 yields to
// anybody holding paddles (IsSomeoneElseHolding), but players routinely carry
// a defibrillator around for a long time without using it, and yielding to
// that left soldiers standing over a body doing nothing for as long as anyone
// on the team had one in a pocket. That is the opposite of the eager behaviour
// real survivor bots show, which is what this whole feature is modelled on
// (live-reported 2026-08-10: "they are so active in defibbing someone, if they
// had the chance to do it"). A human who wants the revive can take it
// themselves; a soldier that gets to the body first now does the job.
cf_soldier_spawner.IsAnotherSoldierHoldingDefib <- function( soldier )
{
	for ( local survivor; survivor = Entities.FindByClassname( survivor, "player" ); )
	{
		if ( survivor == null || !survivor.IsValid() || survivor == soldier )
			continue;
		if ( !survivor.IsSurvivor() || survivor.IsDead() )
			continue;
		if ( !cf_soldier_spawner.IsSpawnedSoldier( survivor ) )
			continue;
		if ( cf_soldier_spawner.GetCarriedErrandItem( survivor ) == "weapon_defibrillator" )
			return true;
	}
	return false;
}

// Is any survivor currently down, hanging, or pinned? Fetching an item is the
// lowest-priority thing a follower can be doing, so it never happens while
// somebody needs picking up - native AI's own rescue behavior must not be
// competing with a move order from us. Defibrillator errands deliberately
// ignore this: reviving the dead IS the help.
//
// IsDying is deliberately not part of the "skip this survivor" filter here
// (unlike CanOwnFollower's use of it): an incapacitated survivor bleeding out
// is precisely the case this function exists to catch.
cf_soldier_spawner.SurvivorsNeedHelp <- function()
{
	for ( local survivor; survivor = Entities.FindByClassname( survivor, "player" ); )
	{
		if ( survivor == null || !survivor.IsValid() || !survivor.IsSurvivor() )
			continue;
		if ( survivor.IsDead() )
			continue;
		if ( survivor.IsIncapacitated() || survivor.IsHangingFromLedge() )
			return true;
		if ( cf_soldier_spawner.GetPinnedAttacker( survivor ) != null )
			return true;
	}
	return false;
}

//-----------------------------------------------------
// Errand state
//-----------------------------------------------------

// Releases the forced attack input a defibrillator errand holds down. Mirrors
// ReleaseTankMoveFire exactly, and for the same reason: a forced IN_ATTACK left
// set on a soldier that has since switched back to its rifle is a bot standing
// there holding the trigger forever. Every exit path from a defib errand goes
// through here.
cf_soldier_spawner.ReleaseSoldierErrandAttack <- function( soldier, scope )
{
	if ( scope == null )
		return;

	local forced = ( "cf_soldier_errand_attack_forced" in scope ) && scope.cf_soldier_errand_attack_forced;
	if ( !forced )
		return;

	if ( soldier != null && soldier.IsValid() )
	{
		try
		{
			local buttons = NetProps.GetPropInt( soldier, "m_afButtonForced" );
			NetProps.SetPropInt( soldier, "m_afButtonForced", buttons & ~cf_soldier_spawner.IN_ATTACK );
		}
		catch ( error ) {}
	}
	scope.cf_soldier_errand_attack_forced <- false;
}

// Ends any errand and hands the wheel back to native survivor AI. Safe to call
// on a soldier that has no errand, on any tick, from any state - it is the
// single teardown used by the timeout, every failure path, the pinned and
// incapacitated branches of the guard think, both directions of the follow
// toggle, and both removal paths.
cf_soldier_spawner.CancelSoldierErrand <- function( soldier, scope )
{
	if ( scope == null )
		return;

	cf_soldier_spawner.ReleaseSoldierErrandAttack( soldier, scope );

	local hadMove = ( "cf_soldier_errand_move_issued" in scope ) && scope.cf_soldier_errand_move_issued;

	scope["cf_soldier_errand_type"] <- null;
	scope["cf_soldier_errand_target"] <- null;
	// What the soldier must be holding for a pickup errand to count as done.
	// null means "anything in the medkit slot"; a classname means only that
	// item will do, which is what makes a medkit-for-defibrillator swap
	// finish on the defibrillator rather than on the medkit it already had.
	scope["cf_soldier_errand_goal"] <- null;
	scope["cf_soldier_errand_until"] <- 0.0;
	scope["cf_soldier_errand_next_use"] <- 0.0;
	scope["cf_soldier_errand_use_attempts"] <- 0;
	scope["cf_soldier_errand_move_issued"] <- false;
	scope["cf_soldier_errand_last_move"] <- 0.0;

	// A follower is otherwise never commanded at all (see CFSoldierGuardThink's
	// HANDS OFF comment). The BOT_CMD_MOVE an errand issues is the one
	// exception, so it has to be taken back the moment the errand ends or the
	// soldier keeps walking to a destination nobody wants any more. Same
	// BOT_CMD_RESET handover ToggleSoldierFollow uses to start a follow.
	if ( hadMove && soldier != null && soldier.IsValid() )
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );
}

// Walks the soldier toward `destination`, re-issuing the order no more often
// than walkback_move_reissue_interval. The throttle is the same one the
// walk-back state machine uses and exists for the same live-tested reason: a
// fresh BOT_CMD_MOVE every tick makes a bot stutter-step.
cf_soldier_spawner.IssueErrandMove <- function( soldier, scope, now, destination )
{
	local issued = ( "cf_soldier_errand_move_issued" in scope ) && scope.cf_soldier_errand_move_issued;
	local last = ( "cf_soldier_errand_last_move" in scope ) ? scope.cf_soldier_errand_last_move : 0.0;

	if ( issued && ( now - last ) < cf_soldier_spawner.walkback_move_reissue_interval )
		return;

	CommandABot( { cmd = DirectorScript.BOT_CMD_MOVE, pos = destination, bot = soldier } );
	scope["cf_soldier_errand_move_issued"] <- true;
	scope["cf_soldier_errand_last_move"] <- now;
}

//-----------------------------------------------------
// Errand execution
//-----------------------------------------------------

// Take the item. DoEntFire "Use" from the soldier onto the item is the same
// call Left 4 Bots 2 falls back on when its own simulated button press fails
// to register (PickupFailsafe) - it needs no aim, no button emulation and no
// look-lock, which is what makes it the right primitive here: a follower's
// aim belongs to native AI and must not be snatched for a pickup.
//
// Success is never reported from here: the engine moves the item into the
// inventory on its own tick, so it is confirmed on a later pass by
// UpdateFollowerErrands' own GetCarriedErrandItem check, which is also what
// ends the errand.
cf_soldier_spawner.RunErrandPickup <- function( soldier, scope, now, item )
{
	local distSqr = ( item.GetOrigin() - soldier.GetOrigin() ).LengthSqr();
	local useRange = cf_soldier_spawner.errand_use_range;

	if ( distSqr > useRange * useRange )
	{
		cf_soldier_spawner.IssueErrandMove( soldier, scope, now, item.GetOrigin() );
		return;
	}

	if ( now < scope["cf_soldier_errand_next_use"] )
		return;

	// A weapon retries much faster than an item does. The engine moves a
	// pickup into the inventory on its own tick, so a press fired the instant
	// the soldier arrives can land a fraction early and simply do nothing -
	// and at the item cooldown that costs 0.8s of a soldier standing over a
	// rifle doing visibly nothing before it tries again. Live-reported
	// 2026-08-11 as "he still have to think, like a few seconds". The same
	// beat over a first aid kit reads as deliberation and is left alone.
	local errandType = ( "cf_soldier_errand_type" in scope ) ? scope["cf_soldier_errand_type"] : null;
	scope["cf_soldier_errand_next_use"] <- now + ( ( errandType == "weapon" )
		? cf_soldier_spawner.errand_weapon_use_cooldown
		: cf_soldier_spawner.errand_use_cooldown );
	scope["cf_soldier_errand_use_attempts"] <- scope["cf_soldier_errand_use_attempts"] + 1;

	DoEntFire( "!self", "Use", "", 0, soldier, item );
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
		+ " used " + item.GetClassname() + " (attempt "
		+ scope["cf_soldier_errand_use_attempts"] + ")." );
}

// Use the carried defibrillator on `body`.
//
// Sequence taken from Left 4 Bots 2's BotThink_Defib: close to within the
// engine's own player_use_radius, make the defibrillator the active weapon,
// then hold attack. The attack is a forced button rather than an entity input
// because the defibrillator is a timed hold with a progress bar - there is no
// one-shot input for it.
cf_soldier_spawner.RunErrandDefib <- function( soldier, scope, now, body )
{
	// Convar rather than a constant of our own: this is the engine's real use
	// distance and a server may have changed it.
	local useRadius = 96.0;
	try
	{
		local configured = Convars.GetFloat( "player_use_radius" );
		if ( configured != null && configured > 0 )
			useRadius = configured;
	}
	catch ( error ) {}

	local bodyOrigin = body.GetOrigin();
	if ( ( bodyOrigin - soldier.GetOrigin() ).LengthSqr() > useRadius * useRadius )
	{
		cf_soldier_spawner.ReleaseSoldierErrandAttack( soldier, scope );
		cf_soldier_spawner.IssueErrandMove( soldier, scope, now, bodyOrigin );
		return;
	}

	local active = soldier.GetActiveWeapon();
	local holdingDefib = active != null && active.IsValid()
		&& active.GetClassname() == "weapon_defibrillator";

	if ( !holdingDefib )
	{
		// Not holding it yet. Never press attack in this state - that would
		// fire whatever IS in its hands, at a corpse, at point blank.
		cf_soldier_spawner.ReleaseSoldierErrandAttack( soldier, scope );
		soldier.SwitchToItem( "weapon_defibrillator" );
		return;
	}

	// Face the body, or the engine's own use trace finds nothing. Capped step
	// per tick so it turns rather than snapping, via SnapSoldierAimToPoint.
	cf_soldier_spawner.SnapSoldierAimToPoint( soldier, body.GetCenter(), 180.0 );

	local alreadyForced = ( "cf_soldier_errand_attack_forced" in scope )
		&& scope.cf_soldier_errand_attack_forced;
	if ( alreadyForced )
		return;

	try
	{
		local buttons = NetProps.GetPropInt( soldier, "m_afButtonForced" );
		if ( ( buttons & cf_soldier_spawner.IN_ATTACK ) != 0 )
			return;
		scope["cf_soldier_errand_attack_forced"] <- true;
		NetProps.SetPropInt( soldier, "m_afButtonForced", buttons | cf_soldier_spawner.IN_ATTACK );
		cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
			+ " started a defibrillator hold on " + body + "." );
	}
	catch ( error ) { scope["cf_soldier_errand_attack_forced"] <- false; }
}

//-----------------------------------------------------
// Entry point
//-----------------------------------------------------

// Called once per guard-think tick from the follow branch of
// CFSoldierGuardThink, and from nowhere else. `owner` is the follow leader,
// already validated by the caller.
cf_soldier_spawner.UpdateFollowerErrands <- function( soldier, scope, now, owner )
{
	if ( soldier == null || !soldier.IsValid() || scope == null )
		return;

	if ( !cf_soldier_spawner.follower_errands )
	{
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		return;
	}

	// A help! reinforcement runs no errand that would take something off the
	// map. It follows the caller for one minute and then leaves, so anything it
	// collected - a first aid kit, a defibrillator, a weapon off the floor -
	// would be carried away and destroyed with it when it despawns.
	//
	// v2.3.0 carves out exactly one exception, and only because the objection
	// does not apply to it: ammunition is CONSUMED at the pile, not carried, so
	// a reinforcement that restocks and then withdraws has removed nothing. The
	// carve-out is deliberately not widened past that - see
	// reinforcement_ammo_errand, which remains separately configurable.
	//
	// Everything else stays gated here at the single entry point, so an
	// ordinary follower's behaviour is untouched.
	local temporaryHelp = ( "cf_soldier_help_temp" in scope ) && scope.cf_soldier_help_temp;
	if ( temporaryHelp && !cf_soldier_spawner.reinforcement_ammo_errand )
	{
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		return;
	}

	// Every state below ends the errand rather than pausing it. The item or
	// the body will still be there afterwards, and a half-finished errand
	// carried across a pin or a knockdown is how stale move orders and stuck
	// forced buttons happen.
	if ( soldier.IsIncapacitated() || soldier.IsHangingFromLedge()
		|| cf_soldier_spawner.GetPinnedAttacker( soldier ) != null
		|| owner == null || !owner.IsValid() )
	{
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		return;
	}

	// Never leave the group behind to run an errand - but a weapon is worth
	// more rope than a first aid kit is.
	//
	// Live-reported 2026-08-11 and named outright by the debug log: an unarmed
	// follower kept reporting weapons it could see and would not go for,
	// `nearest is a weapon_smg at 1154 units, scan radius is 3000, 1405 from
	// you (leash 1200)`. The weapon was well inside the search and outside
	// this leash, which is the medkit figure and was never re-asked for
	// weapons - the same inherited-number mistake as the search radius, the
	// retry blackout and the pickup pacing before it.
	//
	// Both bounds have to move together. Raising only the one in
	// FindErrandWeapon would let a follower set off for a weapon and then have
	// the errand cancelled by this check partway there, every time.
	local errandTypeNow = ( "cf_soldier_errand_type" in scope ) ? scope["cf_soldier_errand_type"] : null;
	local maxSeparation = ( errandTypeNow == "weapon" || errandTypeNow == "ammo" )
		? cf_soldier_spawner.errand_weapon_owner_max_separation
		: cf_soldier_spawner.errand_owner_max_separation;
	if ( ( soldier.GetOrigin() - owner.GetOrigin() ).LengthSqr() > maxSeparation * maxSeparation )
	{
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		return;
	}

	if ( !( "cf_soldier_errand_type" in scope ) )
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );

	local errandType = scope["cf_soldier_errand_type"];
	local target = scope["cf_soldier_errand_target"];

	if ( errandType != null )
	{
		// Hard cap on how long a follower may be under our orders. Without it
		// an unreachable target (across a gap, behind a locked door, one floor
		// up) holds the soldier under a move order indefinitely, which is the
		// one thing followers must never be.
		if ( now >= scope["cf_soldier_errand_until"] )
		{
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
				+ " gave up on its " + errandType + " errand (timed out)." );
			cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
			// Same reasoning as the weapon branch's own give-up below: an
			// unarmed follower must not stop looking for ten seconds.
			scope["cf_soldier_errand_next_scan"] <- now + ( ( errandType == "weapon" || errandType == "ammo" )
				? cf_soldier_spawner.errand_weapon_retry_delay
				: cf_soldier_spawner.errand_retry_delay );
			return;
		}

		// Restocking at a map ammo pile. Finished the moment the soldier has
		// something it can fire again - which is asked of FindHeldClassWeapon
		// with requireAmmo rather than of the pile, because a pile that is
		// shared with the real survivors may run out mid-walk and because the
		// soldier may equally have been re-armed by something else while it
		// walked.
		if ( errandType == "ammo" )
		{
			if ( !cf_soldier_spawner.SoldierAllowsAmmoPileResupply( soldier ) )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- 0.0;
				return;
			}

			local ammoConfig = cf_soldier_spawner.GetSoldierConfigForScope( scope );
			if ( ammoConfig == null
				|| cf_soldier_spawner.FindHeldClassWeapon( soldier, ammoConfig, true, true ) != null )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- 0.0;
				return;
			}

			// Gave up: somebody emptied the dispenser, or the presses are spent.
			if ( !cf_soldier_spawner.IsValidErrandPickup( target )
				|| scope["cf_soldier_errand_use_attempts"] >= cf_soldier_spawner.errand_max_use_attempts )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- now + cf_soldier_spawner.errand_weapon_retry_delay;
				return;
			}

			// Mandatory resupply cannot yield merely because an infected is
			// visible. A follower normally runs dry during a fight, and the exp2
			// live capture kept m_hasVisibleThreats set for the rest of the
			// encounter, starving this errand forever. A survivor needing rescue
			// still outranks ammunition.
			if ( cf_soldier_spawner.SurvivorsNeedHelp() )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				return;
			}

			cf_soldier_spawner.RunErrandPickup( soldier, scope, now, target );
			return;
		}

		if ( errandType == "pickup" )
		{
			// Done when the goal is met - the slot filled with anything for an
			// ordinary fetch, or specifically with a defibrillator for a swap,
			// where the soldier walked up already holding a first aid kit and
			// finishing on "the slot is not empty" would be true before it even
			// set off. Also ends if somebody else took the item, the dispenser
			// ran out, or the presses are used up.
			local goal = scope["cf_soldier_errand_goal"];
			local carriedNow = cf_soldier_spawner.GetCarriedErrandItem( soldier );
			local acquired = ( goal == null ) ? ( carriedNow != null ) : ( carriedNow == goal );

			if ( acquired )
			{
				// SUCCESS. The next thing this soldier wants to do is almost
				// always immediate - it has just picked up a defibrillator
				// because somebody is dead, and the body is right there.
				//
				// This used to share the give-up exit below, so a successful
				// pickup was punished with errand_retry_delay: the soldier
				// collected the paddles and then stood still for ten seconds
				// before it would even look for the corpse. Live-reported
				// 2026-08-10 as "he is just standing and like thinking".
				// Re-scan on the very next tick instead.
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- 0.0;
				return;
			}

			// Gave up: somebody else took it, the dispenser ran out, or the
			// presses are used up. THIS is what the retry delay is for - it
			// stops a permanently unreachable item being re-selected on every
			// single scan, forever.
			if ( !cf_soldier_spawner.IsValidErrandPickup( target )
				|| scope["cf_soldier_errand_use_attempts"] >= cf_soldier_spawner.errand_max_use_attempts )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- now + cf_soldier_spawner.errand_retry_delay;
				return;
			}

			// A fight outranks shopping. Native AI has to be free to react.
			if ( NetProps.GetPropInt( soldier, "m_hasVisibleThreats" )
				|| cf_soldier_spawner.SurvivorsNeedHelp() )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				return;
			}

			cf_soldier_spawner.RunErrandPickup( soldier, scope, now, target );
			return;
		}

		if ( errandType == "weapon" )
		{
			// Done when the goal is met, which is not the same question for the
			// two kinds of weapon errand. An unarmed follower is finished on
			// anything of its class. One trading an SMG up for a real rifle is
			// finished only on the rifle - "holding something of my class" was
			// already true before it set off, so sharing that test would end
			// the errand on the tick it started.
			//
			// v2.3.0-exp2: this test has to ask the SAME question the scan that
			// started the errand asked, requireAmmo included. exp1 passed
			// requireAmmo at the two scan sites and not here, and the result was
			// the failure mode this comment already warns about, arriving by a
			// different door: a soldier keeps its spent weapon, so "holding
			// something of my class" was true on the tick the errand started and
			// it completed immediately, every time. The live exp1 log shows it
			// exactly - 59 "picked up a weapon and is armed again" lines for one
			// soldier, each followed straight back by "is unarmed", while the
			// diagnostics show it holding the same weapon entity, clip 0, for
			// the whole session. It never walked anywhere.
			local config = cf_soldier_spawner.GetSoldierConfigForScope( scope );
			local upgrading = scope["cf_soldier_errand_goal"] == "preferred";
			local needsAmmo = !cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope );
			if ( config != null
				&& cf_soldier_spawner.FindHeldClassWeapon( soldier, config, !upgrading, needsAmmo ) != null )
			{
				cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
					+ " picked up a weapon and is armed again." );
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- 0.0;
				return;
			}

			// Resolve a duplicate in-flight claim before either soldier can fire
			// Use. This also repairs errands inherited across a script hot reload;
			// selection-time reservation alone cannot rewrite state already stored
			// in two soldier scopes.
			if ( cf_soldier_spawner.IsErrandWeaponReservedForAnother( soldier, target ) )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- 0.0;
				return;
			}

			// Somebody else took it, the spawner ran out, or the presses were
			// wasted on something that will not be picked up.
			//
			// errand_weapon_retry_delay, not errand_retry_delay: the long
			// blackout is right for a medkit, where re-selecting the same
			// unreachable item every scan forever is the failure mode it
			// exists to stop. It is wrong for an unarmed follower, which has
			// lost the thing it exists for and should be looking again almost
			// immediately - ten seconds of not looking is long enough to be
			// walked straight past another weapon of its class, which is
			// exactly what was live-reported 2026-08-11 ("only when i lead him
			// far away where the weapons are").
			// errand_weapon_max_use_attempts, because the attempt budget and
			// the retry cooldown only mean anything together. Four presses at
			// the item cooldown is 3.2 seconds of trying; four at the weapon
			// cooldown introduced in -exp5 is one second, which is a much
			// smaller window for the engine's own pickup tick to land in. The
			// budget is raised to keep the real duration roughly where it was.
			if ( !cf_soldier_spawner.IsValidErrandPickup( target )
				|| scope["cf_soldier_errand_use_attempts"] >= cf_soldier_spawner.errand_weapon_max_use_attempts )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				scope["cf_soldier_errand_next_scan"] <- now + cf_soldier_spawner.errand_weapon_retry_delay;
				return;
			}

			// A fight still outranks an optional trade-up. It must not cancel a
			// mandatory re-arm, though: exp2 proved a dry follower can retain the
			// visible-threat flag indefinitely and otherwise never reach either
			// ammunition or a replacement weapon. Rescue remains higher priority
			// in both cases.
			if ( ( upgrading && NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) )
				|| cf_soldier_spawner.SurvivorsNeedHelp() )
			{
				cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
				return;
			}

			cf_soldier_spawner.RunErrandPickup( soldier, scope, now, target );
			return;
		}

		// Defibrillator. The body vanishing is the success case - the engine
		// deletes the death model when the revive completes, and our own
		// defibrillator_used handler (RestoreDefibrillatedSoldier) takes it
		// from there for a soldier's body exactly as it does for a player's.
		if ( target == null || !target.IsValid()
			|| cf_soldier_spawner.GetCarriedErrandItem( soldier ) != "weapon_defibrillator" )
		{
			cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
			// Straight on to the next one. With several dead at once the soldier
			// should work through them back to back, not pause a full scan
			// interval between each - that pause is what made a squad revive
			// look hesitant next to a real survivor bot's.
			scope["cf_soldier_errand_next_scan"] <- 0.0;
			return;
		}

		cf_soldier_spawner.RunErrandDefib( soldier, scope, now, target );
		return;
	}

	// Idle: look for something to do, no more often than errand_scan_interval.
	local nextScan = ( "cf_soldier_errand_next_scan" in scope ) ? scope["cf_soldier_errand_next_scan"] : 0.0;
	if ( now < nextScan )
		return;
	scope["cf_soldier_errand_next_scan"] <- now + cf_soldier_spawner.errand_scan_interval;

	// AMMUNITION FIRST, ahead of a replacement weapon and ahead of medical
	// supplies both.
	//
	// A soldier that still HAS its own weapon and only lacks ammunition for it
	// is far better served by a pile than by settling for somebody else's gun:
	// a pile restocks the weapon this soldier already owns, and cf_soldier_
	// weapon, the cross-map carryover record, the defib restore and the laser
	// bit are all keyed off that one classname. Trading it away for a loaded
	// SMG throws all of that at a problem a few presses at a pile would solve.
	//
	// The two conditions read together: "cannot fire anything of its class"
	// AND "is nonetheless carrying something of its class". That second half is
	// what distinguishes a soldier that is merely OUT from one that has been
	// DISARMED - the disarmed one has nothing for a pile to refill and belongs
	// in the weapon branch below.
	local ammoConfig = cf_soldier_spawner.GetSoldierConfigForScope( scope );
	local wantsAmmo = temporaryHelp
		? cf_soldier_spawner.reinforcement_ammo_errand
		: cf_soldier_spawner.follower_ammo_errand;
	wantsAmmo = wantsAmmo && cf_soldier_spawner.SoldierAllowsAmmoPileResupply( soldier );
	if ( wantsAmmo && ammoConfig != null
		&& !cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope )
		&& cf_soldier_spawner.FindHeldClassWeapon( soldier, ammoConfig, true, true ) == null
		&& cf_soldier_spawner.FindHeldClassWeapon( soldier, ammoConfig, true, false ) != null )
	{
		// Unlike optional shopping, mandatory resupply must be allowed to start
		// during a fight. Dry followers commonly keep m_hasVisibleThreats set and
		// exp2 showed that waiting for it to clear can mean waiting forever.
		if ( cf_soldier_spawner.SurvivorsNeedHelp() )
			return;

		local pile = cf_soldier_spawner.FindErrandPickup( soldier,
			cf_soldier_spawner.errand_ammo_classnames,
			cf_soldier_spawner.errand_ammo_search_radius );
		if ( pile != null )
		{
			scope["cf_soldier_errand_type"] <- "ammo";
			scope["cf_soldier_errand_target"] <- pile;
			scope["cf_soldier_errand_goal"] <- null;
			scope["cf_soldier_errand_until"] <- now + cf_soldier_spawner.errand_weapon_move_timeout;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
				+ " is out of ammunition and going for a " + pile.GetClassname() + "." );
			return;
		}
	}

	// Everything below this line takes something off the map permanently, so
	// it is ordinary followers only. A reinforcement reaches here solely
	// because the ammo carve-out above let it past the gate at the top of this
	// function; it must not go on to collect a weapon, a kit or paddles it
	// would destroy on withdrawal.
	if ( temporaryHelp )
		return;

	// Being armed outranks everything else a follower can be doing. A soldier
	// with only the stopgap pistol has lost the thing it exists for, and a
	// medkit does not help with that.
	//
	// Only ever reached with follower_weapon_scavenge on, because that is what
	// leaves a follower disarmed in the first place - with it off,
	// RecoverMissingSoldierWeapon hands the weapon straight back and this
	// branch never sees an unarmed follower to begin with.
	if ( cf_soldier_spawner.follower_weapon_scavenge )
	{
		// Three states, not two:
		//
		//   holding a weapon it wants  - nothing to do here at all
		//   holding a second-choice one - look for something better, and if
		//                                 there is none, carry on to the
		//                                 medkit shopping below like any
		//                                 other armed follower
		//   holding neither             - unarmed: take anything of its class,
		//                                 and do nothing else until it has
		//
		// The middle state is why this block no longer simply returns. A
		// follower carrying an SMG is a working soldier, and should not be
		// barred from collecting a first aid kit just because it would prefer
		// a rifle it cannot see.
		// v2.3.0: a spent weapon counts as no weapon here, so a follower that
		// has run dry goes looking exactly as a disarmed one does - which is
		// what makes depletion reuse this whole machinery instead of needing a
		// second copy of it.
		//
		// Only when this soldier's ammunition is actually finite. Under
		// unlimited ammo a weapon can read as momentarily spent between the
		// clip emptying and HandleSoldierAmmo topping it back up - most of all
		// the M60, which carries no reserve at all and is replaced outright -
		// and treating that as "unarmed" would send a Special Class follower
		// shopping every time it emptied a belt.
		local weaponConfig = cf_soldier_spawner.GetSoldierConfigForScope( scope );
		local needsAmmo = !cf_soldier_spawner.SoldierHasUnlimitedAmmo( scope );
		if ( weaponConfig != null
			&& cf_soldier_spawner.FindHeldClassWeapon( soldier, weaponConfig, false, needsAmmo ) == null )
		{
			local unarmed = cf_soldier_spawner.FindHeldClassWeapon( soldier, weaponConfig, true, needsAmmo ) == null;

			// Look again sooner than the shared scan interval allows. Half a
			// second between looks is right for a follower deciding whether to
			// detour for a medkit; for one standing next to a rifle with only
			// a pistol it is half a second of hesitation nobody wants to
			// watch. Overwrites the interval the shared gate above just set.
			//
			// Only when actually unarmed. A follower carrying a second-choice
			// weapon is in no hurry, and it falls through to the ordinary
			// errands below, which should keep their own pacing.
			if ( unarmed )
				scope["cf_soldier_errand_next_scan"] <- now + cf_soldier_spawner.errand_weapon_scan_interval;

			// Report why an unarmed follower is standing there doing nothing,
			// throttled hard because it would otherwise print twice a second
			// for the whole time it has no weapon. Every branch below is a
			// legitimate reason to do nothing; the point is being able to tell
			// them apart afterwards from a log.
			local nextReport = ( "cf_soldier_errand_weapon_report" in scope )
				? scope["cf_soldier_errand_weapon_report"] : 0.0;
			local report = now >= nextReport;
			if ( report )
				scope["cf_soldier_errand_weapon_report"] <- now
					+ cf_soldier_spawner.errand_weapon_report_interval;

			local state = unarmed ? "is unarmed" : "wants a better weapon";

			// Visible infected veto only an optional trade-up. An unarmed/dry
			// follower must keep looking or a continuous fight starves the only
			// paths that can make its primary usable again.
			if ( !unarmed && NetProps.GetPropInt( soldier, "m_hasVisibleThreats" ) )
			{
				// An armed follower still has medical shopping to consider, and
				// that branch applies its own combat gate below.
			}
			else if ( cf_soldier_spawner.SurvivorsNeedHelp() )
			{
				if ( report && unarmed )
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
						+ " " + state + " but will not go for a weapon - somebody is down or pinned." );
				if ( unarmed )
					return;
			}
			else
			{
				// Trading up searches ONLY the weapons this class actually
				// wants. Including the second-choice list would let a follower
				// carrying an SMG set off after another SMG, forever.
				local gun = cf_soldier_spawner.FindErrandWeapon( soldier, weaponConfig, owner, unarmed, needsAmmo );
				if ( gun == null && report && unarmed )
				{
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
						+ " is unarmed and found no weapon of its class in range"
						+ cf_soldier_spawner.DescribeNearestClassWeapon( soldier, weaponConfig, owner ) + "." );
				}
				if ( gun != null )
				{
					scope["cf_soldier_errand_type"] <- "weapon";
					scope["cf_soldier_errand_target"] <- gun;
					// The goal is what tells the errand when it is finished.
					// A trade-up already satisfies "holding something of my
					// class" before it starts, so it needs the stricter test.
					scope["cf_soldier_errand_goal"] <- unarmed ? null : "preferred";
					scope["cf_soldier_errand_until"] <- now + cf_soldier_spawner.errand_weapon_move_timeout;
					cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
						+ " " + state + " and going for a " + gun.GetClassname() + "." );
					return;
				}
			}

			// An UNARMED follower does not go shopping for medical supplies -
			// nothing found means it keeps the pistol and looks again next
			// scan, which is the intended end state on a map with no weapon of
			// its class. One that is merely carrying a second-choice weapon is
			// a working soldier and falls through to the ordinary errands.
			if ( unarmed )
				return;
		}
	}

	local carried = cf_soldier_spawner.GetCarriedErrandItem( soldier );

	// Defibrillator first: a body on the ground outranks an item on a shelf.
	if ( cf_soldier_spawner.follower_errand_defib && carried == "weapon_defibrillator"
		&& !cf_soldier_spawner.IsAnotherSoldierHoldingDefib( soldier ) )
	{
		local body = cf_soldier_spawner.FindErrandDeathModel( soldier );
		if ( body != null )
		{
			scope["cf_soldier_errand_type"] <- "defib";
			scope["cf_soldier_errand_target"] <- body;
			scope["cf_soldier_errand_until"] <- now + cf_soldier_spawner.errand_move_timeout
				+ cf_soldier_spawner.errand_defib_hold_allowance;
			cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
				+ " is going to defibrillate " + body + "." );
			return;
		}
	}

	// What is this soldier shopping for, and in what ORDER?
	//
	// Live-reported 2026-08-10: soldiers "pick up defib randomly even though
	// there's a first aid kit". They did, and it was this: the search took the
	// NEAREST of all four classnames at once with no preference between them,
	// so a defibrillator two steps closer than a kit won every time - including
	// with nobody dead to use it on, which is the one situation where a
	// defibrillator is worth nothing and a kit is worth a great deal.
	//
	// Real survivor bots choose by NEED first and distance second. That is what
	// the ordering below reproduces:
	//
	//   somebody is dead -> defibrillator, falling back to a first aid kit only
	//                       if there is no defibrillator to be had
	//   nobody is dead   -> first aid kit, falling back to a defibrillator only
	//                       if there is no kit to be had
	//
	// Each entry is [classnames to search, what must end up in the slot]. The
	// first entry that finds anything wins, so the ORDER of this list is the
	// priority - distance only ever decides between items of the same kind.
	local preference = [];
	local goal = null;

	// Is there a body in range at all? Deliberately NOT gated on whether
	// another soldier is already carrying paddles: that yield belongs on the
	// ACTION (walking to a specific corpse, where two soldiers converging is
	// genuinely wasteful), not on the shopping. Gating the shopping on it
	// produced visible dithering in the live log - a soldier collected a first
	// aid kit because a squadmate happened to be holding a defibrillator, then
	// swapped that same kit for paddles a second later when the squadmate
	// spent theirs.
	local bodyPresent = cf_soldier_spawner.follower_errand_defib
		&& cf_soldier_spawner.FindErrandDeathModel( soldier ) != null;

	if ( carried == null )
	{
		// An empty slot takes either item, but not with equal enthusiasm.
		if ( bodyPresent )
		{
			preference.append( [ cf_soldier_spawner.errand_defib_pickup_classnames, "weapon_defibrillator" ] );
			preference.append( [ cf_soldier_spawner.errand_medkit_classnames, "weapon_first_aid_kit" ] );
		}
		else
		{
			preference.append( [ cf_soldier_spawner.errand_medkit_classnames, "weapon_first_aid_kit" ] );
			preference.append( [ cf_soldier_spawner.errand_defib_pickup_classnames, "weapon_defibrillator" ] );
		}
	}
	else if ( carried == "weapon_defibrillator" && !bodyPresent )
	{
		// Nobody left to revive, so the paddles are dead weight in the one slot
		// a soldier has for keeping itself alive. Trade them back for a first
		// aid kit - the mirror of the swap below, and what closes the loop
		// reported live 2026-08-10: after reviving everyone the soldier stood
		// there holding a spent-purpose defibrillator and ignored a first aid
		// kit at its feet, because its slot was technically full.
		//
		// The defibrillator is dropped, not destroyed, so it stays on the floor
		// as an ordinary pickup. If somebody dies again, the swap below sends
		// the soldier straight back to it.
		preference.append( [ cf_soldier_spawner.errand_medkit_classnames, "weapon_first_aid_kit" ] );
	}
	else if ( carried == "weapon_first_aid_kit" && bodyPresent
		&& !cf_soldier_spawner.IsAnotherSoldierHoldingDefib( soldier ) )
	{
		// Trade the kit for the paddles. This is what a real survivor bot does
		// and what soldiers were visibly not doing (live-reported 2026-08-10):
		// they would stand next to a defibrillator with a dead teammate on the
		// floor and keep the first aid kit, because the slot was not empty.
		//
		// Strictly gated on there being a body worth reviving right now, so a
		// soldier never throws away a perfectly good medkit for paddles it has
		// no use for. The kit it drops stays on the floor, and it is free to
		// pick that same kit back up once the defibrillator has been spent -
		// the empty-slot branch above handles that on a later scan.
		preference.append( [ cf_soldier_spawner.errand_defib_pickup_classnames, "weapon_defibrillator" ] );
	}

	if ( preference.len() == 0 )
		return;

	if ( NetProps.GetPropInt( soldier, "m_hasVisibleThreats" )
		|| cf_soldier_spawner.SurvivorsNeedHelp() )
		return;

	local item = null;
	foreach ( entry in preference )
	{
		item = cf_soldier_spawner.FindErrandPickup( soldier, entry[0] );
		if ( item != null )
		{
			goal = entry[1];
			break;
		}
	}
	if ( item == null )
		return;

	scope["cf_soldier_errand_type"] <- "pickup";
	scope["cf_soldier_errand_target"] <- item;
	scope["cf_soldier_errand_goal"] <- goal;
	scope["cf_soldier_errand_until"] <- now + cf_soldier_spawner.errand_move_timeout;
	cf_soldier_spawner.DebugLog( "[CF Finale Soldiers][ERRAND] entIndex=" + soldier.GetEntityIndex()
		+ " is going for " + item.GetClassname()
		+ ( ( carried != null ) ? " (swapping out its " + carried + ")" : "" ) + "." );
}
