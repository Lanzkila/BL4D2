// Kirin Ghost Walk: continuous, player-controlled wall/fence phasing.
// Noclip supplies collision bypass only. This controller owns the grounded
// WASD step, gravity and jump; native camera-directed flight is suppressed.
#if defined _kirin_ghost_walk_included
    #endinput
#endif
#define _kirin_ghost_walk_included

bool g_bGhostWalkEnabled[MAXPLAYERS + 1];
bool g_bGhostWalkGrounded[MAXPLAYERS + 1];
bool g_bGhostWalkLastJump[MAXPLAYERS + 1];
bool g_bGhostWalkHasSafe[MAXPLAYERS + 1];
float g_fGhostWalkSafe[MAXPLAYERS + 1][3];
float g_fGhostWalkVelocity[MAXPLAYERS + 1][3];
int g_iGhostWalkLastCmd[MAXPLAYERS + 1];
ConVar g_cvGhostWalkGravity;

void GhostWalk_Init()
{
    g_cvGhostWalkGravity = FindConVar("sv_gravity");
    HookEvent("player_spawn", GhostWalk_EventReset, EventHookMode_Post);
    HookEvent("player_death", GhostWalk_EventReset, EventHookMode_Post);
    HookEvent("player_team", GhostWalk_EventReset, EventHookMode_Post);
    HookEvent("round_end", GhostWalk_EventRoundEnd, EventHookMode_PostNoCopy);
}

void GhostWalk_Clear(int client)
{
    g_bGhostWalkEnabled[client] = false;
    g_bGhostWalkGrounded[client] = false;
    g_bGhostWalkLastJump[client] = false;
    g_bGhostWalkHasSafe[client] = false;
    g_iGhostWalkLastCmd[client] = 0;
    for (int axis = 0; axis < 3; axis++)
    {
        g_fGhostWalkSafe[client][axis] = 0.0;
        g_fGhostWalkVelocity[client][axis] = 0.0;
    }
}

public bool GhostWalk_TraceFilter(int entity, int mask, any client)
{
    return entity != client && (entity < 1 || entity > MaxClients);
}

bool GhostWalk_HullFree(int client, const float position[3])
{
    float mins[3] = {-16.0, -16.0, 0.0};
    float maxs[3] = {16.0, 16.0, 72.0};
    if (HasEntProp(client, Prop_Send, "m_vecMins") && HasEntProp(client, Prop_Send, "m_vecMaxs"))
    {
        GetEntPropVector(client, Prop_Send, "m_vecMins", mins);
        GetEntPropVector(client, Prop_Send, "m_vecMaxs", maxs);
    }
    Handle trace = TR_TraceHullFilterEx(position, position, mins, maxs,
        MASK_PLAYERSOLID, GhostWalk_TraceFilter, client);
    bool clear = !TR_StartSolid(trace) && !TR_AllSolid(trace) && !TR_DidHit(trace);
    delete trace;
    return clear;
}

bool GhostWalk_BlockedState(int client)
{
    static const char states[][] = {"m_isIncapacitated", "m_isHangingFromLedge", "m_isGhost"};
    for (int i = 0; i < sizeof(states); i++)
        if (HasEntProp(client, Prop_Send, states[i]) && GetEntProp(client, Prop_Send, states[i]) != 0)
            return true;
    static const char pins[][] = {"m_tongueOwner", "m_pounceAttacker", "m_jockeyAttacker", "m_pummelAttacker", "m_carryAttacker"};
    for (int i = 0; i < sizeof(pins); i++)
        if (HasEntProp(client, Prop_Send, pins[i]) && GetEntPropEnt(client, Prop_Send, pins[i]) > 0)
            return true;
    return (GetEntityFlags(client) & FL_FROZEN) != 0;
}

// A user OFF never relocates the player. Walk out of the solid volume first.
// Forced shutdown (unload/round end/control handoff) can restore the last clear
// position so ordinary collision is not re-enabled inside a wall.
bool GhostWalk_Stop(int client, bool force = false, bool notify = false, bool evacuate = true)
{
    if (!g_bGhostWalkEnabled[client])
        return true;
    if (IsClientInGame(client))
    {
        float origin[3];
        GetClientAbsOrigin(client, origin);
        bool clear = !IsPlayerAlive(client) || GhostWalk_HullFree(client, origin);
        if (!force && !clear)
        {
            if (notify)
                CPrintToChat(client, "{olive}[KM]{default} Ghost Walk masih ON. Jalan keluar dari dinding dulu sebelum OFF.");
            return false;
        }
        if (force && evacuate && !clear && g_bGhostWalkHasSafe[client] &&
            GhostWalk_HullFree(client, g_fGhostWalkSafe[client]))
        {
            float zero[3];
            TeleportEntity(client, g_fGhostWalkSafe[client], NULL_VECTOR, zero);
        }
        // Do not undo an observer, freeze or other movement owner.
        if (GetEntityMoveType(client) == MOVETYPE_NOCLIP)
        {
            SetEntityMoveType(client, MOVETYPE_WALK);
            float zero[3];
            TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, zero);
        }
    }
    GhostWalk_Clear(client);
    if (notify && IsClientInGame(client))
        CPrintToChat(client, "{olive}[KM]{default} Ghost Walk: {red}OFF{default}.");
    return true;
}

bool GhostWalk_Start(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;
    if (!IsPlayerAlive(client) || GetClientTeam(client) < 2 || GhostWalk_BlockedState(client))
    {
        CPrintToChat(client, "{olive}[KM]{default} Ghost Walk memerlukan pemain hidup dan bebas bergerak.");
        return false;
    }
    if (GetEntityMoveType(client) != MOVETYPE_WALK)
    {
        CPrintToChat(client, "{olive}[KM]{default} Kembali ke pergerakan berjalan dahulu sebelum hidupkan Ghost Walk.");
        return false;
    }
    float origin[3];
    GetClientAbsOrigin(client, origin);
    if (!GhostWalk_HullFree(client, origin))
    {
        CPrintToChat(client, "{olive}[KM]{default} Aktifkan Ghost Walk dari ruang yang lapang dahulu.");
        return false;
    }
    GhostWalk_Clear(client);
    g_bGhostWalkEnabled[client] = true;
    g_bGhostWalkGrounded[client] = (GetEntityFlags(client) & FL_ONGROUND) != 0;
    g_bGhostWalkLastJump[client] = (GetClientButtons(client) & IN_JUMP) != 0;
    g_bGhostWalkHasSafe[client] = true;
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", g_fGhostWalkVelocity[client]);
    for (int axis = 0; axis < 3; axis++)
        g_fGhostWalkSafe[client][axis] = origin[axis];
    SetEntityMoveType(client, MOVETYPE_NOCLIP);
    CPrintToChat(client, "{olive}[KM]{default} Ghost Walk: {lightgreen}ON{default}. Jalan pakai WASD untuk tembus dinding/pagar.");
    return true;
}

// Camera yaw determines walking direction; pitch never changes height.
// Normalizing prevents diagonal WASD from increasing the selected walk speed.
void GhostWalk_Wish(int buttons, const float angles[3], float speed, float wish[3])
{
    float ahead, side;
    if (buttons & IN_FORWARD) ahead += 1.0;
    if (buttons & IN_BACK) ahead -= 1.0;
    if (buttons & IN_MOVERIGHT) side += 1.0;
    if (buttons & IN_MOVELEFT) side -= 1.0;
    float length = SquareRoot(ahead * ahead + side * side);
    wish[0] = wish[1] = wish[2] = 0.0;
    if (length <= 0.0)
        return;
    float yaw = DegToRad(angles[1]);
    wish[0] = (Cosine(yaw) * ahead + Sine(yaw) * side) * speed / length;
    wish[1] = (Sine(yaw) * ahead - Cosine(yaw) * side) * speed / length;
}

// -1 = inside solid: keep the current walking level through the wall volume.
//  0 = no nearby floor; 1 = a walkable floor within the trace range.
int GhostWalk_Floor(int client, const float position[3], float fallDistance, float &floorZ)
{
    float start[3], end[3];
    for (int axis = 0; axis < 3; axis++)
        start[axis] = end[axis] = position[axis];
    start[2] += 18.0;
    end[2] -= fallDistance + 2.0;
    Handle trace = TR_TraceRayFilterEx(start, end, MASK_PLAYERSOLID,
        RayType_EndPoint, GhostWalk_TraceFilter, client);
    int result;
    if (TR_StartSolid(trace) || TR_AllSolid(trace))
        result = -1;
    else if (TR_DidHit(trace))
    {
        float normal[3], hit[3];
        TR_GetPlaneNormal(trace, normal);
        if (normal[2] >= 0.7)
        {
            TR_GetEndPosition(hit, trace);
            floorZ = hit[2] + 0.1;
            result = 1;
        }
    }
    delete trace;
    return result;
}

void GhostWalk_Vertical(float currentZ, float dt, float gravity, int floorState,
    float floorZ, bool jump, bool &grounded, float &vertical, float &nextZ)
{
    nextZ = currentZ;
    // Solid wall interiors have no meaningful floor trace. Carry the walking
    // level through them rather than treating the wall as a hole or climbing it.
    if (floorState < 0)
    {
        vertical = 0.0;
        return;
    }
    bool stepFloor = floorState == 1 && FloatAbs(floorZ - currentZ) <= 18.1;
    if (grounded && stepFloor)
    {
        nextZ = floorZ;
        vertical = 0.0;
    }
    else if (grounded)
        grounded = false;

    if (jump && grounded)
    {
        vertical = 268.0;
        grounded = false;
    }
    if (grounded)
        return;

    nextZ += vertical * dt - 0.5 * gravity * dt * dt;
    vertical -= gravity * dt;
    if (vertical < -1000.0)
        vertical = -1000.0;
    if (floorState == 1 && vertical <= 0.0 && nextZ <= floorZ)
    {
        nextZ = floorZ;
        vertical = 0.0;
        grounded = true;
    }
}

bool GhostWalk_RunCmd(int client, int &buttons, float command[3], const float angles[3], int cmdnum)
{
    if (!g_bGhostWalkEnabled[client])
        return false;
    if (!IsPlayerAlive(client) || GetClientTeam(client) < 2 || GhostWalk_BlockedState(client) ||
        GetEntityMoveType(client) != MOVETYPE_NOCLIP)
    {
        GhostWalk_Stop(client, true);
        return false;
    }
    int input = buttons;
    // Each command advances exactly one simulation tick, even if commands are
    // batched in one server frame. Replayed commands must not advance twice.
    if (cmdnum > g_iGhostWalkLastCmd[client])
    {
        g_iGhostWalkLastCmd[client] = cmdnum;
        float dt = GetTickInterval();
        float speed = 220.0;
        if (HasEntProp(client, Prop_Send, "m_flMaxspeed"))
        {
            float maximum = GetEntPropFloat(client, Prop_Send, "m_flMaxspeed");
            if (maximum > 0.0) speed = maximum;
        }
        if (HasEntProp(client, Prop_Send, "m_flLaggedMovementValue"))
            speed *= GetEntPropFloat(client, Prop_Send, "m_flLaggedMovementValue");
        if (input & IN_DUCK) speed *= 0.34;
        else if (input & IN_SPEED) speed *= 0.52;
        if (speed > 1000.0) speed = 1000.0;
        if (speed < 0.0) speed = 0.0;

        float origin[3], next[3], wish[3];
        GetClientAbsOrigin(client, origin);
        GhostWalk_Wish(input, angles, speed, wish);
        next[0] = origin[0] + wish[0] * dt;
        next[1] = origin[1] + wish[1] * dt;
        next[2] = origin[2];

        float gravity = g_cvGhostWalkGravity != null ? g_cvGhostWalkGravity.FloatValue : 800.0;
        float scale = GetEntityGravity(client);
        // Source treats an entity gravity of zero as the default multiplier.
        if (scale > 0.0) gravity *= scale;
        float drop = FloatAbs(g_fGhostWalkVelocity[client][2]) * dt + gravity * dt * dt + 18.0;
        float floorZ;
        int floorState = GhostWalk_Floor(client, next, drop, floorZ);
        bool jump = (input & IN_JUMP) != 0 && !g_bGhostWalkLastJump[client];
        GhostWalk_Vertical(origin[2], dt, gravity, floorState, floorZ, jump,
            g_bGhostWalkGrounded[client], g_fGhostWalkVelocity[client][2], next[2]);
        g_fGhostWalkVelocity[client][0] = wish[0];
        g_fGhostWalkVelocity[client][1] = wish[1];
        g_bGhostWalkLastJump[client] = (input & IN_JUMP) != 0;

        // Continuous per-command walking, never an aimed point-to-point warp.
        float zero[3];
        TeleportEntity(client, next, NULL_VECTOR, zero);
        if (GhostWalk_HullFree(client, next))
        {
            for (int axis = 0; axis < 3; axis++)
                g_fGhostWalkSafe[client][axis] = next[axis];
            g_bGhostWalkHasSafe[client] = true;
        }
    }
    else
    {
        float zero[3];
        TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, zero);
    }
    command[0] = command[1] = command[2] = 0.0;
    buttons &= ~IN_JUMP;
    return true;
}

public void OnPlayerRunCmdPost(int client, int buttons, int impulse, const float vel[3], const float angles[3], int weapon)
{
    if (client < 1 || client > MaxClients || !g_bGhostWalkEnabled[client] ||
        !IsClientInGame(client) || !IsPlayerAlive(client) || GetEntityMoveType(client) != MOVETYPE_NOCLIP)
        return;
    // Network the actual walking velocity for animation; RunCmd clears it
    // before the next noclip simulation to prevent native flight/drift.
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, g_fGhostWalkVelocity[client]);
}

void GhostWalk_ResetAll(bool evacuate = true)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        GhostWalk_Stop(client, true, false, evacuate);
        GhostWalk_Clear(client);
    }
}

public void GhostWalk_EventReset(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client > 0)
        GhostWalk_Stop(client, true, false, StrEqual(name, "player_team"));
}

public void GhostWalk_EventRoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    GhostWalk_ResetAll();
}
