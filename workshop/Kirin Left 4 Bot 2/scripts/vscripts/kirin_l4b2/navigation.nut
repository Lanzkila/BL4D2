// Kirin L4B2 extension - navigation, doors, objectives and route recorder.

::KirinL4B2.QueueInteraction <- function (player, bot, entity, holdTime = 0.0)
{
	if (!IsValid(bot) || !IsValid(entity))
		return false;
	foreach (entry in InteractionQueue)
	{
		if (entry.bot == bot && entry.entity == entity)
			return true;
	}
	InteractionQueue.append({ player = player, bot = bot, entity = entity, hold = holdTime, added = Time(), started = 0.0, attempts = 0 });
	return true;
}

::KirinL4B2.AssignInteractionFallback <- function (entry, now)
{
	if (!::Left4Bots.Settings.kirin_interaction_fallback || entry.attempts >= 3 || !IsValid(entry.entity))
		return false;
	local replacement = NearestMovableBot(entry.entity.GetOrigin(), entry.bot);
	if (!replacement)
		return false;
	entry.bot = replacement;
	entry.started = 0.0;
	entry.added = now;
	return true;
}

::KirinL4B2.InteractionTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_interaction_queue || InteractionQueue.len() == 0)
		return;
	local entry = InteractionQueue[0];
	if (!IsValid(entry.entity) || (now - entry.added) > 35.0)
	{
		InteractionQueue.remove(0);
		return;
	}
	if (!IsValid(entry.bot))
	{
		if (!AssignInteractionFallback(entry, now))
			InteractionQueue.remove(0);
		return;
	}
	if (entry.started > 0.0)
	{
		if (!::Left4Bots.BotHasOrder(entry.bot, "use", entry.entity) && (now - entry.started) > 1.5)
		{
			InteractionQueue.remove(0);
			return;
		}
		if ((now - entry.started) > 10.0)
		{
			entry.bot.GetScriptScope().BotCancelOrders("use", entry.entity);
			if (!AssignInteractionFallback(entry, now))
				InteractionQueue.remove(0);
		}
		return;
	}
	if (!IsMovableBot(entry.bot) || NearestThreat(entry.bot.GetOrigin(), 350, entry.bot))
		return;
	if (!::Left4Bots.BotHasOrder(entry.bot, "use", entry.entity))
	{
		entry.attempts++;
		if (::Left4Bots.BotOrderAdd(entry.bot, "use", entry.player, entry.entity, null, null, entry.hold) >= 0)
			entry.started = now;
		else if (!AssignInteractionFallback(entry, now))
			InteractionQueue.remove(0);
	}
}

::KirinL4B2.ScavengeEmergencyTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_scavenge_emergency)
	{
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (!state.scavengePaused)
				continue;
			state.scavengePaused = false;
			if (!state.aiPaused && !state.ladderWaiting && !state.elevatorPaused && !state.saferoomPaused)
				bot.GetScriptScope().BotUnPause();
		}
		return;
	}
	foreach (bot in GetBots())
	{
		local scope = bot.GetScriptScope();
		local state = GetBotState(bot);
		local isScavenging = scope.CurrentOrder && (scope.CurrentOrder.OrderType == "scavenge" || scope.CurrentOrder.OrderType == "carry");
		if (!isScavenging)
		{
			local wasPaused = state.scavengePaused;
			state.scavengePaused = false;
			if (wasPaused && !state.aiPaused && !state.ladderWaiting && !state.elevatorPaused && !state.saferoomPaused)
				scope.BotUnPause();
			continue;
		}
		local threat = NearestThreat(bot.GetOrigin(), 420, bot);
		if (threat && !state.scavengePaused)
		{
			scope.BotPause(threat);
			state.scavengePaused = true;
			LastStatus = "scavenge emergency";
		}
		else if (!threat && state.scavengePaused)
		{
			state.scavengePaused = false;
			if (!state.aiPaused && !state.ladderWaiting && !state.elevatorPaused && !state.saferoomPaused)
				scope.BotUnPause();
		}
	}
}

::KirinL4B2.FindNearestDoor <- function (origin, radius = 700.0)
{
	local best = Entities.FindByClassnameNearest("prop_door_rotating_checkpoint", origin, radius);
	if (best)
		return best;
	return Entities.FindByClassnameNearest("prop_door_rotating", origin, radius);
}

::KirinL4B2.SetDoorAction <- function (bot, door, action)
{
	if (!IsMovableBot(bot) || !IsValid(door))
		return false;
	local scope = bot.GetScriptScope();
	scope.DoorEnt = door;
	scope.DoorZ = door.GetOrigin().z;
	scope.DoorAct = action;
	GetBotState(bot).guardDoor = door;
	return true;
}

::KirinL4B2.DoorGuardTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_door_guard || (now - LastDoorScan) < 1.5)
		return;
	LastDoorScan = now;
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		local door = state.guardDoor;
		if (!IsValid(door))
		{
			state.guardDoor = null;
			continue;
		}
		local doorState = NetProps.GetPropInt(door, "m_eDoorState");
		local threat = NearestThreat(door.GetOrigin(), 430, bot);
		local victim = FindPriorityVictim();
		local rescueNearDoor = victim && (victim.GetOrigin() - door.GetOrigin()).Length() < 450 && (victim.IsIncapacitated() || victim.IsHangingFromLedge() || ::Left4Utils.IsPlayerHeld(victim));

		if (::Left4Bots.Settings.kirin_smart_door_reopen && rescueNearDoor && doorState == 0)
			SetDoorAction(bot, door, AI_DOOR_ACTION.Open);
		else if (threat && !rescueNearDoor && doorState == 2)
			SetDoorAction(bot, door, AI_DOOR_ACTION.Close);
	}
}

::KirinL4B2.CliffSafetyTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_cliff_safety)
		return;
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot))
			continue;
		local scope = bot.GetScriptScope();
		local state = GetBotState(bot);
		if (IsSafeGround(bot.GetOrigin()))
		{
			state.lastSafeOrigin = bot.GetOrigin();
			state.lastSafeTime = now;
		}
		if (scope.MoveType == AI_MOVE_TYPE.HighPriority && scope.MovePos && !IsSafeGround(scope.MovePos) && scope.MovePos.z < bot.GetOrigin().z - 120)
		{
			scope.BotMoveReset();
			LastStatus = "cliff stop " + bot.GetPlayerName();
		}
	}
}

::KirinL4B2.NearestHumanOrigin <- function (bot)
{
	local best = null;
	local bestDistance = 9999999.0;
	foreach (human in GetHumans())
	{
		local distance = (human.GetOrigin() - bot.GetOrigin()).Length();
		if (distance < bestDistance)
		{
			best = human.GetOrigin();
			bestDistance = distance;
		}
	}
	return best;
}

::KirinL4B2.UnstuckTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_unstuck_stages)
		return;
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (!IsMovableBot(bot) || bot.IsInCombat())
		{
			state.stuckSince = 0.0;
			state.stuckStage = 0;
			state.lastOrigin = bot.GetOrigin();
			continue;
		}
		local scope = bot.GetScriptScope();
		if (!scope.MovePos)
		{
			state.stuckSince = 0.0;
			state.stuckStage = 0;
			state.lastOrigin = bot.GetOrigin();
			continue;
		}

		local moved = (bot.GetOrigin() - state.lastOrigin).Length();
		if (moved > 18)
		{
			state.stuckSince = 0.0;
			state.stuckStage = 0;
			state.lastOrigin = bot.GetOrigin();
			continue;
		}
		if (state.stuckSince == 0.0)
		{
			state.stuckSince = now;
			state.lastOrigin = bot.GetOrigin();
			continue;
		}
		if ((now - state.stuckSince) < ::Left4Bots.Settings.kirin_unstuck_stage_time)
			continue;

		state.stuckStage++;
		state.stuckSince = now;
		if (state.stuckStage == 1)
			::Left4Bots.PlayerPressButton(bot, BUTTON_JUMP, 0.15);
		else if (state.stuckStage == 2)
		{
			local destination = scope.MovePos;
			scope.BotMoveReset();
			scope.BotMoveToNav(destination, true);
		}
		else if (state.stuckStage >= 3 && ::Left4Bots.Settings.kirin_safe_warp)
		{
			local fallback = NearestHumanOrigin(bot);
			if (SafeWarp(bot, state.lastSafeOrigin, fallback))
			{
				state.stuckStage = 0;
				state.stuckSince = 0.0;
				LastStatus = "safe unstuck " + bot.GetPlayerName();
			}
		}
	}
}

::KirinL4B2.AddRouteMarker <- function (player)
{
	if (!::Left4Bots.Settings.kirin_route_recorder || !IsValid(player))
		return false;
	local origin = GetCommandOrigin(player);
	local position = origin ? SnapToSafeGround(origin) : null;
	if (!position)
		return false;
	RouteMarkers.append(position);
	return true;
}

::KirinL4B2.InventoryReservationTick <- function ()
{
	foreach (bot in GetBots())
	{
		local scope = bot.GetScriptScope();
		if (::Left4Bots.Settings.kirin_ammo_reservation && ::Left4Bots.HumansNeedAmmo(bot, 0, 900))
		{
			local ammoId = ::Left4Utils.WeaponId.weapon_ammo;
			if (ammoId in scope.WeaponsToSearch) delete scope.WeaponsToSearch[ammoId];
		}
		if (!::Left4Bots.Settings.kirin_human_item_reservation)
			continue;
		if (::Left4Bots.HumansNeedTempMed(bot, 0, 900))
		{
			local pillsId = ::Left4Utils.WeaponId.weapon_pain_pills;
			local adrenalineId = ::Left4Utils.WeaponId.weapon_adrenaline;
			if (pillsId in scope.WeaponsToSearch) delete scope.WeaponsToSearch[pillsId];
			if (adrenalineId in scope.WeaponsToSearch) delete scope.WeaponsToSearch[adrenalineId];
		}
		if (::Left4Bots.HumansNeedThrowable(bot, 0, 900))
		{
			local throwables = [::Left4Utils.WeaponId.weapon_molotov, ::Left4Utils.WeaponId.weapon_pipe_bomb, ::Left4Utils.WeaponId.weapon_vomitjar];
			foreach (weaponId in throwables)
			{
				if (weaponId in scope.WeaponsToSearch) delete scope.WeaponsToSearch[weaponId];
			}
		}
	}
}

::KirinL4B2.RouteFileName <- function ()
{
	return "left4bots2/cfg/kirin_route_" + ::Left4Bots.MapName + ".txt";
}

::KirinL4B2.SaveRoute <- function ()
{
	if (RouteMarkers.len() == 0)
		return false;
	local lines = ["// Kirin L4B2 route for " + ::Left4Bots.MapName];
	foreach (position in RouteMarkers)
		lines.append(position.x + " " + position.y + " " + position.z);
	::Left4Utils.StringListToFile(RouteFileName(), lines, false);
	return true;
}

::KirinL4B2.LoadRoute <- function ()
{
	local lines = ::Left4Utils.FileToStringList(RouteFileName());
	if (!lines)
		return false;
	local loaded = [];
	foreach (line in lines)
	{
		line = strip(line);
		if (line == "" || line.find("//") == 0)
			continue;
		local parts = split(line, " ");
		if (parts.len() >= 3)
		{
			try { loaded.append(Vector(parts[0].tofloat(), parts[1].tofloat(), parts[2].tofloat())); }
			catch (exception) { }
		}
	}
	if (loaded.len() == 0)
		return false;
	RouteMarkers = loaded;
	return true;
}

::KirinL4B2.PlayRoute <- function (player, bots)
{
	if (RouteMarkers.len() == 0 && !LoadRoute())
		return false;
	foreach (bot in bots)
	{
		if (!IsMovableBot(bot))
			continue;
		local botId = bot.GetPlayerUserId();
		RouteBots[botId] <- { reverse = false };
		QueueRoutePass(bot, player, false);
	}
	return true;
}

::KirinL4B2.QueueRoutePass <- function (bot, player = null, reverse = false)
{
	if (!IsMovableBot(bot) || RouteMarkers.len() == 0)
		return false;
	if (reverse)
	{
		for (local i = RouteMarkers.len() - 1; i >= 0; i--)
			::Left4Bots.BotOrderAppend(bot, "goto", player, null, RouteMarkers[i]);
	}
	else
	{
		for (local i = 0; i < RouteMarkers.len(); i++)
			::Left4Bots.BotOrderAppend(bot, "goto", player, null, RouteMarkers[i]);
	}
	return true;
}

::KirinL4B2.RouteAutomationTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_route_automation || RouteBots.len() == 0)
		return;
	local remove = [];
	foreach (botId, routeState in RouteBots)
	{
		local bot = g_MapScript.GetPlayerFromUserID(botId);
		if (!IsAliveSurvivor(bot))
		{
			remove.append(botId);
			continue;
		}
		if (::Left4Bots.BotHasOrder(bot, "goto"))
			continue;
		local mode = ::Left4Bots.Settings.kirin_route_mode;
		if (mode == "once")
		{
			remove.append(botId);
			continue;
		}
		if (mode == "patrol")
			routeState.reverse = !routeState.reverse;
		else
			routeState.reverse = false;
		QueueRoutePass(bot, null, routeState.reverse);
	}
	foreach (botId in remove)
		delete RouteBots[botId];
}

::KirinL4B2.ThinkNavigation <- function (now)
{
	if ((now - LastNavigation) < 0.65)
		return;
	LastNavigation = now;
	InteractionTick(now);
	ScavengeEmergencyTick(now);
	DoorGuardTick(now);
	CliffSafetyTick(now);
	UnstuckTick(now);
	InventoryReservationTick();
	RouteAutomationTick(now);
}
