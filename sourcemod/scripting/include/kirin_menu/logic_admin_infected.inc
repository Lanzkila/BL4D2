// 01. MAIN MENU LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// 02. VOTE SYSTEM LOGIC
// -----------------------------------------------------------------------------

// Fungsi untuk Vote Restart
void Action_VoteRestart(int client) {
    // Terus panggil kotak undian F1/F2 untuk restart campaign
    FakeClientCommand(client, "callvote restartgame");
    
    // Buka balik menu supaya senang kalau vote gagal
    Menu_VoteSystem(client);
}

// Fungsi untuk Vote Return to Lobby
void Action_VoteReturn(int client) {
    // Terus panggil kotak undian F1/F2 untuk balik ke lobby
    FakeClientCommand(client, "callvote returntolobby");
    
    Menu_VoteSystem(client);
}

// -----------------------------------------------------------------------------
// 02A. ADMIN MENU EXPANSION LOGIC (v202.1.5)
// -----------------------------------------------------------------------------

void Admin_StartMapVote(int client, const char[] mapCode, const char[] mapName)
{
    if (IsVoteInProgress())
    {
        CPrintToChat(client, "{olive}[Admin Vote]{default} Masih ada SourceMod vote yang aktif.");
        Menu_AdminVoteMapList(client);
        return;
    }

    if (!IsMapValid(mapCode))
    {
        CPrintToChat(client, "{olive}[Admin Vote]{default} Map tidak valid: {red}%s{default}.", mapCode);
        Menu_AdminVoteMapList(client);
        return;
    }

    strcopy(g_sAdminVoteMap, sizeof(g_sAdminVoteMap), mapCode);
    strcopy(g_sAdminVoteMapName, sizeof(g_sAdminVoteMapName), mapName);

    Menu vote = new Menu(Handler_AdminMapVoteResult);

    char title[160];
    Format(title, sizeof(title), "Change map to %s?", mapName);
    vote.SetTitle(title);
    vote.AddItem("yes", "Yes");
    vote.AddItem("no", "No");
    vote.ExitButton = false;

    if (!vote.DisplayVoteToAll(20))
    {
        CPrintToChat(client, "{olive}[Admin Vote]{default} Gagal memulakan vote.");
        delete vote;
        Menu_AdminVoteMapList(client);
        return;
    }

    CPrintToChatAll(
        "{olive}[Admin Vote]{default} %N memulakan vote map: {lightgreen}%s{default}.",
        client,
        mapName
    );
}

void Admin_CancelSourceModVote(int client)
{
    if (!IsVoteInProgress())
    {
        CPrintToChat(client, "{olive}[Admin Vote]{default} Tiada SourceMod vote aktif.");
        return;
    }

    CancelVote();
    CPrintToChatAll("{olive}[Admin Vote]{default} SourceMod vote dibatalkan oleh %N.", client);
}

void Admin_RestartCurrentRound(int client)
{
    char map[64];
    GetCurrentMap(map, sizeof(map));

    CPrintToChatAll("{olive}[Admin]{default} Restart current round oleh {lightgreen}%N{default}.", client);
    L4D_RestartScenarioFromVote(map);
}

void Admin_ForceVersusRoundEnd(int client, bool survivorWin)
{
    if (!L4D_IsVersusMode())
    {
        CPrintToChat(client, "{olive}[Admin]{default} Fungsi ini hanya aktif dalam Versus.");
        Menu_AdminRoundManagement(client);
        return;
    }

    CPrintToChatAll(
        "{olive}[Admin]{default} %N memaksa pemenang round: {lightgreen}%s{default}.",
        client,
        survivorWin ? "SURVIVOR" : "INFECTED"
    );

    L4D_EndVersusModeRound(survivorWin);
}

void Admin_SwapVersusTeams(int client)
{
    if (!L4D_IsVersusMode())
    {
        CPrintToChat(client, "{olive}[Admin]{default} Swap Teams hanya aktif dalam Versus.");
        Menu_AdminRoundManagement(client);
        return;
    }

    L4D2_SwapTeams();
    CPrintToChatAll("{olive}[Admin]{default} Versus teams ditukar oleh {lightgreen}%N{default}.", client);
    Menu_AdminRoundManagement(client);
}

void Admin_GetTeamName(int target, char[] buffer, int maxlen)
{
    int team = GetClientTeam(target);

    if (team == 2)
        strcopy(buffer, maxlen, "Survivor");
    else if (team == 3)
        strcopy(buffer, maxlen, "Infected");
    else if (team == 1)
        strcopy(buffer, maxlen, "Spectator");
    else
        strcopy(buffer, maxlen, "Unassigned");
}

void Admin_GetPlayerRoleName(int target, char[] buffer, int maxlen)
{
    int team = GetClientTeam(target);

    if (team == 2)
    {
        int characterId = Speak_GetCharacterId(target);
        if (characterId >= 0 && characterId < SPEAK_CHAR_COUNT)
            strcopy(buffer, maxlen, g_sSpeakCharNames[characterId]);
        else
            strcopy(buffer, maxlen, "Survivor");
        return;
    }

    if (team == 3 && IsPlayerAlive(target) && HasEntProp(target, Prop_Send, "m_zombieClass"))
    {
        int zombieClass = GetEntProp(target, Prop_Send, "m_zombieClass");

        switch (zombieClass)
        {
            case 1: strcopy(buffer, maxlen, "Smoker");
            case 2: strcopy(buffer, maxlen, "Boomer");
            case 3: strcopy(buffer, maxlen, "Hunter");
            case 4: strcopy(buffer, maxlen, "Spitter");
            case 5: strcopy(buffer, maxlen, "Jockey");
            case 6: strcopy(buffer, maxlen, "Charger");
            case 8: strcopy(buffer, maxlen, "Tank");
            default: strcopy(buffer, maxlen, "Infected");
        }
        return;
    }

    if (team == 3)
        strcopy(buffer, maxlen, "Infected");
    else if (team == 1)
        strcopy(buffer, maxlen, "Spectator");
    else
        strcopy(buffer, maxlen, "Unassigned");
}

void Admin_AddIntegrationStatus(Menu menu, const char[] name, bool ready)
{
    char label[128];
    Format(label, sizeof(label), "%s: [%s]", name, ready ? "READY" : "MISSING");
    menu.AddItem("status", label, ITEMDRAW_DISABLED);
}

void Admin_ClearCommonInfected(int client)
{
    int removed = 0;
    int entity = -1;

    while ((entity = FindEntityByClassname(entity, "infected")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        AcceptEntityInput(entity, "Kill");
        removed++;
    }

    CPrintToChat(client, "{olive}[Admin Cleanup]{default} Common/Uncommon dibersihkan: {lightgreen}%d{default}.", removed);
}

void Admin_ClearSpecialInfected(int client)
{
    int removed = 0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 3 || !IsPlayerAlive(i))
            continue;

        ForcePlayerSuicide(i);
        removed++;
    }

    CPrintToChat(client, "{olive}[Admin Cleanup]{default} Special Infected dibersihkan: {lightgreen}%d{default}.", removed);
}

void Admin_ClearWitches(int client)
{
    int removed = 0;
    int entity = -1;

    while ((entity = FindEntityByClassname(entity, "witch")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        AcceptEntityInput(entity, "Kill");
        removed++;
    }

    CPrintToChat(client, "{olive}[Admin Cleanup]{default} Witch/Witch Bride dibersihkan: {lightgreen}%d{default}.", removed);
}

// Loose-item cleanup mode filter. "*" includes every L4D2 mode and mutation.
// The legacy CVar name remains compatible with existing server commands.
ConVar g_cvKirinFallenLootModes = null;
ConVar g_cvKirinCurrentGameMode = null;
bool g_bKirinFallenLootEnabled = false;
ConVar g_cvKirinLooseCleanupAuto = null;
ConVar g_cvKirinLooseCleanupCount = null;
ConVar g_cvKirinLooseCleanupDelay = null;
Handle g_hKirinLooseCleanupTimer = null;
bool g_bKirinLooseCleanupPending = false;
float g_fKirinLooseCleanupAt = 0.0;
#define KIRIN_LOOSE_ENTITY_LIMIT 8192
int g_iKirinFallenLootRefs[KIRIN_LOOSE_ENTITY_LIMIT];

void KirinFallenLoot_Init()
{
    g_cvKirinFallenLootModes = CreateConVar(
        "kirin_fallen_loot_modes", "*",
        "Loose-item auto cleanup modes (comma-separated, *=all L4D2 modes/mutations, off=disabled).",
        FCVAR_NOTIFY);
    g_cvKirinCurrentGameMode = FindConVar("mp_gamemode");

    g_cvKirinLooseCleanupAuto = CreateConVar(
        "kirin_loose_cleanup_auto", "1",
        "Enable count-triggered automatic loose-item cleanup; manual cleanup stays available.",
        FCVAR_NOTIFY, true, 0.0, true, 1.0);
    g_cvKirinLooseCleanupCount = CreateConVar(
        "kirin_loose_cleanup_count", "10",
        "Minimum eligible loose items before the automatic cleanup countdown starts (1-8192).",
        FCVAR_NOTIFY, true, 1.0, true, 8192.0);
    g_cvKirinLooseCleanupDelay = CreateConVar(
        "kirin_loose_cleanup_delay", "30",
        "Seconds to wait after reaching the loose-item count before cleanup (0=immediate, max 3600).",
        FCVAR_NOTIFY, true, 0.0, true, 3600.0);

    g_cvKirinFallenLootModes.AddChangeHook(KirinFallenLoot_ModeChanged);
    g_cvKirinLooseCleanupAuto.AddChangeHook(KirinLooseCleanup_Changed);
    g_cvKirinLooseCleanupCount.AddChangeHook(KirinLooseCleanup_Changed);
    g_cvKirinLooseCleanupDelay.AddChangeHook(KirinLooseCleanup_Changed);
    if (g_cvKirinCurrentGameMode != null)
        g_cvKirinCurrentGameMode.AddChangeHook(KirinFallenLoot_ModeChanged);

    // Retain loot identity across the carrier's death/detachment/removal.
    KirinLooseCleanup_ResetLootTracking();
    KirinLooseCleanup_EnsureConfig();
    KirinFallenLoot_RefreshMode();
}

public void KirinFallenLoot_ModeChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    KirinFallenLoot_RefreshMode();
}

void KirinFallenLoot_RefreshMode()
{
    char currentMode[64], allowedModes[256];
    currentMode[0] = '\0';
    allowedModes[0] = '\0';
    if (g_cvKirinCurrentGameMode != null)
        g_cvKirinCurrentGameMode.GetString(currentMode, sizeof(currentMode));
    if (g_cvKirinFallenLootModes != null)
        g_cvKirinFallenLootModes.GetString(allowedModes, sizeof(allowedModes));

    TrimString(currentMode);
    char parts[32][64];
    int count = ExplodeString(allowedModes, ",", parts, sizeof(parts), sizeof(parts[]));
    bool enabled = false;
    for (int i = 0; i < count; i++)
    {
        TrimString(parts[i]);
        if (parts[i][0] == '\0' || StrEqual(parts[i], "off", false))
            continue;
        if (StrEqual(parts[i], "*", false) ||
            (currentMode[0] != '\0' && StrEqual(parts[i], currentMode, false)))
        {
            enabled = true;
            break;
        }
    }

    g_bKirinFallenLootEnabled = enabled;
    KirinLooseCleanup_RefreshTimer();
}

void KirinFallenLoot_StopTimer()
{
    g_bKirinFallenLootEnabled = false;
}

void KirinMenuConfig_SaveAll()
{
    char configDir[PLATFORM_MAX_PATH], configPath[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, configDir, sizeof(configDir), "../../cfg/sourcemod");
    if (!DirExists(configDir)) CreateDirectory(configDir, 511);
    BuildPath(Path_SM, configPath, sizeof(configPath), "../../cfg/sourcemod/KirinMenu.cfg");
    File config = OpenFile(configPath, "w");
    if (config == null) { LogError("[Kirin Menu] Gagal menulis KirinMenu.cfg."); return; }
    char modes[256];
    g_cvKirinFallenLootModes.GetString(modes, sizeof(modes));
    config.WriteLine("// KIRIN MENU 2.0 - SATU CFG UNTUK SEMUA CVAR PLUGIN");
    config.WriteLine("// Lokasi: left4dead2/cfg/sourcemod/KirinMenu.cfg");
    config.WriteLine("// Setiap CVar ditanda dengan pemilik fungsi dan kegunaannya.");
    config.WriteLine("// CFG lama diimport; backup sebelum migrasi: KirinMenu.cfg.pre-item-count.bak.");
    config.WriteLine("");
    config.WriteLine("// =======================================================");
    config.WriteLine("// [AUTO BHOP]");
    config.WriteLine("// Pergerakan lompat automatik.");
    config.WriteLine("// =======================================================");
    config.WriteLine("// Pemilik: Auto Bhop. Kekuatan dorongan semasa melompat.");
    config.WriteLine("// Default: 45.0");
    config.WriteLine("l4d2_movement_bhop_speed \"%.1f\"", g_hCvarBhopSpeed.FloatValue);
    config.WriteLine("");
    config.WriteLine("// Pemilik: Auto Bhop. Had kelajuan maksimum.");
    config.WriteLine("// Default: 450.0");
    config.WriteLine("l4d2_movement_bhop_maxspeed \"%.1f\"", g_hCvarBhopMaxSpeed.FloatValue);
    config.WriteLine("");
    config.WriteLine("// =======================================================");
    config.WriteLine("// [DOUBLE JUMP]");
    config.WriteLine("// Tetapan lompat dua kali.");
    config.WriteLine("// =======================================================");
    config.WriteLine("// Pemilik: Double Jump. Tinggi lompatan kedua.");
    config.WriteLine("// Default: 300.0");
    config.WriteLine("l4d2_movement_djump_height \"%.1f\"", g_hCvarDJumpHeight.FloatValue);
    config.WriteLine("");
    config.WriteLine("// =======================================================");
    config.WriteLine("// [WALL CLIMB]");
    config.WriteLine("// Tetapan memanjat dinding.");
    config.WriteLine("// =======================================================");
    config.WriteLine("// Pemilik: Wall Climb. Kelajuan memanjat.");
    config.WriteLine("// Default: 250.0");
    config.WriteLine("l4d2_movement_climb_speed \"%.1f\"", g_hCvarClimbSpeed.FloatValue);
    config.WriteLine("");
    config.WriteLine("// Pemilik: Wall Climb. Jarak mula memanjat.");
    config.WriteLine("// Default: 40.0");
    config.WriteLine("l4d2_movement_climb_distance \"%.1f\"", g_hCvarClimbDistance.FloatValue);
    config.WriteLine("");
    config.WriteLine("// =======================================================");
    config.WriteLine("// [FALLEN SURVIVOR / CLEANUP MODE]");
    config.WriteLine("// Auto Clean mengira item tambahan, termasuk loot Fallen; item asal map dilindungi.");
    config.WriteLine("// =======================================================");
    config.WriteLine("// Pemilik: Auto Clean. * = semua mode L4D2 termasuk mutation/custom; off = mati.");
    config.WriteLine("// Default: *");
    config.WriteLine("kirin_fallen_loot_modes \"%s\"", modes);
    config.WriteLine("");
    config.WriteLine("// =======================================================");
    config.WriteLine("// [AUTO CLEAN DROPPED ITEMS]");
    config.WriteLine("// Bila jumlah item cukup, tunggu tempoh ditetapkan lalu padam item tambahan itu.");
    config.WriteLine("// Countdown batal jika jumlah turun bawah ambang; notis keluar di chat.");
    config.WriteLine("// =======================================================");
    config.WriteLine("// Pemilik: Auto Clean item tambahan. 1 hidup; 0 mati. Manual tidak terjejas.");
    config.WriteLine("// Default: 1");
    config.WriteLine("kirin_loose_cleanup_auto \"%d\"", g_cvKirinLooseCleanupAuto.IntValue);
    config.WriteLine("");
    config.WriteLine("// Pemilik: Auto Clean. Jumlah minimum item tambahan untuk mula countdown (1-8192).");
    config.WriteLine("// Default: 10");
    config.WriteLine("kirin_loose_cleanup_count \"%d\"", g_cvKirinLooseCleanupCount.IntValue);
    config.WriteLine("");
    config.WriteLine("// Pemilik: Auto Clean. Tempoh menunggu dalam saat (0-3600); 0 = terus padam.");
    config.WriteLine("// Default: 30");
    config.WriteLine("kirin_loose_cleanup_delay \"%.2f\"", g_cvKirinLooseCleanupDelay.FloatValue);
    config.WriteLine("");
    delete config;
}

void KirinMenuConfig_ImportLegacy(const char[] oldName)
{
    char oldPath[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, oldPath, sizeof(oldPath), "../../cfg/sourcemod/%s", oldName);
    if (!FileExists(oldPath)) return;
    File oldFile = OpenFile(oldPath, "r");
    if (oldFile == null) return;
    char line[512], key[96], value[256];
    while (oldFile.ReadLine(line, sizeof(line)))
    {
        TrimString(line);
        if (line[0] == '\0' || line[0] == '/' || line[0] == ';' || line[0] == '#')
            continue;
        int offset = BreakString(line, key, sizeof(key));
        if (offset < 0) continue;
        strcopy(value, sizeof(value), line[offset]);
        TrimString(value);
        StripQuotes(value);
        if (value[0] == '\0') continue;
        bool owned =
            StrEqual(key, "l4d2_movement_bhop_speed") ||
            StrEqual(key, "l4d2_movement_bhop_maxspeed") ||
            StrEqual(key, "l4d2_movement_djump_height") ||
            StrEqual(key, "l4d2_movement_climb_speed") ||
            StrEqual(key, "l4d2_movement_climb_distance") ||
            StrEqual(key, "kirin_fallen_loot_modes") ||
            StrEqual(key, "kirin_loose_cleanup_auto") ||
            StrEqual(key, "kirin_loose_cleanup_count") ||
            StrEqual(key, "kirin_loose_cleanup_delay");
        if (!owned) continue;
        ConVar cvar = FindConVar(key);
        if (cvar != null) cvar.SetString(value);
    }
    delete oldFile;
}

bool KirinMenuConfig_NeedsCleanupUpgrade(const char[] configPath)
{
    File config = OpenFile(configPath, "r");
    if (config == null) return false;
    char line[512], key[96];
    bool hasCount = false, hasDelay = false, hasMinutes = false;
    while (config.ReadLine(line, sizeof(line)))
    {
        TrimString(line);
        if (line[0] == '\0' || line[0] == '/' || line[0] == ';' || line[0] == '#')
            continue;
        if (BreakString(line, key, sizeof(key)) < 0) continue;
        if (StrEqual(key, "kirin_loose_cleanup_count")) hasCount = true;
        if (StrEqual(key, "kirin_loose_cleanup_delay")) hasDelay = true;
        if (StrEqual(key, "kirin_loose_cleanup_minutes")) hasMinutes = true;
    }
    delete config;
    return !hasCount || !hasDelay || hasMinutes;
}

bool KirinMenuConfig_BackupLegacy(const char[] configPath)
{
    char backupPath[PLATFORM_MAX_PATH];
    Format(backupPath, sizeof(backupPath), "%s.pre-item-count.bak", configPath);
    if (FileExists(backupPath)) return true;
    File source = OpenFile(configPath, "r");
    if (source == null) return false;
    File backup = OpenFile(backupPath, "w");
    if (backup == null) { delete source; return false; }
    char line[1024];
    bool success = true;
    while (source.ReadLine(line, sizeof(line)))
    {
        if (!backup.WriteString(line, false)) { success = false; break; }
    }
    delete source;
    delete backup;
    if (!success) DeleteFile(backupPath);
    return success;
}

void KirinLooseCleanup_EnsureConfig()
{
    char configPath[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, configPath, sizeof(configPath), "../../cfg/sourcemod/KirinMenu.cfg");
    if (!FileExists(configPath))
    {
        KirinMenuConfig_ImportLegacy("KirinBhop.cfg");
        KirinMenuConfig_ImportLegacy("KirinMenuCleanup.cfg");
        g_cvKirinFallenLootModes.SetString("*");
        KirinMenuConfig_SaveAll();
    }
    else if (KirinMenuConfig_NeedsCleanupUpgrade(configPath))
    {
        // Retain movement/on-off values and any already-added count/delay.
        // The old minutes-based schema switches to all modes once, as requested.
        KirinMenuConfig_ImportLegacy("KirinMenu.cfg");
        g_cvKirinFallenLootModes.SetString("*");
        if (KirinMenuConfig_BackupLegacy(configPath))
            KirinMenuConfig_SaveAll();
        else
            LogError("[Kirin Auto Clean] Gagal backup CFG lama; fail asal dikekalkan.");
    }
    ServerCommand("exec sourcemod/KirinMenu.cfg");
}

public void KirinLooseCleanup_Changed(ConVar convar, const char[] oldValue, const char[] newValue)
{
    KirinLooseCleanup_RefreshTimer();
}

void KirinLooseCleanup_ResetLootTracking()
{
    for (int entity = 0; entity < KIRIN_LOOSE_ENTITY_LIMIT; entity++)
        g_iKirinFallenLootRefs[entity] = INVALID_ENT_REFERENCE;
}

void KirinLooseCleanup_RememberFallenLoot(int entity, int carrier, int parent)
{
    if (entity <= MaxClients || entity >= KIRIN_LOOSE_ENTITY_LIMIT || !IsValidEntity(entity))
        return;
    if (Admin_IsFallenCarrier(carrier) || Admin_IsFallenCarrier(parent))
        g_iKirinFallenLootRefs[entity] = EntIndexToEntRef(entity);
}

bool KirinLooseCleanup_IsTrackedFallenLoot(int entity)
{
    return entity > MaxClients && entity < KIRIN_LOOSE_ENTITY_LIMIT &&
        IsValidEntity(entity) && g_iKirinFallenLootRefs[entity] == EntIndexToEntRef(entity);
}

void KirinLooseCleanup_OnEntityCreated(int entity, const char[] classname)
{
    if (g_cvKirinLooseCleanupCount != null && entity > MaxClients &&
        entity < KIRIN_LOOSE_ENTITY_LIMIT && Admin_IsLooseItemClass(classname))
        SDKHook(entity, SDKHook_SpawnPost, KirinLooseCleanup_OnItemSpawnPost);
}

public void KirinLooseCleanup_OnItemSpawnPost(int entity)
{
    // The engine assigns a carried item's parent after its Spawn call.
    if (IsValidEntity(entity))
        RequestFrame(KirinLooseCleanup_TrackItemFrame, EntIndexToEntRef(entity));
}

public void KirinLooseCleanup_TrackItemFrame(any itemRef)
{
    int entity = EntRefToEntIndex(itemRef);
    if (entity <= MaxClients || !IsValidEntity(entity)) return;
    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));
    if (Admin_IsLooseItemClass(classname))
        KirinLooseCleanup_RememberFallenLoot(entity,
            Admin_GetLooseItemCarrier(entity), Admin_GetLooseItemParent(entity));
}

void KirinLooseCleanup_ResetPending()
{
    g_bKirinLooseCleanupPending = false;
    g_fKirinLooseCleanupAt = 0.0;
}

void KirinLooseCleanup_StopTimer()
{
    if (g_hKirinLooseCleanupTimer != null)
    {
        delete g_hKirinLooseCleanupTimer;
        g_hKirinLooseCleanupTimer = null;
    }
    KirinLooseCleanup_ResetPending();
}

void KirinLooseCleanup_RefreshTimer()
{
    KirinLooseCleanup_StopTimer();
    if (!g_bKirinFallenLootEnabled || g_cvKirinLooseCleanupAuto == null ||
        !g_cvKirinLooseCleanupAuto.BoolValue || g_cvKirinLooseCleanupCount == null ||
        g_cvKirinLooseCleanupDelay == null)
        return;
    g_hKirinLooseCleanupTimer = CreateTimer(1.0, KirinLooseCleanup_Timer,
        _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

int KirinLooseCleanup_CountItems()
{
    int count = 0;
    int maxEntities = GetMaxEntities();
    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (Admin_CanAutoCleanLooseItem(entity)) count++;
    }
    return count;
}

public Action KirinLooseCleanup_Timer(Handle timer)
{
    if (!g_bKirinFallenLootEnabled || !g_cvKirinLooseCleanupAuto.BoolValue)
    {
        g_hKirinLooseCleanupTimer = null;
        KirinLooseCleanup_ResetPending();
        return Plugin_Stop;
    }

    int count = KirinLooseCleanup_CountItems();
    int threshold = g_cvKirinLooseCleanupCount.IntValue;
    if (count < threshold)
    {
        if (g_bKirinLooseCleanupPending)
            CPrintToChatAll("{olive}[Auto Clean]{default} Countdown dibatalkan: item tinggal {lightgreen}%d{default}, bawah ambang {lightgreen}%d{default}.", count, threshold);
        KirinLooseCleanup_ResetPending();
        return Plugin_Continue;
    }

    float now = GetGameTime();
    if (!g_bKirinLooseCleanupPending)
    {
        g_bKirinLooseCleanupPending = true;
        float delay = g_cvKirinLooseCleanupDelay.FloatValue;
        g_fKirinLooseCleanupAt = now + delay;
        CPrintToChatAll("{olive}[Auto Clean]{default} Ada {lightgreen}%d{default} item lantai. Pembersihan dalam {lightgreen}%d saat{default}.", count, RoundToCeil(delay));
    }
    if (now >= g_fKirinLooseCleanupAt)
    {
        // Recheck each entity at deletion time; pickups/inventory remain safe.
        Admin_ClearLooseDroppedItems(0);
        KirinLooseCleanup_ResetPending();
    }
    return Plugin_Continue;
}

void KirinFallenLoot_OnMapStart()
{
    KirinLooseCleanup_ResetLootTracking();
    KirinFallenLoot_StopTimer();
    KirinLooseCleanup_StopTimer();
    KirinFallenLoot_RefreshMode();
}

bool Admin_IsLooseItemClass(const char[] classname)
{
    if (StrContains(classname, "weapon_", false) == 0)
    {
        // Map/director spawn points and live thrown projectiles are protected.
        if (StrContains(classname, "_spawn", false) != -1 ||
            StrContains(classname, "_projectile", false) != -1)
            return false;
        return true;
    }
    return StrEqual(classname, "ammo_spawn", false) ||
        StrEqual(classname, "upgrade_laser_sight", false) ||
        StrEqual(classname, "upgrade_ammo_incendiary", false) ||
        StrEqual(classname, "upgrade_ammo_explosive", false);
}

int Admin_GetLooseItemParent(int entity)
{
    if (HasEntProp(entity, Prop_Data, "m_hMoveParent"))
        return GetEntPropEnt(entity, Prop_Data, "m_hMoveParent");
    if (HasEntProp(entity, Prop_Send, "m_hMoveParent"))
        return GetEntPropEnt(entity, Prop_Send, "m_hMoveParent");
    return -1;
}

int Admin_GetLooseItemCarrier(int entity)
{
    PropType ownerType = HasEntProp(entity, Prop_Send, "m_hOwnerEntity") ? Prop_Send : Prop_Data;
    if (HasEntProp(entity, ownerType, "m_hOwnerEntity"))
    {
        int owner = GetEntPropEnt(entity, ownerType, "m_hOwnerEntity");
        if (owner > 0) return owner;
    }
    return Admin_GetLooseItemParent(entity);
}

bool Admin_IsFallenCarrier(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity)) return false;
    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));
    if (!StrEqual(classname, "infected", false)) return false;
    char model[PLATFORM_MAX_PATH];
    model[0] = '\0';
    if (HasEntProp(entity, Prop_Data, "m_ModelName"))
        GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));
    return StrContains(model, "fallen_survivor", false) != -1;
}

bool Admin_IsDeadFallenCarrier(int entity)
{
    if (!Admin_IsFallenCarrier(entity)) return false;
    PropType healthType = HasEntProp(entity, Prop_Data, "m_iHealth") ? Prop_Data : Prop_Send;
    if (HasEntProp(entity, healthType, "m_iHealth") &&
        GetEntProp(entity, healthType, "m_iHealth") <= 0)
        return true;
    PropType lifeType = HasEntProp(entity, Prop_Data, "m_lifeState") ? Prop_Data : Prop_Send;
    return HasEntProp(entity, lifeType, "m_lifeState") &&
        GetEntProp(entity, lifeType, "m_lifeState") != 0;
}

bool Admin_IsOriginalMapItem(int entity)
{
    if (HasEntProp(entity, Prop_Data, "m_iHammerID"))
        return GetEntProp(entity, Prop_Data, "m_iHammerID") > 0;
    return false;
}

bool Admin_CanCleanLooseItem(int entity, bool includeFallenCarried = false)
{
    if (entity <= MaxClients || !IsValidEntity(entity)) return false;
    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));
    if (!Admin_IsLooseItemClass(classname)) return false;
    int carrier = Admin_GetLooseItemCarrier(entity);
    int parent = Admin_GetLooseItemParent(entity);

    KirinLooseCleanup_RememberFallenLoot(entity, carrier, parent);
    // Check both handles: an owner must never hide a player move-parent.
    if ((carrier >= 1 && carrier <= MaxClients) ||
        (parent >= 1 && parent <= MaxClients))
        return false;
    bool fallenOwned = Admin_IsFallenCarrier(carrier) || Admin_IsFallenCarrier(parent);
    if (carrier > MaxClients && IsValidEntity(carrier) &&
        (!Admin_IsFallenCarrier(carrier) ||
            (!includeFallenCarried && !Admin_IsDeadFallenCarrier(carrier))))
        return false;
    if (parent > MaxClients && IsValidEntity(parent) &&
        (!Admin_IsFallenCarrier(parent) ||
            (!includeFallenCarried && !Admin_IsDeadFallenCarrier(parent))))
        return false;

    // A dead Fallen may retain its loot handles: those items count immediately.
    // Reference tracking preserves their identity when the corpse is removed,
    // including a copied HammerID, without marking a reused map-item slot.
    if (!fallenOwned && !KirinLooseCleanup_IsTrackedFallenLoot(entity) &&
        Admin_IsOriginalMapItem(entity))
        return false;
    return true;
}

bool Admin_CanAutoCleanLooseItem(int entity)
{
    // Match the manual floor-item filter while preserving live carriers.
    // Include all eligible extra items, whether or not their origin was Fallen loot.
    return Admin_CanCleanLooseItem(entity);
}

void Admin_ClearLooseDroppedItems(int client)
{
    int removed = 0, fallenRemoved = 0;
    int maxEntities = GetMaxEntities();
    bool manual = client > 0;
    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (manual)
        {
            if (!Admin_CanCleanLooseItem(entity, true)) continue;
        }
        else if (!Admin_CanAutoCleanLooseItem(entity)) continue;
        bool fallenOwned = KirinLooseCleanup_IsTrackedFallenLoot(entity) ||
            Admin_IsFallenCarrier(Admin_GetLooseItemCarrier(entity)) ||
            Admin_IsFallenCarrier(Admin_GetLooseItemParent(entity));
        if (AcceptEntityInput(entity, "Kill"))
        {
            removed++;
            if (fallenOwned) fallenRemoved++;
        }
    }
    KirinLooseCleanup_ResetPending();
    if (client > 0 && client <= MaxClients && IsClientInGame(client))
        CPrintToChat(client, "{olive}[Admin Cleanup]{default} Loose item/weapon/bomb dibersihkan: {lightgreen}%d{default} | Fallen loot: {lightgreen}%d{default}.", removed, fallenRemoved);
    else if (removed > 0)
    {
        CPrintToChatAll("{olive}[Auto Clean]{default} Selesai: {lightgreen}%d{default} item dipadam | loot Fallen: {lightgreen}%d{default}.", removed, fallenRemoved);
        PrintToServer("[Kirin Auto Clean] Item dipadam: %d | loot Fallen: %d.", removed, fallenRemoved);
    }
}

bool Admin_IsTemporaryEffectClass(const char[] classname)
{
    return StrEqual(classname, "inferno", false) ||
        StrEqual(classname, "insect_swarm", false) ||
        StrEqual(classname, "spitter_projectile", false) ||
        StrEqual(classname, "molotov_projectile", false) ||
        StrEqual(classname, "pipe_bomb_projectile", false) ||
        StrEqual(classname, "vomitjar_projectile", false) ||
        StrEqual(classname, "grenade_launcher_projectile", false) ||
        StrEqual(classname, "tank_rock", false);
}

void Admin_ClearTemporaryEffects(int client)
{
    int removed = 0;
    int maxEntities = GetMaxEntities();
    char classname[64];

    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (!IsValidEntity(entity))
            continue;

        GetEntityClassname(entity, classname, sizeof(classname));
        if (!Admin_IsTemporaryEffectClass(classname))
            continue;

        AcceptEntityInput(entity, "Kill");
        removed++;
    }

    CPrintToChat(client, "{olive}[Admin Cleanup]{default} Temporary effects dibersihkan: {lightgreen}%d{default}.", removed);
}

// -----------------------------------------------------------------------------
// 03. INFECTED / SPAWN / HORDE LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// KIRIN ALL - DISPLAY VScript INTEGRATION LOGIC
// -----------------------------------------------------------------------------
// External addon/VPK names are NEVER used for detection.
// -----------------------------------------------------------------------------

bool GnomeTurretIntegration_IsLoaded()
{
    return KirinIntegration_IsAvailable(KirinIntegration_GnomeTurret);
}

bool TurretCoreIntegration_IsLoaded()
{
    return KirinIntegration_IsAvailable(KirinIntegration_TurretCore);
}

bool SuperShoveIntegration_IsLoaded()
{
    return KirinIntegration_IsAvailable(KirinIntegration_SuperShove);
}

bool UndeadSurvivorsIntegration_IsLoaded()
{
    return KirinIntegration_IsAvailable(KirinIntegration_UndeadSurvivors);
}

void KuroDisplay_EnsureBaseDirectory()
{
    if (!DirExists("ems"))
        CreateDirectory("ems", 511);

    if (!DirExists("ems/kurochama"))
        CreateDirectory("ems/kurochama", 511);
}

bool KuroDisplay_EnsureConfig(const char[] system)
{
    KuroDisplay_EnsureBaseDirectory();

    if (StrEqual(system, "gnome"))
    {
        if (FileExists(KIRIN_GNOME_TURRET_CONFIG))
            return true;

        if (!DirExists("ems/kurochama/gnome turret"))
            CreateDirectory("ems/kurochama/gnome turret", 511);

        File file = OpenFile(KIRIN_GNOME_TURRET_CONFIG, "w");
        if (file == null)
            return false;

        WriteFileLine(file, "DemolitionShot 1");
        WriteFileLine(file, "GnomeTurretDamage 500");
        WriteFileLine(file, "GnomeTurretAmmoBase 999");
        delete file;
        return true;
    }

    if (StrEqual(system, "shove"))
    {
        if (FileExists(KIRIN_SUPER_SHOVE_CONFIG))
            return true;

        if (!DirExists("ems/kurochama/super shove cfg"))
            CreateDirectory("ems/kurochama/super shove cfg", 511);

        File file = OpenFile(KIRIN_SUPER_SHOVE_CONFIG, "w");
        if (file == null)
            return false;

        WriteFileLine(file, "SuperShoveUser 3");
        WriteFileLine(file, "SuperShoveDamage 30");
        WriteFileLine(file, "SuperShoveGoreMode 1");
        // VScript initializes SuperShoveExtraEffect to 1, but its generated config writes 0.
        // Use 1 here so Kirin integration does not silently disable the original particle effect.
        WriteFileLine(file, "SuperShoveExtraEffect 1");
        WriteFileLine(file, "ShovePushbackPower 300");
        WriteFileLine(file, "ShovePushbackSurvivor 0");
        WriteFileLine(file, "ShovePushbackSI 1");
        WriteFileLine(file, "ShovePushbackTank 1");
        WriteFileLine(file, "ShovePushbackObject 1");
        WriteFileLine(file, "InfiniteShoveMode 0");
        WriteFileLine(file, "ApplyDamageOnObject 0");
        delete file;
        return true;
    }

    if (StrEqual(system, "undead"))
    {
        if (FileExists(KIRIN_UNDEAD_SURVIVORS_CONFIG))
            return true;

        if (!DirExists("ems/kurochama/undead survivors cfg"))
            CreateDirectory("ems/kurochama/undead survivors cfg", 511);

        File file = OpenFile(KIRIN_UNDEAD_SURVIVORS_CONFIG, "w");
        if (file == null)
            return false;

        WriteFileLine(file, "AutoReviveMode 1");
        WriteFileLine(file, "AutoReviveUser 3");
        WriteFileLine(file, "AutoReviveInterval 10");
        WriteFileLine(file, "AutoReviveInFullHealth 0");
        WriteFileLine(file, "ItemAutoGrab 0");
        WriteFileLine(file, "AutoReviveNotification 0");
        delete file;
        return true;
    }

    return false;
}

bool KuroDisplay_ParseSpaceSetting(
    const char[] source,
    char[] key,
    int keyLen,
    char[] value,
    int valueLen
)
{
    char line[512];
    strcopy(line, sizeof(line), source);
    ReplaceString(line, sizeof(line), "\r", "");
    ReplaceString(line, sizeof(line), "\n", "");
    TrimString(line);

    if (line[0] == '\0' || line[0] == '.')
        return false;

    if (line[0] == '/' && line[1] == '/')
        return false;

    int splitPos = FindCharInString(line, ' ');
    if (splitPos <= 0)
        return false;

    strcopy(key, keyLen, line);
    key[splitPos] = '\0';
    TrimString(key);

    strcopy(value, valueLen, line[splitPos + 1]);
    TrimString(value);

    return key[0] != '\0' && value[0] != '\0';
}

bool KuroDisplay_ReadSpaceSetting(
    const char[] path,
    const char[] wantedKey,
    char[] output,
    int maxlen
)
{
    output[0] = '\0';

    File file = OpenFile(path, "r");
    if (file == null)
        return false;

    char line[512], key[96], value[256];

    while (ReadFileLine(file, line, sizeof(line)))
    {
        if (!KuroDisplay_ParseSpaceSetting(line, key, sizeof(key), value, sizeof(value)))
            continue;

        if (StrEqual(key, wantedKey, false))
        {
            strcopy(output, maxlen, value);
            delete file;
            return true;
        }
    }

    delete file;
    return false;
}

bool KuroDisplay_WriteSpaceSetting(
    const char[] path,
    const char[] wantedKey,
    int newValue
)
{
    File input = OpenFile(path, "r");
    if (input == null)
        return false;

    ArrayList lines = new ArrayList(512);
    char line[512];

    while (ReadFileLine(input, line, sizeof(line)))
    {
        ReplaceString(line, sizeof(line), "\r", "");
        ReplaceString(line, sizeof(line), "\n", "");
        lines.PushString(line);
    }
    delete input;

    File output = OpenFile(path, "w");
    if (output == null)
    {
        delete lines;
        return false;
    }

    bool replaced = false;
    char key[96], oldValue[256];

    for (int i = 0; i < lines.Length; i++)
    {
        lines.GetString(i, line, sizeof(line));

        if (
            KuroDisplay_ParseSpaceSetting(line, key, sizeof(key), oldValue, sizeof(oldValue)) &&
            StrEqual(key, wantedKey, false)
        )
        {
            WriteFileLine(output, "%s %d", wantedKey, newValue);
            replaced = true;
        }
        else
        {
            WriteFileLine(output, "%s", line);
        }
    }

    if (!replaced)
        WriteFileLine(output, "%s %d", wantedKey, newValue);

    delete output;
    delete lines;
    return true;
}

void KuroDisplay_GetConfigPath(const char[] system, char[] output, int maxlen)
{
    output[0] = '\0';

    if (StrEqual(system, "gnome"))
        strcopy(output, maxlen, KIRIN_GNOME_TURRET_CONFIG);
    else if (StrEqual(system, "shove"))
        strcopy(output, maxlen, KIRIN_SUPER_SHOVE_CONFIG);
    else if (StrEqual(system, "undead"))
        strcopy(output, maxlen, KIRIN_UNDEAD_SURVIVORS_CONFIG);
}

int KuroDisplay_GetDefault(const char[] system, const char[] key)
{
    if (StrEqual(system, "gnome"))
    {
        if (StrEqual(key, "DemolitionShot")) return 1;
        if (StrEqual(key, "GnomeTurretDamage")) return 500;
        if (StrEqual(key, "GnomeTurretAmmoBase")) return 999;
    }
    else if (StrEqual(system, "turret"))
    {
        if (StrEqual(key, "sv_turret_damage")) return 500;
        if (StrEqual(key, "sv_turret_max_ammo")) return 999;
        if (StrEqual(key, "sv_turret_max_range")) return 6666;
        if (StrEqual(key, "sv_turret_view_angle")) return 180;
    }
    else if (StrEqual(system, "shove"))
    {
        if (StrEqual(key, "SuperShoveUser")) return 3;
        if (StrEqual(key, "SuperShoveDamage")) return 30;
        if (StrEqual(key, "SuperShoveGoreMode")) return 1;
        if (StrEqual(key, "SuperShoveExtraEffect")) return 1;
        if (StrEqual(key, "ShovePushbackPower")) return 300;
        if (StrEqual(key, "ShovePushbackSurvivor")) return 0;
        if (StrEqual(key, "ShovePushbackSI")) return 1;
        if (StrEqual(key, "ShovePushbackTank")) return 1;
        if (StrEqual(key, "ShovePushbackObject")) return 1;
        if (StrEqual(key, "InfiniteShoveMode")) return 0;
        if (StrEqual(key, "ApplyDamageOnObject")) return 0;
    }
    else if (StrEqual(system, "undead"))
    {
        if (StrEqual(key, "AutoReviveMode")) return 1;
        if (StrEqual(key, "AutoReviveUser")) return 3;
        if (StrEqual(key, "AutoReviveInterval")) return 10;
        if (StrEqual(key, "AutoReviveInFullHealth")) return 0;
        if (StrEqual(key, "ItemAutoGrab")) return 0;
        if (StrEqual(key, "AutoReviveNotification")) return 0;
    }

    return 0;
}

void KuroDisplay_ClampSetting(const char[] system, const char[] key, int &value)
{
    int minValue = 0;
    int maxValue = 1;

    if (StrEqual(system, "gnome"))
    {
        if (StrEqual(key, "GnomeTurretDamage"))
        {
            minValue = 500;
            maxValue = 5000;
        }
        else if (StrEqual(key, "GnomeTurretAmmoBase"))
        {
            minValue = 999;
            maxValue = 9999;
        }
    }
    else if (StrEqual(system, "turret"))
    {
        if (StrEqual(key, "sv_turret_damage"))
        {
            minValue = 500;
            maxValue = 5000;
        }
        else if (StrEqual(key, "sv_turret_max_ammo"))
        {
            minValue = 999;
            maxValue = 9999;
        }
        else if (StrEqual(key, "sv_turret_max_range"))
        {
            minValue = 500;
            maxValue = 9999;
        }
        else if (StrEqual(key, "sv_turret_view_angle"))
        {
            minValue = 180;
            maxValue = 360;
        }
    }
    else if (StrEqual(system, "shove"))
    {
        if (StrEqual(key, "SuperShoveUser") || StrEqual(key, "ShovePushbackSurvivor"))
        {
            minValue = 0;
            maxValue = 3;
        }
        else if (StrEqual(key, "SuperShoveDamage"))
        {
            minValue = 1;
            maxValue = 10000;
        }
        else if (StrEqual(key, "SuperShoveExtraEffect"))
        {
            minValue = 0;
            maxValue = 9;
        }
        else if (StrEqual(key, "ShovePushbackPower"))
        {
            minValue = 2;
            maxValue = 10000;
        }
        else if (StrEqual(key, "ShovePushbackSI"))
        {
            minValue = 0;
            maxValue = 2;
        }
    }
    else if (StrEqual(system, "undead"))
    {
        if (StrEqual(key, "AutoReviveMode"))
        {
            minValue = 1;
            maxValue = 3;
        }
        else if (StrEqual(key, "AutoReviveUser"))
        {
            minValue = 0;
            maxValue = 3;
        }
        else if (StrEqual(key, "AutoReviveInterval"))
        {
            minValue = 1;
            maxValue = 3600;
        }
        else if (StrEqual(key, "ItemAutoGrab"))
        {
            minValue = 0;
            maxValue = 5;
        }
    }

    if (value < minValue) value = minValue;
    if (value > maxValue) value = maxValue;
}

int KuroDisplay_GetSetting(const char[] system, const char[] key, int fallback)
{
    if (StrEqual(system, "turret"))
    {
        ConVar cvar = FindConVar(key);
        if (cvar == null)
            return fallback;

        return RoundToNearest(cvar.FloatValue);
    }

    if (!KuroDisplay_EnsureConfig(system))
        return fallback;

    char path[PLATFORM_MAX_PATH];
    KuroDisplay_GetConfigPath(system, path, sizeof(path));

    char value[64];
    if (KuroDisplay_ReadSpaceSetting(path, key, value, sizeof(value)))
        return StringToInt(value);

    return fallback;
}

bool KuroDisplay_SetRuntimeInt(const char[] key, int value)
{
    char code[700];
    char result[64];

    Format(
        code,
        sizeof(code),
        "local ok=false;if(\"%s\" in getroottable()){::%s=%d;ok=true;}if((\"DirectorScript\" in getroottable())&&(\"%s\" in DirectorScript)){DirectorScript.%s=%d;ok=true;}if(ok)self.__KeyValueFromString(\"targetname\",\"kirin_display_vscript_applied\");",
        key,
        key,
        value,
        key,
        key,
        value
    );

    return RSCP_QueryScript(0, code, result, sizeof(result)) &&
        StrEqual(result, "kirin_display_vscript_applied", false);
}

bool KuroDisplay_SetSetting(
    int client,
    const char[] system,
    const char[] key,
    int value,
    bool notify
)
{
    KuroDisplay_ClampSetting(system, key, value);

    if (StrEqual(system, "turret"))
    {
        ConVar cvar = FindConVar(key);
        if (cvar == null)
        {
            if (notify)
                CPrintToChat(client, "{olive}[Turret Core]{default} {red}ConVar belum tersedia. Tunggu VScript load.");
            return false;
        }

        cvar.SetFloat(float(value));

        if (notify)
            CPrintToChat(client, "{olive}[Turret Core]{default} %s = {lightgreen}%d", key, value);
        return true;
    }

    if (!KuroDisplay_EnsureConfig(system))
    {
        if (notify)
            CPrintToChat(client, "{olive}[Display Integration]{default} {red}Gagal create/read config.");
        return false;
    }

    char path[PLATFORM_MAX_PATH];
    KuroDisplay_GetConfigPath(system, path, sizeof(path));

    if (!KuroDisplay_WriteSpaceSetting(path, key, value))
    {
        if (notify)
            CPrintToChat(client, "{olive}[Display Integration]{default} {red}Gagal update %s.", key);
        return false;
    }

    bool runtimeApplied = KuroDisplay_SetRuntimeInt(key, value);

    if (notify)
    {
        CPrintToChat(
            client,
            "{olive}[Display Integration]{default} %s = {lightgreen}%d{default} [%s]",
            key,
            value,
            runtimeApplied ? "LIVE" : "NEXT LOAD"
        );
    }

    return true;
}

void KuroDisplay_ToggleSetting(int client, const char[] system, const char[] key)
{
    int current = KuroDisplay_GetSetting(system, key, KuroDisplay_GetDefault(system, key));
    KuroDisplay_SetSetting(client, system, key, current > 0 ? 0 : 1, true);
}

void KuroDisplay_CycleSetting(
    int client,
    const char[] system,
    const char[] key,
    int minValue,
    int maxValue
)
{
    int current = KuroDisplay_GetSetting(system, key, KuroDisplay_GetDefault(system, key));
    int next = current + 1;
    if (next > maxValue) next = minValue;
    KuroDisplay_SetSetting(client, system, key, next, true);
}

void KuroDisplay_ApplySystem(int client, const char[] system, bool notify)
{
    bool anyLive = false;

    if (StrEqual(system, "gnome"))
    {
        anyLive |= KuroDisplay_SetRuntimeInt("DemolitionShot", KuroDisplay_GetSetting(system, "DemolitionShot", 1));
        anyLive |= KuroDisplay_SetRuntimeInt("GnomeTurretDamage", KuroDisplay_GetSetting(system, "GnomeTurretDamage", 500));
        anyLive |= KuroDisplay_SetRuntimeInt("GnomeTurretAmmoBase", KuroDisplay_GetSetting(system, "GnomeTurretAmmoBase", 999));
    }
    else if (StrEqual(system, "shove"))
    {
        anyLive |= KuroDisplay_SetRuntimeInt("SuperShoveUser", KuroDisplay_GetSetting(system, "SuperShoveUser", 3));
        anyLive |= KuroDisplay_SetRuntimeInt("SuperShoveDamage", KuroDisplay_GetSetting(system, "SuperShoveDamage", 30));
        anyLive |= KuroDisplay_SetRuntimeInt("SuperShoveGoreMode", KuroDisplay_GetSetting(system, "SuperShoveGoreMode", 1));
        anyLive |= KuroDisplay_SetRuntimeInt("SuperShoveExtraEffect", KuroDisplay_GetSetting(system, "SuperShoveExtraEffect", 1));
        anyLive |= KuroDisplay_SetRuntimeInt("ShovePushbackPower", KuroDisplay_GetSetting(system, "ShovePushbackPower", 300));
        anyLive |= KuroDisplay_SetRuntimeInt("ShovePushbackSurvivor", KuroDisplay_GetSetting(system, "ShovePushbackSurvivor", 0));
        anyLive |= KuroDisplay_SetRuntimeInt("ShovePushbackSI", KuroDisplay_GetSetting(system, "ShovePushbackSI", 1));
        anyLive |= KuroDisplay_SetRuntimeInt("ShovePushbackTank", KuroDisplay_GetSetting(system, "ShovePushbackTank", 1));
        anyLive |= KuroDisplay_SetRuntimeInt("ShovePushbackObject", KuroDisplay_GetSetting(system, "ShovePushbackObject", 1));
        anyLive |= KuroDisplay_SetRuntimeInt("InfiniteShoveMode", KuroDisplay_GetSetting(system, "InfiniteShoveMode", 0));
        anyLive |= KuroDisplay_SetRuntimeInt("ApplyDamageOnObject", KuroDisplay_GetSetting(system, "ApplyDamageOnObject", 0));
    }
    else if (StrEqual(system, "undead"))
    {
        anyLive |= KuroDisplay_SetRuntimeInt("AutoReviveMode", KuroDisplay_GetSetting(system, "AutoReviveMode", 1));
        anyLive |= KuroDisplay_SetRuntimeInt("AutoReviveUser", KuroDisplay_GetSetting(system, "AutoReviveUser", 3));
        anyLive |= KuroDisplay_SetRuntimeInt("AutoReviveInterval", KuroDisplay_GetSetting(system, "AutoReviveInterval", 10));
        anyLive |= KuroDisplay_SetRuntimeInt("AutoReviveInFullHealth", KuroDisplay_GetSetting(system, "AutoReviveInFullHealth", 0));
        anyLive |= KuroDisplay_SetRuntimeInt("ItemAutoGrab", KuroDisplay_GetSetting(system, "ItemAutoGrab", 0));
        anyLive |= KuroDisplay_SetRuntimeInt("AutoReviveNotification", KuroDisplay_GetSetting(system, "AutoReviveNotification", 0));
    }

    if (notify)
    {
        CPrintToChat(
            client,
            "{olive}[Display Integration]{default} Settings applied: %s",
            anyLive ? "{lightgreen}LIVE" : "{yellow}saved / next VScript load"
        );
    }
}

void KuroDisplay_ResetSystem(int client, const char[] system)
{
    if (StrEqual(system, "gnome"))
    {
        KuroDisplay_SetSetting(client, system, "DemolitionShot", 1, false);
        KuroDisplay_SetSetting(client, system, "GnomeTurretDamage", 500, false);
        KuroDisplay_SetSetting(client, system, "GnomeTurretAmmoBase", 999, false);
    }
    else if (StrEqual(system, "turret"))
    {
        KuroDisplay_SetSetting(client, system, "sv_turret_damage", 500, false);
        KuroDisplay_SetSetting(client, system, "sv_turret_max_ammo", 999, false);
        KuroDisplay_SetSetting(client, system, "sv_turret_max_range", 6666, false);
        KuroDisplay_SetSetting(client, system, "sv_turret_view_angle", 180, false);
    }
    else if (StrEqual(system, "shove"))
    {
        KuroDisplay_SetSetting(client, system, "SuperShoveUser", 3, false);
        KuroDisplay_SetSetting(client, system, "SuperShoveDamage", 30, false);
        KuroDisplay_SetSetting(client, system, "SuperShoveGoreMode", 1, false);
        KuroDisplay_SetSetting(client, system, "SuperShoveExtraEffect", 1, false);
        KuroDisplay_SetSetting(client, system, "ShovePushbackPower", 300, false);
        KuroDisplay_SetSetting(client, system, "ShovePushbackSurvivor", 0, false);
        KuroDisplay_SetSetting(client, system, "ShovePushbackSI", 1, false);
        KuroDisplay_SetSetting(client, system, "ShovePushbackTank", 1, false);
        KuroDisplay_SetSetting(client, system, "ShovePushbackObject", 1, false);
        KuroDisplay_SetSetting(client, system, "InfiniteShoveMode", 0, false);
        KuroDisplay_SetSetting(client, system, "ApplyDamageOnObject", 0, false);
    }
    else if (StrEqual(system, "undead"))
    {
        KuroDisplay_SetSetting(client, system, "AutoReviveMode", 1, false);
        KuroDisplay_SetSetting(client, system, "AutoReviveUser", 3, false);
        KuroDisplay_SetSetting(client, system, "AutoReviveInterval", 10, false);
        KuroDisplay_SetSetting(client, system, "AutoReviveInFullHealth", 0, false);
        KuroDisplay_SetSetting(client, system, "ItemAutoGrab", 0, false);
        KuroDisplay_SetSetting(client, system, "AutoReviveNotification", 0, false);
    }

    if (!StrEqual(system, "turret"))
        KuroDisplay_ApplySystem(client, system, false);

    CPrintToChat(client, "{olive}[Display Integration]{default} {lightgreen}Original defaults restored.");
}

void KuroDisplay_GetUserModeName(int value, char[] output, int maxlen)
{
    if (value <= 0) strcopy(output, maxlen, "OFF");
    else if (value == 1) strcopy(output, maxlen, "BOTS");
    else if (value == 2) strcopy(output, maxlen, "PLAYERS");
    else strcopy(output, maxlen, "ALL");
}

void KuroDisplay_GetReviveModeName(int value, char[] output, int maxlen)
{
    if (value <= 1) strcopy(output, maxlen, "AUTO RESET");
    else if (value == 2) strcopy(output, maxlen, "SHARED TIMER");
    else strcopy(output, maxlen, "PER SURVIVOR");
}

void KuroDisplay_GetSettingName(const char[] key, char[] output, int maxlen)
{
    if (StrEqual(key, "GnomeTurretDamage")) strcopy(output, maxlen, "Gnome Turret Damage");
    else if (StrEqual(key, "GnomeTurretAmmoBase")) strcopy(output, maxlen, "Gnome Turret Base Ammo");
    else if (StrEqual(key, "sv_turret_damage")) strcopy(output, maxlen, "Turret Damage");
    else if (StrEqual(key, "sv_turret_max_ammo")) strcopy(output, maxlen, "Turret Max Ammo");
    else if (StrEqual(key, "sv_turret_max_range")) strcopy(output, maxlen, "Turret Max Range");
    else if (StrEqual(key, "sv_turret_view_angle")) strcopy(output, maxlen, "Turret View Angle");
    else if (StrEqual(key, "SuperShoveDamage")) strcopy(output, maxlen, "Super Shove Damage");
    else if (StrEqual(key, "ShovePushbackPower")) strcopy(output, maxlen, "Shove Pushback Power");
    else if (StrEqual(key, "AutoReviveInterval")) strcopy(output, maxlen, "Auto Revive Interval");
    else strcopy(output, maxlen, key);
}

void KuroDisplay_ReturnToSystemMenu(int client, const char[] system)
{
    if (StrEqual(system, "gnome")) Menu_GnomeTurretIntegration(client);
    else if (StrEqual(system, "turret")) Menu_TurretCoreIntegration(client);
    else if (StrEqual(system, "shove")) Menu_SuperShoveIntegration(client);
    else if (StrEqual(system, "undead")) Menu_UndeadSurvivorsIntegration(client);
    else Menu_DisplaySettings(client);
}

void GnomeTurretIntegration_PrintStatus(int client)
{
    bool trigger = GnomeTurretIntegration_IsLoaded();
    bool core = TurretCoreIntegration_IsLoaded();
    bool config = FileExists(KIRIN_GNOME_TURRET_CONFIG);

    CPrintToChat(
        client,
        "{olive}[Gnome Turret]{default} Trigger:%s | Turret Core:%s | Config:%s",
        trigger ? "{lightgreen}FOUND" : "{red}MISSING",
        core ? "{lightgreen}FOUND" : "{yellow}NOT FOUND",
        config ? "{lightgreen}READY" : "{yellow}NOT CREATED"
    );
    CPrintToChat(client, "{olive}[Gnome Turret]{default} Detector: {blue}%s", KIRIN_GNOME_TURRET_TRIGGER_SCRIPT);
}

void TurretCoreIntegration_PrintStatus(int client)
{
    bool script = TurretCoreIntegration_IsLoaded();
    bool cvars = FindConVar("sv_turret_damage") != null && FindConVar("sv_turret_max_ammo") != null;

    CPrintToChat(
        client,
        "{olive}[Turret Core]{default} Script:%s | Runtime CVars:%s",
        script ? "{lightgreen}FOUND" : "{red}MISSING",
        cvars ? "{lightgreen}READY" : "{yellow}WAITING"
    );
    CPrintToChat(client, "{olive}[Turret Core]{default} Detector: {blue}%s", KIRIN_TURRET_SCRIPT);
}

void SuperShoveIntegration_PrintStatus(int client)
{
    bool script = SuperShoveIntegration_IsLoaded();
    bool config = FileExists(KIRIN_SUPER_SHOVE_CONFIG);

    CPrintToChat(
        client,
        "{olive}[Super Shove]{default} Script:%s | Config:%s",
        script ? "{lightgreen}FOUND" : "{red}MISSING",
        config ? "{lightgreen}READY" : "{yellow}NOT CREATED"
    );
    CPrintToChat(client, "{olive}[Super Shove]{default} Detector: {blue}%s", KIRIN_SUPER_SHOVE_SCRIPT);
    char integrationState[24];
    KirinIntegration_GetStatusText(KirinIntegration_SuperShove, integrationState, sizeof(integrationState));
    CPrintToChat(client, "{olive}[Super Shove]{default} Registry: {lightgreen}%s", integrationState);

    int fx = KuroDisplay_GetSetting("shove", "SuperShoveExtraEffect", 1);
    CPrintToChat(
        client,
        "{olive}[Super Shove]{default} Extra Effect: %s {default}(mode %d)",
        fx > 0 ? "{lightgreen}ON" : "{red}OFF",
        fx
    );
}

void UndeadSurvivorsIntegration_PrintStatus(int client)
{
    bool script = UndeadSurvivorsIntegration_IsLoaded();
    bool config = FileExists(KIRIN_UNDEAD_SURVIVORS_CONFIG);

    CPrintToChat(
        client,
        "{olive}[Undead Survivors]{default} Script:%s | Config:%s",
        script ? "{lightgreen}FOUND" : "{red}MISSING",
        config ? "{lightgreen}READY" : "{yellow}NOT CREATED"
    );
    CPrintToChat(client, "{olive}[Undead Survivors]{default} Detector: {blue}%s", KIRIN_UNDEAD_SURVIVORS_SCRIPT);
    char integrationState[24];
    KirinIntegration_GetStatusText(KirinIntegration_UndeadSurvivors, integrationState, sizeof(integrationState));
    CPrintToChat(client, "{olive}[Undead Survivors]{default} Registry: {lightgreen}%s", integrationState);
}

// -----------------------------------------------------------------------------
// STRONG UNCOMMON - INTERNAL SCRIPT INTEGRATION LOGIC
// -----------------------------------------------------------------------------
// Availability is intentionally determined by the internal VScript filename
// only. No external VPK/addon filename is used.
// -----------------------------------------------------------------------------

bool StrongUncommon_FilePresent()
{
    return FileExists(KIRIN_STRONG_UNCOMMON_SCRIPT, true);
}

bool StrongUncommon_RuntimeReady()
{
    char result[64];

    bool currentReady = RSCP_QueryScript(
            0,
            "if((\"DirectorScript\" in getroottable())&&(\"SuperUncommons\" in DirectorScript)&&(\"Settings\" in DirectorScript.SuperUncommons)&&(\"ParseSettings\" in DirectorScript.SuperUncommons))self.__KeyValueFromString(\"targetname\",\"kirin_stronguncommon_ready\");",
            result,
            sizeof(result)
        ) && StrEqual(result, "kirin_stronguncommon_ready", false);

    return KirinVpkGuard_Runtime(KirinVpkGuard_StrongUncommon, currentReady);
}

bool StrongUncommon_IsLoaded()
{
    // Runtime is strongest; file visibility remains a compatibility fallback.
    return StrongUncommon_RuntimeReady() || StrongUncommon_FilePresent();
}

bool StrongUncommon_EnsureConfig()
{
    if (FileExists(KIRIN_STRONG_UNCOMMON_CONFIG))
        return true;

    if (!DirExists("ems"))
        CreateDirectory("ems", 511);

    if (!DirExists("ems/kirin crash"))
        CreateDirectory("ems/kirin crash", 511);

    if (!DirExists("ems/kirin crash/stronguncommon"))
        CreateDirectory("ems/kirin crash/stronguncommon", 511);

    File file = OpenFile(KIRIN_STRONG_UNCOMMON_CONFIG, "w");

    if (file == null)
        return false;

    WriteFileLine(file, "{");
    WriteFileLine(file, "\tIncreasedHP = 1");
    WriteFileLine(file, "\tCedaHP = 250");
    WriteFileLine(file, "\tMudManHP = 200");
    WriteFileLine(file, "\tWorkerHP = 400");
    WriteFileLine(file, "\tRiotHP = 200");
    WriteFileLine(file, "\tClownHP = 300");
    WriteFileLine(file, "\tCedaBurnEnabled = 1");
    WriteFileLine(file, "\tCedaBurnTime = 10");
    WriteFileLine(file, "\tCedaBurnDMGNormal = 2");
    WriteFileLine(file, "\tCedaBurnDMGExpert = 5");
    WriteFileLine(file, "\tClownSwarmEnabled = 1");
    WriteFileLine(file, "\tClownSwarmRange = 1000");
    WriteFileLine(file, "\tMudManWaterEnabled = 1");
    WriteFileLine(file, "\tWorkerNoShove = 1");
    WriteFileLine(file, "\tNewDeathSounds = 1");
    WriteFileLine(file, "}");

    delete file;
    return true;
}

int StrongUncommon_GetDefaultValue(const char[] key)
{
    if (StrEqual(key, "IncreasedHP"))          return 1;
    if (StrEqual(key, "CedaHP"))               return 250;
    if (StrEqual(key, "MudManHP"))             return 200;
    if (StrEqual(key, "WorkerHP"))             return 400;
    if (StrEqual(key, "RiotHP"))               return 200;
    if (StrEqual(key, "ClownHP"))              return 300;
    if (StrEqual(key, "CedaBurnEnabled"))      return 1;
    if (StrEqual(key, "CedaBurnTime"))         return 10;
    if (StrEqual(key, "CedaBurnDMGNormal"))    return 2;
    if (StrEqual(key, "CedaBurnDMGExpert"))    return 5;
    if (StrEqual(key, "ClownSwarmEnabled"))    return 1;
    if (StrEqual(key, "ClownSwarmRange"))      return 1000;
    if (StrEqual(key, "MudManWaterEnabled"))   return 1;
    if (StrEqual(key, "WorkerNoShove"))        return 1;
    if (StrEqual(key, "NewDeathSounds"))       return 1;

    return 0;
}

bool StrongUncommon_IsKnownSetting(const char[] key)
{
    return StrEqual(key, "IncreasedHP") ||
        StrEqual(key, "CedaHP") ||
        StrEqual(key, "MudManHP") ||
        StrEqual(key, "WorkerHP") ||
        StrEqual(key, "RiotHP") ||
        StrEqual(key, "ClownHP") ||
        StrEqual(key, "CedaBurnEnabled") ||
        StrEqual(key, "CedaBurnTime") ||
        StrEqual(key, "CedaBurnDMGNormal") ||
        StrEqual(key, "CedaBurnDMGExpert") ||
        StrEqual(key, "ClownSwarmEnabled") ||
        StrEqual(key, "ClownSwarmRange") ||
        StrEqual(key, "MudManWaterEnabled") ||
        StrEqual(key, "WorkerNoShove") ||
        StrEqual(key, "NewDeathSounds");
}

int StrongUncommon_GetIntSetting(const char[] key, int fallback)
{
    if (!StrongUncommon_IsKnownSetting(key))
        return fallback;

    if (StrongUncommon_RuntimeReady())
    {
        char code[420];
        char result[96];

        Format(
            code,
            sizeof(code),
            "if((\"DirectorScript\" in getroottable())&&(\"SuperUncommons\" in DirectorScript)&&(\"Settings\" in DirectorScript.SuperUncommons)&&(\"%s\" in DirectorScript.SuperUncommons.Settings)){local v=DirectorScript.SuperUncommons.Settings.%s;self.__KeyValueFromString(\"targetname\",\"kirin_su_value_\"+v.tostring());}",
            key,
            key
        );

        if (RSCP_QueryScript(0, code, result, sizeof(result)))
        {
            if (StrContains(result, "kirin_su_value_", false) == 0)
            {
                ReplaceString(result, sizeof(result), "kirin_su_value_", "", false);
                return StringToInt(result);
            }
        }
    }

    StrongUncommon_EnsureConfig();

    char value[64];

    if (
        Everice_ReadFlatSetting(
            KIRIN_STRONG_UNCOMMON_CONFIG,
            key,
            value,
            sizeof(value)
        )
    )
    {
        return StringToInt(value);
    }

    return fallback;
}

bool StrongUncommon_Reload(int client, bool notify)
{
    if (!StrongUncommon_IsLoaded())
        return false;

    if (!StrongUncommon_EnsureConfig())
        return false;

    bool runtimeReady = StrongUncommon_RuntimeReady();

    if (runtimeReady)
    {
        char result[64];

        if (
            !RSCP_QueryScript(
                client,
                "if((\"DirectorScript\" in getroottable())&&(\"SuperUncommons\" in DirectorScript)&&(\"ParseSettings\" in DirectorScript.SuperUncommons)){DirectorScript.SuperUncommons.ParseSettings();if((\"Settings\" in DirectorScript.SuperUncommons)&&(\"CedaBurnDMGExpert\" in DirectorScript.SuperUncommons.Settings)){if(\"CedaBurnDMGHard\" in DirectorScript.SuperUncommons.Settings)DirectorScript.SuperUncommons.Settings.CedaBurnDMGHard=DirectorScript.SuperUncommons.Settings.CedaBurnDMGExpert;else DirectorScript.SuperUncommons.Settings.CedaBurnDMGHard<-DirectorScript.SuperUncommons.Settings.CedaBurnDMGExpert;}self.__KeyValueFromString(\"targetname\",\"kirin_su_reloaded\");}",
                result,
                sizeof(result)
            ) ||
            !StrEqual(result, "kirin_su_reloaded", false)
        )
        {
            if (notify)
            {
                CPrintToChat(
                    client,
                    "{olive}[Strong Uncommon]{default} Config tersimpan, tetapi runtime reload gagal."
                );
            }

            return false;
        }

        if (notify)
        {
            CPrintToChat(
                client,
                "{olive}[Strong Uncommon]{default} {lightgreen}Settings reloaded."
            );
        }

        return true;
    }

    if (notify)
    {
        CPrintToChat(
            client,
            "{olive}[Strong Uncommon]{default} Config tersimpan. VScript belum aktif; setting akan dibaca apabila addon load/map reload."
        );
    }

    return true;
}

void StrongUncommon_ClampValue(const char[] key, int &value)
{
    int minimum = 0;
    int maximum = 100;

    if (
        StrEqual(key, "CedaHP") ||
        StrEqual(key, "MudManHP") ||
        StrEqual(key, "WorkerHP") ||
        StrEqual(key, "RiotHP") ||
        StrEqual(key, "ClownHP")
    )
    {
        minimum = 1;
        maximum = 5000;
    }
    else if (StrEqual(key, "ClownSwarmRange"))
    {
        minimum = 0;
        maximum = 5000;
    }
    else if (StrEqual(key, "CedaBurnTime"))
    {
        minimum = 0;
        maximum = 120;
    }
    else if (
        StrEqual(key, "CedaBurnDMGNormal") ||
        StrEqual(key, "CedaBurnDMGExpert")
    )
    {
        minimum = 0;
        maximum = 100;
    }
    else
    {
        minimum = 0;
        maximum = 1;
    }

    if (value < minimum)
        value = minimum;
    else if (value > maximum)
        value = maximum;
}

bool StrongUncommon_SetIntSetting(
    int client,
    const char[] key,
    int value,
    bool notify
)
{
    if (!StrongUncommon_IsKnownSetting(key))
        return false;

    if (!StrongUncommon_EnsureConfig())
    {
        if (notify)
        {
            CPrintToChat(
                client,
                "{olive}[Strong Uncommon]{default} {red}Gagal create/read Settings.cfg."
            );
        }

        return false;
    }

    StrongUncommon_ClampValue(key, value);

    char valueText[32];
    IntToString(value, valueText, sizeof(valueText));

    if (
        !Everice_WriteFlatSetting(
            KIRIN_STRONG_UNCOMMON_CONFIG,
            key,
            valueText
        )
    )
    {
        if (notify)
        {
            CPrintToChat(
                client,
                "{olive}[Strong Uncommon]{default} {red}Gagal update %s.",
                key
            );
        }

        return false;
    }

    StrongUncommon_Reload(client, false);

    if (notify)
    {
        CPrintToChat(
            client,
            "{olive}[Strong Uncommon]{default} %s = {lightgreen}%d",
            key,
            value
        );
    }

    return true;
}

void StrongUncommon_ToggleSetting(int client, const char[] key)
{
    int current = StrongUncommon_GetIntSetting(
        key,
        StrongUncommon_GetDefaultValue(key)
    );

    StrongUncommon_SetIntSetting(
        client,
        key,
        current >= 1 ? 0 : 1,
        true
    );
}

void StrongUncommon_ResetDefaults(int client)
{
    if (!StrongUncommon_EnsureConfig())
    {
        CPrintToChat(
            client,
            "{olive}[Strong Uncommon]{default} {red}Gagal access Settings.cfg."
        );
        return;
    }

    static const char keys[][] =
    {
        "IncreasedHP",
        "CedaHP",
        "MudManHP",
        "WorkerHP",
        "RiotHP",
        "ClownHP",
        "CedaBurnEnabled",
        "CedaBurnTime",
        "CedaBurnDMGNormal",
        "CedaBurnDMGExpert",
        "ClownSwarmEnabled",
        "ClownSwarmRange",
        "MudManWaterEnabled",
        "WorkerNoShove",
        "NewDeathSounds"
    };

    for (int i = 0; i < sizeof(keys); i++)
    {
        char valueText[32];
        IntToString(
            StrongUncommon_GetDefaultValue(keys[i]),
            valueText,
            sizeof(valueText)
        );

        Everice_WriteFlatSetting(
            KIRIN_STRONG_UNCOMMON_CONFIG,
            keys[i],
            valueText
        );
    }

    StrongUncommon_Reload(client, false);

    CPrintToChat(
        client,
        "{olive}[Strong Uncommon]{default} {lightgreen}Original defaults restored."
    );
}

void StrongUncommon_PrintStatus(int client)
{
    bool internalFound = StrongUncommon_FilePresent();
    bool runtimeReady = StrongUncommon_RuntimeReady();
    bool configReady = FileExists(KIRIN_STRONG_UNCOMMON_CONFIG);

    CPrintToChat(
        client,
        "{olive}[Strong Uncommon]{default} Internal:%s | Runtime:%s | Config:%s",
        internalFound ? "{lightgreen}FOUND" : "{red}MISSING",
        runtimeReady ? "{lightgreen}READY" : "{red}WAITING",
        configReady ? "{lightgreen}READY" : "{yellow}NOT CREATED"
    );

    CPrintToChat(
        client,
        "{olive}[Strong Uncommon]{default} Detector: {blue}%s",
        KIRIN_STRONG_UNCOMMON_SCRIPT
    );
}

void StrongUncommon_ReturnFromValueMenu(int client)
{
    char key[32];
    strcopy(key, sizeof(key), g_sStrongUncommonEditKey[client]);

    if (
        StrEqual(key, "CedaHP") ||
        StrEqual(key, "MudManHP") ||
        StrEqual(key, "WorkerHP") ||
        StrEqual(key, "RiotHP") ||
        StrEqual(key, "ClownHP")
    )
    {
        Menu_StrongUncommonHealth(client);
    }
    else if (
        StrEqual(key, "CedaBurnTime") ||
        StrEqual(key, "CedaBurnDMGNormal") ||
        StrEqual(key, "CedaBurnDMGExpert")
    )
    {
        Menu_StrongUncommonCeda(client);
    }
    else if (StrEqual(key, "ClownSwarmRange"))
    {
        Menu_StrongUncommonClown(client);
    }
    else
    {
        Menu_StrongUncommon(client);
    }
}


void ReturnToLastSubMenu(int client) {
    if (StrEqual(g_sLastSubMenu, "k_cm")) Menu_SubCommonMale(client);
    else if (StrEqual(g_sLastSubMenu, "k_cf")) Menu_SubCommonFemale(client);
    else if (StrEqual(g_sLastSubMenu, "k_uc2")) Menu_SubUncommonL4D2(client);
    else if (StrEqual(g_sLastSubMenu, "k_uc1")) Menu_SubUncommonL4D1(client);
    else if (StrEqual(g_sLastSubMenu, "k_pm")) Menu_SubPopMale(client);
    else if (StrEqual(g_sLastSubMenu, "k_pf")) Menu_SubPopFemale(client);
    else if (StrEqual(g_sLastSubMenu, "k_pop_random")) Menu_Names(client);
    else Menu_Names(client); // Fail-safe balik ke list sub-kategori
}

void KirinSpawn_GetModelSpawnPosition(int client, float vecEnd[3])
{
    float vecAngles[3];
    GetClientEyeAngles(client, vecAngles);

    if (g_iKirinSpawnPlacement[client] == KIRIN_SPAWN_PLACE_FRONT)
    {
        float vecForward[3];
        GetClientAbsOrigin(client, vecEnd);
        GetAngleVectors(vecAngles, vecForward, NULL_VECTOR, NULL_VECTOR);
        vecEnd[0] += vecForward[0] * 160.0;
        vecEnd[1] += vecForward[1] * 160.0;
    }
    else if (g_iKirinSpawnPlacement[client] == KIRIN_SPAWN_PLACE_AROUND)
    {
        GetClientAbsOrigin(client, vecEnd);
    }
    else
    {
        // Original crosshair trace.
        float vecOrigin[3];
        GetClientEyePosition(client, vecOrigin);
        TR_TraceRayFilter(
            vecOrigin,
            vecAngles,
            MASK_SOLID,
            RayType_Infinite,
            TraceEntityFilterPlayer
        );

        if (TR_DidHit())
        {
            TR_GetEndPosition(vecEnd);
        }
        else
        {
            GetClientAbsOrigin(client, vecEnd);
            float vecForward[3];
            GetAngleVectors(vecAngles, vecForward, NULL_VECTOR, NULL_VECTOR);
            vecEnd[0] += vecForward[0] * 100.0;
            vecEnd[1] += vecForward[1] * 100.0;
        }
    }

    float spread = KirinSpawn_GetSpreadValue(client);
    vecEnd[0] += GetRandomFloat(-spread, spread);
    vecEnd[1] += GetRandomFloat(-spread, spread);
    vecEnd[2] += 5.0;
}

void SpawnInfectedByModel(int client, const char[] modelName) {
    int entity = CreateEntityByName("infected");
    if (entity != -1) {
        char modelPath[128];
        Format(modelPath, sizeof(modelPath), "models/infected/%s.mdl", modelName);
        
        if (!IsModelPrecached(modelPath)) PrecacheModel(modelPath);
        
        DispatchSpawn(entity);
        LogBrokenModel(modelName);
        SetEntityModel(entity, modelPath);
        
        // Spawn Settings is layered on top of the original logic.
        // Default = Crosshair + Normal ±80, exactly matching the old behavior.
        float vecEnd[3];
        KirinSpawn_GetModelSpawnPosition(client, vecEnd);

        TeleportEntity(entity, vecEnd, NULL_VECTOR, NULL_VECTOR);
        SetEntProp(entity, Prop_Send, "m_nSequence", 0);
    }
}

void LogBrokenModel(const char[] modelName) {
    char modelPath[128];
    Format(modelPath, sizeof(modelPath), "models/infected/%s.mdl", modelName);
    
    // Check kalau file HANYA BOLEH baca (tak wujud)
    if (!FileExists(modelPath, true)) {
        // Path file log: sourcemod/logs/broken_models.txt
        char logPath[256];
        BuildPath(Path_SM, logPath, sizeof(logPath), "logs/broken_models.txt");
        
        // Buka file dan tulis model yang rosak
        File file = OpenFile(logPath, "a");
        if (file != null) {
            file.WriteLine("Model Rosak/Tidak Ditemui: %s", modelPath);
            delete file;
        }
    }
}


// -----------------------------------------------------------------------------
// v73.68.30.16 - Current Prop Menu model audit registry.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// KIRIN COMMANDS - external chat-command integration handlers
// -----------------------------------------------------------------------------
void KirinCommands_RunSuperTank(int client, const char[] tankId, const char[] submode)
{
    if (!Everice_IsLoaded())
    {
        Everice_PrintIntegrationStatus(client);
        return;
    }

    EvericeTankMode mode = Everice_Common;

    if (StrEqual(submode, "variant", false))
        mode = Everice_Variant;
    else if (StrEqual(submode, "rules", false))
        mode = Everice_Rules;
    else if (StrEqual(submode, "overlord", false))
        mode = Everice_Overlord;
    else if (StrEqual(submode, "custom", false))
        mode = Everice_Custom;
    else if (StrEqual(submode, "hidden", false))
        mode = Everice_Hidden;
    else if (StrEqual(submode, "random", false))
        mode = Everice_NativeRandom;

    if (mode == Everice_Hidden || mode == Everice_NativeRandom)
    {
        Everice_RequestSpawn(client, "", mode);
        return;
    }

    if (mode != Everice_Custom)
    {
        int tankIndex = Everice_FindTankIndex(tankId);
        if (tankIndex < 0)
        {
            CPrintToChat(client, "{olive}[Kirin Commands]{default} Super Tank alias menunjuk ke ID tidak sah: {red}%s", tankId);
            return;
        }

        if (mode == Everice_Overlord && !g_bEvericeOverlordSupported[tankIndex])
        {
            CPrintToChat(client, "{olive}[Kirin Commands]{default} Overlord tidak tersedia untuk {red}%s", tankId);
            return;
        }
    }

    Everice_RequestSpawn(client, tankId, mode);
}

void KirinCommands_RunCrazyJockey(int client, const char[] target)
{
    if (!CrazyJockey_IsLoaded())
    {
        CrazyJockey_PrintIntegrationStatus(client);
        return;
    }

    if (StrEqual(target, "random", false))
    {
        CrazyJockey_SpawnVariant(client, -1);
        return;
    }

    if (StrEqual(target, "original", false))
    {
        CrazyJockey_SpawnOriginal(client);
        return;
    }

    int variantId = StringToInt(target);
    if (variantId < 0 || variantId > 13)
    {
        CPrintToChat(client, "{olive}[Kirin Commands]{default} Crazy Jockey variant tidak sah: {red}%s", target);
        return;
    }

    CrazyJockey_SpawnVariant(client, variantId);
}

void KirinCommands_RunWarp(int client, const char[] warpType, const char[] subject)
{
    char targetCode[64];
    strcopy(targetCode, sizeof(targetCode), subject);

    if (targetCode[0] == '\0')
        strcopy(targetCode, sizeof(targetCode), "all");

    if (StrEqual(warpType, "warp_to_battle", false))
    {
        ExecuteCheatCommand(client, "warp_all_survivors_to_battlefield", "");
        return;
    }

    if (StrEqual(warpType, "warp_to_finale", false))
    {
        ExecuteCheatCommand(client, "warp_all_survivors_to_finale", "");
        return;
    }

    if (StrEqual(warpType, "warp_here", false)
        || StrEqual(warpType, "warp_to_cp", false)
        || StrEqual(warpType, "warp_to_start", false))
    {
        ApplyWarpTarget(client, warpType, targetCode);
        return;
    }

    if (StrEqual(warpType, "infected", false))
    {
        if (StrEqual(targetCode, "witch", false))
        {
            WarpWitchByType(client, false);
            return;
        }

        if (StrEqual(targetCode, "bride", false) || StrEqual(targetCode, "witch_bride", false))
        {
            WarpWitchByType(client, true);
            return;
        }

        int zombieClass = 0;

        if (StrEqual(targetCode, "smoker", false)) zombieClass = 1;
        else if (StrEqual(targetCode, "boomer", false)) zombieClass = 2;
        else if (StrEqual(targetCode, "hunter", false)) zombieClass = 3;
        else if (StrEqual(targetCode, "spitter", false)) zombieClass = 4;
        else if (StrEqual(targetCode, "jockey", false)) zombieClass = 5;
        else if (StrEqual(targetCode, "charger", false)) zombieClass = 6;
        else if (StrEqual(targetCode, "tank", false)) zombieClass = 8;
        else if (!StrEqual(targetCode, "all", false))
        {
            CPrintToChat(client, "{olive}[Kirin Commands]{default} Warp infected target tidak sah: {red}%s", targetCode);
            return;
        }

        WarpInfectedByClass(client, zombieClass);
        return;
    }

    CPrintToChat(client, "{olive}[Kirin Commands]{default} Warp mode tidak sah: {red}%s", warpType);
}


// -----------------------------------------------------------------------------
// KIRIN COMMANDS - Movement / Jump shortcuts
// External aliases from gamedata/kirin_commands/movement/movement.txt can open
// menus OR control the real jump systems directly without ! or / prefixes.
// Jump families kept in sync here: Bhop, Double Jump, Wall Climb and all
// 10 Air Jump modes from Menu_AirJumpList().
// -----------------------------------------------------------------------------
void KirinCommands_SetAirJumpMode(int client, int pickedMode)
{
    if (pickedMode < 1 || pickedMode > 10)
        return;

    int oldMode = g_iAirJumpMode[client];
    if (oldMode == 3 && pickedMode != 3)
        KirinAirJump_RestoreMovementGravity(client);

    g_iAirJumpMode[client] = pickedMode;
    g_bAirJumpEnabled[client] = true;
    g_iAirJumpCount[client] = 0;

    char modeName[40];
    KirinAirJump_GetModeName(pickedMode, modeName, sizeof(modeName));
    CPrintToChat(client, "{olive}[KM]{default} Air Jump Mode: {lightgreen}%s", modeName);
}

void KirinCommands_RunMovementMenu(int client, const char[] target)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;

    if (target[0] == '\0' || StrEqual(target, "main", false) || StrEqual(target, "menu", false))
    {
        Menu_MovementSettings(client);
        return;
    }

    if (StrEqual(target, "speed", false))
    {
        Menu_MovementSpeed(client);
        return;
    }

    if (StrEqual(target, "gravity", false))
    {
        Menu_MovementGravity(client);
        return;
    }

    if (StrEqual(target, "noclip", false))
    {
        Menu_NoclipSettings(client);
        return;
    }

    if (StrEqual(target, "bhopcfg", false))
    {
        Menu_BhopConfig(client);
        return;
    }

    // Direct jump toggles.
    if (StrEqual(target, "bhop_toggle", false))
    {
        g_bBhopEnabled[client] = !g_bBhopEnabled[client];
        CPrintToChat(client, "{olive}[KM]{default} Auto Bhop kini: %s", g_bBhopEnabled[client] ? "{olive}HIDUP" : "{red}MATI");
        return;
    }

    if (StrEqual(target, "djump_toggle", false))
    {
        g_bDJumpEnabled[client] = !g_bDJumpEnabled[client];
        CPrintToChat(client, "{olive}[KM]{default} Double Jump kini: %s", g_bDJumpEnabled[client] ? "{olive}HIDUP" : "{red}MATI");
        return;
    }

    if (StrEqual(target, "wclimb_toggle", false))
    {
        g_bClimbEnabled[client] = !g_bClimbEnabled[client];
        CPrintToChat(client, "{olive}[KM]{default} Wall Climb kini: %s", g_bClimbEnabled[client] ? "{olive}HIDUP" : "{red}MATI");
        return;
    }

    // Air Jump direct command support. External kirin_commands intentionally
    // does not expose a menu/list shortcut: mode aliases select a mode directly.
    // Keep the legacy menu/toggle targets internally for compatibility.
    if (StrEqual(target, "airjump", false))
    {
        Menu_AirJumpList(client);
        return;
    }

    if (StrEqual(target, "airjump_toggle", false))
    {
        if (g_bAirJumpEnabled[client] && g_iAirJumpMode[client] > 0)
        {
            if (g_iAirJumpMode[client] == 3)
                KirinAirJump_RestoreMovementGravity(client);
            g_bAirJumpEnabled[client] = false;
            g_iAirJumpCount[client] = 0;
            CPrintToChat(client, "{olive}[KM]{default} Air Jump kini: {red}OFF");
        }
        else
        {
            if (g_iAirJumpMode[client] <= 0)
                g_iAirJumpMode[client] = 1;
            g_bAirJumpEnabled[client] = true;
            g_iAirJumpCount[client] = 0;

            char modeName[40];
            KirinAirJump_GetModeName(g_iAirJumpMode[client], modeName, sizeof(modeName));
            CPrintToChat(client, "{olive}[KM]{default} Air Jump kini: {lightgreen}ON {default}(%s)", modeName);
        }
        return;
    }

    // ajton: enable the selected mode; if none has ever been selected, use mode 1.
    if (StrEqual(target, "airjump_on", false))
    {
        if (g_iAirJumpMode[client] <= 0)
            g_iAirJumpMode[client] = 1;
        g_bAirJumpEnabled[client] = true;
        g_iAirJumpCount[client] = 0;

        char modeName[40];
        KirinAirJump_GetModeName(g_iAirJumpMode[client], modeName, sizeof(modeName));
        CPrintToChat(client, "{olive}[KM]{default} Air Jump kini: {lightgreen}ON {default}(%s)", modeName);
        return;
    }

    // ajtoff: disable Air Jump but remember the selected mode for ajton.
    if (StrEqual(target, "airjump_off", false))
    {
        if (g_iAirJumpMode[client] == 3)
            KirinAirJump_RestoreMovementGravity(client);
        g_bAirJumpEnabled[client] = false;
        g_iAirJumpCount[client] = 0;
        CPrintToChat(client, "{olive}[KM]{default} Air Jump kini: {red}OFF");
        return;
    }

    // ajr: full reset; clear selected mode and counters as well.
    if (StrEqual(target, "airjump_reset", false))
    {
        KirinAirJump_Reset(client, true);
        return;
    }

    int directAirMode = 0;
    if (StrEqual(target, "airjump_1", false)) directAirMode = 1;
    else if (StrEqual(target, "airjump_2", false)) directAirMode = 2;
    else if (StrEqual(target, "airjump_3", false)) directAirMode = 3;
    else if (StrEqual(target, "airjump_4", false)) directAirMode = 4;
    else if (StrEqual(target, "airjump_5", false)) directAirMode = 5;
    else if (StrEqual(target, "airjump_6", false)) directAirMode = 6;
    else if (StrEqual(target, "airjump_7", false)) directAirMode = 7;
    else if (StrEqual(target, "airjump_8", false)) directAirMode = 8;
    else if (StrEqual(target, "airjump_9", false)) directAirMode = 9;
    else if (StrEqual(target, "airjump_10", false)) directAirMode = 10;

    if (directAirMode > 0)
    {
        KirinCommands_SetAirJumpMode(client, directAirMode);
        return;
    }

    if (StrEqual(target, "phase", false) || StrEqual(target, "wallphase", false))
    {
        Menu_WallPhase(client);
        return;
    }

    CPrintToChat(
        client,
        "{olive}[Kirin Commands]{default} Movement shortcut tidak sah: {red}%s",
        target
    );
}

void KirinCommands_RunCnC(int client, const char[] target)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;

    char bootstrapStatus[64];

    if (!KirinCnC_BootstrapRuntime(bootstrapStatus, sizeof(bootstrapStatus)))
    {
        if (StrEqual(bootstrapStatus, "kirin_cnc_bootstrap_mode_not_ready", false))
        {
            CPrintToChat(
                client,
                "{olive}[Kirin Commands]{default} {red}Mode VScript belum siap. Tunggu sebentar lalu cuba semula."
            );
        }
        else if (StrEqual(bootstrapStatus, "kirin_cnc_bootstrap_core_missing", false))
        {
            CPrintToChat(
                client,
                "{olive}[Kirin Commands]{default} {red}Fail utama CnC tidak dapat dimuatkan daripada VPK."
            );
        }
        else if (StrEqual(bootstrapStatus, "kirin_cnc_bootstrap_bridge_missing", false))
        {
            CPrintToChat(
                client,
                "{olive}[Kirin Commands]{default} {red}Fail launch bridge tiada dalam VPK CnC."
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[Kirin Commands]{default} {red}Bootstrap CnC gagal. Pastikan hanya VPK v1.4 yang aktif."
            );
        }

        LogError("[Kirin CnC] Bootstrap gagal dengan status: %s", bootstrapStatus);
        return;
    }

    if (StrEqual(target, "status", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} CnC runtime {lightgreen}READY{default} | VPK bootstrap v1 | bridge v2."
        );
        return;
    }

    char weapon[32];
    char displayName[32];

    if (StrEqual(target, "Vacuum_imploder", false))
    {
        strcopy(weapon, sizeof(weapon), "Vacuum_imploder");
        strcopy(displayName, sizeof(displayName), "Vacuum Imploder");
    }
    else if (StrEqual(target, "Ion_cannon", false))
    {
        strcopy(weapon, sizeof(weapon), "Ion_cannon");
        strcopy(displayName, sizeof(displayName), "Ion Cannon");
    }
    else if (StrEqual(target, "Scud_storm", false))
    {
        strcopy(weapon, sizeof(weapon), "Scud_storm");
        strcopy(displayName, sizeof(displayName), "Scud Storm");
    }
    else if (StrEqual(target, "Cryoshot", false))
    {
        strcopy(weapon, sizeof(weapon), "Cryoshot");
        strcopy(displayName, sizeof(displayName), "Cryoshot");
    }
    else if (StrEqual(target, "Lightning_storm", false))
    {
        strcopy(weapon, sizeof(weapon), "Lightning_storm");
        strcopy(displayName, sizeof(displayName), "Lightning Storm");
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} Target CnC tidak sah: {red}%s",
            target
        );
        return;
    }

    // Only a whitelisted canonical name is inserted into VScript code. The
    // value from the external config is never executed as raw script text.
    char code[1024];
    Format(
        code,
        sizeof(code),
        "if(!(\"KirinCnCLaunch\" in getroottable()))IncludeScript(\"kirin_cnc_bridge\");if((\"KirinCnCLaunch\" in getroottable())){try{local p=PlayerInstanceFromIndex(%d);local r=::KirinCnCLaunch(p,\"%s\");self.__KeyValueFromString(\"targetname\",\"kirin_cnc_\"+r);}catch(e){self.__KeyValueFromString(\"targetname\",\"kirin_cnc_exception\");}}else{self.__KeyValueFromString(\"targetname\",\"kirin_cnc_no_bridge\");}",
        client,
        weapon
    );

    char result[64];
    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Gagal menghantar trigger CnC ke VScript."
        );
        return;
    }

    if (StrEqual(result, "kirin_cnc_ok", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} Melancarkan {lightgreen}%s{default} pada crosshair.",
            displayName
        );
        return;
    }

    if (StrContains(result, "kirin_cnc_cooldown_", false) == 0)
    {
        char secondsText[16];
        strcopy(secondsText, sizeof(secondsText), result);
        ReplaceString(secondsText, sizeof(secondsText), "kirin_cnc_cooldown_", "", false);

        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} Pelancar masih cooldown: {lightgreen}%d saat{default}.",
            StringToInt(secondsText)
        );
        return;
    }

    if (StrEqual(result, "kirin_cnc_disabled", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}%s sedang dimatikan dalam config CnC.",
            displayName
        );
    }
    else if (StrEqual(result, "kirin_cnc_host_only", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}CnC ditetapkan kepada Host Only."
        );
    }
    else if (StrEqual(result, "kirin_cnc_no_target", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Tiada permukaan pada arah crosshair."
        );
    }
    else if (StrEqual(result, "kirin_cnc_no_bridge", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Kirin CnC launch bridge belum tersedia dalam VPK."
        );
    }
    else if (
        StrEqual(result, "kirin_cnc_not_ready", false) ||
        StrEqual(result, "kirin_cnc_not_ready_settings", false)
    )
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Tetapan CnC belum dimuatkan. Guna VPK v1.4 dan tukar map sekali."
        );
    }
    else if (StrEqual(result, "kirin_cnc_not_ready_target", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Fungsi sasaran crosshair CnC belum dimuatkan."
        );
    }
    else if (StrEqual(result, "kirin_cnc_not_ready_launch", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Fungsi %s belum dimuatkan oleh addon CnC.",
            displayName
        );
    }
    else if (StrEqual(result, "kirin_cnc_invalid_player", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Pelancar hanya boleh digunakan oleh human player yang masih hidup."
        );
    }
    else if (StrEqual(result, "kirin_cnc_invalid_weapon", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}ID senjata CnC tidak dikenali oleh bridge."
        );
    }
    else if (StrEqual(result, "kirin_cnc_exception", false))
    {
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Fungsi asal CnC menghasilkan ralat VScript. Semak console game."
        );
    }
    else
    {
        LogError("[Kirin CnC] Status VScript tidak dikenali: %s", result);
        CPrintToChat(
            client,
            "{olive}[Kirin Commands]{default} {red}Trigger CnC gagal. Status: %s",
            result
        );
    }
}

bool KirinCnC_BootstrapRuntime(char[] output, int maxlen)
{
    static const char code[] =
        "try{IncludeScript(\"kirin_cnc_bootstrap\");if((\"KirinCnCBootstrapStatus\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_cnc_bootstrap_\"+::KirinCnCBootstrapStatus);else self.__KeyValueFromString(\"targetname\",\"kirin_cnc_bootstrap_no_status\");}catch(e){self.__KeyValueFromString(\"targetname\",\"kirin_cnc_bootstrap_exception\");}";

    if (!RSCP_QueryScript(0, code, output, maxlen))
    {
        strcopy(output, maxlen, "kirin_cnc_bootstrap_query_failed");
        return false;
    }

    return StrEqual(output, "kirin_cnc_bootstrap_ready", false);
}

public Action Timer_KirinCnCBootstrap(Handle timer)
{
    char result[64];
    KirinCnC_BootstrapRuntime(result, sizeof(result));
    return Plugin_Stop;
}

public void KirinCommands_LoadMovementConfig()
{
    if (g_kvMovement != null)
    {
        delete g_kvMovement;
        g_kvMovement = null;
    }

    char movementPath[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, movementPath, sizeof(movementPath), KIRIN_MOVEMENT_COMMANDS_FILE);

    g_kvMovement = new KeyValues("MovementConfig");
    if (!FileExists(movementPath) || !g_kvMovement.ImportFromFile(movementPath))
    {
        delete g_kvMovement;
        g_kvMovement = null;
        return;
    }

    g_kvMovement.Rewind();
}

public bool KirinCommands_TryMovementAlias(int client, const char[] chatText)
{
    if (g_kvMovement == null)
        return false;

    char alias[64];
    strcopy(alias, sizeof(alias), chatText);
    TrimString(alias);

    // Direct movement shortcuts are one-token commands only.
    if (alias[0] == '\0' || StrContains(alias, " ") != -1)
        return false;

    g_kvMovement.Rewind();
    if (!g_kvMovement.JumpToKey(alias, false))
    {
        g_kvMovement.Rewind();
        return false;
    }

    char target[64];
    g_kvMovement.GetString("target", target, sizeof(target), "");
    g_kvMovement.Rewind();

    // Consume a recognised movement alias even if its target is malformed.
    // This is intentional: never let it continue into infected/z_spawn logic.
    if (target[0] == '\0')
    {
        CPrintToChat(client, "{olive}[Kirin Commands]{default} Movement alias {red}%s{default} tiada target.", alias);
        return true;
    }

    KirinCommands_RunMovementMenu(client, target);
    return true;
}

public void LoadAllInfectedConfigs()
{
    if (g_kvInfected != null)
    {
        delete g_kvInfected;
        g_kvInfected = null;
    }

    g_kvInfected = new KeyValues("InfectedConfig");

    // Load Movement into its own slot first. This file is excluded from the
    // generic recursive InfectedConfig loader below.
    KirinCommands_LoadMovementConfig();

    char legacyPath[PLATFORM_MAX_PATH];
    char commandPath[PLATFORM_MAX_PATH];

    BuildPath(Path_SM, legacyPath, sizeof(legacyPath), KIRIN_COMMANDS_LEGACY_ROOT);
    BuildPath(Path_SM, commandPath, sizeof(commandPath), KIRIN_COMMANDS_ROOT);

    // Load legacy first. New kirin_commands aliases are loaded second and win
    // when the same section/alias exists in both locations.
    if (DirExists(legacyPath))
        KirinCommands_LoadFolderRecursive(legacyPath);

    if (DirExists(commandPath))
        KirinCommands_LoadFolderRecursive(commandPath);

    g_kvInfected.Rewind();
}

void KirinCommands_LoadFolderRecursive(const char[] folderPath)
{
    DirectoryListing dir = OpenDirectory(folderPath);
    if (dir == null)
        return;

    char name[128];
    char fullPath[PLATFORM_MAX_PATH];
    FileType type;

    while (dir.GetNext(name, sizeof(name), type))
    {
        if (StrEqual(name, ".") || StrEqual(name, ".."))
            continue;

        Format(fullPath, sizeof(fullPath), "%s/%s", folderPath, name);

        if (type == FileType_Directory)
        {
            KirinCommands_LoadFolderRecursive(fullPath);
            continue;
        }

        if (type != FileType_File || StrContains(name, ".txt", false) == -1)
            continue;

        KirinCommands_LoadConfigFile(fullPath);
    }

    delete dir;
}

void KirinCommands_LoadConfigFile(const char[] filePath)
{
    // Movement has a dedicated slot. Do not merge it into g_kvInfected,
    // otherwise a movement alias could fall through to the zombie spawner.
    if (StrContains(filePath, "kirin_commands/movement/movement.txt", false) != -1 ||
        StrContains(filePath, "kirin_commands\\movement\\movement.txt", false) != -1)
    {
        return;
    }

    KeyValues kvTemp = new KeyValues("InfectedConfig");

    if (!kvTemp.ImportFromFile(filePath))
    {
        delete kvTemp;
        return;
    }

    if (!kvTemp.GotoFirstSubKey())
    {
        delete kvTemp;
        return;
    }

    do
    {
        char sectionName[64];
        char target[128];
        char mode[32];
        char actionName[32];
        char team[32];
        char submode[32];
        char subject[64];

        kvTemp.GetSectionName(sectionName, sizeof(sectionName));
        kvTemp.GetString("target", target, sizeof(target), "");
        kvTemp.GetString("mode", mode, sizeof(mode), "single");
        kvTemp.GetString("action", actionName, sizeof(actionName), "");
        kvTemp.GetString("team", team, sizeof(team), "");
        kvTemp.GetString("submode", submode, sizeof(submode), "");
        kvTemp.GetString("subject", subject, sizeof(subject), "");

        int isModel = kvTemp.GetNum("is_model", 0);
        int isMelee = kvTemp.GetNum("is_melee", 0);

        g_kvInfected.Rewind();
        g_kvInfected.JumpToKey(sectionName, true);

        // Always write every supported field so a newer file cleanly overrides
        // a legacy alias instead of inheriting stale metadata from it.
        g_kvInfected.SetString("target", target);
        g_kvInfected.SetString("mode", mode);
        g_kvInfected.SetString("action", actionName);
        g_kvInfected.SetString("team", team);
        g_kvInfected.SetString("submode", submode);
        g_kvInfected.SetString("subject", subject);
        g_kvInfected.SetNum("is_model", isModel);
        g_kvInfected.SetNum("is_melee", isMelee);

    } while (kvTemp.GotoNextKey());

    delete kvTemp;
}

public bool IsValidInfected(const char[] name) {
    if (g_kvInfected == null) return false;
    
    g_kvInfected.Rewind();
    return g_kvInfected.JumpToKey(name, false);
}


// -----------------------------------------------------------------------------
// 03B. EVERICE SUPER TANK CONFIG / INFO LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// 03B. EVERICE SUPER TANKS [SCRIPT] v8.0 BRIDGE LOGIC
// -----------------------------------------------------------------------------

void Everice_GetModeName(
    EvericeTankMode mode,
    char[] output,
    int maxlen
)
{
    switch (mode)
    {
        case Everice_Common:
            strcopy(output, maxlen, "Common");

        case Everice_Variant:
            strcopy(output, maxlen, "Variant");

        case Everice_Rules:
            strcopy(output, maxlen, "Everice Rules");

        case Everice_Overlord:
            strcopy(output, maxlen, "Overlord");

        case Everice_Custom:
            strcopy(output, maxlen, "Custom");

        case Everice_Hidden:
            strcopy(output, maxlen, "Hidden");

        case Everice_NativeRandom:
            strcopy(output, maxlen, "Native Random");

        case Everice_Original:
            strcopy(output, maxlen, "Original Tank");

        default:
            strcopy(output, maxlen, "Unknown");
    }
}

bool Everice_RunScriptCode(int activator, const char[] code)
{
    int script = CreateEntityByName("logic_script");

    if (script == -1)
        return KirinVpkGuard_Runtime(KirinVpkGuard_EvericeSuperTanks, false);

    DispatchSpawn(script);
    ActivateEntity(script);

    SetVariantString(code);

    int caller = -1;

    if (
        activator > 0 &&
        activator <= MaxClients &&
        IsClientInGame(activator)
    )
    {
        caller = activator;
    }

    bool accepted = AcceptEntityInput(
        script,
        "RunScriptCode",
        caller,
        caller
    );

    AcceptEntityInput(script, "Kill");
    return accepted;
}

bool Everice_RunScriptCodeChecked(int activator, const char[] code)
{
    int script = CreateEntityByName("logic_script");

    if (script == -1)
        return false;

    DispatchKeyValue(script, "targetname", "kirin_everice_exec");
    DispatchSpawn(script);
    ActivateEntity(script);

    SetVariantString(code);

    int caller = -1;
    if (activator > 0 && activator <= MaxClients && IsClientInGame(activator))
        caller = activator;

    bool accepted = AcceptEntityInput(script, "RunScriptCode", caller, caller);

    char name[64];
    name[0] = '\0';
    if (HasEntProp(script, Prop_Data, "m_iName"))
        GetEntPropString(script, Prop_Data, "m_iName", name, sizeof(name));

    AcceptEntityInput(script, "Kill");

    return accepted && StrEqual(name, "kirin_everice_ok", false);
}

bool Everice_ModeAllowsBootstrap()
{
    // v0.36: SuperTank is intentionally available in every game mode.
    // Do not reject custom/community/mutation names through mp_gamemode filtering.
    return true;
}

bool Everice_ProbeRuntime()
{
    int script = CreateEntityByName("logic_script");
    if (script == -1)
        return false;

    DispatchKeyValue(script, "targetname", "kirin_everice_probe");
    DispatchSpawn(script);
    ActivateEntity(script);

    // Keep this probe deliberately short. Long RunScriptCode strings may be
    // truncated by the engine input buffer on some servers.
    SetVariantString(
        "if((\"KirinSuperTankBridgeVersion\" in getroottable())&&(KirinSuperTankBridgeVersion>=17)&&(\"KirinST17_CustomExpansionReady\" in getroottable())&&KirinST17_CustomExpansionReady()&&(\"KirinST3_RuntimeReady\" in getroottable())&&KirinST3_RuntimeReady())self.__KeyValueFromString(\"targetname\",\"kirin_everice_ready\");"
    );
    AcceptEntityInput(script, "RunScriptCode");

    char name[64];
    name[0] = '\0';
    if (HasEntProp(script, Prop_Data, "m_iName"))
        GetEntPropString(script, Prop_Data, "m_iName", name, sizeof(name));

    AcceptEntityInput(script, "Kill");
    return StrEqual(name, "kirin_everice_ready", false);
}

bool Everice_BootstrapRuntime(char[] output, int maxlen)
{
    Everice_EnsureEmsDirectories();

    // Same one-file bootstrap/status contract used by the working CnC bridge.
    // The unique bootstrap script owns all includes, config generation and the
    // final status so the menu never guesses from a half-loaded runtime.
    static const char code[] =
        "try{IncludeScript(\"kirin_supertank_bootstrap\",getroottable());if((\"KirinSuperTankBootstrapStatus\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_st_bootstrap_\"+::KirinSuperTankBootstrapStatus);else self.__KeyValueFromString(\"targetname\",\"kirin_st_bootstrap_no_status\");}catch(e){self.__KeyValueFromString(\"targetname\",\"kirin_st_bootstrap_exception\");}";

    if (!RSCP_QueryScript(0, code, output, maxlen))
    {
        strcopy(output, maxlen, "kirin_st_bootstrap_query_failed");
        return false;
    }

    return StrEqual(output, "kirin_st_bootstrap_ready", false);
}

bool Everice_IsLoaded()
{
    // PASSIVE PROBE ONLY. Never IncludeScript from menu/status redraws.
    // This avoids re-entering Everice scripts while a map is establishing its VScript scope.
    if (KirinVpkGuard_Runtime(KirinVpkGuard_EvericeSuperTanks, false))
        return true;

    bool ready = Everice_ProbeRuntime();
    return KirinVpkGuard_Runtime(KirinVpkGuard_EvericeSuperTanks, ready);
}

bool Everice_ForceReconnect()
{
    if (Everice_ProbeRuntime())
        return KirinVpkGuard_Runtime(KirinVpkGuard_EvericeSuperTanks, true);

    if (!Everice_ModeAllowsBootstrap())
        return false;

    char result[64];
    bool ready = Everice_BootstrapRuntime(result, sizeof(result));
    g_bEvericeIntegrationChecked = ready;
    return KirinVpkGuard_Runtime(KirinVpkGuard_EvericeSuperTanks, ready);
}

bool Everice_CheckIntegration(int client)
{
    char status[64];
    bool ready = Everice_BootstrapRuntime(status, sizeof(status));
    g_bEvericeIntegrationChecked = ready;

    if (ready)
    {
        KirinVpkGuard_Runtime(KirinVpkGuard_EvericeSuperTanks, true);
        CPrintToChat(
            client,
            "{olive}[Everice]{default} Integration: {lightgreen}READY"
        );
        CPrintToChat(
            client,
            "{olive}[Everice]{default} Bridge v17 READY. 20 Custom Tank Workshop Powers loaded."
        );
        return true;
    }

    if (StrEqual(status, "kirin_st_bootstrap_core_missing", false))
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Core SuperTank tidak dapat dimuatkan daripada VPK."
        );
    }
    else if (StrEqual(status, "kirin_st_bootstrap_events_missing", false))
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}spgameevents SuperTank tidak dapat dimuatkan."
        );
    }
    else if (StrEqual(status, "kirin_st_bootstrap_bridge_missing", false))
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Bridge Kirin SuperTank tidak dijumpai dalam VPK."
        );
    }
    else if (StrEqual(status, "kirin_st_bootstrap_expansion_missing", false))
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Custom expansion file belum dimuatkan. Semak custom_tank_6.txt."
        );
    }
    else if (StrEqual(status, "kirin_st_bootstrap_config_not_ready", false))
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Config EMS belum siap. Semak izin tulis folder left4dead2/ems."
        );
    }
    else if (StrEqual(status, "kirin_st_bootstrap_query_failed", false))
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Mode VScript belum siap. Tunggu sebentar dan tekan Check Integration lagi."
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Bootstrap gagal: %s",
            status
        );
    }

    LogError("[Everice SuperTank] Bootstrap gagal dengan status: %s", status);
    return false;
}


void Everice_PrintIntegrationStatus(int client)
{
    if (Everice_IsLoaded())
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} Super Tanks[Script] v7.1: {lightgreen}READY"
        );

        CPrintToChat(
            client,
            "{olive}[Everice]{default} Bridge v17: v16 stable + 20 Custom Tank; Hidden Authority/Arcana/Everice asal kekal."
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Everice VScript belum dikesan."
        );

        CPrintToChat(
            client,
            "{olive}[Everice]{default} Buka menu Super Tanks lalu tekan Check Integration."
        );
    }
}

void Everice_MarkExistingTanks()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        g_bEvericeTankBefore[i] = false;

        if (
            !IsClientInGame(i) ||
            !IsPlayerAlive(i) ||
            GetClientTeam(i) != 3
        )
        {
            continue;
        }

        if (
            HasEntProp(i, Prop_Send, "m_zombieClass") &&
            GetEntProp(i, Prop_Send, "m_zombieClass") == 8
        )
        {
            g_bEvericeTankBefore[i] = true;
        }
    }
}

int Everice_FindNewTank()
{
    int best = -1;
    float bestDistance = 9999999.0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (
            !IsClientInGame(i) ||
            !IsPlayerAlive(i) ||
            GetClientTeam(i) != 3 ||
            g_bEvericeTankBefore[i]
        )
        {
            continue;
        }

        if (
            !HasEntProp(i, Prop_Send, "m_zombieClass") ||
            GetEntProp(i, Prop_Send, "m_zombieClass") != 8
        )
        {
            continue;
        }

        float pos[3];
        GetClientAbsOrigin(i, pos);

        float distance = GetVectorDistance(
            pos,
            g_vEvericeSpawnPos
        );

        if (distance < bestDistance)
        {
            bestDistance = distance;
            best = i;
        }
    }

    return best;
}

bool Everice_PauseAutomaticPower(int client)
{
    return Everice_RunScriptCodeChecked(
        client,
        "if((\"TankSettingOption\" in getroottable())){if(\"KirinEvericeOldDisable\" in getroottable())KirinEvericeOldDisable=TankSettingOption.Disable_All_Powers;else ::KirinEvericeOldDisable<-TankSettingOption.Disable_All_Powers;TankSettingOption.Disable_All_Powers=1;self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");}"
    );
}

void Everice_RestoreAutomaticPower(int client)
{
    char code[384];

    strcopy(
        code,
        sizeof(code),
        "if((\"TankSettingOption\" in getroottable())&&(\"KirinEvericeOldDisable\" in getroottable()))TankSettingOption.Disable_All_Powers=KirinEvericeOldDisable;"
    );

    Everice_RunScriptCode(client, code);
}

bool Everice_ApplyBaseTank(
    int activator,
    int tankClient,
    const char[] tankId,
    EvericeTankMode mode
)
{
    if (tankClient <= 0 || tankClient > MaxClients || !IsClientInGame(tankClient))
        return false;

    if (!Everice_IsSafeCustomTankId(tankId))
        return false;

    int bridgeMode = 2;
    if (mode == Everice_Common)
        bridgeMode = 0;
    else if (mode == Everice_Variant)
        bridgeMode = 1;

    char code[384];
    Format(
        code, sizeof(code),
        "if((\"KirinST3_ApplyBase\" in getroottable())){local e=EntIndexToHScript(%d);if(KirinST3_ApplyBase(e,\"%s\",%d))self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");}",
        tankClient, tankId, bridgeMode
    );

    return Everice_RunScriptCodeChecked(activator, code);
}

bool Everice_ApplyOverlord(
    int activator,
    int tankClient,
    const char[] tankId
)
{
    if (!Everice_IsSafeCustomTankId(tankId))
        return false;

    char code[320];
    Format(
        code, sizeof(code),
        "if((\"KirinST3_ApplyOverlord\" in getroottable())){local e=EntIndexToHScript(%d);if(KirinST3_ApplyOverlord(e,\"%s\"))self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");}",
        tankClient, tankId
    );

    return Everice_RunScriptCodeChecked(activator, code);
}

bool Everice_IsSafeCustomTankId(const char[] tankId)
{
    if (tankId[0] == '\0')
        return false;

    for (int i = 0; tankId[i] != '\0'; i++)
    {
        char c = tankId[i];

        bool safe =
            (c >= 'a' && c <= 'z') ||
            (c >= 'A' && c <= 'Z') ||
            (c >= '0' && c <= '9') ||
            c == '_';

        if (!safe)
            return false;
    }

    return true;
}

bool Everice_ApplyCustomTank(
    int activator,
    int tankClient,
    const char[] tankId
)
{
    if (!Everice_IsSafeCustomTankId(tankId))
        return false;

    char code[384];
    Format(
        code, sizeof(code),
        "if((\"KirinST3_ApplyCustom\" in getroottable())){local e=EntIndexToHScript(%d);if(KirinST3_ApplyCustom(e,\"%s\"))self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");}",
        tankClient, tankId
    );

    return Everice_RunScriptCodeChecked(activator, code);
}

bool Everice_ApplyHidden(int activator, int tankClient, const char[] hiddenType)
{
    int hiddenId = 0;

    if (StrEqual(hiddenType, "authority", false))
        hiddenId = 1;
    else if (StrEqual(hiddenType, "arcana", false))
        hiddenId = 2;
    else if (StrEqual(hiddenType, "everice", false))
        hiddenId = 3;

    char code[320];

    if (hiddenId > 0)
    {
        Format(
            code, sizeof(code),
            "if((\"KirinST3_ApplyHiddenType\" in getroottable())){local e=EntIndexToHScript(%d);if(KirinST3_ApplyHiddenType(e,%d))self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");}",
            tankClient, hiddenId
        );
    }
    else
    {
        Format(
            code, sizeof(code),
            "if((\"KirinST3_ApplyHidden\" in getroottable())){local e=EntIndexToHScript(%d);if(KirinST3_ApplyHidden(e))self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");}",
            tankClient
        );
    }

    return Everice_RunScriptCodeChecked(activator, code);
}

bool Everice_ApplyNativeRandom(int activator, int tankClient)
{
    char code[256];
    Format(
        code, sizeof(code),
        "if((\"KirinST3_ApplyRandom\" in getroottable())){local e=EntIndexToHScript(%d);if(KirinST3_ApplyRandom(e))self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");}",
        tankClient
    );
    return Everice_RunScriptCodeChecked(activator, code);
}

bool Everice_GetRandomOverlordTankId(char[] output, int maxlen)
{
    output[0] = '\0';
    int seen = 0;

    for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
    {
        if (!g_bEvericeOverlordSupported[i])
            continue;

        seen++;
        if (GetRandomInt(1, seen) == 1)
            strcopy(output, maxlen, g_sEvericeTankIds[i]);
    }

    return output[0] != '\0';
}

bool Everice_GetRandomCustomTankId(char[] output, int maxlen)
{
    output[0] = '\0';

    int fileCount = Everice_GetGeneralInt("Number_Custom_Tank_File", 6);
    if (fileCount < 6)
        fileCount = 6;
    else if (fileCount > 20)
        fileCount = 20;

    int seen = 0;

    for (int fileIndex = 1; fileIndex <= fileCount; fileIndex++)
    {
        char path[PLATFORM_MAX_PATH];
        Everice_GetCustomConfigPath(fileIndex, path, sizeof(path));

        File file = OpenFile(path, "r");
        if (file == null)
            continue;

        char line[512];
        char section[64];
        section[0] = '\0';

        while (ReadFileLine(file, line, sizeof(line)))
        {
            ReplaceString(line, sizeof(line), "\r", "");
            ReplaceString(line, sizeof(line), "\n", "");
            TrimString(line);

            if (line[0] == '\0' || line[0] == '#')
                continue;

            int pos = StrContains(line, " = {", false);
            if (pos != -1)
            {
                strcopy(section, sizeof(section), line);
                section[pos] = '\0';
                TrimString(section);
                continue;
            }

            if (section[0] != '\0' && StrEqual(line, "}", false))
            {
                if (Everice_IsSafeCustomTankId(section))
                {
                    seen++;
                    if (GetRandomInt(1, seen) == 1)
                        strcopy(output, maxlen, section);
                }

                section[0] = '\0';
            }
        }

        delete file;
    }

    return output[0] != '\0';
}

void Everice_RequestRandomTank(int client, int pool)
{
    char tankId[64];
    tankId[0] = '\0';

    // pool: 0 Common, 1 Variant, 2 Overlord, 3 Custom, 4 Any.
    // "Any" intentionally excludes Custom Tanks. Custom has its own random
    // action inside the Custom Tank menu so both pools stay completely separate.
    if (pool == 4)
    {
        // Uniform across the 77 built-in manual abilities:
        // 31 Common + 31 Variant + 15 Overlord. Custom is never included.
        int roll = GetRandomInt(1, 77);
        if (roll <= 31)
            pool = 0;
        else if (roll <= 62)
            pool = 1;
        else
            pool = 2;
    }

    if (pool == 0)
    {
        int index = GetRandomInt(0, sizeof(g_sEvericeTankIds) - 1);
        strcopy(tankId, sizeof(tankId), g_sEvericeTankIds[index]);
        Everice_RequestSpawn(client, tankId, Everice_Common);
        return;
    }

    if (pool == 1)
    {
        int index = GetRandomInt(0, sizeof(g_sEvericeTankIds) - 1);
        strcopy(tankId, sizeof(tankId), g_sEvericeTankIds[index]);
        Everice_RequestSpawn(client, tankId, Everice_Variant);
        return;
    }

    if (pool == 2)
    {
        if (!Everice_GetRandomOverlordTankId(tankId, sizeof(tankId)))
        {
            CPrintToChat(client, "{olive}[Everice]{default} {red}Tiada Overlord yang tersedia.");
            return;
        }

        Everice_RequestSpawn(client, tankId, Everice_Overlord);
        return;
    }

    if (pool == 3)
    {
        if (tankId[0] == '\0' && !Everice_GetRandomCustomTankId(tankId, sizeof(tankId)))
        {
            CPrintToChat(client, "{olive}[Everice]{default} {red}Tiada Custom Tank ditemui.");
            return;
        }

        Everice_RequestSpawn(client, tankId, Everice_Custom);
    }
}

void Everice_RequestSpawn(
    int client,
    const char[] tankId,
    EvericeTankMode mode
)
{
    if (
        client <= 0 ||
        client > MaxClients ||
        !IsClientInGame(client) ||
        !IsPlayerAlive(client)
    )
    {
        return;
    }

    if (g_bEvericeSpawnBusy)
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Tunggu Super Tank sebelumnya selesai spawn."
        );
        return;
    }

    if (!Everice_IsLoaded() && !Everice_ForceReconnect())
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Everice Super Tanks[Script] belum ready / bridge v17 tidak aktif."
        );
        return;
    }

    Everice_MarkExistingTanks();

    g_bEvericeSpawnBusy = true;
    g_iEvericeRequesterUserId = GetClientUserId(client);
    g_iEvericeSpawnChecks = 0;
    g_iEvericePendingMode = mode;

    strcopy(
        g_sEvericePendingTank,
        sizeof(g_sEvericePendingTank),
        tankId
    );

    GetCollisionPoint(client, g_vEvericeSpawnPos);

    if (!Everice_PauseAutomaticPower(client))
    {
        g_bEvericeSpawnBusy = false;

        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Gagal pause auto-power Everice."
        );
        return;
    }

    ExecuteCheatCommand(client, "z_spawn_old", "tank");

    CreateTimer(
        0.25,
        Timer_EvericeFinishSpawn,
        0,
        TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE
    );
}

public Action Timer_EvericeFinishSpawn(Handle timer, any data)
{
    if (!g_bEvericeSpawnBusy)
        return Plugin_Stop;

    g_iEvericeSpawnChecks++;

    int tank = Everice_FindNewTank();

    if (tank == -1)
    {
        if (g_iEvericeSpawnChecks < 12)
            return Plugin_Continue;

        int requester = GetClientOfUserId(g_iEvericeRequesterUserId);

        Everice_RestoreAutomaticPower(requester);

        if (
            requester > 0 &&
            requester <= MaxClients &&
            IsClientInGame(requester)
        )
        {
            CPrintToChat(
                requester,
                "{olive}[Everice]{default} {red}Tank baru tidak ditemui selepas spawn."
            );
        }

        g_bEvericeSpawnBusy = false;
        g_iEvericeRequesterUserId = 0;
        g_sEvericePendingTank[0] = '\0';

        return Plugin_Stop;
    }

    int requester = GetClientOfUserId(g_iEvericeRequesterUserId);

    bool applied = false;

    // Original/vanilla Tank intentionally receives no Everice ability.
    // Auto-power was already paused before z_spawn_old, so the VScript
    // player_spawn hook exits before assigning a SuperTank class.
    if (g_iEvericePendingMode == Everice_Original)
    {
        applied = true;
    }
    else if (
        g_iEvericePendingMode == Everice_Common ||
        g_iEvericePendingMode == Everice_Variant ||
        g_iEvericePendingMode == Everice_Rules
    )
    {
        applied = Everice_ApplyBaseTank(
            requester,
            tank,
            g_sEvericePendingTank,
            g_iEvericePendingMode
        );
    }
    else if (g_iEvericePendingMode == Everice_Overlord)
    {
        applied = Everice_ApplyOverlord(
            requester,
            tank,
            g_sEvericePendingTank
        );
    }
    else if (g_iEvericePendingMode == Everice_Custom)
    {
        applied = Everice_ApplyCustomTank(
            requester,
            tank,
            g_sEvericePendingTank
        );
    }
    else if (g_iEvericePendingMode == Everice_Hidden)
    {
        applied = Everice_ApplyHidden(requester, tank, g_sEvericePendingTank);
    }
    else if (g_iEvericePendingMode == Everice_NativeRandom)
    {
        applied = Everice_ApplyNativeRandom(requester, tank);
    }

    Everice_RestoreAutomaticPower(requester);

    if (
        requester > 0 &&
        requester <= MaxClients &&
        IsClientInGame(requester)
    )
    {
        char modeName[32];

        Everice_GetModeName(
            g_iEvericePendingMode,
            modeName,
            sizeof(modeName)
        );

        if (applied)
        {
            if (g_sEvericePendingTank[0] != '\0')
            {
                CPrintToChat(
                    requester,
                    "{olive}[Everice]{default} %s: {lightgreen}%s",
                    modeName,
                    g_sEvericePendingTank
                );
            }
            else
            {
                CPrintToChat(
                    requester,
                    "{olive}[Everice]{default} Spawned: {lightgreen}%s",
                    modeName
                );
            }
        }
        else
        {
            CPrintToChat(
                requester,
                "{olive}[Everice]{default} {red}VScript apply gagal."
            );
        }
    }

    g_bEvericeSpawnBusy = false;
    g_iEvericeRequesterUserId = 0;
    g_iEvericeSpawnChecks = 0;
    g_sEvericePendingTank[0] = '\0';

    return Plugin_Stop;
}


// -----------------------------------------------------------------------------
// 03D. KIRIN CRASH WORLD EVENTS - CONFIG + VSLU BRIDGE
// -----------------------------------------------------------------------------

void KirinCrash_EnsureConfigFiles()
{
    if (!DirExists(KIRIN_CRASH_DIR))
        CreateDirectory(KIRIN_CRASH_DIR, 511);

    if (!FileExists(KIRIN_CRASH_CONTROL_CONFIG))
    {
        File file = OpenFile(KIRIN_CRASH_CONTROL_CONFIG, "w");
        if (file != null)
        {
            WriteFileLine(file, "{");
            WriteFileLine(file, "\tAutoEvents = true");
            WriteFileLine(file, "\tCommands = true");
            WriteFileLine(file, "}");
            delete file;
        }
    }

    if (!FileExists(KIRIN_CRASH_BRIDGE_CONFIG))
    {
        File file = OpenFile(KIRIN_CRASH_BRIDGE_CONFIG, "w");
        if (file != null)
        {
            WriteFileLine(file, "{");
            WriteFileLine(file, "\tAllow = true");
            WriteFileLine(file, "\tChance = 90");
            WriteFileLine(file, "\tClearTime = 0.000000");
            WriteFileLine(file, "\tAllowDamage = true");
            WriteFileLine(file, "\tLimit = 10");
            WriteFileLine(file, "\tHordeDelay = 10.500000");
            WriteFileLine(file, "}");
            delete file;
        }
    }

    if (!FileExists(KIRIN_CRASH_PLANE_CONFIG))
    {
        File file = OpenFile(KIRIN_CRASH_PLANE_CONFIG, "w");
        if (file != null)
        {
            WriteFileLine(file, "{");
            WriteFileLine(file, "\tAllow = true");
            WriteFileLine(file, "\tChance = 90");
            WriteFileLine(file, "\tClearTime = 0.000000");
            WriteFileLine(file, "\tDamageAmount = 20.000000");
            WriteFileLine(file, "\tLimit = 5");
            WriteFileLine(file, "\tHordeDelay = 24.000000");
            WriteFileLine(file, "}");
            delete file;
        }
    }

    if (!FileExists(KIRIN_CRASH_GAS_CONFIG))
    {
        File file = OpenFile(KIRIN_CRASH_GAS_CONFIG, "w");
        if (file != null)
        {
            WriteFileLine(file, "{");
            WriteFileLine(file, "\tAllow = true");
            WriteFileLine(file, "\tChance = 90");
            WriteFileLine(file, "\tClearTime = 0.000000");
            WriteFileLine(file, "\tAllowDamage = true");
            WriteFileLine(file, "\tLimit = 10");
            WriteFileLine(file, "\tHordeDelay = 2.000000");
            WriteFileLine(file, "}");
            delete file;
        }
    }
}

void KirinCrash_GetEventName(
    KirinCrashEventType eventType,
    char[] output,
    int maxlen
)
{
    switch (eventType)
    {
        case KirinCrash_Bridge:
            strcopy(output, maxlen, "Bridge Destruction");
        case KirinCrash_Plane:
            strcopy(output, maxlen, "Plane Crash");
        case KirinCrash_Gas:
            strcopy(output, maxlen, "Gas Station Explosion");
        default:
            strcopy(output, maxlen, "Unknown Event");
    }
}

void KirinCrash_GetConfigPath(
    KirinCrashEventType eventType,
    char[] output,
    int maxlen
)
{
    switch (eventType)
    {
        case KirinCrash_Bridge:
            strcopy(output, maxlen, KIRIN_CRASH_BRIDGE_CONFIG);
        case KirinCrash_Plane:
            strcopy(output, maxlen, KIRIN_CRASH_PLANE_CONFIG);
        case KirinCrash_Gas:
            strcopy(output, maxlen, KIRIN_CRASH_GAS_CONFIG);
        default:
            output[0] = '\0';
    }
}

bool KirinCrash_ParseBoolValue(const char[] value, bool defaultValue)
{
    if (StrEqual(value, "true", false) || StrEqual(value, "1", false) || StrEqual(value, "on", false))
        return true;

    if (StrEqual(value, "false", false) || StrEqual(value, "0", false) || StrEqual(value, "off", false))
        return false;

    return defaultValue;
}

bool KirinCrash_GetBool(
    const char[] path,
    const char[] key,
    bool defaultValue
)
{
    char value[64];

    if (!Everice_ReadFlatSetting(path, key, value, sizeof(value)))
        return defaultValue;

    return KirinCrash_ParseBoolValue(value, defaultValue);
}

int KirinCrash_GetInt(
    const char[] path,
    const char[] key,
    int defaultValue
)
{
    char value[64];

    if (!Everice_ReadFlatSetting(path, key, value, sizeof(value)))
        return defaultValue;

    return StringToInt(value);
}

float KirinCrash_GetFloat(
    const char[] path,
    const char[] key,
    float defaultValue
)
{
    char value[64];

    if (!Everice_ReadFlatSetting(path, key, value, sizeof(value)))
        return defaultValue;

    return StringToFloat(value);
}

bool KirinCrash_GetControlBool(const char[] key, bool defaultValue)
{
    KirinCrash_EnsureConfigFiles();
    return KirinCrash_GetBool(KIRIN_CRASH_CONTROL_CONFIG, key, defaultValue);
}

bool KirinCrash_SetControlBool(
    int client,
    const char[] key,
    bool value
)
{
    KirinCrash_EnsureConfigFiles();

    if (!Everice_WriteFlatSetting(
        KIRIN_CRASH_CONTROL_CONFIG,
        key,
        value ? "true" : "false"
    ))
    {
        return false;
    }

    char code[512];

    if (StrEqual(key, "AutoEvents", false))
    {
        Format(
            code,
            sizeof(code),
            "if(\"KirinCrashControl\" in getroottable()){KirinCrashControl.AutoMapEventsEnabled=%s;KirinCrashControl.SaveSettings();}",
            value ? "true" : "false"
        );
    }
    else if (StrEqual(key, "Commands", false))
    {
        Format(
            code,
            sizeof(code),
            "if(\"KirinCrashControl\" in getroottable()){KirinCrashControl.ManualCommandsEnabled=%s;KirinCrashControl.SaveSettings();}",
            value ? "true" : "false"
        );
    }
    else
    {
        return true;
    }

    // Runtime sync is best-effort. The file remains authoritative and will be
    // reloaded by the VPK on its next script load/round initialization.
    Everice_RunScriptCode(client, code);
    return true;
}

void KirinCrash_GetScriptTable(
    KirinCrashEventType eventType,
    char[] output,
    int maxlen
)
{
    switch (eventType)
    {
        case KirinCrash_Bridge:
            strcopy(output, maxlen, "g_BridgeDestruction");
        case KirinCrash_Plane:
            strcopy(output, maxlen, "g_PlaneCrash");
        case KirinCrash_Gas:
            strcopy(output, maxlen, "g_GasStationExplosion");
        default:
            output[0] = '\0';
    }
}

bool KirinCrash_WriteRawSetting(
    int client,
    KirinCrashEventType eventType,
    const char[] key,
    const char[] value
)
{
    KirinCrash_EnsureConfigFiles();

    char path[PLATFORM_MAX_PATH];
    KirinCrash_GetConfigPath(eventType, path, sizeof(path));

    if (path[0] == '\0' || !Everice_WriteFlatSetting(path, key, value))
        return false;

    char scriptTable[48];
    KirinCrash_GetScriptTable(eventType, scriptTable, sizeof(scriptTable));

    if (scriptTable[0] != '\0')
    {
        char code[512];
        Format(
            code,
            sizeof(code),
            "if(\"%s\" in getroottable())%s.Settings[\"%s\"]=%s;",
            scriptTable,
            scriptTable,
            key,
            value
        );

        // Apply immediately when the VScript is currently loaded. If it is not
        // loaded yet, the original ParseConfigFile() picks up the saved value.
        Everice_RunScriptCode(client, code);
    }

    return true;
}

bool KirinCrash_WriteBoolSetting(
    int client,
    KirinCrashEventType eventType,
    const char[] key,
    bool value
)
{
    return KirinCrash_WriteRawSetting(
        client,
        eventType,
        key,
        value ? "true" : "false"
    );
}

bool KirinCrash_WriteIntSetting(
    int client,
    KirinCrashEventType eventType,
    const char[] key,
    int value
)
{
    char buffer[32];
    IntToString(value, buffer, sizeof(buffer));
    return KirinCrash_WriteRawSetting(client, eventType, key, buffer);
}

bool KirinCrash_WriteFloatSetting(
    int client,
    KirinCrashEventType eventType,
    const char[] key,
    float value
)
{
    char buffer[32];
    Format(buffer, sizeof(buffer), "%.6f", value);
    return KirinCrash_WriteRawSetting(client, eventType, key, buffer);
}

bool KirinCrash_GetNumericMeta(
    KirinCrashEventType eventType,
    const char[] key,
    char[] displayName,
    int maxlen,
    bool &isFloat,
    float &smallStep,
    float &largeStep,
    float &defaultValue
)
{
    isFloat = false;
    smallStep = 1.0;
    largeStep = 10.0;
    defaultValue = 0.0;

    if (StrEqual(key, "Chance", false))
    {
        strcopy(displayName, maxlen, "Chance");
        defaultValue = 90.0;
        return true;
    }

    if (StrEqual(key, "ClearTime", false))
    {
        strcopy(displayName, maxlen, "Clear Time");
        isFloat = true;
        smallStep = 1.0;
        largeStep = 10.0;
        defaultValue = 0.0;
        return true;
    }

    if (StrEqual(key, "DamageAmount", false) && eventType == KirinCrash_Plane)
    {
        strcopy(displayName, maxlen, "Damage Amount");
        isFloat = true;
        smallStep = 5.0;
        largeStep = 20.0;
        defaultValue = 20.0;
        return true;
    }

    if (StrEqual(key, "Limit", false))
    {
        strcopy(displayName, maxlen, "Limit");
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = eventType == KirinCrash_Plane ? 5.0 : 10.0;
        return true;
    }

    if (StrEqual(key, "HordeDelay", false))
    {
        strcopy(displayName, maxlen, "Horde Delay");
        isFloat = true;
        smallStep = 0.5;
        largeStep = 5.0;

        if (eventType == KirinCrash_Bridge)
            defaultValue = 10.5;
        else if (eventType == KirinCrash_Plane)
            defaultValue = 24.0;
        else
            defaultValue = 2.0;

        return true;
    }

    return false;
}


bool KirinCrash_IsLoaded()
{
    int script = CreateEntityByName("logic_script");

    if (script == -1)
        return KirinVpkGuard_Runtime(KirinVpkGuard_KirinCrashCore, false);

    DispatchKeyValue(script, "targetname", "kirin_crash_probe");
    DispatchSpawn(script);
    ActivateEntity(script);

    SetVariantString(
        "if((\"KirinCrashControl\" in getroottable())&&(\"g_BridgeDestruction\" in getroottable())&&(\"g_PlaneCrash\" in getroottable())&&(\"g_GasStationExplosion\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_crash_ready\");"
    );
    AcceptEntityInput(script, "RunScriptCode");

    char name[64];
    name[0] = '\0';

    if (HasEntProp(script, Prop_Data, "m_iName"))
        GetEntPropString(script, Prop_Data, "m_iName", name, sizeof(name));

    bool ready = StrEqual(name, "kirin_crash_ready", false);
    AcceptEntityInput(script, "Kill");
    ready = KirinVpkGuard_Runtime(KirinVpkGuard_KirinCrashCore, ready);
    return Integration_CheckKirinCrash(ready);
}

void KirinCrash_PrintIntegrationStatus(int client)
{
    bool ready = KirinCrash_IsLoaded();

    CPrintToChat(
        client,
        "{olive}[Kirin Crash]{default} Integration: %s",
        ready ? "{lightgreen}READY" : "{red}NOT READY"
    );

    CPrintToChat(
        client,
        "{olive}[Kirin Crash]{default} Events: Bridge Destruction / Plane Crash / Gas Station Explosion."
    );

    CPrintToChat(
        client,
        "{olive}[Kirin Crash]{default} Config path: {lightgreen}ems/kirin crash/"
    );
}

// -----------------------------------------------------------------------------
// CnC + Guard Cat dependency probes
// -----------------------------------------------------------------------------

bool EvericeCnC_IsLoaded()
{
    // Kirin Commands v73.68.30.22.5.5.1:
    // Keep CnC on the SAME integration path as the other kirin_commands modes.
    //
    // Primary probe: live VScript symbols from the CnC addon.
    // Fallback probe: the addon's own known config. This fixes the case where
    // the VScript is present/working but its globals are not exposed in the
    // root table at the exact moment the chat command is checked.
    char result[64];

    if (RSCP_QueryScript(
            0,
            "local h=false;foreach(k,v in getroottable()){local s=k.tostring().tolower();if((s.find(\"cnc\")!=null)||(s.find(\"superweapon\")!=null)||(s.find(\"vacuum\")!=null)||(s.find(\"cryoshot\")!=null)||(s.find(\"scud\")!=null)||(s.find(\"ion_cannon\")!=null)||(s.find(\"lightning_storm\")!=null)){h=true;break;}}if(h)self.__KeyValueFromString(\"targetname\",\"kirin_cnc_ready\");",
            result,
            sizeof(result)
        )
        && StrEqual(result, "kirin_cnc_ready", false))
    {
        return KirinVpkGuard_Runtime(KirinVpkGuard_CnCSuperweapons, true);
    }

    if (KirinVpkGuard_Runtime(KirinVpkGuard_CnCSuperweapons, false))
        return true;

    char value[64];

    if (Everice_ReadFlatSetting(
            EVERICE_CNC_CONFIG_FILE,
            "HostOnly",
            value,
            sizeof(value)
        ))
    {
        return true;
    }

    if (Everice_ReadFlatSetting(
            EVERICE_CNC_CONFIG_FILE,
            "Weapon_Cooldown",
            value,
            sizeof(value)
        ))
    {
        return true;
    }

    return false;
}

void EvericeCnC_PrintIntegrationStatus(int client)
{
    bool ready = EvericeCnC_IsLoaded();

    CPrintToChat(
        client,
        "{olive}[CnC]{default} Integration: %s",
        ready ? "{lightgreen}READY" : "{red}MISSING"
    );

    if (!ready)
    {
        CPrintToChat(
            client,
            "{olive}[CnC]{default} Dependency tidak dikesan. Menu dikunci sehingga addon tersedia semula."
        );
    }
}

bool GuardCat_IsLoaded()
{
    char result[64];

    if (!RSCP_QueryScript(
            0,
            "if((\"GC_DMG_FACTOR\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_guardcat_ready\");",
            result,
            sizeof(result)
        ))
    {
        return KirinVpkGuard_Runtime(KirinVpkGuard_GuardCat, false);
    }

    return KirinVpkGuard_Runtime(
        KirinVpkGuard_GuardCat,
        StrEqual(result, "kirin_guardcat_ready", false)
    );
}

void GuardCat_PrintIntegrationStatus(int client)
{
    bool ready = GuardCat_IsLoaded();

    CPrintToChat(
        client,
        "{olive}[GuardCat]{default} Integration: %s",
        ready ? "{lightgreen}READY" : "{red}MISSING"
    );
}

// -----------------------------------------------------------------------------
// 03C. EVERICE CnC KNOWN CONFIG LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// 04. WEAPONS LOGIC
// -----------------------------------------------------------------------------

