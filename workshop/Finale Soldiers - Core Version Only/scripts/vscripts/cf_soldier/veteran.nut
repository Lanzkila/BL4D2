//-----------------------------------------------------
// Finale Soldiers - veteran AI
//-----------------------------------------------------
// Judgement layer for the v2.8.0 experimental run (docs/FEATURE_VETERAN_AI.md).
// Behaviour only: nothing in here deals damage, scales damage or touches
// FireExpertAssist. Soldiers act through their real weapon (native fire after a
// latched BOT_CMD_ATTACK) exactly like a survivor holding that gun.
//
// Every entry point is gated by veteran_ai_enabled plus a per-phase flag at its
// CALL SITE, and the v2.7.1 call it stands next to is left in place, so with the
// master switch off the code path is exactly the v2.7.1 one.
//
// Phase A - pin emergencies:
//   VeteranScanPins        one cached scan of every pinned victim: real survivors,
//                          followers, help! reinforcements and posted soldiers
//   VeteranSelectPin       scored, latched choice for one observer; same return
//                          shape as AcquireRescueTarget so the stationary branch
//                          in movement.nut reuses its command and assist code
//   UpdateVeteranFollowerPinRescue
//                          followers / reinforcements latch a pinner with the
//                          real weapon only, then hand back to native following
//
// Attaches to the cf_soldier_spawner root-table object; calls resolve at call
// time, so include order does not matter (see docs/REFACTOR_MODULE_PLAN.md).

// Pin kinds, most urgent first. A Charger carry can become a death charge, a
// pummel is the highest sustained damage, then Smoker, Hunter, Jockey. A Smoker
// pull near a drop would rank higher, but reading a drop from script is
// UNVERIFIED - Verify by: tracing downward from the pulled victim's path and
// logging the result under !cfdebug before trusting it for scoring.
cf_soldier_spawner.veteran_pin_props <- [
	{ prop = "m_carryAttacker", score = 110.0, kind = "charger-carry" },
	{ prop = "m_pummelAttacker", score = 100.0, kind = "charger-pummel" },
	{ prop = "m_tongueOwner", score = 70.0, kind = "smoker" },
	{ prop = "m_pounceAttacker", score = 60.0, kind = "hunter" },
	{ prop = "m_jockeyAttacker", score = 45.0, kind = "jockey" }
];

cf_soldier_spawner.veteran_pin_scan <- [];
cf_soldier_spawner.veteran_pin_scan_time <- -100.0;

cf_soldier_spawner.VeteranPinEnabled <- function()
{
	return cf_soldier_spawner.veteran_ai_enabled && cf_soldier_spawner.veteran_pin_priority;
}

// What kind of victim this is, for scoring and the log. Posted soldiers are
// team 4, which IsSurvivor can disagree about, so soldiers are identified by
// IsSpawnedSoldier and never asked IsSurvivor.
cf_soldier_spawner.GetVeteranVictimKind <- function( victim )
{
	if ( cf_soldier_spawner.IsSpawnedSoldier( victim ) )
	{
		if ( victim.ValidateScriptScope() )
		{
			local scope = victim.GetScriptScope();
			if ( ( "cf_soldier_help_temp" in scope ) && scope.cf_soldier_help_temp )
				return "reinforcement";
			if ( ( "cf_soldier_following" in scope ) && scope.cf_soldier_following )
				return "follower";
		}
		return "soldier";
	}

	return IsPlayerABot( victim ) ? "bot" : "human";
}

// Base pin score plus the victim modifiers: low health and black-and-white
// raise it, and a human outranks a bot outranks a soldier.
cf_soldier_spawner.ScoreVeteranPin <- function( victim, baseScore, victimKind )
{
	local score = baseScore;

	try
	{
		if ( victim.GetHealth() <= 40 )
			score += 15.0;
	}
	catch ( error ) {}

	try
	{
		if ( NetProps.GetPropInt( victim, "m_bIsOnThirdStrike" ) != 0 )
			score += 10.0;
	}
	catch ( error ) {}

	if ( victimKind == "human" )
		score += 20.0;
	else if ( victimKind == "bot" )
		score += 10.0;

	return score;
}

// Every pinned victim on the map, cached so all soldiers in one guard tick share
// a single walk of the player list. Entries: { victim, attacker, score, kind,
// victimKind }. A victim pinned by two infected yields one entry per pinner.
cf_soldier_spawner.VeteranScanPins <- function( now )
{
	local age = now - cf_soldier_spawner.veteran_pin_scan_time;
	if ( age >= 0.0 && age < cf_soldier_spawner.veteran_pin_scan_interval )
		return cf_soldier_spawner.veteran_pin_scan;

	local pins = [];
	for ( local victim; victim = Entities.FindByClassname( victim, "player" ); )
	{
		if ( victim == null || !victim.IsValid() || victim.IsDead() )
			continue;

		// A soldier is a victim whatever team it is parked on. Anyone else must
		// be an ordinary survivor.
		local isSoldier = cf_soldier_spawner.IsSpawnedSoldier( victim );
		if ( !isSoldier && !victim.IsSurvivor() )
			continue;

		local victimKind = null;
		foreach ( info in cf_soldier_spawner.veteran_pin_props )
		{
			local attacker = cf_soldier_spawner.GetSafeEntityProp( victim, info.prop );
			if ( !cf_soldier_spawner.IsValidEnemyTarget( attacker ) )
				continue;

			if ( victimKind == null )
				victimKind = cf_soldier_spawner.GetVeteranVictimKind( victim );

			pins.append( {
				victim = victim,
				attacker = attacker,
				score = cf_soldier_spawner.ScoreVeteranPin( victim, info.score, victimKind ),
				kind = info.kind,
				victimKind = victimKind
			} );
		}
	}

	cf_soldier_spawner.veteran_pin_scan = pins;
	cf_soldier_spawner.veteran_pin_scan_time = now;
	return pins;
}

// Best pin this observer can act on among the ranked candidates: a clear shot
// wins, a pinner walled off by commons is taken only when nothing clearer exists
// (same rule as FindFirstEngageableCandidate). A pin whose attacker is
// excludeAttacker, or scores below minScore, is skipped.
cf_soldier_spawner.VeteranFirstEngageable <- function( observer, ranked, excludeAttacker, minScore )
{
	local blocked = null;

	foreach ( entry in ranked )
	{
		local pin = entry.pin;
		if ( excludeAttacker != null && pin.attacker == excludeAttacker )
			continue;
		if ( pin.score < minScore )
			continue;

		local solution = cf_soldier_spawner.GetAimSolution( observer, pin.attacker );
		if ( solution.point != null )
			return { pin = pin, solution = solution };

		if ( blocked == null && solution.blocker != null )
			blocked = { pin = pin, solution = solution };
	}

	return blocked;
}

cf_soldier_spawner.LogVeteranPin <- function( observer, scope, now, pin, distance, why )
{
	if ( !cf_soldier_spawner.debug_enabled )
		return;

	local lastLog = ( "cf_soldier_vet_log_at" in scope ) ? scope.cf_soldier_vet_log_at : -100.0;
	if ( now - lastLog < cf_soldier_spawner.veteran_pin_log_interval )
		return;
	scope.cf_soldier_vet_log_at <- now;

	// The DLBE label is read for the log only, never branched on - z_difficulty
	// reports Impossible above Expert, so the live convars are the truth.
	local level = "";
	if ( "DLBE_GetLevel" in getroottable() )
	{
		try { level = " dlbe=" + ::DLBE_GetLevel(); }
		catch ( error ) {}
	}

	cf_soldier_spawner.DebugLog( "[VETERAN] pin " + why + ": entIndex=" + observer.GetEntityIndex()
		+ " chose " + pin.kind + " (ent " + pin.attacker.GetEntityIndex() + ") on " + pin.victimKind
		+ " score=" + pin.score + " range=" + distance.tointeger() + level );
}

// Scored, latched pin choice for one observer. Returns null when nothing is
// engageable, otherwise the AcquireRescueTarget shape:
//   { entity, aimPoint, blocker, blockerPoint, targetPoint }
//
// The latch lives in scope[targetKey] / scope[untilKey] so the stationary branch
// can keep using the v2.7.1 fields (which the isPinned reset in movement.nut
// already clears) while followers keep their own. Same rules as
// AcquireRescueTarget - hold the target for rescue_target_grace while it is
// traceable - plus one: a higher-scoring pin may replace a latched one only
// after the latch has held veteran_pin_switch_hold seconds and beats it by
// veteran_pin_switch_margin, so two pins cannot flap the target.
cf_soldier_spawner.VeteranSelectPin <- function( observer, scope, now, maxRange, targetKey, untilKey )
{
	local pins = cf_soldier_spawner.VeteranScanPins( now );
	local origin = observer.GetOrigin();
	local maxRangeSqr = maxRange * maxRange;

	// Candidates in range, highest score first; distance is only a tiebreak.
	local ranked = [];
	foreach ( pin in pins )
	{
		if ( pin.victim == observer || !pin.victim.IsValid() )
			continue;
		if ( !cf_soldier_spawner.IsValidEnemyTarget( pin.attacker ) )
			continue;

		local distance = ( pin.attacker.GetOrigin() - origin ).Length();
		if ( distance * distance > maxRangeSqr )
			continue;

		local entry = { pin = pin, distance = distance, rank = pin.score - distance / 1000.0 };
		local inserted = false;
		for ( local i = 0; i < ranked.len(); i++ )
		{
			if ( entry.rank > ranked[i].rank )
			{
				ranked.insert( i, entry );
				inserted = true;
				break;
			}
		}
		if ( !inserted )
			ranked.append( entry );
		if ( ranked.len() > 8 )
			ranked.remove( 8 );
	}

	local latched = ( targetKey in scope ) ? scope[targetKey] : null;
	local latchUntil = ( untilKey in scope ) ? scope[untilKey] : 0.0;
	local latchedHeld = latched != null && cf_soldier_spawner.IsValidEnemyTarget( latched ) && now < latchUntil;

	// Is the latched attacker still pinning someone, and how urgent is it?
	local latchedPinned = false;
	local latchedScore = 0.0;
	if ( latchedHeld )
	{
		foreach ( entry in ranked )
		{
			if ( entry.pin.attacker == latched )
			{
				latchedPinned = true;
				latchedScore = entry.pin.score;
				break;
			}
		}
	}

	local since = ( "cf_soldier_vet_pin_since" in scope ) ? scope.cf_soldier_vet_pin_since : 0.0;
	local picked = null;
	if ( !latchedHeld || !latchedPinned )
	{
		// Nothing held, or the pinner let go: pick afresh at once.
		picked = cf_soldier_spawner.VeteranFirstEngageable( observer, ranked, null, -1.0 );
	}
	else if ( ( now - since ) >= cf_soldier_spawner.veteran_pin_switch_hold )
	{
		// Challenger check is throttled: it traces up to eight aim solutions.
		local nextScan = ( "cf_soldier_vet_pin_scan_at" in scope ) ? scope.cf_soldier_vet_pin_scan_at : 0.0;
		if ( now >= nextScan )
		{
			scope.cf_soldier_vet_pin_scan_at <- now + 0.25;
			picked = cf_soldier_spawner.VeteranFirstEngageable( observer, ranked, latched,
				latchedScore + cf_soldier_spawner.veteran_pin_switch_margin );
		}
	}

	if ( picked != null )
	{
		local isNew = picked.pin.attacker != latched;
		scope[targetKey] <- picked.pin.attacker;
		scope[untilKey] <- now + cf_soldier_spawner.rescue_target_grace;
		if ( isNew )
		{
			scope.cf_soldier_vet_pin_since <- now;
			scope.cf_soldier_vet_pin_score <- picked.pin.score;
			local distance = ( picked.pin.attacker.GetOrigin() - origin ).Length();
			cf_soldier_spawner.LogVeteranPin( observer, scope, now, picked.pin, distance,
				latchedHeld ? "switch" : "new" );
		}

		return { entity = picked.pin.attacker, aimPoint = picked.solution.point,
			blocker = picked.solution.blocker, blockerPoint = picked.solution.blockerPoint,
			targetPoint = picked.solution.targetPoint };
	}

	if ( latchedHeld )
	{
		local solution = cf_soldier_spawner.GetAimSolution( observer, latched );
		// A shootable wall counts as live contact, same as a clear shot.
		if ( solution.point != null || solution.blocker != null )
			scope[untilKey] <- now + cf_soldier_spawner.rescue_target_grace;
		return { entity = latched, aimPoint = solution.point, blocker = solution.blocker,
			blockerPoint = solution.blockerPoint, targetPoint = solution.targetPoint };
	}

	scope[targetKey] <- null;
	scope[untilKey] <- 0.0;
	return null;
}

// Releases a follower's pin engagement: one BOT_CMD_RESET hands it back to
// native AI. Follow state is script-side (cf_soldier_following), and
// ToggleSoldierFollow itself issues a RESET on a soldier that stays following,
// so a RESET here cannot drop the follow.
cf_soldier_spawner.ReleaseVeteranFollowerPin <- function( soldier, scope )
{
	if ( ( "cf_soldier_vet_engaged" in scope ) && scope.cf_soldier_vet_engaged )
		CommandABot( { cmd = DirectorScript.BOT_CMD_RESET, bot = soldier } );

	scope.cf_soldier_vet_engaged <- false;
	scope.cf_soldier_vet_commanded <- null;
	scope.cf_soldier_vet_command_time <- 0.0;
}

// Followers and help! reinforcements. While a pin emergency sits within
// veteran_pin_follower_range and the pinner has a clear or blocked-by-commons
// aim solution, the soldier latches BOT_CMD_ATTACK on it and refreshes on the
// rescue_command_refresh beat. The real weapon only: no FireExpertAssist and no
// penetration. When commons wall off the pinner the command goes to the common
// in the lane so the lane opens. Once the latch expires one RESET returns the
// soldier to native following. Returns true while engaged, so the caller skips
// the rest of the follow tick.
//
// Hazard outranks this: while a hazard threat is live native AI keeps the
// wheel, same ordering the stationary branch uses.
cf_soldier_spawner.UpdateVeteranFollowerPinRescue <- function( soldier, scope, now, hazardThreat )
{
	local leaving = ( "cf_soldier_help_leaving" in scope ) && scope.cf_soldier_help_leaving;

	local rescue = null;
	if ( !leaving && hazardThreat == null )
	{
		rescue = cf_soldier_spawner.VeteranSelectPin( soldier, scope, now,
			cf_soldier_spawner.veteran_pin_follower_range, "cf_soldier_vet_target", "cf_soldier_vet_until" );
	}

	if ( rescue == null )
	{
		cf_soldier_spawner.ReleaseVeteranFollowerPin( soldier, scope );
		return false;
	}

	local engaged = ( "cf_soldier_vet_engaged" in scope ) && scope.cf_soldier_vet_engaged;
	if ( !engaged )
	{
		// A pin outranks every errand.
		cf_soldier_spawner.CancelSoldierErrand( soldier, scope );
		scope.cf_soldier_vet_engaged <- true;
		scope.cf_soldier_vet_commanded <- null;
		scope.cf_soldier_vet_command_time <- 0.0;
	}

	// Shoot the pinner when there is a clear shot, otherwise the common standing
	// in the lane. Both null means real geometry is in the way: keep the latch
	// and the standing command, change nothing this tick.
	local commandTarget = null;
	if ( rescue.aimPoint != null )
		commandTarget = rescue.entity;
	else if ( rescue.blocker != null )
		commandTarget = rescue.blocker;

	local commanded = ( "cf_soldier_vet_commanded" in scope ) ? scope.cf_soldier_vet_commanded : null;
	local commandedAt = ( "cf_soldier_vet_command_time" in scope ) ? scope.cf_soldier_vet_command_time : 0.0;

	// The first command goes out on the first tick the pin is seen. A changed
	// target waits veteran_pin_retarget_min so a lane that keeps changing cannot
	// bring back the per-tick command churn that stops a bot from ever firing.
	local issue = false;
	if ( commandTarget != null )
	{
		if ( commanded == null )
			issue = true;
		else if ( commandTarget != commanded && ( now - commandedAt ) >= cf_soldier_spawner.veteran_pin_retarget_min )
			issue = true;
		else if ( ( now - commandedAt ) >= cf_soldier_spawner.rescue_command_refresh )
			issue = true;
	}

	if ( issue )
	{
		CommandABot( { cmd = DirectorScript.BOT_CMD_ATTACK, target = commandTarget, bot = soldier } );
		scope.cf_soldier_vet_commanded <- commandTarget;
		scope.cf_soldier_vet_command_time <- now;
	}

	return true;
}
