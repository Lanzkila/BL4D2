///////////////////////////////////////
#if defined _zm_finale_included
 #endinput
#endif
#define _zm_finale_included
///////////////////////////////////////

// Simplified logic for finale start
int g_iFinaleState;
#define FINALE_STATE_DISABLED 0 // survivors have not interacted yet
#define FINALE_STATE_ENABLED 1 // first use
#define FINALE_STATE_SECONDUSE 2 // second use -> start imminent

// https://github.com/Target5150/MoYu_Server_Stupid_Plugins/blob/master/The%20Last%20Stand/l4d2_scripted_tank_stage_fix/scripting/l4d2_scripted_tank_stage_fix.sp
methodmap CDirector
{
	public CDirector(Address ptr) {
		return view_as<CDirector>(ptr);
	}
	property int m_iTankCount {
		public get() {
			return LoadFromAddress(view_as<Address>(this) + view_as<Address>(g_iOffs_m_iTankCount), NumberType_Int32);
		}
		public set(int val) {
			StoreToAddress(view_as<Address>(this) + view_as<Address>(g_iOffs_m_iTankCount), val, NumberType_Int32);
		}
	}
};
CDirector TheDirector;
bool g_bDirectorPointerValid;

Action zm_finale_advance(int client, int args)
{
  if (DEBUG) LogMessage("[zm] zm_finale_advance");
  if (L4D_IsSurvivalMode()) return Plugin_Continue;
  if (L4D_IsFinaleActive()) L4D2_ForceNextStage();
  else PrintToChat(client, "[zm] Finale is not active"); 
  return Plugin_Continue;
}

stock void get_finale_label(const int finaleType, char[] label, int maxlen = 32)
{
    switch (finaleType)
    {
        case 0: strcopy(label, maxlen, "Gauntlet"); // minimum 30s
        case 1: strcopy(label, maxlen, "Horde"); // no interrupt
        case 2: strcopy(label, maxlen, "Boss 1"); // minimum 30s and tank must die
        case 3: strcopy(label, maxlen, "Gauntlet"); // minimum 30s
        case 4: strcopy(label, maxlen, "Horde"); // no interrupt
        case 5: strcopy(label, maxlen, "Boss 2"); // minimum 30s and tank must die
        case 6: strcopy(label, maxlen, "Escape"); //infinite
        case 7: strcopy(label, maxlen, "PANIC"); // minimum 30s
        case 8: strcopy(label, maxlen, "Boss"); // minimum 30s and tank dead
        case 9: strcopy(label, maxlen, "Custom"); // ??? could do anything
        case 10: strcopy(label, maxlen, "Pause"); // ??? could do anything
        case 11: strcopy(label, maxlen, "Clearout"); // let map manage this
        case 12: strcopy(label, maxlen, "Start"); // let it through
        case 13: strcopy(label, maxlen, "Horde"); // minimum 30s
        case 14: strcopy(label, maxlen, "Horde"); // minimum 30s
        case 15: strcopy(label, maxlen, "Boss"); // let it through
        case 16: strcopy(label, maxlen, "Boss"); // minimum 30s and tank must die
        case 17: strcopy(label, maxlen, "Escape"); // infinite
        case 18: strcopy(label, maxlen, "None"); // let it through
        default: strcopy(label, maxlen, "Unknown"); // let it through
    }
}

// if hud: ignore SI limits, for determining if ZM needs to spend more bank for stage to change.
bool can_change_finale_stage(const bool hud = false)
{
    if (!ZM_finale_announced) return true;
    if (zm_stage>=ZM_END) return true;
    if (!holdfinale) return true;
    if (live_zombie_arr[ZOMBIECLASS_TANK]>0) return false;
    int current = L4D2_GetCurrentFinaleStage();
    if (current==FINALE_CUSTOM_SCRIPTED || current==FINALE_CUSTOM_DELAY || current==FINALE_CUSTOM_CLEAROUT)
        return true;
    if (FloatAbs(GetGameTime()-t_finale_change)>=360.0) return true; // 5 minutes
    int cheapest = cheapest_zombie();
    if (cheapest < 0 || cheapest > bank) return true;
    if (bank<=0 || bank<g_iBonusFinaleStage) return true;
    if ( bank>=(0.5*g_iBonusFinaleStage*g_iAliveSurvivors) ) return false;
    if (hud) return true;
    return live_SI<=1;
}

void announce_finale()
{
    if (DEBUG) LogMessage("[zm] announce_finale");
    if (L4D_IsSurvivalMode() || zm_stage!=ZM_STARTED) return;
    if (panic) toggle_panic(false,true);
    if (!ZM_finale_announced)
    {
        //LogMessage("announce_finale live commons %d", L4D_GetCommonsCount());
        infected_panic();
        ZM_finale_announced = true;
        g_iFinaleState = FINALE_STATE_SECONDUSE;
        if (live_zombie_arr[ZOMBIECLASS_COMMON]>0) infected_CullMonitor();
        if (IsValidClientZM())
        {
            EmitSoundToClient(zm_client,SOUND_PANIC_ON,_,_,_,_,_,GetRandomInt(90,110));
            PrintHintText(zm_client, "%t", "Finale started ZM");
        }
        PrintToChatAll("[zm] %t", "Finale started");
        update_menus();
        FinaleStarted();
    }
}

// Respawn common infected deleted by Game Director on Finale start.
stock void infected_CullMonitor()
{
    int entity = -1;
    while( (entity = FindEntityByClassname(entity, "infected")) != INVALID_ENT_REFERENCE )
    {
        if (!IsValidEntity(entity) || !IsValidEdict(entity)) continue;
        int health = GetEntProp(entity,Prop_Data,"m_iHealth");
        if (health<=0) continue;
        static char targetName[16];
        GetEntPropString(entity, Prop_Data, "m_iName", targetName, sizeof(targetName));
        if (strcmp(targetName,"zm_unit",false)!=0) continue;
        static char sModelName[PLATFORM_MAX_PATH];
        GetEntPropString(entity, Prop_Data, "m_ModelName", sModelName, sizeof(sModelName));
        if (sModelName[0]==0) continue;
        int max_health = GetEntProp(entity,Prop_Data,"m_iMaxHealth");
        static float vOrigin[3], vAngles[3];
        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", vOrigin);
        GetEntPropVector(entity, Prop_Send, "m_angRotation", vAngles);
        int gender = GetEntProp(entity,Prop_Send,"m_Gender");
        int sequence = GetEntProp(entity,Prop_Send,"m_nSequence");
        DataPack pack;
        CreateDataTimer(0.1,Timer_CheckInfectedCull,pack,TIMER_FLAG_NO_MAPCHANGE);
        pack.WriteCell(EntIndexToEntRef(entity));
        pack.WriteCell(g_iCostList[entity]);
        pack.WriteCell(gender);
        pack.WriteCell(health);
        pack.WriteCell(max_health);
        pack.WriteCell(sequence);
        pack.WriteCellArray(vOrigin,3);
        pack.WriteCellArray(vAngles,3);
        pack.WriteString(sModelName);
    }
}

// Check if infected was culled, and respawn them if so.
Action Timer_CheckInfectedCull(Handle timer, DataPack pack)
{
    if (!g_bCvarAllow || zm_stage!=ZM_STARTED || !ZM_finale_announced) return Plugin_Stop;
    pack.Reset();
    int entref = pack.ReadCell();
    if (IsValidEntRef(entref))
    {
        int entity = EntRefToEntIndex(entref);
        if (entity>0 && IsValidEntity(entity)) return Plugin_Stop;
    }
    int cost = pack.ReadCell();
    int gender = pack.ReadCell();
    int health = pack.ReadCell();
    int max_health = pack.ReadCell();
    if (health<max_health) cost = 0; // was not refunded in OnEntityDestroyed
    else if (cost<0)
    {
        cost = calculate_infected_cost(gender);
        if (cost<0) return Plugin_Stop;
    }
    if (cost>0 && bank<cost) return Plugin_Stop;
    int zombie = CreateEntityByName("infected");
    if (!IsEntitySafe(zombie)) return Plugin_Stop;
    int sequence = pack.ReadCell();
    static float vOrigin[3], vAngles[3];
    static char sModelName[PLATFORM_MAX_PATH];
    pack.ReadCellArray(vOrigin,3);
    pack.ReadCellArray(vAngles,3);
    pack.ReadString(sModelName,PLATFORM_MAX_PATH);
    SetEntityModel(zombie,sModelName);
    TeleportEntity(zombie,vOrigin,vAngles,NULL_VECTOR);
    DispatchSpawn(zombie);
    //SetEntProp(zombie,Prop_Data,"m_iHealth",health);
    SetEntityHealth(zombie,health);
    SetEntProp(zombie,Prop_Data,"m_iMaxHealth",max_health);
    if (cost>0) bank -= cost;
    if (g_hCursed.BoolValue)
    {
        SetEntPropFloat(zombie,Prop_Send,"m_flModelScale",GetRandomFloat(0.5,2.0)); 
        ChangeEdictState(zombie);
    }
    DispatchKeyValue(zombie, "targetname", "zm_unit");
    SET_TRANSMIT_ALWAYS(zombie);
    g_iCostList[zombie] = cost;
    if (gender==TYPE_FALLEN) SDKHook(zombie, SDKHook_OnTakeDamage, Fallen_OnTakeDamage);
    register_live_zombie(ZOMBIECLASS_COMMON);
    SetEntProp(zombie,Prop_Send,"m_nSequence",sequence);
    return Plugin_Stop;
}


stock void FinaleStarted()
{
    
    Address DirectorPointer = L4D_GetPointer(POINTER_DIRECTOR);
    if (DirectorPointer!=Address_Null)
    {
        TheDirector = CDirector(DirectorPointer);
        g_bDirectorPointerValid = true;
        RequestFrame(OnFinaleFrame);
    }
    else g_bDirectorPointerValid = false;

//     if (!g_DHook_AcceptInput) return;
//     int entity = -1;
//    	while ((entity = FindEntityByClassname(entity, "trigger_finale")) != -1)
//    	{	
//    		LogMessage("trigger_finale %d -> DHook_Finale_AcceptInput", entity);
//         DHookEntity(g_DHook_AcceptInput, false, entity, INVALID_FUNCTION, DHook_Finale_AcceptInput);
//    	}
//     entity = -1;
//     while ((entity = FindEntityByClassname(entity, "finale_trigger")) != -1)
//    	{	
//    		LogMessage("finale_trigger %d -> DHook_Finale_AcceptInput", entity);
//         DHookEntity(g_DHook_AcceptInput, false, entity, INVALID_FUNCTION, DHook_Finale_AcceptInput);
//    	}
//     entity = -1;
//     while ((entity = FindEntityByClassname(entity, "info_director")) != -1)
//    	{	
//    		LogMessage("info_director %d -> DHook_Director_Finale_AcceptInput", entity);
//         DHookEntity(g_DHook_AcceptInput, false, entity, INVALID_FUNCTION, DHook_Director_Finale_AcceptInput);
//    	}
}

bool g_bForceFinaleOverride;

MRESReturn DHook_Finale_AcceptInput(int pThis, DHookReturn hReturn, DHookParam hParams)
{
	if (!g_bCvarAllow || zm_stage!=ZM_STARTED) return MRES_Ignored;
    static char inputName[32];
	hParams.GetString(1, inputName, sizeof(inputName));
    if (!ZM_finale_announced && !L4D_IsSurvivalMode())
    {
        if (strcmp(inputName,"ForceFinaleStart",false)==0 && !g_bForceFinaleOverride)
        {
            if (g_iFinaleState!=FINALE_STATE_SECONDUSE && live_zombie_arr[ZOMBIECLASS_COMMON]>0 && any_infected_idle())
            {
                infected_panic(); // force all infected to rush
                //RequestFrame(ForceFinaleStart,EntIndexToEntRef(pThis)); // start finale after infected are rushing so they don't get culled
                CreateTimer(0.5,Timer_ForceFinaleStart,EntIndexToEntRef(pThis),TIMER_FLAG_NO_MAPCHANGE);
                g_iFinaleState = FINALE_STATE_SECONDUSE;
            }
            if (g_iFinaleState==FINALE_STATE_SECONDUSE)
            {
                DHookSetReturn(hReturn,false);
                //LogMessage("trigger_finale MRES_Supercede input %s", inputName);
                return MRES_Supercede;
            }
        }
        if (g_iFinaleState==FINALE_STATE_DISABLED && strcmp(inputName,"Enable",false)==0)
        {
            g_iFinaleState = FINALE_STATE_ENABLED;
        }
    }
    //LogMessage("trigger_finale MRES_Ignored input %s", inputName);
	return MRES_Ignored;
}

// Check if any infected is not in mob rush state
stock bool any_infected_idle()
{
    int entity = -1;
    while( (entity = FindEntityByClassname(entity, "infected")) != INVALID_ENT_REFERENCE )
    {
        if (GetEntProp(entity,Prop_Send,"m_mobRush")<=0) return true;
    }
    return false;
}

Action OnFinaleUse(int entity, int activator, int caller, UseType type, float value)
{
    if (!g_bCvarAllow || zm_stage!=ZM_STARTED) return Plugin_Continue;
    if (ZM_finale_announced || L4D_IsSurvivalMode() || g_iFinaleState==FINALE_STATE_DISABLED) return Plugin_Continue;
    if (g_iFinaleState==FINALE_STATE_ENABLED && IsValidClient(activator) && GetClientTeam(activator)==TEAM_SURVIVOR)
    {
        if (live_zombie_arr[ZOMBIECLASS_COMMON]>0 && any_infected_idle())
        {
            infected_panic(); // force all infected to rush
            //RequestFrame(ForceFinaleStart,EntIndexToEntRef(entity)); // start finale after infected are rushing so they don't get culled
            CreateTimer(0.5,Timer_ForceFinaleStart,EntIndexToEntRef(entity),TIMER_FLAG_NO_MAPCHANGE);
            g_iFinaleState = FINALE_STATE_SECONDUSE;
        }
    }
    if (g_iFinaleState==FINALE_STATE_SECONDUSE)
    {
        //LogMessage("OnFinaleUse %d %d Handled", entity, activator);
        return Plugin_Handled;
    }
    //LogMessage("OnFinaleUse %d %d Continue", entity, activator);
    return Plugin_Continue;
}

// MRESReturn DHook_Director_Finale_AcceptInput(int pThis, DHookReturn hReturn, DHookParam hParams)
// {
// 	static char inputName[32];
// 	hParams.GetString(1, inputName, sizeof(inputName));
//     LogMessage("info_director MRES_Ignored input %s", inputName);
// 	return MRES_Ignored;
// }

Action Timer_ForceFinaleStart(Handle timer, int entref = INVALID_ENT_REFERENCE)
{
    if (!g_bCvarAllow || ZM_finale_announced || zm_stage!=ZM_STARTED || L4D_IsSurvivalMode()) return Plugin_Stop;
    //LogMessage("Timer_ForceFinaleStart");
    if (live_zombie_arr[ZOMBIECLASS_COMMON]>0 && any_infected_idle())
    {
        infected_panic(); // force all infected to rush
        //RequestFrame(ForceFinaleStart); // start finale after infected are rushing so they don't get culled
        CreateTimer(0.1,Timer_ForceFinaleStart,entref,TIMER_FLAG_NO_MAPCHANGE);
        return Plugin_Stop;
    }
    int entity = -1;
    if (IsValidEntRef(entref)) entity = EntRefToEntIndex(entref);
    if (entity<=0 || !IsValidEntity(entity))
    {
        while ((entity = FindEntityByClassname(entity, "trigger_finale")) != -1)
        {	
            break;
        }
        LogMessage("WARNING: ForceFinaleStart swapped to %d", entity);
    }
    if (IsValidEntity(entity))
    {
        g_bForceFinaleOverride = true;
        AcceptEntityInput(entity, "ForceFinaleStart");
        //if (!L4D_AreAllSurvivorsInFinaleArea()) AcceptEntityInput(entity, "Use"); // forces finale to start
        AcceptEntityInput(entity, "Use"); // forces finale to start
        g_bForceFinaleOverride = false;
        return Plugin_Stop;
    }
    LogMessage("WARNING: ForceFinaleStart failed");
    return Plugin_Stop;
}

// stock void AdvanceFinaleState()
// {
//     int entity = -1;
//    	while ((entity = FindEntityByClassname(entity, "trigger_finale")) != -1)
//    	{	
//    		AcceptEntityInput(entity, "AdvanceFinaleState");
//    	}
// }

// Enforce Tank count in Director memory to prevent ZMControlSI on Tanks from advancing Finale stage.
stock void OnFinaleFrame(const bool once = false)
{
    if (!g_bCvarAllow || zm_stage!=ZM_STARTED || !ZM_finale_announced || !g_bDirectorPointerValid) return;
    if (TheDirector.m_iTankCount != live_zombie_arr[ZOMBIECLASS_TANK] && live_zombie_arr[ZOMBIECLASS_TANK]>0)
    {
        TheDirector.m_iTankCount = live_zombie_arr[ZOMBIECLASS_TANK];
        //LogMessage("Set m_iTankCount %d", TheDirector.m_iTankCount);
    }
    if (!once) RequestFrame(OnFinaleFrame);
}