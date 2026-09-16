// Kirin L4B2 extension - field operations and recovery features (76-100).

::KirinL4B2.CommandPing <- function (player, bots, args)
{
	if (!::Left4Bots.Settings.kirin_ping_system)
	{
		Feedback(player, "Ping system dimatikan.", true);
		return;
	}
	local requested = args.len() > 0 ? args[0].tolower() : "auto";
	if (requested == "clear")
	{
		Pings.clear();
		Feedback(player, "Semua ping dibersihkan.");
		return;
	}
	local entity = GetLookEntity(player);
	local position = GetLookPosition(player);
	if (!position && entity)
		position = entity.GetOrigin();
	if (!position)
	{
		Feedback(player, "Tiada sasaran ping.", true);
		return;
	}
	local kind = requested;
	if (kind == "auto")
	{
		kind = "location";
		if (IsValid(entity))
		{
			local classname = entity.GetClassname();
			if ((entity.IsPlayer() && !entity.IsSurvivor()) || classname == "infected" || classname == "witch") kind = "enemy";
			else if (classname.find("weapon_") != null || classname.find("prop_physics") != null) kind = "item";
		}
	}
	if (kind != "enemy" && kind != "item" && kind != "location")
	{
		Feedback(player, "Jenis ping: auto, enemy, item, location atau clear.", true);
		return;
	}
	Pings.append({ kind = kind, entity = entity, pos = position, by = player.GetPlayerUserId(), until = Time() + 12.0 });
	local affected = 0;
	if (kind == "enemy" && IsValid(entity))
	{
		foreach (bot in bots) if (FocusThreat(bot, entity, 1.2)) affected++;
	}
	else if (kind == "item" && IsValid(entity))
	{
		local bot = bots.len() > 0 ? bots[0] : null;
		if (bot && ::Left4Bots.BotOrderAdd(bot, "use", player, entity) >= 0)
		{
			PickupClaims[EntityKey(entity)] <- { bot = bot.GetPlayerUserId(), until = Time() + ::Left4Bots.Settings.kirin_pickup_claim_seconds };
			affected = 1;
		}
	}
	else
	{
		local safe = SnapToSafeGround(position);
		if (safe)
		{
			foreach (bot in bots)
			{
				::Left4Bots.BotOrderAdd(bot, "goto", player, null, safe);
				affected++;
			}
		}
	}
	Feedback(player, "Ping " + kind + " diterima oleh " + affected + " bot.", affected == 0);
}

::KirinL4B2.CommandOrders <- function (player, bots)
{
	if (!::Left4Bots.Settings.kirin_order_inspector)
	{
		Feedback(player, "Order inspector dimatikan.", true);
		return;
	}
	foreach (bot in bots)
	{
		local scope = bot.GetScriptScope();
		local current = scope.CurrentOrder ? scope.CurrentOrder.OrderType + "(P" + scope.CurrentOrder.Priority + ")" : "none";
		local queued = "";
		for (local i = 0; i < scope.Orders.len() && i < 8; i++)
			queued += (queued == "" ? "" : ",") + scope.Orders[i].OrderType;
		if (queued == "") queued = "none";
		Feedback(player, bot.GetPlayerName() + ": current=" + current + " | queue=" + queued + (scope.Orders.len() > 8 ? "..." : ""));
	}
}

::KirinL4B2.CommandPriority <- function (player, bots, args)
{
	if (!::Left4Bots.Settings.kirin_order_priority)
	{
		Feedback(player, "Order priority control dimatikan.", true);
		return;
	}
	local changed = 0;
	foreach (bot in bots)
	{
		local order = bot.GetScriptScope().CurrentOrder;
		if (!order)
			continue;
		local value = order.Priority + 1;
		if (args.len() > 0)
		{
			local raw = args[0].tolower();
			if (raw == "up") value = order.Priority + 1;
			else if (raw == "down") value = order.Priority - 1;
			else
			{
				try { value = raw.tointeger(); }
				catch (exception) { continue; }
			}
		}
		order.Priority = Clamp(value, 0, 9);
		changed++;
	}
	Feedback(player, "Priority diubah untuk " + changed + " order.", changed == 0);
}

::KirinL4B2.CommandSkipOrder <- function (player, bots)
{
	if (!::Left4Bots.Settings.kirin_order_skip)
	{
		Feedback(player, "Order skip control dimatikan.", true);
		return;
	}
	local changed = 0;
	foreach (bot in bots)
	{
		local scope = bot.GetScriptScope();
		if (scope.CurrentOrder)
		{
			scope.BotCancelCurrentOrder();
			changed++;
		}
	}
	Feedback(player, "Current order dilangkau untuk " + changed + " bot.", changed == 0);
}

::KirinL4B2.CommandLeader <- function (player, args)
{
	if (!::Left4Bots.Settings.kirin_human_leader)
	{
		Feedback(player, "Human leader system dimatikan.", true);
		return;
	}
	if (args.len() > 0 && args[0].tolower() == "off")
	{
		Leader = null;
		Feedback(player, "Leader manual dibuang; sistem kembali auto.");
		return;
	}
	local target = FindSurvivorByName(player, args.len() > 0 ? JoinArgs(args) : "me");
	if (!target || IsPlayerABot(target))
	{
		Feedback(player, "Leader mesti pemain manusia yang hidup.", true);
		return;
	}
	Leader = target;
	Feedback(player, target.GetPlayerName() + " menjadi leader formasi.");
}

::KirinL4B2.CommandLeash <- function (player, args)
{
	if (!::Left4Bots.Settings.kirin_leash_system)
	{
		Feedback(player, "Leash system dimatikan.", true);
		return;
	}
	if (args.len() == 0)
	{
		Feedback(player, "Leash distance=" + ::Left4Bots.Settings.kirin_leash_distance);
		return;
	}
	try
	{
		::Left4Bots.Settings.kirin_leash_distance = Clamp(args[0].tofloat(), 200.0, 5000.0);
		PersistSetting("kirin_leash_distance");
		Feedback(player, "Leash distance=" + ::Left4Bots.Settings.kirin_leash_distance);
	}
	catch (exception) { Feedback(player, "Jarak leash tidak sah.", true); }
}

::KirinL4B2.CommandNoGo <- function (player, args)
{
	if (!::Left4Bots.Settings.kirin_nogo_system)
	{
		Feedback(player, "No-go system dimatikan.", true);
		return;
	}
	local action = args.len() > 0 ? args[0].tolower() : "list";
	if (action == "add")
	{
		if (NoGoZones.len() >= ::Left4Bots.Settings.kirin_nogo_max_zones)
		{
			Feedback(player, "Had no-go zone sudah penuh.", true);
			return;
		}
		local position = GetLookPosition(player);
		if (!position) position = GetCommandOrigin(player);
		position = SnapToSafeGround(position);
		if (!position)
		{
			Feedback(player, "Lokasi no-go tidak selamat.", true);
			return;
		}
		local radius = ::Left4Bots.Settings.kirin_nogo_radius.tofloat();
		if (args.len() > 1)
		{
			try { radius = Clamp(args[1].tofloat(), 80.0, 1200.0); }
			catch (exception) { Feedback(player, "Radius no-go tidak sah.", true); return; }
		}
		NoGoZones.append({ pos = position, radius = radius, owner = player.GetPlayerUserId() });
		Feedback(player, "No-go #" + NoGoZones.len() + " ditambah, radius " + radius + ".");
		return;
	}
	if (action == "remove")
	{
		if (args.len() < 2) { Feedback(player, "Format: bots nogo remove <nombor>", true); return; }
		local index = -1;
		try { index = args[1].tointeger() - 1; } catch (exception) { index = -1; }
		if (index < 0 || index >= NoGoZones.len()) { Feedback(player, "Nombor no-go tidak sah.", true); return; }
		NoGoZones.remove(index);
		Feedback(player, "No-go zone dibuang.");
		return;
	}
	if (action == "clear")
	{
		NoGoZones.clear();
		Feedback(player, "Semua no-go zone dibersihkan.");
		return;
	}
	if (NoGoZones.len() == 0)
	{
		Feedback(player, "Tiada no-go zone.");
		return;
	}
	for (local i = 0; i < NoGoZones.len(); i++)
		Feedback(player, "#" + (i + 1) + " radius=" + NoGoZones[i].radius + " pos=" + NoGoZones[i].pos);
}

::KirinL4B2.CommandSingleFile <- function (player, args)
{
	local enabled = ::Left4Bots.Settings.kirin_singlefile;
	if (args.len() > 0)
	{
		local raw = args[0].tolower();
		enabled = raw != "off" && raw != "0";
		::Left4Bots.Settings.kirin_singlefile = enabled.tointeger();
		PersistSetting("kirin_singlefile");
	}
	Feedback(player, "Single-file=" + ::Left4Bots.Settings.kirin_singlefile + " (aktif automatik di laluan sempit).");
}

::KirinL4B2.CommandPreset <- function (player, args)
{
	if (!::Left4Bots.Settings.kirin_presets)
	{
		Feedback(player, "Preset system dimatikan.", true);
		return;
	}
	if (args.len() == 0)
	{
		Feedback(player, "Preset: safe, balanced, strong, performance.");
		return;
	}
	local name = args[0].tolower();
	local values = {};
	if (name == "balanced")
	{
		foreach (key, value in ::KirinL4B2Defaults) values[key] <- value;
	}
	else if (name == "safe")
	{
		values = {
			kirin_combat_mode = "safe", kirin_aggression_mode = "safe", kirin_formation_mode = "spread",
			kirin_tank_mode = "kite", kirin_throw_mode = "safe", kirin_friendly_fire_safety = 1,
			kirin_explosive_safety = 1, kirin_line_of_fire_safety = 1, kirin_prop_hazard_safety = 1,
			kirin_boomer_spacing = 1, kirin_acid_memory = 1, kirin_t3_mode = "conserve"
		};
	}
	else if (name == "strong")
	{
		values = {
			kirin_combat_mode = "aggressive", kirin_aggression_mode = "strong", kirin_formation_mode = "normal",
			kirin_tank_mode = "focus", kirin_throw_mode = "normal", kirin_t3_mode = "free",
			kirin_think_interval = 0.20, kirin_target_distribution = 1, kirin_human_fire_support = 1
		};
	}
	else if (name == "performance")
	{
		values = {
			kirin_think_interval = 0.40, kirin_adaptive_scheduler = 1, kirin_scheduler_busy_bots = 4,
			kirin_scheduler_busy_multiplier = 2.0, kirin_role_weapon_preference = 0, kirin_prop_hazard_safety = 0,
			kirin_duplicate_item_limit = 0, kirin_route_fork_cohesion = 0, kirin_si_callouts = 0
		};
	}
	else
	{
		Feedback(player, "Preset tidak sah: " + name, true);
		return;
	}
	local keys = [];
	foreach (key, value in values)
	{
		::Left4Bots.Settings[key] = value;
		keys.append(key);
	}
	PersistSettings(keys);
	ApplyThrowableMode();
	Start();
	Feedback(player, "Preset " + name + " diterapkan (" + keys.len() + " setting).");
}

::KirinL4B2.NoGoTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_nogo_system || NoGoZones.len() == 0)
		return;
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (!IsMovableBot(bot) || (now - state.lastMove) < 0.9)
			continue;
		foreach (zone in NoGoZones)
		{
			local away = bot.GetOrigin() - zone.pos;
			away.z = 0;
			local distance = away.Length();
			if (distance >= zone.radius)
				continue;
			if (distance < 1) away = bot.GetAngles().Forward();
			away.Norm();
			local safe = SnapToSafeGround(bot.GetOrigin() + away * (zone.radius - distance + 130));
			if (safe)
			{
				::Left4Bots.BotHighPriorityMove(bot, safe);
				state.lastMove = now;
				LastStatus = "avoid no-go";
			}
			break;
		}
	}
}

::KirinL4B2.LadderQueueTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_ladder_queue)
	{
		foreach (bot in GetBots())
		{
			local state = GetBotState(bot);
			if (state.ladderWaiting)
			{
				state.ladderWaiting = false;
				if (!state.aiPaused && !state.scavengePaused && !state.elevatorPaused && !state.saferoomPaused) bot.GetScriptScope().BotUnPause();
			}
		}
		return;
	}
	local ladderBot = null;
	foreach (bot in GetBots())
	{
		if (NetProps.GetPropInt(bot, "movetype") == MOVETYPE_LADDER)
		{
			ladderBot = bot;
			break;
		}
	}
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		local onLadder = NetProps.GetPropInt(bot, "movetype") == MOVETYPE_LADDER;
		local shouldWait = ladderBot && bot != ladderBot && !onLadder && (bot.GetOrigin() - ladderBot.GetOrigin()).Length() < ::Left4Bots.Settings.kirin_ladder_spacing;
		if (shouldWait && !state.ladderWaiting && !state.aiPaused)
		{
			bot.GetScriptScope().BotPause(true);
			state.ladderWaiting = true;
		}
		else if (!shouldWait && state.ladderWaiting)
		{
			state.ladderWaiting = false;
			if (!state.aiPaused && !state.scavengePaused && !state.elevatorPaused && !state.saferoomPaused)
				bot.GetScriptScope().BotUnPause();
		}
	}
}

::KirinL4B2.SingleFileTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_singlefile)
		return;
	local leader = GetLeader();
	if (!leader || leader.IsInCombat())
		return;
	local area = leader.GetLastKnownArea();
	if (!area || !area.IsValid() || (area.GetSizeX() > 260 && area.GetSizeY() > 260))
		return;
	local forward = leader.EyeAngles().Forward();
	forward.z = 0;
	forward.Norm();
	local bots = GetBots();
	for (local i = 0; i < bots.len(); i++)
	{
		local bot = bots[i];
		local state = GetBotState(bot);
		if (!IsMovableBot(bot) || state.holdPos || state.guardPoint || state.followTarget || (now - state.lastMove) < 1.2)
			continue;
		local wanted = SnapToSafeGround(leader.GetOrigin() - forward * (::Left4Bots.Settings.kirin_singlefile_spacing * (i + 1)));
		if (wanted && (bot.GetOrigin() - wanted).Length() > 180)
		{
			::Left4Bots.BotHighPriorityMove(bot, wanted);
			state.lastMove = now;
		}
	}
}

::KirinL4B2.ElevatorExitTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_elevator_exit_spacing)
		return;
	local bots = GetBots();
	for (local i = 0; i < bots.len(); i++)
	{
		local bot = bots[i];
		local state = GetBotState(bot);
		local ground = null;
		try { ground = NetProps.GetPropEntity(bot, "m_hGroundEntity"); }
		catch (exception) { ground = null; }
		local onElevator = IsValid(ground) && ground.GetClassname() == "func_elevator";
		if (state.wasOnElevator && !onElevator && IsMovableBot(bot) && (now - state.lastMove) >= 0.7)
		{
			local forward = bot.GetAngles().Forward();
			forward.z = 0;
			forward.Norm();
			local side = Vector(-forward.y, forward.x, 0);
			local sign = (i % 2 == 0) ? 1 : -1;
			local row = (i / 2).tointeger() + 1;
			local wanted = SnapToSafeGround(bot.GetOrigin() + forward * 90 + side * (::Left4Bots.Settings.kirin_elevator_exit_spacing_units * sign * row));
			if (wanted)
			{
				::Left4Bots.BotHighPriorityMove(bot, wanted);
				state.lastMove = now;
			}
		}
		state.wasOnElevator = onElevator;
	}
}

::KirinL4B2.TransitionRegroupTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_transition_regroup)
		return;
	local leader = GetLeader();
	if (!leader)
		return;
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (state.lastTransitionTime == 0.0)
		{
			state.lastTransitionOrigin = bot.GetOrigin();
			state.lastTransitionTime = now;
			continue;
		}
		local jump = (bot.GetOrigin() - state.lastTransitionOrigin).Length();
		state.lastTransitionOrigin = bot.GetOrigin();
		state.lastTransitionTime = now;
		if (jump > 700 && (bot.GetOrigin() - leader.GetOrigin()).Length() > ::Left4Bots.Settings.kirin_transition_regroup_distance && IsMovableBot(bot))
			::Left4Bots.BotHighPriorityMove(bot, leader.GetOrigin());
	}
}

::KirinL4B2.CohesionTick <- function (now)
{
	if ((now - LastCohesion) < AdaptiveInterval(1.4))
		return;
	LastCohesion = now;
	local leader = GetLeader();
	if (!leader)
		return;
	foreach (bot in GetBots())
	{
		local state = GetBotState(bot);
		if (!IsMovableBot(bot) || state.holdPos || state.guardPoint || state.aiPaused)
			continue;
		local distance = (bot.GetOrigin() - leader.GetOrigin()).Length();
		local visible = ::Left4Utils.CanTraceTo(bot, leader, ::Left4Bots.Settings.tracemask_others);
		if (visible)
			state.lastLineOfSight = now;
		local forkLost = ::Left4Bots.Settings.kirin_route_fork_cohesion && distance > ::Left4Bots.Settings.kirin_route_fork_distance && !visible;
		local losLost = ::Left4Bots.Settings.kirin_los_cohesion && state.lastLineOfSight > 0 && (now - state.lastLineOfSight) >= ::Left4Bots.Settings.kirin_los_timeout_seconds;
		local leashLost = ::Left4Bots.Settings.kirin_leash_system && distance > ::Left4Bots.Settings.kirin_leash_distance;
		if ((forkLost || losLost || leashLost) && (now - state.lastMove) >= 1.0)
		{
			::Left4Bots.BotHighPriorityMove(bot, leader.GetOrigin());
			state.lastMove = now;
			LastStatus = "restore cohesion";
		}
	}
}

::KirinL4B2.DownedPerimeterTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_downed_perimeter)
		return;
	local victim = null;
	foreach (survivor in GetAllSurvivors())
	{
		if (survivor.IsIncapacitated() || survivor.IsHangingFromLedge())
		{
			victim = survivor;
			break;
		}
	}
	if (!victim)
		return;
	local offsets = [Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0)];
	local index = 0;
	foreach (bot in GetBots())
	{
		local assigned = (victim.GetPlayerUserId() in RescueAssignments) && RescueAssignments[victim.GetPlayerUserId()].bot == bot.GetPlayerUserId();
		if (assigned || !IsMovableBot(bot) || index >= offsets.len())
			continue;
		local threat = NearestThreat(victim.GetOrigin(), ::Left4Bots.Settings.kirin_cover_range, bot);
		if (threat)
			FocusThreat(bot, threat, 0.45);
		else
		{
			local wanted = SnapToSafeGround(victim.GetOrigin() + offsets[index] * ::Left4Bots.Settings.kirin_downed_perimeter_radius);
			local state = GetBotState(bot);
			if (wanted && (bot.GetOrigin() - wanted).Length() > 130 && (now - state.lastMove) >= 1.2)
			{
				::Left4Bots.BotHighPriorityMove(bot, wanted);
				state.lastMove = now;
			}
		}
		index++;
	}
}

::KirinL4B2.LastSurvivorTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_last_survivor_mode)
		return;
	local standing = [];
	foreach (survivor in GetAllSurvivors())
	{
		if (!survivor.IsIncapacitated() && !survivor.IsHangingFromLedge() && !::Left4Utils.IsPlayerHeld(survivor))
			standing.append(survivor);
	}
	if (standing.len() != 1)
		return;
	local last = standing[0];
	local threat = NearestThreat(last.GetOrigin(), 800, last);
	if (threat && IsPlayerABot(last))
	{
		if ((last.GetHealth() + last.GetHealthBuffer()) <= ::Left4Bots.Settings.kirin_last_survivor_health)
		{
			local safe = FindTankEscape(last, threat, 260);
			if (safe) ::Left4Bots.BotHighPriorityMove(last, safe);
		}
		else
			FocusThreat(last, threat, 0.55);
		LastStatus = "last survivor emergency";
	}
}

::KirinL4B2.PickupArbitrationTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_pickup_arbitration)
		return;
	local expired = [];
	foreach (key, claim in PickupClaims)
		if (claim.until < now || !IsAliveSurvivor(g_MapScript.GetPlayerFromUserID(claim.bot))) expired.append(key);
	foreach (key in expired) delete PickupClaims[key];

	foreach (bot in GetBots())
	{
		local scope = bot.GetScriptScope();
		local order = scope.CurrentOrder;
		if (!order || order.From != null || !IsValid(order.DestEnt))
			continue;
		if (order.OrderType != "use" && order.OrderType != "carry" && order.OrderType != "scavenge" && order.OrderType != "deploy")
			continue;
		local key = EntityKey(order.DestEnt);
		if (!(key in PickupClaims))
			PickupClaims[key] <- { bot = bot.GetPlayerUserId(), until = now + ::Left4Bots.Settings.kirin_pickup_claim_seconds };
		else if (PickupClaims[key].bot != bot.GetPlayerUserId())
			scope.BotCancelCurrentOrder();
	}
}

::KirinL4B2.DuplicateItemTick <- function ()
{
	if (!::Left4Bots.Settings.kirin_duplicate_item_limit)
		return;
	local managed = [
		::Left4Utils.WeaponId.weapon_molotov, ::Left4Utils.WeaponId.weapon_pipe_bomb, ::Left4Utils.WeaponId.weapon_vomitjar,
		::Left4Utils.WeaponId.weapon_first_aid_kit, ::Left4Utils.WeaponId.weapon_defibrillator,
		::Left4Utils.WeaponId.weapon_upgradepack_incendiary, ::Left4Utils.WeaponId.weapon_upgradepack_explosive,
		::Left4Utils.WeaponId.weapon_pain_pills, ::Left4Utils.WeaponId.weapon_adrenaline
	];
	local counts = {};
	foreach (weaponId in managed) counts[weaponId] <- 0;
	local slots = [INV_SLOT_THROW, INV_SLOT_MEDKIT, INV_SLOT_PILLS];
	foreach (survivor in GetAllSurvivors())
	{
		foreach (slot in slots)
		{
			local item = ::Left4Utils.GetInventoryItemInSlot(survivor, slot);
			if (!IsValid(item)) continue;
			local weaponId = ::Left4Utils.GetWeaponId(item);
			if (weaponId in counts) counts[weaponId]++;
		}
	}
	foreach (bot in GetBots())
	{
		local searches = bot.GetScriptScope().WeaponsToSearch;
		foreach (weaponId in managed)
		{
			if (counts[weaponId] >= ::Left4Bots.Settings.kirin_duplicate_item_max && (weaponId in searches))
				delete searches[weaponId];
		}
	}
}

::KirinL4B2.WeaponSwitchTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_enemy_weapon_switch && !::Left4Bots.Settings.kirin_low_ammo_secondary)
		return;
	foreach (bot in GetBots())
	{
		if (!IsMovableBot(bot) || (bot.GetPlayerUserId() in WeaponLocks))
			continue;
		local primary = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_PRIMARY);
		local secondary = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_SECONDARY);
		if (!IsValid(primary) || !IsValid(secondary))
			continue;
		local threat = NearestThreat(bot.GetOrigin(), 1000, bot);
		if (::Left4Bots.Settings.kirin_low_ammo_secondary && ::Left4Utils.GetAmmoPercent(primary) <= ::Left4Bots.Settings.kirin_low_ammo_percent && bot.GetActiveWeapon() == primary)
		{
			bot.SwitchToItem(secondary.GetClassname());
			continue;
		}
		if (!::Left4Bots.Settings.kirin_enemy_weapon_switch || !threat)
			continue;
		local distance = (bot.GetOrigin() - threat.GetOrigin()).Length();
		local ztype = threat.GetZombieType();
		if (ztype == Z_TANK || ztype == Z_CHARGER || distance > 430 || (ztype == Z_BOOMER && distance > ::Left4Bots.Settings.kirin_boomer_safe_radius))
		{
			if (::Left4Utils.GetAmmoPercent(primary) > 0) bot.SwitchToItem(primary.GetClassname());
		}
		else if (distance < 180 && ztype != Z_BOOMER)
			bot.SwitchToItem(secondary.GetClassname());
	}
}

::KirinL4B2.SpecialName <- function (ztype)
{
	switch (ztype)
	{
		case Z_SMOKER: return "Smoker";
		case Z_BOOMER: return "Boomer";
		case Z_HUNTER: return "Hunter";
		case Z_SPITTER: return "Spitter";
		case Z_JOCKEY: return "Jockey";
		case Z_CHARGER: return "Charger";
		case Z_TANK: return "Tank";
	}
	return "Special Infected";
}

::KirinL4B2.TrySpecialCallout <- function (now, threat, humans)
{
	if (!IsValid(threat) || threat.IsDead() || threat.IsDying() || threat.IsGhost())
		return;
	local nearby = false;
	foreach (human in humans)
	{
		if ((human.GetOrigin() - threat.GetOrigin()).Length() <= 1100)
		{
			nearby = true;
			break;
		}
	}
	if (!nearby)
		return;
	local key = EntityKey(threat);
	if (key in CalloutTimes && (now - CalloutTimes[key]) < ::Left4Bots.Settings.kirin_si_callout_cooldown)
		return;
	CalloutTimes[key] <- now;
	ClientPrint(null, 3, PRINTCOLOR_GREEN + "[Kirin AI] " + PRINTCOLOR_NORMAL + SpecialName(threat.GetZombieType()) + " dikesan dekat pasukan.");
}

::KirinL4B2.SpecialCalloutTick <- function (now)
{
	if (!::Left4Bots.Settings.kirin_si_callouts || (now - LastCalloutScan) < AdaptiveInterval(1.0))
		return;
	LastCalloutScan = now;
	local expired = [];
	foreach (key, lastCallout in CalloutTimes)
	{
		if ((now - lastCallout) > 60.0)
			expired.append(key);
	}
	foreach (key in expired)
		delete CalloutTimes[key];
	local humans = GetHumans();
	if (humans.len() == 0)
		return;
	foreach (id, threat in ::Left4Bots.Specials)
		TrySpecialCallout(now, threat, humans);
	foreach (id, tank in ::Left4Bots.Tanks)
		TrySpecialCallout(now, tank, humans);
}

::KirinL4B2.MapProfileFileName <- function ()
{
	return "left4bots2/cfg/kirin_profile_" + ::Left4Bots.MapName + ".txt";
}

::KirinL4B2.LoadMapProfile <- function (force = false)
{
	if (!::Left4Bots.Settings.kirin_map_profiles)
		return false;
	if (!force && MapProfileLoaded == ::Left4Bots.MapName)
		return true;
	local fileName = MapProfileFileName();
	local lines = ::Left4Utils.FileToStringList(fileName);
	MapProfileLoaded = ::Left4Bots.MapName;
	if (!lines)
		return false;
	::KirinL4B2ProfileTmp <- {};
	::Left4Utils.LoadSettingsFromFileNew(fileName, "::KirinL4B2ProfileTmp.", ::Left4Bots.Logger, true);
	local changed = 0;
	foreach (key, value in ::KirinL4B2ProfileTmp)
	{
		if (key in ::KirinL4B2Defaults)
		{
			::Left4Bots.Settings[key] = value;
			changed++;
		}
	}
	delete ::KirinL4B2ProfileTmp;
	::Left4Bots.Logger.Info("[Kirin AI] map profile loaded: " + fileName + " (" + changed + " values)");
	return true;
}

::KirinL4B2.ThinkOperations <- function (now)
{
	if ((now - LastOperations) < AdaptiveInterval(0.95))
		return;
	LastOperations = now;
	for (local i = Pings.len() - 1; i >= 0; i--)
		if (Pings[i].until < now) Pings.remove(i);
	NoGoTick(now);
	LadderQueueTick(now);
	SingleFileTick(now);
	ElevatorExitTick(now);
	TransitionRegroupTick(now);
	CohesionTick(now);
	DownedPerimeterTick(now);
	LastSurvivorTick(now);
	WeaponSwitchTick(now);
	SpecialCalloutTick(now);
	if ((now - LastInventoryOps) >= AdaptiveInterval(2.25))
	{
		LastInventoryOps = now;
		PickupArbitrationTick(now);
		DuplicateItemTick();
	}
}
