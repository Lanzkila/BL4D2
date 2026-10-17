// Generated from K/Kirin Generator.sp at a24268b593edba86a511d60161aaa0debb4eb491
// Kirin Menu Part 2: all module symbols prefixed to avoid cross-module conflicts.







#define KMGEN_PLUGIN_VERSION "1.0.5"
#define KMGEN_MAX_OBJECTIVES 16
#define KMGEN_MAX_GASCANS_PER_OBJECTIVE 32
#define KMGEN_GENERATOR_MODEL_COUNT 6
#define KMGEN_DEFAULT_GENERATOR_MODEL 0
#define KMGEN_INDICATOR_SPRITE "sprites/glow01.vmt"
#define KMGEN_BEAM_SPRITE "materials/sprites/laserbeam.vmt"
#define KMGEN_FUEL_SOUND "buttons/button14.wav"
#define KMGEN_ONLINE_SOUND "buttons/button3.wav"
#define KMGEN_BOT_STATE_IDLE 0
#define KMGEN_BOT_STATE_TO_CAN 1
#define KMGEN_BOT_STATE_TO_GENERATOR 2
#define KMGEN_DATA_FOLDER "data/kirin_generator_objective"
#define KMGEN_INVALID_REF INVALID_ENT_REFERENCE

char KMGEN_g_sGeneratorModels[KMGEN_GENERATOR_MODEL_COUNT][PLATFORM_MAX_PATH] =
{
    "models/props_vehicles/generatortrailer01.mdl",
    "models/props_canal/generator01.mdl",
    "models/props_canal/generator02.mdl",
    "models/props_equipment/diesel_pump.mdl",
    "models/props_equipment/gas_pump.mdl",
    "models/props_unique/generator_switch_01.mdl"
};

char KMGEN_g_sGeneratorModelNames[KMGEN_GENERATOR_MODEL_COUNT][48] =
{
    "Generator Trailer",
    "Industrial Generator 01",
    "Industrial Generator 02",
    "Diesel Pump",
    "Gas Pump",
    "Generator Switch Unit"
};

bool KMGEN_g_bGeneratorModelAvailable[KMGEN_GENERATOR_MODEL_COUNT];



ConVar KMGEN_g_cvEnabled;


ConVar KMGEN_g_cvDefaultRequired;
ConVar KMGEN_g_cvDefaultExtra;
ConVar KMGEN_g_cvDefaultRadius;
ConVar KMGEN_g_cvUseRadius;
ConVar KMGEN_g_cvStartupDelay;
ConVar KMGEN_g_cvHordeMode;
ConVar KMGEN_g_cvGascanGlow;
ConVar KMGEN_g_cvGeneratorGlow;
ConVar KMGEN_g_cvAutoReplaceCans;
ConVar KMGEN_g_cvMoveGateDistance;
ConVar KMGEN_g_cvAllowOutsideCans;
ConVar KMGEN_g_cvAnnounce;
ConVar KMGEN_g_cvBotRunner;
ConVar KMGEN_g_cvBotMaxRunners;
ConVar KMGEN_g_cvBotPickupRadius;
ConVar KMGEN_g_cvBotInsertRadius;
ConVar KMGEN_g_cvGeneratorEffects;

bool KMGEN_g_bUsed[KMGEN_MAX_OBJECTIVES];
float KMGEN_g_vOrigin[KMGEN_MAX_OBJECTIVES][3];
float KMGEN_g_vAngles[KMGEN_MAX_OBJECTIVES][3];
int KMGEN_g_iRequired[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iExtra[KMGEN_MAX_OBJECTIVES];
float KMGEN_g_fCanRadius[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iProgress[KMGEN_MAX_OBJECTIVES];
bool KMGEN_g_bComplete[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iGeneratorRef[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iGateRef[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iGascanRefs[KMGEN_MAX_OBJECTIVES][KMGEN_MAX_GASCANS_PER_OBJECTIVE];
int KMGEN_g_iGascanCount[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iGateMode[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iHordeMask[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iGeneration[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iGeneratorModel[KMGEN_MAX_OBJECTIVES];
int KMGEN_g_iIndicatorRef[KMGEN_MAX_OBJECTIVES];

char KMGEN_g_sGateTarget[KMGEN_MAX_OBJECTIVES][64];
char KMGEN_g_sGateClass[KMGEN_MAX_OBJECTIVES][64];
char KMGEN_g_sGateModel[KMGEN_MAX_OBJECTIVES][PLATFORM_MAX_PATH];
float KMGEN_g_vGateOrigin[KMGEN_MAX_OBJECTIVES][3];

int KMGEN_g_iSelected[MAXPLAYERS + 1];
int KMGEN_g_iLastButtons[MAXPLAYERS + 1];
int KMGEN_g_iBotState[MAXPLAYERS + 1];
int KMGEN_g_iBotObjective[MAXPLAYERS + 1];
int KMGEN_g_iBotTargetCanRef[MAXPLAYERS + 1];
float KMGEN_g_fBotNextCommand[MAXPLAYERS + 1];
char KMGEN_g_sMap[64];
Handle KMGEN_g_hMaintenance = null;
Handle KMGEN_g_hBotThink = null;
int KMGEN_g_iBeamSprite = -1;

// Remember the last visible page for each menu and each client,
// matching the DisplayMenuRemembered system used by Kirin Menu / Safezone.
StringMap KMGEN_g_mMenuPages[MAXPLAYERS + 1];

// Workers sleep with no enabled objective and resume on create/load/reset.
bool KMGEN_RuntimeNeeded()
{
    if (!KMGEN_g_cvEnabled.BoolValue) return false;
    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
        if (KMGEN_g_bUsed[i]) return true;
    return false;
}

void KMGEN_RuntimeRefresh()
{
    bool needed = KMGEN_RuntimeNeeded();
    if (needed && KMGEN_g_hMaintenance == null)
        KMGEN_g_hMaintenance = CreateTimer(3.0, KMGEN_Timer_Maintenance, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    else if (!needed && KMGEN_g_hMaintenance != null)
    {
        delete KMGEN_g_hMaintenance;
        KMGEN_g_hMaintenance = null;
    }

    if (needed && KMGEN_g_cvBotRunner.BoolValue)
    {
        if (KMGEN_g_hBotThink == null)
            KMGEN_g_hBotThink = CreateTimer(0.5, KMGEN_Timer_BotFuelThink, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
    else if (KMGEN_g_hBotThink != null)
    {
        delete KMGEN_g_hBotThink;
        KMGEN_g_hBotThink = null;
    }
}

public void KMGEN_RuntimeConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    KMGEN_RuntimeRefresh();
}

public void KMGEN_OnPluginStart()
{
    KMGEN_g_cvEnabled = CreateConVar("kirin_gen_enabled", "1", "Enable Kirin Generator Objective.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMGEN_g_cvDefaultRequired = CreateConVar("kirin_gen_required", "5", "Default gascans required.", FCVAR_NOTIFY, true, 1.0, true, 24.0);
    KMGEN_g_cvDefaultExtra = CreateConVar("kirin_gen_extra", "2", "Default extra random gascans.", FCVAR_NOTIFY, true, 0.0, true, 16.0);
    KMGEN_g_cvDefaultRadius = CreateConVar("kirin_gen_can_radius", "650.0", "Default random gascan spawn radius.", FCVAR_NOTIFY, true, 100.0, true, 3000.0);
    KMGEN_g_cvUseRadius = CreateConVar("kirin_gen_use_radius", "135.0", "Maximum distance to insert a gascan.", FCVAR_NOTIFY, true, 50.0, true, 300.0);
    KMGEN_g_cvStartupDelay = CreateConVar("kirin_gen_startup_delay", "6.0", "Delay after final gascan before gate opens.", FCVAR_NOTIFY, true, 0.0, true, 60.0);
    KMGEN_g_cvHordeMode = CreateConVar("kirin_gen_horde_mode", "1", "0=None, 1=first+half+final, 2=every can, 3=half+final, 4=final only.", FCVAR_NOTIFY, true, 0.0, true, 4.0);
    KMGEN_g_cvGascanGlow = CreateConVar("kirin_gen_gascan_glow", "1", "Glow objective gascans.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMGEN_g_cvGeneratorGlow = CreateConVar("kirin_gen_generator_glow", "1", "Glow generator based on progress.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMGEN_g_cvAutoReplaceCans = CreateConVar("kirin_gen_replace_destroyed_cans", "1", "Replace destroyed cans if too few remain to finish objective.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMGEN_g_cvMoveGateDistance = CreateConVar("kirin_gen_gate_move_distance", "220.0", "Distance generic linked gate moves upward in Move mode.", FCVAR_NOTIFY, true, 32.0, true, 1000.0);
    KMGEN_g_cvAllowOutsideCans = CreateConVar("kirin_gen_allow_outside_gascans", "0", "Allow any gascan, not only objective-spawned cans.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMGEN_g_cvAnnounce = CreateConVar("kirin_gen_announce", "1", "Announce objective progress to chat.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMGEN_g_cvBotRunner = CreateConVar("kirin_gen_bot_runner", "1", "1=Survivor bots automatically fetch objective gascans and return them to the generator.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMGEN_g_cvBotMaxRunners = CreateConVar("kirin_gen_bot_max_runners", "2", "Maximum survivor bots assigned as fuel runners at one time.", FCVAR_NOTIFY, true, 1.0, true, 8.0);
    KMGEN_g_cvBotPickupRadius = CreateConVar("kirin_gen_bot_pickup_radius", "85.0", "Distance where a fuel-runner bot picks up its reserved gascan.", FCVAR_NOTIFY, true, 32.0, true, 220.0);
    KMGEN_g_cvBotInsertRadius = CreateConVar("kirin_gen_bot_insert_radius", "150.0", "Distance where a fuel-runner bot auto-inserts its gascan at the generator.", FCVAR_NOTIFY, true, 50.0, true, 320.0);
    KMGEN_g_cvGeneratorEffects = CreateConVar("kirin_gen_effects", "1", "1=Generator indicator, fuel sparks/rings and startup/online effects.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    AutoExecConfig(true, "kirin_generator_objective");
    KMGEN_g_cvEnabled.AddChangeHook(KMGEN_RuntimeConVarChanged);
    KMGEN_g_cvBotRunner.AddChangeHook(KMGEN_RuntimeConVarChanged);

    RegAdminCmd("sm_kgo", KMGEN_Command_Menu, ADMFLAG_CHEATS, "Open Kirin Generator Objective menu.");
    RegAdminCmd("sm_generator", KMGEN_Command_Menu, ADMFLAG_CHEATS, "Open Kirin Generator Objective menu.");
    RegAdminCmd("sm_kgo_spawn", KMGEN_Command_Spawn, ADMFLAG_CHEATS, "sm_kgo_spawn [required] [extra] [radius]");
    RegAdminCmd("sm_kgo_select", KMGEN_Command_Select, ADMFLAG_CHEATS, "sm_kgo_select <id>");
    RegAdminCmd("sm_kgo_link", KMGEN_Command_LinkGate, ADMFLAG_CHEATS, "Link selected generator to aimed gate/entity.");
    RegAdminCmd("sm_kgo_gatemode", KMGEN_Command_GateMode, ADMFLAG_CHEATS, "sm_kgo_gatemode <auto|open|disable|move>");
    RegAdminCmd("sm_kgo_rotate", KMGEN_Command_Rotate, ADMFLAG_CHEATS, "sm_kgo_rotate <degrees>");
    RegAdminCmd("sm_kgo_reset", KMGEN_Command_Reset, ADMFLAG_CHEATS, "Reset selected objective.");
    RegAdminCmd("sm_kgo_delete", KMGEN_Command_Delete, ADMFLAG_CHEATS, "Delete selected objective.");
    RegAdminCmd("sm_kgo_save", KMGEN_Command_Save, ADMFLAG_CHEATS, "Save all objectives for current map.");
    RegAdminCmd("sm_kgo_reload", KMGEN_Command_Reload, ADMFLAG_CHEATS, "Reload current map objectives from disk.");
    RegAdminCmd("sm_kgo_status", KMGEN_Command_Status, ADMFLAG_CHEATS, "Show status of selected objective.");
    RegAdminCmd("sm_kgo_open", KMGEN_Command_TestOpen, ADMFLAG_CHEATS, "Test opening the linked gate.");
    RegAdminCmd("sm_kgo_cans", KMGEN_Command_RespawnCans, ADMFLAG_CHEATS, "Respawn cans for selected objective.");
    RegAdminCmd("sm_kgo_bots", KMGEN_Command_BotRunner, ADMFLAG_CHEATS, "sm_kgo_bots <0|1> - toggle Bot Fuel Runner.");
    RegAdminCmd("sm_kgo_model", KMGEN_Command_GeneratorModel, ADMFLAG_CHEATS, "sm_kgo_model <1-6> - select generator prop for selected objective.");
    RegAdminCmd("sm_kgo_effects", KMGEN_Command_Effects, ADMFLAG_CHEATS, "sm_kgo_effects <0|1> - toggle generator effects.");

    HookEvent("round_start", KMGEN_Event_RoundStart, EventHookMode_PostNoCopy);
    HookEvent("round_end", KMGEN_Event_RoundEnd, EventHookMode_PostNoCopy);
    HookEvent("map_transition", KMGEN_Event_RoundEnd, EventHookMode_PostNoCopy);

    KMGEN_EnsureDataFolder();
    KMGEN_ResetAllMemory();

    // Support late plugin load: initialize menu-page memory for clients
    // that are already connected.
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client))
            KMGEN_ResetGeneratorMenuPages(client);
    }
}

public void KMGEN_OnClientPutInServer(int client)
{
    KMGEN_ResetGeneratorMenuPages(client);
}

public void KMGEN_OnMapStart()
{
    GetCurrentMap(KMGEN_g_sMap, sizeof(KMGEN_g_sMap));
    KMGEN_PrecacheGeneratorAssets();

    KMGEN_CleanupRuntimeEntities();
    KMGEN_ResetAllMemory();
    KMGEN_LoadMapObjectives();
    KMGEN_RuntimeRefresh();

    CreateTimer(1.0, KMGEN_Timer_RebuildAfterMapStart, _, TIMER_FLAG_NO_MAPCHANGE);

    KMGEN_RuntimeRefresh();
}

public void KMGEN_OnMapEnd()
{
    if (KMGEN_g_hMaintenance != null)
    {
        delete KMGEN_g_hMaintenance;
        KMGEN_g_hMaintenance = null;
    }
    if (KMGEN_g_hBotThink != null)
    {
        delete KMGEN_g_hBotThink;
        KMGEN_g_hBotThink = null;
    }

    KMGEN_ResetAllBotFuelRunners();
    KMGEN_CleanupRuntimeEntities();
}

public void KMGEN_OnClientDisconnect(int client)
{
    KMGEN_ResetBotFuelRunner(client, false);
    KMGEN_g_iSelected[client] = -1;
    KMGEN_g_iLastButtons[client] = 0;

    if (KMGEN_g_mMenuPages[client] != null)
    {
        delete KMGEN_g_mMenuPages[client];
        KMGEN_g_mMenuPages[client] = null;
    }
}

public void KMGEN_Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    if (!KMGEN_g_cvEnabled.BoolValue)
        return;

    CreateTimer(1.0, KMGEN_Timer_RoundRebuild, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void KMGEN_Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    KMGEN_ResetAllBotFuelRunners();
    KMGEN_CleanupRuntimeEntities();
}

public Action KMGEN_Timer_RebuildAfterMapStart(Handle timer)
{
    if (KMGEN_g_cvEnabled.BoolValue)
        KMGEN_RebuildAllObjectives(true);
    return Plugin_Stop;
}

public Action KMGEN_Timer_RoundRebuild(Handle timer)
{
    if (!KMGEN_g_cvEnabled.BoolValue)
        return Plugin_Stop;

    KMGEN_CleanupRuntimeEntities();
    KMGEN_RebuildAllObjectives(true);
    return Plugin_Stop;
}

public Action KMGEN_Timer_Maintenance(Handle timer)
{
    if (!KMGEN_RuntimeNeeded())
    {
        KMGEN_g_hMaintenance = null;
        return Plugin_Stop;
    }

    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (!KMGEN_g_bUsed[i])
            continue;

        if (!KMGEN_IsValidRefEntity(KMGEN_g_iGeneratorRef[i]))
            KMGEN_SpawnGenerator(i);

        if (KMGEN_g_bComplete[i] || !KMGEN_g_cvAutoReplaceCans.BoolValue)
            continue;

        int remaining = KMGEN_g_iRequired[i] - KMGEN_g_iProgress[i];
        if (remaining <= 0)
            continue;

        int valid = KMGEN_CountValidObjectiveCans(i);
        while (valid < remaining && KMGEN_g_iGascanCount[i] < KMGEN_MAX_GASCANS_PER_OBJECTIVE)
        {
            if (!KMGEN_SpawnOneRandomGascan(i))
                break;
            valid++;
        }
    }

    return Plugin_Continue;
}

public Action KMGEN_Timer_BotFuelThink(Handle timer)
{
    if (!KMGEN_RuntimeNeeded() || !KMGEN_g_cvBotRunner.BoolValue)
    {
        KMGEN_g_hBotThink = null;
        return Plugin_Stop;
    }
    KMGEN_ProcessBotFuelRunners();
    return Plugin_Continue;
}

public Action KMGEN_OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon)
{
    if (!KMGEN_g_cvEnabled.BoolValue || !KMGEN_IsSurvivor(client) || !IsPlayerAlive(client))
    {
        KMGEN_g_iLastButtons[client] = buttons;
        return Plugin_Continue;
    }

    bool pressedUse = ((buttons & IN_USE) != 0) && ((KMGEN_g_iLastButtons[client] & IN_USE) == 0);
    KMGEN_g_iLastButtons[client] = buttons;

    if (!pressedUse)
        return Plugin_Continue;

    KMGEN_TryInsertGascan(client);
    return Plugin_Continue;
}

public Action KMGEN_Command_Menu(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    KMGEN_ShowMainMenu(client);
    return Plugin_Handled;
}

public Action KMGEN_Command_Spawn(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int required = KMGEN_g_cvDefaultRequired.IntValue;
    int extra = KMGEN_g_cvDefaultExtra.IntValue;
    float radius = KMGEN_g_cvDefaultRadius.FloatValue;

    if (args >= 1)
    {
        char value[32];
        GetCmdArg(1, value, sizeof(value));
        required = KMGEN_ClampInt(StringToInt(value), 1, 24);
    }
    if (args >= 2)
    {
        char value[32];
        GetCmdArg(2, value, sizeof(value));
        extra = KMGEN_ClampInt(StringToInt(value), 0, 16);
    }
    if (args >= 3)
    {
        char value[32];
        GetCmdArg(3, value, sizeof(value));
        radius = KMGEN_ClampFloat(StringToFloat(value), 100.0, 3000.0);
    }

    int total = required + extra;
    if (total > KMGEN_MAX_GASCANS_PER_OBJECTIVE)
        extra = KMGEN_MAX_GASCANS_PER_OBJECTIVE - required;

    float pos[3], ang[3];
    if (!KMGEN_GetPlacementPoint(client, pos, ang))
    {
        ReplyToCommand(client, "[Kirin Generator] Tidak dapat cari posisi spawn yang sesuai.");
        return Plugin_Handled;
    }

    int obj = KMGEN_CreateObjective(pos, ang, required, extra, radius);
    if (obj == -1)
    {
        ReplyToCommand(client, "[Kirin Generator] Had maksimum %d objective sudah dicapai.", KMGEN_MAX_OBJECTIVES);
        return Plugin_Handled;
    }

    KMGEN_g_iSelected[client] = obj;
    KMGEN_SpawnObjectiveRuntime(obj, true);
    KMGEN_SaveMapObjectives();

    ReplyToCommand(client, "[Kirin Generator] Objective #%d dibuat. Need %d | Extra %d | Radius %.0f.", obj + 1, required, extra, radius);
    ReplyToCommand(client, "[Kirin Generator] Aim pagar/entity kemudian guna sm_kgo_link.");
    return Plugin_Handled;
}

public Action KMGEN_Command_Select(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    if (args < 1)
    {
        KMGEN_ShowObjectiveSelectMenu(client);
        return Plugin_Handled;
    }

    char arg[16];
    GetCmdArg(1, arg, sizeof(arg));
    int obj = StringToInt(arg) - 1;
    if (!KMGEN_IsValidObjective(obj))
    {
        ReplyToCommand(client, "[Kirin Generator] Objective ID tidak sah.");
        return Plugin_Handled;
    }

    KMGEN_g_iSelected[client] = obj;
    KMGEN_PrintObjectiveStatus(client, obj);
    return Plugin_Handled;
}

public Action KMGEN_Command_LinkGate(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return Plugin_Handled;

    int entity = GetClientAimTarget(client, false);
    if (!KMGEN_IsValidNonClientEntity(entity))
    {
        ReplyToCommand(client, "[Kirin Generator] Aim tepat pada pagar/door/entity yang mahu dibuka.");
        return Plugin_Handled;
    }

    KMGEN_LinkGateEntity(obj, entity);
    KMGEN_SecureLinkedGate(obj);
    KMGEN_SaveMapObjectives();

    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));
    ReplyToCommand(client, "[Kirin Generator] Objective #%d linked ke entity %d (%s).", obj + 1, entity, classname);
    return Plugin_Handled;
}

public Action KMGEN_Command_GateMode(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return Plugin_Handled;

    if (args < 1)
    {
        char modeName[16];
        KMGEN_GetGateModeName(KMGEN_g_iGateMode[obj], modeName, sizeof(modeName));
        ReplyToCommand(client, "[Kirin Generator] Gate mode sekarang: %s", modeName);
        ReplyToCommand(client, "Usage: sm_kgo_gatemode <auto|open|disable|move>");
        return Plugin_Handled;
    }

    char mode[32];
    GetCmdArg(1, mode, sizeof(mode));
    if (StrEqual(mode, "auto", false)) KMGEN_g_iGateMode[obj] = 0;
    else if (StrEqual(mode, "open", false)) KMGEN_g_iGateMode[obj] = 1;
    else if (StrEqual(mode, "disable", false)) KMGEN_g_iGateMode[obj] = 2;
    else if (StrEqual(mode, "move", false)) KMGEN_g_iGateMode[obj] = 3;
    else
    {
        ReplyToCommand(client, "[Kirin Generator] Mode tidak sah: auto/open/disable/move.");
        return Plugin_Handled;
    }

    KMGEN_SecureLinkedGate(obj);
    KMGEN_SaveMapObjectives();
    char modeName[16];
    KMGEN_GetGateModeName(KMGEN_g_iGateMode[obj], modeName, sizeof(modeName));
    ReplyToCommand(client, "[Kirin Generator] Gate mode #%d = %s.", obj + 1, modeName);
    return Plugin_Handled;
}

public Action KMGEN_Command_Rotate(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return Plugin_Handled;

    float add = 15.0;
    if (args >= 1)
    {
        char value[32];
        GetCmdArg(1, value, sizeof(value));
        add = StringToFloat(value);
    }

    KMGEN_g_vAngles[obj][1] = KMGEN_NormalizeYaw(KMGEN_g_vAngles[obj][1] + add);
    int generator = EntRefToEntIndex(KMGEN_g_iGeneratorRef[obj]);
    if (generator != INVALID_ENT_REFERENCE && IsValidEntity(generator))
        TeleportEntity(generator, NULL_VECTOR, KMGEN_g_vAngles[obj], NULL_VECTOR);

    KMGEN_SaveMapObjectives();
    ReplyToCommand(client, "[Kirin Generator] Objective #%d rotated %.1f degrees. Yaw=%.1f", obj + 1, add, KMGEN_g_vAngles[obj][1]);
    return Plugin_Handled;
}

public Action KMGEN_Command_Reset(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return Plugin_Handled;

    KMGEN_ResetObjectiveRuntime(obj, true);
    ReplyToCommand(client, "[Kirin Generator] Objective #%d reset.", obj + 1);
    return Plugin_Handled;
}

public Action KMGEN_Command_Delete(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return Plugin_Handled;

    KMGEN_RemoveObjectiveRuntime(obj);
    KMGEN_ClearObjective(obj);
    KMGEN_RuntimeRefresh();
    KMGEN_SaveMapObjectives();
    KMGEN_g_iSelected[client] = -1;

    ReplyToCommand(client, "[Kirin Generator] Objective #%d dipadam.", obj + 1);
    return Plugin_Handled;
}

public Action KMGEN_Command_Save(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    KMGEN_SaveMapObjectives();
    ReplyToCommand(client, "[Kirin Generator] Semua objective map %s disimpan.", KMGEN_g_sMap);
    return Plugin_Handled;
}

public Action KMGEN_Command_Reload(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    KMGEN_CleanupRuntimeEntities();
    KMGEN_ResetAllMemory();
    KMGEN_LoadMapObjectives();
    KMGEN_RebuildAllObjectives(true);
    KMGEN_g_iSelected[client] = -1;

    ReplyToCommand(client, "[Kirin Generator] Config map %s direload.", KMGEN_g_sMap);
    return Plugin_Handled;
}

public Action KMGEN_Command_Status(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, false);
    if (obj == -1)
    {
        KMGEN_ShowObjectiveSelectMenu(client);
        return Plugin_Handled;
    }

    KMGEN_PrintObjectiveStatus(client, obj);
    return Plugin_Handled;
}

public Action KMGEN_Command_TestOpen(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return Plugin_Handled;

    if (KMGEN_OpenLinkedGate(obj))
        ReplyToCommand(client, "[Kirin Generator] Test gate #%d dijalankan.", obj + 1);
    else
        ReplyToCommand(client, "[Kirin Generator] Linked gate tidak ditemui / belum linked.");

    return Plugin_Handled;
}

public Action KMGEN_Command_RespawnCans(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return Plugin_Handled;

    KMGEN_RemoveObjectiveGascans(obj);
    if (!KMGEN_g_bComplete[obj])
        KMGEN_SpawnObjectiveGascans(obj, KMGEN_g_iRequired[obj] - KMGEN_g_iProgress[obj] + KMGEN_g_iExtra[obj]);

    ReplyToCommand(client, "[Kirin Generator] Gascan objective #%d direspawn.", obj + 1);
    return Plugin_Handled;
}

public Action KMGEN_Command_BotRunner(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    bool enabled = KMGEN_g_cvBotRunner.BoolValue;
    if (args >= 1)
    {
        char value[16];
        GetCmdArg(1, value, sizeof(value));
        enabled = StringToInt(value) != 0;
    }
    else
    {
        enabled = !enabled;
    }

    KMGEN_g_cvBotRunner.SetBool(enabled);
    if (!enabled)
        KMGEN_ResetAllBotFuelRunners();

    ReplyToCommand(client, "[Kirin Generator] Bot Fuel Runner: %s", enabled ? "ON" : "OFF");
    return Plugin_Handled;
}

public Action KMGEN_Command_Effects(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    bool enabled = KMGEN_g_cvGeneratorEffects.BoolValue;
    if (args >= 1)
    {
        char value[16];
        GetCmdArg(1, value, sizeof(value));
        enabled = StringToInt(value) != 0;
    }
    else
    {
        enabled = !enabled;
    }

    KMGEN_g_cvGeneratorEffects.SetBool(enabled);
    KMGEN_RefreshAllGeneratorIndicators();
    ReplyToCommand(client, "[Kirin Generator] Generator Effects: %s", enabled ? "ON" : "OFF");
    return Plugin_Handled;
}

public Action KMGEN_Command_GeneratorModel(int client, int args)
{
    if (!KMGEN_IsValidAdminClient(client))
        return Plugin_Handled;

    int obj = KMGEN_GetSelectedObjective(client, false);
    if (obj == -1)
    {
        KMGEN_ShowObjectiveSelectMenu(client);
        return Plugin_Handled;
    }

    if (args < 1)
    {
        KMGEN_ShowGeneratorModelMenu(client);
        return Plugin_Handled;
    }

    char arg[16];
    GetCmdArg(1, arg, sizeof(arg));
    int model = StringToInt(arg) - 1;
    if (model < 0 || model >= KMGEN_GENERATOR_MODEL_COUNT || !KMGEN_g_bGeneratorModelAvailable[model])
    {
        ReplyToCommand(client, "[Kirin Generator] Model tidak sah / tidak tersedia. Guna sm_kgo_model tanpa nombor untuk menu.");
        return Plugin_Handled;
    }

    KMGEN_g_iGeneratorModel[obj] = model;
    KMGEN_SpawnGenerator(obj);
    KMGEN_SaveMapObjectives();
    ReplyToCommand(client, "[Kirin Generator] Generator #%d model = %s", obj + 1, KMGEN_g_sGeneratorModelNames[model]);
    return Plugin_Handled;
}

// ============================================================================
// MENU PAGE MEMORY
// ============================================================================
// Same behavior as Kirin Menu / Safezone:
// - remember the first item of the page the client was viewing
// - restore that page when the same menu is displayed again
// - use only the first title line as the stable menu key because the second
//   line often contains dynamic generator status/progress.
void KMGEN_GetGeneratorMenuPageMemoryKey(Menu menu, char[] key, int maxlen)
{
    menu.GetTitle(key, maxlen);

    int newline = FindCharInString(key, '\n');
    if (newline != -1)
        key[newline] = '\0';
}

void KMGEN_RememberGeneratorMenuPage(int client, Menu menu, int item)
{
    if (client <= 0 || client > MaxClients || KMGEN_g_mMenuPages[client] == null || item < 0)
        return;

    char key[128];
    KMGEN_GetGeneratorMenuPageMemoryKey(menu, key, sizeof(key));

    int pageStart = GetMenuSelectionPosition();
    KMGEN_g_mMenuPages[client].SetValue(key, pageStart, true);
}

void KMGEN_DisplayGeneratorMenuRemembered(int client, Menu menu)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client) || KMGEN_g_mMenuPages[client] == null)
    {
        menu.Display(client, MENU_TIME_FOREVER);
        return;
    }

    char key[128];
    KMGEN_GetGeneratorMenuPageMemoryKey(menu, key, sizeof(key));

    int pageStart = 0;
    if (KMGEN_g_mMenuPages[client].GetValue(key, pageStart))
    {
        int itemCount = menu.ItemCount;
        if (itemCount <= 0)
        {
            menu.Display(client, MENU_TIME_FOREVER);
            return;
        }

        // Menu content can change between displays, so never restore an
        // invalid item offset.
        if (pageStart < 0 || pageStart >= itemCount)
            pageStart = 0;

        menu.DisplayAt(client, pageStart, MENU_TIME_FOREVER);
        return;
    }

    menu.Display(client, MENU_TIME_FOREVER);
}

void KMGEN_ResetGeneratorMenuPages(int client)
{
    if (client <= 0 || client > MaxClients)
        return;

    if (KMGEN_g_mMenuPages[client] != null)
        delete KMGEN_g_mMenuPages[client];

    KMGEN_g_mMenuPages[client] = new StringMap();
}

void KMGEN_ShowMainMenu(int client)
{
    Menu menu = new Menu(KMGEN_MenuHandler_Main);

    int obj = KMGEN_GetSelectedObjective(client, false);
    if (obj != -1)
    {
        menu.SetTitle("Kirin Generator Objective\nSelected #%d | Fuel %d/%d | %s", obj + 1, KMGEN_g_iProgress[obj], KMGEN_g_iRequired[obj], KMGEN_g_bComplete[obj] ? "COMPLETE" : "ACTIVE");
    }
    else
    {
        menu.SetTitle("Kirin Generator Objective\nNo objective selected");
    }

    menu.AddItem("spawn", "Spawn New Generator");
    menu.AddItem("select", "Select Objective");
    menu.AddItem("link", "Link Aimed Gate");
    menu.AddItem("mode", "Cycle Gate Mode");
    menu.AddItem("rotate", "Rotate Generator +15°");
    menu.AddItem("cans", "Respawn Random Gascans");

    char botText[96];
    Format(botText, sizeof(botText), "Bot Fuel Runner: %s", KMGEN_g_cvBotRunner.BoolValue ? "ON" : "OFF");
    menu.AddItem("bots", botText);

    char effectText[96];
    Format(effectText, sizeof(effectText), "Generator Effects: %s", KMGEN_g_cvGeneratorEffects.BoolValue ? "ON" : "OFF");
    menu.AddItem("effects", effectText);

    menu.AddItem("model", "Generator Model / Prop");
    menu.AddItem("reset", "Reset Objective");
    menu.AddItem("open", "Test Open Gate");
    menu.AddItem("status", "Show Status");
    menu.AddItem("save", "Save All");
    menu.AddItem("delete", "Delete Selected");
    menu.ExitBackButton = true;
    KMGEN_DisplayGeneratorMenuRemembered(client, menu);
}

public int KMGEN_MenuHandler_Main(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KM2_Tools(client, KM2_GENERATOR);
        return 0;
    }
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }
    if (action != MenuAction_Select)
        return 0;

    KMGEN_RememberGeneratorMenuPage(client, menu, item);

    char info[32];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "spawn"))
    {
        FakeClientCommand(client, "sm_kgo_spawn");
    }
    else if (StrEqual(info, "select"))
    {
        KMGEN_ShowObjectiveSelectMenu(client);
        return 0;
    }
    else
    {
        int obj = KMGEN_GetSelectedObjective(client, true);
        if (obj == -1)
        {
            KMGEN_ShowMainMenu(client);
            return 0;
        }

        if (StrEqual(info, "link")) FakeClientCommand(client, "sm_kgo_link");
        else if (StrEqual(info, "mode"))
        {
            KMGEN_g_iGateMode[obj] = (KMGEN_g_iGateMode[obj] + 1) % 4;
            KMGEN_SaveMapObjectives();
            char modeName[16];
            KMGEN_GetGateModeName(KMGEN_g_iGateMode[obj], modeName, sizeof(modeName));
            PrintToChat(client, "[Kirin Generator] Gate mode #%d = %s", obj + 1, modeName);
        }
        else if (StrEqual(info, "rotate")) FakeClientCommand(client, "sm_kgo_rotate 15");
        else if (StrEqual(info, "cans")) FakeClientCommand(client, "sm_kgo_cans");
        else if (StrEqual(info, "bots")) FakeClientCommand(client, "sm_kgo_bots");
        else if (StrEqual(info, "effects")) FakeClientCommand(client, "sm_kgo_effects");
        else if (StrEqual(info, "model"))
        {
            KMGEN_ShowGeneratorModelMenu(client);
            return 0;
        }
        else if (StrEqual(info, "reset")) FakeClientCommand(client, "sm_kgo_reset");
        else if (StrEqual(info, "open")) FakeClientCommand(client, "sm_kgo_open");
        else if (StrEqual(info, "status")) FakeClientCommand(client, "sm_kgo_status");
        else if (StrEqual(info, "save")) FakeClientCommand(client, "sm_kgo_save");
        else if (StrEqual(info, "delete")) FakeClientCommand(client, "sm_kgo_delete");
    }

    if (IsClientInGame(client))
        KMGEN_ShowMainMenu(client);

    return 0;
}

void KMGEN_ShowObjectiveSelectMenu(int client)
{
    Menu menu = new Menu(KMGEN_MenuHandler_SelectObjective);
    menu.SetTitle("Select Generator Objective");

    int count = 0;
    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (!KMGEN_g_bUsed[i])
            continue;

        char info[16], text[128];
        IntToString(i, info, sizeof(info));
        Format(text, sizeof(text), "#%d | Fuel %d/%d | %s", i + 1, KMGEN_g_iProgress[i], KMGEN_g_iRequired[i], KMGEN_g_bComplete[i] ? "COMPLETE" : "ACTIVE");
        menu.AddItem(info, text);
        count++;
    }

    if (count == 0)
        menu.AddItem("none", "No objectives on this map", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    KMGEN_DisplayGeneratorMenuRemembered(client, menu);
}

public int KMGEN_MenuHandler_SelectObjective(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KMGEN_ShowMainMenu(client);
        return 0;
    }
    if (action != MenuAction_Select)
        return 0;

    KMGEN_RememberGeneratorMenuPage(client, menu, item);

    char info[16];
    menu.GetItem(item, info, sizeof(info));
    int obj = StringToInt(info);
    if (KMGEN_IsValidObjective(obj))
    {
        KMGEN_g_iSelected[client] = obj;
        KMGEN_PrintObjectiveStatus(client, obj);
    }

    KMGEN_ShowMainMenu(client);
    return 0;
}

void KMGEN_ShowGeneratorModelMenu(int client)
{
    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return;

    Menu menu = new Menu(KMGEN_MenuHandler_GeneratorModel);
    menu.SetTitle("Generator Model\nSelected #%d | Current: %s", obj + 1, KMGEN_g_sGeneratorModelNames[KMGEN_g_iGeneratorModel[obj]]);

    for (int i = 0; i < KMGEN_GENERATOR_MODEL_COUNT; i++)
    {
        char info[16];
        IntToString(i, info, sizeof(info));

        char text[96];
        Format(text, sizeof(text), "%d. %s%s", i + 1, KMGEN_g_sGeneratorModelNames[i], i == KMGEN_g_iGeneratorModel[obj] ? " [CURRENT]" : "");
        menu.AddItem(info, text, KMGEN_g_bGeneratorModelAvailable[i] ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    KMGEN_DisplayGeneratorMenuRemembered(client, menu);
}

public int KMGEN_MenuHandler_GeneratorModel(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KMGEN_ShowMainMenu(client);
        return 0;
    }
    if (action != MenuAction_Select)
        return 0;

    KMGEN_RememberGeneratorMenuPage(client, menu, item);

    int obj = KMGEN_GetSelectedObjective(client, true);
    if (obj == -1)
        return 0;

    char info[16];
    menu.GetItem(item, info, sizeof(info));
    int model = StringToInt(info);
    if (model >= 0 && model < KMGEN_GENERATOR_MODEL_COUNT && KMGEN_g_bGeneratorModelAvailable[model])
    {
        KMGEN_g_iGeneratorModel[obj] = model;
        KMGEN_SpawnGenerator(obj);
        KMGEN_SaveMapObjectives();
        PrintToChat(client, "[Kirin Generator] Generator #%d model = %s", obj + 1, KMGEN_g_sGeneratorModelNames[model]);
    }

    KMGEN_ShowGeneratorModelMenu(client);
    return 0;
}

void KMGEN_TryInsertGascan(int client)
{
    int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (!KMGEN_IsValidNonClientEntity(weapon))
        return;

    char classname[64];
    GetEntityClassname(weapon, classname, sizeof(classname));
    if (!StrEqual(classname, "weapon_gascan", false))
        return;

    int obj = KMGEN_FindNearestUsableObjective(client);
    if (obj == -1 || KMGEN_g_bComplete[obj])
        return;

    if (!KMGEN_g_cvAllowOutsideCans.BoolValue)
    {
        int owner = KMGEN_FindGascanObjective(weapon);
        if (owner == -1)
        {
            PrintToChat(client, "[Kirin Generator] Gascan ini bukan gascan objective.");
            return;
        }
        if (owner != obj)
        {
            PrintToChat(client, "[Kirin Generator] Gascan ini milik Generator #%d.", owner + 1);
            return;
        }
    }

    KMGEN_InsertGascanIntoObjective(client, obj, weapon, false);
}

void KMGEN_InsertGascanIntoObjective(int client, int obj, int weapon, bool fromBot)
{
    if (!KMGEN_IsValidObjective(obj) || KMGEN_g_bComplete[obj] || !KMGEN_IsValidNonClientEntity(weapon))
        return;

    KMGEN_ConsumeTrackedGascan(weapon);
    AcceptEntityInput(weapon, "Kill");

    KMGEN_g_iProgress[obj]++;
    if (KMGEN_g_iProgress[obj] > KMGEN_g_iRequired[obj])
        KMGEN_g_iProgress[obj] = KMGEN_g_iRequired[obj];

    KMGEN_UpdateGeneratorGlow(obj);
    KMGEN_PlayFuelInsertEffects(obj);
    KMGEN_HandleHordeProgress(obj);

    if (KMGEN_g_cvAnnounce.BoolValue)
    {
        if (fromBot && client > 0 && IsClientInGame(client))
        {
            char name[64];
            GetClientName(client, name, sizeof(name));
            PrintToChatAll("[Kirin Generator] %s delivered fuel to Generator #%d: %d/%d", name, obj + 1, KMGEN_g_iProgress[obj], KMGEN_g_iRequired[obj]);
        }
        else
        {
            PrintToChatAll("[Kirin Generator] Generator #%d: Fuel %d/%d", obj + 1, KMGEN_g_iProgress[obj], KMGEN_g_iRequired[obj]);
        }
    }

    if (KMGEN_g_iProgress[obj] >= KMGEN_g_iRequired[obj])
        KMGEN_CompleteObjective(obj);
}

int KMGEN_FindNearestUsableObjective(int client)
{
    float playerPos[3];
    GetClientAbsOrigin(client, playerPos);
    int aim = GetClientAimTarget(client, false);

    float best = KMGEN_g_cvUseRadius.FloatValue;
    int bestObj = -1;

    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (!KMGEN_g_bUsed[i] || KMGEN_g_bComplete[i])
            continue;

        int gen = EntRefToEntIndex(KMGEN_g_iGeneratorRef[i]);
        if (gen != INVALID_ENT_REFERENCE && aim == gen)
            return i;

        float dist = GetVectorDistance(playerPos, KMGEN_g_vOrigin[i]);
        if (dist <= best)
        {
            best = dist;
            bestObj = i;
        }
    }

    return bestObj;
}

void KMGEN_HandleHordeProgress(int obj)
{
    int mode = KMGEN_g_cvHordeMode.IntValue;
    if (mode <= 0)
        return;

    bool first = (KMGEN_g_iProgress[obj] == 1);
    int halfPoint = RoundToCeil(float(KMGEN_g_iRequired[obj]) / 2.0);
    bool half = (KMGEN_g_iProgress[obj] >= halfPoint);
    bool final = (KMGEN_g_iProgress[obj] >= KMGEN_g_iRequired[obj]);

    if (mode == 2)
    {
        KMGEN_TriggerHorde(obj, "fuel inserted");
        return;
    }

    if (mode == 1 && first && (KMGEN_g_iHordeMask[obj] & 1) == 0)
    {
        KMGEN_g_iHordeMask[obj] |= 1;
        KMGEN_TriggerHorde(obj, "first fuel");
    }

    if ((mode == 1 || mode == 3) && half && !final && (KMGEN_g_iHordeMask[obj] & 2) == 0)
    {
        KMGEN_g_iHordeMask[obj] |= 2;
        KMGEN_TriggerHorde(obj, "half fuel");
    }

    if ((mode == 1 || mode == 3 || mode == 4) && final && (KMGEN_g_iHordeMask[obj] & 4) == 0)
    {
        KMGEN_g_iHordeMask[obj] |= 4;
        KMGEN_TriggerHorde(obj, "final fuel");
    }
}

void KMGEN_TriggerHorde(int obj, const char[] reason)
{
    int director = FindEntityByClassname(-1, "info_director");
    bool temporary = false;

    if (director == -1)
    {
        director = CreateEntityByName("info_director");
        if (director != -1)
        {
            DispatchSpawn(director);
            temporary = true;
        }
    }

    if (director != -1)
    {
        AcceptEntityInput(director, "PanicEvent");
        if (KMGEN_g_cvAnnounce.BoolValue)
            PrintToChatAll("[Kirin Generator] HORDE triggered at Generator #%d (%s).", obj + 1, reason);

        if (temporary)
            CreateTimer(1.0, KMGEN_Timer_KillEntityRef, EntIndexToEntRef(director), TIMER_FLAG_NO_MAPCHANGE);
    }
}

public Action KMGEN_Timer_KillEntityRef(Handle timer, any ref)
{
    int entity = EntRefToEntIndex(ref);
    if (entity != INVALID_ENT_REFERENCE && IsValidEntity(entity))
        AcceptEntityInput(entity, "Kill");
    return Plugin_Stop;
}

void KMGEN_CompleteObjective(int obj)
{
    if (KMGEN_g_bComplete[obj])
        return;

    KMGEN_g_bComplete[obj] = true;
    KMGEN_g_iGeneration[obj]++;
    KMGEN_RemoveObjectiveGascans(obj);
    KMGEN_UpdateGeneratorGlow(obj);
    KMGEN_StartGeneratorStartupEffects(obj);

    if (KMGEN_g_cvAnnounce.BoolValue)
        PrintToChatAll("[Kirin Generator] Generator #%d FULL. Starting generator...", obj + 1);

    DataPack pack = new DataPack();
    pack.WriteCell(obj);
    pack.WriteCell(KMGEN_g_iGeneration[obj]);
    CreateTimer(KMGEN_g_cvStartupDelay.FloatValue, KMGEN_Timer_OpenGateAfterStartup, pack, TIMER_FLAG_NO_MAPCHANGE | TIMER_DATA_HNDL_CLOSE);
}

public Action KMGEN_Timer_OpenGateAfterStartup(Handle timer, DataPack pack)
{
    pack.Reset();
    int obj = pack.ReadCell();
    int generation = pack.ReadCell();

    if (!KMGEN_IsValidObjective(obj) || !KMGEN_g_bComplete[obj] || KMGEN_g_iGeneration[obj] != generation)
        return Plugin_Stop;

    bool opened = KMGEN_OpenLinkedGate(obj);
    KMGEN_PlayGeneratorOnlineEffects(obj);
    if (KMGEN_g_cvAnnounce.BoolValue)
    {
        if (opened)
            PrintToChatAll("[Kirin Generator] Generator #%d ONLINE. Gate/Event TRIGGERED!", obj + 1);
        else
            PrintToChatAll("[Kirin Generator] Generator #%d ONLINE, tetapi linked gate tidak ditemui.", obj + 1);
    }

    return Plugin_Stop;
}

int KMGEN_CreateObjective(const float pos[3], const float ang[3], int required, int extra, float radius)
{
    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (KMGEN_g_bUsed[i])
            continue;

        KMGEN_ClearObjective(i);
        KMGEN_g_bUsed[i] = true;
        KMGEN_CopyVector(pos, KMGEN_g_vOrigin[i]);
        KMGEN_CopyVector(ang, KMGEN_g_vAngles[i]);
        KMGEN_g_iRequired[i] = required;
        KMGEN_g_iExtra[i] = extra;
        KMGEN_g_fCanRadius[i] = radius;
        KMGEN_g_iGateMode[i] = 0;
        KMGEN_g_iGeneratorModel[i] = KMGEN_DEFAULT_GENERATOR_MODEL;
        KMGEN_RuntimeRefresh();
        return i;
    }

    return -1;
}

void KMGEN_SpawnObjectiveRuntime(int obj, bool spawnCans)
{
    if (!KMGEN_IsValidObjective(obj))
        return;

    KMGEN_g_iProgress[obj] = 0;
    KMGEN_g_bComplete[obj] = false;
    KMGEN_g_iHordeMask[obj] = 0;
    KMGEN_g_iGeneration[obj]++;

    KMGEN_SpawnGenerator(obj);
    KMGEN_ReacquireGate(obj);
    KMGEN_SecureLinkedGate(obj);

    if (spawnCans)
        KMGEN_SpawnObjectiveGascans(obj, KMGEN_g_iRequired[obj] + KMGEN_g_iExtra[obj]);
}

void KMGEN_RebuildAllObjectives(bool spawnCans)
{
    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (KMGEN_g_bUsed[i])
            KMGEN_SpawnObjectiveRuntime(i, spawnCans);
    }
    KMGEN_RuntimeRefresh();
}

void KMGEN_ResetObjectiveRuntime(int obj, bool spawnCans)
{
    if (!KMGEN_IsValidObjective(obj))
        return;

    KMGEN_ResetBotsAssignedToObjective(obj);
    KMGEN_RestoreLinkedGate(obj);
    KMGEN_RemoveObjectiveRuntime(obj);
    KMGEN_SpawnObjectiveRuntime(obj, spawnCans);
}

void KMGEN_SpawnGenerator(int obj)
{
    if (!KMGEN_IsValidObjective(obj))
        return;

    int old = EntRefToEntIndex(KMGEN_g_iGeneratorRef[obj]);
    if (old != INVALID_ENT_REFERENCE && IsValidEntity(old))
        AcceptEntityInput(old, "Kill");

    KMGEN_RemoveGeneratorIndicator(obj);

    int entity = CreateEntityByName("prop_dynamic_override");
    if (entity == -1)
        return;

    int model = KMGEN_g_iGeneratorModel[obj];
    if (model < 0 || model >= KMGEN_GENERATOR_MODEL_COUNT || !KMGEN_g_bGeneratorModelAvailable[model])
        model = KMGEN_DEFAULT_GENERATOR_MODEL;
    KMGEN_g_iGeneratorModel[obj] = model;

    DispatchKeyValue(entity, "model", KMGEN_g_sGeneratorModels[model]);
    DispatchKeyValue(entity, "solid", "6");
    DispatchKeyValue(entity, "targetname", "kirin_generator_objective");
    DispatchSpawn(entity);
    ActivateEntity(entity);
    TeleportEntity(entity, KMGEN_g_vOrigin[obj], KMGEN_g_vAngles[obj], NULL_VECTOR);

    KMGEN_g_iGeneratorRef[obj] = EntIndexToEntRef(entity);
    KMGEN_SpawnGeneratorIndicator(obj);
    KMGEN_UpdateGeneratorGlow(obj);
}

void KMGEN_SpawnObjectiveGascans(int obj, int count)
{
    KMGEN_RemoveObjectiveGascans(obj);

    count = KMGEN_ClampInt(count, 0, KMGEN_MAX_GASCANS_PER_OBJECTIVE);
    for (int i = 0; i < count; i++)
        KMGEN_SpawnOneRandomGascan(obj);
}

bool KMGEN_SpawnOneRandomGascan(int obj)
{
    if (!KMGEN_IsValidObjective(obj) || KMGEN_g_iGascanCount[obj] >= KMGEN_MAX_GASCANS_PER_OBJECTIVE)
        return false;

    float pos[3];
    if (!KMGEN_FindRandomGroundPoint(obj, pos))
        return false;

    int gascan = CreateEntityByName("weapon_gascan");
    if (gascan == -1)
        return false;

    DispatchSpawn(gascan);
    TeleportEntity(gascan, pos, NULL_VECTOR, NULL_VECTOR);

    if (KMGEN_g_cvGascanGlow.BoolValue)
        KMGEN_ApplyGlow(gascan, 255, 180, 0, 900);

    KMGEN_g_iGascanRefs[obj][KMGEN_g_iGascanCount[obj]] = EntIndexToEntRef(gascan);
    KMGEN_g_iGascanCount[obj]++;
    return true;
}

bool KMGEN_FindRandomGroundPoint(int obj, float result[3])
{
    for (int attempt = 0; attempt < 24; attempt++)
    {
        float angle = GetRandomFloat(0.0, 360.0);
        float distance = GetRandomFloat(120.0, KMGEN_g_fCanRadius[obj]);
        float rad = DegToRad(angle);

        float start[3];
        start[0] = KMGEN_g_vOrigin[obj][0] + Cosine(rad) * distance;
        start[1] = KMGEN_g_vOrigin[obj][1] + Sine(rad) * distance;
        start[2] = KMGEN_g_vOrigin[obj][2] + 160.0;

        float end[3];
        end[0] = start[0];
        end[1] = start[1];
        end[2] = KMGEN_g_vOrigin[obj][2] - 500.0;

        Handle trace = TR_TraceRayFilterEx(start, end, MASK_SOLID, RayType_EndPoint, KMGEN_TraceFilter_IgnorePlayers);
        if (TR_DidHit(trace))
        {
            TR_GetEndPosition(result, trace);
            delete trace;
            result[2] += 10.0;

            if (!KMGEN_IsPointTooCloseToExistingCan(obj, result, 72.0))
                return true;
        }
        else
        {
            delete trace;
        }
    }

    return false;
}

public bool KMGEN_TraceFilter_IgnorePlayers(int entity, int contentsMask)
{
    if (entity >= 1 && entity <= MaxClients)
        return false;
    return true;
}

bool KMGEN_IsPointTooCloseToExistingCan(int obj, const float pos[3], float minDistance)
{
    for (int i = 0; i < KMGEN_g_iGascanCount[obj]; i++)
    {
        int entity = EntRefToEntIndex(KMGEN_g_iGascanRefs[obj][i]);
        if (entity == INVALID_ENT_REFERENCE || !IsValidEntity(entity))
            continue;

        float other[3];
        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", other);
        if (GetVectorDistance(pos, other) < minDistance)
            return true;
    }
    return false;
}

void KMGEN_LinkGateEntity(int obj, int entity)
{
    KMGEN_g_iGateRef[obj] = EntIndexToEntRef(entity);
    GetEntityClassname(entity, KMGEN_g_sGateClass[obj], sizeof(KMGEN_g_sGateClass[]));

    KMGEN_g_sGateTarget[obj][0] = '\0';
    if (HasEntProp(entity, Prop_Data, "m_iName"))
        GetEntPropString(entity, Prop_Data, "m_iName", KMGEN_g_sGateTarget[obj], sizeof(KMGEN_g_sGateTarget[]));

    KMGEN_g_sGateModel[obj][0] = '\0';
    if (HasEntProp(entity, Prop_Data, "m_ModelName"))
        GetEntPropString(entity, Prop_Data, "m_ModelName", KMGEN_g_sGateModel[obj], sizeof(KMGEN_g_sGateModel[]));

    GetEntPropVector(entity, Prop_Send, "m_vecOrigin", KMGEN_g_vGateOrigin[obj]);
}

bool KMGEN_ReacquireGate(int obj)
{
    if (!KMGEN_IsValidObjective(obj) || KMGEN_g_sGateClass[obj][0] == '\0')
        return false;

    int current = EntRefToEntIndex(KMGEN_g_iGateRef[obj]);
    if (current != INVALID_ENT_REFERENCE && IsValidEntity(current))
        return true;

    int entity = -1;
    int best = -1;
    float bestDistance = 256.0;

    while ((entity = FindEntityByClassname(entity, KMGEN_g_sGateClass[obj])) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        if (KMGEN_g_sGateTarget[obj][0] != '\0')
        {
            char target[64];
            target[0] = '\0';
            if (HasEntProp(entity, Prop_Data, "m_iName"))
                GetEntPropString(entity, Prop_Data, "m_iName", target, sizeof(target));

            if (StrEqual(target, KMGEN_g_sGateTarget[obj], true))
            {
                KMGEN_g_iGateRef[obj] = EntIndexToEntRef(entity);
                return true;
            }
        }

        if (KMGEN_g_sGateModel[obj][0] != '\0')
        {
            char model[PLATFORM_MAX_PATH];
            model[0] = '\0';
            if (HasEntProp(entity, Prop_Data, "m_ModelName"))
                GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));

            if (!StrEqual(model, KMGEN_g_sGateModel[obj], true))
                continue;
        }

        float pos[3];
        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", pos);
        float distance = GetVectorDistance(pos, KMGEN_g_vGateOrigin[obj]);
        if (distance < bestDistance)
        {
            bestDistance = distance;
            best = entity;
        }
    }

    if (best != -1)
    {
        KMGEN_g_iGateRef[obj] = EntIndexToEntRef(best);
        return true;
    }

    return false;
}

int KMGEN_FindEntityByTargetNameKGO(const char[] targetName)
{
    int maxEntities = GetMaxEntities();
    char name[128];

    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (!IsValidEntity(entity) || !HasEntProp(entity, Prop_Data, "m_iName"))
            continue;

        name[0] = '\0';
        GetEntPropString(entity, Prop_Data, "m_iName", name, sizeof(name));
        if (StrEqual(name, targetName, false))
            return entity;
    }

    return -1;
}

int KMGEN_FindAnyAliveSurvivorKGO()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && GetClientTeam(client) == 2 && IsPlayerAlive(client))
            return client;
    }
    return -1;
}

bool KMGEN_GetEntityOriginKGO(int entity, float origin[3])
{
    if (!IsValidEntity(entity))
        return false;

    if (HasEntProp(entity, Prop_Send, "m_vecOrigin"))
    {
        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", origin);
        return true;
    }

    if (HasEntProp(entity, Prop_Data, "m_vecOrigin"))
    {
        GetEntPropVector(entity, Prop_Data, "m_vecOrigin", origin);
        return true;
    }

    return false;
}

int KMGEN_FindNearestDocksTimedButtonKGO(int obj)
{
    int buttonIn = KMGEN_FindEntityByTargetNameKGO("tankdoorin_button");
    int buttonOut = KMGEN_FindEntityByTargetNameKGO("tankdoorout_button");

    if (buttonIn == -1)
        return buttonOut;
    if (buttonOut == -1)
        return buttonIn;

    float inPos[3];
    float outPos[3];
    if (!KMGEN_GetEntityOriginKGO(buttonIn, inPos))
        return buttonOut;
    if (!KMGEN_GetEntityOriginKGO(buttonOut, outPos))
        return buttonIn;

    float distIn = GetVectorDistance(KMGEN_g_vGateOrigin[obj], inPos);
    float distOut = GetVectorDistance(KMGEN_g_vGateOrigin[obj], outPos);
    return distIn <= distOut ? buttonIn : buttonOut;
}

bool KMGEN_TryTriggerOfficialMapGateKGO(int obj, int gate)
{
    char target[128];
    target[0] = '\0';

    if (HasEntProp(gate, Prop_Data, "m_iName"))
        GetEntPropString(gate, Prop_Data, "m_iName", target, sizeof(target));

    int activator = KMGEN_FindAnyAliveSurvivorKGO();

    // The Sacrifice - The Docks. These train doors are controlled by
    // func_button_timed entities. Trigger the authored timed sequence instead
    // of bypassing the event with a direct Open on the train door.
    if (StrEqual(KMGEN_g_sMap, "c7m1_docks", false))
    {
        int button = -1;

        if (StrEqual(target, "tankdoorin", false) || StrEqual(target, "tankdoorin_button", false))
            button = KMGEN_FindEntityByTargetNameKGO("tankdoorin_button");
        else if (StrEqual(target, "tankdoorout", false) || StrEqual(target, "tankdoorout_button", false))
            button = KMGEN_FindEntityByTargetNameKGO("tankdoorout_button");
        else
            button = KMGEN_FindNearestDocksTimedButtonKGO(obj);

        if (button > MaxClients && IsValidEntity(button))
        {
            AcceptEntityInput(button, "Unlock", activator, activator);
            AcceptEntityInput(button, "Press", activator, activator);

            if (KMGEN_g_cvAnnounce.BoolValue)
                PrintToChatAll("[Kirin Generator] The Docks timed train-door event triggered. Tunggu timer pintu siap.");
            return true;
        }
    }

    // Death Toll - Church Guy. Start the original church panic/button event;
    // do not force checkpoint_entrance open because the map owns its unlock.
    if (StrEqual(KMGEN_g_sMap, "c10m3_ranchhouse", false))
    {
        if (StrEqual(target, "checkpoint_entrance", false) ||
            StrEqual(target, "button_safedoor_PANIC", false))
        {
            int button = KMGEN_FindEntityByTargetNameKGO("button_safedoor_PANIC");
            if (button > MaxClients && IsValidEntity(button))
            {
                AcceptEntityInput(button, "Unlock", activator, activator);
                AcceptEntityInput(button, "Press", activator, activator);

                if (KMGEN_g_cvAnnounce.BoolValue)
                    PrintToChatAll("[Kirin Generator] Church Guy event triggered. Saferoom akan unlock ikut event asal.");
                return true;
            }
        }
    }

    return false;
}

bool KMGEN_OpenLinkedGate(int obj)
{
    if (!KMGEN_ReacquireGate(obj))
        return false;

    int gate = EntRefToEntIndex(KMGEN_g_iGateRef[obj]);
    if (gate == INVALID_ENT_REFERENCE || !IsValidEntity(gate))
        return false;

    // Official scripted doors must run their original map event first.
    if (KMGEN_TryTriggerOfficialMapGateKGO(obj, gate))
        return true;

    int mode = KMGEN_g_iGateMode[obj];
    char classname[64];
    GetEntityClassname(gate, classname, sizeof(classname));

    if (mode == 0)
    {
        if (StrContains(classname, "door", false) != -1 || StrEqual(classname, "func_movelinear", false))
            mode = 1;
        else
            mode = 3;
    }

    if (mode == 1)
    {
        AcceptEntityInput(gate, "Unlock");
        AcceptEntityInput(gate, "Open");
    }
    else if (mode == 2)
    {
        AcceptEntityInput(gate, "DisableCollision");
        AcceptEntityInput(gate, "Disable");
    }
    else if (mode == 3)
    {
        float pos[3];
        GetEntPropVector(gate, Prop_Send, "m_vecOrigin", pos);
        pos[2] += KMGEN_g_cvMoveGateDistance.FloatValue;
        TeleportEntity(gate, pos, NULL_VECTOR, NULL_VECTOR);
    }

    return true;
}

void KMGEN_SecureLinkedGate(int obj)
{
    if (!KMGEN_ReacquireGate(obj))
        return;

    int gate = EntRefToEntIndex(KMGEN_g_iGateRef[obj]);
    if (gate == INVALID_ENT_REFERENCE || !IsValidEntity(gate))
        return;

    char target[128];
    target[0] = '\0';
    if (HasEntProp(gate, Prop_Data, "m_iName"))
        GetEntPropString(gate, Prop_Data, "m_iName", target, sizeof(target));

    // Official scripted events: block the authored USE button until generator
    // completion. Do not hard-lock the map door itself because the map relay
    // owns that door's unlock/open sequence.
    if (StrEqual(KMGEN_g_sMap, "c7m1_docks", false))
    {
        int button = -1;

        if (StrEqual(target, "tankdoorin", false) || StrEqual(target, "tankdoorin_button", false))
            button = KMGEN_FindEntityByTargetNameKGO("tankdoorin_button");
        else if (StrEqual(target, "tankdoorout", false) || StrEqual(target, "tankdoorout_button", false))
            button = KMGEN_FindEntityByTargetNameKGO("tankdoorout_button");
        else
            button = KMGEN_FindNearestDocksTimedButtonKGO(obj);

        if (button > MaxClients && IsValidEntity(button))
            AcceptEntityInput(button, "Lock");

        return;
    }

    if (StrEqual(KMGEN_g_sMap, "c10m3_ranchhouse", false))
    {
        if (StrEqual(target, "checkpoint_entrance", false) ||
            StrEqual(target, "button_safedoor_PANIC", false))
        {
            int button = KMGEN_FindEntityByTargetNameKGO("button_safedoor_PANIC");
            if (button > MaxClients && IsValidEntity(button))
                AcceptEntityInput(button, "Lock");

            return;
        }
    }

    int mode = KMGEN_g_iGateMode[obj];
    char classname[64];
    GetEntityClassname(gate, classname, sizeof(classname));

    if (mode == 0)
    {
        if (StrContains(classname, "door", false) != -1 || StrEqual(classname, "func_movelinear", false))
            mode = 1;
        else
            mode = 3;
    }

    if (mode == 1)
    {
        // Core objective rule: linked door/gate stays closed + locked until
        // Timer_OpenGateAfterStartup calls OpenLinkedGate().
        AcceptEntityInput(gate, "Close");
        AcceptEntityInput(gate, "Lock");
    }
    else if (mode == 2)
    {
        AcceptEntityInput(gate, "Enable");
        AcceptEntityInput(gate, "EnableCollision");
    }
    else if (mode == 3)
    {
        TeleportEntity(gate, KMGEN_g_vGateOrigin[obj], NULL_VECTOR, NULL_VECTOR);
    }
}

void KMGEN_RestoreLinkedGate(int obj)
{
    KMGEN_SecureLinkedGate(obj);
}

void KMGEN_UpdateGeneratorGlow(int obj)
{
    int r = 255;
    int g = 50;
    int b = 50;

    if (KMGEN_g_bComplete[obj])
    {
        r = 40;
        g = 255;
        b = 40;
    }
    else
    {
        float ratio = 0.0;
        if (KMGEN_g_iRequired[obj] > 0)
            ratio = float(KMGEN_g_iProgress[obj]) / float(KMGEN_g_iRequired[obj]);

        if (ratio >= 0.5)
        {
            r = 255;
            g = 180;
            b = 0;
        }
    }

    KMGEN_UpdateGeneratorIndicatorColor(obj, r, g, b);

    int generator = EntRefToEntIndex(KMGEN_g_iGeneratorRef[obj]);
    if (generator == INVALID_ENT_REFERENCE || !IsValidEntity(generator))
        return;

    if (KMGEN_g_cvGeneratorGlow.BoolValue)
    {
        KMGEN_ApplyGlow(generator, r, g, b, 1200);
    }
    else if (HasEntProp(generator, Prop_Send, "m_iGlowType"))
    {
        SetEntProp(generator, Prop_Send, "m_iGlowType", 0);
    }
}

void KMGEN_ApplyGlow(int entity, int r, int g, int b, int range)
{
    if (!IsValidEntity(entity))
        return;

    if (HasEntProp(entity, Prop_Send, "m_iGlowType"))
        SetEntProp(entity, Prop_Send, "m_iGlowType", 3);
    if (HasEntProp(entity, Prop_Send, "m_nGlowRange"))
        SetEntProp(entity, Prop_Send, "m_nGlowRange", range);
    if (HasEntProp(entity, Prop_Send, "m_glowColorOverride"))
        SetEntProp(entity, Prop_Send, "m_glowColorOverride", r + (g * 256) + (b * 65536));
}

void KMGEN_ResetBotsAssignedToObjective(int obj)
{
    for (int bot = 1; bot <= MaxClients; bot++)
    {
        if (KMGEN_g_iBotState[bot] != KMGEN_BOT_STATE_IDLE && KMGEN_g_iBotObjective[bot] == obj)
            KMGEN_ResetBotFuelRunner(bot, true);
    }
}

void KMGEN_RemoveObjectiveRuntime(int obj)
{
    KMGEN_ResetBotsAssignedToObjective(obj);
    KMGEN_g_iGeneration[obj]++;

    int generator = EntRefToEntIndex(KMGEN_g_iGeneratorRef[obj]);
    if (generator != INVALID_ENT_REFERENCE && IsValidEntity(generator))
        AcceptEntityInput(generator, "Kill");
    KMGEN_g_iGeneratorRef[obj] = KMGEN_INVALID_REF;
    KMGEN_RemoveGeneratorIndicator(obj);

    KMGEN_RemoveObjectiveGascans(obj);
    KMGEN_g_iProgress[obj] = 0;
    KMGEN_g_bComplete[obj] = false;
    KMGEN_g_iHordeMask[obj] = 0;
}

void KMGEN_RemoveObjectiveGascans(int obj)
{
    for (int i = 0; i < KMGEN_MAX_GASCANS_PER_OBJECTIVE; i++)
    {
        int entity = EntRefToEntIndex(KMGEN_g_iGascanRefs[obj][i]);
        if (entity != INVALID_ENT_REFERENCE && IsValidEntity(entity))
            AcceptEntityInput(entity, "Kill");
        KMGEN_g_iGascanRefs[obj][i] = KMGEN_INVALID_REF;
    }
    KMGEN_g_iGascanCount[obj] = 0;
}

void KMGEN_CleanupRuntimeEntities()
{
    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (KMGEN_g_bUsed[i])
            KMGEN_RemoveObjectiveRuntime(i);
    }
}

int KMGEN_CountValidObjectiveCans(int obj)
{
    int count = 0;
    for (int i = 0; i < KMGEN_g_iGascanCount[obj]; i++)
    {
        int entity = EntRefToEntIndex(KMGEN_g_iGascanRefs[obj][i]);
        if (entity != INVALID_ENT_REFERENCE && IsValidEntity(entity))
            count++;
    }
    return count;
}

int KMGEN_FindGascanObjective(int entity)
{
    int ref = EntIndexToEntRef(entity);
    for (int obj = 0; obj < KMGEN_MAX_OBJECTIVES; obj++)
    {
        if (!KMGEN_g_bUsed[obj])
            continue;

        for (int i = 0; i < KMGEN_g_iGascanCount[obj]; i++)
        {
            if (KMGEN_g_iGascanRefs[obj][i] == ref)
                return obj;
        }
    }
    return -1;
}

void KMGEN_ConsumeTrackedGascan(int entity)
{
    int ref = EntIndexToEntRef(entity);
    for (int bot = 1; bot <= MaxClients; bot++)
    {
        if (KMGEN_g_iBotState[bot] != KMGEN_BOT_STATE_IDLE && KMGEN_g_iBotTargetCanRef[bot] == ref)
        {
            // The bot that is currently inserting this can is reset by its caller after the progress is committed.
            if (EntRefToEntIndex(ref) != entity || KMGEN_GetEntPropEntSafe(entity, "m_hOwnerEntity") != bot)
                KMGEN_ResetBotFuelRunner(bot, true);
        }
    }
    for (int obj = 0; obj < KMGEN_MAX_OBJECTIVES; obj++)
    {
        if (!KMGEN_g_bUsed[obj])
            continue;

        for (int i = 0; i < KMGEN_g_iGascanCount[obj]; i++)
        {
            if (KMGEN_g_iGascanRefs[obj][i] == ref)
            {
                KMGEN_g_iGascanRefs[obj][i] = KMGEN_INVALID_REF;
                return;
            }
        }
    }
}

bool KMGEN_GetPlacementPoint(int client, float pos[3], float ang[3])
{
    float eye[3], view[3];
    GetClientEyePosition(client, eye);
    GetClientEyeAngles(client, view);

    Handle trace = TR_TraceRayFilterEx(eye, view, MASK_SOLID, RayType_Infinite, KMGEN_TraceFilter_IgnorePlayers);
    if (TR_DidHit(trace))
    {
        TR_GetEndPosition(pos, trace);
        delete trace;
        pos[2] += 4.0;
    }
    else
    {
        delete trace;
        float vecForward[3];
        GetAngleVectors(view, vecForward, NULL_VECTOR, NULL_VECTOR);
        pos[0] = eye[0] + vecForward[0] * 120.0;
        pos[1] = eye[1] + vecForward[1] * 120.0;
        pos[2] = eye[2] + vecForward[2] * 120.0;
    }

    ang[0] = 0.0;
    ang[1] = KMGEN_NormalizeYaw(view[1]);
    ang[2] = 0.0;
    return true;
}

void KMGEN_PrecacheGeneratorAssets()
{
    for (int i = 0; i < KMGEN_GENERATOR_MODEL_COUNT; i++)
    {
        KMGEN_g_bGeneratorModelAvailable[i] = FileExists(KMGEN_g_sGeneratorModels[i], true);
        if (KMGEN_g_bGeneratorModelAvailable[i])
            PrecacheModel(KMGEN_g_sGeneratorModels[i], true);
    }

    if (!KMGEN_g_bGeneratorModelAvailable[KMGEN_DEFAULT_GENERATOR_MODEL])
    {
        // Default is part of the L4D2 base content; attempt the precache even if Valve FS lookup failed.
        PrecacheModel(KMGEN_g_sGeneratorModels[KMGEN_DEFAULT_GENERATOR_MODEL], true);
        KMGEN_g_bGeneratorModelAvailable[KMGEN_DEFAULT_GENERATOR_MODEL] = true;
    }

    PrecacheModel(KMGEN_INDICATOR_SPRITE, true);
    KMGEN_g_iBeamSprite = PrecacheModel(KMGEN_BEAM_SPRITE, true);
    PrecacheSound(KMGEN_FUEL_SOUND, true);
    PrecacheSound(KMGEN_ONLINE_SOUND, true);
}

void KMGEN_SpawnGeneratorIndicator(int obj)
{
    KMGEN_RemoveGeneratorIndicator(obj);
    if (!KMGEN_g_cvGeneratorEffects.BoolValue || !KMGEN_IsValidObjective(obj))
        return;

    int sprite = CreateEntityByName("env_sprite");
    if (sprite == -1)
        return;

    DispatchKeyValue(sprite, "model", KMGEN_INDICATOR_SPRITE);
    DispatchKeyValue(sprite, "rendermode", "5");
    DispatchKeyValue(sprite, "renderamt", "220");
    DispatchKeyValue(sprite, "scale", "0.22");
    DispatchKeyValue(sprite, "spawnflags", "1");
    DispatchSpawn(sprite);
    ActivateEntity(sprite);

    float pos[3];
    KMGEN_CopyVector(KMGEN_g_vOrigin[obj], pos);
    pos[2] += 72.0;
    TeleportEntity(sprite, pos, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(sprite, "ShowSprite");
    KMGEN_g_iIndicatorRef[obj] = EntIndexToEntRef(sprite);
}

void KMGEN_RemoveGeneratorIndicator(int obj)
{
    int sprite = EntRefToEntIndex(KMGEN_g_iIndicatorRef[obj]);
    if (sprite != INVALID_ENT_REFERENCE && IsValidEntity(sprite))
        AcceptEntityInput(sprite, "Kill");
    KMGEN_g_iIndicatorRef[obj] = KMGEN_INVALID_REF;
}

void KMGEN_RefreshAllGeneratorIndicators()
{
    for (int obj = 0; obj < KMGEN_MAX_OBJECTIVES; obj++)
    {
        if (!KMGEN_g_bUsed[obj])
            continue;
        if (KMGEN_g_cvGeneratorEffects.BoolValue)
        {
            KMGEN_SpawnGeneratorIndicator(obj);
            KMGEN_UpdateGeneratorGlow(obj);
        }
        else
        {
            KMGEN_RemoveGeneratorIndicator(obj);
        }
    }
}

void KMGEN_UpdateGeneratorIndicatorColor(int obj, int r, int g, int b)
{
    if (!KMGEN_g_cvGeneratorEffects.BoolValue)
        return;

    int sprite = EntRefToEntIndex(KMGEN_g_iIndicatorRef[obj]);
    if (sprite == INVALID_ENT_REFERENCE || !IsValidEntity(sprite))
        return;

    SetEntityRenderColor(sprite, r, g, b, 230);
}

void KMGEN_PlayFuelInsertEffects(int obj)
{
    if (!KMGEN_g_cvGeneratorEffects.BoolValue || !KMGEN_IsValidObjective(obj))
        return;

    float pos[3];
    KMGEN_CopyVector(KMGEN_g_vOrigin[obj], pos);
    pos[2] += 36.0;
    float dir[3] = {0.0, 0.0, 1.0};

    TE_SetupSparks(pos, dir, 3, 2);
    TE_SendToAll();

    if (KMGEN_g_iBeamSprite > 0)
    {
        int color[4] = {255, 180, 0, 220};
        TE_SetupBeamRingPoint(pos, 18.0, 95.0, KMGEN_g_iBeamSprite, KMGEN_g_iBeamSprite, 0, 10, 0.35, 3.0, 0.0, color, 8, 0);
        TE_SendToAll();
    }

    int gen = EntRefToEntIndex(KMGEN_g_iGeneratorRef[obj]);
    EmitSoundToAll(KMGEN_FUEL_SOUND, gen != INVALID_ENT_REFERENCE ? gen : SOUND_FROM_WORLD);
}

void KMGEN_StartGeneratorStartupEffects(int obj)
{
    if (!KMGEN_g_cvGeneratorEffects.BoolValue || !KMGEN_IsValidObjective(obj))
        return;

    DataPack pack = new DataPack();
    pack.WriteCell(obj);
    pack.WriteCell(KMGEN_g_iGeneration[obj]);
    pack.WriteFloat(GetGameTime() + KMGEN_g_cvStartupDelay.FloatValue);
    CreateTimer(0.65, KMGEN_Timer_GeneratorStartupEffect, pack, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE | TIMER_DATA_HNDL_CLOSE);
}

public Action KMGEN_Timer_GeneratorStartupEffect(Handle timer, DataPack pack)
{
    pack.Reset();
    int obj = pack.ReadCell();
    int generation = pack.ReadCell();
    float endTime = pack.ReadFloat();

    if (!KMGEN_IsValidObjective(obj) || !KMGEN_g_bComplete[obj] || KMGEN_g_iGeneration[obj] != generation || GetGameTime() >= endTime)
        return Plugin_Stop;

    float pos[3];
    KMGEN_CopyVector(KMGEN_g_vOrigin[obj], pos);
    pos[2] += 46.0;
    float dir[3] = {0.0, 0.0, 1.0};
    TE_SetupSparks(pos, dir, 5, 3);
    TE_SendToAll();

    if (KMGEN_g_iBeamSprite > 0)
    {
        int color[4] = {255, 210, 50, 210};
        TE_SetupBeamRingPoint(pos, 24.0, 125.0, KMGEN_g_iBeamSprite, KMGEN_g_iBeamSprite, 0, 8, 0.30, 3.0, 0.0, color, 8, 0);
        TE_SendToAll();
    }

    return Plugin_Continue;
}

void KMGEN_PlayGeneratorOnlineEffects(int obj)
{
    if (!KMGEN_g_cvGeneratorEffects.BoolValue || !KMGEN_IsValidObjective(obj))
        return;

    float pos[3];
    KMGEN_CopyVector(KMGEN_g_vOrigin[obj], pos);
    pos[2] += 48.0;

    if (KMGEN_g_iBeamSprite > 0)
    {
        int color[4] = {40, 255, 40, 235};
        TE_SetupBeamRingPoint(pos, 20.0, 210.0, KMGEN_g_iBeamSprite, KMGEN_g_iBeamSprite, 0, 12, 0.8, 5.0, 0.0, color, 10, 0);
        TE_SendToAll();
    }

    int gen = EntRefToEntIndex(KMGEN_g_iGeneratorRef[obj]);
    EmitSoundToAll(KMGEN_ONLINE_SOUND, gen != INVALID_ENT_REFERENCE ? gen : SOUND_FROM_WORLD);
}

void KMGEN_ProcessBotFuelRunners()
{
    if (!KMGEN_g_cvEnabled.BoolValue || !KMGEN_g_cvBotRunner.BoolValue)
    {
        KMGEN_ResetAllBotFuelRunners();
        return;
    }

    int maxRunners = KMGEN_g_cvBotMaxRunners.IntValue;
    int activeRunners = 0;

    for (int bot = 1; bot <= MaxClients; bot++)
    {
        if (KMGEN_g_iBotState[bot] != KMGEN_BOT_STATE_IDLE)
            activeRunners++;

        if (!KMGEN_IsFuelRunnerBotAvailable(bot))
        {
            if (KMGEN_g_iBotState[bot] != KMGEN_BOT_STATE_IDLE)
                KMGEN_ResetBotFuelRunner(bot, true);
            continue;
        }

        if (KMGEN_g_iBotState[bot] == KMGEN_BOT_STATE_TO_CAN)
        {
            KMGEN_ProcessBotGoingToCan(bot);
        }
        else if (KMGEN_g_iBotState[bot] == KMGEN_BOT_STATE_TO_GENERATOR)
        {
            KMGEN_ProcessBotReturningFuel(bot);
        }
    }

    if (activeRunners >= maxRunners)
        return;

    for (int bot = 1; bot <= MaxClients && activeRunners < maxRunners; bot++)
    {
        if (!KMGEN_IsFuelRunnerBotAvailable(bot) || KMGEN_g_iBotState[bot] != KMGEN_BOT_STATE_IDLE)
            continue;

        int ownedCan = KMGEN_FindTrackedGascanOwnedByBot(bot);
        if (ownedCan != -1)
        {
            int obj = KMGEN_FindGascanObjective(ownedCan);
            if (obj != -1 && !KMGEN_g_bComplete[obj])
            {
                KMGEN_g_iBotState[bot] = KMGEN_BOT_STATE_TO_GENERATOR;
                KMGEN_g_iBotObjective[bot] = obj;
                KMGEN_g_iBotTargetCanRef[bot] = EntIndexToEntRef(ownedCan);
                KMGEN_CommandBotMoveToGenerator(bot, obj, true);
                activeRunners++;
                continue;
            }
        }

        int obj;
        int gascan = KMGEN_FindBestGascanForBot(bot, obj);
        if (gascan == -1)
            continue;

        KMGEN_g_iBotState[bot] = KMGEN_BOT_STATE_TO_CAN;
        KMGEN_g_iBotObjective[bot] = obj;
        KMGEN_g_iBotTargetCanRef[bot] = EntIndexToEntRef(gascan);
        KMGEN_CommandBotMoveToCan(bot, gascan, true);
        activeRunners++;
    }
}

bool KMGEN_IsFuelRunnerBotAvailable(int bot)
{
    if (bot <= 0 || bot > MaxClients || !IsClientInGame(bot) || !IsFakeClient(bot))
        return false;
    if (GetClientTeam(bot) != 2 || !IsPlayerAlive(bot))
        return false;
    if (HasEntProp(bot, Prop_Send, "m_isIncapacitated") && GetEntProp(bot, Prop_Send, "m_isIncapacitated") != 0)
        return false;
    if (HasEntProp(bot, Prop_Send, "m_isHangingFromLedge") && GetEntProp(bot, Prop_Send, "m_isHangingFromLedge") != 0)
        return false;

    if (HasEntProp(bot, Prop_Send, "m_tongueOwner") && GetEntPropEnt(bot, Prop_Send, "m_tongueOwner") > 0)
        return false;
    if (HasEntProp(bot, Prop_Send, "m_pounceAttacker") && GetEntPropEnt(bot, Prop_Send, "m_pounceAttacker") > 0)
        return false;
    if (HasEntProp(bot, Prop_Send, "m_carryAttacker") && GetEntPropEnt(bot, Prop_Send, "m_carryAttacker") > 0)
        return false;
    if (HasEntProp(bot, Prop_Send, "m_pummelAttacker") && GetEntPropEnt(bot, Prop_Send, "m_pummelAttacker") > 0)
        return false;
    if (HasEntProp(bot, Prop_Send, "m_jockeyAttacker") && GetEntPropEnt(bot, Prop_Send, "m_jockeyAttacker") > 0)
        return false;

    return true;
}

void KMGEN_ProcessBotGoingToCan(int bot)
{
    int obj = KMGEN_g_iBotObjective[bot];
    int gascan = EntRefToEntIndex(KMGEN_g_iBotTargetCanRef[bot]);
    if (!KMGEN_IsValidObjective(obj) || KMGEN_g_bComplete[obj] || gascan == INVALID_ENT_REFERENCE || !IsValidEntity(gascan) || KMGEN_FindGascanObjective(gascan) != obj)
    {
        KMGEN_ResetBotFuelRunner(bot, true);
        return;
    }

    int owner = -1;
    if (HasEntProp(gascan, Prop_Send, "m_hOwnerEntity"))
        owner = GetEntPropEnt(gascan, Prop_Send, "m_hOwnerEntity");
    if (owner > 0 && owner != bot)
    {
        KMGEN_ResetBotFuelRunner(bot, true);
        return;
    }

    float botPos[3], canPos[3];
    GetClientAbsOrigin(bot, botPos);
    GetEntPropVector(gascan, Prop_Send, "m_vecOrigin", canPos);
    float distance = GetVectorDistance(botPos, canPos);

    if (distance <= KMGEN_g_cvBotPickupRadius.FloatValue)
    {
        EquipPlayerWeapon(bot, gascan);

        int holder = KMGEN_GetEntPropEntSafe(gascan, "m_hOwnerEntity");
        if (holder == bot)
        {
            KMGEN_g_iBotState[bot] = KMGEN_BOT_STATE_TO_GENERATOR;
            KMGEN_CommandBotMoveToGenerator(bot, obj, true);
        }
        else
        {
            // Pickup can fail for one frame if the bot is still changing weapons. Keep it reserved and retry.
            KMGEN_g_fBotNextCommand[bot] = GetGameTime() + 0.35;
        }
        return;
    }

    KMGEN_CommandBotMoveToCan(bot, gascan, false);
}

void KMGEN_ProcessBotReturningFuel(int bot)
{
    int obj = KMGEN_g_iBotObjective[bot];
    int gascan = EntRefToEntIndex(KMGEN_g_iBotTargetCanRef[bot]);
    if (!KMGEN_IsValidObjective(obj) || KMGEN_g_bComplete[obj] || gascan == INVALID_ENT_REFERENCE || !IsValidEntity(gascan) || KMGEN_FindGascanObjective(gascan) != obj)
    {
        KMGEN_ResetBotFuelRunner(bot, true);
        return;
    }

    int holder = KMGEN_GetEntPropEntSafe(gascan, "m_hOwnerEntity");
    if (holder != bot)
    {
        KMGEN_ResetBotFuelRunner(bot, true);
        return;
    }

    float botPos[3];
    GetClientAbsOrigin(bot, botPos);
    float distance = GetVectorDistance(botPos, KMGEN_g_vOrigin[obj]);

    if (distance <= KMGEN_g_cvBotInsertRadius.FloatValue)
    {
        KMGEN_InsertGascanIntoObjective(bot, obj, gascan, true);
        KMGEN_ResetBotFuelRunner(bot, true);
        return;
    }

    KMGEN_CommandBotMoveToGenerator(bot, obj, false);
}

void KMGEN_CommandBotMoveToCan(int bot, int gascan, bool force)
{
    float now = GetGameTime();
    if (!force && now < KMGEN_g_fBotNextCommand[bot])
        return;

    float pos[3];
    GetEntPropVector(gascan, Prop_Send, "m_vecOrigin", pos);
    L4D2_CommandABot(bot, 0, BOT_CMD_MOVE, pos);
    KMGEN_g_fBotNextCommand[bot] = now + 1.5;
}

void KMGEN_CommandBotMoveToGenerator(int bot, int obj, bool force)
{
    float now = GetGameTime();
    if (!force && now < KMGEN_g_fBotNextCommand[bot])
        return;

    float pos[3];
    KMGEN_CopyVector(KMGEN_g_vOrigin[obj], pos);
    L4D2_CommandABot(bot, 0, BOT_CMD_MOVE, pos);
    KMGEN_g_fBotNextCommand[bot] = now + 1.5;
}

int KMGEN_FindBestGascanForBot(int bot, int &ownerObj)
{
    float botPos[3];
    GetClientAbsOrigin(bot, botPos);
    float bestDistance = 999999.0;
    int best = -1;
    ownerObj = -1;

    for (int obj = 0; obj < KMGEN_MAX_OBJECTIVES; obj++)
    {
        if (!KMGEN_g_bUsed[obj] || KMGEN_g_bComplete[obj] || KMGEN_g_iProgress[obj] >= KMGEN_g_iRequired[obj])
            continue;

        for (int i = 0; i < KMGEN_g_iGascanCount[obj]; i++)
        {
            int gascan = EntRefToEntIndex(KMGEN_g_iGascanRefs[obj][i]);
            if (gascan == INVALID_ENT_REFERENCE || !IsValidEntity(gascan))
                continue;
            if (KMGEN_IsCanReservedByOtherBot(KMGEN_g_iGascanRefs[obj][i], bot))
                continue;

            int holder = -1;
            if (HasEntProp(gascan, Prop_Send, "m_hOwnerEntity"))
                holder = GetEntPropEnt(gascan, Prop_Send, "m_hOwnerEntity");
            if (holder > 0 && holder != bot)
                continue;

            float pos[3];
            GetEntPropVector(gascan, Prop_Send, "m_vecOrigin", pos);
            float distance = GetVectorDistance(botPos, pos);
            if (distance < bestDistance)
            {
                bestDistance = distance;
                best = gascan;
                ownerObj = obj;
            }
        }
    }

    return best;
}

bool KMGEN_IsCanReservedByOtherBot(int canRef, int bot)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (client == bot || KMGEN_g_iBotState[client] == KMGEN_BOT_STATE_IDLE)
            continue;
        if (KMGEN_g_iBotTargetCanRef[client] == canRef)
            return true;
    }
    return false;
}

int KMGEN_FindTrackedGascanOwnedByBot(int bot)
{
    for (int obj = 0; obj < KMGEN_MAX_OBJECTIVES; obj++)
    {
        if (!KMGEN_g_bUsed[obj])
            continue;
        for (int i = 0; i < KMGEN_g_iGascanCount[obj]; i++)
        {
            int gascan = EntRefToEntIndex(KMGEN_g_iGascanRefs[obj][i]);
            if (gascan == INVALID_ENT_REFERENCE || !IsValidEntity(gascan))
                continue;
            if (HasEntProp(gascan, Prop_Send, "m_hOwnerEntity") && GetEntPropEnt(gascan, Prop_Send, "m_hOwnerEntity") == bot)
                return gascan;
        }
    }
    return -1;
}

void KMGEN_ResetBotFuelRunner(int bot, bool resetAI)
{
    if (bot <= 0 || bot > MaxClients)
        return;

    if (resetAI && IsClientInGame(bot) && IsFakeClient(bot))
        L4D2_CommandABot(bot, 0, BOT_CMD_RESET, NULL_VECTOR);

    KMGEN_g_iBotState[bot] = KMGEN_BOT_STATE_IDLE;
    KMGEN_g_iBotObjective[bot] = -1;
    KMGEN_g_iBotTargetCanRef[bot] = KMGEN_INVALID_REF;
    KMGEN_g_fBotNextCommand[bot] = 0.0;
}

void KMGEN_ResetAllBotFuelRunners()
{
    for (int bot = 1; bot <= MaxClients; bot++)
    {
        if (KMGEN_g_iBotState[bot] != KMGEN_BOT_STATE_IDLE)
            KMGEN_ResetBotFuelRunner(bot, true);
        else
        {
            KMGEN_g_iBotObjective[bot] = -1;
            KMGEN_g_iBotTargetCanRef[bot] = KMGEN_INVALID_REF;
            KMGEN_g_fBotNextCommand[bot] = 0.0;
        }
    }
}

void KMGEN_EnsureDataFolder()
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), KMGEN_DATA_FOLDER);
    if (!DirExists(path))
        CreateDirectory(path, 511);
}

void KMGEN_GetMapDataPath(char[] path, int maxlen)
{
    BuildPath(Path_SM, path, maxlen, "%s/%s.cfg", KMGEN_DATA_FOLDER, KMGEN_g_sMap);
}

void KMGEN_SaveMapObjectives()
{
    KMGEN_EnsureDataFolder();

    char path[PLATFORM_MAX_PATH];
    KMGEN_GetMapDataPath(path, sizeof(path));

    KeyValues kv = new KeyValues("KirinGeneratorObjectives");
    kv.SetNum("version", 2);

    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (!KMGEN_g_bUsed[i])
            continue;

        char section[32];
        Format(section, sizeof(section), "objective_%d", i + 1);
        kv.JumpToKey(section, true);

        kv.SetFloat("origin_x", KMGEN_g_vOrigin[i][0]);
        kv.SetFloat("origin_y", KMGEN_g_vOrigin[i][1]);
        kv.SetFloat("origin_z", KMGEN_g_vOrigin[i][2]);
        kv.SetFloat("angle_x", KMGEN_g_vAngles[i][0]);
        kv.SetFloat("angle_y", KMGEN_g_vAngles[i][1]);
        kv.SetFloat("angle_z", KMGEN_g_vAngles[i][2]);
        kv.SetNum("required", KMGEN_g_iRequired[i]);
        kv.SetNum("extra", KMGEN_g_iExtra[i]);
        kv.SetFloat("gascan_radius", KMGEN_g_fCanRadius[i]);
        kv.SetNum("gate_mode", KMGEN_g_iGateMode[i]);
        kv.SetNum("generator_model", KMGEN_g_iGeneratorModel[i]);
        kv.SetString("gate_target", KMGEN_g_sGateTarget[i]);
        kv.SetString("gate_class", KMGEN_g_sGateClass[i]);
        kv.SetString("gate_model", KMGEN_g_sGateModel[i]);
        kv.SetFloat("gate_x", KMGEN_g_vGateOrigin[i][0]);
        kv.SetFloat("gate_y", KMGEN_g_vGateOrigin[i][1]);
        kv.SetFloat("gate_z", KMGEN_g_vGateOrigin[i][2]);

        kv.GoBack();
    }

    kv.ExportToFile(path);
    delete kv;
}

void KMGEN_LoadMapObjectives()
{
    char path[PLATFORM_MAX_PATH];
    KMGEN_GetMapDataPath(path, sizeof(path));
    if (!FileExists(path))
        return;

    KeyValues kv = new KeyValues("KirinGeneratorObjectives");
    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return;
    }

    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        char section[32];
        Format(section, sizeof(section), "objective_%d", i + 1);
        if (!kv.JumpToKey(section, false))
            continue;

        KMGEN_ClearObjective(i);
        KMGEN_g_bUsed[i] = true;

        KMGEN_g_vOrigin[i][0] = kv.GetFloat("origin_x", 0.0);
        KMGEN_g_vOrigin[i][1] = kv.GetFloat("origin_y", 0.0);
        KMGEN_g_vOrigin[i][2] = kv.GetFloat("origin_z", 0.0);
        KMGEN_g_vAngles[i][0] = kv.GetFloat("angle_x", 0.0);
        KMGEN_g_vAngles[i][1] = kv.GetFloat("angle_y", 0.0);
        KMGEN_g_vAngles[i][2] = kv.GetFloat("angle_z", 0.0);
        KMGEN_g_iRequired[i] = KMGEN_ClampInt(kv.GetNum("required", KMGEN_g_cvDefaultRequired.IntValue), 1, 24);
        KMGEN_g_iExtra[i] = KMGEN_ClampInt(kv.GetNum("extra", KMGEN_g_cvDefaultExtra.IntValue), 0, 16);
        if (KMGEN_g_iRequired[i] + KMGEN_g_iExtra[i] > KMGEN_MAX_GASCANS_PER_OBJECTIVE)
            KMGEN_g_iExtra[i] = KMGEN_MAX_GASCANS_PER_OBJECTIVE - KMGEN_g_iRequired[i];
        KMGEN_g_fCanRadius[i] = KMGEN_ClampFloat(kv.GetFloat("gascan_radius", KMGEN_g_cvDefaultRadius.FloatValue), 100.0, 3000.0);
        KMGEN_g_iGateMode[i] = KMGEN_ClampInt(kv.GetNum("gate_mode", 0), 0, 3);
        KMGEN_g_iGeneratorModel[i] = KMGEN_ClampInt(kv.GetNum("generator_model", KMGEN_DEFAULT_GENERATOR_MODEL), 0, KMGEN_GENERATOR_MODEL_COUNT - 1);
        if (!KMGEN_g_bGeneratorModelAvailable[KMGEN_g_iGeneratorModel[i]])
            KMGEN_g_iGeneratorModel[i] = KMGEN_DEFAULT_GENERATOR_MODEL;
        kv.GetString("gate_target", KMGEN_g_sGateTarget[i], sizeof(KMGEN_g_sGateTarget[]), "");
        kv.GetString("gate_class", KMGEN_g_sGateClass[i], sizeof(KMGEN_g_sGateClass[]), "");
        kv.GetString("gate_model", KMGEN_g_sGateModel[i], sizeof(KMGEN_g_sGateModel[]), "");
        KMGEN_g_vGateOrigin[i][0] = kv.GetFloat("gate_x", 0.0);
        KMGEN_g_vGateOrigin[i][1] = kv.GetFloat("gate_y", 0.0);
        KMGEN_g_vGateOrigin[i][2] = kv.GetFloat("gate_z", 0.0);

        kv.GoBack();
    }

    delete kv;
}

void KMGEN_ResetAllMemory()
{
    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
        KMGEN_ClearObjective(i);

    for (int client = 1; client <= MaxClients; client++)
    {
        KMGEN_g_iSelected[client] = -1;
        KMGEN_g_iLastButtons[client] = 0;
        KMGEN_g_iBotState[client] = KMGEN_BOT_STATE_IDLE;
        KMGEN_g_iBotObjective[client] = -1;
        KMGEN_g_iBotTargetCanRef[client] = KMGEN_INVALID_REF;
        KMGEN_g_fBotNextCommand[client] = 0.0;
    }
}

void KMGEN_ClearObjective(int obj)
{
    KMGEN_g_bUsed[obj] = false;
    KMGEN_g_vOrigin[obj][0] = 0.0;
    KMGEN_g_vOrigin[obj][1] = 0.0;
    KMGEN_g_vOrigin[obj][2] = 0.0;
    KMGEN_g_vAngles[obj][0] = 0.0;
    KMGEN_g_vAngles[obj][1] = 0.0;
    KMGEN_g_vAngles[obj][2] = 0.0;
    KMGEN_g_iRequired[obj] = 0;
    KMGEN_g_iExtra[obj] = 0;
    KMGEN_g_fCanRadius[obj] = 0.0;
    KMGEN_g_iProgress[obj] = 0;
    KMGEN_g_bComplete[obj] = false;
    KMGEN_g_iGeneratorRef[obj] = KMGEN_INVALID_REF;
    KMGEN_g_iGateRef[obj] = KMGEN_INVALID_REF;
    KMGEN_g_iGateMode[obj] = 0;
    KMGEN_g_iHordeMask[obj] = 0;
    KMGEN_g_iGeneration[obj]++;
    KMGEN_g_iGeneratorModel[obj] = KMGEN_DEFAULT_GENERATOR_MODEL;
    KMGEN_g_iIndicatorRef[obj] = KMGEN_INVALID_REF;
    KMGEN_g_iGascanCount[obj] = 0;
    KMGEN_g_sGateTarget[obj][0] = '\0';
    KMGEN_g_sGateClass[obj][0] = '\0';
    KMGEN_g_sGateModel[obj][0] = '\0';
    KMGEN_g_vGateOrigin[obj][0] = 0.0;
    KMGEN_g_vGateOrigin[obj][1] = 0.0;
    KMGEN_g_vGateOrigin[obj][2] = 0.0;

    for (int i = 0; i < KMGEN_MAX_GASCANS_PER_OBJECTIVE; i++)
        KMGEN_g_iGascanRefs[obj][i] = KMGEN_INVALID_REF;
}

int KMGEN_GetSelectedObjective(int client, bool notify)
{
    int obj = KMGEN_g_iSelected[client];
    if (KMGEN_IsValidObjective(obj))
        return obj;

    obj = KMGEN_FindNearestObjectiveToClient(client, 1200.0);
    if (obj != -1)
    {
        KMGEN_g_iSelected[client] = obj;
        return obj;
    }

    if (notify)
        ReplyToCommand(client, "[Kirin Generator] Tiada objective dipilih. Guna sm_kgo_select atau spawn baru.");
    return -1;
}

int KMGEN_FindNearestObjectiveToClient(int client, float maxDistance)
{
    if (!IsClientInGame(client))
        return -1;

    float pos[3];
    GetClientAbsOrigin(client, pos);
    float best = maxDistance;
    int found = -1;

    for (int i = 0; i < KMGEN_MAX_OBJECTIVES; i++)
    {
        if (!KMGEN_g_bUsed[i])
            continue;
        float distance = GetVectorDistance(pos, KMGEN_g_vOrigin[i]);
        if (distance < best)
        {
            best = distance;
            found = i;
        }
    }
    return found;
}

void KMGEN_PrintObjectiveStatus(int client, int obj)
{
    bool gateFound = KMGEN_ReacquireGate(obj);
    char modeName[16];
    char gateClass[64];
    char gateTarget[64];
    KMGEN_GetGateModeName(KMGEN_g_iGateMode[obj], modeName, sizeof(modeName));

    if (KMGEN_g_sGateClass[obj][0] != '\0')
        strcopy(gateClass, sizeof(gateClass), KMGEN_g_sGateClass[obj]);
    else
        strcopy(gateClass, sizeof(gateClass), "-");

    if (KMGEN_g_sGateTarget[obj][0] != '\0')
        strcopy(gateTarget, sizeof(gateTarget), KMGEN_g_sGateTarget[obj]);
    else
        strcopy(gateTarget, sizeof(gateTarget), "-");

    ReplyToCommand(client, "[Kirin Generator] #%d | Fuel %d/%d | Extra %d | Radius %.0f | %s", obj + 1, KMGEN_g_iProgress[obj], KMGEN_g_iRequired[obj], KMGEN_g_iExtra[obj], KMGEN_g_fCanRadius[obj], KMGEN_g_bComplete[obj] ? "COMPLETE" : "ACTIVE");
    ReplyToCommand(client, "[Kirin Generator] Gate: %s | Mode: %s | Class: %s | Target: %s", gateFound ? "FOUND" : "NONE", modeName, gateClass, gateTarget);
    ReplyToCommand(client, "[Kirin Generator] Model: %s | Bot Runner: %s | Effects: %s", KMGEN_g_sGeneratorModelNames[KMGEN_g_iGeneratorModel[obj]], KMGEN_g_cvBotRunner.BoolValue ? "ON" : "OFF", KMGEN_g_cvGeneratorEffects.BoolValue ? "ON" : "OFF");
}

int KMGEN_GetEntPropEntSafe(int entity, const char[] prop)
{
    if (!IsValidEntity(entity) || !HasEntProp(entity, Prop_Send, prop))
        return -1;
    return GetEntPropEnt(entity, Prop_Send, prop);
}

bool KMGEN_IsValidAdminClient(int client)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client))
    {
        ReplyToCommand(client, "[Kirin Generator] Command ini mesti digunakan dalam game.");
        return false;
    }
    return true;
}

bool KMGEN_IsSurvivor(int client)
{
    return client > 0 && client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == 2;
}

bool KMGEN_IsValidObjective(int obj)
{
    return obj >= 0 && obj < KMGEN_MAX_OBJECTIVES && KMGEN_g_bUsed[obj];
}

bool KMGEN_IsValidNonClientEntity(int entity)
{
    return entity > MaxClients && entity != INVALID_ENT_REFERENCE && IsValidEntity(entity);
}

bool KMGEN_IsValidRefEntity(int ref)
{
    int entity = EntRefToEntIndex(ref);
    return entity != INVALID_ENT_REFERENCE && IsValidEntity(entity);
}

int KMGEN_ClampInt(int value, int minValue, int maxValue)
{
    if (value < minValue) return minValue;
    if (value > maxValue) return maxValue;
    return value;
}

float KMGEN_ClampFloat(float value, float minValue, float maxValue)
{
    if (value < minValue) return minValue;
    if (value > maxValue) return maxValue;
    return value;
}

float KMGEN_NormalizeYaw(float yaw)
{
    while (yaw > 180.0) yaw -= 360.0;
    while (yaw < -180.0) yaw += 360.0;
    return yaw;
}

void KMGEN_CopyVector(const float input[3], float output[3])
{
    output[0] = input[0];
    output[1] = input[1];
    output[2] = input[2];
}

void KMGEN_GetGateModeName(int mode, char[] buffer, int maxlen)
{
    switch (mode)
    {
        case 1: strcopy(buffer, maxlen, "OPEN");
        case 2: strcopy(buffer, maxlen, "DISABLE");
        case 3: strcopy(buffer, maxlen, "MOVE");
        default: strcopy(buffer, maxlen, "AUTO");
    }
}
