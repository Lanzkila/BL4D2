///////////////////////////////////////
#if defined _zm_fog_included
 #endinput
#endif
#define _zm_fog_included
///////////////////////////////////////

// Find farthest survivor LOS distance unobscured by fog
stock void check_fog_distance()
{
    ArrayList controllers = new ArrayList();
    static char class[32];
    float new_fog_distance = -1.0;
    for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsValidClient(i) || !IsPlayerAlive(i) || GetClientTeam(i)!=TEAM_SURVIVOR) continue;
        int fog_controller = GetEntPropEnt(i, Prop_Send, "m_PlayerFog.m_hCtrl");
        if (controllers.Length>0 && controllers.FindValue(fog_controller)>=0) continue;
        controllers.Push(fog_controller);
        if (!IsValidEntity(fog_controller)) continue;
        GetEntityClassname(fog_controller, class, sizeof(class));
        if (strcmp(class,"env_fog_controller",false)!=0) continue;
        if (GetEntProp(fog_controller, Prop_Send, "m_fog.enable")<=0) continue;
        float end = -1.0;
        if (GetEntPropFloat(fog_controller, Prop_Send, "m_fog.maxdensity")<1.0)
        {
            // client can see up to farz
            end = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.farz");
        }
        else
        {
            // client can see up to end
            end = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.end");
        }
        if (new_fog_distance<0.0 || end>new_fog_distance) new_fog_distance = end;
	}
    
    if (new_fog_distance>FOG_DISTANCE || new_fog_distance<0.0) new_fog_distance = FOG_DISTANCE;
    else if (new_fog_distance<500.0) new_fog_distance = 500.0;
	
    if (new_fog_distance!=fog_distance)
	{
	    fog_distance = new_fog_distance;
	    fog_distance_sq = new_fog_distance * new_fog_distance;
        if (DEBUG) LogMessage("[zm] ZM spawner fog distance: %f", fog_distance);
	}
    delete controllers;
}

int entref_ZM_fog = INVALID_ENT_REFERENCE;

// Zombie Master fog: longest fog end used by any fog controller, smaller maxdensity, maintain contrast for map visiblity.
stock void CreateZMFogController()
{
    if (zm_fog || !IsValidClientZM())
    {
        DeleteZMFogController();
        return;
    }
    if (IsValidEntRef(entref_ZM_fog)) return;
    int fog = CreateEntityByName("env_fog_controller");
    if (!IsEntitySafe(fog)) return;
    float end = 99999.0;
    float farz = -1.0;
    float start = 0.0;
    float maxdensity = 0.5;
    float skyboxFogFactor = 1.0;
    float HDRColorScale;
    int colorPrimary, colorSecondary, blend;
    static float dirPrimary[3];
    bool apply = false;
    int fog_controller = -1;
    while( (fog_controller = FindEntityByClassname(fog_controller, "env_fog_controller")) != INVALID_ENT_REFERENCE )
    {
    	if (GetEntProp(fog_controller, Prop_Send, "m_fog.enable")<=0) continue;
        float fog_farz = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.farz");
        if (fog_farz>0.0 && fog_farz<=farz) continue;
        farz = fog_farz;
        colorPrimary = GetEntProp(fog_controller, Prop_Send, "m_fog.colorPrimary");
        colorSecondary = GetEntProp(fog_controller, Prop_Send, "m_fog.colorSecondary");
        blend = GetEntProp(fog_controller, Prop_Send, "m_fog.blend");
        start = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.start");
        maxdensity = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.maxdensity");
        skyboxFogFactor = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.skyboxFogFactor");
        HDRColorScale = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.HDRColorScale");
        end = GetEntPropFloat(fog_controller, Prop_Send, "m_fog.end");
        GetEntPropVector(fog_controller,Prop_Send, "m_fog.dirPrimary", dirPrimary);
        apply = true;
        if (farz<0.0) break; // -1.0 farz is desirable (infinite render distance)
    }
    DispatchKeyValueFloat(fog, "farz", -1.0);
    if (maxdensity>0.5) maxdensity = 0.5;
    else if (maxdensity<0.1) maxdensity = 0.1; // prevents shadow glitches
    DispatchKeyValueFloat(fog, "fogmaxdensity", maxdensity);
    DispatchKeyValueFloat(fog, "fogstart", start);
    //DispatchKeyValueFloat(fog, "fogstart", 0.0);
    //DispatchKeyValueFloat(fog, "fogend", farz>0.0 ? farz : 99999.0);
    DispatchKeyValueFloat(fog, "fogend", end);
    DispatchSpawn(fog);
    SDKHook(fog, SDKHook_SetTransmit, OnTransmitOnlyZM);
    if (apply)
    {
        SetEntProp(fog, Prop_Send, "m_fog.colorPrimary", colorPrimary);
        SetEntProp(fog, Prop_Send, "m_fog.colorSecondary", colorSecondary);
        SetEntProp(fog, Prop_Send, "m_fog.blend", blend);
        SetEntPropFloat(fog, Prop_Send, "m_fog.skyboxFogFactor", skyboxFogFactor);
        SetEntPropFloat(fog, Prop_Send, "m_fog.HDRColorScale", HDRColorScale);
        SetEntPropVector(fog, Prop_Send, "m_fog.dirPrimary", dirPrimary);
    }
    SetEntPropFloat(fog, Prop_Send, "m_fog.duration", 0.5);
    SetEntPropFloat(fog, Prop_Send, "m_fog.lerptime", 0.5);
    AcceptEntityInput(fog, "TurnOn");
    DispatchKeyValue(fog, "targetname", "zm_fog");
    entref_ZM_fog = EntIndexToEntRef(fog);
    //LogMessage("CreateZMFogController %d %d", fog, entref_ZM_fog);
    SetEntPropEnt(zm_client, Prop_Send, "m_PlayerFog.m_hCtrl", entref_ZM_fog);
    SDKHook(zm_client, SDKHook_PostThinkPost, ZM_PostThinkPost);
    //Update_ZM_Fog();
}

// stock void Update_ZM_Fog()
// {
//     if (!IsValidEntRef(entref_ZM_fog) || !IsValidClientZM() || zm_fog)
//     {
//         DeleteZMFogController();
//         return;
//     }
//     SetEntPropEnt(zm_client, Prop_Send, "m_PlayerFog.m_hCtrl", entref_ZM_fog);
//     //SetVariantString("zm_fog");
//     //AcceptEntityInput(zm_client, "SetFogController");
//     RequestFrame(Update_ZM_Fog);
// }

void ZM_PostThinkPost(int client)
{
    if (client!=zm_client || !IsValidClientZM())
    {
        SDKUnhook(client, SDKHook_PostThinkPost, ZM_PostThinkPost);
        return;
    }
    if (!IsValidEntRef(entref_ZM_fog) || zm_fog)
    {
        DeleteZMFogController();
        SDKUnhook(client, SDKHook_PostThinkPost, ZM_PostThinkPost);
        return;
    }
    SetEntPropEnt(zm_client, Prop_Send, "m_PlayerFog.m_hCtrl", entref_ZM_fog);
}

stock void DeleteZMFogController()
{
    if (IsValidEntRef(entref_ZM_fog)) AcceptEntityInput(entref_ZM_fog,"Kill");
    entref_ZM_fog = INVALID_ENT_REFERENCE;
}