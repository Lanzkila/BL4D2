// Generated from E/Explosive Cars.sp at 0040dc669c977f84df559e19ff4f55239238870a
// Kirin Menu Part 2: all module symbols prefixed to avoid cross-module conflicts.






#define KME_PLUGIN_VERSION "1.0"
#define KME_MAX_TRACKED_ENTITIES 4096

static const char KME_CAR_MODELS[][] =
{
    "models/props_vehicles/airport_baggage_tractor.mdl",
    "models/props_vehicles/airport_catering_truck.mdl",
    "models/props_vehicles/airport_fuel_truck.mdl",
    "models/props_vehicles/ambulance.mdl",
    "models/props_vehicles/army_truck.mdl",
    "models/props_vehicles/car001a_hatchback.mdl",
    "models/props_vehicles/car001a_phy.mdl",
    "models/props_vehicles/car001b_hatchback.mdl",
    "models/props_vehicles/car001b_phy.mdl",
    "models/props_vehicles/car002a.mdl",
    "models/props_vehicles/car002a_physics.mdl",
    "models/props_vehicles/car002b.mdl",
    "models/props_vehicles/car002b_physics.mdl",
    "models/props_vehicles/car003a.mdl",
    "models/props_vehicles/car003a_physics.mdl",
    "models/props_vehicles/car003b.mdl",
    "models/props_vehicles/car003b_physics.mdl",
    "models/props_vehicles/car004a.mdl",
    "models/props_vehicles/car004a_physics.mdl",
    "models/props_vehicles/car004b.mdl",
    "models/props_vehicles/car005a.mdl",
    "models/props_vehicles/car005a_physics.mdl",
    "models/props_vehicles/car005b.mdl",
    "models/props_vehicles/cara_69sedan.mdl",
    "models/props_vehicles/cara_82hatchback.mdl",
    "models/props_vehicles/cara_82hatchback_wrecked.mdl",
    "models/props_vehicles/cara_84sedan.mdl",
    "models/props_vehicles/cara_95sedan.mdl",
    "models/props_vehicles/cara_95sedan_wrecked.mdl",
    "models/props_vehicles/cement_truck01.mdl",
    "models/props_vehicles/deliveryvan.mdl",
    "models/props_vehicles/flatnose_truck.mdl",
    "models/props_vehicles/flatnose_truck_wrecked.mdl",
    "models/props_vehicles/flatnose_truck_wrecked_propercollision.mdl",
    "models/props_vehicles/longnose_truck.mdl",
    "models/props_vehicles/news_van.mdl",
    "models/props_vehicles/pickup_4x4.mdl",
    "models/props_vehicles/pickup_dually.mdl",
    "models/props_vehicles/pickup_regcab.mdl",
    "models/props_vehicles/pickup_truck_78.mdl",
    "models/props_vehicles/pickup_truck_2004.mdl",
    "models/props_vehicles/police_car.mdl",
    "models/props_vehicles/police_car_city.mdl",
    "models/props_vehicles/police_car_lights_on.mdl",
    "models/props_vehicles/police_car_opentrunk.mdl",
    "models/props_vehicles/police_car_rural.mdl",
    "models/props_vehicles/semi_truck3.mdl",
    "models/props_vehicles/suv_2001.mdl",
    "models/props_vehicles/taxi_cab.mdl",
    "models/props_vehicles/taxi_city.mdl",
    "models/props_vehicles/taxi_rural.mdl",
    "models/props_vehicles/truck001a.mdl",
    "models/props_vehicles/truck002a_cab.mdl",
    "models/props_vehicles/truck003a.mdl",
    "models/props_vehicles/utility_truck.mdl",
    "models/props_vehicles/van.mdl",
    "models/props_vehicles/van001a.mdl",
    "models/props_vehicles/van001a_physics.mdl",
    "models/props_vehicles/zapastl.mdl",
    "models/props_vehicles/zapastl_static.mdl"
};



ConVar KME_g_cvEnable;
ConVar KME_g_cvHealth;
ConVar KME_g_cvMagnitude;
ConVar KME_g_cvRadius;
ConVar KME_g_cvGlow;
ConVar KME_g_cvGlowRange;
ConVar KME_g_cvParticles;
ConVar KME_g_cvAutoExplode;
ConVar KME_g_cvAutoTime;
ConVar KME_g_cvPanic;
ConVar KME_g_cvPanicChance;
ConVar KME_g_cvChat;
ConVar KME_g_cvPushPlayers;
ConVar KME_g_cvPushCars;
ConVar KME_g_cvAfterFire;

bool KME_g_bTracked[KME_MAX_TRACKED_ENTITIES];
bool KME_g_bExploded[KME_MAX_TRACKED_ENTITIES];
int KME_g_iDamage[KME_MAX_TRACKED_ENTITIES];
int KME_g_iStage[KME_MAX_TRACKED_ENTITIES];
Handle KME_g_hAutoTimer[KME_MAX_TRACKED_ENTITIES];

public void KME_OnPluginStart()
{
    KME_g_cvEnable      = CreateConVar("kirin_excar_enable", "1", "Enable explosive cars.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvHealth      = CreateConVar("kirin_excar_health", "2500", "Damage required to explode a vehicle.", FCVAR_NOTIFY, true, 1.0);
    KME_g_cvMagnitude   = CreateConVar("kirin_excar_magnitude", "30", "env_explosion magnitude.", FCVAR_NOTIFY, true, 1.0);
    KME_g_cvRadius      = CreateConVar("kirin_excar_radius", "400", "Explosion and push radius.", FCVAR_NOTIFY, true, 1.0);
    KME_g_cvGlow        = CreateConVar("kirin_excar_glow", "1", "Show damage-stage glow.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvGlowRange   = CreateConVar("kirin_excar_glow_range", "500", "Maximum glow range.", FCVAR_NOTIFY, true, 0.0);
    KME_g_cvParticles   = CreateConVar("kirin_excar_particles", "1", "Enable smoke, fire and explosion particles.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvAutoExplode = CreateConVar("kirin_excar_auto_explode", "1", "Auto-explode critically damaged cars.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvAutoTime    = CreateConVar("kirin_excar_auto_time", "30.0", "Seconds before a critical car auto-explodes.", FCVAR_NOTIFY, true, 1.0);
    KME_g_cvPanic       = CreateConVar("kirin_excar_panic", "1", "Allow an explosion to trigger a panic event.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvPanicChance = CreateConVar("kirin_excar_panic_chance", "50", "Panic event chance in percent.", FCVAR_NOTIFY, true, 0.0, true, 100.0);
    KME_g_cvChat        = CreateConVar("kirin_excar_chat", "1", "Announce explosions in chat.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvPushPlayers = CreateConVar("kirin_excar_push_players", "1", "Push nearby living players.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvPushCars    = CreateConVar("kirin_excar_push_car", "1", "Launch physics cars when they explode.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KME_g_cvAfterFire   = CreateConVar("kirin_excar_after_fire", "1", "Create a short ground-fire effect after explosion.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    RegAdminCmd("sm_excar", KME_Command_ExplodeAimedCar, ADMFLAG_CHEATS, "Explode the vehicle under your crosshair.");
    RegAdminCmd("sm_excar_reset", KME_Command_ResetAimedCar, ADMFLAG_CHEATS, "Reset damage on the vehicle under your crosshair.");
    AutoExecConfig(true, "KirinExplosiveCars");

    HookEvent("round_start", KME_Event_RoundStart, EventHookMode_PostNoCopy);
}

public void KME_OnMapStart()
{
    PrecacheSound("ambient/explosions/explode_1.wav", true);
    PrecacheSound("ambient/explosions/explode_2.wav", true);
    PrecacheSound("ambient/explosions/explode_3.wav", true);
    PrecacheSound("ambient/fire/fire_med_loop1.wav", true);
    PrecacheSound("ambient/fire/fire_big_loop1.wav", true);
    PrecacheModel("models/props_junk/propanecanister001a.mdl", true);

    KME_ResetAllTracking();
    CreateTimer(1.0, KME_Timer_ScanExistingEntities, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void KME_OnMapEnd()
{
    KME_ResetAllTracking();
}

public void KME_Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    KME_ResetAllTracking();
    CreateTimer(1.0, KME_Timer_ScanExistingEntities, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void KME_OnEntityCreated(int entity, const char[] classname)
{
    if (entity <= MaxClients || entity >= KME_MAX_TRACKED_ENTITIES)
        return;

    if (StrEqual(classname, "prop_physics", false) ||
        StrEqual(classname, "prop_physics_multiplayer", false) ||
        StrEqual(classname, "prop_dynamic", false) ||
        StrEqual(classname, "prop_dynamic_override", false))
    {
        RequestFrame(KME_Frame_CheckVehicle, EntIndexToEntRef(entity));
    }
}

public void KME_OnEntityDestroyed(int entity)
{
    if (entity > MaxClients && entity < KME_MAX_TRACKED_ENTITIES)
        KME_ClearVehicle(entity);
}

public void KME_Frame_CheckVehicle(any reference)
{
    int entity = EntRefToEntIndex(reference);
    if (entity != INVALID_ENT_REFERENCE)
        KME_TrackVehicle(entity);
}

public Action KME_Timer_ScanExistingEntities(Handle timer)
{
    for (int entity = MaxClients + 1; entity < GetMaxEntities() && entity < KME_MAX_TRACKED_ENTITIES; entity++)
    {
        if (IsValidEntity(entity))
            KME_TrackVehicle(entity);
    }
    return Plugin_Stop;
}

void KME_TrackVehicle(int entity)
{
    if (!KME_g_cvEnable.BoolValue || entity <= MaxClients || entity >= KME_MAX_TRACKED_ENTITIES || KME_g_bTracked[entity])
        return;

    char model[PLATFORM_MAX_PATH];
    GetEntPropString(entity, Prop_Data, "m_ModelName", model, sizeof(model));
    if (!KME_IsVehicleModel(model))
        return;

    KME_g_bTracked[entity] = true;
    KME_g_bExploded[entity] = false;
    KME_g_iDamage[entity] = 0;
    KME_g_iStage[entity] = 0;
    SDKHook(entity, SDKHook_OnTakeDamage, KME_OnVehicleDamaged);
}

bool KME_IsVehicleModel(const char[] model)
{
    for (int i = 0; i < sizeof(KME_CAR_MODELS); i++)
    {
        if (StrEqual(model, KME_CAR_MODELS[i], false))
            return true;
    }
    return false;
}

public Action KME_OnVehicleDamaged(int victim, int &attacker, int &inflictor, float &damage, int &damageType)
{
    if (!KME_g_cvEnable.BoolValue || victim <= MaxClients || victim >= KME_MAX_TRACKED_ENTITIES ||
        !KME_g_bTracked[victim] || KME_g_bExploded[victim] || damage <= 0.0)
        return Plugin_Continue;

    float adjusted = damage * KME_GetDamageMultiplier(attacker, inflictor, damageType);
    if (adjusted < 0.0)
        adjusted = 0.0;

    KME_g_iDamage[victim] += RoundToNearest(adjusted);
    KME_UpdateDamageStage(victim, attacker);
    return Plugin_Continue;
}

float KME_GetDamageMultiplier(int attacker, int inflictor, int damageType)
{
    float multiplier = 1.0;
    char classname[64];

    if (attacker >= 1 && attacker <= MaxClients && IsClientInGame(attacker))
    {
        int weapon = GetEntPropEnt(attacker, Prop_Send, "m_hActiveWeapon");
        if (weapon > MaxClients && IsValidEntity(weapon))
            GetEntityClassname(weapon, classname, sizeof(classname));
    }
    else if (inflictor > 0 && IsValidEntity(inflictor))
    {
        GetEntityClassname(inflictor, classname, sizeof(classname));
    }

    if (StrEqual(classname, "weapon_melee", false)) multiplier *= 0.1;
    else if (StrEqual(classname, "weapon_rifle_m60", false) || StrEqual(classname, "weapon_sniper_awp", false)) multiplier *= 1.5;
    else if (StrEqual(classname, "weapon_grenade_launcher", false)) multiplier *= 10.0;
    else if (StrEqual(classname, "weapon_pipe_bomb", false) || StrEqual(classname, "pipe_bomb_projectile", false)) multiplier *= 50.0;
    else if (StrEqual(classname, "env_explosion", false)) multiplier *= 50.0;
    else if (StrEqual(classname, "prop_minigun_l4d1", false)) multiplier *= 1.0;
    else if (StrEqual(classname, "prop_minigun", false)) multiplier *= 4.0;
    else if (StrEqual(classname, "tank_rock", false) || StrEqual(classname, "weapon_tank_claw", false)) multiplier *= 1.5;

    if ((damageType & DMG_BURN) != 0) multiplier *= 2.0;
    if ((damageType & DMG_BLAST) != 0) multiplier *= 4.0;
    return multiplier;
}

void KME_UpdateDamageStage(int entity, int attacker)
{
    int health = KME_g_cvHealth.IntValue;
    if (KME_g_iDamage[entity] >= health)
    {
        KME_ExplodeVehicle(entity, attacker);
        return;
    }

    int stage = (KME_g_iDamage[entity] * 5) / health;
    if (stage <= KME_g_iStage[entity])
        return;

    KME_g_iStage[entity] = stage;
    switch (stage)
    {
        case 1:
        {
            KME_SetVehicleGlow(entity, 255, 255, 0, false);
            KME_CreateAttachedParticle(entity, "minigun_overheat_smoke", 20.0);
        }
        case 2:
        {
            KME_SetVehicleGlow(entity, 204, 51, 0, false);
            KME_CreateAttachedParticle(entity, "smoke_burning_engine_01", 25.0);
        }
        case 3:
        {
            KME_SetVehicleGlow(entity, 225, 0, 0, false);
            KME_CreateAttachedParticle(entity, "burning_engine_01", 30.0);
            EmitSoundToAll("ambient/fire/fire_med_loop1.wav", entity, SNDCHAN_AUTO, SNDLEVEL_CAR);
        }
        default:
        {
            KME_SetVehicleGlow(entity, 255, 0, 0, true);
            KME_CreateAttachedParticle(entity, "fire_window_hotel2", 35.0);
            EmitSoundToAll("ambient/fire/fire_big_loop1.wav", entity, SNDCHAN_AUTO, SNDLEVEL_CAR);

            if (KME_g_cvAutoExplode.BoolValue && KME_g_hAutoTimer[entity] == null)
                KME_g_hAutoTimer[entity] = CreateTimer(KME_g_cvAutoTime.FloatValue, KME_Timer_AutoExplode, EntIndexToEntRef(entity), TIMER_FLAG_NO_MAPCHANGE);
        }
    }
}

public Action KME_Timer_AutoExplode(Handle timer, any reference)
{
    int entity = EntRefToEntIndex(reference);
    if (entity != INVALID_ENT_REFERENCE && entity < KME_MAX_TRACKED_ENTITIES)
    {
        KME_g_hAutoTimer[entity] = null;
        if (KME_g_bTracked[entity] && !KME_g_bExploded[entity])
            KME_ExplodeVehicle(entity, entity);
    }
    return Plugin_Stop;
}

void KME_ExplodeVehicle(int entity, int attacker)
{
    if (!IsValidEntity(entity) || KME_g_bExploded[entity])
        return;

    KME_g_bExploded[entity] = true;
    if (KME_g_hAutoTimer[entity] != null)
    {
        delete KME_g_hAutoTimer[entity];
        KME_g_hAutoTimer[entity] = null;
    }

    KME_SetVehicleGlow(entity, 0, 0, 0, false, true);
    StopSound(entity, SNDCHAN_AUTO, "ambient/fire/fire_med_loop1.wav");
    StopSound(entity, SNDCHAN_AUTO, "ambient/fire/fire_big_loop1.wav");

    float origin[3];
    GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", origin);

    char sound[PLATFORM_MAX_PATH];
    Format(sound, sizeof(sound), "ambient/explosions/explode_%d.wav", GetRandomInt(1, 3));
    EmitAmbientSound(sound, origin, entity, SNDLEVEL_RAIDSIREN);

    KME_CreateAttachedParticle(entity, "fire_window_hotel2", 60.0);
    if (KME_g_cvParticles.BoolValue)
    {
        KME_CreateParticleAt(origin, "weapon_pipebomb", 5.0);
        KME_CreateParticleAt(origin, "weapon_grenade_explosion", 5.0);
        KME_CreateParticleAt(origin, "explosion_huge_b", 5.0);
        if (KME_g_cvAfterFire.BoolValue)
            KME_CreateParticleAt(origin, "gas_explosion_ground_fire", 2.0);
    }

    KME_CreateExplosionEntity(origin, attacker);
    if (KME_g_cvPushCars.BoolValue)
        KME_LaunchCar(entity);
    if (KME_g_cvPushPlayers.BoolValue)
        KME_PushNearbyPlayers(origin);

    if (KME_g_cvChat.BoolValue)
    {
        if (attacker >= 1 && attacker <= MaxClients && IsClientInGame(attacker))
            PrintToChatAll("\x04[Explosive Car]\x01 Kereta diletupkan oleh \x03%N\x01.", attacker);
        else
            PrintToChatAll("\x04[Explosive Car]\x01 Kereta telah meletup.");
    }

    if (KME_g_cvPanic.BoolValue && GetRandomInt(1, 100) <= KME_g_cvPanicChance.IntValue)
        KME_TriggerPanicEvent();
}

void KME_CreateExplosionEntity(const float origin[3], int attacker)
{
    int explosion = CreateEntityByName("env_explosion");
    if (explosion == -1)
        return;

    char value[16];
    IntToString(KME_g_cvMagnitude.IntValue, value, sizeof(value));
    DispatchKeyValue(explosion, "iMagnitude", value);
    IntToString(KME_g_cvRadius.IntValue, value, sizeof(value));
    DispatchKeyValue(explosion, "iRadiusOverride", value);
    DispatchKeyValue(explosion, "spawnflags", "828");
    DispatchSpawn(explosion);
    TeleportEntity(explosion, origin, NULL_VECTOR, NULL_VECTOR);

    if (attacker > 0 && IsValidEntity(attacker))
    {
        SetEntPropEnt(explosion, Prop_Data, "m_hOwnerEntity", attacker);
        AcceptEntityInput(explosion, "Explode", attacker, attacker);
    }
    else
    {
        AcceptEntityInput(explosion, "Explode");
    }
    AcceptEntityInput(explosion, "Kill");
}

void KME_LaunchCar(int entity)
{
    MoveType type = GetEntityMoveType(entity);
    if (type != MOVETYPE_VPHYSICS)
        return;

    float velocity[3];
    velocity[0] = GetRandomFloat(-150.0, 150.0);
    velocity[1] = GetRandomFloat(-150.0, 150.0);
    velocity[2] = GetRandomFloat(100.0, 250.0);
    TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
}

void KME_PushNearbyPlayers(const float origin[3])
{
    float radius = KME_g_cvRadius.FloatValue;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client))
            continue;

        float position[3];
        GetClientAbsOrigin(client, position);
        float distance = GetVectorDistance(origin, position);
        if (distance > radius || distance < 1.0)
            continue;

        float velocity[3];
        MakeVectorFromPoints(origin, position, velocity);
        NormalizeVector(velocity, velocity);
        ScaleVector(velocity, 360.0 * (1.0 - distance / radius) + 120.0);
        velocity[2] += 180.0;
        TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
    }
}

void KME_TriggerPanicEvent()
{
    int director = FindEntityByClassname(-1, "info_director");
    bool temporary = false;
    if (director == -1)
    {
        director = CreateEntityByName("info_director");
        if (director == -1)
            return;
        DispatchSpawn(director);
        temporary = true;
    }

    AcceptEntityInput(director, "ForcePanicEvent");
    if (temporary)
        AcceptEntityInput(director, "Kill");

    if (KME_g_cvChat.BoolValue)
        PrintToChatAll("\x04[Explosive Car]\x01 Bunyi letupan telah menarik perhatian infected!");
}

void KME_SetVehicleGlow(int entity, int red, int green, int blue, bool flashing, bool disable = false)
{
    if (!IsValidEntity(entity) || !HasEntProp(entity, Prop_Send, "m_iGlowType"))
        return;

    if (!KME_g_cvGlow.BoolValue || disable)
    {
        SetEntProp(entity, Prop_Send, "m_iGlowType", 0);
        return;
    }

    SetEntProp(entity, Prop_Send, "m_iGlowType", 3);
    SetEntProp(entity, Prop_Send, "m_glowColorOverride", red | (green << 8) | (blue << 16));
    SetEntProp(entity, Prop_Send, "m_nGlowRange", KME_g_cvGlowRange.IntValue);
    if (HasEntProp(entity, Prop_Send, "m_bFlashing"))
        SetEntProp(entity, Prop_Send, "m_bFlashing", flashing ? 1 : 0);
}

void KME_CreateAttachedParticle(int parent, const char[] effect, float lifetime)
{
    if (!KME_g_cvParticles.BoolValue || !IsValidEntity(parent))
        return;

    int particle = CreateEntityByName("info_particle_system");
    if (particle == -1)
        return;

    float origin[3];
    GetEntPropVector(parent, Prop_Data, "m_vecAbsOrigin", origin);
    DispatchKeyValue(particle, "effect_name", effect);
    DispatchSpawn(particle);
    TeleportEntity(particle, origin, NULL_VECTOR, NULL_VECTOR);
    SetVariantString("!activator");
    AcceptEntityInput(particle, "SetParent", parent, particle);
    ActivateEntity(particle);
    AcceptEntityInput(particle, "Start");
    CreateTimer(lifetime, KME_Timer_KillEntity, EntIndexToEntRef(particle), TIMER_FLAG_NO_MAPCHANGE);
}

void KME_CreateParticleAt(const float origin[3], const char[] effect, float lifetime)
{
    int particle = CreateEntityByName("info_particle_system");
    if (particle == -1)
        return;

    DispatchKeyValue(particle, "effect_name", effect);
    DispatchSpawn(particle);
    TeleportEntity(particle, origin, NULL_VECTOR, NULL_VECTOR);
    ActivateEntity(particle);
    AcceptEntityInput(particle, "Start");
    CreateTimer(lifetime, KME_Timer_KillEntity, EntIndexToEntRef(particle), TIMER_FLAG_NO_MAPCHANGE);
}

public Action KME_Timer_KillEntity(Handle timer, any reference)
{
    int entity = EntRefToEntIndex(reference);
    if (entity != INVALID_ENT_REFERENCE)
        AcceptEntityInput(entity, "Kill");
    return Plugin_Stop;
}

public Action KME_Command_ExplodeAimedCar(int client, int args)
{
    if (client <= 0 || !IsClientInGame(client))
        return Plugin_Handled;

    int entity = GetClientAimTarget(client, false);
    if (entity <= MaxClients || entity >= KME_MAX_TRACKED_ENTITIES || !KME_g_bTracked[entity])
    {
        ReplyToCommand(client, "[Explosive Car] Sasaran itu bukan kenderaan yang disokong.");
        return Plugin_Handled;
    }

    KME_ExplodeVehicle(entity, client);
    return Plugin_Handled;
}

public Action KME_Command_ResetAimedCar(int client, int args)
{
    if (client <= 0 || !IsClientInGame(client))
        return Plugin_Handled;

    int entity = GetClientAimTarget(client, false);
    if (entity <= MaxClients || entity >= KME_MAX_TRACKED_ENTITIES || !KME_g_bTracked[entity])
    {
        ReplyToCommand(client, "[Explosive Car] Sasaran itu bukan kenderaan yang disokong.");
        return Plugin_Handled;
    }

    if (KME_g_hAutoTimer[entity] != null)
    {
        delete KME_g_hAutoTimer[entity];
        KME_g_hAutoTimer[entity] = null;
    }
    KME_g_iDamage[entity] = 0;
    KME_g_iStage[entity] = 0;
    KME_g_bExploded[entity] = false;
    KME_SetVehicleGlow(entity, 0, 0, 0, false, true);
    ReplyToCommand(client, "[Explosive Car] Damage kenderaan telah direset.");
    return Plugin_Handled;
}

void KME_ClearVehicle(int entity)
{
    if (KME_g_hAutoTimer[entity] != null)
    {
        delete KME_g_hAutoTimer[entity];
        KME_g_hAutoTimer[entity] = null;
    }
    KME_g_bTracked[entity] = false;
    KME_g_bExploded[entity] = false;
    KME_g_iDamage[entity] = 0;
    KME_g_iStage[entity] = 0;
}

void KME_ResetAllTracking()
{
    for (int entity = MaxClients + 1; entity < KME_MAX_TRACKED_ENTITIES; entity++)
        KME_ClearVehicle(entity);
}
