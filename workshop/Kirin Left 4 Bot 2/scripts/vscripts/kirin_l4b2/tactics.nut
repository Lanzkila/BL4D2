// Kirin L4B2 extension - advanced tactics and map-flow features (51-75).

::KirinL4B2.CommandHoldPosition <- function (player, bots, args)
{
	if (!::Left4Bots.Settings.kirin_hold_position)
	{
		Feedback(player, "Hold-position system dimatikan.", true);
		return;
	}
	local disable = args.len() > 0 && args[0].tolower() == "off";
	local radius = ::Left4Bots.Settings.kirin_hold_radius.tofloat();
	if (!disable && args.len() > 0)
	{
		try { radius = Clamp(args[0].tofloat(), 60.0, 800.0); }
		catch (exception) { Feedback(player, "Radius tidak sah.", true); return; }
	}
	foreach (bot in bots)
	{
		local state = GetBotState(bot);
		state.holdPos = disable ? null : bot.GetOrigin();
		state.holdRadius = disable ? 0 : radius;
		if (disable)
			bot.GetScriptScope().BotCancelOrders("wait");
		else
			::Left4Bots.BotOrderAdd(bot, "wait", player, null, state.holdPos);
	}
	Feedback(player, disable ? "Hold position dibuang." : (bots.len() + " bot menjaga radius " + radius + "."));
}

::KirinL4B2.CommandGuardPoint <- function (player, bots, args)
{
	if (!::Left4Bots.Settings.kirin_guard_point)
	{
		Feedback(player, "Guard-point system dimatikan.", true);
		return;
	}
	local disable = args.len() > 0 && args[0].tolower() == "off";
	local point = disable ? null : GetLookPosition(player);
	if (!disable && !point)
		point = GetCommandOrigin(player);
	if (!disable)
		point = SnapToSafeGround(point);
	if (!disable && !point)
	{
		Feedback(player, "Lokasi guard tidak selamat.", true);
		return;
	}
	for (local i = 0; i < bots.len(); i++)
	{
		local bot = bots[i];
		local state = GetBotState(bot);
		state.guardPoint = point;
		state.holdPos = null;
		if (!disable)
		{
			local offset = Vector(((i % 3) - 1) * 85, ((i / 3).tointeger()) * 70, 0);
			local destination = SnapToSafeGround(point + offset);
			::Left4Bots.BotOrderAdd(bot, "goto", player, null, destination ? destination : point);
		}
	}
	Feedback(player, disable ? "Guard point dibuang." : (bots.len() + " bot menjaga titik yang ditanda."));
}

::KirinL4B2.CommandFollowHuman <- function (player, bots, args)
{
	if (!::Left4Bots.Settings.kirin_follow_human)
	{
		Feedback(player, "Kirin follow system dimatikan.", true);
		return;
	}
	local disable = args.len() > 0 && args[0].tolower() == "off";
	local target = disable ? null : FindSurvivorByName(player, args.len() > 0 ? JoinArgs(args) : "me");
	if (!disable && !target)
	{
		Feedback(player, "Survivor sasaran tidak ditemui.", true);
		return;
	}
	foreach (bot in bots)
	{
		local state = GetBotState(bot);
		state.followTarget = target;
		if (disable)
			bot.GetScriptScope().BotCancelOrders("follow");
		else
			::Left4Bots.BotOrderAdd(bot, "follow", player, target);
	}
	Feedback(player, disable ? "Kirin follow dibuang." : (bots.len() + " bot mengikuti " + target.GetPlayerName() + "."));
}

::KirinL4B2.CommandFallback <- function (player, bots)
{
	if (!::Left4Bots.Settings.kirin_fallback_position)
	{
		Feedback(player, "Fallback system dimatikan.", true);
		return;
	}
	local moved = 0;
	foreach (bot in bots)
	{
		local state = GetBotState(bot);
		local fallback = GetCommandOrigin(player);
		local destination = state.lastSafeTime > 0 ? state.lastSafeOrigin : fallback;
		if (!destination)
			continue;
		destination = SnapToSafeGround(destination);
		if (destination)
		{
			::Left4Bots.BotHighPriorityMove(bot, destination);
			moved++;
		}
	}
	Feedback(player, "Fallback diarahkan kepada " + moved + " bot.", moved == 0);
}

::KirinL4B2.CommandEmergency <- function (player, bots)
{
	if (!::Left4Bots.Settings.kirin_emergency_regroup)
	{
		Feedback(player, "Emergency regroup dimatikan.", true);
		return;
	}
	foreach (bot in bots)
		bot.GetScriptScope().BotCancelAll();
	CancelKirinTasks(bots);
	CommandRegroup(player, bots);
	LastStatus = "emergency regroup";
}

::KirinL4B2.CommandAIPause <- function (player, bots, pauseAI)
{
	if (pauseAI && !::Left4Bots.Settings.kirin_ai_pause_control)
	{
		Feedback(player, "AI pause control dimatikan.", true);
		return;
	}
	foreach (bot in bots)
	{
		local state = GetBotState(bot);
		state.aiPaused = pauseAI;
		if (pauseAI)
			bot.GetScriptScope().BotPause(true);
		else if (!state.scavengePaused && !state.ladderWaiting && !state.elevatorPaused && !state.saferoomPaused)
			bot.GetScriptScope().BotUnPause();
	}
	Feedback(player, (pauseAI ? "AI dipause untuk " : "AI disambung untuk ") + bots.len() + " bot.");
}

::KirinL4B2.HoldFollowGuardTick <- function (now)
{
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (state.aiPaused || state.scavengePaused || state.ladderWaiting || state.elevatorPaused || state.saferoomPaused || !IsMovableBot(bot))
			continue;

		if (::Left4Bots.Settings.kirin_follow_human && IsAliveSurvivor(state.followTarget))
		{
			local distance = (bot.GetOrigin() - state.followTarget.GetOrigin()).Length();
			if (distance > ::Left4Bots.Settings.kirin_leash_distance && (now - state.lastMove) >= 1.0)
			{
				::Left4Bots.BotHighPriorityMove(bot, state.followTarget.GetOrigin());
				state.lastMove = now;
			}
			else if (!::Left4Bots.BotHasOrder(bot, "follow", state.followTarget) && (now - state.lastAction) >= 3.0)
			{
				::Left4Bots.BotOrderAdd(bot, "follow", null, state.followTarget);
				state.lastAction = now;
			}
		}
		else if (state.followTarget)
			state.followTarget = null;

		if (::Left4Bots.Settings.kirin_hold_position && state.holdPos)
		{
			local radius = state.holdRadius > 0 ? state.holdRadius : ::Left4Bots.Settings.kirin_hold_radius;
			if ((bot.GetOrigin() - state.holdPos).Length() > radius && (now - state.lastMove) >= 1.0)
			{
				::Left4Bots.BotHighPriorityMove(bot, state.holdPos);
				state.lastMove = now;
			}
		}

		if (::Left4Bots.Settings.kirin_guard_point && state.guardPoint)
		{
			local threat = NearestThreat(state.guardPoint, ::Left4Bots.Settings.kirin_guard_radius + 350, bot);
			if (threat)
				FocusThreat(bot, threat, 0.45);
			else if ((bot.GetOrigin() - state.guardPoint).Length() > ::Left4Bots.Settings.kirin_guard_radius && (now - state.lastMove) >= 1.1)
			{
				::Left4Bots.BotHighPriorityMove(bot, state.guardPoint);
				state.lastMove = now;
			}
		}
	}
}

::KirinL4B2.TeamUtilityTick <- function ()
{
	if (!::Left4Bots.Settings.kirin_min_team_utility)
		return;
	if (::Left4Bots.Settings.team_min_medkits < ::Left4Bots.Settings.kirin_team_min_medkits)
		::Left4Bots.Settings.team_min_medkits = ::Left4Bots.Settings.kirin_team_min_medkits;
	if (::Left4Bots.Settings.team_min_defibs < ::Left4Bots.Settings.kirin_team_min_defibs)
		::Left4Bots.Settings.team_min_defibs = ::Left4Bots.Settings.kirin_team_min_defibs;
}

::KirinL4B2.RoleWeaponPreferenceTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_role_weapon_preference || (now - LastRoleScan) < AdaptiveInterval(2.5))
		return;
	LastRoleScan = now;
	foreach (bot in GetBots())
	{
		if (bot.IsInCombat())
			continue;
		local searches = bot.GetScriptScope().WeaponsToSearch;
		switch (GetRole(bot))
		{
			case "assault":
				searches[::Left4Utils.WeaponId.weapon_rifle_ak47] <- 0;
				searches[::Left4Utils.WeaponId.weapon_autoshotgun] <- 0;
				break;
			case "support":
				searches[::Left4Utils.WeaponId.weapon_sniper_military] <- 0;
				searches[::Left4Utils.WeaponId.weapon_hunting_rifle] <- 0;
				break;
			case "medic":
				searches[::Left4Utils.WeaponId.weapon_rifle_desert] <- 0;
				searches[::Left4Utils.WeaponId.weapon_smg_silenced] <- 0;
				break;
			case "scavenger":
				searches[::Left4Utils.WeaponId.weapon_shotgun_spas] <- 0;
				searches[::Left4Utils.WeaponId.weapon_smg] <- 0;
				break;
		}
	}
}

::KirinL4B2.BoomerSpacingTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_boomer_spacing)
		return;
	foreach (id, boomer in ::Left4Bots.Specials)
	{
		if (!IsValid(boomer) || boomer.IsDead() || boomer.IsGhost() || boomer.GetZombieType() != Z_BOOMER)
			continue;
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (!IsMovableBot(bot) || (bot.GetOrigin() - boomer.GetOrigin()).Length() >= ::Left4Bots.Settings.kirin_boomer_safe_radius || (now - state.lastMove) < 0.9)
				continue;
			local safe = FindTankEscape(bot, boomer, 190);
			if (safe)
			{
				::Left4Bots.BotHighPriorityMove(bot, safe);
				state.lastMove = now;
			}
		}
	}
}

::KirinL4B2.AcidSafetyTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_acid_memory)
		return;
	local acid = null;
	while (acid = Entities.FindByClassname(acid, "insect_swarm"))
	{
		if (!IsValid(acid))
			continue;
		local found = false;
		local key = EntityKey(acid);
		foreach (hazard in AcidHazards)
		{
			if (hazard.key == key)
			{
				hazard.pos = acid.GetOrigin();
				hazard.until = now + ::Left4Bots.Settings.kirin_acid_memory_seconds;
				found = true;
				break;
			}
		}
		if (!found)
			AcidHazards.append({ key = key, pos = acid.GetOrigin(), until = now + ::Left4Bots.Settings.kirin_acid_memory_seconds });
	}
	for (local i = AcidHazards.len() - 1; i >= 0; i--)
	{
		local hazard = AcidHazards[i];
		if (hazard.until < now)
		{
			AcidHazards.remove(i);
			continue;
		}
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (!IsMovableBot(bot) || (bot.GetOrigin() - hazard.pos).Length() > ::Left4Bots.Settings.kirin_acid_safe_radius || (now - state.lastMove) < 0.75)
				continue;
			local direction = bot.GetOrigin() - hazard.pos;
			direction.z = 0;
			if (direction.Length() < 1) direction = bot.GetAngles().Forward();
			direction.Norm();
			local away = SnapToSafeGround(bot.GetOrigin() + direction * 190);
			if (away)
			{
				::Left4Bots.BotHighPriorityMove(bot, away);
				state.lastMove = now;
			}
		}
	}
}

::KirinL4B2.IsExplosiveProp <- function (entity)
{
	if (!IsValid(entity))
		return false;
	local classname = entity.GetClassname();
	if (classname == "weapon_gascan" || classname == "weapon_propanetank" || classname == "weapon_oxygentank" || classname == "weapon_fireworkcrate")
		return true;
	local model = "";
	try { model = entity.GetModelName().tolower(); }
	catch (exception) { return false; }
	return model.find("gascan") != null || model.find("propanecanister") != null || model.find("oxygentank") != null || model.find("fireworks") != null;
}

::KirinL4B2.PropHazardTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_prop_hazard_safety)
		return;
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot) || !NearestThreat(bot.GetOrigin(), 480, null))
			continue;
		local prop = Entities.FindByClassnameNearest("prop_physics", bot.GetOrigin(), ::Left4Bots.Settings.kirin_prop_hazard_radius);
		if (!IsExplosiveProp(prop))
			prop = Entities.FindByClassnameNearest("weapon_gascan", bot.GetOrigin(), ::Left4Bots.Settings.kirin_prop_hazard_radius);
		if (!IsExplosiveProp(prop))
			continue;
		local state = GetBotState(bot);
		if ((now - state.lastMove) < 1.0)
			continue;
		local safe = FindTankEscape(bot, prop, 170);
		if (safe)
		{
			::Left4Bots.BotHighPriorityMove(bot, safe);
			state.lastMove = now;
		}
	}
}

::KirinL4B2.FinaleTick <- function (now)
{
	local mode = ::Left4Bots.Settings.kirin_finale_mode;
	if (mode == "off")
		return;
	local escaping = ::Left4Bots.EscapeStarted || ::Left4Bots.FinalVehicleArrived;
	if (mode == "auto")
	{
		if (!escaping)
			return;
		mode = "escape";
	}
	local leader = GetLeader();
	if (!leader)
		return;
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (!IsMovableBot(bot) || (now - state.lastMove) < 1.0)
			continue;
		if (mode == "escape" && (bot.GetOrigin() - leader.GetOrigin()).Length() > 360)
		{
			::Left4Bots.BotHighPriorityMove(bot, leader.GetOrigin());
			state.lastMove = now;
			LastStatus = "finale escape regroup";
		}
		else if (mode == "hold")
		{
			local threat = NearestThreat(leader.GetOrigin(), 900, bot);
			if (threat) FocusThreat(bot, threat, 0.45);
		}
	}
}

::KirinL4B2.ElevatorTeamTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_elevator_team_wait)
	{
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (state.elevatorPaused)
			{
				state.elevatorPaused = false;
				if (!state.aiPaused && !state.scavengePaused && !state.ladderWaiting && !state.saferoomPaused) bot.GetScriptScope().BotUnPause();
			}
		}
		return;
	}
	local elevator = null;
	foreach (survivor in GetAllSurvivors())
	{
		local ground = null;
		try { ground = NetProps.GetPropEntity(survivor, "m_hGroundEntity"); }
		catch (exception) { ground = null; }
		if (IsValid(ground) && ground.GetClassname() == "func_elevator")
		{
			elevator = ground;
			break;
		}
	}
	if (!elevator)
	{
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (state.elevatorPaused)
			{
				state.elevatorPaused = false;
				if (!state.aiPaused && !state.scavengePaused && !state.ladderWaiting && !state.saferoomPaused) bot.GetScriptScope().BotUnPause();
			}
		}
		return;
	}
	local everyoneNear = true;
	foreach (survivor in GetAllSurvivors())
	{
		if ((survivor.GetOrigin() - elevator.GetOrigin()).Length() > ::Left4Bots.Settings.kirin_elevator_wait_radius)
		{
			everyoneNear = false;
			break;
		}
	}
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		local ground = null;
		try { ground = NetProps.GetPropEntity(bot, "m_hGroundEntity"); }
		catch (exception) { ground = null; }
		if (!everyoneNear && ground == elevator && !state.aiPaused)
		{
			bot.GetScriptScope().BotPause(true);
			state.elevatorPaused = true;
		}
		else if ((everyoneNear || ground != elevator) && state.elevatorPaused)
		{
			state.elevatorPaused = false;
			if (!state.aiPaused && !state.scavengePaused && !state.ladderWaiting && !state.saferoomPaused) bot.GetScriptScope().BotUnPause();
		}
	}
}

::KirinL4B2.SaferoomTeamTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_saferoom_coordinator)
	{
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (state.saferoomPaused)
			{
				state.saferoomPaused = false;
				if (!state.aiPaused && !state.scavengePaused && !state.ladderWaiting && !state.elevatorPaused) bot.GetScriptScope().BotUnPause();
			}
		}
		return;
	}
	local checkpointHuman = null;
	foreach (human in GetHumans())
	{
		if (::Left4Bots.IsSurvivorInCheckpoint(human))
		{
			checkpointHuman = human;
			break;
		}
	}
	if (!checkpointHuman)
	{
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (state.saferoomPaused)
			{
				state.saferoomPaused = false;
				if (!state.aiPaused && !state.scavengePaused && !state.ladderWaiting && !state.elevatorPaused) bot.GetScriptScope().BotUnPause();
			}
		}
		return;
	}
	local allInside = ::Left4Bots.OtherSurvivorsInCheckpoint(-1);
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		local inside = ::Left4Bots.IsSurvivorInCheckpoint(bot);
		if (!allInside && inside && !state.aiPaused)
		{
			bot.GetScriptScope().BotPause(true);
			state.saferoomPaused = true;
		}
		else if (!inside && (bot.GetOrigin() - checkpointHuman.GetOrigin()).Length() <= ::Left4Bots.Settings.kirin_saferoom_wait_radius && (now - state.lastMove) >= 1.2)
		{
			::Left4Bots.BotHighPriorityMove(bot, checkpointHuman.GetOrigin());
			state.lastMove = now;
		}
		if (allInside && state.saferoomPaused)
		{
			state.saferoomPaused = false;
			if (!state.aiPaused && !state.scavengePaused && !state.ladderWaiting && !state.elevatorPaused) bot.GetScriptScope().BotUnPause();
		}
	}
}

::KirinL4B2.ScavengeRoleTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_scavenge_roles || !IsValid(::Left4Bots.ScavengeUseTarget))
		return;
	local carriers = [];
	foreach (bot in GetBots())
	{
		local scope = bot.GetScriptScope();
		if (scope.CarryItem && IsValid(scope.CarryItem))
			carriers.append(bot);
	}
	foreach (carrier in carriers)
	{
		local guard = NearestMovableBot(carrier.GetOrigin(), carrier, "assault");
		local threat = NearestThreat(carrier.GetOrigin(), ::Left4Bots.Settings.kirin_cover_range, guard);
		if (guard && threat)
		{
			GetBotState(guard).carrierTarget = carrier;
			FocusThreat(guard, threat, 0.45);
		}
	}
}

::KirinL4B2.ThinkTactics <- function (now)
{
	if ((now - LastTactics) < AdaptiveInterval(0.80))
		return;
	LastTactics = now;
	HoldFollowGuardTick(now);
	TeamUtilityTick();
	RoleWeaponPreferenceTick(now);
	BoomerSpacingTick(now);
	if ((now - LastHazardScan) >= AdaptiveInterval(1.0))
	{
		LastHazardScan = now;
		AcidSafetyTick(now);
		PropHazardTick(now);
	}
	FinaleTick(now);
	if ((now - LastMapFlow) >= AdaptiveInterval(1.5))
	{
		LastMapFlow = now;
		ElevatorTeamTick(now);
		SaferoomTeamTick(now);
		ScavengeRoleTick(now);
	}
}
