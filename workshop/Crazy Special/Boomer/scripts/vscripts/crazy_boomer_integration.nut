// ============================================================================
// Crazy Boomer - Integration / Self Check
// Version 3.1.0
// ============================================================================

if ("CrazyBoomerIntegration" in getroottable()) delete ::CrazyBoomerIntegration;
::CrazyBoomerIntegration <- { VERSION = "3.2.0", LastStatus = "not_run" };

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
    if (!("CrazyBoomerVomit" in root) || !::CrazyBoomer.VomitReady) return "vomit_contacts_missing";
    if (!("CrazyBoomerSuperTank" in root) || !::CrazyBoomerSuperTank.READY) return "supertank_pack_missing";
    if (!("CrazySIEvents" in root) || !::CrazySIEvents.Ready || !::CrazyBoomer.EventsReady)
        return "events_missing";
    if (!::CrazyBoomerConfig.Loaded)
        return "config_not_ready";
    if (!::CrazySIDamage.IsHookReady()) return "damage_hook_missing";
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
    printl("Triggers: hurt="+::CrazyBoomer.Triggers.hurt+" claw="+::CrazyBoomer.Triggers.claw+" bile="+::CrazyBoomer.Triggers.bile+" cast="+::CrazyBoomer.Triggers.casts);
    printl("Damage: queued="+::CrazySIDamage.Queued+" confirmed="+::CrazySIDamage.Applied+" blocked="+::CrazySIDamage.Blocked+" failed="+::CrazySIDamage.Failed+" last_victim="+::CrazySIDamage.LastVictim);
    printl("Vomit: contacts="+::CrazyBoomerVomit.Contacts+" deposits="+::CrazyBoomerVomit.Deposits+" casts="+::CrazyBoomerVomit.Casts.len()+" pools="+::CrazyBoomerVomit.Pools.len());
    printl("FX: created="+::CrazySIFX.Created+" failed="+::CrazySIFX.Failed+" active="+::CrazySIFX.Owned.len());
    ::CrazySI.Status();
    ::CrazyBoomerSuperTank.Status();
    printl("Active Boomers: " + ::CrazyBoomer.Active.len());
    printl("==============================================");
    return status;
};
