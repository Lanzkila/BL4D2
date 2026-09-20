///////////////////////////////////////
#if defined _zm_eye_glow_included
 #endinput
#endif
#define _zm_eye_glow_included
///////////////////////////////////////

// Full credit to l4d_survivor_eyes by Marttt

#define PARTICLE_ZM_EYE "witch_eye_glow"
//#define PARTICLE_ZM_EYE2 "witch_eye_glow_b"
//#define PARTICLE_ZM_EYE3 "weapon_laser_sight_dot_worldmodel"
// weapon_laser_sight_dot
// weapon_laser_sight_dot_FP
// weapon_laser_sight_dot_worldmodel

#define FLAG_TRANSMIT_ZM_ONLY 0 // Transmit to: ZM only
#define FLAG_TRANSMIT_ALL_EXCEPT_ZM 1 // Transmit to: everyone except ZM
#define FLAG_TRANSMIT_ALL 2 // Transmit to: everyone

int iLeftEyeEntRef = INVALID_ENT_REFERENCE;
int iRightEyeEntRef = INVALID_ENT_REFERENCE;

bool g_bDebugEye = false;

/** Console command for testing eye glow on Special Infected. */
Action ZM_Debug_Eye(int client, int args)
{
   if (!IsValidClient(client)) return Plugin_Continue;
   int target = GetClientAimTarget(client,true);
   if (!IsValidClient(target))
   {
        target = GetRandomClient(TEAM_INFECTED,1,1); // Get random alive infected bot
        if (!IsValidClient(target)) return Plugin_Continue;
   }
   float dx,dy,dz;
   if (args>0)
   {
        dx = GetCmdArgFloat(1);
        if (args>1)
        {
            dy = GetCmdArgFloat(2);
            if (args>2) dz = GetCmdArgFloat(3);
        }
   }
   bool state = CreateEyeGlowOffsets(target,dx,dy,dz);
   if (state) g_bDebugEye = true; // do not delete eye glow no matter what
   return Plugin_Continue;
}

stock void CreateEyeGlow(const int client)
{
    CreateEyeGlowOffsets(client);
}

float g_tEyeBlink; // make ZM glowing eyes blink ("organic" attempt to fix particle not rendering for some clients)
bool g_bMissingEye;

// Pre-select left or right eye missing when ZM is at quarter health
stock void RandomizeMissingEye()
{
    g_bMissingEye = GetRandomInt(0,1)==0 ? false : true;
}

Action Timer_CreateEyeGlow(Handle timer)
{
    if (!IsValidClient(zm_client) || IsValidEntRef(iLeftEyeEntRef) || IsValidEntRef(iRightEyeEntRef)) return Plugin_Stop;
    if (GetGameTime()<g_tEyeBlink) return Plugin_Stop;
    CreateEyeGlow(zm_client);
    return Plugin_Stop;
}

// Attach glowing eyes to special infected client
stock bool CreateEyeGlowOffsets(const int client, float dx = 0.0, float dy = 0.0, float dz = 0.0)
{
    if (!IsValidClient(client) || GetClientTeam(client)!=TEAM_INFECTED || !IsPlayerAlive(client)) return false;
    g_bDebugEye = false;
    CleanUpEyeGlow();
    int zClass = GetEntProp(client, Prop_Send, "m_zombieClass");
    static float vAngles[3], vLeft[3], vRight[3];
    vAngles = view_as<float>({ 0.0, 0.0, 0.0 });
    static char attachment[8];
    static char sModelName[64];
    GetEntPropString(client, Prop_Data, "m_ModelName", sModelName, sizeof(sModelName));
    attachment = "forward";
    bool right_eye = true;
    bool left_eye = true;
    switch (zClass)
    {
        case ZOMBIECLASS_SMOKER:
        {
            left_eye = false;
            if (StrContains(sModelName,"l4d1",false)>=0) vRight = view_as<float>({ 0.0, -1.35, 0.315 });
            else                                         vRight = view_as<float>({ 0.0, -1.435, 0.3 });
        }
        case ZOMBIECLASS_BOOMER:
        {
            if (StrContains(sModelName,"l4d1",false)>=0) // L4D1 Boomer
            {
                vLeft = view_as<float>({ 0.0, 1.34, 2.84 });
                right_eye = false;
                attachment = "mouth";
            }
            else if (StrContains(sModelName,"boomette",false)>=0) // Boomette
            {
                vLeft = view_as<float>({ 0.9, 1.85, -0.7 });
                vRight = view_as<float>({ 0.9, -1.9, -0.55 });
            }
            else // Boomer
            {
                vLeft = view_as<float>({ 0.5, 1.465, 0.36 });
                right_eye = false;
            }
        }
        case ZOMBIECLASS_HUNTER:
        {
            if (StrContains(sModelName,"l4d1",false)>=0)
            {
                vLeft = view_as<float>({ 0.5, 1.2, 0.3 });
                vRight = view_as<float>({ 0.5, -1.2, 0.3 });
            }
            else
            {
                vLeft = view_as<float>({ 0.5, 1.45, 0.0 });
                vRight = view_as<float>({ 0.5, -1.35, 0.0 });
            }
        }
        case ZOMBIECLASS_SPITTER:
        {
            vLeft = view_as<float>({ 0.1, 1.3, -0.66 });
            vRight = view_as<float>({ 0.1, -1.2, -0.65 });
        }
        case ZOMBIECLASS_JOCKEY:
        {
            vLeft = view_as<float>({ 0.5, 1.4, 0.0 });
            vRight = view_as<float>({ 0.5, -1.4, 0.0 });
        }
        case ZOMBIECLASS_CHARGER:
        {
            vLeft = view_as<float>({ 0.5, 1.2, 0.3 });
            vRight = view_as<float>({ 0.5, -1.5, 0.5 });
        }
        case ZOMBIECLASS_TANK:
        {
            vAngles = view_as<float>({ 270.0, 270.0, 0.0 });
            vLeft = view_as<float>({ 1.4, 4.3, 1.4 });
            vRight = view_as<float>({ -1.5, 4.3, 1.5 });
            attachment = "mouth";
        }
        default: return false;
    }

    vLeft[0] += dx; vRight[0] -= dx;
    vLeft[1] += dy; vRight[1] -= dy;
    vLeft[2] += dz; vRight[2] += dz;
    
    //static char particle[64];
    //particle = GetRandomInt(0,1)==0 ? PARTICLE_ZM_EYE : PARTICLE_ZM_EYE2;
    //particle = PARTICLE_ZM_EYE3;

    int transmit_flag = (client==zm_client && zClass==ZOMBIECLASS_TANK) ? FLAG_TRANSMIT_ALL_EXCEPT_ZM : FLAG_TRANSMIT_ALL;
    bool activate = transmit_flag==FLAG_TRANSMIT_ALL;

    if (left_eye && right_eye)
    {
        int health = GetEntProp(client,Prop_Send,"m_iHealth");
        int maxhealth = GetEntProp(client,Prop_Data,"m_iMaxHealth");
        if (health<=(0.25*maxhealth))
        {
            if (g_bMissingEye) left_eye = false;
            else right_eye = false;
        }
    }

    int entity = -1;
    if (left_eye)
    {
        entity = CreateParticle(PARTICLE_ZM_EYE,vLeft,vAngles,client,attachment,activate);
        if (IsValidEntity(entity)) iLeftEyeEntRef = EntIndexToEntRef(entity); 
    }
    if (right_eye)
    {
        //if (left_eye && GetRandomFloat()<=0.10) particle = GetRandomInt(0,1)==0 ? PARTICLE_ZM_EYE : PARTICLE_ZM_EYE2;
        entity = CreateParticle(PARTICLE_ZM_EYE,vRight,vAngles,client,attachment,activate);
        if (IsValidEntity(entity)) iRightEyeEntRef = EntIndexToEntRef(entity);
    }
    if (!activate) RequestFrame(EyeSpawnPost,transmit_flag);
    if (client==zm_client) g_tEyeBlink = GetGameTime() + GetRandomFloat(3.0,6.0);
    return true;
}

stock void EyeSpawnPost(const int transmit_flag = FLAG_TRANSMIT_ALL)
{
    if (IsValidEntRef(iLeftEyeEntRef)) ActivateParticle(iLeftEyeEntRef,transmit_flag);
    if (IsValidEntRef(iRightEyeEntRef)) ActivateParticle(iRightEyeEntRef,transmit_flag);
}

// Stop, Fast variant
void NextFrame_RemoveEyeGlow(const int entref)
{
    if (!IsValidEntRef(entref)) return;
    AcceptEntityInput(entref, "ClearParent");
    TeleportEntity(entref, {0.0,0.0,0.0}, {0.0,0.0,0.0}, {0.0,0.0,0.0});
    SET_TRANSMIT_ALWAYS(entref);
    CreateTimer(0.1,Timer_Remove,entref,TIMER_FLAG_NO_MAPCHANGE);
}

// Stop, Slow variant
void NextFrame_RemoveEyeGlow_Slow(const int entref)
{
    if (!IsValidEntRef(entref)) return;
    AcceptEntityInput(entref,"Stop");
    CreateTimer(5.0,Timer_Remove,entref,TIMER_FLAG_NO_MAPCHANGE);
}

stock void CleanUpEyeGlow()
{
    if (g_bDebugEye) return;
    if (IsValidEntRef(iLeftEyeEntRef)) NextFrame_RemoveEyeGlow(iLeftEyeEntRef);
    if (IsValidEntRef(iRightEyeEntRef)) NextFrame_RemoveEyeGlow(iRightEyeEntRef);
    iLeftEyeEntRef = INVALID_ENT_REFERENCE;
    iRightEyeEntRef = INVALID_ENT_REFERENCE;
}

stock int CreateParticle(const char[] particle, const float vPos[3], float vAng[3], const int target, const char[] attachment, bool activate=false)
{
    int entity = CreateEntityByName("info_particle_system");
    if (!IsEntitySafe(entity)) return -1;
    SET_TRANSMIT_ALWAYS(entity);
    DispatchKeyValue(entity, "start_active", "0");
    DispatchKeyValue(entity, "render_in_front", "1");
    DispatchKeyValue(entity, "effect_name", particle);
    DispatchSpawn(entity);
    SET_TRANSMIT_ALWAYS(entity);
    if (IsValidEntity(target))
    {
        SetVariantString("!activator");
        AcceptEntityInput(entity, "SetParent", target);
        if (attachment[0] != 0)
        {
            SetVariantString(attachment);
            AcceptEntityInput(entity, "SetParentAttachment");
        }
    }
    TeleportEntity(entity, vPos, vAng, NULL_VECTOR);
    ActivateEntity(entity);
    if (activate) ActivateParticle(entity);
    return entity;
}

stock void ActivateParticle(const int entity, const int transmit_flag = FLAG_TRANSMIT_ALL)
{
    if (transmit_flag==FLAG_TRANSMIT_ALL) SET_TRANSMIT_ALWAYS(entity);
    else
    {
        SetEdictFlags(entity, GetEdictFlags(entity)&(~FL_EDICT_ALWAYS) ); // allow settransmit hook
        if (transmit_flag==FLAG_TRANSMIT_ZM_ONLY) SDKHook(entity, SDKHook_SetTransmit, OnTransmitParticleZM);
        else SDKHook(entity, SDKHook_SetTransmit, OnTransmitParticleNoZM);
    }
    AcceptEntityInput(entity, "Start");
}

// Transmit to: ZM only
Action OnTransmitParticleZM(int entity, int client)
{
    SetEdictFlags(entity, (GetEdictFlags(entity) ^ FL_EDICT_ALWAYS));
    if (client==zm_client) return Plugin_Continue;
    return Plugin_Handled;
}

// Transmit to: everyone except ZM
Action OnTransmitParticleNoZM(int entity, int client)
{
    SetEdictFlags(entity, (GetEdictFlags(entity) ^ FL_EDICT_ALWAYS));
    if (client==zm_client) return Plugin_Handled;
    return Plugin_Continue;
}