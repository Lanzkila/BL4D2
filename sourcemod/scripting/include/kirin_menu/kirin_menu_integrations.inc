#if defined _kirin_menu_integrations_included
    #endinput
#endif
#define _kirin_menu_integrations_included

#pragma semicolon 1
#pragma newdecls required

// ============================================================================
// KIRIN INTEGRATION STABILITY - DEDICATED MODULE
// SP -> VPK runtime registry/latch + SP -> SP live command/native/CVar checks.
// Keep this module isolated when updating menus so availability detection cannot
// silently regress back to FileExists()-only checks.
// ============================================================================

// -----------------------------------------------------------------------------
// INTEGRATION STABILITY REGISTRY
// One source of truth for fragile Kirin All / Kirin Crash VScript bridges.
// Stability Guard v2 also protects every known SP->VPK runtime frontend and
// centralizes live SP->SP command/native/CVar checks.
// Menus call the legacy wrapper names, but those wrappers now route here.
// This prevents a future menu rework from silently falling back to FileExists()
// only and turning a working integration white/MISSING.
// -----------------------------------------------------------------------------
enum KirinIntegrationId
{
    KirinIntegration_GnomeTurret = 0,
    KirinIntegration_TurretCore,
    KirinIntegration_SuperShove,
    KirinIntegration_UndeadSurvivors,
    KirinIntegration_CrashTurret,
    KirinIntegration_SelfieCamera,
    KirinIntegration_Count
};

enum KirinIntegrationState
{
    KirinIntegrationState_Unknown = 0,
    KirinIntegrationState_Missing,
    KirinIntegrationState_File,
    KirinIntegrationState_Runtime
};

KirinIntegrationState g_eKirinIntegrationState[KirinIntegration_Count];
float g_fKirinIntegrationNextProbe[KirinIntegration_Count];
int g_iKirinIntegrationIncludeAttempts[KirinIntegration_Count];

// Additional runtime latches for VPK integrations whose lifecycle is owned by
// another addon. Once a UNIQUE runtime signature is seen on the current map,
// Kirin Menu keeps that integration READY until the next map. This prevents a
// one-frame / late-load probe failure from turning a working menu white.
enum KirinVpkGuardId
{
    KirinVpkGuard_EvericeSuperTanks = 0,
    KirinVpkGuard_CrazyJockeys,
    KirinVpkGuard_StrongUncommon,
    KirinVpkGuard_KirinCrashCore,
    KirinVpkGuard_CnCSuperweapons,
    KirinVpkGuard_GuardCat,
    KirinVpkGuard_RSCP,
    KirinVpkGuard_UniversalDownpour,
    KirinVpkGuard_GasPour,
    KirinVpkGuard_Count
};

bool g_bKirinVpkRuntimeSeen[KirinVpkGuard_Count];
int g_iEvericeBootstrapAttempts = 0;


// Legacy display wrappers routed into the central registry.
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

// Map-load warmup/recheck for fragile external bridges.
public Action Timer_KirinIntegrationWarmup(Handle timer, any data)
{
    // Existing Kirin All / Kirin Crash registry entries. Safe IncludeScript
    // recovery remains bounded by their own 3-attempt guard.
    GnomeTurretIntegration_IsLoaded();
    TurretCoreIntegration_IsLoaded();
    SuperShoveIntegration_IsLoaded();
    UndeadSurvivorsIntegration_IsLoaded();
    KirinCrashAddon_FilePresent(KIRIN_CRASH_TURRET_SCRIPT);
    KirinCrashAddon_FilePresent(KIRIN_CRASH_SELFIE_SCRIPT);

    // Other SP -> VPK bridges use runtime-only warmup/latching. No settings,
    // spawn functions or destructive commands are executed here.
    Everice_IsLoaded();
    CrazyJockey_IsLoaded();
    StrongUncommon_RuntimeReady();
    KirinCrash_IsLoaded();
    EvericeCnC_IsLoaded();
    GuardCat_IsLoaded();
    RSCP_IsLoaded();
    UniversalDownpour_IsLoaded();
    GasPour_IsLoaded();
    KirinUncommon_RuntimeReady(true);

    return Plugin_Stop;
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



// Kirin Crash compatibility availability wrapper is centralized here too.
bool KirinCrashAddon_FilePresent(const char[] path)
{
    // Keep the old helper name for compatibility with existing menu code, but
    // do not make availability depend on FileExists() alone. VPK-internal files
    // can be invisible to SourceMod while their VScript runtime is already live.
    if (StrEqual(path, KIRIN_CRASH_TURRET_SCRIPT, false))
        return KirinIntegration_IsAvailable(KirinIntegration_CrashTurret);

    if (StrEqual(path, KIRIN_CRASH_SELFIE_SCRIPT, false))
        return KirinIntegration_IsAvailable(KirinIntegration_SelfieCamera);

    return FileExists(path, true);
}
