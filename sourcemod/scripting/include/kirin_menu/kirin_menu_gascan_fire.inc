#if defined _kirin_menu_gascan_fire_included
    #endinput
#endif
#define _kirin_menu_gascan_fire_included

// ============================================================================
// EVENT SETTINGS: CUSTOM GASCan FIRE
// Colored gascan-style fire volume. Damage is handled by SourceMod so Team 2
// and Team 3 can be targeted consistently; env_fire is visual-only.
// ============================================================================
#define KIRIN_GAS_FIRE_MAX_ACTIVE 16
#define KIRIN_GAS_FIRE_VISUALS 8
#define KIRIN_GAS_FIRE_TARGET_BOTH 0
#define KIRIN_GAS_FIRE_TARGET_TEAM2 2
#define KIRIN_GAS_FIRE_TARGET_TEAM3 3

float g_vGasFireSavedPos[3];
bool  g_bGasFireHasSavedPos = false;
bool  g_bGasFireAutoSpawnOnSet = true;
int   g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH;
int   g_iGasFirePreset = 0;
float g_fGasFireRadius = 150.0;
float g_fGasFireHeight = 100.0;
float g_fGasFireDuration = 15.0;
float g_fGasFireDamage = 5.0;

bool  g_bGasFireActive[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_vGasFireCenter[KIRIN_GAS_FIRE_MAX_ACTIVE][3];
float g_fGasFireSlotRadius[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotHeight[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotDamage[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotExpireAt[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotCreatedAt[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireNextDamage[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireNextVisual[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireNextSpecial[KIRIN_GAS_FIRE_MAX_ACTIVE];
int   g_iGasFireSlotPreset[KIRIN_GAS_FIRE_MAX_ACTIVE];
int   g_iGasFireSlotTargetMode[KIRIN_GAS_FIRE_MAX_ACTIVE];
int   g_iGasFireVisualRef[KIRIN_GAS_FIRE_MAX_ACTIVE][KIRIN_GAS_FIRE_VISUALS];
float g_fGasFireExposure[KIRIN_GAS_FIRE_MAX_ACTIVE][MAXPLAYERS + 1];
int   g_iGasFireLastSlot[MAXPLAYERS + 1];

// ============================================================================
// EVENT SETTINGS -> GASCAN FIRE
// ============================================================================

void GascanFire_GetPreset(
    int preset,
    char[] name,
    int nameLen,
    int color[4],
    float &damage,
    float &radius,
    float &height,
    float &duration
)
{
    color[3] = 255;

    switch (preset)
    {
        case 0:
        {
            strcopy(name, nameLen, "Orange - Gascan");
            color[0] = 255; color[1] = 110; color[2] = 20;
            damage = 5.0; radius = 150.0; height = 100.0; duration = 15.0;
        }
        case 1:
        {
            strcopy(name, nameLen, "Red - Inferno");
            color[0] = 255; color[1] = 35; color[2] = 25;
            damage = 8.0; radius = 170.0; height = 120.0; duration = 14.0;
        }
        case 2:
        {
            strcopy(name, nameLen, "Blue - Frostfire");
            color[0] = 70; color[1] = 135; color[2] = 255;
            damage = 4.0; radius = 160.0; height = 110.0; duration = 18.0;
        }
        case 3:
        {
            strcopy(name, nameLen, "Green - Toxic Flame");
            color[0] = 45; color[1] = 255; color[2] = 80;
            damage = 4.0; radius = 180.0; height = 120.0; duration = 20.0;
        }
        case 4:
        {
            strcopy(name, nameLen, "Purple - Void Fire");
            color[0] = 165; color[1] = 65; color[2] = 255;
            damage = 6.0; radius = 150.0; height = 150.0; duration = 16.0;
        }
        case 5:
        {
            strcopy(name, nameLen, "White - Holy Fire");
            color[0] = 245; color[1] = 245; color[2] = 255;
            damage = 5.0; radius = 190.0; height = 140.0; duration = 12.0;
        }
        case 6:
        {
            strcopy(name, nameLen, "Black - Abyss Fire");
            color[0] = 45; color[1] = 35; color[2] = 60;
            damage = 7.0; radius = 135.0; height = 160.0; duration = 18.0;
        }
        case 7:
        {
            strcopy(name, nameLen, "Yellow - Shock Fire");
            color[0] = 255; color[1] = 225; color[2] = 35;
            damage = 5.0; radius = 165.0; height = 120.0; duration = 15.0;
        }
        case 8:
        {
            strcopy(name, nameLen, "Cyan - Plasma Fire");
            color[0] = 40; color[1] = 245; color[2] = 255;
            damage = 6.0; radius = 200.0; height = 130.0; duration = 10.0;
        }
        case 9:
        {
            strcopy(name, nameLen, "Pink - Chaos Fire");
            color[0] = 255; color[1] = 65; color[2] = 185;
            damage = 6.0; radius = 170.0; height = 130.0; duration = 17.0;
        }
        case 10:
        {
            strcopy(name, nameLen, "Lime - Acid Fire");
            color[0] = 155; color[1] = 255; color[2] = 35;
            damage = 4.0; radius = 155.0; height = 100.0; duration = 22.0;
        }
        case 11:
        {
            strcopy(name, nameLen, "Gold - Solar Fire");
            color[0] = 255; color[1] = 185; color[2] = 25;
            damage = 9.0; radius = 120.0; height = 180.0; duration = 10.0;
        }
        case 12:
        {
            strcopy(name, nameLen, "Silver - Storm Fire");
            color[0] = 190; color[1] = 215; color[2] = 235;
            damage = 5.0; radius = 185.0; height = 170.0; duration = 13.0;
        }
        case 13:
        {
            strcopy(name, nameLen, "Crimson - Blood Fire");
            color[0] = 185; color[1] = 15; color[2] = 45;
            damage = 6.0; radius = 145.0; height = 120.0; duration = 20.0;
        }
        default:
        {
            strcopy(name, nameLen, "Rainbow - Prismatic Fire");
            color[0] = 255; color[1] = 90; color[2] = 255;
            damage = 5.0; radius = 210.0; height = 150.0; duration = 18.0;
        }
    }
}

void GascanFire_ApplyPresetDefaults(int preset)
{
    char name[48];
    int color[4];
    float damage, radius, height, duration;
    GascanFire_GetPreset(preset, name, sizeof(name), color, damage, radius, height, duration);

    g_iGasFirePreset = preset;
    g_fGasFireDamage = damage;
    g_fGasFireRadius = radius;
    g_fGasFireHeight = height;
    g_fGasFireDuration = duration;
}

void GascanFire_GetTargetName(int mode, char[] output, int maxlen)
{
    if (mode == KIRIN_GAS_FIRE_TARGET_TEAM2)
        strcopy(output, maxlen, "Team 2");
    else if (mode == KIRIN_GAS_FIRE_TARGET_TEAM3)
        strcopy(output, maxlen, "Team 3");
    else
        strcopy(output, maxlen, "Both");
}

void GascanFire_ResetRuntime(bool killVisuals)
{
    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (killVisuals && g_bGasFireActive[slot])
        {
            for (int v = 0; v < KIRIN_GAS_FIRE_VISUALS; v++)
            {
                int entity = EntRefToEntIndex(g_iGasFireVisualRef[slot][v]);
                if (entity > MaxClients && IsValidEntity(entity))
                    AcceptEntityInput(entity, "Kill");
            }
        }

        g_bGasFireActive[slot] = false;
        g_fGasFireSlotExpireAt[slot] = 0.0;
        g_fGasFireNextDamage[slot] = 0.0;
        g_fGasFireNextVisual[slot] = 0.0;
        g_fGasFireNextSpecial[slot] = 0.0;

        for (int v = 0; v < KIRIN_GAS_FIRE_VISUALS; v++)
            g_iGasFireVisualRef[slot][v] = INVALID_ENT_REFERENCE;

        for (int client = 1; client <= MaxClients; client++)
            g_fGasFireExposure[slot][client] = 0.0;
    }

    for (int client = 1; client <= MaxClients; client++)
        g_iGasFireLastSlot[client] = -1;
}

void GascanFire_RemoveSlot(int slot)
{
    if (slot < 0 || slot >= KIRIN_GAS_FIRE_MAX_ACTIVE || !g_bGasFireActive[slot])
        return;

    for (int v = 0; v < KIRIN_GAS_FIRE_VISUALS; v++)
    {
        int entity = EntRefToEntIndex(g_iGasFireVisualRef[slot][v]);
        if (entity > MaxClients && IsValidEntity(entity))
            AcceptEntityInput(entity, "Kill");
        g_iGasFireVisualRef[slot][v] = INVALID_ENT_REFERENCE;
    }

    g_bGasFireActive[slot] = false;
    for (int client = 1; client <= MaxClients; client++)
    {
        g_fGasFireExposure[slot][client] = 0.0;
        if (g_iGasFireLastSlot[client] == slot)
            g_iGasFireLastSlot[client] = -1;
    }
}

int GascanFire_FindSlot()
{
    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (!g_bGasFireActive[slot])
            return slot;
    }

    int oldest = 0;
    for (int slot = 1; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (g_fGasFireSlotCreatedAt[slot] < g_fGasFireSlotCreatedAt[oldest])
            oldest = slot;
    }

    GascanFire_RemoveSlot(oldest);
    return oldest;
}

void GascanFire_GetPrismaticColor(int phase, int color[4])
{
    color[3] = 255;
    switch (phase % 6)
    {
        case 0: { color[0] = 255; color[1] = 50;  color[2] = 50;  }
        case 1: { color[0] = 255; color[1] = 220; color[2] = 45;  }
        case 2: { color[0] = 55;  color[1] = 255; color[2] = 80;  }
        case 3: { color[0] = 45;  color[1] = 210; color[2] = 255; }
        case 4: { color[0] = 80;  color[1] = 90;  color[2] = 255; }
        default:{ color[0] = 220; color[1] = 70;  color[2] = 255; }
    }
}

void GascanFire_GetSlotColor(int slot, int color[4])
{
    if (g_iGasFireSlotPreset[slot] == 14)
    {
        int phase = RoundToFloor((GetGameTime() - g_fGasFireSlotCreatedAt[slot]) / 2.0);
        GascanFire_GetPrismaticColor(phase, color);
        return;
    }

    char name[48];
    float damage, radius, height, duration;
    GascanFire_GetPreset(g_iGasFireSlotPreset[slot], name, sizeof(name), color, damage, radius, height, duration);
}

int GascanFire_CreateEnvFire(const float position[3], float height, const int color[4])
{
    int entity = CreateEntityByName("env_fire");
    if (entity == -1)
        return INVALID_ENT_REFERENCE;

    int fireSize = RoundToNearest(height * 0.55);
    if (fireSize < 48) fireSize = 48;
    if (fireSize > 220) fireSize = 220;

    char sizeText[16];
    IntToString(fireSize, sizeText, sizeof(sizeText));

    DispatchKeyValue(entity, "firesize", sizeText);
    DispatchKeyValue(entity, "fireattack", "4");
    DispatchKeyValue(entity, "firetype", "Natural");
    DispatchKeyValue(entity, "health", "9999");
    DispatchKeyValue(entity, "damagescale", "0.0");
    DispatchSpawn(entity);
    TeleportEntity(entity, position, NULL_VECTOR, NULL_VECTOR);
    SetEntityRenderColor(entity, color[0], color[1], color[2], 255);
    AcceptEntityInput(entity, "StartFire");

    return EntIndexToEntRef(entity);
}

int GascanFire_CreateLight(const float position[3], float radius, const int color[4])
{
    int entity = CreateEntityByName("light_dynamic");
    if (entity == -1)
        return INVALID_ENT_REFERENCE;

    char lightColor[48], distance[16];
    Format(lightColor, sizeof(lightColor), "%d %d %d 255", color[0], color[1], color[2]);
    IntToString(RoundToNearest(radius * 1.35), distance, sizeof(distance));

    DispatchKeyValue(entity, "_light", lightColor);
    DispatchKeyValue(entity, "brightness", "2");
    DispatchKeyValue(entity, "distance", distance);
    DispatchKeyValue(entity, "style", "0");
    DispatchSpawn(entity);
    TeleportEntity(entity, position, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(entity, "TurnOn");

    return EntIndexToEntRef(entity);
}

void GascanFire_CreateVisuals(int slot)
{
    int color[4];
    GascanFire_GetSlotColor(slot, color);

    float position[3];
    position[2] = g_vGasFireCenter[slot][2] + 2.0;

    float spread = g_fGasFireSlotRadius[slot] * 0.55;
    if (spread > 220.0)
        spread = 220.0;

    for (int i = 0; i < 7; i++)
    {
        position[0] = g_vGasFireCenter[slot][0];
        position[1] = g_vGasFireCenter[slot][1];

        if (i > 0)
        {
            float angle = float((i - 1) * 60) * (PI / 180.0);
            position[0] += Cosine(angle) * spread;
            position[1] += Sine(angle) * spread;
        }

        g_iGasFireVisualRef[slot][i] = GascanFire_CreateEnvFire(position, g_fGasFireSlotHeight[slot], color);
    }

    float lightPos[3];
    lightPos[0] = g_vGasFireCenter[slot][0];
    lightPos[1] = g_vGasFireCenter[slot][1];
    lightPos[2] = g_vGasFireCenter[slot][2] + 36.0;
    g_iGasFireVisualRef[slot][7] = GascanFire_CreateLight(lightPos, g_fGasFireSlotRadius[slot], color);
}

void GascanFire_UpdateRenderColor(int slot, const int color[4])
{
    for (int i = 0; i < 7; i++)
    {
        int entity = EntRefToEntIndex(g_iGasFireVisualRef[slot][i]);
        if (entity > MaxClients && IsValidEntity(entity))
            SetEntityRenderColor(entity, color[0], color[1], color[2], 255);
    }
}

void GascanFire_SendRing(int slot)
{
    if (g_iBeamSprite <= 0)
        return;

    int color[4];
    GascanFire_GetSlotColor(slot, color);
    GascanFire_UpdateRenderColor(slot, color);

    float center[3];
    center[0] = g_vGasFireCenter[slot][0];
    center[1] = g_vGasFireCenter[slot][1];
    center[2] = g_vGasFireCenter[slot][2] + 4.0;

    float radius = g_fGasFireSlotRadius[slot];
    float startRadius = radius - 2.0;
    if (startRadius < 1.0)
        startRadius = 1.0;

    TE_SetupBeamRingPoint(center, startRadius, radius, g_iBeamSprite, 0, 0, 0, 1.05, 3.0, 0.0, color, 0, 0);
    TE_SendToAll();
}

bool GascanFire_ClientMatchesTarget(int client, int mode)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return false;

    int team = GetClientTeam(client);

    // Team 3 ghost mode is not physically spawned yet; never burn ghosts.
    if (team == 3 && HasEntProp(client, Prop_Send, "m_isGhost") && GetEntProp(client, Prop_Send, "m_isGhost") != 0)
        return false;

    if (mode == KIRIN_GAS_FIRE_TARGET_TEAM2)
        return team == 2;
    if (mode == KIRIN_GAS_FIRE_TARGET_TEAM3)
        return team == 3;
    return team == 2 || team == 3;
}

bool GascanFire_ClientInside(int slot, int client, float &horizontalDistance)
{
    float position[3];
    GetClientAbsOrigin(client, position);

    if (FloatAbs(position[2] - g_vGasFireCenter[slot][2]) > g_fGasFireSlotHeight[slot])
        return false;

    float x = position[0] - g_vGasFireCenter[slot][0];
    float y = position[1] - g_vGasFireCenter[slot][1];
    horizontalDistance = SquareRoot((x * x) + (y * y));
    return horizontalDistance <= g_fGasFireSlotRadius[slot];
}

void GascanFire_AddVelocity(int client, int slot, float power, float lift, bool inward)
{
    float position[3], direction[3], velocity[3];
    GetClientAbsOrigin(client, position);

    if (inward)
    {
        direction[0] = g_vGasFireCenter[slot][0] - position[0];
        direction[1] = g_vGasFireCenter[slot][1] - position[1];
    }
    else
    {
        direction[0] = position[0] - g_vGasFireCenter[slot][0];
        direction[1] = position[1] - g_vGasFireCenter[slot][1];
    }
    direction[2] = 0.0;

    if (GetVectorLength(direction) < 1.0)
    {
        direction[0] = 1.0;
        direction[1] = 0.0;
    }
    NormalizeVector(direction, direction);
    ScaleVector(direction, power);

    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
    velocity[0] += direction[0];
    velocity[1] += direction[1];
    velocity[2] += lift;
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
}

void GascanFire_DampenVelocity(int client, float scale)
{
    float velocity[3];
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
    velocity[0] *= scale;
    velocity[1] *= scale;
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
}

void GascanFire_ProcessDamageTick(int slot, float now)
{
    int preset = g_iGasFireSlotPreset[slot];
    bool specialPulse = now >= g_fGasFireNextSpecial[slot];

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!GascanFire_ClientMatchesTarget(client, g_iGasFireSlotTargetMode[slot]))
        {
            g_fGasFireExposure[slot][client] = 0.0;
            continue;
        }

        float distance;
        if (!GascanFire_ClientInside(slot, client, distance))
        {
            g_fGasFireExposure[slot][client] = 0.0;
            continue;
        }

        float damage = g_fGasFireSlotDamage[slot];
        int damageType = DMG_BURN;

        if (preset == 1 && distance <= g_fGasFireSlotRadius[slot] * 0.45)
            damage *= 1.5;
        else if (preset == 3 || preset == 10)
            damageType = DMG_ACID;
        else if (preset == 7)
            damageType = DMG_SHOCK;
        else if (preset == 8)
            damageType = DMG_ENERGYBEAM;
        else if (preset == 9)
            damage = GetRandomFloat(3.0, 9.0);
        else if (preset == 11 && distance <= g_fGasFireSlotRadius[slot] * 0.50)
            damage += 2.0;
        else if (preset == 13)
        {
            g_fGasFireExposure[slot][client] += 1.0;
            float bonus = g_fGasFireExposure[slot][client] * 0.75;
            if (bonus > 6.0) bonus = 6.0;
            damage += bonus;
        }

        SDKHooks_TakeDamage(client, 0, 0, damage, damageType);

        switch (preset)
        {
            case 2: GascanFire_DampenVelocity(client, 0.65);
            case 4: GascanFire_AddVelocity(client, slot, 120.0, 20.0, true);
            case 5: GascanFire_AddVelocity(client, slot, 150.0, 55.0, false);
            case 6: GascanFire_DampenVelocity(client, 0.82);
            case 7:
            {
                if (specialPulse)
                    L4D_StaggerPlayer(client, 0, g_vGasFireCenter[slot]);
            }
            case 9:
            {
                if (specialPulse)
                    GascanFire_AddVelocity(client, slot, 110.0, 30.0, GetRandomInt(0, 1) == 1);
            }
            case 12:
            {
                if (specialPulse)
                    GascanFire_AddVelocity(client, slot, 135.0, 90.0, false);
            }
            case 14:
            {
                if (specialPulse)
                {
                    int phase = RoundToFloor((now - g_fGasFireSlotCreatedAt[slot]) / 2.0) % 4;
                    if (phase == 0)
                        GascanFire_DampenVelocity(client, 0.70);
                    else if (phase == 1)
                        GascanFire_AddVelocity(client, slot, 110.0, 25.0, true);
                    else if (phase == 2)
                        GascanFire_AddVelocity(client, slot, 130.0, 60.0, false);
                    else
                        L4D_StaggerPlayer(client, 0, g_vGasFireCenter[slot]);
                }
            }
        }
    }

    if (specialPulse)
    {
        float interval = 3.0;
        if (preset == 9 || preset == 12 || preset == 14)
            interval = 2.0;
        g_fGasFireNextSpecial[slot] = now + interval;
    }
}

public Action Timer_GascanFireTick(Handle timer)
{
    float now = GetGameTime();

    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (!g_bGasFireActive[slot])
            continue;

        if (g_fGasFireSlotExpireAt[slot] > 0.0 && now >= g_fGasFireSlotExpireAt[slot])
        {
            GascanFire_RemoveSlot(slot);
            continue;
        }

        if (now >= g_fGasFireNextVisual[slot])
        {
            GascanFire_SendRing(slot);
            g_fGasFireNextVisual[slot] = now + 1.0;
        }

        if (now >= g_fGasFireNextDamage[slot])
        {
            GascanFire_ProcessDamageTick(slot, now);
            g_fGasFireNextDamage[slot] = now + 1.0;
        }
    }

    return Plugin_Continue;
}

int GascanFire_SpawnAt(int client, const float position[3])
{
    int slot = GascanFire_FindSlot();
    float now = GetGameTime();

    g_bGasFireActive[slot] = true;
    g_vGasFireCenter[slot][0] = position[0];
    g_vGasFireCenter[slot][1] = position[1];
    g_vGasFireCenter[slot][2] = position[2];
    g_fGasFireSlotRadius[slot] = g_fGasFireRadius;
    g_fGasFireSlotHeight[slot] = g_fGasFireHeight;
    g_fGasFireSlotDamage[slot] = g_fGasFireDamage;
    g_fGasFireSlotCreatedAt[slot] = now;
    g_fGasFireSlotExpireAt[slot] = g_fGasFireDuration > 0.0 ? now + g_fGasFireDuration : 0.0;
    g_fGasFireNextDamage[slot] = now;
    g_fGasFireNextVisual[slot] = now;
    g_fGasFireNextSpecial[slot] = now;
    g_iGasFireSlotPreset[slot] = g_iGasFirePreset;
    g_iGasFireSlotTargetMode[slot] = g_iGasFireTargetMode;

    for (int target = 1; target <= MaxClients; target++)
        g_fGasFireExposure[slot][target] = 0.0;

    GascanFire_CreateVisuals(slot);
    GascanFire_SendRing(slot);

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        g_iGasFireLastSlot[client] = slot;

    return slot;
}

void GascanFire_SpawnAtAim(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    float position[3];
    GetCollisionPoint(client, position);
    position[2] += 2.0;
    GascanFire_SpawnAt(client, position);
}

void GascanFire_SetCoordinate(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    GetCollisionPoint(client, g_vGasFireSavedPos);
    g_vGasFireSavedPos[2] += 2.0;
    g_bGasFireHasSavedPos = true;
    EventEffectsData_SaveGascan();

    CPrintToChat(
        client,
        "{olive}[Gascan Fire]{default} Coordinate: {lightgreen}%.1f %.1f %.1f{default}.",
        g_vGasFireSavedPos[0], g_vGasFireSavedPos[1], g_vGasFireSavedPos[2]
    );

    if (g_bGasFireAutoSpawnOnSet)
    {
        GascanFire_SpawnAt(client, g_vGasFireSavedPos);
        CPrintToChat(client, "{olive}[Gascan Fire]{default} Auto Spawn: {lightgreen}ON{default} - fire terus dibuat pada coordinate baru.");
    }
}

void GascanFire_RemoveLast(int client)
{
    int slot = (client >= 1 && client <= MaxClients) ? g_iGasFireLastSlot[client] : -1;
    if (slot < 0 || slot >= KIRIN_GAS_FIRE_MAX_ACTIVE || !g_bGasFireActive[slot])
    {
        if (client >= 1 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{olive}[Gascan Fire]{default} Tiada last fire aktif.");
        return;
    }

    GascanFire_RemoveSlot(slot);
    g_iGasFireLastSlot[client] = -1;
}

void GascanFire_RemoveAll(int client)
{
    int count = 0;
    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (g_bGasFireActive[slot])
        {
            GascanFire_RemoveSlot(slot);
            count++;
        }
    }

    for (int i = 1; i <= MaxClients; i++)
        g_iGasFireLastSlot[i] = -1;

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        CPrintToChat(client, "{olive}[Gascan Fire]{default} Removed: {lightgreen}%d{default} fire.", count);
}

void GascanFire_ShowInfo(int client)
{
    char preset[48], target[24], durationText[24];
    int color[4];
    float defaultDamage, defaultRadius, defaultHeight, defaultDuration;
    GascanFire_GetPreset(g_iGasFirePreset, preset, sizeof(preset), color, defaultDamage, defaultRadius, defaultHeight, defaultDuration);
    GascanFire_GetTargetName(g_iGasFireTargetMode, target, sizeof(target));

    if (g_fGasFireDuration <= 0.0)
        strcopy(durationText, sizeof(durationText), "Unlimited");
    else
        Format(durationText, sizeof(durationText), "%.0fs", g_fGasFireDuration);

    CPrintToChat(client, "{olive}[Gascan Fire]{default} %s | Target: {lightgreen}%s", preset, target);
    CPrintToChat(client, "{olive}[Gascan Fire]{default} Damage %.0f | Radius %.0f | Height %.0f | Duration %s", g_fGasFireDamage, g_fGasFireRadius, g_fGasFireHeight, durationText);
    CPrintToChat(client, "{olive}[Gascan Fire]{default} Auto Spawn on Set: %s", g_bGasFireAutoSpawnOnSet ? "{lightgreen}ON" : "{red}OFF");

    if (g_bGasFireHasSavedPos)
        CPrintToChat(client, "{olive}[Gascan Fire]{default} XYZ: {blue}%.1f %.1f %.1f", g_vGasFireSavedPos[0], g_vGasFireSavedPos[1], g_vGasFireSavedPos[2]);
    else
        CPrintToChat(client, "{olive}[Gascan Fire]{default} XYZ: {red}belum diset");
}

void Menu_GascanFire(int client)
{
    char preset[48], target[24], label[128];
    int color[4];
    float defaultDamage, defaultRadius, defaultHeight, defaultDuration;
    GascanFire_GetPreset(g_iGasFirePreset, preset, sizeof(preset), color, defaultDamage, defaultRadius, defaultHeight, defaultDuration);
    GascanFire_GetTargetName(g_iGasFireTargetMode, target, sizeof(target));

    Menu menu = new Menu(Handler_GascanFire);
    menu.SetTitle(
        "== Gascan Fire ==\n%s | %s\nD%.0f R%.0f H%.0f T%.0fs",
        preset,
        target,
        g_fGasFireDamage,
        g_fGasFireRadius,
        g_fGasFireHeight,
        g_fGasFireDuration
    );

    menu.AddItem("spawn_aim", "Spawn at Aim");
    Format(label, sizeof(label), "Set Coordinate [Auto Spawn %s]", g_bGasFireAutoSpawnOnSet ? "ON" : "OFF");
    menu.AddItem("set_coord", label);
    menu.AddItem("spawn_saved", "Spawn Saved Coordinate", g_bGasFireHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("color", "Fire Color / Type");
    menu.AddItem("geometry", "Radius / Height / Duration");
    menu.AddItem("config", "Config / Target Teams");
    menu.AddItem("info", "Info / Coordinate");
    menu.AddItem("remove_last", "Remove Last Fire");
    menu.AddItem("remove_all", "Remove All Fire");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFire(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "spawn_aim")) GascanFire_SpawnAtAim(client);
        else if (StrEqual(info, "set_coord")) GascanFire_SetCoordinate(client);
        else if (StrEqual(info, "spawn_saved") && g_bGasFireHasSavedPos) GascanFire_SpawnAt(client, g_vGasFireSavedPos);
        else if (StrEqual(info, "color")) { Menu_GascanFireColors(client); return 0; }
        else if (StrEqual(info, "geometry")) { Menu_GascanFireGeometry(client); return 0; }
        else if (StrEqual(info, "config")) { Menu_GascanFireConfig(client); return 0; }
        else if (StrEqual(info, "info")) GascanFire_ShowInfo(client);
        else if (StrEqual(info, "remove_last")) GascanFire_RemoveLast(client);
        else if (StrEqual(info, "remove_all")) GascanFire_RemoveAll(client);

        Menu_GascanFire(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EventSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

void Menu_GascanFireColors(int client)
{
    Menu menu = new Menu(Handler_GascanFireColors);
    menu.SetTitle("== Gascan Fire: 15 Colors ==");

    for (int preset = 0; preset < 15; preset++)
    {
        char name[48], info[8], label[128];
        int color[4];
        float damage, radius, height, duration;
        GascanFire_GetPreset(preset, name, sizeof(name), color, damage, radius, height, duration);
        IntToString(preset, info, sizeof(info));
        Format(label, sizeof(label), "%s [D%.0f R%.0f H%.0f T%.0fs]%s", name, damage, radius, height, duration, preset == g_iGasFirePreset ? " *" : "");
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFireColors(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int preset = StringToInt(info);
        if (preset >= 0 && preset < 15)
        {
            GascanFire_ApplyPresetDefaults(preset);
            EventEffectsData_SaveGascan();
        }
        Menu_GascanFireColors(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_GascanFire(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_GascanFireGeometry(int client)
{
    Menu menu = new Menu(Handler_GascanFireGeometry);
    char label[96];
    menu.SetTitle("== Gascan Fire Geometry ==");
    Format(label, sizeof(label), "Radius: %.0f", g_fGasFireRadius); menu.AddItem("radius", label);
    Format(label, sizeof(label), "Height: %.0f", g_fGasFireHeight); menu.AddItem("height", label);
    if (g_fGasFireDuration <= 0.0) strcopy(label, sizeof(label), "Duration: Unlimited");
    else Format(label, sizeof(label), "Duration: %.0f sec", g_fGasFireDuration);
    menu.AddItem("duration", label);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFireGeometry(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "radius")) Menu_GascanFireRadius(client);
        else if (StrEqual(info, "height")) Menu_GascanFireHeight(client);
        else if (StrEqual(info, "duration")) Menu_GascanFireDuration(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_GascanFire(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_GascanFireRadius(int client)
{
    Menu menu = new Menu(Handler_GascanFireRadius);
    menu.SetTitle("== Gascan Fire Radius ==\nCurrent: %.0f", g_fGasFireRadius);
    menu.AddItem("92", "92 (Compact)");
    menu.AddItem("120", "120");
    menu.AddItem("150", "150");
    menu.AddItem("170", "170");
    menu.AddItem("200", "200");
    menu.AddItem("250", "250");
    menu.AddItem("350", "350");
    menu.AddItem("500", "500");
    menu.AddItem("750", "750");
    menu.AddItem("1000", "1000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFireRadius(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fGasFireRadius = StringToFloat(info);
        EventEffectsData_SaveGascan();
        Menu_GascanFireRadius(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_GascanFireGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_GascanFireHeight(int client)
{
    Menu menu = new Menu(Handler_GascanFireHeight);
    menu.SetTitle("== Gascan Fire Height ==\nCurrent: %.0f", g_fGasFireHeight);
    menu.AddItem("75", "75");
    menu.AddItem("100", "100");
    menu.AddItem("120", "120");
    menu.AddItem("150", "150");
    menu.AddItem("180", "180");
    menu.AddItem("250", "250");
    menu.AddItem("300", "300");
    menu.AddItem("500", "500");
    menu.AddItem("719", "719");
    menu.AddItem("1000", "1000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFireHeight(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fGasFireHeight = StringToFloat(info);
        EventEffectsData_SaveGascan();
        Menu_GascanFireHeight(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_GascanFireGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_GascanFireDuration(int client)
{
    Menu menu = new Menu(Handler_GascanFireDuration);
    menu.SetTitle("== Gascan Fire Duration ==\nCurrent: %.0f", g_fGasFireDuration);
    menu.AddItem("0", "Unlimited");
    menu.AddItem("5", "5 seconds");
    menu.AddItem("10", "10 seconds");
    menu.AddItem("12", "12 seconds");
    menu.AddItem("15", "15 seconds");
    menu.AddItem("18", "18 seconds");
    menu.AddItem("20", "20 seconds");
    menu.AddItem("30", "30 seconds");
    menu.AddItem("45", "45 seconds");
    menu.AddItem("60", "60 seconds");
    menu.AddItem("120", "2 minutes");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFireDuration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fGasFireDuration = StringToFloat(info);
        EventEffectsData_SaveGascan();
        Menu_GascanFireDuration(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_GascanFireGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_GascanFireConfig(int client)
{
    Menu menu = new Menu(Handler_GascanFireConfig);
    char label[96], target[24];
    GascanFire_GetTargetName(g_iGasFireTargetMode, target, sizeof(target));
    menu.SetTitle("== Gascan Fire Config ==");
    Format(label, sizeof(label), "Target Teams: %s", target); menu.AddItem("target", label);
    Format(label, sizeof(label), "Auto Spawn on Set: %s", g_bGasFireAutoSpawnOnSet ? "ON" : "OFF"); menu.AddItem("autospawn", label);
    menu.AddItem("reset", "Reset Current Color Defaults");
    menu.AddItem("clear_coord", "Clear Saved Coordinate", g_bGasFireHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFireConfig(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "target")) { Menu_GascanFireTargets(client); return 0; }
        else if (StrEqual(info, "autospawn")) g_bGasFireAutoSpawnOnSet = !g_bGasFireAutoSpawnOnSet;
        else if (StrEqual(info, "reset")) GascanFire_ApplyPresetDefaults(g_iGasFirePreset);
        else if (StrEqual(info, "clear_coord")) g_bGasFireHasSavedPos = false;
        EventEffectsData_SaveGascan();
        Menu_GascanFireConfig(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_GascanFire(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_GascanFireTargets(int client)
{
    Menu menu = new Menu(Handler_GascanFireTargets);
    menu.SetTitle("== Gascan Fire Target ==");
    menu.AddItem("0", "Both: Team 2 + Team 3");
    menu.AddItem("2", "Team 2 Only");
    menu.AddItem("3", "Team 3 Only");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GascanFireTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8]; menu.GetItem(item, info, sizeof(info));
        int mode = StringToInt(info);
        if (mode == 2 || mode == 3) g_iGasFireTargetMode = mode;
        else g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH;
        EventEffectsData_SaveGascan();
        Menu_GascanFireTargets(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_GascanFireConfig(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

