// Kirin L4B2 extension - combat coordination and safety.

::KirinL4B2.AllowTakeDamage <- function (damageTable)
{
	if (!::Left4Bots.Settings.kirin_friendly_fire_safety || !("Victim" in damageTable) || !("Attacker" in damageTable))
		return null;
	local victim = damageTable.Victim;
	local attacker = damageTable.Attacker;
	if (!IsValid(victim) || !IsValid(attacker) || !attacker.IsPlayer() || !victim.IsPlayer())
		return null;
	if (!IsPlayerABot(attacker) || !victim.IsSurvivor() || attacker == victim)
		return null;
	// The original L4B2 handler still runs, so its Jockey redirection and prop
	// handling remain active. This handler only cancels survivor friendly fire.
	return false;
}

::KirinL4B2.GetActiveTank <- function ()
{
	foreach (id, tank in ::Left4Bots.Tanks)
	{
		if (IsValid(tank) && !tank.IsDead() && !tank.IsDying() && !tank.IsIncapacitated())
			return tank;
	}
	return null;
}

::KirinL4B2.FindTankEscape <- function (survivor, tank, distance = 280.0)
{
	local away = survivor.GetOrigin() - tank.GetOrigin();
	away.z = 0;
	if (away.Length() < 1)
		away = survivor.GetAngles().Forward();
	away.Norm();
	local side = Vector(-away.y, away.x, 0);
	local choices = [survivor.GetOrigin() + (away * distance)];
	if (::Left4Bots.Settings.kirin_corner_escape)
	{
		choices.append(survivor.GetOrigin() + (away * (distance * 0.75)) + (side * 140));
		choices.append(survivor.GetOrigin() + (away * (distance * 0.75)) - (side * 140));
		choices.append(survivor.GetOrigin() + (side * distance));
		choices.append(survivor.GetOrigin() - (side * distance));
	}
	foreach (choice in choices)
	{
		local safe = SnapToSafeGround(choice);
		if (safe && (safe - tank.GetOrigin()).Length() > (survivor.GetOrigin() - tank.GetOrigin()).Length())
			return safe;
	}
	return null;
}

::KirinL4B2.TankTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_tank_kiting)
		return;
	local tank = GetActiveTank();
	if (!tank)
		return;

	local target = null;
	try { target = NetProps.GetPropEntity(tank, "m_lookatPlayer"); }
	catch (exception) { target = null; }
	local tankMode = ::Left4Bots.Settings.kirin_tank_mode;
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot))
			continue;
		local state = GetBotState(bot);
		local distance = (bot.GetOrigin() - tank.GetOrigin()).Length();
		if (::Left4Bots.Settings.kirin_tank_spacing_ring && distance < ::Left4Bots.Settings.kirin_tank_ring_min && (now - state.lastMove) >= 0.65)
		{
			local ringEscape = FindTankEscape(bot, tank, ::Left4Bots.Settings.kirin_tank_ring_min - distance + 180);
			if (ringEscape)
			{
				::Left4Bots.BotHighPriorityMove(bot, ringEscape);
				state.lastMove = now;
			}
		}
		else if (::Left4Bots.Settings.kirin_tank_spacing_ring && tankMode == "focus" && distance > ::Left4Bots.Settings.kirin_tank_ring_max && (now - state.lastMove) >= 0.9)
		{
			local toward = tank.GetOrigin() - bot.GetOrigin();
			toward.z = 0;
			if (toward.Length() > 1)
			{
				toward.Norm();
				local ringApproach = SnapToSafeGround(bot.GetOrigin() + toward * (distance - ::Left4Bots.Settings.kirin_tank_ring_max + 120));
				if (ringApproach)
				{
					::Left4Bots.BotHighPriorityMove(bot, ringApproach);
					state.lastMove = now;
				}
			}
		}
		if (target && target == bot && ::Left4Bots.Settings.kirin_tank_aggro && tankMode != "hold")
		{
			if (distance < ::Left4Bots.Settings.kirin_tank_safe_range && (now - state.lastMove) >= 0.65)
			{
				local escape = FindTankEscape(bot, tank, distance < ::Left4Bots.Settings.kirin_tank_danger_range ? 360 : 260);
				if (escape)
					::Left4Bots.BotHighPriorityMove(bot, escape);
				else
					::Left4Utils.BotCmdRetreat(bot, tank);
				state.lastMove = now;
				LastStatus = "tank kite " + bot.GetPlayerName();
			}
		}
		else if (tankMode != "kite" || distance >= ::Left4Bots.Settings.kirin_tank_danger_range)
		{
			if ((now - state.lastCombat) >= 0.7 && ::Left4Utils.CanTraceTo(bot, tank, ::Left4Bots.Settings.tracemask_others))
				FocusThreat(bot, tank, 0.55);
		}
	}
}

::KirinL4B2.RockGuardTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_rock_defender && !::Left4Bots.Settings.kirin_rock_trajectory_dodge)
		return;
	local rock = null;
	while (rock = Entities.FindByClassname(rock, "tank_rock"))
	{
		if (!IsValid(rock))
			continue;
		if (::Left4Bots.Settings.kirin_rock_trajectory_dodge)
		{
			local velocity = rock.GetVelocity();
			local future = rock.GetOrigin() + (velocity * 0.35);
			velocity.z = 0;
			if (velocity.Length() > 1)
			{
				velocity.Norm();
				local side = Vector(-velocity.y, velocity.x, 0);
				foreach (bot in GetBots())
				{
					local state = GetBotState(bot);
					if (!IsMovableBot(bot) || (bot.GetOrigin() - future).Length() > ::Left4Bots.Settings.kirin_rock_dodge_radius || (now - state.lastMove) < 0.75)
						continue;
					local first = SnapToSafeGround(bot.GetOrigin() + side * 165);
					local second = SnapToSafeGround(bot.GetOrigin() - side * 165);
					local safe = first;
					if (second && (!first || (second - future).Length() > (first - future).Length()))
						safe = second;
					if (safe)
					{
						::Left4Bots.BotHighPriorityMove(bot, safe);
						state.lastMove = now;
					}
				}
			}
		}
		if (!::Left4Bots.Settings.kirin_rock_defender)
			continue;
		local defender = NearestMovableBot(rock.GetOrigin(), null, "support");
		if (!defender || (defender.GetOrigin() - rock.GetOrigin()).Length() > 900)
			continue;
		local state = GetBotState(defender);
		if ((now - state.lastCombat) >= 0.25 && ::Left4Utils.CanTraceTo(defender, rock, ::Left4Bots.Settings.tracemask_others))
		{
			FocusThreat(defender, rock, 0.35);
			LastStatus = "rock guard";
		}
		return;
	}
}

::KirinL4B2.DistributeSpecialTargets <- function (now)
{
	if (!::Left4Bots.Settings.kirin_target_distribution || GetActiveTank())
		return;
	local threats = [];
	foreach (id, threat in ::Left4Bots.Specials)
	{
		if (IsValid(threat) && !threat.IsDead() && !threat.IsDying() && !threat.IsGhost())
			threats.append(threat);
	}
	if (threats.len() == 0)
		return;
	local bots = GetBots();
	local priorityVictim = FindPriorityVictim();
	local aggression = ::Left4Bots.Settings.kirin_aggression_mode;
	if (aggression == "auto")
	{
		if (!::Left4Bots.Settings.kirin_adaptive_aggression) aggression = "normal";
		else if (priorityVictim) aggression = "safe";
		else if (bots.len() >= 8 || threats.len() >= 3) aggression = "strong";
		else aggression = "normal";
	}
	local maxRange = aggression == "safe" ? 750 : (aggression == "strong" ? 1500 : 1200);
	local combatMode = ::Left4Bots.Settings.kirin_combat_mode;
	if (combatMode == "safe" && maxRange > 700) maxRange = 700;
	else if (combatMode == "aggressive" && maxRange < 1550) maxRange = 1550;
	for (local i = 0; i < bots.len(); i++)
	{
		local bot = bots[i];
		if (!IsMovableBot(bot) || ::Left4Utils.IsPlayerHeld(bot))
			continue;
		local state = GetBotState(bot);
		if ((now - state.lastCombat) < 0.85 || state.lastRescue + 1.0 > now)
			continue;
		local threat = threats[i % threats.len()];
		if ((bot.GetOrigin() - threat.GetOrigin()).Length() <= maxRange && ::Left4Utils.CanTraceTo(bot, threat, ::Left4Bots.Settings.tracemask_others))
			FocusThreat(bot, threat, 0.45);
	}
}

::KirinL4B2.IsRangedCloseWeapon <- function (weapon)
{
	if (!IsValid(weapon))
		return false;
	local name = weapon.GetClassname();
	return name.find("sniper") != null || name == "weapon_hunting_rifle" || name == "weapon_grenade_launcher";
}

::KirinL4B2.IsTierThreeWeapon <- function (weapon)
{
	if (!IsValid(weapon))
		return false;
	local name = weapon.GetClassname();
	return name == "weapon_rifle_m60" || name == "weapon_grenade_launcher";
}

::KirinL4B2.IsMeleeWeapon <- function (weapon)
{
	if (!IsValid(weapon))
		return false;
	local name = weapon.GetClassname();
	return name == "weapon_melee" || name == "weapon_chainsaw";
}

::KirinL4B2.WeaponRangeTick <- function (now)
{
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot))
			continue;
		local weapon = bot.GetActiveWeapon();
		local state = GetBotState(bot);
		local closeThreat = NearestThreat(bot.GetOrigin(), 165, bot);

		if (::Left4Bots.Settings.kirin_weapon_range && closeThreat && IsRangedCloseWeapon(weapon) && (now - state.lastMove) >= 0.9)
		{
			local retreat = FindTankEscape(bot, closeThreat, 190);
			if (retreat)
				::Left4Bots.BotHighPriorityMove(bot, retreat);
			state.lastMove = now;
		}
		else if (::Left4Bots.Settings.kirin_melee_stepback && closeThreat && IsMeleeWeapon(weapon) && (now - state.lastMove) >= 1.0)
		{
			local step = FindTankEscape(bot, closeThreat, 115);
			if (step)
				::Left4Bots.BotHighPriorityMove(bot, step);
			state.lastMove = now;
		}

		if (::Left4Bots.Settings.kirin_tactical_reload && IsValid(weapon) && !bot.IsInCombat() && (now - state.lastReload) >= 2.0)
		{
			local maxClip = weapon.GetMaxClip1();
			if (maxClip > 1 && weapon.Clip1() >= 0 && weapon.Clip1() < (maxClip * 0.35))
			{
				::Left4Bots.PlayerPressButton(bot, BUTTON_RELOAD, 0.05);
				state.lastReload = now;
			}
		}

		if (::Left4Bots.Settings.kirin_t3_conservation && IsTierThreeWeapon(weapon))
		{
			local conserve = ::Left4Bots.Settings.kirin_t3_mode == "conserve";
			local seriousThreat = GetActiveTank() || NearestThreat(bot.GetOrigin(), 700, bot);
			if (conserve && !seriousThreat)
			{
				if (!::Left4Utils.IsButtonDisabled(bot, BUTTON_ATTACK))
				{
					::Left4Utils.PlayerDisableButton(bot, BUTTON_ATTACK);
					state.t3AttackBlocked = true;
				}
			}
			else if (state.t3AttackBlocked)
			{
				::Left4Utils.PlayerEnableButton(bot, BUTTON_ATTACK);
				state.t3AttackBlocked = false;
			}
		}
		else if (state.t3AttackBlocked)
		{
			::Left4Utils.PlayerEnableButton(bot, BUTTON_ATTACK);
			state.t3AttackBlocked = false;
		}
	}
}

::KirinL4B2.PredictiveDodgeTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_pounce_prediction && !::Left4Bots.Settings.kirin_charger_split_dodge && !::Left4Bots.Settings.kirin_charger_lane_prediction)
		return;
	local bots = GetBots();
	foreach (id, threat in ::Left4Bots.Specials)
	{
		if (!IsValid(threat) || threat.IsDead() || threat.IsDying() || threat.IsGhost())
			continue;
		local ztype = threat.GetZombieType();
		if (ztype != Z_HUNTER && ztype != Z_JOCKEY && ztype != Z_CHARGER)
			continue;
		local velocity = threat.GetVelocity();
		velocity.z = 0;
		if (velocity.Length() < 80)
			continue;
		velocity.Norm();
		local side = Vector(-velocity.y, velocity.x, 0);
		for (local i = 0; i < bots.len(); i++)
		{
			local bot = bots[i];
			if (!IsMovableBot(bot) || (bot.GetOrigin() - threat.GetOrigin()).Length() > (ztype == Z_CHARGER ? 520 : 280))
				continue;
			if (ztype == Z_CHARGER && ::Left4Bots.Settings.kirin_charger_lane_prediction)
			{
				local relative = bot.GetOrigin() - threat.GetOrigin();
				local forwardDistance = velocity.Dot(relative);
				local closest = threat.GetOrigin() + (velocity * forwardDistance);
				if (forwardDistance < -40 || forwardDistance > 650 || (bot.GetOrigin() - closest).Length() > ::Left4Bots.Settings.kirin_charger_lane_width)
					continue;
			}
			local state = GetBotState(bot);
			if ((now - state.lastMove) < 1.1)
				continue;
			local direction = (i % 2 == 0) ? side : side * -1;
			local safe = SnapToSafeGround(bot.GetOrigin() + direction * (ztype == Z_CHARGER ? 210 : 135));
			if (safe)
			{
				::Left4Bots.BotHighPriorityMove(bot, safe);
				state.lastMove = now;
			}
		}
	}
}

::KirinL4B2.WitchStealthTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_witch_stealth || ::Left4Bots.Settings.kirin_witch_mode == "crown")
		return;
	foreach (id, witch in ::Left4Bots.Witches)
	{
		if (!IsValid(witch))
			continue;
		foreach (bot in GetBots())
		{
			local distance = (bot.GetOrigin() - witch.GetOrigin()).Length();
			if (distance > 520)
				continue;
			// EF_DIMLIGHT is bit 4. Removing it switches the bot flashlight off
			// without issuing a cheat command.
			local effects = NetProps.GetPropInt(bot, "m_fEffects");
			NetProps.SetPropInt(bot, "m_fEffects", effects & (~4));
			if (distance < 250 && IsMovableBot(bot))
			{
				local state = GetBotState(bot);
				if ((now - state.lastMove) >= 1.2)
				{
					local avoid = FindTankEscape(bot, witch, 220);
					if (avoid)
						::Left4Bots.BotHighPriorityMove(bot, avoid);
					state.lastMove = now;
				}
			}
		}
	}
}

::KirinL4B2.ApplyRareWeaponLocks <- function ()
{
	if (!::Left4Bots.Settings.kirin_rare_weapon_lock)
		return;
	foreach (bot in GetBots())
	{
		local weapon = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_PRIMARY);
		if (!IsTierThreeWeapon(weapon))
			continue;
		local id = ::Left4Utils.GetWeaponId(weapon);
		bot.GetScriptScope().UseWeapons[0] <- id;
	}
}

::KirinL4B2.ThinkCombat <- function (now)
{
	if ((now - LastCombat) < 0.55)
		return;
	LastCombat = now;
	TankTick(now);
	RockGuardTick(now);
	DistributeSpecialTargets(now);
	WeaponRangeTick(now);
	PredictiveDodgeTick(now);
	WitchStealthTick(now);
	ApplyRareWeaponLocks();
}
