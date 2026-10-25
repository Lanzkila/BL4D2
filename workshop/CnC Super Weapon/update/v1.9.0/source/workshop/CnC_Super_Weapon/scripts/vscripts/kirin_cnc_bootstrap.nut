// -----------------------------------------------------------------------------
// Kirin CnC Runtime Bootstrap v2
// -----------------------------------------------------------------------------
// Uses a unique filename so Kirin Menu can initialize CnC even when another
// addon owns the shared scriptedmode_addon.nut hook.
// -----------------------------------------------------------------------------

local KirinCnCBootstrapRoot = getroottable();

local KirinCnCSetBootstrapStatus = function(value)
{
    if ("KirinCnCBootstrapStatus" in KirinCnCBootstrapRoot)
        KirinCnCBootstrapRoot.KirinCnCBootstrapStatus = value;
    else
        KirinCnCBootstrapRoot.KirinCnCBootstrapStatus <- value;
};

local KirinCnCFindBootstrapScope = function(symbol)
{
    if (
        ("g_ModeScript" in KirinCnCBootstrapRoot) &&
        KirinCnCBootstrapRoot.g_ModeScript != null &&
        (symbol in KirinCnCBootstrapRoot.g_ModeScript)
    )
    {
        return KirinCnCBootstrapRoot.g_ModeScript;
    }

    if (symbol in KirinCnCBootstrapRoot)
        return KirinCnCBootstrapRoot;

    if (
        ("DirectorScript" in KirinCnCBootstrapRoot) &&
        KirinCnCBootstrapRoot.DirectorScript != null &&
        (symbol in KirinCnCBootstrapRoot.DirectorScript)
    )
    {
        return KirinCnCBootstrapRoot.DirectorScript;
    }

    return null;
};

if (
    !("g_ModeScript" in KirinCnCBootstrapRoot) ||
    KirinCnCBootstrapRoot.g_ModeScript == null
)
{
    KirinCnCSetBootstrapStatus("mode_not_ready");
}
else
{
    local coreScope = KirinCnCFindBootstrapScope("KirinCnCStartRuntime");

    if (coreScope == null)
    {
        IncludeScript("cncweapons", KirinCnCBootstrapRoot.g_ModeScript);
        coreScope = KirinCnCFindBootstrapScope("KirinCnCStartRuntime");
    }

    if (coreScope == null)
    {
        KirinCnCSetBootstrapStatus("core_missing");
    }
    else
    {
        local ready=coreScope.KirinCnCStartRuntime();
        if (!ready) KirinCnCSetBootstrapStatus("runtime_failed");

        if (!("KirinCnCBridgeVersion" in KirinCnCBootstrapRoot) || KirinCnCBootstrapRoot.KirinCnCBridgeVersion<6)
            IncludeScript("kirin_cnc_bridge", coreScope);

        if (ready && "KirinCnCLaunch" in KirinCnCBootstrapRoot)
            KirinCnCSetBootstrapStatus("ready");
        else if (!ready)
            KirinCnCSetBootstrapStatus("runtime_failed");
        else
            KirinCnCSetBootstrapStatus("bridge_missing");
    }
}

