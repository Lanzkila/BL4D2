// Kirin L4B2 extension - symbol-free chat commands and adapters.

// Senarai arahan khas Kirin L4B2 yang didaftarkan sebagai Cmd_* dan CmdHelp_*.
// Parser chat juga menggunakan senarai ini untuk mengenali arahan Kirin.
// Tambah arahan baharu di sini supaya ia boleh didaftarkan dan diterima oleh parser.
::KirinL4B2.CommandNames =
[
	"khelp", // Papar bantuan dan format penggunaan command.
	"kstatus", // Papar status AI, bot, role dan mode aktif.
	"kdebug", // Papar maklumat debug dan keadaan dalaman bot.
	"kset", // Ubah nilai setting Kirin (admin).
	"kget", // Semak nilai sesuatu setting.
	"kfind", // Cari nama setting mengikut kata kunci.
	"kreload", // Muat semula setting dan map profile (admin).
	"kreset", // Pulihkan satu atau semua setting ke default (admin).
	"rescue", // Arah rescue coordinator membantu survivor paling utama.
	"role", // Tetapkan role bot: medic, assault, support atau scavenger.
	"formation", // Pilih mode formasi pergerakan pasukan.
	"focus", // Paksa bot fokus menyerang sasaran yang dipandang atau ancaman terdekat.
	"tankmode", // Pilih taktik bot ketika menghadapi Tank.
	"share", // Minta bot berkongsi item dengan survivor yang menjadi penerima.
	"firesafe", // Hidup atau matikan keselamatan friendly-fire dan bahan letupan.
	"fetch", // Arah bot mengambil item yang dipandang dan menghantarnya kepada survivor.
	"regroup", // Kumpulkan bot semula mengikut formasi di lokasi pemain.
	"cover", // Arah bot melindungi survivor dan membantu menghadapi ancaman berdekatan.
	"retreat", // Arah bot berundur ke lokasi lebih selamat daripada ancaman.
	// "squad", // Shortcut for role auto + kstatus.
	"objective", // Masukkan interaksi butang, pintu atau objektif ke dalam queue.
	"aggression", // Pilih tahap atau mode agresif bot.
	"escort", // Tetapkan bot mengiringi dan mengikuti survivor sasaran.
	// "rockguard", // RockGuardTick already runs automatically.
	"witchmode", // Pilih cara bot mengendalikan Witch.
	"combatmode", // Pilih gaya pertempuran bot.
	"guard", // Tetapkan bot sebagai bodyguard berterusan untuk survivor sasaran.
	// "support", // Same behavior as cover.
	"throwmode", // Kawal mode penggunaan molotov, pipebomb dan bile jar.
	"ammo", // Hidup atau matikan sistem tempahan peluru.
	"weaponlock", // Kunci senjata bot supaya tidak ditukar; boleh pilih senjata Tier 3.
	"t3mode", // Pilih cara bot menggunakan atau menyimpan senjata Tier 3.
	"defib", // Arah bot yang membawa defibrillator menuju mayat survivor.
	// "carriercover", // Same behavior as guard.
	"doorguard", // Arah bot menjaga pintu yang dipandang atau pintu terdekat.
	"interactmode", // Pilih cara AI mengurus interaksi dengan objek dan objektif map.
	"unstuck", // Pulihkan bot tersekat menggunakan safe-warp ke lokasi selamat.
	"route", // Rakam, edit, simpan, muat dan jalankan laluan bot.
	"holdpos", // Suruh bot bertahan di kedudukan semasa dalam radius ditetapkan.
	"guardpoint", // Tetapkan lokasi untuk bot kawal dan pertahankan.
	"kfollow", // Tetapkan bot mengikuti pemain survivor yang dipilih.
	"fallback", // Arah bot kembali ke lokasi selamat terakhir atau lokasi pemain.
	"emergency", // Batalkan tugasan bot dan buat regroup kecemasan.
	"aipause", // Pause AI bot yang dipilih dan hentikan tindakan automatiknya.
	"airesume", // Sambung semula AI bot yang telah dipause.
	"finalemode", // Pilih mode tingkah laku bot semasa finale.
	"ping", // Hantar ping ancaman, item atau lokasi kepada bot.
	"orders", // Papar arahan semasa dan queue setiap bot.
	"priority", // Naikkan, turunkan atau tetapkan priority arahan semasa.
	"skiporder", // Batalkan arahan semasa supaya bot beralih ke arahan seterusnya.
	"leader", // Tetapkan atau buang human leader untuk formasi pasukan.
	"leash", // Semak atau ubah jarak maksimum bot daripada kumpulan/leader.
	"nogo", // Tambah, lihat, buang atau kosongkan zon yang perlu dielakkan bot.
	"singlefile", // Aktifkan pergerakan satu barisan secara automatik di laluan sempit.
	"kpreset" // Gunakan preset konfigurasi safe, balanced, strong atau performance.
];

// Senarai arahan native Left4Bots yang dipintas dan diproses melalui handler Kirin.
// Ini membolehkan arahan mengikut bot sasaran, termasuk bot yang sedang ditonton spectator.
// Arahan give/swap kekal native kerana ia memerlukan penerima manusia yang masih hidup.
::KirinL4B2.EnhancedNativeCommands <- [
	"cancel", // Batalkan arahan semasa, queue atau tugasan tertentu bot.
	"carry", // Suruh bot mengambil dan memegang item carriable yang dipandang.
	"come", // Panggil bot ke lokasi semasa pemain.
	"deploy", // Ambil dan pasang ammo upgrade pack atau gunakan pack yang dibawa.
	"destroy", // Suruh bot menembak gascan pada barricade yang dipandang.
	"follow", // Suruh bot mengikuti pemain atau survivor sasaran.
	"goto", // Suruh bot bergerak ke pemain atau lokasi sasaran.
	"heal", // Suruh bot merawat dirinya atau survivor yang dipilih.
	"hurry", // Hentikan tindakan dan arahan AI sementara mengikut tempoh hurry.
	"lead", // Suruh bot memimpin pasukan mengikut aliran laluan map.
	"lock", // Kunci sasaran tembakan bot kepada sasaran yang ditembak pemain.
	"move", // Alias cancel all; batalkan semua arahan dan tugasan bot.
	"scavenge", // Suruh bot mengambil gascan atau cola untuk objektif scavenge aktif.
	"tempheal", // Suruh bot menggunakan pain pills atau adrenaline.
	"throw", // Suruh bot membaling throwable ke lokasi yang dipandang.
	"use", // Suruh bot mengambil item atau mengaktifkan objek yang dipandang.
	"usereset", // Kosongkan senjata paksa supaya bot kembali ikut weapon preference.
	"wait", // Suruh bot berhenti dan bertahan di lokasi semasa atau lokasi pilihan.
	"warp", // Teleport bot ke pemain, lokasi pandangan atau move position.
	"witch" // Suruh bot menyerang Witch yang dipandang.
];

// Whitelist arahan global yang tidak memerlukan sasaran bot tertentu.
// ExecuteCommand menggunakannya supaya arahan seperti kstatus, kset dan formation
// tetap boleh berjalan walaupun nama sumber bot tidak dapat dipadankan.
::KirinL4B2.GlobalCommandNames <- [
	"khelp", // Papar bantuan dan format penggunaan command.
	"kstatus", // Papar status AI, bot, role dan mode aktif.
	"kset", // Ubah nilai setting Kirin (admin).
	"kget", // Semak nilai sesuatu setting.
	"kfind", // Cari nama setting mengikut kata kunci.
	"kreload", // Muat semula setting dan map profile (admin).
	"kreset", // Pulihkan satu atau semua setting ke default (admin).
	"formation", // Pilih mode formasi pergerakan pasukan.
	"tankmode", // Pilih taktik bot ketika menghadapi Tank.
	"firesafe", // Hidup atau matikan keselamatan friendly-fire dan bahan letupan.
	"aggression", // Pilih tahap atau mode agresif bot.
	"witchmode", // Pilih cara bot mengendalikan Witch.
	"combatmode", // Pilih gaya pertempuran bot.
	"throwmode", // Kawal mode penggunaan molotov, pipebomb dan bile jar.
	"ammo", // Hidup atau matikan sistem tempahan peluru.
	"t3mode", // Pilih cara bot menggunakan atau menyimpan senjata Tier 3.
	"interactmode", // Pilih cara AI mengurus interaksi dengan objek dan objektif map.
	"finalemode", // Pilih mode tingkah laku bot semasa finale.
	"leader", // Tetapkan atau buang human leader untuk formasi pasukan.
	"leash", // Semak atau ubah jarak maksimum bot daripada kumpulan/leader.
	"nogo", // Tambah, lihat, buang atau kosongkan zon yang perlu dielakkan bot.
	"singlefile", // Aktifkan pergerakan satu barisan secara automatik di laluan sempit.
	"kpreset" // Gunakan preset konfigurasi safe, balanced, strong atau performance.
];

::KirinL4B2.GetLookTable <- function (player)
{
	if (!IsValid(player))
		return null;
	local anchor = GetCommandAnchor(player);
	return anchor ? ::Left4Utils.GetLookingTargetEx(anchor, TRACE_MASK_NPC_SOLID) : null;
}

::KirinL4B2.GetLookEntity <- function (player)
{
	local trace = GetLookTable(player);
	if (trace && ("ent" in trace) && IsValid(trace.ent))
		return trace.ent;
	return null;
}

::KirinL4B2.GetLookPosition <- function (player)
{
	local trace = GetLookTable(player);
	if (trace && ("pos" in trace))
		return trace.pos;
	return null;
}

::KirinL4B2.IsPositionSafeForTeam <- function (position, radius = null)
{
	if (!position)
		return false;
	if (radius == null)
		radius = ::Left4Bots.Settings.kirin_throw_safe_radius;
	foreach (survivor in GetAllSurvivors())
	{
		if ((survivor.GetOrigin() - position).Length() < radius)
			return false;
	}
	return true;
}

::KirinL4B2.FormationPosition <- function (player, index, count, mode)
{
	local anchor = GetCommandAnchor(player);
	if (!anchor)
		return null;
	local spacing = 170.0;
	if (mode == "tight") spacing = 90.0;
	else if (mode == "spread") spacing = 260.0;
	local forward = anchor.EyeAngles().Forward();
	forward.z = 0;
	forward.Norm();
	local left = Vector(-forward.y, forward.x, 0);
	local row = (index / 4).tointeger() + 1;
	local column = index % 4;
	local lateral = (column - 1.5) * spacing;
	local desired = anchor.GetOrigin() - (forward * spacing * row) + (left * lateral);
	local safe = SnapToSafeGround(desired);
	return safe ? safe : anchor.GetOrigin();
}

::KirinL4B2.CommandRegroup <- function (player, bots)
{
	if (!::Left4Bots.Settings.kirin_formation_system)
	{
		Feedback(player, "Formation system dimatikan.", true);
		return;
	}
	local mode = ::Left4Bots.Settings.kirin_formation_mode;
	if (mode == "auto") mode = bots.len() > 8 ? "spread" : "normal";
	for (local i = 0; i < bots.len(); i++)
	{
		local destination = FormationPosition(player, i, bots.len(), mode);
		if (destination)
			::Left4Bots.BotOrderAdd(bots[i], "goto", player, null, destination);
	}
	Feedback(player, "Regroup " + bots.len() + " bot, formasi " + mode + ".");
}

::KirinL4B2.CommandFocus <- function (player, bots)
{
	local anchor = GetCommandAnchor(player);
	local target = GetLookEntity(player);
	if (!target && anchor)
		target = NearestThreat(anchor.GetOrigin(), 1400, anchor);
	if (!target)
	{
		Feedback(player, "Tiada sasaran yang sah.", true);
		return;
	}
	local count = 0;
	foreach (bot in bots)
	{
		if (FocusThreat(bot, target, 2.0))
			count++;
	}
	Feedback(player, count + " bot fokus sasaran.");
}

::KirinL4B2.CommandCover <- function (player, bots, persistent = false)
{
	local anchor = GetCommandAnchor(player);
	if (!anchor)
	{
		Feedback(player, "Tiada survivor hidup untuk dijadikan anchor.", true);
		return;
	}
	local threat = NearestThreat(anchor.GetOrigin(), ::Left4Bots.Settings.kirin_cover_range, null);
	local count = 0;
	foreach (bot in bots)
	{
		if (bot == anchor)
			continue;
		local state = GetBotState(bot);
		state.guardTarget = persistent ? anchor : null;
		if (threat && FocusThreat(bot, threat, 1.2))
			count++;
		else if ((bot.GetOrigin() - anchor.GetOrigin()).Length() > ::Left4Bots.Settings.kirin_bodyguard_range)
		{
			::Left4Bots.BotOrderAdd(bot, "follow", player, anchor);
			count++;
		}
	}
	Feedback(player, (persistent ? "Guard" : "Cover") + " aktif pada " + count + " bot.");
}

::KirinL4B2.CommandRetreat <- function (player, bots)
{
	local anchor = GetCommandAnchor(player);
	local danger = GetLookEntity(player);
	if (!danger)
		danger = GetActiveTank();
	if (!danger && anchor)
		danger = NearestThreat(anchor.GetOrigin(), 1000, anchor);
	if (!danger)
	{
		Feedback(player, "Tiada ancaman untuk retreat.", true);
		return;
	}
	foreach (bot in bots)
	{
		local safe = FindTankEscape(bot, danger, 300);
		if (safe)
			::Left4Bots.BotHighPriorityMove(bot, safe);
		else
			::Left4Utils.BotCmdRetreat(bot, danger);
	}
	Feedback(player, "Retreat diarahkan kepada " + bots.len() + " bot.");
}

::KirinL4B2.CommandEscort <- function (player, bots)
{
	local anchor = GetCommandAnchor(player);
	if (!anchor)
	{
		Feedback(player, "Tiada survivor hidup untuk dijadikan sasaran escort.", true);
		return;
	}
	local count = 0;
	foreach (bot in bots)
	{
		if (bot == anchor)
			continue;
		GetBotState(bot).escortTarget = anchor;
		::Left4Bots.BotOrderAdd(bot, "follow", player, anchor);
		count++;
	}
	Feedback(player, "Escort aktif pada " + count + " bot.");
}

::KirinL4B2.CommandShare <- function (player, bots)
{
	local receiver = GetCommandAnchor(player);
	if (!receiver)
	{
		Feedback(player, "Tiada survivor hidup untuk menerima item.", true);
		return;
	}
	local slots = [INV_SLOT_PILLS, INV_SLOT_THROW, INV_SLOT_MEDKIT];
	foreach (slot in slots)
	{
		if (::Left4Utils.GetInventoryItemInSlot(receiver, slot))
			continue;
		foreach (bot in bots)
		{
			if (bot != receiver && ::Left4Utils.GetInventoryItemInSlot(bot, slot) && ::Left4Bots.GiveInventoryItem(bot, receiver, slot))
			{
				Feedback(player, "Item sedang diberi oleh " + bot.GetPlayerName() + ".");
				return;
			}
		}
	}
	Feedback(player, "Tiada item sesuai untuk dikongsi.", true);
}

// Resolves one of the six slot-5 carriables from the player's aim vector.
// This deliberately does not trace against the world, so walls/doors do not
// hide a glowing item from command selection. Actual movement and pickup
// still use the normal L4B2 navigation and collision rules.
::KirinL4B2.FindCarriableOnAimRay <- function (player, maxDistance = 4096.0)
{
	local anchor = GetCommandAnchor(player);
	if (!IsAliveSurvivor(anchor))
		return null;

	local eye = anchor.EyePosition();
	local forward = anchor.EyeAngles().Forward();
	if (forward.Norm() <= 0.0)
		return null;

	local weaponIds = [
		::Left4Utils.WeaponId.weapon_gascan,
		::Left4Utils.WeaponId.weapon_cola_bottles,
		::Left4Utils.WeaponId.weapon_gnome,
		::Left4Utils.WeaponId.weapon_propanetank,
		::Left4Utils.WeaponId.weapon_oxygentank,
		::Left4Utils.WeaponId.weapon_fireworkcrate
	];

	local best = null;
	local bestAimError = 1000000.0;
	local bestAlong = maxDistance + 1.0;

	foreach (weaponId in weaponIds)
	{
		local model = ::Left4Utils.GetCarriableModelById(weaponId);
		if (!model)
			continue;

		local item = null;
		while (item = Entities.FindByModel(item, model))
		{
			if (!IsValid(item) || !::Left4Bots.IsValidUseItem(item))
				continue;

			local classname = item.GetClassname();
			if (classname.find("_spawn") != null)
				continue;
			if (::Left4Utils.GetWeaponSlotById(::Left4Utils.GetWeaponId(item)) != 5)
				continue;

			local delta = item.GetCenter() - eye;
			local along = delta.x * forward.x + delta.y * forward.y + delta.z * forward.z;
			if (along <= 0.0 || along > maxDistance)
				continue;

			local distanceSquared = delta.x * delta.x + delta.y * delta.y + delta.z * delta.z;
			local lateralSquared = distanceSquared - (along * along);
			if (lateralSquared < 0.0)
				lateralSquared = 0.0;

			// Slightly widen the aim corridor at long range, with a hard cap
			// to avoid selecting unrelated items in a dense area.
			local maxOffset = 64.0 + (along * 0.012);
			if (maxOffset > 112.0)
				maxOffset = 112.0;
			if (lateralSquared > (maxOffset * maxOffset))
				continue;

			// Compare angular alignment first, then choose the nearer item
			// when two candidates sit practically on the same aim line.
			local aimError = lateralSquared / (along * along);
			if (best == null || aimError < bestAimError ||
				(aimError == bestAimError && along < bestAlong))
			{
				best = item;
				bestAimError = aimError;
				bestAlong = along;
			}
		}
	}

	return best;
}
// Finds the next map-required scavenge item without changing L4B2's native
// Cmd_scavenge or its automatic Scavenge task. The candidate list and
// validity/reservation rules are supplied by the original L4B2 helpers.
::KirinL4B2.FindScavengeOrderItem <- function (origin)
{
	if (!origin)
		return null;

	if (!IsValid(::Left4Bots.ScavengeUseTarget) || !::Left4Bots.ScavengeUseTargetPos)
	{
		if (!::Left4Bots.SetScavengeUseTarget())
			return null;
	}

	local items = ::Left4Bots.GetAvailableScavengeItems();
	if (!items || items.len() == 0)
		return null;

	local useFlowDistance = ::Left4Bots.Settings.scavenge_items_flow_distance != 0;
	local fromPourTarget = ::Left4Bots.Settings.scavenge_items_from_pourtarget != 0;
	local farthestFirst = ::Left4Bots.Settings.scavenge_items_farthest_first != 0;
	local measureOrigin = fromPourTarget ? ::Left4Bots.ScavengeUseTargetPos : origin;
	local originFlow = useFlowDistance ? GetFlowDistanceForPosition(measureOrigin) : 0.0;
	local bestItem = null;
	local bestScore = farthestFirst ? -1.0 : 999999999.0;
	local bestEntityIndex = 2147483647;

	foreach (id, entry in items)
	{
		if (!entry || !("ent" in entry) || !IsValid(entry.ent))
			continue;

		local item = entry.ent;
		local score = useFlowDistance
			? abs(entry.flow - originFlow)
			: (item.GetOrigin() - measureOrigin).Length();
		local entityIndex = item.GetEntityIndex();

		local better = farthestFirst ? (score > bestScore) : (score < bestScore);
		local tied = abs(score - bestScore) <= 0.01;
		if (bestItem == null || better || (tied && entityIndex < bestEntityIndex))
		{
			bestItem = item;
			bestScore = score;
			bestEntityIndex = entityIndex;
		}
	}

	return bestItem;
}

// Kirin manual scavenge order: choose a map-valid gascan/cola globally,
// then assign exactly one bot as the stock L4B2 command does.
// 'start'/'stop' are passed through unchanged to preserve native semantics.
::KirinL4B2.CommandScavenge <- function (player, actor, allBots, targetBot, param)
{
	if (param)
	{
		::Left4Bots.Cmd_scavenge(actor, allBots, targetBot, param);
		return;
	}

	local anchor = GetCommandAnchor(player);
	if (!IsAliveSurvivor(anchor))
	{
		Feedback(player, "Tiada survivor hidup untuk dijadikan rujukan scavenge.", true);
		return;
	}

	local searchOrigin = IsAliveSurvivor(targetBot) ? targetBot.GetOrigin() : anchor.GetOrigin();
	local item = FindScavengeOrderItem(searchOrigin);
	if (!IsValid(item))
	{
		if (!IsValid(::Left4Bots.ScavengeUseTarget) || !::Left4Bots.ScavengeUseTargetPos)
			Feedback(player, "Objektif scavenge gascan/cola tidak dijumpai pada map ini.", true);
		else
			Feedback(player, "Tiada gascan/cola yang masih boleh diambil untuk objektif ini.", true);
		return;
	}

	if (!IsAliveSurvivor(targetBot) || allBots)
		targetBot = ::Left4Bots.GetFirstAvailableBotForOrder("scavenge", null, item.GetCenter());

	if (!IsAliveSurvivor(targetBot))
	{
		Feedback(player, "Tiada bot tersedia untuk tugasan scavenge.", true);
		return;
	}

	local orderResult = ::Left4Bots.BotOrderAdd(targetBot, "scavenge", actor, item);
	if (orderResult >= 0)
	{
		local itemName = ::Left4Bots.ScavengeUseType == SCAV_TYPE_COLA ? "cola bottles" : "gascan";
		Feedback(player, targetBot.GetPlayerName() + " sedang mencari dan mengambil " + itemName + ".");
	}
	else
		Feedback(player, "Tugasan scavenge tidak dapat dimasukkan ke queue bot.", true);
}
::KirinL4B2.CommandFetch <- function (player, bots)
{
	local receiver = GetCommandAnchor(player);
	if (!receiver)
	{
		Feedback(player, "Tiada survivor hidup untuk menerima item.", true);
		return;
	}
	local item = GetLookEntity(player);
	local itemClass = IsValid(item) ? item.GetClassname() : "";
	local slot = IsValid(item) ? ::Left4Utils.GetWeaponSlotById(::Left4Utils.GetWeaponId(item)) : -1;

	// A visible weapon remains the native fetch target. When the trace is
	// blocked (or points at a non-fetchable prop), try the same through-wall
	// aim resolver used by the native L4B2 carry command.
	if (!IsValid(item) || (itemClass.find("weapon_") == null && slot != 5))
	{
		local aimedCarry = FindCarriableOnAimRay(player);
		if (IsValid(aimedCarry))
		{
			item = aimedCarry;
			itemClass = item.GetClassname();
			slot = ::Left4Utils.GetWeaponSlotById(::Left4Utils.GetWeaponId(item));
		}
	}

	if (!IsValid(item) || (itemClass.find("weapon_") == null && slot != 5))
	{
		Feedback(player, "Pandang item yang mahu diambil.", true);
		return;
	}
	local bot = bots.len() > 0 ? bots[0] : null;
	if (!bot)
	{
		Feedback(player, "Tiada bot tersedia.", true);
		return;
	}
	local weaponId = ::Left4Utils.GetWeaponId(item);
	slot = ::Left4Utils.GetWeaponSlotById(weaponId);
	local order = slot == 5 ? "carry" : "use";
	if (::Left4Bots.BotOrderAdd(bot, order, player, item) >= 0)
	{
		local state = GetBotState(bot);
		state.fetchTarget = item;
		state.fetchReceiver = receiver;
		state.fetchWeaponId = weaponId;
		state.fetchSlot = slot;
		Feedback(player, bot.GetPlayerName() + " akan ambil dan hantar item.");
	}
	else
		Feedback(player, "Item itu tidak dapat dijadikan tugasan fetch.", true);
}
::KirinL4B2.CommandObjective <- function (player, bots)
{
	if (!::Left4Bots.Settings.kirin_objective_helper)
	{
		Feedback(player, "Objective helper dimatikan.", true);
		return;
	}
	local entity = GetLookEntity(player);
	if (!entity)
	{
		Feedback(player, "Pandang butang, pintu atau objektif map.", true);
		return;
	}
	local bot = bots.len() > 0 ? bots[0] : NearestMovableBot(entity.GetOrigin());
	if (!bot || !QueueInteraction(player, bot, entity))
	{
		Feedback(player, "Objektif tidak dapat dimasukkan ke queue.", true);
		return;
	}
	Feedback(player, "Objektif dimasukkan ke interaction queue untuk " + bot.GetPlayerName() + ".");
}

::KirinL4B2.CommandWeaponLock <- function (player, bots, args)
{
	local mode = args.len() > 0 ? args[0].tolower() : "on";
	if (!::Left4Bots.Settings.kirin_personal_weapon_lock && mode != "off")
	{
		Feedback(player, "Personal weapon lock dimatikan.", true);
		return;
	}
	foreach (bot in bots)
	{
		local scope = bot.GetScriptScope();
		local id = bot.GetPlayerUserId();
		if (mode == "off")
		{
			scope.UseWeapons.clear();
			if (id in WeaponLocks) delete WeaponLocks[id];
			continue;
		}
		local weapon = bot.GetActiveWeapon();
		if (mode == "rare")
			weapon = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_PRIMARY);
		if (!IsValid(weapon) || (mode == "rare" && !IsTierThreeWeapon(weapon)))
			continue;
		local weaponId = ::Left4Utils.GetWeaponId(weapon);
		local slot = ::Left4Utils.GetWeaponSlotById(weaponId);
		if (slot >= 0 && slot <= 4)
		{
			scope.UseWeapons[slot] <- weaponId;
			WeaponLocks[id] <- { slot = slot, weapon = weaponId };
		}
	}
	Feedback(player, "Weapon lock " + mode + " untuk " + bots.len() + " bot.");
}

::KirinL4B2.CommandDoorGuard <- function (player, bots, args)
{
	local mode = args.len() > 0 ? args[0].tolower() : "on";
	if (mode == "off")
	{
		foreach (bot in bots)
		{
			local state = GetBotState(bot);
			state.guardDoor = null;
			local scope = bot.GetScriptScope();
			scope.DoorEnt = null;
			scope.DoorAct = AI_DOOR_ACTION.None;
		}
		Feedback(player, "Door guard dimatikan.");
		return;
	}
	local door = GetLookEntity(player);
	if (!door || door.GetClassname().find("door") == null)
	{
		local origin = GetCommandOrigin(player);
		door = origin ? FindNearestDoor(origin) : null;
	}
	if (!door)
	{
		Feedback(player, "Tiada pintu berdekatan.", true);
		return;
	}
	local bot = bots.len() > 0 ? bots[0] : NearestMovableBot(door.GetOrigin());
	if (bot)
	{
		GetBotState(bot).guardDoor = door;
		if ((bot.GetOrigin() - door.GetOrigin()).Length() > 180)
			::Left4Bots.BotOrderAdd(bot, "goto", player, null, door.GetOrigin());
		Feedback(player, bot.GetPlayerName() + " menjaga pintu itu.");
	}
	else
		Feedback(player, "Tiada bot sesuai untuk door guard.", true);
}

::KirinL4B2.CommandDefib <- function (player, bots)
{
	if (!::Left4Bots.Settings.kirin_defib_chain)
	{
		Feedback(player, "Defib chain dimatikan.", true);
		return;
	}
	local corpse = null;
	foreach (character, dead in ::Left4Bots.Deads)
	{
		if (("dmodel" in dead) && IsValid(dead.dmodel))
		{
			corpse = dead.dmodel;
			break;
		}
	}
	if (!corpse)
	{
		Feedback(player, "Tiada sasaran defib tersedia.", true);
		return;
	}
	foreach (bot in bots)
	{
		local item = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_MEDKIT);
		if (item && item.GetClassname() == "weapon_defibrillator")
		{
			::Left4Bots.BotHighPriorityMove(bot, corpse.GetOrigin());
			Feedback(player, bot.GetPlayerName() + " diarahkan ke sasaran defib.");
			return;
		}
	}
	Feedback(player, "Bot dipilih tidak membawa defibrillator.", true);
}

::KirinL4B2.CommandUnstuck <- function (player, bots)
{
	local fixed = 0;
	foreach (bot in bots)
	{
		local fallback = GetCommandOrigin(player);
		if (!fallback)
			continue;
		local state = GetBotState(bot);
		local desired = state.lastSafeTime > 0 ? state.lastSafeOrigin : fallback;
		if (SafeWarp(bot, desired, fallback))
			fixed++;
	}
	Feedback(player, "Safe unstuck selesai untuk " + fixed + " bot.", fixed == 0);
}

::KirinL4B2.CommandRoute <- function (player, bots, args)
{
	local action = args.len() > 0 ? args[0].tolower() : "status";
	switch (action)
	{
		case "record":
			RouteRecording = true;
			RouteOwner = player.GetPlayerUserId();
			RouteMarkers.clear();
			Feedback(player, "Route recorder bermula. Guna: bots route mark");
			break;
		case "mark":
			if (!RouteRecording)
			{
				RouteRecording = true;
				RouteOwner = player.GetPlayerUserId();
			}
			Feedback(player, AddRouteMarker(player) ? "Marker #" + RouteMarkers.len() + " ditambah." : "Marker tidak selamat.", RouteMarkers.len() == 0);
			break;
		case "undo":
			if (RouteMarkers.len() > 0) RouteMarkers.remove(RouteMarkers.len() - 1);
			Feedback(player, "Marker tinggal: " + RouteMarkers.len());
			break;
		case "save":
			if (!IsAdmin(player)) { Feedback(player, "Admin sahaja boleh simpan route.", true); break; }
			Feedback(player, SaveRoute() ? "Route disimpan: " + RouteFileName() : "Route kosong; tiada fail disimpan.", RouteMarkers.len() == 0);
			break;
		case "load":
			Feedback(player, LoadRoute() ? "Route dimuat: " + RouteMarkers.len() + " marker." : "Fail route tidak ditemui.", RouteMarkers.len() == 0);
			break;
		case "play":
			Feedback(player, PlayRoute(player, bots) ? "Route diberi kepada " + bots.len() + " bot." : "Route belum ada.", RouteMarkers.len() == 0);
			break;
		case "mode":
			if (args.len() < 2)
				Feedback(player, "Route mode=" + ::Left4Bots.Settings.kirin_route_mode + ". Guna once, loop atau patrol.");
			else
				SetMode(player, "kirin_route_mode", "route", [args[1]]);
			break;
		case "stop":
			RouteRecording = false;
			RouteOwner = 0;
			RouteBots.clear();
			Feedback(player, "Route recorder dihentikan.");
			break;
		case "clear":
			if (!IsAdmin(player)) { Feedback(player, "Admin sahaja boleh clear route.", true); break; }
			RouteMarkers.clear();
			RouteBots.clear();
			Feedback(player, "Marker dalam memori dibersihkan.");
			break;
		default:
			Feedback(player, "Route: " + RouteMarkers.len() + " marker, recording=" + RouteRecording + ", mode=" + ::Left4Bots.Settings.kirin_route_mode + ".");
	}
}

::KirinL4B2.PersistSetting <- function (key)
{
	PersistSettings([key]);
}

::KirinL4B2.PersistSettings <- function (keys)
{
	::KirinL4B2SettingsTmp <- {};
	::Left4Utils.LoadSettingsFromFileNew("left4bots2/cfg/settings.txt", "::KirinL4B2SettingsTmp.", ::Left4Bots.Logger, true);
	foreach (key in keys)
		::KirinL4B2SettingsTmp[key] <- ::Left4Bots.Settings[key];
	::Left4Utils.SaveSettingsToFileNew("left4bots2/cfg/settings.txt", ::KirinL4B2SettingsTmp, ::Left4Bots.Logger);
	delete ::KirinL4B2SettingsTmp;
}

::KirinL4B2.ApplyThrowableMode <- function ()
{
	if (!ThrowBase)
	{
		ThrowBase =
		{
			molotov = ::Left4Bots.Settings.throw_molotov
			pipebomb = ::Left4Bots.Settings.throw_pipebomb
			vomitjar = ::Left4Bots.Settings.throw_vomitjar
		};
	}
	if (!::Left4Bots.Settings.kirin_throwable_coordinator)
	{
		::Left4Bots.Settings.throw_molotov = ThrowBase.molotov;
		::Left4Bots.Settings.throw_pipebomb = ThrowBase.pipebomb;
		::Left4Bots.Settings.throw_vomitjar = ThrowBase.vomitjar;
		return;
	}
	local mode = ::Left4Bots.Settings.kirin_throw_mode;
	if (mode == "hold")
	{
		::Left4Bots.Settings.throw_molotov = 0;
		::Left4Bots.Settings.throw_pipebomb = 0;
		::Left4Bots.Settings.throw_vomitjar = 0;
	}
	else if (mode == "normal" || mode == "free")
	{
		::Left4Bots.Settings.throw_molotov = 1;
		::Left4Bots.Settings.throw_pipebomb = 1;
		::Left4Bots.Settings.throw_vomitjar = 1;
	}
	else
	{
		::Left4Bots.Settings.throw_molotov = ThrowBase.molotov;
		::Left4Bots.Settings.throw_pipebomb = ThrowBase.pipebomb;
		::Left4Bots.Settings.throw_vomitjar = ThrowBase.vomitjar;
	}
}

::KirinL4B2.NormalizeSettingName <- function (key)
{
	key = key.tolower();
	if (key.find("kirin_") != 0)
		key = "kirin_" + key;
	return key;
}

::KirinL4B2.ParseSettingValue <- function (key, raw)
{
	local sample = ::KirinL4B2Defaults[key];
	local valueType = typeof sample;
	if (valueType == "integer")
	{
		local lowered = raw.tolower();
		if (lowered == "on" || lowered == "true" || lowered == "yes") return 1;
		if (lowered == "off" || lowered == "false" || lowered == "no") return 0;
		return raw.tointeger();
	}
	if (valueType == "float")
		return raw.tofloat();
	return raw.tolower();
}

::KirinL4B2.CommandSet <- function (player, args)
{
	if (!IsAdmin(player))
	{
		Feedback(player, "Admin sahaja boleh guna kset.", true);
		return;
	}
	if (args.len() < 2)
	{
		Feedback(player, "Format: bots kset <setting> <value>", true);
		return;
	}
	local key = NormalizeSettingName(args[0]);
	if (!(key in ::KirinL4B2Defaults))
	{
		Feedback(player, "Setting tidak ditemui: " + key, true);
		return;
	}
	try
	{
		local value = ParseSettingValue(key, JoinArgs(args, 1));
		local modeSettings =
		{
			kirin_formation_mode = "formation"
			kirin_aggression_mode = "aggression"
			kirin_tank_mode = "tank"
			kirin_witch_mode = "witch"
			kirin_combat_mode = "combat"
			kirin_throw_mode = "throwable"
			kirin_t3_mode = "t3"
			kirin_interact_mode = "interaction"
			kirin_finale_mode = "finale"
			kirin_route_mode = "route"
		};
		if ((key in modeSettings) && !ModeAllowed(modeSettings[key], value))
		{
			Feedback(player, "Mode tidak sah untuk " + key + ": " + value, true);
			return;
		}
		if (key == "kirin_think_interval")
		{
			if (value < 0.10) value = 0.10;
			else if (value > 2.0) value = 2.0;
		}
		else if (key == "kirin_max_managed_bots")
		{
			if (value < 1) value = 1;
			else if (value > 32) value = 32;
		}
		else if (key == "kirin_rescue_max_bots" || key == "kirin_scheduler_busy_bots")
			value = Clamp(value, 1, 32);
		else if (key == "kirin_nogo_max_zones")
			value = Clamp(value, 1, 128);
		else if (key == "kirin_duplicate_item_max")
			value = Clamp(value, 1, 8);
		else if (key == "kirin_team_min_medkits" || key == "kirin_team_min_defibs")
			value = Clamp(value, 0, 16);
		else if (key == "kirin_scheduler_busy_multiplier")
			value = Clamp(value, 1.0, 5.0);
		else if (key == "kirin_watchdog_fail_limit")
			value = Clamp(value, 1, 20);
		else if (key == "kirin_watchdog_backoff_seconds")
			value = Clamp(value, 1.0, 120.0);
		else if (key == "kirin_campaign_stuck_timeout")
			value = Clamp(value, 15, 600);
		else if (key == "kirin_command_cooldown_seconds")
			value = Clamp(value, 0.0, 5.0);
		else if (key == "kirin_leash_distance")
			value = Clamp(value, 200, 5000);
		else if (key == "kirin_rock_dodge_radius")
			value = Clamp(value, 64, 1000);
		else if (key == "kirin_si_callout_cooldown")
			value = Clamp(value, 0.5, 60.0);
		else if (key == "kirin_tank_ring_min")
			value = Clamp(value, 100, ::Left4Bots.Settings.kirin_tank_ring_max);
		else if (key == "kirin_tank_ring_max")
			value = Clamp(value, ::Left4Bots.Settings.kirin_tank_ring_min, 3000);
		::Left4Bots.Settings[key] = value;
		PersistSetting(key);
		if (key == "kirin_enable" || key == "kirin_think_interval")
			Start();
		else if (key == "kirin_throwable_coordinator" || key == "kirin_throw_mode")
			ApplyThrowableMode();
		Feedback(player, key + " = " + value);
	}
	catch (exception)
	{
		Feedback(player, "Nilai tidak sah untuk " + key + ".", true);
	}
}

::KirinL4B2.CommandGet <- function (player, args)
{
	if (args.len() < 1)
	{
		Feedback(player, "Format: bots kget <setting>", true);
		return;
	}
	local key = NormalizeSettingName(args[0]);
	if (key in ::Left4Bots.Settings)
		Feedback(player, key + " = " + ::Left4Bots.Settings[key]);
	else
		Feedback(player, "Setting tidak ditemui: " + key, true);
}

::KirinL4B2.CommandFind <- function (player, args)
{
	if (args.len() < 1)
	{
		Feedback(player, "Format: bots kfind <perkataan>", true);
		return;
	}
	local term = args[0].tolower();
	local line = "";
	local count = 0;
	foreach (key, value in ::KirinL4B2Defaults)
	{
		if (key.find(term) == null)
			continue;
		if (line.len() + key.len() > 150)
		{
			Feedback(player, line);
			line = "";
		}
		line += (line == "" ? "" : ", ") + key;
		count++;
	}
	if (line != "") Feedback(player, line);
	if (count == 0) Feedback(player, "Tiada setting sepadan.", true);
}

::KirinL4B2.CommandReset <- function (player, args)
{
	if (!IsAdmin(player))
	{
		Feedback(player, "Admin sahaja boleh guna kreset.", true);
		return;
	}
	local target = args.len() > 0 ? args[0].tolower() : "all";
	if (target == "all")
	{
		foreach (key, value in ::KirinL4B2Defaults)
			::Left4Bots.Settings[key] = value;
		::KirinL4B2SettingsTmp <- {};
		::Left4Utils.LoadSettingsFromFileNew("left4bots2/cfg/settings.txt", "::KirinL4B2SettingsTmp.", ::Left4Bots.Logger, true);
		foreach (key, value in ::KirinL4B2Defaults) ::KirinL4B2SettingsTmp[key] <- value;
		::Left4Utils.SaveSettingsToFileNew("left4bots2/cfg/settings.txt", ::KirinL4B2SettingsTmp, ::Left4Bots.Logger);
		delete ::KirinL4B2SettingsTmp;
		Start();
		Feedback(player, "Semua Kirin setting dikembalikan ke default.");
		return;
	}
	local key = NormalizeSettingName(target);
	if (!(key in ::KirinL4B2Defaults))
	{
		Feedback(player, "Setting tidak ditemui: " + key, true);
		return;
	}
	::Left4Bots.Settings[key] = ::KirinL4B2Defaults[key];
	PersistSetting(key);
	if (key == "kirin_enable" || key == "kirin_think_interval")
		Start();
	else if (key == "kirin_throwable_coordinator" || key == "kirin_throw_mode")
		ApplyThrowableMode();
	Feedback(player, key + " dikembalikan ke default.");
}

::KirinL4B2.PrintHelp <- function (player, topic = null)
{
	if (topic)
	{
		local details =
		{
			kset = "bots kset <setting> <value> (admin)",
			role = "bot role auto|medic|assault|support|scavenger",
			formation = "bots formation auto|tight|normal|spread",
			tankmode = "bots tankmode auto|kite|hold|focus",
			throwmode = "bots throwmode auto|hold|safe|normal|free",
			weaponlock = "bot weaponlock on|off|rare",
			route = "bots route record|mark|undo|status|save|load|play|mode once|loop|patrol|stop|clear",
			doorguard = "bot doorguard on|off",
			objective = "bot objective (pandang butang/pintu/objektif)",
			fetch = "bot fetch (pandang item)",
			holdpos = "bot/bots/nama holdpos [radius|off]",
			guardpoint = "bot/bots/nama guardpoint [off] (pandang lokasi)",
			kfollow = "bot/bots/nama kfollow <me|nama pemain|off>",
			ping = "bot/bots/nama ping auto|enemy|item|location|clear",
			orders = "bot/bots/nama orders",
			priority = "bot/bots/nama priority [0-9|up|down]",
			nogo = "bots nogo add [radius]|list|remove <nombor>|clear",
			kpreset = "bots kpreset safe|balanced|strong|performance (admin)"
		};
		if (topic in details) Feedback(player, details[topic]);
		else Feedback(player, "Command: bot/bots/nama " + topic + " [parameter]");
		return;
	}
	// Disabled duplicate commands retained as comments: support, carriercover, squad, rockguard.
	// Original khelp entries kept here as comments so the old command list is not lost:
	// Squad: rescue role formation regroup cover guard escort squad focus retreat
	// Combat: tankmode rockguard witchmode combatmode aggression support firesafe throwmode
	// Item/Map: share fetch ammo weaponlock t3mode defib carriercover objective doorguard interactmode unstuck route
	Feedback(player, "Sistem: khelp kstatus kdebug kget kfind | Admin: kset kreload kreset kpreset");
	Feedback(player, "Squad: rescue role formation regroup cover guard escort focus retreat");
	Feedback(player, "Combat: tankmode witchmode combatmode aggression firesafe throwmode");
	Feedback(player, "Item/Map: share fetch ammo weaponlock t3mode defib objective doorguard interactmode unstuck route");
	Feedback(player, "Taktik: holdpos guardpoint kfollow fallback emergency aipause airesume finalemode");
	Feedback(player, "Operasi: ping orders priority skiporder leader leash nogo singlefile kpreset");
}

::KirinL4B2.PrintStatus <- function (player)
{
	local roles = { medic = 0, assault = 0, support = 0, scavenger = 0 };
	foreach (bot in GetBots())
	{
		local role = GetRole(bot);
		if (role in roles) roles[role]++;
	}
	Feedback(player, "v" + Version + " | enable=" + ::Left4Bots.Settings.kirin_enable + " | bots=" + GetBots().len() + " | humans=" + GetHumans().len());
	Feedback(player, "Control=" + ControlMode + " | command-driven=" + ::Left4Bots.Settings.kirin_command_driven + " | native automation=" + ::Left4Bots.Settings.automation);
	Feedback(player, "Role M/A/S/C=" + roles.medic + "/" + roles.assault + "/" + roles.support + "/" + roles.scavenger + " | task=" + LastStatus);
	Feedback(player, "Mode formation=" + ::Left4Bots.Settings.kirin_formation_mode + ", tank=" + ::Left4Bots.Settings.kirin_tank_mode + ", combat=" + ::Left4Bots.Settings.kirin_combat_mode + ", t3=" + ::Left4Bots.Settings.kirin_t3_mode);
}

::KirinL4B2.ExecuteCommand <- function (player, source, command, args)
{
	local bots = ResolveBots(player, source);
	if (source != "bots" && bots.len() == 0 && GlobalCommandNames.find(command) == null)
	{
		Feedback(player, "Bot source tidak ditemui: " + source, true);
		return true;
	}
	return ExecuteResolved(player, bots, command, args, source);
}

::KirinL4B2.ExecuteResolved <- function (player, bots, command, args, source = "bots")
{
	command = command.tolower();
	local passiveCommands = ["khelp", "kstatus", "kdebug", "kget", "kfind", "orders"];
	if (bots.len() > 0 && passiveCommands.find(command) == null)
		MarkManualCommand(bots, 4.0);
	switch (command)
	{
		case "khelp": PrintHelp(player, args.len() > 0 ? args[0].tolower() : null); break;
		case "kstatus": PrintStatus(player); break;
		case "kdebug":
			if (!::Left4Bots.Settings.kirin_status_debug) { Feedback(player, "Status/debug reporting dimatikan.", true); break; }
			if (args.len() > 0 && IsAdmin(player)) { ::Left4Bots.Settings.kirin_debug = (args[0].tolower() == "on" || args[0] == "1").tointeger(); PersistSetting("kirin_debug"); }
			foreach (bot in bots) { local state = GetBotState(bot); Feedback(player, bot.GetPlayerName() + ": role=" + state.role + ", stuck=" + state.stuckStage + ", rescue=" + state.lastRescue); }
			break;
		case "kset": CommandSet(player, args); break;
		case "kget": CommandGet(player, args); break;
		case "kfind": CommandFind(player, args); break;
		case "kreload":
			if (!IsAdmin(player)) Feedback(player, "Admin sahaja boleh reload.", true);
			else { ::Left4Utils.LoadSettingsFromFileNew("left4bots2/cfg/settings.txt", "Left4Bots.Settings.", ::Left4Bots.Logger); MapProfileLoaded = ""; if (::Left4Bots.Settings.kirin_map_profiles) LoadMapProfile(true); Start(); Feedback(player, "Kirin setting dan profile map dimuat semula."); }
			break;
		case "kreset": CommandReset(player, args); break;
		case "rescue":
		{
			local victim = FindPriorityVictim();
			Feedback(player, victim && RescueVictim(victim, Time()) ? "Rescue coordinator diarahkan kepada " + victim.GetPlayerName() + "." : "Tiada mangsa yang perlu dibantu.", !victim);
			break;
		}
		case "role":
		{
			local role = args.len() > 0 ? args[0].tolower() : "auto";
			local allowed = ["auto", "medic", "assault", "support", "scavenger"];
			if (allowed.find(role) == null) { Feedback(player, "Role tidak sah.", true); break; }
			foreach (bot in bots) { local id = bot.GetPlayerUserId(); if (role == "auto") { if (id in RoleOverride) delete RoleOverride[id]; } else RoleOverride[id] <- role; }
			AssignAutomaticRoles(); Feedback(player, "Role " + role + " ditetapkan untuk " + bots.len() + " bot.");
			break;
		}
		case "formation": SetMode(player, "kirin_formation_mode", "formation", args); break;
		case "focus": CommandFocus(player, bots); break;
		case "tankmode": SetMode(player, "kirin_tank_mode", "tank", args); break;
		case "share": CommandShare(player, bots); break;
		case "firesafe":
		{
			if (args.len() > 0) { local on = args[0].tolower() != "off" && args[0] != "0"; ::Left4Bots.Settings.kirin_friendly_fire_safety = on.tointeger(); ::Left4Bots.Settings.kirin_explosive_safety = on.tointeger(); ::Left4Bots.Settings.kirin_safe_molotov = on.tointeger(); PersistSettings(["kirin_friendly_fire_safety", "kirin_explosive_safety", "kirin_safe_molotov"]); }
			Feedback(player, "Fire safety=" + ::Left4Bots.Settings.kirin_friendly_fire_safety); break;
		}
		case "fetch": CommandFetch(player, bots); break;
		case "regroup": CommandRegroup(player, bots); break;
		case "cover": CommandCover(player, bots, false); break;
		case "retreat": CommandRetreat(player, bots); break;
		// case "squad": AssignAutomaticRoles(); PrintStatus(player); break; // Shortcut of role auto + kstatus.
		case "objective": CommandObjective(player, bots); break;
		case "aggression": SetMode(player, "kirin_aggression_mode", "aggression", args); break;
		case "escort": CommandEscort(player, bots); break;
		// case "rockguard": RockGuardTick(Time()); Feedback(player, "Rock guard diperiksa."); break; // Automatic RockGuardTick remains active.
		case "witchmode": SetMode(player, "kirin_witch_mode", "witch", args); break;
		case "combatmode": SetMode(player, "kirin_combat_mode", "combat", args); break;
		case "guard": CommandCover(player, bots, true); break;
		// case "support": CommandCover(player, bots, false); break; // Alias of cover.
		case "throwmode":
			if (!::Left4Bots.Settings.kirin_throwable_coordinator) { Feedback(player, "Throwable coordinator dimatikan.", true); break; }
			SetMode(player, "kirin_throw_mode", "throwable", args);
			ApplyThrowableMode();
			break;
		case "ammo":
			if (args.len() > 0) { ::Left4Bots.Settings.kirin_ammo_reservation = (args[0].tolower() != "off" && args[0] != "0").tointeger(); PersistSetting("kirin_ammo_reservation"); }
			Feedback(player, "Ammo reservation=" + ::Left4Bots.Settings.kirin_ammo_reservation); break;
		case "weaponlock": CommandWeaponLock(player, bots, args); break;
		case "t3mode": SetMode(player, "kirin_t3_mode", "t3", args); break;
		case "defib": CommandDefib(player, bots); break;
		// case "carriercover": CommandCover(player, bots, true); break; // Alias of guard.
		case "doorguard": CommandDoorGuard(player, bots, args); break;
		case "interactmode": SetMode(player, "kirin_interact_mode", "interaction", args); break;
		case "unstuck": CommandUnstuck(player, bots); break;
		case "route": CommandRoute(player, bots, args); break;
		case "holdpos": CommandHoldPosition(player, bots, args); break;
		case "guardpoint": CommandGuardPoint(player, bots, args); break;
		case "kfollow": CommandFollowHuman(player, bots, args); break;
		case "fallback": CommandFallback(player, bots); break;
		case "emergency": CommandEmergency(player, bots); break;
		case "aipause": CommandAIPause(player, bots, true); break;
		case "airesume": CommandAIPause(player, bots, false); break;
		case "finalemode": SetMode(player, "kirin_finale_mode", "finale", args); break;
		case "ping": CommandPing(player, bots, args); break;
		case "orders": CommandOrders(player, bots); break;
		case "priority": CommandPriority(player, bots, args); break;
		case "skiporder": CommandSkipOrder(player, bots); break;
		case "leader": CommandLeader(player, args); break;
		case "leash": CommandLeash(player, args); break;
		case "nogo": CommandNoGo(player, args); break;
		case "singlefile": CommandSingleFile(player, args); break;
		case "kpreset": CommandPreset(player, args); break;
		default: return false;
	}
	return true;
}

::KirinL4B2.HandleEnhancedNative <- function (player, source, command, args)
{
	local bots = ResolveBots(player, source);
	local allBots = source == "bots";
	local targetBot = (!allBots && bots.len() > 0) ? bots[0] : null;
	local param = args.len() > 0 ? args[0] : null;
	local anchor = GetCommandAnchor(player);
	local origin = GetCommandOrigin(player);
	MarkManualCommand(bots, 4.0);

	if (command == "cancel")
	{
		::Left4Bots.Cmd_cancel(player, allBots, targetBot, param);
		CancelKirinTasks(bots);
		return true;
	}
	if (command == "warp" && ::Left4Bots.Settings.kirin_safe_warp)
	{
		if (!origin)
		{
			Feedback(player, "Tiada survivor hidup untuk dijadikan lokasi warp.", true);
			return true;
		}
		local desired = IsAliveSurvivor(player) && player.IsHangingFromLedge() ? NetProps.GetPropVector(player, "m_hangStandPos") : origin;
		local warpMode = param ? param.tolower() : "here";
		if (warpMode == "there") desired = GetLookPosition(player);
		else if (warpMode != "here" && warpMode != "move")
		{
			Feedback(player, "Warp mode tidak sah. Guna here, there atau move.", true);
			return true;
		}
		local success = 0;
		foreach (bot in bots)
		{
			local botDesired = desired;
			if (warpMode == "move") botDesired = bot.GetScriptScope().MovePos;
			if (botDesired && SafeWarp(bot, botDesired, origin)) success++;
		}
		Feedback(player, "Safe warp: " + success + "/" + bots.len() + " bot.", success == 0);
		return true;
	}
	if ((command == "throw" || command == "deploy") && ::Left4Bots.Settings.kirin_explosive_safety)
	{
		local position = command == "throw" ? GetLookPosition(player) : origin;
		if (!position)
		{
			Feedback(player, "Tiada lokasi arahan yang sah.", true);
			return true;
		}
		if ((command == "throw" && ::Left4Bots.Settings.kirin_safe_molotov && !IsPositionSafeForTeam(position)) || (command == "deploy" && ::Left4Bots.Settings.kirin_safe_deploy && NearestThreat(position, 260, null)))
		{
			Feedback(player, "Arahan dibatalkan: lokasi belum selamat.", true);
			return true;
		}
	}
	if (command == "use" && ::Left4Bots.Settings.kirin_interaction_queue && ::Left4Bots.Settings.kirin_interact_mode == "queue")
	{
		local entity = GetLookEntity(player);
		if (entity)
		{
			local classname = entity.GetClassname();
			if (classname.find("button") != null || classname.find("trigger_finale") != null || classname.find("door") != null)
			{
				CommandObjective(player, bots);
				return true;
			}
		}
	}

	if (command == "scavenge")
	{
		local scavengeActor = (!IsAliveSurvivor(player) && anchor) ? anchor : player;
		CommandScavenge(player, scavengeActor, allBots, targetBot, param);
		return true;
	}
	// Alive humans remain the order owner. A dead spectator uses the observed
	// survivor as the viewpoint/position while the selected targetBot remains
	// unchanged.
	local actor = (!IsAliveSurvivor(player) && anchor) ? anchor : player;
	::Left4Bots["Cmd_" + command](actor, allBots, targetBot, param);
	return true;
}

::KirinL4B2.HandlePlayerSay <- function (params)
{
	if (!("userid" in params) || !("text" in params))
		return false;
	local player = g_MapScript.GetPlayerFromUserID(params.userid);
	if (!IsValid(player) || IsPlayerABot(player) || ::Left4Users.GetOnlineUserLevel(player.GetPlayerUserId()) < ::Left4Bots.Settings.userlevel_orders)
		return false;
	local raw = split(params.text, " ");
	local tokens = [];
	foreach (token in raw)
	{
		token = strip(token);
		if (token != "") tokens.append(token);
	}
	if (tokens.len() < 2)
		return false;
	local source = tokens[0].tolower();
	if (source != "bot" && source != "bots" && ::Left4Bots.GetBotByName(source) == null)
		return false;
	local command = tokens[1].tolower();
	if (CommandNames.find(command) == null && EnhancedNativeCommands.find(command) == null)
		return false;
	local args = [];
	for (local i = 2; i < tokens.len(); i++) args.append(tokens[i]);
	if (AdminCommandNames.find(command) != null && !IsAdmin(player))
	{
		Feedback(player, "Admin sahaja boleh guna " + command + ".", true);
		return true;
	}
	if (::Left4Bots.Settings.kirin_command_cooldown)
	{
		local userId = player.GetPlayerUserId();
		local now = Time();
		if (userId in CommandTimes && (now - CommandTimes[userId]) < ::Left4Bots.Settings.kirin_command_cooldown_seconds)
			return true;
		CommandTimes[userId] <- now;
	}
	if (EnhancedNativeCommands.find(command) != null)
		return HandleEnhancedNative(player, source, command, args);
	return ExecuteCommand(player, source, command, args);
}

::KirinL4B2.MakeCommandAdapter <- function (command)
{
	return function (player, allBots = false, targetBot = null, param = null)
	{
		local bots = [];
		if (allBots) bots = ::KirinL4B2.GetBots();
		else if (targetBot) bots.append(targetBot);
		else
		{
			local selected = ::KirinL4B2.FindBotBySource(player, "bot");
			if (selected) bots.append(selected);
		}
		local args = [];
		if (param && param != "")
		{
			local pieces = split(param, "=");
			foreach (piece in pieces) if (strip(piece) != "") args.append(strip(piece));
		}
		return ::KirinL4B2.ExecuteResolved(player, bots, command, args, allBots ? "bots" : "bot");
	}
}

::KirinL4B2.MakeHelpAdapter <- function (command)
{
	return function ()
	{
		return PRINTCOLOR_NORMAL + "<" + PRINTCOLOR_CYAN + "botsource" + PRINTCOLOR_NORMAL + "> " + PRINTCOLOR_GREEN + command + PRINTCOLOR_NORMAL + " [parameter]\nKirin AI command. Type 'bots khelp " + command + "' in chat.";
	}
}

::KirinL4B2.RegisterCommands <- function ()
{
	foreach (command in CommandNames)
	{
		local admin = AdminCommandNames.find(command) != null;
		local list = admin ? ::Left4Bots.AdminCommands : ::Left4Bots.UserCommands;
		if (list.find(command) == null) list.append(command);
		::Left4Bots["Cmd_" + command] <- MakeCommandAdapter(command);
		::Left4Bots["CmdHelp_" + command] <- MakeHelpAdapter(command);
	}

	OriginalPlayerSay = ::Left4Bots.Events.OnGameEvent_player_say.bindenv(::Left4Bots.Events);
	::Left4Bots.Events.OnGameEvent_player_say <- function (params)
	{
		if (::KirinL4B2.HandlePlayerSay(params))
			return;
		::KirinL4B2.OriginalPlayerSay(params);
	}

	::HooksHub.SetAllowTakeDamage("KirinL4B2", AllowTakeDamage.bindenv(this));
}
