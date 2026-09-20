///////////////////////////////////////
#if defined _zm_flashlight_included
 #endinput
#endif
#define _zm_flashlight_included
///////////////////////////////////////

// Zombie Master Vision

int g_iRefVision = INVALID_ENT_REFERENCE; // light_dynamic
int g_iVisionParent;
int g_iVisionObserver;
bool g_bVisionAlive;

stock void ZM_Vision_Cleanup()
{
    if (IsValidEntRef(g_iRefVision)) AcceptEntityInput(g_iRefVision, "Kill");
    g_iRefVision = INVALID_ENT_REFERENCE;
    g_iVisionParent = -1;
    g_bVisionAlive = false;
    g_iVisionObserver = -1;
}

// see l4d_flashlight by Silvers
void toggle_ZM_vision(int client)
{
    if (!g_bCvarAllow || client!=zm_client || !IsValidClient(client)) return;
    if (is_zm_spamming()) return;
    
    int entity_light = -1;
    if (IsValidEntRef(g_iRefVision)) entity_light = EntRefToEntIndex(g_iRefVision);
    if (!IsValidEntity(entity_light))
    {
        g_iVisionParent = -1;

        entity_light = CreateEntityByName("light_dynamic");
    	if(!IsEntitySafe(entity_light)) return;
       	DispatchKeyValue(entity_light, "_light", "40 40 40");
       	DispatchKeyValue(entity_light, "brightness", "1");
       	DispatchKeyValueFloat(entity_light, "distance", 1000.0);
        DispatchKeyValueFloat(entity_light, "spotlight_radius", 0.0);
       	DispatchKeyValue(entity_light, "style", "0");
       	DispatchSpawn(entity_light);
        SDKHook(entity_light, SDKHook_SetTransmit, TransmitZMLight);
        g_iRefVision = EntIndexToEntRef(entity_light);
        update_zm_flashlight();
        AcceptEntityInput(entity_light, "TurnOn");  

        // entity_light = CreateEntityByName("env_projectedtexture");
        // if(!IsEntitySafe(entity_light)) return;
        // DispatchKeyValue(entity_light, "targetname", "zm_flashlight");
        // DispatchKeyValue(entity_light, "lightfov", "80.0");
        // DispatchKeyValue(entity_light, "farz", "2000.0");
        // DispatchKeyValue(entity_light, "lightcolor", "1000.0 1000.0 1000.0 1000.0");
        // DispatchSpawn(entity_light);
        // DISABLE_TRANSMIT_ALWAYS(entity_light);
        // SDKHook(entity_light, SDKHook_SetTransmit, TransmitZMLight);
        // ActivateEntity(entity_light);
        // g_iRefVision = EntIndexToEntRef(entity_light);
        // SetParentFlashlight(null,g_iRefVision);
        // //static float vPos[3], vAng[3];
        // //GetClientEyePosition(zm_client, vPos);
        // //GetClientEyeAngles(zm_client, vAng);
        // TeleportEntity(entity_light, {0.0,0.0,0.0}, NULL_VECTOR, NULL_VECTOR);
        // AcceptEntityInput(entity_light, "TurnOn");  
        // //update_zm_flashlight();
        // CreateTimer(0.24,ClearParentFlashlight,g_iRefVision,TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
        // CreateTimer(0.25,SetParentFlashlight,g_iRefVision,TIMER_FLAG_NO_MAPCHANGE|TIMER_REPEAT);
    }
	else
    {
        ZM_Vision_Cleanup();
    }
    EmitSoundToClient(client,SOUND_VISION);
}

// stock Action ClearParentFlashlight(Handle timer, const int entref)
// {
//     if (!IsValidEntRef(entref) || !IsValidClientZM()) return Plugin_Stop;
//     AcceptEntityInput(entref, "ClearParent");
//     return Plugin_Continue;
// }

// stock Action SetParentFlashlight(Handle timer, const int entref)
// {
//     if (!IsValidEntRef(entref) || !IsValidClientZM()) return Plugin_Stop;
//     SetVariantString("!activator");
//     AcceptEntityInput(entref, "SetParent", zm_client);
//     SetVariantString("forward");
//     AcceptEntityInput(entref, "SetParentAttachment", zm_client);
//     //AcceptEntityInput(entref, "TurnOff");
//     //AcceptEntityInput(entref, "TurnOn");
//     return Plugin_Continue;
// }

// Update flashlight state based on observer mode and ZM alive state.
stock void update_zm_flashlight()
{
    if (!IsValidEntRef(g_iRefVision)) return;
    int entity = EntRefToEntIndex(g_iRefVision);
    if (!IsValidEntity(entity)) return;
    if (!IsValidClientZM())
    {
        ZM_Vision_Cleanup();
        return;
    }
    int observermode = GetEntProp(zm_client, Prop_Send, "m_iObserverMode");
    int lastlook = -1;
    if (observermode==4 || observermode==5) lastlook = GetEntPropEnt(zm_client, Prop_Send, "m_hObserverTarget");
    if (lastlook<=0 || !IsValidEntity(lastlook)) lastlook = zm_client;
    bool alive = IsValidClient(lastlook) && IsPlayerAlive(lastlook);
    bool change = g_iVisionParent!=lastlook || g_bVisionAlive!=alive || g_iVisionObserver!=observermode;
    if (change)
    {
        int viewmodel = -1;
        bool try_viewmodel = lastlook==zm_client || observermode==4; // viewmodel does not always transmit
        if (try_viewmodel && (alive || IsValidClient(lastlook)))
        {
            viewmodel = GetEntPropEnt(lastlook, Prop_Send, "m_hViewModel");
        }
        SetVariantString("!activator");
        if (IsValidEntity(viewmodel))
        {
            AcceptEntityInput(entity, "SetParent", viewmodel);
            SetEntProp(entity, Prop_Send, "m_iParentAttachment", 0);
        }
        else
        {
            AcceptEntityInput(entity, "SetParent", lastlook);
            if (alive)
            {
                if (GetClientTeam(lastlook)==TEAM_SURVIVOR) SetVariantString("medkit");
                else SetVariantString("forward");
                AcceptEntityInput(entity, "SetParentAttachment");
            }
            else
            {
                SetEntProp(entity, Prop_Send, "m_iParentAttachment", 0);
            }
        }
        TeleportEntity(entity, {0.0,0.0,0.0}, NULL_VECTOR, NULL_VECTOR);
        g_bVisionAlive = alive;
        g_iVisionParent = lastlook;
        g_iVisionObserver = observermode;
    }
}

Action ZM_Vision(int client, int args)
{
   toggle_ZM_vision(client);
   return Plugin_Continue;
}

Action TransmitZMLight(int entity, int client)
{
	if(client==zm_client)
    {
        //update_zm_flashlight();
        return Plugin_Continue;
    }
	return Plugin_Handled;
}

// Action ZM_Debug_Flashlight(int client, int args)
// {
//     if (!g_bCvarAllow) return Plugin_Continue;
//     int entity_light = CreateEntityByName("env_projectedtexture");
//     if(!IsEntitySafe(entity_light)) return Plugin_Continue;
//     DispatchKeyValue(entity_light, "targetname", "zm_flashlight");
//     DispatchKeyValue(entity_light, "lightfov", "90.0");
//     DispatchKeyValue(entity_light, "farz", "2000.0");
//     DispatchKeyValue(entity_light, "lightcolor", "200.0 200.0 200.0 200.0");
//     DispatchSpawn(entity_light);
//     static float vPos[3], vAng[3];
//     GetClientEyePosition(client, vPos);
//     GetClientEyeAngles(client, vAng);
//     TeleportEntity(entity_light, vPos, vAng, NULL_VECTOR);
//     DISABLE_TRANSMIT_ALWAYS(entity_light);
//     SDKHook(entity_light, SDKHook_SetTransmit, TransmitZMLight);
//     ActivateEntity(entity_light);
//     AcceptEntityInput(entity_light, "TurnOn");
//     LogMessage("ZM_Debug_Flashlight created %d", entity_light);
//     return Plugin_Continue;
// }