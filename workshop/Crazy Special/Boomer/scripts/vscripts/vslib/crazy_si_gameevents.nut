// CrazySI 3.0 raw engine event adapter. FULL VSLib still owns wrappers/timers.
// Independent collection follows working SuperTank; do not subscribe twice via
// Notifications, which would reroll a spawn or fire the same death ability twice.
if (!("CrazySIEvents" in getroottable()))
::CrazySIEvents <- { VERSION = "3.0", Modules = {}, Ready = false, Serials = {}, Serial = 0 };
::CrazySIEvents.RegisterModule <- function(name, module) { ::CrazySIEvents.Modules[name] <- module; return true; };
::CrazySIEvents.Dispatch <- function(name, args)
{
    foreach (key, module in ::CrazySIEvents.Modules)
    {
        if (module == null || !(name in module)) continue;
        local callargs = [module]; callargs.extend(args);
        try { module[name].acall(callargs); }
        catch (e) { ::CrazySI.Error(key + "." + name + ": " + e); }
    }
};
::CrazySIEvents.Player <- function(params, key)
{
    try
    {
        local raw = null;
        if (key in params && params[key].tointeger() > 0) raw = GetPlayerFromUserID(params[key].tointeger());
        // Environmental/entity damage events can report attackerentid instead
        // of a player userid. Match FULL VSLib's event resolution contract.
        if (raw == null && key == "attacker" && "attackerentid" in params && params.attackerentid.tointeger() > 0)
            raw = Ent(params.attackerentid.tointeger());
        if (raw != null && raw.IsPlayer()) return ::CrazySI.SafePlayer(raw);
    }
    catch (e) {}
    return null;
};
::CrazySIEvents.NewLife <- function(player)
{
    if (player == null) return 0;
    local idx = player.GetIndex();
    ::CrazySIEvents.Serials[idx] <- ++::CrazySIEvents.Serial;
    return ::CrazySIEvents.Serial;
};
::CrazySIEvents.GetLife <- function(player)
{
    if (player == null) return 0;
    local idx = player.GetIndex();
    return (idx in ::CrazySIEvents.Serials) ? ::CrazySIEvents.Serials[idx] : 0;
};
::CrazySIEvents.PostSpawn <- function(data)
{
    if (!::CrazyBoomer.RoundActive || data.epoch != ::CrazyBoomer.RoundSerial) return false;
    local player = ::CrazySI.SafePlayer(data.entity);
    if (player == null || !player.IsEntityValid() || ::CrazySIEvents.GetLife(player) != data.life) return false;
    ::CrazySIEvents.Dispatch("OnPostSpawn", [player, data.params]);
    return false;
};
::CrazySIEvents.Spawn <- function(params)
{
    local player = ::CrazySIEvents.Player(params, "userid");
    if (player == null) return;
    ::CrazySIEvents.NewLife(player);
    ::CrazySIEvents.Dispatch("OnNewLife", [player, params]);
    ::CrazySIEvents.Dispatch("OnSpawn", [player, params]);
    local data = { entity = player.GetBaseEntity(), life = ::CrazySIEvents.GetLife(player), epoch = ::CrazyBoomer.RoundSerial, params = params };
    // Engine health/ghost state may settle after the actual spawn event.
    foreach (delay in [0.15, 0.5, 1.0]) ::VSLib.Timers.AddTimer(delay, false, ::CrazySIEvents.PostSpawn, data);
};
if (!("Raw" in ::CrazySIEvents))
{
    ::CrazySIEvents.Raw <-
    {
        OnGameEvent_player_spawn = function(p) { ::CrazySIEvents.Spawn(p); },
        OnGameEvent_player_hurt = function(p)
        {
            ::CrazySIEvents.Dispatch("OnHurt", [::CrazySIEvents.Player(p, "userid"), ::CrazySIEvents.Player(p, "attacker"), p]);
        },
        OnGameEvent_player_now_it = function(p)
        {
            ::CrazySIEvents.Dispatch("OnPlayerVomited", [::CrazySIEvents.Player(p, "userid"), ::CrazySIEvents.Player(p, "attacker"), p]);
        },
        OnGameEvent_ability_use = function(p)
        {
            ::CrazySIEvents.Dispatch("OnAbilityUsed", [::CrazySIEvents.Player(p, "userid"), ("ability" in p) ? p.ability : "", p]);
        },
        OnGameEvent_player_death = function(p)
        {
            ::CrazySIEvents.Dispatch("OnDeath", [::CrazySIEvents.Player(p, "userid"), ::CrazySIEvents.Player(p, "attacker"), p]);
        },
        OnGameEvent_player_disconnect = function(p)
        {
            local player = ::CrazySIEvents.Player(p, "userid");
            ::CrazySIEvents.Dispatch("OnPlayerLeft", [player, "", "", p]);
            if (player != null) ::CrazySIEvents.NewLife(player);
        },
        OnGameEvent_player_team = function(p)
        {
            local player = ::CrazySIEvents.Player(p, "userid");
            if (player == null) return;
            ::CrazySIEvents.NewLife(player);
            ::CrazySIEvents.Dispatch("OnNewLife", [player, p]);
        },
        OnGameEvent_player_bot_replace = function(p)
        {
            ::CrazySIEvents.Dispatch("OnBotReplacedPlayer", [::CrazySIEvents.Player(p, "player"), ::CrazySIEvents.Player(p, "bot"), p]);
        },
        OnGameEvent_bot_player_replace = function(p)
        {
            ::CrazySIEvents.Dispatch("OnPlayerReplacedBot", [::CrazySIEvents.Player(p, "player"), ::CrazySIEvents.Player(p, "bot"), p]);
        },
        OnGameEvent_ghost_spawn = function(p)
        {
            ::CrazySIEvents.Dispatch("OnRespawning", [::CrazySIEvents.Player(p, "userid"), p]);
        },
        OnGameEvent_round_start = function(p)
        {
            ::CrazySIEvents.Dispatch("OnRoundStart", []);
            ::CrazySI.Start();
            ::KirinCB_EnsureWatchdog();
        },
        OnGameEvent_round_start_post_nav = function(p)
        {
            ::CrazySIEvents.Dispatch("OnPostNav", []);
            ::CrazySIPrecache.Run();
            ::CrazySI.Start();
            ::KirinCB_EnsureWatchdog();
        },
        OnGameEvent_round_end = function(p) { ::CrazySIEvents.Dispatch("OnRoundEnd", [0, 0, "", 0, p]); },
        OnGameEvent_mission_lost = function(p) { ::CrazySIEvents.Dispatch("OnRoundEnd", [0, 0, "", 0, p]); },
        OnGameEvent_map_transition = function(p) { ::CrazySIEvents.Dispatch("OnMapEnd", []); },
        OnGameEvent_finale_vehicle_leaving = function(p) { ::CrazySIEvents.Dispatch("OnMapEnd", []); }
    };
    __CollectEventCallbacks(::CrazySIEvents.Raw, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
}
::CrazySIEvents.Ready = true;
printl("[CrazySI] raw lifecycle adapter ready");
