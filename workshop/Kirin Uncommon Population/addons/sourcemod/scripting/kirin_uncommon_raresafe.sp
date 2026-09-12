#include <sourcemod>
#include <sdktools>

#pragma semicolon 1
#pragma newdecls required

public Plugin myinfo =
{
    name = "Kirin Uncommon Population RareSafe",
    author = "Kirin / Codex",
    description = "Loads the protected CrashSafe VScript lottery and provides chat spawn commands.",
    version = "2.1.0",
    url = ""
};

static const char g_CustomModels[][] =
{
    "models/kirin_uncommon/arsonist/ku_arsonist.mdl",
    "models/kirin_uncommon/cultist/ku_cultist.mdl",
    "models/kirin_uncommon/corpse_eater/ku_corpse_eater.mdl",
    "models/kirin_uncommon/kamikaze/ku_kamikaze.mdl",
    "models/kirin_uncommon/paramedic/ku_paramedic.mdl",
    "models/kirin_uncommon/park_ranger/ku_park_ranger.mdl",
    "models/kirin_uncommon/prisoner/ku_prisoner.mdl",
    "models/kirin_uncommon/scientist/ku_scientist.mdl",
    "models/kirin_uncommon/sewer_worker/ku_sewer_worker.mdl",
    "models/kirin_uncommon/soldier/ku_soldier.mdl"
};

Handle g_BootstrapTimer = null;

public void OnPluginStart()
{
    RegAdminCmd("sm_ku_arsonist", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_cultist", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_corpseeater", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_kamikaze", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_paramedic", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_ranger", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_prisoner", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_scientist", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_sewer", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_soldier", Command_Spawn, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_random", Command_Random, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_status", Command_Status, ADMFLAG_CHEATS);
    RegAdminCmd("sm_ku_reload", Command_Reload, ADMFLAG_ROOT);
    RegAdminCmd("sm_ku_help", Command_Help, ADMFLAG_CHEATS);
    HookEvent("round_start", Event_RoundStart, EventHookMode_PostNoCopy);

    char map[PLATFORM_MAX_PATH];
    GetCurrentMap(map, sizeof(map));
    if (map[0] != '\0' && AllModelsPrecached()) ScheduleBootstrap(1.0);
}

public void OnMapStart()
{
    for (int i = 0; i < sizeof(g_CustomModels); i++)
    {
        if (FileExists(g_CustomModels[i], true)) PrecacheModel(g_CustomModels[i], true);
        else LogError("Missing RareSafe model: %s", g_CustomModels[i]);
    }
    ScheduleBootstrap(1.0);
}

public void OnMapEnd()
{
    g_BootstrapTimer = null;
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    ScheduleBootstrap(0.75);
}

void ScheduleBootstrap(float delay)
{
    if (g_BootstrapTimer != null)
    {
        delete g_BootstrapTimer;
        g_BootstrapTimer = null;
    }
    g_BootstrapTimer = CreateTimer(delay, Timer_Bootstrap, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_Bootstrap(Handle timer)
{
    g_BootstrapTimer = null;
    if (!AllModelsPrecached())
    {
        LogError("RareSafe models are not precached. Install/enable the VPK, then change map.");
        return Plugin_Stop;
    }
    char code[] = "if (!(\"KirinUncommonController\" in getroottable())) IncludeScript(\"kirin_uncommon_population/bootstrap.nut\", getroottable()); else { ::KirinUncommonController.ReloadSettings(true); ::KirinUncommonController.Start(); }";
    if (!RunVScript(code, -1)) LogError("RareSafe bootstrap failed. Verify the VPK is installed.");
    return Plugin_Stop;
}

public Action Command_Spawn(int client, int args)
{
    if (!RequireModelsReady(client)) return Plugin_Handled;
    char command[64], kind[32];
    GetCmdArg(0, command, sizeof(command));

    if (StrEqual(command, "sm_ku_arsonist")) strcopy(kind, sizeof(kind), "arsonist");
    else if (StrEqual(command, "sm_ku_cultist")) strcopy(kind, sizeof(kind), "cultist");
    else if (StrEqual(command, "sm_ku_corpseeater")) strcopy(kind, sizeof(kind), "corpse_eater");
    else if (StrEqual(command, "sm_ku_kamikaze")) strcopy(kind, sizeof(kind), "kamikaze");
    else if (StrEqual(command, "sm_ku_paramedic")) strcopy(kind, sizeof(kind), "paramedic");
    else if (StrEqual(command, "sm_ku_ranger")) strcopy(kind, sizeof(kind), "park_ranger");
    else if (StrEqual(command, "sm_ku_prisoner")) strcopy(kind, sizeof(kind), "prisoner");
    else if (StrEqual(command, "sm_ku_scientist")) strcopy(kind, sizeof(kind), "scientist");
    else if (StrEqual(command, "sm_ku_sewer")) strcopy(kind, sizeof(kind), "sewer_worker");
    else if (StrEqual(command, "sm_ku_soldier")) strcopy(kind, sizeof(kind), "soldier");
    else return Plugin_Handled;

    char code[384];
    Format(code, sizeof(code), "if (!(\"KirinUncommonController\" in getroottable())) IncludeScript(\"kirin_uncommon_population/bootstrap.nut\", getroottable()); if (\"KirinUncommonController\" in getroottable()) ::KirinUncommonController.ManualSpawn(\"%s\", %d);", kind, client);
    if (!RunVScript(code, client)) ReplyToCommand(client, "[Kirin Uncommon] Controller belum siap.");
    return Plugin_Handled;
}

public Action Command_Random(int client, int args)
{
    if (!RequireModelsReady(client)) return Plugin_Handled;
    char code[384];
    Format(code, sizeof(code), "if (!(\"KirinUncommonController\" in getroottable())) IncludeScript(\"kirin_uncommon_population/bootstrap.nut\", getroottable()); if (\"KirinUncommonController\" in getroottable()) ::KirinUncommonController.ManualSpawnRandom(%d);", client);
    if (!RunVScript(code, client)) ReplyToCommand(client, "[Kirin Uncommon] Controller belum siap.");
    return Plugin_Handled;
}

public Action Command_Status(int client, int args)
{
    if (!RequireModelsReady(client)) return Plugin_Handled;
    char code[384];
    Format(code, sizeof(code), "if (!(\"KirinUncommonController\" in getroottable())) IncludeScript(\"kirin_uncommon_population/bootstrap.nut\", getroottable()); if (\"KirinUncommonController\" in getroottable()) ::KirinUncommonController.Status(%d);", client);
    if (!RunVScript(code, client)) ReplyToCommand(client, "[Kirin Uncommon] Controller belum siap.");
    return Plugin_Handled;
}

public Action Command_Reload(int client, int args)
{
    if (!RequireModelsReady(client)) return Plugin_Handled;
    char code[] = "if (!(\"KirinUncommonController\" in getroottable())) IncludeScript(\"kirin_uncommon_population/bootstrap.nut\", getroottable()); else { ::KirinUncommonController.ReloadSettings(true); ::KirinUncommonController.Restart(); }";
    if (RunVScript(code, client)) ReplyToCommand(client, "[Kirin Uncommon] RareSafe settings dimuat semula.");
    else ReplyToCommand(client, "[Kirin Uncommon] Reload gagal.");
    return Plugin_Handled;
}

public Action Command_Help(int client, int args)
{
    ReplyToCommand(client, "[Kirin Uncommon] !ku_arsonist !ku_cultist !ku_corpseeater !ku_kamikaze !ku_paramedic");
    ReplyToCommand(client, "[Kirin Uncommon] !ku_ranger !ku_prisoner !ku_scientist !ku_sewer !ku_soldier !ku_random !ku_status");
    return Plugin_Handled;
}

bool AllModelsPrecached()
{
    for (int i = 0; i < sizeof(g_CustomModels); i++)
        if (!IsModelPrecached(g_CustomModels[i])) return false;
    return true;
}

bool RequireModelsReady(int client)
{
    if (AllModelsPrecached()) return true;
    ReplyToCommand(client, "[Kirin Uncommon] Model belum precache. Pastikan VPK aktif, kemudian tukar map.");
    return false;
}

bool RunVScript(const char[] code, int activator)
{
    int script = CreateEntityByName("logic_script");
    if (script == -1 || !IsValidEntity(script)) return false;
    DispatchSpawn(script);
    ActivateEntity(script);
    SetVariantString(code);
    int caller = (activator > 0 && activator <= MaxClients && IsClientInGame(activator)) ? activator : -1;
    bool success = AcceptEntityInput(script, "RunScriptCode", caller, caller);
    AcceptEntityInput(script, "Kill");
    return success;
}
