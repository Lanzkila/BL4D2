// ============================================================================
// KIRIN CRAZY BOOMER BRIDGE v30
// Adapted from the Kirin SuperTank integration contract.
// Console/menu can probe this file without knowing internal ability code.
// ============================================================================

if ("KirinCrazyBoomerBridgeVersion" in getroottable())
    KirinCrazyBoomerBridgeVersion = 30;
else
    ::KirinCrazyBoomerBridgeVersion <- 30;

if (!("KirinCrazyBoomerRuntimeInitialized" in getroottable()))
    ::KirinCrazyBoomerRuntimeInitialized <- false;

::KirinCB_CoreReady <- function()
{
    return ("CrazySI" in getroottable()) &&
           ("CrazyBoomer" in getroottable()) &&
           ("CrazyBoomerConfig" in getroottable()) &&
           ("CrazySIEvents" in getroottable()) &&
           ::CrazyBoomer.TypesReady && ::CrazyBoomer.LogicReady &&
           ::CrazyBoomer.AbilitiesReady && ::CrazyBoomer.EventsReady;
};

::KirinCB_LateInit <- function()
{
    if (!::KirinCB_CoreReady()) return false;
    try
    {
        if (!::CrazyBoomerConfig.Loaded) ::CrazyBoomerConfig.Init(::CrazyBoomer.Types);
        ::CrazyBoomer.ENABLED = ::CrazyBoomerConfig.Enable;
        ::CrazyBoomer.ANNOUNCE_TYPE = ::CrazyBoomerConfig.Announce_Type;
        if (!::CrazySI.RuntimeStarted) ::CrazySI.Start();
        ::KirinCrazyBoomerRuntimeInitialized = ::CrazySI.RuntimeReady();
        return ::KirinCrazyBoomerRuntimeInitialized;
    }
    catch (e)
    {
        printl("[Kirin CrazyBoomer Bridge] LateInit: " + e);
        return false;
    }
};

::KirinCB_RuntimeReady <- function()
{
    if (!::KirinCB_CoreReady()) return false;
    if (!::CrazySI.RuntimeReady()) return ::KirinCB_LateInit();
    return true;
};

::KirinCB_ForceNextType <- function(typeId)
{
    if (!::KirinCB_RuntimeReady()) return false;
    return ::CrazyBoomer.ForceNextType(typeId);
};

::KirinCB_ClearForcedType <- function()
{
    if (!::KirinCB_RuntimeReady()) return false;
    ::CrazyBoomer.ClearForcedType();
    return true;
};

::KirinCB_ApplyType <- function(playerOrIndex, typeId = 0)
{
    if (!::KirinCB_RuntimeReady()) return false;
    if (typeId < 0 || (typeId > 0 && !(typeId in ::CrazyBoomer.Types))) return false;
    local p = ::CrazySI.SafePlayer(playerOrIndex);
    if (!::CrazyBoomer.IsBoomer(p)) return false;
    ::CrazyBoomer.ApplyType(p, typeId);
    return true;
};

::KirinCB_ReloadConfig <- function()
{
    if (!::KirinCB_RuntimeReady()) return false;
    return ::CrazyBoomer.ReloadConfig();
};

::KirinCB_Rescan <- function()
{
    if (!::KirinCB_RuntimeReady()) return 0;
    return ::CrazyBoomer.Rescan();
};

::KirinCB_Status <- function()
{
    if (!("CrazyBoomerIntegration" in getroottable())) return "integration_missing";
    return ::CrazyBoomerIntegration.Print();
};
