///////////////////////////////////////
#if defined _zm_items_included
 #endinput
#endif
#define _zm_items_included
///////////////////////////////////////

// Common Infected Dropped Item Monitor (physics anti-spam)

#define MAX_FALLEN_ITEMS 10 // delete old items if there are more than this count

#define INDEX_MOLOTOV 0
#define INDEX_PIPE 1
#define INDEX_PILLS 2
#define INDEX_MEDKIT 3
#define INDEX_ADRENALINE 4
#define INDEX_JAR 5
#define INDEX_TONFA 6

ArrayList g_hFallenItems[INDEX_TONFA+1];

// Called inside OnEntityCreated. Wait for entity to fully initialize
stock void RegisterFallenItem(const int entity)
{
    CreateTimer(0.1,Timer_CheckFallenItem,EntIndexToEntRef(entity),TIMER_FLAG_NO_MAPCHANGE);
}

// Call on plugin start, plugin end, map end, map start, round start
stock void ResetFallenItems()
{
    for (int i = 0; i < sizeof(g_hFallenItems); i++)
    {
        if (g_hFallenItems[i]==null) g_hFallenItems[i] = new ArrayList();
        else g_hFallenItems[i].Clear();
    }
}

stock void AddFallenItem(const int index, const int new_entref)
{
    if (g_hFallenItems[index].Length>=MAX_FALLEN_ITEMS)
    {
        static int entref,entity;
        static bool valid;
        // Validate stored entrefs
        for (int i = 0; i < g_hFallenItems[index].Length; i++)
        {
            entref = g_hFallenItems[index].Get(i);
            valid = IsValidEntRef(entref);
            if (valid)
            {
                entity = EntRefToEntIndex(entref);
                valid = entity>0 && IsValidEntity(entity);
            }
            if (!valid)
            {
                g_hFallenItems[index].Erase(i);
                break;
            }
        }
        // If item limit reached -> delete first entity and add new one to end of array
        if (valid)
        {
            entref = g_hFallenItems[index].Get(0);
            AcceptEntityInput(entref,"Kill");
            g_hFallenItems[index].Erase(0);
            //LogMessage("AddFallenItem killed %d", entref);
        }
    }
    // Add new item to end of array
    g_hFallenItems[index].Push(new_entref);
    SetEntProp(new_entref, Prop_Send, "m_CollisionGroup", 2); // COLLISION_GROUP_DEBRIS_TRIGGER
    // SDKHook(new_entref, SDKHook_OnTakeDamage, OnTakeDamageFallenItem); // prevent push
}

// Process fallen item
Action Timer_CheckFallenItem(Handle timer, int entref)
{
    if (!g_bCvarAllow || zm_stage<ZM_PREP || zm_stage>=ZM_END || !IsValidEntRef(entref)) return Plugin_Stop;
    int entity = EntRefToEntIndex(entref);
    // Ignore invalid entities
    if (entity<=0 || !IsValidEntity(entity)) return Plugin_Stop;
    // Ignore entities with an owner or parent
    int parent = GetEntPropEnt(entity, Prop_Send, "m_hOwnerEntity");
    if (parent<=0 || !IsValidEntity(parent)) parent = L4D_EntityParent(entity);
    if (parent>0 && IsValidEntity(parent)) return Plugin_Stop;
    // Ignore named entities
    static char targetName[2];
    GetEntPropString(entity, Prop_Data, "m_iName", targetName, sizeof(targetName));
    if (targetName[0]!=0) return Plugin_Stop;
    // Ignore entities that don't move
    int movetype = GetEntityMoveType(entity);
    if (movetype!=6) return Plugin_Stop; // 6 -> MOVETYPE_VPHYSICS
    // Accept only whitelisted classnames
    static char classname[32];
    GetEntityClassname(entity,classname,sizeof(classname));
    //LogMessage("Timer_CheckFallenItem %d %s movetype %d", entity, classname, movetype);
    int index = GetFallenItemIndex(classname,entity);
    if (index<0) return Plugin_Stop;
    AddFallenItem(index,entref);
    return Plugin_Stop;
}

stock int GetFallenItemIndex(const char[] classname, const int entity = -1)
{
    if (strncmp(classname,"weapon",6,false)!=0) return -1;
    switch (classname[7])
    {
        case 'm':
        {
            if (strcmp(classname,"weapon_molotov",false)==0) return INDEX_MOLOTOV;
            else if (strcmp(classname,"weapon_melee",false)==0)
            {
                if (entity<=0) return INDEX_TONFA;
                static char sModelName[64];
                GetEntPropString(entity, Prop_Data, "m_ModelName", sModelName, sizeof(sModelName));
                //LogMessage("GetFallenItemIndex weapon_melee %s", sModelName);
                //if (entity<0) return INDEX_TONFA;
                //static char scriptName[8];
                //GetEntPropString(entity, Prop_Data, "m_strMapSetScriptName", scriptName, sizeof(scriptName));
                //LogMessage("GetFallenItemIndex weapon_melee %s", scriptName);
                //if (strcmp(scriptName,"tonfa",false)==0) return INDEX_TONFA;
                if (StrContains(sModelName,"tonfa",false)>=0) return INDEX_TONFA;
            }
        }
        case 'p':
        {
            if (strcmp(classname,"weapon_pipe_bomb",false)==0) return INDEX_PIPE;
            else if (strcmp(classname,"weapon_pain_pills",false)==0) return INDEX_PILLS;
        }
        case 'f':
        {
            if (strcmp(classname,"weapon_first_aid_kit",false)==0) return INDEX_MEDKIT;
        }
        case 'a':
        {
            if (strcmp(classname,"weapon_adrenaline",false)==0) return INDEX_ADRENALINE;
        }
        case 'v':
        {
            if (strcmp(classname,"weapon_vomitjar",false)==0) return INDEX_JAR;
        }
    }
    return -1;
}

// // Prevent dropped items from being pushed and damaged
// Action OnTakeDamageFallenItem(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3])
// {
//    if (!g_bCvarAllow || zm_stage>=ZM_END) return Plugin_Continue;
//    damage = 0.0;
//    ScaleVector(damageForce,0.0);
//    return Plugin_Handled;
// }