// Kirin L4B2 extension - rescue, roles, sharing and squad coordination.

::KirinL4B2.VictimScore <- function (survivor)
{
	if (!IsAliveSurvivor(survivor))
		return -1;
	local score = 0;
	if (::Left4Utils.IsPlayerHeld(survivor))
		score += 1000;
	if (survivor.IsHangingFromLedge())
		score += 850;
	if (survivor.IsIncapacitated())
		score += IsThirdStrike(survivor) ? 760 : 620;
	if (IsThirdStrike(survivor))
		score += 180;
	local totalHealth = survivor.GetHealth() + survivor.GetHealthBuffer();
	if (totalHealth <= ::Left4Bots.Settings.kirin_share_health)
		score += 120 - totalHealth;
	return score;
}

::KirinL4B2.FindPriorityVictim <- function ()
{
	if (!::Left4Bots.Settings.kirin_victim_priority)
	{
		foreach (survivor in GetAllSurvivors())
		{
			if (::Left4Utils.IsPlayerHeld(survivor) || survivor.IsIncapacitated() || survivor.IsHangingFromLedge())
				return survivor;
		}
		return null;
	}
	local best = null;
	local bestScore = 0;
	foreach (survivor in GetAllSurvivors())
	{
		local score = VictimScore(survivor);
		if (score > bestScore)
		{
			best = survivor;
			bestScore = score;
		}
	}
	return best;
}

::KirinL4B2.IsLineOfFireSafe <- function (bot, threat)
{
	if (!::Left4Bots.Settings.kirin_line_of_fire_safety || !IsValid(bot) || !IsValid(threat))
		return true;
	local start = bot.EyePosition();
	local finish = threat.GetCenter();
	local line = finish - start;
	local length = line.Length();
	if (length < 1)
		return true;
	line.Norm();
	local width = ::Left4Bots.Settings.kirin_line_of_fire_width.tofloat();
	foreach (survivor in GetAllSurvivors())
	{
		if (survivor == bot)
			continue;
		local relative = survivor.GetCenter() - start;
		local along = line.Dot(relative);
		if (along <= 24 || along >= length - 24)
			continue;
		local nearest = start + (line * along);
		if ((survivor.GetCenter() - nearest).Length() <= width)
			return false;
	}
	return true;
}

::KirinL4B2.FocusThreat <- function (bot, threat, duration = 0.6)
{
	if (!IsMovableBot(bot) || !IsValid(threat))
		return false;
	if (!IsLineOfFireSafe(bot, threat))
		return false;
	local scope = bot.GetScriptScope();
	scope.BotSetAim(AI_AIM_TYPE.Shoot, threat, duration);
	::Left4Utils.BotCmdAttack(bot, threat);
	GetBotState(bot).lastCombat = Time();
	return true;
}

::KirinL4B2.FindAvailableRescuer <- function (victim, preferredRole, usedBots)
{
	local best = null;
	local bestDistance = 9999999.0;
	local fallback = null;
	local fallbackDistance = 9999999.0;
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot) || bot == victim)
			continue;
		local botId = bot.GetPlayerUserId();
		if (usedBots && (botId in usedBots))
			continue;
		local distance = (bot.GetOrigin() - victim.GetOrigin()).Length();
		if (distance < fallbackDistance)
		{
			fallback = bot;
			fallbackDistance = distance;
		}
		if (GetRole(bot) == preferredRole && distance < bestDistance)
		{
			best = bot;
			bestDistance = distance;
		}
	}
	return best ? best : fallback;
}

::KirinL4B2.RescueVictim <- function (victim, now, usedBots = null)
{
	if (!::Left4Bots.Settings.kirin_rescue_coordinator || !IsAliveSurvivor(victim))
		return false;

	local attacker = ::Left4Utils.GetCurrentAttacker(victim);
	local preferred = (::Left4Bots.Settings.kirin_class_rescue && attacker) ? "assault" : "medic";
	local victimId = victim.GetPlayerUserId();
	local rescuer = null;
	local assignment = (victimId in RescueAssignments) ? RescueAssignments[victimId] : null;
	if (assignment)
	{
		rescuer = g_MapScript.GetPlayerFromUserID(assignment.bot);
		if (!IsMovableBot(rescuer) || (usedBots && (assignment.bot in usedBots)) || (::Left4Bots.Settings.kirin_rescue_timeout && (now - assignment.lastProgress) >= ::Left4Bots.Settings.kirin_rescue_timeout_seconds))
		{
			delete RescueAssignments[victimId];
			assignment = null;
			rescuer = null;
		}
	}
	if (!rescuer)
		rescuer = FindAvailableRescuer(victim, preferred, usedBots);
	if (!rescuer)
		return false;

	local rescuerId = rescuer.GetPlayerUserId();
	local state = GetBotState(rescuer);
	local distance = (rescuer.GetOrigin() - victim.GetOrigin()).Length();
	if (distance > ::Left4Bots.Settings.kirin_rescue_range)
		return false;

	if (!assignment)
	{
		assignment = { bot = rescuerId, started = now, lastProgress = now, lastDistance = distance };
		RescueAssignments[victimId] <- assignment;
	}
	else if (distance + 16 < assignment.lastDistance)
	{
		assignment.lastProgress = now;
		assignment.lastDistance = distance;
	}
	if (usedBots)
		usedBots[rescuerId] <- true;
	state.lastRescue = now;
	LastStatus = "rescue " + victim.GetPlayerName();

	if (attacker && IsValid(attacker))
	{
		if (distance <= 115 && ::Left4Utils.CanTraceTo(rescuer, attacker, ::Left4Bots.Settings.tracemask_others))
			::Left4Bots.PlayerPressButton(rescuer, BUTTON_SHOVE, 0.05, attacker, 0, 0, true);
		else if (::Left4Utils.CanTraceTo(rescuer, attacker, ::Left4Bots.Settings.tracemask_others))
			FocusThreat(rescuer, attacker, 0.8);
		else if (::Left4Bots.Settings.kirin_smoker_reposition && (now - state.lastMove) >= 0.8)
		{
			local approach = SnapToSafeGround(victim.GetOrigin());
			if (approach)
			{
				::Left4Bots.BotHighPriorityMove(rescuer, approach);
				state.lastMove = now;
			}
		}
		return true;
	}

	if (victim.IsIncapacitated() || victim.IsHangingFromLedge())
	{
		if (distance <= ::Left4Bots.Settings.kirin_rescue_use_range)
			::Left4Bots.PlayerPressButton(rescuer, BUTTON_USE, 0.20, victim, 0, 0, true);
		else if ((now - state.lastMove) >= 0.8)
		{
			local approach = SnapToSafeGround(victim.GetOrigin());
			if (approach)
			{
				::Left4Bots.BotHighPriorityMove(rescuer, approach);
				state.lastMove = now;
			}
		}
		return true;
	}

	return false;
}

::KirinL4B2.RescueTick <- function (now)
{
	local expired = [];
	foreach (victimId, assignment in RescueAssignments)
	{
		local victim = g_MapScript.GetPlayerFromUserID(victimId);
		if (!IsAliveSurvivor(victim) || (!::Left4Utils.IsPlayerHeld(victim) && !victim.IsIncapacitated() && !victim.IsHangingFromLedge()))
			expired.append(victimId);
	}
	foreach (victimId in expired)
		delete RescueAssignments[victimId];

	local victims = [];
	foreach (survivor in GetAllSurvivors())
	{
		if (::Left4Utils.IsPlayerHeld(survivor) || survivor.IsIncapacitated() || survivor.IsHangingFromLedge())
			victims.append(survivor);
	}
	if (victims.len() == 0)
		return;
	victims.sort(function (left, right)
	{
		local lscore = ::KirinL4B2.VictimScore(left);
		local rscore = ::KirinL4B2.VictimScore(right);
		if (lscore == rscore) return 0;
		return lscore > rscore ? -1 : 1;
	});
	local usedBots = {};
	local maximum = ::Left4Bots.Settings.kirin_multi_rescue ? ::Left4Bots.Settings.kirin_rescue_max_bots.tointeger() : 1;
	for (local i = 0; i < victims.len() && i < maximum; i++)
		RescueVictim(victims[i], now, usedBots);
}

::KirinL4B2.CoverTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_auto_cover)
		return;

	local protected = null;
	local coverOrigin = null;
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot))
			continue;
		local reviveTarget = null;
		try { reviveTarget = NetProps.GetPropEntity(bot, "m_reviveTarget"); }
		catch (exception) { reviveTarget = null; }
		local usingAction = false;
		if (::Left4Bots.Settings.kirin_action_cover)
		{
			try { usingAction = NetProps.GetPropInt(bot, "m_iCurrentUseAction") > 0; }
			catch (exception) { usingAction = false; }
		}
		if ((reviveTarget && IsValid(reviveTarget)) || usingAction)
		{
			protected = bot;
			coverOrigin = bot.GetOrigin();
			break;
		}
	}

	if (!protected && ::Left4Bots.Settings.kirin_bodyguard)
	{
		foreach (human in GetHumans())
		{
			if (IsCritical(human))
			{
				protected = human;
				coverOrigin = human.GetOrigin();
				break;
			}
		}
	}

	if (!protected)
	{
		foreach (bot in GetBots())
		{
			local assigned = GetBotState(bot).guardTarget;
			if (IsValid(assigned))
			{
				protected = assigned;
				coverOrigin = assigned.GetOrigin();
				break;
			}
		}
	}

	if (!protected)
		return;
	local guard = NearestMovableBot(coverOrigin, protected, "support");
	if (!guard)
		return;
	local threat = NearestThreat(coverOrigin, ::Left4Bots.Settings.kirin_cover_range, guard);
	if (threat)
	{
		GetBotState(guard).guardTarget = protected;
		FocusThreat(guard, threat, 0.55);
		LastStatus = "cover " + protected.GetPlayerName();
	}
}

::KirinL4B2.HumanFireSupportTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_human_fire_support)
		return;
	foreach (human in GetHumans())
	{
		local threat = NearestThreat(human.GetOrigin(), 520, null);
		if (!threat)
			continue;
		local supporter = NearestMovableBot(human.GetOrigin(), null, "assault");
		if (supporter && (now - GetBotState(supporter).lastCombat) >= 0.55)
		{
			FocusThreat(supporter, threat, 0.55);
			LastStatus = "human fire support";
		}
		return;
	}
}

::KirinL4B2.SeparationEscortTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_separation_escort)
		return;
	local separated = null;
	local largestDistance = ::Left4Bots.Settings.kirin_separation_range;
	local bots = GetBots();
	if (bots.len() == 0)
		return;

	foreach (human in GetHumans())
	{
		local nearestDistance = 9999999.0;
		foreach (bot in bots)
		{
			local distance = (bot.GetOrigin() - human.GetOrigin()).Length();
			if (distance < nearestDistance)
				nearestDistance = distance;
		}
		if (nearestDistance > largestDistance)
		{
			separated = human;
			largestDistance = nearestDistance;
		}
	}

	if (!separated)
		return;
	local escort = NearestMovableBot(separated.GetOrigin(), null, "support");
	if (!escort)
		return;
	local state = GetBotState(escort);
	state.escortTarget = separated;
	if ((now - state.lastMove) >= 1.5)
	{
		::Left4Bots.BotHighPriorityMove(escort, separated.GetOrigin());
		state.lastMove = now;
		LastStatus = "escort " + separated.GetPlayerName();
	}
}

::KirinL4B2.TryShareWithHuman <- function (human)
{
	if (!IsAliveSurvivor(human) || human.IsIncapacitated())
		return false;
	local totalHealth = human.GetHealth() + human.GetHealthBuffer();
	if (totalHealth > ::Left4Bots.Settings.kirin_share_health && !IsThirdStrike(human))
		return false;

	if (::Left4Utils.GetInventoryItemInSlot(human, INV_SLOT_PILLS) == null)
	{
		foreach (bot in GetBots())
		{
			if ((bot.GetOrigin() - human.GetOrigin()).Length() <= ::Left4Bots.Settings.give_max_range && ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_PILLS))
				return ::Left4Bots.GiveInventoryItem(bot, human, INV_SLOT_PILLS);
		}
	}

	if (IsThirdStrike(human) && ::Left4Utils.GetInventoryItemInSlot(human, INV_SLOT_MEDKIT) == null)
	{
		foreach (bot in GetBots())
		{
			local item = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_MEDKIT);
			if (item && item.GetClassname() == "weapon_first_aid_kit" && (bot.GetOrigin() - human.GetOrigin()).Length() <= ::Left4Bots.Settings.give_max_range)
				return ::Left4Bots.GiveInventoryItem(bot, human, INV_SLOT_MEDKIT);
		}
	}
	return false;
}

::KirinL4B2.ShareTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_auto_item_share || !::Left4Bots.Settings.kirin_auto_share_critical || (now - LastShare) < 3.5)
		return;
	foreach (human in GetHumans())
	{
		if (TryShareWithHuman(human))
		{
			LastShare = now;
			LastStatus = "share " + human.GetPlayerName();
			return;
		}
	}
}

::KirinL4B2.CarrierCoverTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_carrier_cover)
		return;
	local carrier = null;
	foreach (bot in GetBots())
	{
		local scope = bot.GetScriptScope();
		if (scope.CarryItem && IsValid(scope.CarryItem))
		{
			carrier = bot;
			break;
		}
	}
	if (!carrier)
	{
		foreach (human in GetHumans())
		{
			local weapon = human.GetActiveWeapon();
			if (IsValid(weapon) && ::Left4Utils.GetWeaponSlotById(::Left4Utils.GetWeaponId(weapon)) == 5)
			{
				carrier = human;
				break;
			}
		}
	}
	if (!carrier)
		return;
	local guard = NearestMovableBot(carrier.GetOrigin(), carrier, "assault");
	if (!guard)
		return;
	local threat = NearestThreat(carrier.GetOrigin(), ::Left4Bots.Settings.kirin_cover_range, guard);
	if (threat)
	{
		GetBotState(guard).carrierTarget = carrier;
		FocusThreat(guard, threat, 0.5);
	}
}

::KirinL4B2.FetchDeliveryTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_fetch_delivery)
		return;
	local slotNames = [INV_SLOT_PRIMARY, INV_SLOT_SECONDARY, INV_SLOT_THROW, INV_SLOT_MEDKIT, INV_SLOT_PILLS];
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (!IsValid(state.fetchReceiver))
		{
			state.fetchTarget = null;
			state.fetchReceiver = null;
			state.fetchWeaponId = Left4Utils.WeaponId.none;
			state.fetchSlot = -1;
			continue;
		}
		if (!state.fetchTarget)
			continue;
		local item = state.fetchTarget;
		local weaponId = state.fetchWeaponId;
		local slot = state.fetchSlot;
		if (weaponId == Left4Utils.WeaponId.none && IsValid(item))
		{
			weaponId = ::Left4Utils.GetWeaponId(item);
			slot = ::Left4Utils.GetWeaponSlotById(weaponId);
			state.fetchWeaponId = weaponId;
			state.fetchSlot = slot;
		}
		local scope = bot.GetScriptScope();
		local activeWeapon = bot.GetActiveWeapon();
		local carrying = activeWeapon && activeWeapon.IsValid() &&
			::Left4Utils.GetWeaponSlotById(::Left4Utils.GetWeaponId(activeWeapon)) == 5 &&
			scope.CarryItem && IsValid(scope.CarryItem);
		local ownsItem = false;
		if (slot >= 0 && slot <= 4)
		{
			local inventoryItem = ::Left4Utils.GetInventoryItemInSlot(bot, slotNames[slot]);
			ownsItem = inventoryItem && IsValid(inventoryItem) && (inventoryItem == item || ::Left4Utils.GetWeaponId(inventoryItem) == weaponId);
		}
		if (!carrying && !ownsItem)
			continue;

		local distance = (bot.GetOrigin() - state.fetchReceiver.GetOrigin()).Length();
		if (distance > 110)
		{
			if ((now - state.lastMove) >= 1.0)
			{
				::Left4Bots.BotHighPriorityMove(bot, state.fetchReceiver.GetOrigin());
				state.lastMove = now;
			}
			continue;
		}
		if (carrying)
		{
			local carryOrders = scope.BotGetOrders("carry", null, weaponId);
			local hasMatchingCarryOrder = false;
			foreach (carryOrder in carryOrders)
			{
				hasMatchingCarryOrder = true;
				break;
			}
			if (hasMatchingCarryOrder)
				scope.BotCancelOrders("carry", null, weaponId);

			local active = bot.GetActiveWeapon();
			if (IsValid(active) && ::Left4Utils.GetWeaponSlotById(::Left4Utils.GetWeaponId(active)) == 5)
			{
				::Left4Bots.CarryItemStop(bot);
				::Left4Bots.DropCarryItem(bot);
			}
		}
		else if (slot >= 0 && slot <= 4)
			::Left4Bots.GiveInventoryItem(bot, state.fetchReceiver, slotNames[slot]);
		state.fetchTarget = null;
		state.fetchReceiver = null;
		state.fetchWeaponId = Left4Utils.WeaponId.none;
		state.fetchSlot = -1;
		LastStatus = "fetch delivered";
	}
}

::KirinL4B2.ThinkCoordination <- function (now)
{
	if ((now - LastCoordination) < 0.45)
		return;
	LastCoordination = now;
	RescueTick(now);
	CoverTick(now);
	HumanFireSupportTick(now);
	if ((RoundSerial + now.tointeger()) % 2 == 0)
		SeparationEscortTick(now);
	ShareTick(now);
	CarrierCoverTick(now);
	FetchDeliveryTick(now);
}
