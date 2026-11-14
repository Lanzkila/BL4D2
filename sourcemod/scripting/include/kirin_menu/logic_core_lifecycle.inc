// ============================================================================

// BLOCK 3 - LOGIC / COMMANDS / EVENTS / HOOKS
// ============================================================================
// -----------------------------------------------------------------------------
// 00. CORE / PLUGIN LIFECYCLE / SHARED ROUTERS
// -----------------------------------------------------------------------------

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
    MarkNativeAsOptional("Lamp_ShowMenu");
    MarkNativeAsOptional("GunCabinet_ShowMenu");
    MarkNativeAsOptional("FlareGun_ShowMenu");

    RegPluginLibrary("kirin_safezone_core");

    // Dipanggil oleh Lamp.sp apabila Back dari menu utama Lamp.
    CreateNative("Kirin_ShowWorldEvents", Native_KirinShowWorldEvents);

    // Dipanggil oleh Gun Cabinet.sp apabila Back dari menu Spawn Cabinet original.
    CreateNative("Kirin_ShowGunCabinetMenu", Native_KirinShowGunCabinetMenu);

    // Dipanggil oleh Flare Gun.sp apabila Back dari menu sm_flaregun original.
    CreateNative("Kirin_ShowFlareGunMenu", Native_KirinShowFlareGunMenu);

    // Public API retained for third-party compatibility. Kirin's own
    // Mark/Auto/Random implementation is compiled into this plugin directly.
    CreateNative("KirinSafezone_GetApiVersion", Native_KirinSafezoneGetApiVersion);
    CreateNative("KirinSafezone_OpenMenu", Native_KirinSafezoneOpenMenu);
    CreateNative("KirinSafezone_GetSnapshot", Native_KirinSafezoneGetSnapshot);
    CreateNative("KirinSafezone_ApplySnapshot", Native_KirinSafezoneApplySnapshot);
    CreateNative("KirinSafezone_ApplyPresetAt", Native_KirinSafezoneApplyPresetAt);
    CreateNative("KirinSafezone_Preview", Native_KirinSafezonePreview);
    CreateNative("KirinSafezone_GetCoreName", Native_KirinSafezoneGetCoreName);
    CreateNative("KirinSafezone_GetPresetName", Native_KirinSafezoneGetPresetName);
    CreateNative("KirinSafezone_IsCoreValid", Native_KirinSafezoneIsCoreValid);

    return APLRes_Success;
}

public any Native_KirinShowWorldEvents(Handle plugin, int numParams)
{
    int client = GetNativeCell(1);

    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    Menu_WorldEvents(client);
    return true;
}


public any Native_KirinShowGunCabinetMenu(Handle plugin, int numParams)
{
    int client = GetNativeCell(1);

    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    Menu_GunCabinetManager(client);
    return true;
}


public any Native_KirinShowFlareGunMenu(Handle plugin, int numParams)
{
    int client = GetNativeCell(1);

    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    // Back from the ORIGINAL Flare Gun menu returns one step only:
    // Menu Flare Gun -> Flare Gun Type.
    Menu_FlareGunType(client);
    return true;
}

// ---------------------------------------------------------------------------
// Direct internal API used by the compiled-in Marks / Auto / Random module.
// The public natives below remain available for backward compatibility, but
// Kirin Menu itself no longer depends on a second plugin or native load order.
// ---------------------------------------------------------------------------
int KszCore_GetApiVersion()
{
    return KIRIN_SAFEZONE_API_VERSION;
}

bool KszCore_OpenMenu(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;
    SafezoneMenu(client);
    return true;
}

bool KszCore_GetSnapshot(
    float origin[3],
    int &core,
    int &preset,
    int &effects,
    float &radius,
    float &height,
    float &duration,
    float &integrity,
    int &visual,
    int &flags,
    float &windYaw
)
{
    SafezoneCopyPosition(g_vSafeZoneCenter, origin);
    SafezoneCoreSyncLegacyPrimary();
    core = g_iSafezoneMode;
    preset = g_iSafezonePreset;
    effects = g_iSafezoneExtraEffects;
    radius = g_fSafezoneRadius;
    height = g_fSafezoneHeight;
    duration = g_fSafezoneDuration;
    integrity = g_fSafezoneIntegrityMax;
    visual = g_iSafezoneVisualStyle;
    windYaw = g_fSafezoneCoreWindYaw;

    flags = 0;
    if (g_bSafezoneTargetCommon) flags |= KIRIN_SZ_FLAG_TARGET_COMMON;
    if (g_bSafezoneTargetSpecial) flags |= KIRIN_SZ_FLAG_TARGET_SPECIAL;
    if (g_bSafezoneTargetBoss) flags |= KIRIN_SZ_FLAG_TARGET_BOSS;
    if (g_bSafezoneTargetProjectile) flags |= KIRIN_SZ_FLAG_TARGET_PROJECTILE;
    if (g_bSafezoneAutoRegen) flags |= KIRIN_SZ_FLAG_AUTO_REGEN;
    if (g_bSafezoneSound) flags |= KIRIN_SZ_FLAG_SOUND;
    if (g_bSafezoneChat) flags |= KIRIN_SZ_FLAG_CHAT;
    return true;
}

bool KszCore_ApplySnapshot(
    int client,
    const float origin[3],
    int core,
    int preset,
    int effects,
    float radius,
    float height,
    float duration,
    float integrity,
    int visual,
    int flags,
    float windYaw
)
{
    if (client < 0 || client > MaxClients || (client > 0 && !IsClientInGame(client)))
        return false;
    if (!SafezoneCoreModeValid(core) || preset < 0 || preset > 52)
        return false;

    if (radius < SAFEZONE_MIN_RADIUS) radius = SAFEZONE_MIN_RADIUS;
    if (radius > SAFEZONE_MAX_RADIUS) radius = SAFEZONE_MAX_RADIUS;
    if (height < 64.0) height = 64.0;
    if (height > 2000.0) height = 2000.0;
    if (duration < 0.0) duration = 0.0;
    if (duration > 3600.0) duration = 3600.0;
    if (integrity < 1.0) integrity = 1.0;
    if (integrity > 5000.0) integrity = 5000.0;
    if (visual < 0) visual = 0;
    if (visual > 19) visual = 19;

    if (g_bSafeZoneActive)
        SafezoneDeactivate(0, false, false);
    SafezoneResetCustomSettings();

    SafezoneCoreSetSingleRaw(core);
    g_iSafezonePreset = preset;
    g_iSafezoneExtraEffects = effects & 1073741823;
    if (core == 3)
        g_iSafezoneExtraEffects &= ~SZFX_REVERSE;
    g_fSafezoneRadius = radius;
    g_fSafezoneHeight = height;
    g_fSafezoneDuration = duration;
    g_fSafezoneIntegrityMax = integrity;
    g_fSafezoneIntegrity = integrity;
    g_iSafezoneVisualStyle = visual;
    g_bSafezoneTargetCommon = (flags & KIRIN_SZ_FLAG_TARGET_COMMON) != 0;
    g_bSafezoneTargetSpecial = (flags & KIRIN_SZ_FLAG_TARGET_SPECIAL) != 0;
    g_bSafezoneTargetBoss = (flags & KIRIN_SZ_FLAG_TARGET_BOSS) != 0;
    g_bSafezoneTargetProjectile = (flags & KIRIN_SZ_FLAG_TARGET_PROJECTILE) != 0;
    g_bSafezoneAutoRegen = (flags & KIRIN_SZ_FLAG_AUTO_REGEN) != 0;
    g_bSafezoneSound = (flags & KIRIN_SZ_FLAG_SOUND) != 0;
    g_bSafezoneChat = (flags & KIRIN_SZ_FLAG_CHAT) != 0;
    g_fSafezoneCoreWindYaw = windYaw;
    g_fSafezonePresetBaseRadius = radius;
    if (preset >= 17)
        SafezoneSpecialCaptureBaseProfile();
    SafezoneCopyPosition(origin, g_vSafeZoneCenter);
    g_bSafezoneHasStoredCenter = true;
    SafezoneActivateStoredCenter(client, false);
    return g_bSafeZoneActive;
}

bool KszCore_ApplyPresetAt(int client, const float origin[3], int preset)
{
    if (client < 0 || client > MaxClients || (client > 0 && !IsClientInGame(client)))
        return false;
    return SafezoneApplyPresetAtPosition(client, preset, origin);
}

bool KszCore_Preview(int client, const float origin[3], float radius, float height)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;
    SafezonePreviewAt(client, origin, radius, height);
    return true;
}

bool KszCore_GetPresetName(int preset, char[] output, int maxlen)
{
    SafezoneGetPresetName(preset, output, maxlen);
    return preset >= 0 && preset <= SAFEZONE_SPECIAL_MAX_PRESET;
}

bool KszCore_IsCoreValid(int mode)
{
    return SafezoneCoreModeValid(mode);
}

public any Native_KirinSafezoneGetApiVersion(Handle plugin, int numParams)
{
    return KIRIN_SAFEZONE_API_VERSION;
}

public any Native_KirinSafezoneOpenMenu(Handle plugin, int numParams)
{
    int client = GetNativeCell(1);
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    SafezoneMenu(client);
    return true;
}

public any Native_KirinSafezoneGetSnapshot(Handle plugin, int numParams)
{
    if (numParams < 11)
        return false;

    int flags = 0;
    if (g_bSafezoneTargetCommon) flags |= KIRIN_SZ_FLAG_TARGET_COMMON;
    if (g_bSafezoneTargetSpecial) flags |= KIRIN_SZ_FLAG_TARGET_SPECIAL;
    if (g_bSafezoneTargetBoss) flags |= KIRIN_SZ_FLAG_TARGET_BOSS;
    if (g_bSafezoneTargetProjectile) flags |= KIRIN_SZ_FLAG_TARGET_PROJECTILE;
    if (g_bSafezoneAutoRegen) flags |= KIRIN_SZ_FLAG_AUTO_REGEN;
    if (g_bSafezoneSound) flags |= KIRIN_SZ_FLAG_SOUND;
    if (g_bSafezoneChat) flags |= KIRIN_SZ_FLAG_CHAT;

    SafezoneCoreSyncLegacyPrimary();
    SetNativeArray(1, g_vSafeZoneCenter, 3);
    SetNativeCellRef(2, g_iSafezoneMode);
    SetNativeCellRef(3, g_iSafezonePreset);
    SetNativeCellRef(4, g_iSafezoneExtraEffects);
    SetNativeCellRef(5, g_fSafezoneRadius);
    SetNativeCellRef(6, g_fSafezoneHeight);
    SetNativeCellRef(7, g_fSafezoneDuration);
    SetNativeCellRef(8, g_fSafezoneIntegrityMax);
    SetNativeCellRef(9, g_iSafezoneVisualStyle);
    SetNativeCellRef(10, flags);
    SetNativeCellRef(11, g_fSafezoneCoreWindYaw);
    return true;
}

public any Native_KirinSafezoneApplySnapshot(Handle plugin, int numParams)
{
    if (numParams < 12)
        return false;

    int client = GetNativeCell(1);
    if (client < 0 || client > MaxClients || (client > 0 && !IsClientInGame(client)))
        return false;

    float origin[3];
    GetNativeArray(2, origin, 3);
    int core = GetNativeCell(3);
    int preset = GetNativeCell(4);
    int effects = GetNativeCell(5) & 1073741823;
    float radius = view_as<float>(GetNativeCell(6));
    float height = view_as<float>(GetNativeCell(7));
    float duration = view_as<float>(GetNativeCell(8));
    float integrity = view_as<float>(GetNativeCell(9));
    int visual = GetNativeCell(10);
    int flags = GetNativeCell(11);
    float windYaw = view_as<float>(GetNativeCell(12));

    if (!SafezoneCoreModeValid(core) || preset < 0 || preset > 52)
        return false;

    if (radius < SAFEZONE_MIN_RADIUS) radius = SAFEZONE_MIN_RADIUS;
    if (radius > SAFEZONE_MAX_RADIUS) radius = SAFEZONE_MAX_RADIUS;
    if (height < 64.0) height = 64.0;
    if (height > 2000.0) height = 2000.0;
    if (duration < 0.0) duration = 0.0;
    if (duration > 3600.0) duration = 3600.0;
    if (integrity < 1.0) integrity = 1.0;
    if (integrity > 5000.0) integrity = 5000.0;
    if (visual < 0) visual = 0;
    if (visual > 19) visual = 19;

    if (g_bSafeZoneActive)
        SafezoneDeactivate(0, false, false);
    SafezoneResetCustomSettings();

    SafezoneCoreSetSingleRaw(core);
    g_iSafezonePreset = preset;
    g_iSafezoneExtraEffects = effects;
    if (core == 3)
        g_iSafezoneExtraEffects &= ~SZFX_REVERSE;
    g_fSafezoneRadius = radius;
    g_fSafezoneHeight = height;
    g_fSafezoneDuration = duration;
    g_fSafezoneIntegrityMax = integrity;
    g_fSafezoneIntegrity = integrity;
    g_iSafezoneVisualStyle = visual;
    g_bSafezoneTargetCommon = (flags & KIRIN_SZ_FLAG_TARGET_COMMON) != 0;
    g_bSafezoneTargetSpecial = (flags & KIRIN_SZ_FLAG_TARGET_SPECIAL) != 0;
    g_bSafezoneTargetBoss = (flags & KIRIN_SZ_FLAG_TARGET_BOSS) != 0;
    g_bSafezoneTargetProjectile = (flags & KIRIN_SZ_FLAG_TARGET_PROJECTILE) != 0;
    g_bSafezoneAutoRegen = (flags & KIRIN_SZ_FLAG_AUTO_REGEN) != 0;
    g_bSafezoneSound = (flags & KIRIN_SZ_FLAG_SOUND) != 0;
    g_bSafezoneChat = (flags & KIRIN_SZ_FLAG_CHAT) != 0;
    g_fSafezoneCoreWindYaw = windYaw;
    g_fSafezonePresetBaseRadius = radius;
    if (preset >= 17)
        SafezoneSpecialCaptureBaseProfile();
    SafezoneCopyPosition(origin, g_vSafeZoneCenter);
    g_bSafezoneHasStoredCenter = true;
    SafezoneActivateStoredCenter(client, false);
    return g_bSafeZoneActive;
}

public any Native_KirinSafezoneApplyPresetAt(Handle plugin, int numParams)
{
    if (numParams < 3)
        return false;

    int client = GetNativeCell(1);
    if (client < 0 || client > MaxClients || (client > 0 && !IsClientInGame(client)))
        return false;

    float origin[3];
    GetNativeArray(2, origin, 3);
    int preset = GetNativeCell(3);
    return SafezoneApplyPresetAtPosition(client, preset, origin);
}

public any Native_KirinSafezonePreview(Handle plugin, int numParams)
{
    if (numParams < 4)
        return false;

    int client = GetNativeCell(1);
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    float origin[3];
    GetNativeArray(2, origin, 3);
    float radius = view_as<float>(GetNativeCell(3));
    float height = view_as<float>(GetNativeCell(4));
    SafezonePreviewAt(client, origin, radius, height);
    return true;
}

public any Native_KirinSafezoneGetCoreName(Handle plugin, int numParams)
{
    int mode = GetNativeCell(1);
    char name[48];
    SafezoneGetCoreModeName(mode, name, sizeof(name));
    SetNativeString(2, name, GetNativeCell(3), true);
    return SafezoneCoreModeValid(mode);
}

public any Native_KirinSafezoneGetPresetName(Handle plugin, int numParams)
{
    int preset = GetNativeCell(1);
    char name[64];
    SafezoneGetPresetName(preset, name, sizeof(name));
    SetNativeString(2, name, GetNativeCell(3), true);
    return preset >= 0 && preset <= SAFEZONE_SPECIAL_MAX_PRESET;
}

public any Native_KirinSafezoneIsCoreValid(Handle plugin, int numParams)
{
    return SafezoneCoreModeValid(GetNativeCell(1));
}

public void OnClientDisconnect(int client)
{
    if (client > 0 && client <= MaxClients) STX_ResetClient(client);
    if (client >= 1 && client <= MaxClients)
    {
        GhostWalk_Clear(client);
        SafezoneRestoreCoreClient(client);
        g_iKirinCampaignMenuParent[client] = 0;
        g_iKirinBotTargetMenuParent[client] = 0;
        g_iKirinFlashlightColorUserid[client] = 0;
        g_iKirinMapBrowserFilter[client] = 0;
        g_bThirdPerson[client] = false;
        g_bShowRadar[client] = false;
        g_bShowStats[client] = false;
        KirinDisplay_UpdateRuntime();
        g_iKirinWitchAggroMode[client] = 0;
        g_bSafezoneSlowed[client] = false;
        g_bSafezoneFrozen[client] = false;
        g_bSafezoneHasLastSafePos[client] = false;
        g_fSafezoneEffectCooldown[client] = 0.0;
        g_fSafezoneNextSupply[client] = 0.0;
        g_fSafezoneCharge[client] = 0.0;
        g_bSafezoneMoriaHasLastOutside[client] = false;
        SafezoneRestoreExitSprintClient(client);
        g_bSafezoneWasInside[client] = false;
        g_fSafezoneEntryArmorUntil[client] = 0.0;
        g_iSafezoneReviveSerial[client]++;
        g_fSafezoneSpecialClientReady[client] = 0.0;
        g_fSafezoneSpecialMineReady[client] = 0.0;
        g_bSafezoneSpecialMineInside[client] = false;
        g_bKirinNativeAdminApplied[client] = false;
        g_bKirinFlyEnabled[client] = false;
        g_iKirinBashMode[client] = 0;
        g_fKirinBashDamageWindow[client] = 0.0;

        if (g_mMenuPages[client] != null)
        {
            delete g_mMenuPages[client];
            g_mMenuPages[client] = null;
        }
    }
}

public void OnPluginEnd()
{
    SafezoneForceStopRuntimeTimers();
    SafezoneRemoveDamageHooks();
    KirinDisplay_ForceSleep();
    GascanFire_ResetRuntime(true);
    SmokerSmoke_ResetRuntime(true);
    SpitterAcid_ResetRuntime(true);
    SafezoneRemoveGuardianTotem();
    SafezoneRestoreAllTransientEffects();
    SafezoneResetCoreRuntime();
    SafezoneRestoreFirstAidDuration();
    for (int client = 1; client <= MaxClients; client++)
        SafezoneRestoreClient(client);
    GhostWalk_ResetAll();
}


// ============================================================================
// v73.68.30.22.5.4 - SURVIVOR / INFECTED CONTROL LOGIC
// ============================================================================

bool PlayableWitch_IsLoaded()
{
    return KirinExternal_CVarReady("l4d_witch_enable");
}

int PlayableWitch_GetInt(const char[] cvarName, int fallback)
{
    ConVar cvar = FindConVar(cvarName);
    return cvar != null ? cvar.IntValue : fallback;
}

bool PlayableWitch_SetInt(const char[] cvarName, int value)
{
    ConVar cvar = FindConVar(cvarName);
    if (cvar == null)
        return false;

    cvar.IntValue = value;
    return true;
}

void PlayableWitch_PrintStatus(int client)
{
    if (!PlayableWitch_IsLoaded())
    {
        CPrintToChat(client, "{olive}[Playable Witch]{default} [MISSING] l4d_witch_enable CVar not found.");
        return;
    }

    CPrintToChat(
        client,
        "{olive}[Playable Witch]{default} Loaded | Enable=%d | Team=%d | Primary=%d | Secondary=%d",
        PlayableWitch_GetInt("l4d_witch_enable", 2),
        PlayableWitch_GetInt("l4d_witch_team", 1),
        PlayableWitch_GetInt("l4d_witch_damage_primary", 100),
        PlayableWitch_GetInt("l4d_witch_damage_secondary", 20)
    );
}

int Kirin_ReleasePinnedVictims(int classFilter)
{
    int released = 0;

    for (int attacker = 1; attacker <= MaxClients; attacker++)
    {
        if (!IsClientInGame(attacker) || GetClientTeam(attacker) != 3 || !IsPlayerAlive(attacker))
            continue;

        int zclass = GetEntProp(attacker, Prop_Send, "m_zombieClass");
        if (classFilter != 0 && zclass != classFilter)
            continue;

        int victim = 0;
        bool didRelease = false;

        switch (zclass)
        {
            case 1:
            {
                victim = GetEntPropEnt(attacker, Prop_Send, "m_tongueVictim");
                if (victim > 0)
                {
                    L4D_Smoker_ReleaseVictim(victim, attacker);
                    didRelease = true;
                }
            }
            case 3:
            {
                victim = GetEntPropEnt(attacker, Prop_Send, "m_pounceVictim");
                if (victim > 0)
                {
                    L4D_Hunter_ReleaseVictim(victim, attacker);
                    didRelease = true;
                }
            }
            case 5:
            {
                victim = GetEntPropEnt(attacker, Prop_Send, "m_jockeyVictim");
                if (victim > 0)
                {
                    L4D2_Jockey_EndRide(victim, attacker);
                    didRelease = true;
                }
            }
            case 6:
            {
                victim = GetEntPropEnt(attacker, Prop_Send, "m_pummelVictim");
                if (victim > 0)
                {
                    L4D2_Charger_EndPummel(victim, attacker);
                    didRelease = true;
                }

                victim = GetEntPropEnt(attacker, Prop_Send, "m_carryVictim");
                if (victim > 0)
                {
                    L4D2_Charger_EndCarry(victim, attacker);
                    didRelease = true;
                }
            }
        }

        if (didRelease)
            released++;
    }

    return released;
}

bool Kirin_WitchMatchesMode(int witch, int mode)
{
    if (witch <= MaxClients || !IsValidEntity(witch))
        return false;

    char classname[32];
    GetEntityClassname(witch, classname, sizeof(classname));
    if (!StrEqual(classname, "witch", false))
        return false;

    if (mode == 0)
        return true;

    char model[128];
    GetEntPropString(witch, Prop_Data, "m_ModelName", model, sizeof(model));
    bool bride = StrContains(model, "bride", false) != -1;
    return mode == 2 ? bride : !bride;
}

int Kirin_WitchCalm(int mode)
{
    int changed = 0;
    int maxEntities = GetMaxEntities();

    for (int witch = MaxClients + 1; witch < maxEntities; witch++)
    {
        if (!Kirin_WitchMatchesMode(witch, mode))
            continue;

        if (HasEntProp(witch, Prop_Send, "m_rage"))
            SetEntPropFloat(witch, Prop_Send, "m_rage", 0.0);
        if (HasEntProp(witch, Prop_Send, "m_wanderRage"))
            SetEntPropFloat(witch, Prop_Send, "m_wanderRage", 0.0);
        if (HasEntProp(witch, Prop_Send, "m_mobRush"))
            SetEntProp(witch, Prop_Send, "m_mobRush", 0);

        changed++;
    }

    return changed;
}

int Kirin_WitchAggroTarget(int mode, int target)
{
    if (target <= 0 || target > MaxClients || !IsClientInGame(target) || !IsPlayerAlive(target) || GetClientTeam(target) != 2)
        return 0;

    int changed = 0;
    int maxEntities = GetMaxEntities();

    for (int witch = MaxClients + 1; witch < maxEntities; witch++)
    {
        if (!Kirin_WitchMatchesMode(witch, mode))
            continue;

        int sequence = -1;
        if (HasEntProp(witch, Prop_Send, "m_nSequence"))
            sequence = GetEntProp(witch, Prop_Send, "m_nSequence");

        bool wasBurning = false;
        if (HasEntProp(witch, Prop_Send, "m_bIsBurning"))
            wasBurning = GetEntProp(witch, Prop_Send, "m_bIsBurning") != 0;

        // Zero burn damage makes the selected Survivor the Witch harasser without
        // changing the Witch's health. Restore visual state afterwards.
        SDKHooks_TakeDamage(witch, target, target, 0.0, DMG_BURN);

        if (sequence >= 0)
            SetEntProp(witch, Prop_Send, "m_nSequence", sequence);

        if (!wasBurning)
        {
            ExtinguishEntity(witch);
            if (HasEntProp(witch, Prop_Send, "m_bIsBurning"))
                SetEntProp(witch, Prop_Send, "m_bIsBurning", 0);

            if (HasEntProp(witch, Prop_Send, "m_hEffectEntity"))
            {
                int flame = GetEntPropEnt(witch, Prop_Send, "m_hEffectEntity");
                if (flame > MaxClients && IsValidEntity(flame))
                {
                    char classname[32];
                    GetEntityClassname(flame, classname, sizeof(classname));
                    if (StrEqual(classname, "entityflame", false))
                        AcceptEntityInput(flame, "Kill");
                }
            }
        }

        changed++;
    }

    return changed;
}

int KirinTank_FindCurrentTank()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 3 || !IsPlayerAlive(i))
            continue;

        if (GetEntProp(i, Prop_Send, "m_zombieClass") == 8)
            return i;
    }
    return 0;
}

int KirinTank_FindHumanCandidate(int currentTank)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (i == currentTank || !IsClientInGame(i) || IsFakeClient(i) || GetClientTeam(i) != 3)
            continue;

        if (IsPlayerAlive(i) && GetEntProp(i, Prop_Send, "m_zombieClass") == 8)
            continue;

        return i;
    }
    return 0;
}

bool KirinTank_ReplaceController(int tank, int target)
{
    if (tank <= 0 || tank > MaxClients || target <= 0 || target > MaxClients)
        return false;
    if (!IsClientInGame(tank) || !IsClientInGame(target) || IsFakeClient(target))
        return false;
    if (GetClientTeam(tank) != 3 || !IsPlayerAlive(tank) || GetEntProp(tank, Prop_Send, "m_zombieClass") != 8)
        return false;

    // Preserve the active Tank body's location across the controller handoff.
    float pos[3], ang[3];
    GetClientAbsOrigin(tank, pos);
    GetClientAbsAngles(tank, ang);

    // If the destination human is currently controlling another SI, leave that
    // body behind as AI instead of deleting it before giving them the Tank.
    if (GetClientTeam(target) == 3 && IsPlayerAlive(target))
        L4D_ReplaceWithBot(target);

    L4D_ReplaceTank(tank, target);

    if (IsClientInGame(target) && IsPlayerAlive(target))
        TeleportEntity(target, pos, ang, NULL_VECTOR);

    return true;
}

bool KirinTank_AssignCurrentBotToHuman(int requester, bool notify)
{
    int tank = KirinTank_FindCurrentTank();
    if (tank <= 0 || !IsFakeClient(tank))
    {
        if (notify && requester > 0 && IsClientInGame(requester))
            CPrintToChat(requester, "{olive}[Kirin]{default} No AI Tank available for human takeover.");
        return false;
    }

    int target = KirinTank_FindHumanCandidate(tank);
    if (target <= 0)
    {
        if (notify && requester > 0 && IsClientInGame(requester))
            CPrintToChat(requester, "{olive}[Kirin]{default} No eligible human Infected player found.");
        return false;
    }

    if (!KirinTank_ReplaceController(tank, target))
        return false;

    CPrintToChatAll("{olive}[Kirin]{default} AI Tank assigned to {lightgreen}%N{default}.", target);
    return true;
}

public void Event_KirinTankSpawn(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bKirinHumanPlayerTank)
        return;

    int tank = GetClientOfUserId(event.GetInt("userid"));
    if (tank <= 0 || !IsClientInGame(tank) || !IsFakeClient(tank))
        return;

    CreateTimer(0.25, Timer_KirinHumanTankAssign, GetClientUserId(tank), TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_KirinHumanTankAssign(Handle timer, any userid)
{
    if (!g_bKirinHumanPlayerTank)
        return Plugin_Stop;

    int tank = GetClientOfUserId(userid);
    if (tank <= 0 || !IsClientInGame(tank) || !IsPlayerAlive(tank) || !IsFakeClient(tank) || GetClientTeam(tank) != 3)
        return Plugin_Stop;

    if (GetEntProp(tank, Prop_Send, "m_zombieClass") != 8)
        return Plugin_Stop;

    int target = KirinTank_FindHumanCandidate(tank);
    if (target > 0)
    {
        if (KirinTank_ReplaceController(tank, target))
            CPrintToChatAll("{olive}[Kirin]{default} Human Player Tank -> {lightgreen}%N{default}.", target);
    }

    return Plugin_Stop;
}


// ============================================================================
// EVENT SETTINGS: PERSISTENT DATA (data/kirin/event_effects)
// One folder with exactly three effect config files. Each file stores a
// separate section per map so saved XYZ never leaks into another map.
// ============================================================================
void EventEffectsData_GetMapKey(char[] map, int maxlen)
{
    GetCurrentMap(map, maxlen);
    SanitizeMapName(map, maxlen);
}

void EventEffectsData_EnsureFile(const char[] relativePath, const char[] rootName)
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), relativePath);
    if (FileExists(path))
        return;

    KeyValues kv = new KeyValues(rootName);
    kv.SetNum("version", 1);
    kv.ExportToFile(path);
    delete kv;
}

void EventEffectsData_EnsureStorage()
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), "data/kirin");
    if (!DirExists(path)) CreateDirectory(path, 511);

    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_EFFECTS_DATA_DIR);
    if (!DirExists(path)) CreateDirectory(path, 511);

    EventEffectsData_EnsureFile(KIRIN_EVENT_GAS_FIRE_DATA_FILE, "KirinGascanFire");
    EventEffectsData_EnsureFile(KIRIN_EVENT_SMOKER_DATA_FILE, "KirinSmokerSmoke");
    EventEffectsData_EnsureFile(KIRIN_EVENT_SPITTER_DATA_FILE, "KirinSpitterAcid");
}

void EventEffectsData_SaveGascan()
{
    EventEffectsData_EnsureStorage();

    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_GAS_FIRE_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));

    KeyValues kv = new KeyValues("KirinGascanFire");
    if (FileExists(path))
        kv.ImportFromFile(path);
    kv.Rewind();
    kv.JumpToKey(map, true);
    kv.SetNum("has_coordinate", g_bGasFireHasSavedPos ? 1 : 0);
    kv.SetFloat("x", g_vGasFireSavedPos[0]);
    kv.SetFloat("y", g_vGasFireSavedPos[1]);
    kv.SetFloat("z", g_vGasFireSavedPos[2]);
    kv.SetNum("auto_spawn", g_bGasFireAutoSpawnOnSet ? 1 : 0);
    kv.SetNum("target", g_iGasFireTargetMode);
    kv.SetNum("preset", g_iGasFirePreset);
    kv.SetFloat("damage", g_fGasFireDamage);
    kv.SetFloat("radius", g_fGasFireRadius);
    kv.SetFloat("height", g_fGasFireHeight);
    kv.SetFloat("duration", g_fGasFireDuration);
    kv.Rewind();
    kv.ExportToFile(path);
    delete kv;
}

void EventEffectsData_LoadGascan()
{
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_GAS_FIRE_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    if (!FileExists(path))
        return;

    KeyValues kv = new KeyValues("KirinGascanFire");
    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return;
    }
    if (!kv.JumpToKey(map, false))
    {
        delete kv;
        return;
    }

    int preset = kv.GetNum("preset", 0);
    if (preset < 0 || preset > 14) preset = 0;
    g_iGasFirePreset = preset;
    g_bGasFireHasSavedPos = kv.GetNum("has_coordinate", 0) != 0;
    g_vGasFireSavedPos[0] = kv.GetFloat("x", 0.0);
    g_vGasFireSavedPos[1] = kv.GetFloat("y", 0.0);
    g_vGasFireSavedPos[2] = kv.GetFloat("z", 0.0);
    g_bGasFireAutoSpawnOnSet = kv.GetNum("auto_spawn", 0) != 0;
    g_iGasFireTargetMode = kv.GetNum("target", KIRIN_GAS_FIRE_TARGET_BOTH);
    if (g_iGasFireTargetMode != KIRIN_GAS_FIRE_TARGET_TEAM2 && g_iGasFireTargetMode != KIRIN_GAS_FIRE_TARGET_TEAM3)
        g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH;
    g_fGasFireDamage = kv.GetFloat("damage", 5.0);
    g_fGasFireRadius = kv.GetFloat("radius", 150.0);
    g_fGasFireHeight = kv.GetFloat("height", 100.0);
    g_fGasFireDuration = kv.GetFloat("duration", 15.0);
    if (g_fGasFireDamage < 0.0) g_fGasFireDamage = 0.0;
    if (g_fGasFireRadius < 1.0) g_fGasFireRadius = 1.0;
    if (g_fGasFireHeight < 1.0) g_fGasFireHeight = 1.0;
    if (g_fGasFireDuration < 0.0) g_fGasFireDuration = 0.0;
    delete kv;
}

void EventEffectsData_SaveSmoker()
{
    EventEffectsData_EnsureStorage();

    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SMOKER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));

    KeyValues kv = new KeyValues("KirinSmokerSmoke");
    if (FileExists(path))
        kv.ImportFromFile(path);
    kv.Rewind();
    kv.JumpToKey(map, true);
    kv.SetNum("has_coordinate", g_bSmokerSmokeHasSavedPos ? 1 : 0);
    kv.SetFloat("x", g_vSmokerSmokeSavedPos[0]);
    kv.SetFloat("y", g_vSmokerSmokeSavedPos[1]);
    kv.SetFloat("z", g_vSmokerSmokeSavedPos[2]);
    kv.SetNum("auto_spawn", g_bSmokerSmokeAutoSpawnOnSet ? 1 : 0);
    kv.SetNum("target", g_iSmokerSmokeTargetMode);
    kv.SetFloat("damage", g_fSmokerSmokeDamage);
    kv.SetFloat("radius", g_fSmokerSmokeRadius);
    kv.SetFloat("height", g_fSmokerSmokeHeight);
    kv.SetFloat("duration", g_fSmokerSmokeDuration);
    kv.SetFloat("tick", g_fSmokerSmokeTick);
    kv.Rewind();
    kv.ExportToFile(path);
    delete kv;
}

void EventEffectsData_LoadSmoker()
{
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SMOKER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    if (!FileExists(path))
        return;

    KeyValues kv = new KeyValues("KirinSmokerSmoke");
    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return;
    }
    if (!kv.JumpToKey(map, false))
    {
        delete kv;
        return;
    }

    g_bSmokerSmokeHasSavedPos = kv.GetNum("has_coordinate", 0) != 0;
    g_vSmokerSmokeSavedPos[0] = kv.GetFloat("x", 0.0);
    g_vSmokerSmokeSavedPos[1] = kv.GetFloat("y", 0.0);
    g_vSmokerSmokeSavedPos[2] = kv.GetFloat("z", 0.0);
    g_bSmokerSmokeAutoSpawnOnSet = kv.GetNum("auto_spawn", 0) != 0;
    g_iSmokerSmokeTargetMode = kv.GetNum("target", KIRIN_SMOKE_TARGET_BOTH);
    if (g_iSmokerSmokeTargetMode != KIRIN_SMOKE_TARGET_TEAM2 && g_iSmokerSmokeTargetMode != KIRIN_SMOKE_TARGET_TEAM3)
        g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH;
    g_fSmokerSmokeDamage = kv.GetFloat("damage", 3.0);
    g_fSmokerSmokeRadius = kv.GetFloat("radius", 180.0);
    g_fSmokerSmokeHeight = kv.GetFloat("height", 140.0);
    g_fSmokerSmokeDuration = kv.GetFloat("duration", 20.0);
    g_fSmokerSmokeTick = kv.GetFloat("tick", 1.0);
    if (g_fSmokerSmokeDamage < 0.0) g_fSmokerSmokeDamage = 0.0;
    if (g_fSmokerSmokeRadius < 1.0) g_fSmokerSmokeRadius = 1.0;
    if (g_fSmokerSmokeHeight < 1.0) g_fSmokerSmokeHeight = 1.0;
    if (g_fSmokerSmokeDuration < 0.0) g_fSmokerSmokeDuration = 0.0;
    if (g_fSmokerSmokeTick < 0.25) g_fSmokerSmokeTick = 0.25;
    delete kv;
}

void EventEffectsData_SaveSpitter()
{
    EventEffectsData_EnsureStorage();

    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SPITTER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));

    KeyValues kv = new KeyValues("KirinSpitterAcid");
    if (FileExists(path))
        kv.ImportFromFile(path);
    kv.Rewind();
    kv.JumpToKey(map, true);
    kv.SetNum("has_coordinate", g_bSpitterAcidHasSavedPos ? 1 : 0);
    kv.SetFloat("x", g_vSpitterAcidSavedPos[0]);
    kv.SetFloat("y", g_vSpitterAcidSavedPos[1]);
    kv.SetFloat("z", g_vSpitterAcidSavedPos[2]);
    kv.SetNum("auto_spawn", g_bSpitterAcidAutoSpawnOnSet ? 1 : 0);
    kv.SetNum("target", g_iSpitterAcidTargetMode);
    kv.SetFloat("damage", g_fSpitterAcidDamage);
    kv.SetFloat("radius", g_fSpitterAcidRadius);
    kv.SetFloat("height", g_fSpitterAcidHeight);
    kv.SetFloat("duration", g_fSpitterAcidDuration);
    kv.SetFloat("tick", g_fSpitterAcidTick);
    kv.Rewind();
    kv.ExportToFile(path);
    delete kv;
}

void EventEffectsData_LoadSpitter()
{
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SPITTER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    if (!FileExists(path))
        return;

    KeyValues kv = new KeyValues("KirinSpitterAcid");
    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return;
    }
    if (!kv.JumpToKey(map, false))
    {
        delete kv;
        return;
    }

    g_bSpitterAcidHasSavedPos = kv.GetNum("has_coordinate", 0) != 0;
    g_vSpitterAcidSavedPos[0] = kv.GetFloat("x", 0.0);
    g_vSpitterAcidSavedPos[1] = kv.GetFloat("y", 0.0);
    g_vSpitterAcidSavedPos[2] = kv.GetFloat("z", 0.0);
    g_bSpitterAcidAutoSpawnOnSet = kv.GetNum("auto_spawn", 0) != 0;
    g_iSpitterAcidTargetMode = kv.GetNum("target", KIRIN_ACID_TARGET_BOTH);
    if (g_iSpitterAcidTargetMode != KIRIN_ACID_TARGET_TEAM2 && g_iSpitterAcidTargetMode != KIRIN_ACID_TARGET_TEAM3)
        g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH;
    g_fSpitterAcidDamage = kv.GetFloat("damage", 4.0);
    g_fSpitterAcidRadius = kv.GetFloat("radius", 170.0);
    g_fSpitterAcidHeight = kv.GetFloat("height", 90.0);
    g_fSpitterAcidDuration = kv.GetFloat("duration", 12.0);
    g_fSpitterAcidTick = kv.GetFloat("tick", 0.50);
    if (g_fSpitterAcidDamage < 0.0) g_fSpitterAcidDamage = 0.0;
    if (g_fSpitterAcidRadius < 1.0) g_fSpitterAcidRadius = 1.0;
    if (g_fSpitterAcidHeight < 1.0) g_fSpitterAcidHeight = 1.0;
    if (g_fSpitterAcidDuration < 0.0) g_fSpitterAcidDuration = 0.0;
    if (g_fSpitterAcidTick < 0.25) g_fSpitterAcidTick = 0.25;
    delete kv;
}

void EventEffectsData_ResetDefaultsForMap()
{
    GascanFire_ApplyPresetDefaults(0);
    g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH;
    g_bGasFireAutoSpawnOnSet = false;
    g_bGasFireHasSavedPos = false;
    g_vGasFireSavedPos[0] = 0.0; g_vGasFireSavedPos[1] = 0.0; g_vGasFireSavedPos[2] = 0.0;

    g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH;
    g_bSmokerSmokeAutoSpawnOnSet = false;
    g_bSmokerSmokeHasSavedPos = false;
    g_fSmokerSmokeDamage = 3.0;
    g_fSmokerSmokeRadius = 180.0;
    g_fSmokerSmokeHeight = 140.0;
    g_fSmokerSmokeDuration = 20.0;
    g_fSmokerSmokeTick = 1.0;
    g_vSmokerSmokeSavedPos[0] = 0.0; g_vSmokerSmokeSavedPos[1] = 0.0; g_vSmokerSmokeSavedPos[2] = 0.0;

    g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH;
    g_bSpitterAcidAutoSpawnOnSet = false;
    g_bSpitterAcidHasSavedPos = false;
    g_fSpitterAcidDamage = 4.0;
    g_fSpitterAcidRadius = 170.0;
    g_fSpitterAcidHeight = 90.0;
    g_fSpitterAcidDuration = 12.0;
    g_fSpitterAcidTick = 0.50;
    g_vSpitterAcidSavedPos[0] = 0.0; g_vSpitterAcidSavedPos[1] = 0.0; g_vSpitterAcidSavedPos[2] = 0.0;
}

void EventEffectsData_LoadCurrentMap()
{
    EventEffectsData_EnsureStorage();
    EventEffectsData_ResetDefaultsForMap();
    EventEffectsData_LoadGascan();
    EventEffectsData_LoadSmoker();
    EventEffectsData_LoadSpitter();
}

public void OnPluginStart() {
    STX_Init();
    GhostWalk_Init();
    // v14: create the physical EMS path before Everice VScript writes defaults.
    Everice_EnsureEmsDirectories();

    // Gascan Fire event runtime. Preset 0 is the original orange gascan style.
    GascanFire_ApplyPresetDefaults(0);
    GascanFire_ResetRuntime(false);
    SmokerSmoke_ResetRuntime(false);
    SpitterAcid_ResetRuntime(false);
    EventEffectsData_LoadCurrentMap();
    // v0.40.8: Gas/Smoke/Acid repeat workers are lazy. Spawn/use wakes them.
    // No 0.25s event-effect timers are created while all effects are inactive.
    g_hCvarBhopSpeed     = CreateConVar("l4d2_movement_bhop_speed",     "45.0",  "Kelajuan dorongan ketika melakukan Auto Bhop.", FCVAR_NOTIFY);
    g_hCvarBhopMaxSpeed  = CreateConVar("l4d2_movement_bhop_maxspeed",  "450.0", "Had maksimum kelajuan yang dibenarkan untuk Bhop.", FCVAR_NOTIFY);
    g_hCvarDJumpHeight   = CreateConVar("l4d2_movement_djump_height",   "300.0", "Ketinggian lonjakan lompatan kedua (Double Jump).", FCVAR_NOTIFY);
    g_hCvarClimbSpeed    = CreateConVar("l4d2_movement_climb_speed",    "250.0", "Kelajuan pemain memanjat ke atas dinding.", FCVAR_NOTIFY);
    g_hCvarClimbDistance = CreateConVar("l4d2_movement_climb_distance", "40.0",  "Jarak maksimum rapat dengan dinding untuk aktifkan Wall Climb.", FCVAR_NOTIFY);

    // Mengaitkan fungsi hook untuk mengesan perubahan nilai cvars
    g_hCvarBhopSpeed.AddChangeHook(ConVarChanged_Movement);
    g_hCvarBhopMaxSpeed.AddChangeHook(ConVarChanged_Movement);
    g_hCvarDJumpHeight.AddChangeHook(ConVarChanged_Movement);
    g_hCvarClimbSpeed.AddChangeHook(ConVarChanged_Movement);
    g_hCvarClimbDistance.AddChangeHook(ConVarChanged_Movement);

    // Ambil nilai permulaan awal cvar
    GetMovementCvars();

    // Semua CVar Kirin Menu sekarang dimuat melalui KirinMenu.cfg sahaja.

    RegAdminCmd("sm_spm", Command_SPMMain, ADMFLAG_SLAY);
    RegAdminCmd("sm_menu", Command_SPMMain, 0);
    RegAdminCmd("sm_kirinmenu", Command_SPMMain, 0);
    RegAdminCmd("sm_kirinmenu_scan", Command_KirinMenuScan, 0);
    RegAdminCmd("sm_moriastatus", Command_MoriaStatus, ADMFLAG_SLAY);
    
    // v0.40.8 PERFORMANCE SLEEP: no Safezone or Scanner/Stats repeat timers
    // are created here. Safezone activation and Display toggles wake them.
    // Safezone damage hooks are also attached only while a zone is active.

    KirinManualCleanup_Init();

    // Damage Stats hurt-events are attached lazily only while Stats is ON.
    HookEvent("round_start", Event_Reset);
    HookEvent("weapon_fire", Event_InfiniteUpgradeWeaponFire, EventHookMode_Post);
    HookEvent("weapon_reload", Event_InfiniteUpgradeReload, EventHookMode_Post);
    HookEvent("item_pickup", Event_InfiniteUpgradePickup, EventHookMode_Post);
    HookEvent("tank_spawn", Event_KirinTankSpawn, EventHookMode_Post);

    // Bot flashlight spawn/team state is handled directly by patched Flashlight.sp.
    // Kirin deliberately does not hook roster events for this anymore.

   // Force precache kesemua 8 model survivor bila map/plugin load
    ConVar cvPrecache = FindConVar("precache_all_survivors");
    if (cvPrecache != null) {
        cvPrecache.Flags &= ~FCVAR_CHEAT;
        cvPrecache.SetInt(1);
    }
    LoadAllInfectedConfigs();
    g_hSpawnedObjects = new ArrayList();

    // Unique CnC bootstrap does not depend on whichever addon currently owns
    // scriptedmode_addon.nut. A second delayed attempt covers late plugin load.
    CreateTimer(1.0, Timer_KirinCnCBootstrap, 0, TIMER_FLAG_NO_MAPCHANGE);


    KirinCrash_EnsureConfigFiles();
    MapResume_Init(); // v73.68.28: history only; RSCP VScript owns checkpoints.
	
	for (int i = 0; i < 2048; i++)
    {
        g_bSecurityAlarm[i] = false;
    }

    KszMarks_OnPluginStart();
}

public void OnMapStart() {
    GhostWalk_ResetAll(false);
    STX_ResetMap();
    // KirinManualCleanup_OnMapStart(); // sementara dimatikan bersama Clear Loose Dropped Items.
    // Self-heal if the Everice folder was deleted between runs/maps.
    Everice_EnsureEmsDirectories();

    // Saved XYZ is map-local. Keep selected color/config, clear old map fires.
    GascanFire_ResetRuntime(false);
    g_bGasFireHasSavedPos = false;
    SmokerSmoke_ResetRuntime(false);
    g_bSmokerSmokeHasSavedPos = false;
    SpitterAcid_ResetRuntime(false);
    g_bSpitterAcidHasSavedPos = false;
    EventEffectsData_LoadCurrentMap();
    // A new map has a new VScript VM. Never inherit an old integration verdict.
    KirinIntegration_ResetRegistry();

    // Patched Flashlight.sp owns Bot Light persistence/state and creates no
    // bot waist model while its bot master cvar is OFF.

    // Horde Event timer uses TIMER_FLAG_NO_MAPCHANGE, so the engine destroys it
    // during a map transition. Clear our handle/state for the new map without
    // touching any CVar owned by Kirin Better.
    g_hKirinHordeTimer = null;
    g_eKirinHordeMode = KirinHorde_None;
    g_iKirinHordeOwnerUserId = 0;

    if (g_hSpawnedObjects != null)
        g_hSpawnedObjects.Clear();

    for (int client = 1; client <= MaxClients; client++)
    {
        g_iMapControlTargetRef[client] = INVALID_ENT_REFERENCE;
    }

    g_bEvericeSpawnBusy = false;
    g_bEvericeIntegrationChecked = false;
    g_iEvericeRequesterUserId = 0;
    g_iEvericeSpawnChecks = 0;
    g_sEvericePendingTank[0] = '\0';

    // Timer glow menggunakan TIMER_FLAG_NO_MAPCHANGE; kosongkan handle/state
    // supaya entity index map baru tidak mewarisi state map sebelumnya.
    for (int i = 0; i < 2048; i++)
    {
        g_hEntityActionGlowTimer[i] = null;
        g_bEntityActionGlowSaved[i] = false;
        g_iEntityActionGlowRef[i] = INVALID_ENT_REFERENCE;
    }

    g_iBeamSprite = PrecacheModel("materials/sprites/laserbeam.vmt");
    g_iFireSprite = PrecacheModel("materials/sprites/fire.vmt");
    PrecacheModel("models/w_models/weapons/w_laser_sights.mdl", true);
    PrecacheModel(SAFEZONE_GUARDIAN_MODEL, true);
    PrecacheSound(SOUND_CLIMB, true);
    PrecacheSound(SOUND_SAFEZONE_ALARM, true);
    PrecacheSound(KIRIN_SECURITY_MUSIC, true);
    AddFileToDownloadsTable(KIRIN_SECURITY_MUSIC_DOWNLOAD);
    SafezoneResetForMap();
    KszMarks_OnMapStart();
    MapResume_OnMapStart();

    PrecacheModel("models/survivors/survivor_namvet.mdl", true);   // Bill
    PrecacheModel("models/survivors/survivor_teenangst.mdl", true); // Zoey
    PrecacheModel("models/survivors/survivor_manager.mdl", true);   // Louis
    PrecacheModel("models/survivors/survivor_biker.mdl", true);     // Francis
    PrecacheModel("models/survivors/survivor_gambler.mdl", true);   // Nick
    PrecacheModel("models/survivors/survivor_mechanic.mdl", true);  // Ellis
    PrecacheModel("models/survivors/survivor_coach.mdl", true);     // Coach
    PrecacheModel("models/survivors/survivor_producer.mdl", true);  // Rochelle
    KirinUncommon_PrecacheModels();

    for (int i = 1; i <= MaxClients; i++)
    {
        KirinDisplay_ResetClientSettings(i);
    }
    KirinDisplay_ForceSleep();
    LoadAllInfectedConfigs();

    // Load the CnC core early enough for its models, particles and event
    // callbacks. The bootstrap is idempotent, so retries cannot add duplicate
    // cooldown thinkers.
    CreateTimer(0.25, Timer_KirinCnCBootstrap, 0, TIMER_FLAG_NO_MAPCHANGE);
    CreateTimer(2.0, Timer_KirinCnCBootstrap, 0, TIMER_FLAG_NO_MAPCHANGE);

    // Guard Cat VScript creates GC_DMG_FACTOR during map script load. Apply
    // Kirin's current runtime selection shortly afterwards without reloading VPK.
    CreateTimer(1.5, Timer_GuardCatApplyDamage, 0, TIMER_FLAG_NO_MAPCHANGE);

    // Integration Stability Guard: Everice probing is passive here. It never
    // IncludeScript/reloads SuperTank while the map establishes its VScript scope.
    CreateTimer(0.85, Timer_KirinIntegrationWarmup, 0, TIMER_FLAG_NO_MAPCHANGE);
    CreateTimer(2.75, Timer_KirinIntegrationWarmup, 0, TIMER_FLAG_NO_MAPCHANGE);

    // v73.68.24: CnC config is never forced/reset on map start.
    // Kirin only reads/writes the original known modsetting.txt keys.
}

public void OnMapEnd()
{
    GhostWalk_ResetAll();
    SafezoneForceStopRuntimeTimers();
    SafezoneRemoveDamageHooks();
    KirinDisplay_ForceSleep();
    GascanFire_ResetRuntime(false);
    g_bGasFireHasSavedPos = false;
    SmokerSmoke_ResetRuntime(false);
    g_bSmokerSmokeHasSavedPos = false;
    SpitterAcid_ResetRuntime(false);
    g_bSpitterAcidHasSavedPos = false;
    KszMarks_OnMapEnd();
}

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

    // Other SP -> VPK bridges use runtime warmup/latching. Everice Super Tanks
    // is intentionally excluded: its submenu owns an explicit integration
    // check and stays locked until that action reports READY.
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

public void OnClientPutInServer(int client) 
{
    GhostWalk_Clear(client);
    STX_ResetClient(client);
    ResetMenuPages(client);
    // Reset semua setting pergerakan
    g_bBhopEnabled[client] = false;
    g_bDJumpEnabled[client] = false;
    g_bClimbEnabled[client] = false;
    KirinDisplay_ResetClientSettings(client);
    g_bSurvivorFrozen[client] = false;
    g_bThirdPerson[client] = false;
    g_iMapControlTargetRef[client] = INVALID_ENT_REFERENCE;
    g_iRscpSelectedFlow[client] = 0;
    g_eEvericeTankCategory[client] = EvericeTankCat_Common;
    g_eEvericeCustomCategory[client] = EvericeCustomCat_Common;
    g_sEvericeSelectedTank[client][0] = '\0';
    g_sEvericeCnCSelectedWeapon[client][0] = '\0';
    g_sEvericeCnCSelectedKey[client][0] = '\0';
    g_eKirinCrashSelectedEvent[client] = KirinCrash_Bridge;
    g_eKirinCrashEditEvent[client] = KirinCrash_Bridge;
    g_sKirinCrashEditKey[client][0] = '\0';
    g_iKirinWitchAggroMode[client] = 0;
    g_bSafezoneMoriaHasLastOutside[client] = false;

    // Spawn Infected+ defaults. Normal ±80 + Crosshair preserves the old model
    // spawn behavior until the player explicitly changes Spawn Settings.
    g_iKirinSpawnDefaultAmount[client] = 10;
    g_iKirinSpawnSpreadMode[client] = KIRIN_SPAWN_SPREAD_NORMAL;
    g_iKirinSpawnPlacement[client] = KIRIN_SPAWN_PLACE_CROSSHAIR;
    g_iKirinSpawnHistoryCount[client] = 0;
    g_sKirinRandomSpawnMode[client][0] = '\0';
    g_sKirinSpawnPendingMode[client][0] = '\0';
    g_sKirinSpawnPendingCode[client][0] = '\0';
    g_sKirinSpawnPendingName[client][0] = '\0';
    g_sKirinSpawnPendingReturn[client][0] = '\0';
    g_sKirinSpawnLegacyReturn[client][0] = '\0';

    g_bAirJumpEnabled[client] = false; // Suis utama mati
    g_bInfiniteIncendiary[client] = false;
    g_bInfiniteExplosive[client] = false;
    g_bInfiniteLaser[client] = false;
    g_iAirJumpMode[client] = 0;        // Mod balik ke 0 (Disabled)
    g_iAirJumpCount[client] = 0;       // Kiraan lompat kosong balik
    g_fMovementSpeedScale[client] = 1.0;
    g_fMovementGravity[client] = 1.0;
    g_sMovementCfgKey[client][0] = '\0';
    g_iLastButtons[client] = 0;

    g_bKirinNativeAdminApplied[client] = false;
    g_bKirinFlyEnabled[client] = false;
    g_iKirinBashMode[client] = 0;
    g_fKirinBashDamageWindow[client] = 0.0;

    g_bSafezoneSlowed[client] = false;
    g_bSafezoneFrozen[client] = false;
    g_bSafezoneHasLastSafePos[client] = false;
    g_fSafezoneEffectCooldown[client] = 0.0;
    g_fSafezoneNextSupply[client] = 0.0;
    g_fSafezoneCharge[client] = 0.0;

    if (g_bSafeZoneActive)
        SDKHook(client, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
    SDKHook(client, SDKHook_OnTakeDamage, KirinNative_OnTakeDamage);
}

public Action OnClientSayCommand(int client, const char[] command, const char[] sArgs) {
    if (client <= 0 || !IsClientInGame(client)) return Plugin_Continue;
    if (STX_Chat(client, sArgs)) return Plugin_Handled;

    if (strcmp(sArgs, "spm", false) == 0) {
        if (GetUserFlagBits(client) & ADMFLAG_SLAY) {
            Command_SPMMain(client, 0);
            return Plugin_Handled;
        }
    }
    if (strcmp(sArgs, "menu", false) == 0) {
        Command_SPMMain(client, 0);
        return Plugin_Handled;
    }

    char sChatArgs[128];
    strcopy(sChatArgs, sizeof(sChatArgs), sArgs);
    StripQuotes(sChatArgs);

    // -----------------------------------------------------------------
    // MOVEMENT SLOT (DEDICATED)
    //
    // Movement aliases are resolved before Map/Infected. They are stored in
    // g_kvMovement, not g_kvInfected, so an unknown/misread movement target
    // can never fall through to z_spawn.
    // -----------------------------------------------------------------
    if (KirinCommands_TryMovementAlias(client, sChatArgs))
    {
        return Plugin_Handled;
    }

    // -----------------------------------------------------------------
    // CHAT ACTION
    //
    // Contoh:
    //   kill coach
    //   kill boomer
    //   stagger charger
    //   vomit nick
    //   ignite tank
    //   ext coach
    //
    // Alias pendek juga boleh datang dari actions.txt.
    // -----------------------------------------------------------------
    if (TryRunDirectActionChat(client, sChatArgs))
    {
        return Plugin_Handled;
    }

    // -----------------------------------------------------------------
    // CHAT MAP CONFIG
    //
    // Contoh:
    //   map hotel
    //   map atrium
    //   map c1m1_hotel
    //
    // Alias seperti "hotel" dibaca dari:
    // addons/sourcemod/gamedata/kirin_commands/maps/maps.txt
    // -----------------------------------------------------------------
    char sFirstWord[32], sMapKey[64];
    int mapArgIndex = BreakString(sChatArgs, sFirstWord, sizeof(sFirstWord));

    if (mapArgIndex != -1 && StrEqual(sFirstWord, "map", false))
    {
        strcopy(sMapKey, sizeof(sMapKey), sChatArgs[mapArgIndex]);
        TrimString(sMapKey);

        if (sMapKey[0] == '\0')
        {
            CPrintToChat(client, "{olive}[MAP]{default} Guna: {blue}map <alias/mapname>");
            return Plugin_Handled;
        }

        if (TryChangeMapFromConfig(client, sMapKey))
        {
            return Plugin_Handled;
        }

        // Boleh juga tulis mapcode terus walaupun tiada dalam maps.txt.
        if (IsMapValid(sMapKey))
        {
            CPrintToChatAll(
                "{olive}[MAP]{default} Menukar map ke {blue}%s{default}...",
                sMapKey
            );
            ServerCommand("changelevel %s", sMapKey);
            return Plugin_Handled;
        }

        CPrintToChat(
            client,
            "{olive}[MAP]{default} Map/alias {red}%s{default} tidak dijumpai dalam kirin_commands/maps.",
            sMapKey
        );
        return Plugin_Handled;
    }

    char sBuffer[64], sInfectedName[32], sAmountStr[8];
    strcopy(sBuffer, sizeof(sBuffer), sChatArgs);
    
    int index = BreakString(sBuffer, sInfectedName, sizeof(sInfectedName));
    if (index != -1) {
        BreakString(sBuffer[index], sAmountStr, sizeof(sAmountStr));
    } else {
        strcopy(sAmountStr, sizeof(sAmountStr), "1");
    }

    int amount = StringToInt(sAmountStr);
    if (amount <= 0) amount = 1;

    // Panggil IsValidInfected
    if (IsValidInfected(sInfectedName)) {
        char sMode[32], sTarget[128];
        char sSubMode[32], sSubject[64];
        bool bIsMelee = false;
        bool bIsModel = false;

        // Reset kedudukan dan lompat ke key item
        g_kvInfected.Rewind();
        if (g_kvInfected.JumpToKey(sInfectedName)) {
            g_kvInfected.GetString("mode", sMode, sizeof(sMode), "single");
            g_kvInfected.GetString("target", sTarget, sizeof(sTarget), sInfectedName);
            g_kvInfected.GetString("submode", sSubMode, sizeof(sSubMode), "");
            g_kvInfected.GetString("subject", sSubject, sizeof(sSubject), "");
            bIsMelee = view_as<bool>(g_kvInfected.GetNum("is_melee", 0));
            bIsModel = view_as<bool>(g_kvInfected.GetNum("is_model", 0)); // Baca siap-siap sebelum Rewind
        } else {
            // Fallback default jika tiada dalam config
            strcopy(sMode, sizeof(sMode), "single");
            strcopy(sTarget, sizeof(sTarget), sInfectedName);
            sSubMode[0] = '\0';
            sSubject[0] = '\0';
        }
        g_kvInfected.Rewind(); // Reset semula kedudukan

        // 0A. LOGIK ACTION DARI CONFIG LUAR
        //
        // actions.txt format:
        // "alias"
        // {
        //     "mode"   "action"
        //     "action" "kill|stagger|vomit"
        //     "team"   "survivor|infected"
        //     "target" "all|bot|coach|boomer|witch|..."
        // }
        if (StrEqual(sMode, "action", false))
        {
            g_kvInfected.Rewind();

            if (g_kvInfected.JumpToKey(sInfectedName, false))
            {
                char sAction[24], sTeam[24], sActionTarget[32];

                g_kvInfected.GetString("action", sAction, sizeof(sAction), "");
                g_kvInfected.GetString("team", sTeam, sizeof(sTeam), "");
                g_kvInfected.GetString("target", sActionTarget, sizeof(sActionTarget), "all");

                g_kvInfected.Rewind();

                RunConfiguredAction(
                    client,
                    sAction,
                    sTeam,
                    sActionTarget
                );
            }
            else
            {
                g_kvInfected.Rewind();
            }

            return Plugin_Handled;
        }

        // 0B. LOGIK MAP DARI CONFIG LUAR
        // Kalau section dalam maps.txt mempunyai mode "map",
        // alias itu boleh ditaip terus, contoh: hotel
        if (StrEqual(sMode, "map", false))
        {
            if (!IsMapValid(sTarget))
            {
                CPrintToChat(
                    client,
                    "{olive}[MAP]{default} Target map {red}%s{default} dalam config tidak sah.",
                    sTarget
                );
                return Plugin_Handled;
            }

            CPrintToChatAll(
                "{olive}[MAP]{default} Menukar map ke {blue}%s{default}...",
                sTarget
            );

            ServerCommand("changelevel %s", sTarget);
            return Plugin_Handled;
        }

        // 0C. KIRIN COMMANDS - integrations / warp
        if (StrEqual(sMode, "supertank", false))
        {
            KirinCommands_RunSuperTank(client, sTarget, sSubMode);
            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "crazy_jockey", false))
        {
            KirinCommands_RunCrazyJockey(client, sTarget);
            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "warp", false))
        {
            KirinCommands_RunWarp(client, sTarget, sSubject);
            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "cnc", false))
        {
            if (StrEqual(sTarget, "menu", false))
                Menu_EvericeCnCWeapons(client);
            else
                KirinCommands_RunCnC(client, sTarget);

            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "movement", false))
        {
            KirinCommands_RunMovementMenu(client, sTarget);
            return Plugin_Handled;
        }

        // 1. LOGIK GACHA & RANDOM
        if (StrEqual(sMode, "random_common", false)) {
            for (int i = 0; i < amount; i++) {
                int jenis = GetRandomInt(1, 2);
                if (jenis == 1) SpawnInfectedByModel(client, g_sRandomUncommon[GetRandomInt(0, sizeof(g_sRandomUncommon)-1)]);
                else SpawnInfectedByModel(client, g_sRandomCommonMix[GetRandomInt(0, sizeof(g_sRandomCommonMix)-1)]);
            }
            CPrintToChat(client, "{olive}[RANDOM]{default} Berjaya spawn {lightgreen}%d {default}Random Zombies.", amount);
            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "gacha_si", false)) {
            int jumlah = GetRandomInt(3, 6);
            for (int i = 0; i < jumlah; i++) {
                ExecuteCheatCommand(client, "z_spawn_old", g_sRandomSI[GetRandomInt(0, sizeof(g_sRandomSI) - 1)]);
            }
            CPrintToChat(client, "{olive}[GACHA]{default} Gacha SI: {lightgreen}%d {default}unit muncul!", jumlah);
            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "gacha_boss", false)) {
            int jumlah = GetRandomInt(2, 4);
            for (int i = 0; i < jumlah; i++) {
                ExecuteCheatCommand(client, "z_spawn_old", g_sRandomBoss[GetRandomInt(0, sizeof(g_sRandomBoss) - 1)]);
            }
            CPrintToChat(client, "{olive}[GACHA]{default} Gacha Boss: {lightgreen}%d {default}muncul!", jumlah);
            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "gacha_ci", false)) {
            // External-config command path must not override Kirin Better CVars.
            // Spawn CI directly and leave z_common_limit untouched.
            int jumlah = GetRandomInt(5, 10);
            for (int i = 0; i < jumlah; i++) {
                int jenis = GetRandomInt(1, 2);
                if (jenis == 1) SpawnInfectedByModel(client, g_sRandomCommonMix[GetRandomInt(0, sizeof(g_sRandomCommonMix) - 1)]);
                else SpawnInfectedByModel(client, g_sRandomUncommon[GetRandomInt(0, sizeof(g_sRandomUncommon) - 1)]);
            }
            CPrintToChat(client, "{olive}[GACHA]{default} Gacha CI: {lightgreen}%d {default}gerombolan telah muncul!", jumlah);
            return Plugin_Handled;
        }
        // 1.5. EXTERNAL HORDE CONFIG BRIDGE
        // Keep mode names from horde.txt; do not write Kirin Better CVars here.
        else if (StrEqual(sMode, "cvar_toggle", false)) {
            if (StrEqual(sTarget, "director_panic_forever", false)) {
                // Old external alias now controls the no-CVar Panic Loop.
                KirinHorde_Toggle(client, KirinHorde_PanicLoop);
            } else {
                // Unknown external command-style target: route through the shared
                // cheat-command helper instead of creating another CVar writer.
                ExecuteCheatCommand(client, sTarget, "");
            }
            return Plugin_Handled;
        }
        else if (StrEqual(sMode, "horde_run", false)) {
            // Keep external "run" mode, but no direct CVar writes.
            ExecuteCheatCommand(client, "director_stop_update", "");
            ExecuteCheatCommand(client, "director_start_provision_gauntlet", "");
            ExecuteCheatCommand(client, "director_force_panic_event", "");

            CPrintToChatAll("{olive}[Kirin Horde]{lightgreen} RUN{default} dipanggil dari config.");
            return Plugin_Handled;
        }
        // 1.6. LOGIK KHAS HORDE (z_spawn mob berdasarkan config luar)
        else if (StrEqual(sTarget, "mob", false)) {
            for (int i = 0; i < amount; i++) {
                ExecuteCheatCommand(client, "z_spawn", "mob");
            }
            CPrintToChat(client, "{olive}[SPM]{default} Berjaya panggil {lightgreen}%d {default}x Gerombolan (Horde)!", amount);
            return Plugin_Handled;
        }
        // 2. LOGIK KHAS AUTO UPGRADE (Guna command 'upgrade_add')
        else if (StrContains(sTarget, "auto_", false) != -1) {
            if (StrEqual(sTarget, "auto_laser", false)) {
                ExecuteCheatCommand(client, "upgrade_add", "laser_sight");
            }
            else if (StrEqual(sTarget, "auto_incendiary", false)) {
                ExecuteCheatCommand(client, "upgrade_add", "incendiary_ammo");
            }
            else if (StrEqual(sTarget, "auto_explosive", false)) {
                ExecuteCheatCommand(client, "upgrade_add", "explosive_ammo");
            }
            CPrintToChat(client, "{olive}[SPM]{default} Berjaya pasang upgrade {olive}%s{default} pada senjata!", sInfectedName);
            return Plugin_Handled;
        }
        // 3. LOGIK WEAPON, MELEE, UPGRADE PACK & MISC ITEM (Guna command 'give')
        else if (StrContains(sTarget, "weapon_", false) != -1 || 
                 StrContains(sTarget, "upgrade_", false) != -1 || 
                 bIsMelee) {
            
            for (int i = 0; i < amount; i++) {
                ExecuteCheatCommand(client, "give", sTarget);
            }
            CPrintToChat(client, "{olive}[SPM]{default} Berjaya beri {lightgreen}%d {default}x {olive}%s{default}.", amount, sInfectedName);
            return Plugin_Handled;
        }
        // 4. DIRECT SPAWN ZOMBI / INFECTED / MODEL
        else {
            for (int i = 0; i < amount; i++) {
                if (bIsModel) {
                    SpawnInfectedByModel(client, sTarget);
                } else {
                    ExecuteCheatCommand(client, "z_spawn", sTarget);
                }
            }
            CPrintToChat(client, "{olive}[SPM]{default} Berjaya spawn {lightgreen}%d {default}unit {olive}%s{default}.", amount, sInfectedName);
            return Plugin_Handled;
        }
    }

    return Plugin_Continue;
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon, int &subtype, int &cmdnum, int &tickcount, int &seed, int mouse[2]) {
    if (!IsClientInGame(client))
        return Plugin_Continue;

    bool safezoneCommandChanged = false;
    if (!IsPlayerAlive(client))
    {
        GhostWalk_Stop(client, true, false, false);
        return safezoneCommandChanged ? Plugin_Changed : Plugin_Continue;
    }

    if (
        g_bSafeZoneActive && !g_bSafezoneCollapsed &&
        SafezoneProtectionPhaseActive() &&
        GetClientTeam(client) == 3 && SafezoneIsEntityInside(client)
    )
    {
        int zombieClass = GetEntProp(client, Prop_Send, "m_zombieClass");
        bool spawnLocked = (SafezoneCoreEnabled(17) || g_iSafezonePreset == 20) &&
            HasEntProp(client, Prop_Send, "m_isGhost") &&
            GetEntProp(client, Prop_Send, "m_isGhost") != 0;
        bool abilityJammed = SafezoneCoreEnabled(18) && zombieClass >= 1 && zombieClass <= 6;
        if (spawnLocked || abilityJammed)
        {
            int blocked = IN_ATTACK | IN_ATTACK2;
            if ((buttons & blocked) != 0)
            {
                buttons &= ~blocked;
                safezoneCommandChanged = true;
            }
        }
    }

    // --- PEMBUKAAN MENU (Score + Attack2) ---
    if ((buttons & IN_SCORE) && (buttons & IN_ATTACK2)) {
        float currentTime = GetEngineTime();
        if (currentTime - g_fLastMenuTime[client] > 1.2) {
            Command_SPMMain(client, 0);
            g_fLastMenuTime[client] = currentTime;
        }
    }

    // Ghost Walk owns WASD, floor and jump while ON. Existing bhop/climb/
    // air-jump/Fly settings remain selected and resume after Ghost Walk is OFF.
    if (g_bGhostWalkEnabled[client])
    {
        int ghostButtons = buttons;
        bool ghostChanged = GhostWalk_RunCmd(client, buttons, vel, angles, cmdnum);
        if (!g_bGhostWalkEnabled[client] && g_bSafezoneFrozen[client] &&
            g_iSafezonePreviousMoveType[client] == view_as<int>(MOVETYPE_NOCLIP))
            g_iSafezonePreviousMoveType[client] = view_as<int>(MOVETYPE_WALK);
        if (ghostChanged)
        {
            g_iLastButtons[client] = ghostButtons;
            return Plugin_Changed;
        }
    }

    int flags = GetEntityFlags(client);
    bool onGround = (flags & FL_ONGROUND) ? true : false;

    // --- LOGIK 1: AUTO BHOP + AIR STEERING ---
    //
    // - Auto jump masih sama: IN_JUMP dibuang ketika di udara.
    // - Arah dorongan ikut W/A/S/D relatif kepada arah kamera.
    // - Semasa di udara, momentum horizontal boleh membelok ikut camera.
    if (g_bBhopEnabled[client] && (buttons & IN_JUMP)) {
        bool hasMoveInput = (buttons & (IN_FORWARD | IN_BACK | IN_MOVELEFT | IN_MOVERIGHT)) != 0;

        if (!onGround) {
            buttons &= ~IN_JUMP;

            if (hasMoveInput) {
                ApplyBhopAirSteering(client, buttons, angles);
            }
        }
        else if (hasMoveInput) {
            ApplyBhopGroundBoost(client, buttons, angles);
        }
    }

    // --- LOGIK 2: WALL CLIMB + WASD MOVEMENT ---
    if (g_bClimbEnabled[client] && !onGround && (buttons & IN_JUMP)) {
        float fPos[3], fAng[3];
        GetClientEyePosition(client, fPos);
        GetClientEyeAngles(client, fAng);

        TR_TraceRayFilter(fPos, fAng, MASK_PLAYERSOLID, RayType_Infinite, TraceFilter_WallClimb, client);

        if (TR_DidHit()) {
            float fEndPos[3];
            TR_GetEndPosition(fEndPos);

            if (GetVectorDistance(fPos, fEndPos) < g_fClimbDistance) {
                ApplyWallClimbMovement(client, buttons, angles);

                if (GetGameTime() > g_fNextClimbTick[client]) {
                    EmitSoundToClient(client, SOUND_CLIMB);
                    g_fNextClimbTick[client] = GetGameTime() + 0.4;
                }
            }
        }
    }

    // --- LOGIK 3: DOUBLE JUMP (Original) ---
    if (g_bDJumpEnabled[client]) {
        if (onGround) {
            g_iJumpCount[client] = 0;
            g_bCanDoubleJump[client] = false;
        } else {
            if (!(buttons & IN_JUMP)) {
                g_bCanDoubleJump[client] = true;
            } else if ((buttons & IN_JUMP) && g_bCanDoubleJump[client]) {
                if (g_iJumpCount[client] < 1) {
                    g_iJumpCount[client]++;
                    g_bCanDoubleJump[client] = false; 

                    float vVel[3];
                    GetEntPropVector(client, Prop_Data, "m_vecVelocity", vVel);
                    vVel[2] = g_fDJumpHeight;
                    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, vVel);
                } 
            }
        }
    }

    // --- LOGIK 4: AIR JUMP (Kemasan Baru) ---
    if (g_bAirJumpEnabled[client]) {
        if (onGround) {
            g_iAirJumpCount[client] = 0;
            if (g_iAirJumpMode[client] == 3) KirinAirJump_RestoreMovementGravity(client); 
        } else {
            if ((buttons & IN_JUMP) && !(g_iLastButtons[client] & IN_JUMP)) {
                ApplyAirJumpEffect(client, g_iAirJumpMode[client]);
            }
        }
    }

    // --- LOGIK 5: NATIVE FLY (port dari ClientMenu, tanpa VScript) ---
    if (g_bKirinFlyEnabled[client] && GetClientTeam(client) == 2 && (buttons & IN_JUMP))
    {
        float flyVel[3];
        GetEntPropVector(client, Prop_Data, "m_vecVelocity", flyVel);
        flyVel[2] += 200.0;
        if (flyVel[2] > 400.0)
            flyVel[2] = 400.0;
        TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, flyVel);
    }

    g_iLastButtons[client] = buttons;
    return safezoneCommandChanged ? Plugin_Changed : Plugin_Continue;
}

// ---Tutup Logik Menu

// Native Fly/Bash protection. Left4DHooks forwards are used directly by the
// SourceMod plugin; no VScript bridge is involved.
public Action KirinNative_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
    if (victim >= 1 && victim <= MaxClients && g_bKirinFlyEnabled[victim] && (damagetype & DMG_FALL) != 0)
        return Plugin_Handled;

    if (attacker >= 1 && attacker <= MaxClients && g_iKirinBashMode[attacker] == 2 &&
        GetGameTime() <= g_fKirinBashDamageWindow[attacker])
    {
        damage = 0.0;
        return Plugin_Changed;
    }

    return Plugin_Continue;
}

public Action L4D_OnShovedBySurvivor(int client, int victim, const float vecDir[3])
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || GetClientTeam(client) != 2)
        return Plugin_Continue;

    if (g_iKirinBashMode[client] == 1)
        return Plugin_Handled;

    if (g_iKirinBashMode[client] == 2)
        g_fKirinBashDamageWindow[client] = GetGameTime() + 0.12;

    return Plugin_Continue;
}

public Action L4D2_OnEntityShoved(int client, int entity, int weapon, float vecDir[3], bool bIsHighPounce)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || GetClientTeam(client) != 2)
        return Plugin_Continue;

    if (g_iKirinBashMode[client] == 1)
        return Plugin_Handled;

    if (g_iKirinBashMode[client] == 2)
        g_fKirinBashDamageWindow[client] = GetGameTime() + 0.12;

    return Plugin_Continue;
}

// -----------------------------------------------------------------------------
