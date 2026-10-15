// Kirin Crazy Jockey ON/OFF - shared by normal and Versus variants.
// ON/OFF only affects Crazy Jockey abilities; it never disables vanilla Jockey.
if (!("CrazyJockeyToggle" in getroottable()))
{
    ::CrazyJockeyToggle <- {
        Enabled = true,
        FILE = "crazy_jockey_toggle.txt",
        Loaded = false
    };

    ::CrazyJockeyToggle.Save <- function()
    {
        try
        {
            return StringToFile(::CrazyJockeyToggle.FILE,
                "# Crazy Jockey - 1 = ON, 0 = OFF\nEnabled = " +
                (::CrazyJockeyToggle.Enabled ? "1" : "0") + "\n");
        }
        catch (e)
        {
            printl("[Crazy Jockey] Could not save toggle: " + e);
        }
        return false;
    };

    ::CrazyJockeyToggle.Load <- function()
    {
        if (::CrazyJockeyToggle.Loaded) return ::CrazyJockeyToggle.Enabled;
        ::CrazyJockeyToggle.Loaded = true;
        local contents = null;
        try { contents = FileToString(::CrazyJockeyToggle.FILE); } catch (e) {}
        if (contents == null)
        {
            ::CrazyJockeyToggle.Save();
            return ::CrazyJockeyToggle.Enabled;
        }
        foreach (raw in split(contents, "\n"))
        {
            local line = strip(raw);
            if (line.len() == 0 || line.slice(0,1) == "#") continue;
            local eq = line.find("=");
            if (eq == null) continue;
            local key = strip(line.slice(0,eq));
            if (key != "Enabled") continue;
            local value = strip(line.slice(eq+1)).tolower();
            local comment = value.find("#");
            if (comment != null) value = strip(value.slice(0,comment));
            ::CrazyJockeyToggle.Enabled = (value != "0" && value != "false" && value != "off");
            break;
        }
        printl("[Crazy Jockey] Loaded: " + (::CrazyJockeyToggle.Enabled ? "ON" : "OFF"));
        return ::CrazyJockeyToggle.Enabled;
    };

    ::CrazyJockeyToggle.Cleanup <- function(module)
    {
        if (module == null) return;
        // Stop the high-frequency ability loop first, not vanilla Jockey AI.
        try
        {
            local timer = null;
            while ((timer = Entities.FindByName(null,"JockeyStealthTimer")) != null)
                timer.Kill();
        }
        catch (e) {}

        // Restore victims before discarding the state kept by the variant.
        try
        {
            foreach (jockey, info in clone module.activeMountedJockeys)
            {
                if (info != null && ("victim" in info) && info.victim != null &&
                    info.victim.IsValid())
                {
                    try { module.RestoreOriginalVictimSpeed(info.victim); } catch (e) {}
                    try { DoEntFire("!self","EnableLedgeHang","",0,info.victim,info.victim); } catch (e) {}
                }
            }
        }
        catch (e) {}
        try
        {
            foreach (victim, speed in clone module.originalVictimSpeeds)
                try { module.RestoreOriginalVictimSpeed(victim); } catch (e) {}
        }
        catch (e) {}
        try
        {
            foreach (victim, active in clone module.vomitVictims)
                try { module.CleanupVomitEffect(victim); } catch (e) {}
        }
        catch (e) {}
        try
        {
            foreach (victim, effect in clone module.incapVictims)
                try { module.RestoreIncapCount(victim); } catch (e) {}
        }
        catch (e) {}

        // Kill disarm / rocket timers and reset custom Jockey glow & render.
        try
        {
            foreach (jockey, timerData in clone module.disarmTimers)
                try { module.StopDisarmSequence(jockey); } catch (e) {}
        }
        catch (e) {}
        try
        {
            foreach (jockey, rocket in clone module.rocketJockeys)
                try { module.CancelRocketJockeyLaunch(jockey); } catch (e) {}
        }
        catch (e) {}
        try
        {
            foreach (jockey, variant in clone module.jockeyVariants)
                try { module.CleanupJockey(jockey); } catch (e) {}
        }
        catch (e) {}
        try
        {
            foreach (jockey in clone module.jockeyArray)
                try { module.CleanupJockey(jockey); } catch (e) {}
        }
        catch (e) {}

        // No stale ability effects should return after re-enabling.
        foreach (name in ["jockeyArray", "bunnyVictims", "jockeyVariants",
            "vomitVictims", "activeMountedJockeys", "originalVictimSpeeds",
            "rocketJockeys", "incapVictims", "glowTimers", "disarmTimers",
            "versusTankJockeys", "ghostJockeyVariants", "ghostVariantNotified",
            "blackVictims"])
        {
            try
            {
                if (!(name in module)) continue;
                local data = module[name];
                if (typeof data == "array" || typeof data == "table") data.clear();
            }
            catch (e) {}
        }
        try { module.tankJockeyCount = 0; } catch (e) {}
        try { module.originalSwingDuration = null; } catch (e) {}
        try { module.lastGhostCheckTime = 0.0; } catch (e) {}
    };

    ::CrazyJockeyToggle.Set <- function(enabled)
    {
        enabled = enabled ? true : false;
        if (enabled == ::CrazyJockeyToggle.Enabled)
        {
            printl("[Crazy Jockey] Already " + (enabled ? "ON" : "OFF"));
            return ::CrazyJockeyToggle.Enabled;
        }
        ::CrazyJockeyToggle.Enabled = enabled;
        if (!enabled)
        {
            local root = getroottable();
            if ("CrazyJockeys" in root) ::CrazyJockeyToggle.Cleanup(::CrazyJockeys);
            if ("CrazyJokVIS" in root) ::CrazyJockeyToggle.Cleanup(::CrazyJokVIS);
        }
        else
        {
            // Restart the usual per-round thinker without changing vanilla AI.
            local root = getroottable();
            try
            {
                if ("CrazyJokVIS" in root)
                    ::CrazyJokVIS.OnGameEvent_round_start({});
                else if ("CrazyJockeys" in root)
                    ::CrazyJockeys.OnGameEvent_round_start({});
            }
            catch (e) { printl("[Crazy Jockey] Init after ON: " + e); }
        }
        ::CrazyJockeyToggle.Save();
        printl("[Crazy Jockey] " + (enabled ? "ON" : "OFF") + " (vanilla Jockey unchanged)");
        return ::CrazyJockeyToggle.Enabled;
    };
    ::CrazyJockeyToggle.On <- function() { return ::CrazyJockeyToggle.Set(true); };
    ::CrazyJockeyToggle.Off <- function() { return ::CrazyJockeyToggle.Set(false); };
    ::CrazyJockeyToggle.Toggle <- function()
    {
        return ::CrazyJockeyToggle.Set(!::CrazyJockeyToggle.Enabled);
    };
    ::CrazyJockeyToggle.Status <- function()
    {
        printl("[Crazy Jockey] Enabled=" + (::CrazyJockeyToggle.Enabled ? "1 (ON)" : "0 (OFF)") +
            " | config: left4dead2/ems/" + ::CrazyJockeyToggle.FILE);
        return ::CrazyJockeyToggle.Enabled;
    };
    ::CrazyJockeyToggle.Load();
}
