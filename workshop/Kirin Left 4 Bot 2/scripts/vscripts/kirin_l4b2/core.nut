// Kirin L4B2 extension - shared state and utility functions.

::KirinL4B2 <-
{
	Version = "3.0.1"
	Build = "2026-09-16"
	BotState = {}
	RoleOverride = {}
	WeaponLocks = {}
	Reservations = {}
	RescueAssignments = {}
	InteractionQueue = []
	RouteMarkers = []
	RouteBots = {}
	NoGoZones = []
	Pings = []
	AcidHazards = []
	PickupClaims = {}
	CommandTimes = {}
	CalloutTimes = {}
	SubsystemHealth = {}
	Leader = null
	ControlMode = "unknown"
	RouteRecording = false
	RouteOwner = 0
	CampaignState =
	{
		active = false
		phase = "idle"
		leader = 0
		lastThink = 0.0
		lastProgressAt = 0.0
		lastOrigin = Vector(0, 0, 0)
		lastFlow = 0.0
	}
	LastThink = 0.0
	LastCoordination = 0.0
	LastCombat = 0.0
	LastNavigation = 0.0
	LastTactics = 0.0
	LastOperations = 0.0
	LastShare = 0.0
	LastDoorScan = 0.0
	LastClaimSweep = 0.0
	LastCohesion = 0.0
	LastHazardScan = 0.0
	LastRoleScan = 0.0
	LastMapFlow = 0.0
	LastInventoryOps = 0.0
	LastCalloutScan = 0.0
	LastStatus = "idle"
	MapProfileLoaded = ""
	RoundSerial = 0
	OriginalPlayerSay = null
	ThrowBase = null
	Started = false
	CommandNames = []
	AdminCommandNames = ["kset", "kreload", "kreset", "kpreset"]
	Modes =
	{
		formation = ["auto", "tight", "normal", "spread"]
		aggression = ["auto", "safe", "normal", "strong"]
		tank = ["auto", "kite", "hold", "focus"]
		witch = ["auto", "avoid", "crown"]
		combat = ["auto", "safe", "normal", "aggressive"]
		throwable = ["auto", "hold", "safe", "normal", "free"]
		t3 = ["conserve", "normal", "free"]
		interaction = ["queue", "free"]
		finale = ["off", "auto", "hold", "escape"]
		route = ["once", "loop", "patrol"]
	}
};

::KirinL4B2.IsValid <- function (ent)
{
	return ent != null && ent.IsValid();
}

::KirinL4B2.IsAliveSurvivor <- function (ent)
{
	return IsValid(ent) && ent.IsSurvivor() && !ent.IsDead() && !ent.IsDying();
}

::KirinL4B2.IsMovableBot <- function (bot)
{
	if (!IsAliveSurvivor(bot) || !::Left4Bots.IsHandledBot(bot) || bot.IsIncapacitated())
		return false;
	local scope = bot.GetScriptScope();
	return !::Left4Bots.SurvivorCantMove(bot, scope.Waiting);
}

::KirinL4B2.EntityKey <- function (ent)
{
	if (!IsValid(ent))
		return "0";
	if (ent.IsPlayer())
		return ent.GetPlayerUserId().tostring();
	return "e" + ent.GetEntityIndex();
}

::KirinL4B2.GetBots <- function ()
{
	local ret = [];
	local maximum = ::Left4Bots.Settings.kirin_max_managed_bots.tointeger();
	foreach (id, bot in ::Left4Bots.Bots)
	{
		if (ret.len() >= maximum)
			break;
		if (IsAliveSurvivor(bot))
			ret.append(bot);
	}
	return ret;
}

::KirinL4B2.GetHumans <- function ()
{
	local ret = [];
	local seen = {};
	foreach (id, survivor in ::Left4Bots.Survivors)
	{
		if (IsAliveSurvivor(survivor) && !IsPlayerABot(survivor))
		{
			ret.append(survivor);
			seen[survivor.GetPlayerUserId()] <- true;
		}
	}
	foreach (id, survivor in ::Left4Bots.L4D1Survivors)
	{
		if (IsAliveSurvivor(survivor) && !IsPlayerABot(survivor) && !(survivor.GetPlayerUserId() in seen))
			ret.append(survivor);
	}
	return ret;
}

// Human survivor slots that are still in play. Incapacitated, hanging and
// pinned humans remain here so bot takeover does not start while they can
// still be rescued.
::KirinL4B2.GetHumanTeamMembers <- function ()
{
	local ret = [];
	local seen = {};
	foreach (id, survivor in ::Left4Bots.Survivors)
	{
		if (IsValid(survivor) && survivor.IsSurvivor() && !survivor.IsDead() && !IsPlayerABot(survivor))
		{
			ret.append(survivor);
			seen[survivor.GetPlayerUserId()] <- true;
		}
	}
	foreach (id, survivor in ::Left4Bots.L4D1Survivors)
	{
		if (IsValid(survivor) && survivor.IsSurvivor() && !survivor.IsDead() && !IsPlayerABot(survivor) && !(survivor.GetPlayerUserId() in seen))
			ret.append(survivor);
	}
	return ret;
}

::KirinL4B2.GetAllSurvivors <- function ()
{
	local ret = [];
	local seen = {};
	foreach (id, survivor in ::Left4Bots.Survivors)
	{
		if (IsAliveSurvivor(survivor))
		{
			ret.append(survivor);
			seen[survivor.GetPlayerUserId()] <- true;
		}
	}
	foreach (id, survivor in ::Left4Bots.L4D1Survivors)
	{
		if (IsAliveSurvivor(survivor) && !(survivor.GetPlayerUserId() in seen))
			ret.append(survivor);
	}
	return ret;
}

::KirinL4B2.GetBotState <- function (bot)
{
	local id = bot.GetPlayerUserId();
	if (!(id in BotState))
	{
		BotState[id] <-
		{
			role = "auto"
			lastAction = 0.0
			lastRescue = 0.0
			lastCombat = 0.0
			lastMove = 0.0
			lastReload = 0.0
			lastOrigin = Vector(0, 0, 0)
			stuckSince = 0.0
			stuckStage = 0
			guardTarget = null
			escortTarget = null
			fetchTarget = null
			fetchReceiver = null
			fetchWeaponId = Left4Utils.WeaponId.none
			fetchSlot = -1
			carrierTarget = null
			guardDoor = null
			scavengePaused = false
			lastSafeOrigin = Vector(0, 0, 0)
			lastSafeTime = 0.0
			holdPos = null
			holdRadius = 0
			guardPoint = null
			followTarget = null
			aiPaused = false
			lastLineOfSight = 0.0
			lastTransitionOrigin = Vector(0, 0, 0)
			lastTransitionTime = 0.0
			ladderWaiting = false
			elevatorPaused = false
			saferoomPaused = false
			wasOnElevator = false
			routeIndex = 0
			routeDirection = 1
			t3AttackBlocked = false
			manualUntil = 0.0
		};
	}
	return BotState[id];
}

::KirinL4B2.GetObserverTarget <- function (player)
{
	if (!::Left4Bots.Settings.kirin_spectator_commands || !IsValid(player))
		return null;
	local target = null;
	try { target = NetProps.GetPropEntity(player, "m_hObserverTarget"); }
	catch (exception) { target = null; }
	return IsAliveSurvivor(target) ? target : null;
}

// Commands from a dead solo player are anchored to the bot being watched.
// If observer data is unavailable, use the first living bot so the command is
// still meaningful instead of pointing at the dead player's body.
::KirinL4B2.GetCommandAnchor <- function (player)
{
	if (IsAliveSurvivor(player))
		return player;
	if (!::Left4Bots.Settings.kirin_spectator_commands)
		return null;
	local observed = GetObserverTarget(player);
	if (observed)
		return observed;
	local bots = GetBots();
	return bots.len() > 0 ? bots[0] : null;
}

::KirinL4B2.GetCommandOrigin <- function (player)
{
	local anchor = GetCommandAnchor(player);
	return anchor ? anchor.GetOrigin() : (IsValid(player) ? player.GetOrigin() : null);
}

::KirinL4B2.MarkManualCommand <- function (bots, seconds = 3.0)
{
	local until = Time() + seconds;
	foreach (bot in bots)
	{
		if (IsValid(bot))
			GetBotState(bot).manualUntil = until;
	}
}

::KirinL4B2.BotHasPlayerOrder <- function (bot)
{
	if (!IsValid(bot))
		return false;
	local scope = bot.GetScriptScope();
	if (scope.CurrentOrder && scope.CurrentOrder.From != null)
		return true;
	foreach (order in scope.Orders)
	{
		if (order.From != null)
			return true;
	}
	return false;
}

::KirinL4B2.IsManualControlProtected <- function (bot, now = null)
{
	if (!IsValid(bot))
		return false;
	if (now == null)
		now = Time();
	return GetBotState(bot).manualUntil > now || BotHasPlayerOrder(bot);
}

::KirinL4B2.HasManualControl <- function (now = null)
{
	if (now == null)
		now = Time();
	foreach (bot in GetBots())
	{
		if (IsManualControlProtected(bot, now))
			return true;
	}
	return false;
}

::KirinL4B2.GetControlMode <- function ()
{
	local humans = GetHumanTeamMembers();
	if (humans.len() == 0)
		return (GetBots().len() > 0 && ::Left4Bots.Settings.kirin_solo_takeover) ? "takeover" : "no-human";
	foreach (human in humans)
	{
		if (!human.IsIncapacitated() && !human.IsHangingFromLedge() && !::Left4Utils.IsPlayerHeld(human))
			return "human";
	}
	return "human-down";
}

::KirinL4B2.ReleaseKirinControlForTakeover <- function ()
{
	Leader = null;
	RouteRecording = false;
	RouteOwner = 0;
	foreach (bot in GetBots())
	{
		local botId = bot.GetPlayerUserId();
		local scope = bot.GetScriptScope();
		local state = GetBotState(bot);
		if (state.holdPos)
			scope.BotCancelOrders("wait");
		if (IsValid(state.followTarget))
			scope.BotCancelOrders("follow", state.followTarget);
		if (IsValid(state.escortTarget))
			scope.BotCancelOrders("follow", state.escortTarget);
		if (IsValid(state.guardTarget))
			scope.BotCancelOrders("follow", state.guardTarget);
		if (state.guardPoint || (botId in RouteBots))
			scope.BotCancelOrders("goto");
		if (state.aiPaused || state.scavengePaused || state.ladderWaiting || state.elevatorPaused || state.saferoomPaused)
			scope.BotUnPause();
		state.guardTarget = null;
		state.escortTarget = null;
		state.fetchTarget = null;
		state.fetchReceiver = null;
		state.fetchWeaponId = Left4Utils.WeaponId.none;
		state.fetchSlot = -1;
		state.carrierTarget = null;
		state.guardDoor = null;
		state.holdPos = null;
		state.holdRadius = 0;
		state.guardPoint = null;
		state.followTarget = null;
		state.aiPaused = false;
		state.scavengePaused = false;
		state.ladderWaiting = false;
		state.elevatorPaused = false;
		state.saferoomPaused = false;
		state.routeIndex = 0;
		state.routeDirection = 1;
		state.manualUntil = 0.0;
	}
	RescueAssignments.clear();
	InteractionQueue.clear();
	RouteBots.clear();
	LastStatus = "solo bot takeover";
}

::KirinL4B2.UpdateControlMode <- function ()
{
	local nextMode = GetControlMode();
	if (nextMode == ControlMode)
		return;
	local previous = ControlMode;
	ControlMode = nextMode;
	if (ControlMode == "takeover")
	{
		ReleaseKirinControlForTakeover();
		StartCampaignTakeover(Time());
		::Left4Bots.Logger.Info("[Kirin AI] solo takeover: Kirin movement released to campaign coordinator");
	}
	else if (previous == "takeover")
	{
		StopCampaignTakeover("human returned");
		if (("Automation" in ::Left4Bots) && !::Left4Bots.Automation.AutoStart)
			::Left4Bots.Automation.StopTasks();
		LastStatus = ControlMode == "human-down" ? "human needs rescue" : "human command mode";
		::Left4Bots.Logger.Info("[Kirin AI] human returned: campaign takeover stopped");
	}
}

::KirinL4B2.AssignAutomaticRoles <- function ()
{
	if (!::Left4Bots.Settings.kirin_role_system)
		return;
	local roles = ["medic", "assault", "support", "scavenger"];
	local bots = GetBots();
	for (local i = 0; i < bots.len(); i++)
	{
		local bot = bots[i];
		local id = bot.GetPlayerUserId();
		local state = GetBotState(bot);
		if (id in RoleOverride)
			state.role = RoleOverride[id];
		else
			state.role = roles[i % roles.len()];
	}
}

::KirinL4B2.GetRole <- function (bot)
{
	return GetBotState(bot).role;
}

::KirinL4B2.IsAdmin <- function (player)
{
	return IsValid(player) && ::Left4Users.GetOnlineUserLevel(player.GetPlayerUserId()) >= L4U_LEVEL.Admin;
}

::KirinL4B2.Feedback <- function (player, message, warning = false)
{
	if (!::Left4Bots.Settings.kirin_chat_feedback || !IsValid(player))
		return;
	local color = warning ? PRINTCOLOR_ORANGE : PRINTCOLOR_GREEN;
	ClientPrint(player, 3, color + "[Kirin AI] " + PRINTCOLOR_NORMAL + message);
}

::KirinL4B2.Debug <- function (message)
{
	if (::Left4Bots.Settings.kirin_debug)
		::Left4Bots.Logger.Info("[Kirin AI] " + message);
}

::KirinL4B2.FindBotBySource <- function (player, source)
{
	if (source == "bot")
	{
		local observed = GetObserverTarget(player);
		if (observed && ::Left4Bots.IsHandledBot(observed))
			return observed;
		local selected = ::Left4Bots.GetPickerBot(player);
		if (selected)
			return selected;
		return ::Left4Bots.GetFirstAvailableBotForOrder("goto");
	}
	return ::Left4Bots.GetBotByName(source);
}

::KirinL4B2.ResolveBots <- function (player, source)
{
	local ret = [];
	if (source == "bots")
		return GetBots();
	local bot = FindBotBySource(player, source);
	if (bot)
		ret.append(bot);
	return ret;
}

::KirinL4B2.NearestMovableBot <- function (origin, ignored = null, preferredRole = null)
{
	local best = null;
	local bestDistance = 9999999.0;
	local fallback = null;
	local fallbackDistance = 9999999.0;
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot) || (ignored && bot == ignored))
			continue;
		local distance = (bot.GetOrigin() - origin).Length();
		if (distance < fallbackDistance)
		{
			fallback = bot;
			fallbackDistance = distance;
		}
		if ((!preferredRole || GetRole(bot) == preferredRole) && distance < bestDistance)
		{
			best = bot;
			bestDistance = distance;
		}
	}
	return best ? best : fallback;
}

::KirinL4B2.NearestThreat <- function (origin, radius = 1000.0, visibleFrom = null)
{
	local best = null;
	local bestDistance = radius;
	foreach (id, threat in ::Left4Bots.Specials)
	{
		if (!IsValid(threat) || threat.IsDead() || threat.IsDying() || threat.IsGhost())
			continue;
		local distance = (threat.GetOrigin() - origin).Length();
		if (distance < bestDistance && (!visibleFrom || ::Left4Utils.CanTraceTo(visibleFrom, threat, ::Left4Bots.Settings.tracemask_others)))
		{
			best = threat;
			bestDistance = distance;
		}
	}
	return best;
}

::KirinL4B2.IsCritical <- function (survivor)
{
	if (!IsAliveSurvivor(survivor))
		return false;
	return survivor.IsIncapacitated() || survivor.IsHangingFromLedge() || ::Left4Utils.IsPlayerHeld(survivor) || (survivor.GetHealth() + survivor.GetHealthBuffer()) <= ::Left4Bots.Settings.kirin_share_health;
}

::KirinL4B2.IsThirdStrike <- function (survivor)
{
	if (!IsValid(survivor))
		return false;
	try
	{
		return NetProps.GetPropInt(survivor, "m_bIsOnThirdStrike") != 0;
	}
	catch (exception)
	{
		return false;
	}
}

::KirinL4B2.IsSafeGround <- function (position)
{
	local area = NavMesh.GetNavArea(position, 160);
	if (!area || !area.IsValid() || area.IsBlocked(TEAM_SURVIVORS, false))
		return false;
	local ground = ::Left4Utils.FindGroundFrom(position + Vector(0, 0, 24), ::Left4Bots.Settings.kirin_cliff_probe_depth, 0);
	return ground && ground.valid;
}

::KirinL4B2.SnapToSafeGround <- function (position)
{
	local area = NavMesh.GetNavArea(position, 220);
	if (!area || !area.IsValid() || area.IsBlocked(TEAM_SURVIVORS, false))
		return null;
	local result = Vector(position.x, position.y, area.GetZ(position));
	return IsSafeGround(result) ? result : null;
}

::KirinL4B2.SafeWarp <- function (bot, desired, fallback)
{
	if (!IsAliveSurvivor(bot))
		return false;
	local safe = SnapToSafeGround(desired);
	if (!safe && fallback)
		safe = SnapToSafeGround(fallback);
	if (!safe)
		return false;
	bot.SetOrigin(safe + Vector(0, 0, 8));
	return true;
}

::KirinL4B2.JoinArgs <- function (args, startIndex = 0, separator = " ")
{
	local ret = "";
	for (local i = startIndex; i < args.len(); i++)
	{
		if (ret != "")
			ret += separator;
		ret += args[i];
	}
	return ret;
}

::KirinL4B2.ModeAllowed <- function (modeGroup, value)
{
	if (!(modeGroup in Modes))
		return false;
	return Modes[modeGroup].find(value) != null;
}

::KirinL4B2.SetMode <- function (player, settingName, modeGroup, args)
{
	if (args.len() < 1)
	{
		Feedback(player, settingName + " = " + ::Left4Bots.Settings[settingName]);
		return true;
	}
	local value = args[0].tolower();
	if (!ModeAllowed(modeGroup, value))
	{
		Feedback(player, "Mode tidak sah: " + value, true);
		return true;
	}
	::Left4Bots.Settings[settingName] = value;
	if ("PersistSetting" in this)
		PersistSetting(settingName);
	Feedback(player, settingName + " = " + value);
	return true;
}

::KirinL4B2.Clamp <- function (value, minimum, maximum)
{
	if (value < minimum) return minimum;
	if (value > maximum) return maximum;
	return value;
}

::KirinL4B2.FindSurvivorByName <- function (requester, name)
{
	if (!name || name == "" || name.tolower() == "me")
		return GetCommandAnchor(requester);
	local wanted = name.tolower();
	local partial = null;
	foreach (survivor in GetAllSurvivors())
	{
		local current = survivor.GetPlayerName().tolower();
		if (current == wanted)
			return survivor;
		if (!partial && current.find(wanted) != null)
			partial = survivor;
	}
	return partial;
}

::KirinL4B2.GetLeader <- function ()
{
	if (::Left4Bots.Settings.kirin_human_leader && IsAliveSurvivor(Leader) && !IsPlayerABot(Leader))
		return Leader;
	local humans = GetHumans();
	return humans.len() > 0 ? humans[0] : null;
}

::KirinL4B2.AdaptiveInterval <- function (baseInterval)
{
	if (!::Left4Bots.Settings.kirin_adaptive_scheduler)
		return baseInterval;
	if (GetBots().len() >= ::Left4Bots.Settings.kirin_scheduler_busy_bots)
		return baseInterval * ::Left4Bots.Settings.kirin_scheduler_busy_multiplier;
	return baseInterval;
}

::KirinL4B2.SubsystemReady <- function (name, now)
{
	if (!::Left4Bots.Settings.kirin_watchdog)
		return true;
	if (!(name in SubsystemHealth))
		SubsystemHealth[name] <- { fails = 0, blockedUntil = 0.0 };
	return SubsystemHealth[name].blockedUntil <= now;
}

::KirinL4B2.SubsystemSuccess <- function (name)
{
	if (!(name in SubsystemHealth))
		return;
	if (SubsystemHealth[name].fails > 0)
		SubsystemHealth[name].fails--;
}

::KirinL4B2.SubsystemFailure <- function (name, exception, now)
{
	if (!(name in SubsystemHealth))
		SubsystemHealth[name] <- { fails = 0, blockedUntil = 0.0 };
	local state = SubsystemHealth[name];
	state.fails++;
	if (::Left4Bots.Settings.kirin_watchdog && state.fails >= ::Left4Bots.Settings.kirin_watchdog_fail_limit)
	{
		state.blockedUntil = now + ::Left4Bots.Settings.kirin_watchdog_backoff_seconds;
		state.fails = 0;
		::Left4Bots.Logger.Warning("[Kirin AI] watchdog paused " + name + " until " + state.blockedUntil);
	}
	::Left4Bots.Logger.Error("[Kirin AI] " + name + ": " + exception);
}

::KirinL4B2.ResetRoundState <- function ()
{
	BotState.clear();
	RoleOverride.clear();
	WeaponLocks.clear();
	Reservations.clear();
	RescueAssignments.clear();
	InteractionQueue.clear();
	RouteMarkers.clear();
	RouteBots.clear();
	NoGoZones.clear();
	Pings.clear();
	AcidHazards.clear();
	PickupClaims.clear();
	CommandTimes.clear();
	CalloutTimes.clear();
	SubsystemHealth.clear();
	ResetCampaignTakeoverState();
	Leader = null;
	ControlMode = "unknown";
	RouteRecording = false;
	RouteOwner = 0;
	LastThink = 0.0;
	LastCoordination = 0.0;
	LastCombat = 0.0;
	LastNavigation = 0.0;
	LastTactics = 0.0;
	LastOperations = 0.0;
	LastShare = 0.0;
	LastDoorScan = 0.0;
	LastClaimSweep = 0.0;
	LastCohesion = 0.0;
	LastHazardScan = 0.0;
	LastRoleScan = 0.0;
	LastMapFlow = 0.0;
	LastInventoryOps = 0.0;
	LastCalloutScan = 0.0;
	MapProfileLoaded = "";
	LastStatus = "idle";
	RoundSerial++;
}

::KirinL4B2.CancelKirinTasks <- function (bots)
{
	foreach (bot in bots)
	{
		if (!IsValid(bot))
			continue;
		local botId = bot.GetPlayerUserId();
		if (botId in RouteBots)
			delete RouteBots[botId];
		local state = GetBotState(bot);
		state.guardTarget = null;
		state.escortTarget = null;
		state.fetchTarget = null;
		state.fetchReceiver = null;
		state.fetchWeaponId = Left4Utils.WeaponId.none;
		state.fetchSlot = -1;
		state.carrierTarget = null;
		state.holdPos = null;
		state.holdRadius = 0;
		state.guardPoint = null;
		state.followTarget = null;
		state.routeIndex = 0;
		state.routeDirection = 1;
	}
	RescueAssignments.clear();
	InteractionQueue.clear();
}

// In command-driven mode only maintain work explicitly requested by a player.
// The native L4B2 AI remains responsible for ordinary following, fighting,
// rescuing and campaign automation.
::KirinL4B2.ThinkCommandDriven <- function (now)
{
	if ((now - LastCoordination) >= 0.45)
	{
		LastCoordination = now;
		if (ControlMode == "takeover" && ::Left4Bots.Settings.kirin_rescue_coordinator)
		{
			try { RescueTick(now); }
			catch (exception) { ::Left4Bots.Logger.Error("[Kirin AI] takeover rescue: " + exception); }
		}
		FetchDeliveryTick(now);
	}
	if ((now - LastNavigation) >= 0.65)
	{
		LastNavigation = now;
		InteractionTick(now);
		DoorGuardTick(now);
		RouteAutomationTick(now);
	}
	if ((now - LastTactics) >= AdaptiveInterval(0.80))
	{
		LastTactics = now;
		HoldFollowGuardTick(now);
	}
}

::KirinL4B2.OnThink <- function (params = null)
{
	if (!::Left4Bots.Settings.kirin_enable || !::Left4Bots.Initialized)
		return;
	local now = Time();
	if ((now - LastThink) < AdaptiveInterval(::Left4Bots.Settings.kirin_think_interval))
		return;
	LastThink = now;
	UpdateControlMode();

	if (ControlMode == "takeover")
	{
		try
		{
			if (!CampaignState.active)
				StartCampaignTakeover(now);
			else
				CampaignTakeoverTick(now);
		}
		catch (exception) { ::Left4Bots.Logger.Error("[Kirin AI] campaign takeover: " + exception); }
	}

	// During solo takeover, the campaign coordinator handles group movement
	// while native L4B2 continues combat, rescue, doors and map objectives.
	// Explicit spectator commands remain higher priority than campaign orders.
	if (ControlMode == "takeover" || ::Left4Bots.Settings.kirin_command_driven || HasManualControl(now))
	{
		ThinkCommandDriven(now);
		return;
	}

	if (::Left4Bots.Settings.kirin_squad_coordinator && SubsystemReady("coordination", now))
	{
		AssignAutomaticRoles();
		try { ThinkCoordination(now); SubsystemSuccess("coordination"); }
		catch (exception) { SubsystemFailure("coordination", exception, now); }
	}
	if (SubsystemReady("combat", now))
	{
		try { ThinkCombat(now); SubsystemSuccess("combat"); }
		catch (exception) { SubsystemFailure("combat", exception, now); }
	}
	if (SubsystemReady("navigation", now))
	{
		try { ThinkNavigation(now); SubsystemSuccess("navigation"); }
		catch (exception) { SubsystemFailure("navigation", exception, now); }
	}
	if (("ThinkTactics" in this) && SubsystemReady("tactics", now))
	{
		try { ThinkTactics(now); SubsystemSuccess("tactics"); }
		catch (exception) { SubsystemFailure("tactics", exception, now); }
	}
	if (("ThinkOperations" in this) && SubsystemReady("operations", now))
	{
		try { ThinkOperations(now); SubsystemSuccess("operations"); }
		catch (exception) { SubsystemFailure("operations", exception, now); }
	}
}

::KirinL4B2.Start <- function ()
{
	if (!::Left4Bots.Settings.kirin_enable)
	{
		Stop();
		return;
	}
	::Left4Timers.RemoveTimer("KirinL4B2_Main");
	::Left4Timers.AddTimer("KirinL4B2_Main", ::Left4Bots.Settings.kirin_think_interval, OnThink.bindenv(this), {}, true);
	Started = true;
	if (("LoadMapProfile" in this) && ::Left4Bots.Settings.kirin_map_profiles)
		LoadMapProfile(false);
	if (("LoadRoute" in this) && ::Left4Bots.Settings.kirin_route_automation)
		LoadRoute();
	AssignAutomaticRoles();
	if ("ApplyThrowableMode" in this)
		ApplyThrowableMode();
	::Left4Bots.Logger.Info("[Kirin AI] v" + Version + " started; managed bots: " + GetBots().len());
}

::KirinL4B2.Stop <- function ()
{
	StopCampaignTakeover("Kirin stopped");
	::Left4Timers.RemoveTimer("KirinL4B2_Main");
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (state.aiPaused || state.scavengePaused || state.ladderWaiting || state.elevatorPaused || state.saferoomPaused)
		{
			bot.GetScriptScope().BotUnPause();
			state.aiPaused = false;
			state.scavengePaused = false;
			state.ladderWaiting = false;
			state.elevatorPaused = false;
			state.saferoomPaused = false;
		}
		if (state.t3AttackBlocked)
		{
			::Left4Utils.PlayerEnableButton(bot, BUTTON_ATTACK);
			state.t3AttackBlocked = false;
		}
	}
	Started = false;
}
