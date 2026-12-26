// Kirin L4B2 - cooperative campaign takeover for all-bot survivor teams.
// One movable bot leads; the others follow. A stalled lead falls back to native AI
// so custom campaign door/navmesh quirks do not trap the whole squad.

::KirinL4B2.CampaignOrderTag <- "kirin_campaign_takeover";

::KirinL4B2.ResetCampaignTakeoverState <- function ()
{
	CampaignState.active = false;
	CampaignState.phase = "idle";
	CampaignState.leader = 0;
	CampaignState.lastThink = 0.0;
	CampaignState.lastProgressAt = 0.0;
	CampaignState.lastOrigin = Vector(0, 0, 0);
	CampaignState.lastFlow = 0.0;
}

::KirinL4B2.CampaignHasTaggedOrder <- function (bot, orderType, destEnt = null)
{
	if (!IsValid(bot) || !::Left4Bots.IsHandledBot(bot))
		return false;

	local scope = bot.GetScriptScope();
	local orders = scope.BotGetOrders(orderType, destEnt);
	foreach (id, order in orders)
	{
		if (order && order.From == null && order.Param1 == CampaignOrderTag)
			return true;
	}
	return false;
}

::KirinL4B2.CampaignCancelTaggedOrders <- function (bot)
{
	if (!IsValid(bot) || !::Left4Bots.IsHandledBot(bot))
		return;

	local scope = bot.GetScriptScope();
	scope.BotCancelAutoOrders("lead", null, CampaignOrderTag);
	scope.BotCancelAutoOrders("follow", null, CampaignOrderTag);
	scope.BotCancelAutoOrders("wait", null, CampaignOrderTag);
}

::KirinL4B2.CampaignCancelAllTaggedOrders <- function ()
{
	foreach (id, bot in ::Left4Bots.Bots)
	{
		if (IsValid(bot) && ::Left4Bots.IsHandledBot(bot))
			CampaignCancelTaggedOrders(bot);
	}
}

::KirinL4B2.CampaignIsEndCheckpoint <- function (bot)
{
	if (!IsAliveSurvivor(bot) || !::Left4Bots.IsSurvivorInCheckpoint(bot))
		return false;

	// Ignore the initial saferoom and checkpoint-tagged nav areas far from a door.
	if (GetCurrentFlowPercentForPlayer(bot) < 80)
		return false;

	local door = Entities.FindByClassnameNearest("prop_door_rotating_checkpoint", bot.GetOrigin(), 800);
	return IsValid(door);
}

::KirinL4B2.CampaignAllAtEndCheckpoint <- function (bots)
{
	if (bots.len() == 0)
		return false;

	foreach (bot in bots)
	{
		if (!CampaignIsEndCheckpoint(bot))
			return false;
	}
	return true;
}

::KirinL4B2.CampaignHasActiveAutomationTask <- function ()
{
	if (!("Automation" in ::Left4Bots) || !("CurrentTasks" in ::Left4Bots.Automation))
		return false;

	foreach (id, task in ::Left4Bots.Automation.CurrentTasks)
	{
		if (task && task.IsStarted())
			return true;
	}
	return false;
}

::KirinL4B2.CampaignChooseLeader <- function (bots, now)
{
	local best = null;
	local bestFlow = -999999.0;
	local bestQueue = 999999;

	foreach (bot in bots)
	{
		if (!IsMovableBot(bot) || IsManualControlProtected(bot, now))
			continue;

		local flow = 0.0;
		try { flow = GetCurrentFlowDistanceForPlayer(bot).tofloat(); }
		catch (exception) { flow = 0.0; }

		local queue = ::Left4Bots.BotOrdersCount(bot);
		if (queue < 0)
			queue = 999999;

		if (!best || flow > bestFlow || (flow == bestFlow && queue < bestQueue))
		{
			best = bot;
			bestFlow = flow;
			bestQueue = queue;
		}
	}
	return best;
}

::KirinL4B2.CampaignEnsureOrder <- function (bot, orderType, destEnt = null, destPos = null)
{
	if (!IsMovableBot(bot) || IsManualControlProtected(bot))
		return false;
	if (CampaignHasTaggedOrder(bot, orderType, destEnt))
		return true;

	local result = -1;
	if (orderType == "lead")
		result = ::Left4Bots.BotOrderAdd(bot, "lead", null, null, null, null, 0.0, true, CampaignOrderTag);
	else if (orderType == "follow")
		result = ::Left4Bots.BotOrderAdd(bot, "follow", null, destEnt, null, null, 0.0, true, CampaignOrderTag);
	else if (orderType == "wait")
		result = ::Left4Bots.BotOrderAdd(bot, "wait", null, null, destPos, null, 0.0, false, CampaignOrderTag);

	return result >= 0;
}

::KirinL4B2.CampaignSetCheckpointWait <- function (bot)
{
	if (!IsMovableBot(bot) || IsManualControlProtected(bot))
		return;

	local scope = bot.GetScriptScope();
	scope.BotCancelAutoOrders("lead", null, CampaignOrderTag);
	scope.BotCancelAutoOrders("follow", null, CampaignOrderTag);
	CampaignEnsureOrder(bot, "wait", null, bot.GetOrigin());
}

::KirinL4B2.CampaignAssignSquadOrders <- function (bots, leader)
{
	foreach (bot in bots)
	{
		if (!IsAliveSurvivor(bot) || IsManualControlProtected(bot))
			continue;

		if (CampaignIsEndCheckpoint(bot))
		{
			CampaignSetCheckpointWait(bot);
			continue;
		}

		local scope = bot.GetScriptScope();
		scope.BotCancelAutoOrders("wait", null, CampaignOrderTag);

		if (bot == leader)
		{
			scope.BotCancelAutoOrders("follow", null, CampaignOrderTag);
			CampaignEnsureOrder(bot, "lead");
		}
		else
		{
			scope.BotCancelAutoOrders("lead", null, CampaignOrderTag);
			CampaignEnsureOrder(bot, "follow", leader);
		}
	}
}

::KirinL4B2.CampaignEnterCheckpointHold <- function (bots)
{
	CampaignState.phase = "checkpoint";
	foreach (bot in bots)
		CampaignSetCheckpointWait(bot);

	LastStatus = "campaign checkpoint reached";
	::Left4Bots.Logger.Info("[Kirin AI] Campaign Takeover: squad reached the end checkpoint; waiting for chapter transition");
}

::KirinL4B2.CampaignReleaseToNativeAI <- function (reason)
{
	CampaignCancelAllTaggedOrders();
	CampaignState.phase = "native";
	CampaignState.lastProgressAt = Time();
	LastStatus = "campaign native AI fallback";
	::Left4Bots.Logger.Warning("[Kirin AI] Campaign Takeover: " + reason + "; released movement to native L4B2/vanilla AI for this map");
}

::KirinL4B2.CampaignWatchLeader <- function (leader, now)
{
	if (!IsAliveSurvivor(leader) || !::Left4Bots.IsHandledBot(leader))
		return;

	local scope = leader.GetScriptScope();
	if (!IsMovableBot(leader))
	{
		// A held/incapped/staggered survivor is a rescue situation, not a route stall.
		if (leader.IsIncapacitated() || leader.IsHangingFromLedge() ||
			::Left4Utils.IsPlayerHeld(leader) || leader.IsStaggering() ||
			::Left4Bots.SurvivorsHeldOrIncapped())
		{
			CampaignState.lastProgressAt = now;
			CampaignState.lastOrigin = leader.GetOrigin();
			try { CampaignState.lastFlow = GetCurrentFlowDistanceForPlayer(leader).tofloat(); }
			catch (exception) { }
		}
		return;
	}
	local order = scope.CurrentOrder;
	if (!order || order.OrderType != "lead" || order.From != null || order.Param1 != CampaignOrderTag)
	{
		CampaignState.lastProgressAt = now;
		CampaignState.lastOrigin = leader.GetOrigin();
		try { CampaignState.lastFlow = GetCurrentFlowDistanceForPlayer(leader).tofloat(); }
		catch (exception) { CampaignState.lastFlow = 0.0; }
		return;
	}

	local origin = leader.GetOrigin();
	local flow = CampaignState.lastFlow;
	try { flow = GetCurrentFlowDistanceForPlayer(leader).tofloat(); }
	catch (exception) { }

	// Combat, pause and rescue states are not navigation stalls.
	if (scope.Paused != 0 || leader.IsInCombat() || ::Left4Bots.SurvivorsHeldOrIncapped())
	{
		CampaignState.lastProgressAt = now;
		CampaignState.lastOrigin = origin;
		CampaignState.lastFlow = flow;
		return;
	}

	local moved = (origin - CampaignState.lastOrigin).Length();
	if (moved >= 96 || flow >= CampaignState.lastFlow + 32)
	{
		CampaignState.lastProgressAt = now;
		CampaignState.lastOrigin = origin;
		CampaignState.lastFlow = flow;
		return;
	}

	local timeout = ::Left4Bots.Settings.kirin_campaign_stuck_timeout.tofloat();
	if (timeout < 15)
		timeout = 15;
	if ((now - CampaignState.lastProgressAt) >= timeout)
		CampaignReleaseToNativeAI("leader made no route progress for " + timeout + " seconds");
}

::KirinL4B2.IsCampaignTakeoverMode <- function ()
{
	// The coordinator is for chapter-based cooperative campaigns only.
	return ::Left4Bots.BaseModeName == "coop" || ::Left4Bots.BaseModeName == "realism";
}

::KirinL4B2.StartCampaignTakeover <- function (now = null)
{
	if (!::Left4Bots.Settings.kirin_campaign_takeover ||
		!::Left4Bots.Settings.kirin_solo_takeover ||
		!IsCampaignTakeoverMode() ||
		ControlMode != "takeover")
		return false;
	if (now == null)
		now = Time();
	if (CampaignState.active)
		return true;

	ResetCampaignTakeoverState();
	CampaignState.active = true;
	CampaignState.phase = "travel";
	CampaignState.lastThink = now;
	CampaignState.lastProgressAt = now;
	LastStatus = "campaign takeover";
	::Left4Bots.Logger.Info("[Kirin AI] Campaign Takeover started: one bot leads and the squad follows");
	CampaignTakeoverTick(now, true);
	return true;
}

::KirinL4B2.StopCampaignTakeover <- function (reason = "stopped")
{
	if (!CampaignState.active)
		return;
	CampaignCancelAllTaggedOrders();
	ResetCampaignTakeoverState();
	::Left4Bots.Logger.Info("[Kirin AI] Campaign Takeover stopped: " + reason);
}

::KirinL4B2.CampaignTakeoverTick <- function (now, force = false)
{
	if (!CampaignState.active)
		return;
	if (!::Left4Bots.Settings.kirin_campaign_takeover || ControlMode != "takeover")
	{
		StopCampaignTakeover("disabled or control mode changed");
		return;
	}
	if (!force && (now - CampaignState.lastThink) < 0.9)
		return;
	CampaignState.lastThink = now;

	local bots = GetBots();
	if (bots.len() == 0)
	{
		StopCampaignTakeover("no living managed bots");
		return;
	}

	if (CampaignState.phase == "checkpoint")
	{
		foreach (bot in bots)
		{
			if (!IsManualControlProtected(bot, now))
				CampaignEnsureOrder(bot, "wait", null, bot.GetOrigin());
		}
		return;
	}

	if (CampaignState.phase == "native")
	{
		if (CampaignAllAtEndCheckpoint(bots))
			CampaignEnterCheckpointHold(bots);
		return;
	}

	if (CampaignAllAtEndCheckpoint(bots))
	{
		CampaignEnterCheckpointHold(bots);
		return;
	}

	// Let L4B2 map/objective tasks (heal, scavenge and scripted objectives)
	// finish before putting the campaign lead/follow orders back on the squad.
	if (CampaignHasActiveAutomationTask())
	{
		if (CampaignState.phase != "objective")
		{
			CampaignCancelAllTaggedOrders();
			CampaignState.phase = "objective";
			CampaignState.leader = 0;
			LastStatus = "campaign objective";
			::Left4Bots.Logger.Info("[Kirin AI] Campaign Takeover paused for an active L4B2 automation task");
		}
		return;
	}
	if (CampaignState.phase == "objective")
	{
		CampaignState.phase = "travel";
		CampaignState.leader = 0;
		CampaignState.lastProgressAt = now;
		::Left4Bots.Logger.Info("[Kirin AI] Campaign Takeover resumed after the map objective");
	}

	// Spectator-issued orders temporarily take priority; do not overwrite them.
	if (HasManualControl(now))
	{
		CampaignState.lastProgressAt = now;
		return;
	}

	local leader = CampaignState.leader != 0 ? g_MapScript.GetPlayerFromUserID(CampaignState.leader) : null;
	// Keep a leader who has already reached the end checkpoint and is holding there.
	if (!IsAliveSurvivor(leader) || !::Left4Bots.IsHandledBot(leader) || (!IsMovableBot(leader) && !CampaignIsEndCheckpoint(leader)))
		leader = CampaignChooseLeader(bots, now);

	if (!leader)
	{
		CampaignCancelAllTaggedOrders();
		CampaignState.leader = 0;
		CampaignState.lastProgressAt = now;
		return;
	}

	local leaderId = leader.GetPlayerUserId();
	if (CampaignState.leader != leaderId)
	{
		CampaignCancelAllTaggedOrders();
		CampaignState.leader = leaderId;
		CampaignState.lastProgressAt = now;
		CampaignState.lastOrigin = leader.GetOrigin();
		try { CampaignState.lastFlow = GetCurrentFlowDistanceForPlayer(leader).tofloat(); }
		catch (exception) { CampaignState.lastFlow = 0.0; }
		::Left4Bots.Logger.Info("[Kirin AI] Campaign Takeover leader: " + leader.GetPlayerName());
	}

	CampaignAssignSquadOrders(bots, leader);
	if (CampaignAllAtEndCheckpoint(bots))
	{
		CampaignEnterCheckpointHold(bots);
		return;
	}

	CampaignWatchLeader(leader, now);
}
