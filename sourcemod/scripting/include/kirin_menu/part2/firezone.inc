// Generated from K/Kirin Firezone.sp at 70b6d2ae5b33c914e190a6a2ced6a4ae135d98b0
// Kirin Menu Part 2: all module symbols prefixed to avoid cross-module conflicts.






#define KMFZ_PLUGIN_VERSION "1.0.10"
#define KMFZ_TEAM_SURVIVOR 2
#define KMFZ_TEAM_INFECTED 3
#define KMFZ_ZOMBIECLASS_SMOKER 1
#define KMFZ_ZOMBIECLASS_BOOMER 2
#define KMFZ_ZOMBIECLASS_HUNTER 3
#define KMFZ_ZOMBIECLASS_SPITTER 4
#define KMFZ_ZOMBIECLASS_JOCKEY 5
#define KMFZ_ZOMBIECLASS_CHARGER 6
#define KMFZ_ZOMBIECLASS_TANK 8
#define KMFZ_MAX_ZONES 128
#define KMFZ_MAX_ZONE_TYPE 100
#define KMFZ_FIRE_PARTICLES_PER_ZONE 5
#define KMFZ_ZONE_MARKER_MODEL_LIGHT   "models/props_equipment/light_floodlight.mdl"
#define KMFZ_ZONE_MARKER_MODEL_HAZARD  "models/props_fortifications/orange_cone001_reference.mdl"
#define KMFZ_ZONE_MARKER_MODEL_CONTROL "models/props_fortifications/traffic_barrier001.mdl"
#define KMFZ_ZONE_MARKER_MODEL_EVENT   "models/props_fairgrounds/traffic_barrel.mdl"
#define KMFZ_ZONE_DATA_FILE "data/kirin_universal_zones.cfg"
#define KMFZ_INVALID_ZONE_TYPE 0

#define KMFZ_ZONE_FIRE                          1 // DUP SAFEZONE: Safezone overlap: C1 Fire
#define KMFZ_ZONE_ELECTRIC                      2 // DUP SAFEZONE: Safezone overlap: Electric Shock / Electric Fence
#define KMFZ_ZONE_FREEZE                        3 // DUP SAFEZONE: Safezone overlap: C8 Freeze
#define KMFZ_ZONE_NAPALM                        4
#define KMFZ_ZONE_MINE                          5
#define KMFZ_ZONE_POISON_GAS                    6
#define KMFZ_ZONE_REPULSION                     7 // DUP SAFEZONE: Safezone overlap: Push / Gravity Repulse
#define KMFZ_ZONE_BLACK_HOLE                    8 // DUP SAFEZONE: Safezone overlap: Gravity Well
#define KMFZ_ZONE_ANTI_TANK                     9
#define KMFZ_ZONE_DETECTION                     10 // DUP SAFEZONE: Safezone overlap: Threat Scanner
#define KMFZ_ZONE_HEALING                       11 // DUP SAFEZONE: Safezone overlap: Regen / Recovery
#define KMFZ_ZONE_AMMO                          12 // DUP SAFEZONE: Safezone overlap: Unlimited Ammo / Supply
#define KMFZ_ZONE_SHIELD                        13 // DUP SAFEZONE: Safezone overlap: Armor / Damage Shield
#define KMFZ_ZONE_HORDE_DECOY                   14
#define KMFZ_ZONE_TURRET                        15
#define KMFZ_ZONE_AIRSTRIKE                     16
#define KMFZ_ZONE_ESCAPE_PATH                   17
#define KMFZ_ZONE_MANUAL_TRAP                   18
#define KMFZ_ZONE_MULTI_PHASE                   19
#define KMFZ_ZONE_RANDOM_DEFENCE                20 // DUP SAFEZONE: Safezone overlap: Saved Marks / Auto / Random
#define KMFZ_ZONE_FIRESTORM                     21
#define KMFZ_ZONE_SHOCKWAVE                     22
#define KMFZ_ZONE_SLOWFIELD                     23 // DUP SAFEZONE: Safezone overlap: Slow Field
#define KMFZ_ZONE_SILENCE                       24
#define KMFZ_ZONE_INFECTION                     25
#define KMFZ_ZONE_BERSERK                       26
#define KMFZ_ZONE_WEAKNESS                      27 // DUP SAFEZONE: Safezone overlap: Vulnerability / Weakness
#define KMFZ_ZONE_ANTI_SI                       28
#define KMFZ_ZONE_TANK_SUPPRESSION              29
#define KMFZ_ZONE_WITCH_CONTROL                 30
#define KMFZ_ZONE_RESCUE                        31 // DUP SAFEZONE: Safezone overlap: Rescue Beacon / Rescue Relay
#define KMFZ_ZONE_HOLDOUT                       32
#define KMFZ_ZONE_CAPTURE                       33 // DUP SAFEZONE: Safezone overlap: Capture Beacon
#define KMFZ_ZONE_ESCORT                        34 // DUP SAFEZONE: Safezone overlap: Escort presets
#define KMFZ_ZONE_EXTRACTION                    35
#define KMFZ_ZONE_CHECKPOINT                    36 // DUP SAFEZONE: Safezone overlap: Checkpoint Chain
#define KMFZ_ZONE_TELEPORT                      37
#define KMFZ_ZONE_ONE_WAY                       38 // DUP SAFEZONE: Safezone overlap: One-Way Sanctuary
#define KMFZ_ZONE_LOCKDOWN                      39 // DUP SAFEZONE: Safezone overlap: Quarantine Lockdown
#define KMFZ_ZONE_EVENT_CHAIN                   40
#define KMFZ_ZONE_SAFE_CAMP                     41 // DUP SAFEZONE: Safezone overlap: Medic Camp / sanctuary support
#define KMFZ_ZONE_BARRICADE                     42
#define KMFZ_ZONE_REPAIR                        43
#define KMFZ_ZONE_GENERATOR                     44
#define KMFZ_ZONE_POWER_FAILURE                 45
#define KMFZ_ZONE_EMERGENCY_POWER               46
#define KMFZ_ZONE_LIGHT                         47
#define KMFZ_ZONE_DARKNESS                      48
#define KMFZ_ZONE_FOG                           49
#define KMFZ_ZONE_STORM                         50
#define KMFZ_ZONE_ACID_RAIN                     51
#define KMFZ_ZONE_STEAM                         52
#define KMFZ_ZONE_RADIATION                     53
#define KMFZ_ZONE_HEAT                          54
#define KMFZ_ZONE_COLD                          55
#define KMFZ_ZONE_GRAVITY                       56
#define KMFZ_ZONE_LOW_GRAVITY                   57
#define KMFZ_ZONE_HIGH_GRAVITY                  58
#define KMFZ_ZONE_LAUNCH                        59
#define KMFZ_ZONE_VACUUM                        60
#define KMFZ_ZONE_CRUSHER                       61
#define KMFZ_ZONE_FALLING_DEBRIS                62
#define KMFZ_ZONE_ROCKFALL                      63
#define KMFZ_ZONE_EXPLOSIVE_BARREL              64
#define KMFZ_ZONE_CAR_EXPLOSION                 65
#define KMFZ_ZONE_PROP_HAZARD                   66
#define KMFZ_ZONE_TRIPWIRE                      67
#define KMFZ_ZONE_LASER_TRAP                    68
#define KMFZ_ZONE_ALARM                         69 // DUP SAFEZONE: Safezone overlap: Boundary Alarm
#define KMFZ_ZONE_SECURITY                      70
#define KMFZ_ZONE_DOOR_CONTROL                  71
#define KMFZ_ZONE_GHOST_DOOR                    72
#define KMFZ_ZONE_WINDOW_CONTROL                73
#define KMFZ_ZONE_WALL_CONTROL                  74
#define KMFZ_ZONE_BRIDGE_CONTROL                75
#define KMFZ_ZONE_ELEVATOR                      76
#define KMFZ_ZONE_PLATFORM                      77
#define KMFZ_ZONE_MOVING_HAZARD                 78
#define KMFZ_ZONE_ROTATING_HAZARD               79
#define KMFZ_ZONE_TIMED_HAZARD                  80
#define KMFZ_ZONE_COMMON_SPAWN                  81
#define KMFZ_ZONE_SI_SPAWN                      82
#define KMFZ_ZONE_TANK_SPAWN                    83
#define KMFZ_ZONE_WITCH_SPAWN                   84
#define KMFZ_ZONE_BOSS_ARENA                    85 // DUP SAFEZONE: Safezone overlap: Boss Containment Arena
#define KMFZ_ZONE_HORDE_SPAWN                   86
#define KMFZ_ZONE_AMBUSH                        87
#define KMFZ_ZONE_PATROL                        88
#define KMFZ_ZONE_NO_SPAWN                      89 // DUP SAFEZONE: Safezone overlap: Infection Spawn Lock
#define KMFZ_ZONE_SURVIVOR_ONLY                 90
#define KMFZ_ZONE_INFECTED_ONLY                 91
#define KMFZ_ZONE_TEAM_FILTER                   92
#define KMFZ_ZONE_ITEM_SPAWN                    93
#define KMFZ_ZONE_WEAPON_SUPPLY                 94
#define KMFZ_ZONE_MEDICAL_SUPPLY                95
#define KMFZ_ZONE_THROWABLE_SUPPLY              96
#define KMFZ_ZONE_GASCAN_OBJECTIVE              97
#define KMFZ_ZONE_INTERACTIVE_OBJECT            98
#define KMFZ_ZONE_SCRIPTED_EVENT                99
#define KMFZ_ZONE_UNIVERSAL_CUSTOM              100

static const char KMFZ_g_sZoneNames[KMFZ_MAX_ZONE_TYPE + 1][64] =
{
    "Invalid",
    "Fire Zone",
    "Electric Zone",
    "Freeze Zone",
    "Napalm Zone",
    "Mine Zone",
    "Poison Gas Zone",
    "Repulsion Zone",
    "Black Hole Zone",
    "Anti-Tank Zone",
    "Detection Zone",
    "Healing Zone",
    "Ammo Zone",
    "Shield Zone",
    "Horde Decoy Zone",
    "Turret Zone",
    "Airstrike Zone",
    "Escape Path Zone",
    "Manual Trap Zone",
    "Multi-Phase Zone",
    "Random Defence Zone",
    "Firestorm Zone",
    "Shockwave Zone",
    "Slowfield Zone",
    "Silence Zone",
    "Infection Zone",
    "Berserk Zone",
    "Weakness Zone",
    "Anti-SI Zone",
    "Tank Suppression Zone",
    "Witch Control Zone",
    "Rescue Zone",
    "Holdout Zone",
    "Capture Zone",
    "Escort Zone",
    "Extraction Zone",
    "Checkpoint Zone",
    "Teleport Zone",
    "One-Way Zone",
    "Lockdown Zone",
    "Event Chain Zone",
    "Safe Camp Zone",
    "Barricade Zone",
    "Repair Zone",
    "Generator Zone",
    "Power Failure Zone",
    "Emergency Power Zone",
    "Light Zone",
    "Darkness Zone",
    "Fog Zone",
    "Storm Zone",
    "Acid Rain Zone",
    "Steam Zone",
    "Radiation Zone",
    "Heat Zone",
    "Cold Zone",
    "Gravity Zone",
    "Low Gravity Zone",
    "High Gravity Zone",
    "Launch Zone",
    "Vacuum Zone",
    "Crusher Zone",
    "Falling Debris Zone",
    "Rockfall Zone",
    "Explosive Barrel Zone",
    "Car Explosion Zone",
    "Prop Hazard Zone",
    "Tripwire Zone",
    "Laser Trap Zone",
    "Alarm Zone",
    "Security Zone",
    "Door Control Zone",
    "Ghost Door Zone",
    "Window Control Zone",
    "Wall Control Zone",
    "Bridge Control Zone",
    "Elevator Zone",
    "Platform Zone",
    "Moving Hazard Zone",
    "Rotating Hazard Zone",
    "Timed Hazard Zone",
    "Common Spawn Zone",
    "SI Spawn Zone",
    "Tank Spawn Zone",
    "Witch Spawn Zone",
    "Boss Arena Zone",
    "Horde Spawn Zone",
    "Ambush Zone",
    "Patrol Zone",
    "No-Spawn Zone",
    "Survivor-Only Zone",
    "Infected-Only Zone",
    "Team Filter Zone",
    "Item Spawn Zone",
    "Weapon Supply Zone",
    "Medical Supply Zone",
    "Throwable Supply Zone",
    "Gascan Objective Zone",
    "Interactive Object Zone",
    "Scripted Event Zone",
    "Universal Custom Zone"
};



ConVar KMFZ_g_cvEnable;
ConVar KMFZ_g_cvAutoFinale;
ConVar KMFZ_g_cvStartActive;
ConVar KMFZ_g_cvDamage;
ConVar KMFZ_g_cvRadius;
ConVar KMFZ_g_cvVisuals;
ConVar KMFZ_g_cvFriendlyHazards;
ConVar KMFZ_g_cvShieldScale;
ConVar KMFZ_g_cvSupplyCooldown;
ConVar KMFZ_g_cvHoldoutTime;
ConVar KMFZ_g_cvMapEntityRadius;
ConVar KMFZ_g_cvWakeScale;

float KMFZ_g_vZonePos[KMFZ_MAX_ZONES][3];
float KMFZ_g_fZoneYaw[KMFZ_MAX_ZONES];
int KMFZ_g_iZoneType[KMFZ_MAX_ZONES];
int KMFZ_g_iRuntimeType[KMFZ_MAX_ZONES];
bool KMFZ_g_bZoneEnabled[KMFZ_MAX_ZONES];
float KMFZ_g_fZoneCooldown[KMFZ_MAX_ZONES];
float KMFZ_g_fZoneProgress[KMFZ_MAX_ZONES];
bool KMFZ_g_bZoneLatched[KMFZ_MAX_ZONES];
int KMFZ_g_iZoneAuxRef[KMFZ_MAX_ZONES];
int KMFZ_g_iZoneFireParticleRefs[KMFZ_MAX_ZONES][KMFZ_FIRE_PARTICLES_PER_ZONE];
int KMFZ_g_iZoneMarkerPropRef[KMFZ_MAX_ZONES];
int KMFZ_g_iZoneMarkerLightRef[KMFZ_MAX_ZONES];
bool KMFZ_g_bClientInside[KMFZ_MAX_ZONES][MAXPLAYERS + 1];
int KMFZ_g_iZoneCount;
int KMFZ_g_iBeamSprite = -1;
bool KMFZ_g_bMasterActive;


bool KMFZ_g_bFinaleStarted;
bool KMFZ_g_bLateLoad;
float KMFZ_g_fActivatedAt;
char KMFZ_g_sCurrentMap[PLATFORM_MAX_PATH];

int KMFZ_g_iSelectedType[MAXPLAYERS + 1];
int KMFZ_g_iSelectedCategory[MAXPLAYERS + 1];

// Remember the last visible page for each menu, per client.
// Key = stable first line of the menu title. Value = first item index of the page.
StringMap KMFZ_g_mMenuPages[MAXPLAYERS + 1];

// Simple Add Mark flow:
// 1) capture crosshair position
// 2) choose category/effect
// 3) create and immediately activate the zone
bool KMFZ_g_bPendingAdd[MAXPLAYERS + 1];
float KMFZ_g_vPendingAddPos[MAXPLAYERS + 1][3];
float KMFZ_g_fPendingAddYaw[MAXPLAYERS + 1];

float KMFZ_g_fNextSupply[MAXPLAYERS + 1];
float KMFZ_g_fTeleportCooldown[MAXPLAYERS + 1];
float KMFZ_g_fRadiationExposure[MAXPLAYERS + 1];
bool KMFZ_g_bGravityTouched[MAXPLAYERS + 1];

public APLRes KMFZ_AskPluginLoad2(Handle myself, bool late, char[] error, int errMax)
{
    KMFZ_g_bLateLoad = late;
    if (GetEngineVersion() != Engine_Left4Dead2)
    {
        strcopy(error, errMax, "Kirin Universal Zones hanya menyokong Left 4 Dead 2.");
        return APLRes_SilentFailure;
    }
    return APLRes_Success;
}

// Dormant until the master is ON with an enabled map zone.
Handle KMFZ_g_hZoneThink = null;
Handle KMFZ_g_hZoneVisuals = null;

bool KMFZ_RuntimeNeeded()
{
    if (!KMFZ_g_cvEnable.BoolValue || !KMFZ_g_bMasterActive) return false;
    for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
        if (KMFZ_g_bZoneEnabled[zone]) return true;
    return false;
}

void KMFZ_RuntimeStop()
{
    delete KMFZ_g_hZoneThink;
    delete KMFZ_g_hZoneVisuals;
    KMFZ_g_hZoneThink = null;
    KMFZ_g_hZoneVisuals = null;
}

void KMFZ_RuntimeRefresh()
{
    if (KMFZ_RuntimeNeeded())
    {
        if (KMFZ_g_hZoneThink == null)
            KMFZ_g_hZoneThink = CreateTimer(0.5, KMFZ_Timer_ZoneThink, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
        if (KMFZ_g_hZoneVisuals == null)
            KMFZ_g_hZoneVisuals = CreateTimer(1.0, KMFZ_Timer_ZoneVisuals, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
    else
        KMFZ_RuntimeStop();
}

public void KMFZ_RuntimeConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    if (!KMFZ_g_cvEnable.BoolValue)
        KMFZ_SetMasterActive(false);
    KMFZ_RuntimeRefresh();
}

public void KMFZ_OnPluginStart()
{
    KMFZ_g_cvEnable = CreateConVar("kirin_zone_enable", "1", "Master plugin switch.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMFZ_g_cvAutoFinale = CreateConVar("kirin_zone_auto_finale", "0", "1=Master zones auto ON when finale starts.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMFZ_g_cvStartActive = CreateConVar("kirin_zone_start_active", "0", "1=Master zones ON at round start.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMFZ_g_cvDamage = CreateConVar("kirin_zone_damage", "18.0", "Base damage used by offensive zones.", FCVAR_NOTIFY, true, 0.0, true, 1000.0);
    KMFZ_g_cvRadius = CreateConVar("kirin_zone_radius", "150.0", "Base radius for zones.", FCVAR_NOTIFY, true, 32.0, true, 1000.0);
    KMFZ_g_cvVisuals = CreateConVar("kirin_zone_visuals", "1", "Show zone rings/beams.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMFZ_g_cvFriendlyHazards = CreateConVar("kirin_zone_friendly_hazards", "0", "1=hazard zones may damage survivors.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMFZ_g_cvShieldScale = CreateConVar("kirin_zone_shield_scale", "0.35", "Survivor damage multiplier inside Shield/Safe Camp.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMFZ_g_cvSupplyCooldown = CreateConVar("kirin_zone_supply_cooldown", "15.0", "Supply/spawn cooldown in seconds.", FCVAR_NOTIFY, true, 1.0, true, 300.0);
    KMFZ_g_cvHoldoutTime = CreateConVar("kirin_zone_holdout_time", "30.0", "Seconds needed for Holdout/Capture zones.", FCVAR_NOTIFY, true, 5.0, true, 600.0);
    KMFZ_g_cvMapEntityRadius = CreateConVar("kirin_zone_mapentity_radius", "260.0", "Radius for door/light/relay map controls.", FCVAR_NOTIFY, true, 64.0, true, 1200.0);
    KMFZ_g_cvWakeScale = CreateConVar("kirin_zone_wake_scale", "6.0", "Zone processing wakes when a living player is within base radius x this scale.", FCVAR_NOTIFY, true, 1.0, true, 20.0);
    AutoExecConfig(true, "kirin_universal_zones");

    RegAdminCmd("sm_zone", KMFZ_Command_ZoneMenu, ADMFLAG_ROOT, "Open Kirin Universal Zones menu.");
    RegAdminCmd("sm_kzone", KMFZ_Command_ZoneMenu, ADMFLAG_ROOT, "Alias for Universal Zones menu.");
    RegAdminCmd("sm_zonetype", KMFZ_Command_ZoneType, ADMFLAG_ROOT, "Select zone type 1-100.");
    RegAdminCmd("sm_zonemark", KMFZ_Command_ZoneMark, ADMFLAG_ROOT, "Mark zone at crosshair. Optional type 1-100.");
    RegAdminCmd("sm_zonedel", KMFZ_Command_ZoneDelete, ADMFLAG_ROOT, "Delete nearest zone or specified index.");
    RegAdminCmd("sm_zoneon", KMFZ_Command_ZoneOn, ADMFLAG_ROOT, "Enable one zone index or all.");
    RegAdminCmd("sm_zoneoff", KMFZ_Command_ZoneOff, ADMFLAG_ROOT, "Disable one zone index or all.");
    RegAdminCmd("sm_zoneonly", KMFZ_Command_ZoneOnly, ADMFLAG_ROOT, "Enable only one zone index and disable every other mark.");
    RegAdminCmd("sm_zoneglobalon", KMFZ_Command_GlobalOn, ADMFLAG_ROOT, "Turn global processing ON.");
    RegAdminCmd("sm_zoneglobaloff", KMFZ_Command_GlobalOff, ADMFLAG_ROOT, "Turn global processing OFF.");
    RegAdminCmd("sm_zonetrigger", KMFZ_Command_ZoneTrigger, ADMFLAG_ROOT, "Manually trigger nearest/specified manual or map-event zone.");
    RegAdminCmd("sm_zonepreview", KMFZ_Command_ZonePreview, ADMFLAG_ROOT, "Preview all saved zone markers.");
    RegAdminCmd("sm_zonelist", KMFZ_Command_ZoneList, ADMFLAG_ROOT, "Print saved zones to console.");
    RegAdminCmd("sm_zonereload", KMFZ_Command_ZoneReload, ADMFLAG_ROOT, "Reload current map zone data.");

    HookEvent("round_start", KMFZ_Event_RoundStart, EventHookMode_PostNoCopy);
    HookEvent("round_end", KMFZ_Event_RoundEnd, EventHookMode_PostNoCopy);
    HookEvent("finale_start", KMFZ_Event_FinaleStart, EventHookMode_PostNoCopy);
    HookEventEx("finale_radio_start", KMFZ_Event_FinaleStart, EventHookMode_PostNoCopy);

    // Delayed worker creation: activation and marker mutations wake both.
    KMFZ_g_cvEnable.AddChangeHook(KMFZ_RuntimeConVarChanged);

    KMFZ_ResetRuntimeState();
    for (int client = 1; client <= MaxClients; client++)
    {
        KMFZ_ResetMenuPageMemory(client);
        KMFZ_ResetClientState(client);
        if (IsClientInGame(client))
            SDKHook(client, SDKHook_OnTakeDamage, KMFZ_OnTakeDamage_Shield);
    }

    if (KMFZ_g_bLateLoad)
    {
        GetCurrentMap(KMFZ_g_sCurrentMap, sizeof(KMFZ_g_sCurrentMap));
        KMFZ_PrecacheZoneAssets();
        KMFZ_LoadZonesForCurrentMap();
        CreateTimer(0.2, KMFZ_Timer_ApplyInitialState, _, TIMER_FLAG_NO_MAPCHANGE);
    }
}

public void KMFZ_OnMapStart()
{
    KMFZ_RuntimeStop();
    KMFZ_DestroyAllAuxEntities();
    KMFZ_ResetRuntimeState();
    GetCurrentMap(KMFZ_g_sCurrentMap, sizeof(KMFZ_g_sCurrentMap));
    KMFZ_PrecacheZoneAssets();
    KMFZ_LoadZonesForCurrentMap();
}

public void KMFZ_OnConfigsExecuted()
{
    CreateTimer(0.2, KMFZ_Timer_ApplyInitialState, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void KMFZ_OnPluginEnd()
{
    KMFZ_RuntimeStop();
    KMFZ_DestroyAllFireEffects();
    KMFZ_DestroyAllZoneMarkers();
    KMFZ_DestroyAllAuxEntities();
    KMFZ_RestoreClientModifiers();
}

public void KMFZ_OnClientPutInServer(int client)
{
    KMFZ_ResetMenuPageMemory(client);
    KMFZ_ResetClientState(client);
    SDKHook(client, SDKHook_OnTakeDamage, KMFZ_OnTakeDamage_Shield);
}

public void KMFZ_OnClientDisconnect(int client)
{
    KMFZ_ClearMenuPageMemory(client);
    KMFZ_ResetClientState(client);
}

void KMFZ_ResetClientState(int client)
{
    KMFZ_g_iSelectedType[client] = KMFZ_ZONE_FIRE;
    KMFZ_g_iSelectedCategory[client] = 1;
    KMFZ_g_bPendingAdd[client] = false;
    KMFZ_g_vPendingAddPos[client][0] = 0.0;
    KMFZ_g_vPendingAddPos[client][1] = 0.0;
    KMFZ_g_vPendingAddPos[client][2] = 0.0;
    KMFZ_g_fPendingAddYaw[client] = 0.0;
    KMFZ_g_fNextSupply[client] = 0.0;
    KMFZ_g_fTeleportCooldown[client] = 0.0;
    KMFZ_g_fRadiationExposure[client] = 0.0;
    KMFZ_g_bGravityTouched[client] = false;
}

void KMFZ_ResetRuntimeState()
{
    KMFZ_g_bMasterActive = false;
    KMFZ_g_bFinaleStarted = false;
    KMFZ_g_fActivatedAt = 0.0;
    for (int zone = 0; zone < KMFZ_MAX_ZONES; zone++)
    {
        KMFZ_g_iRuntimeType[zone] = 0;
        KMFZ_g_fZoneCooldown[zone] = 0.0;
        KMFZ_g_fZoneProgress[zone] = 0.0;
        KMFZ_g_bZoneLatched[zone] = false;
        KMFZ_g_iZoneAuxRef[zone] = INVALID_ENT_REFERENCE;
        for (int piece = 0; piece < KMFZ_FIRE_PARTICLES_PER_ZONE; piece++)
            KMFZ_g_iZoneFireParticleRefs[zone][piece] = INVALID_ENT_REFERENCE;
        KMFZ_g_iZoneMarkerPropRef[zone] = INVALID_ENT_REFERENCE;
        KMFZ_g_iZoneMarkerLightRef[zone] = INVALID_ENT_REFERENCE;
        for (int client = 1; client <= MaxClients; client++)
            KMFZ_g_bClientInside[zone][client] = false;
    }
}

void KMFZ_PrecacheZoneAssets()
{
    KMFZ_g_iBeamSprite = PrecacheModel("materials/sprites/laserbeam.vmt", true);
    PrecacheModel(KMFZ_ZONE_MARKER_MODEL_LIGHT, true);
    PrecacheModel(KMFZ_ZONE_MARKER_MODEL_HAZARD, true);
    PrecacheModel(KMFZ_ZONE_MARKER_MODEL_CONTROL, true);
    PrecacheModel(KMFZ_ZONE_MARKER_MODEL_EVENT, true);
    PrecacheSound("ambient/explosions/explode_4.wav", true);
    PrecacheSound("ambient/energy/zap1.wav", true);
    PrecacheSound("buttons/button17.wav", true);
    PrecacheSound("ui/pickup_secret01.wav", true);
}

public void KMFZ_Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    KMFZ_g_bFinaleStarted = false;
    KMFZ_SetMasterActive(false);
    KMFZ_ResetRuntimeTransient();
    CreateTimer(1.0, KMFZ_Timer_ApplyInitialState, _, TIMER_FLAG_NO_MAPCHANGE);
}

public void KMFZ_Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    KMFZ_g_bFinaleStarted = false;
    KMFZ_SetMasterActive(false);
    KMFZ_RestoreClientModifiers();
}

public void KMFZ_Event_FinaleStart(Event event, const char[] name, bool dontBroadcast)
{
    KMFZ_g_bFinaleStarted = true;
    if (KMFZ_g_cvEnable.BoolValue && KMFZ_g_cvAutoFinale.BoolValue)
        KMFZ_SetMasterActive(true);
}

public Action KMFZ_Timer_ApplyInitialState(Handle timer)
{
    if (!KMFZ_g_cvEnable.BoolValue)
    {
        KMFZ_SetMasterActive(false);
        return Plugin_Stop;
    }
    if ((KMFZ_g_cvAutoFinale.BoolValue && KMFZ_g_bFinaleStarted) || (!KMFZ_g_cvAutoFinale.BoolValue && KMFZ_g_cvStartActive.BoolValue))
        KMFZ_SetMasterActive(true);
    else
        KMFZ_SetMasterActive(false);
    return Plugin_Stop;
}

void KMFZ_ResetRuntimeTransient()
{
    float now = GetGameTime();
    for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
    {
        KMFZ_g_iRuntimeType[zone] = 0;
        KMFZ_g_fZoneCooldown[zone] = now;
        KMFZ_g_fZoneProgress[zone] = 0.0;
        KMFZ_g_bZoneLatched[zone] = false;
        for (int client = 1; client <= MaxClients; client++)
            KMFZ_g_bClientInside[zone][client] = false;
    }
    for (int client = 1; client <= MaxClients; client++)
    {
        KMFZ_g_fRadiationExposure[client] = 0.0;
        KMFZ_g_fTeleportCooldown[client] = 0.0;
    }
}

void KMFZ_SetMasterActive(bool active)
{
    if (active && (!KMFZ_g_cvEnable.BoolValue || KMFZ_g_iZoneCount <= 0))
        active = false;

    if (KMFZ_g_bMasterActive == active)
    {
        if (active)
            KMFZ_SyncFireZoneEffects();
        KMFZ_RuntimeRefresh();
        return;
    }

    KMFZ_g_bMasterActive = active;

    if (active)
    {
        KMFZ_g_fActivatedAt = GetGameTime();
        KMFZ_ResetRuntimeTransient();

        for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
        {
            if (KMFZ_g_iZoneType[zone] == KMFZ_ZONE_RANDOM_DEFENCE)
                KMFZ_g_iRuntimeType[zone] = KMFZ_GetRandomDefenceType();
        }

        // Fire Zone uses the same persistent L4D2 fire particles as the
        // original Kirin Finale Fire Zones plugin.
        KMFZ_SyncFireZoneEffects();
    }
    else
    {
        KMFZ_DestroyAllFireEffects();
        KMFZ_DestroyAllAuxEntities();
        KMFZ_RestoreClientModifiers();
    }

    KMFZ_SyncZoneMarkers();
    KMFZ_RuntimeRefresh();
}

public Action KMFZ_Timer_ZoneThink(Handle timer)
{
    if (!KMFZ_RuntimeNeeded())
    {
        KMFZ_g_hZoneThink = null;
        KMFZ_RestoreClientModifiers();
        return Plugin_Stop;
    }
    if (!KMFZ_g_cvEnable.BoolValue || !KMFZ_g_bMasterActive || KMFZ_g_iZoneCount <= 0)
    {
        KMFZ_RestoreClientModifiers();
        return Plugin_Continue;
    }
    float now = GetGameTime();
    for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
    {
        if (!KMFZ_g_bZoneEnabled[zone])
            continue;
        if (!KMFZ_IsZoneAwake(zone))
            continue;
        int type = KMFZ_ResolveRuntimeType(zone);
        KMFZ_ProcessZoneEffect(zone, type, now);
        KMFZ_UpdateZoneEntries(zone, type, now);
    }
    KMFZ_UpdateClientGravity();
    KMFZ_UpdateRadiationDecay();
    return Plugin_Continue;
}

public Action KMFZ_Timer_ZoneVisuals(Handle timer)
{
    if (!KMFZ_RuntimeNeeded())
    {
        KMFZ_g_hZoneVisuals = null;
        return Plugin_Stop;
    }
    // Persistent/non-temp visuals are maintained once per second.
    // This avoids sending a beam ring for every active zone every second.
    KMFZ_SyncFireZoneEffects();
    KMFZ_SyncZoneMarkers();

    if (!KMFZ_g_cvEnable.BoolValue || !KMFZ_g_bMasterActive || !KMFZ_g_cvVisuals.BoolValue)
        return Plugin_Continue;

    for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
    {
        if (!KMFZ_g_bZoneEnabled[zone] || !KMFZ_IsZoneAwake(zone))
            continue;

        int type = KMFZ_ResolveRuntimeType(zone);

        // Only effects whose gameplay meaning really needs a beam keep it.
        // Detection Zone was retired as a Safezone duplicate.
        if (type == KMFZ_ZONE_LASER_TRAP || type == KMFZ_ZONE_INFECTED_ONLY)
            KMFZ_DrawDetectionBeams(zone, 2.0);
    }

    return Plugin_Continue;
}

public Action KMFZ_OnTakeDamage_Shield(int victim, int &attacker, int &inflictor, float &damage, int &damagetype)
{
    if (!KMFZ_g_cvEnable.BoolValue || !KMFZ_g_bMasterActive || damage <= 0.0)
        return Plugin_Continue;
    if (victim < 1 || victim > MaxClients || !IsClientInGame(victim) || GetClientTeam(victim) != KMFZ_TEAM_SURVIVOR)
        return Plugin_Continue;
    float origin[3];
    GetClientAbsOrigin(victim, origin);
    if (!KMFZ_IsInsideShieldingZone(origin))
        return Plugin_Continue;
    damage *= KMFZ_g_cvShieldScale.FloatValue;
    return Plugin_Changed;
}

// -----------------------------------------------------------------------------
// SAFEZONE OVERLAP NOTE
// IDs tagged "// DUP SAFEZONE" near the #define list are intentionally kept.
// The comment is documentation only; their Universal Zone logic still runs.
// -----------------------------------------------------------------------------
void KMFZ_ProcessZoneEffect(int zone, int type, float now)
{
    float baseDamage = KMFZ_g_cvDamage.FloatValue;
    switch (type)
    {
        case KMFZ_ZONE_FIRE:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage, DMG_BURN, 1.0, true, true);
        }
        case KMFZ_ZONE_ELECTRIC:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.60, DMG_SHOCK, 1.05, false, true);
            KMFZ_PushHostiles(zone, 95.0, 1.05, false);
        }
        case KMFZ_ZONE_FREEZE:
        {
            KMFZ_SlowHostilesByVelocity(zone, 0.58, 1.15);
        }
        case KMFZ_ZONE_NAPALM:
        {
            KMFZ_DamageHostilesInRing(zone, baseDamage * 1.25, DMG_BURN, 0.60, 1.20, true);
        }
        case KMFZ_ZONE_MINE:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone] && KMFZ_CountHostilesInZone(zone, 1.0) > 0)
            {
                KMFZ_TriggerZoneBlast(zone, 120.0, 1.45, 360.0);
                KMFZ_g_fZoneCooldown[zone] = now + 6.0;
            }
        }
        case KMFZ_ZONE_POISON_GAS:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.50, DMG_GENERIC, 1.25, false, true);
            KMFZ_SlowHostilesByVelocity(zone, 0.84, 1.25);
        }
        case KMFZ_ZONE_REPULSION:
        {
            KMFZ_PushHostiles(zone, 280.0, 1.25, false);
        }
        case KMFZ_ZONE_BLACK_HOLE:
        {
            KMFZ_PushHostiles(zone, 235.0, 1.55, true);
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.28, DMG_GENERIC, 0.72, false, true);
        }
        case KMFZ_ZONE_ANTI_TANK:
        {
            KMFZ_ProcessAntiTankField(zone, baseDamage * 1.80, true);
        }
        case KMFZ_ZONE_DETECTION:
        {
            // Detection visuals are handled by Timer_ZoneVisuals.
        }
        case KMFZ_ZONE_HEALING:
        {
            KMFZ_HealSurvivorsInZone(zone, 2, 1.0);
        }
        case KMFZ_ZONE_AMMO:
        {
            KMFZ_SupplyAmmoInZone(zone, now);
        }
        case KMFZ_ZONE_SHIELD:
        {
            // Damage reduction is handled by SDKHook_OnTakeDamage.
        }
        case KMFZ_ZONE_HORDE_DECOY:
        {
            KMFZ_EnsureHordeDecoy(zone);
        }
        case KMFZ_ZONE_TURRET:
        {
            KMFZ_ProcessAutoTurret(zone, baseDamage * 1.35);
        }
        case KMFZ_ZONE_AIRSTRIKE:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 180.0, 2.20, 520.0);
                KMFZ_g_fZoneCooldown[zone] = now + 10.0;
            }
        }
        case KMFZ_ZONE_ESCAPE_PATH:
        {
            KMFZ_BoostSurvivorsInZone(zone, 1.0);
        }
        case KMFZ_ZONE_MANUAL_TRAP:
        {
            // Manual only: sm_zonetrigger.
        }
        case KMFZ_ZONE_MULTI_PHASE:
        {
            KMFZ_ProcessMultiPhase(zone, now, baseDamage);
        }
        case KMFZ_ZONE_RANDOM_DEFENCE:
        {
            // Runtime type resolves to one defence type when master activates.
        }
        case KMFZ_ZONE_FIRESTORM:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.65, DMG_BURN, 1.35, true, true);
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 75.0, 1.35, 260.0);
                KMFZ_g_fZoneCooldown[zone] = now + 4.0;
            }
        }
        case KMFZ_ZONE_SHOCKWAVE:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_PushHostiles(zone, 520.0, 1.65, false);
                KMFZ_EmitZoneSound(zone, "ambient/energy/zap1.wav");
                KMFZ_g_fZoneCooldown[zone] = now + 3.0;
            }
        }
        case KMFZ_ZONE_SLOWFIELD:
        {
            KMFZ_SlowHostilesByVelocity(zone, 0.42, 1.45);
        }
        case KMFZ_ZONE_SILENCE:
        {
            // Silence is consumed by alarm/sound-producing zones through IsSilencedAtPoint().
        }
        case KMFZ_ZONE_INFECTION:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.55, DMG_GENERIC, 1.20, false, true);
            if (KMFZ_g_cvFriendlyHazards.BoolValue)
                KMFZ_DamageSurvivorsInZone(zone, baseDamage * 0.20, DMG_GENERIC, 1.20);
        }
        case KMFZ_ZONE_BERSERK:
        {
            KMFZ_ScaleHostilesVelocity(zone, 1.10, 1.25);
        }
        case KMFZ_ZONE_WEAKNESS:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.75, DMG_GENERIC, 1.20, false, true);
        }
        case KMFZ_ZONE_ANTI_SI:
        {
            KMFZ_DamageSpecialInfectedInZone(zone, baseDamage * 1.25, DMG_GENERIC, 1.35);
        }
        case KMFZ_ZONE_TANK_SUPPRESSION:
        {
            KMFZ_ProcessAntiTankField(zone, baseDamage * 0.30, false);
        }
        case KMFZ_ZONE_WITCH_CONTROL:
        {
            KMFZ_PushClassInZone(zone, "witch", 260.0, 1.45, false);
        }
        case KMFZ_ZONE_RESCUE:
        {
            // Entry-triggered in HandleZoneEntry().
        }
        case KMFZ_ZONE_HOLDOUT:
        {
            KMFZ_ProcessObjectiveProgress(zone, false, "Holdout");
        }
        case KMFZ_ZONE_CAPTURE:
        {
            KMFZ_ProcessObjectiveProgress(zone, true, "Capture");
        }
        case KMFZ_ZONE_ESCORT:
        {
            // Sequential checkpoint behavior is entry-triggered.
        }
        case KMFZ_ZONE_EXTRACTION:
        {
            KMFZ_ProcessExtraction(zone);
        }
        case KMFZ_ZONE_CHECKPOINT:
        {
            // One-shot checkpoint is entry-triggered.
        }
        case KMFZ_ZONE_TELEPORT:
        {
            // Teleport happens on survivor entry.
        }
        case KMFZ_ZONE_ONE_WAY:
        {
            // One-way push happens on survivor entry.
        }
        case KMFZ_ZONE_LOCKDOWN:
        {
            KMFZ_ProcessLockdown(zone, KMFZ_CountHostilesInZone(zone, 1.60) > 0);
        }
        case KMFZ_ZONE_EVENT_CHAIN:
        {
            // Event chain happens on survivor entry.
        }
        case KMFZ_ZONE_SAFE_CAMP:
        {
            KMFZ_HealSurvivorsInZone(zone, 2, 1.20);
            KMFZ_SupplyAmmoInZone(zone, now);
            KMFZ_PushHostiles(zone, 110.0, 1.40, false);
        }
        case KMFZ_ZONE_BARRICADE:
        {
            KMFZ_PushHostiles(zone, 180.0, 1.35, false);
            KMFZ_ProcessLockdown(zone, KMFZ_CountHostilesInZone(zone, 1.20) > 0);
        }
        case KMFZ_ZONE_REPAIR:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_RepairNearbyEntities(zone);
                KMFZ_g_fZoneCooldown[zone] = now + 2.0;
            }
        }
        case KMFZ_ZONE_GENERATOR:
        {
            KMFZ_EnsureGeneratorLight(zone);
            KMFZ_SetNearbyLights(zone, true);
        }
        case KMFZ_ZONE_POWER_FAILURE:
        {
            KMFZ_SetNearbyLights(zone, false);
        }
        case KMFZ_ZONE_EMERGENCY_POWER:
        {
            KMFZ_SetNearbyLights(zone, true);
        }
        case KMFZ_ZONE_LIGHT:
        {
            KMFZ_EnsureGeneratorLight(zone);
        }
        case KMFZ_ZONE_DARKNESS:
        {
            KMFZ_SetNearbyLights(zone, false);
        }
        case KMFZ_ZONE_FOG:
        {
            KMFZ_SlowHostilesByVelocity(zone, 0.88, 1.30);
        }
        case KMFZ_ZONE_STORM:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_DamageHostilesInZone(zone, baseDamage * 0.45, DMG_SHOCK, 1.50, false, true);
                KMFZ_PushHostiles(zone, 145.0, 1.50, false);
                KMFZ_EmitZoneSound(zone, "ambient/energy/zap1.wav");
                KMFZ_g_fZoneCooldown[zone] = now + 4.0;
            }
        }
        case KMFZ_ZONE_ACID_RAIN:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.55, DMG_GENERIC, 1.40, false, true);
            if (KMFZ_g_cvFriendlyHazards.BoolValue)
                KMFZ_DamageSurvivorsInZone(zone, baseDamage * 0.18, DMG_GENERIC, 1.40);
        }
        case KMFZ_ZONE_STEAM:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.70, DMG_BURN, 1.10, false, true);
            if (KMFZ_g_cvFriendlyHazards.BoolValue)
                KMFZ_DamageSurvivorsInZone(zone, baseDamage * 0.18, DMG_BURN, 1.10);
        }
        case KMFZ_ZONE_RADIATION:
        {
            KMFZ_ProcessRadiation(zone, baseDamage);
        }
        case KMFZ_ZONE_HEAT:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.35, DMG_BURN, 1.20, true, true);
            if (KMFZ_g_cvFriendlyHazards.BoolValue)
                KMFZ_DamageSurvivorsInZone(zone, baseDamage * 0.12, DMG_BURN, 1.20);
        }
        case KMFZ_ZONE_COLD:
        {
            KMFZ_SlowLivingPlayersInZone(zone, 0.72, 1.20);
        }
        case KMFZ_ZONE_GRAVITY:
        {
            // Gravity is applied in UpdateClientGravity().
        }
        case KMFZ_ZONE_LOW_GRAVITY:
        {
            // Gravity is applied in UpdateClientGravity().
        }
        case KMFZ_ZONE_HIGH_GRAVITY:
        {
            // Gravity is applied in UpdateClientGravity().
        }
        case KMFZ_ZONE_LAUNCH:
        {
            KMFZ_LaunchHostiles(zone, 430.0, 1.25);
        }
        case KMFZ_ZONE_VACUUM:
        {
            KMFZ_PushHostiles(zone, 190.0, 1.55, true);
        }
        case KMFZ_ZONE_CRUSHER:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_DamageHostilesInZone(zone, baseDamage * 2.20, DMG_GENERIC, 1.00, false, true);
                KMFZ_g_fZoneCooldown[zone] = now + 2.5;
            }
        }
        case KMFZ_ZONE_FALLING_DEBRIS:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 65.0, 1.30, 180.0);
                KMFZ_g_fZoneCooldown[zone] = now + GetRandomFloat(3.0, 5.0);
            }
        }
        case KMFZ_ZONE_ROCKFALL:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 115.0, 1.55, 320.0);
                KMFZ_g_fZoneCooldown[zone] = now + 6.0;
            }
        }
        case KMFZ_ZONE_EXPLOSIVE_BARREL:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 135.0, 1.45, 390.0);
                KMFZ_g_fZoneCooldown[zone] = now + 8.0;
            }
        }
        case KMFZ_ZONE_CAR_EXPLOSION:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 220.0, 2.10, 600.0);
                KMFZ_g_fZoneCooldown[zone] = now + 12.0;
            }
        }
        case KMFZ_ZONE_PROP_HAZARD:
        {
            KMFZ_PushPhysicsProps(zone, 360.0, 1.50);
        }
        case KMFZ_ZONE_TRIPWIRE:
        {
            // Tripwire trigger is entry-triggered for hostiles.
        }
        case KMFZ_ZONE_LASER_TRAP:
        {
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.62, DMG_SHOCK, 1.15, false, true);
        }
        case KMFZ_ZONE_ALARM:
        {
            // Alarm is entry-triggered.
        }
        case KMFZ_ZONE_SECURITY:
        {
            KMFZ_ProcessSecurityDoors(zone);
        }
        case KMFZ_ZONE_DOOR_CONTROL:
        {
            // Door open is entry-triggered.
        }
        case KMFZ_ZONE_GHOST_DOOR:
        {
            // Checkpoint door open is entry-triggered.
        }
        case KMFZ_ZONE_WINDOW_CONTROL:
        {
            // Window break is entry-triggered.
        }
        case KMFZ_ZONE_WALL_CONTROL:
        {
            // Wall toggle is entry-triggered.
        }
        case KMFZ_ZONE_BRIDGE_CONTROL:
        {
            // Manual/map-dependent bridge trigger.
        }
        case KMFZ_ZONE_ELEVATOR:
        {
            // Manual/map-dependent elevator trigger.
        }
        case KMFZ_ZONE_PLATFORM:
        {
            KMFZ_ProcessNearbyClassInput(zone, "func_movelinear", "Open", KMFZ_g_cvMapEntityRadius.FloatValue);
        }
        case KMFZ_ZONE_MOVING_HAZARD:
        {
            KMFZ_ProcessVirtualMovingHazard(zone, now, false, baseDamage);
        }
        case KMFZ_ZONE_ROTATING_HAZARD:
        {
            KMFZ_ProcessVirtualMovingHazard(zone, now, true, baseDamage);
        }
        case KMFZ_ZONE_TIMED_HAZARD:
        {
            if ((RoundToFloor(now) / 5) % 2 == 0)
                KMFZ_DamageHostilesInZone(zone, baseDamage * 0.85, DMG_GENERIC, 1.30, false, true);
        }
        case KMFZ_ZONE_COMMON_SPAWN:
        {
            KMFZ_ProcessSpawnerZone(zone, now, "common");
        }
        case KMFZ_ZONE_SI_SPAWN:
        {
            KMFZ_ProcessSpawnerZone(zone, now, "random_si");
        }
        case KMFZ_ZONE_TANK_SPAWN:
        {
            KMFZ_ProcessSpawnerZone(zone, now, "tank");
        }
        case KMFZ_ZONE_WITCH_SPAWN:
        {
            KMFZ_ProcessSpawnerZone(zone, now, "witch");
        }
        case KMFZ_ZONE_BOSS_ARENA:
        {
            KMFZ_ProcessBossArena(zone, now);
        }
        case KMFZ_ZONE_HORDE_SPAWN:
        {
            KMFZ_ProcessPanicSpawner(zone, now);
        }
        case KMFZ_ZONE_AMBUSH:
        {
            KMFZ_ProcessAmbush(zone, now);
        }
        case KMFZ_ZONE_PATROL:
        {
            KMFZ_PatrolHostiles(zone, 1.50);
        }
        case KMFZ_ZONE_NO_SPAWN:
        {
            KMFZ_ProcessNoSpawnZone(zone);
        }
        case KMFZ_ZONE_SURVIVOR_ONLY:
        {
            KMFZ_PushHostiles(zone, 330.0, 1.35, false);
        }
        case KMFZ_ZONE_INFECTED_ONLY:
        {
            KMFZ_ScaleHostilesVelocity(zone, 1.05, 1.15);
        }
        case KMFZ_ZONE_TEAM_FILTER:
        {
            KMFZ_HealSurvivorsInZone(zone, 1, 1.10);
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.45, DMG_GENERIC, 1.10, false, true);
        }
        case KMFZ_ZONE_ITEM_SPAWN:
        {
KMFZ_MaintainSupplyEntity(zone, now, "weapon_ammo_spawn", 2);
        }
        case KMFZ_ZONE_WEAPON_SUPPLY:
        {
            KMFZ_MaintainSupplyEntity(zone, now, "weapon_smg", 1);
        }
        case KMFZ_ZONE_MEDICAL_SUPPLY:
        {
            KMFZ_MaintainSupplyEntity(zone, now, "weapon_first_aid_kit", 2);
        }
        case KMFZ_ZONE_THROWABLE_SUPPLY:
        {
            KMFZ_MaintainThrowableSupply(zone, now);
        }
        case KMFZ_ZONE_GASCAN_OBJECTIVE:
        {
            KMFZ_MaintainSupplyEntity(zone, now, "weapon_gascan", 2);
        }
        case KMFZ_ZONE_INTERACTIVE_OBJECT:
        {
            KMFZ_ProcessInteractiveObjectZone(zone, now);
        }
        case KMFZ_ZONE_SCRIPTED_EVENT:
        {
            // Scripted event is manual/entry-triggered.
        }
        case KMFZ_ZONE_UNIVERSAL_CUSTOM:
        {
            KMFZ_HealSurvivorsInZone(zone, 1, 1.20);
            KMFZ_DamageHostilesInZone(zone, baseDamage * 0.55, DMG_GENERIC, 1.30, false, true);
            KMFZ_PushHostiles(zone, 100.0, 1.35, false);
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 70.0, 1.30, 220.0);
                KMFZ_g_fZoneCooldown[zone] = now + 10.0;
            }
        }
    }
}

void KMFZ_UpdateZoneEntries(int zone, int type, float now)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client))
        {
            KMFZ_g_bClientInside[zone][client] = false;
            continue;
        }

        float origin[3];
        GetClientAbsOrigin(client, origin);
        bool inside = KMFZ_IsPointInsideZone(origin, zone, KMFZ_GetZoneRadiusScale(type));

        if (inside && !KMFZ_g_bClientInside[zone][client])
            KMFZ_HandleZoneEntry(zone, type, client, now);

        KMFZ_g_bClientInside[zone][client] = inside;
    }

    if (type == KMFZ_ZONE_TRIPWIRE && now >= KMFZ_g_fZoneCooldown[zone] && KMFZ_CountHostilesInZone(zone, 1.0) > 0)
    {
        KMFZ_TriggerZoneBlast(zone, 110.0, 1.25, 330.0);
        KMFZ_g_fZoneCooldown[zone] = now + 5.0;
    }
}

void KMFZ_HandleZoneEntry(int zone, int type, int client, float now)
{
    int team = GetClientTeam(client);

    switch (type)
    {
        case KMFZ_ZONE_RESCUE:
        {
            if (team == KMFZ_TEAM_SURVIVOR && !KMFZ_g_bZoneLatched[zone])
            {
                KMFZ_TriggerNearbyFinaleEntities(zone, client);
                KMFZ_g_bZoneLatched[zone] = true;
            }
        }
        case KMFZ_ZONE_ESCORT:
        {
            if (team == KMFZ_TEAM_SURVIVOR)
                KMFZ_TriggerNextZoneOfType(zone, KMFZ_ZONE_ESCORT, client, "Escort checkpoint");
        }
        case KMFZ_ZONE_CHECKPOINT:
        {
            if (team == KMFZ_TEAM_SURVIVOR && !KMFZ_g_bZoneLatched[zone])
            {
                PrintToChatAll("\x04[Kirin Zone]\x01 Checkpoint #%d reached.", zone + 1);
                KMFZ_g_bZoneLatched[zone] = true;
            }
        }
        case KMFZ_ZONE_TELEPORT:
        {
            if (team == KMFZ_TEAM_SURVIVOR && now >= KMFZ_g_fTeleportCooldown[client])
                KMFZ_TeleportClientToNextZone(client, zone, KMFZ_ZONE_TELEPORT);
        }
        case KMFZ_ZONE_ONE_WAY:
        {
            if (team == KMFZ_TEAM_SURVIVOR)
                KMFZ_PushClientForward(client, zone, 380.0);
        }
        case KMFZ_ZONE_EVENT_CHAIN:
        {
            if (team == KMFZ_TEAM_SURVIVOR)
                KMFZ_EnableNextZoneIndex(zone, client);
        }
        case KMFZ_ZONE_ALARM:
        {
            if (team == KMFZ_TEAM_SURVIVOR && now >= KMFZ_g_fZoneCooldown[zone] && !KMFZ_IsSilencedAtPoint(KMFZ_g_vZonePos[zone]))
            {
                KMFZ_EmitZoneSound(zone, "buttons/button17.wav");
                KMFZ_ForcePanicEvent();
                KMFZ_g_fZoneCooldown[zone] = now + 20.0;
            }
        }
        case KMFZ_ZONE_DOOR_CONTROL:
        {
            if (team == KMFZ_TEAM_SURVIVOR)
                KMFZ_SetNearbyDoors(zone, true, false);
        }
        case KMFZ_ZONE_GHOST_DOOR:
        {
            if (team == KMFZ_TEAM_SURVIVOR)
                KMFZ_SetNearbyCheckpointDoors(zone, true);
        }
        case KMFZ_ZONE_WINDOW_CONTROL:
        {
            if (team == KMFZ_TEAM_SURVIVOR)
                KMFZ_ProcessNearbyClassInput(zone, "func_breakable", "Break", KMFZ_g_cvMapEntityRadius.FloatValue);
        }
        case KMFZ_ZONE_WALL_CONTROL:
        {
            if (team == KMFZ_TEAM_SURVIVOR)
                KMFZ_ProcessNearbyClassInput(zone, "func_brush", "Disable", KMFZ_g_cvMapEntityRadius.FloatValue);
        }
        case KMFZ_ZONE_SCRIPTED_EVENT:
        {
            if (team == KMFZ_TEAM_SURVIVOR && now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerNearbyLogic(zone, client);
                KMFZ_g_fZoneCooldown[zone] = now + 5.0;
            }
        }
    }
}

void KMFZ_ProcessMultiPhase(int zone, float now, float baseDamage)
{
    float phaseLength = 12.0;
    int phase = RoundToFloor((now - KMFZ_g_fActivatedAt) / phaseLength) % 4;
    switch (phase)
    {
        case 0: KMFZ_PushHostiles(zone, 180.0, 1.25, false);
        case 1: KMFZ_DamageHostilesInZone(zone, baseDamage * 0.85, DMG_GENERIC, 1.15, false, true);
        case 2: KMFZ_HealSurvivorsInZone(zone, 2, 1.15);
        case 3:
        {
            if (now >= KMFZ_g_fZoneCooldown[zone])
            {
                KMFZ_TriggerZoneBlast(zone, 145.0, 1.85, 430.0);
                KMFZ_g_fZoneCooldown[zone] = now + 7.0;
            }
        }
    }
}

int KMFZ_ResolveRuntimeType(int zone)
{
    if (zone < 0 || zone >= KMFZ_g_iZoneCount)
        return KMFZ_ZONE_FIRE;

    if (KMFZ_g_iZoneType[zone] == KMFZ_ZONE_RANDOM_DEFENCE)
    {
        if (KMFZ_g_iRuntimeType[zone] < 1 || KMFZ_g_iRuntimeType[zone] > KMFZ_MAX_ZONE_TYPE)
            KMFZ_g_iRuntimeType[zone] = KMFZ_GetRandomDefenceType();
        return KMFZ_g_iRuntimeType[zone];
    }

    return KMFZ_g_iZoneType[zone];
}

int KMFZ_GetRandomDefenceType()
{
    static const int safeTypes[] =
    {
        KMFZ_ZONE_FIRE, KMFZ_ZONE_ELECTRIC, KMFZ_ZONE_FREEZE, KMFZ_ZONE_MINE, KMFZ_ZONE_POISON_GAS,
        KMFZ_ZONE_REPULSION, KMFZ_ZONE_ANTI_TANK, KMFZ_ZONE_HEALING, KMFZ_ZONE_SHIELD,
        KMFZ_ZONE_TURRET, KMFZ_ZONE_AIRSTRIKE, KMFZ_ZONE_SLOWFIELD, KMFZ_ZONE_ANTI_SI
    };
    return safeTypes[GetRandomInt(0, sizeof(safeTypes) - 1)];
}

bool KMFZ_IsInsideShieldingZone(const float point[3])
{
    for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
    {
        if (!KMFZ_g_bZoneEnabled[zone])
            continue;

        int type = KMFZ_ResolveRuntimeType(zone);
        if (type == KMFZ_ZONE_SHIELD || type == KMFZ_ZONE_SAFE_CAMP)
        {
            if (KMFZ_IsPointInsideZone(point, zone, 1.20))
                return true;
        }
        else if (type == KMFZ_ZONE_MULTI_PHASE)
        {
            int phase = RoundToFloor((GetGameTime() - KMFZ_g_fActivatedAt) / 12.0) % 4;
            if (phase == 2 && KMFZ_IsPointInsideZone(point, zone, 1.20))
                return true;
        }
    }
    return false;
}

bool KMFZ_IsZoneAwake(int zone)
{
    float wake = KMFZ_g_cvRadius.FloatValue * KMFZ_g_cvWakeScale.FloatValue;
    float wakeSq = wake * wake;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client))
            continue;

        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]) <= wakeSq)
            return true;
    }

    return false;
}

void KMFZ_DamageSurvivorsInZone(int zone, float damage, int damageType, float radiusScale)
{
    if (damage <= 0.0)
        return;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;

        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            SDKHooks_TakeDamage(client, 0, 0, damage, damageType);
    }
}

void KMFZ_DamageHostilesInZone(int zone, float damage, int damageType, float radiusScale, bool ignite, bool includeWitch)
{
    if (damage <= 0.0)
        return;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;

        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            continue;

        SDKHooks_TakeDamage(client, 0, 0, damage, damageType);
        if (ignite)
            IgniteEntity(client, 1.0);
    }

    KMFZ_DamageClassInZone(zone, "infected", damage, damageType, radiusScale, ignite);
    if (includeWitch)
        KMFZ_DamageClassInZone(zone, "witch", damage, damageType, radiusScale, ignite);
}

void KMFZ_DamageClassInZone(int zone, const char[] classname, float damage, int damageType, float radiusScale, bool ignite)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || !KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            continue;

        SDKHooks_TakeDamage(entity, 0, 0, damage, damageType);
        if (ignite)
            IgniteEntity(entity, 1.0);
    }
}

void KMFZ_DamageHostilesInRing(int zone, float damage, int damageType, float innerScale, float outerScale, bool ignite)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;

        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZoneRing(origin, zone, innerScale, outerScale))
            continue;

        SDKHooks_TakeDamage(client, 0, 0, damage, damageType);
        if (ignite)
            IgniteEntity(client, 1.0);
    }

    KMFZ_DamageClassInRing(zone, "infected", damage, damageType, innerScale, outerScale, ignite);
    KMFZ_DamageClassInRing(zone, "witch", damage, damageType, innerScale, outerScale, ignite);
}

void KMFZ_DamageClassInRing(int zone, const char[] classname, float damage, int damageType, float innerScale, float outerScale, bool ignite)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || !KMFZ_IsPointInsideZoneRing(origin, zone, innerScale, outerScale))
            continue;

        SDKHooks_TakeDamage(entity, 0, 0, damage, damageType);
        if (ignite)
            IgniteEntity(entity, 1.0);
    }
}

void KMFZ_DamageSpecialInfectedInZone(int zone, float damage, int damageType, float radiusScale)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;

        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            SDKHooks_TakeDamage(client, 0, 0, damage, damageType);
    }
}

void KMFZ_SlowHostilesByVelocity(int zone, float multiplier, float radiusScale)
{
    KMFZ_ScaleHostilesVelocity(zone, multiplier, radiusScale);
}

void KMFZ_ScaleHostilesVelocity(int zone, float multiplier, float radiusScale)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;

        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            KMFZ_ScaleEntityVelocity(client, multiplier);
    }

    KMFZ_ScaleClassVelocityInZone(zone, "infected", multiplier, radiusScale);
    KMFZ_ScaleClassVelocityInZone(zone, "witch", multiplier, radiusScale);
}

void KMFZ_ScaleClassVelocityInZone(int zone, const char[] classname, float multiplier, float radiusScale)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
            continue;
        float origin[3];
        if (KMFZ_GetEntityOriginSafe(entity, origin) && KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            KMFZ_ScaleEntityVelocity(entity, multiplier);
    }
}

void KMFZ_ScaleEntityVelocity(int entity, float multiplier)
{
    if (!HasEntProp(entity, Prop_Data, "m_vecVelocity"))
        return;

    float velocity[3];
    GetEntPropVector(entity, Prop_Data, "m_vecVelocity", velocity);
    velocity[0] *= multiplier;
    velocity[1] *= multiplier;
    velocity[2] *= multiplier;
    TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
}

void KMFZ_SlowLivingPlayersInZone(int zone, float multiplier, float radiusScale)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client))
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            KMFZ_ScaleEntityVelocity(client, multiplier);
    }
}

void KMFZ_PushHostiles(int zone, float force, float radiusScale, bool pull)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            KMFZ_PushEntityFromPoint(client, KMFZ_g_vZonePos[zone], force, pull);
    }
    KMFZ_PushClassInZone(zone, "infected", force, radiusScale, pull);
    KMFZ_PushClassInZone(zone, "witch", force, radiusScale, pull);
}

void KMFZ_PushClassInZone(int zone, const char[] classname, float force, float radiusScale, bool pull)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
            continue;
        float origin[3];
        if (KMFZ_GetEntityOriginSafe(entity, origin) && KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            KMFZ_PushEntityFromPoint(entity, KMFZ_g_vZonePos[zone], force, pull);
    }
}

void KMFZ_PushEntityFromPoint(int entity, const float center[3], float force, bool pull)
{
    float origin[3];
    if (!KMFZ_GetEntityOriginSafe(entity, origin))
        return;

    float direction[3];
    if (pull)
    {
        direction[0] = center[0] - origin[0];
        direction[1] = center[1] - origin[1];
        direction[2] = (center[2] + 22.0) - origin[2];
    }
    else
    {
        direction[0] = origin[0] - center[0];
        direction[1] = origin[1] - center[1];
        direction[2] = 28.0;
    }

    if (NormalizeVector(direction, direction) <= 0.01)
        direction[2] = 1.0;

    float velocity[3] = {0.0, 0.0, 0.0};
    if (HasEntProp(entity, Prop_Data, "m_vecVelocity"))
        GetEntPropVector(entity, Prop_Data, "m_vecVelocity", velocity);

    velocity[0] += direction[0] * force;
    velocity[1] += direction[1] * force;
    velocity[2] += direction[2] * force * 0.45;
    TeleportEntity(entity, NULL_VECTOR, NULL_VECTOR, velocity);
}

void KMFZ_ProcessAntiTankField(int zone, float damage, bool damageTank)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        if (!HasEntProp(client, Prop_Send, "m_zombieClass") || GetEntProp(client, Prop_Send, "m_zombieClass") != KMFZ_ZOMBIECLASS_TANK)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, 1.55))
            continue;
        if (damageTank && damage > 0.0)
            SDKHooks_TakeDamage(client, 0, 0, damage, DMG_GENERIC);
        KMFZ_ScaleEntityVelocity(client, 0.80);
        KMFZ_PushEntityFromPoint(client, KMFZ_g_vZonePos[zone], 220.0, false);
    }
}

void KMFZ_HealSurvivorsInZone(int zone, int amount, float radiusScale)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;
        if (HasEntProp(client, Prop_Send, "m_isIncapacitated") && GetEntProp(client, Prop_Send, "m_isIncapacitated") != 0)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            continue;
        int hp = GetClientHealth(client);
        if (hp > 0 && hp < 100)
        {
            hp += amount;
            if (hp > 100) hp = 100;
            SetEntityHealth(client, hp);
        }
    }
}

void KMFZ_SupplyAmmoInZone(int zone, float now)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, 1.0) || now < KMFZ_g_fNextSupply[client])
            continue;
        KMFZ_GiveAmmo(client);
        KMFZ_g_fNextSupply[client] = now + KMFZ_g_cvSupplyCooldown.FloatValue;
    }
}

void KMFZ_GiveAmmo(int client)
{
    int flags = GetCommandFlags("give");
    SetCommandFlags("give", flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "give ammo");
    SetCommandFlags("give", flags);
}

void KMFZ_EnsureHordeDecoy(int zone)
{
    int entity = EntRefToEntIndex(KMFZ_g_iZoneAuxRef[zone]);
    if (entity != INVALID_ENT_REFERENCE && entity > MaxClients && IsValidEntity(entity))
        return;

    entity = CreateEntityByName("info_goal_infected_chase");
    if (entity == -1)
        return;
    DispatchSpawn(entity);
    ActivateEntity(entity);
    TeleportEntity(entity, KMFZ_g_vZonePos[zone], NULL_VECTOR, NULL_VECTOR);
    KMFZ_g_iZoneAuxRef[zone] = EntIndexToEntRef(entity);
}

void KMFZ_EnsureGeneratorLight(int zone)
{
    int entity = EntRefToEntIndex(KMFZ_g_iZoneAuxRef[zone]);
    if (entity != INVALID_ENT_REFERENCE && entity > MaxClients && IsValidEntity(entity))
        return;

    entity = CreateEntityByName("light_dynamic");
    if (entity == -1)
        return;

    DispatchKeyValue(entity, "_light", "200 220 255 255");
    DispatchKeyValue(entity, "brightness", "2");
    DispatchKeyValue(entity, "distance", "300");
    DispatchSpawn(entity);
    ActivateEntity(entity);
    float pos[3];
    pos[0] = KMFZ_g_vZonePos[zone][0];
    pos[1] = KMFZ_g_vZonePos[zone][1];
    pos[2] = KMFZ_g_vZonePos[zone][2] + 80.0;
    TeleportEntity(entity, pos, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(entity, "TurnOn");
    KMFZ_g_iZoneAuxRef[zone] = EntIndexToEntRef(entity);
}

void KMFZ_ProcessAutoTurret(int zone, float damage)
{
    int target = KMFZ_FindNearestHostile(zone, 2.35);
    if (target <= 0)
        return;
    SDKHooks_TakeDamage(target, 0, 0, damage, DMG_BULLET);
    if (KMFZ_g_cvVisuals.BoolValue)
        KMFZ_DrawBeamFromZoneToEntity(zone, target, KMFZ_ZONE_TURRET);
}

void KMFZ_BoostSurvivorsInZone(int zone, float radiusScale)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            continue;
        if (!HasEntProp(client, Prop_Data, "m_vecVelocity"))
            continue;
        float velocity[3];
        GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
        float horizontal = SquareRoot((velocity[0] * velocity[0]) + (velocity[1] * velocity[1]));
        if (horizontal > 20.0 && horizontal < 330.0)
        {
            velocity[0] *= 1.10;
            velocity[1] *= 1.10;
            TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
        }
    }
}

void KMFZ_TriggerZoneBlast(int zone, float damage, float radiusScale, float force)
{
    KMFZ_DamageHostilesInZone(zone, damage, DMG_BLAST, radiusScale, false, true);
    KMFZ_PushHostiles(zone, force, radiusScale, false);
    KMFZ_EmitZoneSound(zone, "ambient/explosions/explode_4.wav");

    if (KMFZ_g_cvVisuals.BoolValue && KMFZ_g_iBeamSprite > 0)
    {
        int color[4] = {255, 110, 15, 255};
        float radius = KMFZ_g_cvRadius.FloatValue * radiusScale;
        TE_SetupBeamRingPoint(KMFZ_g_vZonePos[zone], 16.0, radius, KMFZ_g_iBeamSprite, KMFZ_g_iBeamSprite, 0, 18, 0.45, 9.0, 0.0, color, 16, 0);
        TE_SendToAll();
    }
}

void KMFZ_EmitZoneSound(int zone, const char[] sound)
{
    if (KMFZ_IsSilencedAtPoint(KMFZ_g_vZonePos[zone]))
        return;
    EmitAmbientSound(sound, KMFZ_g_vZonePos[zone], SOUND_FROM_WORLD, SNDLEVEL_RAIDSIREN);
}

int KMFZ_CountHostilesInZone(int zone, float radiusScale)
{
    int count = 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            count++;
    }
    count += KMFZ_CountClassInZone(zone, "infected", radiusScale);
    count += KMFZ_CountClassInZone(zone, "witch", radiusScale);
    return count;
}

int KMFZ_CountClassInZone(int zone, const char[] classname, float radiusScale)
{
    int count = 0;
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
            continue;
        float origin[3];
        if (KMFZ_GetEntityOriginSafe(entity, origin) && KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            count++;
    }
    return count;
}

int KMFZ_FindNearestHostile(int zone, float radiusScale)
{
    int best = -1;
    float radius = KMFZ_g_cvRadius.FloatValue * radiusScale;
    float bestSq = radius * radius;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        float distSq = KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]);
        if (distSq <= bestSq)
        {
            bestSq = distSq;
            best = client;
        }
    }

    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "infected")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin))
            continue;
        float distSq = KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]);
        if (distSq <= bestSq)
        {
            bestSq = distSq;
            best = entity;
        }
    }
    return best;
}

void KMFZ_DrawDetectionBeams(int zone, float radiusScale)
{
    int shown = 0;
    for (int client = 1; client <= MaxClients && shown < 3; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
        {
            KMFZ_DrawBeamPoints(KMFZ_g_vZonePos[zone], origin, KMFZ_g_iZoneType[zone]);
            shown++;
        }
    }
}

void KMFZ_DrawBeamFromZoneToEntity(int zone, int entity, int type)
{
    float end[3];
    if (!KMFZ_GetEntityOriginSafe(entity, end))
        return;
    end[2] += 32.0;
    KMFZ_DrawBeamPoints(KMFZ_g_vZonePos[zone], end, type);
}

void KMFZ_DrawBeamPoints(const float start[3], const float end[3], int type)
{
    if (KMFZ_g_iBeamSprite <= 0)
        return;
    int color[4];
    KMFZ_GetZoneColor(type, color);
    TE_SetupBeamPoints(start, end, KMFZ_g_iBeamSprite, KMFZ_g_iBeamSprite, 0, 0, 0.15, 2.0, 1.0, 0, 0.0, color, 0);
    TE_SendToAll();
}

bool KMFZ_GetEntityOriginSafe(int entity, float origin[3])
{
    if (entity >= 1 && entity <= MaxClients)
    {
        if (!IsClientInGame(entity))
            return false;
        GetClientAbsOrigin(entity, origin);
        return true;
    }
    if (!IsValidEntity(entity))
        return false;
    if (HasEntProp(entity, Prop_Data, "m_vecAbsOrigin"))
    {
        GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", origin);
        return true;
    }
    if (HasEntProp(entity, Prop_Send, "m_vecOrigin"))
    {
        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", origin);
        return true;
    }
    return false;
}

bool KMFZ_IsPointInsideZone(const float point[3], int zone, float radiusScale)
{
    float radius = KMFZ_g_cvRadius.FloatValue * radiusScale;
    return KMFZ_DistanceSquared(point, KMFZ_g_vZonePos[zone]) <= radius * radius;
}

bool KMFZ_IsPointInsideZoneRing(const float point[3], int zone, float innerScale, float outerScale)
{
    float base = KMFZ_g_cvRadius.FloatValue;
    float distSq = KMFZ_DistanceSquared(point, KMFZ_g_vZonePos[zone]);
    float inner = base * innerScale;
    float outer = base * outerScale;
    return distSq >= inner * inner && distSq <= outer * outer;
}

float KMFZ_DistanceSquared(const float a[3], const float b[3])
{
    float dx = a[0] - b[0];
    float dy = a[1] - b[1];
    float dz = a[2] - b[2];
    return dx * dx + dy * dy + dz * dz;
}

void KMFZ_ProcessRadiation(int zone, float baseDamage)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, 1.25))
            continue;
        KMFZ_g_fRadiationExposure[client] += 0.50;
        if (KMFZ_g_cvFriendlyHazards.BoolValue)
        {
            float exposure = KMFZ_g_fRadiationExposure[client];
            if (exposure > 20.0) exposure = 20.0;
            float damage = baseDamage * (0.06 + exposure * 0.01);
            SDKHooks_TakeDamage(client, 0, 0, damage, DMG_GENERIC);
        }
    }
    KMFZ_DamageHostilesInZone(zone, baseDamage * 0.45, DMG_GENERIC, 1.25, false, true);
}

void KMFZ_UpdateRadiationDecay()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (KMFZ_g_fRadiationExposure[client] > 0.0)
        {
            KMFZ_g_fRadiationExposure[client] -= 0.15;
            if (KMFZ_g_fRadiationExposure[client] < 0.0)
                KMFZ_g_fRadiationExposure[client] = 0.0;
        }
    }
}

void KMFZ_UpdateClientGravity()
{
    float now = GetGameTime();
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client))
            continue;

        float origin[3];
        GetClientAbsOrigin(client, origin);
        float gravity = 1.0;
        bool found = false;

        for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
        {
            if (!KMFZ_g_bZoneEnabled[zone])
                continue;
            int type = KMFZ_ResolveRuntimeType(zone);
            if (type != KMFZ_ZONE_GRAVITY && type != KMFZ_ZONE_LOW_GRAVITY && type != KMFZ_ZONE_HIGH_GRAVITY)
                continue;
            if (!KMFZ_IsPointInsideZone(origin, zone, 1.20))
                continue;

            found = true;
            if (type == KMFZ_ZONE_LOW_GRAVITY)
                gravity = 0.45;
            else if (type == KMFZ_ZONE_HIGH_GRAVITY)
                gravity = 1.65;
            else
                gravity = ((RoundToFloor(now) / 6) % 2 == 0) ? 0.55 : 1.35;
            break;
        }

        if (found)
        {
            SetEntityGravity(client, gravity);
            KMFZ_g_bGravityTouched[client] = true;
        }
        else if (KMFZ_g_bGravityTouched[client])
        {
            SetEntityGravity(client, 1.0);
            KMFZ_g_bGravityTouched[client] = false;
        }
    }
}

void KMFZ_RestoreClientModifiers()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && KMFZ_g_bGravityTouched[client])
            SetEntityGravity(client, 1.0);
        KMFZ_g_bGravityTouched[client] = false;
    }
}

void KMFZ_LaunchHostiles(int zone, float force, float radiusScale)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            continue;
        float velocity[3] = {0.0, 0.0, 0.0};
        if (HasEntProp(client, Prop_Data, "m_vecVelocity"))
            GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
        velocity[2] += force;
        TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
    }
    KMFZ_PushClassInZone(zone, "infected", force, radiusScale, false);
}

void KMFZ_PushPhysicsProps(int zone, float force, float radiusScale)
{
    KMFZ_PushPhysicsClass(zone, "prop_physics", force, radiusScale);
    KMFZ_PushPhysicsClass(zone, "prop_physics_override", force, radiusScale);
}

void KMFZ_PushPhysicsClass(int zone, const char[] classname, float force, float radiusScale)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
            continue;
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || !KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            continue;
        KMFZ_PushEntityFromPoint(entity, KMFZ_g_vZonePos[zone], force, false);
    }
}

void KMFZ_PatrolHostiles(int zone, float radiusScale)
{
    float center[3];
    center[0] = KMFZ_g_vZonePos[zone][0];
    center[1] = KMFZ_g_vZonePos[zone][1];
    center[2] = KMFZ_g_vZonePos[zone][2];

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (!KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            continue;
        float dx = origin[0] - center[0];
        float dy = origin[1] - center[1];
        float len = SquareRoot(dx * dx + dy * dy);
        if (len < 1.0) len = 1.0;
        float velocity[3];
        velocity[0] = -dy / len * 65.0;
        velocity[1] = dx / len * 65.0;
        velocity[2] = 0.0;
        TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
    }
}

void KMFZ_ProcessNoSpawnZone(int zone)
{
    int entity = -1;
    while ((entity = FindEntityByClassname(entity, "infected")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;
        float origin[3];
        if (KMFZ_GetEntityOriginSafe(entity, origin) && KMFZ_IsPointInsideZone(origin, zone, 1.30))
            AcceptEntityInput(entity, "Kill");
    }
    KMFZ_PushHostiles(zone, 420.0, 1.30, false);
}

void KMFZ_ProcessObjectiveProgress(int zone, bool requireMajority, const char[] label)
{
    int inside = 0;
    int alive = 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;
        alive++;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, 1.20))
            inside++;
    }

    bool valid = requireMajority ? (alive > 0 && inside * 2 >= alive) : (inside > 0);
    if (!valid)
    {
        if (requireMajority && KMFZ_g_fZoneProgress[zone] > 0.0)
            KMFZ_g_fZoneProgress[zone] -= 0.50;
            if (KMFZ_g_fZoneProgress[zone] < 0.0) KMFZ_g_fZoneProgress[zone] = 0.0;
        return;
    }

    if (KMFZ_g_bZoneLatched[zone])
        return;

    KMFZ_g_fZoneProgress[zone] += 0.50;
    if (KMFZ_g_fZoneProgress[zone] >= KMFZ_g_cvHoldoutTime.FloatValue)
{
        KMFZ_g_bZoneLatched[zone] = true;
        PrintToChatAll("\x04[Kirin Zone]\x01 %s zone #%d complete.", label, zone + 1);
        KMFZ_EmitZoneSound(zone, "ui/pickup_secret01.wav");
        KMFZ_TriggerNextZoneOfType(zone, KMFZ_g_iZoneType[zone], 0, label);
    }
}

void KMFZ_ProcessExtraction(int zone)
{
    if (KMFZ_g_bZoneLatched[zone])
        return;

    int alive = 0;
    int inside = 0;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;
        alive++;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, 1.20))
            inside++;
    }

    if (alive > 0 && inside == alive)
    {
        KMFZ_g_bZoneLatched[zone] = true;
        PrintToChatAll("\x04[Kirin Zone]\x01 Extraction zone #%d: all living survivors gathered.", zone + 1);
        KMFZ_TriggerNearbyFinaleEntities(zone, 0);
    }
}

void KMFZ_TriggerNextZoneOfType(int zone, int type, int client, const char[] label)
{
    for (int i = zone + 1; i < KMFZ_g_iZoneCount; i++)
    {
        if (KMFZ_g_iZoneType[i] != type)
            continue;
        KMFZ_g_bZoneEnabled[i] = true;
        if (client > 0)
            PrintToChat(client, "\x04[Kirin Zone]\x01 %s: next marker is #%d.", label, i + 1);
        return;
    }
}

void KMFZ_EnableNextZoneIndex(int zone, int client)
{
    int next = zone + 1;
    if (next >= KMFZ_g_iZoneCount)
        return;
    KMFZ_g_bZoneEnabled[next] = true;
    KMFZ_SaveZonesForCurrentMap();
    if (client > 0)
        PrintToChat(client, "\x04[Kirin Zone]\x01 Event Chain enabled zone #%d (%s).", next + 1, KMFZ_g_sZoneNames[KMFZ_g_iZoneType[next]]);
}

void KMFZ_TeleportClientToNextZone(int client, int currentZone, int type)
{
    int target = -1;
    for (int offset = 1; offset < KMFZ_g_iZoneCount; offset++)
    {
        int i = (currentZone + offset) % KMFZ_g_iZoneCount;
        if (KMFZ_g_bZoneEnabled[i] && KMFZ_g_iZoneType[i] == type)
        {
            target = i;
            break;
        }
    }
    if (target == -1)
        return;

    float pos[3];
    pos[0] = KMFZ_g_vZonePos[target][0];
    pos[1] = KMFZ_g_vZonePos[target][1];
    pos[2] = KMFZ_g_vZonePos[target][2] + 12.0;
    TeleportEntity(client, pos, NULL_VECTOR, NULL_VECTOR);
    KMFZ_g_fTeleportCooldown[client] = GetGameTime() + 2.0;
}

void KMFZ_PushClientForward(int client, int zone, float force)
{
    float rad = DegToRad(KMFZ_g_fZoneYaw[zone]);
    float velocity[3];
    velocity[0] = Cosine(rad) * force;
    velocity[1] = Sine(rad) * force;
    velocity[2] = 80.0;
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
}

void KMFZ_ProcessLockdown(int zone, bool lock)
{
    KMFZ_SetNearbyDoors(zone, !lock, lock);
}

void KMFZ_ProcessSecurityDoors(int zone)
{
    bool hostiles = KMFZ_CountHostilesInZone(zone, 1.50) > 0;
    KMFZ_SetNearbyDoors(zone, !hostiles, hostiles);
}

void KMFZ_SetNearbyDoors(int zone, bool openDoor, bool lockDoor)
{
    KMFZ_SetNearbyDoorClass(zone, "prop_door_rotating", openDoor, lockDoor);
    KMFZ_SetNearbyDoorClass(zone, "prop_door_rotating_checkpoint", openDoor, lockDoor);
    KMFZ_SetNearbyDoorClass(zone, "func_door", openDoor, lockDoor);
    KMFZ_SetNearbyDoorClass(zone, "func_door_rotating", openDoor, lockDoor);
}

void KMFZ_SetNearbyDoorClass(int zone, const char[] classname, bool openDoor, bool lockDoor)
{
    int entity = -1;
    float maxSq = KMFZ_g_cvMapEntityRadius.FloatValue * KMFZ_g_cvMapEntityRadius.FloatValue;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]) > maxSq)
            continue;
        if (lockDoor)
        {
            AcceptEntityInput(entity, "Close");
            AcceptEntityInput(entity, "Lock");
        }
        else
        {
            AcceptEntityInput(entity, "Unlock");
            if (openDoor)
                AcceptEntityInput(entity, "Open");
        }
    }
}

void KMFZ_SetNearbyCheckpointDoors(int zone, bool openDoor)
{
    int entity = -1;
    float maxSq = KMFZ_g_cvMapEntityRadius.FloatValue * KMFZ_g_cvMapEntityRadius.FloatValue;
    while ((entity = FindEntityByClassname(entity, "prop_door_rotating_checkpoint")) != -1)
    {
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]) > maxSq)
            continue;
        AcceptEntityInput(entity, "Unlock");
        if (openDoor)
            AcceptEntityInput(entity, "Open");
    }
}

void KMFZ_SetNearbyLights(int zone, bool state)
{
    KMFZ_SetNearbyLightClass(zone, "light", state);
    KMFZ_SetNearbyLightClass(zone, "light_spot", state);
    KMFZ_SetNearbyLightClass(zone, "light_dynamic", state);
}

void KMFZ_SetNearbyLightClass(int zone, const char[] classname, bool state)
{
    int entity = -1;
    float maxSq = KMFZ_g_cvMapEntityRadius.FloatValue * KMFZ_g_cvMapEntityRadius.FloatValue;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]) > maxSq)
            continue;
        if (state)
            AcceptEntityInput(entity, "TurnOn");
        else
            AcceptEntityInput(entity, "TurnOff");
    }
}

void KMFZ_RepairNearbyEntities(int zone)
{
    KMFZ_RepairNearbyClass(zone, "prop_door_rotating");
    KMFZ_RepairNearbyClass(zone, "prop_door_rotating_checkpoint");
    KMFZ_RepairNearbyClass(zone, "func_breakable");
    KMFZ_RepairNearbyClass(zone, "prop_physics");
}

void KMFZ_RepairNearbyClass(int zone, const char[] classname)
{
    int entity = -1;
    float maxSq = KMFZ_g_cvMapEntityRadius.FloatValue * KMFZ_g_cvMapEntityRadius.FloatValue;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]) > maxSq)
            continue;
        if (!HasEntProp(entity, Prop_Data, "m_iHealth"))
            continue;
        int maxHealth = HasEntProp(entity, Prop_Data, "m_iMaxHealth") ? GetEntProp(entity, Prop_Data, "m_iMaxHealth") : 0;
        if (maxHealth <= 0) maxHealth = 500;
        SetEntProp(entity, Prop_Data, "m_iHealth", maxHealth);
    }
}

void KMFZ_ProcessNearbyClassInput(int zone, const char[] classname, const char[] input, float radius)
{
    int entity = -1;
    float maxSq = radius * radius;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]) > maxSq)
            continue;
        AcceptEntityInput(entity, input);
    }
}

void KMFZ_TriggerNearbyLogic(int zone, int activator)
{
    KMFZ_TriggerNearbyClassInput(zone, "logic_relay", "Trigger", activator);
    KMFZ_TriggerNearbyClassInput(zone, "func_button", "Use", activator);
}

void KMFZ_TriggerNearbyFinaleEntities(int zone, int activator)
{
    KMFZ_TriggerNearbyClassInput(zone, "trigger_finale", "Use", activator);
    KMFZ_TriggerNearbyClassInput(zone, "logic_relay", "Trigger", activator);
}

void KMFZ_TriggerNearbyClassInput(int zone, const char[] classname, const char[] input, int activator)
{
    int entity = -1;
    float maxSq = KMFZ_g_cvMapEntityRadius.FloatValue * KMFZ_g_cvMapEntityRadius.FloatValue;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        float origin[3];
        if (!KMFZ_GetEntityOriginSafe(entity, origin) || KMFZ_DistanceSquared(origin, KMFZ_g_vZonePos[zone]) > maxSq)
            continue;
        AcceptEntityInput(entity, input, activator, activator);
    }
}

void KMFZ_ProcessVirtualMovingHazard(int zone, float now, bool rotate, float baseDamage)
{
    float center[3];
    center[0] = KMFZ_g_vZonePos[zone][0];
    center[1] = KMFZ_g_vZonePos[zone][1];
    center[2] = KMFZ_g_vZonePos[zone][2];

    float offset = KMFZ_g_cvRadius.FloatValue * 0.85;
    if (rotate)
    {
        float angle = now * 1.25;
        center[0] += Cosine(angle) * offset;
        center[1] += Sine(angle) * offset;
    }
    else
    {
        center[0] += Sine(now * 1.5) * offset;
    }

    KMFZ_DamageHostilesNearPoint(center, KMFZ_g_cvRadius.FloatValue * 0.45, baseDamage * 0.70, DMG_GENERIC);
    if (KMFZ_g_cvVisuals.BoolValue)
        KMFZ_DrawVirtualRing(center, zone);
}

void KMFZ_DamageHostilesNearPoint(const float center[3], float radius, float damage, int damageType)
{
    float radiusSq = radius * radius;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_DistanceSquared(origin, center) <= radiusSq)
            SDKHooks_TakeDamage(client, 0, 0, damage, damageType);
    }
}

void KMFZ_DrawVirtualRing(const float center[3], int zone)
{
    if (KMFZ_g_iBeamSprite <= 0)
        return;
    int color[4];
    KMFZ_GetZoneColor(KMFZ_g_iZoneType[zone], color);
    TE_SetupBeamRingPoint(center, 8.0, KMFZ_g_cvRadius.FloatValue * 0.45, KMFZ_g_iBeamSprite, KMFZ_g_iBeamSprite, 0, 8, 0.25, 3.0, 0.0, color, 8, 0);
    TE_SendToAll();
}

void KMFZ_ProcessSpawnerZone(int zone, float now, const char[] kind)
{
    if (now < KMFZ_g_fZoneCooldown[zone] || !KMFZ_AnySurvivorInsideZone(zone, 1.45))
        return;

    if (StrEqual(kind, "common"))
        KMFZ_SpawnViaCheat("common");
    else if (StrEqual(kind, "tank"))
        KMFZ_SpawnViaCheat("tank");
    else if (StrEqual(kind, "witch"))
        KMFZ_SpawnViaCheat("witch");
    else
        KMFZ_SpawnRandomSI();

    KMFZ_g_fZoneCooldown[zone] = now + 20.0;
}

void KMFZ_ProcessPanicSpawner(int zone, float now)
{
    if (now < KMFZ_g_fZoneCooldown[zone] || !KMFZ_AnySurvivorInsideZone(zone, 1.30))
        return;
    KMFZ_ForcePanicEvent();
    KMFZ_g_fZoneCooldown[zone] = now + 30.0;
}

void KMFZ_ProcessAmbush(int zone, float now)
{
    if (now < KMFZ_g_fZoneCooldown[zone] || !KMFZ_AnySurvivorInsideZone(zone, 1.20))
        return;
    KMFZ_SpawnRandomSI();
    KMFZ_SpawnRandomSI();
    KMFZ_g_fZoneCooldown[zone] = now + 30.0;
}

void KMFZ_ProcessBossArena(int zone, float now)
{
    if (!KMFZ_AnySurvivorInsideZone(zone, 1.30))
        return;
    KMFZ_ProcessLockdown(zone, true);
    if (!KMFZ_g_bZoneLatched[zone])
    {
        KMFZ_SpawnViaCheat("tank");
        KMFZ_g_bZoneLatched[zone] = true;
        KMFZ_g_fZoneCooldown[zone] = now + 10.0;
    }
    if (!KMFZ_AnyTankAlive())
        KMFZ_ProcessLockdown(zone, false);
}

bool KMFZ_AnyTankAlive()
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_INFECTED)
            continue;
        if (HasEntProp(client, Prop_Send, "m_zombieClass") && GetEntProp(client, Prop_Send, "m_zombieClass") == KMFZ_ZOMBIECLASS_TANK)
            return true;
    }
    return false;
}

bool KMFZ_AnySurvivorInsideZone(int zone, float radiusScale)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client) || GetClientTeam(client) != KMFZ_TEAM_SURVIVOR)
            continue;
        float origin[3];
        GetClientAbsOrigin(client, origin);
        if (KMFZ_IsPointInsideZone(origin, zone, radiusScale))
            return true;
    }
    return false;
}

void KMFZ_SpawnRandomSI()
{
    static const char si[][] = {"smoker", "boomer", "hunter", "spitter", "jockey", "charger"};
    KMFZ_SpawnViaCheat(si[GetRandomInt(0, sizeof(si) - 1)]);
}

void KMFZ_SpawnViaCheat(const char[] kind)
{
    int client = KMFZ_FindAnyAliveSurvivor();
    if (client <= 0)
        return;
    int flags = GetCommandFlags("z_spawn_old");
    SetCommandFlags("z_spawn_old", flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "z_spawn_old %s auto", kind);
    SetCommandFlags("z_spawn_old", flags);
}

void KMFZ_ForcePanicEvent()
{
    int client = KMFZ_FindAnyAliveSurvivor();
    if (client <= 0)
        return;
    int flags = GetCommandFlags("director_force_panic_event");
    SetCommandFlags("director_force_panic_event", flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "director_force_panic_event");
    SetCommandFlags("director_force_panic_event", flags);
}

int KMFZ_FindAnyAliveSurvivor()
{
    for (int client = 1; client <= MaxClients; client++)
        if (IsClientInGame(client) && IsPlayerAlive(client) && GetClientTeam(client) == KMFZ_TEAM_SURVIVOR)
            return client;
    return 0;
}

void KMFZ_MaintainSupplyEntity(int zone, float now, const char[] classname, int maxNearby)
{
    if (now < KMFZ_g_fZoneCooldown[zone])
        return;
    if (KMFZ_CountEntitiesByClassNear(classname, KMFZ_g_vZonePos[zone], 120.0) >= maxNearby)
        return;

    int entity = CreateEntityByName(classname);
    if (entity == -1)
        return;
    DispatchSpawn(entity);
    ActivateEntity(entity);
    float pos[3];
    pos[0] = KMFZ_g_vZonePos[zone][0];
    pos[1] = KMFZ_g_vZonePos[zone][1];
    pos[2] = KMFZ_g_vZonePos[zone][2] + 12.0;
    TeleportEntity(entity, pos, NULL_VECTOR, NULL_VECTOR);
    KMFZ_g_fZoneCooldown[zone] = now + KMFZ_g_cvSupplyCooldown.FloatValue;
}

void KMFZ_MaintainThrowableSupply(int zone, float now)
{
    if (now < KMFZ_g_fZoneCooldown[zone])
        return;
    static const char items[][] = {"weapon_molotov", "weapon_pipe_bomb", "weapon_vomitjar"};
    KMFZ_MaintainSupplyEntity(zone, now, items[GetRandomInt(0, sizeof(items) - 1)], 1);
}

int KMFZ_CountEntitiesByClassNear(const char[] classname, const float center[3], float radius)
{
    int count = 0;
    int entity = -1;
    float radiusSq = radius * radius;
    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        float origin[3];
        if (KMFZ_GetEntityOriginSafe(entity, origin) && KMFZ_DistanceSquared(origin, center) <= radiusSq)
            count++;
    }
    return count;
}

void KMFZ_ProcessInteractiveObjectZone(int zone, float now)
{
    if (now < KMFZ_g_fZoneCooldown[zone])
        return;
    int found = KMFZ_CountClassInZone(zone, "weapon_gascan", 1.10)
        + KMFZ_CountClassInZone(zone, "weapon_gnome", 1.10)
        + KMFZ_CountClassInZone(zone, "weapon_cola_bottles", 1.10);
    if (found <= 0)
        return;
    PrintToChatAll("\x04[Kirin Zone]\x01 Interactive Object Zone #%d detected gascan/gnome/cola.", zone + 1);
    KMFZ_TriggerNearbyLogic(zone, 0);
    KMFZ_g_fZoneCooldown[zone] = now + 5.0;
}

bool KMFZ_IsSilencedAtPoint(const float point[3])
{
    for (int zone = 0; zone < KMFZ_g_iZoneCount; zone++)
    {
        if (!KMFZ_g_bZoneEnabled[zone] || KMFZ_ResolveRuntimeType(zone) != KMFZ_ZONE_SILENCE)
            continue;
        if (KMFZ_IsPointInsideZone(point, zone, 1.30))
            return true;
    }
    return false;
}

void KMFZ_ProcessZoneManualTrigger(int zone, int client)
{
    if (zone < 0 || zone >= KMFZ_g_iZoneCount)
        return;
    int type = KMFZ_ResolveRuntimeType(zone);
    switch (type)
    {
        case KMFZ_ZONE_MANUAL_TRAP:
        {
            KMFZ_TriggerZoneBlast(zone, 180.0, 1.65, 480.0);
        }
        case KMFZ_ZONE_BRIDGE_CONTROL:
        {
            KMFZ_TriggerNearbyLogic(zone, client);
            KMFZ_ProcessNearbyClassInput(zone, "func_movelinear", "Open", KMFZ_g_cvMapEntityRadius.FloatValue);
        }
        case KMFZ_ZONE_ELEVATOR:
        {
            KMFZ_TriggerNearbyLogic(zone, client);
            KMFZ_ProcessNearbyClassInput(zone, "func_movelinear", "Open", KMFZ_g_cvMapEntityRadius.FloatValue);
        }
        case KMFZ_ZONE_SCRIPTED_EVENT:
        {
            KMFZ_TriggerNearbyLogic(zone, client);
        }
        case KMFZ_ZONE_WINDOW_CONTROL:
        {
            KMFZ_ProcessNearbyClassInput(zone, "func_breakable", "Break", KMFZ_g_cvMapEntityRadius.FloatValue);
        }
        case KMFZ_ZONE_WALL_CONTROL:
        {
            KMFZ_ProcessNearbyClassInput(zone, "func_brush", "Toggle", KMFZ_g_cvMapEntityRadius.FloatValue);
        }
        default:
        {
            KMFZ_TriggerZoneBlast(zone, KMFZ_g_cvDamage.FloatValue * 2.0, 1.35, 260.0);
        }
    }
    if (client > 0)
        PrintToChat(client, "\x04[Kirin Zone]\x01 Triggered #%d: %s.", zone + 1, KMFZ_g_sZoneNames[KMFZ_g_iZoneType[zone]]);
}

public Action KMFZ_Command_ZoneMenu(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    KMFZ_ShowMainMenu(client);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneType(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    if (args < 1)
    {
        KMFZ_ShowCategoryMenu(client);
        return Plugin_Handled;
    }
    char arg[16];
    GetCmdArg(1, arg, sizeof(arg));
    int type = StringToInt(arg);
    if (!KMFZ_IsValidZoneType(type))
    {
        ReplyToCommand(client, "[Kirin Zone] Type mesti 1-100.");
        return Plugin_Handled;
    }
    KMFZ_g_iSelectedType[client] = type;
    ReplyToCommand(client, "[Kirin Zone] Selected Type %d: %s.", type, KMFZ_g_sZoneNames[type]);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneMark(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    if (args >= 1)
    {
        char arg[16];
        GetCmdArg(1, arg, sizeof(arg));
        int type = StringToInt(arg);
        if (!KMFZ_IsValidZoneType(type))
        {
            ReplyToCommand(client, "[Kirin Zone] Type mesti 1-100.");
            return Plugin_Handled;
        }
        KMFZ_g_iSelectedType[client] = type;
    }
    KMFZ_AddZoneAtAim(client);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneDelete(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    int index = -1;
    if (args >= 1)
    {
        char arg[16];
        GetCmdArg(1, arg, sizeof(arg));
        index = StringToInt(arg) - 1;
    }
    if (index < 0 || index >= KMFZ_g_iZoneCount)
        index = KMFZ_FindNearestZoneToClientAim(client, 320.0);
    KMFZ_DeleteZoneByIndex(client, index);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneOn(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    if (args < 1)
    {
        ReplyToCommand(client, "[Kirin Zone] Usage: sm_zoneon <index|all>");
        return Plugin_Handled;
    }
    char arg[16];
    GetCmdArg(1, arg, sizeof(arg));
    KMFZ_SetZoneEnabledFromArg(client, arg, true);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneOff(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    if (args < 1)
    {
        ReplyToCommand(client, "[Kirin Zone] Usage: sm_zoneoff <index|all>");
        return Plugin_Handled;
    }
    char arg[16];
    GetCmdArg(1, arg, sizeof(arg));
    KMFZ_SetZoneEnabledFromArg(client, arg, false);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneOnly(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    if (args < 1)
    {
        ReplyToCommand(client, "[Kirin Zone] Usage: sm_zoneonly <index>");
        return Plugin_Handled;
    }
    char arg[16];
    GetCmdArg(1, arg, sizeof(arg));
    int index = StringToInt(arg) - 1;
    if (index < 0 || index >= KMFZ_g_iZoneCount)
    {
        ReplyToCommand(client, "[Kirin Zone] Index tidak sah.");
        return Plugin_Handled;
    }
    for (int i = 0; i < KMFZ_g_iZoneCount; i++)
        KMFZ_g_bZoneEnabled[i] = (i == index);
    KMFZ_SaveZonesForCurrentMap();
    ReplyToCommand(client, "[Kirin Zone] Only #%d enabled: %s.", index + 1, KMFZ_g_sZoneNames[KMFZ_g_iZoneType[index]]);
    return Plugin_Handled;
}

public Action KMFZ_Command_GlobalOn(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    KMFZ_SetMasterActive(true);
    ReplyToCommand(client, "[Kirin Zone] Global processing ON.");
    return Plugin_Handled;
}

public Action KMFZ_Command_GlobalOff(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    KMFZ_SetMasterActive(false);
    ReplyToCommand(client, "[Kirin Zone] Global processing OFF.");
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneTrigger(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    int index = -1;
    if (args >= 1)
    {
        char arg[16];
        GetCmdArg(1, arg, sizeof(arg));
        index = StringToInt(arg) - 1;
    }
    if (index < 0 || index >= KMFZ_g_iZoneCount)
        index = KMFZ_FindNearestZoneToClientAim(client, 500.0);
    if (index == -1)
    {
        ReplyToCommand(client, "[Kirin Zone] Tiada zone dekat sasaran.");
        return Plugin_Handled;
    }
    KMFZ_ProcessZoneManualTrigger(index, client);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZonePreview(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    KMFZ_PreviewAllZones(client);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneList(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    PrintToConsole(client, "========== Kirin Universal Zones: %s =========", KMFZ_g_sCurrentMap);
    for (int i = 0; i < KMFZ_g_iZoneCount; i++)
    {
        PrintToConsole(client, "#%d | %s | %s | %.1f %.1f %.1f | yaw %.1f",
            i + 1,
            KMFZ_g_bZoneEnabled[i] ? "ON" : "OFF",
            KMFZ_g_sZoneNames[KMFZ_g_iZoneType[i]],
            KMFZ_g_vZonePos[i][0], KMFZ_g_vZonePos[i][1], KMFZ_g_vZonePos[i][2], KMFZ_g_fZoneYaw[i]);
    }
    ReplyToCommand(client, "[Kirin Zone] %d zone(s). Full list printed to console.", KMFZ_g_iZoneCount);
    return Plugin_Handled;
}

public Action KMFZ_Command_ZoneReload(int client, int args)
{
    if (!KMFZ_IsUsableAdmin(client))
        return Plugin_Handled;
    bool active = KMFZ_g_bMasterActive;
    KMFZ_SetMasterActive(false);
    KMFZ_LoadZonesForCurrentMap();
    if (active) KMFZ_SetMasterActive(true);
    ReplyToCommand(client, "[Kirin Zone] Reloaded %d zone(s).", KMFZ_g_iZoneCount);
    return Plugin_Handled;
}

bool KMFZ_IsUsableAdmin(int client)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client))
    {
        ReplyToCommand(client, "[Kirin Zone] Command mesti digunakan oleh player dalam game.");
        return false;
    }
    return true;
}

// ============================================================================
// MENU PAGE MEMORY
// ============================================================================
// Same behaviour as Kirin Menu: after using an item or returning from a
// submenu, reopen the same menu page instead of jumping back to page 1.
void KMFZ_GetMenuPageMemoryKey(Menu menu, char[] key, int maxlen)
{
    menu.GetTitle(key, maxlen);

    // The first title line is the stable menu identity. Dynamic status lines
    // below it must not create a different memory key every refresh.
    int newline = FindCharInString(key, '\n');
    if (newline != -1)
        key[newline] = '\0';
}

void KMFZ_RememberMenuPage(int client, Menu menu, int item)
{
    if (client <= 0 || client > MaxClients || item < 0 || KMFZ_g_mMenuPages[client] == null)
        return;

    char key[128];
    KMFZ_GetMenuPageMemoryKey(menu, key, sizeof(key));

    int pageStart = GetMenuSelectionPosition();
    if (pageStart < 0)
        pageStart = 0;

    KMFZ_g_mMenuPages[client].SetValue(key, pageStart, true);
}

void KMFZ_DisplayMenuRemembered(int client, Menu menu)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client) || KMFZ_g_mMenuPages[client] == null)
    {
        menu.Display(client, MENU_TIME_FOREVER);
        return;
    }

    char key[128];
    KMFZ_GetMenuPageMemoryKey(menu, key, sizeof(key));

    int pageStart = 0;
    if (KMFZ_g_mMenuPages[client].GetValue(key, pageStart))
    {
        int itemCount = menu.ItemCount;
        if (itemCount <= 0 || pageStart < 0 || pageStart >= itemCount)
            pageStart = 0;

        menu.DisplayAt(client, pageStart, MENU_TIME_FOREVER);
        return;
    }

    menu.Display(client, MENU_TIME_FOREVER);
}

void KMFZ_ResetMenuPageMemory(int client)
{
    if (client <= 0 || client > MaxClients)
        return;

    if (KMFZ_g_mMenuPages[client] != null)
        delete KMFZ_g_mMenuPages[client];

    KMFZ_g_mMenuPages[client] = new StringMap();
}

void KMFZ_ClearMenuPageMemory(int client)
{
    if (client <= 0 || client > MaxClients)
        return;

    if (KMFZ_g_mMenuPages[client] != null)
    {
        delete KMFZ_g_mMenuPages[client];
        KMFZ_g_mMenuPages[client] = null;
    }
}

void KMFZ_ShowMainMenu(int client)
{
    Menu menu = new Menu(KMFZ_Handler_MainMenu);
    menu.SetTitle(
        "== Kirin Universal Zones ==\nMap: %s | Zones: %d | Effects: %d\nADD -> SELECT EFFECT -> AUTO ON",
        KMFZ_g_sCurrentMap,
        KMFZ_g_iZoneCount,
        KMFZ_CountSelectableZoneTypes()
    );

    menu.AddItem("add", "ADD ZONE");
    menu.AddItem("toggle", "Toggle Nearest Zone ON/OFF");
    menu.AddItem("delete", "Delete Nearest Zone");
    menu.AddItem("preview", "Preview All Zones");
    menu.AddItem("save", "Save Zones");
    menu.AddItem("reload", "Reload Zones");

    menu.ExitBackButton = true;
    KMFZ_DisplayMenuRemembered(client, menu);
}

public int KMFZ_Handler_MainMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KM2_Tools(client, KM2_FIREZONE);
        return 0;
    }
    if (action == MenuAction_Select)
    {
        KMFZ_RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "add"))
        {
            KMFZ_BeginSimpleAddFlow(client);
            return 0;
        }
        else if (StrEqual(info, "toggle"))
        {
            KMFZ_ToggleNearestZone(client);
        }
        else if (StrEqual(info, "delete"))
        {
            KMFZ_DeleteZoneByIndex(client, KMFZ_FindNearestZoneToClientAim(client, 320.0));
        }
        else if (StrEqual(info, "preview"))
        {
            KMFZ_PreviewAllZones(client);
        }
        else if (StrEqual(info, "save"))
        {
            KMFZ_SaveZonesForCurrentMap();
            PrintToChat(client, "\x04[Kirin Zone]\x01 Zones saved for map %s.", KMFZ_g_sCurrentMap);
        }
        else if (StrEqual(info, "reload"))
        {
            KMFZ_SetMasterActive(false);
            KMFZ_LoadZonesForCurrentMap();

            // Simple flow: every saved enabled zone becomes live immediately.
            if (KMFZ_g_iZoneCount > 0)
                KMFZ_SetMasterActive(true);

            PrintToChat(client, "\x04[Kirin Zone]\x01 Reloaded %d zone(s). Active zones terus hidup.", KMFZ_g_iZoneCount);
        }

        KMFZ_ShowMainMenu(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void KMFZ_BeginSimpleAddFlow(int client)
{
    if (KMFZ_g_iZoneCount >= KMFZ_MAX_ZONES)
    {
        PrintToChat(client, "\x04[Kirin Zone]\x01 Maximum %d markers reached.", KMFZ_MAX_ZONES);
        return;
    }

    float pos[3];
    if (!KMFZ_GetGroundAimPosition(client, pos))
    {
        PrintToChat(client, "\x04[Kirin Zone]\x01 Aim tanah/tempat yang mahu ditanda dahulu.");
        KMFZ_ShowMainMenu(client);
        return;
    }

    int duplicate = KMFZ_FindNearestZone(pos, 32.0);
    if (duplicate != -1)
    {
        PrintToChat(
            client,
            "\x04[Kirin Zone]\x01 Sudah ada mark #%d (%s) dekat tempat itu.",
            duplicate + 1,
            KMFZ_g_sZoneNames[KMFZ_g_iZoneType[duplicate]]
        );
        KMFZ_ShowMainMenu(client);
        return;
    }

    float angles[3];
    GetClientEyeAngles(client, angles);

    KMFZ_g_vPendingAddPos[client][0] = pos[0];
    KMFZ_g_vPendingAddPos[client][1] = pos[1];
    KMFZ_g_vPendingAddPos[client][2] = pos[2];
    KMFZ_g_fPendingAddYaw[client] = angles[1];
    KMFZ_g_bPendingAdd[client] = true;

    PrintToChat(client, "\x04[Kirin Zone]\x01 Posisi zone ditanda. Sekarang pilih efek.");
    KMFZ_ShowCategoryMenu(client);
}

void KMFZ_ShowCategoryMenu(int client)
{
    Menu menu = new Menu(KMFZ_Handler_CategoryMenu);

    if (KMFZ_g_bPendingAdd[client])
        menu.SetTitle("== ADD ZONE: SELECT EFFECT CATEGORY ==\nPilih efek -> zone terus hidup.");
    else
        menu.SetTitle("== Select Zone Category ==");

    for (int category = 1; category <= 10; category++)
    {
        int first = (category - 1) * 10 + 1;
        int last = first + 9;
        int available = KMFZ_CountSelectableTypesInCategory(category);

        char info[8];
        char text[96];

        IntToString(category, info, sizeof(info));
        FormatEx(text, sizeof(text), "%d-%d | %d available", first, last, available);
        menu.AddItem(info, text, available > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    KMFZ_DisplayMenuRemembered(client, menu);
}

public int KMFZ_Handler_CategoryMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        KMFZ_RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int category = StringToInt(info);
        KMFZ_g_iSelectedCategory[client] = category;
        KMFZ_ShowTypeMenu(client, category);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        if (KMFZ_g_bPendingAdd[client])
        {
            KMFZ_g_bPendingAdd[client] = false;
            PrintToChat(client, "\x04[Kirin Zone]\x01 Add Zone dibatalkan.");
        }

        KMFZ_ShowMainMenu(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void KMFZ_ShowTypeMenu(int client, int category)
{
    if (category < 1 || category > 10)
        category = 1;

    int first = (category - 1) * 10 + 1;
    int last = first + 9;

    Menu menu = new Menu(KMFZ_Handler_TypeMenu);
    if (KMFZ_g_bPendingAdd[client])
        menu.SetTitle("== ADD ZONE: SELECT EFFECT %d-%d ==\nPilih satu -> terus hidup", first, last);
    else
        menu.SetTitle("== Zone Types %d-%d ==", first, last);

    for (int type = first; type <= last; type++)
    {
        if (!KMFZ_IsValidZoneType(type))
            continue;

        char info[8];
        char text[96];

        IntToString(type, info, sizeof(info));

        if (KMFZ_g_bPendingAdd[client])
            FormatEx(text, sizeof(text), "%d. %s", type, KMFZ_g_sZoneNames[type]);
        else
            FormatEx(
                text,
                sizeof(text),
                "%d. %s%s",
                type,
                KMFZ_g_sZoneNames[type],
                KMFZ_g_iSelectedType[client] == type ? " [SELECTED]" : ""
            );

        menu.AddItem(info, text);
    }

    menu.ExitBackButton = true;
    KMFZ_DisplayMenuRemembered(client, menu);
}

public int KMFZ_Handler_TypeMenu(Menu menu, MenuAction action, int client, int item)
{
if (action == MenuAction_Select)
    {
        KMFZ_RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int type = StringToInt(info);

        if (KMFZ_IsValidZoneType(type))
        {
            KMFZ_g_iSelectedType[client] = type;

            if (KMFZ_g_bPendingAdd[client])
            {
                KMFZ_AddZoneAtPosition(
                    client,
                    KMFZ_g_vPendingAddPos[client],
                    KMFZ_g_fPendingAddYaw[client],
                    type,
                    true
                );

                KMFZ_g_bPendingAdd[client] = false;
                KMFZ_ShowMainMenu(client);
                return 0;
            }
        }

        KMFZ_ShowTypeMenu(client, KMFZ_g_iSelectedCategory[client]);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KMFZ_ShowCategoryMenu(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

bool KMFZ_IsValidZoneType(int type)
{
    // All 100 Universal Zone IDs remain selectable.
    // Some IDs are only COMMENT-MARKED as overlapping with Safezone;
    // they are intentionally NOT disabled or removed.
    return type >= 1 && type <= KMFZ_MAX_ZONE_TYPE;
}

int KMFZ_CountSelectableZoneTypes()
{
    return KMFZ_MAX_ZONE_TYPE;
}

int KMFZ_CountSelectableTypesInCategory(int category)
{
    if (category < 1 || category > 10)
        return 0;

    return 10;
}

void KMFZ_AddZoneAtAim(int client)
{
    if (KMFZ_g_iZoneCount >= KMFZ_MAX_ZONES)
    {
        PrintToChat(client, "\x04[Kirin Zone]\x01 Maximum %d markers reached.", KMFZ_MAX_ZONES);
        return;
    }

    float pos[3];
    if (!KMFZ_GetGroundAimPosition(client, pos))
    {
        PrintToChat(client, "\x04[Kirin Zone]\x01 No valid ground at crosshair.");
        return;
    }

    float angles[3];
    GetClientEyeAngles(client, angles);

    KMFZ_AddZoneAtPosition(
        client,
        pos,
        angles[1],
        KMFZ_g_iSelectedType[client],
        true
    );
}

void KMFZ_AddZoneAtPosition(int client, const float pos[3], float yaw, int type, bool autoActivate)
{
    if (!KMFZ_IsValidZoneType(type))
    {
        if (client > 0)
            PrintToChat(client, "\x04[Kirin Zone]\x01 Invalid zone type.");
        return;
    }

    if (KMFZ_g_iZoneCount >= KMFZ_MAX_ZONES)
    {
        if (client > 0)
            PrintToChat(client, "\x04[Kirin Zone]\x01 Maximum %d markers reached.", KMFZ_MAX_ZONES);
        return;
    }

    int duplicate = KMFZ_FindNearestZone(pos, 32.0);
    if (duplicate != -1)
    {
        if (client > 0)
        {
            PrintToChat(
                client,
                "\x04[Kirin Zone]\x01 A marker already exists here: #%d %s.",
                duplicate + 1,
                KMFZ_g_sZoneNames[KMFZ_g_iZoneType[duplicate]]
            );
        }
        return;
    }

    int index = KMFZ_g_iZoneCount;

    KMFZ_g_vZonePos[index][0] = pos[0];
    KMFZ_g_vZonePos[index][1] = pos[1];
    KMFZ_g_vZonePos[index][2] = pos[2];
    KMFZ_g_fZoneYaw[index] = yaw;
    KMFZ_g_iZoneType[index] = type;
    KMFZ_g_iRuntimeType[index] = 0;
    KMFZ_g_bZoneEnabled[index] = true;
    KMFZ_g_fZoneCooldown[index] = 0.0;
    KMFZ_g_fZoneProgress[index] = 0.0;
    KMFZ_g_bZoneLatched[index] = false;
    KMFZ_g_iZoneAuxRef[index] = INVALID_ENT_REFERENCE;

    for (int c = 1; c <= MaxClients; c++)
        KMFZ_g_bClientInside[index][c] = false;

    KMFZ_g_iZoneCount++;

    KMFZ_SaveZonesForCurrentMap();

    // Simple mode behavior: a newly added zone is immediately alive.
    if (autoActivate)
    {
        if (!KMFZ_g_bMasterActive)
            KMFZ_SetMasterActive(true);

        // Random Defence needs a runtime choice immediately when master was
        // already active before this marker was added.
        if (KMFZ_g_iZoneType[index] == KMFZ_ZONE_RANDOM_DEFENCE)
            KMFZ_g_iRuntimeType[index] = KMFZ_GetRandomDefenceType();

        KMFZ_SyncFireZoneEffects();
        KMFZ_SyncZoneMarkers();
    }

    if (client > 0)
    {
        KMFZ_ShowZoneMarker(client, index);
        PrintToChat(
            client,
            "\x04[Kirin Zone]\x01 #%d created: \x03%d. %s\x01 | \x04AUTO ON\x01.",
            index + 1,
            KMFZ_g_iZoneType[index],
            KMFZ_g_sZoneNames[KMFZ_g_iZoneType[index]]
        );
    }
}

void KMFZ_DeleteZoneByIndex(int client, int index)
{
    if (index < 0 || index >= KMFZ_g_iZoneCount)
    {
        if (client > 0) PrintToChat(client, "\x04[Kirin Zone]\x01 No valid zone selected.");
        return;
    }

    int aux = EntRefToEntIndex(KMFZ_g_iZoneAuxRef[index]);
    if (aux != INVALID_ENT_REFERENCE && aux > MaxClients && IsValidEntity(aux))
        AcceptEntityInput(aux, "Kill");

    // Runtime visual refs are indexed by zone number. Clear all first so
    // index compaction cannot attach an old marker to the wrong saved zone.
    KMFZ_DestroyAllFireEffects();
    KMFZ_DestroyAllZoneMarkers();

    for (int i = index; i < KMFZ_g_iZoneCount - 1; i++)
    {
        KMFZ_g_vZonePos[i][0] = KMFZ_g_vZonePos[i + 1][0];
        KMFZ_g_vZonePos[i][1] = KMFZ_g_vZonePos[i + 1][1];
        KMFZ_g_vZonePos[i][2] = KMFZ_g_vZonePos[i + 1][2];
        KMFZ_g_fZoneYaw[i] = KMFZ_g_fZoneYaw[i + 1];
        KMFZ_g_iZoneType[i] = KMFZ_g_iZoneType[i + 1];
        KMFZ_g_iRuntimeType[i] = KMFZ_g_iRuntimeType[i + 1];
        KMFZ_g_bZoneEnabled[i] = KMFZ_g_bZoneEnabled[i + 1];
        KMFZ_g_fZoneCooldown[i] = KMFZ_g_fZoneCooldown[i + 1];
        KMFZ_g_fZoneProgress[i] = KMFZ_g_fZoneProgress[i + 1];
        KMFZ_g_bZoneLatched[i] = KMFZ_g_bZoneLatched[i + 1];
        KMFZ_g_iZoneAuxRef[i] = KMFZ_g_iZoneAuxRef[i + 1];
        for (int c = 1; c <= MaxClients; c++)
            KMFZ_g_bClientInside[i][c] = KMFZ_g_bClientInside[i + 1][c];
    }
    KMFZ_g_iZoneCount--;

    // Clear the now-unused last slot.
    for (int piece = 0; piece < KMFZ_FIRE_PARTICLES_PER_ZONE; piece++)
        KMFZ_g_iZoneFireParticleRefs[KMFZ_g_iZoneCount][piece] = INVALID_ENT_REFERENCE;

    KMFZ_SaveZonesForCurrentMap();
    KMFZ_SyncFireZoneEffects();
    KMFZ_SyncZoneMarkers();

    if (client > 0)
        PrintToChat(client, "\x04[Kirin Zone]\x01 Deleted zone #%d. Remaining=%d.", index + 1, KMFZ_g_iZoneCount);
}

void KMFZ_ToggleNearestZone(int client)
{
    int zone = KMFZ_FindNearestZoneToClientAim(client, 320.0);
    if (zone == -1)
    {
        PrintToChat(client, "\x04[Kirin Zone]\x01 No zone near crosshair.");
        return;
    }

    KMFZ_g_bZoneEnabled[zone] = !KMFZ_g_bZoneEnabled[zone];
    KMFZ_SaveZonesForCurrentMap();
    KMFZ_SyncFireZoneEffects();
    KMFZ_SyncZoneMarkers();

    PrintToChat(
        client,
        "\x04[Kirin Zone]\x01 #%d %s = %s.",
        zone + 1,
        KMFZ_g_sZoneNames[KMFZ_g_iZoneType[zone]],
        KMFZ_g_bZoneEnabled[zone] ? "ON" : "OFF"
    );
}

void KMFZ_SetZoneEnabledFromArg(int client, const char[] arg, bool state)
{
    if (StrEqual(arg, "all", false))
    {
        for (int i = 0; i < KMFZ_g_iZoneCount; i++)
            KMFZ_g_bZoneEnabled[i] = state;
        KMFZ_SaveZonesForCurrentMap();
        KMFZ_SyncFireZoneEffects();
        KMFZ_SyncZoneMarkers();
        ReplyToCommand(client, "[Kirin Zone] All markers = %s.", state ? "ON" : "OFF");
        return;
    }

    int index = StringToInt(arg) - 1;
    if (index < 0 || index >= KMFZ_g_iZoneCount)
    {
        ReplyToCommand(client, "[Kirin Zone] Invalid zone index.");
        return;
    }
    KMFZ_g_bZoneEnabled[index] = state;
    KMFZ_SaveZonesForCurrentMap();
    KMFZ_SyncFireZoneEffects();
    KMFZ_SyncZoneMarkers();
    ReplyToCommand(client, "[Kirin Zone] #%d %s = %s.", index + 1, KMFZ_g_sZoneNames[KMFZ_g_iZoneType[index]], state ? "ON" : "OFF");
}

int KMFZ_FindNearestZoneToClientAim(int client, float maxDistance)
{
    float point[3];
    if (!KMFZ_GetGroundAimPosition(client, point))
        GetClientAbsOrigin(client, point);
    return KMFZ_FindNearestZone(point, maxDistance);
}

int KMFZ_FindNearestZone(const float point[3], float maxDistance)
{
    int best = -1;
    float bestSq = maxDistance * maxDistance;
    for (int i = 0; i < KMFZ_g_iZoneCount; i++)
    {
        float distSq = KMFZ_DistanceSquared(point, KMFZ_g_vZonePos[i]);
        if (distSq <= bestSq)
        {
            bestSq = distSq;
            best = i;
        }
    }
    return best;
}

bool KMFZ_GetGroundAimPosition(int client, float result[3])
{
    float eye[3];
    float angles[3];
    GetClientEyePosition(client, eye);
    GetClientEyeAngles(client, angles);

    Handle trace = TR_TraceRayFilterEx(eye, angles, MASK_SOLID, RayType_Infinite, KMFZ_TraceFilter_NoPlayers, client);
    if (trace == INVALID_HANDLE)
        return false;

    bool hit = TR_DidHit(trace);
    if (hit)
        TR_GetEndPosition(result, trace);
    delete trace;

    if (!hit)
        return false;

    result[2] += 3.0;
    return true;
}

public bool KMFZ_TraceFilter_NoPlayers(int entity, int contentsMask, any data)
{
    if (entity >= 1 && entity <= MaxClients)
        return false;
    return true;
}

void KMFZ_PreviewAllZones(int client)
{
    KMFZ_SyncZoneMarkers();

    if (KMFZ_g_cvVisuals.BoolValue)
        PrintToChat(client, "\x04[Kirin Zone]\x01 Previewed %d marker prop/light(s).", KMFZ_g_iZoneCount);
    else
        PrintToChat(client, "\x04[Kirin Zone]\x01 Visuals OFF. %d zone(s) masih tersimpan.", KMFZ_g_iZoneCount);
}

void KMFZ_ShowZoneMarker(int client, int zone)
{
    if (zone < 0 || zone >= KMFZ_g_iZoneCount)
        return;

    KMFZ_CreateOrUpdateZoneMarker(zone);
}

float KMFZ_GetZoneRadiusScale(int type)
{
    if (type == KMFZ_ZONE_AIRSTRIKE || type == KMFZ_ZONE_CAR_EXPLOSION || type == KMFZ_ZONE_BOSS_ARENA)
        return 2.0;
    if (type == KMFZ_ZONE_BLACK_HOLE || type == KMFZ_ZONE_SHOCKWAVE || type == KMFZ_ZONE_HORDE_SPAWN)
        return 1.55;
    if (type == KMFZ_ZONE_SAFE_CAMP || type == KMFZ_ZONE_SHIELD || type == KMFZ_ZONE_HOLDOUT || type == KMFZ_ZONE_CAPTURE || type == KMFZ_ZONE_EXTRACTION)
        return 1.25;
    return 1.0;
}

void KMFZ_GetZoneColor(int type, int color[4])
{
    color[3] = 255;
    int category = ((type - 1) / 10) + 1;
    switch (category)
    {
        case 1: { color[0] = 255; color[1] = 80;  color[2] = 30;  }
        case 2: { color[0] = 255; color[1] = 190; color[2] = 45;  }
        case 3: { color[0] = 190; color[1] = 90;  color[2] = 255; }
        case 4: { color[0] = 70;  color[1] = 210; color[2] = 255; }
        case 5: { color[0] = 70;  color[1] = 255; color[2] = 150; }
        case 6: { color[0] = 110; color[1] = 180; color[2] = 255; }
        case 7: { color[0] = 255; color[1] = 60;  color[2] = 125; }
        case 8: { color[0] = 180; color[1] = 180; color[2] = 255; }
        case 9: { color[0] = 255; color[1] = 110; color[2] = 210; }
        case 10:{ color[0] = 245; color[1] = 245; color[2] = 245; }
        default:{ color[0] = 255; color[1] = 255; color[2] = 255; }
    }
}

void KMFZ_LoadZonesForCurrentMap()
{
    KMFZ_DestroyAllFireEffects();
    KMFZ_DestroyAllZoneMarkers();
    KMFZ_g_iZoneCount = 0;
    if (KMFZ_g_sCurrentMap[0] == '\0')
        GetCurrentMap(KMFZ_g_sCurrentMap, sizeof(KMFZ_g_sCurrentMap));

    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), KMFZ_ZONE_DATA_FILE);
    KeyValues kv = new KeyValues("KirinUniversalZones");
    if (!kv.ImportFromFile(path) || !kv.JumpToKey(KMFZ_g_sCurrentMap, false))
    {
        delete kv;
        return;
    }

    int count = kv.GetNum("count", 0);
    if (count > KMFZ_MAX_ZONES) count = KMFZ_MAX_ZONES;
    for (int i = 0; i < count; i++)
    {
        char key[32];
        char value[192];
        FormatEx(key, sizeof(key), "zone_%d", i + 1);
        kv.GetString(key, value, sizeof(value), "");
        int type;
        bool enabled;
        float yaw;
        if (!KMFZ_StringToZoneData(value, KMFZ_g_vZonePos[KMFZ_g_iZoneCount], yaw, type, enabled))
            continue;
        if (!KMFZ_IsValidZoneType(type))
            continue;
        KMFZ_g_fZoneYaw[KMFZ_g_iZoneCount] = yaw;
        KMFZ_g_iZoneType[KMFZ_g_iZoneCount] = type;
        KMFZ_g_bZoneEnabled[KMFZ_g_iZoneCount] = enabled;
        KMFZ_g_iRuntimeType[KMFZ_g_iZoneCount] = 0;
        KMFZ_g_fZoneCooldown[KMFZ_g_iZoneCount] = 0.0;
        KMFZ_g_fZoneProgress[KMFZ_g_iZoneCount] = 0.0;
        KMFZ_g_bZoneLatched[KMFZ_g_iZoneCount] = false;
        KMFZ_g_iZoneAuxRef[KMFZ_g_iZoneCount] = INVALID_ENT_REFERENCE;
        KMFZ_g_iZoneCount++;
    }

    delete kv;
    KMFZ_SyncZoneMarkers();
}

bool KMFZ_SaveZonesForCurrentMap()
{
    if (KMFZ_g_sCurrentMap[0] == '\0')
        GetCurrentMap(KMFZ_g_sCurrentMap, sizeof(KMFZ_g_sCurrentMap));

    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), KMFZ_ZONE_DATA_FILE);
    KeyValues kv = new KeyValues("KirinUniversalZones");
    if (FileExists(path))
        kv.ImportFromFile(path);

    kv.JumpToKey(KMFZ_g_sCurrentMap, true);
    kv.SetNum("count", KMFZ_g_iZoneCount);
    for (int i = 0; i < KMFZ_g_iZoneCount; i++)
    {
        char key[32];
        char value[192];
        FormatEx(key, sizeof(key), "zone_%d", i + 1);
        FormatEx(value, sizeof(value), "%.3f %.3f %.3f %.3f %d %d",
            KMFZ_g_vZonePos[i][0], KMFZ_g_vZonePos[i][1], KMFZ_g_vZonePos[i][2], KMFZ_g_fZoneYaw[i], KMFZ_g_iZoneType[i], KMFZ_g_bZoneEnabled[i] ? 1 : 0);
        kv.SetString(key, value);
    }
    kv.Rewind();
    bool ok = kv.ExportToFile(path);
    delete kv;
    KMFZ_RuntimeRefresh();
    return ok;
}

bool KMFZ_StringToZoneData(const char[] text, float position[3], float &yaw, int &type, bool &enabled)
{
    char pieces[6][40];
    int count = ExplodeString(text, " ", pieces, sizeof(pieces), sizeof(pieces[]));
    if (count < 5)
        return false;
    position[0] = StringToFloat(pieces[0]);
    position[1] = StringToFloat(pieces[1]);
    position[2] = StringToFloat(pieces[2]);
    yaw = StringToFloat(pieces[3]);
    type = StringToInt(pieces[4]);
    enabled = (count >= 6) ? StringToInt(pieces[5]) != 0 : true;
    return true;
}

void KMFZ_GetZoneMarkerModel(int type, char[] model, int maxlen)
{
    // Mix visible stock props instead of drawing every zone with laser rings.
    if ((type >= 1 && type <= 10) || (type >= 21 && type <= 30) || (type >= 50 && type <= 68))
    {
        strcopy(model, maxlen, KMFZ_ZONE_MARKER_MODEL_HAZARD);
    }
    else if ((type >= 11 && type <= 19) || (type >= 31 && type <= 49))
    {
        strcopy(model, maxlen, KMFZ_ZONE_MARKER_MODEL_LIGHT);
    }
    else if (type >= 69 && type <= 80)
    {
        strcopy(model, maxlen, KMFZ_ZONE_MARKER_MODEL_CONTROL);
    }
    else
    {
        strcopy(model, maxlen, KMFZ_ZONE_MARKER_MODEL_EVENT);
    }
}

bool KMFZ_ShouldMarkerLightExist(int zone)
{
    if (zone < 0 || zone >= KMFZ_g_iZoneCount)
        return false;

    if (!KMFZ_g_cvEnable.BoolValue || !KMFZ_g_cvVisuals.BoolValue)
        return false;

    if (!KMFZ_g_bMasterActive || !KMFZ_g_bZoneEnabled[zone])
        return false;

    // Dynamic lights only exist around awake zones to keep entity/render cost low.
    return KMFZ_IsZoneAwake(zone);
}

void KMFZ_CreateOrUpdateZoneMarker(int zone)
{
    if (zone < 0 || zone >= KMFZ_g_iZoneCount)
        return;

    if (!KMFZ_g_cvVisuals.BoolValue)
    {
        KMFZ_DestroyZoneMarker(zone);
        return;
    }

    int color[4];
    KMFZ_GetZoneColor(KMFZ_g_iZoneType[zone], color);

    int prop = EntRefToEntIndex(KMFZ_g_iZoneMarkerPropRef[zone]);
    if (prop == INVALID_ENT_REFERENCE || prop <= MaxClients || !IsValidEntity(prop))
    {
        char model[PLATFORM_MAX_PATH];
        KMFZ_GetZoneMarkerModel(KMFZ_g_iZoneType[zone], model, sizeof(model));

        prop = CreateEntityByName("prop_dynamic_override");
        if (prop != -1)
        {
            DispatchKeyValue(prop, "model", model);
            DispatchKeyValue(prop, "solid", "0");
            DispatchKeyValue(prop, "disableshadows", "1");

            float pos[3];
            pos[0] = KMFZ_g_vZonePos[zone][0];
            pos[1] = KMFZ_g_vZonePos[zone][1];
            pos[2] = KMFZ_g_vZonePos[zone][2] + 2.0;

            float ang[3] = {0.0, 0.0, 0.0};
            ang[1] = KMFZ_g_fZoneYaw[zone];

            TeleportEntity(prop, pos, ang, NULL_VECTOR);
            DispatchSpawn(prop);
            ActivateEntity(prop);
            SetEntityRenderMode(prop, RENDER_TRANSCOLOR);

            KMFZ_g_iZoneMarkerPropRef[zone] = EntIndexToEntRef(prop);
        }
    }

    if (prop != INVALID_ENT_REFERENCE && prop > MaxClients && IsValidEntity(prop))
    {
        if (KMFZ_g_bZoneEnabled[zone])
            SetEntityRenderColor(prop, color[0], color[1], color[2], 205);
        else
            SetEntityRenderColor(prop, 95, 95, 95, 155);
    }

    int light = EntRefToEntIndex(KMFZ_g_iZoneMarkerLightRef[zone]);
    bool wantLight = KMFZ_ShouldMarkerLightExist(zone);

    if (wantLight)
    {
        if (light == INVALID_ENT_REFERENCE || light <= MaxClients || !IsValidEntity(light))
        {
            light = CreateEntityByName("light_dynamic");

            if (light != -1)
            {
                char lightColor[48];
                FormatEx(lightColor, sizeof(lightColor), "%d %d %d 255", color[0], color[1], color[2]);

                DispatchKeyValue(light, "_light", lightColor);
                DispatchKeyValue(light, "brightness", "2");
                DispatchKeyValue(light, "distance", "170");
                DispatchKeyValue(light, "style", "0");

                float pos[3];
                pos[0] = KMFZ_g_vZonePos[zone][0];
                pos[1] = KMFZ_g_vZonePos[zone][1];
                pos[2] = KMFZ_g_vZonePos[zone][2] + 14.0;

                TeleportEntity(light, pos, NULL_VECTOR, NULL_VECTOR);
                DispatchSpawn(light);
                ActivateEntity(light);
                AcceptEntityInput(light, "TurnOn");

                KMFZ_g_iZoneMarkerLightRef[zone] = EntIndexToEntRef(light);
            }
        }
        else
        {
            AcceptEntityInput(light, "TurnOn");
        }
    }
    else if (light != INVALID_ENT_REFERENCE && light > MaxClients && IsValidEntity(light))
    {
        AcceptEntityInput(light, "Kill");
        KMFZ_g_iZoneMarkerLightRef[zone] = INVALID_ENT_REFERENCE;
    }
}

void KMFZ_DestroyZoneMarker(int zone)
{
    if (zone < 0 || zone >= KMFZ_MAX_ZONES)
        return;

    int prop = EntRefToEntIndex(KMFZ_g_iZoneMarkerPropRef[zone]);
    if (prop != INVALID_ENT_REFERENCE && prop > MaxClients && IsValidEntity(prop))
        AcceptEntityInput(prop, "Kill");

    int light = EntRefToEntIndex(KMFZ_g_iZoneMarkerLightRef[zone]);
    if (light != INVALID_ENT_REFERENCE && light > MaxClients && IsValidEntity(light))
        AcceptEntityInput(light, "Kill");

    KMFZ_g_iZoneMarkerPropRef[zone] = INVALID_ENT_REFERENCE;
    KMFZ_g_iZoneMarkerLightRef[zone] = INVALID_ENT_REFERENCE;
}

void KMFZ_DestroyAllZoneMarkers()
{
    for (int zone = 0; zone < KMFZ_MAX_ZONES; zone++)
        KMFZ_DestroyZoneMarker(zone);
}

void KMFZ_SyncZoneMarkers()
{
    for (int zone = 0; zone < KMFZ_MAX_ZONES; zone++)
    {
        if (zone < KMFZ_g_iZoneCount && KMFZ_IsValidZoneType(KMFZ_g_iZoneType[zone]))
            KMFZ_CreateOrUpdateZoneMarker(zone);
        else
            KMFZ_DestroyZoneMarker(zone);
    }
}

bool KMFZ_ShouldFireParticlesExist(int zone)
{
    if (zone < 0 || zone >= KMFZ_g_iZoneCount)
        return false;

    if (!KMFZ_g_cvEnable.BoolValue || !KMFZ_g_bMasterActive || !KMFZ_g_bZoneEnabled[zone])
        return false;

    return KMFZ_ResolveRuntimeType(zone) == KMFZ_ZONE_FIRE;
}

void KMFZ_SyncFireZoneEffects()
{
    for (int zone = 0; zone < KMFZ_MAX_ZONES; zone++)
    {
        if (KMFZ_ShouldFireParticlesExist(zone))
            KMFZ_CreateFireEffectsForZone(zone);
        else
            KMFZ_DestroyFireEffectsForZone(zone);
    }
}

void KMFZ_CreateFireEffectsForZone(int zone)
{
    if (!KMFZ_ShouldFireParticlesExist(zone))
        return;

    for (int piece = 0; piece < KMFZ_FIRE_PARTICLES_PER_ZONE; piece++)
    {
        int existing = EntRefToEntIndex(KMFZ_g_iZoneFireParticleRefs[zone][piece]);
        if (existing != INVALID_ENT_REFERENCE && existing > MaxClients && IsValidEntity(existing))
            continue;

        float position[3];
        position[0] = KMFZ_g_vZonePos[zone][0];
        position[1] = KMFZ_g_vZonePos[zone][1];
        position[2] = KMFZ_g_vZonePos[zone][2];

        // Exact spread used by the early Kirin Finale Fire Zones:
        // one large inferno core + four medium L4D2 fire pieces.
        switch (piece)
        {
            case 1: position[0] += 52.0;
            case 2: position[0] -= 52.0;
            case 3: position[1] += 52.0;
            case 4: position[1] -= 52.0;
        }

        int particle = CreateEntityByName("info_particle_system");
        if (particle == -1)
            continue;

        DispatchKeyValue(
            particle,
            "effect_name",
            piece == 0 ? "inferno_grow_bigbbox" : "fire_medium_01"
        );
        DispatchKeyValue(particle, "start_active", "1");

        DispatchSpawn(particle);
        ActivateEntity(particle);
        TeleportEntity(particle, position, NULL_VECTOR, NULL_VECTOR);
        AcceptEntityInput(particle, "Start");

        KMFZ_g_iZoneFireParticleRefs[zone][piece] = EntIndexToEntRef(particle);
    }
}

void KMFZ_DestroyFireEffectsForZone(int zone)
{
    if (zone < 0 || zone >= KMFZ_MAX_ZONES)
        return;

    for (int piece = 0; piece < KMFZ_FIRE_PARTICLES_PER_ZONE; piece++)
    {
        int entity = EntRefToEntIndex(KMFZ_g_iZoneFireParticleRefs[zone][piece]);

        if (entity != INVALID_ENT_REFERENCE && entity > MaxClients && IsValidEntity(entity))
        {
            AcceptEntityInput(entity, "Stop");
            AcceptEntityInput(entity, "Kill");
        }

        KMFZ_g_iZoneFireParticleRefs[zone][piece] = INVALID_ENT_REFERENCE;
    }
}

void KMFZ_DestroyAllFireEffects()
{
    for (int zone = 0; zone < KMFZ_MAX_ZONES; zone++)
        KMFZ_DestroyFireEffectsForZone(zone);
}

void KMFZ_DestroyAllAuxEntities()
{
    for (int zone = 0; zone < KMFZ_MAX_ZONES; zone++)
    {
        int entity = EntRefToEntIndex(KMFZ_g_iZoneAuxRef[zone]);
        if (entity != INVALID_ENT_REFERENCE && entity > MaxClients && IsValidEntity(entity))
            AcceptEntityInput(entity, "Kill");
        KMFZ_g_iZoneAuxRef[zone] = INVALID_ENT_REFERENCE;
    }
}

/*
================================================================================
UNIVERSAL ZONE ID QUICK REFERENCE
All 100 IDs remain selectable.
22 IDs are comment-marked in source as overlapping with the current Safezone,
but no Universal Zone logic is disabled or removed.
================================================================================
  1. Fire Zone - Persistent L4D2 inferno/fire particles + burn damage inside the marked area.
  2. Electric Zone - Deals shock damage and a small outward pulse.
  3. Freeze Zone - Slows hostile infected inside the area.
  4. Napalm Zone - Burning outer ring; the center is safer than the rim.
  5. Mine Zone - Detonates when hostiles enter, then waits for cooldown.
  6. Poison Gas Zone - Damage-over-time plus movement slow.
  7. Repulsion Zone - Pushes hostile infected away from the center.
  8. Black Hole Zone - Pulls hostile infected toward the center and damages the core.
  9. Anti-Tank Zone - High pressure field intended for Tanks.
 10. Detection Zone - Scanner ring and beams toward nearby infected.
 11. Healing Zone - Slowly restores permanent survivor HP.
 12. Ammo Zone - Refills survivor reserve ammo with per-player cooldown.
 13. Shield Zone - Reduces damage received by survivors inside the field.
 14. Horde Decoy Zone - Creates an infected chase goal at the marked point.
 15. Turret Zone - Automatically damages the nearest hostile target.
 16. Airstrike Zone - Periodic large blast around the marker.
 17. Escape Path Zone - Gives moving survivors a small horizontal speed boost.
 18. Manual Trap Zone - Does nothing automatically; use manual trigger command/menu.
 19. Multi-Phase Zone - Cycles between repel, damage, heal and blast phases.
 20. Random Defence Zone - Chooses one safe defence effect each time zones are activated.
 21. Firestorm Zone - Repeating burn pulse and small explosions.
 22. Shockwave Zone - Strong periodic knockback pulse.
 23. Slowfield Zone - Heavy hostile movement slow field.
 24. Silence Zone - Suppresses plugin-generated alarm/siren behavior in overlapping areas.
 25. Infection Zone - Hazard field that damages both teams; friendly damage can be disabled.
 26. Berserk Zone - Speeds infected movement inside the field.
 27. Weakness Zone - Damages hostile infected continuously to simulate vulnerability.
 28. Anti-SI Zone - Damages Special Infected only; commons are ignored.
 29. Tank Suppression Zone - Slows and pushes Tanks without targeting normal infected.
 30. Witch Control Zone - Pushes Witches away from the marker.
 31. Rescue Zone - On survivor entry, attempts to fire nearby finale/rescue map triggers.
 32. Holdout Zone - Survivors build holdout progress while somebody remains in the zone.
 33. Capture Zone - Capture progress increases while survivors occupy the zone.
 34. Escort Zone - Marks sequential escort checkpoints using zone index order.
 35. Extraction Zone - Triggers when every living survivor gathers inside.
 36. Checkpoint Zone - One-shot checkpoint announcement and runtime latch.
 37. Teleport Zone - Teleports survivors to the next enabled Teleport Zone.
 38. One-Way Zone - Pushes survivors forward using the yaw saved with the marker.
 39. Lockdown Zone - Closes and locks nearby doors while hostiles are present.
 40. Event Chain Zone - On entry, arms/enables the next zone index in the chain.
 41. Safe Camp Zone - Combined heal, ammo and shield-style defensive camp.
 42. Barricade Zone - Repels infected and closes nearby doors as a lightweight barricade.
 43. Repair Zone - Repairs nearby breakable/door entities that expose health properties.
 44. Generator Zone - Turns on nearby light entities and maintains a generator beacon.
 45. Power Failure Zone - Turns off nearby map lights.
 46. Emergency Power Zone - Turns nearby map lights back on.
 47. Light Zone - Creates a local dynamic light beacon at the zone.
 48. Darkness Zone - Turns off nearby map lights while active.
 49. Fog Zone - Visibility-themed field represented by ring plus movement pressure; no global fog override.
 50. Storm Zone - Periodic electric storm pulse using safe built-in effects.
 51. Acid Rain Zone - Acid-like periodic damage field affecting hostiles and optionally survivors.
 52. Steam Zone - Hot steam-style burn damage field.
 53. Radiation Zone - Damage increases with a survivor's accumulated exposure while inside.
 54. Heat Zone - Low constant heat damage with occasional ignite for infected.
 55. Cold Zone - Slows all living players inside, then restores normal movement behavior on exit.
 56. Gravity Zone - Alternates gravity behavior by elapsed time.
 57. Low Gravity Zone - Sets low gravity for living players inside.
 58. High Gravity Zone - Sets high gravity for living players inside.
 59. Launch Zone - Launches hostile infected upward and outward.
 60. Vacuum Zone - Pulls hostiles inward like a weaker black hole.
 61. Crusher Zone - Heavy periodic generic damage pulse.
 62. Falling Debris Zone - Simulated falling debris: random timed blast/damage pulse.
 63. Rockfall Zone - Heavier rockfall blast with longer cooldown.
 64. Explosive Barrel Zone - Simulated explosive barrel blast without permanently spawning physics clutter.
 65. Car Explosion Zone - Large car-style explosion pulse.
 66. Prop Hazard Zone - Adds velocity to nearby prop_physics entities.
 67. Tripwire Zone - Triggers a blast when a hostile crosses into the zone.
 68. Laser Trap Zone - Continuous laser-style hostile damage with beam visuals.
 69. Alarm Zone - Plays an alarm and forces a panic event on survivor entry unless silenced.
 70. Security Zone - Closes/locks doors while hostiles are near; opens/unlocks when clear.
 71. Door Control Zone - Survivor entry opens nearby normal doors.
 72. Ghost Door Zone - Survivor entry opens/unlocks nearby checkpoint doors.
 73. Window Control Zone - Breaks nearby func_breakable entities on trigger.
 74. Wall Control Zone - Toggles nearby func_brush entities when a survivor enters.
 75. Bridge Control Zone - Manual/map-dependent trigger for nearby logic relays and buttons.
 76. Elevator Zone - Manual/map-dependent trigger for nearby elevator buttons/relays.
 77. Platform Zone - Attempts to open/start nearby func_movelinear platforms.
 78. Moving Hazard Zone - Virtual hazard point moves left/right around the marker.
 79. Rotating Hazard Zone - Virtual hazard point rotates around the marker.
 80. Timed Hazard Zone - Hazard alternates ON/OFF on a fixed timer.
 81. Common Spawn Zone - Spawns a common infected near a survivor when triggered.
 82. SI Spawn Zone - Spawns a random Special Infected near a survivor when triggered.
 83. Tank Spawn Zone - Spawns a Tank near a survivor when triggered.
 84. Witch Spawn Zone - Spawns a Witch near a survivor when triggered.
 85. Boss Arena Zone - Locks nearby doors and spawns one Tank for an arena-style encounter.
 86. Horde Spawn Zone - Forces a panic event on trigger.
 87. Ambush Zone - Spawns two random Special Infected as an ambush.
 88. Patrol Zone - Applies tangential movement to infected in the area to imitate patrol motion.
 89. No-Spawn Zone - Removes common infected and pushes Special Infected out of the area.
 90. Survivor-Only Zone - Repels hostile infected; survivor-safe territory.
 91. Infected-Only Zone - Only reacts to infected presence; provides detection and a small infected speed boost.
 92. Team Filter Zone - Heals survivors while damaging hostile infected.
 93. Item Spawn Zone - Spawns a generic ammo pickup/item when the area is empty of that item.
 94. Weapon Supply Zone - Spawns a basic weapon supply on cooldown.
 95. Medical Supply Zone - Spawns first-aid/medical supply on cooldown.
 96. Throwable Supply Zone - Spawns a random throwable on cooldown.
 97. Gascan Objective Zone - Maintains a gascan objective pickup on cooldown.
 98. Interactive Object Zone - Detects gascan, gnome or cola entities entering the zone and can chain an event.
 99. Scripted Event Zone - Triggers nearby logic_relay entities; map-dependent by design.
100. Universal Custom Zone - Combined custom profile: heal survivors, damage hostiles, repel and periodic blast.
================================================================================
*/
