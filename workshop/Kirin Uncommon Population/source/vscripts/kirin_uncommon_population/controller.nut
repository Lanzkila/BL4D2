// ============================================================================
// Kirin Uncommon Population RareSafe v2.1 CrashSafe
// One global lottery, one scanner, one conversion lock, and a persistent cycle.
// Automatic replacement accepts only exact normal-common source models.
// v2.1 avoids timer replacement races, dead-entity polling, and damage nudges.
// ============================================================================

KirinUncommonController <-
{
    VERSION = "2.1",
    CFG_PATH = "kirin_uncommon_population/settings.cfg",
    STATE_PATH = "kirin_uncommon_population/raresafe_state.txt",
    TIMER_NAME = "kirin_uncommon_raresafe_controller",

    settings =
    {
        auto_population_enabled = 1,
        rare_roll_denominator = 120,
        guarantee_after_eligible = 160,
        fallback_guarantee_seconds = 300.0,
        scan_interval = 1.00,
        settle_time = 1.00,
        global_cooldown = 45.0,
        max_active = 1,
        commands_enabled = 1,
        command_spawn_distance = 160,
        enable_arsonist = 1,
        enable_cultist = 1,
        enable_corpse_eater = 1,
        enable_kamikaze = 1,
        enable_paramedic = 1,
        enable_park_ranger = 1,
        enable_prisoner = 1,
        enable_scientist = 1,
        enable_sewer_worker = 1,
        enable_soldier = 1
    },

    names =
    [
        "arsonist", "cultist", "corpse_eater", "kamikaze", "paramedic",
        "park_ranger", "prisoner", "scientist", "sewer_worker", "soldier"
    ],

    sourceModels =
    {
        arsonist = "models/infected/common_male_dressShirt_jeans.mdl",
        cultist = "models/infected/common_male_formal.mdl",
        corpse_eater = "models/infected/common_male_biker.mdl",
        kamikaze = "models/infected/common_male_tankTop_jeans.mdl",
        paramedic = "models/infected/common_surgeon_male01.mdl",
        park_ranger = "models/infected/common_male_rural01.mdl",
        prisoner = "models/infected/common_male_tshirt_cargos.mdl",
        scientist = "models/infected/common_male_polo_jeans.mdl",
        sewer_worker = "models/infected/common_male_tankTop_overalls.mdl",
        soldier = "models/infected/common_military_male01.mdl"
    },

    customModels =
    {
        arsonist = "models/kirin_uncommon/arsonist/ku_arsonist.mdl",
        cultist = "models/kirin_uncommon/cultist/ku_cultist.mdl",
        corpse_eater = "models/kirin_uncommon/corpse_eater/ku_corpse_eater.mdl",
        kamikaze = "models/kirin_uncommon/kamikaze/ku_kamikaze.mdl",
        paramedic = "models/kirin_uncommon/paramedic/ku_paramedic.mdl",
        park_ranger = "models/kirin_uncommon/park_ranger/ku_park_ranger.mdl",
        prisoner = "models/kirin_uncommon/prisoner/ku_prisoner.mdl",
        scientist = "models/kirin_uncommon/scientist/ku_scientist.mdl",
        sewer_worker = "models/kirin_uncommon/sewer_worker/ku_sewer_worker.mdl",
        soldier = "models/kirin_uncommon/soldier/ku_soldier.mdl"
    },

    healthByKind =
    {
        arsonist = 75,
        cultist = 120,
        corpse_eater = 100,
        kamikaze = 50,
        paramedic = 120,
        park_ranger = 70,
        prisoner = 100,
        scientist = 60,
        sewer_worker = 60,
        soldier = 100
    },

    bitByKind =
    {
        arsonist = 1, cultist = 2, corpse_eater = 4, kamikaze = 8,
        paramedic = 16, park_ranger = 32, prisoner = 64, scientist = 128,
        sewer_worker = 256, soldier = 512
    },

    protectedTokens =
    [
        "riot", "ceda", "hazmat", "clown", "mud", "fallen", "roadcrew",
        "jimmy", "fireman", "police", "security", "worker_male01",
        "models/kirin_uncommon/", "corpseeater", "corpse_eater", "cultist",
        "kamikaze", "paramedic", "park_ranger", "prisoner", "scientist",
        "sewer_worker", "soldier", "arsonist", "rat", "blood_man"
    ],

    regularModelSet = {},
    customModelSet = {},
    bag = [],
    pending = {},
    usedMask = 0,
    pendingId = 0,
    pendingAutomatic = false,
    eligibleSinceSuccess = 0,
    lastSuccessTime = 0.0,
    lastKind = "none",
    timerRunning = false,
    restartGeneration = 0,

    function SetScope(scope, key, value)
    {
        if (key in scope) scope[key] = value;
        else scope[key] <- value;
    },

    function ReloadSettings(resetBag = false)
    {
        local file = FileToString(CFG_PATH);
        if (file != null)
        {
            foreach (raw in split(file, "\n"))
            {
                local line = strip(raw);
                if (line == "" || line.find("//") == 0) continue;
                local comment = line.find("//");
                if (comment != null) line = strip(line.slice(0, comment));
                local pair = split(line, "=");
                if (pair.len() != 2) continue;
                local key = strip(pair[0]);
                local value = strip(pair[1]);
                if (!(key in settings) || value == "") continue;
                try
                {
                    settings[key] = (value.find(".") != null) ? value.tofloat() : value.tointeger();
                }
                catch (e) { printl("[Kirin Uncommon] invalid setting " + key); }
            }
        }

        if (settings.rare_roll_denominator < 1) settings.rare_roll_denominator = 1;
        if (settings.guarantee_after_eligible < 1) settings.guarantee_after_eligible = 1;
        if (settings.fallback_guarantee_seconds < 0.0) settings.fallback_guarantee_seconds = 0.0;
        if (settings.scan_interval < 0.20) settings.scan_interval = 0.20;
        if (settings.settle_time < 0.0) settings.settle_time = 0.0;
        if (settings.global_cooldown < 0.0) settings.global_cooldown = 0.0;
        if (settings.max_active < 1) settings.max_active = 1;
        if (settings.command_spawn_distance < 32) settings.command_spawn_distance = 32;

        regularModelSet.clear();
        customModelSet.clear();
        foreach (kind, modelPath in sourceModels)
            regularModelSet[modelPath.tolower()] <- true;
        foreach (kind, modelPath in customModels)
            customModelSet[modelPath.tolower()] <- true;
        LoadState();
        if (resetBag) bag.clear();

        try { ::nanas_uncommon_arsonist.LoadSettings(); } catch (e) {}
        try { ::nanas_uncommon_cultist.LoadSettings(); } catch (e) {}
        try { ::nanas_corpse_eater.LoadSettings(); } catch (e) {}
        try { ::nanas_kamikaze.LoadSettings(); } catch (e) {}
        try { ::nanas_paramedic.LoadSettings(); } catch (e) {}
        try { ::nanas_park_ranger.LoadSettings(); } catch (e) {}
        try { ::nanas_prisoner.LoadSettings(); } catch (e) {}
        try { ::nanas_scientist.LoadSettings(); } catch (e) {}
        try { ::nanas_sewer_worker.LoadSettings(); } catch (e) {}
        try { ::nanas_uncommon_soldier.LoadSettings(); } catch (e) {}
    },

    function IsEnabled(kind)
    {
        local key = "enable_" + kind;
        return (key in settings) && settings[key] == 1;
    },

    function LoadState()
    {
        local file = FileToString(STATE_PATH);
        if (file == null) return;
        foreach (raw in split(file, "\n"))
        {
            local pair = split(strip(raw), "=");
            if (pair.len() == 2 && strip(pair[0]) == "used_mask")
            {
                try { usedMask = strip(pair[1]).tointeger(); } catch (e) { usedMask = 0; }
                return;
            }
        }
    },

    function SaveState()
    {
        try { StringToFile(STATE_PATH, "used_mask=" + usedMask + "\n"); }
        catch (e) { printl("[Kirin Uncommon] state save error: " + e); }
    },

    function RefillBag()
    {
        bag.clear();
        foreach (kind in names)
            if (IsEnabled(kind) && (usedMask & bitByKind[kind]) == 0) bag.append(kind);

        if (bag.len() == 0)
        {
            usedMask = 0;
            SaveState();
            foreach (kind in names) if (IsEnabled(kind)) bag.append(kind);
        }
    },

    function PickFromBag()
    {
        if (bag.len() == 0) RefillBag();
        if (bag.len() == 0) return null;
        local pick = RandomInt(0, bag.len() - 1);
        local kind = bag[pick];
        bag.remove(pick);
        return kind;
    },

    function ReturnToBag(kind)
    {
        if (kind != null && IsEnabled(kind)) bag.append(kind);
    },

    function MarkCycleUsed(kind)
    {
        if (!(kind in bitByKind)) return;
        usedMask = usedMask | bitByKind[kind];
        for (local i = bag.len() - 1; i >= 0; i--)
            if (bag[i] == kind) bag.remove(i);
        SaveState();
    },

    function RemainingInCycle()
    {
        local count = 0;
        foreach (kind in names)
            if (IsEnabled(kind) && (usedMask & bitByKind[kind]) == 0) count++;
        return count;
    },

    function IsProtectedModel(modelPath)
    {
        if (modelPath == null || modelPath == "") return true;
        local model = modelPath.tolower();
        foreach (token in protectedTokens)
            if (model.find(token) != null) return true;
        return false;
    },

    function IsStrictRegular(ent)
    {
        if (!ent || !ent.IsValid() || ent.GetClassname() != "infected" || ent.GetHealth() <= 0)
            return false;
        local model = null;
        try { model = ent.GetModelName(); } catch (e) { return false; }
        if (model == null) return false;
        model = model.tolower();
        return (model in regularModelSet) && !IsProtectedModel(model);
    },

    function IsFreshSpawnCandidate(ent, before, pos)
    {
        if (!ent || !ent.IsValid() || ent.GetClassname() != "infected" || ent.GetHealth() <= 0)
            return false;
        local entityIndex = ent.GetEntityIndex();
        if (entityIndex in before) return false;
        local model = null;
        try { model = ent.GetModelName(); } catch (e) { return false; }
        if (IsProtectedModel(model)) return false;
        local at = ent.GetOrigin();
        local dx = at.x - pos.x;
        local dy = at.y - pos.y;
        local dz = at.z - pos.z;
        return (dx * dx + dy * dy + dz * dz) <= 1440000.0;
    },

    function ClearKindFlag(scope, kind)
    {
        try
        {
            switch (kind)
            {
                case "arsonist": if ("IsArsonist" in scope) delete scope.IsArsonist; break;
                case "cultist": if ("IsCultist" in scope) delete scope.IsCultist; break;
                case "corpse_eater": if ("IsCorpse_Eater" in scope) delete scope.IsCorpse_Eater; break;
                case "kamikaze": if ("IsKamikaze" in scope) delete scope.IsKamikaze; break;
                case "paramedic": if ("IsParamedic" in scope) delete scope.IsParamedic; break;
                case "park_ranger": if ("IsParkRanger" in scope) delete scope.IsParkRanger; break;
                case "prisoner": if ("IsPrisoner" in scope) delete scope.IsPrisoner; break;
                case "scientist": if ("Isscientist" in scope) delete scope.Isscientist; break;
                case "sewer_worker": if ("IsSewerWorker" in scope) delete scope.IsSewerWorker; break;
                case "soldier": if ("IsSoldier" in scope) delete scope.IsSoldier; break;
            }
        }
        catch (e) {}
    },

    function Convert(kind, ent)
    {
        if (!ent || !ent.IsValid() || ent.GetClassname() != "infected" || ent.GetHealth() <= 0)
            return false;
        if (!(kind in sourceModels) || !(kind in customModels) || !(kind in healthByKind) || !IsEnabled(kind))
            return false;
        if (!ent.ValidateScriptScope()) return false;

        local scope = ent.GetScriptScope();
        if ("KirinRareLocked" in scope) return false;
        local originalModel = null;
        local originalHealth = ent.GetHealth();
        local originalMaxHealth = originalHealth;
        try { originalModel = ent.GetModelName(); } catch (e) { return false; }
        try { originalMaxHealth = NetProps.GetPropInt(ent, "m_iMaxHealth"); } catch (e) {}

        SetScope(scope, "KirinRareLocked", true);
        SetScope(scope, "KirinRareKind", kind);

        try
        {
            // One model transition only. v2.0 first switched to a second common
            // model and then to the custom model in the same engine tick.
            ent.SetModel(customModels[kind]);

            switch (kind)
            {
                case "arsonist":
                    SetScope(scope, "IsArsonist", true);
                    SetScope(scope, "WasAlive", true);
                    SetScope(scope, "HasHit", false);
                    break;
                case "cultist":
                    SetScope(scope, "IsCultist", true);
                    SetScope(scope, "WasAlive", true);
                    break;
                case "corpse_eater": SetScope(scope, "IsCorpse_Eater", 1); break;
                case "kamikaze":
                    SetScope(scope, "IsKamikaze", true);
                    SetScope(scope, "WasAlive", true);
                    SetScope(scope, "KirinKamikazeTriggered", false);
                    break;
                case "paramedic":
                    SetScope(scope, "IsParamedic", true);
                    SetScope(scope, "WasAlive", true);
                    break;
                case "park_ranger":
                    SetScope(scope, "IsParkRanger", true);
                    SetScope(scope, "WasAlive", true);
                    break;
                case "prisoner": SetScope(scope, "IsPrisoner", 1); break;
                case "scientist":
                    SetScope(scope, "Isscientist", true);
                    SetScope(scope, "last_acid_time", 0.0);
                    break;
                case "sewer_worker": SetScope(scope, "IsSewerWorker", true); break;
                case "soldier":
                    SetScope(scope, "IsSoldier", true);
                    SetScope(scope, "WasAlive", true);
                    break;
                default: throw "unknown kind";
            }

            NetProps.SetPropInt(ent, "m_iMaxHealth", healthByKind[kind]);
            NetProps.SetPropInt(ent, "m_iHealth", healthByKind[kind]);

            local finalModel = ent.GetModelName();
            if (finalModel == null || finalModel.tolower() != customModels[kind].tolower())
                throw "custom model was not applied";

            SetScope(scope, "KirinRareConverted", true);
            SetScope(scope, "KirinRareDeathHandled", false);
            return true;
        }
        catch (e)
        {
            printl("[Kirin Uncommon] conversion error " + kind + ": " + e);
            try { if (originalModel != null) ent.SetModel(originalModel); } catch (restoreError) {}
            try { NetProps.SetPropInt(ent, "m_iMaxHealth", originalMaxHealth); } catch (restoreError) {}
            try { NetProps.SetPropInt(ent, "m_iHealth", originalHealth); } catch (restoreError) {}
            ClearKindFlag(scope, kind);
            if ("KirinRareLocked" in scope) delete scope.KirinRareLocked;
            if ("KirinRareKind" in scope) delete scope.KirinRareKind;
            if ("KirinRareConverted" in scope) delete scope.KirinRareConverted;
            return false;
        }
    },

    function HandleDeath(ent, scope = null)
    {
        if (!ent || !ent.IsValid()) return;
        if (scope == null)
        {
            if (!ent.ValidateScriptScope()) return;
            scope = ent.GetScriptScope();
        }
        if (!("KirinRareConverted" in scope) || !("KirinRareKind" in scope)) return;
        if ("KirinRareDeathHandled" in scope && scope.KirinRareDeathHandled) return;
        SetScope(scope, "KirinRareDeathHandled", true);

        local kind = scope.KirinRareKind;
        try
        {
            switch (kind)
            {
                case "arsonist":
                    if (!("HasHit" in scope) || !scope.HasHit)
                    {
                        local chance = ::nanas_uncommon_arsonist.settings.molotov_drop_chance_on_death;
                        if (chance > 0 && RandomInt(1, chance) == 1)
                            SpawnEntityFromTable("weapon_molotov", { origin = ent.GetOrigin() + Vector(0,0,60) });
                    }
                    break;
                case "cultist": ::nanas_uncommon_cultist.SpawnSmokeCloud(ent); break;
                case "kamikaze": ::nanas_kamikaze.DropPipeBomb(ent); break;
                case "paramedic": ::nanas_paramedic.DropItems(ent); break;
                case "park_ranger": ::nanas_park_ranger.DropSniper(ent); break;
                case "soldier":
                    ::nanas_uncommon_soldier.DropWeapon(ent);
                    ::nanas_uncommon_soldier.DropAmmo(ent);
                    break;
                // Scientist keeps its own direct player_death callback.
            }
        }
        catch (e) { printl("[Kirin Uncommon] death effect error " + kind + ": " + e); }
    },

    function CountActive()
    {
        local count = 0;
        local ent = null;
        while (ent = Entities.FindByClassname(ent, "infected"))
        {
            // Count by the unique model namespace. This avoids creating a script
            // scope on every living common merely to count the one active rare.
            try
            {
                if (!ent || !ent.IsValid() || ent.GetHealth() <= 0) continue;
                local model = ent.GetModelName();
                if (model != null)
                {
                    model = model.tolower();
                    if (model in customModelSet) count++;
                }
            }
            catch (e) {}
        }
        return count;
    },

    function RecordSuccess(kind, countForCycle = true)
    {
        eligibleSinceSuccess = 0;
        lastSuccessTime = Time();
        lastKind = kind;
        if (countForCycle) MarkCycleUsed(kind);
    },

    function FindLivingSurvivor()
    {
        local player = null;
        while (player = Entities.FindByClassname(player, "player"))
        {
            if (!player || !player.IsValid() || player.GetHealth() <= 0) continue;
            try { if (player.IsSurvivor()) return player; } catch (e) {}
        }
        return null;
    },

    function HasLivingInfected()
    {
        local ent = null;
        while (ent = Entities.FindByClassname(ent, "infected"))
            if (ent && ent.IsValid() && ent.GetHealth() > 0) return true;
        return false;
    },

    function Think()
    {
        local active = CountActive();
        if (settings.auto_population_enabled != 1) return;
        if (active >= settings.max_active || pendingAutomatic) return;
        if (Time() - lastSuccessTime < settings.global_cooldown) return;

        local ent = null;
        while (ent = Entities.FindByClassname(ent, "infected"))
        {
            if (!IsStrictRegular(ent) || !ent.ValidateScriptScope()) continue;
            local scope = ent.GetScriptScope();
            if ("KirinRareLocked" in scope || "KirinRareChecked" in scope) continue;
            if (!("KirinRareFirstSeen" in scope))
            {
                scope.KirinRareFirstSeen <- Time();
                continue;
            }
            if (Time() - scope.KirinRareFirstSeen < settings.settle_time) continue;

            scope.KirinRareChecked <- true;
            eligibleSinceSuccess++;
            local guaranteed = eligibleSinceSuccess >= settings.guarantee_after_eligible;
            if (!guaranteed && RandomInt(1, settings.rare_roll_denominator) != 1) continue;

            local kind = PickFromBag();
            if (kind == null) return;
            if (Convert(kind, ent)) RecordSuccess(kind, true);
            else ReturnToBag(kind);
            return;
        }

        if (settings.fallback_guarantee_seconds > 0.0 &&
            Time() - lastSuccessTime >= settings.fallback_guarantee_seconds &&
            HasLivingInfected())
        {
            local player = FindLivingSurvivor();
            if (player != null)
            {
                local kind = PickFromBag();
                if (kind != null) QueueSpawn(kind, player, false, true);
            }
        }
    },

    function ThinkSafe()
    {
        try { Think(); }
        catch (e) { printl("[Kirin Uncommon] protected scan error: " + e); }
    },

    function SnapshotInfected()
    {
        local before = {};
        local ent = null;
        while (ent = Entities.FindByClassname(ent, "infected"))
            if (ent && ent.IsValid()) before[ent.GetEntityIndex()] <- true;
        return before;
    },

    function GetSpawnPosition(player)
    {
        local origin = player.GetOrigin();
        local forward = Vector(1, 0, 0);
        try { forward = player.GetForwardVector(); } catch (e) {}
        local distance = settings.command_spawn_distance.tofloat();
        return Vector(origin.x + forward.x * distance, origin.y + forward.y * distance, origin.z + 10.0);
    },

    function FindNewInfected(before, pos)
    {
        local best = null;
        local bestDistance = 999999999.0;
        local ent = null;
        while (ent = Entities.FindByClassname(ent, "infected"))
        {
            if (!IsFreshSpawnCandidate(ent, before, pos)) continue;
            local at = ent.GetOrigin();
            local dx = at.x - pos.x;
            local dy = at.y - pos.y;
            local dz = at.z - pos.z;
            local distance = dx * dx + dy * dy + dz * dz;
            if (distance < bestDistance) { bestDistance = distance; best = ent; }
        }
        return best;
    },

    function Notify(player, message)
    {
        printl("[Kirin Uncommon] " + message);
        if (!player || !player.IsValid() || player.GetClassname() != "player") return;
        try { ClientPrint(player, 3, "\x04[Kirin Uncommon] \x01" + message); } catch (e) {}
    },

    function SchedulePending(id)
    {
        EntFire("worldspawn", "RunScriptCode",
            "::KirinUncommonController.FinishPending(" + id + ")", 0.10, null);
    },

    function QueueSpawn(kind, player, notifyPlayer, automatic)
    {
        if (!player || !player.IsValid())
        {
            if (automatic) ReturnToBag(kind);
            return false;
        }
        local pos = GetSpawnPosition(player);
        pendingId++;
        local id = pendingId;
        pending[id] <-
        {
            kind = kind,
            playerIndex = player.GetEntityIndex(),
            notifyPlayer = notifyPlayer,
            automatic = automatic,
            pos = pos,
            before = SnapshotInfected(),
            attempts = 0
        };
        if (automatic) pendingAutomatic = true;

        try { ZSpawn({ type = 0, pos = pos }); }
        catch (e)
        {
            delete pending[id];
            if (automatic) { pendingAutomatic = false; ReturnToBag(kind); }
            if (notifyPlayer) Notify(player, "spawn gagal: " + e);
            return false;
        }
        SchedulePending(id);
        return true;
    },

    function FinishPending(id)
    {
        if (!(id in pending)) return;
        local request = pending[id];
        local player = null;
        if (request.playerIndex > 0)
        {
            try { player = EntIndexToHScript(request.playerIndex); } catch (e) {}
        }

        local ent = FindNewInfected(request.before, request.pos);
        if (ent != null)
        {
            delete pending[id];
            if (request.automatic) pendingAutomatic = false;
            if (Convert(request.kind, ent))
            {
                RecordSuccess(request.kind, request.automatic);
                if (request.notifyPlayer) Notify(player, request.kind + " berjaya dijana");
            }
            else
            {
                if (request.automatic) ReturnToBag(request.kind);
                if (request.notifyPlayer) Notify(player, "conversion " + request.kind + " gagal");
            }
            return;
        }

        request.attempts++;
        if (request.attempts >= 25)
        {
            delete pending[id];
            if (request.automatic) { pendingAutomatic = false; ReturnToBag(request.kind); }
            if (request.notifyPlayer) Notify(player, "spawn common baru gagal");
            return;
        }
        SchedulePending(id);
    },

    function ManualSpawn(kind, clientIndex = -1)
    {
        ReloadSettings();
        local player = null;
        if (clientIndex > 0)
        {
            try { player = EntIndexToHScript(clientIndex); } catch (e) {}
        }
        if (!player || !player.IsValid()) player = FindLivingSurvivor();

        if (settings.commands_enabled != 1) { Notify(player, "command dimatikan dalam settings.cfg"); return; }
        if (!(kind in sourceModels) || !IsEnabled(kind)) { Notify(player, "jenis tidak sah atau dimatikan: " + kind); return; }
        if (!player) { printl("[Kirin Uncommon] no living survivor for manual spawn"); return; }
        QueueSpawn(kind, player, true, false);
    },

    function ManualSpawnRandom(clientIndex = -1)
    {
        ReloadSettings();
        local enabled = [];
        foreach (kind in names) if (IsEnabled(kind)) enabled.append(kind);
        if (enabled.len() > 0) ManualSpawn(enabled[RandomInt(0, enabled.len() - 1)], clientIndex);
    },

    function Status(clientIndex = -1)
    {
        local player = null;
        if (clientIndex > 0)
        {
            try { player = EntIndexToHScript(clientIndex); } catch (e) {}
        }
        if (!player || !player.IsValid()) player = FindLivingSurvivor();
        local active = CountActive();
        Notify(player, "RareSafe v" + VERSION + " aktif | roll 1/" + settings.rare_roll_denominator +
            " | giliran berbaki " + RemainingInCycle() + " | aktif " + active + "/" + settings.max_active +
            " | terakhir " + lastKind);
    },

    function Stop()
    {
        restartGeneration++;
        timerRunning = false;
        // Avoid killing an entity while it is also the FindByName iterator.
        try { EntFire(TIMER_NAME, "Disable", "", 0.0, null); } catch (e) {}
        try { EntFire(TIMER_NAME, "Kill", "", 0.05, null); } catch (e) {}
    },

    function Start()
    {
        local existing = null;
        try { existing = Entities.FindByName(null, TIMER_NAME); } catch (e) {}
        if (existing && existing.IsValid())
        {
            timerRunning = true;
            return;
        }

        if (lastSuccessTime <= 0.0) lastSuccessTime = Time();
        local timer = SpawnEntityFromTable("logic_timer",
        {
            targetname = TIMER_NAME,
            RefireTime = settings.scan_interval,
            StartDisabled = 0,
            OnTimer = "!self,runscriptcode,::KirinUncommonController.ThinkSafe()"
        });
        timerRunning = (timer != null);
    },

    function Restart()
    {
        Stop();
        local generation = restartGeneration;
        EntFire("worldspawn", "RunScriptCode",
            "::KirinUncommonController.StartAfterStop(" + generation + ")", 0.10, null);
    },

    function StartAfterStop(generation)
    {
        if (generation == restartGeneration && !timerRunning) Start();
    },

    function OnGameEvent_round_start(params)
    {
        eligibleSinceSuccess = 0;
        lastSuccessTime = Time();
        bag.clear();
        pending.clear();
        pendingAutomatic = false;
        ReloadSettings();
        Restart();
    },

    function OnGameEvent_round_end(params)
    {
        Stop();
        pending.clear();
        pendingAutomatic = false;
    },

    function OnGameEvent_player_death(params)
    {
        try
        {
            if (!("entityid" in params)) return;
            local ent = EntIndexToHScript(params.entityid);
            if (!ent || !ent.IsValid() || ent.GetClassname() != "infected") return;
            HandleDeath(ent);
        }
        catch (e) { printl("[Kirin Uncommon] protected death event error: " + e); }
    }
};

DirectorScript.KirinUncommonController <- KirinUncommonController;
__CollectGameEventCallbacks(KirinUncommonController);
