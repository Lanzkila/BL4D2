// CrazySI 3.0: FULL VSLib scheduler with keepalive, heartbeat and recovery.
if (!("CrazySI" in getroottable()))
::CrazySI <-
{
    VERSION = "3.0", BUILD = "CrazyBoomer-3.1.0", THINK_INTERVAL = 0.25,
    Modules = {}, ModuleOrder = [], RuntimeStarted = false,
    LastHeartbeat = -999.0, LastError = "", NextErrorLog = 0.0, Recoveries = 0, FullVSLib = true
};
::CrazySI.Log <- function(msg) { printl("[CrazySI] " + msg); };
::CrazySI.Error <- function(msg)
{
    ::CrazySI.LastError = msg.tostring();
    if (Time() >= ::CrazySI.NextErrorLog)
    {
        printl("[CrazySI ERROR] " + msg);
        ::CrazySI.NextErrorLog = Time() + 5.0;
    }
};
::CrazySI.SafePlayer <- function(value)
{
    if (value == null) return null;
    try
    {
        if (typeof value == "integer") value = Ent(value);
        if (value == null) return null;
        return ::VSLib.Player(value);
    }
    catch (e) { return null; }
};
::CrazySI.RegisterModule <- function(name, module)
{
    local key = name.tostring();
    if (!(key in ::CrazySI.Modules)) ::CrazySI.ModuleOrder.append(key);
    ::CrazySI.Modules[key] <- module;
    return true;
};
::CrazySI.UnregisterModule <- function(name) { if (name in ::CrazySI.Modules) delete ::CrazySI.Modules[name]; };
::CrazySI.GetModule <- function(name) { return (name in ::CrazySI.Modules) ? ::CrazySI.Modules[name] : null; };
::CrazySI.GlobalThink <- function(params)
{
    ::CrazySI.LastHeartbeat = Time();
    foreach (name in clone ::CrazySI.ModuleOrder)
    {
        if (!(name in ::CrazySI.Modules)) continue;
        local module = ::CrazySI.Modules[name];
        if (module == null || !("Think" in module)) continue;
        try { module.Think(params); }
        catch (e) { ::CrazySI.Error(name + " Think: " + e); }
    }
    return true;
};
::CrazySI.EnsureTimerEntity <- function()
{
    local timers = ::VSLib.Timers;
    try { if ("_thinkTimer" in timers && timers._thinkTimer != null && timers._thinkTimer.IsValid()) return true; } catch (e) {}
    local ent = SpawnEntityFromTable("info_target", { targetname = "vslib_timer" });
    if (ent == null) return false;
    ent.ValidateScriptScope();
    ent.GetScriptScope().ThinkTimer <- timers._thinkFunc;
    AddThinkToEnt(ent, "ThinkTimer");
    timers._thinkTimer <- ent;
    ::CrazySI.Recoveries++;
    return true;
};
::CrazySI.Start <- function()
{
    if (!::CrazySI.EnsureTimerEntity()) return false;
    // Ordinary VSLib timers are cleared on shutdown. Keep the SI loop alive.
    ::VSLib.Timers.AddTimerByName("CrazySI_GlobalThink", ::CrazySI.THINK_INTERVAL,
        true, ::CrazySI.GlobalThink, null, TIMER_FLAG_KEEPALIVE);
    ::CrazySI.RuntimeStarted = true;
    ::CrazySI.LastHeartbeat = Time();
    return true;
};
::CrazySI.Stop <- function()
{
    ::VSLib.Timers.RemoveTimerByName("CrazySI_GlobalThink");
    ::CrazySI.RuntimeStarted = false;
};
::CrazySI.RuntimeReady <- function()
{
    if (!::CrazySI.RuntimeStarted || !("CrazySIEvents" in getroottable()) || !::CrazySIEvents.Ready || ::CrazySI.Modules.len() == 0) return false;
    if (!("CrazySIDamage" in getroottable()) || !::CrazySIDamage.IsHookReady()) return false;
    local timers = ::VSLib.Timers;
    if (!("CrazySI_GlobalThink" in timers.TimersID)) return false;
    if (!(timers.TimersID.CrazySI_GlobalThink in timers.TimersList)) return false;
    try { return timers._thinkTimer != null && timers._thinkTimer.IsValid(); } catch (e) { return false; }
};
::CrazySI.Status <- function()
{
    printl("[CrazySI] " + ::CrazySI.BUILD + " runtime=" + ::CrazySI.RuntimeReady() + " heartbeat=" + ::CrazySI.LastHeartbeat + " recoveries=" + ::CrazySI.Recoveries);
    if (::CrazySI.LastError != "") printl("[CrazySI] last error: " + ::CrazySI.LastError);
};
