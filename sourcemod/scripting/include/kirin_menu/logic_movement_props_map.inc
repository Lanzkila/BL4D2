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
        // beep + klaxon + horde + cooldown.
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

