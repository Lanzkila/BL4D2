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

int SafezoneCoreMaskBit(int mode)
{
    if (mode >= 1 && mode <= 16)
        return 1 << (mode - 1);
    if (mode >= 17 && mode <= SAFEZONE_CORE_MAX_MODE)
        return 1 << (mode - 17);
    return 0;
}

bool SafezoneCoreEnabledInMasks(int mode, int maskA, int maskB)
{
    if (!SafezoneCoreModeValid(mode) || mode == 0)
        return false;

    int bit = SafezoneCoreMaskBit(mode);
    if (mode <= 16)
        return (maskA & bit) != 0;
    return (maskB & bit) != 0;
}

bool SafezoneCoreEnabled(int mode)
{
    if (mode == 0)
        return g_iSafezoneCoreMaskA == 0 && g_iSafezoneCoreMaskB == 0;
    return SafezoneCoreEnabledInMasks(mode, g_iSafezoneCoreMaskA, g_iSafezoneCoreMaskB);
}

int SafezoneCoreCountFromMasks(int maskA, int maskB)
{
    int count = 0;
    for (int mode = 1; mode <= SAFEZONE_CORE_MAX_MODE; mode++)
    {
        if (mode == 26)
            continue;
        if (SafezoneCoreEnabledInMasks(mode, maskA, maskB))
            count++;
    }
    return count;
}

int SafezoneCoreCount()
{
    return SafezoneCoreCountFromMasks(g_iSafezoneCoreMaskA, g_iSafezoneCoreMaskB);
}

int SafezoneCoreFirstEnabled()
{
    for (int mode = 1; mode <= SAFEZONE_CORE_MAX_MODE; mode++)
    {
        if (mode == 26)
            continue;
        if (SafezoneCoreEnabled(mode))
            return mode;
    }
    return 0;
}

void SafezoneCoreSetEnabledRaw(int mode, bool enabled)
{
    if (!SafezoneCoreModeValid(mode) || mode == 0)
        return;

    int bit = SafezoneCoreMaskBit(mode);
    if (mode <= 16)
    {
        if (enabled) g_iSafezoneCoreMaskA |= bit;
        else g_iSafezoneCoreMaskA &= ~bit;
    }
    else
    {
        if (enabled) g_iSafezoneCoreMaskB |= bit;
        else g_iSafezoneCoreMaskB &= ~bit;
    }
}

void SafezoneCoreSetSingleRaw(int mode)
{
    g_iSafezoneCoreMaskA = 0;
    g_iSafezoneCoreMaskB = 0;
    g_iSafezoneMode = 0;

    if (SafezoneCoreModeValid(mode) && mode > 0)
    {
        SafezoneCoreSetEnabledRaw(mode, true);
        g_iSafezoneMode = mode;
    }
}

void SafezoneCoreSyncLegacyPrimary()
{
    if (g_iSafezoneMode > 0 && SafezoneCoreEnabled(g_iSafezoneMode))
        return;
    g_iSafezoneMode = SafezoneCoreFirstEnabled();
}

void SafezoneCoreSetMasksRaw(int maskA, int maskB, int preferredPrimary)
{
    g_iSafezoneCoreMaskA = 0;
    g_iSafezoneCoreMaskB = 0;

    // Rebuild only from valid IDs and cap corrupted/old data at the runtime max.
    int count = 0;
    if (preferredPrimary > 0 && SafezoneCoreEnabledInMasks(preferredPrimary, maskA, maskB))
    {
        SafezoneCoreSetEnabledRaw(preferredPrimary, true);
        count++;
    }

    for (int mode = 1; mode <= SAFEZONE_CORE_MAX_MODE && count < SAFEZONE_MULTI_CORE_MAX; mode++)
    {
        if (mode == 26 || mode == preferredPrimary)
            continue;
        if (!SafezoneCoreEnabledInMasks(mode, maskA, maskB))
            continue;
        SafezoneCoreSetEnabledRaw(mode, true);
        count++;
    }

    // Backward-compatible snapshots have no masks: derive one from Field_Core.
    if (count == 0 && SafezoneCoreModeValid(preferredPrimary) && preferredPrimary > 0)
        SafezoneCoreSetEnabledRaw(preferredPrimary, true);

    g_iSafezoneMode = preferredPrimary;
    SafezoneCoreSyncLegacyPrimary();
}

bool SafezoneCoreAnyEnabledRange(int first, int last)
{
    for (int mode = first; mode <= last; mode++)
    {
        if (SafezoneCoreEnabled(mode))
            return true;
    }
    return false;
}

int SafezoneCoreFindConflict(int mode)
{
    // Movement cores each own the target velocity/position. Keep only one of
    // these active so one core cannot silently overwrite another in the same tick.
    if (mode == 2 || mode == 15 || mode == 16 || mode == 28 || mode == 33)
    {
        if (mode != 2  && SafezoneCoreEnabled(2))  return 2;
        if (mode != 15 && SafezoneCoreEnabled(15)) return 15;
        if (mode != 16 && SafezoneCoreEnabled(16)) return 16;
        if (mode != 28 && SafezoneCoreEnabled(28)) return 28;
        if (mode != 33 && SafezoneCoreEnabled(33)) return 33;
    }

    // Freeze conflicts with hard movement/stagger controls. Damage, support,
    // status and utility cores can still be stacked with Freeze normally.
    if (mode == 8)
    {
        if (SafezoneCoreEnabled(2))  return 2;
        if (SafezoneCoreEnabled(9))  return 9;
        if (SafezoneCoreEnabled(15)) return 15;
        if (SafezoneCoreEnabled(16)) return 16;
        if (SafezoneCoreEnabled(28)) return 28;
        if (SafezoneCoreEnabled(33)) return 33;
    }
    else if ((mode == 2 || mode == 9 || mode == 15 || mode == 16 || mode == 28 || mode == 33) && SafezoneCoreEnabled(8))
    {
        return 8;
    }

    return 0;
}

void SafezoneGetCoreStatusLabel(char[] output, int maxlen)
{
    int count = SafezoneCoreCount();
    if (count <= 0)
    {
        strcopy(output, maxlen, "None");
        return;
    }

    SafezoneCoreSyncLegacyPrimary();
    char name[48];
    SafezoneGetCoreModeName(g_iSafezoneMode, name, sizeof(name));
    if (count == 1)
        strcopy(output, maxlen, name);
    else
        Format(output, maxlen, "%s+%d", name, count - 1);
}

void SafezoneGetCoreList(char[] output, int maxlen)
{
    output[0] = '\0';
    char name[48];
    int count = 0;
    for (int mode = 1; mode <= SAFEZONE_CORE_MAX_MODE; mode++)
    {
        if (mode == 26 || !SafezoneCoreEnabled(mode))
            continue;
        SafezoneGetCoreModeName(mode, name, sizeof(name));
        if (count > 0)
            StrCat(output, maxlen, ", ");
        StrCat(output, maxlen, name);
        count++;
    }
    if (count == 0)
        strcopy(output, maxlen, "None");
}

void SafezoneSnapshotSetSingleCore(int snapshot[SafezoneField_Count], int core)
{
    snapshot[Field_CoreMaskA] = 0;
    snapshot[Field_CoreMaskB] = 0;
    if (!SafezoneCoreModeValid(core) || core <= 0)
        return;

    int bit = SafezoneCoreMaskBit(core);
    if (core <= 16) snapshot[Field_CoreMaskA] = bit;
    else snapshot[Field_CoreMaskB] = bit;
}

void SafezoneSnapshotNormalizeCoreMasks(int snapshot[SafezoneField_Count])
{
    int maskA = snapshot[Field_CoreMaskA];
    int maskB = snapshot[Field_CoreMaskB];
    int primary = snapshot[Field_Core];

    // Sanitize using the same runtime rules, then copy the safe result back.
    int oldA = g_iSafezoneCoreMaskA;
    int oldB = g_iSafezoneCoreMaskB;
    int oldPrimary = g_iSafezoneMode;

    SafezoneCoreSetMasksRaw(maskA, maskB, primary);
    snapshot[Field_CoreMaskA] = g_iSafezoneCoreMaskA;
    snapshot[Field_CoreMaskB] = g_iSafezoneCoreMaskB;
    snapshot[Field_Core] = g_iSafezoneMode;

    g_iSafezoneCoreMaskA = oldA;
    g_iSafezoneCoreMaskB = oldB;
    g_iSafezoneMode = oldPrimary;
}

void SafezoneSnapshotGetCoreLabel(const int snapshot[SafezoneField_Count], char[] output, int maxlen)
{
    int maskA = snapshot[Field_CoreMaskA];
    int maskB = snapshot[Field_CoreMaskB];
    int primary = snapshot[Field_Core];
    int count = SafezoneCoreCountFromMasks(maskA, maskB);

    if (count == 0 && primary > 0)
        count = 1;
    if (count <= 0)
    {
        strcopy(output, maxlen, "None");
        return;
    }

    if (!SafezoneCoreEnabledInMasks(primary, maskA, maskB))
    {
        primary = 0;
        for (int mode = 1; mode <= SAFEZONE_CORE_MAX_MODE; mode++)
        {
            if (mode != 26 && SafezoneCoreEnabledInMasks(mode, maskA, maskB))
            {
                primary = mode;
                break;
            }
        }
    }
    if (primary <= 0)
        primary = snapshot[Field_Core];

    char name[48];
    SafezoneGetCoreModeName(primary, name, sizeof(name));
    if (count == 1)
        strcopy(output, maxlen, name);
    else
        Format(output, maxlen, "%s+%d", name, count - 1);
}

void SafezoneGetCoreModeName(int mode, char[] output, int maxlen)
{
    switch (mode)
    {
        case 1: strcopy(output, maxlen, "Fire");
        case 2: strcopy(output, maxlen, "Push");
        case 3: strcopy(output, maxlen, "Eliminate");
        case 4: strcopy(output, maxlen, "Holy");
        case 5: strcopy(output, maxlen, "Regen");
        case 6: strcopy(output, maxlen, "Unlimited Ammo");
        case 7: strcopy(output, maxlen, "Barrier");
        case 8: strcopy(output, maxlen, "Freeze");
        case 9: strcopy(output, maxlen, "Stagger");
        case 10: strcopy(output, maxlen, "Vomit");
        case 11: strcopy(output, maxlen, "Damage Field");
        case 12: strcopy(output, maxlen, "Acid Field");
        case 13: strcopy(output, maxlen, "Electric Shock");
        case 14: strcopy(output, maxlen, "Explosive Pulse");
        case 15: strcopy(output, maxlen, "Gravity Well");
        case 16: strcopy(output, maxlen, "Banish");
        case 17: strcopy(output, maxlen, "Infection Spawn Lock");
        case 18: strcopy(output, maxlen, "Ability Jammer");
        case 19: strcopy(output, maxlen, "Common Purge");
        case 20: strcopy(output, maxlen, "Boss Breaker");
        case 21: strcopy(output, maxlen, "Vulnerability Field");
        case 22: strcopy(output, maxlen, "Lifesteal Field");
        case 23: strcopy(output, maxlen, "Armor Core");
        case 24: strcopy(output, maxlen, "Cleanse Core");
        case 25: strcopy(output, maxlen, "Revival Core");
        case 27: strcopy(output, maxlen, "Stealth Core");
        case 28: strcopy(output, maxlen, "Containment Core");
        case 29: strcopy(output, maxlen, "Time Warp");
        case 30: strcopy(output, maxlen, "Boundary Mine");
        case 31: strcopy(output, maxlen, "Mark of Death");
        case 32: strcopy(output, maxlen, "Supply Magnet");
        case 33: strcopy(output, maxlen, "Directional Wind");
        case 34: strcopy(output, maxlen, "Integrity Siphon");
        case 35: strcopy(output, maxlen, "Chain Lightning");
        default: strcopy(output, maxlen, "None");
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
        case 53: strcopy(output, maxlen, "Obelisk Safezone");
        case 54: strcopy(output, maxlen, "Phantom Safezone");
        case 55: strcopy(output, maxlen, "Rift Safezone");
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
        g_iSafezoneCoreCorrosionStacks[entity] = 0;
        g_fSafezoneCoreCorrosionLast[entity] = 0.0;
        g_iSafezoneCoreVulnerabilityHits[entity] = 0;
        g_fSafezoneCoreCommonPurgeAt[entity] = 0.0;
        g_fSafezoneCoreStaggerReady[entity] = 0.0;
        g_fSafezoneCoreVomitReady[entity] = 0.0;
        g_iSafezoneCoreCorrosionStacks[entity] = 0;
        g_fSafezoneCoreCorrosionLast[entity] = 0.0;
        g_iSafezoneCoreVulnerabilityHits[entity] = 0;
        g_fSafezoneCoreCommonPurgeAt[entity] = 0.0;
        g_fSafezoneCoreStaggerReady[entity] = 0.0;
        g_fSafezoneCoreVomitReady[entity] = 0.0;
        g_fSafezoneSpecialMineReady[entity] = 0.0;
        g_bSafezoneSpecialMineInside[entity] = false;
    }

    g_fSafezoneCoreNextPulse = 0.0;
    g_fSafezoneCoreNextChain = 0.0;
    g_fSafezoneCoreNextMagnet = 0.0;
}

void SafezoneCoreRestoreStealthOnly(int client)
{
    if (client < 1 || client > MaxClients)
        return;
    if (IsClientInGame(client) && g_bSafezoneCoreNoTargetApplied[client] && !g_bSafezoneCoreNoTargetWasSet[client])
    {
        int flags = GetEntityFlags(client);
        SetEntityFlags(client, flags & ~FL_NOTARGET);
    }
    g_bSafezoneCoreNoTargetApplied[client] = false;
    g_bSafezoneCoreNoTargetWasSet[client] = false;
}

void SafezoneCoreRestoreTimeWarpOnly(int client)
{
    if (client < 1 || client > MaxClients)
        return;
    if (IsClientInGame(client) && g_bSafezoneCoreSpeedApplied[client] && HasEntProp(client, Prop_Send, "m_flLaggedMovementValue"))
    {
        float current = GetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue");
        if (FloatAbs(current - g_fSafezoneCoreAppliedSpeed[client]) <= 0.06)
        {
            float restore = g_fSafezoneCorePreviousSpeed[client];
            if (restore <= 0.0) restore = 1.0;
            SetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue", restore);
        }
    }
    g_bSafezoneCoreSpeedApplied[client] = false;
    g_fSafezoneCorePreviousSpeed[client] = 1.0;
    g_fSafezoneCoreAppliedSpeed[client] = 1.0;
}

void SafezoneResetCoreModeRuntime(int mode)
{
    if (mode == 8)
    {
        for (int client = 1; client <= MaxClients; client++)
        {
            if (IsClientInGame(client) && g_bSafezoneFrozen[client])
                SetEntityMoveType(client, view_as<MoveType>(g_iSafezonePreviousMoveType[client]));
            g_bSafezoneFrozen[client] = false;
        }
    }
    else if (mode == 23)
    {
        for (int client = 1; client <= MaxClients; client++)
        {
            g_fSafezoneCoreArmor[client] = 0.0;
            g_bSafezoneCoreArmorInitialized[client] = false;
        }
    }
    else if (mode == 25)
    {
        for (int client = 1; client <= MaxClients; client++)
            g_fSafezoneCoreReviveAt[client] = 0.0;
    }
    else if (mode == 27)
    {
        for (int client = 1; client <= MaxClients; client++)
            SafezoneCoreRestoreStealthOnly(client);
    }
    else if (mode == 29)
    {
        for (int client = 1; client <= MaxClients; client++)
            SafezoneCoreRestoreTimeWarpOnly(client);
    }

    for (int entity = 0; entity < SAFEZONE_ENTITY_LIMIT; entity++)
    {
        if (mode == 9)  g_fSafezoneCoreStaggerReady[entity] = 0.0;
        if (mode == 10) g_fSafezoneCoreVomitReady[entity] = 0.0;
        if (mode == 12)
        {
            g_iSafezoneCoreCorrosionStacks[entity] = 0;
            g_fSafezoneCoreCorrosionLast[entity] = 0.0;
        }
        if (mode == 19) g_fSafezoneCoreCommonPurgeAt[entity] = 0.0;
        if (mode == 21) g_iSafezoneCoreVulnerabilityHits[entity] = 0;
        if (mode == 28) g_bSafezoneCoreContained[entity] = false;
        if (mode == 30)
        {
            g_bSafezoneCoreWasInside[entity] = false;
            g_fSafezoneCoreBoundaryReady[entity] = 0.0;
        }
        if (mode == 31) g_fSafezoneCoreMarkedAt[entity] = 0.0;
    }

    if (mode == 14) g_fSafezoneCoreNextPulse = 0.0;
    if (mode == 32) g_fSafezoneCoreNextMagnet = 0.0;
    if (mode == 35) g_fSafezoneCoreNextChain = 0.0;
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
    SafezoneForceStopRuntimeTimers();
    SafezoneRemoveDamageHooks();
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
    SafezoneCoreSetSingleRaw(0);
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
            SafezoneCoreSetSingleRaw(4);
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
            SafezoneCoreSetSingleRaw(2);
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
            SafezoneCoreSetSingleRaw(7);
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
            SafezoneCoreSetSingleRaw(7);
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
            SafezoneCoreSetSingleRaw(2);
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
            SafezoneCoreSetSingleRaw(1);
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
            SafezoneCoreSetSingleRaw(7);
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
            SafezoneCoreSetSingleRaw(7);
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
            SafezoneCoreSetSingleRaw(7);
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
            SafezoneCoreSetSingleRaw(7);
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
            SafezoneCoreSetSingleRaw(0);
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
            SafezoneCoreSetSingleRaw(0);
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
            SafezoneCoreSetSingleRaw(0);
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
            SafezoneCoreSetSingleRaw(2);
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
            SafezoneCoreSetSingleRaw(0);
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
            SafezoneCoreSetSingleRaw(7);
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
    SafezoneCoreSetSingleRaw(core);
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
        case 53: SafezoneSpecialSetProfile(0, SZFX_CHARGE | SZFX_RECOVERY | SZFX_PROJECTILE_SHIELD | SZFX_BOUNDARY_ALARM | SZFX_HEALING_LINK, 260.0, 420.0, 0.0, 325.0, 6);
        case 54: SafezoneSpecialSetProfile(27, SZFX_DAMAGE_SHIELD | SZFX_ANTI_PIN | SZFX_RECOVERY | SZFX_EXIT_SPRINT, 300.0, 420.0, 0.0, 250.0, 3);
        case 55: SafezoneSpecialSetProfile(0, SZFX_ANTI_PIN | SZFX_RECOVERY | SZFX_EXIT_SPRINT | SZFX_BOUNDARY_ALARM, 280.0, 400.0, 0.0, 300.0, 4);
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
        else if (effect == SZFX_REVERSE && SafezoneCoreEnabled(3))
        {
            SafezoneResetCoreRuntime();
            SafezoneCoreSetEnabledRaw(3, false);
            SafezoneCoreSyncLegacyPrimary();
        }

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

void SafezoneSetEventHooks(bool enable)
{
    if (enable == g_bSafezoneEventsHooked)
        return;

    if (enable)
    {
        HookEvent("weapon_fire", Event_SafezoneSpecialWeaponFire, EventHookMode_Post);
        HookEvent("weapon_reload", Event_SafezoneQuickReload, EventHookMode_Post);
        HookEvent("player_death", Event_SafezoneKillChargePlayer, EventHookMode_Post);
        HookEvent("infected_death", Event_SafezoneKillChargeCommon, EventHookMode_Post);
        HookEvent("witch_killed", Event_SafezoneKillChargeWitch, EventHookMode_Post);
        HookEvent("heal_success", Event_SafezoneHealingLink, EventHookMode_Post);
        HookEvent("revive_success", Event_SafezoneHealingLink, EventHookMode_Post);
        HookEvent("revive_begin", Event_SafezoneFastReviveBegin, EventHookMode_Post);
        HookEvent("revive_end", Event_SafezoneFastReviveEnd, EventHookMode_Post);
        HookEvent("finale_start", Event_SafezoneSpecialFinale, EventHookMode_PostNoCopy);
        HookEvent("finale_escape_start", Event_SafezoneSpecialFinale, EventHookMode_PostNoCopy);
        HookEvent("finale_vehicle_ready", Event_SafezoneSpecialFinale, EventHookMode_PostNoCopy);
        g_bSafezoneEventsHooked = true;
    }
    else
    {
        UnhookEvent("weapon_fire", Event_SafezoneSpecialWeaponFire);
        UnhookEvent("weapon_reload", Event_SafezoneQuickReload);
        UnhookEvent("player_death", Event_SafezoneKillChargePlayer);
        UnhookEvent("infected_death", Event_SafezoneKillChargeCommon);
        UnhookEvent("witch_killed", Event_SafezoneKillChargeWitch);
        UnhookEvent("heal_success", Event_SafezoneHealingLink);
        UnhookEvent("revive_success", Event_SafezoneHealingLink);
        UnhookEvent("revive_begin", Event_SafezoneFastReviveBegin);
        UnhookEvent("revive_end", Event_SafezoneFastReviveEnd);
        UnhookEvent("finale_start", Event_SafezoneSpecialFinale);
        UnhookEvent("finale_escape_start", Event_SafezoneSpecialFinale);
        UnhookEvent("finale_vehicle_ready", Event_SafezoneSpecialFinale);
        g_bSafezoneEventsHooked = false;
    }
}

void SafezoneEnsureRuntimeTimers()
{
    g_bSafezoneRuntimeAwake = true;
    SafezoneSetEventHooks(true);

    if (g_hSafezoneCheckRuntimeTimer == null)
        g_hSafezoneCheckRuntimeTimer = CreateTimer(0.1, Timer_SafeZoneCheck, 0, TIMER_REPEAT);
    if (g_hSafezoneVisualRuntimeTimer == null)
        g_hSafezoneVisualRuntimeTimer = CreateTimer(1.0, Timer_VisualEffects, 0, TIMER_REPEAT);
    if (g_hSafezoneHealRuntimeTimer == null)
        g_hSafezoneHealRuntimeTimer = CreateTimer(1.0, Timer_HealPlayers, 0, TIMER_REPEAT);
}

void SafezoneRequestRuntimeSleep()
{
    SafezoneClearFireworks();
    // Do not delete a timer from inside its own callback. Each worker sees this
    // flag on its next tick, nulls its own handle, and returns Plugin_Stop.
    g_bSafezoneRuntimeAwake = false;
    SafezoneSetEventHooks(false);
}

void SafezoneForceStopRuntimeTimers()
{
    SafezoneClearFireworks();
    g_bSafezoneRuntimeAwake = false;
    SafezoneSetEventHooks(false);

    if (g_hSafezoneCheckRuntimeTimer != null)
    {
        delete g_hSafezoneCheckRuntimeTimer;
        g_hSafezoneCheckRuntimeTimer = null;
    }
    if (g_hSafezoneVisualRuntimeTimer != null)
    {
        delete g_hSafezoneVisualRuntimeTimer;
        g_hSafezoneVisualRuntimeTimer = null;
    }
    if (g_hSafezoneHealRuntimeTimer != null)
    {
        delete g_hSafezoneHealRuntimeTimer;
        g_hSafezoneHealRuntimeTimer = null;
    }
}

void SafezoneRemoveDamageHooks()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client))
            SDKUnhook(client, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
    }

    static const char npcClasses[][] = { "infected", "witch" };
    for (int classIndex = 0; classIndex < sizeof(npcClasses); classIndex++)
    {
        int entity = -1;
        while ((entity = FindEntityByClassname(entity, npcClasses[classIndex])) != -1)
        {
            if (IsValidEntity(entity))
                SDKUnhook(entity, SDKHook_OnTakeDamage, Safezone_OnTakeDamage);
            if (entity > MaxClients && entity < SAFEZONE_ENTITY_LIMIT)
                g_bSafezoneNpcDamageHooked[entity] = false;
        }
    }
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
        SafezoneRequestRuntimeSleep();
        SafezoneRemoveDamageHooks();
        return;
    }

    g_bSafeZoneActive = true;
    g_bSafezoneCollapsed = false;
    SafezoneEnsureRuntimeTimers();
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
    // OFF / Invisible visual styles must never leak a one-frame activation ring.
    if (g_iSafezoneVisualStyle == 0 || g_iSafezoneVisualStyle == 10)
        return;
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
    SafezoneRequestRuntimeSleep();
    SafezoneRemoveDamageHooks();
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

    char preset[48], mode[192], duration[32];
    SafezoneGetPresetName(g_iSafezonePreset, preset, sizeof(preset));
    SafezoneGetCoreList(mode, sizeof(mode));

    if (g_fSafezoneExpiresAt > 0.0)
    {
        float remaining = g_fSafezoneExpiresAt - GetGameTime();
        if (remaining < 0.0)
            remaining = 0.0;
        Format(duration, sizeof(duration), "%.0fs", remaining);
    }
    else
        strcopy(duration, sizeof(duration), "Unlimited");

    CPrintToChat(client, "{green}[SafeZone]{default} %s | Cores(%d): {blue}%s{default} | Extra: %d", preset, SafezoneCoreCount(), mode, SafezoneCountEffects());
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
    KM2_Integrated_OnEntityCreated(entity, classname);
    KirinLooseCleanup_OnEntityCreated(entity, classname);
    if (!g_bSafeZoneActive)
        return;
    if (entity <= MaxClients || entity >= SAFEZONE_ENTITY_LIMIT)
        return;

    if (StrEqual(classname, "infected") || StrEqual(classname, "witch"))
        SDKHook(entity, SDKHook_SpawnPost, Safezone_OnNpcSpawnPost);
}

public void OnEntityDestroyed(int entity)
{
    KM2_Integrated_OnEntityDestroyed(entity);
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
    if (!g_bSafeZoneActive)
        return;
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

        if (SafezoneCoreEnabled(4))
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

        if (SafezoneCoreEnabled(23) && g_bSafezoneCoreArmorInitialized[victim] && g_fSafezoneCoreArmor[victim] > 0.0)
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
        if (SafezoneEffectEnabled(SZFX_WEAKNESS))
        {
            damage *= 1.50;
            changed = true;
        }

        bool survivorAttack =
            attacker >= 1 && attacker <= MaxClients &&
            IsClientInGame(attacker) && IsPlayerAlive(attacker) &&
            GetClientTeam(attacker) == 2 && attackerInside;

        // Vulnerability Core is no longer the same 1.50x multiplier as Weakness.
        // Every fourth survivor hit fractures the target for a separate burst.
        if (SafezoneCoreEnabled(21) && survivorAttack && victim > 0 && victim < SAFEZONE_ENTITY_LIMIT)
        {
            g_iSafezoneCoreVulnerabilityHits[victim]++;
            if (g_iSafezoneCoreVulnerabilityHits[victim] >= 4)
            {
                g_iSafezoneCoreVulnerabilityHits[victim] = 0;
                float fracture = SafezoneIsBoss(victim) ? (incomingDamage * 0.20 + 8.0) : (incomingDamage * 0.35 + 12.0);
                damage += fracture;
                changed = true;
            }
        }

        if (survivorAttack)
        {
            if (SafezoneCoreEnabled(22))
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

            if (SafezoneCoreEnabled(34))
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
    if (target <= 0 || target >= SAFEZONE_ENTITY_LIMIT)
        return;

    float now = GetGameTime();
    if (now < g_fSafezoneCoreStaggerReady[target])
        return;
    g_fSafezoneCoreStaggerReady[target] = now + 2.0;

    if (target <= MaxClients)
        Action_StaggerPlayer(0, target);
    else if (IsValidEntity(target))
        Action_StaggerEntity(0, target);
}

void ApplySafezoneVomit(int target)
{
    if (target <= 0 || target >= SAFEZONE_ENTITY_LIMIT)
        return;

    float now = GetGameTime();
    if (now < g_fSafezoneCoreVomitReady[target])
        return;
    g_fSafezoneCoreVomitReady[target] = now + 4.0;

    if (target <= MaxClients)
        Action_VomitPlayer(0, target);
    else if (IsValidEntity(target))
        Action_VomitEntity(0, target);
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

    float now = GetGameTime();
    bool entered = inside && !g_bSafezoneCoreWasInside[entity];
    g_bSafezoneCoreWasInside[entity] = inside;

    // Core Boundary Mine is deliberately different from preset #29's mine
    // network: crossing the ring arms a bomb on THIS threat, then detonates
    // one second later only if it remains inside. Leaving disarms it.
    if (!inside)
    {
        g_fSafezoneCoreBoundaryReady[entity] = 0.0;
        return;
    }

    if (entered)
    {
        g_fSafezoneCoreBoundaryReady[entity] = now + 1.0;
        return;
    }

    if (g_fSafezoneCoreBoundaryReady[entity] <= 0.0 || now < g_fSafezoneCoreBoundaryReady[entity])
        return;

    g_fSafezoneCoreBoundaryReady[entity] = 0.0;
    SDKHooks_TakeDamage(entity, 0, 0, SafezoneIsBoss(entity) ? 38.0 : 65.0, DMG_BLAST);
    if ((entity <= MaxClients && IsClientInGame(entity) && IsPlayerAlive(entity)) || (entity > MaxClients && IsValidEntity(entity)))
        ApplySafezoneStagger(entity);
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

bool SafezoneCoreThreatAlive(int entity)
{
    if (entity >= 1 && entity <= MaxClients)
        return IsClientInGame(entity) && IsPlayerAlive(entity);
    return entity > MaxClients && IsValidEntity(entity);
}

void SafezoneCoreResetTransientThreatState(int entity)
{
    if (entity <= 0 || entity >= SAFEZONE_ENTITY_LIMIT)
        return;
    g_iSafezoneCoreCorrosionStacks[entity] = 0;
    g_fSafezoneCoreCorrosionLast[entity] = 0.0;
    g_iSafezoneCoreVulnerabilityHits[entity] = 0;
    g_fSafezoneCoreCommonPurgeAt[entity] = 0.0;
}

void SafezoneCoreApplyCorrosion(int entity, bool boss, float now)
{
    int stacks = 1;
    if (entity > 0 && entity < SAFEZONE_ENTITY_LIMIT)
    {
        if (now - g_fSafezoneCoreCorrosionLast[entity] > 1.25)
            g_iSafezoneCoreCorrosionStacks[entity] = 0;
        if (g_iSafezoneCoreCorrosionStacks[entity] < 5)
            g_iSafezoneCoreCorrosionStacks[entity]++;
        g_fSafezoneCoreCorrosionLast[entity] = now;
        stacks = g_iSafezoneCoreCorrosionStacks[entity];
    }

    float damage = boss ? (4.0 + float(stacks * 2)) : (3.0 + float(stacks * 3));
    SDKHooks_TakeDamage(entity, 0, 0, damage, DMG_ACID);
}

bool SafezoneCoreUpdateCommonPurge(int entity, bool common, bool inside, float now)
{
    if (entity <= 0 || entity >= SAFEZONE_ENTITY_LIMIT)
        return false;

    if (!common || !inside)
    {
        g_fSafezoneCoreCommonPurgeAt[entity] = 0.0;
        return false;
    }

    if (g_fSafezoneCoreCommonPurgeAt[entity] <= 0.0)
    {
        g_fSafezoneCoreCommonPurgeAt[entity] = now + 1.75;
        return false;
    }
    if (now < g_fSafezoneCoreCommonPurgeAt[entity])
        return false;

    g_fSafezoneCoreCommonPurgeAt[entity] = 0.0;
    if (entity <= MaxClients)
        ForcePlayerSuicide(entity);
    else if (IsValidEntity(entity))
        AcceptEntityInput(entity, "Kill");
    return true;
}

// Core 3 keeps the original pre-Multi-Core instant Kill semantics.
// Filtering, geometry, active state and the protected Moria path are checked
// by SafezoneProcessThreat/SafezoneProcessCoreThreat before calling this.
bool SafezoneCoreKillInstant(int entity)
{
    if (entity >= 1 && entity <= MaxClients)
    {
        if (!IsClientInGame(entity) || !IsPlayerAlive(entity))
            return false;
        ForcePlayerSuicide(entity);
        return true;
    }
    if (entity > MaxClients && IsValidEntity(entity))
    {
        AcceptEntityInput(entity, "Kill");
        return true;
    }
    return false;
}

bool SafezoneProcessCoreThreat(int entity, const float position[3], bool inside, bool effectReady, float now)
{
    // Boundary/state cores run even around the edge so crossing state is not lost.
    if (SafezoneCoreEnabled(28))
        SafezoneCoreContainThreat(entity, position, inside);
    if (SafezoneCoreEnabled(30))
        SafezoneCoreBoundaryMine(entity, inside);
    if (SafezoneCoreEnabled(31))
        SafezoneCoreMarkThreat(entity, inside);

    if (!SafezoneCoreThreatAlive(entity))
        return true;

    if (!inside || g_bSafezoneCollapsed)
    {
        SafezoneCoreResetTransientThreatState(entity);
        return false;
    }

    // Legacy Core 3: kill immediately on entry, before other damage/status cores.
    if (SafezoneCoreEnabled(3) && SafezoneCoreKillInstant(entity))
        return true;

    if (SafezoneCoreEnabled(17) && entity <= MaxClients && SafezoneMoriaIsGhost(entity))
    {
        SafezoneBanishThreat(entity, position);
        return true;
    }

    if (SafezoneCoreEnabled(18) && entity <= MaxClients)
        SafezoneCoreReleaseAttackerVictim(entity);

    bool boss = SafezoneIsBoss(entity);
    bool common = SafezoneIsCommon(entity);

    if (SafezoneCoreEnabled(19) && SafezoneCoreUpdateCommonPurge(entity, common, true, now))
        return true;

    if (effectReady)
    {
        if (SafezoneCoreEnabled(1))
        {
            IgniteEntity(entity, 2.0);
            SDKHooks_TakeDamage(entity, 0, 0, 12.0, DMG_BURN);
        }
        if (SafezoneCoreEnabled(11) && SafezoneCoreThreatAlive(entity))
            SDKHooks_TakeDamage(entity, 0, 0, boss ? 18.0 : 12.0, DMG_GENERIC);
        if (SafezoneCoreEnabled(12) && SafezoneCoreThreatAlive(entity))
            SafezoneCoreApplyCorrosion(entity, boss, now);
        if (SafezoneCoreEnabled(13) && SafezoneCoreThreatAlive(entity))
            SDKHooks_TakeDamage(entity, 0, 0, boss ? 12.0 : 16.0, DMG_SHOCK);
        if (SafezoneCoreEnabled(20) && boss && SafezoneCoreThreatAlive(entity))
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
    }

    if (!SafezoneCoreThreatAlive(entity))
        return true;

    if (SafezoneCoreEnabled(20) && boss)
        ApplySafezoneSlow(entity);
    if (SafezoneCoreEnabled(29))
        ApplySafezoneSlow(entity);

    if (SafezoneCoreEnabled(9) && effectReady)
        ApplySafezoneStagger(entity);
    if (SafezoneCoreEnabled(10))
        ApplySafezoneVomit(entity);

    // One hard movement core is permitted by SafezoneCoreFindConflict().
    if (effectReady)
    {
        if (SafezoneCoreEnabled(2))
            SafezonePushEntity(entity, 650.0, 160.0);
        else if (SafezoneCoreEnabled(15))
            SafezonePullEntity(entity, boss ? 260.0 : 420.0);
        else if (SafezoneCoreEnabled(33))
            SafezoneCoreDirectionalWind(entity);
    }

    if (SafezoneCoreEnabled(8))
        ApplySafezoneFreeze(entity);

    if (SafezoneCoreEnabled(16))
    {
        SafezoneBanishThreat(entity, position);
        return true;
    }

    return false;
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

    // ---------------------------------------------------------------------
    // LOTD MORIA (#2) PROTECTED LEGACY PATH
    // ---------------------------------------------------------------------
    // Keep the original Moria threat flow byte-for-byte in behavior: special
    // preset handler first, then the old edge-state cores, Reverse, and finally
    // the native Moria boundary holder. New Core processing must NOT run ahead
    // of this branch because Moria is a campaign-specific sanctuary mechanic.
    if (SafezoneIsMoriaActive())
    {
        if (SafezoneSpecialProcessThreat(entity, pos, inside))
            return;

        if (SafezoneCoreEnabled(28))
            SafezoneCoreContainThreat(entity, pos, inside);
        if (SafezoneCoreEnabled(30))
            SafezoneCoreBoundaryMine(entity, inside);
        if (SafezoneCoreEnabled(31))
            SafezoneCoreMarkThreat(entity, inside);

        if (SafezoneEffectEnabled(SZFX_REVERSE))
        {
            if (!inside && SafezoneIsPointInside(pos, 1.65))
                SafezonePullEntity(entity, 420.0);
            if (entity <= MaxClients && g_bSafezoneSlowed[entity])
                SafezoneRestoreClient(entity);
            return;
        }

        SafezoneHoldMoriaThreatAtBoundary(entity, pos);
        if (entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreSlowClient(entity);
        return;
    }

    float now = GetGameTime();
    bool effectReady = entity >= SAFEZONE_ENTITY_LIMIT || now >= g_fSafezoneEntityNextTick[entity];

    // Other Special Presets keep their own state machines. Core logic can run
    // alongside them, but the protected Moria branch above is never reordered.
    bool specialHandled = SafezoneSpecialProcessThreat(entity, pos, inside);
    if (!SafezoneCoreThreatAlive(entity))
        return;

    if (SafezoneProcessCoreThreat(entity, pos, inside, effectReady, now))
        return;

    if (effectReady && entity < SAFEZONE_ENTITY_LIMIT && now >= g_fSafezoneEntityNextTick[entity])
        g_fSafezoneEntityNextTick[entity] = now + 0.50;

    if (specialHandled)
        return;

    if (SafezoneEffectEnabled(SZFX_REVERSE))
    {
        if (!inside && SafezoneIsPointInside(pos, 1.65))
            SafezonePullEntity(entity, 420.0);
        if (entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreClient(entity);
        return;
    }

    if (!inside || g_bSafezoneCollapsed)
    {
        if (entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreClient(entity);
        return;
    }

    bool boss = SafezoneIsBoss(entity);
    bool common = SafezoneIsCommon(entity);

    // VIY HOLY CIRCLE (#1) PROTECTED LEGACY PATH:
    // Holy selected manually is now its own Integrity-protection Core, but the
    // original VIY preset keeps the historical Holy outward push exactly.
    bool doPush = (g_iSafezonePreset == 1 && SafezoneCoreEnabled(4));
    bool doSlow = SafezoneEffectEnabled(SZFX_SLOW) || SafezoneCoreEnabled(29) || (SafezoneCoreEnabled(20) && boss);
    bool doElectric = SafezoneEffectEnabled(SZFX_ELECTRIC);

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

    if (doElectric && effectReady)
        SDKHooks_TakeDamage(entity, 0, 0, 8.0, DMG_SHOCK);

    if (!SafezoneCoreThreatAlive(entity))
        return;

    if (doSlow)
        ApplySafezoneSlow(entity);
    else if (entity <= MaxClients && g_bSafezoneSlowed[entity])
        SafezoneRestoreSlowClient(entity);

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

        if (SafezoneCoreEnabled(7))
        {
            AcceptEntityInput(ent, "Kill");
            // Barrier Core converts blocked projectile energy into integrity.
            g_fSafezoneIntegrity += acid ? 3.0 : 8.0;
            if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
                g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
        }
        else if (SafezoneEffectEnabled(SZFX_REFLECT_SHIELD) && !acid)
            SafezonePushEntity(ent, 900.0, 180.0);
        else
            AcceptEntityInput(ent, "Kill");
    }
}

void SafezoneProcessProjectiles()
{
    if (!g_bSafezoneTargetProjectile || g_bSafezoneCollapsed || !SafezoneProtectionPhaseActive())
        return;
    bool block = SafezoneCoreEnabled(7) || SafezoneEffectEnabled(SZFX_PROJECTILE_SHIELD) || SafezoneEffectEnabled(SZFX_REFLECT_SHIELD);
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

    if (SafezoneCoreEnabled(23) && !g_bSafezoneCoreArmorInitialized[client])
    {
        g_bSafezoneCoreArmorInitialized[client] = true;
        g_fSafezoneCoreArmor[client] = 100.0;
    }
    if (SafezoneCoreEnabled(24))
    {
        ExtinguishEntity(client);
        if (HasEntProp(client, Prop_Send, "m_itTimer"))
            SetEntPropFloat(client, Prop_Send, "m_itTimer", -1.0);
        SafezoneReleasePinnedSurvivor(client);
    }
    if (SafezoneCoreEnabled(25))
        SafezoneCoreUpdateRevival(client);
    if (SafezoneCoreEnabled(27))
        SafezoneCoreApplyStealth(client);
    if (SafezoneCoreEnabled(29))
        SafezoneCoreApplyTimeWarp(client);

    if (SafezoneEffectEnabled(SZFX_ANTI_PIN))
        SafezoneReleasePinnedSurvivor(client);
    if (SafezoneCoreEnabled(6))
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
    SafezoneSpecialRecordKill(zombieClass == 8 ? 35.0 : 15.0, attacker);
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

    SafezoneSpecialRecordKill(2.0, attacker);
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

    SafezoneSpecialRecordKill(25.0, attacker);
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
    if (!g_bSafezoneRuntimeAwake || !g_bSafeZoneActive)
    {
        g_hSafezoneCheckRuntimeTimer = null;
        return Plugin_Stop;
    }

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
        if (SafezoneCoreEnabled(14) && now >= g_fSafezoneCoreNextPulse)
        {
            SafezoneCoreRunExplosivePulse();
            g_fSafezoneCoreNextPulse = now + 3.5;
        }
        if (SafezoneCoreEnabled(35) && now >= g_fSafezoneCoreNextChain)
        {
            SafezoneCoreRunChainLightning();
            g_fSafezoneCoreNextChain = now + 1.5;
        }

        if (SafezoneCoreEnabled(32) && now >= g_fSafezoneCoreNextMagnet)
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
    if (!g_bSafezoneRuntimeAwake || !g_bSafeZoneActive)
    {
        g_hSafezoneHealRuntimeTimer = null;
        return Plugin_Stop;
    }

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

        // Regen Core now regenerates a temporary-health reserve instead of
        // duplicating Recovery Ward's permanent-health tick.
        if (SafezoneCoreEnabled(5) && HasEntProp(i, Prop_Send, "m_healthBuffer"))
        {
            float buffer = GetEntPropFloat(i, Prop_Send, "m_healthBuffer");
            if (buffer < 30.0)
            {
                buffer += 4.0;
                if (buffer > 30.0) buffer = 30.0;
                SetEntPropFloat(i, Prop_Send, "m_healthBuffer", buffer);
                if (HasEntProp(i, Prop_Send, "m_healthBufferTime"))
                    SetEntPropFloat(i, Prop_Send, "m_healthBufferTime", now);
            }
        }

        if (SafezoneEffectEnabled(SZFX_RECOVERY))
        {
            int health = GetClientHealth(i);
            int maxHealth = GetEntProp(i, Prop_Send, "m_iMaxHealth");
            if (health < maxHealth)
            {
                health += 3;
                if (health > maxHealth) health = maxHealth;
                SetEntityHealth(i, health);
            }
        }

        if (SafezoneCoreEnabled(24) || SafezoneEffectEnabled(SZFX_CLEANSE))
        {
            ExtinguishEntity(i);
            if (HasEntProp(i, Prop_Send, "m_itTimer"))
                SetEntPropFloat(i, Prop_Send, "m_itTimer", -1.0);
        }

        if (SafezoneCoreEnabled(23) && g_bSafezoneCoreArmorInitialized[i])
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
    else if (g_iSafezonePreset == 6 || SafezoneCoreEnabled(1))
    {
        color[0] = 255; color[1] = 70; color[2] = 20;
    }
    else if (g_iSafezonePreset == 0 && SafezoneCoreEnabled(12))
    {
        color[0] = 90; color[1] = 255; color[2] = 70;
    }
    else if (g_iSafezonePreset == 0 && (SafezoneCoreEnabled(13) || SafezoneCoreEnabled(35)))
    {
        color[0] = 70; color[1] = 145; color[2] = 255;
    }
    else if (g_iSafezonePreset == 0 && (SafezoneCoreEnabled(14) || SafezoneCoreEnabled(30)))
    {
        color[0] = 255; color[1] = 125; color[2] = 35;
    }
    else if (g_iSafezonePreset == 0 && (SafezoneCoreEnabled(15) || SafezoneCoreEnabled(28)))
    {
        color[0] = 185; color[1] = 85; color[2] = 255;
    }
    else if (g_iSafezonePreset == 0 && SafezoneCoreAnyEnabledRange(21, 29))
    {
        color[0] = 70; color[1] = 255; color[2] = 170;
    }
    else if (g_iSafezonePreset == 12 && g_fSafezoneKillChargeBoostUntil > GetGameTime())
    {
        color[0] = 255; color[1] = 210; color[2] = 40;
    }
    else if (g_iSafezonePreset == 53)
    {
        color[0] = 255; color[1] = 205; color[2] = 70;
    }
    else if (g_iSafezonePreset == 54)
    {
        color[0] = 175; color[1] = 90; color[2] = 255;
    }
    else if (g_iSafezonePreset == 55)
    {
        color[0] = 80; color[1] = 220; color[2] = 255;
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

void SafezoneDrawVerticalBeamsAt(const float center[3], float radius, float height, const int color[4], float width)
{
    for (int angle = 0; angle < 360; angle += 90)
    {
        float radians = float(angle) * (PI / 180.0);
        float bottom[3], top[3];
        bottom[0] = center[0] + radius * Cosine(radians);
        bottom[1] = center[1] + radius * Sine(radians);
        bottom[2] = center[2];
        top[0] = bottom[0];
        top[1] = bottom[1];
        top[2] = center[2] + height;
        TE_SetupBeamPoints(bottom, top, g_iBeamSprite, 0, 0, 0, 1.1, width, width, 0, 0.0, color, 0);
        TE_SendToAll();
    }
}

// Presentation only: the protection checks continue to use the existing zone.
// Cosmetic particle systems only: no explosive props, fire, damage or noise events.
void SafezoneClearFireworks()
{
    for (int slot = 0; slot < sizeof(g_iSafezoneFireworkRefs); slot++)
    {
        int entity = EntRefToEntIndex(g_iSafezoneFireworkRefs[slot]);
        if (entity > MaxClients && IsValidEntity(entity))
            RemoveEntity(entity);
        g_iSafezoneFireworkRefs[slot] = INVALID_ENT_REFERENCE;
    }
    g_fSafezoneFireworkNextAt = 0.0;
}

void SafezoneSpawnFireworkAt(const float center[3])
{
    int slot = -1;
    for (int i = 0; i < sizeof(g_iSafezoneFireworkRefs); i++)
    {
        if (EntRefToEntIndex(g_iSafezoneFireworkRefs[i]) == INVALID_ENT_REFERENCE)
        {
            slot = i;
            break;
        }
    }
    if (slot == -1 || GetEntityCount() >= GetMaxEntities() - 64)
        return;

    static const char effects[][] = { "fireworks_01", "fireworks_02", "fireworks_03", "fireworks_04" };
    int effect = GetRandomInt(0, sizeof(effects) - 1);
    int table = FindStringTable("ParticleEffectNames");
    if (table == INVALID_STRING_TABLE)
        return;
    if (FindStringIndex(table, effects[effect]) == INVALID_STRING_INDEX)
    {
        bool locked = LockStringTables(false);
        AddToStringTable(table, effects[effect]);
        LockStringTables(locked);
    }

    int entity = CreateEntityByName("info_particle_system");
    if (entity <= MaxClients || !IsValidEntity(entity))
        return;

    float position[3];
    SafezoneCopyPosition(center, position);
    position[2] += 8.0;
    // The stock fireworks launch upward at zero angles, then burst in the air.
    float angles[3] = { 0.0, 0.0, 0.0 };
    DispatchKeyValue(entity, "effect_name", effects[effect]);
    TeleportEntity(entity, position, angles, NULL_VECTOR);
    DispatchSpawn(entity);
    ActivateEntity(entity);
    AcceptEntityInput(entity, "Start");
    g_iSafezoneFireworkRefs[slot] = EntIndexToEntRef(entity);
    SetVariantString("OnUser1 !self:Kill::5.0:1");
    AcceptEntityInput(entity, "AddOutput");
    AcceptEntityInput(entity, "FireUser1");
}


/**
 * Rest Area marker from Kirin Better/scripts/vscripts/restarea.nut.
 * firework_01 control-point burst: info_particle_target + info_particle_system,
 * origin + 6, then kill both entities after 0.25 second. No VScript dependency.
 */
void SafezoneSpawnRestAreaFireworkAt(const float center[3])
{
    if (GetEntityCount() >= GetMaxEntities() - 64)
        return;

    int table = FindStringTable("ParticleEffectNames");
    if (table == INVALID_STRING_TABLE)
        return;
    if (FindStringIndex(table, "fireworks_01") == INVALID_STRING_INDEX)
    {
        bool locked = LockStringTables(false);
        AddToStringTable(table, "fireworks_01");
        LockStringTables(locked);
    }

    int target = CreateEntityByName("info_particle_target");
    if (target <= MaxClients || !IsValidEntity(target))
        return;

    char targetName[64];
    FormatEx(targetName, sizeof(targetName), "kirin_restarea_cp_%d", target);
    DispatchKeyValue(target, "targetname", targetName);
    DispatchSpawn(target);
    TeleportEntity(target, center, NULL_VECTOR, NULL_VECTOR);

    int particle = CreateEntityByName("info_particle_system");
    if (particle <= MaxClients || !IsValidEntity(particle))
    {
        RemoveEntity(target);
        return;
    }

    float position[3];
    SafezoneCopyPosition(center, position);
    position[2] += 6.0;

    DispatchKeyValue(particle, "effect_name", "fireworks_01");
    DispatchKeyValue(particle, "cpoint1", targetName);
    DispatchSpawn(particle);
    TeleportEntity(particle, position, NULL_VECTOR, NULL_VECTOR);
    ActivateEntity(particle);
    AcceptEntityInput(particle, "Start");

    // Match Rest Area short-lived marker; no permanent entity accumulation.
    SetVariantString("OnUser1 !self:Kill::0.25:1");
    AcceptEntityInput(particle, "AddOutput");
    AcceptEntityInput(particle, "FireUser1");
    SetVariantString("OnUser1 !self:Kill::0.25:1");
    AcceptEntityInput(target, "AddOutput");
    AcceptEntityInput(target, "FireUser1");
}

void SafezoneDrawPolygonAt(const float center[3], float diameter, const int color[4], int sides, bool star)
{
    // A safezone circle uses the diameter passed to BeamRingPoint. Keep the
    // polygon on the same footprint, without affecting the gameplay radius.
    if (diameter < 32.0)
        diameter = 32.0;
    if (sides < 3 || sides > 10)
        return;

    float radius = diameter * 0.5;
    int vertices = star ? sides * 2 : sides;
    float corners[20][3];

    // Calculate every corner once. Reusing these coordinates removes any
    // possible rounding mismatch where two neighbouring beams should meet.
    for (int vertex = 0; vertex < vertices; vertex++)
    {
        float angle = -PI * 0.5 + float(vertex) * 2.0 * PI / float(vertices);
        float distance = (star && vertex % 2 == 1) ? radius * 0.42 : radius;
        corners[vertex][0] = center[0] + distance * Cosine(angle);
        corners[vertex][1] = center[1] + distance * Sine(angle);
        corners[vertex][2] = center[2];
    }

    // The stock laser-beam sprite tapers at its endpoints. Mathematical
    // point-to-point joins can therefore look disconnected in-game.
    // Like the existing Vertical Beam visual, use a constant-width beam,
    // with a small overlap beyond both corners so adjacent sides visibly join.
    for (int edge = 0; edge < vertices; edge++)
    {
        int next = (edge + 1) % vertices; // Explicitly close the final edge.
        float direction[3], start[3], finish[3];
        MakeVectorFromPoints(corners[edge], corners[next], direction);
        float length = GetVectorLength(direction);
        if (length < 0.01)
            continue;

        ScaleVector(direction, 1.0 / length);
        float overlap = 5.0;
        if (overlap > length * 0.12)
            overlap = length * 0.12;

        for (int axis = 0; axis < 3; axis++)
        {
            start[axis] = corners[edge][axis] - direction[axis] * overlap;
            finish[axis] = corners[next][axis] + direction[axis] * overlap;
        }

        TE_SetupBeamPoints(start, finish, g_iBeamSprite, 0, 0, 0, 1.35, 3.0, 3.0, 0, 0.0, color, 0);
        TE_SendToAll();
    }
}

void SafezoneDrawVisualStyleAt(const float center[3], float radius, float height, const int color[4], int style)
{
    if (style == 0 || style == 10 || style == 19 || style == 20)
        return;

    float now = GetGameTime();
    switch (style)
    {
        case 11: SafezoneDrawPolygonAt(center, radius, color, 3, false);
        case 12: SafezoneDrawPolygonAt(center, radius, color, 4, false);
        case 13: SafezoneDrawPolygonAt(center, radius, color, 5, false);
        case 14: SafezoneDrawPolygonAt(center, radius, color, 6, false);
        case 15: SafezoneDrawPolygonAt(center, radius, color, 7, false);
        case 16: SafezoneDrawPolygonAt(center, radius, color, 8, false);
        case 17: SafezoneDrawPolygonAt(center, radius, color, 10, false);
        case 18: SafezoneDrawPolygonAt(center, radius, color, 5, true);

        case 1:
            SafezoneDrawRingAt(center, radius, color, 1.1, 3.0);
        case 2:
        {
            SafezoneDrawRingAt(center, radius, color, 1.1, 3.0);
            float upper[3];
            SafezoneCopyPosition(center, upper);
            upper[2] += height * 0.50;
            SafezoneDrawRingAt(upper, radius * 0.86, color, 1.1, 2.0);
            upper[2] = center[2] + height;
            SafezoneDrawRingAt(upper, radius * 0.35, color, 1.1, 2.0);
        }
        case 3:
        {
            float pulse = (Sine(now * 3.0) + 1.0) * 0.50;
            SafezoneDrawRingAt(center, radius * (0.58 + pulse * 0.42), color, 1.1, 5.0);
        }
        case 4:
        {
            SafezoneDrawRingAt(center, radius, color, 1.1, 3.0);
            SafezoneDrawRingAt(center, radius * 0.58, color, 1.1, 2.0);
        }
        case 5:
        {
            SafezoneDrawRingAt(center, radius, color, 1.1, 3.0);
            SafezoneDrawRingAt(center, radius * 0.72, color, 1.1, 2.0);
            SafezoneDrawRingAt(center, radius * 0.42, color, 1.1, 2.0);
        }
        case 6:
        {
            SafezoneDrawRingAt(center, radius, color, 1.1, 2.0);
            SafezoneDrawVerticalBeamsAt(center, radius, height, color, 3.0);
        }
        case 7:
        {
            SafezoneDrawRingAt(center, radius, color, 1.1, 2.0);
            float baseAngle = now * 90.0;
            for (int arm = 0; arm < 4; arm++)
            {
                float radians = (baseAngle + float(arm * 90)) * (PI / 180.0);
                float edge[3];
                edge[0] = center[0] + radius * Cosine(radians);
                edge[1] = center[1] + radius * Sine(radians);
                edge[2] = center[2] + 8.0;
                TE_SetupBeamPoints(center, edge, g_iBeamSprite, 0, 0, 0, 1.1, 2.0, 2.0, 0, 0.0, color, 0);
                TE_SendToAll();
            }
        }
        case 8:
        {
            float cycle = now - float(RoundToFloor(now / 2.0)) * 2.0;
            float shockRadius = radius * (0.20 + (cycle / 2.0) * 0.80);
            SafezoneDrawRingAt(center, shockRadius, color, 1.1, 5.0);
        }
        case 9:
        {
            for (int level = 0; level <= 3; level++)
            {
                float ring[3];
                SafezoneCopyPosition(center, ring);
                ring[2] += height * (float(level) / 3.0);
                float scale = 1.0 - 0.18 * float(level);
                SafezoneDrawRingAt(ring, radius * scale, color, 1.1, 2.0);
            }
            SafezoneDrawVerticalBeamsAt(center, radius, height, color, 2.0);
        }
    }
}

public Action Timer_VisualEffects(Handle timer)
{
    if ((g_iSafezoneVisualStyle != 19 && g_iSafezoneVisualStyle != 20)
        || !g_bSafezoneRuntimeAwake || !g_bSafeZoneActive)
        SafezoneClearFireworks();

    if (!g_bSafezoneRuntimeAwake || !g_bSafeZoneActive)
    {
        g_hSafezoneVisualRuntimeTimer = null;
        return Plugin_Stop;
    }
    if (g_iSafezoneVisualStyle == 0 || g_iSafezoneVisualStyle == 10)
        return Plugin_Continue;

    // Style 19 keeps the existing full-size show. Style 20 reuses the exact
    // short Rest Area marker effect (fireworks_01 with a particle target).
    if ((g_iSafezoneVisualStyle == 19 || g_iSafezoneVisualStyle == 20)
        && GetGameTime() >= g_fSafezoneFireworkNextAt)
    {
        bool restArea = (g_iSafezoneVisualStyle == 20);
        g_fSafezoneFireworkNextAt = GetGameTime() + (restArea ? 1.0 : 3.0);
        if (restArea)
            SafezoneSpawnRestAreaFireworkAt(g_vSafeZoneCenter);
        else
            SafezoneSpawnFireworkAt(g_vSafeZoneCenter);

        if ((g_iSafezonePreset == 39 || g_iSafezonePreset == 45 || g_iSafezonePreset == 55)
            && g_bSafezoneSpecialSecondarySet)
        {
            if (restArea)
                SafezoneSpawnRestAreaFireworkAt(g_vSafezoneSpecialSecondary);
            else
                SafezoneSpawnFireworkAt(g_vSafezoneSpecialSecondary);
        }
    }

    int color[4];
    SafezoneGetVisualColor(color);
    SafezoneDrawVisualStyleAt(g_vSafeZoneCenter, g_fSafezoneRadius, g_fSafezoneHeight, color, g_iSafezoneVisualStyle);

    if (SafezoneEffectEnabled(SZFX_DUAL_RING) && g_iSafezoneVisualStyle != 4 && g_iSafezoneVisualStyle != 5)
        SafezoneDrawRingAt(g_vSafeZoneCenter, g_fSafezoneRadius * 0.55, color, 1.1, 2.0);

    if (g_iSafezonePreset == 39 && g_bSafezoneSpecialSecondarySet)
        SafezoneDrawVisualStyleAt(g_vSafezoneSpecialSecondary, g_fSafezoneRadius, g_fSafezoneHeight, color, g_iSafezoneVisualStyle);

    if (g_iSafezonePreset == 45 && g_bSafezoneSpecialSecondarySet)
    {
        SafezoneDrawRingAt(g_vSafezoneSpecialSecondary, g_fSafezoneRadius, color, 1.1, 3.0);
        TE_SetupBeamPoints(g_vSafeZoneCenter, g_vSafezoneSpecialSecondary, g_iBeamSprite, 0, 0, 0, 1.1, 3.0, 3.0, 0, 0.0, color, 0);
        TE_SendToAll();
    }

    if (g_iSafezonePreset == 55 && g_bSafezoneSpecialSecondarySet)
    {
        SafezoneDrawVisualStyleAt(g_vSafezoneSpecialSecondary, g_fSafezoneRadius, g_fSafezoneHeight, color, g_iSafezoneVisualStyle);
        SafezoneDrawRingAt(g_vSafeZoneCenter, 62.0, color, 1.1, 5.0);
        SafezoneDrawRingAt(g_vSafezoneSpecialSecondary, 62.0, color, 1.1, 5.0);
        TE_SetupBeamPoints(g_vSafeZoneCenter, g_vSafezoneSpecialSecondary, g_iBeamSprite, 0, 0, 0, 1.1, 2.0, 2.0, 0, 0.0, color, 0);
        TE_SendToAll();
    }

    if (SafezoneCoreEnabled(1) && !g_bSafezoneCollapsed)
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
bool KirinDisplay_HasAnyRuntimeUser()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && !IsFakeClient(client) && (g_bShowRadar[client] || g_bShowStats[client]))
            return true;
    }
    return false;
}

void KirinDisplay_UpdateRuntime()
{
    bool anyDisplay = false;
    bool anyStats = false;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || IsFakeClient(client))
            continue;

        if (g_bShowRadar[client] || g_bShowStats[client])
            anyDisplay = true;
        if (g_bShowStats[client])
            anyStats = true;
    }

    g_bKirinDamageRuntimeActive = anyStats;

    if (anyStats && !g_bKirinDamageEventsHooked)
    {
        HookEvent("player_hurt", Event_Damage);
        HookEvent("infected_hurt", Event_Damage);
        g_bKirinDamageEventsHooked = true;
    }
    else if (!anyStats && g_bKirinDamageEventsHooked)
    {
        UnhookEvent("player_hurt", Event_Damage);
        UnhookEvent("infected_hurt", Event_Damage);
        g_bKirinDamageEventsHooked = false;
    }

    if (anyDisplay)
    {
        if (g_hKirinDisplayRuntimeTimer == null)
            g_hKirinDisplayRuntimeTimer = CreateTimer(1.0, Timer_RefreshRadar, 0, TIMER_REPEAT);
    }
    else if (g_hKirinDisplayRuntimeTimer != null)
    {
        delete g_hKirinDisplayRuntimeTimer;
        g_hKirinDisplayRuntimeTimer = null;
    }
}

void KirinDisplay_ForceSleep()
{
    g_bKirinDamageRuntimeActive = false;
    if (g_bKirinDamageEventsHooked)
    {
        UnhookEvent("player_hurt", Event_Damage);
        UnhookEvent("infected_hurt", Event_Damage);
        g_bKirinDamageEventsHooked = false;
    }
    if (g_hKirinDisplayRuntimeTimer != null)
    {
        delete g_hKirinDisplayRuntimeTimer;
        g_hKirinDisplayRuntimeTimer = null;
    }
}

public Action Timer_RefreshRadar(Handle timer)
{
    if (!KirinDisplay_HasAnyRuntimeUser())
    {
        g_bKirinDamageRuntimeActive = false;
        g_hKirinDisplayRuntimeTimer = null;
        return Plugin_Stop;
    }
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
    if (!g_bKirinDamageRuntimeActive)
        return;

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
