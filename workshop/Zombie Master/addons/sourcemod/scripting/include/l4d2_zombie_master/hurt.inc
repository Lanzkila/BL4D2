///////////////////////////////////////
#if defined _zm_hurt_included
 #endinput
#endif
#define _zm_hurt_included
///////////////////////////////////////

bool g_bHurtUpdateQueued;
ArrayList g_DataHurt;
float g_vHurtMins[3], g_vHurtMaxs[3]; // bounding box of all hurt entities

#define HURT_TYPE_TRIGGER 0 // networked
#define HURT_TYPE_FIRE 1 // networked
#define HURT_TYPE_POINT 2 // not networked

#define HURT_STATE_OFF_START 0 // Started OFF
#define HURT_STATE_OFF 1 // Confirmed OFF
#define HURT_STATE_ON_START 2 // Started ON
#define HURT_STATE_ON 3 // Confirmed ON
int g_iHurtInput[MAXENTITIES+1] = {HURT_STATE_ON_START,...}; // track AcceptInput on hurt entities (for point_hurt which has no enabled/disabled props)

#define HURT_TIMEOUT 1.0 // how long in GameTime "active" will not be recalculated

enum struct Hurt_Data
{
    int type;
    int entref;
    bool active;
    float t;
    float mins[3];
    float maxs[3];
}

// Check if vector position touches any hurt entity
stock bool IsPointInHurt(const float pos[3])
{
    if (g_DataHurt==null) CacheHurt();
    //float t_eng = GetEngineTime();
    int length = g_DataHurt.Length;
    if (length<=0) return false;
    if (pos_OOB_3D(pos,g_vHurtMins,g_vHurtMaxs))
    {
        //LogMessage("IsPointInHurt false early exit took %.3f ms", (GetEngineTime()-t_eng)*1000.0);
        return false;
    }
    static Hurt_Data data;
    float t = GetGameTime();
    for(int i = 0; i < length; i++)
    {
        g_DataHurt.GetArray(i,data);
        if (length>1 && pos_OOB_3D(pos,data.mins,data.maxs)) continue; // if length==1, already checked in line 41
        int entity = EntRefToEntIndex(data.entref);
        if (entity<=0 || !IsValidEntity(entity))
        {
            //LogMessage("unexpected HurtEntitiesChanged");
            HurtEntitiesChanged();
            continue;
        }
        if (g_iHurtInput[entity]<HURT_STATE_ON_START) continue; // OFF or started OFF
        if ( (t-data.t)>HURT_TIMEOUT ) // Check if data.active needs to be refreshed
        {
            data.active = IsHurtActive(entity,data.type);
            data.t = t;
            g_DataHurt.SetArray(i,data);
        }
        if (!data.active) continue;
        if (data.type==HURT_TYPE_TRIGGER && !IsPosTouchingTrigger(pos,entity)) continue; // inside AABB, now check if we're really touching the brush
        //LogMessage("IsPointInHurt %.1f %.1f %.1f, %d true took %.3f ms", pos[0], pos[1], pos[2], data.entref, (GetEngineTime()-t_eng)*1000.0);
        return true;
    }
    //LogMessage("IsPointInHurt false took %.3f ms", (GetEngineTime()-t_eng)*1000.0);
    return false;
}

// Is given vector position touching the given trigger entity?
stock bool IsPosTouchingTrigger(const float pos[3], const int trigger, const bool return_fail = true)
{
    static float top[3];
    top = pos; top[2] += 100.0;
    TR_TraceHullFilter(pos,top,{-64.0,-64.0,0.0},{64.0,64.0,1.0},0,TraceFilter_HitNothing,trigger,TRACE_ENTITIES_ONLY);
    if (TR_DidHit())
    {
        if (DEBUG) LogMessage("IsPosTouchingTrigger CRITICAL FAILURE");
        return return_fail;
    }
    TR_ClipCurrentRayToEntity(MASK_ALL,trigger);
    return TR_DidHit();
}

bool TraceFilter_HitNothing(int entity, int contentsMask, int data)
{
    return false;
}

// Will this hurt other entities?
stock bool IsHurtActive(const int entity, const int type)
{
    switch (type)
    {
        case HURT_TYPE_TRIGGER:
        {
            if (GetEntProp(entity, Prop_Data, "m_bDisabled")>0) return false;
            return GetEntPropFloat(entity, Prop_Data, "m_flDamage")>0.0;
        }
        case HURT_TYPE_POINT:
        {
            return GetEntProp(entity, Prop_Data, "m_nDamage")>0;
        }
        case HURT_TYPE_FIRE:
        {
            if (GetEntProp(entity, Prop_Data, "m_bEnabled")<=0) return false;
            return GetEntPropFloat(entity, Prop_Data, "m_flDamageScale")>0.0;
        }
        default:
        {
            return false;
        }
    }
}

// Check if pos is out of bounds with respect to mins or maxs
stock bool pos_OOB_3D(const float pos[3], const float mins[3], const float maxs[3])
{
    if (pos[0]<mins[0] || pos[0]>maxs[0]) return true;
    if (pos[1]<mins[1] || pos[1]>maxs[1]) return true;
    if (pos[2]<mins[2] || pos[2]>maxs[2]) return true;
    return false;
}

// Check if class falls under trigger_hurt or point_hurt umbrella
stock int GetHurtClass(const char[] class)
{
    switch (class[0])
    {
        case 's':
        {
            if (strcmp(class,"script_trigger_hurt",false)==0) return HURT_TYPE_TRIGGER;
        }
        case 't':
        {
            if (strncmp(class,"trigger_hurt",12,false)==0) return HURT_TYPE_TRIGGER;
        }
        case 'p':
        {
            if (strcmp(class,"point_hurt",false)==0) return HURT_TYPE_POINT;
        }
        case 'e':
        {
            if (strcmp(class,"env_fire",false)==0) return HURT_TYPE_FIRE;
        }
    }
    return -1;
}

// Invalidate hurt cache
stock void HurtEntitiesChanged(const int entity = -1, const int type = -1)
{
    if (entity>0)
    {
        g_iHurtInput[entity] = HURT_STATE_ON_START; // assume entity is active
        if (type==HURT_TYPE_POINT && IsValidEntity(entity) && g_DHook_AcceptInput)
            DHookEntity(g_DHook_AcceptInput, true, entity, INVALID_FUNCTION, DHook_Hurt_AcceptInput);
    }
    if (g_bHurtUpdateQueued) return;
    RequestFrame(CacheHurt);
    g_bHurtUpdateQueued = true;
}

MRESReturn DHook_Hurt_AcceptInput(int pThis, DHookReturn hReturn, DHookParam hParams)
{
    static char inputName[32];
	hParams.GetString(1, inputName, sizeof(inputName));
    //LogMessage("Hurt %d AcceptInput %s", pThis, inputName);
    switch (CharToLower(inputName[0]))
    {
        case 't':
        {
            if (strcmp(inputName,"TurnOn",false)==0) g_iHurtInput[pThis] = HURT_STATE_ON;
            else if (strcmp(inputName,"TurnOff",false)==0) g_iHurtInput[pThis] = HURT_STATE_OFF;
        }
        case 'e':
        {
            if (strcmp(inputName,"Enable",false)==0) g_iHurtInput[pThis] = HURT_STATE_ON;
        }
        case 'd':
        {
            if (strcmp(inputName,"Disable",false)==0) g_iHurtInput[pThis] = HURT_STATE_OFF;
        }
    }
	return MRES_Ignored;
}

// Cache hurt entities
stock void CacheHurt()
{
    static float t;
    if (DEBUG)
    {
        t = GetEngineTime();
    }
    CacheHurtCleanup();
    g_DataHurt = new ArrayList(sizeof(Hurt_Data));
    static Hurt_Data hurt_data;
    int count_trigger, count_point, count_fire, count_skipped;

    // // Index method -- 0.885 ms on c1m1 // //
    // static char class[32];
    // static int type;
    // for(int i=(MaxClients+1); i<=MAXENTITIES; i++)
    // {
    //     if (!IsValidEntity(i)) continue;
    //     GetEntityClassname(i,class,sizeof(class));
    //     type = GetHurtClass(class);
    //     if (type<0) continue;
    //     if (!Populate_Hurt_Data(i,type,hurt_data))
    //     {
    //         count_skipped += 1;
    //         continue;
    //     }
    //     g_DataHurt.PushArray(hurt_data);
    //     if (type==HURT_TYPE_TRIGGER) count_trigger += 1;
    //     else count_point += 1;
    // }

    // // FindEntityByClassname method -- 0.305 ms on c1m1 // //
    int entity = -1;
   	while ((entity = FindEntityByClassname(entity, "trigger_hurt")) != -1)
   	{	
        if (!Populate_Hurt_Data(entity,HURT_TYPE_TRIGGER,hurt_data))
        {
            count_skipped += 1;
            continue;
        }
        g_DataHurt.PushArray(hurt_data);
        count_trigger += 1;
   	}
    entity = -1;
   	while ((entity = FindEntityByClassname(entity, "script_trigger_hurt")) != -1)
   	{	
        if (!Populate_Hurt_Data(entity,HURT_TYPE_TRIGGER,hurt_data))
        {
            count_skipped += 1;
            continue;
        }
        g_DataHurt.PushArray(hurt_data);
        count_trigger += 1;
   	}
    entity = -1;
   	while ((entity = FindEntityByClassname(entity, "trigger_hurt_ghost")) != -1)
   	{	
        if (!Populate_Hurt_Data(entity,HURT_TYPE_TRIGGER,hurt_data))
        {
            count_skipped += 1;
            continue;
        }
        g_DataHurt.PushArray(hurt_data);
        count_trigger += 1;
   	}
    entity = -1;
    while ((entity = FindEntityByClassname(entity, "env_fire")) != -1)
   	{	
   		if (!Populate_Hurt_Data(entity,HURT_TYPE_FIRE,hurt_data))
        {
            count_skipped += 1;
            continue;
        }
        g_DataHurt.PushArray(hurt_data);
        count_fire += 1;
   	}
    entity = -1;
    while ((entity = FindEntityByClassname(entity, "point_hurt")) != -1)
   	{	
   		if (!Populate_Hurt_Data(entity,HURT_TYPE_POINT,hurt_data))
        {
            count_skipped += 1;
            continue;
        }
        g_DataHurt.PushArray(hurt_data);
        count_point += 1;
   	}

    if (DEBUG)
    {
        LogMessage("CacheHurt trigger_hurt %d point_hurt %d env_fire %d skipped %d, %.3f ms", count_trigger, count_point, count_fire, count_skipped, (GetEngineTime()-t)*1000.0);
        if (g_DataHurt.Length>0)
        {
            LogMessage("total mins %.1f %.1f %.1f", g_vHurtMins[0], g_vHurtMins[1], g_vHurtMins[2]);
            LogMessage("total maxs %.1f %.1f %.1f", g_vHurtMaxs[0], g_vHurtMaxs[1], g_vHurtMaxs[2]);
        }
    }
}

// Populate data and return true, or return false on failure.
stock bool Populate_Hurt_Data(const int entity, const int type, Hurt_Data data)
{
    //LogMessage("Populate_Hurt_Data %d %d", entity, type);
    int parent = L4D_EntityParent(entity);
    if (parent>0 && IsValidEntity(parent)) return false; // ignore expensive non-static (parented) entities
    static float center[3];
    switch (type)
    {
        case HURT_TYPE_POINT:
        {
            static char target[2];
            GetEntPropString(entity,Prop_Data,"m_strTarget",target,sizeof(target));
            if (target[0] != 0) return false; // only specific targetname can receive damage
            GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", center);
            float radius = GetEntPropFloat(entity, Prop_Data, "m_flRadius");
            data.mins[0] = -radius; data.mins[1] = -radius; data.mins[2] = -radius;
            data.maxs[0] = radius; data.maxs[1] = radius; data.maxs[2] = radius;
            // Check "Start On" spawnflag if no inputs fired yet
            if (g_iHurtInput[entity]==HURT_STATE_OFF_START || g_iHurtInput[entity]==HURT_STATE_ON_START)
            {
                int spawnflags = GetEntProp(entity, Prop_Data, "m_spawnflags");
                g_iHurtInput[entity] = (spawnflags&1)>0 ? HURT_STATE_ON_START : HURT_STATE_OFF_START;
            }
        }
        case HURT_TYPE_TRIGGER:
        {
            // Check spawnflags to see if infected team will be targeted
            int spawnflags = GetEntProp(entity, Prop_Send, "m_spawnflags");
            if ( (spawnflags&64)<=0 && (spawnflags&1)<=0 && (spawnflags&2)<=0 ) return false; // Everything 64, Clients 1, NPCs 2
            
            // Check filter_* to see if any client on infected team, witch or infected will be targeted
            int filter = GetEntPropEnt(entity,Prop_Data,"m_hFilter");
            //LogMessage("HURT_TYPE_TRIGGER %d spawnflags %d filter %d model %d team %d filtername %s", entity, spawnflags, filter, model, team, filterName);
            if (!FilterTargetsInfected(filter)) return false;
            
            GetEntPropVector(entity, Prop_Send, "m_vecOrigin",center);
            GetEntPropVector(entity, Prop_Send, "m_vecMins", data.mins);
            GetEntPropVector(entity, Prop_Send, "m_vecMaxs", data.maxs);
        }
        case HURT_TYPE_FIRE:
        {
            GetEntPropVector(entity, Prop_Send, "m_vecOrigin",center);
            GetEntPropVector(entity, Prop_Send, "m_vecMins", data.mins);
            GetEntPropVector(entity, Prop_Send, "m_vecMaxs", data.maxs);
        }
        default:
        {
            return false;
        }
    }
    data.mins[0] -= 32.0; data.mins[1] -= 32.0; data.mins[2] -= 80.0; 
    data.maxs[0] += 32.0; data.maxs[1] += 32.0; data.maxs[2] += 4.0; 
    AddVectors(center,data.mins,data.mins);
    AddVectors(center,data.maxs,data.maxs);
    data.type = type;
    data.entref = EntIndexToEntRef(entity);
    data.t = GetGameTime();
    //g_bHurtThink[entity] = true;
    data.active = IsHurtActive(entity,type);
    UpdateGlobalHurtBounds(data.mins,data.maxs);
    //LogMessage("%d %d %d mins %f %f %f", data.type, entity, data.entref , data.mins[0], data.mins[1], data.mins[2]);
    //LogMessage("%d %d %d maxs %f %f %f", data.type, entity, data.entref , data.maxs[0], data.maxs[1], data.maxs[2]);
    //g_bHurtThink[entity] = false;
    //SDKHook(entity, SDKHook_ThinkPost, OnPostThinkHurt);
    return true;
}

// void OnPostThinkHurt(int entity)
// {
//     //LogMessage("OnPostThinkHurt %d", entity);
//     g_bHurtThink[entity] = true;
//     SDKUnhook(entity, SDKHook_ThinkPost, OnPostThinkHurt);
// }

// Add new mins and maxs to global hurt bounds
stock void UpdateGlobalHurtBounds(const float mins[3], const float maxs[3])
{
    if (g_DataHurt==null || g_DataHurt.Length<=0)
    {
        g_vHurtMins = mins;
        g_vHurtMaxs = maxs;
        return;
    }
    
    if (mins[0]<g_vHurtMins[0]) g_vHurtMins[0] = mins[0];
    if (mins[1]<g_vHurtMins[1]) g_vHurtMins[1] = mins[1];
    if (mins[2]<g_vHurtMins[2]) g_vHurtMins[2] = mins[2];

    if (maxs[0]>g_vHurtMaxs[0]) g_vHurtMaxs[0] = maxs[0];
    if (maxs[1]>g_vHurtMaxs[1]) g_vHurtMaxs[1] = maxs[1];
    if (maxs[2]>g_vHurtMaxs[2]) g_vHurtMaxs[2] = maxs[2];
}

// A filter is a gate. If the filter condition matches, the action is allowed (or blocked, if inverted).

// Does filter_* allow to pass any client on infected team, witch or infected?
stock bool FilterTargetsInfected(const int filter)
{
    if (filter==-1 || !IsValidEntity(filter)) return true;
    
    static char class[32];
    GetEntityClassname(filter, class, sizeof(class));
    if (class[0] != 'f') return true;
    
    bool negated = GetEntProp(filter, Prop_Data, "m_bNegated")>0; // if negated: specified criteria fails, others pass. if not negated: specified critera pass, others fail.
    //LogMessage("FilterTargetsInfected %d %s negated %d", filter, class, negated);
    
    switch (class[7])
    {
        case 'a':
        {
            switch (class[17])
            {
                case 'c':
                {
                    if (strcmp(class, "filter_activator_class", false) == 0)
                    {
                        if (negated) return true; // if negated, one class may be ignored but others will get damaged.
                        static char class_filter[32];
                        GetEntPropString(filter, Prop_Data, "m_iFilterClass", class_filter, sizeof(class_filter));
                        if (strcmp(class_filter,"infected",false)==0 || strcmp(class_filter,"witch",false)==0 || strcmp(class_filter,"player",false)==0)
                        {
                            return true;
                        }
                        return false;
                    }
                    // if (strcmp(class, "filter_activator_context", false) == 0)
                    // {
                    //     // - m_iFilterContext (Offset 1120) (Save|Key)(4 Bytes) - ResponseContext
                    //     return true;
                    // }
                }
                // case 'i':
                // {
                //     if (strcmp(class, "filter_activator_infected_class", false) == 0)
                //     {
                //         // - m_iFilterInfectedClass (Offset 1120) (Save|Key)(4 Bytes) - filterinfectedclass
                //         return true;
                //     }
                // }
                case 'm':
                {
                    if (strcmp(class, "filter_activator_model", false))
                    {
                        if (negated) return true; // one specific model is ignored but others will receive damage
                        static char model[PLATFORM_MAX_PATH];
                        GetEntPropString(filter, Prop_Data, "m_iFilterModel", model, sizeof(model));
                        if (StrContains(model,"infected",false)>=0) return true;
                        return false;
                    }
                    // if (strcmp(class, "filter_activator_mass_greater", false)==0)
                    // {
                    //     // - m_fFilterMass (Offset 1120) (Save|Key)(4 Bytes) - filtermass
                    //     return true;
                    // }
                }
                case 'n':
                {
                    if (strcmp(class, "filter_activator_name", false) == 0)
                    {
                        if (negated) return true;
                        static char targetname[16];
                        GetEntPropString(filter, Prop_Data, "m_iFilterName", targetname, sizeof(targetname));
                        if (strcmp(targetname,"!player",false)==0) return true; // targets players
                        return false;
                    }
                }
                case 't':
                {
                    if (strcmp(class, "filter_activator_team", false) == 0)
                    {
                        int team = GetEntProp(filter, Prop_Data, "m_iFilterTeam");
                        //LogMessage("filter_activator_team %d negated %d", team, negated);
                        if (!negated && team==TEAM_INFECTED) return true;
                        else if (negated && team!=TEAM_INFECTED) return true;
                        return false;
                    }
                }
            }
        }
        case 'b':
        {
            if (strcmp(class, "filter_base", false) == 0)
            {
                return !negated; // Every entity is accepted (or rejected, if Negated is set). 
            }
        }
        // case 'd':
        // {
        //     if (strcmp(class, "filter_damage_type", false) == 0)
        //     {
        //         return true; // unclear what this would do
        //     }
        // }
        // case 'e':
        // {
        //     if (strcmp(class, "filter_enemy", false) == 0)
        //     {
        //         return true; // too complicated
        //     }
        // }
        // case 'h':
        // {
        //     if (strcmp(class, "filter_health", false) == 0)
        //     {
        //         return true;
        //     }
        // }
        // case 'm':
        // {
        //     if (strcmp(class, "filter_multi", false) == 0)
        //     {
        //         return true; // too complicated
        //     }
        // }
    }
    return true;
}

stock void CacheHurtCleanup()
{
    delete g_DataHurt;
    g_bHurtUpdateQueued = false;
}