// Official FULL VSLib 5.0, lowercase paths. Reuse a complete existing library
// (including SuperTank's) to preserve its shared classes and event registrations.
local root = getroottable();
if (!("VSLib" in root)) ::VSLib <- { GlobalCache = {}, GlobalCacheSession = {} };
IncludeScript("vslib/crazy_boomer_constants", root);
local modules = [
    ["EasyLogic", "easylogic"], ["Utils", "utils"], ["Timers", "timer"],
    ["Entity", "entity"], ["Player", "player"], ["FileIO", "fileio"],
    ["HUD", "hud"], ["ResponseRules", "responserules"], ["RandomItemSpawner", "randomitemspawner"]
];
foreach (row in modules)
{
    if (!(row[0] in ::VSLib)) IncludeScript("vslib/" + row[1], root);
    if (!(row[0] in ::VSLib)) throw "VSLib module missing: " + row[0];
}
if (!("Notifications" in ::VSLib.EasyLogic)) throw "VSLib Notifications missing";
::__VSLIB_VERSION__ <- 5.0;
::KirinCB_RefreshVSLibBindings <- function()
{
::CrazyBoomerVSLib <- ::VSLib;
::CrazyBoomerTimers <- ::VSLib.Timers;
::CrazyBoomerNotifications <- ::VSLib.EasyLogic.Notifications;
::CrazyBoomerPlayers <- ::VSLib.EasyLogic.Players;
::CrazySIVSLib <- ::VSLib;
::CrazySITimers <- ::VSLib.Timers;
::CrazySINotifications <- ::VSLib.EasyLogic.Notifications;
::CrazySIPlayers <- ::VSLib.EasyLogic.Players;
::CrazySIUtils <- ::VSLib.Utils;
return true;
};
::KirinCB_RefreshVSLibBindings();
::CrazySIFullVSLib <- true;
printl("[Crazy Boomer] full VSLib: 9/9 modules available");
