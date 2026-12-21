// Kirin SuperTank system switch. TankSettingOption.Disable_All_Powers remains
// the original, independent Tank Powers setting; this file never changes it.
if (!("KirinSuperTankToggle" in getroottable()))
{
    ::KirinSuperTankToggle <- {
        // Version = 1, // v18 protocol retained for reference.
        Version = 2,
        HasPowerSnapshot = false,
        Enabled = true,
        Loaded = false,
        FILE = "evericemod/super_tanks/kirin_supertank_toggle.txt",
        LEGACY_FILE = "kirin_supertank_toggle.txt",
        Epoch = 1,
        Serial = 0,
        Activity = 0,
        ParticlesPrepared = false,
        Timers = {},
        Workers = {},
        Effects = {},
        Thinkers = {},
        Properties = {},
        ScopeFields = {},
        Tanks = {},
        LastSaveOK = true
    };

    ::KirinSuperTankToggle.Save <- function()
    {
        try
        {
            ::KirinSuperTankToggle.LastSaveOK = StringToFile(
                ::KirinSuperTankToggle.FILE,
                "# SuperTank system: 1 = ON, 0 = OFF. Tank Powers is separate.\nEnabled = " +
                (::KirinSuperTankToggle.Enabled ? "1" : "0") + "\n");
        }
        catch (e)
        {
            ::KirinSuperTankToggle.LastSaveOK = false;
            printl("[SuperTank] Toggle save failed: " + e);
        }
        return ::KirinSuperTankToggle.LastSaveOK;
    };

    ::KirinSuperTankToggle.Load <- function()
    {
        if (::KirinSuperTankToggle.Loaded) return ::KirinSuperTankToggle.Enabled;
        ::KirinSuperTankToggle.Loaded = true;
        local contents = null;
        local migrated = false;
        try { contents = FileToString(::KirinSuperTankToggle.FILE); } catch (e) {}

        // Move the previous left4dead2/ems root file into Everice settings.
        // Keep the old file untouched so a failed write never loses the value.
        if (contents == null)
        {
            try { contents = FileToString(::KirinSuperTankToggle.LEGACY_FILE); } catch (e) {}
            migrated = contents != null;
        }

        if (contents == null)
        {
            ::KirinSuperTankToggle.Save();
            return ::KirinSuperTankToggle.Enabled;
        }
        foreach (raw in split(contents, "\n"))
        {
            local line = strip(raw);
            if (line.len() == 0 || line.slice(0, 1) == "#") continue;
            local eq = line.find("=");
            if (eq == null || strip(line.slice(0, eq)) != "Enabled") continue;
            local value = strip(line.slice(eq + 1)).tolower();
            local comment = value.find("#");
            if (comment != null) value = strip(value.slice(0, comment));
            ::KirinSuperTankToggle.Enabled = (value != "0" && value != "false" && value != "off");
            break;
        }
        if (migrated)
        {
            if (::KirinSuperTankToggle.Save())
                printl("[SuperTank] Migrated toggle setting to EMS Everice settings folder.");
            else
                printl("[SuperTank] Toggle migration pending; legacy setting was preserved.");
        }
        return ::KirinSuperTankToggle.Enabled;
    };

    ::KirinSuperTankToggle.StartWorkers <- function()
    {
        local root = getroottable();
        if (!::KirinSuperTankToggle.Enabled || !("Players" in root) || !("Timers" in root)) return;
        if (("HasTank" in root) && ("Director" in root)) ::HasTank = Director.IsTankInPlay();
        if (!::KirinSuperTankToggle.ParticlesPrepared && ("SpawnParticles" in root)) SpawnParticles();
        local survivors = Players.Survivors();
        if (survivors.len() == 0) return;
        local survivor = survivors[0];
        // The wrapper deduplicates only these two SuperTank jobs.
        if ("SetupDummies" in root) KirinSTToggle_AddTimer(1.5, true, SetupDummies, survivor);
        if ("SpawnTankIfnone" in root) KirinSTToggle_AddTimer(0.5, true, SpawnTankIfnone, survivor);
    };

    ::KirinSuperTankToggle.Prune <- function()
    {
        local state = ::KirinSuperTankToggle;
        foreach (name in ["Effects", "Thinkers", "Properties", "Tanks"])
            foreach (entity, data in clone state[name])
                if (!entity.IsValid()) delete state[name][entity];
        if ("Timers" in getroottable())
            foreach (id, active in clone state.Timers)
                if (!(id in ::Timers.TimersList)) delete state.Timers[id];
    };

    ::KirinSuperTankToggle.Cleanup <- function()
    {
        local state = ::KirinSuperTankToggle;
        // Never clear VSLib's shared timer list or other addons' thinkers.
        if ("Timers" in getroottable())
            foreach (id, active in clone state.Timers)
                try { ::Timers.RemoveTimer(id); } catch (e) {}
        state.Timers.clear();
        state.Workers.clear();
        foreach (entity, data in clone state.Thinkers)
        {
            try
            {
                if (!entity.IsValid()) continue;
                local current = NetProps.GetPropString(entity, "m_iszScriptThinkFunction");
                if (current == data.name) AddThinkToEnt(entity, data.previous != null && data.previous != "" ? data.previous : null);
                local scope = entity.GetScriptScope();
                if (data.name in scope) delete scope[data.name];
            }
            catch (e) { printl("[SuperTank] Think cleanup: " + e); }
        }
        state.Thinkers.clear();

        foreach (entity, owned in clone state.Effects)
            try { if (entity.IsValid()) entity.Kill(); } catch (e) {}
        state.Effects.clear();

        // Only undo scalar properties actually written by this addon. If another
        // addon changed a value later, retain that newer value across our cleanup.
        local restore = [];
        foreach (entity, properties in clone state.Properties)
        {
            if (!entity.IsValid()) continue;
            foreach (key, data in properties)
            {
                try
                {
                    local current = data.kind == "float" ? NetProps.GetPropFloat(entity, key) : NetProps.GetPropInt(entity, key);
                    restore.append({ entity = entity, key = key, kind = data.kind,
                        value = current == data.last ? data.previous : current });
                }
                catch (e) {}
            }
        }

        foreach (entity, original in clone state.Tanks)
        {
            try
            {
                if (!entity.IsValid() || entity.GetClassname() != "player" || entity.GetZombieType() != 8) continue;
                local scope = entity.GetScriptScope();
                if (!("SuperTankRuntimeOwner" in scope)) continue;
                CleanupSuperTankPlayer(entity);
                if (original.maxhealth > 0 && !entity.IsDead())
                {
                    entity.SetMaxHealth(original.maxhealth);
                    if (entity.GetHealth() > original.maxhealth) entity.SetHealth(original.maxhealth);
                }
            }
            catch (e) { printl("[SuperTank] Player cleanup: " + e); }
        }
        state.Tanks.clear();
        foreach (data in restore)
        {
            try
            {
                if (!data.entity.IsValid()) continue;
                if (data.kind == "float") NetProps.SetPropFloat(data.entity, data.key, data.value);
                else NetProps.SetPropInt(data.entity, data.key, data.value);
            }
            catch (e) {}
        }
        state.Properties.clear();
        foreach (scope, fields in clone state.ScopeFields)
        {
            foreach (key, data in fields)
            {
                if (!(key in scope) || scope[key] != data.last) continue;
                if (data.existed) scope[key] = data.previous;
                else delete scope[key];
            }
        }
        state.ScopeFields.clear();
        // Limits and links belong to SuperTank, not to the shared VSLib library.
        foreach (key in ["OverlordLimit", "HellfireLimit", "BinderLimit", "EXTankLimit", "HydroLimit",
            "DeluTankLimit", "LegionTankLimit", "EQTankLimit", "AuthoTankLimit"])
            if (key in getroottable()) getroottable()[key] = 0;
        foreach (key in ["BinderVictim", "LinkerVictim", "MinionLimit"])
            if (key in getroottable()) getroottable()[key].clear();
    };

    // Previous v18 setter retained below. v19 resumes the actual integration.
    //     ::KirinSuperTankToggle.Set <- function(enabled)
    //     {
    //         enabled = enabled ? true : false;
    //         if (enabled == ::KirinSuperTankToggle.Enabled) return enabled;
    //         ::KirinSuperTankToggle.Enabled = enabled;
    //         ++::KirinSuperTankToggle.Epoch;
    //         if (!enabled) ::KirinSuperTankToggle.Cleanup();
    //         else ::KirinSuperTankToggle.StartWorkers();
    //         ::KirinSuperTankToggle.Save();
    //         printl("[SuperTank] System " + (enabled ? "ON" : "OFF") + " | original Tank Powers setting retained");
    //         return enabled;
    //     };
    // Connect the VPK through its existing bootstrap/config contract. Reloading
    // those files must preserve the currently selected original ability switch.
    ::KirinSuperTankToggle.ResumeIntegration <- function()
    {
        local root = getroottable();
        // A cold OFF boot has not loaded Power from EMS yet. In that case the
        // saved config wins; a warm reconnect keeps the selected runtime value.
        local hadPower = ::KirinSuperTankToggle.HasPowerSnapshot &&
            ("TankSettingOption" in root) && ("Disable_All_Powers" in TankSettingOption);
        local power = hadPower ? TankSettingOption.Disable_All_Powers : null;
        local ready = false;
        try
        {
            ready = ("KirinST3_LateInit" in root) && ("KirinST3_RuntimeReady" in root) &&
                KirinST3_LateInit() && KirinST3_RuntimeReady();
        }
        catch (e) { printl("[SuperTank] Integration resume failed: " + e); }
        if (hadPower) TankSettingOption.Disable_All_Powers = power;
        return ready;
    };

    ::KirinSuperTankToggle.Set <- function(enabled)
    {
        enabled = enabled ? true : false;
        if (!enabled && !::KirinSuperTankToggle.Enabled) return false;
        if (enabled && ::KirinSuperTankToggle.Enabled &&
            ("KirinST3_RuntimeReady" in getroottable()) && KirinST3_RuntimeReady()) return true;
        if (!enabled && ::KirinSuperTankToggle.Enabled &&
            ("KirinST3_RuntimeReady" in getroottable()) && KirinST3_RuntimeReady())
            ::KirinSuperTankToggle.HasPowerSnapshot = true;
        ::KirinSuperTankToggle.Enabled = enabled;
        ++::KirinSuperTankToggle.Epoch;
        if (!enabled) ::KirinSuperTankToggle.Cleanup();
        else if (::KirinSuperTankToggle.ResumeIntegration())
        {
            ::KirinSuperTankToggle.HasPowerSnapshot = true;
            ::KirinSuperTankToggle.StartWorkers();
        }
        else
        {
            // Do not advertise ON if the native VPK/config connection failed.
            ::KirinSuperTankToggle.Enabled = false;
            ++::KirinSuperTankToggle.Epoch;
            ::KirinSuperTankToggle.Cleanup();
        }
        ::KirinSuperTankToggle.Save();
        printl("[SuperTank] Integration " + (::KirinSuperTankToggle.Enabled ? "ON" : "OFF") +
            " | original Tank Powers setting retained");
        return ::KirinSuperTankToggle.Enabled;
    };
    ::KirinSuperTankToggle.On <- function() { return ::KirinSuperTankToggle.Set(true); };
    ::KirinSuperTankToggle.Off <- function() { return ::KirinSuperTankToggle.Set(false); };
    ::KirinSuperTankToggle.Toggle <- function() { return ::KirinSuperTankToggle.Set(!::KirinSuperTankToggle.Enabled); };
    ::KirinSuperTankToggle.Status <- function()
    {
        printl("[SuperTank] System=" + (::KirinSuperTankToggle.Enabled ? "ON" : "OFF") +
            " | config: left4dead2/ems/" + ::KirinSuperTankToggle.FILE);
        return ::KirinSuperTankToggle.Enabled;
    };

    ::KirinSTToggle_TrackTank <- function(entity)
    {
        if (entity == null || !entity.IsValid() || entity.GetClassname() != "player" || entity.GetZombieType() != 8) return;
        local state = ::KirinSuperTankToggle;
        if (!(entity in state.Tanks)) state.Tanks[entity] <- { maxhealth = entity.GetMaxHealth() };
    };

    ::KirinSTToggle_AddTimer <- function(delay, repeat, func, params = null, flags = 0, value = {})
    {
        local state = ::KirinSuperTankToggle;
        if (!state.Enabled) return -1;
        local worker = null;
        if (repeat)
            foreach (name in ["SetupDummies", "SpawnTankIfnone"])
                if ((name in getroottable()) && func == getroottable()[name]) worker = name;
        if (worker != null && (worker in state.Workers) && (state.Workers[worker] in ::Timers.TimersList))
            return state.Workers[worker];
        local epoch = state.Epoch;
        local id = -1;
        local callback = function(args)
        {
            if (!::KirinSuperTankToggle.Enabled || epoch != ::KirinSuperTankToggle.Epoch) return false;
            local result = func.acall([this, args]);
            if (!repeat || result == false)
                if (id in ::KirinSuperTankToggle.Timers) delete ::KirinSuperTankToggle.Timers[id];
            return result;
        };
        id = ::Timers.AddTimer(delay, repeat, callback, params, flags, value);
        if (id >= 0) state.Timers[id] <- true;
        if (worker != null && id >= 0) state.Workers[worker] <- id;
        return id;
    };

    ::KirinSTToggle_TrackEntity <- function(entity)
    {
        if (entity == null || !entity.IsValid()) return entity;
        local classname = entity.GetClassname();
        if (classname != "player" && classname != "infected" && classname != "witch" && classname.find("weapon_") != 0)
            ::KirinSuperTankToggle.Effects[entity] <- true;
        if ((++::KirinSuperTankToggle.Activity % 128) == 0) ::KirinSuperTankToggle.Prune();
        return entity;
    };
    ::KirinSTToggle_CreateEntity <- function(data)
    {
        if (!::KirinSuperTankToggle.Enabled) return null;
        return KirinSTToggle_TrackEntity(g_ModeScript.CreateSingleSimpleEntityFromTable(data));
    };
    ::KirinSTToggle_SpawnEntity <- function(classname, data)
    {
        if (!::KirinSuperTankToggle.Enabled) return null;
        return KirinSTToggle_TrackEntity(SpawnEntityFromTable(classname, data));
    };
    ::KirinSTToggle_ModeSpawnEntity <- function(classname, data)
    {
        if (!::KirinSuperTankToggle.Enabled) return null;
        return KirinSTToggle_TrackEntity(g_ModeScript.SpawnEntityFromTable(classname, data));
    };

    ::KirinSTToggle_AddThink <- function(entity, name)
    {
        if (entity == null || !entity.IsValid() || !::KirinSuperTankToggle.Enabled) return;
        local state = ::KirinSuperTankToggle;
        local scope = entity.GetScriptScope();
        local original = scope[name];
        local previous = "";
        try { previous = NetProps.GetPropString(entity, "m_iszScriptThinkFunction"); } catch (e) {}
        if (entity in state.Thinkers)
        {
            local old = state.Thinkers[entity];
            if (previous == old.name) previous = old.previous;
            if (old.name in scope) delete scope[old.name];
        }
        local epoch = state.Epoch;
        local key = "KirinSuperTankThink_" + (++state.Serial);
        scope[key] <- function()
        {
            if (!::KirinSuperTankToggle.Enabled || epoch != ::KirinSuperTankToggle.Epoch) return -1;
            return original.acall([this]);
        };
        state.Thinkers[entity] <- { name = key, previous = previous };
        AddThinkToEnt(entity, key);
    };

    ::KirinSTToggle_WriteProp <- function(entity, key, value, kind)
    {
        local state = ::KirinSuperTankToggle;
        if (!state.Enabled) return;
        if (!(entity in state.Properties)) state.Properties[entity] <- {};
        local properties = state.Properties[entity];
        if (!(key in properties))
            properties[key] <- { kind = kind, last = value,
                previous = kind == "float" ? NetProps.GetPropFloat(entity, key) : NetProps.GetPropInt(entity, key) };
        properties[key].last = value;
        if (kind == "float") NetProps.SetPropFloat(entity, key, value);
        else NetProps.SetPropInt(entity, key, value);
        if ((++state.Activity % 128) == 0) state.Prune();
    };
    ::KirinSTToggle_SetFloat <- function(entity, key, value) { KirinSTToggle_WriteProp(entity, key, value, "float"); };
    ::KirinSTToggle_SetInt <- function(entity, key, value) { KirinSTToggle_WriteProp(entity, key, value, "int"); };

    ::KirinSTToggle_ScopeValue <- function(scope, key, value)
    {
        local state = ::KirinSuperTankToggle;
        if (!(scope in state.ScopeFields)) state.ScopeFields[scope] <- {};
        local fields = state.ScopeFields[scope];
        if (!(key in fields))
            fields[key] <- { existed = key in scope, previous = key in scope ? scope[key] : null, last = value };
        fields[key].last = value;
        return value;
    };

    ::KirinSTToggle_DoEntFire <- function(target, input, parameter = "", delay = 0.0, activator = null, caller = null)
    {
        if (!::KirinSuperTankToggle.Enabled) return;
        if (delay > 0)
            KirinSTToggle_AddTimer(delay, false, function(args) { DoEntFire(target, input, parameter, 0, activator, caller); });
        else DoEntFire(target, input, parameter, 0, activator, caller);
    };
    ::KirinSTToggle_EntFire <- function(target, input, parameter = "", delay = 0.0, activator = null)
    {
        if (!::KirinSuperTankToggle.Enabled) return;
        if (delay > 0)
            KirinSTToggle_AddTimer(delay, false, function(args) { EntFire(target, input, parameter, 0, activator); });
        else EntFire(target, input, parameter, 0, activator);
    };
    ::KirinSuperTankToggle.Load();
}
