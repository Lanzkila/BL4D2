// ============================================================================
// EMBEDDED MODULE: SAFEZONE MARKS / AUTO / RANDOM
// ============================================================================
// Kirin Safezone Marks / Auto / Random - internal module.
// v0.33: all embedded Safezone menus remember their last opened page per client.
// This file is compiled into Kirin Menu and never becomes a second plugin.
#define MAX_SAFEZONE_MARKS 64
#define SAFEZONE_DATA_DIR "data/kirin/safezone_marks"
#define REQUIRED_CORE_API KIRIN_SAFEZONE_API_VERSION

enum SafezoneField
{
    Field_X = 0,
    Field_Y,
    Field_Z,
    Field_Core,
    Field_Preset,
    Field_Effects,
    Field_Radius,
    Field_Height,
    Field_Duration,
    Field_Integrity,
    Field_Visual,
    Field_Flags,
    Field_WindYaw,
    Field_CoreMaskA,
    Field_CoreMaskB,
    SafezoneField_Count
};

enum RandomType
{
    Random_CoreOnly = 0,
    Random_SpecialPreset,
    Random_Full
};

enum RandomProfile
{
    Profile_Balanced = 0,
    Profile_Support,
    Profile_Chaos
};

int g_Marks[MAX_SAFEZONE_MARKS][SafezoneField_Count];
int g_iMarkCount;
int g_Preview[SafezoneField_Count];
int g_iPreviewMark = -1;
bool g_bPreviewValid;

int g_LastRandom[SafezoneField_Count];
int g_iLastRandomMark = -1;
bool g_bLastRandomValid;

int g_iRandomType = view_as<int>(Random_Full);
int g_iRandomProfile = view_as<int>(Profile_Balanced);
int g_iAutoMode; // 0 OFF, 1 Mark #1, 2 Random saved mark
float g_fAutoDelay = 3.0;
int g_iMapSerial;
bool g_bAutoScheduled;
Handle g_hAutoTimer;
int g_iAutoRetries;
char g_sCurrentMap[64];

void KszMarks_OnPluginStart()
{
    RegAdminCmd("sm_kszmarks", Command_OpenMenu, ADMFLAG_SLAY);
    RegAdminCmd("sm_kszmark", Command_MarkHere, ADMFLAG_SLAY);
    RegAdminCmd("sm_kszmarkaim", Command_MarkAim, ADMFLAG_SLAY);
    RegAdminCmd("sm_kszrandom", Command_RandomNow, ADMFLAG_SLAY);

    HookEvent("round_start", Event_RoundStart, EventHookMode_PostNoCopy);
    HookEvent("round_end", Event_RoundEnd, EventHookMode_PostNoCopy);
    EnsureDataDirectories();
    CreateTimer(1.0, Timer_LateInitialize, 0, TIMER_FLAG_NO_MAPCHANGE);
}

void KszMarks_OnMapStart()
{
    g_iMapSerial++;
    g_hAutoTimer = null;
    g_iAutoRetries = 0;
    g_bAutoScheduled = false;
    g_bPreviewValid = false;
    g_bLastRandomValid = false;
    g_iPreviewMark = -1;
    g_iLastRandomMark = -1;
    g_sCurrentMap[0] = '\0';
    LoadMapData();
}

void KszMarks_OnMapEnd()
{
    g_iMapSerial++;
    g_bAutoScheduled = false;
    if (g_hAutoTimer != null)
    {
        delete g_hAutoTimer;
        g_hAutoTimer = null;
    }
}

public Action Timer_LateInitialize(Handle timer, any data)
{
    if (g_sCurrentMap[0] == '\0')
        LoadMapData();
    ScheduleAutoLoad();
    return Plugin_Stop;
}

public void Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    g_bAutoScheduled = false;
    ScheduleAutoLoad();
}

public void Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    g_bAutoScheduled = false;
    if (g_hAutoTimer != null)
    {
        delete g_hAutoTimer;
        g_hAutoTimer = null;
    }
}

public Action Command_OpenMenu(int client, int args)
{
    if (!ValidMenuClient(client))
        return Plugin_Handled;
    ShowMainMenu(client);
    return Plugin_Handled;
}

public Action Command_MarkHere(int client, int args)
{
    if (ValidMenuClient(client))
        AddMarkHere(client, false);
    return Plugin_Handled;
}

public Action Command_MarkAim(int client, int args)
{
    if (ValidMenuClient(client))
        AddMarkHere(client, true);
    return Plugin_Handled;
}

public Action Command_RandomNow(int client, int args)
{
    if (ValidMenuClient(client))
        RunRandom(client);
    return Plugin_Handled;
}

bool ValidMenuClient(int client)
{
    return client >= 1 && client <= MaxClients && IsClientInGame(client);
}

bool CoreReady()
{
    // The module is now compiled into Kirin Menu, so there is no plugin load
    // order and no optional native that can disappear while a menu is open.
    return KszCore_GetApiVersion() >= REQUIRED_CORE_API;
}

void CopySnapshot(const int source[SafezoneField_Count], int target[SafezoneField_Count])
{
    for (int field = 0; field < view_as<int>(SafezoneField_Count); field++)
        target[field] = source[field];
}

float SnapshotFloat(const int snapshot[SafezoneField_Count], SafezoneField field)
{
    return view_as<float>(snapshot[view_as<int>(field)]);
}

void SnapshotSetFloat(int snapshot[SafezoneField_Count], SafezoneField field, float value)
{
    snapshot[view_as<int>(field)] = view_as<int>(value);
}

void SnapshotGetOrigin(const int snapshot[SafezoneField_Count], float origin[3])
{
    origin[0] = SnapshotFloat(snapshot, Field_X);
    origin[1] = SnapshotFloat(snapshot, Field_Y);
    origin[2] = SnapshotFloat(snapshot, Field_Z);
}

void SnapshotSetOrigin(int snapshot[SafezoneField_Count], const float origin[3])
{
    SnapshotSetFloat(snapshot, Field_X, origin[0]);
    SnapshotSetFloat(snapshot, Field_Y, origin[1]);
    SnapshotSetFloat(snapshot, Field_Z, origin[2]);
}

bool CaptureCoreSnapshot(int snapshot[SafezoneField_Count])
{
    if (!CoreReady())
        return false;

    float origin[3], radius, height, duration, integrity, windYaw;
    int core, preset, effects, visual, flags;
    if (!KszCore_GetSnapshot(
        origin, core, preset, effects, radius, height, duration,
        integrity, visual, flags, windYaw
    ))
        return false;

    SnapshotSetOrigin(snapshot, origin);
    snapshot[Field_Core] = core;
    snapshot[Field_Preset] = preset;
    snapshot[Field_Effects] = effects;
    SnapshotSetFloat(snapshot, Field_Radius, radius);
    SnapshotSetFloat(snapshot, Field_Height, height);
    SnapshotSetFloat(snapshot, Field_Duration, duration);
    SnapshotSetFloat(snapshot, Field_Integrity, integrity);
    snapshot[Field_Visual] = visual;
    snapshot[Field_Flags] = flags;
    SnapshotSetFloat(snapshot, Field_WindYaw, windYaw);
    snapshot[Field_CoreMaskA] = g_iSafezoneCoreMaskA;
    snapshot[Field_CoreMaskB] = g_iSafezoneCoreMaskB;
    return true;
}

bool ApplySnapshot(int client, const int snapshot[SafezoneField_Count])
{
    if (!CoreReady())
        return false;

    float origin[3];
    SnapshotGetOrigin(snapshot, origin);
    bool applied = KszCore_ApplySnapshot(
        client,
        origin,
        snapshot[Field_Core],
        snapshot[Field_Preset],
        snapshot[Field_Effects],
        SnapshotFloat(snapshot, Field_Radius),
        SnapshotFloat(snapshot, Field_Height),
        SnapshotFloat(snapshot, Field_Duration),
        SnapshotFloat(snapshot, Field_Integrity),
        snapshot[Field_Visual],
        snapshot[Field_Flags],
        SnapshotFloat(snapshot, Field_WindYaw)
    );

    if (applied)
    {
        SafezoneResetCoreRuntime();
        SafezoneCoreSetMasksRaw(
            snapshot[Field_CoreMaskA],
            snapshot[Field_CoreMaskB],
            snapshot[Field_Core]
        );
    }
    return applied;
}

void EnsureDataDirectories()
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), "data/kirin");
    if (!DirExists(path)) CreateDirectory(path, 511);
    BuildPath(Path_SM, path, sizeof(path), SAFEZONE_DATA_DIR);
    if (!DirExists(path)) CreateDirectory(path, 511);
}

// Everice VScript StringToFile() can create files but cannot create a missing
// nested directory chain on this setup.  Make only the directories here;
// Everice itself remains responsible for generating the original config files.
void Everice_EnsureEmsDirectories()
{
    if (!DirExists("ems"))
        CreateDirectory("ems", 511);

    if (!DirExists("ems/evericemod"))
        CreateDirectory("ems/evericemod", 511);

    if (!DirExists("ems/evericemod/super_tanks"))
        CreateDirectory("ems/evericemod/super_tanks", 511);

    if (!DirExists("ems/evericemod/super_tanks/custom_tanks"))
        CreateDirectory("ems/evericemod/super_tanks/custom_tanks", 511);
}

void SanitizeMapName(char[] map, int maxlen)
{
    ReplaceString(map, maxlen, "..", "_", false);
    ReplaceString(map, maxlen, "/", "_", false);
    ReplaceString(map, maxlen, "\\", "_", false);
    ReplaceString(map, maxlen, ":", "_", false);
}

void GetMapDataPath(char[] path, int maxlen)
{
    char map[64];
    GetCurrentMap(map, sizeof(map));
    SanitizeMapName(map, sizeof(map));
    BuildPath(Path_SM, path, maxlen, "%s/%s.cfg", SAFEZONE_DATA_DIR, map);
}

bool InternalCoreValid(int core)
{
    return (core >= 0 && core <= 25) || (core >= 27 && core <= 35);
}

void ResetMapData()
{
    g_iMarkCount = 0;
    g_iAutoMode = 0;
    g_fAutoDelay = 3.0;
}

void LoadMapData()
{
    ResetMapData();
    GetCurrentMap(g_sCurrentMap, sizeof(g_sCurrentMap));

    char path[PLATFORM_MAX_PATH];
    GetMapDataPath(path, sizeof(path));
    if (!FileExists(path))
        return;

    KeyValues kv = new KeyValues("KirinSafezoneMarks");
    if (!kv.ImportFromFile(path))
    {
        delete kv;
        LogError("[Kirin SZ Marks] Failed to read %s", path);
        return;
    }

    if (kv.JumpToKey("settings", false))
    {
        g_iAutoMode = kv.GetNum("auto_mode", 0);
        g_fAutoDelay = kv.GetFloat("auto_delay", 3.0);
        if (g_iAutoMode < 0 || g_iAutoMode > 2) g_iAutoMode = 0;
        if (g_fAutoDelay < 1.0) g_fAutoDelay = 1.0;
        if (g_fAutoDelay > 30.0) g_fAutoDelay = 30.0;
        kv.GoBack();
    }

    if (kv.JumpToKey("marks", false) && kv.GotoFirstSubKey(false))
    {
        do
        {
            if (g_iMarkCount >= MAX_SAFEZONE_MARKS)
                break;

            int index = g_iMarkCount;
            float origin[3];
            kv.GetVector("origin", origin);
            SnapshotSetOrigin(g_Marks[index], origin);
            g_Marks[index][Field_Core] = kv.GetNum("core", 0);
            if (!InternalCoreValid(g_Marks[index][Field_Core]))
                g_Marks[index][Field_Core] = 0;
            g_Marks[index][Field_Preset] = kv.GetNum("preset", 0);
            if (g_Marks[index][Field_Preset] < 0 || g_Marks[index][Field_Preset] > 52)
                g_Marks[index][Field_Preset] = 0;
            g_Marks[index][Field_Effects] = kv.GetNum("effects", 0) & 1073741823;
            SnapshotSetFloat(g_Marks[index], Field_Radius, kv.GetFloat("radius", SAFEZONE_DEFAULT_RADIUS));
            SnapshotSetFloat(g_Marks[index], Field_Height, kv.GetFloat("height", 500.0));
            SnapshotSetFloat(g_Marks[index], Field_Duration, kv.GetFloat("duration", 0.0));
            SnapshotSetFloat(g_Marks[index], Field_Integrity, kv.GetFloat("integrity", 100.0));
            g_Marks[index][Field_Visual] = kv.GetNum("visual", 1);
            g_Marks[index][Field_Flags] = kv.GetNum("flags", 127);
            SnapshotSetFloat(g_Marks[index], Field_WindYaw, kv.GetFloat("wind_yaw", 0.0));
            g_Marks[index][Field_CoreMaskA] = kv.GetNum("core_mask_a", 0);
            g_Marks[index][Field_CoreMaskB] = kv.GetNum("core_mask_b", 0);
            SafezoneSnapshotNormalizeCoreMasks(g_Marks[index]);
            g_iMarkCount++;
        }
        while (kv.GotoNextKey(false));
    }

    delete kv;
}

bool SaveMapData()
{
    EnsureDataDirectories();
    char path[PLATFORM_MAX_PATH], tempPath[PLATFORM_MAX_PATH], backupPath[PLATFORM_MAX_PATH];
    GetMapDataPath(path, sizeof(path));
    Format(tempPath, sizeof(tempPath), "%s.tmp", path);
    Format(backupPath, sizeof(backupPath), "%s.bak", path);

    KeyValues kv = new KeyValues("KirinSafezoneMarks");
    kv.JumpToKey("settings", true);
    kv.SetNum("version", 2);
    kv.SetNum("auto_mode", g_iAutoMode);
    kv.SetFloat("auto_delay", g_fAutoDelay);
    kv.GoBack();

    kv.JumpToKey("marks", true);
    for (int index = 0; index < g_iMarkCount; index++)
    {
        char key[12];
        IntToString(index + 1, key, sizeof(key));
        kv.JumpToKey(key, true);

        float origin[3];
        SnapshotGetOrigin(g_Marks[index], origin);
        kv.SetVector("origin", origin);
        kv.SetNum("core", g_Marks[index][Field_Core]);
        kv.SetNum("preset", g_Marks[index][Field_Preset]);
        kv.SetNum("effects", g_Marks[index][Field_Effects]);
        kv.SetFloat("radius", SnapshotFloat(g_Marks[index], Field_Radius));
        kv.SetFloat("height", SnapshotFloat(g_Marks[index], Field_Height));
        kv.SetFloat("duration", SnapshotFloat(g_Marks[index], Field_Duration));
        kv.SetFloat("integrity", SnapshotFloat(g_Marks[index], Field_Integrity));
        kv.SetNum("visual", g_Marks[index][Field_Visual]);
        kv.SetNum("flags", g_Marks[index][Field_Flags]);
        kv.SetFloat("wind_yaw", SnapshotFloat(g_Marks[index], Field_WindYaw));
        kv.SetNum("core_mask_a", g_Marks[index][Field_CoreMaskA]);
        kv.SetNum("core_mask_b", g_Marks[index][Field_CoreMaskB]);
        kv.GoBack();
    }
    kv.Rewind();

    bool saved = kv.ExportToFile(tempPath);
    delete kv;
    if (!saved)
    {
        LogError("[Kirin SZ Marks] Failed to write %s", tempPath);
        return false;
    }

    // Keep the previous valid file until the temporary file has been promoted.
    // This avoids losing every mark if a rename fails during a server update.
    if (FileExists(backupPath))
        DeleteFile(backupPath);

    bool hadOriginal = FileExists(path);
    if (hadOriginal && !RenameFile(backupPath, path))
    {
        DeleteFile(tempPath);
        LogError("[Kirin SZ Marks] Failed to stage previous data %s", path);
        return false;
    }

    if (!RenameFile(path, tempPath))
    {
        if (hadOriginal)
            RenameFile(path, backupPath);
        DeleteFile(tempPath);
        LogError("[Kirin SZ Marks] Failed to finalize %s", path);
        return false;
    }

    if (FileExists(backupPath))
        DeleteFile(backupPath);
    return true;
}

public bool TraceFilter_Placement(int entity, int contentsMask, any data)
{
    return entity <= 0 || entity > MaxClients;
}

bool SnapAndValidate(float position[3])
{
    if (
        FloatAbs(position[0]) > 32768.0 ||
        FloatAbs(position[1]) > 32768.0 ||
        FloatAbs(position[2]) > 32768.0
    )
        return false;

    float start[3], finish[3];
    start[0] = position[0]; start[1] = position[1]; start[2] = position[2] + 32.0;
    finish[0] = position[0]; finish[1] = position[1]; finish[2] = position[2] - 160.0;

    Handle floorTrace = TR_TraceRayFilterEx(start, finish, MASK_PLAYERSOLID, RayType_EndPoint, TraceFilter_Placement, 0);
    if (floorTrace == null)
        return false;
    bool foundFloor = TR_DidHit(floorTrace);
    if (foundFloor)
    {
        TR_GetEndPosition(position, floorTrace);
        position[2] += 5.0;
    }
    delete floorTrace;
    if (!foundFloor)
        return false;

    float mins[3] = {-16.0, -16.0, 0.0};
    float maxs[3] = {16.0, 16.0, 72.0};
    Handle hullTrace = TR_TraceHullFilterEx(
        position, position, mins, maxs, MASK_PLAYERSOLID,
        TraceFilter_Placement, 0
    );
    if (hullTrace == null)
        return false;

    bool clear = !TR_StartSolid(hullTrace) && !TR_AllSolid(hullTrace);
    delete hullTrace;
    return clear;
}

bool GetAimPosition(int client, float position[3])
{
    float eye[3], angles[3];
    GetClientEyePosition(client, eye);
    GetClientEyeAngles(client, angles);

    Handle trace = TR_TraceRayFilterEx(eye, angles, MASK_PLAYERSOLID, RayType_Infinite, TraceFilter_Placement, client);
    if (trace == null)
        return false;
    bool hit = TR_DidHit(trace);
    if (hit)
        TR_GetEndPosition(position, trace);
    delete trace;
    if (!hit)
        return false;

    position[2] += 12.0;
    return SnapAndValidate(position);
}

bool GetValidatedMark(int requested, bool randomStart, int snapshot[SafezoneField_Count], int &resolved)
{
    if (g_iMarkCount <= 0)
        return false;

    int start = requested;
    if (randomStart)
        start = GetRandomInt(0, g_iMarkCount - 1);
    if (start < 0 || start >= g_iMarkCount)
        start = 0;

    // Fallback selected by Kirin: when one coordinate is obstructed, try every
    // other saved mark before reporting failure.
    for (int offset = 0; offset < g_iMarkCount; offset++)
    {
        int index = (start + offset) % g_iMarkCount;
        CopySnapshot(g_Marks[index], snapshot);
        float origin[3];
        SnapshotGetOrigin(snapshot, origin);
        if (!SnapAndValidate(origin))
            continue;
        SnapshotSetOrigin(snapshot, origin);
        resolved = index;
        return true;
    }

    resolved = -1;
    return false;
}

void PrintCoreMissing(int client)
{
    PrintToChat(client, "\x04[Kirin SafeZone]\x01 Core API v%d belum READY. Pasang/reload Kirin Menu terbaru dahulu.", REQUIRED_CORE_API);
}

void AddMarkHere(int client, bool aimed)
{
    if (!CoreReady())
    {
        PrintCoreMissing(client);
        return;
    }
    if (!IsPlayerAlive(client))
    {
        PrintToChat(client, "\x04[SafeZone Mark]\x01 Kau mesti hidup untuk membuat mark.");
        return;
    }
    if (g_iMarkCount >= MAX_SAFEZONE_MARKS)
    {
        PrintToChat(client, "\x04[SafeZone Mark]\x01 Had %d mark untuk map ini sudah penuh.", MAX_SAFEZONE_MARKS);
        return;
    }

    int snapshot[SafezoneField_Count];
    if (!CaptureCoreSnapshot(snapshot))
    {
        PrintCoreMissing(client);
        return;
    }

    float position[3];
    bool valid;
    if (aimed)
    {
        valid = GetAimPosition(client, position);
    }
    else
    {
        GetClientAbsOrigin(client, position);
        position[2] += 12.0;
        valid = SnapAndValidate(position);
    }

    if (!valid)
    {
        PrintToChat(client, "\x04[SafeZone Mark]\x01 Posisi tidak sah: tiada lantai atau ruang bertembung dengan dinding/prop.");
        return;
    }

    SnapshotSetOrigin(snapshot, position);
    CopySnapshot(snapshot, g_Marks[g_iMarkCount]);
    g_iMarkCount++;

    if (!SaveMapData())
    {
        g_iMarkCount--;
        PrintToChat(client, "\x04[SafeZone Mark]\x01 Gagal menyimpan fail map; mark dibatalkan.");
        return;
    }

    PrintToChat(
        client,
        "\x04[SafeZone Mark]\x01 Mark #%d disimpan | X %.1f Y %.1f Z %.1f | setup penuh disalin.",
        g_iMarkCount, position[0], position[1], position[2]
    );
}

void GetAutoModeName(char[] output, int maxlen)
{
    switch (g_iAutoMode)
    {
        case 1: strcopy(output, maxlen, "Mark #1");
        case 2: strcopy(output, maxlen, "Random Saved");
        default: strcopy(output, maxlen, "OFF");
    }
}

void GetRandomTypeName(char[] output, int maxlen)
{
    switch (view_as<RandomType>(g_iRandomType))
    {
        case Random_CoreOnly: strcopy(output, maxlen, "Random Core Only");
        case Random_SpecialPreset: strcopy(output, maxlen, "Random Special Preset");
        default: strcopy(output, maxlen, "Full Random");
    }
}

void GetRandomProfileName(char[] output, int maxlen)
{
    switch (view_as<RandomProfile>(g_iRandomProfile))
    {
        case Profile_Support: strcopy(output, maxlen, "Support");
        case Profile_Chaos: strcopy(output, maxlen, "Chaos");
        default: strcopy(output, maxlen, "Balanced");
    }
}

void ShowMainMenu(int client)
{
    if (!ValidMenuClient(client))
        return;

    bool ready = CoreReady();
    char mapShort[16], autoShort[4], title[128];
    strcopy(mapShort, sizeof(mapShort), g_sCurrentMap[0] != '\0' ? g_sCurrentMap : "?");
    int mapCut = FindCharInString(mapShort, '_');
    if (mapCut != -1)
        mapShort[mapCut] = '\0';

    if (g_iAutoMode == 1)
        strcopy(autoShort, sizeof(autoShort), "1");
    else if (g_iAutoMode == 2)
        strcopy(autoShort, sizeof(autoShort), "R");
    else
        strcopy(autoShort, sizeof(autoShort), "0");

    Format(
        title,
        sizeof(title),
        "== Safezone Marks ==\nM:%d/64 | R:%.0f | A:%s | API:%s | %s",
        g_iMarkCount,
        g_fSafezoneRadius,
        autoShort,
        ready ? "OK" : "X",
        mapShort
    );

    Menu menu = new Menu(Handler_MainMenu);
    menu.SetTitle(title);
    menu.AddItem("create_mark", "Create Mark", ready && g_iMarkCount < MAX_SAFEZONE_MARKS ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("list", "Saved Marks", g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("auto_random", "Auto / Random");
    menu.AddItem("remove", "Remove Marks", g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reload", "Reload Data");
    if (!ready)
        menu.AddItem("core_missing", "Core API unavailable", ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowCreateMarkMenu(int client)
{
    bool ready = CoreReady();
    char title[160];
    Format(
        title,
        sizeof(title),
        "== Create Mark ==\nHere | Aim | %d/64 | API:%s | R%.0f",
        g_iMarkCount,
        ready ? "READY" : "MISSING",
        g_fSafezoneRadius
    );

    Menu menu = new Menu(Handler_CreateMarkMenu);
    menu.SetTitle(title);
    menu.AddItem("mark_here", "Mark Here", ready && IsPlayerAlive(client) && g_iMarkCount < MAX_SAFEZONE_MARKS ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("mark_aim", "Mark Aim", ready && IsPlayerAlive(client) && g_iMarkCount < MAX_SAFEZONE_MARKS ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_CreateMarkMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "mark_here"))
            AddMarkHere(client, false);
        else if (StrEqual(info, "mark_aim"))
            AddMarkHere(client, true);
        ShowCreateMarkMenu(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowMainMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowAutoRandomMenu(int client)
{
    bool ready = CoreReady();
    char autoName[32], title[192];
    GetAutoModeName(autoName, sizeof(autoName));
    Format(
        title,
        sizeof(title),
        "== Auto / Random ==\nAuto:%s | Marks:%d | API:%s | R%.0f | %s",
        autoName,
        g_iMarkCount,
        ready ? "READY" : "MISSING",
        g_fSafezoneRadius,
        g_sCurrentMap[0] != '\0' ? g_sCurrentMap : "unknown"
    );

    Menu menu = new Menu(Handler_AutoRandomMenu);
    menu.SetTitle(title);
    menu.AddItem("auto", "Auto Load");
    menu.AddItem("random", "Random Safezone", ready && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_AutoRandomMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "auto"))
            ShowAutoMenu(client);
        else if (StrEqual(info, "random"))
            ShowRandomMenu(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowMainMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

public int Handler_MainMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "create_mark")) ShowCreateMarkMenu(client);
        else if (StrEqual(info, "list")) ShowMarkList(client);
        else if (StrEqual(info, "auto_random")) ShowAutoRandomMenu(client);
        // Legacy aliases kept so old menu callbacks remain harmless after hot reload.
        else if (StrEqual(info, "mark_here")) { AddMarkHere(client, false); ShowCreateMarkMenu(client); }
        else if (StrEqual(info, "mark_aim")) { AddMarkHere(client, true); ShowCreateMarkMenu(client); }
        else if (StrEqual(info, "auto")) ShowAutoMenu(client);
        else if (StrEqual(info, "random")) ShowRandomMenu(client);
        else if (StrEqual(info, "remove")) ShowRemoveMenu(client);
        else if (StrEqual(info, "reload"))
        {
            LoadMapData();
            PrintToChat(client, "\x04[SafeZone Mark]\x01 Data map dimuat semula: %d mark.", g_iMarkCount);
            ShowMainMenu(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
    {
        if (CoreReady())
            KszCore_OpenMenu(client);
        else
            PrintCoreMissing(client);
    }
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowMarkList(int client)
{
    Menu menu = new Menu(Handler_MarkList);
    char title[160];
    Format(title, sizeof(title), "== Saved Marks ==\n%d saved | Preview | Confirm | Core | R%.0f", g_iMarkCount, g_fSafezoneRadius);
    menu.SetTitle(title);

    char info[12], label[128], coreName[48];
    for (int index = 0; index < g_iMarkCount; index++)
    {
        IntToString(index, info, sizeof(info));
        SafezoneSnapshotGetCoreLabel(g_Marks[index], coreName, sizeof(coreName));

        Format(
            label,
            sizeof(label),
            "#%d | %.0f,%.0f,%.0f | %s",
            index + 1,
            SnapshotFloat(g_Marks[index], Field_X),
            SnapshotFloat(g_Marks[index], Field_Y),
            SnapshotFloat(g_Marks[index], Field_Z),
            coreName
        );
        menu.AddItem(info, label);
    }

    if (g_iMarkCount == 0)
        menu.AddItem("none", "No saved marks", ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MarkList(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[12];
        menu.GetItem(item, info, sizeof(info));
        int index = StringToInt(info);
        if (index < 0 || index >= g_iMarkCount || !CoreReady())
        {
            if (!CoreReady()) PrintCoreMissing(client);
            ShowMarkList(client);
            return 0;
        }

        int resolved;
        if (!GetValidatedMark(index, false, g_Preview, resolved))
        {
            PrintToChat(client, "\x04[SafeZone Mark]\x01 Mark itu tidak sah dan tiada fallback yang boleh digunakan.");
            ShowMarkList(client);
            return 0;
        }

        g_iPreviewMark = resolved;
        g_bPreviewValid = true;
        float origin[3];
        SnapshotGetOrigin(g_Preview, origin);
        KszCore_Preview(
            client,
            origin,
            SnapshotFloat(g_Preview, Field_Radius),
            SnapshotFloat(g_Preview, Field_Height)
        );
        ShowPreviewMenu(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowMainMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowPreviewMenu(int client)
{
    Menu menu = new Menu(Handler_PreviewMenu);
    char title[192];
    if (g_bPreviewValid)
    {
        char coreName[48];
        SafezoneSnapshotGetCoreLabel(g_Preview, coreName, sizeof(coreName));
        Format(
            title,
            sizeof(title),
            "== Preview #%d ==\n%.0f,%.0f,%.0f | R%.0f | H%.0f | %s | P%d",
            g_iPreviewMark + 1,
            SnapshotFloat(g_Preview, Field_X),
            SnapshotFloat(g_Preview, Field_Y),
            SnapshotFloat(g_Preview, Field_Z),
            SnapshotFloat(g_Preview, Field_Radius),
            SnapshotFloat(g_Preview, Field_Height),
            coreName,
            g_Preview[Field_Preset]
        );
    }
    else
    {
        strcopy(title, sizeof(title), "== Preview Expired ==");
    }
    menu.SetTitle(title);
    menu.AddItem("activate", "Activate", g_bPreviewValid && CoreReady() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("preview_again", "Preview Again", g_bPreviewValid && CoreReady() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("cancel", "Back To Marks");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_PreviewMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "activate"))
        {
            if (g_bPreviewValid && ApplySnapshot(client, g_Preview))
            {
                PrintToChat(client, "\x04[SafeZone Mark]\x01 Mark #%d diaktifkan secara manual.", g_iPreviewMark + 1);
                g_bPreviewValid = false;
                ShowMainMenu(client);
            }
            else
            {
                PrintCoreMissing(client);
                ShowPreviewMenu(client);
            }
        }
        else if (StrEqual(info, "preview_again"))
        {
            float origin[3];
            SnapshotGetOrigin(g_Preview, origin);
            KszCore_Preview(client, origin, SnapshotFloat(g_Preview, Field_Radius), SnapshotFloat(g_Preview, Field_Height));
            ShowPreviewMenu(client);
        }
        else
            ShowMarkList(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowMarkList(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void DeleteMark(int index)
{
    if (index < 0 || index >= g_iMarkCount)
        return;
    for (int i = index; i < g_iMarkCount - 1; i++)
        CopySnapshot(g_Marks[i + 1], g_Marks[i]);
    g_iMarkCount--;
    g_bPreviewValid = false;
}

int FindNearestMark(const float position[3])
{
    int nearest = -1;
    float best = 99999999.0;
    for (int index = 0; index < g_iMarkCount; index++)
    {
        float origin[3];
        SnapshotGetOrigin(g_Marks[index], origin);
        float distance = GetVectorDistance(position, origin);
        if (distance < best)
        {
            best = distance;
            nearest = index;
        }
    }
    return nearest;
}

void ShowRemoveMenu(int client)
{
    Menu menu = new Menu(Handler_RemoveMenu);
    char title[192];
    Format(
        title,
        sizeof(title),
        "== Remove Marks ==\n%d saved | %s | Nearest | Aim | Clear",
        g_iMarkCount,
        g_sCurrentMap[0] != '\0' ? g_sCurrentMap : "unknown"
    );
    menu.SetTitle(title);
    menu.AddItem("nearest", "Nearest", g_iMarkCount > 0 && IsPlayerAlive(client) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("aimed", "Aimed", g_iMarkCount > 0 && IsPlayerAlive(client) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("clear", "Clear All", g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RemoveMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "nearest"))
        {
            float position[3];
            GetClientAbsOrigin(client, position);
            int index = FindNearestMark(position);
            if (index >= 0)
            {
                DeleteMark(index);
                SaveMapData();
                PrintToChat(client, "\x04[SafeZone Mark]\x01 Nearest Mark #%d dibuang.", index + 1);
            }
            ShowRemoveMenu(client);
        }
        else if (StrEqual(info, "aimed"))
        {
            float position[3];
            if (!GetAimPosition(client, position))
                PrintToChat(client, "\x04[SafeZone Mark]\x01 Aim tidak menemui lantai yang sah.");
            else
            {
                int index = FindNearestMark(position);
                if (index >= 0)
                {
                    float mark[3];
                    SnapshotGetOrigin(g_Marks[index], mark);
                    if (GetVectorDistance(position, mark) <= 300.0)
                    {
                        DeleteMark(index);
                        SaveMapData();
                        PrintToChat(client, "\x04[SafeZone Mark]\x01 Aimed Mark #%d dibuang.", index + 1);
                    }
                    else
                        PrintToChat(client, "\x04[SafeZone Mark]\x01 Tiada mark dalam jarak 300 unit dari aim.");
                }
            }
            ShowRemoveMenu(client);
        }
        else if (StrEqual(info, "clear"))
            ShowClearConfirm(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowMainMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowClearConfirm(int client)
{
    Menu menu = new Menu(Handler_ClearConfirm);
    menu.SetTitle("Clear all %d marks for %s?", g_iMarkCount, g_sCurrentMap);
    menu.AddItem("yes", "YES - Clear All");
    menu.AddItem("no", "NO - Cancel");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_ClearConfirm(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "yes"))
        {
            int removed = g_iMarkCount;
            g_iMarkCount = 0;
            g_iAutoMode = 0;
            g_bPreviewValid = false;
            SaveMapData();
            PrintToChat(client, "\x04[SafeZone Mark]\x01 %d mark map ini sudah dibersihkan.", removed);
            ShowMainMenu(client);
        }
        else
            ShowRemoveMenu(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowRemoveMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowAutoMenu(int client)
{
    char mode[32], label[96], title[192];
    GetAutoModeName(mode, sizeof(mode));
    Menu menu = new Menu(Handler_AutoMenu);
    Format(
        title,
        sizeof(title),
        "== Auto Load ==\nMode:%s | %.0fs | Marks:%d | %s | R%.0f",
        mode,
        g_fAutoDelay,
        g_iMarkCount,
        CoreReady() ? "READY" : "MISSING",
        g_fSafezoneRadius
    );
    menu.SetTitle(title);
    Format(label, sizeof(label), "Mode: %s", mode);
    menu.AddItem("mode", label);
    Format(label, sizeof(label), "Delay: %.0fs", g_fAutoDelay);
    menu.AddItem("delay", label);
    menu.AddItem("run", "Run Now", CoreReady() && g_iAutoMode > 0 && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_AutoMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "mode"))
        {
            g_iAutoMode = (g_iAutoMode + 1) % 3;
            SaveMapData();
        }
        else if (StrEqual(info, "delay"))
        {
            if (g_fAutoDelay < 2.0) g_fAutoDelay = 3.0;
            else if (g_fAutoDelay < 4.0) g_fAutoDelay = 5.0;
            else if (g_fAutoDelay < 8.0) g_fAutoDelay = 10.0;
            else g_fAutoDelay = 1.0;
            SaveMapData();
        }
        else if (StrEqual(info, "run"))
            AutoLoadSaved(client);
        ShowAutoMenu(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowAutoRandomMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ScheduleAutoLoad()
{
    if (g_bAutoScheduled || g_iAutoMode == 0 || g_iMarkCount == 0)
        return;

    if (g_hAutoTimer != null)
    {
        delete g_hAutoTimer;
        g_hAutoTimer = null;
    }

    g_bAutoScheduled = true;
    g_iAutoRetries = 0;
    g_hAutoTimer = CreateTimer(g_fAutoDelay, Timer_AutoLoad, g_iMapSerial, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_AutoLoad(Handle timer, any serial)
{
    g_hAutoTimer = null;
    if (serial != g_iMapSerial || g_iAutoMode == 0 || g_iMarkCount == 0)
        return Plugin_Stop;

    if (!CoreReady())
    {
        if (g_iAutoRetries++ < 10)
            g_hAutoTimer = CreateTimer(2.0, Timer_AutoLoad, serial, TIMER_FLAG_NO_MAPCHANGE);
        else
            LogError("[Kirin SZ Marks] Auto Load cancelled: Kirin Safezone core API v%d unavailable.", REQUIRED_CORE_API);
        return Plugin_Stop;
    }

    AutoLoadSaved(0);
    return Plugin_Stop;
}

bool AutoLoadSaved(int client)
{
    if (!CoreReady() || g_iMarkCount <= 0 || g_iAutoMode == 0)
        return false;

    int snapshot[SafezoneField_Count], resolved;
    bool random = g_iAutoMode == 2;
    if (!GetValidatedMark(0, random, snapshot, resolved))
    {
        if (client > 0)
            PrintToChat(client, "\x04[SafeZone Auto]\x01 Semua mark gagal placement validation.");
        else
            LogError("[Kirin SZ Marks] Every saved mark failed placement validation.");
        return false;
    }

    if (!ApplySnapshot(client, snapshot))
        return false;

    float origin[3];
    SnapshotGetOrigin(snapshot, origin);
    PrintToChatAll(
        "\x04[SafeZone Auto]\x01 Mark #%d loaded | X %.1f Y %.1f Z %.1f",
        resolved + 1, origin[0], origin[1], origin[2]
    );
    return true;
}

int RandomCoreMode()
{
    static const int modes[] =
    {
        1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
        11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
        21, 22, 23, 24, 25,
        27, 28, 29, 30, 31, 32, 33, 34, 35
    };

    // The core itself validates again, protecting old/new module combinations.
    for (int attempt = 0; attempt < sizeof(modes); attempt++)
    {
        int mode = modes[GetRandomInt(0, sizeof(modes) - 1)];
        if (KszCore_IsCoreValid(mode))
            return mode;
    }
    return 1;
}

int BuildEffectMask(const int[] candidates, int candidateCount, int minimum, int maximum)
{
    if (candidateCount <= 0)
        return 0;
    if (minimum < 0) minimum = 0;
    if (maximum > candidateCount) maximum = candidateCount;
    if (maximum < minimum) maximum = minimum;

    int wanted = GetRandomInt(minimum, maximum);
    int mask = 0;
    int attempts = 0;
    while (CountEffectBits(mask) < wanted && attempts++ < 128)
        mask |= candidates[GetRandomInt(0, candidateCount - 1)];
    return mask;
}

int CountEffectBits(int mask)
{
    int count = 0;
    for (int bit = 0; bit < 30; bit++)
    {
        if ((mask & (1 << bit)) != 0)
            count++;
    }
    return count;
}

int RandomEffects(RandomProfile profile, int core)
{
    static const int balanced[] =
    {
        SZFX_ELECTRIC, SZFX_SLOW, SZFX_GRAVITY_REPULSE, SZFX_WEAKNESS,
        SZFX_DAMAGE_SHIELD, SZFX_ANTI_PIN, SZFX_PROJECTILE_SHIELD,
        SZFX_CLEANSE, SZFX_RECOVERY, SZFX_THREAT_SCANNER,
        SZFX_BOSS_REFUGE, SZFX_COMMON_REFUGE, SZFX_ONE_WAY,
        SZFX_ADAPTIVE, SZFX_DUAL_RING, SZFX_RESCUE_BEACON,
        SZFX_FALL_RESCUE, SZFX_QUICK_RELOAD, SZFX_FAST_REVIVE,
        SZFX_ENTRY_ARMOR, SZFX_EXIT_SPRINT, SZFX_FF_GUARD,
        SZFX_BOUNDARY_ALARM, SZFX_HEALING_LINK
    };
    static const int support[] =
    {
        SZFX_DAMAGE_SHIELD, SZFX_ANTI_PIN, SZFX_PROJECTILE_SHIELD,
        SZFX_CLEANSE, SZFX_RECOVERY, SZFX_SUPPLY,
        SZFX_RESCUE_BEACON, SZFX_FALL_RESCUE, SZFX_QUICK_RELOAD,
        SZFX_FAST_REVIVE, SZFX_ENTRY_ARMOR, SZFX_FF_GUARD,
        SZFX_HEALING_LINK
    };
    static const int chaos[] =
    {
        SZFX_ELECTRIC, SZFX_SLOW, SZFX_GRAVITY_REPULSE, SZFX_WEAKNESS,
        SZFX_REFLECT_SHIELD, SZFX_THREAT_SCANNER, SZFX_BOSS_REFUGE,
        SZFX_COMMON_REFUGE, SZFX_ONE_WAY, SZFX_PEACE,
        SZFX_ADAPTIVE, SZFX_DUAL_RING, SZFX_CHARGE,
        SZFX_ROTATING, SZFX_REVERSE, SZFX_BOUNDARY_ALARM
    };

    int mask;
    switch (profile)
    {
        case Profile_Support:
            mask = BuildEffectMask(support, sizeof(support), 3, 6);
        case Profile_Chaos:
            mask = BuildEffectMask(chaos, sizeof(chaos), 5, 9);
        default:
            mask = BuildEffectMask(balanced, sizeof(balanced), 2, 5);
    }

    if ((mask & SZFX_PROJECTILE_SHIELD) != 0 && (mask & SZFX_REFLECT_SHIELD) != 0)
    {
        if (GetRandomInt(0, 1) == 0) mask &= ~SZFX_PROJECTILE_SHIELD;
        else mask &= ~SZFX_REFLECT_SHIELD;
    }
    if (core == 3)
        mask &= ~SZFX_REVERSE;
    return mask;
}

void BuildFullRandom(int snapshot[SafezoneField_Count])
{
    int core = RandomCoreMode();
    snapshot[Field_Core] = core;
    SafezoneSnapshotSetSingleCore(snapshot, core);
    snapshot[Field_Preset] = 0;
    snapshot[Field_Effects] = RandomEffects(view_as<RandomProfile>(g_iRandomProfile), core);
    SnapshotSetFloat(snapshot, Field_Radius, GetRandomFloat(250.0, 850.0));
    SnapshotSetFloat(snapshot, Field_Height, GetRandomFloat(250.0, 700.0));

    static const float durations[] = {0.0, 30.0, 45.0, 60.0, 90.0};
    SnapshotSetFloat(snapshot, Field_Duration, durations[GetRandomInt(0, sizeof(durations) - 1)]);
    SnapshotSetFloat(snapshot, Field_Integrity, GetRandomFloat(100.0, 500.0));
    snapshot[Field_Visual] = GetRandomInt(1, 9);
    SnapshotSetFloat(snapshot, Field_WindYaw, GetRandomFloat(-180.0, 180.0));
}

void PrintRandomInfo(int client, const int snapshot[SafezoneField_Count], int markIndex, const char[] prefix)
{
    char core[64], preset[64];
    SafezoneSnapshotGetCoreLabel(snapshot, core, sizeof(core));
    KszCore_GetPresetName(snapshot[Field_Preset], preset, sizeof(preset));

    float origin[3];
    SnapshotGetOrigin(snapshot, origin);
    int effects = CountEffectBits(snapshot[Field_Effects]);

    if (client > 0 && ValidMenuClient(client))
    {
        PrintToChat(client, "\x04[%s]\x01 Mark #%d | X %.1f Y %.1f Z %.1f", prefix, markIndex + 1, origin[0], origin[1], origin[2]);
        PrintToChat(client, "\x04[%s]\x01 Core: %s | Preset: %s | Effects: %d | R %.0f H %.0f", prefix, core, preset, effects, SnapshotFloat(snapshot, Field_Radius), SnapshotFloat(snapshot, Field_Height));
    }
    else
    {
        PrintToChatAll("\x04[%s]\x01 Mark #%d | X %.1f Y %.1f Z %.1f", prefix, markIndex + 1, origin[0], origin[1], origin[2]);
        PrintToChatAll("\x04[%s]\x01 Core: %s | Preset: %s | Effects: %d", prefix, core, preset, effects);
    }
}

bool ApplyRandomSnapshot(int client, int snapshot[SafezoneField_Count], int markIndex, bool specialPreset)
{
    float origin[3];
    SnapshotGetOrigin(snapshot, origin);

    // Random is immediate as requested, but still emits the selected preview
    // ring first so the coordinate is visible before the runtime starts.
    if (client > 0)
        KszCore_Preview(client, origin, SnapshotFloat(snapshot, Field_Radius), SnapshotFloat(snapshot, Field_Height));

    bool applied;
    if (specialPreset)
        applied = KszCore_ApplyPresetAt(client, origin, snapshot[Field_Preset]);
    else
        applied = ApplySnapshot(client, snapshot);

    if (!applied)
        return false;

    // Capture the effective settings after a Special Preset is configured by
    // the core. Reroll then reuses the exact values without duplicating presets.
    if (specialPreset)
    {
        int effective[SafezoneField_Count];
        if (CaptureCoreSnapshot(effective))
            CopySnapshot(effective, snapshot);
    }

    CopySnapshot(snapshot, g_LastRandom);
    g_iLastRandomMark = markIndex;
    g_bLastRandomValid = true;
    PrintRandomInfo(client, snapshot, markIndex, "SafeZone Random");
    return true;
}

bool RunRandom(int client)
{
    if (!CoreReady())
    {
        if (client > 0) PrintCoreMissing(client);
        return false;
    }

    int snapshot[SafezoneField_Count], resolved;
    if (!GetValidatedMark(0, true, snapshot, resolved))
    {
        if (client > 0)
            PrintToChat(client, "\x04[SafeZone Random]\x01 Tiada mark sah; semua calon gagal validator.");
        return false;
    }

    bool special = false;
    switch (view_as<RandomType>(g_iRandomType))
    {
        case Random_CoreOnly:
        {
            snapshot[Field_Core] = RandomCoreMode();
            SafezoneSnapshotSetSingleCore(snapshot, snapshot[Field_Core]);
            snapshot[Field_Preset] = 0;
            if (snapshot[Field_Core] == 3)
                snapshot[Field_Effects] &= ~SZFX_REVERSE;
        }
        case Random_SpecialPreset:
        {
            snapshot[Field_Preset] = GetRandomInt(1, 52);
            special = true;
        }
        case Random_Full:
            BuildFullRandom(snapshot);
    }

    return ApplyRandomSnapshot(client, snapshot, resolved, special);
}

void ShowRandomMenu(int client)
{
    char type[48], profile[24], label[96], title[192];
    GetRandomTypeName(type, sizeof(type));
    GetRandomProfileName(profile, sizeof(profile));

    Menu menu = new Menu(Handler_RandomMenu);
    Format(
        title,
        sizeof(title),
        "== Random Safezone ==\n%s | %s | Marks:%d | %s | R%.0f",
        type,
        profile,
        g_iMarkCount,
        CoreReady() ? "READY" : "MISSING",
        g_fSafezoneRadius
    );
    menu.SetTitle(title);
    Format(label, sizeof(label), "Type: %s", type);
    menu.AddItem("type", label);
    Format(label, sizeof(label), "Profile: %s", profile);
    menu.AddItem("profile", label, g_iRandomType == view_as<int>(Random_SpecialPreset) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
    menu.AddItem("run", "Random Now", CoreReady() && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reroll", "Reroll", CoreReady() && g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("last", "Last Random Info", CoreReady() && g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_RandomMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "type"))
            g_iRandomType = (g_iRandomType + 1) % 3;
        else if (StrEqual(info, "profile"))
            g_iRandomProfile = (g_iRandomProfile + 1) % 3;
        else if (StrEqual(info, "run"))
            RunRandom(client);
        else if (StrEqual(info, "reroll"))
        {
            ShowRerollMenu(client);
            return 0;
        }
        else if (StrEqual(info, "last"))
            PrintRandomInfo(client, g_LastRandom, g_iLastRandomMark, "Last Random");
        ShowRandomMenu(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowAutoRandomMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowRerollMenu(int client)
{
    Menu menu = new Menu(Handler_RerollMenu);
    menu.SetTitle("== Random Reroll ==\nLocation | Core | Effects | All | Last");
    menu.AddItem("location", "Location", g_bLastRandomValid && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("core", "Core", g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("effects", "Effects", g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("all", "Everything", g_bLastRandomValid && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

bool RerollLocation(int client)
{
    int location[SafezoneField_Count], resolved;
    if (!GetValidatedMark(0, true, location, resolved))
        return false;

    int snapshot[SafezoneField_Count];
    CopySnapshot(g_LastRandom, snapshot);
    float origin[3];
    SnapshotGetOrigin(location, origin);
    SnapshotSetOrigin(snapshot, origin);
    return ApplyRandomSnapshot(client, snapshot, resolved, false);
}

bool RerollCore(int client)
{
    int snapshot[SafezoneField_Count];
    CopySnapshot(g_LastRandom, snapshot);
    snapshot[Field_Core] = RandomCoreMode();
    SafezoneSnapshotSetSingleCore(snapshot, snapshot[Field_Core]);
    snapshot[Field_Preset] = 0;
    if (snapshot[Field_Core] == 3)
        snapshot[Field_Effects] &= ~SZFX_REVERSE;
    return ApplyRandomSnapshot(client, snapshot, g_iLastRandomMark, false);
}

bool RerollEffects(int client)
{
    int snapshot[SafezoneField_Count];
    CopySnapshot(g_LastRandom, snapshot);
    snapshot[Field_Preset] = 0;
    snapshot[Field_Effects] = RandomEffects(view_as<RandomProfile>(g_iRandomProfile), snapshot[Field_Core]);
    return ApplyRandomSnapshot(client, snapshot, g_iLastRandomMark, false);
}

public int Handler_RerollMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select && ValidMenuClient(client))
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        bool result = false;
        if (!CoreReady())
            PrintCoreMissing(client);
        else if (StrEqual(info, "location")) result = RerollLocation(client);
        else if (StrEqual(info, "core")) result = RerollCore(client);
        else if (StrEqual(info, "effects")) result = RerollEffects(client);
        else if (StrEqual(info, "all")) result = RunRandom(client);

        if (!result && CoreReady())
            PrintToChat(client, "\x04[SafeZone Random]\x01 Reroll gagal; result sebelumnya dikekalkan.");
        ShowRerollMenu(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item) && ValidMenuClient(client))
        ShowRandomMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

