// CrazyBoomer 3.1.0: idempotent bootstrap and native runtime watchdog.
if (!("KirinCBLoader" in getroottable()))
    ::KirinCBLoader <- { Version = 32, Busy = false, Watchdog = null, LastStatus = "not_run", LastAttempt = -999.0 };
::KirinCrazyBoomerBootstrapVersion <- 32;
if (!("KirinCrazyBoomerBootstrapStatus" in getroottable()))
    ::KirinCrazyBoomerBootstrapStatus <- "not_run";

::KirinCBB_Run <- function()
{
    if (::KirinCBLoader.Busy) return "initializing";
    local root = getroottable();
    // Defer FULL VSLib until the engine's real scripted-mode scopes exist.
    if (!("g_ModeScript" in root) || root.g_ModeScript == null ||
        !("g_MapScript" in root) || root.g_MapScript == null) return "waiting_for_scopes";
    ::KirinCBLoader.Busy = true;
    local status = "exception";
    try
    {
        if (!("CrazySIFullVSLib" in root)) IncludeScript("vslib/crazy_boomer_vslib", root);
        if (!("CrazySIVSLib" in root)) throw "full VSLib unavailable";
        ::KirinCB_RefreshVSLibBindings();
        if (!("CrazySI" in root)) IncludeScript("vslib/crazy_si_core", root);
        if (!("CrazyBoomerConfig" in root)) IncludeScript("vslib/crazy_boomer_config", root);
        if (!("CrazySIPrecache" in root)) IncludeScript("vslib/crazy_si_precache", root);
        if (!("CrazySIFX" in root)) IncludeScript("vslib/crazy_si_effects", root);
        if (!("CrazySIDamage" in root)) IncludeScript("vslib/crazy_si_damage", root);
        if (!("CrazySIDirector" in root)) IncludeScript("vslib/crazy_si_director", root);
        if (!("CrazySIEvents" in root)) IncludeScript("vslib/crazy_si_gameevents", root);
        if (!("CrazyBoomer" in root)) IncludeScript("crazy_boomer_main", root);
        if (!::CrazyBoomer.TypesReady) IncludeScript("vslib/crazy_boomer_types", root);
        if (!::CrazyBoomer.LogicReady) IncludeScript("vslib/crazy_boomer_logic", root);
        if (!("EliteReady" in ::CrazyBoomer) || !::CrazyBoomer.EliteReady)
            IncludeScript("vslib/crazy_boomer_elite", root);
        if (!::CrazyBoomer.AbilitiesReady) IncludeScript("vslib/crazy_boomer_abilities", root);
        if (!("CrazyBoomerSuperTank" in root) || !::CrazyBoomerSuperTank.READY)
            IncludeScript("vslib/crazy_boomer_supertank", root);
        if (!("VomitReady" in ::CrazyBoomer) || !::CrazyBoomer.VomitReady) IncludeScript("vslib/crazy_boomer_vomit", root);
        if (!::CrazyBoomer.EventsReady) IncludeScript("crazy_boomer_gameevents", root);
        if (!("CrazyBoomerIntegration" in root)) IncludeScript("crazy_boomer_integration", root);
        if (!("KirinCrazyBoomerBridgeVersion" in root) || KirinCrazyBoomerBridgeVersion < 32)
            IncludeScript("kirin_crazyboomer_bridge", root);
        ::CrazySIDamage.InstallHook();
        ::CrazySIPrecache.Run();
        if (!::CrazySI.RuntimeReady()) ::CrazySI.Start();
        if (!::CrazyBoomer.IsModuleReady()) status = "boomer_missing";
        else if (!::CrazySIEvents.Ready) status = "events_missing";
        else if (!::CrazyBoomerConfig.Loaded) status = "config_not_ready";
        else if (!::CrazySIDamage.IsHookReady()) status = "damage_hook_missing";
        else if (!::CrazySI.RuntimeReady()) status = "runtime_not_ready";
        else
        {
            ::CrazyBoomer.Ready = true;
            ::KirinCrazyBoomerRuntimeInitialized = true;
            ::CrazyBoomer.Rescan();
            status = "ready";
        }
    }
    catch (e) { printl("[Crazy Boomer] bootstrap: " + e); }
    ::KirinCBLoader.Busy = false;
    return status;
};
::KirinCB_WatchdogThink <- function()
{
    local now = Time();
    if (now - ::KirinCBLoader.LastAttempt >= 1.0)
    {
        ::KirinCBLoader.LastAttempt = now;
        local status = "not_run";
        try
        {
            if (!("CrazySI" in getroottable()) || !::CrazySI.RuntimeReady()) status = ::KirinCBB_Run();
            else
            {
                ::CrazySI.EnsureTimerEntity();
                ::CrazySIDamage.InstallHook();
                if ((now - ::CrazySI.LastHeartbeat) > 1.5) ::CrazySI.Start();
                status = ::CrazySI.RuntimeReady() ? "ready" : "runtime_not_ready";
            }
        }
        catch (e) { status = "exception"; printl("[Crazy Boomer] recovery: " + e); }
        ::KirinCrazyBoomerBootstrapStatus = status;
        if (status != ::KirinCBLoader.LastStatus)
        {
            printl("[Crazy Boomer] bootstrap status: " + status);
            ::KirinCBLoader.LastStatus = status;
        }
    }
    return 0.5;
};
::KirinCB_EnsureWatchdog <- function()
{
    local entity = ::KirinCBLoader.Watchdog;
    try { if (entity != null && entity.IsValid()) return true; } catch (e) {}
    try
    {
        entity = Entities.FindByName(null, "kirin_cb_watchdog");
        if (entity == null) entity = SpawnEntityFromTable("info_target", { targetname = "kirin_cb_watchdog" });
        if (entity == null) return false;
        entity.ValidateScriptScope();
        entity.GetScriptScope().KirinCBWatchdog <- ::KirinCB_WatchdogThink;
        AddThinkToEnt(entity, "KirinCBWatchdog");
        ::KirinCBLoader.Watchdog = entity;
        return true;
    }
    catch (e) { return false; }
};
if (!::KirinCB_EnsureWatchdog())
    EntFire("worldspawn", "RunScriptFile", "kirin_crazyboomer_bootstrap", 0.5, null);
::KirinCrazyBoomerBootstrapStatus = ::KirinCBB_Run();
if (::KirinCrazyBoomerBootstrapStatus != ::KirinCBLoader.LastStatus)
{
    printl("[Crazy Boomer] bootstrap status: " + ::KirinCrazyBoomerBootstrapStatus);
    ::KirinCBLoader.LastStatus = ::KirinCrazyBoomerBootstrapStatus;
}
