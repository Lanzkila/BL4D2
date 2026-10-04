#if defined _kirin_menu_logic_included
    #endinput
#endif
#define _kirin_menu_logic_included

#pragma semicolon 1
#pragma newdecls required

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
    if (visual > 3) visual = 3;

    if (g_bSafeZoneActive)
        SafezoneDeactivate(0, false, false);
    SafezoneResetCustomSettings();

    g_iSafezoneMode = core;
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

bool KszCore_GetCoreName(int mode, char[] output, int maxlen)
{
    SafezoneGetCoreModeName(mode, output, maxlen);
    return SafezoneCoreModeValid(mode);
}

bool KszCore_GetPresetName(int preset, char[] output, int maxlen)
{
    SafezoneGetPresetName(preset, output, maxlen);
    return preset >= 0 && preset <= 52;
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
    if (visual > 3) visual = 3;

    if (g_bSafeZoneActive)
        SafezoneDeactivate(0, false, false);
    SafezoneResetCustomSettings();

    g_iSafezoneMode = core;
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
    return preset >= 0 && preset <= 52;
}

public any Native_KirinSafezoneIsCoreValid(Handle plugin, int numParams)
{
    return SafezoneCoreModeValid(GetNativeCell(1));
}

public void OnClientDisconnect(int client)
{
    if (client >= 1 && client <= MaxClients)
    {
        SafezoneRestoreCoreClient(client);
        g_bThirdPerson[client] = false;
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
    GascanFire_ResetRuntime(true);
    SmokerSmoke_ResetRuntime(true);
    SpitterAcid_ResetRuntime(true);
    SafezoneRemoveGuardianTotem();
    SafezoneRestoreAllTransientEffects();
    SafezoneResetCoreRuntime();
    SafezoneRestoreFirstAidDuration();
    for (int client = 1; client <= MaxClients; client++)
        SafezoneRestoreClient(client);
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

public void OnPluginStart() {
    // SuperTank v16 stable: create EMS path before VScript writes defaults.
    Everice_EnsureEmsDirectories();

    // Gascan Fire event runtime. Preset 0 is the original orange gascan style.
    GascanFire_ApplyPresetDefaults(0);
    GascanFire_ResetRuntime(false);
    SmokerSmoke_ResetRuntime(false);
    SpitterAcid_ResetRuntime(false);
    EventEffectsData_LoadCurrentMap();
    CreateTimer(0.25, Timer_GascanFireTick, 0, TIMER_REPEAT);
    CreateTimer(0.25, Timer_SmokerSmokeTick, 0, TIMER_REPEAT);
    CreateTimer(0.25, Timer_SpitterAcidTick, 0, TIMER_REPEAT);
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

    AutoExecConfig(true, "KirinBhop");

    RegAdminCmd("sm_spm", Command_SPMMain, ADMFLAG_SLAY);
    RegAdminCmd("sm_menu", Command_SPMMain, 0);
    RegAdminCmd("sm_kirinmenu_scan", Command_KirinMenuScan, 0);
    RegAdminCmd("sm_moriastatus", Command_MoriaStatus, ADMFLAG_SLAY);
    
    CreateTimer(0.1, Timer_SafeZoneCheck, _, TIMER_REPEAT);
    CreateTimer(1.0, Timer_VisualEffects, _, TIMER_REPEAT);
    CreateTimer(1.0, Timer_RefreshRadar, _, TIMER_REPEAT);
    CreateTimer(1.0, Timer_HealPlayers, _, TIMER_REPEAT);

    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client))
            SDKHook(client, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
    }

    HookEvent("player_hurt", Event_Damage);
    HookEvent("infected_hurt", Event_Damage);
    HookEvent("round_start", Event_Reset);
    HookEvent("weapon_fire", Event_InfiniteUpgradeWeaponFire, EventHookMode_Post);
    HookEvent("weapon_fire", Event_SafezoneSpecialWeaponFire, EventHookMode_Post);
    HookEvent("weapon_reload", Event_InfiniteUpgradeReload, EventHookMode_Post);
    HookEvent("weapon_reload", Event_SafezoneQuickReload, EventHookMode_Post);
    HookEvent("item_pickup", Event_InfiniteUpgradePickup, EventHookMode_Post);
    HookEvent("player_death", Event_SafezoneKillChargePlayer, EventHookMode_Post);
    HookEvent("infected_death", Event_SafezoneKillChargeCommon, EventHookMode_Post);
    HookEvent("witch_killed", Event_SafezoneKillChargeWitch, EventHookMode_Post);
    HookEvent("heal_success", Event_SafezoneHealingLink, EventHookMode_Post);
    HookEvent("revive_success", Event_SafezoneHealingLink, EventHookMode_Post);
    HookEvent("revive_begin", Event_SafezoneFastReviveBegin, EventHookMode_Post);
    HookEvent("revive_end", Event_SafezoneFastReviveEnd, EventHookMode_Post);
    HookEvent("tank_spawn", Event_KirinTankSpawn, EventHookMode_Post);
    HookEvent("finale_start", Event_SafezoneSpecialFinale, EventHookMode_PostNoCopy);
    HookEvent("finale_escape_start", Event_SafezoneSpecialFinale, EventHookMode_PostNoCopy);
    HookEvent("finale_vehicle_ready", Event_SafezoneSpecialFinale, EventHookMode_PostNoCopy);

    // Keep Bots Only authoritative for both L4D1 and L4D2 Survivor bots.
    // Silvers Flashlight may restore its own default/cookie state on spawn or
    // when a human is replaced by a bot, so re-apply Kirin's current state
    // shortly after those roster changes.
    HookEvent("player_spawn", Event_KirinFlashlightBotStateSync, EventHookMode_Post);
    HookEvent("player_team", Event_KirinFlashlightBotStateSync, EventHookMode_Post);
    HookEvent("player_bot_replace", Event_KirinFlashlightBotStateSync, EventHookMode_Post);
    HookEvent("bot_player_replace", Event_KirinFlashlightBotStateSync, EventHookMode_Post);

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

    // Flashlight entities reset with the map, but the Bots Only switch is manual.
    // Preserve the admin's last ON/OFF choice across map transitions; only reset
    // the command controller and re-apply that same choice after Silvers creates
    // the new map's flashlight entities.
    g_iKirinFlashlightControllerUserId = 0;
    CreateTimer(1.35, Timer_KirinFlashlightBotStateSync, 0, TIMER_FLAG_NO_MAPCHANGE);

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
    GascanFire_ResetRuntime(false);
    g_bGasFireHasSavedPos = false;
    SmokerSmoke_ResetRuntime(false);
    g_bSmokerSmokeHasSavedPos = false;
    SpitterAcid_ResetRuntime(false);
    g_bSpitterAcidHasSavedPos = false;
    KszMarks_OnMapEnd();
}

public void Event_KirinFlashlightBotStateSync(Event event, const char[] name, bool dontBroadcast)
{
    // Silvers Flashlight 2.23+ deliberately delays light creation by 1 second
    // after spawn. 0.45s was too early: Kirin sent OFF first, then Silvers
    // created the bot light afterwards. Run after that delayed creation instead.
    CreateTimer(1.35, Timer_KirinFlashlightBotStateSync, 0, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_KirinFlashlightBotStateSync(Handle timer, any data)
{
    int controller = KirinFlashlight_FindController();
    if (controller > 0)
        KirinFlashlight_ApplyBotsOnly(controller, g_bKirinFlashlightBotsOnly);

    return Plugin_Stop;
}


public void OnClientPutInServer(int client) 
{
    // Also retry when a human admin joins; map-start sync may run before any
    // valid sm_lightclient command owner exists. Use >1s to stay behind
    // Silvers' delayed flashlight creation.
    CreateTimer(1.35, Timer_KirinFlashlightBotStateSync, 0, TIMER_FLAG_NO_MAPCHANGE);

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
    g_fWallPhaseDistance[client] = 192.0;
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

    SDKHook(client, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
    SDKHook(client, SDKHook_OnTakeDamage, KirinNative_OnTakeDamage);
}

public Action OnClientSayCommand(int client, const char[] command, const char[] sArgs) {
    if (client <= 0 || !IsClientInGame(client)) return Plugin_Continue;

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
    // Resolved before Map/Infected and stored outside g_kvInfected.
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

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon) {
    if (!IsClientInGame(client))
        return Plugin_Continue;

    bool safezoneCommandChanged = false;
    if (!IsPlayerAlive(client))
        return safezoneCommandChanged ? Plugin_Changed : Plugin_Continue;

    if (
        g_bSafeZoneActive && !g_bSafezoneCollapsed &&
        SafezoneProtectionPhaseActive() &&
        GetClientTeam(client) == 3 && SafezoneIsEntityInside(client)
    )
    {
        int zombieClass = GetEntProp(client, Prop_Send, "m_zombieClass");
        bool spawnLocked = (g_iSafezoneMode == 17 || g_iSafezonePreset == 20) &&
            HasEntProp(client, Prop_Send, "m_isGhost") &&
            GetEntProp(client, Prop_Send, "m_isGhost") != 0;
        bool abilityJammed = g_iSafezoneMode == 18 && zombieClass >= 1 && zombieClass <= 6;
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

bool Admin_IsLooseItemClass(const char[] classname)
{
    // Weapons, melee, health items, throwables/bombs, carryables and their
    // weapon_*_spawn/item-spawn variants are all candidates. Do NOT blanket
    // exclude *_spawn here: a runtime plugin/VScript can create those too.
    // Admin_IsOriginalMapItem() is the authority that protects BSP/VMF items
    // from official maps AND custom maps by HammerID.
    if (StrContains(classname, "weapon_", false) == 0)
    {
        // Live thrown projectiles belong to Clear Temporary Effects. This menu
        // cleans loose inventory/pickup entities, not a bomb already in flight.
        if (StrContains(classname, "_projectile", false) != -1)
            return false;

        return true;
    }

    // Non-weapon pickup/support entities that can also be created dynamically.
    // Map-authored copies are still protected later by Admin_IsOriginalMapItem().
    return
        StrEqual(classname, "ammo_spawn", false) ||
        StrEqual(classname, "upgrade_spawn", false) ||
        StrEqual(classname, "upgrade_laser_sight", false) ||
        StrEqual(classname, "upgrade_ammo_incendiary", false) ||
        StrEqual(classname, "upgrade_ammo_explosive", false);
}

int Admin_GetLooseItemCarrier(int entity)
{
    // Base-entity owner path. Some pickup/support entities expose this directly.
    if (HasEntProp(entity, Prop_Send, "m_hOwnerEntity"))
    {
        int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
        if (owner > 0)
            return owner;
    }

    // Weapon-specific owner path. This protects weapons already carried in a
    // survivor/infected inventory when m_hOwnerEntity is empty.
    if (HasEntProp(entity, Prop_Send, "m_hOwner"))
    {
        int owner = GetEntPropEnt(entity, Prop_Send, "m_hOwner");
        if (owner > 0)
            return owner;
    }

    // Fallen Survivor loot can be parented to the infected model instead of
    // exposing either owner property.
    if (HasEntProp(entity, Prop_Data, "m_hMoveParent"))
    {
        int parent = GetEntPropEnt(entity, Prop_Data, "m_hMoveParent");
        if (parent > 0)
            return parent;
    }

    return -1;
}

bool Admin_IsFallenCarrier(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));
    if (!StrEqual(classname, "infected", false))
        return false;

    char model[PLATFORM_MAX_PATH];
    model[0] = '\0';
    if (HasEntProp(entity, Prop_Data, "m_ModelName"))
        GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));

    return StrContains(model, "fallen_survivor", false) != -1;
}

bool Admin_IsOriginalMapItem(int entity)
{
    // HammerID > 0 means the pickup/spawner was authored by the BSP/VMF.
    // This protects official maps and custom maps, even after a player drops
    // that same map-authored weapon/item again.
    if (HasEntProp(entity, Prop_Data, "m_iHammerID"))
        return GetEntProp(entity, Prop_Data, "m_iHammerID") > 0;

    return false;
}

void Admin_ClearLooseDroppedItems(int client)
{
    int removed = 0;
    int fallenRemoved = 0;
    int maxEntities = GetMaxEntities();
    char classname[64];

    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (!IsValidEntity(entity))
            continue;

        GetEntityClassname(entity, classname, sizeof(classname));
        if (!Admin_IsLooseItemClass(classname))
            continue;

        int carrier = Admin_GetLooseItemCarrier(entity);

        // Anything in a real player's/bot's inventory is protected.
        if (carrier >= 1 && carrier <= MaxClients && IsClientInGame(carrier))
            continue;

        bool fallenOwned = Admin_IsFallenCarrier(carrier);

        // Script-owned/parented entities are left alone. Fallen Survivor loot is
        // the deliberate exception because this cleanup is meant to remove it.
        if (carrier > MaxClients && IsValidEntity(carrier) && !fallenOwned)
            continue;

        // Original map pickups/spawners survive on official and custom maps.
        // Fallen loot is still removable even if a script/template copied a
        // HammerID onto the carried entity.
        if (!fallenOwned && Admin_IsOriginalMapItem(entity))
            continue;

        AcceptEntityInput(entity, "Kill");
        removed++;

        if (fallenOwned)
            fallenRemoved++;
    }

    CPrintToChat(
        client,
        "{olive}[Admin Cleanup]{default} Loose item/weapon/bomb dibersihkan: {lightgreen}%d{default} | Fallen loot: {lightgreen}%d{default}.",
        removed,
        fallenRemoved
    );
}

bool Admin_IsTemporaryEffectClass(const char[] classname)
{
    return
        StrEqual(classname, "inferno", false) ||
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

    return
        RSCP_QueryScript(0, code, result, sizeof(result)) &&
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
    return
        StrEqual(key, "IncreasedHP") ||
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

    // Dedicated movement slot is loaded before generic commands.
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
    // Movement is intentionally not part of the infected command database.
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

// ============================================================================
// INFINITE UPGRADES - SourceMod port of Admin System InfiniteUpgradeCmd
// 0 = Stop, 1 = Incendiary, 2 = Explosive, 3 = Laser
// ============================================================================
void SetInfiniteUpgrade(int client, int mode)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) ||
        GetClientTeam(client) != 2)
        return;

    if (mode == 0)
    {
        g_bInfiniteIncendiary[client] = false;
        g_bInfiniteExplosive[client] = false;
        g_bInfiniteLaser[client] = false;

        CPrintToChat(client, "{olive}[SPM]{default} Infinite Upgrade dihentikan.");
        return;
    }

    if (mode == 1)
    {
        // Admin System: incendiary dan explosive saling menggantikan.
        g_bInfiniteExplosive[client] = false;
        g_bInfiniteIncendiary[client] = true;
        GiveInfiniteUpgradeNow(client, "incendiary_ammo");
        CPrintToChat(client, "{olive}[SPM]{default} Infinite {lightgreen}Incendiary Ammo{default} aktif.");
    }
    else if (mode == 2)
    {
        g_bInfiniteIncendiary[client] = false;
        g_bInfiniteExplosive[client] = true;
        GiveInfiniteUpgradeNow(client, "explosive_ammo");
        CPrintToChat(client, "{olive}[SPM]{default} Infinite {lightgreen}Explosive Ammo{default} aktif.");
    }
    else if (mode == 3)
    {
        // Sama seperti Admin System: laser boleh kekal bersama ammo upgrade.
        g_bInfiniteLaser[client] = true;
        GiveInfiniteUpgradeNow(client, "laser_sight");
        CPrintToChat(client, "{olive}[SPM]{default} Infinite {lightgreen}Laser Sight{default} aktif.");
    }
}

void GiveInfiniteUpgradeNow(int client, const char[] upgrade)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 2)
        return;

    int flags = GetCommandFlags("upgrade_add");
    SetCommandFlags("upgrade_add", flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "upgrade_add %s", upgrade);
    SetCommandFlags("upgrade_add", flags);
}

void RefreshInfiniteUpgrade(int client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 2)
        return;

    int weapon = GetPlayerWeaponSlot(client, 0);
    if (weapon <= MaxClients || !IsValidEntity(weapon))
        return;

    // VSLib Admin System mengisi semula m_nUpgradedPrimaryAmmoLoaded
    // ketika weapon_fire supaya upgrade ammo tidak habis.
    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client])
    {
        if (HasEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded"))
        {
            int clip = 0;
            if (HasEntProp(weapon, Prop_Send, "m_iClip1"))
                clip = GetEntProp(weapon, Prop_Send, "m_iClip1");

            // Pastikan sentiasa ada upgrade rounds yang banyak.
            int upgraded = GetEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded");
            if (upgraded < clip + 1)
                SetEntProp(weapon, Prop_Send, "m_nUpgradedPrimaryAmmoLoaded", clip + 1);
        }

        // Re-apply type, terutama selepas tukar/pickup senjata.
        if (g_bInfiniteIncendiary[client])
            GiveInfiniteUpgradeNow(client, "incendiary_ammo");
        else if (g_bInfiniteExplosive[client])
            GiveInfiniteUpgradeNow(client, "explosive_ammo");
    }

    if (g_bInfiniteLaser[client])
        GiveInfiniteUpgradeNow(client, "laser_sight");
}

public void Event_InfiniteUpgradeWeaponFire(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client <= 0)
        return;

    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client] || g_bInfiniteLaser[client])
        RequestFrame(Frame_RefreshInfiniteUpgrade, GetClientUserId(client));
}

public void Event_InfiniteUpgradeReload(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client <= 0)
        return;

    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client] || g_bInfiniteLaser[client])
        RequestFrame(Frame_RefreshInfiniteUpgrade, GetClientUserId(client));
}

public void Event_InfiniteUpgradePickup(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client <= 0)
        return;

    if (g_bInfiniteIncendiary[client] || g_bInfiniteExplosive[client] || g_bInfiniteLaser[client])
        RequestFrame(Frame_RefreshInfiniteUpgrade, GetClientUserId(client));
}

public void Frame_RefreshInfiniteUpgrade(any userid)
{
    int client = GetClientOfUserId(userid);
    if (client > 0)
        RefreshInfiniteUpgrade(client);
}

void ReopenUnlimitedCategoryMenu(int client, const char[] category) {
    if (StrEqual(category, "rifles")) Menu_Unlimited_Rifles(client);
    else if (StrEqual(category, "shotguns")) Menu_Unlimited_Shotguns(client);
    else if (StrEqual(category, "snipers")) Menu_Unlimited_Snipers(client);
    else if (StrEqual(category, "smgs")) Menu_Unlimited_SMG(client);
    else if (StrEqual(category, "pistols")) Menu_Unlimited_Pistols(client);
    else if (StrEqual(category, "special")) Menu_Unlimited_Special(client);
    else if (StrEqual(category, "melee")) Menu_Unlimited_Melee(client);
    else if (StrEqual(category, "bombs")) Menu_Unlimited_Bombs(client);
    else if (StrEqual(category, "items")) Menu_Unlimited_Items(client);
    else if (StrEqual(category, "upgrades")) Menu_Unlimited_Upgrades(client);
    else if (StrEqual(category, "misc")) Menu_Unlimited_Misc(client);
}

void SpawnUnlimitedItem(int client, const char[] itemCode, const char[] category, const char[] displayName)
{
    if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    // Port terus daripada VSLib::Utils::SpawnWeapon():
    // Count = 0  -> SpawnFlags = 10, Count = 1
    // Ammo       -> 999999 (sama seperti AdminSystem.WeaponCmd)
    // Pos/angles -> crosshair, yaw + 90, roll 90

    float eyePos[3], eyeAng[3], spawnPos[3], spawnAng[3];
    GetClientEyePosition(client, eyePos);
    GetClientEyeAngles(client, eyeAng);

    TR_TraceRayFilter(
        eyePos,
        eyeAng,
        MASK_SOLID,
        RayType_Infinite,
        TraceEntityFilterPlayer,
        client
    );

    if (!TR_DidHit())
    {
        CPrintToChat(client, "{olive}[SPM]{default} Tiada permukaan pada crosshair.");
        return;
    }

    TR_GetEndPosition(spawnPos);
    spawnPos[2] += 2.0;

    spawnAng[0] = 0.0;
    spawnAng[1] = eyeAng[1] + 90.0;
    spawnAng[2] = 90.0;

    // VSLib SpawnWeapon Count == 0:
    const int VSLIB_UNLIMITED_COUNT = 1;
    const int VSLIB_UNLIMITED_SPAWNFLAGS = 10;
    const int VSLIB_AMMO = 999999;

    char spawnClass[96];
    char weaponSelection[64];
    char model[PLATFORM_MAX_PATH];
    char meleeName[64];

    bool isCSSSpecial = false;
    bool isMelee = false;
    bool setModel = false;
    int weaponID = -1;

    weaponSelection[0] = '\0';
    model[0] = '\0';
    meleeName[0] = '\0';

    // ------------------------------------------------------------
    // Melee
    // ------------------------------------------------------------
    if (StrEqual(category, "melee", false))
    {
        if (StrEqual(itemCode, "chainsaw", false))
        {
            strcopy(spawnClass, sizeof(spawnClass), "weapon_chainsaw_spawn");
        }
        else
        {
            strcopy(spawnClass, sizeof(spawnClass), "weapon_melee_spawn");
            strcopy(meleeName, sizeof(meleeName), itemCode);
            isMelee = true;
        }
    }
    // ------------------------------------------------------------
    // Laser upgrade box is its own entity, not weapon_*_spawn.
    // ------------------------------------------------------------
    else if (StrEqual(itemCode, "upgrade_laser_sight", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "upgrade_laser_sight");
    }
    // ------------------------------------------------------------
    // Gnome menu alias.
    // ------------------------------------------------------------
    else if (StrEqual(itemCode, "gnome", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_gnome_spawn");
    }
    // ------------------------------------------------------------
    // Four CS:S weapons exactly as VSLib SpawnWeapon().
    // They use generic weapon_spawn + weapon_selection/model/m_weaponID.
    // ------------------------------------------------------------
    else if (StrEqual(itemCode, "weapon_smg_mp5", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_smg");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_smg_mp5.mdl");
        weaponID = 33;
        isCSSSpecial = true;
        setModel = true;
    }
    else if (StrEqual(itemCode, "weapon_rifle_sg552", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_rifle");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_rifle_sg552.mdl");
        weaponID = 34;
        isCSSSpecial = true;
        setModel = true;
    }
    else if (StrEqual(itemCode, "weapon_sniper_awp", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_sniper_military");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_sniper_awp.mdl");
        weaponID = 35;
        isCSSSpecial = true;
        setModel = true;
    }
    else if (StrEqual(itemCode, "weapon_sniper_scout", false))
    {
        strcopy(spawnClass, sizeof(spawnClass), "weapon_spawn");
        strcopy(weaponSelection, sizeof(weaponSelection), "weapon_sniper_military");
        strcopy(model, sizeof(model), "models/w_models/weapons/w_sniper_scout.mdl");
        weaponID = 36;
        isCSSSpecial = true;
        setModel = true;
    }
    // ------------------------------------------------------------
    // Normal VSLib behavior:
    // if no _spawn suffix, append _spawn.
    // ------------------------------------------------------------
    else
    {
        if (StrContains(itemCode, "_spawn", false) == -1)
            Format(spawnClass, sizeof(spawnClass), "%s_spawn", itemCode);
        else
            strcopy(spawnClass, sizeof(spawnClass), itemCode);
    }

    int entity = CreateEntityByName(spawnClass);
    if (entity == -1)
    {
        CPrintToChat(client, "{olive}[SPM]{default} Gagal CreateEntityByName: {red}%s", spawnClass);
        return;
    }

    // VSLib CreateEntity() inserts all keyvalues before entity creation/spawn.
    // SourceMod equivalent: DispatchKeyValue before DispatchSpawn.
    char buffer[32];

    IntToString(VSLIB_UNLIMITED_COUNT, buffer, sizeof(buffer));
    DispatchKeyValue(entity, "count", buffer);

    IntToString(VSLIB_UNLIMITED_SPAWNFLAGS, buffer, sizeof(buffer));
    DispatchKeyValue(entity, "spawnflags", buffer);

    IntToString(VSLIB_AMMO, buffer, sizeof(buffer));
    DispatchKeyValue(entity, "ammo", buffer);

    if (isCSSSpecial)
    {
        DispatchKeyValue(entity, "spawn_without_director", "1");
        DispatchKeyValue(entity, "weapon_selection", weaponSelection);
    }

    if (isMelee)
    {
        DispatchKeyValue(entity, "melee_weapon", meleeName);
    }

    DispatchSpawn(entity);

    if (!IsValidEntity(entity))
    {
        CPrintToChat(client, "{olive}[SPM]{default} Entity gagal selepas DispatchSpawn: {red}%s", spawnClass);
        return;
    }

    ActivateEntity(entity);
    TeleportEntity(entity, spawnPos, spawnAng, NULL_VECTOR);

    // Sama seperti VSLib special CSS handling.
    if (setModel)
    {
        if (!IsModelPrecached(model))
            PrecacheModel(model, true);

        SetEntityModel(entity, model);

        if (weaponID >= 0 && HasEntProp(entity, Prop_Send, "m_weaponID"))
            SetEntProp(entity, Prop_Send, "m_weaponID", weaponID);
        else if (weaponID >= 0 && HasEntProp(entity, Prop_Data, "m_weaponID"))
            SetEntProp(entity, Prop_Data, "m_weaponID", weaponID);
    }

    RegisterSpawnedObject(entity);

    CPrintToChat(client, "{olive}[SPM]{default} Unlimited: {blue}%s {default}muncul! Jumlah spawn: {blue}%d", displayName, 1);
}

// -----------------------------------------------------------------------------
// 05. MAPS LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// ============================================================================
// -----------------------------------------------------------------------------
// 06. CVAR / SURVIVOR / EVENT / WARP / ACTION LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
void ApplyWarpTarget(int admin, const char[] warpType, const char[] targetCode)
{
    bool selected[MAXPLAYERS + 1];
    int selectedCount = 0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i))
            continue;

        bool match = false;

        if (StrEqual(targetCode, "all"))
            match = true;
        else if (StrEqual(targetCode, "bot"))
            match = IsFakeClient(i);
        else if (StrEqual(targetCode, "me"))
            match = (i == admin);
        else
            match = WarpSurvivorModelMatches(i, targetCode);

        if (match)
        {
            selected[i] = true;
            selectedCount++;
        }
    }

    if (selectedCount <= 0)
    {
        CPrintToChat(admin, "{olive}[SPM]{default} Survivor target tidak dijumpai.");
        return;
    }

    // ------------------------------------------------------------------------
    // WARP HERE
    // ------------------------------------------------------------------------
    if (StrEqual(warpType, "warp_here"))
    {
        // Untuk All kita kekalkan command Valve asal.
        if (StrEqual(targetCode, "all"))
        {
            ExecuteCheatCommand(admin, "warp_all_survivors_here", "");
            return;
        }

        float aim[3];
        GetClientAimCoordinates(admin, aim);
        aim[2] += 10.0;

        int slot = 0;
        for (int i = 1; i <= MaxClients; i++)
        {
            if (!selected[i])
                continue;

            float pos[3];
            pos = aim;

            // Sedikit jarak supaya beberapa bot tidak bertindan.
            if (selectedCount > 1)
            {
                float angle = float(slot) * 45.0;
                pos[0] += Cosine(DegToRad(angle)) * 28.0;
                pos[1] += Sine(DegToRad(angle)) * 28.0;
            }

            TeleportEntity(i, pos, NULL_VECTOR, NULL_VECTOR);
            slot++;
        }

        return;
    }

    // ------------------------------------------------------------------------
    // WARP TO START AREA
    // warp_to_start_area memang command single-player: siapa yang menjalankan
    // command itulah yang dipindahkan.
    // ------------------------------------------------------------------------
    if (StrEqual(warpType, "warp_to_start"))
    {
        for (int i = 1; i <= MaxClients; i++)
        {
            if (selected[i])
                ExecuteCheatCommand(i, "warp_to_start_area", "");
        }

        return;
    }

    // ------------------------------------------------------------------------
    // WARP TO SAFEROOM / CHECKPOINT
    //
    // Valve tidak menyediakan "warp satu survivor ke checkpoint".
    // Jadi:
    // 1. Simpan posisi survivor yang TIDAK dipilih.
    // 2. Jalankan command Valve warp_all_survivors_to_checkpoint.
    // 3. Next frame, survivor yang tidak dipilih dipulangkan ke posisi asal.
    //
    // Target yang dipilih sahaja akan kekal di checkpoint.
    // ------------------------------------------------------------------------
    if (StrEqual(warpType, "warp_to_cp"))
    {
        if (StrEqual(targetCode, "all"))
        {
            ExecuteCheatCommand(admin, "warp_all_survivors_to_checkpoint", "");
            return;
        }

        DataPack pack = new DataPack();

        int restoreCount = 0;
        for (int i = 1; i <= MaxClients; i++)
        {
            if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i) || selected[i])
                continue;

            restoreCount++;
        }

        pack.WriteCell(restoreCount);

        for (int i = 1; i <= MaxClients; i++)
        {
            if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i) || selected[i])
                continue;

            float pos[3], ang[3], vel[3];
            GetClientAbsOrigin(i, pos);
            GetClientAbsAngles(i, ang);
            GetEntPropVector(i, Prop_Data, "m_vecVelocity", vel);

            pack.WriteCell(GetClientUserId(i));

            pack.WriteFloat(pos[0]);
            pack.WriteFloat(pos[1]);
            pack.WriteFloat(pos[2]);

            pack.WriteFloat(ang[0]);
            pack.WriteFloat(ang[1]);
            pack.WriteFloat(ang[2]);

            pack.WriteFloat(vel[0]);
            pack.WriteFloat(vel[1]);
            pack.WriteFloat(vel[2]);
        }

        ExecuteCheatCommand(admin, "warp_all_survivors_to_checkpoint", "");

        if (restoreCount > 0)
        {
            RequestFrame(Frame_RestoreUnselectedSurvivors, pack);
        }
        else
        {
            delete pack;
        }
    }
}

public void Frame_RestoreUnselectedSurvivors(any data)
{
    DataPack pack = view_as<DataPack>(data);
    pack.Reset();

    int count = pack.ReadCell();

    for (int n = 0; n < count; n++)
    {
        int userid = pack.ReadCell();

        float pos[3], ang[3], vel[3];

        pos[0] = pack.ReadFloat();
        pos[1] = pack.ReadFloat();
        pos[2] = pack.ReadFloat();

        ang[0] = pack.ReadFloat();
        ang[1] = pack.ReadFloat();
        ang[2] = pack.ReadFloat();

        vel[0] = pack.ReadFloat();
        vel[1] = pack.ReadFloat();
        vel[2] = pack.ReadFloat();

        int client = GetClientOfUserId(userid);

        if (client > 0 && IsClientInGame(client) && GetClientTeam(client) == 2 && IsPlayerAlive(client))
        {
            TeleportEntity(client, pos, ang, vel);
        }
    }

    delete pack;
}

bool WarpSurvivorModelMatches(int client, const char[] modelCode)
{
    char model[128];
    GetClientModel(client, model, sizeof(model));

    return StrContains(model, modelCode, false) != -1;
}

// Fungsi pembantu supaya karakter yang ditekan (cth: Zoey) betul-betul datang ke aim kau
stock void WarpSpecificSurvivorByName(int client, const char[] targetChar) {
    float vTargetPos[3];
    GetClientAimCoordinates(client, vTargetPos);
    vTargetPos[2] += 10.0; // Elak terbenam

    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i)) {
            char modelName[128];
            GetClientModel(i, modelName, sizeof(modelName));
            
            bool isMatch = false;
            if (StrEqual(targetChar, "ellis", false) && StrContains(modelName, "gambler", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "coach", false) && StrContains(modelName, "coach", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "rochelle", false) && StrContains(modelName, "producer", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "nick", false) && StrContains(modelName, "mechanic", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "zoey", false) && StrContains(modelName, "teenangst", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "bill", false) && StrContains(modelName, "namvet", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "francis", false) && StrContains(modelName, "biker", false) != -1) isMatch = true;
            else if (StrEqual(targetChar, "louis", false) && StrContains(modelName, "manager", false) != -1) isMatch = true;

            if (isMatch) {
                TeleportEntity(i, vTargetPos, NULL_VECTOR, NULL_VECTOR);
                break;
            }
        }
    }
}

// Fungsi Ambil Koordinat Ikut Aim/Crosshair Pemain (Versi Standard & Stabil)
bool GetClientAimCoordinates(int client, float vResult[3]) {
    float vAngles[3], vOrigin[3];
    GetClientEyePosition(client, vOrigin);
    GetClientEyeAngles(client, vAngles);

    // Guna TR_TraceRay standard SourceMod
    TR_TraceRayFilter(vOrigin, vAngles, MASK_PLAYERSOLID, RayType_Infinite, TraceRayDontHitSelf, client);
    
    if (TR_DidHit()) {
        TR_GetEndPosition(vResult);
        return true;
    }
    
    // Fallback ke hadapan pemain jika tidak kena apa-apa permukaan
    GetClientAbsOrigin(client, vResult);
    float fwd[3];
    GetAngleVectors(vAngles, fwd, NULL_VECTOR, NULL_VECTOR);
    vResult[0] += fwd[0] * 100.0;
    vResult[1] += fwd[1] * 100.0;
    
    return false;
}

public bool TraceRayDontHitSelf(int entity, int mask, any data) {
    return entity != data;
}

// 2. Fungsi Warp Infected Mengikut Kelas (Dilengkapi Taburan Rawak Supaya Kemas & Tak Bertindan)
stock void WarpInfectedByClass(int client, int targetClass) {
    float vTargetPos[3];
    GetClientAimCoordinates(client, vTargetPos); // Ambil kedudukan aim
    
    // Loop dan warp setiap Special Infected yang aktif
    for (int i = 1; i <= MaxClients; i++) {
        if (IsClientInGame(i) && GetClientTeam(i) == 3) {
            int class = GetEntProp(i, Prop_Send, "m_zombieClass");
            
            if (targetClass == 0 || class == targetClass) {
                if (IsPlayerAlive(i)) {
                    // Beri jarak taburan rawak (radius 80.0) seperti gaya Director
                    float finalPos[3];
                    finalPos[0] = vTargetPos[0] + GetRandomFloat(-80.0, 80.0);
                    finalPos[1] = vTargetPos[1] + GetRandomFloat(-80.0, 80.0);
                    finalPos[2] = vTargetPos[2] + 10.0; // Naikkan sikit dari lantai
                    
                    TeleportEntity(i, finalPos, NULL_VECTOR, NULL_VECTOR);
                }
            }
        }
    }
}

// 3. Fungsi Warp Witch & Witch Bride Ikut Aim (Dengan Taburan Offset Juga)
stock void WarpWitchByType(int client, bool isBride) {
    float vTargetPos[3];
    GetClientAimCoordinates(client, vTargetPos);
    
    int entity = -1;
    char model[128];

    while ((entity = FindEntityByClassname(entity, "witch")) != -1) {
        if (IsValidEntity(entity)) {
            GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));
            
            bool match = false;
            if (isBride && StrContains(model, "bride", false) != -1) {
                match = true;
            } else if (!isBride && StrContains(model, "bride", false) == -1) {
                match = true;
            }

            if (match) {
                float finalPos[3];
                finalPos[0] = vTargetPos[0] + GetRandomFloat(-40.0, 40.0);
                finalPos[1] = vTargetPos[1] + GetRandomFloat(-40.0, 40.0);
                finalPos[2] = vTargetPos[2] + 10.0;

                TeleportEntity(entity, finalPos, NULL_VECTOR, NULL_VECTOR);
                break;
            }
        }
    }
}

// --------------------------------------------------------------------------
// Action name helper
// --------------------------------------------------------------------------
void GetActionName(ActionType action, char[] buffer, int maxlen)
{
    switch (action)
    {
        case Action_Kill:       strcopy(buffer, maxlen, "Kill");
        case Action_Ignite:     strcopy(buffer, maxlen, "Ignite");
        case Action_Extinguish: strcopy(buffer, maxlen, "Extinguish");
        case Action_Stagger:    strcopy(buffer, maxlen, "Stagger");
        case Action_Vomit:      strcopy(buffer, maxlen, "Vomit");
    }
}

// --------------------------------------------------------------------------
// Get source position for Stagger.
// L4D_StaggerPlayer(target, source_ent, source_position) akan menolak target
// menjauh daripada source_position, jadi ini menghasilkan rasa seperti shove.
// --------------------------------------------------------------------------
void GetActionSource(int admin, int target, float source[3])
{
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
    {
        GetClientAbsOrigin(admin, source);

        // Kalau admin ialah target sendiri, letakkan source sedikit di depan
        // target supaya dia tetap mendapat arah stagger yang jelas.
        if (admin == target)
        {
            float ang[3];
            GetClientEyeAngles(target, ang);
            GetAngleVectors(ang, source, NULL_VECTOR, NULL_VECTOR);

            float pos[3];
            GetClientAbsOrigin(target, pos);
            source[0] = pos[0] + source[0] * 50.0;
            source[1] = pos[1] + source[1] * 50.0;
            source[2] = pos[2] + source[2] * 50.0;
        }
        return;
    }

    if (target >= 1 && target <= MaxClients && IsClientInGame(target))
    {
        GetClientAbsOrigin(target, source);
        source[0] += 50.0;
    }
    else if (IsValidEntity(target))
    {
        GetEntPropVector(target, Prop_Send, "m_vecOrigin", source);
        source[0] += 50.0;
    }
    else
    {
        source = NULL_VECTOR;
    }
}

// --------------------------------------------------------------------------
// Stagger player / special infected.
// --------------------------------------------------------------------------
void Action_StaggerPlayer(int admin, int target)
{
    if (target < 1 || target > MaxClients)
        return;

    if (!IsClientInGame(target) || !IsPlayerAlive(target))
        return;

    float source[3];
    GetActionSource(admin, target, source);

    // Ini native engine CTerrorPlayer::Stagger melalui Left4DHooks.
    L4D_StaggerPlayer(target, (admin >= 1 && admin <= MaxClients && IsClientInGame(admin)) ? admin : 0, source);
}

// --------------------------------------------------------------------------
// Vomit player / special infected.
// Ini ialah OnVomitedUpon sebenar, sama konsep dengan terkena muntah Boomer.
// --------------------------------------------------------------------------
void Action_VomitPlayer(int admin, int target)
{
    if (target < 1 || target > MaxClients)
        return;

    if (!IsClientInGame(target) || !IsPlayerAlive(target))
        return;

    int attacker = 0;
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
        attacker = admin;

    L4D_CTerrorPlayer_OnVomitedUpon(target, attacker);
}

// --------------------------------------------------------------------------
// Common infected / Witch stagger.
// Common infected bukan CTerrorPlayer, jadi gunakan DMG_STUMBLE yang memang
// merupakan stumble damage type L4D2.
// --------------------------------------------------------------------------
void Action_StaggerEntity(int admin, int entity)
{
    if (!IsValidEntity(entity))
        return;

    int attacker = 0;
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
        attacker = admin;

    SDKHooks_TakeDamage(entity, attacker, attacker, 0.0, KIRIN_DMG_STUMBLE);
}

// --------------------------------------------------------------------------
// Common infected / Witch vomit.
// L4D2 menyediakan native khusus untuk entity infected yang terkena bile.
// --------------------------------------------------------------------------
void Action_VomitEntity(int admin, int entity)
{
    if (!IsValidEntity(entity))
        return;

    int attacker = 0;
    if (admin >= 1 && admin <= MaxClients && IsClientInGame(admin))
        attacker = admin;

    L4D2_Infected_OnHitByVomitJar(entity, attacker);
}

// --------------------------------------------------------------------------
// Universal action pada player/entity.
// --------------------------------------------------------------------------
void ApplyActionToTarget(int admin, int target, ActionType action)
{
    if (target >= 1 && target <= MaxClients)
    {
        if (!IsClientInGame(target) || !IsPlayerAlive(target))
            return;

        switch (action)
        {
            case Action_Kill:
                ForcePlayerSuicide(target);

            case Action_Ignite:
                IgniteEntity(target, 9999.0);

            case Action_Extinguish:
                ExtinguishEntity(target);

            case Action_Stagger:
                Action_StaggerPlayer(admin, target);

            case Action_Vomit:
                Action_VomitPlayer(admin, target);
        }
        return;
    }

    if (!IsValidEntity(target))
        return;

    switch (action)
    {
        case Action_Kill:
            AcceptEntityInput(target, "Kill");

        case Action_Ignite:
            IgniteEntity(target, 9999.0);

        case Action_Extinguish:
            ExtinguishEntity(target);

        case Action_Stagger:
            Action_StaggerEntity(admin, target);

        case Action_Vomit:
            Action_VomitEntity(admin, target);
    }
}

// --------------------------------------------------------------------------
// Survivor model lookup.
// --------------------------------------------------------------------------
bool IsSurvivorCharacter(int client, const char[] character)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    if (GetClientTeam(client) != 2 || !IsPlayerAlive(client))
        return false;

    char model[128];
    GetClientModel(client, model, sizeof(model));
    return (StrContains(model, character, false) != -1);
}

// --------------------------------------------------------------------------
// Infected class lookup.
// --------------------------------------------------------------------------
bool IsSpecialInfectedClass(int client, int zombieClass)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    if (GetClientTeam(client) != 3 || !IsPlayerAlive(client))
        return false;

    return GetEntProp(client, Prop_Send, "m_zombieClass") == zombieClass;
}

bool IsWitchEntity(int entity, bool bride)
{
    if (!IsValidEntity(entity))
        return false;

    if (!HasEntProp(entity, Prop_Data, "m_ModelName"))
        return false;

    char model[128];
    GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));

    bool isBride = (StrContains(model, "bride", false) != -1);
    return bride ? isBride : !isBride;
}

// --------------------------------------------------------------------------
// Apply action to ALL survivors.
// --------------------------------------------------------------------------
void ApplyActionAllSurvivors(int admin, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i))
            ApplyActionToTarget(admin, i, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to survivor bot only.
// --------------------------------------------------------------------------
void ApplyActionSurvivorBots(int admin, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && IsFakeClient(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i))
            ApplyActionToTarget(admin, i, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to one survivor character type.
// --------------------------------------------------------------------------
void ApplyActionSurvivorCharacter(int admin, const char[] character, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsSurvivorCharacter(i, character))
            ApplyActionToTarget(admin, i, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to ALL infected.
// Includes:
//   - common infected
//   - witch
//   - witch bride
//   - all special infected players
// --------------------------------------------------------------------------
void ApplyActionAllInfected(int admin, ActionType action)
{
    // Special infected + Tank
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && GetClientTeam(i) == 3 && IsPlayerAlive(i))
            ApplyActionToTarget(admin, i, action);
    }

    // Common infected
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "infected")) != -1)
    {
        if (IsValidEntity(entity))
            ApplyActionToTarget(admin, entity, action);
    }

    // Witch / Witch Bride
    entity = -1;
    while ((entity = FindEntityByClassname(entity, "witch")) != -1)
    {
        if (IsValidEntity(entity))
            ApplyActionToTarget(admin, entity, action);
    }
}

// --------------------------------------------------------------------------
// Apply action to a specific infected type.
// --------------------------------------------------------------------------
void ApplyActionInfectedType(int admin, int zombieClass, ActionType action)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsSpecialInfectedClass(i, zombieClass))
            ApplyActionToTarget(admin, i, action);
    }
}

void ApplyActionWitches(int admin, bool bride, ActionType action)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "witch")) != -1)
    {
        if (IsWitchEntity(entity, bride))
            ApplyActionToTarget(admin, entity, action);
    }
}

// ============================================================================
// CHAT ACTION CONFIG
// ============================================================================

bool ParseChatActionType(const char[] name, ActionType &action)
{
    if (StrEqual(name, "kill", false))
    {
        action = Action_Kill;
        return true;
    }

    if (StrEqual(name, "stagger", false))
    {
        action = Action_Stagger;
        return true;
    }

    if (StrEqual(name, "vomit", false))
    {
        action = Action_Vomit;
        return true;
    }

    if (StrEqual(name, "ignite", false))
    {
        action = Action_Ignite;
        return true;
    }

    if (StrEqual(name, "ext", false) || StrEqual(name, "extinguish", false))
    {
        action = Action_Extinguish;
        return true;
    }

    return false;
}

bool TryRunDirectActionChat(int client, const char[] chat)
{
    char buffer[128];
    strcopy(buffer, sizeof(buffer), chat);

    char actionName[24];
    int pos = BreakString(buffer, actionName, sizeof(actionName));

    if (pos == -1)
        return false;

    ActionType action;
    if (!ParseChatActionType(actionName, action))
        return false;

    char target[32];
    strcopy(target, sizeof(target), buffer[pos]);
    TrimString(target);

    if (target[0] == '\0')
    {
        CPrintToChat(
            client,
            "{green}[Action]{default} Guna: {blue}%s <target>",
            actionName
        );
        return true;
    }

    // Auto-detect target:
    // Survivor: coach/nick/rochelle/ellis/bill/zoey/louis/francis/me/bot/survivors
    // Infected: boomer/smoker/hunter/spitter/jockey/charger/tank/witch/witch_bride/infected
    if (IsChatSurvivorTarget(target))
    {
        RunConfiguredSurvivorAction(client, action, target);
        return true;
    }

    if (IsChatInfectedTarget(target))
    {
        RunConfiguredInfectedAction(client, action, target);
        return true;
    }

    CPrintToChat(client, "{green}[Action]{default} Target tidak sah: {red}%s", target);
    return true;
}

bool IsChatSurvivorTarget(const char[] target)
{
    return StrEqual(target, "coach", false)
        || StrEqual(target, "nick", false)
        || StrEqual(target, "rochelle", false)
        || StrEqual(target, "ellis", false)
        || StrEqual(target, "bill", false)
        || StrEqual(target, "zoey", false)
        || StrEqual(target, "louis", false)
        || StrEqual(target, "francis", false)
        || StrEqual(target, "me", false)
        || StrEqual(target, "onlyme", false)
        || StrEqual(target, "bot", false)
        || StrEqual(target, "bots", false)
        || StrEqual(target, "survivor", false)
        || StrEqual(target, "survivors", false);
}

bool IsChatInfectedTarget(const char[] target)
{
    return StrEqual(target, "boomer", false)
        || StrEqual(target, "smoker", false)
        || StrEqual(target, "hunter", false)
        || StrEqual(target, "spitter", false)
        || StrEqual(target, "jockey", false)
        || StrEqual(target, "charger", false)
        || StrEqual(target, "tank", false)
        || StrEqual(target, "witch", false)
        || StrEqual(target, "witch_bride", false)
        || StrEqual(target, "witchbride", false)
        || StrEqual(target, "bride", false)
        || StrEqual(target, "infected", false);
}

bool RunConfiguredAction(
    int client,
    const char[] actionName,
    const char[] team,
    const char[] target
)
{
    ActionType action;

    if (!ParseChatActionType(actionName, action))
    {
        CPrintToChat(
            client,
            "{green}[Action]{default} Action tidak sah: {red}%s",
            actionName
        );
        return false;
    }

    if (StrEqual(team, "survivor", false) || StrEqual(team, "survivors", false))
    {
        return RunConfiguredSurvivorAction(client, action, target);
    }

    if (StrEqual(team, "infected", false) || StrEqual(team, "infection", false))
    {
        return RunConfiguredInfectedAction(client, action, target);
    }

    CPrintToChat(
        client,
        "{green}[Action]{default} Team mesti {blue}survivor{default} atau {blue}infected{default}."
    );
    return false;
}

bool RunConfiguredSurvivorAction(int client, ActionType action, const char[] target)
{
    if (StrEqual(target, "all", false) ||
        StrEqual(target, "survivor", false) ||
        StrEqual(target, "survivors", false))
    {
        ApplyActionAllSurvivors(client, action);
    }
    else if (StrEqual(target, "bot", false) || StrEqual(target, "bots", false))
    {
        ApplyActionSurvivorBots(client, action);
    }
    else if (StrEqual(target, "me", false) || StrEqual(target, "onlyme", false))
    {
        if (GetClientTeam(client) == 2 && IsPlayerAlive(client))
            ApplyActionToTarget(client, client, action);
    }
    else
    {
        char modelCode[32];

        if (StrEqual(target, "coach", false))
            strcopy(modelCode, sizeof(modelCode), "coach");
        else if (StrEqual(target, "nick", false))
            strcopy(modelCode, sizeof(modelCode), "gambler");
        else if (StrEqual(target, "rochelle", false))
            strcopy(modelCode, sizeof(modelCode), "producer");
        else if (StrEqual(target, "ellis", false))
            strcopy(modelCode, sizeof(modelCode), "mechanic");
        else if (StrEqual(target, "bill", false))
            strcopy(modelCode, sizeof(modelCode), "namvet");
        else if (StrEqual(target, "zoey", false))
            strcopy(modelCode, sizeof(modelCode), "teenangst");
        else if (StrEqual(target, "louis", false))
            strcopy(modelCode, sizeof(modelCode), "manager");
        else if (StrEqual(target, "francis", false))
            strcopy(modelCode, sizeof(modelCode), "biker");
        else
        {
            CPrintToChat(
                client,
                "{green}[Action]{default} Survivor target tidak sah: {red}%s",
                target
            );
            return false;
        }

        ApplyActionSurvivorCharacter(client, modelCode, action);
    }

    char actionText[32];
    GetActionName(action, actionText, sizeof(actionText));

    CPrintToChat(
        client,
        "{green}[Action]{default} %s Survivor -> {blue}%s",
        actionText,
        target
    );

    return true;
}

bool RunConfiguredInfectedAction(int client, ActionType action, const char[] target)
{
    if (StrEqual(target, "all", false) ||
        StrEqual(target, "infected", false))
    {
        ApplyActionAllInfected(client, action);
    }
    else if (StrEqual(target, "smoker", false))
    {
        ApplyActionInfectedType(client, 1, action);
    }
    else if (StrEqual(target, "boomer", false))
    {
        ApplyActionInfectedType(client, 2, action);
    }
    else if (StrEqual(target, "hunter", false))
    {
        ApplyActionInfectedType(client, 3, action);
    }
    else if (StrEqual(target, "spitter", false))
    {
        ApplyActionInfectedType(client, 4, action);
    }
    else if (StrEqual(target, "jockey", false))
    {
        ApplyActionInfectedType(client, 5, action);
    }
    else if (StrEqual(target, "charger", false))
    {
        ApplyActionInfectedType(client, 6, action);
    }
    else if (StrEqual(target, "tank", false))
    {
        ApplyActionInfectedType(client, 8, action);
    }
    else if (StrEqual(target, "witch", false))
    {
        ApplyActionWitches(client, false, action);
    }
    else if (StrEqual(target, "witch_bride", false) ||
             StrEqual(target, "witchbride", false) ||
             StrEqual(target, "bride", false))
    {
        ApplyActionWitches(client, true, action);
    }
    else
    {
        CPrintToChat(
            client,
            "{green}[Action]{default} Infected target tidak sah: {red}%s",
            target
        );
        return false;
    }

    char actionText[32];
    GetActionName(action, actionText, sizeof(actionText));

    CPrintToChat(
        client,
        "{green}[Action]{default} %s Infected -> {blue}%s",
        actionText,
        target
    );

    return true;
}

// -----------------------------------------------------------------------------
// 07. SAFEZONE LOGIC
// -----------------------------------------------------------------------------


// SAFEZONE 2.0 IMPLEMENTATION

bool SafezoneEffectEnabled(int effect)
{
    if (!SafezoneProtectionPhaseActive())
        return false;

    // Kill-Charge gains these layers only during its 15-second powered phase.
    if (
        g_iSafezonePreset == 12 &&
        g_fSafezoneKillChargeBoostUntil > GetGameTime() &&
        (
            effect == SZFX_ELECTRIC ||
            effect == SZFX_DAMAGE_SHIELD ||
            effect == SZFX_ANTI_PIN ||
            effect == SZFX_PROJECTILE_SHIELD ||
            effect == SZFX_ONE_WAY ||
            effect == SZFX_ENTRY_ARMOR
        )
    )
        return true;

    if ((g_iSafezoneExtraEffects & effect) != 0)
        return true;

    if ((g_iSafezoneExtraEffects & SZFX_ROTATING) == 0)
        return false;

    if (g_iSafezoneRotationIndex == 0 && effect == SZFX_ELECTRIC)
        return true;
    if (g_iSafezoneRotationIndex == 1 && effect == SZFX_SLOW)
        return true;
    if (g_iSafezoneRotationIndex == 2 && effect == SZFX_GRAVITY_REPULSE)
        return true;
    if (g_iSafezoneRotationIndex == 3 && effect == SZFX_WEAKNESS)
        return true;

    return false;
}

int SafezoneCountEffects()
{
    int count = 0;
    for (int bit = 0; bit <= 29; bit++)
    {
        if ((g_iSafezoneExtraEffects & (1 << bit)) != 0)
            count++;
    }
    return count;
}

bool SafezoneCoreModeValid(int mode)
{
    return (mode >= 0 && mode <= 25) || (mode >= 27 && mode <= SAFEZONE_CORE_MAX_MODE);
}

void SafezoneGetCoreModeName(int mode, char[] output, int maxlen)
{
    switch (mode)
    {
        case 1: strcopy(output, maxlen, "C1 - Fire");
        case 2: strcopy(output, maxlen, "C2 - Push");
        case 3: strcopy(output, maxlen, "C3 - Eliminate");
        case 4: strcopy(output, maxlen, "C4 - Holy");
        case 5: strcopy(output, maxlen, "C5 - Regen");
        case 6: strcopy(output, maxlen, "C6 - Unlimited Ammo");
        case 7: strcopy(output, maxlen, "C7 - Barrier");
        case 8: strcopy(output, maxlen, "C8 - Freeze");
        case 9: strcopy(output, maxlen, "C9 - Stagger");
        case 10: strcopy(output, maxlen, "C10 - Vomit");
        case 11: strcopy(output, maxlen, "C11 - Damage Field");
        case 12: strcopy(output, maxlen, "C12 - Acid Field");
        case 13: strcopy(output, maxlen, "C13 - Electric Shock");
        case 14: strcopy(output, maxlen, "C14 - Explosive Pulse");
        case 15: strcopy(output, maxlen, "C15 - Gravity Well");
        case 16: strcopy(output, maxlen, "C16 - Banish");
        case 17: strcopy(output, maxlen, "C17 - Infection Spawn Lock");
        case 18: strcopy(output, maxlen, "C18 - Ability Jammer");
        case 19: strcopy(output, maxlen, "C19 - Common Purge");
        case 20: strcopy(output, maxlen, "C20 - Boss Breaker");
        case 21: strcopy(output, maxlen, "C21 - Vulnerability Field");
        case 22: strcopy(output, maxlen, "C22 - Lifesteal Field");
        case 23: strcopy(output, maxlen, "C23 - Armor Core");
        case 24: strcopy(output, maxlen, "C24 - Cleanse Core");
        case 25: strcopy(output, maxlen, "C25 - Revival Core");
        case 27: strcopy(output, maxlen, "C27 - Stealth Core");
        case 28: strcopy(output, maxlen, "C28 - Containment Core");
        case 29: strcopy(output, maxlen, "C29 - Time Warp");
        case 30: strcopy(output, maxlen, "C30 - Boundary Mine");
        case 31: strcopy(output, maxlen, "C31 - Mark of Death");
        case 32: strcopy(output, maxlen, "C32 - Supply Magnet");
        case 33: strcopy(output, maxlen, "C33 - Directional Wind");
        case 34: strcopy(output, maxlen, "C34 - Integrity Siphon");
        case 35: strcopy(output, maxlen, "C35 - Chain Lightning");
        default: strcopy(output, maxlen, "C0 - None");
    }
}

void SafezoneGetPresetName(int preset, char[] output, int maxlen)
{
    switch (preset)
    {
        case 1: strcopy(output, maxlen, "Viy Holy Circle");
        case 2: strcopy(output, maxlen, "Moria Invisible Sanctuary");
        case 3: strcopy(output, maxlen, "Kirin Hybrid Sanctuary");
        case 4: strcopy(output, maxlen, "Emergency Dome");
        case 5: strcopy(output, maxlen, "Mobile Escort Ring");
        case 6: strcopy(output, maxlen, "Last Stand Circle");
        case 7: strcopy(output, maxlen, "Guardian Totem");
        case 8: strcopy(output, maxlen, "Shrinking Sanctuary");
        case 9: strcopy(output, maxlen, "Pulse Fortress");
        case 10: strcopy(output, maxlen, "Twin Safezone");
        case 11: strcopy(output, maxlen, "Medic Camp");
        case 12: strcopy(output, maxlen, "Kill-Charge Sanctuary");
        case 13: strcopy(output, maxlen, "Anti-Boss Bunker");
        case 14: strcopy(output, maxlen, "Silent Shelter");
        case 15: strcopy(output, maxlen, "Rescue Relay");
        case 16: strcopy(output, maxlen, "Overload Dome");
        case 17: strcopy(output, maxlen, "Siege Fortress");
        case 18: strcopy(output, maxlen, "Evacuation Countdown");
        case 19: strcopy(output, maxlen, "Caravan Handoff");
        case 20: strcopy(output, maxlen, "Quarantine Lockdown");
        case 21: strcopy(output, maxlen, "Sanctuary Network");
        case 22: strcopy(output, maxlen, "Capture Beacon");
        case 23: strcopy(output, maxlen, "Rescue Anchor");
        case 24: strcopy(output, maxlen, "Supply Forge Camp");
        case 25: strcopy(output, maxlen, "Layered Shield Generator");
        case 26: strcopy(output, maxlen, "Purification Ritual");
        case 27: strcopy(output, maxlen, "Casualty Scaling Protocol");
        case 28: strcopy(output, maxlen, "Shared Recovery Pool");
        case 29: strcopy(output, maxlen, "Boundary Mine Network");
        case 30: strcopy(output, maxlen, "Boss Containment Arena");
        case 31: strcopy(output, maxlen, "Silent Passage Route");
        case 32: strcopy(output, maxlen, "Storm Eye");
        case 33: strcopy(output, maxlen, "Checkpoint Chain");
        case 34: strcopy(output, maxlen, "Power Transfer Grid");
        case 35: strcopy(output, maxlen, "Fortress Upgrade Tree");
        case 36: strcopy(output, maxlen, "Priority Triage Camp");
        case 37: strcopy(output, maxlen, "Class Counter Dome");
        case 38: strcopy(output, maxlen, "Reserve Power Bank");
        case 39: strcopy(output, maxlen, "Split Formation");
        case 40: strcopy(output, maxlen, "Beacon Escort Device");
        case 41: strcopy(output, maxlen, "Emergency Fallback");
        case 42: strcopy(output, maxlen, "Finale Stage Fortress");
        case 43: strcopy(output, maxlen, "Moria Outer Patrol Ring");
        case 44: strcopy(output, maxlen, "VIY Sacred Procession");
        case 45: strcopy(output, maxlen, "Safe Corridor");
        case 46: strcopy(output, maxlen, "Horde Break Shelter");
        case 47: strcopy(output, maxlen, "Wave Gate");
        case 48: strcopy(output, maxlen, "Dynamic Population Zone");
        case 49: strcopy(output, maxlen, "Anti-Separation Beacon");
        case 50: strcopy(output, maxlen, "Sanctuary Recall");
        case 51: strcopy(output, maxlen, "Expedition Route");
        case 52: strcopy(output, maxlen, "Map-Aware Sanctuary");
        default: strcopy(output, maxlen, "Custom");
    }
}

bool SafezoneIsMoriaActive()
{
    return g_bSafeZoneActive && g_iSafezonePreset == 2;
}

void SafezoneResetMoriaTracking()
{
    g_fSafezoneMoriaNextFrame = 0.0;
    g_iSafezoneMoriaHardReturns = 0;
    g_iSafezoneMoriaSoftStops = 0;

    for (int entity = 0; entity < SAFEZONE_ENTITY_LIMIT; entity++)
        g_bSafezoneMoriaHasLastOutside[entity] = false;
}

void SafezoneCopyPosition(const float source[3], float destination[3])
{
    destination[0] = source[0];
    destination[1] = source[1];
    destination[2] = source[2];
}

void SafezoneRestoreCoreClient(int client)
{
    if (client < 1 || client > MaxClients)
        return;

    if (IsClientInGame(client))
    {
        if (g_bSafezoneCoreNoTargetApplied[client] && !g_bSafezoneCoreNoTargetWasSet[client])
        {
            int flags = GetEntityFlags(client);
            SetEntityFlags(client, flags & ~FL_NOTARGET);
        }

        if (
            g_bSafezoneCoreSpeedApplied[client] &&
            HasEntProp(client, Prop_Send, "m_flLaggedMovementValue")
        )
        {
            float current = GetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue");
            if (FloatAbs(current - g_fSafezoneCoreAppliedSpeed[client]) <= 0.06)
            {
                float restore = g_fSafezoneCorePreviousSpeed[client];
                if (restore <= 0.0)
                    restore = 1.0;
                SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", restore);
            }
        }
    }

    g_fSafezoneCoreArmor[client] = 0.0;
    g_bSafezoneCoreArmorInitialized[client] = false;
    g_fSafezoneCoreReviveAt[client] = 0.0;
    g_bSafezoneCoreNoTargetApplied[client] = false;
    g_bSafezoneCoreNoTargetWasSet[client] = false;
    g_bSafezoneCoreSpeedApplied[client] = false;
    g_fSafezoneCorePreviousSpeed[client] = 1.0;
    g_fSafezoneCoreAppliedSpeed[client] = 1.0;
    g_bSafezoneCoreContained[client] = false;
    g_bSafezoneCoreWasInside[client] = false;
    g_fSafezoneCoreBoundaryReady[client] = 0.0;
    g_fSafezoneCoreMarkedAt[client] = 0.0;
}

void SafezoneResetCoreRuntime()
{
    for (int client = 1; client <= MaxClients; client++)
        SafezoneRestoreCoreClient(client);

    for (int entity = 0; entity < SAFEZONE_ENTITY_LIMIT; entity++)
    {
        g_bSafezoneCoreContained[entity] = false;
        g_bSafezoneCoreWasInside[entity] = false;
        g_fSafezoneCoreBoundaryReady[entity] = 0.0;
        g_fSafezoneCoreMarkedAt[entity] = 0.0;
        g_fSafezoneSpecialMineReady[entity] = 0.0;
        g_bSafezoneSpecialMineInside[entity] = false;
    }

    g_fSafezoneCoreNextPulse = 0.0;
    g_fSafezoneCoreNextMagnet = 0.0;
}

void SafezonePreviewAt(int client, const float origin[3], float radius, float height)
{
    if (g_iBeamSprite <= 0 || client < 1 || client > MaxClients || !IsClientInGame(client))
        return;

    if (radius < SAFEZONE_MIN_RADIUS) radius = SAFEZONE_MIN_RADIUS;
    if (radius > SAFEZONE_MAX_RADIUS) radius = SAFEZONE_MAX_RADIUS;
    if (height < 64.0) height = 64.0;
    if (height > 2000.0) height = 2000.0;

    int color[4] = {255, 210, 60, 230};
    float top[3], middle[3];
    SafezoneCopyPosition(origin, middle);
    SafezoneCopyPosition(origin, top);
    middle[2] += height * 0.50;
    top[2] += height;

    TE_SetupBeamRingPoint(origin, radius - 2.0, radius, g_iBeamSprite, 0, 0, 0, 4.0, 5.0, 0.0, color, 0, 0);
    TE_SendToClient(client);
    TE_SetupBeamRingPoint(middle, radius - 2.0, radius, g_iBeamSprite, 0, 0, 0, 4.0, 3.0, 0.0, color, 0, 0);
    TE_SendToClient(client);
    TE_SetupBeamRingPoint(top, radius - 2.0, radius, g_iBeamSprite, 0, 0, 0, 4.0, 3.0, 0.0, color, 0, 0);
    TE_SendToClient(client);
}

void SafezoneRestoreExitSprintClient(int client)
{
    if (client < 1 || client > MaxClients)
        return;

    if (
        g_bSafezoneExitSprintActive[client] &&
        IsClientInGame(client) &&
        HasEntProp(client, Prop_Send, "m_flLaggedMovementValue")
    )
    {
        float current = GetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue");

        // Do not overwrite a newer speed change made by another Kirin feature
        // or plugin while the short sprint was active.
        if (FloatAbs(current - g_fSafezoneExitSprintAppliedSpeed[client]) <= 0.06)
        {
            float restore = g_fSafezoneExitSprintPreviousSpeed[client];
            if (restore <= 0.0)
                restore = 1.0;
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", restore);
        }
    }

    g_bSafezoneExitSprintActive[client] = false;
    g_fSafezoneExitSprintUntil[client] = 0.0;
    g_fSafezoneExitSprintPreviousSpeed[client] = 1.0;
    g_fSafezoneExitSprintAppliedSpeed[client] = 1.0;
}

void SafezoneRestoreAllTransientEffects()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        SafezoneRestoreExitSprintClient(client);
        g_bSafezoneWasInside[client] = false;
        g_fSafezoneEntryArmorUntil[client] = 0.0;
        g_iSafezoneReviveSerial[client]++;
    }
}

void SafezoneRemoveGuardianTotem()
{
    int entity = EntRefToEntIndex(g_iSafezoneGuardianRef);

    // Invalidate first so OnEntityDestroyed cannot mistake intentional cleanup
    // for the guardian being destroyed by gameplay.
    g_iSafezoneGuardianRef = INVALID_ENT_REFERENCE;
    g_iSafezoneGuardianEntity = -1;
    g_iSafezoneGuardianHealth = 0;

    if (entity > MaxClients && entity != INVALID_ENT_REFERENCE && IsValidEntity(entity))
    {
        SDKUnhook(entity, SDKHook_OnTakeDamage, SafezoneGuardian_OnTakeDamage);
        AcceptEntityInput(entity, "Kill");
    }
}

int SafezoneGetGuardianEntity()
{
    int entity = EntRefToEntIndex(g_iSafezoneGuardianRef);
    if (entity <= MaxClients || entity == INVALID_ENT_REFERENCE || !IsValidEntity(entity))
        return -1;
    return entity;
}

int SafezoneGetGuardianHealth()
{
    return SafezoneGetGuardianEntity() == -1 ? 0 : g_iSafezoneGuardianHealth;
}

bool SafezoneSpawnGuardianTotem(int client)
{
    SafezoneRemoveGuardianTotem();

    int entity = CreateEntityByName("prop_dynamic_override");
    if (entity == -1)
    {
        if (client > 0 && IsClientInGame(client))
            CPrintToChat(client, "{green}[SafeZone]{default} Guardian Totem gagal dicipta.");
        return false;
    }

    DispatchKeyValue(entity, "model", SAFEZONE_GUARDIAN_MODEL);
    DispatchKeyValue(entity, "solid", "6");
    DispatchKeyValue(entity, "disableshadows", "1");
    DispatchKeyValue(entity, "health", "500");
    DispatchSpawn(entity);
    TeleportEntity(entity, g_vSafeZoneCenter, NULL_VECTOR, NULL_VECTOR);

    if (HasEntProp(entity, Prop_Data, "m_takedamage"))
        SetEntProp(entity, Prop_Data, "m_takedamage", 2);
    if (HasEntProp(entity, Prop_Data, "m_iHealth"))
        SetEntProp(entity, Prop_Data, "m_iHealth", SAFEZONE_GUARDIAN_HEALTH);
    if (HasEntProp(entity, Prop_Data, "m_iMaxHealth"))
        SetEntProp(entity, Prop_Data, "m_iMaxHealth", SAFEZONE_GUARDIAN_HEALTH);
    if (HasEntProp(entity, Prop_Send, "m_iGlowType"))
        SetEntProp(entity, Prop_Send, "m_iGlowType", 3);
    if (HasEntProp(entity, Prop_Send, "m_glowColorOverride"))
        SetEntProp(entity, Prop_Send, "m_glowColorOverride", 255 | (210 << 8) | (70 << 16));
    if (HasEntProp(entity, Prop_Send, "m_nGlowRange"))
        SetEntProp(entity, Prop_Send, "m_nGlowRange", 0);

    g_iSafezoneGuardianEntity = entity;
    g_iSafezoneGuardianRef = EntIndexToEntRef(entity);
    g_iSafezoneGuardianHealth = SAFEZONE_GUARDIAN_HEALTH;
    SDKHook(entity, SDKHook_OnTakeDamage, SafezoneGuardian_OnTakeDamage);
    return true;
}

public Action SafezoneGuardian_OnTakeDamage(
    int victim,
    int &attacker,
    int &inflictor,
    float &damage,
    int &damagetype
)
{
    if (
        victim != g_iSafezoneGuardianEntity ||
        g_iSafezonePreset != 7 ||
        !g_bSafeZoneActive ||
        damage <= 0.0
    )
        return Plugin_Continue;

    g_iSafezoneGuardianHealth -= RoundToCeil(damage);

    if (g_iSafezoneGuardianHealth > 0)
    {
        if (HasEntProp(victim, Prop_Data, "m_iHealth"))
            SetEntProp(victim, Prop_Data, "m_iHealth", g_iSafezoneGuardianHealth);
        return Plugin_Handled;
    }

    g_iSafezoneGuardianRef = INVALID_ENT_REFERENCE;
    g_iSafezoneGuardianEntity = -1;
    g_iSafezoneGuardianHealth = 0;
    SDKUnhook(victim, SDKHook_OnTakeDamage, SafezoneGuardian_OnTakeDamage);
    AcceptEntityInput(victim, "Kill");

    if (g_bSafezoneChat)
        CPrintToChatAll("{green}[Guardian]{default} Totem rosak; safezone dimatikan.");
    SafezoneDeactivate(0, false, false);
    return Plugin_Handled;
}

bool SafezoneProtectionPhaseActive()
{
    if (!g_bSafeZoneActive)
        return false;
    if (g_iSafezonePreset == 9)
        return g_bSafezonePulseProtection;
    if (g_iSafezonePreset == 16)
        return g_bSafezoneOverloadProtection;
    if (g_iSafezonePreset == 17 || g_iSafezonePreset == 46)
        return g_bSafezoneSpecialProtection;
    return true;
}

void SafezoneHandleProtectionPhaseChange(bool enabled, const char[] modeName)
{
    if (enabled)
    {
        for (int client = 1; client <= MaxClients; client++)
            g_bSafezoneWasInside[client] = false;
    }
    else
    {
        for (int client = 1; client <= MaxClients; client++)
        {
            SafezoneRestoreClient(client);
            g_fSafezoneEntryArmorUntil[client] = 0.0;
        }
    }

    if (g_bSafezoneChat && g_bSafeZoneActive)
        CPrintToChatAll("{green}[%s]{default} Protection: %s", modeName, enabled ? "{lightgreen}ON" : "{olive}OFF");
}

void SafezoneForcePulseSwitch()
{
    if (g_iSafezonePreset != 9)
        return;

    g_bSafezonePulseProtection = !g_bSafezonePulseProtection;
    g_fSafezoneNextPulseSwitch = GetGameTime() + (g_bSafezonePulseProtection ? SAFEZONE_PULSE_ON_TIME : SAFEZONE_PULSE_OFF_TIME);
    SafezoneHandleProtectionPhaseChange(g_bSafezonePulseProtection, "Pulse Fortress");
}

void SafezoneRestartOverload()
{
    if (g_iSafezonePreset != 16)
        return;

    g_bSafezoneOverloadProtection = true;
    g_fSafezoneNextOverloadSwitch = GetGameTime() + SAFEZONE_OVERLOAD_ON_TIME;
    SafezoneHandleProtectionPhaseChange(true, "Overload Dome");
}

void SafezoneReturnRelayHome(bool announce)
{
    if (!g_bSafezoneRelayHomeSet)
        return;

    SafezoneCopyPosition(g_vSafezoneRelayHome, g_vSafeZoneCenter);
    g_iSafezoneRelayTargetUserId = 0;
    g_fSafezoneRelayReturnAt = 0.0;
    g_fSafezoneRelayNextScan = GetGameTime() + SAFEZONE_RELAY_COOLDOWN;

    if (announce && g_bSafezoneChat && g_bSafeZoneActive)
        CPrintToChatAll("{green}[Rescue Relay]{default} Safezone kembali ke lokasi asal.");
}

void SafezoneSetRelayHomeHere(int client)
{
    if (g_iSafezonePreset != 15 || client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    GetClientAbsOrigin(client, g_vSafezoneRelayHome);
    g_vSafezoneRelayHome[2] += 5.0;
    SafezoneCopyPosition(g_vSafezoneRelayHome, g_vSafeZoneCenter);
    g_bSafezoneRelayHomeSet = true;
    g_bSafezoneHasStoredCenter = true;
    g_iSafezoneRelayTargetUserId = 0;
    g_fSafezoneRelayReturnAt = 0.0;
    g_fSafezoneRelayNextScan = GetGameTime() + 1.0;

    if (g_bSafezoneChat)
        CPrintToChat(client, "{green}[Rescue Relay]{default} Lokasi asal baharu sudah disimpan.");
}

void SafezoneSetTwinPointHere(int client, int point)
{
    if (
        g_iSafezonePreset != 10 ||
        point < 0 || point > 1 ||
        client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client)
    )
        return;

    GetClientAbsOrigin(client, g_vSafezoneTwinCenter[point]);
    g_vSafezoneTwinCenter[point][2] += 5.0;
    g_bSafezoneTwinSet[point] = true;
    g_iSafezoneTwinActive = point;
    SafezoneCopyPosition(g_vSafezoneTwinCenter[point], g_vSafeZoneCenter);
    g_bSafezoneHasStoredCenter = true;

    if (g_bSafeZoneActive)
        SafezoneActivateStoredCenter(client, false);

    if (g_bSafezoneChat)
        CPrintToChat(client, "{green}[Twin Safezone]{default} Point %s disimpan dan dipilih.", point == 0 ? "A" : "B");
}

void SafezoneSwitchTwinPoint(int client)
{
    if (g_iSafezonePreset != 10)
        return;

    int next = g_iSafezoneTwinActive == 0 ? 1 : 0;
    if (!g_bSafezoneTwinSet[next])
    {
        if (client > 0 && IsClientInGame(client))
            CPrintToChat(client, "{green}[Twin Safezone]{default} Tetapkan Point %s dahulu.", next == 0 ? "A" : "B");
        return;
    }

    g_iSafezoneTwinActive = next;
    SafezoneCopyPosition(g_vSafezoneTwinCenter[next], g_vSafeZoneCenter);
    if (g_bSafeZoneActive)
        SafezoneActivateStoredCenter(client, false);

    if (g_bSafezoneChat && client > 0 && IsClientInGame(client))
        CPrintToChat(client, "{green}[Twin Safezone]{default} Bertukar ke Point %s.", next == 0 ? "A" : "B");
}

void SafezoneResetAdvancedPresetState(bool restoreRelayCenter)
{
    if (restoreRelayCenter && g_bSafezoneRelayHomeSet)
        SafezoneCopyPosition(g_vSafezoneRelayHome, g_vSafeZoneCenter);

    SafezoneRemoveGuardianTotem();
    SafezoneRestoreAllTransientEffects();

    g_fSafezonePresetBaseRadius = SAFEZONE_DEFAULT_RADIUS;
    g_fSafezoneActivatedAt = 0.0;
    g_bSafezonePulseProtection = true;
    g_fSafezoneNextPulseSwitch = 0.0;
    g_bSafezoneTwinSet[0] = false;
    g_bSafezoneTwinSet[1] = false;
    g_iSafezoneTwinActive = 0;
    g_fSafezoneKillCharge = 0.0;
    g_fSafezoneKillChargeBoostUntil = 0.0;
    g_bSafezoneRelayHomeSet = false;
    g_iSafezoneRelayTargetUserId = 0;
    g_fSafezoneRelayReturnAt = 0.0;
    g_fSafezoneRelayNextScan = 0.0;
    g_bSafezoneOverloadProtection = true;
    g_fSafezoneNextOverloadSwitch = 0.0;
    g_fSafezoneNextBoundaryAlarm = 0.0;
    SafezoneSpecialResetState();

    if (g_bSafezoneRestoreFirstAidDuration && g_hSafezoneFirstAidDuration != null)
        g_hSafezoneFirstAidDuration.FloatValue = g_fSafezoneSavedFirstAidDuration;
    g_bSafezoneRestoreFirstAidDuration = false;
    g_iSafezoneFirstAidOwnerUserId = 0;
}

void SafezoneSuspendAdvancedPresetState()
{
    if (g_iSafezonePreset == 7)
        SafezoneRemoveGuardianTotem();
    else if (g_iSafezonePreset == 8)
        g_fSafezoneRadius = g_fSafezonePresetBaseRadius;
    else if (g_iSafezonePreset == 15)
        SafezoneReturnRelayHome(false);

    g_bSafezonePulseProtection = false;
    g_fSafezoneNextPulseSwitch = 0.0;
    g_bSafezoneOverloadProtection = false;
    g_fSafezoneNextOverloadSwitch = 0.0;
    g_iSafezoneRelayTargetUserId = 0;
    g_fSafezoneRelayReturnAt = 0.0;
    SafezoneRestoreAllTransientEffects();
}

bool SafezonePrepareAdvancedPresetActivation(int client, bool resumed)
{
    float now = GetGameTime();
    g_fSafezoneActivatedAt = now;
    g_fSafezoneNextBoundaryAlarm = now + 1.0;
    SafezoneRestoreAllTransientEffects();

    switch (g_iSafezonePreset)
    {
        case 7:
        {
            if (!SafezoneSpawnGuardianTotem(client))
                return false;
        }
        case 8:
            g_fSafezoneRadius = g_fSafezonePresetBaseRadius;
        case 9:
        {
            g_bSafezonePulseProtection = true;
            g_fSafezoneNextPulseSwitch = now + SAFEZONE_PULSE_ON_TIME;
        }
        case 10:
        {
            if (!g_bSafezoneTwinSet[g_iSafezoneTwinActive])
            {
                SafezoneCopyPosition(g_vSafeZoneCenter, g_vSafezoneTwinCenter[g_iSafezoneTwinActive]);
                g_bSafezoneTwinSet[g_iSafezoneTwinActive] = true;
            }
            else if (resumed)
            {
                SafezoneCopyPosition(g_vSafezoneTwinCenter[g_iSafezoneTwinActive], g_vSafeZoneCenter);
            }
        }
        case 12:
        {
            if (g_fSafezoneKillChargeBoostUntil <= now)
                g_fSafezoneKillChargeBoostUntil = 0.0;
        }
        case 15:
        {
            if (!g_bSafezoneRelayHomeSet)
            {
                SafezoneCopyPosition(g_vSafeZoneCenter, g_vSafezoneRelayHome);
                g_bSafezoneRelayHomeSet = true;
            }
            else if (resumed)
            {
                SafezoneCopyPosition(g_vSafezoneRelayHome, g_vSafeZoneCenter);
            }
            g_iSafezoneRelayTargetUserId = 0;
            g_fSafezoneRelayReturnAt = 0.0;
            g_fSafezoneRelayNextScan = now + 1.0;
        }
        case 16:
        {
            g_bSafezoneOverloadProtection = true;
            g_fSafezoneNextOverloadSwitch = now + SAFEZONE_OVERLOAD_ON_TIME;
        }
    }

    if (g_iSafezonePreset >= 17 && g_iSafezonePreset <= SAFEZONE_SPECIAL_MAX_PRESET)
        SafezoneSpecialPrepareActivation(client, resumed);

    return true;
}

bool SafezoneSurvivorIsDown(int client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 2)
        return false;

    bool incapacitated = HasEntProp(client, Prop_Send, "m_isIncapacitated") && GetEntProp(client, Prop_Send, "m_isIncapacitated") != 0;
    bool hanging = HasEntProp(client, Prop_Send, "m_isHangingFromLedge") && GetEntProp(client, Prop_Send, "m_isHangingFromLedge") != 0;
    return incapacitated || hanging;
}

void SafezoneUpdateRescueRelay(float now)
{
    if (g_iSafezonePreset != 15 || !g_bSafezoneRelayHomeSet)
        return;

    if (g_iSafezoneRelayTargetUserId != 0)
    {
        int target = GetClientOfUserId(g_iSafezoneRelayTargetUserId);
        if (target <= 0 || !SafezoneSurvivorIsDown(target) || now >= g_fSafezoneRelayReturnAt)
        {
            SafezoneReturnRelayHome(true);
            return;
        }

        GetClientAbsOrigin(target, g_vSafeZoneCenter);
        g_vSafeZoneCenter[2] += 5.0;
        return;
    }

    if (now < g_fSafezoneRelayNextScan)
        return;
    g_fSafezoneRelayNextScan = now + 0.50;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!SafezoneSurvivorIsDown(client))
            continue;

        float position[3];
        GetClientAbsOrigin(client, position);
        if (SafezoneIsPointInside(position))
            continue;

        g_iSafezoneRelayTargetUserId = GetClientUserId(client);
        g_fSafezoneRelayReturnAt = now + SAFEZONE_RELAY_ACTIVE_TIME;
        SafezoneCopyPosition(position, g_vSafeZoneCenter);
        g_vSafeZoneCenter[2] += 5.0;

        if (g_bSafezoneChat)
            CPrintToChatAll("{green}[Rescue Relay]{default} Bergerak sementara ke %N.", client);
        SafezoneActivationPulse();
        return;
    }
}

void SafezoneUpdateAdvancedPreset(float now)
{
    switch (g_iSafezonePreset)
    {
        case 7:
        {
            int guardian = SafezoneGetGuardianEntity();
            if (guardian == -1)
            {
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Guardian]{default} Totem hilang; safezone dimatikan.");
                SafezoneDeactivate(0, false, false);
                return;
            }

            float position[3];
            if (SafezoneGetEntityOrigin(guardian, position))
                SafezoneCopyPosition(position, g_vSafeZoneCenter);
        }
        case 8:
        {
            if (g_fSafezoneDuration > 0.0 && g_fSafezonePresetBaseRadius > SAFEZONE_SHRINK_MIN_RADIUS)
            {
                float progress = (now - g_fSafezoneActivatedAt) / g_fSafezoneDuration;
                if (progress < 0.0)
                    progress = 0.0;
                else if (progress > 1.0)
                    progress = 1.0;
                g_fSafezoneRadius = g_fSafezonePresetBaseRadius - ((g_fSafezonePresetBaseRadius - SAFEZONE_SHRINK_MIN_RADIUS) * progress);
            }
        }
        case 9:
        {
            if (now >= g_fSafezoneNextPulseSwitch)
                SafezoneForcePulseSwitch();
        }
        case 12:
        {
            if (g_fSafezoneKillChargeBoostUntil > 0.0 && now >= g_fSafezoneKillChargeBoostUntil)
            {
                g_fSafezoneKillChargeBoostUntil = 0.0;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Kill-Charge]{default} Powered defense sudah tamat.");
            }
        }
        case 15:
            SafezoneUpdateRescueRelay(now);
        case 16:
        {
            if (now >= g_fSafezoneNextOverloadSwitch)
            {
                g_bSafezoneOverloadProtection = !g_bSafezoneOverloadProtection;
                g_fSafezoneNextOverloadSwitch = now + (g_bSafezoneOverloadProtection ? SAFEZONE_OVERLOAD_ON_TIME : SAFEZONE_OVERLOAD_COOLDOWN);
                SafezoneHandleProtectionPhaseChange(g_bSafezoneOverloadProtection, "Overload Dome");
            }
        }
    }

    SafezoneUpdateExtendedPreset(now);
}

void SafezoneMarkCustom()
{
    SafezoneResetAdvancedPresetState(true);
    g_iSafezonePreset = 0;
}

void SafezoneRestoreSlowClient(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !g_bSafezoneSlowed[client])
        return;

    float speed = g_fSafezonePreviousSpeed[client];
    if (speed <= 0.0)
        speed = 1.0;
    SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", speed);
    g_bSafezoneSlowed[client] = false;
}

void SafezoneRestoreClient(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;

    SafezoneRestoreSlowClient(client);

    if (g_bSafezoneFrozen[client])
    {
        SetEntityMoveType(client, view_as<MoveType>(g_iSafezonePreviousMoveType[client]));
        g_bSafezoneFrozen[client] = false;
    }
}

void SafezoneResetForMap()
{
    SafezoneResetAdvancedPresetState(true);
    SafezoneResetCoreRuntime();
    g_bSafeZoneActive = false;
    g_bSafezoneHasStoredCenter = false;
    g_bSafezoneCollapsed = false;
    g_fSafezoneExpiresAt = 0.0;
    g_iSafezoneFollowUserId = 0;
    g_fSafezoneNextNpcScan = 0.0;
    g_fSafezoneNextProjectileScan = 0.0;
    g_fSafezoneNextScannerChat = 0.0;
    g_fSafezoneNextRotation = 0.0;
    g_fSafezoneNextRescueScan = 0.0;
    g_fSafezoneNextAdaptiveCheck = 0.0;
    g_iSafezoneAdaptiveStage = 0;
    g_iSafezoneMoriaLastCountdown = -1;
    SafezoneResetMoriaTracking();

    for (int i = 0; i < SAFEZONE_ENTITY_LIMIT; i++)
    {
        g_fSafezoneEntityNextTick[i] = 0.0;
        g_bSafezoneNpcDamageHooked[i] = false;
    }

    for (int client = 1; client <= MaxClients; client++)
    {
        g_fSafezoneEffectCooldown[client] = 0.0;
        g_fSafezoneNextSupply[client] = 0.0;
        g_fSafezoneCharge[client] = 0.0;
        g_bSafezoneHasLastSafePos[client] = false;
        g_bSafezoneFrozen[client] = false;
        g_bSafezoneSlowed[client] = false;
        g_bSafezoneWasInside[client] = false;
        g_fSafezoneEntryArmorUntil[client] = 0.0;
        g_bSafezoneExitSprintActive[client] = false;
        g_fSafezoneExitSprintUntil[client] = 0.0;
        g_fSafezoneExitSprintPreviousSpeed[client] = 1.0;
        g_fSafezoneExitSprintAppliedSpeed[client] = 1.0;
        g_iSafezoneReviveSerial[client] = 0;
    }
}

void SafezoneResetCustomSettings()
{
    SafezoneResetAdvancedPresetState(true);
    SafezoneResetCoreRuntime();
    g_iSafezonePreset = 0;
    g_iSafezoneMode = 0;
    g_iSafezoneExtraEffects = 0;
    g_fSafezoneRadius = SAFEZONE_DEFAULT_RADIUS;
    g_fSafezoneHeight = SAFEZONE_DEFAULT_HEIGHT;
    g_fSafezoneDuration = 0.0;
    g_fSafezoneIntegrityMax = 100.0;
    g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
    g_bSafezoneAutoRegen = true;
    g_bSafezoneCollapsed = false;
    g_bSafezoneTargetCommon = true;
    g_bSafezoneTargetSpecial = true;
    g_bSafezoneTargetBoss = true;
    g_bSafezoneTargetProjectile = true;
    g_iSafezoneVisualStyle = 1;
    g_bSafezoneSound = true;
    g_bSafezoneChat = true;
    g_iSafezoneFollowUserId = 0;
    g_iSafezoneMoriaLastCountdown = -1;
}

void SafezoneRefreshExpiry()
{
    if (!g_bSafeZoneActive || g_fSafezoneDuration <= 0.0)
        g_fSafezoneExpiresAt = 0.0;
    else
        g_fSafezoneExpiresAt = GetGameTime() + g_fSafezoneDuration;
}

void SafezoneApplyPreset(int client, int preset)
{
    // A preset change is a full rebuild. Stop the previous runtime first so a
    // dead/spectating admin cannot accidentally leave the old zone running
    // with the new preset's values when SetZoneHere rejects the placement.
    if (g_bSafeZoneActive)
        SafezoneDeactivate(0, false, false);

    SafezoneResetCustomSettings();
    SafezoneConfigurePresetValues(client, preset);
    SetZoneHere(client);
}

void SafezoneConfigurePresetValues(int client, int preset)
{
    g_iSafezonePreset = preset;

    switch (preset)
    {
        case 1:
        {
            // Compact Holy Circle inspired by the supplied Viy campaign zone.
            g_iSafezoneMode = 4;
            g_iSafezoneExtraEffects = SZFX_ANTI_PIN | SZFX_PROJECTILE_SHIELD |
                SZFX_CLEANSE | SZFX_COMMON_REFUGE;
            g_fSafezoneRadius = 92.0;
            g_fSafezoneHeight = 357.0;
            g_fSafezoneIntegrityMax = 150.0;
            g_iSafezoneVisualStyle = 2;
        }
        case 2:
        {
            // The LOTR campaign uses an invisible circular sanctuary wall.
            // Infected are held just outside it and naturally gather around
            // the perimeter; survivors are not blocked by the boundary.
            g_iSafezoneMode = 2;
            g_iSafezoneExtraEffects = SZFX_GRAVITY_REPULSE | SZFX_PROJECTILE_SHIELD |
                SZFX_ONE_WAY | SZFX_BOSS_REFUGE | SZFX_COMMON_REFUGE |
                SZFX_RESCUE_BEACON;
            g_fSafezoneRadius = SAFEZONE_MORIA_RADIUS;
            g_fSafezoneHeight = SAFEZONE_MORIA_HEIGHT;
            g_fSafezoneDuration = SAFEZONE_MORIA_DURATION;
            g_fSafezoneIntegrityMax = SAFEZONE_MORIA_INTEGRITY;
            g_iSafezoneVisualStyle = 0;
        }
        case 3:
        {
            g_iSafezoneMode = 7;
            g_iSafezoneExtraEffects = SZFX_ELECTRIC | SZFX_ANTI_PIN |
                SZFX_PROJECTILE_SHIELD | SZFX_CLEANSE | SZFX_RECOVERY |
                SZFX_THREAT_SCANNER | SZFX_ADAPTIVE | SZFX_DUAL_RING |
                SZFX_FALL_RESCUE;
            g_fSafezoneRadius = 750.0;
            g_fSafezoneHeight = 600.0;
            g_fSafezoneIntegrityMax = 300.0;
            g_iSafezoneVisualStyle = 3;
        }
        case 4:
        {
            g_iSafezoneMode = 7;
            g_iSafezoneExtraEffects = SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN |
                SZFX_PROJECTILE_SHIELD | SZFX_CLEANSE | SZFX_RECOVERY |
                SZFX_RESCUE_BEACON | SZFX_FALL_RESCUE;
            g_fSafezoneRadius = 500.0;
            g_fSafezoneHeight = 500.0;
            g_fSafezoneDuration = 45.0;
            g_fSafezoneIntegrityMax = 250.0;
            g_iSafezoneVisualStyle = 2;
        }
        case 5:
        {
            g_iSafezoneMode = 2;
            g_iSafezoneExtraEffects = SZFX_ELECTRIC | SZFX_SLOW |
                SZFX_ANTI_PIN | SZFX_PROJECTILE_SHIELD | SZFX_RECOVERY |
                SZFX_ONE_WAY;
            g_fSafezoneRadius = 350.0;
            g_fSafezoneHeight = 350.0;
            g_fSafezoneIntegrityMax = 175.0;
            g_iSafezoneVisualStyle = 1;
            g_iSafezoneFollowUserId = client > 0 && client <= MaxClients && IsClientInGame(client) ? GetClientUserId(client) : 0;
        }
        case 6:
        {
            g_iSafezoneMode = 1;
            g_iSafezoneExtraEffects = SZFX_ELECTRIC | SZFX_DAMAGE_SHIELD |
                SZFX_ANTI_PIN | SZFX_PROJECTILE_SHIELD | SZFX_SUPPLY |
                SZFX_THREAT_SCANNER | SZFX_BOSS_REFUGE | SZFX_COMMON_REFUGE |
                SZFX_CHARGE;
            g_fSafezoneRadius = 450.0;
            g_fSafezoneHeight = 450.0;
            g_fSafezoneDuration = 60.0;
            g_fSafezoneIntegrityMax = 300.0;
            g_iSafezoneVisualStyle = 3;
        }
        case 7:
        {
            // A destructible glowing prop owns the zone. The center follows
            // the prop, and destroying it powers the safezone down.
            g_iSafezoneMode = 7;
            g_iSafezoneExtraEffects = SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD |
                SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_BOUNDARY_ALARM;
            g_fSafezoneRadius = 425.0;
            g_fSafezoneHeight = 450.0;
            g_fSafezoneIntegrityMax = 250.0;
            g_iSafezoneVisualStyle = 1;
        }
        case 8:
        {
            // Starts wide and continuously contracts to 150 units.
            g_iSafezoneMode = 7;
            g_iSafezoneExtraEffects = SZFX_PROJECTILE_SHIELD | SZFX_ONE_WAY |
                SZFX_ENTRY_ARMOR | SZFX_EXIT_SPRINT | SZFX_BOUNDARY_ALARM;
            g_fSafezoneRadius = 700.0;
            g_fSafezoneHeight = 600.0;
            g_fSafezoneDuration = 60.0;
            g_fSafezoneIntegrityMax = 250.0;
            g_iSafezoneVisualStyle = 3;
        }
        case 9:
        {
            // Six seconds protected, four seconds exposed, repeating.
            g_iSafezoneMode = 7;
            g_iSafezoneExtraEffects = SZFX_ELECTRIC | SZFX_DAMAGE_SHIELD |
                SZFX_PROJECTILE_SHIELD | SZFX_ONE_WAY | SZFX_ENTRY_ARMOR |
                SZFX_BOUNDARY_ALARM;
            g_fSafezoneRadius = 550.0;
            g_fSafezoneHeight = 500.0;
            g_fSafezoneIntegrityMax = 300.0;
            g_iSafezoneVisualStyle = 3;
        }
        case 10:
        {
            // One active zone with two saved positions selected from controls.
            g_iSafezoneMode = 7;
            g_iSafezoneExtraEffects = SZFX_PROJECTILE_SHIELD | SZFX_ANTI_PIN |
                SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_ENTRY_ARMOR |
                SZFX_BOUNDARY_ALARM;
            g_fSafezoneRadius = 400.0;
            g_fSafezoneHeight = 450.0;
            g_fSafezoneIntegrityMax = 250.0;
            g_iSafezoneVisualStyle = 2;
        }
        case 11:
        {
            // Pure support preset: no offensive damage or forced infected kill.
            g_iSafezoneMode = 0;
            g_iSafezoneExtraEffects = SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN |
                SZFX_CLEANSE | SZFX_RECOVERY | SZFX_RESCUE_BEACON |
                SZFX_FALL_RESCUE | SZFX_QUICK_RELOAD | SZFX_FAST_REVIVE |
                SZFX_ENTRY_ARMOR | SZFX_FF_GUARD | SZFX_HEALING_LINK;
            g_fSafezoneRadius = 450.0;
            g_fSafezoneHeight = 450.0;
            g_fSafezoneIntegrityMax = 300.0;
            g_iSafezoneVisualStyle = 2;
        }
        case 12:
        {
            // Kills outside charge a temporary powered defense phase.
            g_iSafezoneMode = 0;
            g_iSafezoneExtraEffects = SZFX_RECOVERY | SZFX_THREAT_SCANNER |
                SZFX_BOUNDARY_ALARM | SZFX_HEALING_LINK;
            g_fSafezoneRadius = 500.0;
            g_fSafezoneHeight = 500.0;
            g_fSafezoneIntegrityMax = 225.0;
            g_iSafezoneVisualStyle = 3;
        }
        case 13:
        {
            // Common and normal SI are deliberately ignored; only bosses and
            // their projectiles are refused entry.
            g_iSafezoneMode = 0;
            g_iSafezoneExtraEffects = SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD |
                SZFX_BOSS_REFUGE | SZFX_BOUNDARY_ALARM;
            g_fSafezoneRadius = 500.0;
            g_fSafezoneHeight = 500.0;
            g_fSafezoneIntegrityMax = 300.0;
            g_bSafezoneTargetCommon = false;
            g_bSafezoneTargetSpecial = false;
            g_bSafezoneTargetBoss = true;
            g_bSafezoneTargetProjectile = true;
            g_iSafezoneVisualStyle = 2;
        }
        case 14:
        {
            // Lightweight invisible shelter with all presentation disabled.
            g_iSafezoneMode = 2;
            g_iSafezoneExtraEffects = SZFX_DAMAGE_SHIELD | SZFX_ONE_WAY;
            g_fSafezoneRadius = 350.0;
            g_fSafezoneHeight = 400.0;
            g_fSafezoneIntegrityMax = 200.0;
            g_iSafezoneVisualStyle = 0;
            g_bSafezoneSound = false;
            g_bSafezoneChat = false;
        }
        case 15:
        {
            // Leaves home briefly to recover an incapacitated survivor, then
            // returns automatically after rescue or timeout.
            g_iSafezoneMode = 0;
            g_iSafezoneExtraEffects = SZFX_ANTI_PIN | SZFX_CLEANSE |
                SZFX_RECOVERY | SZFX_RESCUE_BEACON | SZFX_FAST_REVIVE |
                SZFX_ENTRY_ARMOR | SZFX_HEALING_LINK;
            g_fSafezoneRadius = 300.0;
            g_fSafezoneHeight = 400.0;
            g_fSafezoneIntegrityMax = 250.0;
            g_iSafezoneVisualStyle = 3;
        }
        case 16:
        {
            // Fifteen seconds of maximum defense followed by a 45-second
            // cooldown. The armed preset repeats this cycle automatically.
            g_iSafezoneMode = 7;
            g_iSafezoneExtraEffects = SZFX_ELECTRIC | SZFX_GRAVITY_REPULSE |
                SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_PROJECTILE_SHIELD |
                SZFX_ONE_WAY | SZFX_ENTRY_ARMOR | SZFX_FF_GUARD |
                SZFX_BOUNDARY_ALARM;
            g_fSafezoneRadius = 600.0;
            g_fSafezoneHeight = 600.0;
            g_fSafezoneIntegrityMax = 500.0;
            g_iSafezoneVisualStyle = 3;
        }
    }

    if (preset >= 17 && preset <= SAFEZONE_SPECIAL_MAX_PRESET)
        SafezoneConfigureExtendedPresetValues(client, preset);

    g_fSafezonePresetBaseRadius = g_fSafezoneRadius;
    g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;

    if (preset >= 17 && preset <= SAFEZONE_SPECIAL_MAX_PRESET)
        SafezoneSpecialCaptureBaseProfile();
}

void SafezoneSpecialSetProfile(
    int core,
    int effects,
    float radius,
    float height,
    float duration,
    float integrity,
    int visual
)
{
    g_iSafezoneMode = core;
    g_iSafezoneExtraEffects = effects;
    g_fSafezoneRadius = radius;
    g_fSafezoneHeight = height;
    g_fSafezoneDuration = duration;
    g_fSafezoneIntegrityMax = integrity;
    g_iSafezoneVisualStyle = visual;
}

void SafezoneConfigureExtendedPresetValues(int client, int preset)
{
    switch (preset)
    {
        case 17: SafezoneSpecialSetProfile(7, SZFX_ELECTRIC | SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_BOUNDARY_ALARM, 600.0, 520.0, 0.0, 500.0, 3);
        case 18: SafezoneSpecialSetProfile(0, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_PROJECTILE_SHIELD | SZFX_RECOVERY | SZFX_ENTRY_ARMOR | SZFX_HEALING_LINK, 450.0, 450.0, 0.0, 300.0, 2);
        case 19:
        {
            SafezoneSpecialSetProfile(2, SZFX_SLOW | SZFX_ANTI_PIN | SZFX_PROJECTILE_SHIELD | SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_EXIT_SPRINT, 380.0, 420.0, 0.0, 275.0, 1);
            g_iSafezoneFollowUserId = client > 0 && client <= MaxClients && IsClientInGame(client) ? GetClientUserId(client) : 0;
        }
        case 20: SafezoneSpecialSetProfile(28, SZFX_SLOW | SZFX_WEAKNESS | SZFX_PROJECTILE_SHIELD | SZFX_BOUNDARY_ALARM, 450.0, 500.0, 0.0, 325.0, 3);
        case 21: SafezoneSpecialSetProfile(7, SZFX_PROJECTILE_SHIELD | SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_ADAPTIVE | SZFX_BOUNDARY_ALARM, 400.0, 450.0, 0.0, 350.0, 2);
        case 22: SafezoneSpecialSetProfile(0, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_RECOVERY | SZFX_THREAT_SCANNER | SZFX_HEALING_LINK, 475.0, 475.0, 0.0, 300.0, 3);
        case 23: SafezoneSpecialSetProfile(0, SZFX_ANTI_PIN | SZFX_CLEANSE | SZFX_RECOVERY | SZFX_FALL_RESCUE | SZFX_ENTRY_ARMOR, 350.0, 450.0, 0.0, 250.0, 2);
        case 24: SafezoneSpecialSetProfile(0, SZFX_THREAT_SCANNER | SZFX_QUICK_RELOAD, 425.0, 450.0, 0.0, 250.0, 1);
        case 25: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_DUAL_RING | SZFX_ENTRY_ARMOR | SZFX_BOUNDARY_ALARM, 550.0, 520.0, 0.0, 500.0, 3);
        case 26: SafezoneSpecialSetProfile(24, SZFX_ANTI_PIN | SZFX_CLEANSE | SZFX_RECOVERY | SZFX_FAST_REVIVE | SZFX_HEALING_LINK, 450.0, 480.0, 0.0, 325.0, 2);
        case 27: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_ADAPTIVE | SZFX_BOSS_REFUGE | SZFX_COMMON_REFUGE, 450.0, 480.0, 0.0, 325.0, 3);
        case 28: SafezoneSpecialSetProfile(0, SZFX_CLEANSE | SZFX_ANTI_PIN, 450.0, 450.0, 0.0, 300.0, 2);
        case 29: SafezoneSpecialSetProfile(0, SZFX_SLOW | SZFX_THREAT_SCANNER | SZFX_BOUNDARY_ALARM, 500.0, 500.0, 0.0, 325.0, 3);
        case 30:
        {
            SafezoneSpecialSetProfile(28, SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_SLOW | SZFX_BOUNDARY_ALARM, 600.0, 600.0, 0.0, 450.0, 3);
            g_bSafezoneTargetCommon = false;
            g_bSafezoneTargetSpecial = false;
            g_bSafezoneTargetBoss = true;
        }
        case 31:
        {
            SafezoneSpecialSetProfile(27, SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_EXIT_SPRINT, 325.0, 400.0, 0.0, 225.0, 0);
            g_bSafezoneSound = false;
        }
        case 32: SafezoneSpecialSetProfile(29, SZFX_ENTRY_ARMOR | SZFX_EXIT_SPRINT | SZFX_FALL_RESCUE | SZFX_BOUNDARY_ALARM, 450.0, 480.0, 0.0, 300.0, 3);
        case 33: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_RECOVERY | SZFX_BOUNDARY_ALARM, 400.0, 450.0, 0.0, 350.0, 2);
        case 34: SafezoneSpecialSetProfile(7, SZFX_PROJECTILE_SHIELD | SZFX_RECOVERY | SZFX_DUAL_RING | SZFX_BOUNDARY_ALARM, 425.0, 475.0, 0.0, 400.0, 3);
        case 35: SafezoneSpecialSetProfile(0, SZFX_RECOVERY | SZFX_SUPPLY | SZFX_THREAT_SCANNER | SZFX_CHARGE | SZFX_BOUNDARY_ALARM, 500.0, 500.0, 0.0, 325.0, 3);
        case 36: SafezoneSpecialSetProfile(0, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_CLEANSE | SZFX_FAST_REVIVE, 425.0, 450.0, 0.0, 325.0, 2);
        case 37: SafezoneSpecialSetProfile(0, SZFX_DAMAGE_SHIELD | SZFX_ADAPTIVE | SZFX_THREAT_SCANNER | SZFX_BOUNDARY_ALARM, 500.0, 520.0, 0.0, 350.0, 3);
        case 38: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_RECOVERY | SZFX_BOUNDARY_ALARM, 500.0, 500.0, 0.0, 400.0, 2);
        case 39: SafezoneSpecialSetProfile(0, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_RECOVERY | SZFX_HEALING_LINK, 325.0, 400.0, 0.0, 350.0, 2);
        case 40:
        {
            SafezoneSpecialSetProfile(7, SZFX_PROJECTILE_SHIELD | SZFX_ANTI_PIN | SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_ENTRY_ARMOR, 300.0, 400.0, 0.0, 300.0, 1);
            g_iSafezoneFollowUserId = client > 0 && client <= MaxClients && IsClientInGame(client) ? GetClientUserId(client) : 0;
        }
        case 41: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_FALL_RESCUE | SZFX_BOUNDARY_ALARM, 450.0, 475.0, 0.0, 275.0, 3);
        case 42: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_ANTI_PIN | SZFX_THREAT_SCANNER | SZFX_BOSS_REFUGE | SZFX_COMMON_REFUGE | SZFX_BOUNDARY_ALARM, 550.0, 600.0, 0.0, 500.0, 3);
        case 43:
        {
            SafezoneSpecialSetProfile(2, SZFX_GRAVITY_REPULSE | SZFX_SLOW | SZFX_ONE_WAY | SZFX_BOUNDARY_ALARM, 350.0, 650.0, 0.0, 350.0, 0);
            g_bSafezoneSound = false;
        }
        case 44: SafezoneSpecialSetProfile(4, SZFX_ANTI_PIN | SZFX_CLEANSE | SZFX_RECOVERY | SZFX_ONE_WAY | SZFX_RESCUE_BEACON, 275.0, 425.0, 0.0, 325.0, 2);
        case 45: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_ONE_WAY | SZFX_EXIT_SPRINT, 160.0, 300.0, 0.0, 325.0, 1);
        case 46: SafezoneSpecialSetProfile(0, SZFX_CLEANSE | SZFX_RECOVERY | SZFX_SUPPLY | SZFX_QUICK_RELOAD, 500.0, 500.0, 0.0, 275.0, 2);
        case 47: SafezoneSpecialSetProfile(0, SZFX_SLOW | SZFX_ONE_WAY | SZFX_RECOVERY | SZFX_ENTRY_ARMOR | SZFX_BOUNDARY_ALARM, 500.0, 500.0, 0.0, 350.0, 3);
        case 48: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_ANTI_PIN | SZFX_ADAPTIVE, 300.0, 450.0, 0.0, 225.0, 3);
        case 49: SafezoneSpecialSetProfile(0, SZFX_RECOVERY | SZFX_RESCUE_BEACON | SZFX_EXIT_SPRINT | SZFX_HEALING_LINK, 500.0, 500.0, 0.0, 275.0, 2);
        case 50: SafezoneSpecialSetProfile(7, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_RECOVERY | SZFX_ONE_WAY, 400.0, 450.0, 0.0, 325.0, 2);
        case 51: SafezoneSpecialSetProfile(7, SZFX_ADAPTIVE | SZFX_ENTRY_ARMOR | SZFX_EXIT_SPRINT | SZFX_BOUNDARY_ALARM, 350.0, 425.0, 0.0, 325.0, 3);
        case 52: SafezoneSpecialSetProfile(0, SZFX_ADAPTIVE | SZFX_THREAT_SCANNER | SZFX_RECOVERY | SZFX_BOUNDARY_ALARM, 475.0, 500.0, 0.0, 350.0, 3);
    }
}

void SafezoneSpecialCaptureBaseProfile()
{
    g_iSafezoneSpecialBaseEffects = g_iSafezoneExtraEffects;
    g_fSafezoneSpecialBaseRadius = g_fSafezoneRadius;
    g_fSafezoneSpecialBaseHeight = g_fSafezoneHeight;
    g_fSafezoneSpecialBaseIntegrity = g_fSafezoneIntegrityMax;
}

bool SafezoneApplyPresetAtPosition(int client, int preset, const float origin[3])
{
    if (preset < 1 || preset > SAFEZONE_SPECIAL_MAX_PRESET)
        return false;

    if (g_bSafeZoneActive)
        SafezoneDeactivate(0, false, false);

    SafezoneResetCustomSettings();
    SafezoneConfigurePresetValues(client, preset);
    SafezoneCopyPosition(origin, g_vSafeZoneCenter);
    g_bSafezoneHasStoredCenter = true;
    SafezoneActivateStoredCenter(client, false);
    return g_bSafeZoneActive;
}

void SafezoneToggleExtraEffect(int effect)
{
    if ((g_iSafezoneExtraEffects & effect) != 0)
    {
        g_iSafezoneExtraEffects &= ~effect;
    }
    else
    {
        if (effect == SZFX_PROJECTILE_SHIELD)
            g_iSafezoneExtraEffects &= ~SZFX_REFLECT_SHIELD;
        else if (effect == SZFX_REFLECT_SHIELD)
            g_iSafezoneExtraEffects &= ~SZFX_PROJECTILE_SHIELD;
        else if (effect == SZFX_REVERSE && g_iSafezoneMode == 3)
            g_iSafezoneMode = 0;

        g_iSafezoneExtraEffects |= effect;
    }
    SafezoneMarkCustom();
}

bool SafezoneGetEntityOrigin(int entity, float pos[3])
{
    if (entity >= 1 && entity <= MaxClients)
    {
        if (!IsClientInGame(entity))
            return false;
        GetClientAbsOrigin(entity, pos);
        return true;
    }

    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    GetEntPropVector(entity, Prop_Send, "m_vecOrigin", pos);
    return true;
}

float SafezoneHorizontalDistance(const float pos[3])
{
    float x = pos[0] - g_vSafeZoneCenter[0];
    float y = pos[1] - g_vSafeZoneCenter[1];
    return SquareRoot((x * x) + (y * y));
}

bool SafezoneIsPointInside(const float pos[3], float radiusScale = 1.0)
{
    bool specialHandled;
    bool specialInside = SafezoneSpecialGeometryContains(pos, radiusScale, specialHandled);
    if (specialHandled)
        return specialInside;

    if (g_iSafezonePreset == 2)
    {
        // The original Moria brush begins close to the floor and extends
        // upward roughly 719 units; 719 is its full height, not half-height.
        float relativeHeight = pos[2] - g_vSafeZoneCenter[2];
        if (relativeHeight < -SAFEZONE_MORIA_BOTTOM_MARGIN || relativeHeight > g_fSafezoneHeight)
            return false;
    }
    else if (FloatAbs(pos[2] - g_vSafeZoneCenter[2]) > g_fSafezoneHeight)
    {
        return false;
    }
    return SafezoneHorizontalDistance(pos) <= (g_fSafezoneRadius * radiusScale);
}

bool SafezoneIsEntityInside(int entity, float radiusScale = 1.0)
{
    float pos[3];
    return SafezoneGetEntityOrigin(entity, pos) && SafezoneIsPointInside(pos, radiusScale);
}

void SafezoneActivateStoredCenter(int client, bool resumed)
{
    // Remove any lingering slow/freeze state before rebuilding or resuming.
    for (int target = 1; target <= MaxClients; target++)
        SafezoneRestoreClient(target);
    SafezoneResetCoreRuntime();

    if (!SafezonePrepareAdvancedPresetActivation(client, resumed))
    {
        g_bSafeZoneActive = false;
        return;
    }

    g_bSafeZoneActive = true;
    g_bSafezoneCollapsed = false;
    g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
    g_fSafezoneLastIntegrityHit = GetGameTime();
    g_iSafezoneMoriaLastCountdown = -1;

    if (g_iSafezonePreset == 2)
        SafezoneResetMoriaTracking();

    SafezoneRefreshExpiry();

    // Rebuild the damage hooks whenever a zone is activated. This also covers
    // late plugin loads and NPCs which existed before the power was switched on.
    SafezoneEnsureDamageHooks();

    if ((g_iSafezonePreset == 5 || g_iSafezonePreset == 19 || g_iSafezonePreset == 40) && client > 0 && client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == 2)
    {
        g_iSafezoneFollowUserId = GetClientUserId(client);
        if (g_iSafezonePreset == 19 || g_iSafezonePreset == 40)
            g_iSafezoneSpecialCarrierUserId = g_iSafezoneFollowUserId;
    }
    else if (g_iSafezonePreset != 19 && g_iSafezonePreset != 40)
        g_iSafezoneFollowUserId = 0;

    if (g_bSafezoneSound && client > 0 && client <= MaxClients && IsClientInGame(client))
        EmitSoundToClient(client, SOUND_CLIMB);

    if (g_bSafezoneChat && client > 0 && client <= MaxClients && IsClientInGame(client))
    {
        if (resumed)
        {
            CPrintToChat(
                client,
                "{green}[SafeZone]{default} Special Safezone {lightgreen}ON{default} semula di lokasi terakhir | Radius %.0f.",
                g_fSafezoneRadius
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{green}[SafeZone]{default} Zone aktif di {blue}X %.1f Y %.1f Z %.1f{default} | Radius %.0f.",
                g_vSafeZoneCenter[0],
                g_vSafeZoneCenter[1],
                g_vSafeZoneCenter[2],
                g_fSafezoneRadius
            );
        }

        if (g_iSafezonePreset == 2)
        {
            CPrintToChat(
                client,
                "{green}[Moria]{default} 37s | Invisible hard-wall aktif | Infected dikunci di luar | Sekat rock/acid | Rescue Beacon."
            );
        }
    }

    // Show and process the zone immediately instead of waiting for the next
    // repeating timer tick. Moria stays invisible, matching the original map.
    if (g_iSafezonePreset != 2)
        SafezoneActivationPulse();
    SafezoneProcessThreatsNow();
}

void SafezoneToggleSpecialPreset(int client)
{
    if (g_iSafezonePreset <= 0)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Pilih satu Special Safezone Mode dahulu.");
        return;
    }

    if (g_bSafeZoneActive)
    {
        SafezoneDeactivate(client, false, true);
        return;
    }

    // First use has no stored location, so create it at the admin's feet.
    if (!g_bSafezoneHasStoredCenter)
    {
        SetZoneHere(client);
        return;
    }

    SafezoneActivateStoredCenter(client, true);
}

void SetZoneHere(int client)
{
    if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
    {
        if (client > 0 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{green}[SafeZone]{default} Kau mesti hidup untuk mencipta zone di posisi sendiri.");
        return;
    }

    GetClientAbsOrigin(client, g_vSafeZoneCenter);
    g_vSafeZoneCenter[2] += 5.0;

    if (g_iSafezonePreset == 10)
    {
        SafezoneCopyPosition(g_vSafeZoneCenter, g_vSafezoneTwinCenter[g_iSafezoneTwinActive]);
        g_bSafezoneTwinSet[g_iSafezoneTwinActive] = true;
    }
    else if (g_iSafezonePreset == 15)
    {
        SafezoneCopyPosition(g_vSafeZoneCenter, g_vSafezoneRelayHome);
        g_bSafezoneRelayHomeSet = true;
    }

    g_bSafezoneHasStoredCenter = true;
    SafezoneActivateStoredCenter(client, false);
}

void SafezoneEnsureDamageHooks()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client))
            continue;

        SDKUnhook(client, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
        SDKHook(client, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
    }

    static const char npcClasses[][] =
    {
        "infected",
        "witch"
    };

    for (int classIndex = 0; classIndex < sizeof(npcClasses); classIndex++)
    {
        int entity = -1;
        while ((entity = FindEntityByClassname(entity, npcClasses[classIndex])) != -1)
        {
            if (!IsValidEntity(entity))
                continue;

            SDKUnhook(entity, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
            SDKHook(entity, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
            if (entity < SAFEZONE_ENTITY_LIMIT)
                g_bSafezoneNpcDamageHooked[entity] = true;
        }
    }
}

void SafezoneProcessThreatsNow()
{
    g_fSafezoneNextNpcScan = 0.0;
    g_fSafezoneNextProjectileScan = 0.0;
    g_fSafezoneNextRescueScan = 0.0;
    g_fSafezoneNextScannerChat = GetGameTime() + 12.0;

    for (int entity = 0; entity < SAFEZONE_ENTITY_LIMIT; entity++)
        g_fSafezoneEntityNextTick[entity] = 0.0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == 3)
            SafezoneProcessThreat(client);
    }

    SafezoneScanNpcClass("infected");
    SafezoneScanNpcClass("witch");
    SafezoneProcessProjectiles();
}

void SafezoneActivationPulse()
{
    if (g_iBeamSprite <= 0)
        return;

    int color[4];
    SafezoneGetVisualColor(color);
    TE_SetupBeamRingPoint(
        g_vSafeZoneCenter,
        24.0,
        g_fSafezoneRadius,
        g_iBeamSprite,
        0,
        0,
        16,
        0.8,
        g_iSafezonePreset == 2 ? 7.0 : 4.0,
        0.0,
        color,
        18,
        0
    );
    TE_SendToAll();
}

void SafezoneDeactivate(int client, bool expired, bool toggled)
{
    if (!g_bSafeZoneActive)
        return;

    bool wasMoria = g_iSafezonePreset == 2;

    SafezoneSuspendAdvancedPresetState();
    SafezoneResetCoreRuntime();
    g_bSafeZoneActive = false;
    g_bSafezoneCollapsed = false;
    g_fSafezoneExpiresAt = 0.0;
    g_iSafezoneFollowUserId = 0;
    g_iSafezoneMoriaLastCountdown = -1;

    for (int i = 1; i <= MaxClients; i++)
        SafezoneRestoreClient(i);

    if (g_bSafezoneChat)
    {
        if (expired && wasMoria)
            CPrintToChatAll("{green}[Moria]{default} Protection Ring sudah tamat.");
        else if (expired)
            CPrintToChatAll("{green}[SafeZone]{default} Tempoh zone tamat.");
        else if (toggled && client > 0 && IsClientInGame(client))
            CPrintToChat(client, "{green}[SafeZone]{default} Special Safezone {olive}OFF{default}. Preset dan lokasi terakhir masih disimpan.");
        else if (client > 0 && IsClientInGame(client))
            CPrintToChat(client, "{green}[SafeZone]{default} Safezone dibuang.");
    }
}

void RemoveSafezone(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Tiada safezone untuk dibuang.");
        return;
    }
    SafezoneDeactivate(client, false, false);
}

void WarpToSafezone(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Create Safezone dulu.");
        return;
    }
    if (!IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    float pos[3];
    pos[0] = g_vSafeZoneCenter[0];
    pos[1] = g_vSafeZoneCenter[1];
    pos[2] = g_vSafeZoneCenter[2] + 12.0;
    TeleportEntity(client, pos, NULL_VECTOR, NULL_VECTOR);
}

void WarpAllSurvivorsToSafezone(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Create Safezone dulu.");
        return;
    }

    int warped = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i))
            continue;
        float pos[3];
        pos[0] = g_vSafeZoneCenter[0] + float((warped % 3) * 32 - 32);
        pos[1] = g_vSafeZoneCenter[1] + float((warped / 3) * 32);
        pos[2] = g_vSafeZoneCenter[2] + 12.0;
        TeleportEntity(i, pos, NULL_VECTOR, NULL_VECTOR);
        warped++;
    }
    CPrintToChat(client, "{green}[SafeZone]{default} Survivor diwarp: {lightgreen}%d", warped);
}

void ShowSafezoneInfo(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Safezone belum dicipta.");
        return;
    }

    char preset[48], mode[32], duration[32];
    SafezoneGetPresetName(g_iSafezonePreset, preset, sizeof(preset));
    SafezoneGetCoreModeName(g_iSafezoneMode, mode, sizeof(mode));

    if (g_fSafezoneExpiresAt > 0.0)
    {
        float remaining = g_fSafezoneExpiresAt - GetGameTime();
        if (remaining < 0.0)
            remaining = 0.0;
        Format(duration, sizeof(duration), "%.0fs", remaining);
    }
    else
        strcopy(duration, sizeof(duration), "Unlimited");

    CPrintToChat(client, "{green}[SafeZone]{default} %s | Core: {blue}%s{default} | Extra: %d", preset, mode, SafezoneCountEffects());
    CPrintToChat(client, "{green}[SafeZone]{default} Radius %.0f | Height %.0f | Duration %s", g_fSafezoneRadius, g_fSafezoneHeight, duration);
    CPrintToChat(client, "{green}[SafeZone]{default} Integrity %.0f/%.0f | Auto Regen: %s | State: %s", g_fSafezoneIntegrity, g_fSafezoneIntegrityMax, g_bSafezoneAutoRegen ? "ON" : "OFF", g_bSafezoneCollapsed ? "COLLAPSED" : "ACTIVE");
    if (g_iSafezonePreset == 2)
    {
        CPrintToChat(
            client,
            "{green}[Moria]{default} Invisible one-way boundary | Infected stay outside | Rock/Acid Shield | Rescue Beacon."
        );
    }

    float now = GetGameTime();
    switch (g_iSafezonePreset)
    {
        case 7:
        {
            CPrintToChat(client, "{green}[Guardian]{default} Totem HP: %d/%d", SafezoneGetGuardianHealth(), SAFEZONE_GUARDIAN_HEALTH);
        }
        case 8:
        {
            CPrintToChat(client, "{green}[Shrinking]{default} Radius semasa: %.0f / %.0f | Minimum: %.0f", g_fSafezoneRadius, g_fSafezonePresetBaseRadius, SAFEZONE_SHRINK_MIN_RADIUS);
        }
        case 9:
        {
            float phaseLeft = g_fSafezoneNextPulseSwitch - now;
            if (phaseLeft < 0.0)
                phaseLeft = 0.0;
            CPrintToChat(client, "{green}[Pulse]{default} Protection: %s | Tukar fasa dalam %.1fs", g_bSafezonePulseProtection ? "{lightgreen}ON" : "{olive}OFF", phaseLeft);
        }
        case 10:
        {
            CPrintToChat(client, "{green}[Twin]{default} Point aktif: %s | A: %s | B: %s", g_iSafezoneTwinActive == 0 ? "A" : "B", g_bSafezoneTwinSet[0] ? "SET" : "EMPTY", g_bSafezoneTwinSet[1] ? "SET" : "EMPTY");
        }
        case 12:
        {
            float boostLeft = g_fSafezoneKillChargeBoostUntil - now;
            if (boostLeft > 0.0)
                CPrintToChat(client, "{green}[Kill-Charge]{default} Charge: %.0f%% | Powered defense: %.1fs", g_fSafezoneKillCharge, boostLeft);
            else
                CPrintToChat(client, "{green}[Kill-Charge]{default} Charge: %.0f%% | Powered defense: READY AT 100%%", g_fSafezoneKillCharge);
        }
        case 15:
        {
            int relayTarget = GetClientOfUserId(g_iSafezoneRelayTargetUserId);
            if (relayTarget > 0 && IsClientInGame(relayTarget))
                CPrintToChat(client, "{green}[Relay]{default} Sedang melindungi: %N | Home: %s", relayTarget, g_bSafezoneRelayHomeSet ? "SET" : "EMPTY");
            else
                CPrintToChat(client, "{green}[Relay]{default} Menunggu survivor jatuh | Home: %s", g_bSafezoneRelayHomeSet ? "SET" : "EMPTY");
        }
        case 16:
        {
            float phaseLeft = g_fSafezoneNextOverloadSwitch - now;
            if (phaseLeft < 0.0)
                phaseLeft = 0.0;
            CPrintToChat(client, "{green}[Overload]{default} Fasa: %s | Tukar dalam %.1fs", g_bSafezoneOverloadProtection ? "OVERLOAD" : "COOLDOWN", phaseLeft);
        }
    }
}

public Action Command_MoriaStatus(int client, int args)
{
    int totalThreats = 0;
    int currentlyPastWall = 0;
    int trackedOutside = 0;

    for (int entity = 1; entity <= MaxClients; entity++)
    {
        if (!IsClientInGame(entity) || !IsPlayerAlive(entity) || GetClientTeam(entity) != 3)
            continue;

        totalThreats++;
        if (entity < SAFEZONE_ENTITY_LIMIT && g_bSafezoneMoriaHasLastOutside[entity])
            trackedOutside++;

        float pos[3];
        if (
            SafezoneGetEntityOrigin(entity, pos) &&
            SafezoneMoriaWithinHeight(pos) &&
            SafezoneHorizontalDistance(pos) < g_fSafezoneRadius + SafezoneMoriaGetHullPadding(entity)
        )
            currentlyPastWall++;
    }

    static const char npcClasses[][] = {"infected", "witch"};
    for (int classIndex = 0; classIndex < sizeof(npcClasses); classIndex++)
    {
        int entity = -1;
        while ((entity = FindEntityByClassname(entity, npcClasses[classIndex])) != -1)
        {
            if (!IsValidEntity(entity))
                continue;

            totalThreats++;
            if (entity < SAFEZONE_ENTITY_LIMIT && g_bSafezoneMoriaHasLastOutside[entity])
                trackedOutside++;

            float pos[3];
            if (
                SafezoneGetEntityOrigin(entity, pos) &&
                SafezoneMoriaWithinHeight(pos) &&
                SafezoneHorizontalDistance(pos) < g_fSafezoneRadius + SafezoneMoriaGetHullPadding(entity)
            )
                currentlyPastWall++;
        }
    }

    float remaining = 0.0;
    if (g_fSafezoneExpiresAt > 0.0)
    {
        remaining = g_fSafezoneExpiresAt - GetGameTime();
        if (remaining < 0.0)
            remaining = 0.0;
    }

    ReplyToCommand(
        client,
        "[Moria] %s | %.1fs | Radius %.0f | Threats %d | Past wall now %d",
        SafezoneIsMoriaActive() ? "ACTIVE" : "INACTIVE",
        remaining,
        g_fSafezoneRadius,
        totalThreats,
        currentlyPastWall
    );
    ReplyToCommand(
        client,
        "[Moria] Tracked outside %d | Hard returns %d | Soft stops %d",
        trackedOutside,
        g_iSafezoneMoriaHardReturns,
        g_iSafezoneMoriaSoftStops
    );
    return Plugin_Handled;
}

void ClearInfectedInsideSafezone(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Create Safezone dulu.");
        return;
    }

    int removed = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && IsPlayerAlive(i) && GetClientTeam(i) == 3 && SafezoneIsEntityInside(i))
        {
            ForcePlayerSuicide(i);
            removed++;
        }
    }

    char classes[][] = {"infected", "witch"};
    for (int c = 0; c < sizeof(classes); c++)
    {
        int ent = -1;
        while ((ent = FindEntityByClassname(ent, classes[c])) != -1)
        {
            if (SafezoneIsEntityInside(ent))
            {
                AcceptEntityInput(ent, "Kill");
                removed++;
            }
        }
    }
    CPrintToChat(client, "{green}[SafeZone]{default} Infected dibuang: {lightgreen}%d", removed);
}

void HealSurvivorsInsideSafezone(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Create Safezone dulu.");
        return;
    }
    int healed = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || GetClientTeam(i) != 2 || !SafezoneIsEntityInside(i))
            continue;
        int maxHealth = GetEntProp(i, Prop_Send, "m_iMaxHealth");
        SetEntityHealth(i, maxHealth);
        healed++;
    }
    CPrintToChat(client, "{green}[SafeZone]{default} Survivor dipulihkan: {lightgreen}%d", healed);
}

void ReviveSurvivorsInsideSafezone(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Create Safezone dulu.");
        return;
    }
    int revived = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || GetClientTeam(i) != 2 || !SafezoneIsEntityInside(i))
            continue;
        if (HasEntProp(i, Prop_Send, "m_isIncapacitated") && GetEntProp(i, Prop_Send, "m_isIncapacitated") != 0)
        {
            SetEntProp(i, Prop_Send, "m_isIncapacitated", 0);
            SetEntityHealth(i, 30);
            revived++;
        }
    }
    CPrintToChat(client, "{green}[SafeZone]{default} Survivor direvive: {lightgreen}%d", revived);
}

bool SafezoneTargetAllowed(int entity)
{
    if (entity >= 1 && entity <= MaxClients)
    {
        if (!IsClientInGame(entity) || GetClientTeam(entity) != 3)
            return false;
        int zombieClass = GetEntProp(entity, Prop_Send, "m_zombieClass");
        return zombieClass == 8 ? g_bSafezoneTargetBoss : g_bSafezoneTargetSpecial;
    }

    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    char classname[32];
    GetEntityClassname(entity, classname, sizeof(classname));
    if (StrEqual(classname, "infected"))
        return g_bSafezoneTargetCommon;
    if (StrEqual(classname, "witch"))
        return g_bSafezoneTargetBoss;
    return false;
}

bool SafezoneIsBoss(int entity)
{
    if (entity >= 1 && entity <= MaxClients)
        return IsClientInGame(entity) && GetClientTeam(entity) == 3 && GetEntProp(entity, Prop_Send, "m_zombieClass") == 8;

    if (entity > MaxClients && IsValidEntity(entity))
    {
        char classname[32];
        GetEntityClassname(entity, classname, sizeof(classname));
        return StrEqual(classname, "witch");
    }
    return false;
}

bool SafezoneIsCommon(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;
    char classname[32];
    GetEntityClassname(entity, classname, sizeof(classname));
    return StrEqual(classname, "infected");
}

public void OnEntityCreated(int entity, const char[] classname)
{
    if (entity <= MaxClients || entity >= SAFEZONE_ENTITY_LIMIT)
        return;

    if (StrEqual(classname, "infected") || StrEqual(classname, "witch"))
        SDKHook(entity, SDKHook_SpawnPost, Safezone_OnNpcSpawnPost);
}

public void OnEntityDestroyed(int entity)
{
    if (entity == g_iSafezoneGuardianEntity)
    {
        g_iSafezoneGuardianEntity = -1;
        g_iSafezoneGuardianRef = INVALID_ENT_REFERENCE;
        g_iSafezoneGuardianHealth = 0;

        if (g_bSafeZoneActive && g_iSafezonePreset == 7)
        {
            if (g_bSafezoneChat)
                CPrintToChatAll("{green}[Guardian]{default} Totem hilang; safezone dimatikan.");
            SafezoneDeactivate(0, false, false);
        }
    }

    if (entity > MaxClients && entity < SAFEZONE_ENTITY_LIMIT)
    {
        g_bSafezoneNpcDamageHooked[entity] = false;
        g_fSafezoneEntityNextTick[entity] = 0.0;
        g_bSafezoneMoriaHasLastOutside[entity] = false;
        g_bSafezoneCoreContained[entity] = false;
        g_bSafezoneCoreWasInside[entity] = false;
        g_fSafezoneCoreBoundaryReady[entity] = 0.0;
        g_fSafezoneCoreMarkedAt[entity] = 0.0;
    }
}

public void Safezone_OnNpcSpawnPost(int entity)
{
    if (entity <= MaxClients || entity >= SAFEZONE_ENTITY_LIMIT || !IsValidEntity(entity))
        return;
    if (!g_bSafezoneNpcDamageHooked[entity])
    {
        SDKHook(entity, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
        g_bSafezoneNpcDamageHooked[entity] = true;
    }
}

public Action Safezone_OnTakeDamage(
    int victim,
    int &attacker,
    int &inflictor,
    float &damage,
    int &damagetype
)
{
    if (
        !g_bSafeZoneActive ||
        !SafezoneProtectionPhaseActive() ||
        g_bSafezoneCollapsed ||
        damage <= 0.0 ||
        g_bSafezoneReflecting
    )
        return Plugin_Continue;

    bool victimInside = SafezoneIsEntityInside(victim);
    if (!victimInside)
        return Plugin_Continue;

    bool changed = false;
    float incomingDamage = damage;
    bool attackerInside = attacker > 0 && attacker != victim && SafezoneIsEntityInside(attacker);

    // Friendly Fire Guard is deliberately narrower than Peace Zone: only
    // survivor-to-survivor damage is cancelled, and only while both are inside.
    if (
        SafezoneEffectEnabled(SZFX_FF_GUARD) &&
        attackerInside &&
        victim >= 1 && victim <= MaxClients &&
        attacker >= 1 && attacker <= MaxClients &&
        IsClientInGame(victim) && IsClientInGame(attacker) &&
        GetClientTeam(victim) == 2 && GetClientTeam(attacker) == 2
    )
        return Plugin_Handled;

    // Reverse Quarantine protects the infected side of the boundary.
    if (SafezoneEffectEnabled(SZFX_REVERSE))
    {
        if (SafezoneTargetAllowed(victim))
            return Plugin_Handled;
        return Plugin_Continue;
    }

    // Peace Zone stops combat only when both sides are inside. Environmental
    // damage still works, and the hook applies symmetrically to both teams.
    if (SafezoneEffectEnabled(SZFX_PEACE) && attackerInside)
    {
        if (victim >= 1 && victim <= MaxClients && IsClientInGame(victim) && GetClientTeam(victim) == 2)
        {
            g_fSafezoneIntegrity -= damage * 0.08;
            g_fSafezoneLastIntegrityHit = GetGameTime();
            if (g_fSafezoneIntegrity <= 0.0)
            {
                g_fSafezoneIntegrity = 0.0;
                g_bSafezoneCollapsed = true;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[SafeZone]{default} Integrity habis; pertahanan runtuh sementara.");
            }
        }
        return Plugin_Handled;
    }

    if (victim >= 1 && victim <= MaxClients && IsClientInGame(victim) && GetClientTeam(victim) == 2)
    {
        if (g_iSafezoneMode == 4)
        {
            g_fSafezoneIntegrity -= damage * 0.08;
            g_fSafezoneLastIntegrityHit = GetGameTime();
            if (g_fSafezoneIntegrity <= 0.0)
            {
                g_fSafezoneIntegrity = 0.0;
                g_bSafezoneCollapsed = true;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[SafeZone]{default} Integrity habis; pertahanan runtuh sementara.");
            }
            return Plugin_Handled;
        }

        float originalDamage = damage;

        if (g_iSafezoneMode == 23 && g_bSafezoneCoreArmorInitialized[victim] && g_fSafezoneCoreArmor[victim] > 0.0)
        {
            float absorbed = damage;
            if (absorbed > g_fSafezoneCoreArmor[victim])
                absorbed = g_fSafezoneCoreArmor[victim];

            g_fSafezoneCoreArmor[victim] -= absorbed;
            damage -= absorbed;
            changed = true;

            if (damage <= 0.0)
                return Plugin_Handled;
        }

        if (
            SafezoneEffectEnabled(SZFX_ENTRY_ARMOR) &&
            g_fSafezoneEntryArmorUntil[victim] > GetGameTime()
        )
        {
            damage *= 0.65;
            changed = true;
        }

        if (SafezoneEffectEnabled(SZFX_DAMAGE_SHIELD))
        {
            damage *= 0.50;
            changed = true;
        }

        if (SafezoneEffectEnabled(SZFX_CHARGE) && g_fSafezoneCharge[victim] > 0.0)
        {
            float reduction = g_fSafezoneCharge[victim] * 0.0035;
            if (reduction > 0.35)
                reduction = 0.35;
            damage *= (1.0 - reduction);
            g_fSafezoneCharge[victim] -= 20.0;
            if (g_fSafezoneCharge[victim] < 0.0)
                g_fSafezoneCharge[victim] = 0.0;
            changed = true;
        }

        // The native Moria protection is a fixed BSP collision wall. It does
        // not lose integrity when a survivor takes unrelated damage inside.
        if (g_iSafezonePreset != 2)
        {
            g_fSafezoneIntegrity -= originalDamage * 0.08;
            g_fSafezoneLastIntegrityHit = GetGameTime();
            if (g_fSafezoneIntegrity <= 0.0)
            {
                g_fSafezoneIntegrity = 0.0;
                g_bSafezoneCollapsed = true;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[SafeZone]{default} Integrity habis; pertahanan runtuh sementara.");
            }
        }

        if (
            SafezoneEffectEnabled(SZFX_REFLECT_SHIELD) &&
            attacker > 0 &&
            attacker != victim &&
            SafezoneTargetAllowed(attacker)
        )
        {
            g_bSafezoneReflecting = true;
            SDKHooks_TakeDamage(attacker, victim, victim, originalDamage * 0.35, DMG_GENERIC);
            g_bSafezoneReflecting = false;
        }
    }
    else if (SafezoneTargetAllowed(victim))
    {
        if (g_iSafezoneMode == 21 || SafezoneEffectEnabled(SZFX_WEAKNESS))
        {
            damage *= 1.50;
            changed = true;
        }

        if (
            attacker >= 1 && attacker <= MaxClients &&
            IsClientInGame(attacker) && IsPlayerAlive(attacker) &&
            GetClientTeam(attacker) == 2 && attackerInside
        )
        {
            if (g_iSafezoneMode == 22)
            {
                int heal = RoundToCeil(incomingDamage * 0.12);
                if (heal < 1) heal = 1;
                if (heal > 12) heal = 12;

                int health = GetClientHealth(attacker);
                int maximum = GetEntProp(attacker, Prop_Send, "m_iMaxHealth");
                if (health < maximum)
                {
                    health += heal;
                    if (health > maximum) health = maximum;
                    SetEntityHealth(attacker, health);
                }
            }

            if (g_iSafezoneMode == 34)
            {
                g_fSafezoneIntegrity += incomingDamage * 0.10;
                if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
                    g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
            }
        }
    }

    return changed ? Plugin_Changed : Plugin_Continue;
}

void SafezonePushEntity(int entity, float power, float lift = 100.0)
{
    float pos[3];
    if (!SafezoneGetEntityOrigin(entity, pos))
        return;

    // Use a horizontal vector. The old 3D vector could point almost entirely
    // upward/downward inside Moria's tall cylinder; after velocity[2] was
    // overwritten, almost no horizontal push remained.
    float velocity[3];
    velocity[0] = pos[0] - g_vSafeZoneCenter[0];
    velocity[1] = pos[1] - g_vSafeZoneCenter[1];
    velocity[2] = 0.0;
    if (GetVectorLength(velocity) < 1.0)
    {
        float angle = float((entity * 47) % 360) * (PI / 180.0);
        velocity[0] = Cosine(angle);
        velocity[1] = Sine(angle);
        velocity[2] = 0.0;
    }
    NormalizeVector(velocity, velocity);
    ScaleVector(velocity, power);
    velocity[2] = lift;
    TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
}

bool SafezoneMoriaWithinHeight(const float pos[3])
{
    float relativeHeight = pos[2] - g_vSafeZoneCenter[2];
    return relativeHeight >= -SAFEZONE_MORIA_BOTTOM_MARGIN && relativeHeight <= g_fSafezoneHeight;
}

float SafezoneMoriaGetHullPadding(int entity)
{
    if (SafezoneIsBoss(entity))
        return SAFEZONE_MORIA_BOSS_PADDING;
    if (entity >= 1 && entity <= MaxClients)
        return SAFEZONE_MORIA_SPECIAL_PADDING;
    return SAFEZONE_MORIA_COMMON_PADDING;
}

bool SafezoneMoriaIsGhost(int entity)
{
    return entity >= 1 && entity <= MaxClients &&
        IsClientInGame(entity) &&
        GetClientTeam(entity) == 3 &&
        HasEntProp(entity, Prop_Send, "m_isGhost") &&
        GetEntProp(entity, Prop_Send, "m_isGhost") != 0;
}

void SafezoneMoriaRememberOutside(int entity, const float pos[3])
{
    if (entity <= 0 || entity >= SAFEZONE_ENTITY_LIMIT)
        return;

    g_vSafezoneMoriaLastOutside[entity][0] = pos[0];
    g_vSafezoneMoriaLastOutside[entity][1] = pos[1];
    g_vSafezoneMoriaLastOutside[entity][2] = pos[2];
    g_bSafezoneMoriaHasLastOutside[entity] = true;
}

bool SafezoneMoriaGetLastOutside(int entity, float minimumDistance, float maximumDistance, float output[3])
{
    if (
        entity <= 0 ||
        entity >= SAFEZONE_ENTITY_LIMIT ||
        !g_bSafezoneMoriaHasLastOutside[entity]
    )
        return false;

    float saved[3];
    saved[0] = g_vSafezoneMoriaLastOutside[entity][0];
    saved[1] = g_vSafezoneMoriaLastOutside[entity][1];
    saved[2] = g_vSafezoneMoriaLastOutside[entity][2];

    float distance = SafezoneHorizontalDistance(saved);
    if (!SafezoneMoriaWithinHeight(saved) || distance < minimumDistance || distance > maximumDistance)
        return false;

    output[0] = saved[0];
    output[1] = saved[1];
    output[2] = saved[2];
    return true;
}

public bool TraceFilter_SafezoneMoriaPosition(int entity, int contentsMask, any ignoredEntity)
{
    return entity != ignoredEntity;
}

bool SafezoneMoriaCandidateIsClear(int entity, const float candidate[3])
{
    float mins[3] = {-16.0, -16.0, 0.0};
    float maxs[3] = {16.0, 16.0, 72.0};
    int mask = MASK_NPCSOLID;

    if (entity >= 1 && entity <= MaxClients)
    {
        mask = MASK_PLAYERSOLID;
        if (SafezoneIsBoss(entity))
        {
            mins[0] = -32.0;
            mins[1] = -32.0;
            maxs[0] = 32.0;
            maxs[1] = 32.0;
            maxs[2] = 96.0;
        }
    }

    Handle trace = TR_TraceHullFilterEx(
        candidate,
        candidate,
        mins,
        maxs,
        mask,
        TraceFilter_SafezoneMoriaPosition,
        entity
    );
    if (trace == null)
        return false;

    bool clear = !TR_StartSolid(trace) && !TR_AllSolid(trace);
    delete trace;
    return clear;
}

bool SafezoneMoriaFindOutsidePoint(
    int entity,
    const float source[3],
    float normalX,
    float normalY,
    float holdDistance,
    float output[3]
)
{
    static const float angleOffsets[] =
    {
        0.0, 15.0, -15.0, 30.0, -30.0,
        45.0, -45.0, 60.0, -60.0, 90.0, -90.0
    };

    float baseAngle = ArcTangent2(normalY, normalX);
    float candidateRadius = holdDistance + 4.0;

    for (int index = 0; index < sizeof(angleOffsets); index++)
    {
        float angle = baseAngle + angleOffsets[index] * (PI / 180.0);
        float candidate[3];
        candidate[0] = g_vSafeZoneCenter[0] + Cosine(angle) * candidateRadius;
        candidate[1] = g_vSafeZoneCenter[1] + Sine(angle) * candidateRadius;
        candidate[2] = source[2];

        if (!SafezoneMoriaCandidateIsClear(entity, candidate))
            continue;

        output[0] = candidate[0];
        output[1] = candidate[1];
        output[2] = candidate[2];
        return true;
    }

    return false;
}

void SafezoneHoldMoriaThreatAtBoundary(int entity, const float pos[3])
{
    if (g_bSafezoneCollapsed || SafezoneMoriaIsGhost(entity) || !SafezoneMoriaWithinHeight(pos))
        return;

    float deltaX = pos[0] - g_vSafeZoneCenter[0];
    float deltaY = pos[1] - g_vSafeZoneCenter[1];
    float distance = SquareRoot((deltaX * deltaX) + (deltaY * deltaY));
    float normalX;
    float normalY;

    if (distance < 0.1)
    {
        float radians = float((entity * 47) % 360) * (PI / 180.0);
        normalX = Cosine(radians);
        normalY = Sine(radians);
    }
    else
    {
        normalX = deltaX / distance;
        normalY = deltaY / distance;
    }

    // Keep each entity's collision hull outside the 250-unit wall, not merely
    // its origin. This prevents a Tank or Special Infected from appearing to
    // stand halfway through the invisible boundary.
    float padding = SafezoneMoriaGetHullPadding(entity);
    float holdDistance = g_fSafezoneRadius + padding;
    float maximumSavedDistance = holdDistance + SAFEZONE_MORIA_GUARD_MARGIN + 96.0;

    if (distance >= holdDistance)
    {
        if (distance <= maximumSavedDistance)
            SafezoneMoriaRememberOutside(entity, pos);

        if (distance > holdDistance + SAFEZONE_MORIA_GUARD_MARGIN)
            return;

        float now = GetGameTime();
        if (entity < SAFEZONE_ENTITY_LIMIT && now < g_fSafezoneEntityNextTick[entity])
            return;

        float velocity[3] = {0.0, 0.0, 0.0};
        if (HasEntProp(entity, Prop_Data, "m_vecVelocity"))
            GetEntPropVector(entity, Prop_Data, "m_vecVelocity", velocity);

        // Remove only the inward component. Tangential motion is retained, so
        // the horde naturally spreads around the circumference instead of
        // being frozen in a single pile.
        float inwardSpeed = (velocity[0] * normalX) + (velocity[1] * normalY);
        if (inwardSpeed >= -1.0)
            return;

        velocity[0] -= inwardSpeed * normalX;
        velocity[1] -= inwardSpeed * normalY;
        velocity[0] += normalX * 24.0;
        velocity[1] += normalY * 24.0;
        TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);

        if (entity < SAFEZONE_ENTITY_LIMIT)
            g_fSafezoneEntityNextTick[entity] = now + SAFEZONE_MORIA_TICK;
        g_iSafezoneMoriaSoftStops++;
        return;
    }

    float now = GetGameTime();
    if (entity < SAFEZONE_ENTITY_LIMIT && now < g_fSafezoneEntityNextTick[entity])
        return;
    if (entity < SAFEZONE_ENTITY_LIMIT)
        g_fSafezoneEntityNextTick[entity] = now + SAFEZONE_MORIA_TICK;

    // A velocity push is overwritten almost immediately by L4D2 locomotion.
    // Restore the last known outside position instead, which behaves like the
    // real eight solid BSP brush segments. Entities spawned inside receive a
    // deterministic fallback point just beyond the ring.
    float corrected[3];
    bool hasSafeReturn = SafezoneMoriaGetLastOutside(
        entity,
        holdDistance,
        maximumSavedDistance,
        corrected
    );
    if (hasSafeReturn && !SafezoneMoriaCandidateIsClear(entity, corrected))
        hasSafeReturn = false;

    if (!hasSafeReturn)
    {
        if (!SafezoneMoriaFindOutsidePoint(entity, pos, normalX, normalY, holdDistance, corrected))
        {
            // Do not force an entity into map geometry when every candidate is
            // obstructed. A strong outward fallback lets the next frame retry.
            SafezonePushEntity(entity, 900.0, 0.0);
            return;
        }
    }

    float velocity[3] = {0.0, 0.0, 0.0};
    if (HasEntProp(entity, Prop_Data, "m_vecVelocity"))
        GetEntPropVector(entity, Prop_Data, "m_vecVelocity", velocity);

    float tangentSpeed = (-normalY * velocity[0]) + (normalX * velocity[1]);
    if (tangentSpeed > 180.0)
        tangentSpeed = 180.0;
    else if (tangentSpeed < -180.0)
        tangentSpeed = -180.0;

    velocity[0] = (-normalY * tangentSpeed) + (normalX * 42.0);
    velocity[1] = (normalX * tangentSpeed) + (normalY * 42.0);
    TeleportEntity(entity, corrected, NULL_VECTOR, velocity);
    SafezoneMoriaRememberOutside(entity, corrected);
    g_iSafezoneMoriaHardReturns++;
}

void SafezonePullEntity(int entity, float power)
{
    float pos[3];
    if (!SafezoneGetEntityOrigin(entity, pos))
        return;
    float velocity[3];
    MakeVectorFromPoints(pos, g_vSafeZoneCenter, velocity);
    if (GetVectorLength(velocity) < 1.0)
        return;
    NormalizeVector(velocity, velocity);
    ScaleVector(velocity, power);
    velocity[2] = 40.0;
    TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
}

void ApplySafezoneSlow(int target)
{
    if (target >= 1 && target <= MaxClients)
    {
        if (!IsClientInGame(target) || !IsPlayerAlive(target))
            return;
        if (!g_bSafezoneSlowed[target])
        {
            g_fSafezonePreviousSpeed[target] = GetEntPropFloat(target, Prop_Send, "m_flLaggedMovementValue");
            SetEntPropFloat(target, Prop_Send, "m_flLaggedMovementValue", 0.45);
            g_bSafezoneSlowed[target] = true;
        }
        return;
    }

    if (target > MaxClients && IsValidEntity(target))
    {
        float velocity[3];
        GetEntPropVector(target, Prop_Data, "m_vecVelocity", velocity);
        ScaleVector(velocity, 0.55);
        TeleportEntity(target, NULL_VECTOR, NULL_VECTOR, velocity);
    }
}

void ApplySafezoneFreeze(int target)
{
    if (target >= 1 && target <= MaxClients)
    {
        if (!IsClientInGame(target) || !IsPlayerAlive(target) || g_bSafezoneFrozen[target])
            return;
        g_iSafezonePreviousMoveType[target] = view_as<int>(GetEntityMoveType(target));
        SetEntityMoveType(target, MOVETYPE_NONE);
        g_bSafezoneFrozen[target] = true;
        CreateTimer(1.0, Timer_UnfreezeSafezoneTarget, GetClientUserId(target), TIMER_FLAG_NO_MAPCHANGE);
        return;
    }

    if (target > MaxClients && IsValidEntity(target))
    {
        float velocity[3] = {0.0, 0.0, 0.0};
        TeleportEntity(target, NULL_VECTOR, NULL_VECTOR, velocity);
    }
}

public Action Timer_UnfreezeSafezoneTarget(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (client > 0 && IsClientInGame(client) && g_bSafezoneFrozen[client])
    {
        SetEntityMoveType(client, view_as<MoveType>(g_iSafezonePreviousMoveType[client]));
        g_bSafezoneFrozen[client] = false;
    }
    return Plugin_Stop;
}

void ApplySafezoneStagger(int target)
{
    SafezonePushEntity(target, 550.0, 220.0);
}

void ApplySafezoneVomit(int target)
{
    if (target < 1 || target > MaxClients || !IsClientInGame(target) || !IsPlayerAlive(target))
        return;
    float now = GetGameTime();
    if (now < g_fSafezoneEffectCooldown[target])
        return;
    g_fSafezoneEffectCooldown[target] = now + 3.0;
    ServerCommand("sm_vomit #%d", GetClientUserId(target));
}

void ApplySafezoneBuffs(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;
    int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (weapon > MaxClients && IsValidEntity(weapon) && HasEntProp(weapon, Prop_Send, "m_iClip1"))
    {
        int clip = GetEntProp(weapon, Prop_Send, "m_iClip1");
        if (clip >= 0 && clip < 100)
            SetEntProp(weapon, Prop_Send, "m_iClip1", 100);
    }
}

void SafezoneReleasePinnedSurvivor(int victim)
{
    if (victim < 1 || victim > MaxClients || !IsClientInGame(victim))
        return;

    static const char props[][] =
    {
        "m_tongueOwner",
        "m_pounceAttacker",
        "m_jockeyAttacker",
        "m_pummelAttacker",
        "m_carryAttacker"
    };

    for (int p = 0; p < sizeof(props); p++)
    {
        if (!HasEntProp(victim, Prop_Send, props[p]))
            continue;
        int attacker = GetEntPropEnt(victim, Prop_Send, props[p]);
        if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker))
            continue;
        int zclass = GetEntProp(attacker, Prop_Send, "m_zombieClass");
        if (zclass == 1)
            L4D_Smoker_ReleaseVictim(victim, attacker);
        else if (zclass == 3)
            L4D_Hunter_ReleaseVictim(victim, attacker);
        else if (zclass == 5)
            L4D2_Jockey_EndRide(victim, attacker);
        else if (zclass == 6)
        {
            if (StrEqual(props[p], "m_pummelAttacker"))
                L4D2_Charger_EndPummel(victim, attacker);
            else
                L4D2_Charger_EndCarry(victim, attacker);
        }
    }
}

bool SafezoneLegacyBarrierTarget(int entity)
{
    if (entity >= 1 && entity <= MaxClients)
    {
        int zclass = GetEntProp(entity, Prop_Send, "m_zombieClass");
        return zclass == 1 || zclass == 2 || zclass == 4 || zclass == 6;
    }
    return SafezoneIsBoss(entity);
}

void SafezoneGetThreatLabel(int entity, char[] output, int maxlen)
{
    if (entity > MaxClients && IsValidEntity(entity))
    {
        char classname[32];
        GetEntityClassname(entity, classname, sizeof(classname));
        if (StrEqual(classname, "witch"))
            strcopy(output, maxlen, "Witch");
        else
            strcopy(output, maxlen, "Common");
        return;
    }

    if (entity < 1 || entity > MaxClients || !IsClientInGame(entity))
    {
        strcopy(output, maxlen, "Threat");
        return;
    }

    switch (GetEntProp(entity, Prop_Send, "m_zombieClass"))
    {
        case 1: strcopy(output, maxlen, "Smoker");
        case 2: strcopy(output, maxlen, "Boomer");
        case 3: strcopy(output, maxlen, "Hunter");
        case 4: strcopy(output, maxlen, "Spitter");
        case 5: strcopy(output, maxlen, "Jockey");
        case 6: strcopy(output, maxlen, "Charger");
        case 8: strcopy(output, maxlen, "Tank");
        default: strcopy(output, maxlen, "Special Infected");
    }
}

void SafezoneGetBoundaryDirection(const float position[3], char[] output, int maxlen)
{
    float x = position[0] - g_vSafeZoneCenter[0];
    float y = position[1] - g_vSafeZoneCenter[1];
    float absX = FloatAbs(x);
    float absY = FloatAbs(y);

    if (absX > absY * 2.0)
        strcopy(output, maxlen, x >= 0.0 ? "Timur" : "Barat");
    else if (absY > absX * 2.0)
        strcopy(output, maxlen, y >= 0.0 ? "Utara" : "Selatan");
    else if (x >= 0.0 && y >= 0.0)
        strcopy(output, maxlen, "Timur Laut");
    else if (x < 0.0 && y >= 0.0)
        strcopy(output, maxlen, "Barat Laut");
    else if (x >= 0.0 && y < 0.0)
        strcopy(output, maxlen, "Tenggara");
    else
        strcopy(output, maxlen, "Barat Daya");
}

void SafezoneTryBoundaryAlarm(int entity, const float position[3], bool inside)
{
    if (
        inside ||
        !SafezoneEffectEnabled(SZFX_BOUNDARY_ALARM) ||
        GetGameTime() < g_fSafezoneNextBoundaryAlarm ||
        !SafezoneIsPointInside(position, 1.35)
    )
        return;

    g_fSafezoneNextBoundaryAlarm = GetGameTime() + SAFEZONE_ALARM_COOLDOWN;

    char threat[32], direction[24];
    SafezoneGetThreatLabel(entity, threat, sizeof(threat));
    SafezoneGetBoundaryDirection(position, direction, sizeof(direction));
    int distance = RoundToNearest(SafezoneHorizontalDistance(position) - g_fSafezoneRadius);
    if (distance < 0)
        distance = 0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (
            !IsClientInGame(client) || IsFakeClient(client) ||
            GetClientTeam(client) != 2 || !IsPlayerAlive(client) ||
            !SafezoneIsEntityInside(client)
        )
            continue;

        if (g_bSafezoneChat)
            CPrintToChat(client, "{green}[Boundary]{default} %s menghampiri dari {blue}%s{default} (%d unit).", threat, direction, distance);
        if (g_bSafezoneSound)
            EmitSoundToClient(client, SOUND_SAFEZONE_ALARM);
    }
}

void SafezoneBanishThreat(int entity, const float position[3])
{
    float deltaX = position[0] - g_vSafeZoneCenter[0];
    float deltaY = position[1] - g_vSafeZoneCenter[1];
    float distance = SquareRoot((deltaX * deltaX) + (deltaY * deltaY));
    float normalX;
    float normalY;

    if (distance < 0.1)
    {
        float radians = float((entity * 47) % 360) * (PI / 180.0);
        normalX = Cosine(radians);
        normalY = Sine(radians);
    }
    else
    {
        normalX = deltaX / distance;
        normalY = deltaY / distance;
    }

    float outside[3];
    float holdDistance = g_fSafezoneRadius + SafezoneMoriaGetHullPadding(entity) + 12.0;
    if (SafezoneMoriaFindOutsidePoint(entity, position, normalX, normalY, holdDistance, outside))
    {
        float velocity[3];
        velocity[0] = normalX * 180.0;
        velocity[1] = normalY * 180.0;
        velocity[2] = 40.0;
        TeleportEntity(entity, outside, NULL_VECTOR, velocity);
    }
    else
    {
        // Placement guard: never teleport into a blocked candidate.
        SafezonePushEntity(entity, 900.0, 80.0);
    }
}

void SafezoneCoreReleaseAttackerVictim(int attacker)
{
    if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker))
        return;

    int victim = 0;
    int zombieClass = GetEntProp(attacker, Prop_Send, "m_zombieClass");
    switch (zombieClass)
    {
        case 1:
        {
            if (HasEntProp(attacker, Prop_Send, "m_tongueVictim"))
                victim = GetEntPropEnt(attacker, Prop_Send, "m_tongueVictim");
            if (victim > 0) L4D_Smoker_ReleaseVictim(victim, attacker);
        }
        case 3:
        {
            if (HasEntProp(attacker, Prop_Send, "m_pounceVictim"))
                victim = GetEntPropEnt(attacker, Prop_Send, "m_pounceVictim");
            if (victim > 0) L4D_Hunter_ReleaseVictim(victim, attacker);
        }
        case 5:
        {
            if (HasEntProp(attacker, Prop_Send, "m_jockeyVictim"))
                victim = GetEntPropEnt(attacker, Prop_Send, "m_jockeyVictim");
            if (victim > 0) L4D2_Jockey_EndRide(victim, attacker);
        }
        case 6:
        {
            if (HasEntProp(attacker, Prop_Send, "m_pummelVictim"))
                victim = GetEntPropEnt(attacker, Prop_Send, "m_pummelVictim");
            if (victim > 0)
                L4D2_Charger_EndPummel(victim, attacker);
            else if (HasEntProp(attacker, Prop_Send, "m_carryVictim"))
            {
                victim = GetEntPropEnt(attacker, Prop_Send, "m_carryVictim");
                if (victim > 0) L4D2_Charger_EndCarry(victim, attacker);
            }
        }
    }
}

void SafezoneCoreContainThreat(int entity, const float position[3], bool inside)
{
    if (entity <= 0 || entity >= SAFEZONE_ENTITY_LIMIT)
        return;

    if (inside)
    {
        g_bSafezoneCoreContained[entity] = true;
        SafezoneCopyPosition(position, g_vSafezoneCoreLastInside[entity]);

        if (SafezoneHorizontalDistance(position) >= g_fSafezoneRadius * 0.82)
            SafezonePullEntity(entity, 360.0);
        return;
    }

    if (!g_bSafezoneCoreContained[entity])
        return;

    if (!SafezoneIsPointInside(position, 1.40))
    {
        // Entity was moved far away, changed level state, or reused.
        g_bSafezoneCoreContained[entity] = false;
        return;
    }

    float velocity[3];
    MakeVectorFromPoints(position, g_vSafeZoneCenter, velocity);
    if (GetVectorLength(velocity) > 0.1)
    {
        NormalizeVector(velocity, velocity);
        ScaleVector(velocity, 260.0);
        velocity[2] = 40.0;
    }
    TeleportEntity(entity, g_vSafezoneCoreLastInside[entity], NULL_VECTOR, velocity);
}

void SafezoneCoreBoundaryMine(int entity, bool inside)
{
    if (entity <= 0 || entity >= SAFEZONE_ENTITY_LIMIT)
        return;

    bool entered = inside && !g_bSafezoneCoreWasInside[entity];
    g_bSafezoneCoreWasInside[entity] = inside;
    if (!entered || GetGameTime() < g_fSafezoneCoreBoundaryReady[entity])
        return;

    g_fSafezoneCoreBoundaryReady[entity] = GetGameTime() + 2.0;
    SDKHooks_TakeDamage(entity, 0, 0, SafezoneIsBoss(entity) ? 45.0 : 70.0, DMG_BLAST);
    SafezonePushEntity(entity, 760.0, 220.0);
}

void SafezoneCoreMarkThreat(int entity, bool inside)
{
    if (entity <= 0 || entity >= SAFEZONE_ENTITY_LIMIT)
        return;

    float now = GetGameTime();
    if (inside && g_fSafezoneCoreMarkedAt[entity] <= 0.0)
        g_fSafezoneCoreMarkedAt[entity] = now + 3.0;

    if (g_fSafezoneCoreMarkedAt[entity] > 0.0 && now >= g_fSafezoneCoreMarkedAt[entity])
    {
        g_fSafezoneCoreMarkedAt[entity] = 0.0;
        SDKHooks_TakeDamage(entity, 0, 0, SafezoneIsBoss(entity) ? 90.0 : 75.0, DMG_ENERGYBEAM);
    }
}

void SafezoneCoreDirectionalWind(int entity)
{
    float radians = g_fSafezoneCoreWindYaw * (PI / 180.0);
    float velocity[3];
    velocity[0] = Cosine(radians) * 650.0;
    velocity[1] = Sine(radians) * 650.0;
    velocity[2] = 120.0;
    TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
}

void SafezoneProcessThreat(int entity)
{
    if (entity <= MaxClients && (!IsClientInGame(entity) || !IsPlayerAlive(entity)))
    {
        if (entity >= 1 && IsClientInGame(entity) && g_bSafezoneSlowed[entity])
            SafezoneRestoreSlowClient(entity);
        return;
    }
    if (!SafezoneTargetAllowed(entity))
    {
        if (entity >= 1 && entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreSlowClient(entity);
        return;
    }

    if (!SafezoneProtectionPhaseActive())
    {
        if (entity >= 1 && entity <= MaxClients)
            SafezoneRestoreClient(entity);
        return;
    }

    float pos[3];
    if (!SafezoneGetEntityOrigin(entity, pos))
        return;

    bool inside = SafezoneIsPointInside(pos);
    SafezoneTryBoundaryAlarm(entity, pos, inside);

    if (SafezoneSpecialProcessThreat(entity, pos, inside))
        return;

    if (g_iSafezoneMode == 28)
        SafezoneCoreContainThreat(entity, pos, inside);
    if (g_iSafezoneMode == 30)
        SafezoneCoreBoundaryMine(entity, inside);
    if (g_iSafezoneMode == 31)
        SafezoneCoreMarkThreat(entity, inside);

    if (SafezoneEffectEnabled(SZFX_REVERSE))
    {
        if (!inside && SafezoneIsPointInside(pos, 1.65))
            SafezonePullEntity(entity, 420.0);
        if (entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreClient(entity);
        return;
    }

    if (SafezoneIsMoriaActive())
    {
        SafezoneHoldMoriaThreatAtBoundary(entity, pos);
        if (entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreSlowClient(entity);
        return;
    }

    if (!inside || g_bSafezoneCollapsed)
    {
        if (entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreClient(entity);
        return;
    }

    if (g_iSafezoneMode == 16)
    {
        SafezoneBanishThreat(entity, pos);
        return;
    }

    if (
        g_iSafezoneMode == 17 &&
        entity >= 1 && entity <= MaxClients &&
        SafezoneMoriaIsGhost(entity)
    )
    {
        SafezoneBanishThreat(entity, pos);
        return;
    }

    if (g_iSafezoneMode == 18 && entity >= 1 && entity <= MaxClients)
        SafezoneCoreReleaseAttackerVictim(entity);

    bool boss = SafezoneIsBoss(entity);
    bool common = SafezoneIsCommon(entity);
    bool doPush = g_iSafezoneMode == 2 || g_iSafezoneMode == 4;
    bool doSlow = SafezoneEffectEnabled(SZFX_SLOW) || g_iSafezoneMode == 29 || (g_iSafezoneMode == 20 && boss);
    bool doElectric = SafezoneEffectEnabled(SZFX_ELECTRIC);

    if (g_iSafezoneMode == 7 && SafezoneLegacyBarrierTarget(entity))
        doPush = true;
    bool gravityRepulse = SafezoneEffectEnabled(SZFX_GRAVITY_REPULSE);
    bool oneWayBoundary = SafezoneEffectEnabled(SZFX_ONE_WAY) &&
        SafezoneHorizontalDistance(pos) >= g_fSafezoneRadius * 0.78;
    if (gravityRepulse || oneWayBoundary)
        doPush = true;
    if ((boss && SafezoneEffectEnabled(SZFX_BOSS_REFUGE)) || (common && SafezoneEffectEnabled(SZFX_COMMON_REFUGE)))
        doPush = true;

    if (SafezoneEffectEnabled(SZFX_ADAPTIVE))
    {
        if (g_iSafezoneAdaptiveStage == 1)
            doSlow = true;
        else if (g_iSafezoneAdaptiveStage == 2)
            doElectric = true;
        else if (g_iSafezoneAdaptiveStage >= 3)
            doPush = true;
    }

    if (SafezoneEffectEnabled(SZFX_DUAL_RING))
    {
        if (SafezoneHorizontalDistance(pos) <= g_fSafezoneRadius * 0.55)
            doPush = true;
        else
            doSlow = true;
    }

    if (g_iSafezoneMode == 3)
    {
        if (entity <= MaxClients)
            ForcePlayerSuicide(entity);
        else
            AcceptEntityInput(entity, "Kill");
        return;
    }

    if (g_iSafezoneMode == 19 && common)
    {
        AcceptEntityInput(entity, "Kill");
        return;
    }

    float now = GetGameTime();
    bool effectReady = entity >= SAFEZONE_ENTITY_LIMIT || now >= g_fSafezoneEntityNextTick[entity];
    if (effectReady && entity < SAFEZONE_ENTITY_LIMIT)
        g_fSafezoneEntityNextTick[entity] = now + 0.50;

    if (g_iSafezoneMode == 1 && effectReady)
    {
        IgniteEntity(entity, 2.0);
        SDKHooks_TakeDamage(entity, 0, 0, 12.0, DMG_BURN);
    }
    if (g_iSafezoneMode == 11 && effectReady)
        SDKHooks_TakeDamage(entity, 0, 0, boss ? 18.0 : 12.0, DMG_GENERIC);
    if (g_iSafezoneMode == 12 && effectReady)
        SDKHooks_TakeDamage(entity, 0, 0, boss ? 14.0 : 10.0, DMG_ACID);
    if (g_iSafezoneMode == 13 && effectReady)
    {
        SDKHooks_TakeDamage(entity, 0, 0, boss ? 12.0 : 16.0, DMG_SHOCK);
        if (!boss)
            SafezonePushEntity(entity, 220.0, 80.0);
    }
    if (g_iSafezoneMode == 15 && effectReady)
        SafezonePullEntity(entity, boss ? 260.0 : 420.0);
    if (g_iSafezoneMode == 20 && boss && effectReady)
    {
        int maximum = 0;
        if (HasEntProp(entity, Prop_Data, "m_iMaxHealth"))
            maximum = GetEntProp(entity, Prop_Data, "m_iMaxHealth");
        if (maximum <= 0 && entity <= MaxClients)
            maximum = GetClientHealth(entity);
        float bossDamage = maximum > 0 ? float(maximum) * 0.01 : 60.0;
        if (bossDamage < 45.0) bossDamage = 45.0;
        if (bossDamage > 250.0) bossDamage = 250.0;
        SDKHooks_TakeDamage(entity, 0, 0, bossDamage, DMG_GENERIC);
    }
    if (g_iSafezoneMode == 33 && effectReady)
        SafezoneCoreDirectionalWind(entity);
    if (doElectric && effectReady)
        SDKHooks_TakeDamage(entity, 0, 0, 8.0, DMG_SHOCK);
    if (doSlow)
        ApplySafezoneSlow(entity);
    else if (entity <= MaxClients && g_bSafezoneSlowed[entity])
        SafezoneRestoreSlowClient(entity);
    if (g_iSafezoneMode == 8)
        ApplySafezoneFreeze(entity);
    if (g_iSafezoneMode == 9 && effectReady)
        ApplySafezoneStagger(entity);
    if (g_iSafezoneMode == 10)
        ApplySafezoneVomit(entity);
    if (doPush && effectReady)
    {
        float pushPower = 650.0;
        float liftPower = 160.0;
        if (gravityRepulse)
        {
            pushPower = 750.0;
            liftPower = 320.0;
        }
        else if (oneWayBoundary)
        {
            pushPower = 720.0;
            liftPower = 100.0;
        }
        SafezonePushEntity(entity, pushPower, liftPower);
    }
}

void SafezoneScanNpcClass(const char[] classname)
{
    int ent = -1;
    while ((ent = FindEntityByClassname(ent, classname)) != -1)
    {
        if (!IsValidEntity(ent))
            continue;
        if (ent < SAFEZONE_ENTITY_LIMIT && !g_bSafezoneNpcDamageHooked[ent])
        {
            SDKHook(ent, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
            g_bSafezoneNpcDamageHooked[ent] = true;
        }
        SafezoneProcessThreat(ent);
    }
}

void SafezoneProcessProjectileClass(const char[] classname, bool acid)
{
    int ent = -1;
    while ((ent = FindEntityByClassname(ent, classname)) != -1)
    {
        if (!IsValidEntity(ent) || !SafezoneIsEntityInside(ent))
            continue;

        if (SafezoneEffectEnabled(SZFX_REFLECT_SHIELD) && !acid)
            SafezonePushEntity(ent, 900.0, 180.0);
        else
            AcceptEntityInput(ent, "Kill");
    }
}

void SafezoneProcessProjectiles()
{
    if (!g_bSafezoneTargetProjectile || g_bSafezoneCollapsed || !SafezoneProtectionPhaseActive())
        return;
    bool block = g_iSafezoneMode == 7 || SafezoneEffectEnabled(SZFX_PROJECTILE_SHIELD) || SafezoneEffectEnabled(SZFX_REFLECT_SHIELD);
    if (!block)
        return;
    SafezoneProcessProjectileClass("tank_rock", false);
    SafezoneProcessProjectileClass("insect_swarm", true);
}

void SafezoneUpdateAdaptiveStage()
{
    int threats = 0;
    bool boss = false;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || GetClientTeam(i) != 3 || !SafezoneIsEntityInside(i, 1.25))
            continue;
        threats++;
        if (SafezoneIsBoss(i))
            boss = true;
    }

    char classes[][] = {"infected", "witch"};
    for (int c = 0; c < sizeof(classes); c++)
    {
        int ent = -1;
        while ((ent = FindEntityByClassname(ent, classes[c])) != -1)
        {
            if (SafezoneIsEntityInside(ent, 1.25))
            {
                threats++;
                if (c == 1)
                    boss = true;
            }
        }
    }

    if (boss || threats >= 12)
        g_iSafezoneAdaptiveStage = 3;
    else if (threats >= 6)
        g_iSafezoneAdaptiveStage = 2;
    else
        g_iSafezoneAdaptiveStage = 1;
}

void SafezonePrintThreatScan()
{
    if (!g_bSafezoneChat || !SafezoneEffectEnabled(SZFX_THREAT_SCANNER))
        return;
    int common = 0, special = 0, boss = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || GetClientTeam(i) != 3 || !SafezoneIsEntityInside(i, 1.5))
            continue;
        if (SafezoneIsBoss(i)) boss++;
        else special++;
    }
    int ent = -1;
    while ((ent = FindEntityByClassname(ent, "infected")) != -1)
        if (SafezoneIsEntityInside(ent, 1.5)) common++;
    ent = -1;
    while ((ent = FindEntityByClassname(ent, "witch")) != -1)
        if (SafezoneIsEntityInside(ent, 1.5)) boss++;

    CPrintToChatAll("{green}[SafeZone Scan]{default} Common %d | SI %d | Boss %d", common, special, boss);
}

void SafezoneUpdateMobileCenter()
{
    if (g_iSafezoneFollowUserId == 0)
        return;

    int carrier = GetClientOfUserId(g_iSafezoneFollowUserId);
    bool invalidCarrier = carrier <= 0 || !IsClientInGame(carrier) || !IsPlayerAlive(carrier) || GetClientTeam(carrier) != 2;
    if (!invalidCarrier && (g_iSafezonePreset == 19 || g_iSafezonePreset == 40) && SafezoneSurvivorIsDown(carrier))
        invalidCarrier = true;

    if (invalidCarrier)
    {
        // Beacon Escort drops and waits for a manual claim. Caravan Handoff
        // instead transfers to the closest standing Survivor.
        if (g_iSafezonePreset == 40)
        {
            g_iSafezoneFollowUserId = 0;
            g_iSafezoneSpecialCarrierUserId = 0;
            return;
        }

        carrier = 0;
        float bestDistance = 999999.0;
        for (int i = 1; i <= MaxClients; i++)
        {
            if (SafezoneSpecialValidSurvivor(i) && (g_iSafezonePreset != 19 || !SafezoneSurvivorIsDown(i)))
            {
                if (g_iSafezonePreset != 19)
                {
                    carrier = i;
                    break;
                }

                float position[3];
                GetClientAbsOrigin(i, position);
                float distance = SafezoneHorizontalDistance(position);
                if (distance < bestDistance)
                {
                    bestDistance = distance;
                    carrier = i;
                }
            }
        }

        if (carrier > 0)
        {
            g_iSafezoneFollowUserId = GetClientUserId(carrier);
            if (g_iSafezonePreset == 19)
            {
                g_iSafezoneSpecialCarrierUserId = g_iSafezoneFollowUserId;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Caravan]{default} Beacon diserah kepada %N.", carrier);
            }
        }
    }

    if (carrier > 0)
    {
        GetClientAbsOrigin(carrier, g_vSafeZoneCenter);
        g_vSafeZoneCenter[2] += 5.0;
    }
}

void SafezoneRescueSurvivors()
{
    if (!SafezoneEffectEnabled(SZFX_RESCUE_BEACON) || g_bSafezoneCollapsed)
        return;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || GetClientTeam(i) != 2 || !SafezoneIsEntityInside(i, 2.0))
            continue;

        bool incapacitated = HasEntProp(i, Prop_Send, "m_isIncapacitated") && GetEntProp(i, Prop_Send, "m_isIncapacitated") != 0;
        bool hanging = HasEntProp(i, Prop_Send, "m_isHangingFromLedge") && GetEntProp(i, Prop_Send, "m_isHangingFromLedge") != 0;
        if (!incapacitated && !hanging)
            continue;

        if (hanging)
            SetEntProp(i, Prop_Send, "m_isHangingFromLedge", 0);
        if (incapacitated)
            SetEntProp(i, Prop_Send, "m_isIncapacitated", 0);

        float rescue[3];
        rescue[0] = g_vSafeZoneCenter[0];
        rescue[1] = g_vSafeZoneCenter[1];
        rescue[2] = g_vSafeZoneCenter[2] + 12.0;
        TeleportEntity(i, rescue, NULL_VECTOR, NULL_VECTOR);
        SetEntityHealth(i, 30);
    }
}

void SafezoneUpdateFallRescue(int client)
{
    if (!SafezoneEffectEnabled(SZFX_FALL_RESCUE) || g_bSafezoneCollapsed)
        return;
    if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 2)
        return;

    float pos[3];
    GetClientAbsOrigin(client, pos);
    if (SafezoneIsPointInside(pos) && (GetEntityFlags(client) & FL_ONGROUND) != 0)
    {
        g_vSafezoneLastSafePos[client][0] = pos[0];
        g_vSafezoneLastSafePos[client][1] = pos[1];
        g_vSafezoneLastSafePos[client][2] = pos[2];
        g_bSafezoneHasLastSafePos[client] = true;
        return;
    }

    if (
        pos[2] >= g_vSafeZoneCenter[2] - g_fSafezoneHeight - 300.0 ||
        SafezoneHorizontalDistance(pos) > g_fSafezoneRadius * 1.5
    )
        return;

    float rescue[3];
    if (g_bSafezoneHasLastSafePos[client])
    {
        rescue[0] = g_vSafezoneLastSafePos[client][0];
        rescue[1] = g_vSafezoneLastSafePos[client][1];
        rescue[2] = g_vSafezoneLastSafePos[client][2] + 8.0;
    }
    else
    {
        rescue[0] = g_vSafeZoneCenter[0];
        rescue[1] = g_vSafeZoneCenter[1];
        rescue[2] = g_vSafeZoneCenter[2] + 12.0;
    }
    float zero[3] = {0.0, 0.0, 0.0};
    TeleportEntity(client, rescue, NULL_VECTOR, zero);
}

void SafezoneStartExitSprint(int client)
{
    if (
        client < 1 || client > MaxClients ||
        !IsClientInGame(client) || !IsPlayerAlive(client) ||
        GetClientTeam(client) != 2 ||
        (HasEntProp(client, Prop_Send, "m_isIncapacitated") && GetEntProp(client, Prop_Send, "m_isIncapacitated") != 0) ||
        !HasEntProp(client, Prop_Send, "m_flLaggedMovementValue")
    )
        return;

    float now = GetGameTime();
    if (g_bSafezoneExitSprintActive[client])
    {
        g_fSafezoneExitSprintUntil[client] = now + SAFEZONE_EXIT_SPRINT_TIME;
        return;
    }

    float current = GetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue");
    if (current <= 0.0)
        current = 1.0;

    float boosted = current * 1.25;
    if (boosted > 1.60)
        boosted = 1.60;

    g_fSafezoneExitSprintPreviousSpeed[client] = current;
    g_fSafezoneExitSprintAppliedSpeed[client] = boosted;
    g_fSafezoneExitSprintUntil[client] = now + SAFEZONE_EXIT_SPRINT_TIME;
    g_bSafezoneExitSprintActive[client] = true;
    SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", boosted);
}

void SafezoneUpdateExitSprintTimers(float now)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!g_bSafezoneExitSprintActive[client])
            continue;
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || now >= g_fSafezoneExitSprintUntil[client])
            SafezoneRestoreExitSprintClient(client);
    }
}

void SafezoneUpdateSurvivorTransitions(int client, bool inside)
{
    bool wasInside = g_bSafezoneWasInside[client];

    if (inside && !wasInside)
    {
        if (!g_bSafezoneCollapsed && SafezoneEffectEnabled(SZFX_ENTRY_ARMOR))
            g_fSafezoneEntryArmorUntil[client] = GetGameTime() + SAFEZONE_ENTRY_ARMOR_TIME;
    }
    else if (!inside && wasInside)
    {
        if (!g_bSafezoneCollapsed && SafezoneEffectEnabled(SZFX_EXIT_SPRINT))
            SafezoneStartExitSprint(client);
        g_fSafezoneEntryArmorUntil[client] = 0.0;
    }

    g_bSafezoneWasInside[client] = inside;
}

void SafezoneCoreApplyStealth(int client)
{
    if (g_bSafezoneCoreNoTargetApplied[client])
        return;

    int flags = GetEntityFlags(client);
    g_bSafezoneCoreNoTargetWasSet[client] = (flags & FL_NOTARGET) != 0;
    SetEntityFlags(client, flags | FL_NOTARGET);
    g_bSafezoneCoreNoTargetApplied[client] = true;
}

void SafezoneCoreApplyTimeWarp(int client)
{
    if (g_bSafezoneCoreSpeedApplied[client] || !HasEntProp(client, Prop_Send, "m_flLaggedMovementValue"))
        return;

    float current = GetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue");
    if (current <= 0.0)
        current = 1.0;

    float boosted = current * 1.20;
    if (boosted > 1.50)
        boosted = 1.50;

    g_fSafezoneCorePreviousSpeed[client] = current;
    g_fSafezoneCoreAppliedSpeed[client] = boosted;
    g_bSafezoneCoreSpeedApplied[client] = true;
    SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", boosted);
}

void SafezoneCoreUpdateRevival(int client)
{
    if (!SafezoneSurvivorIsDown(client))
    {
        g_fSafezoneCoreReviveAt[client] = 0.0;
        return;
    }

    float now = GetGameTime();
    if (g_fSafezoneCoreReviveAt[client] <= 0.0)
    {
        g_fSafezoneCoreReviveAt[client] = now + 4.0;
        if (!IsFakeClient(client))
            PrintCenterText(client, "REVIVAL CORE: 4");
        return;
    }

    if (now < g_fSafezoneCoreReviveAt[client])
        return;

    g_fSafezoneCoreReviveAt[client] = 0.0;
    if (GetFeatureStatus(FeatureType_Native, "L4D_ReviveSurvivor") == FeatureStatus_Available)
        L4D_ReviveSurvivor(client);
    else
    {
        if (HasEntProp(client, Prop_Send, "m_isHangingFromLedge"))
            SetEntProp(client, Prop_Send, "m_isHangingFromLedge", 0);
        if (HasEntProp(client, Prop_Send, "m_isIncapacitated"))
            SetEntProp(client, Prop_Send, "m_isIncapacitated", 0);
        SetEntityHealth(client, 30);
    }
}

void SafezoneProcessSurvivor(int client)
{
    float pos[3];
    GetClientAbsOrigin(client, pos);
    bool inside = SafezoneIsPointInside(pos);
    SafezoneUpdateSurvivorTransitions(client, inside);
    SafezoneSpecialProcessSurvivor(client, inside);

    // Fall Rescue must continue tracking/rescuing after the survivor has left
    // the zone's vertical bounds, so process it before the inside-only checks.
    SafezoneUpdateFallRescue(client);

    if (!SafezoneProtectionPhaseActive())
    {
        SafezoneRestoreCoreClient(client);
        return;
    }

    if (SafezoneEffectEnabled(SZFX_REVERSE))
    {
        SafezoneRestoreCoreClient(client);
        if (inside)
            SafezonePushEntity(client, 420.0, 80.0);
        return;
    }

    if (!inside || g_bSafezoneCollapsed)
    {
        SafezoneRestoreCoreClient(client);
        return;
    }

    if (g_iSafezoneMode == 23 && !g_bSafezoneCoreArmorInitialized[client])
    {
        g_bSafezoneCoreArmorInitialized[client] = true;
        g_fSafezoneCoreArmor[client] = 100.0;
    }
    if (g_iSafezoneMode == 24)
    {
        ExtinguishEntity(client);
        if (HasEntProp(client, Prop_Send, "m_itTimer"))
            SetEntPropFloat(client, Prop_Send, "m_itTimer", -1.0);
        SafezoneReleasePinnedSurvivor(client);
    }
    if (g_iSafezoneMode == 25)
        SafezoneCoreUpdateRevival(client);
    if (g_iSafezoneMode == 27)
        SafezoneCoreApplyStealth(client);
    if (g_iSafezoneMode == 29)
        SafezoneCoreApplyTimeWarp(client);

    if (SafezoneEffectEnabled(SZFX_ANTI_PIN))
        SafezoneReleasePinnedSurvivor(client);
    if (g_iSafezoneMode == 6)
        ApplySafezoneBuffs(client);
}

int SafezoneResolveEventClient(int value)
{
    int client = GetClientOfUserId(value);
    if (client <= 0 && value >= 1 && value <= MaxClients && IsClientInGame(value))
        client = value;
    return client;
}

bool SafezoneSurvivorCanUseEffect(int client)
{
    return client >= 1 && client <= MaxClients &&
        IsClientInGame(client) && IsPlayerAlive(client) &&
        GetClientTeam(client) == 2 &&
        g_bSafeZoneActive && !g_bSafezoneCollapsed &&
        SafezoneProtectionPhaseActive() && SafezoneIsEntityInside(client);
}

public void Event_SafezoneQuickReload(Event event, const char[] name, bool dontBroadcast)
{
    int client = SafezoneResolveEventClient(event.GetInt("userid"));
    if (!SafezoneSurvivorCanUseEffect(client) || !SafezoneEffectEnabled(SZFX_QUICK_RELOAD))
        return;

    CreateTimer(0.05, Timer_SafezoneQuickReload, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
}

void SafezoneScaleFutureTime(int entity, PropType type, const char[] property, float now, float factor)
{
    if (entity <= 0 || !IsValidEntity(entity) || !HasEntProp(entity, type, property))
        return;

    float future = GetEntPropFloat(entity, type, property);
    if (future > now)
        SetEntPropFloat(entity, type, property, now + ((future - now) * factor));
}

public Action Timer_SafezoneQuickReload(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);
    if (!SafezoneSurvivorCanUseEffect(client) || !SafezoneEffectEnabled(SZFX_QUICK_RELOAD))
        return Plugin_Stop;

    float now = GetGameTime();
    SafezoneScaleFutureTime(client, Prop_Send, "m_flNextAttack", now, SAFEZONE_RELOAD_FACTOR);

    int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    if (weapon > MaxClients && IsValidEntity(weapon))
    {
        SafezoneScaleFutureTime(weapon, Prop_Send, "m_flNextPrimaryAttack", now, SAFEZONE_RELOAD_FACTOR);
        SafezoneScaleFutureTime(weapon, Prop_Send, "m_flTimeWeaponIdle", now, SAFEZONE_RELOAD_FACTOR);
    }
    return Plugin_Stop;
}

public void Event_SafezoneFastReviveBegin(Event event, const char[] name, bool dontBroadcast)
{
    int reviver = SafezoneResolveEventClient(event.GetInt("userid"));
    int target = SafezoneResolveEventClient(event.GetInt("subject"));
    if (
        !SafezoneSurvivorCanUseEffect(reviver) ||
        target <= 0 || !SafezoneSurvivorCanUseEffect(target) ||
        !SafezoneEffectEnabled(SZFX_FAST_REVIVE)
    )
        return;

    float duration = 5.0;
    ConVar reviveDuration = FindConVar("survivor_revive_duration");
    if (reviveDuration != null && reviveDuration.FloatValue > 0.0)
        duration = reviveDuration.FloatValue;
    duration *= SAFEZONE_FAST_ACTION_FACTOR;
    if (duration < 1.0)
        duration = 1.0;

    if (HasEntProp(reviver, Prop_Send, "m_flProgressBarDuration"))
        SetEntPropFloat(reviver, Prop_Send, "m_flProgressBarDuration", duration);
    if (HasEntProp(reviver, Prop_Send, "m_flProgressBarStartTime"))
        SetEntPropFloat(reviver, Prop_Send, "m_flProgressBarStartTime", GetGameTime());

    int serial = ++g_iSafezoneReviveSerial[reviver];
    DataPack pack;
    CreateDataTimer(duration, Timer_SafezoneCompleteFastRevive, pack, TIMER_FLAG_NO_MAPCHANGE);
    pack.WriteCell(GetClientUserId(reviver));
    pack.WriteCell(GetClientUserId(target));
    pack.WriteCell(serial);
}

public void Event_SafezoneFastReviveEnd(Event event, const char[] name, bool dontBroadcast)
{
    int reviver = SafezoneResolveEventClient(event.GetInt("userid"));
    if (reviver >= 1 && reviver <= MaxClients)
        g_iSafezoneReviveSerial[reviver]++;
}

public Action Timer_SafezoneCompleteFastRevive(Handle timer, DataPack pack)
{
    pack.Reset();
    int reviver = GetClientOfUserId(pack.ReadCell());
    int target = GetClientOfUserId(pack.ReadCell());
    int serial = pack.ReadCell();

    if (
        !SafezoneSurvivorCanUseEffect(reviver) ||
        target <= 0 || !SafezoneSurvivorCanUseEffect(target) ||
        serial != g_iSafezoneReviveSerial[reviver] ||
        !SafezoneEffectEnabled(SZFX_FAST_REVIVE) ||
        !SafezoneSurvivorIsDown(target)
    )
        return Plugin_Stop;

    bool stillReviving = false;
    if (HasEntProp(reviver, Prop_Send, "m_reviveTarget"))
        stillReviving = GetEntPropEnt(reviver, Prop_Send, "m_reviveTarget") == target;
    if (!stillReviving && HasEntProp(target, Prop_Send, "m_reviveOwner"))
        stillReviving = GetEntPropEnt(target, Prop_Send, "m_reviveOwner") == reviver;
    if (!stillReviving)
        return Plugin_Stop;

    if (GetFeatureStatus(FeatureType_Native, "L4D_ReviveSurvivor") == FeatureStatus_Available)
        L4D_ReviveSurvivor(target);
    else
    {
        if (HasEntProp(target, Prop_Send, "m_isHangingFromLedge"))
            SetEntProp(target, Prop_Send, "m_isHangingFromLedge", 0);
        if (HasEntProp(target, Prop_Send, "m_isIncapacitated"))
            SetEntProp(target, Prop_Send, "m_isIncapacitated", 0);
        SetEntityHealth(target, 30);
    }

    g_iSafezoneReviveSerial[reviver]++;
    return Plugin_Stop;
}

void SafezoneRestoreFirstAidDuration()
{
    if (g_bSafezoneRestoreFirstAidDuration && g_hSafezoneFirstAidDuration != null)
        g_hSafezoneFirstAidDuration.FloatValue = g_fSafezoneSavedFirstAidDuration;
    g_bSafezoneRestoreFirstAidDuration = false;
    g_iSafezoneFirstAidOwnerUserId = 0;
}

public Action L4D2_BackpackItem_StartAction(int client, int entity, any type)
{
    SafezoneRestoreFirstAidDuration();

    if (!SafezoneSurvivorCanUseEffect(client) || !SafezoneEffectEnabled(SZFX_FAST_REVIVE))
        return Plugin_Continue;
    if (entity <= MaxClients || !IsValidEntity(entity))
        return Plugin_Continue;

    char classname[48];
    GetEntityClassname(entity, classname, sizeof(classname));
    if (StrContains(classname, "first_aid_kit", false) == -1)
        return Plugin_Continue;

    if (g_hSafezoneFirstAidDuration == null)
        g_hSafezoneFirstAidDuration = FindConVar("first_aid_kit_use_duration");
    if (g_hSafezoneFirstAidDuration == null)
        return Plugin_Continue;

    g_fSafezoneSavedFirstAidDuration = g_hSafezoneFirstAidDuration.FloatValue;
    float shortened = g_fSafezoneSavedFirstAidDuration * SAFEZONE_FAST_ACTION_FACTOR;
    if (shortened < 1.0)
        shortened = 1.0;

    g_hSafezoneFirstAidDuration.FloatValue = shortened;
    g_bSafezoneRestoreFirstAidDuration = true;
    g_iSafezoneFirstAidOwnerUserId = GetClientUserId(client);
    return Plugin_Continue;
}

public void L4D2_BackpackItem_StartAction_Post(int client, int entity, any type)
{
    if (
        g_bSafezoneRestoreFirstAidDuration &&
        g_iSafezoneFirstAidOwnerUserId == GetClientUserId(client)
    )
        SafezoneRestoreFirstAidDuration();
}

void SafezoneHealLinkedSurvivors(int actor, int subject, int amount)
{
    if (amount < 1)
        amount = 1;
    if (amount > 20)
        amount = 20;

    int helped = 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (
            client == subject || !IsClientInGame(client) || !IsPlayerAlive(client) ||
            GetClientTeam(client) != 2 || !SafezoneIsEntityInside(client) ||
            (HasEntProp(client, Prop_Send, "m_isIncapacitated") && GetEntProp(client, Prop_Send, "m_isIncapacitated") != 0)
        )
            continue;

        int health = GetClientHealth(client);
        int maximum = GetEntProp(client, Prop_Send, "m_iMaxHealth");
        if (health >= maximum)
            continue;

        health += amount;
        if (health > maximum)
            health = maximum;
        SetEntityHealth(client, health);
        helped++;
    }

    if (helped > 0 && actor > 0 && IsClientInGame(actor) && !IsFakeClient(actor) && g_bSafezoneChat)
        CPrintToChat(actor, "{green}[Healing Link]{default} %d teammate menerima %d HP.", helped, amount);
}

public void Event_SafezoneHealingLink(Event event, const char[] name, bool dontBroadcast)
{
    if (
        !g_bSafeZoneActive || g_bSafezoneCollapsed ||
        !SafezoneProtectionPhaseActive() || !SafezoneEffectEnabled(SZFX_HEALING_LINK)
    )
        return;

    int actor = SafezoneResolveEventClient(event.GetInt("userid"));
    int subject = SafezoneResolveEventClient(event.GetInt("subject"));
    if (subject <= 0)
        subject = actor;
    if (subject <= 0 || (!SafezoneIsEntityInside(subject) && (actor <= 0 || !SafezoneIsEntityInside(actor))))
        return;

    int amount = 10;
    if (StrEqual(name, "heal_success"))
    {
        int restored = event.GetInt("health_restored");
        amount = restored > 0 ? RoundToNearest(float(restored) * 0.25) : 12;
    }
    else if (actor >= 1 && actor <= MaxClients)
    {
        g_iSafezoneReviveSerial[actor]++;
    }

    SafezoneHealLinkedSurvivors(actor, subject, amount);
}

void SafezoneAddKillCharge(float amount)
{
    if (g_iSafezonePreset != 12 || !g_bSafeZoneActive || amount <= 0.0)
        return;

    g_fSafezoneKillCharge += amount;
    if (g_fSafezoneKillCharge < 100.0)
        return;

    g_fSafezoneKillCharge -= 100.0;
    g_fSafezoneKillChargeBoostUntil = GetGameTime() + SAFEZONE_KILL_CHARGE_BOOST_TIME;
    g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
    for (int client = 1; client <= MaxClients; client++)
        g_bSafezoneWasInside[client] = false;

    if (g_bSafezoneChat)
        CPrintToChatAll("{green}[Kill-Charge]{default} 100%% penuh: powered defense aktif selama 15 saat.");
    SafezoneActivationPulse();
}

bool SafezoneKillChargeValidAttacker(int attacker)
{
    return attacker >= 1 && attacker <= MaxClients && IsClientInGame(attacker) && GetClientTeam(attacker) == 2;
}

public void Event_SafezoneKillChargePlayer(Event event, const char[] name, bool dontBroadcast)
{
    int victim = SafezoneResolveEventClient(event.GetInt("userid"));
    int attacker = SafezoneResolveEventClient(event.GetInt("attacker"));
    if (
        victim <= 0 || attacker <= 0 ||
        !IsClientInGame(victim) || GetClientTeam(victim) != 3 ||
        !SafezoneKillChargeValidAttacker(attacker)
    )
        return;

    int zombieClass = GetEntProp(victim, Prop_Send, "m_zombieClass");
    SafezoneSpecialRecordKill(zombieClass == 8 ? 35.0 : 15.0);
    if (g_iSafezonePreset != 12 || !g_bSafeZoneActive)
        return;

    float position[3];
    GetClientAbsOrigin(victim, position);
    if (SafezoneIsPointInside(position))
        return;

    SafezoneAddKillCharge(zombieClass == 8 ? 35.0 : 15.0);
}

public void Event_SafezoneKillChargeCommon(Event event, const char[] name, bool dontBroadcast)
{
    int attacker = SafezoneResolveEventClient(event.GetInt("attacker"));
    int infected = event.GetInt("infected_id");
    if (!SafezoneKillChargeValidAttacker(attacker))
        return;

    SafezoneSpecialRecordKill(2.0);
    if (g_iSafezonePreset != 12 || !g_bSafeZoneActive)
        return;

    float position[3];
    bool hasVictimPosition = infected > MaxClients && IsValidEntity(infected) && SafezoneGetEntityOrigin(infected, position);

    // Some servers remove the common entity before infected_death Post runs.
    // Use the attacker's position as a conservative fallback instead of losing
    // every common kill on those builds.
    if (!hasVictimPosition)
        GetClientAbsOrigin(attacker, position);

    if (SafezoneIsPointInside(position))
        return;
    SafezoneAddKillCharge(2.0);
}

public void Event_SafezoneKillChargeWitch(Event event, const char[] name, bool dontBroadcast)
{
    int attacker = SafezoneResolveEventClient(event.GetInt("userid"));
    int witch = event.GetInt("witchid");
    if (!SafezoneKillChargeValidAttacker(attacker))
        return;

    SafezoneSpecialRecordKill(25.0);
    if (g_iSafezonePreset != 12 || !g_bSafeZoneActive)
        return;

    if (witch > MaxClients && IsValidEntity(witch))
    {
        float position[3];
        if (SafezoneGetEntityOrigin(witch, position) && SafezoneIsPointInside(position))
            return;
    }
    SafezoneAddKillCharge(25.0);
}

void SafezoneUpdateMoriaCountdown(float now)
{
    if (!SafezoneIsMoriaActive() || g_fSafezoneExpiresAt <= 0.0)
        return;

    int seconds = RoundToCeil(g_fSafezoneExpiresAt - now);
    if (seconds > 10 || seconds <= 0 || seconds == g_iSafezoneMoriaLastCountdown)
        return;

    g_iSafezoneMoriaLastCountdown = seconds;
    if (seconds != 10 && seconds != 5 && seconds != 3 && seconds != 2 && seconds != 1)
        return;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && !IsFakeClient(client) && GetClientTeam(client) == 2)
            PrintCenterText(client, "MORIA PROTECTION: %d", seconds);
    }

    if (g_bSafezoneChat && (seconds == 10 || seconds == 5))
        CPrintToChatAll("{green}[Moria]{default} Protection Ring tamat dalam {blue}%d saat{default}.", seconds);
}

public void OnGameFrame()
{
    if (!SafezoneIsMoriaActive() || g_bSafezoneCollapsed)
        return;

    float now = GetGameTime();
    if (now < g_fSafezoneMoriaNextFrame)
        return;
    g_fSafezoneMoriaNextFrame = now + SAFEZONE_MORIA_TICK;

    // A normal SourceMod repeating timer is not precise enough to impersonate
    // a solid BSP wall against charging or pouncing infected. This lightweight
    // 25 Hz pass only runs while the 37-second Moria preset is active.
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == 3)
            SafezoneProcessThreat(client);
    }

    SafezoneScanNpcClass("infected");
    SafezoneScanNpcClass("witch");
}

void SafezoneCoreExplodeTarget(int entity)
{
    if (!SafezoneTargetAllowed(entity) || !SafezoneIsEntityInside(entity))
        return;

    SDKHooks_TakeDamage(entity, 0, 0, SafezoneIsBoss(entity) ? 35.0 : 60.0, DMG_BLAST);
    SafezonePushEntity(entity, SafezoneIsBoss(entity) ? 430.0 : 760.0, 220.0);
}

void SafezoneCoreRunExplosivePulse()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == 3)
            SafezoneCoreExplodeTarget(client);
    }

    static const char classes[][] = {"infected", "witch"};
    for (int c = 0; c < sizeof(classes); c++)
    {
        int entity = -1;
        while ((entity = FindEntityByClassname(entity, classes[c])) != -1)
            SafezoneCoreExplodeTarget(entity);
    }

    SafezoneActivationPulse();
}

void SafezoneCoreRunChainLightning()
{
    int targets[8];
    int count = 0;

    for (int client = 1; client <= MaxClients && count < sizeof(targets); client++)
    {
        if (
            IsClientInGame(client) && IsPlayerAlive(client) &&
            GetClientTeam(client) == 3 && SafezoneTargetAllowed(client) &&
            SafezoneIsEntityInside(client)
        )
            targets[count++] = client;
    }

    static const char classes[][] = {"infected", "witch"};
    for (int c = 0; c < sizeof(classes) && count < sizeof(targets); c++)
    {
        int entity = -1;
        while (count < sizeof(targets) && (entity = FindEntityByClassname(entity, classes[c])) != -1)
        {
            if (SafezoneTargetAllowed(entity) && SafezoneIsEntityInside(entity))
                targets[count++] = entity;
        }
    }

    float previous[3];
    SafezoneCopyPosition(g_vSafeZoneCenter, previous);
    int color[4] = {90, 160, 255, 230};

    for (int i = 0; i < count; i++)
    {
        int entity = targets[i];
        float position[3];
        if (!SafezoneGetEntityOrigin(entity, position))
            continue;

        SDKHooks_TakeDamage(entity, 0, 0, SafezoneIsBoss(entity) ? 22.0 : 34.0, DMG_SHOCK);
        if (g_iBeamSprite > 0)
        {
            TE_SetupBeamPoints(previous, position, g_iBeamSprite, 0, 0, 0, 0.35, 3.0, 1.0, 0, 2.0, color, 0);
            TE_SendToAll();
        }
        SafezoneCopyPosition(position, previous);
    }
}

bool SafezoneCoreIsLooseSupply(int entity, const char[] classname)
{
    if (
        StrContains(classname, "weapon_", false) != 0 &&
        StrContains(classname, "upgrade_", false) != 0 &&
        !StrEqual(classname, "ammo_spawn", false)
    )
        return false;

    if (HasEntProp(entity, Prop_Send, "m_hOwnerEntity") && GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity") > 0)
        return false;

    return GetEntityMoveType(entity) == MOVETYPE_VPHYSICS;
}

void SafezoneCoreRunSupplyMagnet()
{
    int maxEntities = GetMaxEntities();
    char classname[64];

    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (!IsValidEntity(entity))
            continue;

        GetEntityClassname(entity, classname, sizeof(classname));
        if (!SafezoneCoreIsLooseSupply(entity, classname))
            continue;

        float position[3];
        if (!SafezoneGetEntityOrigin(entity, position) || !SafezoneIsPointInside(position, 1.50))
            continue;

        float velocity[3];
        MakeVectorFromPoints(position, g_vSafeZoneCenter, velocity);
        float distance = GetVectorLength(velocity);
        if (distance < 48.0)
            continue;

        NormalizeVector(velocity, velocity);
        ScaleVector(velocity, distance > 450.0 ? 450.0 : distance);
        velocity[2] += 70.0;
        TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
    }
}

public Action Timer_SafeZoneCheck(Handle timer)
{
    if (!g_bSafeZoneActive)
        return Plugin_Continue;

    float now = GetGameTime();
    SafezoneUpdateMoriaCountdown(now);
    if (g_fSafezoneExpiresAt > 0.0 && now >= g_fSafezoneExpiresAt)
    {
        SafezoneDeactivate(0, true, false);
        return Plugin_Continue;
    }

    SafezoneUpdateExitSprintTimers(now);
    SafezoneUpdateAdvancedPreset(now);
    if (!g_bSafeZoneActive)
        return Plugin_Continue;

    SafezoneUpdateMobileCenter();

    if (!g_bSafezoneCollapsed && SafezoneProtectionPhaseActive())
    {
        if (g_iSafezoneMode == 14 && now >= g_fSafezoneCoreNextPulse)
        {
            SafezoneCoreRunExplosivePulse();
            g_fSafezoneCoreNextPulse = now + 3.5;
        }
        else if (g_iSafezoneMode == 35 && now >= g_fSafezoneCoreNextPulse)
        {
            SafezoneCoreRunChainLightning();
            g_fSafezoneCoreNextPulse = now + 1.5;
        }

        if (g_iSafezoneMode == 32 && now >= g_fSafezoneCoreNextMagnet)
        {
            SafezoneCoreRunSupplyMagnet();
            // Entity scans are deliberately throttled: this core may run on
            // 16+ slot servers and must not walk the full entity table every
            // few frames when many world supplies are present.
            g_fSafezoneCoreNextMagnet = now + 0.75;
        }
    }

    if (SafezoneEffectEnabled(SZFX_ROTATING) && now >= g_fSafezoneNextRotation)
    {
        g_iSafezoneRotationIndex = (g_iSafezoneRotationIndex + 1) % 4;
        g_fSafezoneNextRotation = now + 8.0;
    }

    if (SafezoneEffectEnabled(SZFX_ADAPTIVE) && now >= g_fSafezoneNextAdaptiveCheck)
    {
        SafezoneUpdateAdaptiveStage();
        g_fSafezoneNextAdaptiveCheck = now + 1.0;
    }

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i))
            continue;

        if (GetClientTeam(i) == 2)
            SafezoneProcessSurvivor(i);
        else if (GetClientTeam(i) == 3)
            SafezoneProcessThreat(i);
    }

    if (now >= g_fSafezoneNextNpcScan)
    {
        SafezoneScanNpcClass("infected");
        SafezoneScanNpcClass("witch");
        g_fSafezoneNextNpcScan = now + (SafezoneIsMoriaActive() ? 0.10 : 0.25);
    }

    if (now >= g_fSafezoneNextProjectileScan)
    {
        SafezoneProcessProjectiles();
        g_fSafezoneNextProjectileScan = now + 0.10;
    }

    if (now >= g_fSafezoneNextRescueScan)
    {
        SafezoneRescueSurvivors();
        g_fSafezoneNextRescueScan = now + 1.0;
    }

    if (now >= g_fSafezoneNextScannerChat)
    {
        SafezonePrintThreatScan();
        g_fSafezoneNextScannerChat = now + 12.0;
    }

    return Plugin_Continue;
}

public Action Timer_HealPlayers(Handle timer)
{
    if (!g_bSafeZoneActive)
        return Plugin_Continue;

    float now = GetGameTime();
    if (g_bSafezoneAutoRegen && now - g_fSafezoneLastIntegrityHit >= 3.0 && g_fSafezoneIntegrity < g_fSafezoneIntegrityMax)
    {
        g_fSafezoneIntegrity += g_bSafezoneCollapsed ? 8.0 : 3.0;
        if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
            g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;

        if (g_bSafezoneCollapsed && g_fSafezoneIntegrity >= g_fSafezoneIntegrityMax * 0.25)
        {
            g_bSafezoneCollapsed = false;
            if (g_bSafezoneChat)
                CPrintToChatAll("{green}[SafeZone]{default} Auto Regen memulihkan pertahanan.");
        }
    }

    // Integrity can recover while Pulse Fortress or Overload Dome rests, but
    // survivor support and other live protection effects stay disabled.
    if (!SafezoneProtectionPhaseActive())
        return Plugin_Continue;

    if (g_bSafezoneCollapsed || SafezoneEffectEnabled(SZFX_REVERSE))
        return Plugin_Continue;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i) || GetClientTeam(i) != 2 || !SafezoneIsEntityInside(i))
            continue;

        int heal = 0;
        if (g_iSafezoneMode == 5)
            heal += 5;
        if (SafezoneEffectEnabled(SZFX_RECOVERY))
            heal += 3;

        if (heal > 0)
        {
            int health = GetClientHealth(i);
            int maxHealth = GetEntProp(i, Prop_Send, "m_iMaxHealth");
            if (health < maxHealth)
            {
                health += heal;
                if (health > maxHealth)
                    health = maxHealth;
                SetEntityHealth(i, health);
            }
        }

        if (g_iSafezoneMode == 24 || SafezoneEffectEnabled(SZFX_CLEANSE))
        {
            ExtinguishEntity(i);
            if (HasEntProp(i, Prop_Send, "m_itTimer"))
                SetEntPropFloat(i, Prop_Send, "m_itTimer", -1.0);
        }

        if (g_iSafezoneMode == 23 && g_bSafezoneCoreArmorInitialized[i])
        {
            g_fSafezoneCoreArmor[i] += 8.0;
            if (g_fSafezoneCoreArmor[i] > 100.0)
                g_fSafezoneCoreArmor[i] = 100.0;
        }

        if (SafezoneEffectEnabled(SZFX_SUPPLY) && now >= g_fSafezoneNextSupply[i])
        {
            ExecuteCheatCommand(i, "give", "ammo");
            g_fSafezoneNextSupply[i] = now + 10.0;
        }

        if (SafezoneEffectEnabled(SZFX_CHARGE))
        {
            g_fSafezoneCharge[i] += 10.0;
            if (g_fSafezoneCharge[i] > 100.0)
                g_fSafezoneCharge[i] = 100.0;
        }
    }
    return Plugin_Continue;
}

void SafezoneGetVisualColor(int color[4])
{
    color[0] = 80;
    color[1] = 210;
    color[2] = 255;
    color[3] = 220;

    if (g_bSafezoneCollapsed)
    {
        color[0] = 255; color[1] = 40; color[2] = 40; color[3] = 180;
    }
    else if (!SafezoneProtectionPhaseActive())
    {
        color[0] = 110; color[1] = 110; color[2] = 110; color[3] = 150;
    }
    else if (g_iSafezonePreset == 1)
    {
        color[0] = 80; color[1] = 255; color[2] = 255;
    }
    else if (g_iSafezonePreset == 3)
    {
        color[0] = 190; color[1] = 80; color[2] = 255;
    }
    else if (g_iSafezonePreset == 4)
    {
        color[0] = 70; color[1] = 150; color[2] = 255;
    }
    else if (g_iSafezonePreset == 5)
    {
        color[0] = 80; color[1] = 255; color[2] = 120;
    }
    else if (g_iSafezonePreset == 6 || g_iSafezoneMode == 1)
    {
        color[0] = 255; color[1] = 70; color[2] = 20;
    }
    else if (g_iSafezonePreset == 0 && g_iSafezoneMode == 12)
    {
        color[0] = 90; color[1] = 255; color[2] = 70;
    }
    else if (g_iSafezonePreset == 0 && (g_iSafezoneMode == 13 || g_iSafezoneMode == 35))
    {
        color[0] = 70; color[1] = 145; color[2] = 255;
    }
    else if (g_iSafezonePreset == 0 && (g_iSafezoneMode == 14 || g_iSafezoneMode == 30))
    {
        color[0] = 255; color[1] = 125; color[2] = 35;
    }
    else if (g_iSafezonePreset == 0 && (g_iSafezoneMode == 15 || g_iSafezoneMode == 28))
    {
        color[0] = 185; color[1] = 85; color[2] = 255;
    }
    else if (g_iSafezonePreset == 0 && g_iSafezoneMode >= 21 && g_iSafezoneMode <= 29)
    {
        color[0] = 70; color[1] = 255; color[2] = 170;
    }
    else if (g_iSafezonePreset == 12 && g_fSafezoneKillChargeBoostUntil > GetGameTime())
    {
        color[0] = 255; color[1] = 210; color[2] = 40;
    }
    else if (SafezoneEffectEnabled(SZFX_ELECTRIC))
    {
        color[0] = 90; color[1] = 140; color[2] = 255;
    }
}

void SafezoneDrawRingAt(const float center[3], float radius, const int color[4], float life, float width)
{
    if (radius < 32.0)
        radius = 32.0;
    TE_SetupBeamRingPoint(center, radius - 1.0, radius, g_iBeamSprite, 0, 0, 0, life, width, 0.0, color, 0, 0);
    TE_SendToAll();
}

public Action Timer_VisualEffects(Handle timer)
{
    if (!g_bSafeZoneActive || g_iSafezoneVisualStyle == 0)
        return Plugin_Continue;

    int color[4];
    SafezoneGetVisualColor(color);
    float width = g_iSafezoneVisualStyle == 3 ? 5.0 : 3.0;
    SafezoneDrawRingAt(g_vSafeZoneCenter, g_fSafezoneRadius, color, 1.1, width);

    if (SafezoneEffectEnabled(SZFX_DUAL_RING))
        SafezoneDrawRingAt(g_vSafeZoneCenter, g_fSafezoneRadius * 0.55, color, 1.1, 2.0);

    if (g_iSafezonePreset == 39 && g_bSafezoneSpecialSecondarySet)
        SafezoneDrawRingAt(g_vSafezoneSpecialSecondary, g_fSafezoneRadius, color, 1.1, width);

    if (g_iSafezonePreset == 45 && g_bSafezoneSpecialSecondarySet)
    {
        SafezoneDrawRingAt(g_vSafezoneSpecialSecondary, g_fSafezoneRadius, color, 1.1, width);
        TE_SetupBeamPoints(g_vSafeZoneCenter, g_vSafezoneSpecialSecondary, g_iBeamSprite, 0, 0, 0, 1.1, width, width, 0, 0.0, color, 0);
        TE_SendToAll();
    }

    if (g_iSafezoneVisualStyle == 2)
    {
        float upper[3];
        upper[0] = g_vSafeZoneCenter[0];
        upper[1] = g_vSafeZoneCenter[1];
        upper[2] = g_vSafeZoneCenter[2] + g_fSafezoneHeight * 0.50;
        SafezoneDrawRingAt(upper, g_fSafezoneRadius * 0.86, color, 1.1, 2.0);
        upper[2] = g_vSafeZoneCenter[2] + g_fSafezoneHeight;
        SafezoneDrawRingAt(upper, g_fSafezoneRadius * 0.35, color, 1.1, 2.0);
    }

    if (g_iSafezoneMode == 1 && !g_bSafezoneCollapsed)
    {
        for (int angle = 0; angle < 360; angle += 90)
        {
            float firePos[3];
            float radians = float(angle) * (PI / 180.0);
            firePos[0] = g_vSafeZoneCenter[0] + g_fSafezoneRadius * Cosine(radians);
            firePos[1] = g_vSafeZoneCenter[1] + g_fSafezoneRadius * Sine(radians);
            firePos[2] = g_vSafeZoneCenter[2];
            TE_SetupExplosion(firePos, g_iFireSprite, 1.0, 1, 0, 4, 4);
            TE_SendToAll();
        }
    }
    return Plugin_Continue;
}

// -----------------------------------------------------------------------------
// 08. WORLD EVENTS LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// 09. DISPLAY / RADAR / DAMAGE STATS LOGIC
// -----------------------------------------------------------------------------

// --- [ LOGIK ENJIN RADAR A ] ---
public Action Timer_RefreshRadar(Handle timer)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i) || !IsPlayerAlive(i))
            continue;

        if (GetClientMenu(i) != MenuSource_None)
            continue;

        if (g_bShowRadar[i] || g_bShowStats[i])
            KirinDisplay_ShowUnifiedPanel(i);
    }
    return Plugin_Continue;
}

bool KirinScanner_IsWithinRange(float distance, float maxRange)
{
    return maxRange < 0.0 || distance <= maxRange;
}

bool KirinScanner_GetEntityOrigin(int entity, float vecPos[3])
{
    if (HasEntProp(entity, Prop_Send, "m_vecOrigin"))
    {
        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", vecPos);
        return true;
    }
    if (HasEntProp(entity, Prop_Data, "m_vecAbsOrigin"))
    {
        GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", vecPos);
        return true;
    }
    return false;
}

void KirinScanner_CleanItemName(const char[] classname, char[] output, int maxlen)
{
    strcopy(output, maxlen, classname);
    ReplaceString(output, maxlen, "weapon_", "");
    ReplaceString(output, maxlen, "item_", "");
    ReplaceString(output, maxlen, "_spawn", "");
    ReplaceString(output, maxlen, "first_aid_kit", "Medkit");
    ReplaceString(output, maxlen, "vomitjar", "Bile Jar");
    ReplaceString(output, maxlen, "pipe_bomb", "Pipe Bomb");
    ReplaceString(output, maxlen, "pain_pills", "Pain Pills");
    CapitalizeFull(output);
}

float KirinScanner_GetClosestSI(int client, float maxRange)
{
    float cPos[3], sPos[3];
    float closest = -1.0;
    GetClientAbsOrigin(client, cPos);

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 3 || !IsPlayerAlive(i))
            continue;
        if (HasEntProp(i, Prop_Send, "m_isGhost") && GetEntProp(i, Prop_Send, "m_isGhost"))
            continue;

        GetClientAbsOrigin(i, sPos);
        float distance = GetVectorDistance(cPos, sPos);
        if (!KirinScanner_IsWithinRange(distance, maxRange))
            continue;
        if (closest < 0.0 || distance < closest)
            closest = distance;
    }
    return closest;
}

void KirinScanner_FindWorldTargets(
    int client,
    float maxRange,
    float &itemDist,
    char[] itemName,
    int itemNameLen,
    float &radioDist,
    char[] radioName,
    int radioNameLen,
    float &safeDist,
    char[] safeName,
    int safeNameLen,
    float &generatorDist,
    char[] generatorName,
    int generatorNameLen
)
{
    itemDist = -1.0;
    radioDist = -1.0;
    safeDist = -1.0;
    generatorDist = -1.0;
    itemName[0] = '\0';
    radioName[0] = '\0';
    safeName[0] = '\0';
    generatorName[0] = '\0';

    float cPos[3];
    GetClientAbsOrigin(client, cPos);

    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "*")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        char classname[64], targetName[64], lowerName[64];
        GetEntityClassname(entity, classname, sizeof(classname));
        targetName[0] = '\0';
        if (HasEntProp(entity, Prop_Data, "m_iName"))
            GetEntPropString(entity, Prop_Data, "m_iName", targetName, sizeof(targetName));
        strcopy(lowerName, sizeof(lowerName), targetName);
        StringToLowerCase(lowerName);

        bool itemCandidate = false;
        if (g_bKirinScannerItems[client] && StrContains(classname, "weapon_", false) == 0)
        {
            itemCandidate =
                StrContains(classname, "first_aid_kit", false) != -1 ||
                StrContains(classname, "defibrillator", false) != -1 ||
                StrContains(classname, "pain_pills", false) != -1 ||
                StrContains(classname, "adrenaline", false) != -1 ||
                StrContains(classname, "molotov", false) != -1 ||
                StrContains(classname, "pipe_bomb", false) != -1 ||
                StrContains(classname, "vomitjar", false) != -1;
        }

        bool radioCandidate = g_bKirinScannerRadio[client] &&
            (StrContains(lowerName, "radio", false) != -1 || StrContains(lowerName, "rescue", false) != -1);
        bool safeCandidate = g_bKirinScannerSaferoom[client] &&
            (StrContains(classname, "checkpoint", false) != -1 || StrContains(lowerName, "saferoom", false) != -1);
        bool generatorCandidate = g_bKirinScannerGenerator[client] && StrContains(lowerName, "generator", false) != -1;

        if (!itemCandidate && !radioCandidate && !safeCandidate && !generatorCandidate)
            continue;

        float ePos[3];
        if (!KirinScanner_GetEntityOrigin(entity, ePos))
            continue;

        float distance = GetVectorDistance(cPos, ePos);
        if (!KirinScanner_IsWithinRange(distance, maxRange))
            continue;

        if (itemCandidate && (itemDist < 0.0 || distance < itemDist))
        {
            itemDist = distance;
            KirinScanner_CleanItemName(classname, itemName, itemNameLen);
        }
        if (radioCandidate && (radioDist < 0.0 || distance < radioDist))
        {
            radioDist = distance;
            if (targetName[0] != '\0')
                strcopy(radioName, radioNameLen, targetName);
            else
                strcopy(radioName, radioNameLen, "Radio Rescue");
            CapitalizeFull(radioName);
        }
        if (safeCandidate && (safeDist < 0.0 || distance < safeDist))
        {
            safeDist = distance;
            strcopy(safeName, safeNameLen, "Saferoom Door");
        }
        if (generatorCandidate && (generatorDist < 0.0 || distance < generatorDist))
        {
            generatorDist = distance;
            if (targetName[0] != '\0')
                strcopy(generatorName, generatorNameLen, targetName);
            else
                strcopy(generatorName, generatorNameLen, "Generator");
            CapitalizeFull(generatorName);
        }
    }
}

void KirinDamage_FormatForClient(int client, int value, char[] buffer, int maxlength)
{
    if (g_bKirinDamageExact[client])
        Format(buffer, maxlength, "%d", value);
    else
        FormatDmg(value, buffer, maxlength);
}

void KirinScanner_Draw(int client, Panel panel)
{
    float maxRange = KirinScanner_GetRangeUnits(client);
    char line[128];

    if (g_bKirinScannerSI[client])
    {
        float siDist = KirinScanner_GetClosestSI(client, maxRange);
        if (siDist > 0.0)
        {
            float meters = siDist / 39.0;
            if (meters <= 5.0) Format(line, sizeof(line), "(!) BAHAYA SI: %.1fm", meters);
            else if (meters <= 15.0) Format(line, sizeof(line), "(*) AMARAN SI: %.1fm", meters);
            else Format(line, sizeof(line), "(+) SI: %.1fm", meters);
        }
        else
        {
            Format(line, sizeof(line), "SI: Tiada dalam range");
        }
        panel.DrawText(line);
    }

    float itemDist, radioDist, safeDist, generatorDist;
    char itemName[64], radioName[64], safeName[64], generatorName[64];
    KirinScanner_FindWorldTargets(
        client,
        maxRange,
        itemDist,
        itemName,
        sizeof(itemName),
        radioDist,
        radioName,
        sizeof(radioName),
        safeDist,
        safeName,
        sizeof(safeName),
        generatorDist,
        generatorName,
        sizeof(generatorName)
    );

    if (g_bKirinScannerItems[client] && itemDist > 0.0)
    {
        Format(line, sizeof(line), ">> %s: %.1fm", itemName, itemDist / 39.0);
        panel.DrawText(line);
    }
    if (g_bKirinScannerRadio[client] && radioDist > 0.0)
    {
        Format(line, sizeof(line), ">> %s: %.1fm", radioName, radioDist / 39.0);
        panel.DrawText(line);
    }
    if (g_bKirinScannerSaferoom[client] && safeDist > 0.0)
    {
        Format(line, sizeof(line), ">> %s: %.1fm", safeName, safeDist / 39.0);
        panel.DrawText(line);
    }
    if (g_bKirinScannerGenerator[client] && generatorDist > 0.0)
    {
        Format(line, sizeof(line), ">> %s: %.1fm", generatorName, generatorDist / 39.0);
        panel.DrawText(line);
    }
}

void KirinDamage_Draw(int client, Panel panel)
{
    char sMeS[24], sMeI[24], sSB[24], sSI[24], sTotal[24], line[128];
    int team = GetClientTeam(client);
    int totalDmg = g_iMeI[client] + g_iSBotToIBot[client];

    KirinDamage_FormatForClient(client, g_iMeS[client], sMeS, sizeof(sMeS));
    KirinDamage_FormatForClient(client, g_iMeI[client], sMeI, sizeof(sMeI));
    KirinDamage_FormatForClient(client, g_iSBotToIBot[client], sSB, sizeof(sSB));
    KirinDamage_FormatForClient(client, g_iIBotToSBot[client], sSI, sizeof(sSI));
    KirinDamage_FormatForClient(client, totalDmg, sTotal, sizeof(sTotal));

    if (team == 2)
    {
        if (g_bKirinDamageMine[client]) { Format(line, sizeof(line), "My Damage: %s", sMeI); panel.DrawText(line); }
        if (g_bKirinDamageBots[client]) { Format(line, sizeof(line), "Bot Damage: %s", sSB); panel.DrawText(line); }
        if (g_bKirinDamageTeam[client]) { Format(line, sizeof(line), "TOTAL TEAM: %s", sTotal); panel.DrawText(line); }
        if (g_bKirinDamageEnemy[client]) { Format(line, sizeof(line), "Enemy Damage: %s", sSI); panel.DrawText(line); }
    }
    else if (team == 3)
    {
        if (g_bKirinDamageMine[client]) { Format(line, sizeof(line), "Your Damage: %s", sMeS); panel.DrawText(line); }
        if (g_bKirinDamageBots[client]) { Format(line, sizeof(line), "Bot SI Dmg: %s", sSI); panel.DrawText(line); }
        if (g_bKirinDamageEnemy[client]) { Format(line, sizeof(line), "Bot Sur Dmg: %s", sSB); panel.DrawText(line); }
    }
}

void KirinDisplay_ShowUnifiedPanel(int client)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client) || IsFakeClient(client))
        return;
    if (GetClientMenu(client) != MenuSource_None)
        return;
    if (!g_bShowRadar[client] && !g_bShowStats[client])
        return;

    Panel panel = new Panel();

    if (g_bShowRadar[client] && g_bShowStats[client])
        panel.SetTitle("── [ KIRIN SCANNER + DAMAGE ] ──");
    else if (g_bShowRadar[client])
        panel.SetTitle("── [ KIRIN WORLD SCANNER ] ──");
    else
        panel.SetTitle("── [ KIRIN DAMAGE STATS ] ──");

    if (g_bShowRadar[client])
        KirinScanner_Draw(client, panel);

    if (g_bShowRadar[client] && g_bShowStats[client])
        panel.DrawText("──────── DAMAGE ────────");

    if (g_bShowStats[client])
        KirinDamage_Draw(client, panel);

    panel.Send(client, DummyHandler, 1);
    delete panel;
}

public int DummyHandler(Menu menu, MenuAction action, int param1, int param2)
{
    return 0;
}

void CapitalizeFull(char[] str)
{
    int len = strlen(str);
    bool nextUpper = true;
    for (int i = 0; i < len; i++)
    {
        if (str[i] == '_') str[i] = ' ';
        if (IsCharSpace(str[i])) nextUpper = true;
        else if (nextUpper)
        {
            str[i] = CharToUpper(str[i]);
            nextUpper = false;
        }
        else
        {
            str[i] = CharToLower(str[i]);
        }
    }
}

void StringToLowerCase(char[] str)
{
    int len = strlen(str);
    for (int i = 0; i < len; i++)
        str[i] = CharToLower(str[i]);
}

// Logik Damage Stat B
public void Event_Reset(Event event, const char[] name, bool db) {
    for (int i = 1; i <= MaxClients; i++) {
        g_iMeS[i] = 0; 
        g_iMeI[i] = 0; 
        g_iSBotToIBot[i] = 0; 
        g_iIBotToSBot[i] = 0;
    }
}

// Logik Damage Stat C - YANG DAHDIBETULKAN UNTUK TEAM 3
public void Event_Damage(Event event, const char[] name, bool db) {
    int attacker = GetClientOfUserId(event.GetInt("attacker"));
    int victim = GetClientOfUserId(event.GetInt("userid"));
    int damage = StrEqual(name, "player_hurt") ? event.GetInt("dmg_health") : event.GetInt("amount");

    if (attacker <= 0 || attacker > MaxClients || !IsClientInGame(attacker)) return;

    bool isAttackerBot = IsFakeClient(attacker);
    int aTeam = GetClientTeam(attacker);

    // ============================================================================
    // DI SINI PUNCA FIX NYA! (Untuk Pemain Manusia)
    // ============================================================================
    if (!isAttackerBot) {
        if (victim > 0 && IsClientInGame(victim)) {
            int vTeam = GetClientTeam(victim);
            
            // LALUAN ASAL: Jika kau Survivor (Team 2) serang Infected (Team 3)
            if (aTeam == 2 && vTeam == 3) {
                g_iMeI[attacker] += damage; 
            }
            // KUNCI FIX: Jika kau Infected (Team 3) serang Survivor (Team 2)
            // Sebelum ni baris ini tiada, sebab tu damage Team 3 kau beku!
            else if (aTeam == 3 && vTeam == 2) {
                g_iMeS[attacker] += damage; 
            }
        }
    }

    // ============================================================================
    // LOGIK ASAL: Tembak Witch (Witch bukan player, victim == 0)
    // ============================================================================
    if (StrEqual(name, "infected_hurt") && victim == 0) {
        if (!isAttackerBot) g_iMeI[attacker] += damage;
        else {
            for (int i = 1; i <= MaxClients; i++) {
                if (IsClientInGame(i) && !IsFakeClient(i)) g_iSBotToIBot[i] += damage;
            }
        }
    }
    
    // ============================================================================
    // LOGIK ASAL: Bot ke Bot (SB/SI) & Termasuk TANK / BOT SURVIVOR
    // ============================================================================
    if (victim > 0 && IsClientInGame(victim)) {
        int vTeam = GetClientTeam(victim);
        
        // Jika Survivor Bot tembak Infected
        if (isAttackerBot && aTeam == 2 && vTeam == 3) {
            for (int i = 1; i <= MaxClients; i++) {
                if (IsClientInGame(i) && !IsFakeClient(i)) g_iSBotToIBot[i] += damage;
            }
        }
        // Jika Infected (Bot/Tank AI) tembak Survivor Bot
        else if (aTeam == 3 && vTeam == 2 && IsFakeClient(victim)) {
            for (int i = 1; i <= MaxClients; i++) {
                if (IsClientInGame(i) && !IsFakeClient(i)) g_iIBotToSBot[i] += damage;
            }
        }
    }

    // HUD refresh is handled by Timer_RefreshRadar.
    // This avoids rebuilding scanner panels on every damage event.
}

// Logik Damage Stat D
void FormatDmg(int value, char[] buffer, int maxlength) {
    if (value < 1000) Format(buffer, maxlength, "%d", value);
    else if (value < 1000000) Format(buffer, maxlength, "%.1fK", value / 1000.0);
    else if (value < 1000000000) Format(buffer, maxlength, "%.1fM", value / 1000000.0);
    else if (value < 1000000000000) Format(buffer, maxlength, "%.1fB", value / 1000000000.0);
    else Format(buffer, maxlength, "%.1fT", value / 1000000000000.0);
}

// -----------------------------------------------------------------------------
// 10. MOVEMENT LOGIC
// -----------------------------------------------------------------------------

void Movement_SetSpeed(int client, float scale)
{
    if (client <= 0 || !IsClientInGame(client))
        return;

    g_fMovementSpeedScale[client] = scale;
    if (HasEntProp(client, Prop_Send, "m_flLaggedMovementValue"))
        SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", scale);

    CPrintToChat(client, "{olive}[KM]{default} Movement speed: {lightgreen}%.2fx", scale);
}

void Movement_SetGravity(int client, float gravity)
{
    if (client <= 0 || !IsClientInGame(client))
        return;

    g_fMovementGravity[client] = gravity;
    SetEntityGravity(client, gravity);
    CPrintToChat(client, "{olive}[KM]{default} Gravity: {lightgreen}%.2fx", gravity);
}

void Movement_SaveBhopConfig()
{
    File file = OpenFile("cfg/sourcemod/KirinBhop.cfg", "w");
    if (file == null)
        return;

    WriteFileLine(file, "// Auto-generated/updated by Kirin Menu Movement > Bhop Config");
    WriteFileLine(file, "l4d2_movement_bhop_speed %.1f", g_hCvarBhopSpeed.FloatValue);
    WriteFileLine(file, "l4d2_movement_bhop_maxspeed %.1f", g_hCvarBhopMaxSpeed.FloatValue);
    WriteFileLine(file, "l4d2_movement_djump_height %.1f", g_hCvarDJumpHeight.FloatValue);
    WriteFileLine(file, "l4d2_movement_climb_speed %.1f", g_hCvarClimbSpeed.FloatValue);
    WriteFileLine(file, "l4d2_movement_climb_distance %.1f", g_hCvarClimbDistance.FloatValue);
    delete file;
}

void Movement_SetBhopConfigValue(int client, const char[] key, float value)
{
    ConVar cvar = null;
    if (StrEqual(key, "bhop_speed")) cvar = g_hCvarBhopSpeed;
    else if (StrEqual(key, "bhop_max")) cvar = g_hCvarBhopMaxSpeed;
    else if (StrEqual(key, "djump_height")) cvar = g_hCvarDJumpHeight;
    else if (StrEqual(key, "climb_speed")) cvar = g_hCvarClimbSpeed;
    else if (StrEqual(key, "climb_distance")) cvar = g_hCvarClimbDistance;

    if (cvar == null)
        return;

    cvar.SetFloat(value);
    GetMovementCvars();
    Movement_SaveBhopConfig();
    CPrintToChat(client, "{olive}[KM]{default} Bhop config disimpan: {lightgreen}%s = %.1f", key, value);
}

bool Movement_IsHullFree(const float pos[3], int client)
{
    float mins[3] = {-16.0, -16.0, 0.0};
    float maxs[3] = {16.0, 16.0, 72.0};
    TR_TraceHullFilter(pos, pos, mins, maxs, MASK_PLAYERSOLID, TraceFilter_MovementIgnorePlayers, client);
    return !TR_DidHit();
}

public bool TraceFilter_MovementIgnorePlayers(int entity, int contentsMask, any data)
{
    if (entity == data)
        return false;
    if (entity >= 1 && entity <= MaxClients)
        return false;
    return true;
}

bool Movement_IsFenceLikeProp(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));

    // Brush obstacle / breakable fence style entities.
    if (StrEqual(classname, "func_brush", false) ||
        StrEqual(classname, "func_breakable", false) ||
        StrEqual(classname, "func_breakable_surf", false))
        return true;

    if (StrContains(classname, "prop_", false) != 0)
        return false;

    char model[PLATFORM_MAX_PATH];
    if (HasEntProp(entity, Prop_Data, "m_ModelName"))
        GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));
    else
        model[0] = '\0';

    // Common fence/rail/gate naming used by official/custom-map props.
    return StrContains(model, "fence", false) != -1 ||
           StrContains(model, "chainlink", false) != -1 ||
           StrContains(model, "chain_link", false) != -1 ||
           StrContains(model, "railing", false) != -1 ||
           StrContains(model, "railings", false) != -1 ||
           StrContains(model, "gate", false) != -1 ||
           StrContains(model, "barricade", false) != -1;
}

bool Movement_TracePhaseObstacle(const float startPos[3], const float endPos[3], int client, float hitPos[3], int &hitEntity)
{
    // Pertama ikut collision player untuk world/brush wall biasa.
    TR_TraceRayFilter(startPos, endPos, MASK_PLAYERSOLID, RayType_EndPoint, TraceFilter_MovementIgnorePlayers, client);
    if (TR_DidHit())
    {
        hitEntity = TR_GetEntityIndex();
        TR_GetEndPosition(hitPos);
        return true;
    }

    // Sesetengah chainlink/fence prop tidak masuk mask player-solid pada ray kecil.
    // MASK_SHOT membantu detect permukaan prop itu, tetapi kita tapis class/model
    // supaya bukan semua decorative prop dianggap sebagai phase target.
    TR_TraceRayFilter(startPos, endPos, MASK_SHOT, RayType_EndPoint, TraceFilter_MovementIgnorePlayers, client);
    if (!TR_DidHit())
        return false;

    hitEntity = TR_GetEntityIndex();
    if (hitEntity > 0 && !Movement_IsFenceLikeProp(hitEntity))
        return false;

    TR_GetEndPosition(hitPos);
    return true;
}

bool Movement_TryWallPhase(int client)
{
    if (client <= 0 || !IsClientInGame(client) || !IsPlayerAlive(client))
        return false;

    float eye[3], angles[3], vecForward[3];
    GetClientEyePosition(client, eye);
    GetClientEyeAngles(client, angles);
    GetAngleVectors(angles, vecForward, NULL_VECTOR, NULL_VECTOR);
    NormalizeVector(vecForward, vecForward);

    // Scan lebih jauh daripada versi wall-only supaya pagar/jaring nipis
    // dan prop gate di depan player lebih mudah dikesan.
    float scanDistance = g_fWallPhaseDistance[client];
    if (scanDistance > 192.0)
        scanDistance = 192.0;
    if (scanDistance < 96.0)
        scanDistance = 96.0;

    float obstacleEnd[3];
    obstacleEnd[0] = eye[0] + vecForward[0] * scanDistance;
    obstacleEnd[1] = eye[1] + vecForward[1] * scanDistance;
    obstacleEnd[2] = eye[2] + vecForward[2] * scanDistance;

    float hit[3];
    int hitEntity = -1;
    if (!Movement_TracePhaseObstacle(eye, obstacleEnd, client, hit, hitEntity))
    {
        CPrintToChat(client, "{olive}[KM]{default} Wall Phase: aim dekat dinding/pagar dulu.");
        return false;
    }

    float origin[3];
    GetClientAbsOrigin(client, origin);

    float maxDist = g_fWallPhaseDistance[client];
    float destination[3];
    bool found = false;

    // Thin fence boleh cuma beberapa unit tebal; wall boleh jauh lebih tebal.
    // Mulakan dekat permukaan kemudian cari ruang valid di sebelah sana.
    for (float dist = 12.0; dist <= maxDist; dist += 12.0)
    {
        float candidate[3];
        candidate[0] = hit[0] + vecForward[0] * dist;
        candidate[1] = hit[1] + vecForward[1] * dist;
        candidate[2] = origin[2];

        if (!Movement_IsHullFree(candidate, client))
            continue;

        // Pastikan ada ground di bawah supaya tak phase ke void/outside map.
        float downStart[3], downEnd[3];
        downStart[0] = candidate[0]; downStart[1] = candidate[1]; downStart[2] = candidate[2] + 24.0;
        downEnd[0] = candidate[0]; downEnd[1] = candidate[1]; downEnd[2] = candidate[2] - 128.0;
        TR_TraceRayFilter(downStart, downEnd, MASK_PLAYERSOLID, RayType_EndPoint, TraceFilter_MovementIgnorePlayers, client);
        if (!TR_DidHit())
            continue;

        TR_GetEndPosition(destination);
        destination[2] += 2.0;
        if (!Movement_IsHullFree(destination, client))
            continue;

        // Confirm destination betul-betul berada selepas obstacle pada arah aim.
        float delta[3];
        MakeVectorFromPoints(hit, destination, delta);
        if (GetVectorDotProduct(delta, vecForward) <= 4.0)
            continue;

        found = true;
        break;
    }

    if (!found)
    {
        CPrintToChat(client, "{olive}[KM]{default} Wall Phase: tiada ruang selamat di belakang dinding/pagar.");
        return false;
    }

    float zero[3] = {0.0, 0.0, 0.0};
    TeleportEntity(client, destination, NULL_VECTOR, zero);

    if (hitEntity > MaxClients && Movement_IsFenceLikeProp(hitEntity))
        CPrintToChat(client, "{olive}[KM]{default} Fence Phase berjaya ({lightgreen}%.0f u max{default}).", maxDist);
    else
        CPrintToChat(client, "{olive}[KM]{default} Wall Phase berjaya ({lightgreen}%.0f u max{default}).", maxDist);
    return true;
}

void Movement_Reset(int client)
{
    if (client <= 0 || !IsClientInGame(client))
        return;

    g_bBhopEnabled[client] = false;
    g_bDJumpEnabled[client] = false;
    g_bClimbEnabled[client] = false;
    g_bAirJumpEnabled[client] = false;
    g_iAirJumpMode[client] = 0;
    g_iAirJumpCount[client] = 0;

    Movement_SetSpeed(client, 1.0);
    Movement_SetGravity(client, 1.0);

    g_fWallPhaseDistance[client] = 192.0;
    CPrintToChat(client, "{olive}[KM]{default} Movement dikembalikan ke default.");
}

// Fungsi Ambil Nilai dari ConVar ke Cache Float Variable
void GetMovementCvars() {
    g_fBhopSpeed     = g_hCvarBhopSpeed.FloatValue;
    g_fBhopMaxSpeed  = g_hCvarBhopMaxSpeed.FloatValue;
    g_fDJumpHeight   = g_hCvarDJumpHeight.FloatValue;
    g_fClimbSpeed    = g_hCvarClimbSpeed.FloatValue;
    g_fClimbDistance = g_hCvarClimbDistance.FloatValue;
}

public void ConVarChanged_Movement(ConVar convar, const char[] oldValue, const char[] newValue) {
    GetMovementCvars();
}

// ============================================================================
// AUTO BHOP STEERING
// ============================================================================

bool GetBhopWishDirection(int buttons, const float viewAngles[3], float wishDir[3])
{
    float flatAngles[3];
    flatAngles[0] = 0.0;
    flatAngles[1] = viewAngles[1];
    flatAngles[2] = 0.0;

    float vForward[3], vRight[3];
    GetAngleVectors(flatAngles, vForward, vRight, NULL_VECTOR);

    wishDir[0] = 0.0;
    wishDir[1] = 0.0;
    wishDir[2] = 0.0;

    if (buttons & IN_FORWARD) {
        wishDir[0] += vForward[0];
        wishDir[1] += vForward[1];
    }

    if (buttons & IN_BACK) {
        wishDir[0] -= vForward[0];
        wishDir[1] -= vForward[1];
    }

    if (buttons & IN_MOVERIGHT) {
        wishDir[0] += vRight[0];
        wishDir[1] += vRight[1];
    }

    if (buttons & IN_MOVELEFT) {
        wishDir[0] -= vRight[0];
        wishDir[1] -= vRight[1];
    }

    float length = SquareRoot(
        wishDir[0] * wishDir[0] +
        wishDir[1] * wishDir[1]
    );

    if (length <= 0.001)
        return false;

    wishDir[0] /= length;
    wishDir[1] /= length;
    wishDir[2] = 0.0;

    return true;
}

void ApplyBhopGroundBoost(int client, int buttons, const float viewAngles[3])
{
    float wishDir[3];
    if (!GetBhopWishDirection(buttons, viewAngles, wishDir))
        return;

    float velocity[3];
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);

    float speed = SquareRoot(
        velocity[0] * velocity[0] +
        velocity[1] * velocity[1]
    );

    if (speed < g_fBhopMaxSpeed)
    {
        velocity[0] += wishDir[0] * g_fBhopSpeed;
        velocity[1] += wishDir[1] * g_fBhopSpeed;

        float newSpeed = SquareRoot(
            velocity[0] * velocity[0] +
            velocity[1] * velocity[1]
        );

        if (newSpeed > g_fBhopMaxSpeed && newSpeed > 0.001)
        {
            float scale = g_fBhopMaxSpeed / newSpeed;
            velocity[0] *= scale;
            velocity[1] *= scale;
        }

        TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
    }
}

void ApplyBhopAirSteering(int client, int buttons, const float viewAngles[3])
{
    float wishDir[3];
    if (!GetBhopWishDirection(buttons, viewAngles, wishDir))
        return;

    float velocity[3];
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);

    float speed = SquareRoot(
        velocity[0] * velocity[0] +
        velocity[1] * velocity[1]
    );

    if (speed < 1.0)
        return;

    // Kekuatan belok di udara.
    // Naikkan ke 0.15-0.18 kalau mahu lebih tajam.
    const float steer = 0.12;

    float currentDir[3];
    currentDir[0] = velocity[0] / speed;
    currentDir[1] = velocity[1] / speed;
    currentDir[2] = 0.0;

    float newDir[3];
    newDir[0] = currentDir[0] + (wishDir[0] - currentDir[0]) * steer;
    newDir[1] = currentDir[1] + (wishDir[1] - currentDir[1]) * steer;
    newDir[2] = 0.0;

    float dirLength = SquareRoot(
        newDir[0] * newDir[0] +
        newDir[1] * newDir[1]
    );

    if (dirLength <= 0.001)
        return;

    newDir[0] /= dirLength;
    newDir[1] /= dirLength;

    // Kekalkan speed horizontal; ubah arah sahaja.
    velocity[0] = newDir[0] * speed;
    velocity[1] = newDir[1] * speed;

    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
}

// ============================================================================
// WALL CLIMB MOVEMENT
// ============================================================================
//
// Semasa climb:
// - Z tetap naik dengan g_fClimbSpeed.
// - W/A/S/D masih mengawal arah horizontal ikut yaw kamera.
// - Bila sampai bibir objek, momentum horizontal membantu player terus
//   masuk ke atas lori/ledge dan tidak berhenti tegak di tepi.
//
void ApplyWallClimbMovement(int client, int buttons, const float viewAngles[3])
{
    float velocity[3];
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);

    // Kekuatan naik asal.
    velocity[2] = g_fClimbSpeed;

    float flatAngles[3];
    flatAngles[0] = 0.0;
    flatAngles[1] = viewAngles[1];
    flatAngles[2] = 0.0;

    float vForward[3], vRight[3];
    GetAngleVectors(flatAngles, vForward, vRight, NULL_VECTOR);

    float wish[3];
    wish[0] = 0.0;
    wish[1] = 0.0;
    wish[2] = 0.0;

    if (buttons & IN_FORWARD) {
        wish[0] += vForward[0];
        wish[1] += vForward[1];
    }

    if (buttons & IN_BACK) {
        wish[0] -= vForward[0];
        wish[1] -= vForward[1];
    }

    if (buttons & IN_MOVERIGHT) {
        wish[0] += vRight[0];
        wish[1] += vRight[1];
    }

    if (buttons & IN_MOVELEFT) {
        wish[0] -= vRight[0];
        wish[1] -= vRight[1];
    }

    float wishLength = SquareRoot(
        wish[0] * wish[0] +
        wish[1] * wish[1]
    );

    if (wishLength > 0.001)
    {
        wish[0] /= wishLength;
        wish[1] /= wishLength;

        // Horizontal climb speed.
        // Dibuat sederhana supaya masih terasa "climb", bukan noclip.
        float moveSpeed = 180.0;

        velocity[0] = wish[0] * moveSpeed;
        velocity[1] = wish[1] * moveSpeed;
    }
    else
    {
        // Jika tiada input, jangan paksa horizontal velocity lama.
        velocity[0] *= 0.75;
        velocity[1] *= 0.75;
    }

    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
}

void ApplyAirJumpEffect(int client, int mode) {
    switch(mode) {
        case 1: { // Quad
            if (g_iAirJumpCount[client] < 4) {
                ExecuteAirJump(client);
                g_iAirJumpCount[client]++;
            }
        }
        case 2: ExecuteAirJump(client); // Infinite
        case 3: { // Gravity
            ExecuteAirJump(client);
            SetEntityGravity(client, 0.5);
        }
        case 4: { // Boost
            float v[3]; GetEntPropVector(client, Prop_Data, "m_vecVelocity", v);
            v[2] = 500.0; TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, v);
        }
        case 5: { // Dash
            float v[3], e[3], f[3]; GetEntPropVector(client, Prop_Data, "m_vecVelocity", v);
            GetClientEyeAngles(client, e); GetAngleVectors(e, f, NULL_VECTOR, NULL_VECTOR);
            ScaleVector(f, 500.0); AddVectors(v, f, v);
            TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, v);
        }
        case 6: { // Stomp
            float v[3] = {0.0, 0.0, -800.0};
            TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, v);
        }
        case 7: { // Float
            float v[3]; GetEntPropVector(client, Prop_Data, "m_vecVelocity", v);
            v[2] = 80.0; TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, v);
        }
        case 8: { // Reverse
            float v[3]; GetEntPropVector(client, Prop_Data, "m_vecVelocity", v);
            v[2] *= -1.2; TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, v);
        }
        case 9: { // Blink Forward - safe hull trace
            float start[3], target[3], forwardDir[3], eyeAngles[3];
            float mins[3] = {-16.0, -16.0, 0.0};
            float maxs[3] = {16.0, 16.0, 72.0};

            GetClientAbsOrigin(client, start);
            GetClientEyeAngles(client, eyeAngles);
            GetAngleVectors(eyeAngles, forwardDir, NULL_VECTOR, NULL_VECTOR);

            // GetAngleVectors already returns a normalized forward vector.
            ScaleVector(forwardDir, 200.0);

            target[0] = start[0] + forwardDir[0];
            target[1] = start[1] + forwardDir[1];
            target[2] = start[2] + forwardDir[2];

            // Reuse the Movement collision filter so Blink cannot pass into
            // world geometry / solid props, while other players are ignored.
            TR_TraceHullFilter(
                start,
                target,
                mins,
                maxs,
                MASK_PLAYERSOLID,
                TraceFilter_MovementIgnorePlayers,
                client
            );

            float safePos[3];
            TR_GetEndPosition(safePos);

            if (!TR_StartSolid() && !TR_AllSolid())
            {
                float moved[3];
                MakeVectorFromPoints(start, safePos, moved);

                // Elak teleport hampir kosong bila terus menghadap solid.
                if (GetVectorLength(moved) >= 24.0)
                    TeleportEntity(client, safePos, NULL_VECTOR, NULL_VECTOR);
                else
                    EmitSoundToClient(client, "buttons/button10.wav");
            }
        }
        case 10: { 
            ExecuteSuperBoostJump(client); 
        }
    }
}

public bool TraceFilter_WallClimb(int entity, int mask, any data) {
    return (entity != data && (entity < 1 || entity > MaxClients));
}

// Fungsi bantuan untuk tolak player ke atas
void ExecuteAirJump(int client) {
    float vVel[3];
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", vVel);
    vVel[2] = 250.0; // Kekuatan lompatan udara
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, vVel);
    
    // Bunyi sikit supaya tahu jump menjadi
    EmitSoundToClient(client, "player/suit_sprint.wav"); 
}

void ExecuteSuperBoostJump(int client)
{
    // Ini logik Super Wave (Pecutan Mendatar), BEZA dengan Case 4 (Lonjakan Atas)
    float v[3], e[3], f[3]; 
    GetClientEyeAngles(client, e);
    e[0] = 0.0; // Biar dia memecut lurus ke depan, bukan ke langit/tanah
    
    GetAngleVectors(e, f, NULL_VECTOR, NULL_VECTOR);
    ScaleVector(f, 850.0); // Lagi laju sikit dari Dash biasa
    
    v[0] = f[0];
    v[1] = f[1];
    v[2] = 220.0; // Sikit saja lonjakan untuk elak sangkut kat lantai
    
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, v);
    EmitSoundToAll("buttons/blip1.wav", client); 
}


// v73.68.30.7: models reported as missing on maps that do not naturally use
// them, plus the new prop-library pages. Precache at map start so the model
// does not depend on the current campaign already having it in modelprecache.


// -----------------------------------------------------------------------------
// 11. PROPS LOGIC
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// 13. MAP CONTROL LOGIC
// -----------------------------------------------------------------------------

void MapControl_GetTargetName(int entity, char[] output, int maxlen)
{
    strcopy(output, maxlen, "-");

    if (entity <= MaxClients || !IsValidEntity(entity))
        return;

    if (HasEntProp(entity, Prop_Data, "m_iName"))
    {
        GetEntPropString(entity, Prop_Data, "m_iName", output, maxlen);

        if (output[0] == '\0')
            strcopy(output, maxlen, "-");
    }
}

bool MapControl_IsSecurityAlarmEntity(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));

    if (StrEqual(classname, "prop_car_alarm", false))
        return false;

    char model[PLATFORM_MAX_PATH];

    if (
        EntityManager_GetModelPath(entity, model, sizeof(model)) &&
        StrEqual(
            model,
            "models/props_equipment/securitycheckpoint.mdl",
            false
        )
    )
    {
        return true;
    }

    char targetname[64];
    MapControl_GetTargetName(entity, targetname, sizeof(targetname));

    if (
        StrContains(classname, "security", false) != -1 ||
        StrContains(classname, "alarm", false) != -1 ||
        StrContains(targetname, "security", false) != -1 ||
        StrContains(targetname, "alarm", false) != -1
    )
    {
        return true;
    }

    return false;
}

MapControlType MapControl_GetType(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return MapCtrl_None;

    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));

    if (StrEqual(classname, "prop_door_rotating_checkpoint", false))
        return MapCtrl_Checkpoint;

    if (StrEqual(classname, "trigger_finale", false))
        return MapCtrl_Finale;

    if (StrEqual(classname, "prop_car_alarm", false))
        return MapCtrl_CarAlarm;

    if (MapControl_IsSecurityAlarmEntity(entity))
        return MapCtrl_SecurityAlarm;

    if (
        StrContains(classname, "prop_door_rotating", false) == 0 ||
        StrContains(classname, "func_door", false) == 0
    )
    {
        return MapCtrl_Door;
    }

    if (
        StrContains(classname, "func_button", false) == 0 ||
        StrContains(classname, "func_rot_button", false) == 0 ||
        StrContains(classname, "momentary_rot_button", false) == 0
    )
    {
        return MapCtrl_Button;
    }

    if (
        StrContains(classname, "func_movelinear", false) == 0 ||
        StrContains(classname, "func_tracktrain", false) == 0 ||
        StrEqual(classname, "func_train", false) ||
        StrContains(classname, "func_elevator", false) == 0
    )
    {
        return MapCtrl_Mover;
    }

    if (StrEqual(classname, "logic_relay", false))
        return MapCtrl_Relay;

    if (StrContains(classname, "trigger_", false) == 0)
        return MapCtrl_Trigger;

    return MapCtrl_Generic;
}

void MapControl_GetTypeName(
    MapControlType type,
    char[] output,
    int maxlen
)
{
    switch (type)
    {
        case MapCtrl_Checkpoint:
            strcopy(output, maxlen, "Checkpoint Door");

        case MapCtrl_Finale:
            strcopy(output, maxlen, "Finale Trigger");

        case MapCtrl_Door:
            strcopy(output, maxlen, "Door");

        case MapCtrl_Button:
            strcopy(output, maxlen, "Button/Switch");

        case MapCtrl_Mover:
            strcopy(output, maxlen, "Elevator/Platform");

        case MapCtrl_CarAlarm:
            strcopy(output, maxlen, "Car Alarm");

        case MapCtrl_SecurityAlarm:
            strcopy(output, maxlen, "Door/Security Alarm");

        case MapCtrl_Relay:
            strcopy(output, maxlen, "Relay");

        case MapCtrl_Trigger:
            strcopy(output, maxlen, "Trigger");

        case MapCtrl_Generic:
            strcopy(output, maxlen, "Interactable");

        default:
            strcopy(output, maxlen, "None");
    }
}

bool MapControl_IsInteractable(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    MapControlType type = MapControl_GetType(entity);

    if (
        type == MapCtrl_Checkpoint ||
        type == MapCtrl_Finale ||
        type == MapCtrl_Door ||
        type == MapCtrl_Button ||
        type == MapCtrl_Mover ||
        type == MapCtrl_CarAlarm ||
        type == MapCtrl_SecurityAlarm ||
        type == MapCtrl_Relay ||
        type == MapCtrl_Trigger
    )
    {
        return true;
    }

    // Generic props with a targetname are allowed as remote interactables.
    // This keeps custom-map switches/props usable without opening control over
    // every random world prop.
    char targetname[64];
    MapControl_GetTargetName(entity, targetname, sizeof(targetname));

    return !StrEqual(targetname, "-");
}

public bool TraceFilter_MapControlInteractable(int entity, int contentsMask, any data)
{
    if (entity == 0)
        return true;

    if (entity >= 1 && entity <= MaxClients)
        return false;

    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    return MapControl_IsInteractable(entity);
}

int MapControl_GetAimedEntity(int client)
{
    if (
        client <= 0 ||
        client > MaxClients ||
        !IsClientInGame(client) ||
        !IsPlayerAlive(client)
    )
    {
        return -1;
    }

    // Direct engine aim target is fastest when it is already a supported entity.
    int entity = GetClientAimTarget(client, false);

    if (
        entity > MaxClients &&
        IsValidEntity(entity) &&
        MapControl_IsInteractable(entity)
    )
    {
        return entity;
    }

    // v73.42 bugfix:
    // trace only interactables while world remains a blocker. This avoids
    // pinning a random prop in front/next to the intended map button.
    float eyePos[3];
    float eyeAng[3];

    GetClientEyePosition(client, eyePos);
    GetClientEyeAngles(client, eyeAng);

    TR_TraceRayFilter(
        eyePos,
        eyeAng,
        MASK_SHOT,
        RayType_Infinite,
        TraceFilter_MapControlInteractable,
        client
    );

    if (!TR_DidHit())
        return -1;

    entity = TR_GetEntityIndex();

    if (
        entity > MaxClients &&
        IsValidEntity(entity) &&
        MapControl_IsInteractable(entity)
    )
    {
        return entity;
    }

    return -1;
}

int MapControl_GetTarget(int client)
{
    if (client <= 0 || client > MaxClients)
        return -1;

    int entity = EntRefToEntIndex(g_iMapControlTargetRef[client]);

    if (
        entity == INVALID_ENT_REFERENCE ||
        entity <= MaxClients ||
        !IsValidEntity(entity) ||
        !MapControl_IsInteractable(entity)
    )
    {
        g_iMapControlTargetRef[client] = INVALID_ENT_REFERENCE;
        return -1;
    }

    return entity;
}

int MapControl_CountBrowseableType(MapControlType filter)
{
    int count = 0;
    int maxEntities = GetMaxEntities();

    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (!IsValidEntity(entity))
            continue;

        if (!MapControl_IsInteractable(entity))
            continue;

        if (
            filter != MapCtrl_None &&
            MapControl_GetType(entity) != filter
        )
        {
            continue;
        }

        count++;
    }

    return count;
}

bool MapControl_PinEntity(int client, int entity, bool announce)
{
    if (
        client <= 0 ||
        client > MaxClients ||
        !IsClientInGame(client) ||
        entity <= MaxClients ||
        !IsValidEntity(entity) ||
        !MapControl_IsInteractable(entity)
    )
    {
        return false;
    }

    g_iMapControlTargetRef[client] = EntIndexToEntRef(entity);

    if (EntityManager_CanUseGlow(entity))
        EntityManager_ShowActionGlow(entity, true);

    if (announce)
    {
        char classname[64];
        char typeName[32];
        char targetname[64];

        GetEntityClassname(entity, classname, sizeof(classname));
        MapControl_GetTypeName(
            MapControl_GetType(entity),
            typeName,
            sizeof(typeName)
        );
        MapControl_GetTargetName(
            entity,
            targetname,
            sizeof(targetname)
        );

        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Pinned {lightgreen}%s {default}[%s | %s].",
            typeName,
            classname,
            targetname
        );
    }

    return true;
}
void MapControl_ReleaseTarget(int client, bool announce)
{
    if (client <= 0 || client > MaxClients)
        return;

    g_iMapControlTargetRef[client] = INVALID_ENT_REFERENCE;

    if (announce && IsClientInGame(client))
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Selected target dilepaskan."
        );
    }
}

bool MapControl_RunInput(
    int client,
    const char[] input,
    const char[] displayName
)
{
    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Target sudah tidak sah."
        );
        return false;
    }

    bool accepted = AcceptEntityInput(
        entity,
        input,
        client,
        client
    );

    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));

    if (accepted)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} %s: {lightgreen}%s",
            classname,
            displayName
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}%s tidak menerima input %s.",
            classname,
            input
        );
    }

    return accepted;
}

bool MapControl_SelectAimedType(
    int client,
    MapControlType requiredType,
    const char[] displayName
)
{
    int entity = MapControl_GetAimedEntity(client);

    if (entity == -1 || MapControl_GetType(entity) != requiredType)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Aim %s yang sah dahulu.",
            displayName
        );
        return false;
    }

    if (!MapControl_PinEntity(client, entity, false))
        return false;

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Pinned: {lightgreen}%s",
        displayName
    );

    return true;
}

bool MapControl_SelectAimedCheckpoint(int client)
{
    return MapControl_SelectAimedType(
        client,
        MapCtrl_Checkpoint,
        "checkpoint door"
    );
}

bool MapControl_SelectAimedMover(int client)
{
    return MapControl_SelectAimedType(
        client,
        MapCtrl_Mover,
        "elevator/platform"
    );
}

bool MapControl_SelectAimedButton(int client)
{
    return MapControl_SelectAimedType(
        client,
        MapCtrl_Button,
        "button/switch"
    );
}

bool MapControl_SelectAimedRelay(int client)
{
    return MapControl_SelectAimedType(
        client,
        MapCtrl_Relay,
        "logic_relay"
    );
}

bool MapControl_SelectAimedCarAlarm(int client)
{
    return MapControl_SelectAimedType(
        client,
        MapCtrl_CarAlarm,
        "car alarm"
    );
}

bool MapControl_SelectAimedSecurityAlarm(int client)
{
    return MapControl_SelectAimedType(
        client,
        MapCtrl_SecurityAlarm,
        "door/security alarm"
    );
}

// Finale scan normally uses the aimed trigger. The Parish bridge is a special
// case because its trigger_finale is not a practical visible aim target.
// If aiming does not resolve a finale on c5m5_bridge, pin the map's named
// trigger_finale "finale" instead.
bool MapControl_SelectFinaleSmart(int client)
{
    int entity = MapControl_GetAimedEntity(client);

    if (
        entity > MaxClients &&
        IsValidEntity(entity) &&
        MapControl_GetType(entity) == MapCtrl_Finale
    )
    {
        if (!MapControl_PinEntity(client, entity, false))
            return false;

        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Pinned: {lightgreen}finale trigger"
        );
        return true;
    }

    char map[64];
    GetCurrentMap(map, sizeof(map));

    if (StrEqual(map, "c5m5_bridge", false))
    {
        int finale = MapControl_FindNamedEntity(
            "trigger_finale",
            "finale"
        );

        if (
            finale > MaxClients &&
            IsValidEntity(finale) &&
            MapControl_GetType(finale) == MapCtrl_Finale &&
            MapControl_PinEntity(client, finale, false)
        )
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Parish bridge finale: {lightgreen}AUTO PIN"
            );
            return true;
        }

        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Parish trigger_finale 'finale' tidak ditemui."
        );
        return false;
    }

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} {red}Aim finale trigger yang sah dahulu."
    );
    return false;
}
bool MapControl_IsEventBrowserEntity(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    MapControlType type = MapControl_GetType(entity);

    if (
        type == MapCtrl_Finale ||
        type == MapCtrl_Button ||
        type == MapCtrl_Relay ||
        type == MapCtrl_Trigger ||
        type == MapCtrl_CarAlarm ||
        type == MapCtrl_SecurityAlarm
    )
    {
        return true;
    }

    return false;
}
int MapControl_FindNamedEntity(const char[] classname, const char[] targetname)
{
    int entity = -1;

    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        char name[64];
        MapControl_GetTargetName(entity, name, sizeof(name));

        if (StrEqual(name, targetname, false))
            return entity;
    }

    return -1;
}

bool MapControl_NormalUseFinaleEntity(int client, int entity, bool announce)
{
    if (
        entity <= MaxClients ||
        !IsValidEntity(entity) ||
        MapControl_GetType(entity) != MapCtrl_Finale
    )
    {
        if (announce)
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} {red}Target bukan trigger_finale."
            );
        }

        return false;
    }

    // IMPORTANT:
    // Use the trigger_finale's normal Use path first. Some finales have map
    // outputs tied to normal USE that are NOT executed by ForceFinaleStart.
    bool accepted = AcceptEntityInput(
        entity,
        "Use",
        client,
        client
    );

    if (announce)
    {
        if (accepted)
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Finale normal USE: {lightgreen}OK"
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} {red}Finale normal USE tidak diterima."
            );
        }
    }

    return accepted;
}

void MapControl_NormalUseSelectedFinale(int client)
{
    char map[64];
    GetCurrentMap(map, sizeof(map));

    // The Parish bridge finale has its own map I/O sequence. Always resolve
    // the named map trigger and use its normal USE path instead of depending
    // on whatever entity happened to be pinned.
    if (StrEqual(map, "c5m5_bridge", false))
    {
        MapControl_ParishBridgeUseFinaleNow(client);
        return;
    }

    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected finale tidak sah."
        );
        return;
    }

    MapControl_NormalUseFinaleEntity(client, entity, true);
}

void MapControl_ParishBridgeUseFinaleNow(int client)
{
    char map[64];
    GetCurrentMap(map, sizeof(map));

    if (!StrEqual(map, "c5m5_bridge", false))
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Fungsi ini khas c5m5_bridge."
        );
        return;
    }

    int finale = MapControl_FindNamedEntity(
        "trigger_finale",
        "finale"
    );

    if (finale == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}trigger_finale bernama 'finale' tidak ditemui."
        );
        return;
    }

    // This is the same normal path the bridge finale expects at the lower
    // bridge control, instead of jumping straight to ForceFinaleStart.
    if (MapControl_NormalUseFinaleEntity(client, finale, false))
    {
        g_iMapControlTargetRef[client] = EntIndexToEntRef(finale);

        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Parish bridge lower USE: {lightgreen}SENT"
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Parish bridge lower USE ditolak."
        );
    }
}

public Action Timer_MapControlParishBridgeFinaleUse(Handle timer, any userid)
{
    int client = GetClientOfUserId(userid);

    if (
        client <= 0 ||
        client > MaxClients ||
        !IsClientInGame(client)
    )
    {
        return Plugin_Stop;
    }

    char map[64];
    GetCurrentMap(map, sizeof(map));

    if (!StrEqual(map, "c5m5_bridge", false))
        return Plugin_Stop;

    MapControl_ParishBridgeUseFinaleNow(client);
    return Plugin_Stop;
}
void MapControl_ForceSelectedFinale(int client)
{
    int entity = MapControl_GetTarget(client);

    if (
        entity == -1 ||
        MapControl_GetType(entity) != MapCtrl_Finale
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan trigger_finale."
        );
        return;
    }

    bool accepted = AcceptEntityInput(
        entity,
        "ForceFinaleStart",
        client,
        client
    );

    if (accepted)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Finale: {lightgreen}ForceFinaleStart"
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}trigger_finale menolak ForceFinaleStart."
        );
    }
}
void MapControl_TriggerSelectedEvent(int client)
{
    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected event target tidak sah."
        );
        return;
    }

    MapControlType type = MapControl_GetType(entity);

    if (type == MapCtrl_Finale)
    {
        MapControl_NormalUseSelectedFinale(client);
        return;
    }

    if (type == MapCtrl_Button)
    {
        MapControl_RunInput(client, "Press", "PRESS");
        return;
    }

    if (type == MapCtrl_Relay)
    {
        MapControl_RunInput(client, "Trigger", "TRIGGER");
        return;
    }

    if (type == MapCtrl_CarAlarm)
    {
        MapControl_TriggerCarAlarm(client);
        return;
    }

    if (type == MapCtrl_SecurityAlarm)
    {
        MapControl_TriggerSecurityAlarm(client);
        return;
    }

    if (type == MapCtrl_Trigger)
    {
        if (!MapControl_RunInput(client, "Trigger", "TRIGGER"))
            MapControl_RunInput(client, "Toggle", "TOGGLE");

        return;
    }

    MapControl_RemoteActivate(client);
}

void MapControl_ShowFinaleEventInfo(int client)
{
    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected event target tidak sah."
        );
        return;
    }

    char classname[64];
    char targetname[64];
    char typeName[32];

    GetEntityClassname(entity, classname, sizeof(classname));
    MapControl_GetTargetName(entity, targetname, sizeof(targetname));
    MapControl_GetTypeName(
        MapControl_GetType(entity),
        typeName,
        sizeof(typeName)
    );

    float origin[3];
    EntityManager_GetEntityPosition(entity, origin);

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Event #%d | Type: %s | Class: {blue}%s",
        entity,
        typeName,
        classname
    );

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Name: %s | Origin: {blue}%.1f %.1f %.1f",
        targetname,
        origin[0],
        origin[1],
        origin[2]
    );

    if (MapControl_GetType(entity) == MapCtrl_Finale)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Finale normal action: {lightgreen}USE"
        );
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} ForceFinaleStart: {blue}manual bypass only"
        );
    }
}

void MapControl_GetLegacyTarget(int entity, char[] output, int maxlen)
{
    strcopy(output, maxlen, "-");

    if (entity <= MaxClients || !IsValidEntity(entity))
        return;

    if (HasEntProp(entity, Prop_Data, "m_target"))
    {
        GetEntPropString(
            entity,
            Prop_Data,
            "m_target",
            output,
            maxlen
        );

        if (output[0] == '\0')
            strcopy(output, maxlen, "-");
    }
}

int MapControl_FindRelayByTargetName(const char[] targetname)
{
    if (targetname[0] == '\0' || StrEqual(targetname, "-"))
        return -1;

    int entity = -1;

    while ((entity = FindEntityByClassname(entity, "logic_relay")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        char relayName[64];
        MapControl_GetTargetName(entity, relayName, sizeof(relayName));

        if (StrEqual(relayName, targetname, false))
            return entity;
    }

    return -1;
}

int MapControl_FindNearestRelay(int sourceEntity, float maxDistance)
{
    if (sourceEntity <= MaxClients || !IsValidEntity(sourceEntity))
        return -1;

    float sourcePos[3];
    EntityManager_GetEntityPosition(sourceEntity, sourcePos);

    int entity = -1;
    int best = -1;
    float bestDistance = maxDistance;

    while ((entity = FindEntityByClassname(entity, "logic_relay")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        float relayPos[3];
        EntityManager_GetEntityPosition(entity, relayPos);

        float distance = GetVectorDistance(sourcePos, relayPos);

        if (distance < bestDistance)
        {
            bestDistance = distance;
            best = entity;
        }
    }

    return best;
}

int MapControl_FindRelatedRelay(int button, bool &explicitTarget)
{
    explicitTarget = false;

    if (
        button <= MaxClients ||
        !IsValidEntity(button) ||
        MapControl_GetType(button) != MapCtrl_Button
    )
    {
        return -1;
    }

    char target[64];
    MapControl_GetLegacyTarget(button, target, sizeof(target));

    if (!StrEqual(target, "-"))
    {
        int relay = MapControl_FindRelayByTargetName(target);

        if (relay != -1)
        {
            explicitTarget = true;
            return relay;
        }
    }

    // Hammer OnPressed outputs are not always exposed as a simple runtime
    // property. Nearest relay is only a candidate/hint, not claimed exact.
    return MapControl_FindNearestRelay(button, 512.0);
}

void MapControl_ShowRelatedRelay(int client)
{
    int button = MapControl_GetTarget(client);

    if (
        button == -1 ||
        MapControl_GetType(button) != MapCtrl_Button
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan button/switch."
        );
        return;
    }

    char buttonName[64];
    char legacyTarget[64];

    MapControl_GetTargetName(button, buttonName, sizeof(buttonName));
    MapControl_GetLegacyTarget(button, legacyTarget, sizeof(legacyTarget));

    bool explicitTarget = false;
    int relay = MapControl_FindRelatedRelay(button, explicitTarget);

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Button Name: %s | target: {blue}%s",
        buttonName,
        legacyTarget
    );

    if (relay == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Related logic_relay tidak ditemui."
        );
        return;
    }

    char relayName[64];
    MapControl_GetTargetName(relay, relayName, sizeof(relayName));

    if (explicitTarget)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Related Relay: {lightgreen}%s {default}(explicit target)",
            relayName
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Candidate Relay: {blue}%s {default}(nearest <= 512u)",
            relayName
        );
    }
}

void MapControl_PinRelatedRelay(int client)
{
    int button = MapControl_GetTarget(client);

    if (
        button == -1 ||
        MapControl_GetType(button) != MapCtrl_Button
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan button/switch."
        );
        return;
    }

    bool explicitTarget = false;
    int relay = MapControl_FindRelatedRelay(button, explicitTarget);

    if (relay == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Related relay tidak ditemui."
        );
        return;
    }

    g_iMapControlTargetRef[client] = EntIndexToEntRef(relay);

    if (EntityManager_CanUseGlow(relay))
        EntityManager_ShowActionGlow(relay, true);

    char relayName[64];
    MapControl_GetTargetName(relay, relayName, sizeof(relayName));

    if (explicitTarget)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Related relay dipin: {lightgreen}%s",
            relayName
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Nearest relay dipin: {blue}%s",
            relayName
        );
    }
}

void MapControl_TriggerRelatedRelay(int client)
{
    int button = MapControl_GetTarget(client);

    if (
        button == -1 ||
        MapControl_GetType(button) != MapCtrl_Button
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan button/switch."
        );
        return;
    }

    bool explicitTarget = false;
    int relay = MapControl_FindRelatedRelay(button, explicitTarget);

    if (relay == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Related relay tidak ditemui."
        );
        return;
    }

    bool accepted = AcceptEntityInput(
        relay,
        "Trigger",
        client,
        client
    );

    char relayName[64];
    MapControl_GetTargetName(relay, relayName, sizeof(relayName));

    if (accepted)
    {
        if (explicitTarget)
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Explicit relay triggered: {lightgreen}%s",
                relayName
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Nearest relay triggered: {blue}%s",
                relayName
            );
        }
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Relay %s tidak menerima Trigger.",
            relayName
        );
    }
}

void MapControl_ShowRelayInfo(int client)
{
    int relay = MapControl_GetTarget(client);

    if (
        relay == -1 ||
        MapControl_GetType(relay) != MapCtrl_Relay
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan logic_relay."
        );
        return;
    }

    char targetname[64];
    char legacyTarget[64];

    MapControl_GetTargetName(relay, targetname, sizeof(targetname));
    MapControl_GetLegacyTarget(relay, legacyTarget, sizeof(legacyTarget));

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Relay #%d | Name: {blue}%s",
        relay,
        targetname
    );

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Legacy target: {blue}%s",
        legacyTarget
    );

    if (HasEntProp(relay, Prop_Data, "m_bDisabled"))
    {
        int disabled = GetEntProp(relay, Prop_Data, "m_bDisabled");

        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Relay disabled state: {blue}%d",
            disabled
        );
    }
}

int MapControl_FindNearestSecurityTrigger(int selectedEntity)
{
    if (
        selectedEntity <= MaxClients ||
        !IsValidEntity(selectedEntity)
    )
    {
        return -1;
    }

    // If the selected entity itself is one of our security triggers.
    char selectedClass[64];
    char selectedName[64];

    GetEntityClassname(
        selectedEntity,
        selectedClass,
        sizeof(selectedClass)
    );
    MapControl_GetTargetName(
        selectedEntity,
        selectedName,
        sizeof(selectedName)
    );

    if (
        StrEqual(selectedClass, "trigger_multiple", false) &&
        StrContains(
            selectedName,
            "kirin_security_trigger_",
            false
        ) == 0
    )
    {
        return selectedEntity;
    }

    float sourcePos[3];
    EntityManager_GetEntityPosition(selectedEntity, sourcePos);

    int entity = -1;
    int best = -1;
    float bestDistance = 180.0;

    // Prefer Kirin-named triggers.
    while ((entity = FindEntityByClassname(entity, "trigger_multiple")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        char targetname[64];
        MapControl_GetTargetName(entity, targetname, sizeof(targetname));

        if (
            StrContains(
                targetname,
                "kirin_security_trigger_",
                false
            ) != 0
        )
        {
            continue;
        }

        // Trigger restore v73.68.20 diparent terus ke checkpoint root.
        // Ini lebih tepat daripada bergantung pada nearest-distance sahaja.
        if (EntityManager_GetMoveParentEntity(entity) == selectedEntity)
            return entity;

        float pos[3];
        EntityManager_GetEntityPosition(entity, pos);

        float distance = GetVectorDistance(sourcePos, pos);

        if (distance < bestDistance)
        {
            bestDistance = distance;
            best = entity;
        }
    }

    if (best != -1)
        return best;

    // Compatibility for checkpoints spawned before v73.43:
    // nearest trigger_multiple in the same detector area.
    entity = -1;
    bestDistance = 120.0;

    while ((entity = FindEntityByClassname(entity, "trigger_multiple")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        float pos[3];
        EntityManager_GetEntityPosition(entity, pos);

        float distance = GetVectorDistance(sourcePos, pos);

        if (distance < bestDistance)
        {
            bestDistance = distance;
            best = entity;
        }
    }

    return best;
}

void MapControl_TriggerCarAlarm(int client)
{
    int entity = MapControl_GetTarget(client);

    if (
        entity == -1 ||
        MapControl_GetType(entity) != MapCtrl_CarAlarm
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Target bukan car alarm."
        );
        return;
    }

    // prop_car_alarm tidak reliable bila dipanggil dengan input Use generik.
    // Trigger melalui damage kecil supaya entity menjalankan behavior alarm
    // native yang sama seperti bila kereta alarm benar-benar diganggu.
    SDKHooks_TakeDamage(
        entity,
        client,
        client,
        1.0,
        DMG_BULLET
    );

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Car Alarm: {lightgreen}TRIGGERED"
    );
}

void MapControl_TriggerSecurityAlarm(int client)
{
    int entity = MapControl_GetTarget(client);

    if (
        entity == -1 ||
        MapControl_GetType(entity) != MapCtrl_SecurityAlarm
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan security alarm."
        );
        return;
    }

    char model[PLATFORM_MAX_PATH];

    if (
        EntityManager_GetModelPath(entity, model, sizeof(model)) &&
        StrEqual(
            model,
            "models/props_equipment/securitycheckpoint.mdl",
            false
        )
    )
    {
        int trigger = MapControl_FindNearestSecurityTrigger(entity);

        if (trigger == -1)
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} {red}Security trigger tidak ditemui."
            );
            return;
        }

        // Reuse the existing Kirin security-checkpoint alarm logic:
        // beep + Kirin metal track + horde + cooldown.
        SecurityCheckpoint_TriggerAlarm(trigger, client);
        return;
    }

    // Custom-map alarm/door entity: preserve whatever input it exposes.
    if (!MapControl_RunInput(client, "Trigger", "TRIGGER"))
        MapControl_RunInput(client, "Use", "USE");
}

void MapControl_ResetSecurityAlarm(int client)
{
    int entity = MapControl_GetTarget(client);

    if (
        entity == -1 ||
        MapControl_GetType(entity) != MapCtrl_SecurityAlarm
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan security alarm."
        );
        return;
    }

    char model[PLATFORM_MAX_PATH];

    if (
        !EntityManager_GetModelPath(entity, model, sizeof(model)) ||
        !StrEqual(
            model,
            "models/props_equipment/securitycheckpoint.mdl",
            false
        )
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Reset khas untuk Kirin Security Checkpoint."
        );
        return;
    }

    int trigger = MapControl_FindNearestSecurityTrigger(entity);

    if (trigger == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Security trigger tidak ditemui."
        );
        return;
    }

    StopSound(
        trigger,
        SNDCHAN_STATIC,
        KIRIN_SECURITY_MUSIC
    );

    if (trigger >= 0 && trigger < 2048)
        g_bSecurityAlarm[trigger] = false;

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Security alarm: {lightgreen}RESET"
    );
}

void MapControl_CheckpointUse(int client)
{
    int entity = MapControl_GetTarget(client);

    if (
        entity == -1 ||
        MapControl_GetType(entity) != MapCtrl_Checkpoint
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan checkpoint door."
        );
        return;
    }

    // Checkpoint doors have their own unlock sequence on some maps.
    // A remote USE preserves that behavior better than forcing state first.
    bool accepted = AcceptEntityInput(entity, "Use", client, client);

    if (accepted)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Checkpoint Remote USE: {lightgreen}OK"
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Checkpoint door tidak menerima USE."
        );
    }
}

void MapControl_CheckpointUnlockOpen(int client)
{
    int entity = MapControl_GetTarget(client);

    if (
        entity == -1 ||
        MapControl_GetType(entity) != MapCtrl_Checkpoint
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan checkpoint door."
        );
        return;
    }

    AcceptEntityInput(entity, "Unlock", client, client);
    AcceptEntityInput(entity, "Open", client, client);

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Checkpoint: {lightgreen}UNLOCK + OPEN"
    );
}

void MapControl_CheckpointCloseLock(int client)
{
    int entity = MapControl_GetTarget(client);

    if (
        entity == -1 ||
        MapControl_GetType(entity) != MapCtrl_Checkpoint
    )
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Selected target bukan checkpoint door."
        );
        return;
    }

    AcceptEntityInput(entity, "Close", client, client);
    AcceptEntityInput(entity, "Lock", client, client);

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Checkpoint: {lightgreen}CLOSE + LOCK"
    );
}
void MapControl_MoveElevatorFloor(int client, const char[] floorName)
{
    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Tiada selected elevator."
        );
        return;
    }

    char classname[64];
    GetEntityClassname(entity, classname, sizeof(classname));

    if (!StrEqual(classname, "func_elevator", false))
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}MoveToFloor khas untuk func_elevator."
        );
        return;
    }

    SetVariantString(floorName);

    bool accepted = AcceptEntityInput(
        entity,
        "MoveToFloor",
        client,
        client
    );

    if (accepted)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} MoveToFloor: {lightgreen}%s",
            floorName
        );
    }
    else
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Floor '%s' tidak diterima map ini.",
            floorName
        );
    }
}

void MapControl_RemoteActivate(int client)
{
    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Target sudah tidak sah."
        );
        return;
    }

    MapControlType type = MapControl_GetType(entity);

    // Finale must preserve normal map I/O. ForceFinaleStart is now only an
    // explicit bypass action in the Finale menu.
    if (type == MapCtrl_Finale)
    {
        MapControl_NormalUseSelectedFinale(client);
        return;
    }

    // Try the entity's normal Use input first.
    if (AcceptEntityInput(entity, "Use", client, client))
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Remote USE: {lightgreen}OK"
        );
        return;
    }

    // If the class does not expose Use as an input, use the most natural
    // remote equivalent for that entity type.
    if (type == MapCtrl_Checkpoint)
        MapControl_CheckpointUse(client);
    else if (type == MapCtrl_Door)
        MapControl_RunInput(client, "Toggle", "TOGGLE");
    else if (type == MapCtrl_Button)
        MapControl_RunInput(client, "Press", "PRESS");
    else if (type == MapCtrl_Relay)
        MapControl_RunInput(client, "Trigger", "TRIGGER");
    else if (type == MapCtrl_Mover)
    {
        char classname[64];
        GetEntityClassname(entity, classname, sizeof(classname));

        if (
            StrContains(classname, "tracktrain", false) != -1 ||
            StrEqual(classname, "func_train", false)
        )
        {
            MapControl_RunInput(client, "StartForward", "START FORWARD");
        }
        else
        {
            MapControl_RunInput(client, "Toggle", "TOGGLE");
        }
    }
    else if (type == MapCtrl_CarAlarm)
        MapControl_TriggerCarAlarm(client);
    else if (type == MapCtrl_SecurityAlarm)
        MapControl_TriggerSecurityAlarm(client);
    else
        MapControl_RunInput(client, "Toggle", "TOGGLE");
}

void MapControl_ShowInfo(int client)
{
    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} {red}Target sudah tidak sah."
        );
        return;
    }

    char classname[64];
    char typeName[32];
    char targetname[64];
    char model[PLATFORM_MAX_PATH];

    GetEntityClassname(entity, classname, sizeof(classname));
    MapControl_GetTypeName(
        MapControl_GetType(entity),
        typeName,
        sizeof(typeName)
    );
    MapControl_GetTargetName(entity, targetname, sizeof(targetname));

    if (!EntityManager_GetModelPath(entity, model, sizeof(model)))
        strcopy(model, sizeof(model), "<none>");

    float origin[3];
    EntityManager_GetEntityPosition(entity, origin);

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} #%d | Type: %s | Class: {blue}%s",
        entity,
        typeName,
        classname
    );

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Name: %s | Model: {blue}%s",
        targetname,
        model
    );

    CPrintToChat(
        client,
        "{olive}[MapCtrl]{default} Origin: {blue}%.1f %.1f %.1f",
        origin[0],
        origin[1],
        origin[2]
    );

    if (MapControl_GetType(entity) == MapCtrl_Button)
    {
        char legacyTarget[64];
        MapControl_GetLegacyTarget(
            entity,
            legacyTarget,
            sizeof(legacyTarget)
        );

        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Button target: {blue}%s",
            legacyTarget
        );

        bool explicitTarget = false;
        int relay = MapControl_FindRelatedRelay(entity, explicitTarget);

        if (relay != -1)
        {
            char relayName[64];
            MapControl_GetTargetName(
                relay,
                relayName,
                sizeof(relayName)
            );

            if (explicitTarget)
            {
                CPrintToChat(
                    client,
                    "{olive}[MapCtrl]{default} Related Relay: {lightgreen}%s",
                    relayName
                );
            }
            else
            {
                CPrintToChat(
                    client,
                    "{olive}[MapCtrl]{default} Nearby Relay Candidate: {blue}%s",
                    relayName
                );
            }
        }
    }
    else if (MapControl_GetType(entity) == MapCtrl_Relay)
    {
        char legacyTarget[64];
        MapControl_GetLegacyTarget(
            entity,
            legacyTarget,
            sizeof(legacyTarget)
        );

        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Relay target: {blue}%s",
            legacyTarget
        );
    }

    if (MapControl_GetType(entity) == MapCtrl_Finale)
    {
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} Finale Input: {lightgreen}Use {default}(normal)"
        );
        CPrintToChat(
            client,
            "{olive}[MapCtrl]{default} ForceFinaleStart: {blue}bypass"
        );
    }

    if (MapControl_GetType(entity) == MapCtrl_Checkpoint)
    {
        if (HasEntProp(entity, Prop_Send, "m_eDoorState"))
        {
            int state = GetEntProp(entity, Prop_Send, "m_eDoorState");

            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Checkpoint Door State: {blue}%d",
                state
            );
        }

        if (HasEntProp(entity, Prop_Data, "m_hasUnlockSequence"))
        {
            int sequence = GetEntProp(
                entity,
                Prop_Data,
                "m_hasUnlockSequence"
            );

            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Unlock Sequence: {blue}%d",
                sequence
            );
        }
    }
}

// -----------------------------------------------------------------------------
// 14. PRESET BUILDER LOGIC
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// 12. ENTITY MANAGER LOGIC
// -----------------------------------------------------------------------------


bool EntityManager_GetModelPath(int entity, char[] model, int maxlen)
{
    model[0] = '\0';

    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    if (HasEntProp(entity, Prop_Data, "m_ModelName"))
        GetEntPropString(entity, Prop_Data, "m_ModelName", model, maxlen);
    else if (HasEntProp(entity, Prop_Send, "m_ModelName"))
        GetEntPropString(entity, Prop_Send, "m_ModelName", model, maxlen);

    return (model[0] != '\0');
}


void EntityManager_GetEntityPosition(int entity, float pos[3])
{
    pos[0] = 0.0;
    pos[1] = 0.0;
    pos[2] = 0.0;

    if (HasEntProp(entity, Prop_Send, "m_vecOrigin"))
        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", pos);
    else if (HasEntProp(entity, Prop_Data, "m_vecOrigin"))
        GetEntPropVector(entity, Prop_Data, "m_vecOrigin", pos);
}


int EntityManager_GetMoveParentEntity(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return -1;

    if (HasEntProp(entity, Prop_Data, "m_hMoveParent"))
        return GetEntPropEnt(entity, Prop_Data, "m_hMoveParent");

    if (HasEntProp(entity, Prop_Send, "m_hMoveParent"))
        return GetEntPropEnt(entity, Prop_Send, "m_hMoveParent");

    return -1;
}


int EntityManager_PackGlowColor(int red, int green, int blue)
{
    return red | (green << 8) | (blue << 16);
}

bool EntityManager_CanUseGlow(int entity)
{
    if (entity <= MaxClients || !IsValidEntity(entity))
        return false;

    return (
        HasEntProp(entity, Prop_Send, "m_iGlowType") &&
        HasEntProp(entity, Prop_Send, "m_glowColorOverride")
    );
}

void EntityManager_ShowActionGlow(int entity, bool isMove)
{
    if (!EntityManager_CanUseGlow(entity))
        return;

    if (entity < 0 || entity >= 2048)
        return;

    int entRef = EntIndexToEntRef(entity);

    // Kalau entity index sudah dipakai entity baru, jangan warisi snapshot
    // glow milik entity lama.
    if (
        g_bEntityActionGlowSaved[entity] &&
        g_iEntityActionGlowRef[entity] != entRef
    )
    {
        if (g_hEntityActionGlowTimer[entity] != null)
        {
            KillTimer(g_hEntityActionGlowTimer[entity]);
            g_hEntityActionGlowTimer[entity] = null;
        }

        g_bEntityActionGlowSaved[entity] = false;
        g_iEntityActionGlowRef[entity] = INVALID_ENT_REFERENCE;
    }

    // Simpan state glow asal sekali sahaja. Kalau user tekan rotate/move
    // berkali-kali, timer cuma di-refresh dan akhirnya restore state asal.
    if (!g_bEntityActionGlowSaved[entity])
    {
        g_iEntityActionGlowOldType[entity] =
            GetEntProp(entity, Prop_Send, "m_iGlowType");

        g_iEntityActionGlowOldColor[entity] =
            GetEntProp(entity, Prop_Send, "m_glowColorOverride");

        if (HasEntProp(entity, Prop_Send, "m_nGlowRange"))
        {
            g_iEntityActionGlowOldRange[entity] =
                GetEntProp(entity, Prop_Send, "m_nGlowRange");
        }
        else
        {
            g_iEntityActionGlowOldRange[entity] = 0;
        }

        g_iEntityActionGlowRef[entity] = entRef;
        g_bEntityActionGlowSaved[entity] = true;
    }

    if (g_hEntityActionGlowTimer[entity] != null)
    {
        KillTimer(g_hEntityActionGlowTimer[entity]);
        g_hEntityActionGlowTimer[entity] = null;
    }

    // Dua warna berlainan supaya terus nampak action yang sedang dibuat:
    // MOVE   = cyan/blue
    // ROTATE = orange
    int glowColor = isMove
        ? EntityManager_PackGlowColor(0, 170, 255)
        : EntityManager_PackGlowColor(255, 128, 0);

    SetEntProp(entity, Prop_Send, "m_iGlowType", 3);
    SetEntProp(entity, Prop_Send, "m_glowColorOverride", glowColor);

    if (HasEntProp(entity, Prop_Send, "m_nGlowRange"))
        SetEntProp(entity, Prop_Send, "m_nGlowRange", 0);

    DataPack pack = new DataPack();
    pack.WriteCell(entRef);
    pack.WriteCell(entity);

    g_hEntityActionGlowTimer[entity] = CreateTimer(
        1.8,
        Timer_EntityManagerRestoreActionGlow,
        pack,
        TIMER_FLAG_NO_MAPCHANGE | TIMER_DATA_HNDL_CLOSE
    );
}

public Action Timer_EntityManagerRestoreActionGlow(Handle timer, any data)
{
    DataPack pack = view_as<DataPack>(data);
    pack.Reset();

    int entRef = pack.ReadCell();
    int oldIndex = pack.ReadCell();

    if (oldIndex < 0 || oldIndex >= 2048)
        return Plugin_Stop;

    // Abaikan timer lama kalau action baru sudah menggantikannya.
    if (g_hEntityActionGlowTimer[oldIndex] != timer)
        return Plugin_Stop;

    g_hEntityActionGlowTimer[oldIndex] = null;

    int entity = EntRefToEntIndex(entRef);

    if (
        entity != INVALID_ENT_REFERENCE &&
        entity == oldIndex &&
        IsValidEntity(entity) &&
        g_bEntityActionGlowSaved[oldIndex] &&
        g_iEntityActionGlowRef[oldIndex] == entRef &&
        EntityManager_CanUseGlow(entity)
    )
    {
        SetEntProp(
            entity,
            Prop_Send,
            "m_iGlowType",
            g_iEntityActionGlowOldType[oldIndex]
        );

        SetEntProp(
            entity,
            Prop_Send,
            "m_glowColorOverride",
            g_iEntityActionGlowOldColor[oldIndex]
        );

        if (HasEntProp(entity, Prop_Send, "m_nGlowRange"))
        {
            SetEntProp(
                entity,
                Prop_Send,
                "m_nGlowRange",
                g_iEntityActionGlowOldRange[oldIndex]
            );
        }
    }

    g_bEntityActionGlowSaved[oldIndex] = false;
    g_iEntityActionGlowRef[oldIndex] = INVALID_ENT_REFERENCE;

    return Plugin_Stop;
}
