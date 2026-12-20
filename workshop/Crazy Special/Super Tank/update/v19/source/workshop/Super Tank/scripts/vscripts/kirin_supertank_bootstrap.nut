// ============================================================================
// KIRIN SUPERTANK BOOTSTRAP v3 - CUSTOM20
// One explicit integration path for Kirin Menu, matching the CnC contract.
// Status values: ready, core_missing, events_missing, bridge_missing,
// config_not_ready, exception. Auto module failure falls back to the original selectors.
// ============================================================================
if ("KirinSuperTankBootstrapVersion" in getroottable())
    KirinSuperTankBootstrapVersion = 3;
else
    ::KirinSuperTankBootstrapVersion <- 3;

if (!("KirinSuperTankBootstrapStatus" in getroottable()))
    ::KirinSuperTankBootstrapStatus <- "not_run";

::KirinSTB_Run <- function()
{
    local root = getroottable();

    try
    {
        if (!("SuperTankScript" in root))
            IncludeScript("spmainfile", root);
    }
    catch (error)
    {
        printl("Kirin SuperTank bootstrap core: " + error);
        return "core_missing";
    }

    if (!("SuperTankScript" in root) ||
        !("LagacyLoader" in root) ||
        !("LoadSuperTankSetting" in root) ||
        !("RandomTankSkill" in root) ||
        !("RandomCustomTankSkill" in root))
    {
        return "core_missing";
    }

    try
    {
        if (!("GameEventsRegister" in root))
            IncludeScript("spgameevents", root);
    }
    catch (error)
    {
        printl("Kirin SuperTank bootstrap events: " + error);
        return "events_missing";
    }

    if (!("GameEventsRegister" in root))
        return "events_missing";

    try
    {
        if (!("KirinSuperTankBridgeVersion" in root) ||
            KirinSuperTankBridgeVersion < 17 ||
            !("KirinST3_RuntimeReady" in root))
        {
            IncludeScript("kirin_supertank_bridge", root);
        }
    }
    catch (error)
    {
        printl("Kirin SuperTank bootstrap bridge: " + error);
        return "bridge_missing";
    }

    if (!("KirinST3_LateInit" in root) ||
        !("KirinST3_RuntimeReady" in root))
    {
        return "bridge_missing";
    }

    // Install the isolated automatic Tank dispatcher without changing the
    // original VScript event body or the Kirin Menu manual bridge.
    try
    {
        if (!("KirinSTAutoSpawnVersion" in root) || KirinSTAutoSpawnVersion < 1)
            IncludeScript("kirin_supertank_auto", root);
    }
    catch (error)
    {
        printl("Kirin SuperTank bootstrap auto module: " + error);
        printl("Kirin SuperTank auto module unavailable; original selectors remain active.");
    }

    // Keep the control endpoint loaded while the gameplay integration is OFF.
    if (("KirinSuperTankToggle" in root) && !::KirinSuperTankToggle.Enabled)
        return "disabled";

    try
    {
        if (KirinST3_RuntimeReady())
            return "ready";

        if (!KirinST3_LateInit())
            return "config_not_ready";

        if (!KirinST3_RuntimeReady())
            return "config_not_ready";
    }
    catch (error)
    {
        printl("Kirin SuperTank bootstrap config: " + error);
        return "config_not_ready";
    }

    return "ready";
}

try
{
    KirinSuperTankBootstrapStatus = KirinSTB_Run();
}
catch (error)
{
    printl("Kirin SuperTank bootstrap fatal: " + error);
    KirinSuperTankBootstrapStatus = "exception";
}
