///////////////////////////////////////
#if defined _zm_glow_included
 #endinput
#endif
#define _zm_glow_included
///////////////////////////////////////

int entref_glow_survivor = INVALID_ENT_REFERENCE;
bool g_bAnyGlowZM = false; // track if there is at least one ZM glow entity
float g_tSurvivorGlow; // last GameTime for survivor glow update

#define ZM_GLOW_DOOR 0
#define ZM_GLOW_ZOMBIE 1

#define RGB_DOOR 254
#define RGB_ZM 16777215 // white for outlines
#define RGB_FLOW 16711680 // blue for flow target survivor

///////////////////////////////////////

// Bad glow cleanup

// Delete all prop_dynamic_ornament attached to zm_client and survivors.
stock void KillBadGlows()
{
    if (!g_bCvarAllow) return;
    if (DEBUG) LogMessage("KillBadGlows");
    int glow = -1;
    while ((glow = FindEntityByClassname(glow, "prop_dynamic_ornament")) != -1)
    {
        if (BadOrnament(glow)) RequestFrame(KillBadOrnament,EntIndexToEntRef(glow));
    }
}

stock bool BadOrnament(const int entity)
{
    if (!g_bCvarAllow) return false;
    int parent = L4D_EntityParent(entity);
    if (parent==zm_client)
    {
        return true;
    }
    if ( IsValidClient(parent) && ( GetClientTeam(parent)==TEAM_SURVIVOR || !IsPlayerAlive(parent) ) )
    {
        return true;
    }
    return false;
}

// Delete prop_dynamic_ornament attached to zm_client and survivors.
stock void KillBadOrnament(const int entref)
{
    if (!IsValidEntRef(entref) || entref==entref_glow_survivor) return;
    if (BadOrnament(entref))
    {
        if (DEBUG) LogMessage("KillBadOrnament %d", entref);
        NextFrame_RemoveGlow(entref);
    }
}

///////////////////////////////////////

void remove_all_ZM_glows()
{
    if (!g_bAnyGlowZM) return;
    if (DEBUG) LogMessage("[zm] remove_all_ZM_glows");
    for(int i = 1; i < MAXENTITIES; i++)
	{
		remove_ZM_glow(i);
	}
    g_bAnyGlowZM = false;
}

// remove glow of parent entity
void remove_ZM_glow(const int entity)
{
    if (DEBUG) LogMessage("[zm] remove_ZM_glow %d", entity);
    if (entity<=0 || entity>MAXENTITIES) return; 
    hp_timers[entity] = null;
    if (IsValidEntRef(g_iGlowList[entity]))
    {
        NextFrame_RemoveGlow(g_iGlowList[entity]);
        if (DEBUG) LogMessage("[zm] remove_ZM_glow %d killed prop_dynamic_ornament %d", entity, g_iGlowList[entity]);
        return;
    }
    g_iGlowList[entity] = INVALID_ENT_REFERENCE;
    //LogMessage("[zm] remove_ZM_glow %d unexpectedly did nothing", entity);
}

// StopGlowing
void NextFrame_RemoveGlow(const int entref)
{
    if (!IsValidEntRef(entref)) return;
    AcceptEntityInput(entref,"StopGlowing");
    //AcceptEntityInput(entref,"TurnOff");
    RequestFrame(NextFrame_Remove,entref);
}

int arr_hp_vec[101][3];
void precache_survivor_hp()
{
    int color[3];
    for(int i = 0; i < sizeof(arr_hp_vec); i++)
    {
          GetSurvivorHealthColor(i,color,false,false);
          arr_hp_vec[i][0] = color[0];
          arr_hp_vec[i][1] = color[1];
          arr_hp_vec[i][2] = color[2];
    }   
}

void GetSurvivorHealthColor_pre(int hp, int color[3], bool rescue=false, bool critical=false)
{
    if (rescue || critical)
    {
        GetSurvivorHealthColor(hp,color,rescue,critical);
        return;
    }
    if (hp<0) hp=0;
    else if (hp>100) hp=100;
    color[0] = arr_hp_vec[hp][0];
    color[1] = arr_hp_vec[hp][1];
    color[2] = arr_hp_vec[hp][2];
}

// Check if Survivor is being dominated by Special Infected and needs help.
bool survivor_dominated(int client)
{
    if (live_SI<=0) return false;
    if (L4D_IsPlayerPinned(client)) return true;
    if (live_zombie_arr[ZOMBIECLASS_CHARGER]<=0) return false;
    if (L4D2_GetQueuedPummelAttacker(client)>0) return true;
    return false;
}

Action Check_Dominated(Handle timer, int victim)
{
    if (!dominated[victim]) return Plugin_Stop;
    if (!IsValidClient(victim))
    {
        dominated[victim] = false;
        return Plugin_Stop;
    }
    if (!IsPlayerAlive(victim) || !survivor_dominated(victim))
    {
        if (DEBUG) LogMessage("[zm] Dominated end %d", victim);
        request_update_glow(victim,true,0.0); // updates dominated[victim]
        return Plugin_Stop;
    }
    return Plugin_Continue;
}

// Infected unit glow -- white
Action CreateZMGlow_white(Handle timer, int targetRef)
{
    if (!IsValidEntRef(targetRef)) return Plugin_Stop;
    int target = EntRefToEntIndex(targetRef);
    if (target>0 && IsValidEntity(target)) CreateZMGlow(target,ZM_GLOW_ZOMBIE);
    return Plugin_Stop;
}

// Saferoom door glow -- red
Action CreateZMGlow_red(Handle timer, int targetRef)
{
    if (!IsValidEntRef(targetRef)) return Plugin_Stop;
    int target = EntRefToEntIndex(targetRef);
    if (target>0 && IsValidEntity(target)) CreateZMGlow(target,ZM_GLOW_DOOR);
    return Plugin_Stop;
}

stock void CreateZMGlow(const int target, const int type = ZM_GLOW_ZOMBIE)
{
	if (!IsValidClientZM()) return;
	if (!IsValidEntity(target) || target==zm_client) return;
	
	if (type==ZM_GLOW_ZOMBIE)
	{
    	if (GetEntProp(target,Prop_Data,"m_iHealth")<=0) return;
	}
	
	if (IsValidEntRef(g_iGlowList[target]))
	{
	    int parent = L4D_EntityParent(g_iGlowList[target]);
	    if (parent==target) return;
        NextFrame_RemoveGlow(g_iGlowList[target]);
	}
	
	if (DEBUG) LogMessage("[zm] CreateZMGlow");
	
    int color;
    if (type==ZM_GLOW_DOOR) color = RGB_DOOR;
    else color = RGB_ZM;

    int glow = CreateZMGlowOrnament(target,color);
	if (glow<=0) return;
    g_bAnyGlowZM = true;
    g_iGlowList[target] = EntIndexToEntRef(glow);
	DispatchKeyValue(glow, "targetname", "zm_glow");
	if (DEBUG) LogMessage("[zm] CreateZMGlow %d %d %d", target, glow, g_iGlowList[target]);
}

stock void request_update_glow(const int i, const bool force = false, const float delay=0.1)
{
    if (i<=0 || i>MAXENTITIES) return;
    if (!force && hp_timers[i]!=null) return; // do nothing if update is already pending
    if (DEBUG) LogMessage("request_update_glow %d force %d delay %f", i, force, delay)
    if (delay<0.1) update_glow(i);
    else hp_timers[i] = CreateTimer(delay,Timer_update_glow,EntIndexToEntRef(i));
}

Action Timer_update_glow(Handle timer, const int entref)
{
    if (!IsValidEntRef(entref)) return Plugin_Stop;
    int i = EntRefToEntIndex(entref);
    if (i<=0 || i>MAXENTITIES) return Plugin_Stop;
    if (timer != hp_timers[i]) return Plugin_Stop; // another timer is king, or timer was cancelled.
    update_glow(i);
    return Plugin_Stop;
}

stock void update_glow(const int i)
{
    if (DEBUG) LogMessage("[zm] update_glow %d", i);
    hp_timers[i]=null;
    if (!g_bCvarAllow || zm_stage>=ZM_END) return;
    if (!IsValidEntity(i) || !IsValidEdict(i)) return;
    if (IsValidClient(i))
    {
        switch (GetClientTeam(i))
        {
            case TEAM_INFECTED: update_zm_glow(i);
            case TEAM_SURVIVOR: UpdateSurvivorGlow(i);
            default:
            {
                L4D2_SetPlayerSurvivorGlowState(i,false);
                L4D2_RemoveEntityGlow(i);
                SetEntProp(i, Prop_Send, "m_iGlowType", 0);
	            SetEntProp(i, Prop_Send, "m_glowColorOverride", 0);
            }
        }
    }
    else
    {
        static char class[16];
        GetEntityClassname(i,class,sizeof(class));
        if (strcmp(class,"witch")==0) update_zm_glow(i);
    }
}

// Update witch or special infected glow
stock void update_zm_glow(const int parent)
{
    if (DEBUG) LogMessage("[zm] update_zm_glow %d", parent);
   	int health = GetEntProp(parent,Prop_Data,"m_iHealth");
    bool client = IsValidClient(parent);
   	if (client)
   	{
       	if (!IsPlayerAlive(parent) || L4D_IsPlayerGhost(parent) || parent==zm_client)
       	{
           	health=0;
           	L4D2_RemoveEntityGlow(parent);
           	L4D2_SetPlayerSurvivorGlowState(parent,false);
            SetEntProp(parent, Prop_Send, "m_iGlowType", 0);
	        SetEntProp(parent, Prop_Send, "m_glowColorOverride", 0);
       	}
       	else if (L4D_IsPlayerIncapacitated(parent)) health=1;
   	}
   	
    int entref_glow = g_iGlowList[parent];
    if (!IsValidEntRef(entref_glow)) return;
	
	if (health<=0 || !IsValidClientZM())
	{
       	NextFrame_RemoveGlow(entref_glow);
	}
	else
	{
	    static int color[3];
	    bool vomited = client && is_player_vomited(parent);

       	if (health<=1) color[0] = 255;
        else
        {
            int max_health = GetEntProp(parent,Prop_Data,"m_iMaxHealth");
            if (health>max_health)
            {
                max_health = health;
                SetEntProp(parent,Prop_Data,"m_iMaxHealth",max_health);
            }
            float fraction = 1.0*health/max_health;
            if (fraction<0.0) fraction = 0.0;
            if (vomited)
            {
               	color[0] = 144+RoundFloat(fraction*111.0);
            	color[1] = 19+RoundFloat(fraction*236.0);
            	color[2] = 255;
        	}
        	else
        	{
   	            int RGB_frac = RoundFloat(255*fraction);
   	            color[0] = 255;
               	color[1] = RGB_frac;
               	color[2] = RGB_frac;
        	}
    	}
	    
       	static char targetName[32];
        GetEntPropString(parent, Prop_Data, "m_iName", targetName, sizeof(targetName));
       	bool flashing = false;
       	if (EntIndexToEntRef(parent)==entref_control || strcmp(targetName,"zm_unit_spotted")==0 ) flashing = true;
       	L4D2_SetEntityGlow(entref_glow,L4D2Glow_Constant,999999,0,color,flashing);
       	if (active_looktarget && entref_control==EntIndexToEntRef(parent)) update_ZM_looktarget_HP();
	}
	
}

// Update survivor glow visible to all players on the server
stock void UpdateSurvivorGlow(const int client)
{   
    if (!IsValidClient(client)) return;
    bool alive = IsPlayerAlive(client);
    bool survivor_glow = !alive || is_player_vomited(client);
    L4D2_SetPlayerSurvivorGlowState(client,survivor_glow);
    
    if (DEBUG)
    {
        static char name[MAX_NAME_LENGTH]; 
        GetClientName(client,name,sizeof(name));
        LogMessage("[zm] UpdateSurvivorGlow %d %s alive %d SurvivorGlow %d",client,name,alive,survivor_glow);
    }

    bool pinned = false;
    if (alive)
    {
        pinned = survivor_dominated(client);
        if (pinned!=dominated[client])
        {
            dominated[client] = pinned;
            if (pinned) CreateTimer(g_fUpdateRate,Check_Dominated,client,TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE);
        }
    }
    
    if (alive && survivor_glow) L4D2_RemoveEntityGlow(client);
    else
    {
        if (alive)
        {
           int hp = GetEntProp(client,Prop_Data,"m_iHealth");
           bool flashing = alive && L4D_IsPlayerOnThirdStrike(client);
           bool critical = alive && (L4D_IsPlayerIncapacitated(client) || L4D_IsPlayerHangingFromLedge(client));
           static int color[3];
           GetSurvivorHealthColor_pre(hp,color,pinned,critical);
       	   L4D2_SetEntityGlow(client,
                              L4D2Glow_Constant,
                              0,0,color,flashing);
           if (DEBUG) LogMessage("UpdateSurvivorGlow %d color %d %d %d", client, color[0],color[1],color[2]);
        }
        else
        {
            L4D2_RemoveEntityGlow(client);
            SetEntProp(client, Prop_Send, "m_iGlowType", 0);
	        SetEntProp(client, Prop_Send, "m_glowColorOverride", 0);
        }
	}

}

// Survivor health interpolator
int RGB_CRITICAL[3] =    {160,24,24};
int RGB_LOW[3] =         {178,63,0};
int RGB_MEDIUM[3] =      {150,122,8};
int RGB_HIGH[3] =        {9,175,49};
int RGB_RESCUE[3] =      {255,102,0};
stock void GetSurvivorHealthColor(int hp,int color[3],bool rescue=false,bool critical=false)
{
      if (rescue)
      {
          color = RGB_RESCUE;
          return;
      }
      else if ( critical || hp<=1 )
      {
          color = RGB_CRITICAL;
          return;
      }
      else if (hp>=100)
      {
          color = RGB_HIGH;
          return;
      }
      
      int mins[3],maxs[3];
      int min,max;
      
      if (hp < 25)
      {
          mins = RGB_CRITICAL;
          maxs = RGB_LOW;
          min = 1;
          max = 25;
      }
      else if (hp < 40)
      {
          mins = RGB_LOW;
          maxs = RGB_MEDIUM;
          min = 25;
          max = 40;
      }
      else
      {
          mins = RGB_MEDIUM;
          maxs = RGB_HIGH;
          min = 40;
          max = 100;
      }
      
      float frac = 1.0*(hp-min)/(max-min);
      if (frac>1.0) frac = 1.0;
      
      color[0] = mins[0] + RoundFloat(frac*(maxs[0]-mins[0]));
      color[1] = mins[1] + RoundFloat(frac*(maxs[1]-mins[1]));
      color[2] = mins[2] + RoundFloat(frac*(maxs[2]-mins[2]));
}

// Update blue survivor glow for the client targeted for flow spawns.
stock void UpdateBlueSurvivorGlow(const int client = -1)
{
    //LogMessage("UpdateBlueSurvivorGlow %d", client);
    if (zm_stage>=ZM_END || !IsValidClientZM())
    {
        DeleteBlueSurvivorGlow();
        return;
    }
    if (zm_menu_state==ZM_MENU_CLOSED || !IsValidAliveSurvivor(client))
    {
        HideBlueSurvivorGlow();
        return;
    }
    if (IsPlayerAlive(zm_client) && L4D2_GetSurvivorVictim(zm_client)==client)
    {
        HideBlueSurvivorGlow();
        return;
    }
    if (!IsValidEntRef(entref_glow_survivor))
    {
        int glow = CreateZMGlowOrnament(client,RGB_FLOW);
        if (glow<=0) return;
        entref_glow_survivor = EntIndexToEntRef(glow);
    }
    int parent = L4D_EntityParent(entref_glow_survivor);
    if (parent != client)
    {
        static char sModelName[PLATFORM_MAX_PATH];
        GetEntPropString(client, Prop_Data, "m_ModelName", sModelName, sizeof(sModelName));
        if (strncmp(sModelName,"models",6,false)==0) SetEntityModel(entref_glow_survivor, sModelName);
        SetVariantString("!activator");
        AcceptEntityInput(entref_glow_survivor, "SetParent", client);
        SetVariantString("!activator");
        AcceptEntityInput(entref_glow_survivor, "SetAttached", client);
        TeleportEntity(entref_glow_survivor,{0.0,0.0,0.0},NULL_VECTOR,NULL_VECTOR);
    }
    DISABLE_TRANSMIT_ALWAYS(entref_glow_survivor);
    SetEntProp(entref_glow_survivor, Prop_Send, "m_iGlowType", 3);
    SetEntProp(entref_glow_survivor, Prop_Send, "m_bFlashing", L4D_IsPlayerOnThirdStrike(client));
    AcceptEntityInput(entref_glow_survivor,"TurnOn");
    AcceptEntityInput(entref_glow_survivor,"StartGlowing");
    g_tSurvivorGlow = GetGameTime();
}

stock void HideBlueSurvivorGlow()
{
    g_tSurvivorGlow = GetGameTime();
    if (!IsValidEntRef(entref_glow_survivor)) return;
    SetEntProp(entref_glow_survivor, Prop_Send, "m_iGlowType", 0);
    AcceptEntityInput(entref_glow_survivor,"StopGlowing")
    //AcceptEntityInput(entref_glow_survivor, "TurnOff");
    SET_TRANSMIT_ALWAYS(entref_glow_survivor);
}

stock void DeleteBlueSurvivorGlow()
{
    g_tSurvivorGlow = GetGameTime();
    if (IsValidEntRef(entref_glow_survivor)) NextFrame_RemoveGlow(entref_glow_survivor);
    entref_glow_survivor = INVALID_ENT_REFERENCE;
}

// Attach glow visible only to Zombie Master
stock int CreateZMGlowOrnament(const int parent, const int color, const bool activate=true)
{
    static char sModelName[PLATFORM_MAX_PATH];
	GetEntPropString(parent, Prop_Data, "m_ModelName", sModelName, sizeof(sModelName));
    if (strncmp(sModelName,"models",6,false)!=0) return -1;
    int glow = CreateEntityByName("prop_dynamic_ornament");
    if (!IsEntitySafe(glow)) return -1;
    DispatchKeyValue(glow, "solid", "0");            // Not solid
	DispatchKeyValue(glow, "disableshadows", "1");    // No cast shadows
	DispatchKeyValue(glow, "disablereceiveshadows", "1"); // No receive shadows
    DispatchKeyValue(glow, "DisableBoneFollowers", "1"); // Save edicts
    DispatchKeyValue(glow, "renderamt", "0");
    DispatchKeyValue(glow, "glowstate", "OFF");
    SET_TRANSMIT_ALWAYS(parent);
    SET_TRANSMIT_ALWAYS(glow); // trying to prevent PVS culling of glow, may not be useful
    if (activate) SDKHook(glow,SDKHook_SpawnPost,OrnamentSpawnedPost);
	SetEntityModel(glow, sModelName);
	DispatchSpawn(glow);
	SetEntProp(glow, Prop_Send, "m_nGlowRangeMin", 0);
	SetEntProp(glow, Prop_Send, "m_nGlowRange", 999999);
	SetEntProp(glow, Prop_Send, "m_iGlowType", 0);
	SetEntProp(glow, Prop_Send, "m_glowColorOverride", color);
    SetEntityRenderMode(glow, RENDER_NONE);
    if (parent>0)
    {
        SetVariantString("!activator");
        AcceptEntityInput(glow, "SetParent", parent);
        SetVariantString("!activator");
        AcceptEntityInput(glow, "SetAttached", parent);
    }
    TeleportEntity(glow,{0.0,0.0,0.0},NULL_VECTOR,NULL_VECTOR);
    if (DEBUG) LogMessage("CreateZMGlowOrnament %d %d color %d", glow, EntIndexToEntRef(glow), color);
    return glow;
}

void OrnamentSpawnedPost(const int entity)
{
    SDKUnhook(entity,SDKHook_SpawnPost,OrnamentSpawnedPost);
    RequestFrame(ZM_Ornament_Post,EntIndexToEntRef(entity));
}

// Enable ornament a frame later after it's initialized
stock void ZM_Ornament_Post(const int entref)
{
    if (!IsValidEntRef(entref)) return;
    int parent = L4D_EntityParent(entref);
    if (entref!=entref_glow_survivor)
    {
        if (parent<=0 || !IsValidEntity(parent) || BadOrnament(entref))
        {
            if (DEBUG) LogMessage("ZM_Ornament_Post killed parentless ornament %d", entref);
            NextFrame_RemoveGlow(entref);
            return;
        }
    }
    DISABLE_TRANSMIT_ALWAYS(entref);
    SDKHook(entref, SDKHook_SetTransmit, OnTransmitOnlyZM);
    if (parent>0 && IsValidEntity(parent))
    {
        SetEntProp(entref, Prop_Send, "m_iGlowType", 3);
        AcceptEntityInput(entref, "TurnOn");
        AcceptEntityInput(entref, "StartGlowing");
    }
}


