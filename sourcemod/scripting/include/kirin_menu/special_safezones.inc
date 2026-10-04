// ============================================================================
// EMBEDDED MODULE: SPECIAL SAFEZONE 17-55
// ============================================================================
// Kirin Special Safezone 17-55 - internal runtime module.
// Compiled directly into Kirin Menu; this file never becomes a second plugin.

void SafezoneSpecialResetState()
{
    g_iSafezoneSpecialNodeCount = 0;
    g_iSafezoneSpecialNode = 0;
    g_bSafezoneSpecialSecondarySet = false;
    g_bSafezoneSpecialRecallSet = false;
    g_bSafezoneSpecialFallbackSet = false;
    g_fSafezoneSpecialNextThink = 0.0;
    g_fSafezoneSpecialNextAction = 0.0;
    g_fSafezoneSpecialPhaseEnd = 0.0;
    g_fSafezoneSpecialProgress = 0.0;
    g_fSafezoneSpecialPower = 0.0;
    g_fSafezoneSpecialReserve = 0.0;
    g_fSafezoneSpecialSharedPool = 0.0;
    g_fSafezoneSpecialLastShot = 0.0;
    g_iSafezoneSpecialPhase = 0;
    g_iSafezoneSpecialCharges = 0;
    g_iSafezoneSpecialUpgradeBranch = 1;
    g_iSafezoneSpecialUpgradeLevel = 0;
    g_iSafezoneSpecialFinaleStage = 0;
    g_iSafezoneSpecialCarrierUserId = 0;
    g_iSafezoneSpecialLastPopulation = -1;
    g_iSafezoneSpecialCounterClass = 0;
    g_iSafezoneSpecialThreatPeak = 0;
    g_bSafezoneSpecialProtection = true;
    g_bSafezoneSpecialFallbackUsed = false;
    g_bSafezoneSpecialHordeSeen = false;

    for (int index = 0; index < SAFEZONE_SPECIAL_MARK_MAX; index++)
        g_bSafezoneSpecialVisited[index] = false;

    for (int client = 1; client <= MaxClients; client++)
        g_fSafezoneSpecialClientReady[client] = 0.0;

    for (int entity = 0; entity < SAFEZONE_ENTITY_LIMIT; entity++)
    {
        g_fSafezoneSpecialMineReady[entity] = 0.0;
        g_bSafezoneSpecialMineInside[entity] = false;
    }
}

float SafezoneSpecialHorizontalDistanceBetween(const float first[3], const float second[3])
{
    float x = first[0] - second[0];
    float y = first[1] - second[1];
    return SquareRoot((x * x) + (y * y));
}

float SafezoneSpecialPointSegmentDistance2D(const float point[3], const float start[3], const float finish[3])
{
    float segmentX = finish[0] - start[0];
    float segmentY = finish[1] - start[1];
    float lengthSquared = (segmentX * segmentX) + (segmentY * segmentY);
    if (lengthSquared <= 0.01)
        return SafezoneSpecialHorizontalDistanceBetween(point, start);

    float pointX = point[0] - start[0];
    float pointY = point[1] - start[1];
    float fraction = ((pointX * segmentX) + (pointY * segmentY)) / lengthSquared;
    if (fraction < 0.0)
        fraction = 0.0;
    else if (fraction > 1.0)
        fraction = 1.0;

    float closest[3];
    closest[0] = start[0] + (segmentX * fraction);
    closest[1] = start[1] + (segmentY * fraction);
    closest[2] = point[2];
    return SafezoneSpecialHorizontalDistanceBetween(point, closest);
}

void SafezoneSpecialPushFromCorridor(int entity, const float position[3], float power, float lift = 100.0)
{
    float segmentX = g_vSafezoneSpecialSecondary[0] - g_vSafeZoneCenter[0];
    float segmentY = g_vSafezoneSpecialSecondary[1] - g_vSafeZoneCenter[1];
    float lengthSquared = (segmentX * segmentX) + (segmentY * segmentY);

    float fraction = 0.0;
    if (lengthSquared > 0.01)
    {
        float pointX = position[0] - g_vSafeZoneCenter[0];
        float pointY = position[1] - g_vSafeZoneCenter[1];
        fraction = ((pointX * segmentX) + (pointY * segmentY)) / lengthSquared;
        if (fraction < 0.0)
            fraction = 0.0;
        else if (fraction > 1.0)
            fraction = 1.0;
    }

    float closestX = g_vSafeZoneCenter[0] + (segmentX * fraction);
    float closestY = g_vSafeZoneCenter[1] + (segmentY * fraction);
    float velocity[3];
    velocity[0] = position[0] - closestX;
    velocity[1] = position[1] - closestY;
    velocity[2] = 0.0;

    if (GetVectorLength(velocity) < 1.0)
    {
        // An entity exactly on the route has no radial direction. Pick a
        // deterministic side of the corridor instead of pushing along it.
        velocity[0] = -segmentY;
        velocity[1] = segmentX;
        if ((entity & 1) != 0)
        {
            velocity[0] = -velocity[0];
            velocity[1] = -velocity[1];
        }
        if (GetVectorLength(velocity) < 1.0)
        {
            velocity[0] = 1.0;
            velocity[1] = 0.0;
        }
    }

    NormalizeVector(velocity, velocity);
    ScaleVector(velocity, power);
    velocity[2] = lift;
    TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
}

bool SafezoneSpecialGeometryContains(const float position[3], float radiusScale, bool &handled)
{
    handled = false;

    if ((g_iSafezonePreset == 39 || g_iSafezonePreset == 55) && g_bSafezoneSpecialSecondarySet)
    {
        handled = true;
        bool primaryHeight = FloatAbs(position[2] - g_vSafeZoneCenter[2]) <= g_fSafezoneHeight;
        bool secondaryHeight = FloatAbs(position[2] - g_vSafezoneSpecialSecondary[2]) <= g_fSafezoneHeight;
        bool insidePrimary = primaryHeight && SafezoneHorizontalDistance(position) <= g_fSafezoneRadius * radiusScale;
        bool insideSecondary = secondaryHeight && SafezoneSpecialHorizontalDistanceBetween(position, g_vSafezoneSpecialSecondary) <= g_fSafezoneRadius * radiusScale;
        return insidePrimary || insideSecondary;
    }

    if (g_iSafezonePreset == 45 && g_bSafezoneSpecialSecondarySet)
    {
        handled = true;
        float low = g_vSafeZoneCenter[2] < g_vSafezoneSpecialSecondary[2] ? g_vSafeZoneCenter[2] : g_vSafezoneSpecialSecondary[2];
        float high = g_vSafeZoneCenter[2] > g_vSafezoneSpecialSecondary[2] ? g_vSafeZoneCenter[2] : g_vSafezoneSpecialSecondary[2];
        if (position[2] < low - g_fSafezoneHeight || position[2] > high + g_fSafezoneHeight)
            return false;
        return SafezoneSpecialPointSegmentDistance2D(position, g_vSafeZoneCenter, g_vSafezoneSpecialSecondary) <= g_fSafezoneRadius * radiusScale;
    }

    return false;
}

bool SafezoneSpecialNodeIsDuplicate(const float position[3])
{
    for (int index = 0; index < g_iSafezoneSpecialNodeCount; index++)
    {
        if (GetVectorDistance(position, g_vSafezoneSpecialNodes[index]) <= 32.0)
            return true;
    }
    return false;
}

void SafezoneSpecialLoadNodes()
{
    g_iSafezoneSpecialNodeCount = 0;
    g_iSafezoneSpecialNode = 0;
    SafezoneCopyPosition(g_vSafeZoneCenter, g_vSafezoneSpecialNodes[g_iSafezoneSpecialNodeCount++]);

    for (int mark = 0; mark < g_iMarkCount && g_iSafezoneSpecialNodeCount < SAFEZONE_SPECIAL_NODE_MAX; mark++)
    {
        float position[3];
        SnapshotGetOrigin(g_Marks[mark], position);
        if (SafezoneSpecialNodeIsDuplicate(position))
            continue;

        float validated[3];
        SafezoneCopyPosition(position, validated);
        if (!SnapAndValidate(validated))
            continue;

        SafezoneCopyPosition(validated, g_vSafezoneSpecialNodes[g_iSafezoneSpecialNodeCount]);
        g_iSafezoneSpecialNodeCount++;
    }
}

void SafezoneSpecialMoveToNode(int index, bool announce)
{
    if (index < 0 || index >= g_iSafezoneSpecialNodeCount)
        return;

    g_iSafezoneSpecialNode = index;
    SafezoneCopyPosition(g_vSafezoneSpecialNodes[index], g_vSafeZoneCenter);
    g_bSafezoneHasStoredCenter = true;
    for (int client = 1; client <= MaxClients; client++)
        g_bSafezoneWasInside[client] = false;

    if (announce && g_bSafezoneChat && g_bSafeZoneActive)
        CPrintToChatAll("{green}[Special Safezone]{default} Node %d/%d aktif | X %.0f Y %.0f Z %.0f", index + 1, g_iSafezoneSpecialNodeCount, g_vSafeZoneCenter[0], g_vSafeZoneCenter[1], g_vSafeZoneCenter[2]);
    SafezoneActivationPulse();
}

bool SafezoneSpecialMoveSequential(bool announce)
{
    if (g_iSafezoneSpecialNodeCount < 2)
        return false;
    SafezoneSpecialMoveToNode((g_iSafezoneSpecialNode + 1) % g_iSafezoneSpecialNodeCount, announce);
    return true;
}

bool SafezoneSpecialMoveRandom(bool unvisitedOnly, bool announce)
{
    if (g_iSafezoneSpecialNodeCount < 2)
        return false;

    int candidates[SAFEZONE_SPECIAL_NODE_MAX];
    int count = 0;
    for (int index = 0; index < g_iSafezoneSpecialNodeCount; index++)
    {
        if (index == g_iSafezoneSpecialNode)
            continue;
        if (unvisitedOnly && g_bSafezoneSpecialVisited[index])
            continue;
        candidates[count++] = index;
    }

    if (count == 0 && unvisitedOnly)
    {
        for (int index = 0; index < g_iSafezoneSpecialNodeCount; index++)
            g_bSafezoneSpecialVisited[index] = false;
        g_bSafezoneSpecialVisited[g_iSafezoneSpecialNode] = true;
        for (int index = 0; index < g_iSafezoneSpecialNodeCount; index++)
        {
            if (index != g_iSafezoneSpecialNode)
                candidates[count++] = index;
        }
        if (g_bSafezoneChat)
            CPrintToChatAll("{green}[Expedition]{default} Semua node selesai; pusingan baharu dimulakan.");
    }

    if (count <= 0)
        return false;

    int next = candidates[GetRandomInt(0, count - 1)];
    g_bSafezoneSpecialVisited[next] = true;
    SafezoneSpecialMoveToNode(next, announce);
    return true;
}

bool SafezoneSpecialValidSurvivor(int client)
{
    return client >= 1 && client <= MaxClients && IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == 2;
}

int SafezoneSpecialCountSurvivors(bool insideOnly, bool includeDown)
{
    int count = 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!SafezoneSpecialValidSurvivor(client))
            continue;
        if (!includeDown && SafezoneSurvivorIsDown(client))
            continue;
        if (insideOnly && !SafezoneIsEntityInside(client))
            continue;
        count++;
    }
    return count;
}

int SafezoneSpecialCountTeamSurvivors()
{
    int count = 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && GetClientTeam(client) == 2)
            count++;
    }
    return count;
}

bool SafezoneSpecialAllSurvivorsInside()
{
    int alive = SafezoneSpecialCountSurvivors(false, true);
    return alive > 0 && SafezoneSpecialCountSurvivors(true, true) == alive;
}

int SafezoneSpecialCountThreats(float radiusScale)
{
    int count = 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 3)
            continue;
        float position[3];
        GetClientAbsOrigin(client, position);
        if (SafezoneIsPointInside(position, radiusScale))
            count++;
    }

    static const char classes[][] = {"infected", "witch"};
    for (int classIndex = 0; classIndex < sizeof(classes); classIndex++)
    {
        int entity = -1;
        while ((entity = FindEntityByClassname(entity, classes[classIndex])) != -1)
        {
            float position[3];
            if (SafezoneGetEntityOrigin(entity, position) && SafezoneIsPointInside(position, radiusScale))
                count++;
        }
    }
    return count;
}

int SafezoneSpecialFindLowestSurvivor(bool insideOnly)
{
    int target = 0;
    float lowestRatio = 999.0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!SafezoneSpecialValidSurvivor(client) || (insideOnly && !SafezoneIsEntityInside(client)))
            continue;

        int maximum = GetEntProp(client, Prop_Send, "m_iMaxHealth");
        if (maximum < 1)
            maximum = 100;
        float ratio = float(GetClientHealth(client)) / float(maximum);
        if (SafezoneSurvivorIsDown(client))
            ratio -= 1.0;
        if (ratio < lowestRatio)
        {
            lowestRatio = ratio;
            target = client;
        }
    }
    return target;
}

void SafezoneSpecialHealClient(int client, int amount)
{
    if (!SafezoneSpecialValidSurvivor(client) || SafezoneSurvivorIsDown(client) || amount <= 0)
        return;
    int maximum = GetEntProp(client, Prop_Send, "m_iMaxHealth");
    if (maximum < 1)
        maximum = 100;
    int health = GetClientHealth(client) + amount;
    if (health > maximum)
        health = maximum;
    SetEntityHealth(client, health);
}

void SafezoneSpecialReviveClient(int client, bool moveToCenter)
{
    if (!SafezoneSpecialValidSurvivor(client) || !SafezoneSurvivorIsDown(client))
        return;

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

    if (moveToCenter)
    {
        float rescue[3];
        SafezoneCopyPosition(g_vSafeZoneCenter, rescue);
        rescue[2] += 12.0;
        TeleportEntity(client, rescue, NULL_VECTOR, NULL_VECTOR);
    }
}

void SafezoneSpecialCleanseGroup()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!SafezoneSpecialValidSurvivor(client) || !SafezoneIsEntityInside(client))
            continue;
        ExtinguishEntity(client);
        if (HasEntProp(client, Prop_Send, "m_itTimer"))
            SetEntPropFloat(client, Prop_Send, "m_itTimer", -1.0);
        SafezoneReleasePinnedSurvivor(client);
    }
}

void SafezoneSpecialHealGroup(int amount)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (SafezoneSpecialValidSurvivor(client) && SafezoneIsEntityInside(client))
            SafezoneSpecialHealClient(client, amount);
    }
}

void SafezoneSpecialReviveGroup()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (SafezoneSpecialValidSurvivor(client) && SafezoneIsEntityInside(client))
            SafezoneSpecialReviveClient(client, false);
    }
}

void SafezoneSpecialGiveSupply()
{
    int lowest = SafezoneSpecialFindLowestSurvivor(true);
    for (int client = 1; client <= MaxClients; client++)
    {
        if (SafezoneSpecialValidSurvivor(client) && SafezoneIsEntityInside(client))
            ExecuteCheatCommand(client, "give", "ammo");
    }
    if (lowest > 0)
        ExecuteCheatCommand(lowest, "give", "pain_pills");
    SafezoneActivationPulse();
}

void SafezoneSpecialPurgeContained()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == 3 && !SafezoneIsBoss(client) && SafezoneIsEntityInside(client))
            ForcePlayerSuicide(client);
    }

    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "infected")) != -1)
    {
        if (SafezoneIsEntityInside(entity))
            AcceptEntityInput(entity, "Kill");
    }
    SafezoneActivationPulse();
}

void SafezoneSpecialSetProtection(bool enabled, const char[] name)
{
    if (g_bSafezoneSpecialProtection == enabled)
        return;
    g_bSafezoneSpecialProtection = enabled;
    SafezoneHandleProtectionPhaseChange(enabled, name);
}

void SafezoneSpecialApplyLayer25(bool announce)
{
    if (g_iSafezoneSpecialPhase == 0)
    {
        g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius;
        g_iSafezoneExtraEffects = g_iSafezoneSpecialBaseEffects | SZFX_PROJECTILE_SHIELD | SZFX_DAMAGE_SHIELD;
    }
    else
    {
        g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius * 0.62;
        g_iSafezoneExtraEffects = (g_iSafezoneSpecialBaseEffects & ~SZFX_PROJECTILE_SHIELD) | SZFX_RECOVERY | SZFX_ANTI_PIN | SZFX_CLEANSE;
    }
    if (announce && g_bSafezoneChat)
        CPrintToChatAll("{green}[Layered Shield]{default} Lapisan %s aktif.", g_iSafezoneSpecialPhase == 0 ? "luar" : "dalam");
}

void SafezoneSpecialApplyWaveGate(bool announce)
{
    if (g_iSafezoneSpecialPhase == 0)
        g_iSafezoneExtraEffects = g_iSafezoneSpecialBaseEffects | SZFX_ONE_WAY | SZFX_SLOW;
    else
        g_iSafezoneExtraEffects = (g_iSafezoneSpecialBaseEffects & ~SZFX_ONE_WAY) | SZFX_EXIT_SPRINT;
    if (announce && g_bSafezoneChat)
        CPrintToChatAll("{green}[Wave Gate]{default} Gate sekarang %s.", g_iSafezoneSpecialPhase == 0 ? "TERTUTUP" : "TERBUKA");
}

void SafezoneSpecialApplyUpgrade(bool announce)
{
    g_iSafezoneExtraEffects = g_iSafezoneSpecialBaseEffects;
    g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius + float(g_iSafezoneSpecialUpgradeLevel) * 35.0;
    g_fSafezoneIntegrityMax = g_fSafezoneSpecialBaseIntegrity + float(g_iSafezoneSpecialUpgradeLevel) * 60.0;

    switch (g_iSafezoneSpecialUpgradeBranch)
    {
        case 1:
            g_iSafezoneExtraEffects |= SZFX_RECOVERY | SZFX_CLEANSE | SZFX_HEALING_LINK;
        case 2:
            g_iSafezoneExtraEffects |= SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_ENTRY_ARMOR;
        case 3:
            g_iSafezoneExtraEffects |= SZFX_ELECTRIC | SZFX_WEAKNESS | SZFX_CHARGE;
    }

    if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
        g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
    if (announce && g_bSafezoneChat)
        CPrintToChatAll("{green}[Upgrade Tree]{default} Branch %d | Level %d/3.", g_iSafezoneSpecialUpgradeBranch, g_iSafezoneSpecialUpgradeLevel);
}

void SafezoneSpecialApplyFinaleStage(bool announce)
{
    g_iSafezoneExtraEffects = g_iSafezoneSpecialBaseEffects;
    switch (g_iSafezoneSpecialFinaleStage)
    {
        case 0:
        {
            g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius * 0.85;
            g_iSafezoneExtraEffects |= SZFX_RECOVERY | SZFX_SUPPLY;
        }
        case 1:
        {
            g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius;
            g_iSafezoneExtraEffects |= SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_COMMON_REFUGE;
        }
        case 2:
        {
            g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius * 1.15;
            g_iSafezoneExtraEffects |= SZFX_ANTI_PIN | SZFX_BOSS_REFUGE | SZFX_ENTRY_ARMOR;
        }
        default:
        {
            g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius * 1.25;
            g_iSafezoneExtraEffects |= SZFX_EXIT_SPRINT | SZFX_FALL_RESCUE | SZFX_PROJECTILE_SHIELD;
        }
    }
    if (announce && g_bSafezoneChat)
        CPrintToChatAll("{green}[Finale Fortress]{default} Stage %d/3 aktif.", g_iSafezoneSpecialFinaleStage);
    SafezoneActivationPulse();
}

bool SafezoneSpecialMapLooksOfficial(const char[] map)
{
    if (map[0] != 'c' && map[0] != 'C')
        return false;
    return map[1] >= '0' && map[1] <= '9' && StrContains(map, "m", false) > 1;
}

void SafezoneSpecialApplyMapProfile(bool announce)
{
    char map[64];
    GetCurrentMap(map, sizeof(map));
    bool finale = FindEntityByClassname(-1, "trigger_finale") != -1;
    bool official = SafezoneSpecialMapLooksOfficial(map);

    g_iSafezoneExtraEffects = g_iSafezoneSpecialBaseEffects;
    g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius;
    g_fSafezoneHeight = g_fSafezoneSpecialBaseHeight;
    g_fSafezoneIntegrityMax = g_fSafezoneSpecialBaseIntegrity;

    if (finale)
    {
        g_fSafezoneRadius = 650.0;
        g_fSafezoneIntegrityMax = 500.0;
        g_iSafezoneExtraEffects |= SZFX_DAMAGE_SHIELD | SZFX_PROJECTILE_SHIELD | SZFX_BOSS_REFUGE | SZFX_COMMON_REFUGE;
        g_iSafezoneSpecialPhase = 2;
    }
    else if (!official)
    {
        g_fSafezoneRadius = 525.0;
        g_fSafezoneHeight = 650.0;
        g_iSafezoneExtraEffects |= SZFX_FALL_RESCUE | SZFX_ENTRY_ARMOR | SZFX_ONE_WAY;
        g_iSafezoneSpecialPhase = 1;
    }
    else
    {
        g_iSafezoneExtraEffects |= SZFX_ANTI_PIN | SZFX_RECOVERY;
        g_iSafezoneSpecialPhase = 0;
    }

    if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
        g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
    if (announce && g_bSafezoneChat)
        CPrintToChatAll("{green}[Map-Aware]{default} %s -> profil %s.", map, finale ? "Finale" : (official ? "Official" : "Custom"));
}

void SafezoneSpecialPrepareActivation(int client, bool resumed)
{
    float now = GetGameTime();
    SafezoneSpecialLoadNodes();
    g_fSafezoneSpecialNextThink = now;

    if (!resumed)
    {
        g_fSafezoneSpecialProgress = 0.0;
        g_iSafezoneSpecialPhase = 0;
        g_bSafezoneSpecialProtection = true;
        for (int index = 0; index < SAFEZONE_SPECIAL_MARK_MAX; index++)
            g_bSafezoneSpecialVisited[index] = false;
    }

    switch (g_iSafezonePreset)
    {
        case 17:
        {
            g_iSafezoneSpecialPhase = 0;
            g_bSafezoneSpecialProtection = true;
            g_fSafezoneSpecialPhaseEnd = now + 20.0;
        }
        case 18, 22, 31, 33, 44, 51:
            g_fSafezoneSpecialNextAction = now;
        case 19, 40:
        {
            if (client > 0 && SafezoneSpecialValidSurvivor(client))
            {
                g_iSafezoneSpecialCarrierUserId = GetClientUserId(client);
                g_iSafezoneFollowUserId = g_iSafezoneSpecialCarrierUserId;
            }
            else
            {
                int savedCarrier = GetClientOfUserId(g_iSafezoneSpecialCarrierUserId);
                if (SafezoneSpecialValidSurvivor(savedCarrier) && !SafezoneSurvivorIsDown(savedCarrier))
                    g_iSafezoneFollowUserId = g_iSafezoneSpecialCarrierUserId;
                else if (g_iSafezonePreset == 19)
                {
                    for (int survivor = 1; survivor <= MaxClients; survivor++)
                    {
                        if (!SafezoneSpecialValidSurvivor(survivor) || SafezoneSurvivorIsDown(survivor))
                            continue;
                        g_iSafezoneSpecialCarrierUserId = GetClientUserId(survivor);
                        g_iSafezoneFollowUserId = g_iSafezoneSpecialCarrierUserId;
                        break;
                    }
                }
                else
                {
                    g_iSafezoneSpecialCarrierUserId = 0;
                    g_iSafezoneFollowUserId = 0;
                }
            }
        }
        case 21:
            g_fSafezoneSpecialNextAction = now + 25.0;
        case 23:
        {
            if (!resumed || g_iSafezoneSpecialCharges < 0)
                g_iSafezoneSpecialCharges = SAFEZONE_SPECIAL_RESCUE_CHARGES;
            g_fSafezoneSpecialNextAction = now + 1.0;
        }
        case 24:
            g_fSafezoneSpecialNextAction = now;
        case 25:
        {
            g_iSafezoneSpecialPhase = 0;
            g_fSafezoneSpecialPhaseEnd = now + 10.0;
            SafezoneSpecialApplyLayer25(false);
        }
        case 26:
            g_fSafezoneSpecialPhaseEnd = now + 8.0;
        case 28:
        {
            if (!resumed || g_fSafezoneSpecialSharedPool <= 0.0)
                g_fSafezoneSpecialSharedPool = 250.0;
            g_fSafezoneSpecialNextAction = now + 1.0;
        }
        case 29:
        {
            if (!resumed || g_iSafezoneSpecialCharges < 0)
                g_iSafezoneSpecialCharges = SAFEZONE_SPECIAL_MINE_CHARGES;
            g_fSafezoneSpecialNextAction = now + 30.0;
        }
        case 32:
        {
            g_iSafezoneSpecialPhase = 0;
            g_fSafezoneSpecialNextAction = now + 25.0;
        }
        case 34:
            g_fSafezoneSpecialNextAction = now + 8.0;
        case 35:
            SafezoneSpecialApplyUpgrade(false);
        case 36, 37, 38, 48, 49:
            g_fSafezoneSpecialNextAction = now + 1.0;
        case 39:
        {
            if (!g_bSafezoneSpecialSecondarySet && g_iSafezoneSpecialNodeCount > 1)
            {
                SafezoneCopyPosition(g_vSafezoneSpecialNodes[1], g_vSafezoneSpecialSecondary);
                g_bSafezoneSpecialSecondarySet = true;
            }
        }
        case 41:
        {
            if (!g_bSafezoneSpecialFallbackSet && g_iSafezoneSpecialNodeCount > 1)
            {
                SafezoneCopyPosition(g_vSafezoneSpecialNodes[1], g_vSafezoneSpecialFallback);
                g_bSafezoneSpecialFallbackSet = true;
            }
        }
        case 42:
            SafezoneSpecialApplyFinaleStage(false);
        case 45:
        {
            if (!g_bSafezoneSpecialSecondarySet && g_iSafezoneSpecialNodeCount > 1)
            {
                SafezoneCopyPosition(g_vSafezoneSpecialNodes[1], g_vSafezoneSpecialSecondary);
                g_bSafezoneSpecialSecondarySet = true;
            }
        }
        case 46:
        {
            g_bSafezoneSpecialProtection = false;
            g_bSafezoneSpecialHordeSeen = false;
            g_iSafezoneSpecialThreatPeak = 0;
            g_fSafezoneSpecialPhaseEnd = 0.0;
        }
        case 47:
        {
            g_iSafezoneSpecialPhase = 0;
            g_fSafezoneSpecialPhaseEnd = now + 12.0;
            SafezoneSpecialApplyWaveGate(false);
        }
        case 50:
        {
            if (!g_bSafezoneSpecialRecallSet)
            {
                SafezoneCopyPosition(g_vSafeZoneCenter, g_vSafezoneSpecialRecall);
                g_bSafezoneSpecialRecallSet = true;
            }
        }
        case 52:
            SafezoneSpecialApplyMapProfile(false);
        case 53:
        {
            if (!resumed)
                g_fSafezoneSpecialPower = 0.0;
            g_fSafezoneSpecialNextAction = now;
        }
        case 55:
        {
            if (!g_bSafezoneSpecialSecondarySet)
            {
                if (g_iSafezoneSpecialNodeCount > 1)
                {
                    SafezoneCopyPosition(g_vSafezoneSpecialNodes[1], g_vSafezoneSpecialSecondary);
                    g_bSafezoneSpecialSecondarySet = true;
                }
                else
                {
                    float angles[3] = {0.0, 0.0, 0.0};
                    float direction[3] = {1.0, 0.0, 0.0};
                    if (client > 0 && client <= MaxClients && IsClientInGame(client))
                    {
                        GetClientEyeAngles(client, angles);
                        angles[0] = 0.0;
                        angles[2] = 0.0;
                        GetAngleVectors(angles, direction, NULL_VECTOR, NULL_VECTOR);
                        NormalizeVector(direction, direction);
                    }
                    SafezoneCopyPosition(g_vSafeZoneCenter, g_vSafezoneSpecialSecondary);
                    g_vSafezoneSpecialSecondary[0] += direction[0] * (g_fSafezoneRadius * 0.62);
                    g_vSafezoneSpecialSecondary[1] += direction[1] * (g_fSafezoneRadius * 0.62);
                    g_bSafezoneSpecialSecondarySet = true;
                }
            }
            for (int survivor = 1; survivor <= MaxClients; survivor++)
                g_fSafezoneSpecialClientReady[survivor] = now + 2.0;
        }
    }
}

void SafezoneSpecialRecordKill(float points, int attacker)
{
    if (!g_bSafeZoneActive || points <= 0.0)
        return;

    if (g_iSafezonePreset == 53)
    {
        // Obelisk only charges from kills made by a Survivor standing inside
        // either active Obelisk safezone geometry.
        if (!SafezoneSpecialValidSurvivor(attacker) || !SafezoneIsEntityInside(attacker))
            return;
        g_fSafezoneSpecialPower += points;
        if (g_fSafezoneSpecialPower > 100.0)
            g_fSafezoneSpecialPower = 100.0;
    }
    else if (g_iSafezonePreset == 24)
    {
        g_fSafezoneSpecialPower += points;
        if (g_fSafezoneSpecialPower > 100.0)
            g_fSafezoneSpecialPower = 100.0;
    }
    else if (g_iSafezonePreset == 35)
    {
        g_fSafezoneSpecialPower += points;
        while (g_fSafezoneSpecialPower >= 100.0 && g_iSafezoneSpecialUpgradeLevel < 3)
        {
            g_fSafezoneSpecialPower -= 100.0;
            g_iSafezoneSpecialUpgradeLevel++;
            SafezoneSpecialApplyUpgrade(true);
        }
        if (g_iSafezoneSpecialUpgradeLevel >= 3 && g_fSafezoneSpecialPower > 100.0)
            g_fSafezoneSpecialPower = 100.0;
    }
    else if (g_iSafezonePreset == 38)
    {
        g_fSafezoneSpecialReserve += points * 0.25;
        if (g_fSafezoneSpecialReserve > g_fSafezoneSpecialBaseIntegrity)
            g_fSafezoneSpecialReserve = g_fSafezoneSpecialBaseIntegrity;
    }
}

void SafezoneSpecialRunPurificationPhase()
{
    switch (g_iSafezoneSpecialPhase)
    {
        case 0: SafezoneSpecialCleanseGroup();
        case 1: SafezoneSpecialHealGroup(18);
        case 2:
        {
            SafezoneSpecialReviveGroup();
            g_fSafezoneIntegrity += 40.0;
            if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
                g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
        }
    }
    if (g_bSafezoneChat)
        CPrintToChatAll("{green}[Purification]{default} Ritual phase %d/3 selesai.", g_iSafezoneSpecialPhase + 1);
    SafezoneActivationPulse();
    g_iSafezoneSpecialPhase = (g_iSafezoneSpecialPhase + 1) % 3;
}

void SafezoneSpecialUpdateCasualtyScaling()
{
    int total = SafezoneSpecialCountTeamSurvivors();
    int alive = SafezoneSpecialCountSurvivors(false, true);
    if (total < 1)
        total = alive > 0 ? alive : 1;
    int missing = total - alive;
    if (missing < 0)
        missing = 0;

    g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius + float(missing) * 75.0;
    if (g_fSafezoneRadius > 900.0)
        g_fSafezoneRadius = 900.0;
    g_iSafezoneExtraEffects = g_iSafezoneSpecialBaseEffects;
    if (missing >= 1)
        g_iSafezoneExtraEffects |= SZFX_ENTRY_ARMOR | SZFX_RECOVERY;
    if (missing >= 2)
        g_iSafezoneExtraEffects |= SZFX_PROJECTILE_SHIELD | SZFX_COMMON_REFUGE;
    if (missing >= 3)
        g_iSafezoneExtraEffects |= SZFX_BOSS_REFUGE | SZFX_FALL_RESCUE;
}

void SafezoneSpecialUpdateClassCounter()
{
    int counts[9];
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != 3 || !SafezoneIsEntityInside(client, 1.50))
            continue;
        int zombieClass = GetEntProp(client, Prop_Send, "m_zombieClass");
        if (zombieClass >= 1 && zombieClass <= 8)
            counts[zombieClass]++;
    }

    int dominant = 0;
    for (int zombieClass = 1; zombieClass <= 8; zombieClass++)
    {
        if (dominant == 0 || counts[zombieClass] > counts[dominant])
            dominant = zombieClass;
    }
    if (counts[dominant] <= 0)
        dominant = 0;

    g_iSafezoneSpecialCounterClass = dominant;
    g_iSafezoneExtraEffects = g_iSafezoneSpecialBaseEffects;
    switch (dominant)
    {
        case 1, 3, 5, 6: g_iSafezoneExtraEffects |= SZFX_ANTI_PIN | SZFX_ENTRY_ARMOR;
        case 2: g_iSafezoneExtraEffects |= SZFX_CLEANSE | SZFX_DAMAGE_SHIELD;
        case 4: g_iSafezoneExtraEffects |= SZFX_PROJECTILE_SHIELD | SZFX_EXIT_SPRINT;
        case 8: g_iSafezoneExtraEffects |= SZFX_BOSS_REFUGE | SZFX_PROJECTILE_SHIELD | SZFX_DAMAGE_SHIELD;
    }
}

void SafezoneSpecialTransferGridPower()
{
    if (g_iSafezoneSpecialNodeCount < 2)
        return;

    int bestNode = g_iSafezoneSpecialNode;
    int bestCount = -1;
    for (int node = 0; node < g_iSafezoneSpecialNodeCount; node++)
    {
        int nearby = 0;
        for (int client = 1; client <= MaxClients; client++)
        {
            if (!SafezoneSpecialValidSurvivor(client))
                continue;
            float position[3];
            GetClientAbsOrigin(client, position);
            if (SafezoneSpecialHorizontalDistanceBetween(position, g_vSafezoneSpecialNodes[node]) <= g_fSafezoneRadius)
                nearby++;
        }
        if (nearby > bestCount)
        {
            bestCount = nearby;
            bestNode = node;
        }
    }

    if (bestNode != g_iSafezoneSpecialNode)
        SafezoneSpecialMoveToNode(bestNode, true);
}

void SafezoneSpecialUpdatePopulation()
{
    int alive = SafezoneSpecialCountSurvivors(false, true);
    if (alive < 1)
        alive = 1;
    if (alive == g_iSafezoneSpecialLastPopulation)
        return;

    g_iSafezoneSpecialLastPopulation = alive;
    g_fSafezoneRadius = g_fSafezoneSpecialBaseRadius + float(alive - 1) * 42.0;
    if (g_fSafezoneRadius > 1000.0)
        g_fSafezoneRadius = 1000.0;
    g_fSafezoneIntegrityMax = g_fSafezoneSpecialBaseIntegrity + float(alive - 1) * 35.0;
    if (g_fSafezoneIntegrityMax > 900.0)
        g_fSafezoneIntegrityMax = 900.0;
    if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
        g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;

    if (g_bSafezoneChat)
        CPrintToChatAll("{green}[Population Zone]{default} %d survivor | Radius %.0f | Integrity %.0f.", alive, g_fSafezoneRadius, g_fSafezoneIntegrityMax);
}

void SafezoneSpecialUpdateSeparation(float now)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!SafezoneSpecialValidSurvivor(client))
            continue;
        float position[3];
        GetClientAbsOrigin(client, position);
        bool separated = SafezoneHorizontalDistance(position) > g_fSafezoneRadius * 1.40;
        if (!separated)
        {
            g_fSafezoneSpecialClientReady[client] = 0.0;
            continue;
        }

        SafezoneStartExitSprint(client);
        if (now >= g_fSafezoneSpecialClientReady[client])
        {
            g_fSafezoneSpecialClientReady[client] = now + 8.0;
            if (!IsFakeClient(client))
                PrintCenterText(client, "REGROUP: %.0f units", SafezoneHorizontalDistance(position));
            if (g_bSafezoneChat)
                CPrintToChat(client, "{green}[Anti-Separation]{default} Kembali ke beacon | X %.0f Y %.0f.", g_vSafeZoneCenter[0], g_vSafeZoneCenter[1]);
        }
    }
}

void SafezoneSpecialTryRescueAnchor(float now)
{
    if (g_iSafezoneSpecialCharges <= 0 || now < g_fSafezoneSpecialNextAction)
        return;
    g_fSafezoneSpecialNextAction = now + 1.0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!SafezoneSurvivorIsDown(client) || SafezoneIsEntityInside(client))
            continue;
        SafezoneSpecialReviveClient(client, true);
        g_iSafezoneSpecialCharges--;
        if (g_bSafezoneChat)
            CPrintToChatAll("{green}[Rescue Anchor]{default} %N dipanggil balik | Charge %d/%d.", client, g_iSafezoneSpecialCharges, SAFEZONE_SPECIAL_RESCUE_CHARGES);
        SafezoneActivationPulse();
        return;
    }
}

void SafezoneSpecialObeliskDischarge(bool announce)
{
    if (g_iSafezonePreset != 53 || g_fSafezoneSpecialPower < 100.0)
        return;

    g_fSafezoneSpecialPower = 0.0;
    g_fSafezoneIntegrity += 100.0;
    if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
        g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
    SafezoneSpecialCleanseGroup();
    SafezoneSpecialHealGroup(20);
    SafezoneActivationPulse();
    if (announce && g_bSafezoneChat)
        CPrintToChatAll("{green}[Obelisk]{default} Charge penuh dilepaskan | Heal + Cleanse + Integrity burst.");
}

void SafezoneSpecialUpdateRift(float now)
{
    if (g_iSafezonePreset != 55 || !g_bSafezoneSpecialSecondarySet)
        return;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!SafezoneSpecialValidSurvivor(client))
            continue;
        if (now < g_fSafezoneSpecialClientReady[client])
            continue;

        float position[3];
        GetClientAbsOrigin(client, position);
        float distA = SafezoneSpecialHorizontalDistanceBetween(position, g_vSafeZoneCenter);
        float distB = SafezoneSpecialHorizontalDistanceBetween(position, g_vSafezoneSpecialSecondary);
        if (distA > 58.0 && distB > 58.0)
            continue;

        float destination[3];
        if (distA <= distB)
            SafezoneCopyPosition(g_vSafezoneSpecialSecondary, destination);
        else
            SafezoneCopyPosition(g_vSafeZoneCenter, destination);
        destination[2] += 12.0;
        TeleportEntity(client, destination, NULL_VECTOR, NULL_VECTOR);
        g_fSafezoneSpecialClientReady[client] = now + 2.5;
        if (!IsFakeClient(client))
            PrintCenterText(client, "RIFT TRANSFER");
    }
}

void SafezoneUpdateExtendedPreset(float now)
{
    if (g_iSafezonePreset < 17 || g_iSafezonePreset > SAFEZONE_SPECIAL_MAX_PRESET)
        return;
    if (now < g_fSafezoneSpecialNextThink)
        return;
    g_fSafezoneSpecialNextThink = now + 0.50;

    switch (g_iSafezonePreset)
    {
        case 17:
        {
            if (!g_bSafezoneSpecialProtection && g_fSafezoneIntegrity < g_fSafezoneIntegrityMax)
            {
                g_fSafezoneIntegrity += 5.0;
                if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
                    g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
            }
            if (now >= g_fSafezoneSpecialPhaseEnd)
            {
                g_iSafezoneSpecialPhase = g_iSafezoneSpecialPhase == 0 ? 1 : 0;
                bool protection = g_iSafezoneSpecialPhase == 0;
                SafezoneSpecialSetProtection(protection, "Siege Fortress");
                g_fSafezoneSpecialPhaseEnd = now + (protection ? 20.0 : 10.0);
            }
        }
        case 18:
        {
            if (now < g_fSafezoneSpecialNextAction)
                return;
            if (SafezoneSpecialAllSurvivorsInside())
                g_fSafezoneSpecialProgress += 0.50;
            else
                g_fSafezoneSpecialProgress -= 0.75;
            if (g_fSafezoneSpecialProgress < 0.0)
                g_fSafezoneSpecialProgress = 0.0;
            if (g_fSafezoneSpecialProgress >= 20.0)
            {
                g_fSafezoneSpecialProgress = 0.0;
                g_fSafezoneSpecialNextAction = now + 10.0;
                g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
                SafezoneActivationPulse();
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Evacuation]{default} Semua survivor bertahan 20 saat; beacon siap.");
            }
        }
        case 20:
        {
            int threats = SafezoneSpecialCountThreats(1.0);
            if (threats > 0)
                g_fSafezoneSpecialProgress += 0.50;
            else
                g_fSafezoneSpecialProgress = 0.0;
            if (g_fSafezoneSpecialProgress >= 8.0)
            {
                SafezoneSpecialPurgeContained();
                g_fSafezoneSpecialProgress = 0.0;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Quarantine]{default} Kitaran lockdown selesai.");
            }
        }
        case 21:
        {
            if (now >= g_fSafezoneSpecialNextAction)
            {
                SafezoneSpecialMoveSequential(true);
                g_fSafezoneSpecialNextAction = now + 25.0;
            }
        }
        case 22:
        {
            int survivors = SafezoneSpecialCountSurvivors(true, true);
            int threats = SafezoneSpecialCountThreats(1.0);
            if (survivors > 0 && threats == 0)
                g_fSafezoneSpecialProgress += float(survivors) * 1.25;
            else
                g_fSafezoneSpecialProgress -= threats > 0 ? 2.0 : 0.75;
            if (g_fSafezoneSpecialProgress < 0.0)
                g_fSafezoneSpecialProgress = 0.0;
            if (g_fSafezoneSpecialProgress >= 100.0)
            {
                g_fSafezoneSpecialProgress = 0.0;
                g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
                SafezoneSpecialHealGroup(20);
                SafezoneActivationPulse();
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Capture Beacon]{default} Kawasan dikuasai; integrity dipulihkan.");
            }
        }
        case 23:
            SafezoneSpecialTryRescueAnchor(now);
        case 24: { /* Charge is spent manually through Preset Controls. */ }
        case 25:
        {
            if (now >= g_fSafezoneSpecialPhaseEnd)
            {
                g_iSafezoneSpecialPhase = g_iSafezoneSpecialPhase == 0 ? 1 : 0;
                SafezoneSpecialApplyLayer25(true);
                g_fSafezoneSpecialPhaseEnd = now + 10.0;
            }
        }
        case 26:
        {
            if (now >= g_fSafezoneSpecialPhaseEnd)
            {
                SafezoneSpecialRunPurificationPhase();
                g_fSafezoneSpecialPhaseEnd = now + 8.0;
            }
        }
        case 27:
            SafezoneSpecialUpdateCasualtyScaling();
        case 28:
        {
            g_fSafezoneSpecialSharedPool += 0.75;
            if (g_fSafezoneSpecialSharedPool > 300.0)
                g_fSafezoneSpecialSharedPool = 300.0;
            if (now >= g_fSafezoneSpecialNextAction && g_fSafezoneSpecialSharedPool >= 1.0)
            {
                g_fSafezoneSpecialNextAction = now + 1.0;
                int target = SafezoneSpecialFindLowestSurvivor(true);
                if (target > 0 && !SafezoneSurvivorIsDown(target))
                {
                    int spend = g_fSafezoneSpecialSharedPool >= 6.0 ? 6 : RoundToFloor(g_fSafezoneSpecialSharedPool);
                    SafezoneSpecialHealClient(target, spend);
                    g_fSafezoneSpecialSharedPool -= float(spend);
                }
            }
        }
        case 29:
        {
            if (now >= g_fSafezoneSpecialNextAction && g_iSafezoneSpecialCharges < SAFEZONE_SPECIAL_MINE_CHARGES)
            {
                g_iSafezoneSpecialCharges++;
                g_fSafezoneSpecialNextAction = now + 30.0;
            }
        }
        case 31:
        {
            if (!SafezoneSpecialAllSurvivorsInside() || now - g_fSafezoneSpecialLastShot < 8.0)
                g_fSafezoneSpecialProgress = 0.0;
            else
                g_fSafezoneSpecialProgress += 0.50;
            if (g_fSafezoneSpecialProgress >= 8.0)
            {
                g_fSafezoneSpecialProgress = 0.0;
                SafezoneSpecialMoveSequential(true);
            }
        }
        case 32:
        {
            if (g_iSafezoneSpecialPhase == 0 && now >= g_fSafezoneSpecialNextAction - 5.0)
            {
                g_iSafezoneSpecialPhase = 1;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Storm Eye]{default} Relokasi rawak dalam 5 saat.");
            }
            if (now >= g_fSafezoneSpecialNextAction)
            {
                SafezoneSpecialMoveRandom(false, true);
                g_iSafezoneSpecialPhase = 0;
                g_fSafezoneSpecialNextAction = now + 25.0;
            }
        }
        case 33:
        {
            g_fSafezoneSpecialProgress = SafezoneSpecialAllSurvivorsInside() ? g_fSafezoneSpecialProgress + 0.50 : 0.0;
            if (g_fSafezoneSpecialProgress >= 10.0)
            {
                g_fSafezoneSpecialProgress = 0.0;
                SafezoneSpecialMoveSequential(true);
            }
        }
        case 34:
        {
            if (now >= g_fSafezoneSpecialNextAction)
            {
                SafezoneSpecialTransferGridPower();
                g_fSafezoneSpecialNextAction = now + 8.0;
            }
        }
        case 36:
        {
            if (now < g_fSafezoneSpecialNextAction)
                return;
            g_fSafezoneSpecialNextAction = now + 1.0;
            int target = SafezoneSpecialFindLowestSurvivor(true);
            for (int survivor = 1; survivor <= MaxClients; survivor++)
            {
                if (survivor != target)
                    g_fSafezoneSpecialClientReady[survivor] = 0.0;
            }
            if (target > 0)
            {
                if (SafezoneSurvivorIsDown(target))
                {
                    if (g_fSafezoneSpecialClientReady[target] <= 0.0)
                        g_fSafezoneSpecialClientReady[target] = now + 4.0;
                    else if (now >= g_fSafezoneSpecialClientReady[target])
                    {
                        SafezoneSpecialReviveClient(target, false);
                        g_fSafezoneSpecialClientReady[target] = 0.0;
                    }
                }
                else
                {
                    g_fSafezoneSpecialClientReady[target] = 0.0;
                    SafezoneSpecialHealClient(target, 10);
                }
            }
        }
        case 37:
        {
            if (now >= g_fSafezoneSpecialNextAction)
            {
                SafezoneSpecialUpdateClassCounter();
                g_fSafezoneSpecialNextAction = now + 1.0;
            }
        }
        case 38:
        {
            if (now < g_fSafezoneSpecialNextAction)
                return;
            g_fSafezoneSpecialNextAction = now + 1.0;
            if (g_fSafezoneIntegrity >= g_fSafezoneIntegrityMax * 0.80)
            {
                g_fSafezoneSpecialReserve += 2.0;
                if (g_fSafezoneSpecialReserve > g_fSafezoneSpecialBaseIntegrity)
                    g_fSafezoneSpecialReserve = g_fSafezoneSpecialBaseIntegrity;
            }
            if ((g_bSafezoneCollapsed || g_fSafezoneIntegrity < g_fSafezoneIntegrityMax * 0.35) && g_fSafezoneSpecialReserve > 0.0)
            {
                float transfer = g_fSafezoneSpecialReserve > 25.0 ? 25.0 : g_fSafezoneSpecialReserve;
                g_fSafezoneSpecialReserve -= transfer;
                g_fSafezoneIntegrity += transfer;
                if (g_fSafezoneIntegrity > g_fSafezoneIntegrityMax)
                    g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
                if (g_bSafezoneCollapsed && g_fSafezoneIntegrity >= g_fSafezoneIntegrityMax * 0.25)
                    g_bSafezoneCollapsed = false;
            }
        }
        case 41:
        {
            if (g_bSafezoneCollapsed && !g_bSafezoneSpecialFallbackUsed && g_bSafezoneSpecialFallbackSet)
            {
                SafezoneCopyPosition(g_vSafezoneSpecialFallback, g_vSafeZoneCenter);
                g_bSafezoneSpecialFallbackUsed = true;
                g_bSafezoneCollapsed = false;
                g_fSafezoneIntegrity = g_fSafezoneIntegrityMax * 0.50;
                if (g_bSafezoneChat)
                    CPrintToChatAll("{green}[Fallback]{default} Pertahanan runtuh; node simpanan mengambil alih.");
                SafezoneActivationPulse();
            }
        }
        case 44:
        {
            g_fSafezoneSpecialProgress = SafezoneSpecialAllSurvivorsInside() ? g_fSafezoneSpecialProgress + 0.50 : 0.0;
            if (g_fSafezoneSpecialProgress >= 8.0)
            {
                g_fSafezoneSpecialProgress = 0.0;
                SafezoneSpecialCleanseGroup();
                SafezoneSpecialHealGroup(12);
                SafezoneSpecialMoveSequential(true);
            }
        }
        case 46:
        {
            int threats = SafezoneSpecialCountThreats(1.40);
            if (threats > g_iSafezoneSpecialThreatPeak)
                g_iSafezoneSpecialThreatPeak = threats;
            if (threats >= 15)
                g_bSafezoneSpecialHordeSeen = true;

            if (!g_bSafezoneSpecialProtection && g_bSafezoneSpecialHordeSeen && threats <= 4)
            {
                SafezoneSpecialSetProtection(true, "Horde Break");
                g_fSafezoneSpecialPhaseEnd = now + 15.0;
                SafezoneSpecialGiveSupply();
            }
            else if (g_bSafezoneSpecialProtection && now >= g_fSafezoneSpecialPhaseEnd)
            {
                SafezoneSpecialSetProtection(false, "Horde Break");
                g_bSafezoneSpecialHordeSeen = false;
                g_iSafezoneSpecialThreatPeak = 0;
            }
        }
        case 47:
        {
            if (now >= g_fSafezoneSpecialPhaseEnd)
            {
                g_iSafezoneSpecialPhase = g_iSafezoneSpecialPhase == 0 ? 1 : 0;
                SafezoneSpecialApplyWaveGate(true);
                g_fSafezoneSpecialPhaseEnd = now + 12.0;
            }
        }
        case 48:
        {
            if (now >= g_fSafezoneSpecialNextAction)
            {
                SafezoneSpecialUpdatePopulation();
                g_fSafezoneSpecialNextAction = now + 1.0;
            }
        }
        case 49:
        {
            if (now >= g_fSafezoneSpecialNextAction)
            {
                SafezoneSpecialUpdateSeparation(now);
                g_fSafezoneSpecialNextAction = now + 1.0;
            }
        }
        case 51:
        {
            g_fSafezoneSpecialProgress = SafezoneSpecialAllSurvivorsInside() ? g_fSafezoneSpecialProgress + 0.50 : 0.0;
            if (g_fSafezoneSpecialProgress >= 8.0)
            {
                g_fSafezoneSpecialProgress = 0.0;
                g_bSafezoneSpecialVisited[g_iSafezoneSpecialNode] = true;
                SafezoneSpecialMoveRandom(true, true);
            }
        }
        case 53:
            SafezoneSpecialObeliskDischarge(true);
        case 55:
            SafezoneSpecialUpdateRift(now);
    }
}

bool SafezoneSpecialProcessThreat(int entity, const float position[3], bool inside)
{
    if (g_bSafezoneCollapsed)
        return false;

    if (g_iSafezonePreset == 29 && entity > 0 && entity < SAFEZONE_ENTITY_LIMIT)
    {
        bool entered = inside && !g_bSafezoneSpecialMineInside[entity];
        g_bSafezoneSpecialMineInside[entity] = inside;
        if (entered && g_iSafezoneSpecialCharges > 0 && GetGameTime() >= g_fSafezoneSpecialMineReady[entity])
        {
            g_iSafezoneSpecialCharges--;
            g_fSafezoneSpecialMineReady[entity] = GetGameTime() + 3.0;
            SDKHooks_TakeDamage(entity, 0, 0, SafezoneIsBoss(entity) ? 35.0 : 60.0, DMG_BLAST);
            SafezonePushEntity(entity, SafezoneIsBoss(entity) ? 450.0 : 720.0, 180.0);
            return true;
        }
    }

    if (g_iSafezonePreset == 43)
    {
        float distance = SafezoneSpecialHorizontalDistanceBetween(position, g_vSafeZoneCenter);
        if (distance < g_fSafezoneRadius * 0.72)
            SafezonePushEntity(entity, SafezoneIsBoss(entity) ? 360.0 : 620.0, 80.0);
        else if (distance > g_fSafezoneRadius && distance <= g_fSafezoneRadius * 1.45)
            SafezonePullEntity(entity, SafezoneIsBoss(entity) ? 220.0 : 360.0);
        else if (entity <= MaxClients && g_bSafezoneSlowed[entity])
            SafezoneRestoreSlowClient(entity);
        return true;
    }

    if (g_iSafezonePreset == 45 && g_bSafezoneSpecialSecondarySet)
    {
        if (!inside)
        {
            if (entity <= MaxClients && g_bSafezoneSlowed[entity])
                SafezoneRestoreSlowClient(entity);
            return true;
        }

        float now = GetGameTime();
        bool ready = entity >= SAFEZONE_ENTITY_LIMIT || now >= g_fSafezoneEntityNextTick[entity];
        if (ready)
        {
            if (entity < SAFEZONE_ENTITY_LIMIT)
                g_fSafezoneEntityNextTick[entity] = now + 0.50;
            SafezoneSpecialPushFromCorridor(entity, position, SafezoneIsBoss(entity) ? 400.0 : 680.0, 110.0);
        }
        return true;
    }

    return false;
}

void SafezoneSpecialProcessSurvivor(int client, bool inside)
{
    if (g_iSafezonePreset == 36 && (!inside || !SafezoneSurvivorIsDown(client)))
        g_fSafezoneSpecialClientReady[client] = 0.0;

    if (g_iSafezonePreset == 49 && !inside)
    {
        float position[3];
        GetClientAbsOrigin(client, position);
        if (SafezoneHorizontalDistance(position) > g_fSafezoneRadius * 1.40)
            SafezoneStartExitSprint(client);
    }
}

public void Event_SafezoneSpecialWeaponFire(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bSafeZoneActive || g_iSafezonePreset != 31)
        return;
    int client = SafezoneResolveEventClient(event.GetInt("userid"));
    if (!SafezoneSpecialValidSurvivor(client) || !SafezoneIsEntityInside(client))
        return;
    g_fSafezoneSpecialLastShot = GetGameTime();
    g_fSafezoneSpecialProgress = 0.0;
}

public void Event_SafezoneSpecialFinale(Event event, const char[] name, bool dontBroadcast)
{
    if (!g_bSafeZoneActive || g_iSafezonePreset != 42)
        return;

    if (StrEqual(name, "finale_start"))
        g_iSafezoneSpecialFinaleStage = 1;
    else if (StrEqual(name, "finale_escape_start"))
        g_iSafezoneSpecialFinaleStage = 2;
    else if (StrEqual(name, "finale_vehicle_ready"))
        g_iSafezoneSpecialFinaleStage = 3;
    SafezoneSpecialApplyFinaleStage(true);
}

void SafezoneSpecialAddStatus(Menu menu, const char[] text)
{
    menu.AddItem("special_status", text, ITEMDRAW_DISABLED);
}

void SafezoneSpecialAddPresetControls(Menu menu)
{
    char status[128];
    float now = GetGameTime();
    float remaining = g_fSafezoneSpecialPhaseEnd - now;
    if (remaining < 0.0)
        remaining = 0.0;

    switch (g_iSafezonePreset)
    {
        case 17:
        {
            Format(status, sizeof(status), "%s | %.0fs", g_bSafezoneSpecialProtection ? "SIEGE" : "REPAIR", remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_phase", "Switch Siege / Repair Now");
        }
        case 18:
        {
            Format(status, sizeof(status), "Evacuation: %.1f / 20s", g_fSafezoneSpecialProgress);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_reset", "Reset Countdown");
        }
        case 19:
        {
            int carrier = GetClientOfUserId(g_iSafezoneFollowUserId);
            if (carrier > 0 && IsClientInGame(carrier))
                Format(status, sizeof(status), "Carrier: %N", carrier);
            else
                strcopy(status, sizeof(status), "Carrier: DROPPED");
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_claim", "Claim Caravan Carrier");
        }
        case 20:
        {
            Format(status, sizeof(status), "Lockdown: %.1f / 8s", g_fSafezoneSpecialProgress);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_purge", "Run Quarantine Purge Now");
        }
        case 21:
        {
            Format(status, sizeof(status), "Network node %d/%d", g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Activate Next Saved Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
            menu.AddItem("sp_reload_nodes", "Reload Nodes From Saved Marks");
        }
        case 22:
        {
            Format(status, sizeof(status), "Capture: %.0f%%", g_fSafezoneSpecialProgress);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_reset", "Reset Capture Progress");
        }
        case 23:
        {
            Format(status, sizeof(status), "Rescue charges: %d/%d", g_iSafezoneSpecialCharges, SAFEZONE_SPECIAL_RESCUE_CHARGES);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recharge", "Recharge Rescue Anchor");
        }
        case 24:
        {
            Format(status, sizeof(status), "Forge charge: %.0f%%", g_fSafezoneSpecialPower);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_forge", "Forge Supply Now", g_fSafezoneSpecialPower >= 100.0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 25:
        {
            Format(status, sizeof(status), "Layer: %s | %.0fs", g_iSafezoneSpecialPhase == 0 ? "OUTER" : "INNER", remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_layer", "Switch Shield Layer");
        }
        case 26:
        {
            Format(status, sizeof(status), "Ritual phase: %d/3 | %.0fs", g_iSafezoneSpecialPhase + 1, remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_ritual", "Run Current Ritual Phase");
        }
        case 27:
        {
            Format(status, sizeof(status), "Dynamic radius: %.0f", g_fSafezoneRadius);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recalc", "Recalculate Casualty Scale");
        }
        case 28:
        {
            Format(status, sizeof(status), "Recovery pool: %.0f/300", g_fSafezoneSpecialSharedPool);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_refill_pool", "Refill Shared Pool");
        }
        case 29:
        {
            Format(status, sizeof(status), "Boundary mines: %d/%d", g_iSafezoneSpecialCharges, SAFEZONE_SPECIAL_MINE_CHARGES);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recharge", "Recharge Mine Network");
        }
        case 30:
            SafezoneSpecialAddStatus(menu, "Tank/Witch contained; common/SI ignored");
        case 31:
        {
            Format(status, sizeof(status), "Silence: %.1f/8s | Node %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Advance Passage Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
            menu.AddItem("sp_reset", "Reset Silence Timer");
        }
        case 32:
        {
            Format(status, sizeof(status), "Storm move in %.0fs | Nodes %d", g_fSafezoneSpecialNextAction > now ? g_fSafezoneSpecialNextAction - now : 0.0, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_random_node", "Relocate Randomly Now", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 33:
        {
            Format(status, sizeof(status), "Checkpoint %.1f/10s | %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Advance Checkpoint", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 34:
        {
            Format(status, sizeof(status), "Powered node %d/%d", g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_transfer", "Transfer To Most Populated Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 35:
        {
            Format(status, sizeof(status), "Level %d/3 | Charge %.0f%% | Branch %d", g_iSafezoneSpecialUpgradeLevel, g_fSafezoneSpecialPower, g_iSafezoneSpecialUpgradeBranch);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_branch_heal", "Branch: Recovery");
            menu.AddItem("sp_branch_barrier", "Branch: Barrier");
            menu.AddItem("sp_branch_offense", "Branch: Offensive");
        }
        case 36:
            SafezoneSpecialAddStatus(menu, "Auto-targets lowest health ratio");
        case 37:
        {
            Format(status, sizeof(status), "Countering SI class: %d", g_iSafezoneSpecialCounterClass);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recalc", "Rescan Infected Classes");
        }
        case 38:
        {
            Format(status, sizeof(status), "Reserve: %.0f / %.0f", g_fSafezoneSpecialReserve, g_fSafezoneSpecialBaseIntegrity);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_refill_reserve", "Fill Reserve Bank");
        }
        case 39:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialSecondarySet ? "Point A + Point B active" : "Point B not set");
            menu.AddItem("sp_set_secondary", "Set Point B Here");
        }
        case 40:
        {
            int carrier = GetClientOfUserId(g_iSafezoneFollowUserId);
            if (carrier > 0 && IsClientInGame(carrier))
                Format(status, sizeof(status), "Beacon carrier: %N", carrier);
            else
                strcopy(status, sizeof(status), "Beacon: DROPPED");
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_claim", "Claim Beacon");
            menu.AddItem("sp_drop", "Drop Beacon");
        }
        case 41:
        {
            Format(status, sizeof(status), "Fallback: %s | Used: %s", g_bSafezoneSpecialFallbackSet ? "SET" : "EMPTY", g_bSafezoneSpecialFallbackUsed ? "YES" : "NO");
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_set_fallback", "Set Fallback Here");
            menu.AddItem("sp_reset_fallback", "Re-arm Fallback");
        }
        case 42:
        {
            Format(status, sizeof(status), "Finale stage: %d/3", g_iSafezoneSpecialFinaleStage);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_finale_stage", "Test / Advance Finale Stage");
        }
        case 43:
            SafezoneSpecialAddStatus(menu, "Patrol annulus: 72%-145% radius");
        case 44:
        {
            Format(status, sizeof(status), "Procession: %.1f/8s | Node %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Advance Procession", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 45:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialSecondarySet ? "Corridor start + end active" : "Corridor end not set");
            menu.AddItem("sp_set_secondary", "Set Corridor End Here");
        }
        case 46:
        {
            Format(status, sizeof(status), "Rest shield: %s | Peak %d", g_bSafezoneSpecialProtection ? "ON" : "WAITING", g_iSafezoneSpecialThreatPeak);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_horde_break", "Activate 15s Rest Shield");
        }
        case 47:
        {
            Format(status, sizeof(status), "Gate: %s | %.0fs", g_iSafezoneSpecialPhase == 0 ? "CLOSED" : "OPEN", remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_gate", "Toggle Wave Gate");
        }
        case 48:
        {
            Format(status, sizeof(status), "Population %d | Radius %.0f", g_iSafezoneSpecialLastPopulation, g_fSafezoneRadius);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recalc", "Recalculate Population");
        }
        case 49:
            SafezoneSpecialAddStatus(menu, "Warn + sprint support beyond 140% radius");
        case 50:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialRecallSet ? "Recall point: SET" : "Recall point: EMPTY");
            menu.AddItem("sp_save_recall", "Save Recall Point Here");
            menu.AddItem("sp_recall", "Recall Sanctuary", g_bSafezoneSpecialRecallSet ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 51:
        {
            Format(status, sizeof(status), "Expedition: %.1f/8s | Node %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_random_unvisited", "Next Unvisited Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 52:
        {
            Format(status, sizeof(status), "Map-aware profile ID: %d", g_iSafezoneSpecialPhase);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_map_scan", "Rescan Map Profile");
        }
        case 53:
        {
            Format(status, sizeof(status), "Obelisk charge: %.0f%%", g_fSafezoneSpecialPower);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_obelisk", "Discharge Obelisk", g_fSafezoneSpecialPower >= 100.0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 54:
            SafezoneSpecialAddStatus(menu, "PHANTOM | NOTARGET | Damage Shield");
        case 55:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialSecondarySet ? "Rift A + Rift B READY" : "Rift B not set");
            menu.AddItem("sp_set_secondary", "Set Rift B Here");
        }
    }
}

bool SafezoneSpecialGetAdminPosition(int client, float position[3])
{
    if (!SafezoneSpecialValidSurvivor(client))
    {
        if (client > 0 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{green}[Special Safezone]{default} Kau mesti hidup sebagai Survivor untuk tindakan ini.");
        return false;
    }
    GetClientAbsOrigin(client, position);
    position[2] += 5.0;
    return true;
}

void SafezoneSpecialHandlePresetControl(int client, const char[] info)
{
    float now = GetGameTime();
    float position[3];

    if (StrEqual(info, "sp_phase"))
    {
        g_iSafezoneSpecialPhase = g_iSafezoneSpecialPhase == 0 ? 1 : 0;
        SafezoneSpecialSetProtection(g_iSafezoneSpecialPhase == 0, "Siege Fortress");
        g_fSafezoneSpecialPhaseEnd = now + (g_bSafezoneSpecialProtection ? 20.0 : 10.0);
    }
    else if (StrEqual(info, "sp_reset"))
    {
        g_fSafezoneSpecialProgress = 0.0;
        g_fSafezoneSpecialLastShot = now;
    }
    else if (StrEqual(info, "sp_claim"))
    {
        if (SafezoneSpecialValidSurvivor(client))
        {
            g_iSafezoneSpecialCarrierUserId = GetClientUserId(client);
            g_iSafezoneFollowUserId = g_iSafezoneSpecialCarrierUserId;
            CPrintToChat(client, "{green}[Special Safezone]{default} Kau sekarang membawa beacon.");
        }
    }
    else if (StrEqual(info, "sp_drop"))
    {
        g_iSafezoneSpecialCarrierUserId = 0;
        g_iSafezoneFollowUserId = 0;
    }
    else if (StrEqual(info, "sp_purge"))
    {
        SafezoneSpecialPurgeContained();
        g_fSafezoneSpecialProgress = 0.0;
    }
    else if (StrEqual(info, "sp_next"))
    {
        SafezoneSpecialMoveSequential(true);
        g_fSafezoneSpecialProgress = 0.0;
    }
    else if (StrEqual(info, "sp_reload_nodes"))
    {
        SafezoneSpecialLoadNodes();
        CPrintToChat(client, "{green}[Special Safezone]{default} %d node dimuat dari Saved Marks.", g_iSafezoneSpecialNodeCount);
    }
    else if (StrEqual(info, "sp_recharge"))
    {
        g_iSafezoneSpecialCharges = g_iSafezonePreset == 23 ? SAFEZONE_SPECIAL_RESCUE_CHARGES : SAFEZONE_SPECIAL_MINE_CHARGES;
    }
    else if (StrEqual(info, "sp_forge"))
    {
        if (g_fSafezoneSpecialPower >= 100.0)
        {
            g_fSafezoneSpecialPower = 0.0;
            SafezoneSpecialGiveSupply();
            if (g_bSafezoneChat)
                CPrintToChatAll("{green}[Supply Forge]{default} Ammo kumpulan dan satu item bantuan sudah dihasilkan.");
        }
    }
    else if (StrEqual(info, "sp_layer"))
    {
        g_iSafezoneSpecialPhase = g_iSafezoneSpecialPhase == 0 ? 1 : 0;
        SafezoneSpecialApplyLayer25(true);
        g_fSafezoneSpecialPhaseEnd = now + 10.0;
    }
    else if (StrEqual(info, "sp_ritual"))
    {
        SafezoneSpecialRunPurificationPhase();
        g_fSafezoneSpecialPhaseEnd = now + 8.0;
    }
    else if (StrEqual(info, "sp_recalc"))
    {
        if (g_iSafezonePreset == 27)
            SafezoneSpecialUpdateCasualtyScaling();
        else if (g_iSafezonePreset == 37)
            SafezoneSpecialUpdateClassCounter();
        else if (g_iSafezonePreset == 48)
            SafezoneSpecialUpdatePopulation();
    }
    else if (StrEqual(info, "sp_refill_pool"))
        g_fSafezoneSpecialSharedPool = 300.0;
    else if (StrEqual(info, "sp_random_node"))
    {
        SafezoneSpecialMoveRandom(false, true);
        g_iSafezoneSpecialPhase = 0;
        g_fSafezoneSpecialNextAction = now + 25.0;
    }
    else if (StrEqual(info, "sp_transfer"))
        SafezoneSpecialTransferGridPower();
    else if (StrEqual(info, "sp_branch_heal") || StrEqual(info, "sp_branch_barrier") || StrEqual(info, "sp_branch_offense"))
    {
        g_iSafezoneSpecialUpgradeBranch = StrEqual(info, "sp_branch_heal") ? 1 : (StrEqual(info, "sp_branch_barrier") ? 2 : 3);
        SafezoneSpecialApplyUpgrade(true);
    }
    else if (StrEqual(info, "sp_refill_reserve"))
        g_fSafezoneSpecialReserve = g_fSafezoneSpecialBaseIntegrity;
    else if (StrEqual(info, "sp_set_secondary"))
    {
        if (SafezoneSpecialGetAdminPosition(client, position))
        {
            SafezoneCopyPosition(position, g_vSafezoneSpecialSecondary);
            g_bSafezoneSpecialSecondarySet = true;
            CPrintToChat(client, "{green}[Special Safezone]{default} Titik kedua disimpan | X %.0f Y %.0f Z %.0f.", position[0], position[1], position[2]);
        }
    }
    else if (StrEqual(info, "sp_set_fallback"))
    {
        if (SafezoneSpecialGetAdminPosition(client, position))
        {
            SafezoneCopyPosition(position, g_vSafezoneSpecialFallback);
            g_bSafezoneSpecialFallbackSet = true;
            g_bSafezoneSpecialFallbackUsed = false;
        }
    }
    else if (StrEqual(info, "sp_reset_fallback"))
        g_bSafezoneSpecialFallbackUsed = false;
    else if (StrEqual(info, "sp_finale_stage"))
    {
        g_iSafezoneSpecialFinaleStage = (g_iSafezoneSpecialFinaleStage + 1) % 4;
        SafezoneSpecialApplyFinaleStage(true);
    }
    else if (StrEqual(info, "sp_horde_break"))
    {
        SafezoneSpecialSetProtection(true, "Horde Break");
        g_fSafezoneSpecialPhaseEnd = now + 15.0;
    }
    else if (StrEqual(info, "sp_gate"))
    {
        g_iSafezoneSpecialPhase = g_iSafezoneSpecialPhase == 0 ? 1 : 0;
        SafezoneSpecialApplyWaveGate(true);
        g_fSafezoneSpecialPhaseEnd = now + 12.0;
    }
    else if (StrEqual(info, "sp_save_recall"))
    {
        if (SafezoneSpecialGetAdminPosition(client, position))
        {
            SafezoneCopyPosition(position, g_vSafezoneSpecialRecall);
            g_bSafezoneSpecialRecallSet = true;
        }
    }
    else if (StrEqual(info, "sp_recall"))
    {
        if (g_bSafezoneSpecialRecallSet)
        {
            SafezoneCopyPosition(g_vSafezoneSpecialRecall, g_vSafeZoneCenter);
            g_bSafezoneHasStoredCenter = true;
            SafezoneActivationPulse();
        }
    }
    else if (StrEqual(info, "sp_random_unvisited"))
    {
        g_bSafezoneSpecialVisited[g_iSafezoneSpecialNode] = true;
        SafezoneSpecialMoveRandom(true, true);
        g_fSafezoneSpecialProgress = 0.0;
    }
    else if (StrEqual(info, "sp_map_scan"))
        SafezoneSpecialApplyMapProfile(true);
    else if (StrEqual(info, "sp_obelisk"))
        SafezoneSpecialObeliskDischarge(true);
}


enum KirinHordeEventMode
{
    KirinHorde_None = 0,
    KirinHorde_PanicLoop,
    KirinHorde_SIMix,
    KirinHorde_BossRush,
    KirinHorde_WitchParty,
    KirinHorde_AirRaid,
    KirinHorde_L4D1Classic,
    KirinHorde_Bodyguard,
    KirinHorde_Chaos
};

KirinHordeEventMode g_eKirinHordeMode = KirinHorde_None;
Handle g_hKirinHordeTimer = null;
int g_iKirinHordeOwnerUserId = 0;

bool g_bShowRadar[MAXPLAYERS+1] = {false, ...};
bool g_bSurvivorFrozen[MAXPLAYERS + 1] = {false, ...};
bool g_bShowStats[MAXPLAYERS+1] = {false, ...};
bool g_bThirdPerson[MAXPLAYERS+1] = {false, ...};
// Survivor BOT flashlight state is owned by patched Flashlight.sp through
// l4d_flashlight_bots. Kirin Menu only toggles that master cvar; it no longer
// schedules per-spawn command storms or owns a duplicate state variable.

// v202.1.10 - Display / World Scanner rework.
// These are per-client display preferences only; no gameplay CVar is changed.
enum KirinScannerRangeMode
{
    KirinScannerRange_Near = 0,
    KirinScannerRange_Medium,
    KirinScannerRange_Wide,
    KirinScannerRange_Unlimited
};

KirinScannerRangeMode g_eKirinScannerRange[MAXPLAYERS + 1];
bool g_bKirinScannerSI[MAXPLAYERS + 1];
bool g_bKirinScannerItems[MAXPLAYERS + 1];
bool g_bKirinScannerSaferoom[MAXPLAYERS + 1];
bool g_bKirinScannerRadio[MAXPLAYERS + 1];
bool g_bKirinScannerGenerator[MAXPLAYERS + 1];

bool g_bKirinDamageMine[MAXPLAYERS + 1];
bool g_bKirinDamageBots[MAXPLAYERS + 1];
bool g_bKirinDamageTeam[MAXPLAYERS + 1];
bool g_bKirinDamageEnemy[MAXPLAYERS + 1];
bool g_bKirinDamageExact[MAXPLAYERS + 1];

bool g_bBhopEnabled[MAXPLAYERS+1] = {false, ...};
bool g_bDJumpEnabled[MAXPLAYERS+1] = {false, ...};
bool g_bClimbEnabled[MAXPLAYERS+1] = {false, ...};
bool g_bAirJumpEnabled[MAXPLAYERS + 1] = {false, ...};
float g_fMovementSpeedScale[MAXPLAYERS + 1] = {1.0, ...};
float g_fMovementGravity[MAXPLAYERS + 1] = {1.0, ...};
float g_fWallPhaseDistance[MAXPLAYERS + 1] = {192.0, ...};

// Guard Cat original VScript default: GC_DMG_FACTOR <- 0.5
float g_fGuardCatDamageFactor = 0.50;


