// ============================================================================
// Crazy Boomer - Integration / Self Check
// Version 3.0.0
// ============================================================================

if ("CrazyBoomerIntegration" in getroottable()) delete ::CrazyBoomerIntegration;
::CrazyBoomerIntegration <- { VERSION = "3.0.0", LastStatus = "not_run" };

::CrazyBoomerIntegration.Check <- function()
{
    local root = getroottable();
    if (!("CrazySIVSLib" in root) || !("CrazySITimers" in root) || !("CrazySINotifications" in root))
        return "vslib_missing";
    if (!("CrazySI" in root) || !("CrazySIPrecache" in root) || !("CrazySIFX" in root) || !("CrazySIDamage" in root) || !("CrazySIDirector" in root))
        return "core_missing";
    if (!("CrazyBoomer" in root) || !("CrazyBoomerConfig" in root))
        return "boomer_missing";
    if (!::CrazyBoomer.TypesReady || !::CrazyBoomer.LogicReady || !::CrazyBoomer.AbilitiesReady)
        return "boomer_missing";
    if (!("CrazySIEvents" in root) || !::CrazySIEvents.Ready || !::CrazyBoomer.EventsReady)
        return "events_missing";
    if (!::CrazyBoomerConfig.Loaded)
        return "config_not_ready";
    if (!("KirinCrazyBoomerBridgeVersion" in root) || !("KirinCB_RuntimeReady" in root))
        return "bridge_missing";
    if (!::CrazySI.RuntimeReady())
        return "runtime_not_ready";
    return "ready";
};

::CrazyBoomerIntegration.Refresh <- function()
{
    ::CrazyBoomerIntegration.LastStatus = ::CrazyBoomerIntegration.Check();
    return ::CrazyBoomerIntegration.LastStatus;
};

::CrazyBoomerIntegration.Print <- function()
{
    local status = ::CrazyBoomerIntegration.Refresh();
    printl("========== Crazy Boomer Integration ==========");
    printl("Status: " + status);
    printl("CrazyBoomer: " + ::CrazyBoomer.VERSION + " | types=" + ::CrazyBoomer.Types.len());
    printl("CrazySI Adapter: " + ::CrazySI.VERSION + " | VSLib=FULL");
    printl("Config: " + (::CrazyBoomerConfig.Loaded ? "READY" : "NOT READY") + " | saved=" + ::CrazyBoomerConfig.Saved);
    printl("VSLib damage hook: " + (::CrazySIDamage.HookReady ? "READY" : "NOT READY"));
    printl("Stock FX precache: " + (::CrazySIPrecache.Ready ? "READY" : "NOT READY"));
    printl("Events: " + (::CrazySIEvents.Ready ? "READY" : "NOT READY"));
    ::CrazySI.Status();
    printl("Active Boomers: " + ::CrazyBoomer.Active.len());
    printl("==============================================");
    return status;
};
