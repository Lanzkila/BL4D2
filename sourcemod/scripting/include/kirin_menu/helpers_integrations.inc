// ============================================================================

// BLOCK 4 - HELPER / UTILITIES / INTEGRATION / LEGACY APPENDIX
// ============================================================================
// Helper blocks below are moved verbatim from their old positions so runtime
// logic above remains easier to follow.


// >>> HELPER GROUP: Menu Page Memory

// ============================================================================
// MENU PAGE MEMORY
// ============================================================================
// Setiap menu menyimpan posisi halaman terakhir berdasarkan title menu.
// Jadi bila masuk submenu dan tekan Back, parent menu dibuka semula pada
// halaman yang sama. Sistem ini dipakai oleh semua menu dalam plugin.
void GetMenuPageMemoryKey(Menu menu, char[] key, int maxlen)
{
    menu.GetTitle(key, maxlen);

    // Jangan gunakan seluruh title sebagai key kerana banyak menu mempunyai
    // status dinamik pada baris kedua (contoh Track/Col/Undo, PINNED/NONE).
    // Baris pertama ialah identiti menu yang stabil.
    int newline = FindCharInString(key, '\n');
    if (newline != -1)
        key[newline] = '\0';
}

void RememberMenuPage(int client, Menu menu, int item)
{
    if (client <= 0 || client > MaxClients || g_mMenuPages[client] == null || item < 0)
        return;

    char key[128];
    GetMenuPageMemoryKey(menu, key, sizeof(key));

    // SourceMod sendiri beritahu item pertama pada page yang sedang dibuka.
    // Ini lebih tepat daripada mengira berdasarkan jumlah item per page.
    int pageStart = GetMenuSelectionPosition();
    g_mMenuPages[client].SetValue(key, pageStart, true);
}

void DisplayMenuRemembered(int client, Menu menu)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client) || g_mMenuPages[client] == null)
    {
        menu.Display(client, MENU_TIME_FOREVER);
        return;
    }

    char key[128];
    GetMenuPageMemoryKey(menu, key, sizeof(key));

    int pageStart = 0;
    if (g_mMenuPages[client].GetValue(key, pageStart))
    {
        int itemCount = menu.ItemCount;
        if (itemCount <= 0)
        {
            menu.Display(client, MENU_TIME_FOREVER);
            return;
        }

        // Kalau jumlah item menu berubah dan page lama sudah tidak wujud,
        // jatuhkan ke item terakhir yang masih valid.
        if (pageStart >= itemCount)
            pageStart = 0;

        // DisplayAt(client, first_item, time)
        menu.DisplayAt(client, pageStart, MENU_TIME_FOREVER);
        return;
    }

    menu.Display(client, MENU_TIME_FOREVER);
}

void ResetMenuPages(int client)
{
    if (client <= 0 || client > MaxClients)
        return;

    if (g_mMenuPages[client] != null)
        delete g_mMenuPages[client];

    g_mMenuPages[client] = new StringMap();
}

// >>> HELPER GROUP: Shared Command Helper
// ---Helper Script
void ExecuteCheatCommand(int client, const char[] command, const char[] argument) {
    int flags = GetCommandFlags(command);
    SetCommandFlags(command, flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "%s %s", command, argument);
    SetCommandFlags(command, flags);
}


// >>> HELPER GROUP: Integration Detector Helpers
// INTEGRATION DETECTOR HELPERS
// -----------------------------------------------------------------------------

void KirinIntegration_ResetRegistry()
{
    for (int i = 0; i < view_as<int>(KirinIntegration_Count); i++)
    {
        g_eKirinIntegrationState[i] = KirinIntegrationState_Unknown;
        g_fKirinIntegrationNextProbe[i] = 0.0;
        g_iKirinIntegrationIncludeAttempts[i] = 0;
    }

    for (int i = 0; i < view_as<int>(KirinVpkGuard_Count); i++)
        g_bKirinVpkRuntimeSeen[i] = false;

    KirinUncommon_ResetBridge();
}

// VPK safety rule: a confirmed runtime signature is sticky only for the
// current map/VScript VM. It is always cleared by KirinIntegration_ResetRegistry
// on map start, so a removed addon cannot leak READY into the next map.
bool KirinVpkGuard_Runtime(KirinVpkGuardId id, bool currentReady)
{
    if (id < KirinVpkGuard_EvericeSuperTanks || id >= KirinVpkGuard_Count)
        return currentReady;

    if (currentReady)
    {
        g_bKirinVpkRuntimeSeen[id] = true;
        return true;
    }

    return g_bKirinVpkRuntimeSeen[id];
}

// SP -> SP safety helpers. These are deliberately NOT sticky: SourceMod plugins
// can be unloaded/reloaded at runtime, so every action rechecks the live command,
// native or CVar before calling into the external plugin.
bool KirinExternal_CommandReady(const char[] command)
{
    return command[0] != '\0' && GetCommandFlags(command) != INVALID_FCVAR_FLAGS;
}

bool KirinExternal_NativeReady(const char[] nativeName)
{
    return nativeName[0] != '\0' &&
        GetFeatureStatus(FeatureType_Native, nativeName) == FeatureStatus_Available;
}

bool KirinExternal_CVarReady(const char[] cvarName)
{
    return cvarName[0] != '\0' && FindConVar(cvarName) != null;
}

void KirinIntegration_GetInternalPath(KirinIntegrationId id, char[] output, int maxlen)
{
    output[0] = '\0';

    switch (id)
    {
        case KirinIntegration_GnomeTurret:
            strcopy(output, maxlen, KIRIN_GNOME_TURRET_TRIGGER_SCRIPT);
        case KirinIntegration_TurretCore:
            strcopy(output, maxlen, KIRIN_TURRET_SCRIPT);
        case KirinIntegration_SuperShove:
            strcopy(output, maxlen, KIRIN_SUPER_SHOVE_SCRIPT);
        case KirinIntegration_UndeadSurvivors:
            strcopy(output, maxlen, KIRIN_UNDEAD_SURVIVORS_SCRIPT);
        case KirinIntegration_CrashTurret:
            strcopy(output, maxlen, KIRIN_CRASH_TURRET_SCRIPT);
        case KirinIntegration_SelfieCamera:
            strcopy(output, maxlen, KIRIN_CRASH_SELFIE_SCRIPT);
    }
}

void KirinIntegration_GetScriptName(KirinIntegrationId id, char[] output, int maxlen)
{
    output[0] = '\0';

    switch (id)
    {
        case KirinIntegration_GnomeTurret:
            strcopy(output, maxlen, "gnome_turret_trigger");
        case KirinIntegration_TurretCore:
            strcopy(output, maxlen, "turret");
        case KirinIntegration_SuperShove:
            strcopy(output, maxlen, "super_shove");
        case KirinIntegration_UndeadSurvivors:
            strcopy(output, maxlen, "undead_survivors");
        case KirinIntegration_CrashTurret:
            strcopy(output, maxlen, "kirin_crash_turret");
        case KirinIntegration_SelfieCamera:
            strcopy(output, maxlen, "selfie_camera");
    }
}

void KirinIntegration_GetProbe(KirinIntegrationId id, char[] code, int codeLen, char[] readyName, int readyLen)
{
    code[0] = '\0';
    readyName[0] = '\0';

    switch (id)
    {
        case KirinIntegration_GnomeTurret:
        {
            strcopy(readyName, readyLen, "kirin_gnome_turret_ready");
            strcopy(code, codeLen,
                "if(((\"GnomeLimit\" in getroottable())&&(\"DemolitionShot\" in getroottable()))||((\"DirectorScript\" in getroottable())&&(\"GnomeLimit\" in DirectorScript)&&(\"DemolitionShot\" in DirectorScript)))self.__KeyValueFromString(\"targetname\",\"kirin_gnome_turret_ready\");");
        }
        case KirinIntegration_TurretCore:
        {
            strcopy(readyName, readyLen, "kirin_turret_core_ready");
            strcopy(code, codeLen,
                "if(((\"g_aTurretList\" in getroottable())&&(\"g_ConVar_TurretDamage\" in getroottable()))||((\"DirectorScript\" in getroottable())&&(\"g_aTurretList\" in DirectorScript)&&(\"g_ConVar_TurretDamage\" in DirectorScript)))self.__KeyValueFromString(\"targetname\",\"kirin_turret_core_ready\");");
        }
        case KirinIntegration_SuperShove:
        {
            strcopy(readyName, readyLen, "kirin_super_shove_ready");
            strcopy(code, codeLen,
                "if(((\"SuperShoveUser\" in getroottable())&&(\"SuperShoveDamage\" in getroottable())&&(\"ShovePushbackPower\" in getroottable()))||((\"DirectorScript\" in getroottable())&&(\"SuperShoveUser\" in DirectorScript)&&(\"SuperShoveDamage\" in DirectorScript)&&(\"ShovePushbackPower\" in DirectorScript)))self.__KeyValueFromString(\"targetname\",\"kirin_super_shove_ready\");");
        }
        case KirinIntegration_UndeadSurvivors:
        {
            strcopy(readyName, readyLen, "kirin_undead_survivors_ready");
            strcopy(code, codeLen,
                "if(((\"AutoReviveMode\" in getroottable())&&(\"AutoReviveUser\" in getroottable())&&(\"AutoReviveInterval\" in getroottable()))||((\"DirectorScript\" in getroottable())&&(\"AutoReviveMode\" in DirectorScript)&&(\"AutoReviveUser\" in DirectorScript)&&(\"AutoReviveInterval\" in DirectorScript)))self.__KeyValueFromString(\"targetname\",\"kirin_undead_survivors_ready\");");
        }
        case KirinIntegration_CrashTurret:
        {
            strcopy(readyName, readyLen, "kirin_kct_ready");
            strcopy(code, codeLen,
                "if(((\"KirinCrashTurret_SetEnabled\" in getroottable())&&(\"KirinCrashTurret_GetEnabled\" in getroottable())&&(\"KirinCrashTurret_SetWeaponType\" in getroottable()))||((\"DirectorScript\" in getroottable())&&(\"KirinCrashTurret_SetEnabled\" in DirectorScript)&&(\"KirinCrashTurret_GetEnabled\" in DirectorScript)&&(\"KirinCrashTurret_SetWeaponType\" in DirectorScript)))self.__KeyValueFromString(\"targetname\",\"kirin_kct_ready\");");
        }
        case KirinIntegration_SelfieCamera:
        {
            strcopy(readyName, readyLen, "kirin_selfie_ready");
            strcopy(code, codeLen,
                "if((\"g_SelfieCamera\" in getroottable())||(\"g_PluginSelfieCamera\" in getroottable())||((\"DirectorScript\" in getroottable())&&((\"g_SelfieCamera\" in DirectorScript)||(\"g_PluginSelfieCamera\" in DirectorScript))))self.__KeyValueFromString(\"targetname\",\"kirin_selfie_ready\");");
        }
    }
}

bool KirinIntegration_RuntimeProbeRaw(KirinIntegrationId id)
{
    char code[1024];
    char readyName[64];
    char result[64];

    KirinIntegration_GetProbe(id, code, sizeof(code), readyName, sizeof(readyName));
    if (code[0] == '\0' || readyName[0] == '\0')
        return false;

    if (!RSCP_QueryScript(0, code, result, sizeof(result)))
        return false;

    return StrEqual(result, readyName, false);
}

bool KirinIntegration_TryInclude(KirinIntegrationId id)
{
    char scriptName[64];
    char probeCode[1024];
    char readyName[64];
    char code[1408];
    char result[64];

    KirinIntegration_GetScriptName(id, scriptName, sizeof(scriptName));
    KirinIntegration_GetProbe(id, probeCode, sizeof(probeCode), readyName, sizeof(readyName));

    if (scriptName[0] == '\0' || probeCode[0] == '\0' || readyName[0] == '\0')
        return false;

    Format(
        code,
        sizeof(code),
        "try{IncludeScript(\"%s\",getroottable());}catch(e){}%s",
        scriptName,
        probeCode
    );

    if (!RSCP_QueryScript(0, code, result, sizeof(result)))
        return false;

    return StrEqual(result, readyName, false);
}

bool KirinIntegration_RuntimeReady(KirinIntegrationId id, bool allowRecovery = true)
{
    if (id < KirinIntegration_GnomeTurret || id >= KirinIntegration_Count)
        return false;

    // Runtime READY is sticky for this map. The VScript VM is reset on map
    // transition and KirinIntegration_ResetRegistry clears this latch there.
    if (g_eKirinIntegrationState[id] == KirinIntegrationState_Runtime)
        return true;

    if (KirinIntegration_RuntimeProbeRaw(id))
    {
        g_eKirinIntegrationState[id] = KirinIntegrationState_Runtime;
        g_fKirinIntegrationNextProbe[id] = 0.0;
        return true;
    }

    float now = GetGameTime();

    // Self-recovery is intentionally bounded. A missing addon is not hammered on
    // every menu redraw, while a late-loading VScript still gets a few chances.
    if (
        allowRecovery &&
        g_iKirinIntegrationIncludeAttempts[id] < 3 &&
        now >= g_fKirinIntegrationNextProbe[id]
    )
    {
        g_iKirinIntegrationIncludeAttempts[id]++;
        g_fKirinIntegrationNextProbe[id] = now + 3.0;

        if (KirinIntegration_TryInclude(id))
        {
            g_eKirinIntegrationState[id] = KirinIntegrationState_Runtime;
            return true;
        }
    }

    return false;
}

bool KirinIntegration_IsAvailable(KirinIntegrationId id)
{
    if (id < KirinIntegration_GnomeTurret || id >= KirinIntegration_Count)
        return false;

    // Runtime is the strongest signal and works even when SourceMod cannot see a
    // script packed inside a VPK. This is the key stability change.
    if (KirinIntegration_RuntimeReady(id, true))
        return true;

    char path[PLATFORM_MAX_PATH];
    KirinIntegration_GetInternalPath(id, path, sizeof(path));

    if (path[0] != '\0' && FileExists(path, true))
    {
        g_eKirinIntegrationState[id] = KirinIntegrationState_File;
        return true;
    }

    g_eKirinIntegrationState[id] = KirinIntegrationState_Missing;
    return false;
}

void KirinIntegration_GetStatusText(KirinIntegrationId id, char[] output, int maxlen)
{
    if (KirinIntegration_RuntimeReady(id, false))
    {
        strcopy(output, maxlen, "RUNTIME");
        return;
    }

    char path[PLATFORM_MAX_PATH];
    KirinIntegration_GetInternalPath(id, path, sizeof(path));
    if (path[0] != '\0' && FileExists(path, true))
    {
        strcopy(output, maxlen, "FILE");
        return;
    }

    strcopy(output, maxlen, "MISSING");
}

// Runtime bridge for Kirin_Uncommon_Population.vpk.
void KirinUncommon_ResetBridge()
{
    g_bKirinUncommonRuntimeSeen = false;
    g_fKirinUncommonNextRecovery = 0.0;
    g_iKirinUncommonRecoveryAttempts = 0;
}

void KirinUncommon_PrecacheModels()
{
    for (int i = 0; i < sizeof(g_sKirinUncommonModels); i++)
    {
        if (FileExists(g_sKirinUncommonModels[i], true))
            PrecacheModel(g_sKirinUncommonModels[i], true);
    }
}

bool KirinUncommon_Probe(bool includeBootstrap)
{
    char code[768], result[64];
    if (includeBootstrap)
        strcopy(code, sizeof(code), "try{IncludeScript(\"kirin_uncommon_population/bootstrap\",getroottable());}catch(e){}if((\"KirinUncommonController\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_kup_ready\");");
    else
        strcopy(code, sizeof(code), "if((\"KirinUncommonController\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_kup_ready\");");

    if (!RSCP_QueryScript(0, code, result, sizeof(result)))
        return g_bKirinUncommonRuntimeSeen;
    bool ready = StrEqual(result, "kirin_kup_ready", false);
    if (ready) g_bKirinUncommonRuntimeSeen = true;
    return ready || g_bKirinUncommonRuntimeSeen;
}

bool KirinUncommon_RuntimeReady(bool allowRecovery = true)
{
    if (g_bKirinUncommonRuntimeSeen || KirinUncommon_Probe(false)) return true;
    float now = GetGameTime();
    if (allowRecovery && g_iKirinUncommonRecoveryAttempts < 3 && now >= g_fKirinUncommonNextRecovery)
    {
        g_iKirinUncommonRecoveryAttempts++;
        g_fKirinUncommonNextRecovery = now + 3.0;
        if (KirinUncommon_Probe(true)) return true;
    }
    return false;
}

bool KirinUncommon_GetAutoRunning(bool &running)
{
    running = false;
    if (!KirinUncommon_RuntimeReady(false)) return false;
    char result[64];
    if (!RSCP_QueryScript(0, "if((\"KirinUncommonController\" in getroottable()))self.__KeyValueFromString(\"targetname\",::KirinUncommonController.timerRunning?\"kirin_kup_on\":\"kirin_kup_off\");", result, sizeof(result)))
        return false;
    if (StrEqual(result, "kirin_kup_on", false))
    {
        running = true;
        return true;
    }
    return StrEqual(result, "kirin_kup_off", false);
}

bool KirinUncommon_IsKnownKind(const char[] kind)
{
    return StrEqual(kind, "arsonist") || StrEqual(kind, "cultist") ||
        StrEqual(kind, "corpse_eater") || StrEqual(kind, "kamikaze") ||
        StrEqual(kind, "paramedic") || StrEqual(kind, "park_ranger") ||
        StrEqual(kind, "prisoner") || StrEqual(kind, "scientist") ||
        StrEqual(kind, "sewer_worker") || StrEqual(kind, "soldier");
}

bool KirinUncommon_RunAction(int client, const char[] action, const char[] kind = "")
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client)) return false;
    if (!KirinUncommon_RuntimeReady(true))
    {
        CPrintToChat(client, "{olive}[Kirin Uncommon]{default} VPK/runtime belum tersedia.");
        return false;
    }

    char code[1024];
    if (StrEqual(action, "status"))
        FormatEx(code, sizeof(code), "::KirinUncommonController.Status(%d);self.__KeyValueFromString(\"targetname\",\"kirin_kup_ok\");", client);
    else if (StrEqual(action, "toggle"))
        strcopy(code, sizeof(code), "if(::KirinUncommonController.timerRunning)::KirinUncommonController.Stop();else ::KirinUncommonController.Start();self.__KeyValueFromString(\"targetname\",\"kirin_kup_ok\");");
    else if (StrEqual(action, "reload"))
        FormatEx(code, sizeof(code), "::KirinUncommonController.ReloadSettings(false);::KirinUncommonController.Status(%d);self.__KeyValueFromString(\"targetname\",\"kirin_kup_ok\");", client);
    else if (StrEqual(action, "reset_cycle"))
        FormatEx(code, sizeof(code), "::KirinUncommonController.usedMask=0;::KirinUncommonController.bag.clear();::KirinUncommonController.SaveState();::KirinUncommonController.Status(%d);self.__KeyValueFromString(\"targetname\",\"kirin_kup_ok\");", client);
    else if (StrEqual(action, "random"))
        FormatEx(code, sizeof(code), "::KirinUncommonController.ManualSpawnRandom(%d);self.__KeyValueFromString(\"targetname\",\"kirin_kup_ok\");", client);
    else if (StrEqual(action, "spawn") && KirinUncommon_IsKnownKind(kind))
        FormatEx(code, sizeof(code), "::KirinUncommonController.ManualSpawn(\"%s\",%d);self.__KeyValueFromString(\"targetname\",\"kirin_kup_ok\");", kind, client);
    else
        return false;

    char result[64];
    if (!RSCP_QueryScript(client, code, result, sizeof(result)) || !StrEqual(result, "kirin_kup_ok", false))
    {
        CPrintToChat(client, "{olive}[Kirin Uncommon]{default} Aksi gagal dijalankan oleh VScript.");
        return false;
    }
    return true;
}

bool Integration_InternalFilePresent(const char[] internalPath)
{
    return FileExists(internalPath, true);
}

bool Integration_KirinBetterFilePresent()
{
    return
        Integration_InternalFilePresent("scripts/vscripts/director_base_addon.nut") &&
        Integration_InternalFilePresent("scripts/vscripts/cvar/tank.nut") &&
        Integration_InternalFilePresent("scripts/vscripts/restore_checkpoint/restore_checkpoint.nut");
}

bool Integration_CheckKirinBetter(bool runtimeReady)
{
    // Runtime signature is authoritative. SourceMod FileExists() can fail for
    // files packed inside an enabled VPK, so internal-file visibility is kept
    // for diagnostics only and never downgrades a proven runtime bridge.
    return runtimeReady;
}

bool Integration_CheckKirinCrash(bool runtimeReady)
{
    // Kirin Crash menggunakan signature runtime uniknya sendiri.
    return runtimeReady;
}


// Masukkan ini di mana-mana bahagian kosong dalam fail .sp kau
public void OnClientPostAdminCheck(int client) {
    if (client > 0 && !IsFakeClient(client)) {
        Kirin_ApplyPersistedNativeAdmin(client);
        // Delay 5 saat supaya loading map selesai sepenuhnya
        CreateTimer(5.0, Timer_AutoOpen, GetClientUserId(client));
    }
}

public Action Timer_AutoOpen(Handle timer, any userid) {
    int client = GetClientOfUserId(userid);
    if (client > 0 && IsClientInGame(client)) {
        Command_SPMMain(client, 0); // Panggil fungsi menu utama kau
        CPrintToChat(client, "{red}[Kirin]{default} Menu dibuka semula secara automatik.");
    }
    return Plugin_Stop;
}


// >>> HELPER GROUP: Infected Integration Helpers
// INFECTED INTEGRATION HELPERS
// -----------------------------------------------------------------------------

bool CrazyJockey_FilePresent()
{
    return
        FileExists("scripts/vscripts/crazyjockeys.nut", true) ||
        FileExists("scripts/vscripts/crazyjockeys_v.nut", true);
}

bool CrazyJockey_IsLoaded()
{
    char result[64];

    if (!RSCP_QueryScript(
            0,
            "if((\"CrazyJockeys\" in getroottable())&&(\"SelectJockeyVariant\" in ::CrazyJockeys)&&(\"ApplyVariantStats\" in ::CrazyJockeys)&&(\"jockeyVariants\" in ::CrazyJockeys))self.__KeyValueFromString(\"targetname\",\"kirin_cj_ready\");",
            result,
            sizeof(result)
        ))
    {
        return KirinVpkGuard_Runtime(KirinVpkGuard_CrazyJockeys, false);
    }

    bool currentReady = StrEqual(result, "kirin_cj_ready", false);
    return KirinVpkGuard_Runtime(KirinVpkGuard_CrazyJockeys, currentReady);
}

// Query the VPK's actual ON/OFF state; do not keep a separate menu toggle.
bool CrazyJockey_GetToggleEnabled(int client, bool &enabled)
{
    char result[64];
    if (!RSCP_QueryScript(
            client,
            "if((\"CrazyJockeyToggle\" in getroottable()))self.__KeyValueFromString(\"targetname\",::CrazyJockeyToggle.Enabled?\"kirin_cj_on\":\"kirin_cj_off\");",
            result, sizeof(result)))
        return false;

    if (StrEqual(result, "kirin_cj_on", false))
    {
        enabled = true;
        return true;
    }
    if (StrEqual(result, "kirin_cj_off", false))
    {
        enabled = false;
        return true;
    }
    return false;
}

// Invoke the addon VScript so its own cleanup, thinker and EMS save all run.
bool CrazyJockey_ToggleEnabled(int client)
{
    char result[64];
    if (!RSCP_QueryScript(
            client,
            "if((\"CrazyJockeyToggle\" in getroottable())){::CrazyJockeyToggle.Toggle();self.__KeyValueFromString(\"targetname\",::CrazyJockeyToggle.Enabled?\"kirin_cj_on\":\"kirin_cj_off\");}",
            result, sizeof(result)) ||
        (!StrEqual(result, "kirin_cj_on", false) &&
         !StrEqual(result, "kirin_cj_off", false)))
    {
        CPrintToChat(client,
            "{olive}[Crazy Jockeys]{default} {red}Toggle VPK tidak tersedia. Pastikan crazy_jockey_toggle.nut diload.");
        return false;
    }

    CPrintToChat(client,
        "{olive}[Crazy Jockeys]{default} Ability: %s{default} (Jockey biasa tidak berubah).",
        StrEqual(result, "kirin_cj_on", false) ? "{lightgreen}ON" : "{red}OFF");
    return true;
}

void CrazyJockey_PrintIntegrationStatus(int client)
{
    bool ready = CrazyJockey_IsLoaded();
    bool filePresent = CrazyJockey_FilePresent();

    char result[96];
    strcopy(result, sizeof(result), "cj_unknown");

    if (ready)
    {
        RSCP_QueryScript(
            client,
            "if((\"CrazyJockeys\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"cj_\"+::CrazyJockeys.gameMode+\"_\"+::CrazyJockeys.jockeyArray.len()+\"_\"+::CrazyJockeys.tankJockeyCount);",
            result,
            sizeof(result)
        );
    }

    CPrintToChat(
        client,
        "{olive}[Crazy Jockeys]{default} Runtime: %s | Internal: %s",
        ready ? "{lightgreen}READY" : "{red}MISSING",
        filePresent ? "{lightgreen}FOUND" : "{red}NOT FOUND"
    );

    if (ready)
    {
        CPrintToChat(
            client,
            "{olive}[Crazy Jockeys]{default} Runtime: {blue}%s{default} | Backend kekal milik addon original.",
            result
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[Crazy Jockeys]{default} {red}Integration menunggu addon CRAZY JOCKEYS! dipasang / diload semula."
        );
    }
}

void CrazyJockey_GetVariantName(int variantId, char[] output, int maxlen)
{
    switch (variantId)
    {
        case 0:  strcopy(output, maxlen, "Bunny Jockey");
        case 1:  strcopy(output, maxlen, "Sonic Jockey");
        case 2:  strcopy(output, maxlen, "Boomer Jockey");
        case 3:  strcopy(output, maxlen, "Acid Jockey");
        case 4:  strcopy(output, maxlen, "Sneaky Jockey");
        case 5:  strcopy(output, maxlen, "Propane Jockey");
        case 6:  strcopy(output, maxlen, "Ender-Jockey");
        case 7:  strcopy(output, maxlen, "Rocket Jockey");
        case 8:  strcopy(output, maxlen, "Killer Jockey");
        case 9:  strcopy(output, maxlen, "Flicker Jockey");
        case 10: strcopy(output, maxlen, "Inverted Jockey");
        case 11: strcopy(output, maxlen, "Default Jockey");
        case 12: strcopy(output, maxlen, "Stealer Jockey");
        case 13: strcopy(output, maxlen, "Tank Jockey");
        default: strcopy(output, maxlen, "Unknown Jockey");
    }
}

void CrazyJockey_GetVariantAbility(int variantId, char[] output, int maxlen)
{
    switch (variantId)
    {
        case 0:  strcopy(output, maxlen, "Ride ability: forces repeated survivor jumps.");
        case 1:  strcopy(output, maxlen, "Very high movement speed with lower base health.");
        case 2:  strcopy(output, maxlen, "Applies the Boomer-vomit effect while mounting.");
        case 3:  strcopy(output, maxlen, "Creates acid puddles during the ride.");
        case 4:  strcopy(output, maxlen, "Teleport-focused ride ability.");
        case 5:  strcopy(output, maxlen, "Explosion effect when this Jockey dies.");
        case 6:  strcopy(output, maxlen, "Teleports the mounted survivor back toward the map start.");
        case 7:  strcopy(output, maxlen, "Rocket-style launch sequence with an explosion effect.");
        case 8:  strcopy(output, maxlen, "Mounted target gets the variant's incap punishment effect.");
        case 9:  strcopy(output, maxlen, "Glow flickers/alternates while viewed from range.");
        case 10: strcopy(output, maxlen, "Uses inverted proximity-glow visibility.");
        case 11: strcopy(output, maxlen, "Default Crazy Jockey stealth/glow behaviour.");
        case 12: strcopy(output, maxlen, "Progressively drops the mounted survivor's carried items.");
        case 13: strcopy(output, maxlen, "High health, strong knockback and Tank-Jockey special behaviour.");
        default: strcopy(output, maxlen, "Unknown ability.");
    }
}

void CrazyJockey_GetVariantKey(int variantId, char[] output, int maxlen)
{
    switch (variantId)
    {
        case 0:  strcopy(output, maxlen, "AQUA");
        case 1:  strcopy(output, maxlen, "BLUE");
        case 2:  strcopy(output, maxlen, "DARK_GREEN");
        case 3:  strcopy(output, maxlen, "YELLOW_GREEN");
        case 4:  strcopy(output, maxlen, "BLACK");
        case 5:  strcopy(output, maxlen, "ORANGE");
        case 6:  strcopy(output, maxlen, "MAGENTA");
        case 7:  strcopy(output, maxlen, "ROCKET");
        case 8:  strcopy(output, maxlen, "GRAY");
        case 9:  strcopy(output, maxlen, "VIOLET");
        case 10: strcopy(output, maxlen, "YELLOW");
        case 11: strcopy(output, maxlen, "DEFAULT");
        case 12: strcopy(output, maxlen, "CYAN");
        case 13: strcopy(output, maxlen, "TANK");
        default: output[0] = '\0';
    }
}

bool CrazyJockey_ArmForcedVariant(int client, int variantId)
{
    if (!CrazyJockey_IsLoaded())
        return false;

    char variantKey[24];
    CrazyJockey_GetVariantKey(variantId, variantKey, sizeof(variantKey));
    if (variantKey[0] == '\0')
        return false;

    char code[1800];
    Format(
        code,
        sizeof(code),
        "if((\"CrazyJockeys\" in getroottable())&&(\"SelectJockeyVariant\" in ::CrazyJockeys)){" ...
        "local gm=Director.GetGameMode();" ...
        "local t=::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES;" ...
        "if(::CrazyJockeys.isVersusMode)t=::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_VERSUS;" ...
        "if(gm==\"cjmutVS\")t=::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_MUTVS;" ...
        "if(gm==\"jockeystorm\")t=::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_JOCKEYSTORM;" ...
        "if(gm==\"jockeystormvs\")t=::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_JOCKEYSTORMVS;" ...
        "if(!(\"KirinProbabilityBackup\" in ::CrazyJockeys))::CrazyJockeys.KirinProbabilityBackup<-{};" ...
        "else ::CrazyJockeys.KirinProbabilityBackup.clear();" ...
        "foreach(k,v in t)::CrazyJockeys.KirinProbabilityBackup[k]<-v;" ...
        "if(!(\"KirinProbabilityTable\" in ::CrazyJockeys))::CrazyJockeys.KirinProbabilityTable<-t;else ::CrazyJockeys.KirinProbabilityTable=t;" ...
        "foreach(k,v in t)t[k]=0.0;" ...
        "if(\"%s\" in t){t[\"%s\"]=1.0;self.__KeyValueFromString(\"targetname\",\"kirin_cj_armed\");}" ...
        "else self.__KeyValueFromString(\"targetname\",\"kirin_cj_badkey\");}",
        variantKey,
        variantKey
    );

    char result[64];
    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
        return false;

    return StrEqual(result, "kirin_cj_armed", false);
}

void CrazyJockey_RestoreProbabilities(int client)
{
    char result[64];
    RSCP_QueryScript(
        client,
        "if((\"CrazyJockeys\" in getroottable())&&(\"KirinProbabilityBackup\" in ::CrazyJockeys)&&(\"KirinProbabilityTable\" in ::CrazyJockeys)){local t=::CrazyJockeys.KirinProbabilityTable;foreach(k,v in ::CrazyJockeys.KirinProbabilityBackup)t[k]=v;::CrazyJockeys.KirinProbabilityBackup.clear();::CrazyJockeys.KirinProbabilityTable=null;self.__KeyValueFromString(\"targetname\",\"kirin_cj_restored\");}",
        result,
        sizeof(result)
    );
}

bool CrazyJockey_SpawnVariant(int client, int variantId)
{
    if (!CrazyJockey_IsLoaded())
    {
        CrazyJockey_PrintIntegrationStatus(client);
        return false;
    }

    if (variantId < 0)
    {
        ExecuteCheatCommand(client, "z_spawn_old", "jockey");

        CPrintToChat(
            client,
            "{olive}[Crazy Jockeys]{default} {lightgreen}Random Jockey spawned."
        );
        return true;
    }

    if (!CrazyJockey_ArmForcedVariant(client, variantId))
    {
        // If VScript stopped after partially touching the table, restore whatever
        // was backed up before returning to the menu.
        CrazyJockey_RestoreProbabilities(client);

        CPrintToChat(
            client,
            "{olive}[Crazy Jockeys]{default} {red}Gagal spawn Jockey. Cuba lagi."
        );
        return false;
    }

    // z_spawn_old executes synchronously; the Crazy Jockey player_spawn callback
    // consumes the temporary table before we restore it immediately afterwards.
    ExecuteCheatCommand(client, "z_spawn_old", "jockey");
    CrazyJockey_RestoreProbabilities(client);

    char name[48];
    CrazyJockey_GetVariantName(variantId, name, sizeof(name));

    CPrintToChat(
        client,
        "{olive}[Crazy Jockeys]{default} {lightgreen}%s{default} spawned.",
        name
    );

    return true;
}

bool CrazyJockey_SpawnOriginal(int client)
{
    char result[64];
    strcopy(result, sizeof(result), "");

    RSCP_QueryScript(
        client,
        "if((\"CrazyJockeys\" in getroottable())){if(\"KirinOriginalNextJockey\" in ::CrazyJockeys)::CrazyJockeys.KirinOriginalNextJockey=true;else ::CrazyJockeys.KirinOriginalNextJockey<-true;self.__KeyValueFromString(\"targetname\",\"kirin_cj_original\");}",
        result,
        sizeof(result)
    );

    ExecuteCheatCommand(client, "z_spawn_old", "jockey");

    CPrintToChat(
        client,
        "{olive}[Crazy Jockeys]{default} {lightgreen}Original Jockey spawned."
    );

    return true;
}


// >>> HELPER GROUP: Super Tank Helpers
// SUPER TANK HELPERS
// -----------------------------------------------------------------------------

int Everice_FindTankIndex(const char[] tankId)
{
    for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
    {
        if (StrEqual(tankId, g_sEvericeTankIds[i], false))
            return i;
    }

    return -1;
}

void Everice_PrintAbilityInfo(int client, const char[] tankId)
{
    int index = Everice_FindTankIndex(tankId);

    if (index == -1)
        return;

    CPrintToChat(
        client,
        "{olive}[Everice]{default} Base: {lightgreen}%s",
        g_sEvericeTankNames[index]
    );

    CPrintToChat(
        client,
        "{olive}[Everice]{default} Common ability: %s",
        g_sEvericeCommonInfo[index]
    );

    CPrintToChat(
        client,
        "{olive}[Everice]{default} Variant {blue}%s{default}: %s",
        g_sEvericeVariantNames[index],
        g_sEvericeVariantInfo[index]
    );

    if (g_bEvericeOverlordSupported[index])
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} Overlord: {blue}%s",
            g_sEvericeOverlordNames[index]
        );

        CPrintToChat(
            client,
            "{olive}[Everice]{default} Overlord ability: %s",
            g_sEvericeOverlordInfo[index]
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} Overlord: tidak ada implementation untuk class ini."
        );
    }

    CPrintToChat(
        client,
        "{olive}[Everice]{default} Power values ikut tank_power_setting.txt original Everice."
    );
}

bool Everice_ParseSettingLine(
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

    if (line[0] == '\0' || line[0] == '#')
        return false;

    int eq = FindCharInString(line, '=');

    if (eq <= 0)
        return false;

    strcopy(key, keyLen, line);
    key[eq] = '\0';
    TrimString(key);

    strcopy(value, valueLen, line[eq + 1]);
    TrimString(value);

    return key[0] != '\0';
}

bool Everice_ReadFlatSetting(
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

    char line[512];
    char key[128];
    char value[256];

    while (ReadFileLine(file, line, sizeof(line)))
    {
        if (
            !Everice_ParseSettingLine(
                line,
                key,
                sizeof(key),
                value,
                sizeof(value)
            )
        )
        {
            continue;
        }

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

bool Everice_WriteFlatSetting(
    const char[] path,
    const char[] wantedKey,
    const char[] newValue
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
    char key[128];
    char value[256];

    for (int i = 0; i < lines.Length; i++)
    {
        lines.GetString(i, line, sizeof(line));

        if (
            Everice_ParseSettingLine(
                line,
                key,
                sizeof(key),
                value,
                sizeof(value)
            ) &&
            StrEqual(key, wantedKey, false)
        )
        {
            WriteFileLine(
                output,
                "%s = %s",
                wantedKey,
                newValue
            );

            replaced = true;
        }
        else
        {
            WriteFileLine(output, "%s", line);
        }
    }

    if (!replaced)
    {
        WriteFileLine(
            output,
            "%s = %s",
            wantedKey,
            newValue
        );
    }

    delete output;
    delete lines;

    return true;
}

bool Everice_ReadSectionSetting(
    const char[] path,
    const char[] section,
    const char[] wantedKey,
    char[] output,
    int maxlen
)
{
    output[0] = '\0';

    File file = OpenFile(path, "r");

    if (file == null)
        return false;

    char line[512];
    char trimmed[512];
    bool inSection = false;

    while (ReadFileLine(file, line, sizeof(line)))
    {
        strcopy(trimmed, sizeof(trimmed), line);
        ReplaceString(trimmed, sizeof(trimmed), "\r", "");
        ReplaceString(trimmed, sizeof(trimmed), "\n", "");
        TrimString(trimmed);

        if (!inSection)
        {
            char sectionStart[96];
            Format(
                sectionStart,
                sizeof(sectionStart),
                "%s = {",
                section
            );

            if (StrEqual(trimmed, sectionStart, false))
                inSection = true;

            continue;
        }

        if (StrEqual(trimmed, "}", false))
            break;

        char key[128];
        char value[256];

        if (
            Everice_ParseSettingLine(
                trimmed,
                key,
                sizeof(key),
                value,
                sizeof(value)
            ) &&
            StrEqual(key, wantedKey, false)
        )
        {
            strcopy(output, maxlen, value);
            delete file;
            return true;
        }
    }

    delete file;
    return false;
}

bool Everice_WriteSectionSetting(
    const char[] path,
    const char[] section,
    const char[] wantedKey,
    const char[] newValue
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

    bool inSection = false;
    bool replaced = false;
    bool sectionFound = false;

    char sectionStart[96];
    Format(
        sectionStart,
        sizeof(sectionStart),
        "%s = {",
        section
    );

    for (int i = 0; i < lines.Length; i++)
    {
        lines.GetString(i, line, sizeof(line));

        char trimmed[512];
        strcopy(trimmed, sizeof(trimmed), line);
        TrimString(trimmed);

        if (!inSection && StrEqual(trimmed, sectionStart, false))
        {
            inSection = true;
            sectionFound = true;
            WriteFileLine(output, "%s", line);
            continue;
        }

        if (inSection && StrEqual(trimmed, "}", false))
        {
            if (!replaced)
            {
                WriteFileLine(
                    output,
                    "    %s = %s",
                    wantedKey,
                    newValue
                );

                replaced = true;
            }

            inSection = false;
            WriteFileLine(output, "%s", line);
            continue;
        }

        if (inSection)
        {
            char key[128];
            char value[256];

            if (
                Everice_ParseSettingLine(
                    trimmed,
                    key,
                    sizeof(key),
                    value,
                    sizeof(value)
                ) &&
                StrEqual(key, wantedKey, false)
            )
            {
                WriteFileLine(
                    output,
                    "    %s = %s",
                    wantedKey,
                    newValue
                );

                replaced = true;
                continue;
            }
        }

        WriteFileLine(output, "%s", line);
    }

    delete output;
    delete lines;

    return sectionFound && replaced;
}

int Everice_GetGeneralInt(const char[] key, int defaultValue)
{
    char value[64];

    if (
        !Everice_ReadFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            key,
            value,
            sizeof(value)
        )
    )
    {
        return defaultValue;
    }

    return StringToInt(value);
}

float Everice_GetGeneralFloat(const char[] key, float defaultValue)
{
    char value[64];

    if (
        !Everice_ReadFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            key,
            value,
            sizeof(value)
        )
    )
    {
        return defaultValue;
    }

    return StringToFloat(value);
}

void Everice_GetRewardTypeName(int rewardType, char[] output, int maxlen)
{
    switch (rewardType)
    {
        case 0:
            strcopy(output, maxlen, "Disable");
        case 1:
            strcopy(output, maxlen, "Med Kits/Defibs");
        case 2:
            strcopy(output, maxlen, "Pills/Adrenaline/Defibs");
        case 3:
            strcopy(output, maxlen, "Random Set");
        default:
            strcopy(output, maxlen, "Unknown");
    }
}

bool Everice_GetGeneralNumericMeta(
    const char[] key,
    char[] settingName,
    int maxlen,
    bool &isFloat,
    float &minValue,
    float &maxValue,
    float &smallStep,
    float &largeStep,
    float &defaultValue
)
{
    isFloat = false;
    minValue = 0.0;
    maxValue = -1.0;
    smallStep = 1.0;
    largeStep = 5.0;
    defaultValue = 0.0;

    if (StrEqual(key, "Hidden_Tank_Chance", false))
    {
        strcopy(settingName, maxlen, "Hidden Tank Chance");
        maxValue = 100.0;
        smallStep = 1.0;
        largeStep = 10.0;
        defaultValue = 1.0;
        return true;
    }

    if (StrEqual(key, "Hidden_Tank_Variant_Chance", false))
    {
        strcopy(settingName, maxlen, "Hidden Variant Chance");
        maxValue = 100.0;
        smallStep = 1.0;
        largeStep = 10.0;
        defaultValue = 30.0;
        return true;
    }

    if (StrEqual(key, "Hidden_Tank_Health", false))
    {
        strcopy(settingName, maxlen, "Hidden Tank Health");
        smallStep = 100.0;
        largeStep = 1000.0;
        defaultValue = 4000.0;
        return true;
    }

    if (StrEqual(key, "Hidden_Tank_Health_Multiply", false))
    {
        strcopy(settingName, maxlen, "Hidden Health Multiply");
        isFloat = true;
        smallStep = 0.1;
        largeStep = 1.0;
        defaultValue = 0.0;
        return true;
    }

    if (StrEqual(key, "Overlord_Tank_Limit", false))
    {
        strcopy(settingName, maxlen, "Overlord Tank Limit");
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 1.0;
        return true;
    }

    if (StrEqual(key, "Hidden_Tank_Limit", false))
    {
        strcopy(settingName, maxlen, "Hidden Tank Limit");
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 1.0;
        return true;
    }

    if (StrEqual(key, "No_Hidden_Tank_After_Restart_Times", false))
    {
        strcopy(settingName, maxlen, "Hidden Retry Block");
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 1.0;
        return true;
    }

    if (StrEqual(key, "Number_Custom_Tank_File", false))
    {
        strcopy(settingName, maxlen, "Custom Tank Files");
        minValue = 1.0;
        maxValue = 20.0;
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 5.0;
        return true;
    }

    return false;
}

bool Everice_GetGeneralBool(const char[] key, bool defaultValue)
{
    char value[64];

    if (
        !Everice_ReadFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            key,
            value,
            sizeof(value)
        )
    )
    {
        return defaultValue;
    }

    if (StrEqual(value, "true", false) || StrEqual(value, "1"))
        return true;

    if (StrEqual(value, "false", false) || StrEqual(value, "0"))
        return false;

    return defaultValue;
}

bool Everice_ToggleGeneral01(const char[] key)
{
    int current = Everice_GetGeneralInt(key, 0);

    return Everice_WriteFlatSetting(
        EVERICE_ST_GENERAL_CONFIG,
        key,
        current > 0 ? "0" : "1"
    );
}

void Everice_GetSpawnModeName(char[] output, int maxlen)
{
    bool modOnly = Everice_GetGeneralBool(
        "Spawn_Mod_Tanks_Only",
        false
    );

    bool customOnly = Everice_GetGeneralBool(
        "Spawn_Custom_Tanks_Only",
        false
    );

    bool both = Everice_GetGeneralBool(
        "Spawn_Both_Tanks",
        true
    );

    if (both || (modOnly && customOnly))
        strcopy(output, maxlen, "BOTH");
    else if (customOnly)
        strcopy(output, maxlen, "CUSTOM ONLY");
    else
        strcopy(output, maxlen, "MOD ONLY");
}

bool Everice_CycleSpawnMode()
{
    bool modOnly = Everice_GetGeneralBool(
        "Spawn_Mod_Tanks_Only",
        false
    );

    bool customOnly = Everice_GetGeneralBool(
        "Spawn_Custom_Tanks_Only",
        false
    );

    bool both = Everice_GetGeneralBool(
        "Spawn_Both_Tanks",
        true
    );

    int mode = 0;

    if (both || (modOnly && customOnly))
        mode = 2;
    else if (customOnly)
        mode = 1;

    mode++;

    if (mode > 2)
        mode = 0;

    bool ok = true;

    if (mode == 0)
    {
        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Mod_Tanks_Only",
            "true"
        ))
        {
            ok = false;
        }

        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Custom_Tanks_Only",
            "false"
        ))
        {
            ok = false;
        }

        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Both_Tanks",
            "false"
        ))
        {
            ok = false;
        }
    }
    else if (mode == 1)
    {
        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Mod_Tanks_Only",
            "false"
        ))
        {
            ok = false;
        }

        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Custom_Tanks_Only",
            "true"
        ))
        {
            ok = false;
        }

        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Both_Tanks",
            "false"
        ))
        {
            ok = false;
        }
    }
    else
    {
        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Mod_Tanks_Only",
            "false"
        ))
        {
            ok = false;
        }

        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Custom_Tanks_Only",
            "false"
        ))
        {
            ok = false;
        }

        if (!Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            "Spawn_Both_Tanks",
            "true"
        ))
        {
            ok = false;
        }
    }

    return ok;
}

bool Everice_IsTankConfigEnabled(const char[] tankId)
{
    char value[32];

    if (
        !Everice_ReadSectionSetting(
            EVERICE_ST_TANK_CONFIG,
            tankId,
            "Enable",
            value,
            sizeof(value)
        )
    )
    {
        return false;
    }

    return StrEqual(value, "true", false);
}

void Everice_ToggleTankConfigEnabled(
    int client,
    const char[] tankId
)
{
    bool current = Everice_IsTankConfigEnabled(tankId);

    if (
        Everice_WriteSectionSetting(
            EVERICE_ST_TANK_CONFIG,
            tankId,
            "Enable",
            current ? "false" : "true"
        )
    )
    {
        Everice_RequestConfigReload(client);

        if (current)
        {
            CPrintToChat(
                client,
                "{olive}[Everice]{default} %s: {red}OFF",
                tankId
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[Everice]{default} %s: {lightgreen}ON",
                tankId
            );
        }
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Tank config section tidak ditemui."
        );
    }
}

void Everice_RequestConfigReload(int client)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client))
        return;

    bool ok = Everice_RunScriptCodeChecked(
        client,
        "if((\"KirinST3_ReloadConfigs\" in getroottable())&&KirinST3_ReloadConfigs())self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");"
    );

    if (!ok)
    {
        CPrintToChat(
            client,
            "{olive}[Everice]{default} {red}Runtime config reload gagal; cuba Reconnect SuperTank VPK."
        );
    }
}

void Everice_PrintConfigPaths(int client)
{
    CPrintToChat(
        client,
        "{olive}[Everice]{default} General: {blue}%s",
        EVERICE_ST_GENERAL_CONFIG
    );

    CPrintToChat(
        client,
        "{olive}[Everice]{default} Tanks: {blue}%s",
        EVERICE_ST_TANK_CONFIG
    );

    CPrintToChat(
        client,
        "{olive}[Everice]{default} Powers: {blue}%s",
        EVERICE_ST_POWER_CONFIG
    );

    CPrintToChat(
        client,
        "{olive}[Everice]{default} Custom: {blue}ems/evericemod/super_tanks/custom_tanks/"
    );
}

void Everice_GetCustomConfigPath(
    int fileIndex,
    char[] output,
    int maxlen
)
{
    Format(
        output,
        maxlen,
        EVERICE_ST_CUSTOM_CONFIG_FMT,
        fileIndex
    );
}


int Everice_AddCustomFileToMenuFiltered(
    Menu menu,
    int fileIndex,
    EvericeCustomMenuCategory category
)
{
    char path[PLATFORM_MAX_PATH];
    Everice_GetCustomConfigPath(fileIndex, path, sizeof(path));

    File file = OpenFile(path, "r");
    if (file == null)
        return 0;

    char line[512];
    char section[64];
    char tankName[96];
    char tankClass[32];
    char powers[256];

    section[0] = '\0';
    tankName[0] = '\0';
    tankClass[0] = '\0';
    powers[0] = '\0';

    int count = 0;

    while (ReadFileLine(file, line, sizeof(line)))
    {
        ReplaceString(line, sizeof(line), "\r", "");
        ReplaceString(line, sizeof(line), "\n", "");
        TrimString(line);

        if (line[0] == '\0' || line[0] == '#')
            continue;

        int sectionPos = StrContains(line, " = {", false);
        if (sectionPos != -1)
        {
            strcopy(section, sizeof(section), line);
            section[sectionPos] = '\0';
            TrimString(section);

            tankName[0] = '\0';
            tankClass[0] = '\0';
            powers[0] = '\0';
            continue;
        }

        if (section[0] != '\0' && StrEqual(line, "}", false))
        {
            bool classCommon = StrEqual(tankClass, "common", false);
            bool classVariant = StrEqual(tankClass, "variant", false);
            bool classOverlord = StrEqual(tankClass, "overlord", false);
            bool knownClass = classCommon || classVariant || classOverlord;

            // Multi-power builds are separated from the single-power lineage.
            // Kirin's own mixes (85-99) get their own compact submenu so the
            // Legacy/Guide list does not become several pages long.
            bool special = StrContains(powers, ",", false) != -1 || !knownClass;
            bool kirinSpecial =
                StrContains(section, "Kirin89_", false) == 0 ||
                StrContains(section, "Kirin99_", false) == 0;
            bool match = false;

            if (category == EvericeCustomCat_KirinSpecial)
                match = special && kirinSpecial;
            else if (category == EvericeCustomCat_LegacyMix)
                match = special && !kirinSpecial;
            else if (!special && category == EvericeCustomCat_Common)
                match = classCommon;
            else if (!special && category == EvericeCustomCat_Variant)
                match = classVariant;
            else if (!special && category == EvericeCustomCat_Overlord)
                match = classOverlord;

            if (match && Everice_IsSafeCustomTankId(section))
            {
                char prettyName[96];
                if (tankName[0] != '\0')
                    strcopy(prettyName, sizeof(prettyName), tankName);
                else
                    strcopy(prettyName, sizeof(prettyName), section);

                ReplaceString(prettyName, sizeof(prettyName), "_", " ");

                char info[96];
                Format(info, sizeof(info), "%d|%s", fileIndex, section);
                menu.AddItem(info, prettyName);
                count++;
            }

            section[0] = '\0';
            continue;
        }

        if (section[0] != '\0')
        {
            char key[128];
            char value[256];
            if (!Everice_ParseSettingLine(line, key, sizeof(key), value, sizeof(value)))
                continue;

            if (StrEqual(key, "Tank_Name", false))
                strcopy(tankName, sizeof(tankName), value);
            else if (StrEqual(key, "Tank_Class", false))
                strcopy(tankClass, sizeof(tankClass), value);
            else if (StrEqual(key, "Powers", false))
                strcopy(powers, sizeof(powers), value);
        }
    }

    delete file;
    return count;
}




int Everice_FindExpansionIndex(const char[] tankId)
{
    for (int i = 0; i < sizeof(g_sEvericeExpansionIds); i++)
    {
        if (StrEqual(tankId, g_sEvericeExpansionIds[i], false))
            return i;
    }
    return -1;
}

void Everice_GetExpansionCategoryName(EvericeExpansionCategory category, char[] output, int maxlen)
{
    switch (category)
    {
        case EvericeExpansion_Common:
            strcopy(output, maxlen, "Control / Utility");
        case EvericeExpansion_Variant:
            strcopy(output, maxlen, "Assault / Curse");
        case EvericeExpansion_Overlord:
            strcopy(output, maxlen, "Heavy / Overlord Mix");
        case EvericeExpansion_Hidden:
            strcopy(output, maxlen, "Dark / Special Mix");
        case EvericeExpansion_Owner:
            strcopy(output, maxlen, "Lanz Magick");
        default:
            strcopy(output, maxlen, "Expansion");
    }
}

// >>> HELPER GROUP: CnC Config Helpers
// CnC CONFIG HELPERS
// -----------------------------------------------------------------------------

void EvericeCnC_AddNumericItem(Menu menu, const char[] key, const char[] labelName)
{
    char current[48];
    EvericeCnC_GetValueText(key, current, sizeof(current));

    char label[128];
    Format(label, sizeof(label), "%s: %s", labelName, current);

    menu.AddItem(key, label);
}

void EvericeCnC_ReturnFromEditor(int client)
{
    if (StrEqual(g_sEvericeCnCSelectedKey[client], "Weapon_Cooldown", false))
        Menu_EvericeCnCGeneral(client);
    else
        Menu_EvericeCnCWeaponConfig(client);
}


int EvericeCnC_GetInt(const char[] key, int defaultValue)
{
    char value[64];

    if (!Everice_ReadFlatSetting(
        EVERICE_CNC_CONFIG_FILE,
        key,
        value,
        sizeof(value)
    ))
    {
        return defaultValue;
    }

    return StringToInt(value);
}

float EvericeCnC_GetFloat(const char[] key, float defaultValue)
{
    char value[64];

    if (!Everice_ReadFlatSetting(
        EVERICE_CNC_CONFIG_FILE,
        key,
        value,
        sizeof(value)
    ))
    {
        return defaultValue;
    }

    return StringToFloat(value);
}

bool EvericeCnC_Toggle01(const char[] key)
{
    int current = EvericeCnC_GetInt(key, 0);
    return Everice_WriteFlatSetting(
        EVERICE_CNC_CONFIG_FILE,
        key,
        current > 0 ? "0" : "1"
    );
}

void EvericeCnC_GetWeaponDisplayName(
    const char[] weapon,
    char[] output,
    int maxlen
)
{
    if (StrEqual(weapon, "Vacuum_imploder"))
        strcopy(output, maxlen, "Vacuum Imploder");
    else if (StrEqual(weapon, "Ion_cannon"))
        strcopy(output, maxlen, "Ion Cannon");
    else if (StrEqual(weapon, "Scud_storm"))
        strcopy(output, maxlen, "Scud Storm");
    else if (StrEqual(weapon, "Cryoshot"))
        strcopy(output, maxlen, "Cryoshot");
    else if (StrEqual(weapon, "Lightning_storm"))
        strcopy(output, maxlen, "Lightning Storm");
    else
        strcopy(output, maxlen, weapon);
}

void EvericeCnC_GetValueText(const char[] key, char[] output, int maxlen)
{
    char settingName[64];
    bool isFloat;
    float minValue;
    float maxValue;
    float smallStep;
    float largeStep;
    float defaultValue;

    if (!EvericeCnC_GetNumericMeta(
        key,
        settingName,
        sizeof(settingName),
        isFloat,
        minValue,
        maxValue,
        smallStep,
        largeStep,
        defaultValue
    ))
    {
        strcopy(output, maxlen, "?");
        return;
    }

    float value = isFloat
        ? EvericeCnC_GetFloat(key, defaultValue)
        : float(EvericeCnC_GetInt(key, RoundToNearest(defaultValue)));

    EvericeCnC_FormatNumber(value, isFloat, output, maxlen);
}

void EvericeCnC_FormatNumber(
    float value,
    bool isFloat,
    char[] output,
    int maxlen
)
{
    if (!isFloat)
    {
        IntToString(RoundToNearest(value), output, maxlen);
        return;
    }

    Format(output, maxlen, "%.3f", value);

    int len = strlen(output);

    while (len > 0 && output[len - 1] == '0')
    {
        output[len - 1] = '\0';
        len--;
    }

    if (len > 0 && output[len - 1] == '.')
        output[len - 1] = '\0';
}

void EvericeCnC_FormatStepLabel(
    const char[] sign,
    float step,
    bool isFloat,
    char[] output,
    int maxlen
)
{
    char stepText[24];
    EvericeCnC_FormatNumber(step, isFloat, stepText, sizeof(stepText));
    Format(output, maxlen, "%s%s", sign, stepText);
}

bool EvericeCnC_GetNumericMeta(
    const char[] key,
    char[] settingName,
    int maxlen,
    bool &isFloat,
    float &minValue,
    float &maxValue,
    float &smallStep,
    float &largeStep,
    float &defaultValue
)
{
    isFloat = false;
    minValue = 0.0;
    maxValue = -1.0;
    smallStep = 1.0;
    largeStep = 5.0;
    defaultValue = 0.0;

    if (StrEqual(key, "Weapon_Cooldown", false))
    {
        strcopy(settingName, maxlen, "Weapon Cooldown");
        smallStep = 5.0;
        largeStep = 15.0;
        defaultValue = 90.0;
        return true;
    }

    if (StrEqual(key, "Vacuum_imploder_interval", false))
    {
        strcopy(settingName, maxlen, "Vacuum Interval");
        isFloat = true;
        minValue = 0.1;
        smallStep = 0.1;
        largeStep = 0.5;
        defaultValue = 0.5;
        return true;
    }

    if (StrEqual(key, "Vacuum_imploder_damage", false))
    {
        strcopy(settingName, maxlen, "Vacuum Damage");
        smallStep = 5.0;
        largeStep = 20.0;
        defaultValue = 80.0;
        return true;
    }

    if (StrEqual(key, "Vacuum_imploder_radius", false))
    {
        strcopy(settingName, maxlen, "Vacuum Radius");
        minValue = 1.0;
        smallStep = 50.0;
        largeStep = 250.0;
        defaultValue = 1000.0;
        return true;
    }

    if (StrEqual(key, "Vacuum_imploder_damage_tick", false))
    {
        strcopy(settingName, maxlen, "Vacuum Damage Tick");
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 10.0;
        return true;
    }

    if (StrEqual(key, "Ion_cannon_damage_radius", false))
    {
        strcopy(settingName, maxlen, "Ion Damage Radius");
        minValue = 1.0;
        smallStep = 50.0;
        largeStep = 250.0;
        defaultValue = 700.0;
        return true;
    }

    if (StrEqual(key, "Ion_cannon_damage", false))
    {
        strcopy(settingName, maxlen, "Ion Damage");
        smallStep = 25.0;
        largeStep = 100.0;
        defaultValue = 400.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_toxin_radius", false))
    {
        strcopy(settingName, maxlen, "SCUD Toxin Radius");
        minValue = 1.0;
        smallStep = 10.0;
        largeStep = 50.0;
        defaultValue = 180.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_toxin_damage", false))
    {
        strcopy(settingName, maxlen, "SCUD Toxin Damage");
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 3.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_missile_radius", false))
    {
        strcopy(settingName, maxlen, "SCUD Missile Radius");
        minValue = 1.0;
        smallStep = 25.0;
        largeStep = 100.0;
        defaultValue = 300.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_damage", false))
    {
        strcopy(settingName, maxlen, "SCUD Damage");
        smallStep = 5.0;
        largeStep = 20.0;
        defaultValue = 50.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_radius", false))
    {
        strcopy(settingName, maxlen, "SCUD Radius");
        minValue = 1.0;
        smallStep = 50.0;
        largeStep = 250.0;
        defaultValue = 800.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_toxin_damage_interval", false))
    {
        strcopy(settingName, maxlen, "SCUD Toxin Interval");
        isFloat = true;
        minValue = 0.1;
        smallStep = 0.1;
        largeStep = 0.5;
        defaultValue = 1.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_missiles", false))
    {
        strcopy(settingName, maxlen, "SCUD Missiles");
        minValue = 1.0;
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 14.0;
        return true;
    }

    if (StrEqual(key, "Scud_storm_toxin_lifetime", false))
    {
        strcopy(settingName, maxlen, "SCUD Toxin Lifetime");
        minValue = 1.0;
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 12.0;
        return true;
    }

    if (StrEqual(key, "Cryoshot_radius", false))
    {
        strcopy(settingName, maxlen, "Cryoshot Radius");
        minValue = 1.0;
        smallStep = 25.0;
        largeStep = 100.0;
        defaultValue = 400.0;
        return true;
    }

    if (StrEqual(key, "Cryoshot_damage", false))
    {
        strcopy(settingName, maxlen, "Cryoshot Damage");
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 1.0;
        return true;
    }

    if (StrEqual(key, "Cryoshot_lifetime", false))
    {
        strcopy(settingName, maxlen, "Cryoshot Lifetime");
        minValue = 1.0;
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 15.0;
        return true;
    }

    if (StrEqual(key, "Cryoshot_damage_interval", false))
    {
        strcopy(settingName, maxlen, "Cryoshot Damage Interval");
        isFloat = true;
        minValue = 0.1;
        smallStep = 0.1;
        largeStep = 0.5;
        defaultValue = 1.0;
        return true;
    }

    if (StrEqual(key, "Lightning_storm_radius", false))
    {
        strcopy(settingName, maxlen, "Lightning Storm Radius");
        minValue = 1.0;
        smallStep = 50.0;
        largeStep = 250.0;
        defaultValue = 950.0;
        return true;
    }

    if (StrEqual(key, "Lightning_storm_damage_radius", false))
    {
        strcopy(settingName, maxlen, "Lightning Damage Radius");
        minValue = 1.0;
        smallStep = 10.0;
        largeStep = 50.0;
        defaultValue = 140.0;
        return true;
    }

    if (StrEqual(key, "Lightning_storm_damage", false))
    {
        strcopy(settingName, maxlen, "Lightning Damage");
        smallStep = 5.0;
        largeStep = 20.0;
        defaultValue = 70.0;
        return true;
    }

    if (StrEqual(key, "Lightning_storm_duration", false))
    {
        strcopy(settingName, maxlen, "Lightning Duration");
        minValue = 1.0;
        smallStep = 1.0;
        largeStep = 5.0;
        defaultValue = 20.0;
        return true;
    }

    if (StrEqual(key, "Lightning_storm_interval", false))
    {
        strcopy(settingName, maxlen, "Lightning Interval");
        isFloat = true;
        minValue = 0.1;
        smallStep = 0.1;
        largeStep = 0.5;
        defaultValue = 0.1;
        return true;
    }

    return false;
}


// >>> HELPER GROUP: Map / Checkpoint Helpers
// MAP / CHECKPOINT HELPERS
// -----------------------------------------------------------------------------

bool RSCP_QueryScript(int activator, const char[] code, char[] output, int maxlen)
{
    output[0] = '\0';

    int script = CreateEntityByName("logic_script");

    if (script == -1)
        return false;

    DispatchKeyValue(script, "targetname", "kirin_rscp_probe");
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

    if (accepted && HasEntProp(script, Prop_Data, "m_iName"))
        GetEntPropString(script, Prop_Data, "m_iName", output, maxlen);

    AcceptEntityInput(script, "Kill");
    return accepted;
}

bool RSCP_IsLoaded()
{
    char result[64];

    if (
        !RSCP_QueryScript(
            0,
            "if((\"rs_cp\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_rscp_ready\");",
            result,
            sizeof(result)
        )
    )
    {
        return KirinVpkGuard_Runtime(KirinVpkGuard_RSCP, false);
    }

    bool runtimeReady = StrEqual(result, "kirin_rscp_ready", false);
    runtimeReady = KirinVpkGuard_Runtime(KirinVpkGuard_RSCP, runtimeReady);
    return Integration_CheckKirinBetter(runtimeReady);
}

bool RSCP_EnsureConfig(int client)
{
    if (FileExists(KIRIN_RSCP_CONFIG_FILE))
        return true;

    if (RSCP_IsLoaded())
    {
        Everice_RunScriptCode(
            client,
            "if((\"rs_cp\" in getroottable()))::rs_cp.save_ems_settings();"
        );
    }

    return FileExists(KIRIN_RSCP_CONFIG_FILE);
}

int RSCP_GetIntSetting(const char[] key, int fallback)
{
    char value[64];

    if (!Everice_ReadFlatSetting(KIRIN_RSCP_CONFIG_FILE, key, value, sizeof(value)))
        return fallback;

    return StringToInt(value);
}

float RSCP_GetFloatSetting(const char[] key, float fallback)
{
    char value[64];

    if (!Everice_ReadFlatSetting(KIRIN_RSCP_CONFIG_FILE, key, value, sizeof(value)))
        return fallback;

    return StringToFloat(value);
}

bool RSCP_GetBoolSetting(const char[] key, bool fallback)
{
    char value[64];

    if (!Everice_ReadFlatSetting(KIRIN_RSCP_CONFIG_FILE, key, value, sizeof(value)))
        return fallback;

    if (StrEqual(value, "true", false) || StrEqual(value, "1", false))
        return true;

    if (StrEqual(value, "false", false) || StrEqual(value, "0", false))
        return false;

    return fallback;
}

bool RSCP_WriteKnownSetting(
    int client,
    const char[] key,
    const char[] value
)
{
    if (!RSCP_EnsureConfig(client))
    {
        CPrintToChat(
            client,
            "{green}[Kirin RSCP] {red}rscp_settings.txt belum tersedia."
        );
        return false;
    }

    if (!Everice_WriteFlatSetting(KIRIN_RSCP_CONFIG_FILE, key, value))
    {
        CPrintToChat(
            client,
            "{green}[Kirin RSCP] {red}Gagal simpan %s.",
            key
        );
        return false;
    }

    // Safe live apply: call only RSCP's own config loader.
    // This does not reload kirin better.vpk or its director scripts.
    if (RSCP_IsLoaded())
    {
        Everice_RunScriptCode(
            client,
            "if((\"rs_cp\" in getroottable()))::rs_cp.load_ems_settings();"
        );
    }

    CPrintToChat(
        client,
        "{green}[Kirin RSCP] {default}%s = {lightgreen}%s",
        key,
        value
    );

    return true;
}

int RSCP_NextIntChoice(int current, const int[] choices, int count)
{
    for (int i = 0; i < count; i++)
    {
        if (choices[i] == current)
            return choices[(i + 1) % count];
    }

    return choices[0];
}

float RSCP_NextFloatChoice(float current, const float[] choices, int count)
{
    for (int i = 0; i < count; i++)
    {
        if (FloatAbs(choices[i] - current) < 0.001)
            return choices[(i + 1) % count];
    }

    return choices[0];
}

void RSCP_WriteInt(int client, const char[] key, int value)
{
    char text[32];
    IntToString(value, text, sizeof(text));
    RSCP_WriteKnownSetting(client, key, text);
}

void RSCP_WriteFloat(int client, const char[] key, float value)
{
    char text[32];
    Format(text, sizeof(text), "%.1f", value);
    RSCP_WriteKnownSetting(client, key, text);
}

void RSCP_ToggleBool(int client, const char[] key, bool fallback)
{
    bool current = RSCP_GetBoolSetting(key, fallback);
    RSCP_WriteKnownSetting(client, key, current ? "false" : "true");
}

bool RSCP_SyncCurrentStocks(int client, bool announce)
{
    if (!RSCP_IsLoaded())
    {
        if (announce)
            CPrintToChat(client, "{green}[Kirin RSCP] {red}Restore Checkpoint VScript belum loaded.");
        return false;
    }

    bool ok = Everice_RunScriptCode(
        client,
        "if((\"rs_cp\" in getroottable()))::rs_cp.stockCurrentRoundToRestoreLibrary();"
    );

    if (announce)
    {
        if (ok)
            CPrintToChat(client, "{green}[Kirin RSCP] {default}Current VScript stocks disync ke Restore Library.");
        else
            CPrintToChat(client, "{green}[Kirin RSCP] {red}Sync stocks gagal.");
    }

    return ok;
}

int RSCP_GetLibraryFlows(
    int client,
    int[] flows,
    int maxFlows,
    bool syncCurrent
)
{
    if (maxFlows <= 0 || !RSCP_IsLoaded())
        return 0;

    if (syncCurrent)
        RSCP_SyncCurrentStocks(client, false);

    char result[256];

    char code[512];
    strcopy(
        code,
        sizeof(code),
        "if((\"rs_cp\" in getroottable())){local l=::rs_cp.getRestoreLibraryList();local s=\"rscp\";local st=(l.len()>24)?l.len()-24:0;for(local i=st;i<l.len();i++){local e=l[i];if((\"bucketFlow\" in e))s+=\"_\"+e.bucketFlow.tointeger();}self.__KeyValueFromString(\"targetname\",s);}"
    );

    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
        return 0;

    if (StrContains(result, "rscp", false) != 0)
        return 0;

    char parts[32][16];
    int partCount = ExplodeString(
        result,
        "_",
        parts,
        sizeof(parts),
        sizeof(parts[])
    );

    int count = 0;

    for (int i = 1; i < partCount && count < maxFlows; i++)
    {
        int flow = StringToInt(parts[i]);
        bool duplicate = false;

        for (int j = 0; j < count; j++)
        {
            if (flows[j] == flow)
            {
                duplicate = true;
                break;
            }
        }

        if (!duplicate)
            flows[count++] = flow;
    }

    // Keep display/order stable even if an old history table was unsorted.
    for (int i = 0; i < count; i++)
    {
        for (int j = i + 1; j < count; j++)
        {
            if (flows[j] < flows[i])
            {
                int temp = flows[i];
                flows[i] = flows[j];
                flows[j] = temp;
            }
        }
    }

    return count;
}

int RSCP_GetLastRestoreFlow(int client)
{
    if (!RSCP_IsLoaded())
        return -1;

    char result[64];

    char code[256];
    strcopy(
        code,
        sizeof(code),
        "if((\"rs_cp\" in getroottable())){self.__KeyValueFromString(\"targetname\",\"rscp_\"+::rs_cp.lastRestoreLibraryBucket.tointeger());}"
    );

    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
        return -1;

    if (StrContains(result, "rscp_", false) != 0)
        return -1;

    ReplaceString(result, sizeof(result), "rscp_", "");
    return StringToInt(result);
}

bool RSCP_RestoreFlow(int client, int flow)
{
    if (!RSCP_IsLoaded())
    {
        CPrintToChat(client, "{green}[Kirin RSCP] {red}Restore Checkpoint VScript belum loaded.");
        return false;
    }

    char code[384];
    Format(
        code,
        sizeof(code),
        "if((\"rs_cp\" in getroottable())){local ok=::rs_cp.restoreFromLibraryBucket(%d);self.__KeyValueFromString(\"targetname\",ok?\"rscp_ok\":\"rscp_fail\");}",
        flow
    );

    char result[64];

    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
        return false;

    if (StrEqual(result, "rscp_ok", false))
    {
        CPrintToChat(
            client,
            "{green}[Kirin RSCP] {default}Restore requested: {olive}Flow %d%%{default}.",
            flow
        );
        return true;
    }

    CPrintToChat(
        client,
        "{green}[Kirin RSCP] {red}Restore Flow %d%% gagal.",
        flow
    );
    return false;
}

bool RSCP_RestoreLatest(int client)
{
    int flows[KIRIN_RSCP_MAX_LIBRARY];
    int count = RSCP_GetLibraryFlows(
        client,
        flows,
        sizeof(flows),
        true
    );

    if (count <= 0)
    {
        CPrintToChat(
            client,
            "{green}[Kirin RSCP] {red}Restore Library masih kosong."
        );
        return false;
    }

    return RSCP_RestoreFlow(client, flows[count - 1]);
}

bool RSCP_RestorePrevious(int client)
{
    if (!RSCP_IsLoaded())
        return false;

    char result[64];

    char code[512];
    strcopy(
        code,
        sizeof(code),
        "if((\"rs_cp\" in getroottable())){local base=::rs_cp.lastRestoreLibraryBucket;local b=(base>=0)?::rs_cp.findPreviousRestoreLibraryBucket(base):-1;if(b>=0&&::rs_cp.restoreFromLibraryBucket(b))self.__KeyValueFromString(\"targetname\",\"rscp_ok_\"+b.tointeger());else self.__KeyValueFromString(\"targetname\",\"rscp_fail\");}"
    );

    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
        return false;

    if (StrContains(result, "rscp_ok_", false) == 0)
    {
        ReplaceString(result, sizeof(result), "rscp_ok_", "");
        int flow = StringToInt(result);

        CPrintToChat(
            client,
            "{green}[Kirin RSCP] {default}Previous Restore: {olive}Flow %d%%{default}.",
            flow
        );
        return true;
    }

    CPrintToChat(
        client,
        "{green}[Kirin RSCP] {red}Tiada previous restore point."
    );
    return false;
}

bool RSCP_IsAutoResumeEnabled(int client)
{
    if (!RSCP_IsLoaded())
        return false;

    char result[64];

    char code[384];
    strcopy(
        code,
        sizeof(code),
        "if((\"rs_cp\" in getroottable())){local gt={};RestoreTable(\"rs_table\",gt);local d=((\"restoreDisabled\" in gt)&&gt.restoreDisabled);SaveTable(\"rs_table\",gt);self.__KeyValueFromString(\"targetname\",d?\"rscp_off\":\"rscp_on\");}"
    );

    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
        return false;

    return StrEqual(result, "rscp_on", false);
}

bool RSCP_SetAutoResume(int client, bool enabled)
{
    if (!RSCP_IsLoaded())
        return false;

    char code[384];
    Format(
        code,
        sizeof(code),
        "if((\"rs_cp\" in getroottable())){local gt={};RestoreTable(\"rs_table\",gt);gt[\"restoreDisabled\"]<-%s;SaveTable(\"rs_table\",gt);::rs_cp.isRestoreDisabled=%s;}",
        enabled ? "false" : "true",
        enabled ? "false" : "true"
    );

    bool ok = Everice_RunScriptCode(client, code);

    if (ok)
    {
        CPrintToChat(
            client,
            "{green}[Kirin RSCP] {default}Auto Resume: %s",
            enabled ? "{lightgreen}ON" : "{red}OFF (Manual Library masih boleh)"
        );
    }

    return ok;
}

void RSCP_PrintIntegrationStatus(int client)
{
    bool loaded = RSCP_IsLoaded();
    bool config = FileExists(KIRIN_RSCP_CONFIG_FILE);

    int flows[KIRIN_RSCP_MAX_LIBRARY];
    int count = loaded
        ? RSCP_GetLibraryFlows(client, flows, sizeof(flows), true)
        : 0;

    CPrintToChat(
        client,
        "{green}[Kirin RSCP] {default}VScript: %s | Config: %s | Library: {olive}%d",
        loaded ? "{lightgreen}READY" : "{red}NOT FOUND",
        config ? "{lightgreen}READY" : "{red}MISSING",
        count
    );

    CPrintToChat(
        client,
        "{green}[Kirin RSCP] {default}Backend: {blue}Kirin Better / restore_checkpoint.nut"
    );

    CPrintToChat(
        client,
        "{green}[Kirin RSCP] {default}Config: {blue}%s",
        KIRIN_RSCP_CONFIG_FILE
    );
}

int MapResume_CountCheckpointSurvivors(int checkpoint)
{
    if (checkpoint < 0 || checkpoint >= g_iMapResumeCount)
        return 0;

    int count = 0;

    for (int c = 0; c < MAPRESUME_MAX_SURVIVOR_CHARS; c++)
    {
        if (g_bMapResumePresent[checkpoint][c])
            count++;
    }

    return count;
}

void MapResume_PrintCheckpointInfo(int client, int checkpoint)
{
    if (
        client < 1 ||
        client > MaxClients ||
        !IsClientInGame(client) ||
        checkpoint < 0 ||
        checkpoint >= g_iMapResumeCount
    )
    {
        return;
    }

    int survivorCount = MapResume_CountCheckpointSurvivors(checkpoint);

    if (g_fMapResumeFlowPct[checkpoint] >= 0.0)
    {
        CPrintToChat(
            client,
            "{green}[Kirin CP] {default}CP {olive}#%d{default} | Flow {blue}%.0f%%{default} | %s | Survivors:%d",
            g_iMapResumeSerial[checkpoint],
            g_fMapResumeFlowPct[checkpoint],
            g_bMapResumeSafe[checkpoint] ? "SAFE" : "MANUAL",
            survivorCount
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{green}[Kirin CP] {default}CP {olive}#%d{default} | Route {blue}%.0f{default} | %s | Survivors:%d",
            g_iMapResumeSerial[checkpoint],
            g_fMapResumeMetric[checkpoint],
            g_bMapResumeSafe[checkpoint] ? "SAFE" : "MANUAL",
            survivorCount
        );
    }

    CPrintToChat(
        client,
        "{green}[Kirin CP] {default}Anchor: {blue}%.0f %.0f %.0f{default}%s",
        g_vMapResumeAnchor[checkpoint][0],
        g_vMapResumeAnchor[checkpoint][1],
        g_vMapResumeAnchor[checkpoint][2],
        g_iMapResumeTargetSerial == g_iMapResumeSerial[checkpoint] ? " | TGT" : ""
    );
}

void MapResume_Init()
{
    // v73.68.28: SourceMod no longer owns checkpoint save/restore.
    // Keep only map history/favourites storage for the Maps menu.
    MapResume_EnsureDataFolders();

    if (g_hMapRecent == null)
        g_hMapRecent = new ArrayList(64);

    if (g_hMapFavorites == null)
        g_hMapFavorites = new ArrayList(64);

    MapResume_ClearMemory();
    MapResume_LoadHistory();
}

void MapResume_EnsureDataFolders()
{
    char kirinDir[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, kirinDir, sizeof(kirinDir), "data/kirin");

    if (!DirExists(kirinDir))
        CreateDirectory(kirinDir, 511);

    char resumeDir[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, resumeDir, sizeof(resumeDir), MAPRESUME_DATA_DIR);

    if (!DirExists(resumeDir))
        CreateDirectory(resumeDir, 511);
}

void MapResume_OnMapStart()
{
    // Manual CP persistence is separate from RSCP.
    // RSCP remains owned entirely by Kirin Better restore_checkpoint.nut.
    char current[64];
    GetCurrentMap(current, sizeof(current));
    MapHistory_AddRecent(current);

    MapResume_ClearMemory();
    strcopy(g_sMapResumeMap, sizeof(g_sMapResumeMap), current);

    if (!g_bMapUseRSCP && g_bMapResumePersist)
        MapResume_LoadPersistent();
}

void MapResume_ClearMemory()
{
    g_iMapResumeCount = 0;
    g_iMapResumeNextSerial = 1;
    g_fMapResumeLastSavedMetric = 0.0;
    g_fMapResumeFallbackTravel = 0.0;
    g_bMapResumeHaveTeamCenter = false;
    g_iMapResumeTargetSerial = 0;

    for (int cp = 0; cp < MAPRESUME_MAX_CHECKPOINTS; cp++)
        MapResume_ClearSlot(cp);
}

void MapResume_ClearSlot(int cp)
{
    if (cp < 0 || cp >= MAPRESUME_MAX_CHECKPOINTS)
        return;

    g_iMapResumeSerial[cp] = 0;
    g_fMapResumeMetric[cp] = 0.0;
    g_fMapResumeFlowPct[cp] = -1.0;
    g_bMapResumeSafe[cp] = false;

    g_vMapResumeAnchor[cp][0] = 0.0;
    g_vMapResumeAnchor[cp][1] = 0.0;
    g_vMapResumeAnchor[cp][2] = 0.0;

    for (int c = 0; c < MAPRESUME_MAX_SURVIVOR_CHARS; c++)
    {
        g_bMapResumePresent[cp][c] = false;
        g_iMapResumeHealth[cp][c] = 0;
        g_fMapResumeTempHealth[cp][c] = 0.0;

        for (int axis = 0; axis < 3; axis++)
        {
            g_vMapResumePos[cp][c][axis] = 0.0;
            g_vMapResumeAng[cp][c][axis] = 0.0;
        }

        for (int slot = 0; slot < MAPRESUME_WEAPON_SLOTS; slot++)
        {
            g_sMapResumeWeapon[cp][c][slot][0] = '\0';
            g_iMapResumeClip[cp][c][slot] = -1;
        }
    }
}

void MapResume_ClearCheckpoints(bool deleteDisk)
{
    MapResume_ClearMemory();

    char current[64];
    GetCurrentMap(current, sizeof(current));
    strcopy(g_sMapResumeMap, sizeof(g_sMapResumeMap), current);

    if (deleteDisk)
    {
        char path[PLATFORM_MAX_PATH];
        MapResume_GetCheckpointPath(path, sizeof(path));

        if (FileExists(path))
            DeleteFile(path);
    }
}

public Action Timer_MapResumeAutoSave(Handle timer, any data)
{
    float center[3];

    if (!MapResume_GetTeamCenter(center))
        return Plugin_Continue;

    if (g_bMapResumeHaveTeamCenter)
    {
        float moved = GetVectorDistance(center, g_vMapResumeLastTeamCenter);

        // Ignore teleport/map-script jumps when building the custom-map
        // fallback route distance.
        if (moved > 1.0 && moved < 1400.0)
            g_fMapResumeFallbackTravel += moved;
    }

    g_vMapResumeLastTeamCenter[0] = center[0];
    g_vMapResumeLastTeamCenter[1] = center[1];
    g_vMapResumeLastTeamCenter[2] = center[2];
    g_bMapResumeHaveTeamCenter = true;

    if (g_eMapResumeMode != MapResume_Auto && g_eMapResumeMode != MapResume_SafeAuto)
        return Plugin_Continue;

    float flowPct;
    float metric = MapResume_GetProgressMetric(flowPct);

    if (metric <= 0.0)
        return Plugin_Continue;

    // First timer sample becomes the baseline. This prevents an instant
    // checkpoint directly outside the starting saferoom on maps whose nav flow
    // already begins at a large value.
    if (g_iMapResumeCount <= 0 && g_fMapResumeLastSavedMetric <= 0.0)
    {
        g_fMapResumeLastSavedMetric = metric;
        return Plugin_Continue;
    }

    float effectiveStep = MapResume_GetEffectiveAutoStep();

    if ((metric - g_fMapResumeLastSavedMetric) < effectiveStep)
        return Plugin_Continue;

    MapResume_SaveCheckpoint(0, false);
    return Plugin_Continue;
}

public void Event_MapResumeMissionLost(Event event, const char[] name, bool dontBroadcast)
{
    if (
        g_iMapResumeCount > 0 &&
        (g_eMapResumeMode == MapResume_Auto || g_eMapResumeMode == MapResume_SafeAuto)
    )
    {
        g_bMapResumePendingRestore = true;

        CPrintToChatAll(
            "{green}[Kirin CP] {default}Team wipe. Resume checkpoint disiapkan untuk round seterusnya."
        );
    }
}

public void Event_MapResumeRoundStart(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bMapResumePendingRestore || g_iMapResumeCount <= 0)
        return;

    CreateTimer(2.5, Timer_MapResumeRestorePending, 0, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_MapResumeRestorePending(Handle timer, any data)
{
    if (!g_bMapResumePendingRestore)
        return Plugin_Stop;

    g_bMapResumePendingRestore = false;

    int checkpoint = MapResume_GetAutoRestoreIndex();

    if (checkpoint >= 0)
        MapResume_RestoreCheckpoint(0, checkpoint);

    return Plugin_Stop;
}

public void Event_MapResumePlayerHurt(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));

    if (
        client >= 1 &&
        client <= MaxClients &&
        IsClientInGame(client) &&
        GetClientTeam(client) == 2
    )
    {
        g_fMapResumeLastCombatTime = GetGameTime();
    }
}

int MapResume_GetAutoRestoreIndex()
{
    if (g_iMapResumeCount <= 0)
        return -1;

    if (g_eMapResumeMode != MapResume_SafeAuto)
        return g_iMapResumeCount - 1;

    for (int i = g_iMapResumeCount - 1; i >= 0; i--)
    {
        if (g_bMapResumeSafe[i])
            return i;
    }

    return g_iMapResumeCount - 1;
}

bool MapResume_SaveCheckpoint(int requester, bool manual)
{
    if (!manual && g_eMapResumeMode == MapResume_Off)
        return false;

    float center[3];

    if (!MapResume_GetTeamCenter(center))
    {
        if (requester > 0)
            CPrintToChat(requester, "{green}[Kirin CP] {default}Tiada survivor valid untuk disimpan.");

        return false;
    }

    bool requireSafe = (!manual && g_eMapResumeMode == MapResume_SafeAuto);
    bool safeNow = MapResume_IsTeamSafe(center);

    if (requireSafe && !safeNow)
        return false;

    int validCount = 0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (MapResume_IsValidSaveClient(client))
            validCount++;
    }

    if (validCount <= 0)
        return false;

    if (g_iMapResumeCount >= g_iMapResumeLimit)
        MapResume_ShiftOldest();

    int cp = g_iMapResumeCount;
    MapResume_ClearSlot(cp);

    float flowPct;
    float metric = MapResume_GetProgressMetric(flowPct);

    g_iMapResumeSerial[cp] = g_iMapResumeNextSerial++;
    g_fMapResumeMetric[cp] = metric;
    g_fMapResumeFlowPct[cp] = flowPct;
    g_bMapResumeSafe[cp] = safeNow;

    g_vMapResumeAnchor[cp][0] = center[0];
    g_vMapResumeAnchor[cp][1] = center[1];
    g_vMapResumeAnchor[cp][2] = center[2];

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!MapResume_IsValidSaveClient(client))
            continue;

        MapResume_CaptureSurvivor(cp, client);
    }

    g_iMapResumeCount++;
    g_fMapResumeLastSavedMetric = metric;

    if (g_bMapResumePersist)
        MapResume_SavePersistent();

    if (flowPct >= 0.0)
    {
        CPrintToChatAll(
            "{green}[Kirin CP] {default}Checkpoint {olive}#%d{default} saved | Flow {blue}%.0f%%{default}.",
            g_iMapResumeSerial[cp],
            flowPct
        );
    }
    else
    {
        CPrintToChatAll(
            "{green}[Kirin CP] {default}Checkpoint {olive}#%d{default} saved | Route {blue}%.0f{default}.",
            g_iMapResumeSerial[cp],
            metric
        );
    }

    MapResume_PlaySound(SOUND_MAP_CP_SAVE);
    return true;
}

void MapResume_CopySlot(int dst, int src)
{
    if (
        dst < 0 ||
        src < 0 ||
        dst >= MAPRESUME_MAX_CHECKPOINTS ||
        src >= MAPRESUME_MAX_CHECKPOINTS
    )
    {
        return;
    }

    g_iMapResumeSerial[dst] = g_iMapResumeSerial[src];
    g_fMapResumeMetric[dst] = g_fMapResumeMetric[src];
    g_fMapResumeFlowPct[dst] = g_fMapResumeFlowPct[src];
    g_bMapResumeSafe[dst] = g_bMapResumeSafe[src];

    for (int axis = 0; axis < 3; axis++)
        g_vMapResumeAnchor[dst][axis] = g_vMapResumeAnchor[src][axis];

    for (int c = 0; c < MAPRESUME_MAX_SURVIVOR_CHARS; c++)
    {
        g_bMapResumePresent[dst][c] = g_bMapResumePresent[src][c];
        g_iMapResumeHealth[dst][c] = g_iMapResumeHealth[src][c];
        g_fMapResumeTempHealth[dst][c] = g_fMapResumeTempHealth[src][c];

        for (int axis = 0; axis < 3; axis++)
        {
            g_vMapResumePos[dst][c][axis] = g_vMapResumePos[src][c][axis];
            g_vMapResumeAng[dst][c][axis] = g_vMapResumeAng[src][c][axis];
        }

        for (int slot = 0; slot < MAPRESUME_WEAPON_SLOTS; slot++)
        {
            strcopy(
                g_sMapResumeWeapon[dst][c][slot],
                64,
                g_sMapResumeWeapon[src][c][slot]
            );
            g_iMapResumeClip[dst][c][slot] = g_iMapResumeClip[src][c][slot];
        }
    }
}

bool MapResume_DeleteCheckpointAt(int checkpoint, bool saveDisk)
{
    if (checkpoint < 0 || checkpoint >= g_iMapResumeCount)
        return false;

    int removedSerial = g_iMapResumeSerial[checkpoint];

    for (int dst = checkpoint; dst < g_iMapResumeCount - 1; dst++)
        MapResume_CopySlot(dst, dst + 1);

    MapResume_ClearSlot(g_iMapResumeCount - 1);
    g_iMapResumeCount--;

    if (g_iMapResumeCount < 0)
        g_iMapResumeCount = 0;

    if (g_iMapResumeTargetSerial == removedSerial)
        g_iMapResumeTargetSerial = 0;

    if (g_iMapResumeCount > 0)
        g_fMapResumeLastSavedMetric = g_fMapResumeMetric[g_iMapResumeCount - 1];
    else
        g_fMapResumeLastSavedMetric = 0.0;

    if (saveDisk && g_bMapResumePersist)
        MapResume_SavePersistent();

    return true;
}

void MapResume_ShiftOldest()
{
    if (g_iMapResumeCount <= 0)
        return;

    int removeIndex = 0;

    // Keep an explicitly selected Resume Target when automatic cleanup happens.
    if (
        g_iMapResumeTargetSerial > 0 &&
        g_iMapResumeCount > 1 &&
        g_iMapResumeSerial[0] == g_iMapResumeTargetSerial
    )
    {
        removeIndex = 1;
    }

    MapResume_DeleteCheckpointAt(removeIndex, false);
}

void MapResume_TrimToLimit()
{
    if (g_iMapResumeLimit < 4)
        g_iMapResumeLimit = 4;
    else if (g_iMapResumeLimit > MAPRESUME_MAX_CHECKPOINTS)
        g_iMapResumeLimit = MAPRESUME_MAX_CHECKPOINTS;

    while (g_iMapResumeCount > g_iMapResumeLimit)
        MapResume_ShiftOldest();

    if (g_bMapResumePersist && g_iMapResumeCount > 0)
        MapResume_SavePersistent();
}

void MapResume_CaptureSurvivor(int cp, int client)
{
    int character = MapResume_GetCharacterIndex(client);

    if (character < 0 || character >= MAPRESUME_MAX_SURVIVOR_CHARS)
        return;

    g_bMapResumePresent[cp][character] = true;

    GetClientAbsOrigin(client, g_vMapResumePos[cp][character]);
    GetClientEyeAngles(client, g_vMapResumeAng[cp][character]);

    g_iMapResumeHealth[cp][character] = GetClientHealth(client);

    if (HasEntProp(client, Prop_Send, "m_healthBuffer"))
        g_fMapResumeTempHealth[cp][character] = GetEntPropFloat(client, Prop_Send, "m_healthBuffer");
    else
        g_fMapResumeTempHealth[cp][character] = 0.0;

    for (int slot = 0; slot < MAPRESUME_WEAPON_SLOTS; slot++)
    {
        g_sMapResumeWeapon[cp][character][slot][0] = '\0';
        g_iMapResumeClip[cp][character][slot] = -1;

        int weapon = GetPlayerWeaponSlot(client, slot);

        if (weapon <= MaxClients || !IsValidEntity(weapon))
            continue;

        GetEntityClassname(
            weapon,
            g_sMapResumeWeapon[cp][character][slot],
            64
        );

        if (HasEntProp(weapon, Prop_Send, "m_iClip1"))
            g_iMapResumeClip[cp][character][slot] = GetEntProp(weapon, Prop_Send, "m_iClip1");
    }
}

int MapResume_FindCheckpointBySerial(int serial)
{
    if (serial <= 0)
        return -1;

    for (int i = 0; i < g_iMapResumeCount; i++)
    {
        if (g_iMapResumeSerial[i] == serial)
            return i;
    }

    return -1;
}

int MapResume_GetResumeRunIndex()
{
    if (g_iMapResumeCount <= 0)
        return -1;

    if (g_iMapResumeTargetSerial > 0)
    {
        int target = MapResume_FindCheckpointBySerial(g_iMapResumeTargetSerial);

        if (target >= 0)
            return target;

        g_iMapResumeTargetSerial = 0;
    }

    return MapResume_GetAutoRestoreIndex();
}

bool MapResume_RestoreLatest(int requester)
{
    int checkpoint = MapResume_GetResumeRunIndex();

    if (checkpoint < 0)
    {
        if (requester > 0)
        {
            CPrintToChat(
                requester,
                "{green}[Kirin CP] {default}Belum ada Manual Checkpoint untuk di-resume."
            );
        }

        return false;
    }

    return MapResume_RestoreCheckpoint(requester, checkpoint);
}

bool MapResume_RestoreCheckpoint(int requester, int checkpoint)
{
    if (checkpoint < 0 || checkpoint >= g_iMapResumeCount)
        return false;

    char current[64];
    GetCurrentMap(current, sizeof(current));

    if (!StrEqual(current, g_sMapResumeMap, false))
    {
        if (requester > 0)
        {
            CPrintToChat(
                requester,
                "{green}[Kirin CP] {default}Checkpoint ini milik map lain: {olive}%s{default}.",
                g_sMapResumeMap
            );
        }

        return false;
    }

    int restored = 0;
    bool used[MAPRESUME_MAX_SURVIVOR_CHARS];

    for (int i = 0; i < MAPRESUME_MAX_SURVIVOR_CHARS; i++)
        used[i] = false;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || GetClientTeam(client) != 2)
            continue;

        if (!IsPlayerAlive(client))
        {
            L4D_RespawnPlayer(client);

            if (!IsPlayerAlive(client))
                continue;
        }

        int character = MapResume_GetCharacterIndex(client);

        if (
            character < 0 ||
            character >= MAPRESUME_MAX_SURVIVOR_CHARS ||
            !g_bMapResumePresent[checkpoint][character] ||
            used[character]
        )
        {
            character = MapResume_FindUnusedCharacter(checkpoint, used);

            if (character < 0)
                continue;
        }

        used[character] = true;

        float velocity[3] = {0.0, 0.0, 0.0};

        TeleportEntity(
            client,
            g_vMapResumePos[checkpoint][character],
            g_vMapResumeAng[checkpoint][character],
            velocity
        );

        if (g_bMapResumeRestoreHealth)
            MapResume_RestoreHealth(client, checkpoint, character);

        if (g_bMapResumeRestoreInventory)
            MapResume_RestoreInventory(client, checkpoint, character);

        restored++;
    }

    if (restored <= 0)
    {
        if (requester > 0)
            CPrintToChat(requester, "{green}[Kirin CP] {default}Tiada survivor dapat di-restore.");

        return false;
    }

    CPrintToChatAll(
        "{green}[Kirin CP] {default}Restored to Checkpoint {olive}#%d{default} | Survivor: {blue}%d{default}.",
        g_iMapResumeSerial[checkpoint],
        restored
    );

    MapResume_PlaySound(SOUND_MAP_CP_RESTORE);
    return true;
}

void MapResume_RestoreHealth(int client, int checkpoint, int character)
{
    int health = g_iMapResumeHealth[checkpoint][character];

    if (health < 1)
        health = 1;

    SetEntityHealth(client, health);

    if (HasEntProp(client, Prop_Send, "m_healthBuffer"))
        SetEntPropFloat(client, Prop_Send, "m_healthBuffer", g_fMapResumeTempHealth[checkpoint][character]);

    if (HasEntProp(client, Prop_Send, "m_healthBufferTime"))
        SetEntPropFloat(client, Prop_Send, "m_healthBufferTime", GetGameTime());

    if (HasEntProp(client, Prop_Send, "m_isIncapacitated"))
        SetEntProp(client, Prop_Send, "m_isIncapacitated", 0);

    if (HasEntProp(client, Prop_Send, "m_isHangingFromLedge"))
        SetEntProp(client, Prop_Send, "m_isHangingFromLedge", 0);
}

void MapResume_RestoreInventory(int client, int checkpoint, int character)
{
    for (int slot = 0; slot < MAPRESUME_WEAPON_SLOTS; slot++)
    {
        char classname[64];
        strcopy(
            classname,
            sizeof(classname),
            g_sMapResumeWeapon[checkpoint][character][slot]
        );

        if (classname[0] == '\0')
            continue;

        // A bare weapon_melee classname does not preserve the melee script name.
        // Keep the player's current melee instead of replacing it with a random
        // melee weapon.
        if (slot == 1 && StrEqual(classname, "weapon_melee", false))
            continue;

        int current = GetPlayerWeaponSlot(client, slot);

        if (current > MaxClients && IsValidEntity(current))
        {
            RemovePlayerItem(client, current);
            AcceptEntityInput(current, "Kill");
        }

        int weapon = GivePlayerItem(client, classname);

        if (
            weapon > MaxClients &&
            IsValidEntity(weapon) &&
            g_iMapResumeClip[checkpoint][character][slot] >= 0 &&
            HasEntProp(weapon, Prop_Send, "m_iClip1")
        )
        {
            SetEntProp(
                weapon,
                Prop_Send,
                "m_iClip1",
                g_iMapResumeClip[checkpoint][character][slot]
            );
        }
    }
}

int MapResume_FindUnusedCharacter(int checkpoint, bool used[MAPRESUME_MAX_SURVIVOR_CHARS])
{
    for (int c = 0; c < MAPRESUME_MAX_SURVIVOR_CHARS; c++)
    {
        if (g_bMapResumePresent[checkpoint][c] && !used[c])
            return c;
    }

    return -1;
}

int MapResume_GetCharacterIndex(int client)
{
    if (
        client < 1 ||
        client > MaxClients ||
        !IsClientInGame(client) ||
        GetClientTeam(client) != 2
    )
    {
        return -1;
    }

    if (HasEntProp(client, Prop_Send, "m_survivorCharacter"))
    {
        int character = GetEntProp(client, Prop_Send, "m_survivorCharacter");

        if (character >= 0 && character < MAPRESUME_MAX_SURVIVOR_CHARS)
            return character;
    }

    return -1;
}

bool MapResume_IsValidSaveClient(int client)
{
    if (
        client < 1 ||
        client > MaxClients ||
        !IsClientInGame(client) ||
        GetClientTeam(client) != 2 ||
        !IsPlayerAlive(client)
    )
    {
        return false;
    }

    MoveType moveType = GetEntityMoveType(client);

    if (moveType == MOVETYPE_LADDER || moveType == MOVETYPE_NOCLIP)
        return false;

    if (HasEntProp(client, Prop_Send, "m_isIncapacitated"))
    {
        if (GetEntProp(client, Prop_Send, "m_isIncapacitated") != 0)
            return false;
    }

    if (HasEntProp(client, Prop_Send, "m_isHangingFromLedge"))
    {
        if (GetEntProp(client, Prop_Send, "m_isHangingFromLedge") != 0)
            return false;
    }

    static const char pinProps[][] =
    {
        "m_tongueOwner",
        "m_pounceAttacker",
        "m_jockeyAttacker",
        "m_pummelAttacker",
        "m_carryAttacker"
    };

    for (int i = 0; i < sizeof(pinProps); i++)
    {
        if (!HasEntProp(client, Prop_Send, pinProps[i]))
            continue;

        int attacker = GetEntPropEnt(client, Prop_Send, pinProps[i]);

        if (attacker > 0)
            return false;
    }

    return true;
}

bool MapResume_GetTeamCenter(float center[3])
{
    center[0] = 0.0;
    center[1] = 0.0;
    center[2] = 0.0;

    int count = 0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!MapResume_IsValidSaveClient(client))
            continue;

        float pos[3];
        GetClientAbsOrigin(client, pos);

        center[0] += pos[0];
        center[1] += pos[1];
        center[2] += pos[2];
        count++;
    }

    if (count <= 0)
        return false;

    center[0] /= float(count);
    center[1] /= float(count);
    center[2] /= float(count);
    return true;
}

bool MapResume_IsTeamSafe(const float center[3])
{
    if ((GetGameTime() - g_fMapResumeLastCombatTime) < g_fMapResumeCombatDelay)
        return false;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (
            !IsClientInGame(client) ||
            GetClientTeam(client) != 3 ||
            !IsPlayerAlive(client)
        )
        {
            continue;
        }

        float infectedPos[3];
        GetClientAbsOrigin(client, infectedPos);

        if (GetVectorDistance(center, infectedPos) < g_fMapResumeSafeRadius)
            return false;
    }

    return true;
}

float MapResume_GetEffectiveAutoStep()
{
    // A manual value always wins. Keep the supported range predictable.
    if (g_fMapResumeStep > 0.0)
    {
        if (g_fMapResumeStep > 2000.0)
            return 2000.0;

        return g_fMapResumeStep;
    }

    // 0 = Adaptive. Use roughly 7.5% of the map's nav Flow length, but clamp
    // it so short campaigns still create checkpoints and very long maps do
    // not create them too far apart.
    float maxFlow = L4D2Direct_GetMapMaxFlowDistance();

    if (maxFlow > 1.0)
    {
        float adaptive = maxFlow * 0.075;

        if (adaptive < 150.0)
            adaptive = 150.0;
        else if (adaptive > 650.0)
            adaptive = 650.0;

        return adaptive;
    }

    // Custom maps without reliable nav Flow use the travel-distance fallback.
    return 250.0;
}

float MapResume_GetProgressMetric(float &flowPct)
{
    float bestFlow = 0.0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!MapResume_IsValidSaveClient(client))
            continue;

        float flow = L4D2Direct_GetFlowDistance(client);

        if (flow > bestFlow)
            bestFlow = flow;
    }

    float maxFlow = L4D2Direct_GetMapMaxFlowDistance();

    if (bestFlow > 0.0 && maxFlow > 1.0)
    {
        flowPct = (bestFlow / maxFlow) * 100.0;

        if (flowPct < 0.0)
            flowPct = 0.0;
        else if (flowPct > 100.0)
            flowPct = 100.0;

        return bestFlow;
    }

    // Some custom campaigns have incomplete/no nav flow. In that case keep a
    // lightweight travel-distance metric built from the survivor team center.
    flowPct = -1.0;
    return g_fMapResumeFallbackTravel;
}

void MapResume_PlaySound(const char[] sample)
{
    if (!g_bMapResumeSound)
        return;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && !IsFakeClient(client))
            EmitSoundToClient(client, sample);
    }
}

void MapResume_GetCheckpointPath(char[] output, int maxlen)
{
    char map[64];

    if (g_sMapResumeMap[0] != '\0')
        strcopy(map, sizeof(map), g_sMapResumeMap);
    else
        GetCurrentMap(map, sizeof(map));

    BuildPath(
        Path_SM,
        output,
        maxlen,
        "data/kirin/map_resume/%s.cfg",
        map
    );
}

void MapResume_VectorToString(const float vec[3], char[] output, int maxlen)
{
    Format(output, maxlen, "%.3f %.3f %.3f", vec[0], vec[1], vec[2]);
}

void MapResume_SavePersistent()
{
    if (!g_bMapResumePersist || g_sMapResumeMap[0] == '\0')
        return;

    MapResume_EnsureDataFolders();

    char path[PLATFORM_MAX_PATH];
    MapResume_GetCheckpointPath(path, sizeof(path));

    KeyValues kv = new KeyValues("KirinMapResume");
    kv.SetString("map", g_sMapResumeMap);
    kv.SetNum("count", g_iMapResumeCount);
    kv.SetNum("next_serial", g_iMapResumeNextSerial);
    kv.SetNum("resume_target_serial", g_iMapResumeTargetSerial);

    kv.JumpToKey("checkpoints", true);

    for (int cp = 0; cp < g_iMapResumeCount; cp++)
    {
        char section[24];
        Format(section, sizeof(section), "cp_%d", cp);

        kv.JumpToKey(section, true);
        kv.SetNum("serial", g_iMapResumeSerial[cp]);
        kv.SetFloat("metric", g_fMapResumeMetric[cp]);
        kv.SetFloat("flow_pct", g_fMapResumeFlowPct[cp]);
        kv.SetNum("safe", g_bMapResumeSafe[cp] ? 1 : 0);

        char vectorText[128];
        MapResume_VectorToString(g_vMapResumeAnchor[cp], vectorText, sizeof(vectorText));
        kv.SetString("anchor", vectorText);

        for (int c = 0; c < MAPRESUME_MAX_SURVIVOR_CHARS; c++)
        {
            char key[64];

            Format(key, sizeof(key), "c%d_present", c);
            kv.SetNum(key, g_bMapResumePresent[cp][c] ? 1 : 0);

            if (!g_bMapResumePresent[cp][c])
                continue;

            Format(key, sizeof(key), "c%d_pos", c);
            MapResume_VectorToString(g_vMapResumePos[cp][c], vectorText, sizeof(vectorText));
            kv.SetString(key, vectorText);

            Format(key, sizeof(key), "c%d_ang", c);
            MapResume_VectorToString(g_vMapResumeAng[cp][c], vectorText, sizeof(vectorText));
            kv.SetString(key, vectorText);

            Format(key, sizeof(key), "c%d_health", c);
            kv.SetNum(key, g_iMapResumeHealth[cp][c]);

            Format(key, sizeof(key), "c%d_temp", c);
            kv.SetFloat(key, g_fMapResumeTempHealth[cp][c]);

            for (int slot = 0; slot < MAPRESUME_WEAPON_SLOTS; slot++)
            {
                Format(key, sizeof(key), "c%d_w%d", c, slot);
                kv.SetString(key, g_sMapResumeWeapon[cp][c][slot]);

                Format(key, sizeof(key), "c%d_clip%d", c, slot);
                kv.SetNum(key, g_iMapResumeClip[cp][c][slot]);
            }
        }

        kv.GoBack();
    }

    kv.GoBack();
    kv.ExportToFile(path);
    delete kv;
}

bool MapResume_StringToVector(const char[] textValue, float vec[3])
{
    char parts[3][32];

    if (ExplodeString(textValue, " ", parts, 3, 32) != 3)
        return false;

    vec[0] = StringToFloat(parts[0]);
    vec[1] = StringToFloat(parts[1]);
    vec[2] = StringToFloat(parts[2]);
    return true;
}

bool MapResume_LoadPersistent()
{
    if (!g_bMapResumePersist || g_sMapResumeMap[0] == '\0')
        return false;

    char path[PLATFORM_MAX_PATH];
    MapResume_GetCheckpointPath(path, sizeof(path));

    if (!FileExists(path))
        return false;

    KeyValues kv = new KeyValues("KirinMapResume");

    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return false;
    }

    char savedMap[64];
    kv.GetString("map", savedMap, sizeof(savedMap), "");

    if (savedMap[0] == '\0' || !StrEqual(savedMap, g_sMapResumeMap, false))
    {
        delete kv;
        return false;
    }

    int savedCount = kv.GetNum("count", 0);

    if (savedCount < 0)
        savedCount = 0;
    else if (savedCount > MAPRESUME_MAX_CHECKPOINTS)
        savedCount = MAPRESUME_MAX_CHECKPOINTS;

    MapResume_ClearMemory();
    strcopy(g_sMapResumeMap, sizeof(g_sMapResumeMap), savedMap);

    int savedNextSerial = kv.GetNum("next_serial", 1);
    int savedTargetSerial = kv.GetNum("resume_target_serial", 0);
    int loaded = 0;
    int highestSerial = 0;

    if (savedCount > 0 && kv.JumpToKey("checkpoints", false))
    {
        for (int cp = 0; cp < savedCount; cp++)
        {
            char section[24];
            Format(section, sizeof(section), "cp_%d", cp);

            if (!kv.JumpToKey(section, false))
                break;

            MapResume_ClearSlot(cp);

            g_iMapResumeSerial[cp] = kv.GetNum("serial", cp + 1);
            g_fMapResumeMetric[cp] = kv.GetFloat("metric", 0.0);
            g_fMapResumeFlowPct[cp] = kv.GetFloat("flow_pct", -1.0);
            g_bMapResumeSafe[cp] = (kv.GetNum("safe", 0) != 0);

            if (g_iMapResumeSerial[cp] > highestSerial)
                highestSerial = g_iMapResumeSerial[cp];

            char vectorText[128];
            kv.GetString("anchor", vectorText, sizeof(vectorText), "");
            MapResume_StringToVector(vectorText, g_vMapResumeAnchor[cp]);

            for (int c = 0; c < MAPRESUME_MAX_SURVIVOR_CHARS; c++)
            {
                char key[64];

                Format(key, sizeof(key), "c%d_present", c);
                g_bMapResumePresent[cp][c] = (kv.GetNum(key, 0) != 0);

                if (!g_bMapResumePresent[cp][c])
                    continue;

                Format(key, sizeof(key), "c%d_pos", c);
                kv.GetString(key, vectorText, sizeof(vectorText), "");
                MapResume_StringToVector(vectorText, g_vMapResumePos[cp][c]);

                Format(key, sizeof(key), "c%d_ang", c);
                kv.GetString(key, vectorText, sizeof(vectorText), "");
                MapResume_StringToVector(vectorText, g_vMapResumeAng[cp][c]);

                Format(key, sizeof(key), "c%d_health", c);
                g_iMapResumeHealth[cp][c] = kv.GetNum(key, 1);

                Format(key, sizeof(key), "c%d_temp", c);
                g_fMapResumeTempHealth[cp][c] = kv.GetFloat(key, 0.0);

                for (int slot = 0; slot < MAPRESUME_WEAPON_SLOTS; slot++)
                {
                    Format(key, sizeof(key), "c%d_w%d", c, slot);
                    kv.GetString(
                        key,
                        g_sMapResumeWeapon[cp][c][slot],
                        64,
                        ""
                    );

                    Format(key, sizeof(key), "c%d_clip%d", c, slot);
                    g_iMapResumeClip[cp][c][slot] = kv.GetNum(key, -1);
                }
            }

            loaded++;
            kv.GoBack();
        }

        kv.GoBack();
    }

    delete kv;

    g_iMapResumeCount = loaded;

    if (savedNextSerial <= highestSerial)
        savedNextSerial = highestSerial + 1;

    if (savedNextSerial < 1)
        savedNextSerial = 1;

    g_iMapResumeNextSerial = savedNextSerial;
    g_iMapResumeTargetSerial = savedTargetSerial;

    if (
        g_iMapResumeTargetSerial > 0 &&
        MapResume_FindCheckpointBySerial(g_iMapResumeTargetSerial) < 0
    )
    {
        g_iMapResumeTargetSerial = 0;
    }

    if (g_iMapResumeCount > 0)
        g_fMapResumeLastSavedMetric = g_fMapResumeMetric[g_iMapResumeCount - 1];
    else
        g_fMapResumeLastSavedMetric = 0.0;

    g_bMapResumePendingRestore = false;
    return (g_iMapResumeCount > 0);
}

void MapResume_LoadHistory()
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), MAPRESUME_HISTORY_FILE);

    if (!FileExists(path))
        return;

    KeyValues kv = new KeyValues("KirinMapHistory");

    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return;
    }

    int mode = kv.GetNum("resume_mode", view_as<int>(MapResume_Manual));

    if (mode < 0 || mode > 4)
        mode = view_as<int>(MapResume_Manual);

    g_eMapResumeMode = view_as<MapResumeMode>(mode);
    g_bMapUseRSCP = (kv.GetNum("use_rscp", 0) != 0);
    g_bMapResumeRestoreHealth = (kv.GetNum("restore_health", 1) != 0);
    g_bMapResumeRestoreInventory = (kv.GetNum("restore_inventory", 1) != 0);
    g_bMapResumeSound = (kv.GetNum("sound", 1) != 0);
    g_bMapResumePersist = (kv.GetNum("persist", 1) != 0);
    g_fMapResumeStep = kv.GetFloat("auto_step", 0.0);
    g_fMapResumeCombatDelay = kv.GetFloat("combat_delay", 5.0);
    g_fMapResumeSafeRadius = kv.GetFloat("safe_radius", 700.0);
    g_iMapResumeLimit = kv.GetNum("checkpoint_limit", MAPRESUME_MAX_CHECKPOINTS);

    if (g_fMapResumeStep < 0.0)
        g_fMapResumeStep = 0.0;
    else if (g_fMapResumeStep > 2000.0)
        g_fMapResumeStep = 2000.0;

    if (g_fMapResumeCombatDelay < 1.0)
        g_fMapResumeCombatDelay = 5.0;

    if (g_fMapResumeSafeRadius < 100.0)
        g_fMapResumeSafeRadius = 700.0;

    if (g_iMapResumeLimit < 4 || g_iMapResumeLimit > MAPRESUME_MAX_CHECKPOINTS)
        g_iMapResumeLimit = MAPRESUME_MAX_CHECKPOINTS;

    if (g_hMapRecent != null)
        g_hMapRecent.Clear();

    if (g_hMapFavorites != null)
        g_hMapFavorites.Clear();

    char key[32], map[64];

    for (int i = 0; i < 8; i++)
    {
        Format(key, sizeof(key), "recent_%d", i);
        kv.GetString(key, map, sizeof(map), "");

        if (map[0] != '\0' && g_hMapRecent != null)
            g_hMapRecent.PushString(map);
    }

    for (int i = 0; i < 24; i++)
    {
        Format(key, sizeof(key), "favorite_%d", i);
        kv.GetString(key, map, sizeof(map), "");

        if (map[0] != '\0' && g_hMapFavorites != null)
            g_hMapFavorites.PushString(map);
    }

    delete kv;
}

void MapResume_SaveHistory()
{
    MapResume_EnsureDataFolders();

    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), MAPRESUME_HISTORY_FILE);

    KeyValues kv = new KeyValues("KirinMapHistory");
    kv.SetNum("resume_mode", view_as<int>(g_eMapResumeMode));
    kv.SetNum("use_rscp", g_bMapUseRSCP ? 1 : 0);
    kv.SetNum("restore_health", g_bMapResumeRestoreHealth ? 1 : 0);
    kv.SetNum("restore_inventory", g_bMapResumeRestoreInventory ? 1 : 0);
    kv.SetNum("sound", g_bMapResumeSound ? 1 : 0);
    kv.SetNum("persist", g_bMapResumePersist ? 1 : 0);
    kv.SetFloat("auto_step", g_fMapResumeStep);
    kv.SetFloat("combat_delay", g_fMapResumeCombatDelay);
    kv.SetFloat("safe_radius", g_fMapResumeSafeRadius);
    kv.SetNum("checkpoint_limit", g_iMapResumeLimit);

    char key[32], map[64];

    if (g_hMapRecent != null)
    {
        int recentCount = g_hMapRecent.Length;

        if (recentCount > 8)
            recentCount = 8;

        for (int i = 0; i < recentCount; i++)
        {
            g_hMapRecent.GetString(i, map, sizeof(map));
            Format(key, sizeof(key), "recent_%d", i);
            kv.SetString(key, map);
        }
    }

    if (g_hMapFavorites != null)
    {
        int favCount = g_hMapFavorites.Length;

        if (favCount > 24)
            favCount = 24;

        for (int i = 0; i < favCount; i++)
        {
            g_hMapFavorites.GetString(i, map, sizeof(map));
            Format(key, sizeof(key), "favorite_%d", i);
            kv.SetString(key, map);
        }
    }

    kv.ExportToFile(path);
    delete kv;
}

void MapHistory_AddRecent(const char[] map)
{
    if (map[0] == '\0' || g_hMapRecent == null)
        return;

    for (int i = g_hMapRecent.Length - 1; i >= 0; i--)
    {
        char existing[64];
        g_hMapRecent.GetString(i, existing, sizeof(existing));

        if (StrEqual(existing, map, false))
            g_hMapRecent.Erase(i);
    }

    g_hMapRecent.PushString(map);

    while (g_hMapRecent.Length > 8)
        g_hMapRecent.Erase(0);

    MapResume_SaveHistory();
}

bool MapHistory_IsFavorite(const char[] map)
{
    if (g_hMapFavorites == null)
        return false;

    for (int i = 0; i < g_hMapFavorites.Length; i++)
    {
        char existing[64];
        g_hMapFavorites.GetString(i, existing, sizeof(existing));

        if (StrEqual(existing, map, false))
            return true;
    }

    return false;
}

void MapHistory_ToggleFavorite(const char[] map)
{
    if (g_hMapFavorites == null || map[0] == '\0')
        return;

    for (int i = 0; i < g_hMapFavorites.Length; i++)
    {
        char existing[64];
        g_hMapFavorites.GetString(i, existing, sizeof(existing));

        if (StrEqual(existing, map, false))
        {
            g_hMapFavorites.Erase(i);
            MapResume_SaveHistory();
            return;
        }
    }

    g_hMapFavorites.PushString(map);
    MapResume_SaveHistory();
}

void Map_GetDisplayName(const char[] map, char[] output, int maxlen)
{
    for (int i = 0; i < sizeof(g_sOfficialMapCodes); i++)
    {
        if (StrEqual(g_sOfficialMapCodes[i], map, false))
        {
            strcopy(output, maxlen, g_sOfficialMapNames[i]);
            return;
        }
    }

    strcopy(output, maxlen, map);
}

bool Map_GetRandomOfficial(int chapterType, int game, char[] output, int maxlen)
{
    int candidates[64];
    int count = 0;

    for (int i = 0; i < sizeof(g_sOfficialMapCodes); i++)
    {
        if (chapterType >= 0 && g_iOfficialMapType[i] != chapterType)
            continue;

        if (game > 0 && g_iOfficialMapGame[i] != game)
            continue;

        candidates[count++] = i;
    }

    if (count <= 0)
        return false;

    int pick = candidates[GetURandomInt() % count];
    strcopy(output, maxlen, g_sOfficialMapCodes[pick]);
    return true;
}

void Map_GetCampaignPrefix(const char[] map, char[] output, int maxlen)
{
    strcopy(output, maxlen, map);

    int pos = FindCharInString(output, 'm');

    if (pos >= 0)
        output[pos] = '\0';
}

bool Map_GetAdjacentChapter(const char[] current, int direction, char[] output, int maxlen)
{
    int found = -1;

    for (int i = 0; i < sizeof(g_sOfficialMapCodes); i++)
    {
        if (StrEqual(g_sOfficialMapCodes[i], current, false))
        {
            found = i;
            break;
        }
    }

    if (found < 0)
        return false;

    int next = found + direction;

    if (next < 0 || next >= sizeof(g_sOfficialMapCodes))
        return false;

    char currentPrefix[16], nextPrefix[16];
    Map_GetCampaignPrefix(g_sOfficialMapCodes[found], currentPrefix, sizeof(currentPrefix));
    Map_GetCampaignPrefix(g_sOfficialMapCodes[next], nextPrefix, sizeof(nextPrefix));

    if (!StrEqual(currentPrefix, nextPrefix, false))
        return false;

    strcopy(output, maxlen, g_sOfficialMapCodes[next]);
    return true;
}

void Map_ChangeTo(const char[] map)
{
    if (map[0] == '\0')
        return;

    char display[96];
    Map_GetDisplayName(map, display, sizeof(display));

    MapHistory_AddRecent(map);

    CPrintToChatAll(
        "{green}[Kirin Map] {default}Menukar map ke {olive}%s{default} ({blue}%s{default})...",
        display,
        map
    );

    ServerCommand("changelevel %s", map);
}


// >>> HELPER GROUP: Map Chat Config Helper
// MAP CHAT CONFIG HELPER
