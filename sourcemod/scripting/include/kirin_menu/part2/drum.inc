// Generated from D/Drum Fire.sp at 492f8deebcc705dbdd9bc3eca6d9b2e1ec4c83a2
// Kirin Menu Part 2: all module symbols prefixed to avoid cross-module conflicts.
/**
 * Kirin Fire Drum - L4D2 - v1.4.0
 * Crosshair placement, map saves, health, native Molotov spills and infected attacks.
 * Standard SourceMod SDKTools/SDKHooks; no custom includes or gamedata.
 */






#define KMD_PLUGIN_VERSION "1.4.0"
#define KMD_MAX_DRUM_HEALTH 2000000000
#define KMD_NUMBER_TEXT_LENGTH 96
#define KMD_DRUM_MODEL "models/props_junk/barrel_fire.mdl"
#define KMD_FIRE_PARTICLE "fire_small_01"
#define KMD_MAX_DRUMS 32
#define KMD_MAX_SPILLS 32
#define KMD_TRACKED_ENTITIES 4096
#define KMD_CHECK_INTERVAL 0.20
#define KMD_DAMAGE_INTERVAL 0.50
#define KMD_DRUM_TOP 42.0
#define KMD_ATTACK_SCAN_INTERVAL 1.0
#define KMD_ATTACK_ORDER_INTERVAL 2.0
#define KMD_ATTACK_STUCK_TIME 8.0
#define KMD_ATTACK_RETRY_TIME 5.0



ConVar KMD_g_Radius, KMD_g_BurnTime, KMD_g_DefaultHealth, KMD_g_AutoSave;
ConVar KMD_g_SurvivorDamage, KMD_g_SIDamage, KMD_g_TankDamage, KMD_g_CommonDamage, KMD_g_WitchDamage;
ConVar KMD_g_SpillEnabled, KMD_g_LegacySpillRadius, KMD_g_SpillTime;
ConVar KMD_g_InfectedAttack, KMD_g_AttackRadius;
ConVar KMD_g_CommonAttackDamage, KMD_g_SIAttackDamage, KMD_g_TankAttackDamage;
Handle KMD_g_CheckTimer;


bool KMD_g_MapReady, KMD_g_ConfigsReady, KMD_g_RoundActive, KMD_g_RestorePending, KMD_g_StorageReady, KMD_g_SaveBlocked;
int KMD_g_RestoreGeneration;
char KMD_g_MapFile[PLATFORM_MAX_PATH];

bool KMD_g_DrumUsed[KMD_MAX_DRUMS], KMD_g_DrumBroken[KMD_MAX_DRUMS], KMD_g_DrumLit[KMD_MAX_DRUMS];
bool KMD_g_DrumSaved[KMD_MAX_DRUMS];
int KMD_g_DrumRef[KMD_MAX_DRUMS] = {INVALID_ENT_REFERENCE, ...};
int KMD_g_DrumFlameRef[KMD_MAX_DRUMS] = {INVALID_ENT_REFERENCE, ...};
int KMD_g_DrumMaxHealth[KMD_MAX_DRUMS], KMD_g_DrumHealth[KMD_MAX_DRUMS];
// Integer HP preserves small hits even at 1b HP; fractional damage is carried forward.
float KMD_g_DrumDamageFraction[KMD_MAX_DRUMS], KMD_g_DrumPosition[KMD_MAX_DRUMS][3];
int KMD_g_MovingRef[MAXPLAYERS + 1] = {INVALID_ENT_REFERENCE, ...};

bool KMD_g_SpillUsed[KMD_MAX_SPILLS];
int KMD_g_SpillRef[KMD_MAX_SPILLS] = {INVALID_ENT_REFERENCE, ...};
float KMD_g_SpillUntil[KMD_MAX_SPILLS];

// Entity references prevent old burn state from following a recycled edict.
int KMD_g_BurnTargetRef[KMD_TRACKED_ENTITIES] = {INVALID_ENT_REFERENCE, ...};
int KMD_g_BurnSourceRef[KMD_TRACKED_ENTITIES] = {INVALID_ENT_REFERENCE, ...};
int KMD_g_BurnVisualRef[KMD_TRACKED_ENTITIES] = {INVALID_ENT_REFERENCE, ...};
int KMD_g_OwnNativeFlameRef[KMD_TRACKED_ENTITIES] = {INVALID_ENT_REFERENCE, ...};
float KMD_g_BurnUntil[KMD_TRACKED_ENTITIES], KMD_g_NextDamage[KMD_TRACKED_ENTITIES];
float KMD_g_NextIgnite[KMD_TRACKED_ENTITIES];

// Own only the bot orders issued for these drums. Never command human SI.
int KMD_g_AttackerRef[KMD_TRACKED_ENTITIES] = {INVALID_ENT_REFERENCE, ...};
int KMD_g_AttackDrumRef[KMD_TRACKED_ENTITIES] = {INVALID_ENT_REFERENCE, ...};
float KMD_g_NextAttackOrder[KMD_TRACKED_ENTITIES], KMD_g_AttackProgressUntil[KMD_TRACKED_ENTITIES];
float KMD_g_AttackBestDistance[KMD_TRACKED_ENTITIES], KMD_g_AttackRetryUntil[KMD_TRACKED_ENTITIES];
int KMD_g_DrumScriptRef = INVALID_ENT_REFERENCE;
float KMD_g_NextAttackScan, KMD_g_ScriptRetryUntil;
bool KMD_g_AttackScriptWarned;

static const char KMD_g_DrumCommands[][] =
{
    "drum", "drum_menu", "drum_toggle", "drum_move", "drum_move_cancel",
    "drum_health", "drum_save", "drum_remove", "drum_remove_all", "drum_clear"
};
static const char KMD_g_DrumShortCommands[][] =
{
    "ds", "dm", "dt", "dmv", "dmc", "dh", "dsv", "dr", "dra", "dc"
};

enum KMD_DrumSetting
{
    Setting_Radius, Setting_BurnTime, Setting_Health, Setting_AutoSave,
    Setting_SurvivorDamage, Setting_SIDamage, Setting_TankDamage,
    Setting_CommonDamage, Setting_WitchDamage,
    Setting_Spill, Setting_LegacySpillRadius, Setting_SpillTime,
    Setting_InfectedAttack, Setting_AttackRadius,
    Setting_CommonAttackDamage, Setting_SIAttackDamage, Setting_TankAttackDamage,
    Setting_Count
};

// Initials of kirin_drum_*; keep both letters of SI to distinguish survivor damage.
static const char KMD_g_SettingNames[][] =
{
    "kdr", "kdbt", "kdh", "kda", "kdsd", "kdsid", "kdtd", "kdcd", "kdwd",
    "kds", "kdsr", "kdst", "kdia", "kdar", "kdcad", "kdsiad", "kdtad"
};
ConVar KMD_g_Settings[Setting_Count], KMD_g_SettingAliases[Setting_Count];
// Fallbacks also cover reloads, where existing engine cvars retain disabled bounds.
float KMD_g_SettingMin[Setting_Count] =
{
    25.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
    0.0, 40.0, 1.0, 0.0, 50.0, 0.0, 0.0, 0.0
};
float KMD_g_SettingMax[Setting_Count] =
{
    160.0, 30.0, 2000000000.0, 1.0, 1000.0, 1000.0, 1000.0, 1000.0, 1000.0,
    1.0, 240.0, 60.0, 1.0, 1000.0, 100000.0, 100000.0, 100000.0
};
char KMD_g_SettingValues[Setting_Count][KMD_NUMBER_TEXT_LENGTH];
bool KMD_g_SyncingSettings;
int KMD_g_DefaultHealthValue = 300;

// Sleep with no drum, spill or afterburn. Restore saved drums on map reload.
bool KMD_RuntimeNeeded()
{
    if (!KMD_g_MapReady || !KMD_g_RoundActive || KMD_g_RestorePending) return false;
    for (int i = 0; i < KMD_MAX_DRUMS; i++)
        if (KMD_g_DrumUsed[i] && !KMD_g_DrumBroken[i]) return true;
    for (int i = 0; i < KMD_MAX_SPILLS; i++)
        if (KMD_g_SpillUsed[i]) return true;
    for (int i = 1; i < KMD_TRACKED_ENTITIES; i++)
        if (KMD_g_BurnTargetRef[i] != INVALID_ENT_REFERENCE) return true;
    return false;
}

void KMD_RuntimeRefresh()
{
    if (KMD_RuntimeNeeded())
    {
        if (KMD_g_CheckTimer == null)
            KMD_g_CheckTimer = CreateTimer(KMD_CHECK_INTERVAL, KMD_Timer_CheckFire, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
    else if (KMD_g_CheckTimer != null)
    {
        delete KMD_g_CheckTimer;
        KMD_g_CheckTimer = null;
    }
}

public void KMD_OnPluginStart()
{
    if (GetEngineVersion() != Engine_Left4Dead2)
    {
        SetFailState("Kirin Fire Drum is for Left 4 Dead 2 only.");
        return;
    }

    ConVar version = CreateConVar("kirin_drum_version", KMD_PLUGIN_VERSION, "Kirin Fire Drum version.",
        FCVAR_NOTIFY | FCVAR_DONTRECORD);
    version.SetString(KMD_PLUGIN_VERSION);
    KMD_g_Radius = CreateConVar("kirin_drum_radius", "60", "Drum burn radius (units).",
        0, true, 25.0, true, 160.0);
    KMD_g_BurnTime = CreateConVar("kirin_drum_burn_time", "5", "Afterburn duration after leaving fire (seconds).",
        0, true, 1.0, true, 30.0);
    KMD_g_DefaultHealth = CreateConVar("kirin_drum_health", "300", "Default health for NEW drums; saved drums retain their max health.",
        0, true, 1.0, true, float(KMD_MAX_DRUM_HEALTH));
    KMD_g_AutoSave = CreateConVar("kirin_drum_autosave", "1", "Automatically save placement, movement, health, fire toggle and deletion.",
        0, true, 0.0, true, 1.0);

    KMD_g_SurvivorDamage = CreateConVar("kirin_drum_survivor_damage", "2", "Survivor burn damage every 0.5 seconds.",
        0, true, 0.0, true, 1000.0);
    KMD_g_SIDamage = CreateConVar("kirin_drum_si_damage", "4", "SI extra burn damage every 0.5s, in addition to native infected fire; 0 disables drum ignition for SI.",
        0, true, 0.0, true, 1000.0);
    KMD_g_TankDamage = CreateConVar("kirin_drum_tank_damage", "10", "Tank extra burn damage every 0.5s, in addition to native fire; 0 disables drum ignition for Tanks.",
        0, true, 0.0, true, 1000.0);
    KMD_g_CommonDamage = CreateConVar("kirin_drum_common_damage", "5", "Common extra burn damage every 0.5s, in addition to native fire; 0 disables drum ignition for commons.",
        0, true, 0.0, true, 1000.0);
    KMD_g_WitchDamage = CreateConVar("kirin_drum_witch_damage", "4", "Witch extra burn damage every 0.5s, in addition to native fire; 0 disables drum ignition for Witches.",
        0, true, 0.0, true, 1000.0);

    KMD_g_SpillEnabled = CreateConVar("kirin_drum_spill", "1", "Lit drums spill fire when destroyed.",
        0, true, 0.0, true, 1.0);
    // Retain the old cvar so existing configs load; native Molotov spread is engine-owned.
    KMD_g_LegacySpillRadius = CreateConVar("kirin_drum_spill_radius", "120", "Legacy particle-spill radius; unused for native Molotov spills since v1.3.0.",
        0, true, 40.0, true, 240.0);
    KMD_g_SpillTime = CreateConVar("kirin_drum_spill_time", "8", "Maximum lifetime for plugin Molotov spills; cannot extend the game's native fire lifetime.",
        0, true, 1.0, true, 60.0);

    KMD_g_InfectedAttack = CreateConVar("kirin_drum_infected_attack", "1", "Let nearby common/SI/Tank bots target plugin drums; human SI retain normal controls.",
        0, true, 0.0, true, 1.0);
    KMD_g_AttackRadius = CreateConVar("kirin_drum_attack_radius", "250", "Bot drum targeting distance (units), requiring line of sight and a similar floor height.",
        0, true, 50.0, true, 1000.0);
    KMD_g_CommonAttackDamage = CreateConVar("kirin_drum_common_attack_damage", "10", "Drum damage per real common infected hit; 0 disables common damage and targeting.",
        0, true, 0.0, true, 100000.0);
    KMD_g_SIAttackDamage = CreateConVar("kirin_drum_si_attack_damage", "25", "Drum damage per real SI hit, excluding Tank; 0 disables SI damage and targeting.",
        0, true, 0.0, true, 100000.0);
    KMD_g_TankAttackDamage = CreateConVar("kirin_drum_tank_attack_damage", "100", "Drum damage per real Tank hit; 0 disables Tank damage and targeting.",
        0, true, 0.0, true, 100000.0);
    KMD_BindSetting(Setting_Radius, KMD_g_Radius);
    KMD_BindSetting(Setting_BurnTime, KMD_g_BurnTime);
    KMD_BindSetting(Setting_Health, KMD_g_DefaultHealth);
    KMD_BindSetting(Setting_AutoSave, KMD_g_AutoSave);
    KMD_BindSetting(Setting_SurvivorDamage, KMD_g_SurvivorDamage);
    KMD_BindSetting(Setting_SIDamage, KMD_g_SIDamage);
    KMD_BindSetting(Setting_TankDamage, KMD_g_TankDamage);
    KMD_BindSetting(Setting_CommonDamage, KMD_g_CommonDamage);
    KMD_BindSetting(Setting_WitchDamage, KMD_g_WitchDamage);
    KMD_BindSetting(Setting_Spill, KMD_g_SpillEnabled);
    KMD_BindSetting(Setting_LegacySpillRadius, KMD_g_LegacySpillRadius);
    KMD_BindSetting(Setting_SpillTime, KMD_g_SpillTime);
    KMD_BindSetting(Setting_InfectedAttack, KMD_g_InfectedAttack);
    KMD_BindSetting(Setting_AttackRadius, KMD_g_AttackRadius);
    KMD_BindSetting(Setting_CommonAttackDamage, KMD_g_CommonAttackDamage);
    KMD_BindSetting(Setting_SIAttackDamage, KMD_g_SIAttackDamage);
    KMD_BindSetting(Setting_TankAttackDamage, KMD_g_TankAttackDamage);
    ConVar shortVersion = CreateConVar("kdv", KMD_PLUGIN_VERSION, "Kirin Fire Drum version (read only).", FCVAR_DONTRECORD);
    version.AddChangeHook(KMD_VersionSettingChanged);
    shortVersion.AddChangeHook(KMD_VersionSettingChanged);
    shortVersion.SetString(KMD_PLUGIN_VERSION);
    RegAdminCmd("sm_kdv", KMD_Command_Version, ADMFLAG_CHEATS, "Show the read-only Kirin Fire Drum version.");

    RegAdminCmd("sm_drum", KMD_Command_Place, ADMFLAG_CHEATS, "Place a lit drum at the crosshair.");
    RegAdminCmd("sm_drum_remove", KMD_Command_Remove, ADMFLAG_CHEATS, "Remove the aimed plugin drum.");
    RegAdminCmd("sm_drum_remove_all", KMD_Command_Clear, ADMFLAG_CHEATS, "Remove all plugin drums, their spills and saved positions on this map.");
    RegAdminCmd("sm_drum_clear", KMD_Command_Clear, ADMFLAG_CHEATS, "Remove all plugin drums, spilled fire and saved drums on this map.");
    RegAdminCmd("sm_drum_toggle", KMD_Command_Toggle, ADMFLAG_CHEATS, "Turn the aimed drum fire on/off.");
    RegAdminCmd("sm_drum_move", KMD_Command_Move, ADMFLAG_CHEATS, "First select a drum; run again to move it to the crosshair.");
    RegAdminCmd("sm_drum_move_cancel", KMD_Command_MoveCancel, ADMFLAG_CHEATS, "Cancel drum movement.");
    RegAdminCmd("sm_drum_save", KMD_Command_Save, ADMFLAG_CHEATS, "Save the current map layout, including temporarily broken drums.");
    RegAdminCmd("sm_drum_health", KMD_Command_Health, ADMFLAG_CHEATS, "View or refill aimed drum health; accepts 1k, 1.5k, 1m, 1b (maximum 2b).");
    RegAdminCmd("sm_drum_menu", KMD_Command_Menu, ADMFLAG_CHEATS, "Open the drum management menu.");
    for (int i = 0; i < sizeof(KMD_g_DrumShortCommands); i++)
    {
        char command[40], description[128];
        FormatEx(command, sizeof(command), "sm_%s", KMD_g_DrumShortCommands[i]);
        FormatEx(description, sizeof(description), "Short alias for sm_%s; checks the original command's admin access.", KMD_g_DrumCommands[i]);
        // Access is checked against the original command in the callback, including overrides.
        RegAdminCmd(command, KMD_Command_Short, 0, description);
    }

    HookEvent("round_start", KMD_Event_RoundReset, EventHookMode_PostNoCopy);
    HookEvent("round_end", KMD_Event_RoundReset, EventHookMode_PostNoCopy);
    HookEvent("player_death", KMD_Event_PlayerReset);
    HookEvent("player_spawn", KMD_Event_PlayerReset);
    HookEvent("player_team", KMD_Event_PlayerReset);
    AddCommandListener(KMD_Command_Chat, "say");
    AddCommandListener(KMD_Command_Chat, "say_team");
    AutoExecConfig(true, "Kirin_FireDrum");
}

public void KMD_OnMapStart()
{
    KMD_ResetRuntime(true);
    KMD_g_AttackScriptWarned = false;
    KMD_g_ScriptRetryUntil = 0.0;
    KMD_g_ConfigsReady = false;
    KMD_g_RoundActive = true;
    KMD_g_RestorePending = true;
    KMD_g_SaveBlocked = false;
    KMD_g_RestoreGeneration++;

    if (PrecacheModel(KMD_DRUM_MODEL, true) <= 0 || !KMD_PrecacheParticle(KMD_FIRE_PARTICLE))
    {
        SetFailState("Cannot precache standard L4D2 drum/fire assets.");
        return;
    }
    KMD_BuildMapFile();
    KMD_g_MapReady = true;
    // No recurring timer until a drum or saved layout is active.
}

public void KMD_OnConfigsExecuted()
{
    KMD_g_ConfigsReady = true;
    if (KMD_g_MapReady && KMD_g_RoundActive && KMD_g_RestorePending)
    {
        KMD_RestoreLayout();
    }
}

public void KMD_OnMapEnd()
{
    KMD_g_MapReady = false;
    KMD_g_RoundActive = false;
    KMD_g_RestorePending = false;
    KMD_g_RestoreGeneration++;
    delete KMD_g_CheckTimer;
    KMD_ResetRuntime(true);
}

public void KMD_OnPluginEnd()
{
    delete KMD_g_CheckTimer;
    KMD_ResetRuntime(true);
    for (int i = 0; i < view_as<int>(Setting_Count); i++)
    {
        if (KMD_g_Settings[i] == null) continue;
        KMD_g_Settings[i].SetBounds(ConVarBound_Lower, true, KMD_g_SettingMin[i]);
        KMD_g_Settings[i].SetBounds(ConVarBound_Upper, true, KMD_g_SettingMax[i]);
    }
}

public void KMD_OnClientDisconnect(int client)
{
    KMD_g_MovingRef[client] = INVALID_ENT_REFERENCE;
    KMD_StopBurn(client, false);
    KMD_ReleaseDrumAttacker(client, false);
}

public void KMD_Event_PlayerReset(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client > 0)
    {
        KMD_g_MovingRef[client] = INVALID_ENT_REFERENCE;
        KMD_StopBurn(client, false);
        KMD_ReleaseDrumAttacker(client, false);
    }
}

public void KMD_Event_RoundReset(Event event, const char[] name, bool dontBroadcast)
{
    KMD_g_RestoreGeneration++;
    KMD_ResetRuntime(true);
    KMD_g_RoundActive = StrEqual(name, "round_start");
    KMD_g_RestorePending = KMD_g_RoundActive;
    if (KMD_g_RoundActive)
    {
        CreateTimer(0.4, KMD_Timer_Restore, KMD_g_RestoreGeneration, TIMER_FLAG_NO_MAPCHANGE);
    }
}

public Action KMD_Timer_Restore(Handle timer, any generation)
{
    if (generation == KMD_g_RestoreGeneration && KMD_g_MapReady && KMD_g_ConfigsReady
        && KMD_g_RoundActive && KMD_g_RestorePending)
    {
        KMD_RestoreLayout();
    }
    return Plugin_Stop;
}

// Expand decimal shorthand as text, avoiding float rounding for integer HP.
// k = 10^3, m = 10^6, b/g = 10^9, t = 10^12, q = 10^15.
bool KMD_ParseCompactNumber(const char[] input, char[] output, int outputLength)
{
    int length = strlen(input);
    if (length == 0 || length > 63)
    {
        return false;
    }
    int shift;
    switch (input[length - 1])
    {
        case 'k', 'K': shift = 3;
        case 'm', 'M': shift = 6;
        case 'b', 'B', 'g', 'G': shift = 9;
        case 't', 'T': shift = 12;
        case 'q', 'Q': shift = 15;
    }
    if (shift != 0)
    {
        length--;
    }
    char digits[64];
    int count, point;
    bool decimal;
    for (int i = 0; i < length; i++)
    {
        if (input[i] >= '0' && input[i] <= '9')
        {
            digits[count++] = input[i];
            if (!decimal) point++;
        }
        else if (input[i] == '.' && !decimal)
        {
            decimal = true;
        }
        else
        {
            return false;
        }
    }
    if (count == 0)
    {
        return false;
    }
    point += shift;
    int first;
    while (first < count && digits[first] == '0') first++;
    if (first == count)
    {
        if (outputLength < 2) return false;
        strcopy(output, outputLength, "0");
        return true;
    }
    int last = count;
    while (last > first && digits[last - 1] == '0') last--;
    char expanded[KMD_NUMBER_TEXT_LENGTH];
    int written;
    if (point <= first)
    {
        expanded[written++] = '0';
        expanded[written++] = '.';
        for (int i = point; i < first; i++) expanded[written++] = '0';
    }
    else
    {
        for (int i = first; i < point; i++)
        {
            if (i < count) expanded[written++] = digits[i];
            else expanded[written++] = '0';
        }
        if (last > point) expanded[written++] = '.';
    }
    int start = point > first ? point : first;
    for (int i = start; i < last; i++) expanded[written++] = digits[i];
    expanded[written] = '\0';
    if (written >= outputLength) return false;
    strcopy(output, outputLength, expanded);
    return true;
}

bool KMD_ParseWholeNumber(const char[] input, int maximum, int &value)
{
    value = 0;
    if (input[0] == '\0') return false;
    for (int i = 0; input[i] != '\0'; i++)
    {
        int digit = input[i] - '0';
        if (digit < 0 || digit > 9 || value > maximum / 10
            || (value == maximum / 10 && digit > maximum % 10))
        {
            return false;
        }
        value = value * 10 + digit;
    }
    return true;
}

bool KMD_ValidateSetting(int setting, const char[] input, char[] normalized, int length)
{
    if (!KMD_ParseCompactNumber(input, normalized, length)) return false;
    if (setting == view_as<int>(Setting_Health))
    {
        int health;
        return KMD_ParseWholeNumber(normalized, KMD_MAX_DRUM_HEALTH, health) && health >= 1;
    }
    if (setting == view_as<int>(Setting_AutoSave) || setting == view_as<int>(Setting_Spill)
        || setting == view_as<int>(Setting_InfectedAttack))
    {
        int enabled;
        return KMD_ParseWholeNumber(normalized, 1, enabled);
    }
    float value = StringToFloat(normalized);
    return value == value && value >= KMD_g_SettingMin[setting] && value <= KMD_g_SettingMax[setting];
}

void KMD_BindSetting(KMD_DrumSetting setting, ConVar convar)
{
    int index = view_as<int>(setting);
    KMD_g_Settings[index] = convar;
    convar.GetBounds(ConVarBound_Lower, KMD_g_SettingMin[index]);
    convar.GetBounds(ConVarBound_Upper, KMD_g_SettingMax[index]);
    if (setting == Setting_Health) KMD_g_SettingMax[index] = float(KMD_MAX_DRUM_HEALTH);
    // Decode the whole suffix before checking bounds; engine clamping sees only "1" in "1k".
    convar.SetBounds(ConVarBound_Lower, false);
    convar.SetBounds(ConVarBound_Upper, false);
    char current[KMD_NUMBER_TEXT_LENGTH], normalized[KMD_NUMBER_TEXT_LENGTH], description[192], fullName[64];
    convar.GetString(current, sizeof(current));
    if (!KMD_ValidateSetting(index, current, normalized, sizeof(normalized)))
    {
        convar.GetDefault(current, sizeof(current));
        KMD_ValidateSetting(index, current, normalized, sizeof(normalized));
    }
    convar.GetName(fullName, sizeof(fullName));
    FormatEx(description, sizeof(description), "Alias for %s. Accepts k/m/b/t/q; range %.0f to %.0f. Old and short names share one value.",
        fullName, KMD_g_SettingMin[index], KMD_g_SettingMax[index]);
    // Keep aliases out of autogenerated configs so a second default cannot override an old config.
    KMD_g_SettingAliases[index] = CreateConVar(KMD_g_SettingNames[index], normalized, description, FCVAR_DONTRECORD);
    KMD_SyncSetting(index, normalized);
    convar.AddChangeHook(KMD_CompactSettingChanged);
    KMD_g_SettingAliases[index].AddChangeHook(KMD_CompactSettingChanged);
    char command[40];
    FormatEx(command, sizeof(command), "sm_%s", KMD_g_SettingNames[index]);
    RegAdminCmd(command, KMD_Command_Setting, ADMFLAG_CHEATS, description);
}

void KMD_SyncSetting(int setting, const char[] normalized)
{
    bool changed = !StrEqual(KMD_g_SettingValues[setting], normalized);
    strcopy(KMD_g_SettingValues[setting], sizeof(KMD_g_SettingValues[]), normalized);
    if (setting == view_as<int>(Setting_Health))
    {
        KMD_ParseWholeNumber(normalized, KMD_MAX_DRUM_HEALTH, KMD_g_DefaultHealthValue);
    }
    KMD_g_SyncingSettings = true;
    KMD_g_Settings[setting].SetString(normalized);
    KMD_g_SettingAliases[setting].SetString(normalized);
    KMD_g_SyncingSettings = false;
    if (changed && setting >= view_as<int>(Setting_InfectedAttack))
    {
        KMD_ReleaseAllDrumAttackers();
        KMD_g_NextAttackScan = 0.0;
    }
}

public void KMD_CompactSettingChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    if (KMD_g_SyncingSettings) return;
    for (int i = 0; i < view_as<int>(Setting_Count); i++)
    {
        if (convar != KMD_g_Settings[i] && convar != KMD_g_SettingAliases[i]) continue;
        char normalized[KMD_NUMBER_TEXT_LENGTH];
        if (KMD_ValidateSetting(i, newValue, normalized, sizeof(normalized)))
        {
            KMD_SyncSetting(i, normalized);
        }
        else
        {
            LogError("Invalid %s value '%s'; retained %s. Accepts k/m/b/t/q within %.0f..%.0f.",
                KMD_g_SettingNames[i], newValue, KMD_g_SettingValues[i], KMD_g_SettingMin[i], KMD_g_SettingMax[i]);
            // Avoid using a buffer that SyncSetting writes back into.
            strcopy(normalized, sizeof(normalized), KMD_g_SettingValues[i]);
            KMD_SyncSetting(i, normalized);
        }
        return;
    }
}

public void KMD_VersionSettingChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    if (!StrEqual(newValue, KMD_PLUGIN_VERSION)) convar.SetString(KMD_PLUGIN_VERSION);
}

public Action KMD_Command_Version(int client, int args)
{
    if (!CheckCommandAccess(client, "sm_kdv", ADMFLAG_CHEATS))
    {
        ReplyToCommand(client, "[Drum] Tiada akses untuk command ini.");
        return Plugin_Handled;
    }
    ReplyToCommand(client, "[Drum] kdv = %s (kirin_drum_version; read only).", KMD_PLUGIN_VERSION);
    return Plugin_Handled;
}

int KMD_FindSetting(const char[] name)
{
    for (int i = 0; i < view_as<int>(Setting_Count); i++)
    {
        if (StrEqual(name, KMD_g_SettingNames[i], false)) return i;
    }
    return -1;
}

Action KMD_HandleSettingCommand(int client, int setting, const char[] argument)
{
    char command[40];
    FormatEx(command, sizeof(command), "sm_%s", KMD_g_SettingNames[setting]);
    if (!CheckCommandAccess(client, command, ADMFLAG_CHEATS))
    {
        ReplyToCommand(client, "[Drum] Tiada akses untuk command ini.");
        return Plugin_Handled;
    }
    char fullName[64];
    KMD_g_Settings[setting].GetName(fullName, sizeof(fullName));
    if (argument[0] == '\0')
    {
        ReplyToCommand(client, "[Drum] %s = %s (%s). Ubah: %s <nilai>; boleh guna k/m/b/t/q.",
            KMD_g_SettingNames[setting], KMD_g_SettingValues[setting], fullName, KMD_g_SettingNames[setting]);
        return Plugin_Handled;
    }
    char normalized[KMD_NUMBER_TEXT_LENGTH];
    if (!KMD_ValidateSetting(setting, argument, normalized, sizeof(normalized)))
    {
        ReplyToCommand(client, "[Drum] %s: guna nilai %.0f hingga %.0f. Contoh: 1k, 1.5k, 1m; health mesti HP bulat, suis hanya 0/1.",
            KMD_g_SettingNames[setting], KMD_g_SettingMin[setting], KMD_g_SettingMax[setting]);
        return Plugin_Handled;
    }
    KMD_SyncSetting(setting, normalized);
    ReplyToCommand(client, "[Drum] %s = %s.", KMD_g_SettingNames[setting], normalized);
    if (setting == view_as<int>(Setting_LegacySpillRadius))
    {
        ReplyToCommand(client, "[Drum] Cvar legacy; radius Molotov native tetap mengikut game.");
    }
    return Plugin_Handled;
}

public Action KMD_Command_Setting(int client, int args)
{
    char command[40], argument[512];
    GetCmdArg(0, command, sizeof(command));
    int setting = KMD_FindSetting(command[3]);
    if (setting == -1) return Plugin_Handled;
    if (args > 0)
    {
        GetCmdArgString(argument, sizeof(argument));
        StripQuotes(argument);
        TrimString(argument);
    }
    return KMD_HandleSettingCommand(client, setting, argument);
}

int KMD_FindDrumAction(const char[] name)
{
    for (int i = 0; i < sizeof(KMD_g_DrumCommands); i++)
    {
        if (StrEqual(name, KMD_g_DrumCommands[i], false)
            || StrEqual(name, KMD_g_DrumShortCommands[i], false)) return i;
    }
    return -1;
}

Action KMD_RunDrumAction(int client, int action, const char[] argument)
{
    if (action == 7 && StrEqual(argument, "all", false)) action = 8;
    char adminCommand[48];
    FormatEx(adminCommand, sizeof(adminCommand), "sm_%s", KMD_g_DrumCommands[action]);
    if (!CheckCommandAccess(client, adminCommand, ADMFLAG_CHEATS))
    {
        ReplyToCommand(client, "[Drum] Tiada akses untuk command ini.");
        return Plugin_Handled;
    }
    if (action != 5 && argument[0] != '\0'
        && !((action == 7 || action == 8) && StrEqual(argument, "all", false)))
    {
        ReplyToCommand(client, "[Drum] Guna %s tanpa argumen.", KMD_g_DrumShortCommands[action]);
        return Plugin_Handled;
    }
    switch (action)
    {
        case 0: return KMD_Command_Place(client, 0);
        case 1: return KMD_Command_Menu(client, 0);
        case 2: return KMD_Command_Toggle(client, 0);
        case 3: return KMD_Command_Move(client, 0);
        case 4: return KMD_Command_MoveCancel(client, 0);
        case 5: return KMD_HandleHealthCommand(client, argument);
        case 6: return KMD_Command_Save(client, 0);
        case 7: return KMD_Command_Remove(client, 0);
        case 8, 9: return KMD_Command_Clear(client, 0);
    }
    return Plugin_Handled;
}

public Action KMD_Command_Short(int client, int args)
{
    char command[40], argument[512];
    GetCmdArg(0, command, sizeof(command));
    int action = KMD_FindDrumAction(command[3]);
    if (action == -1) return Plugin_Handled;
    if (args > 0)
    {
        GetCmdArgString(argument, sizeof(argument));
        StripQuotes(argument);
        TrimString(argument);
    }
    return KMD_RunDrumAction(client, action, argument);
}

public Action KMD_Command_Chat(int client, const char[] command, int args)
{
    if (client <= 0 || !IsClientInGame(client))
    {
        return Plugin_Continue;
    }
    char message[512], name[40], argument[512];
    GetCmdArgString(message, sizeof(message));
    StripQuotes(message);
    TrimString(message);
    int next = BreakString(message, name, sizeof(name));
    if (next != -1)
    {
        strcopy(argument, sizeof(argument), message[next]);
        TrimString(argument);
        StripQuotes(argument);
        TrimString(argument);
    }
    int action = KMD_FindDrumAction(name);
    int setting = KMD_FindSetting(name);
    bool version = StrEqual(name, "kdv", false);
    if (action == -1 && setting == -1 && !version)
    {
        return Plugin_Continue;
    }
    // Avoid treating ordinary sentences beginning with "drum" as placement commands.
    if (setting == -1 && !version && action != 5 && argument[0] != '\0'
        && !((action == 7 || action == 8) && StrEqual(argument, "all", false)))
    {
        return Plugin_Continue;
    }
    ReplySource previous = SetCmdReplySource(SM_REPLY_TO_CHAT);
    if (version) KMD_Command_Version(client, 0);
    else if (setting != -1) KMD_HandleSettingCommand(client, setting, argument);
    else KMD_RunDrumAction(client, action, argument);
    SetCmdReplySource(previous);
    // Hide the command from public/team chat after handling it.
    return Plugin_Handled;
}

bool KMD_CanEdit(int client)
{
    if (!KMD_g_MapReady || !KMD_g_RoundActive || KMD_g_RestorePending || client <= 0
        || !IsClientInGame(client) || !IsPlayerAlive(client))
    {
        ReplyToCommand(client, "[Drum] Guna command ketika hidup dan round sudah bermula.");
        return false;
    }
    if (GetClientTeam(client) == 3 && GetEntProp(client, Prop_Send, "m_isGhost"))
    {
        ReplyToCommand(client, "[Drum] Keluar ghost mode dahulu.");
        return false;
    }
    return true;
}

public Action KMD_Command_Place(int client, int args)
{
    if (!KMD_CanEdit(client))
    {
        return Plugin_Handled;
    }
    int slot = -1;
    for (int i = 0; i < KMD_MAX_DRUMS; i++)
    {
        if (!KMD_g_DrumUsed[i])
        {
            slot = i;
            break;
        }
    }
    if (slot == -1)
    {
        ReplyToCommand(client, "[Drum] Maksimum %d posisi, termasuk drum yang pecah. Buang posisi atau mula round baru.", KMD_MAX_DRUMS);
        return Plugin_Handled;
    }
    float position[3];
    if (!KMD_GetPlacement(client, position))
    {
        ReplyToCommand(client, "[Drum] Aim tanah/lantai yang ada ruang untuk drum.");
        return Plugin_Handled;
    }

    KMD_g_DrumUsed[slot] = true;
    KMD_g_DrumLit[slot] = true;
    KMD_g_DrumSaved[slot] = false;
    KMD_g_DrumMaxHealth[slot] = KMD_g_DefaultHealthValue;
    KMD_g_DrumPosition[slot] = position;
    if (!KMD_SpawnDrum(slot))
    {
        KMD_g_DrumUsed[slot] = false;
        ReplyToCommand(client, "[Drum] Gagal mencipta drum/api.");
        return Plugin_Handled;
    }
    KMD_RuntimeRefresh();
    ReplyToCommand(client, "[Drum] Drum api diletakkan. Health: %d HP.", KMD_g_DrumMaxHealth[slot]);
    KMD_AutoSaveChange(client);
    return Plugin_Handled;
}

public Action KMD_Command_Remove(int client, int args)
{
    if (!KMD_CanEdit(client)) return Plugin_Handled;
    int slot = KMD_AimDrum(client);
    if (slot == -1)
    {
        ReplyToCommand(client, "[Drum] Aim drum yang mahu dibuang. Buang semua: dra.");
        return Plugin_Handled;
    }
    int reference = KMD_g_DrumRef[slot];
    KMD_RemoveDrumEntities(slot);
    KMD_g_DrumUsed[slot] = false;
    KMD_g_DrumBroken[slot] = false;
    KMD_g_DrumSaved[slot] = false;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (KMD_g_MovingRef[i] == reference) KMD_g_MovingRef[i] = INVALID_ENT_REFERENCE;
    }
    KMD_RuntimeRefresh();
    ReplyToCommand(client, "[Drum] Drum yang diaim dibuang.");
    KMD_AutoSaveChange(client);
    return Plugin_Handled;
}

public Action KMD_Command_Clear(int client, int args)
{
    if (!KMD_g_MapReady || !KMD_g_ConfigsReady || KMD_g_RestorePending)
    {
        ReplyToCommand(client, "[Drum] Tunggu map selesai dimuat.");
        return Plugin_Handled;
    }
    KMD_ResetRuntime(true);
    KMD_RuntimeRefresh();
    KMD_g_SaveBlocked = false;
    // Clear is explicit permanent deletion, including when autosave is disabled.
    if (KMD_SaveLayout())
    {
        ReplyToCommand(client, "[Drum] Semua drum, api tumpah dan simpanan untuk map ini dibuang.");
    }
    else
    {
        ReplyToCommand(client, "[Drum] Drum aktif dibuang, tetapi simpanan gagal dikemas kini. Semak log dan guna dsv.");
    }
    return Plugin_Handled;
}

public Action KMD_Command_Toggle(int client, int args)
{
    if (!KMD_CanEdit(client))
    {
        return Plugin_Handled;
    }
    int slot = KMD_AimDrum(client);
    if (slot == -1)
    {
        ReplyToCommand(client, "[Drum] Aim badan drum plugin ini.");
        return Plugin_Handled;
    }
    bool turnOn = !KMD_g_DrumLit[slot];
    if (turnOn)
    {
        int flame = KMD_CreateFlame(EntRefToEntIndex(KMD_g_DrumRef[slot]), KMD_DRUM_TOP);
        if (flame == -1)
        {
            ReplyToCommand(client, "[Drum] Gagal menyalakan efek api.");
            return Plugin_Handled;
        }
        KMD_g_DrumFlameRef[slot] = EntIndexToEntRef(flame);
    }
    else
    {
        KMD_RemoveReference(KMD_g_DrumFlameRef[slot]);
        KMD_g_DrumFlameRef[slot] = INVALID_ENT_REFERENCE;
    }
    KMD_g_DrumLit[slot] = turnOn;
    KMD_g_DrumSaved[slot] = false;
    ReplyToCommand(client, "[Drum] Api %s.", turnOn ? "dihidupkan" : "dipadamkan");
    KMD_AutoSaveChange(client);
    return Plugin_Handled;
}

public Action KMD_Command_Move(int client, int args)
{
    if (!KMD_CanEdit(client))
    {
        return Plugin_Handled;
    }
    if (KMD_g_MovingRef[client] == INVALID_ENT_REFERENCE)
    {
        int selected = KMD_AimDrum(client);
        if (selected == -1)
        {
            ReplyToCommand(client, "[Drum] Aim drum dahulu dan guna dmv.");
            return Plugin_Handled;
        }
        KMD_g_MovingRef[client] = KMD_g_DrumRef[selected];
        ReplyToCommand(client, "[Drum] Drum dipilih. Aim lokasi baru dan guna dmv lagi. Batal: dmc.");
        return Plugin_Handled;
    }
    int drum = EntRefToEntIndex(KMD_g_MovingRef[client]);
    int slot = KMD_FindDrum(drum);
    if (slot == -1)
    {
        KMD_g_MovingRef[client] = INVALID_ENT_REFERENCE;
        ReplyToCommand(client, "[Drum] Drum yang dipilih sudah tiada. Pilih semula.");
        return Plugin_Handled;
    }
    float position[3];
    if (!KMD_GetPlacement(client, position, drum))
    {
        ReplyToCommand(client, "[Drum] Lokasi tidak sesuai. Drum kekal di tempat lama; cuba lokasi lain.");
        return Plugin_Handled;
    }
    KMD_ReleaseDrumAttackers(KMD_g_DrumRef[slot]);
    TeleportEntity(drum, position, NULL_VECTOR, NULL_VECTOR);
    KMD_g_DrumPosition[slot] = position;
    KMD_g_DrumSaved[slot] = false;
    KMD_g_MovingRef[client] = INVALID_ENT_REFERENCE;
    ReplyToCommand(client, "[Drum] Drum dipindahkan; health dikekalkan.");
    KMD_AutoSaveChange(client);
    return Plugin_Handled;
}

public Action KMD_Command_MoveCancel(int client, int args)
{
    if (client > 0 && IsClientInGame(client))
    {
        KMD_g_MovingRef[client] = INVALID_ENT_REFERENCE;
        ReplyToCommand(client, "[Drum] Pindah drum dibatalkan.");
    }
    return Plugin_Handled;
}

public Action KMD_Command_Save(int client, int args)
{
    if (!KMD_g_MapReady || !KMD_g_ConfigsReady || !KMD_g_RoundActive || KMD_g_RestorePending)
    {
        ReplyToCommand(client, "[Drum] Tunggu map selesai dimuat.");
        return Plugin_Handled;
    }
    if (KMD_SaveLayout())
    {
        ReplyToCommand(client, "[Drum] Posisi, keadaan api dan max health disimpan untuk map ini.");
    }
    else
    {
        ReplyToCommand(client, "[Drum] Simpan gagal. Semak log server; susunan aktif masih ada.");
    }
    return Plugin_Handled;
}

public Action KMD_Command_Health(int client, int args)
{
    char argument[512];
    if (args > 0)
    {
        GetCmdArgString(argument, sizeof(argument));
        StripQuotes(argument);
        TrimString(argument);
    }
    return KMD_HandleHealthCommand(client, argument);
}

Action KMD_HandleHealthCommand(int client, const char[] argument)
{
    if (!KMD_CanEdit(client))
    {
        return Plugin_Handled;
    }
    int slot = KMD_AimDrum(client);
    if (slot == -1)
    {
        ReplyToCommand(client, "[Drum] Aim badan drum plugin ini.");
        return Plugin_Handled;
    }
    if (argument[0] == '\0')
    {
        ReplyToCommand(client, "[Drum] Health: %d / %d HP. Tukar: dh 1k / dh 1.5k / dh 1m; maksimum 2b.",
            KMD_g_DrumHealth[slot], KMD_g_DrumMaxHealth[slot]);
        return Plugin_Handled;
    }
    int health;
    char normalized[KMD_NUMBER_TEXT_LENGTH];
    if (!KMD_ParseCompactNumber(argument, normalized, sizeof(normalized))
        || !KMD_ParseWholeNumber(normalized, KMD_MAX_DRUM_HEALTH, health) || health < 1)
    {
        ReplyToCommand(client, "[Drum] Health mesti 1 hingga 2b HP, tanpa pecahan HP. Contoh: dh 1k, dh 1.5k, dh 1m.");
        return Plugin_Handled;
    }
    KMD_g_DrumMaxHealth[slot] = health;
    KMD_g_DrumHealth[slot] = health;
    KMD_g_DrumDamageFraction[slot] = 0.0;
    KMD_SetDrumEngineHealth(slot);
    KMD_g_DrumSaved[slot] = false;
    ReplyToCommand(client, "[Drum] Health diatur dan diisi penuh: %d HP.", health);
    KMD_AutoSaveChange(client);
    return Plugin_Handled;
}

public Action KMD_Command_Menu(int client, int args)
{
    if (KMD_CanEdit(client))
    {
        KMD_ShowDrumMenu(client);
    }
    return Plugin_Handled;
}

void KMD_ShowDrumMenu(int client)
{
    int slot = KMD_AimDrum(client);
    Menu menu = new Menu(KMD_Menu_Drum);
    if (slot != -1)
    {
        menu.SetTitle("Drum api\nHealth: %d / %d HP\nApi: %s | Disimpan: %s",
            KMD_g_DrumHealth[slot], KMD_g_DrumMaxHealth[slot],
            KMD_g_DrumLit[slot] ? "ON" : "OFF", KMD_g_DrumSaved[slot] ? "Ya" : "Belum");
    }
    else
    {
        menu.SetTitle("Drum api\nAim drum untuk toggle, pindah atau health.");
    }
    int targetStyle = slot == -1 ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT;
    menu.AddItem("place", "ds - Letak drum baru");
    menu.AddItem("toggle", slot != -1 && KMD_g_DrumLit[slot] ? "dt - Padam api" : "dt - Hidupkan api", targetStyle);
    bool moving = KMD_g_MovingRef[client] != INVALID_ENT_REFERENCE;
    menu.AddItem("move", moving ? "dmv - Letak drum pilihan di crosshair" : "dmv - Pilih drum untuk pindah",
        moving ? ITEMDRAW_DEFAULT : targetStyle);
    menu.AddItem("cancel", "dmc - Batal pindah", moving ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("health", "dh - Lihat health / guna dh 1k", targetStyle);
    menu.AddItem("save", "dsv - Simpan susunan map");
    menu.AddItem("remove", "dr - Buang drum yang diaim", targetStyle);
    menu.AddItem("remove_all", "dra - Buang semua drum");
    menu.ExitBackButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KMD_Menu_Drum(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select) KM2_RememberLastPage(client, menu, item);
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KM2_Tools(client, KM2_DRUM);
        return 0;
    }
    if (action == MenuAction_End)
    {
        delete menu;
    }
    else if (action == MenuAction_Select && KMD_CanEdit(client)
        && CheckCommandAccess(client, "sm_drum_menu", ADMFLAG_CHEATS))
    {
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        char command[40];
        if (StrEqual(info, "place")) strcopy(command, sizeof(command), "sm_drum");
        else if (StrEqual(info, "cancel")) strcopy(command, sizeof(command), "sm_drum_move_cancel");
        else FormatEx(command, sizeof(command), "sm_drum_%s", info);
        if (!CheckCommandAccess(client, command, ADMFLAG_CHEATS))
        {
            ReplyToCommand(client, "[Drum] Tiada akses untuk command ini.");
            KMD_ShowDrumMenu(client);
            return 0;
        }
        if (StrEqual(info, "place")) KMD_Command_Place(client, 0);
        else if (StrEqual(info, "toggle")) KMD_Command_Toggle(client, 0);
        else if (StrEqual(info, "move")) KMD_Command_Move(client, 0);
        else if (StrEqual(info, "cancel")) KMD_Command_MoveCancel(client, 0);
        else if (StrEqual(info, "health")) KMD_Command_Health(client, 0);
        else if (StrEqual(info, "save")) KMD_Command_Save(client, 0);
        else if (StrEqual(info, "remove")) KMD_Command_Remove(client, 0);
        else if (StrEqual(info, "remove_all")) KMD_Command_Clear(client, 0);
        if (IsClientInGame(client) && IsPlayerAlive(client))
        {
            KMD_ShowDrumMenu(client);
        }
    }
    return 0;
}

bool KMD_SpawnDrum(int slot)
{
    int drum = CreateEntityByName("prop_dynamic_override");
    if (drum == -1)
    {
        return false;
    }
    DispatchKeyValue(drum, "model", KMD_DRUM_MODEL);
    DispatchKeyValue(drum, "solid", "6");
    DispatchKeyValue(drum, "fadescale", "0");
    TeleportEntity(drum, KMD_g_DrumPosition[slot], NULL_VECTOR, NULL_VECTOR);
    if (!DispatchSpawn(drum))
    {
        RemoveEntity(drum);
        return false;
    }
    ActivateEntity(drum);
    // Give the damageable prop an opposing team for infected bot targeting.
    if (HasEntProp(drum, Prop_Data, "m_iTeamNum"))
    {
        SetEntProp(drum, Prop_Data, "m_iTeamNum", 2);
    }
    KMD_g_DrumRef[slot] = EntIndexToEntRef(drum);
    KMD_g_DrumBroken[slot] = false;
    KMD_g_DrumHealth[slot] = KMD_g_DrumMaxHealth[slot];
    KMD_g_DrumDamageFraction[slot] = 0.0;
    KMD_SetDrumEngineHealth(slot);
    SetEntProp(drum, Prop_Data, "m_takedamage", 2);
    SDKHook(drum, SDKHook_OnTakeDamage, KMD_Hook_DrumDamage);

    if (KMD_g_DrumLit[slot])
    {
        int flame = KMD_CreateFlame(drum, KMD_DRUM_TOP);
        if (flame == -1)
        {
            KMD_RemoveDrumEntities(slot);
            KMD_g_DrumBroken[slot] = true;
            return false;
        }
        KMD_g_DrumFlameRef[slot] = EntIndexToEntRef(flame);
    }
    return true;
}

void KMD_SetDrumEngineHealth(int slot)
{
    int drum = EntRefToEntIndex(KMD_g_DrumRef[slot]);
    if (drum != INVALID_ENT_REFERENCE)
    {
        SetEntProp(drum, Prop_Data, "m_iHealth", KMD_g_DrumHealth[slot]);
        if (HasEntProp(drum, Prop_Data, "m_iMaxHealth"))
        {
            SetEntProp(drum, Prop_Data, "m_iMaxHealth", KMD_g_DrumMaxHealth[slot]);
        }
    }
}

void KMD_ApplyDrumDamage(int slot, float damage)
{
    if (damage <= 0.0) return;
    if (damage >= float(KMD_MAX_DRUM_HEALTH))
    {
        KMD_g_DrumHealth[slot] = 0;
        KMD_g_DrumDamageFraction[slot] = 0.0;
        return;
    }
    int whole = RoundToFloor(damage);
    float fraction = damage - float(whole) + KMD_g_DrumDamageFraction[slot];
    int carry = RoundToFloor(fraction);
    if (whole >= KMD_g_DrumHealth[slot] - carry)
    {
        KMD_g_DrumHealth[slot] = 0;
        KMD_g_DrumDamageFraction[slot] = 0.0;
    }
    else
    {
        KMD_g_DrumHealth[slot] -= whole + carry;
        KMD_g_DrumDamageFraction[slot] = fraction - float(carry);
    }
}

public Action KMD_Hook_DrumDamage(int victim, int &attacker, int &inflictor, float &damage, int &damageType)
{
    int slot = KMD_FindDrum(victim, true);
    if (slot == -1)
    {
        return Plugin_Continue;
    }
    if (KMD_g_DrumBroken[slot])
    {
        damage = 0.0;
        return Plugin_Handled;
    }
    if (damage > 0.0)
    {
        float infectedDamage = KMD_InfectedDrumDamage(attacker);
        if (infectedDamage >= 0.0)
        {
            damage = infectedDamage;
            if (attacker > 0 && attacker < KMD_TRACKED_ENTITIES
                && KMD_g_AttackerRef[attacker] == EntIndexToEntRef(attacker)
                && KMD_g_AttackDrumRef[attacker] == KMD_g_DrumRef[slot] && damage > 0.0)
            {
                // A genuine hit counts as progress; proximity alone never damages a drum.
                KMD_g_AttackProgressUntil[attacker] = GetGameTime() + KMD_ATTACK_STUCK_TIME;
            }
        }
        KMD_ApplyDrumDamage(slot, damage);
        if (KMD_g_DrumHealth[slot] <= 0)
        {
            KMD_g_DrumHealth[slot] = 0;
            KMD_g_DrumBroken[slot] = true;
            // Remove the prop after the engine damage call has returned.
            RequestFrame(KMD_Frame_BreakDrum, KMD_g_DrumRef[slot]);
        }
        KMD_SetDrumEngineHealth(slot);
    }
    // Health is owned by the plugin; do not let the static model break twice.
    damage = 0.0;
    return Plugin_Handled;
}

public void KMD_Frame_BreakDrum(any reference)
{
    if (!KMD_g_MapReady || !KMD_g_RoundActive)
    {
        return;
    }
    for (int slot = 0; slot < KMD_MAX_DRUMS; slot++)
    {
        if (KMD_g_DrumUsed[slot] && KMD_g_DrumBroken[slot] && KMD_g_DrumRef[slot] == reference)
        {
            bool spill = KMD_g_DrumLit[slot] && KMD_g_SpillEnabled.BoolValue;
            // Clear the barrel collision before creating the engine fire at this position.
            KMD_RemoveDrumEntities(slot);
            if (spill)
            {
                KMD_CreateSpill(KMD_g_DrumPosition[slot]);
            }
            // Keep the saved layout definition. It respawns with full HP next round.
            return;
        }
    }
}

int KMD_FindDrum(int entity, bool includeBroken = false)
{
    if (entity <= MaxClients)
    {
        return -1;
    }
    for (int slot = 0; slot < KMD_MAX_DRUMS; slot++)
    {
        if (KMD_g_DrumUsed[slot] && (includeBroken || !KMD_g_DrumBroken[slot])
            && EntRefToEntIndex(KMD_g_DrumRef[slot]) == entity)
        {
            return slot;
        }
    }
    return -1;
}

int KMD_AimDrum(int client)
{
    return KMD_FindDrum(GetClientAimTarget(client, false));
}

bool KMD_GetPlacement(int client, float position[3], int ignore = -1)
{
    float eye[3], angles[3], normal[3];
    GetClientEyePosition(client, eye);
    GetClientEyeAngles(client, angles);
    Handle trace = TR_TraceRayFilterEx(eye, angles, MASK_SOLID, RayType_Infinite, KMD_Trace_IgnoreActors, ignore);
    if (!TR_DidHit(trace) || TR_StartSolid(trace)
        || (TR_GetSurfaceFlags(trace) & (SURF_SKY | SURF_SKY2D)))
    {
        delete trace;
        return false;
    }
    TR_GetEndPosition(position, trace);
    TR_GetPlaneNormal(trace, normal);
    delete trace;
    if (normal[2] < 0.75)
    {
        return false;
    }
    position[2] += 1.0;
    return KMD_IsPlacementClear(position, ignore);
}

bool KMD_IsPlacementClear(const float position[3], int ignore = -1)
{
    float mins[3] = {-18.0, -18.0, 1.0}, maxs[3] = {18.0, 18.0, 50.0};
    Handle trace = TR_TraceHullFilterEx(position, position, mins, maxs, MASK_PLAYERSOLID, KMD_Trace_IgnoreActors, ignore);
    bool blocked = TR_DidHit(trace) || TR_StartSolid(trace) || TR_AllSolid(trace);
    delete trace;
    return !blocked;
}

public bool KMD_Trace_IgnoreActors(int entity, int contentsMask, any ignore)
{
    if (entity == ignore || (entity > 0 && entity <= MaxClients))
    {
        return false;
    }
    if (entity > MaxClients && IsValidEntity(entity))
    {
        char classname[32];
        GetEntityClassname(entity, classname, sizeof(classname));
        if (StrEqual(classname, "infected") || StrEqual(classname, "witch"))
        {
            return false;
        }
    }
    return true;
}

public bool KMD_Trace_WallsOnly(int entity, int contentsMask, any data)
{
    if (entity == 0)
    {
        return true;
    }
    if (entity > MaxClients && IsValidEntity(entity) && HasEntProp(entity, Prop_Data, "m_ModelName"))
    {
        char model[PLATFORM_MAX_PATH];
        GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));
        return model[0] == '*';
    }
    return false;
}

bool KMD_FireReaches(const float center[3], float height, float radius, const float target[3])
{
    float dz = target[2] - center[2];
    if (dz < -32.0 || dz > 76.0)
    {
        return false;
    }
    float dx = target[0] - center[0], dy = target[1] - center[1];
    if (dx * dx + dy * dy > radius * radius)
    {
        return false;
    }
    float from[3], to[3];
    from = center;
    from[2] += height;
    to = target;
    to[2] += 30.0;
    Handle trace = TR_TraceRayFilterEx(from, to, MASK_SOLID_BRUSHONLY, RayType_EndPoint, KMD_Trace_WallsOnly);
    bool blocked = TR_DidHit(trace) || TR_StartSolid(trace);
    delete trace;
    return !blocked;
}

int KMD_FindFireSource(int target)
{
    float position[3];
    GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", position);
    for (int i = 0; i < KMD_MAX_DRUMS; i++)
    {
        if (!KMD_g_DrumUsed[i] || KMD_g_DrumBroken[i] || !KMD_g_DrumLit[i])
        {
            continue;
        }
        int drum = EntRefToEntIndex(KMD_g_DrumRef[i]);
        if (drum != INVALID_ENT_REFERENCE
            && KMD_FireReaches(KMD_g_DrumPosition[i], KMD_DRUM_TOP, KMD_g_Radius.FloatValue, position))
        {
            return drum;
        }
    }
    // Molotov spills use native damage/ignition; never add a scripted spill burn area.
    return -1;
}

public Action KMD_Timer_CheckFire(Handle timer)
{
    if (!KMD_RuntimeNeeded())
    {
        KMD_g_CheckTimer = null;
        return Plugin_Stop;
    }
    float now = GetGameTime();
    bool hasFire, hasDrums;
    for (int i = 0; i < KMD_MAX_DRUMS; i++)
    {
        if (!KMD_g_DrumUsed[i] || KMD_g_DrumBroken[i])
        {
            continue;
        }
        if (EntRefToEntIndex(KMD_g_DrumRef[i]) == INVALID_ENT_REFERENCE)
        {
            KMD_RemoveDrumEntities(i);
            KMD_g_DrumBroken[i] = true;
        }
        else
        {
            hasDrums = true;
            if (KMD_g_DrumLit[i])
            {
                hasFire = true;
            }
        }
    }
    for (int i = 0; i < KMD_MAX_SPILLS; i++)
    {
        if (KMD_g_SpillUsed[i])
        {
            if (now >= KMD_g_SpillUntil[i] || EntRefToEntIndex(KMD_g_SpillRef[i]) == INVALID_ENT_REFERENCE)
            {
                KMD_RemoveSpill(i);
            }
        }
    }
    if (now >= KMD_g_NextAttackScan)
    {
        KMD_UpdateDrumAttackers(now, hasDrums);
        KMD_g_NextAttackScan = now + KMD_ATTACK_SCAN_INTERVAL;
    }
    if (hasFire)
    {
        for (int client = 1; client <= MaxClients; client++)
        {
            KMD_TouchFire(client, now);
        }
        KMD_ScanInfected("infected", now);
        KMD_ScanInfected("witch", now);
    }
    KMD_ProcessBurns(now);
    return Plugin_Continue;
}

float KMD_InfectedDrumDamage(int attacker)
{
    if (attacker <= 0 || !IsValidEntity(attacker))
    {
        return -1.0;
    }
    if (attacker <= MaxClients)
    {
        if (!IsClientInGame(attacker) || GetClientTeam(attacker) != 3)
        {
            return -1.0;
        }
        return GetEntProp(attacker, Prop_Send, "m_zombieClass") == 8
            ? KMD_g_TankAttackDamage.FloatValue : KMD_g_SIAttackDamage.FloatValue;
    }
    char classname[32];
    GetEntityClassname(attacker, classname, sizeof(classname));
    return StrEqual(classname, "infected") ? KMD_g_CommonAttackDamage.FloatValue : -1.0;
}

bool KMD_IsDrumAttackBot(int entity)
{
    if (!KMD_IsLivingTarget(entity))
    {
        return false;
    }
    if (entity > MaxClients)
    {
        char classname[32];
        GetEntityClassname(entity, classname, sizeof(classname));
        return StrEqual(classname, "infected");
    }
    if (GetClientTeam(entity) != 3 || !IsFakeClient(entity)
        || (HasEntProp(entity, Prop_Send, "m_isIncapacitated")
            && GetEntProp(entity, Prop_Send, "m_isIncapacitated")))
    {
        return false;
    }
    return !KMD_IsPinningSurvivor(entity);
}

bool KMD_IsPinningSurvivor(int client)
{
    static const char victims[][] =
    {
        "m_tongueVictim", "m_pounceVictim", "m_jockeyVictim",
        "m_carryVictim", "m_pummelVictim"
    };
    for (int i = 0; i < sizeof(victims); i++)
    {
        if (HasEntProp(client, Prop_Send, victims[i])
            && GetEntPropEnt(client, Prop_Send, victims[i]) > 0)
        {
            return true;
        }
    }
    return false;
}

void KMD_UpdateDrumAttackers(float now, bool hasDrums)
{
    if (!hasDrums || !KMD_g_InfectedAttack.BoolValue)
    {
        KMD_ReleaseAllDrumAttackers();
        return;
    }
    // Prune dead, recycled, human-controlled and busy actors before issuing orders.
    for (int actor = 1; actor < KMD_TRACKED_ENTITIES; actor++)
    {
        if (KMD_g_AttackerRef[actor] != INVALID_ENT_REFERENCE
            && (EntRefToEntIndex(KMD_g_AttackerRef[actor]) != actor || !KMD_IsDrumAttackBot(actor)))
        {
            // Clear our previous order on a living SI that has become busy as well.
            KMD_ReleaseDrumAttacker(actor);
        }
    }
    for (int client = 1; client <= MaxClients; client++)
    {
        if (KMD_IsDrumAttackBot(client))
        {
            KMD_UpdateDrumAttacker(client, now);
        }
    }
    int common = -1;
    while ((common = FindEntityByClassname(common, "infected")) != -1)
    {
        if (KMD_IsDrumAttackBot(common))
        {
            KMD_UpdateDrumAttacker(common, now);
        }
    }
}

void KMD_UpdateDrumAttacker(int actor, float now)
{
    int actorRef = EntIndexToEntRef(actor);
    if (KMD_g_AttackerRef[actor] != actorRef)
    {
        KMD_ReleaseDrumAttacker(actor, false);
        KMD_g_AttackerRef[actor] = actorRef;
    }
    if (KMD_InfectedDrumDamage(actor) <= 0.0)
    {
        KMD_ReleaseDrumAttacker(actor);
        return;
    }
    if (now < KMD_g_AttackRetryUntil[actor])
    {
        return;
    }
    float origin[3];
    GetEntPropVector(actor, Prop_Data, "m_vecAbsOrigin", origin);
    int slot = KMD_FindDrum(EntRefToEntIndex(KMD_g_AttackDrumRef[actor]));
    float distance = KMD_g_AttackRadius.FloatValue;
    if (slot != -1)
    {
        distance = GetVectorDistance(origin, KMD_g_DrumPosition[slot]);
        if (distance > KMD_g_AttackRadius.FloatValue || !KMD_CanBotSeeDrum(actor, slot, origin))
        {
            KMD_ReleaseDrumAttacker(actor);
            KMD_g_AttackerRef[actor] = actorRef;
            slot = -1;
        }
    }
    if (slot == -1)
    {
        distance = KMD_g_AttackRadius.FloatValue;
        for (int i = 0; i < KMD_MAX_DRUMS; i++)
        {
            if (!KMD_g_DrumUsed[i] || KMD_g_DrumBroken[i]
                || EntRefToEntIndex(KMD_g_DrumRef[i]) == INVALID_ENT_REFERENCE)
            {
                continue;
            }
            float candidateDistance = GetVectorDistance(origin, KMD_g_DrumPosition[i]);
            if (candidateDistance <= distance && KMD_CanBotSeeDrum(actor, i, origin))
            {
                slot = i;
                distance = candidateDistance;
            }
        }
        if (slot == -1)
        {
            KMD_ReleaseDrumAttacker(actor);
            return;
        }
    }

    bool newTarget = KMD_g_AttackDrumRef[actor] != KMD_g_DrumRef[slot];
    if (!newTarget)
    {
        if (distance + 8.0 < KMD_g_AttackBestDistance[actor])
        {
            KMD_g_AttackBestDistance[actor] = distance;
            KMD_g_AttackProgressUntil[actor] = now + KMD_ATTACK_STUCK_TIME;
        }
        if (now >= KMD_g_AttackProgressUntil[actor])
        {
            KMD_ReleaseDrumAttacker(actor);
            KMD_g_AttackerRef[actor] = actorRef;
            KMD_g_AttackRetryUntil[actor] = now + KMD_ATTACK_RETRY_TIME;
            return;
        }
        // Do not restart a melee action every scan when a bot is already in reach.
        if (now < KMD_g_NextAttackOrder[actor] || distance <= 96.0)
        {
            return;
        }
    }
    int drum = EntRefToEntIndex(KMD_g_DrumRef[slot]);
    if (!KMD_CommandDrumBot(actor, drum, false))
    {
        KMD_ReleaseDrumAttacker(actor);
        KMD_g_AttackerRef[actor] = actorRef;
        KMD_g_AttackRetryUntil[actor] = now + KMD_ATTACK_RETRY_TIME;
        return;
    }
    KMD_g_AttackDrumRef[actor] = KMD_g_DrumRef[slot];
    KMD_g_NextAttackOrder[actor] = now + KMD_ATTACK_ORDER_INTERVAL;
    if (newTarget)
    {
        KMD_g_AttackBestDistance[actor] = distance;
        KMD_g_AttackProgressUntil[actor] = now + KMD_ATTACK_STUCK_TIME;
    }
}

bool KMD_CanBotSeeDrum(int actor, int slot, const float origin[3])
{
    if (FloatAbs(origin[2] - KMD_g_DrumPosition[slot][2]) > 76.0)
    {
        return false;
    }
    float start[3], end[3];
    if (actor <= MaxClients)
    {
        GetClientEyePosition(actor, start);
    }
    else
    {
        start = origin;
        start[2] += 35.0;
    }
    end = KMD_g_DrumPosition[slot];
    end[2] += KMD_DRUM_TOP * 0.5;
    Handle trace = TR_TraceRayFilterEx(start, end, MASK_SOLID, RayType_EndPoint, KMD_Trace_IgnoreActors, actor);
    bool visible = !TR_StartSolid(trace) && !TR_AllSolid(trace)
        && (!TR_DidHit(trace) || TR_GetEntityIndex(trace) == EntRefToEntIndex(KMD_g_DrumRef[slot]));
    delete trace;
    return visible;
}

int KMD_GetDrumScript()
{
    int script = EntRefToEntIndex(KMD_g_DrumScriptRef);
    if (script != INVALID_ENT_REFERENCE)
    {
        return script;
    }
    script = CreateEntityByName("logic_script");
    if (script == -1)
    {
        return -1;
    }
    if (!DispatchSpawn(script))
    {
        RemoveEntity(script);
        return -1;
    }
    ActivateEntity(script);
    KMD_g_DrumScriptRef = EntIndexToEntRef(script);
    return script;
}

bool KMD_RunDrumScript(const char[] code, int &result)
{
    result = 0;
    int script = KMD_GetDrumScript();
    if (script == -1)
    {
        return false;
    }
    SetEntProp(script, Prop_Data, "m_iHealth", 0);
    SetVariantString(code);
    bool accepted = AcceptEntityInput(script, "RunScriptCode");
    if (EntRefToEntIndex(KMD_g_DrumScriptRef) != script)
    {
        return false;
    }
    result = GetEntProp(script, Prop_Data, "m_iHealth");
    return accepted;
}

bool KMD_CommandDrumBot(int actor, int drum, bool reset)
{
    float now = GetGameTime();
    if (!reset && now < KMD_g_ScriptRetryUntil)
    {
        return false;
    }
    // Run synchronously on an owned entity, with local variables and an explicit bot.
    // CommandABot returns a bool; confirm it through the script entity's health field.
    char code[512];
    if (reset)
    {
        FormatEx(code, sizeof(code),
            "local b=EntIndexToHScript(%d);if(b!=null)self.SetHealth(CommandABot({cmd=3,bot=b})?1:0);", actor);
    }
    else
    {
        FormatEx(code, sizeof(code),
            "local b=EntIndexToHScript(%d);local d=EntIndexToHScript(%d);if(b!=null&&d!=null)self.SetHealth(CommandABot({cmd=0,bot=b,target=d})?1:0);", actor, drum);
    }
    int result;
    bool success = KMD_RunDrumScript(code, result) && result == 1;
    if (!success && !reset)
    {
        KMD_WarnAttackScript(now);
    }
    return success;
}

void KMD_WarnAttackScript(float now)
{
    KMD_g_ScriptRetryUntil = now + KMD_ATTACK_RETRY_TIME;
    if (!KMD_g_AttackScriptWarned)
    {
        LogError("Kirin drum bot order failed: check L4D2 VScript/CommandABot errors. Retrying after 5s; drum damage and fire remain active.");
        KMD_g_AttackScriptWarned = true;
    }
}

void KMD_ReleaseDrumAttacker(int actor, bool restoreAI = true)
{
    if (actor <= 0 || actor >= KMD_TRACKED_ENTITIES)
    {
        return;
    }
    bool ownsActor = EntRefToEntIndex(KMD_g_AttackerRef[actor]) == actor;
    // Clear a previous drum order without assigning a new target to a busy SI.
    bool liveBot = ownsActor && KMD_IsLivingTarget(actor)
        && (actor > MaxClients || (GetClientTeam(actor) == 3 && IsFakeClient(actor)));
    if (restoreAI && KMD_g_AttackDrumRef[actor] != INVALID_ENT_REFERENCE && liveBot)
    {
        KMD_CommandDrumBot(actor, -1, true);
    }
    KMD_g_AttackerRef[actor] = INVALID_ENT_REFERENCE;
    KMD_g_AttackDrumRef[actor] = INVALID_ENT_REFERENCE;
    KMD_g_NextAttackOrder[actor] = 0.0;
    KMD_g_AttackProgressUntil[actor] = 0.0;
    KMD_g_AttackBestDistance[actor] = 0.0;
    KMD_g_AttackRetryUntil[actor] = 0.0;
}

void KMD_ReleaseDrumAttackers(int drumRef)
{
    if (drumRef == INVALID_ENT_REFERENCE)
    {
        return;
    }
    for (int actor = 1; actor < KMD_TRACKED_ENTITIES; actor++)
    {
        if (KMD_g_AttackDrumRef[actor] == drumRef)
        {
            KMD_ReleaseDrumAttacker(actor);
        }
    }
}

void KMD_ReleaseAllDrumAttackers()
{
    for (int actor = 1; actor < KMD_TRACKED_ENTITIES; actor++)
    {
        if (KMD_g_AttackerRef[actor] != INVALID_ENT_REFERENCE)
        {
            KMD_ReleaseDrumAttacker(actor);
        }
    }
}

void KMD_ScanInfected(const char[] classname, float now)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        KMD_TouchFire(entity, now);
    }
}

bool KMD_IsLivingTarget(int target)
{
    if (target <= 0 || target >= KMD_TRACKED_ENTITIES)
    {
        return false;
    }
    if (target <= MaxClients)
    {
        if (!IsClientInGame(target) || !IsPlayerAlive(target))
        {
            return false;
        }
        int team = GetClientTeam(target);
        return team == 2 || (team == 3 && !GetEntProp(target, Prop_Send, "m_isGhost"));
    }
    if (!IsValidEntity(target) || !HasEntProp(target, Prop_Data, "m_iHealth"))
    {
        return false;
    }
    char classname[32];
    GetEntityClassname(target, classname, sizeof(classname));
    if (!StrEqual(classname, "infected") && !StrEqual(classname, "witch"))
    {
        return false;
    }
    return GetEntProp(target, Prop_Data, "m_iHealth") > 0
        && (!HasEntProp(target, Prop_Data, "m_lifeState")
            || GetEntProp(target, Prop_Data, "m_lifeState") == 0);
}

bool KMD_IsInWater(int entity)
{
    return HasEntProp(entity, Prop_Data, "m_nWaterLevel")
        && GetEntProp(entity, Prop_Data, "m_nWaterLevel") >= 2;
}

float KMD_TargetDamage(int target)
{
    if (target <= MaxClients)
    {
        if (GetClientTeam(target) == 2)
        {
            return KMD_g_SurvivorDamage.FloatValue;
        }
        return GetEntProp(target, Prop_Send, "m_zombieClass") == 8
            ? KMD_g_TankDamage.FloatValue : KMD_g_SIDamage.FloatValue;
    }
    char classname[32];
    GetEntityClassname(target, classname, sizeof(classname));
    return StrEqual(classname, "witch") ? KMD_g_WitchDamage.FloatValue : KMD_g_CommonDamage.FloatValue;
}

void KMD_TouchFire(int target, float now)
{
    if (!KMD_IsLivingTarget(target) || KMD_IsInWater(target))
    {
        return;
    }
    // Survivor damage 0 keeps the visual effect; infected damage 0 opts that class out.
    bool survivor = target <= MaxClients && GetClientTeam(target) == 2;
    if (!survivor && KMD_TargetDamage(target) <= 0.0)
    {
        return;
    }
    int source = KMD_FindFireSource(target);
    if (source == -1)
    {
        return;
    }
    int reference = EntIndexToEntRef(target);
    if (KMD_g_BurnTargetRef[target] != reference)
    {
        KMD_StopBurn(target, false);
        KMD_g_BurnTargetRef[target] = reference;
    }
    if (KMD_g_BurnUntil[target] <= now)
    {
        KMD_g_NextDamage[target] = now;
    }
    KMD_g_BurnUntil[target] = now + KMD_g_BurnTime.FloatValue;
    KMD_g_BurnSourceRef[target] = EntIndexToEntRef(source);
}

void KMD_ProcessBurns(float now)
{
    for (int target = 1; target < KMD_TRACKED_ENTITIES; target++)
    {
        if (KMD_g_BurnTargetRef[target] == INVALID_ENT_REFERENCE)
        {
            continue;
        }
        if (EntRefToEntIndex(KMD_g_BurnTargetRef[target]) != target || !KMD_IsLivingTarget(target))
        {
            KMD_StopBurn(target, false);
            continue;
        }
        bool survivor = target <= MaxClients && GetClientTeam(target) == 2;
        if (KMD_IsInWater(target) || now >= KMD_g_BurnUntil[target]
            || (!survivor && KMD_TargetDamage(target) <= 0.0))
        {
            KMD_StopBurn(target, true);
            continue;
        }
        KMD_EnsureBurnVisual(target, survivor, now);
        if (now >= KMD_g_NextDamage[target])
        {
            KMD_g_NextDamage[target] += KMD_DAMAGE_INTERVAL;
            if (KMD_g_NextDamage[target] < now)
            {
                KMD_g_NextDamage[target] = now + KMD_DAMAGE_INTERVAL;
            }
            int source = EntRefToEntIndex(KMD_g_BurnSourceRef[target]);
            if (source == INVALID_ENT_REFERENCE)
            {
                source = 0;
            }
            float damage = KMD_TargetDamage(target);
            if (damage > 0.0)
            {
                // Infected retain native fire; these are separately configurable EXTRA ticks.
                // A single target state means overlapping drums do not stack these ticks.
                SDKHooks_TakeDamage(target, source, 0, damage, DMG_BURN, -1,
                    NULL_VECTOR, NULL_VECTOR, false);
            }
        }
    }
}

void KMD_EnsureBurnVisual(int target, bool survivor, float now)
{
    if (!survivor && !(GetEntityFlags(target) & FL_ONFIRE)
        && now >= KMD_g_NextIgnite[target])
    {
        KMD_g_NextIgnite[target] = now + 1.0;
        float remaining = KMD_g_BurnUntil[target] - now;
        IgniteEntity(target, remaining, true);
        KMD_g_OwnNativeFlameRef[target] = KMD_NativeFlameReference(target);
    }
    // Custom flames make survivors visibly burn, and cover native-immune commons.
    if ((survivor || !(GetEntityFlags(target) & FL_ONFIRE))
        && EntRefToEntIndex(KMD_g_BurnVisualRef[target]) == INVALID_ENT_REFERENCE)
    {
        int flame = KMD_CreateFlame(target, 24.0);
        if (flame != -1)
        {
            KMD_g_BurnVisualRef[target] = EntIndexToEntRef(flame);
        }
    }
}

int KMD_NativeFlameReference(int target)
{
    int flame = -1;
    if (HasEntProp(target, Prop_Data, "m_hEffectEntity"))
    {
        flame = GetEntPropEnt(target, Prop_Data, "m_hEffectEntity");
    }
    if (KMD_IsFlameEntity(flame))
    {
        return EntIndexToEntRef(flame);
    }
    // Some L4D2 infected expose the flame through their child entity list instead.
    if (HasEntProp(target, Prop_Data, "m_hMoveChild"))
    {
        flame = GetEntPropEnt(target, Prop_Data, "m_hMoveChild");
        for (int limit = 0; limit < 32 && flame > MaxClients && IsValidEntity(flame); limit++)
        {
            if (KMD_IsFlameEntity(flame))
            {
                return EntIndexToEntRef(flame);
            }
            if (!HasEntProp(flame, Prop_Data, "m_hMovePeer"))
            {
                break;
            }
            flame = GetEntPropEnt(flame, Prop_Data, "m_hMovePeer");
        }
    }
    return INVALID_ENT_REFERENCE;
}

bool KMD_IsFlameEntity(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
    {
        return false;
    }
    char classname[32];
    GetEntityClassname(entity, classname, sizeof(classname));
    return StrEqual(classname, "entityflame");
}

void KMD_StopBurn(int target, bool extinguishOwned)
{
    if (target <= 0 || target >= KMD_TRACKED_ENTITIES)
    {
        return;
    }
    int entity = EntRefToEntIndex(KMD_g_BurnTargetRef[target]);
    int ownedFlame = EntRefToEntIndex(KMD_g_OwnNativeFlameRef[target]);
    if (extinguishOwned && entity == target && ownedFlame > MaxClients
        && IsValidEntity(ownedFlame) && KMD_NativeFlameReference(target) == KMD_g_OwnNativeFlameRef[target])
    {
        // Never extinguish a different molotov/native flame that replaced ours.
        ExtinguishEntity(target);
    }
    KMD_RemoveReference(KMD_g_BurnVisualRef[target]);
    KMD_g_BurnTargetRef[target] = INVALID_ENT_REFERENCE;
    KMD_g_BurnSourceRef[target] = INVALID_ENT_REFERENCE;
    KMD_g_BurnVisualRef[target] = INVALID_ENT_REFERENCE;
    KMD_g_OwnNativeFlameRef[target] = INVALID_ENT_REFERENCE;
    KMD_g_BurnUntil[target] = 0.0;
    KMD_g_NextDamage[target] = 0.0;
    KMD_g_NextIgnite[target] = 0.0;
}

void KMD_CreateSpill(const float position[3])
{
    int slot = -1;
    for (int i = 0; i < KMD_MAX_SPILLS; i++)
    {
        if (!KMD_g_SpillUsed[i])
        {
            slot = i;
            break;
        }
    }
    if (slot == -1)
    {
        LogError("All Molotov spill slots are in use.");
        return;
    }
    // DropFire creates a real engine Molotov pool. Its spread, effects and damage
    // belong to L4D2. Capture ONLY an entity created by this synchronous call.
    char code[512];
    FormatEx(code, sizeof(code),
        "local old={};local e=null;while(e=Entities.FindByClassname(e,\"inferno\"))old[e.GetEntityIndex()]<-true;DropFire(Vector(%.3f,%.3f,%.3f));e=null;while(e=Entities.FindByClassname(e,\"inferno\"))if(!(e.GetEntityIndex() in old)){self.SetHealth(e.GetEntityIndex());break;}",
        position[0], position[1], position[2] + 2.0);
    int fire;
    if (!KMD_RunDrumScript(code, fire) || fire <= MaxClients || !IsValidEntity(fire))
    {
        LogError("Cannot create Molotov spill: check entity limit and L4D2 DropFire/VScript errors.");
        return;
    }
    char classname[32];
    GetEntityClassname(fire, classname, sizeof(classname));
    if (!StrEqual(classname, "inferno"))
    {
        LogError("DropFire did not report a valid native inferno entity.");
        return;
    }
    KMD_g_SpillRef[slot] = EntIndexToEntRef(fire);
    KMD_g_SpillUsed[slot] = true;
    KMD_g_SpillUntil[slot] = GetGameTime() + KMD_g_SpillTime.FloatValue;
}

void KMD_RemoveSpill(int slot)
{
    KMD_RemoveReference(KMD_g_SpillRef[slot]);
    KMD_g_SpillRef[slot] = INVALID_ENT_REFERENCE;
    KMD_g_SpillUsed[slot] = false;
    KMD_g_SpillUntil[slot] = 0.0;
}

bool KMD_PrecacheParticle(const char[] name)
{
    int table = FindStringTable("ParticleEffectNames");
    if (table == INVALID_STRING_TABLE)
    {
        return false;
    }
    if (FindStringIndex(table, name) != INVALID_STRING_INDEX)
    {
        return true;
    }
    bool wasLocked = LockStringTables(false);
    AddToStringTable(table, name);
    LockStringTables(wasLocked);
    return FindStringIndex(table, name) != INVALID_STRING_INDEX;
}

int KMD_CreateParticleAt(const char[] effect, const float position[3])
{
    int particle = CreateEntityByName("info_particle_system");
    if (particle == -1)
    {
        return -1;
    }
    DispatchKeyValue(particle, "effect_name", effect);
    DispatchKeyValue(particle, "start_active", "0");
    TeleportEntity(particle, position, NULL_VECTOR, NULL_VECTOR);
    if (!DispatchSpawn(particle))
    {
        RemoveEntity(particle);
        return -1;
    }
    ActivateEntity(particle);
    AcceptEntityInput(particle, "Start");
    return particle;
}

int KMD_CreateFlame(int parent, float height)
{
    float position[3];
    GetEntPropVector(parent, Prop_Data, "m_vecAbsOrigin", position);
    position[2] += height;
    int flame = KMD_CreateParticleAt(KMD_FIRE_PARTICLE, position);
    if (flame != -1)
    {
        SetVariantString("!activator");
        AcceptEntityInput(flame, "SetParent", parent, flame);
    }
    return flame;
}

void KMD_RemoveReference(int reference)
{
    int entity = EntRefToEntIndex(reference);
    if (entity > MaxClients && IsValidEntity(entity))
    {
        RemoveEntity(entity);
    }
}

void KMD_RemoveDrumEntities(int slot)
{
    KMD_ReleaseDrumAttackers(KMD_g_DrumRef[slot]);
    KMD_RemoveReference(KMD_g_DrumFlameRef[slot]);
    KMD_RemoveReference(KMD_g_DrumRef[slot]);
    KMD_g_DrumFlameRef[slot] = INVALID_ENT_REFERENCE;
    KMD_g_DrumRef[slot] = INVALID_ENT_REFERENCE;
    KMD_g_DrumHealth[slot] = 0;
    KMD_g_DrumDamageFraction[slot] = 0.0;
}

void KMD_ResetRuntime(bool eraseDefinitions)
{
    KMD_ReleaseAllDrumAttackers();
    KMD_RemoveReference(KMD_g_DrumScriptRef);
    KMD_g_DrumScriptRef = INVALID_ENT_REFERENCE;
    KMD_g_NextAttackScan = 0.0;
    KMD_g_ScriptRetryUntil = 0.0;
    for (int i = 0; i < KMD_MAX_DRUMS; i++)
    {
        KMD_RemoveDrumEntities(i);
        if (eraseDefinitions)
        {
            KMD_g_DrumUsed[i] = false;
            KMD_g_DrumBroken[i] = false;
            KMD_g_DrumSaved[i] = false;
            KMD_g_DrumLit[i] = false;
        }
    }
    for (int i = 0; i < KMD_MAX_SPILLS; i++)
    {
        KMD_RemoveSpill(i);
    }
    for (int target = 1; target < KMD_TRACKED_ENTITIES; target++)
    {
        if (KMD_g_BurnTargetRef[target] != INVALID_ENT_REFERENCE)
        {
            KMD_StopBurn(target, true);
        }
    }
    for (int client = 1; client <= MaxClients; client++)
    {
        KMD_g_MovingRef[client] = INVALID_ENT_REFERENCE;
    }
}

void KMD_BuildMapFile()
{
    char directory[PLATFORM_MAX_PATH], map[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, directory, sizeof(directory), "data/kirin_firedrums");
    KMD_g_StorageReady = DirExists(directory) || CreateDirectory(directory, 511);
    GetCurrentMap(map, sizeof(map));
    ReplaceString(map, sizeof(map), "/", "_");
    ReplaceString(map, sizeof(map), "\\", "_");
    BuildPath(Path_SM, KMD_g_MapFile, sizeof(KMD_g_MapFile), "data/kirin_firedrums/%s.cfg", map);
    if (!KMD_g_StorageReady)
    {
        LogError("Cannot create fire drum save directory: %s", directory);
    }
}

void KMD_AutoSaveChange(int client)
{
    if (KMD_g_AutoSave.BoolValue)
    {
        if (!KMD_SaveLayout())
        {
            ReplyToCommand(client, "[Drum] Perubahan aktif tetapi simpan gagal. Semak log server dan guna drum_save.");
        }
    }
    else
    {
        ReplyToCommand(client, "[Drum] Autosave OFF. Guna drum_save untuk kekalkan perubahan.");
    }
}

bool KMD_SaveLayout()
{
    if (!KMD_g_StorageReady || KMD_g_SaveBlocked)
    {
        if (KMD_g_SaveBlocked)
        {
            LogError("Cannot overwrite an invalid drum layout. Repair the file or explicitly use sm_drum_clear.");
        }
        return false;
    }
    KeyValues layout = new KeyValues("KirinFireDrums");
    layout.SetNum("version", 1);
    int count;
    for (int slot = 0; slot < KMD_MAX_DRUMS; slot++)
    {
        if (!KMD_g_DrumUsed[slot])
        {
            continue;
        }
        char key[16];
        IntToString(slot, key, sizeof(key));
        layout.JumpToKey(key, true);
        layout.SetVector("origin", KMD_g_DrumPosition[slot]);
        layout.SetNum("lit", KMD_g_DrumLit[slot] ? 1 : 0);
        layout.SetNum("health", KMD_g_DrumMaxHealth[slot]);
        layout.GoBack();
        count++;
    }
    layout.SetNum("count", count);
    layout.Rewind();
    bool saved = KMD_AtomicExport(layout);
    delete layout;
    if (saved)
    {
        for (int slot = 0; slot < KMD_MAX_DRUMS; slot++)
        {
            KMD_g_DrumSaved[slot] = KMD_g_DrumUsed[slot];
        }
    }
    return saved;
}

bool KMD_AtomicExport(KeyValues layout)
{
    char temporary[PLATFORM_MAX_PATH], backup[PLATFORM_MAX_PATH];
    FormatEx(temporary, sizeof(temporary), "%s.tmp", KMD_g_MapFile);
    FormatEx(backup, sizeof(backup), "%s.bak", KMD_g_MapFile);
    if (!layout.ExportToFile(temporary))
    {
        LogError("Cannot write drum layout: %s", temporary);
        return false;
    }
    if (RenameFile(KMD_g_MapFile, temporary))
    {
        if (FileExists(backup) && !DeleteFile(backup))
        {
            LogError("New layout saved, but old drum backup cannot be removed: %s", backup);
            return false;
        }
        return true;
    }
    // Windows may refuse renaming over an existing file. Keep a rollback copy.
    if (FileExists(KMD_g_MapFile))
    {
        if (FileExists(backup) && !DeleteFile(backup))
        {
            LogError("Cannot update drum backup: %s", backup);
            return false;
        }
        if (RenameFile(backup, KMD_g_MapFile))
        {
            if (RenameFile(KMD_g_MapFile, temporary))
            {
                if (!DeleteFile(backup))
                {
                    LogError("New layout saved, but old drum backup cannot be removed: %s", backup);
                    return false;
                }
                return true;
            }
            if (!RenameFile(KMD_g_MapFile, backup))
            {
                LogError("Drum layout rollback failed. Preserved previous layout in %s", backup);
            }
        }
    }
    LogError("Cannot install drum layout: %s", KMD_g_MapFile);
    return false;
}

void KMD_RestoreLayout()
{
    KMD_g_RestorePending = false;
    KMD_g_SaveBlocked = false;
    if (!KMD_g_StorageReady)
    {
        return;
    }
    char backup[PLATFORM_MAX_PATH];
    FormatEx(backup, sizeof(backup), "%s.bak", KMD_g_MapFile);
    if (!FileExists(KMD_g_MapFile))
    {
        // Recover an interrupted Windows replacement before reading.
        if (!FileExists(backup) || !RenameFile(KMD_g_MapFile, backup))
        {
            return;
        }
    }
    KeyValues layout = new KeyValues("KirinFireDrums");
    if (!layout.ImportFromFile(KMD_g_MapFile))
    {
        KMD_g_SaveBlocked = true;
        LogError("Invalid drum layout: %s. The file has not been overwritten.", KMD_g_MapFile);
        delete layout;
        return;
    }
    if (layout.GetNum("version", 0) != 1)
    {
        KMD_g_SaveBlocked = true;
        LogError("Unsupported drum layout version: %s. The file has not been overwritten.", KMD_g_MapFile);
        delete layout;
        return;
    }
    for (int slot = 0; slot < KMD_MAX_DRUMS; slot++)
    {
        char key[16];
        IntToString(slot, key, sizeof(key));
        if (!layout.JumpToKey(key))
        {
            continue;
        }
        float position[3];
        bool validPosition = KMD_ReadSavedPosition(layout, position);
        int health = layout.GetNum("health", KMD_g_DefaultHealthValue);
        bool lit = layout.GetNum("lit", 1) != 0;
        layout.GoBack();
        if (!validPosition || health < 1 || health > KMD_MAX_DRUM_HEALTH)
        {
            KMD_g_SaveBlocked = true;
            LogError("Invalid saved drum %d; the original layout will not be overwritten.", slot);
            continue;
        }
        KMD_g_DrumPosition[slot] = position;
        KMD_g_DrumMaxHealth[slot] = health;
        KMD_g_DrumLit[slot] = lit;
        KMD_g_DrumUsed[slot] = true;
        KMD_g_DrumSaved[slot] = true;
        if (!KMD_IsPlacementClear(position))
        {
            KMD_g_DrumBroken[slot] = true;
            LogError("Saved drum %d is obstructed. Its position is retained and will be retried next round.", slot);
            continue;
        }
        if (!KMD_SpawnDrum(slot))
        {
            KMD_g_DrumBroken[slot] = true;
            LogError("Cannot spawn saved drum %d; saved definition retained.", slot);
        }
    }
    delete layout;
    KMD_RuntimeRefresh();
}

bool KMD_ReadSavedPosition(KeyValues layout, float position[3])
{
    char origin[128], parts[3][32];
    layout.GetString("origin", origin, sizeof(origin), "");
    if (ExplodeString(origin, " ", parts, sizeof(parts), sizeof(parts[]), true) != 3)
    {
        return false;
    }
    for (int i = 0; i < 3; i++)
    {
        if (parts[i][0] == '\0' || StringToFloatEx(parts[i], position[i]) != strlen(parts[i])
            || position[i] != position[i] || FloatAbs(position[i]) > 32768.0)
        {
            return false;
        }
    }
    return true;
}
