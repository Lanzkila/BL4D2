// Generated from K/Kirin C4.sp at a253a9211d222f349999d9a35f0dd93138d339af
// Kirin Menu Part 2: all module symbols prefixed to avoid cross-module conflicts.






#define KMC4_PLUGIN_VERSION "1.0.8"

#define KMC4_TEAM_SPECTATOR 1
#define KMC4_TEAM_SURVIVOR  2
#define KMC4_TEAM_INFECTED  3

#define KMC4_MAX_TRACKED_ENTS 2049
#define KMC4_MAX_ZONES 64
#define KMC4_MAX_SPOTS 128

#define KMC4_MODE_REMOTE     0
#define KMC4_MODE_TIMER      1
#define KMC4_MODE_PROXIMITY  2
#define KMC4_MODE_TRIPWIRE   3

#define KMC4_PAYLOAD_STANDARD    0
#define KMC4_PAYLOAD_AP          1
#define KMC4_PAYLOAD_CONCUSSION  2
#define KMC4_PAYLOAD_INCENDIARY  3
#define KMC4_PAYLOAD_NAPALM      4
#define KMC4_PAYLOAD_SHRAPNEL    5
#define KMC4_PAYLOAD_EMP         6
#define KMC4_PAYLOAD_FLASH       7

bool KMC4_g_bC4[KMC4_MAX_TRACKED_ENTS];
bool KMC4_g_bArmed[KMC4_MAX_TRACKED_ENTS];
bool KMC4_g_bFallbackVisual[KMC4_MAX_TRACKED_ENTS];

int KMC4_g_iOwner[KMC4_MAX_TRACKED_ENTS];
int KMC4_g_iC4Id[KMC4_MAX_TRACKED_ENTS];
int KMC4_g_iMode[KMC4_MAX_TRACKED_ENTS];
int KMC4_g_iPayload[KMC4_MAX_TRACKED_ENTS];
int KMC4_g_iC4Health[KMC4_MAX_TRACKED_ENTS];
int KMC4_g_iParentEnt[KMC4_MAX_TRACKED_ENTS];
int KMC4_g_iLedEnt[KMC4_MAX_TRACKED_ENTS];

float KMC4_g_fTimerEnd[KMC4_MAX_TRACKED_ENTS];
float KMC4_g_fLastBeep[KMC4_MAX_TRACKED_ENTS];
float KMC4_g_vSurfaceNormal[KMC4_MAX_TRACKED_ENTS][3];

int KMC4_g_iNextC4Id = 1;

int KMC4_g_iCharges[MAXPLAYERS + 1];
int KMC4_g_iClientMode[MAXPLAYERS + 1];
int KMC4_g_iClientPayload[MAXPLAYERS + 1];
int KMC4_g_iLastC4Id[MAXPLAYERS + 1];

bool KMC4_g_bClientSafe[MAXPLAYERS + 1];
bool KMC4_g_bPreview[MAXPLAYERS + 1];

float KMC4_g_fNextPlace[MAXPLAYERS + 1];
float KMC4_g_fNextRecharge[MAXPLAYERS + 1];

int KMC4_g_iLastHudCharges[MAXPLAYERS + 1];
int KMC4_g_iLastHudActive[MAXPLAYERS + 1];
int KMC4_g_iLastHudArmed[MAXPLAYERS + 1];
int KMC4_g_iLastCountdownSecond[MAXPLAYERS + 1];

int KMC4_g_iUseTarget[MAXPLAYERS + 1];
float KMC4_g_fUseStart[MAXPLAYERS + 1];

bool KMC4_g_bFinaleStarted = false;

// Anti-flicker gate for HintText during L4D2 map intro/start-area.
bool KMC4_g_bHintRoundReady = false;
// Null worker handles mean the corresponding feature is asleep.
Handle KMC4_g_hThink = null;
Handle KMC4_g_hHud = null;
Handle KMC4_g_hBot = null;
float KMC4_g_fHintReadyAt[MAXPLAYERS + 1];

float KMC4_g_vZones[KMC4_MAX_ZONES][3];
float KMC4_g_fZoneRadius[KMC4_MAX_ZONES];
int KMC4_g_iZoneCount = 0;

float KMC4_g_vSpots[KMC4_MAX_SPOTS][3];
float KMC4_g_vSpotNormal[KMC4_MAX_SPOTS][3];
int KMC4_g_iSpotCount = 0;

int KMC4_g_iBeamSprite = -1;
int KMC4_g_iHaloSprite = -1;
int KMC4_g_iExplosionSprite = -1;
int KMC4_g_iSmokeSprite = -1;
int KMC4_g_iScorchDecal = -1;

char KMC4_g_sModel[PLATFORM_MAX_PATH];
char KMC4_g_sBeepSound[PLATFORM_MAX_PATH];
char KMC4_g_sExplosionSound[PLATFORM_MAX_PATH];

ConVar KMC4_g_cvEnable;


ConVar KMC4_g_cvModel;
ConVar KMC4_g_cvBeepSound;
ConVar KMC4_g_cvExplosionSound;
ConVar KMC4_g_cvForceModelPrecache;

ConVar KMC4_g_cvMaxCharges;
ConVar KMC4_g_cvGlobalLimit;
ConVar KMC4_g_cvPlayerLimit;
ConVar KMC4_g_cvCooldown;
ConVar KMC4_g_cvRecharge;
ConVar KMC4_g_cvRechargeTime;
ConVar KMC4_g_cvRoundReset;
ConVar KMC4_g_cvPersistCharges;

ConVar KMC4_g_cvDamage;
ConVar KMC4_g_cvRadius;
ConVar KMC4_g_cvForce;
ConVar KMC4_g_cvTankScale;
ConVar KMC4_g_cvWitchScale;
ConVar KMC4_g_cvFriendlyFire;
ConVar KMC4_g_cvOwnerImmune;
ConVar KMC4_g_cvFalloff;

ConVar KMC4_g_cvTimerSeconds;
ConVar KMC4_g_cvProximityRadius;
ConVar KMC4_g_cvTripLength;
ConVar KMC4_g_cvTripWidth;
ConVar KMC4_g_cvChain;
ConVar KMC4_g_cvChainRadius;
ConVar KMC4_g_cvChainDelay;

ConVar KMC4_g_cvShootDetonate;
ConVar KMC4_g_cvManualArm;
ConVar KMC4_g_cvEnemyDisarm;
ConVar KMC4_g_cvDisarmTime;
ConVar KMC4_g_cvTeamControl;
ConVar KMC4_g_cvTeamDisarm;
ConVar KMC4_g_cvBreakable;
ConVar KMC4_g_cvC4Health;
ConVar KMC4_g_cvBulletResistance;
ConVar KMC4_g_cvFireSensitive;
ConVar KMC4_g_cvBlastSensitive;

ConVar KMC4_g_cvPlacementRange;
ConVar KMC4_g_cvAllowWall;
ConVar KMC4_g_cvAllowFloor;
ConVar KMC4_g_cvAllowCeiling;
ConVar KMC4_g_cvAllowProp;
ConVar KMC4_g_cvWaterproof;

ConVar KMC4_g_cvSaferoomRestrict;
ConVar KMC4_g_cvSpawnRestrict;
ConVar KMC4_g_cvFinaleRestrict;
ConVar KMC4_g_cvRestrictRadius;

ConVar KMC4_g_cvGlow;
ConVar KMC4_g_cvGlowVisibility;
ConVar KMC4_g_cvBeep;
ConVar KMC4_g_cvFastBeep;
ConVar KMC4_g_cvExplosionLight;
ConVar KMC4_g_cvSmoke;
ConVar KMC4_g_cvDebris;
ConVar KMC4_g_cvScorch;
ConVar KMC4_g_cvShake;
ConVar KMC4_g_cvHud;
ConVar KMC4_g_cvCountdown;
ConVar KMC4_g_cvSilent;

ConVar KMC4_g_cvDisconnectRule;
ConVar KMC4_g_cvDeadOwnerRule;
ConVar KMC4_g_cvAutoDetonateWipe;

ConVar KMC4_g_cvPhysicsBlast;
ConVar KMC4_g_cvCarAlarm;
ConVar KMC4_g_cvGascanChain;
ConVar KMC4_g_cvPropaneChain;

ConVar KMC4_g_cvAllowBots;
ConVar KMC4_g_cvBotAutoPlace;
ConVar KMC4_g_cvBotAvoid;
ConVar KMC4_g_cvVersusDamageScale;

ConVar KMC4_g_cvRandomEventCount;



// Deferred workers: no recurring timer is needed for inactive C4 features.
bool KMC4_RuntimeNeedsThink()
{
    if (!KMC4_g_cvEnable.BoolValue) return false;
    for (int client = 1; client <= MaxClients; client++)
        if (KMC4_g_bPreview[client] && IsClientInGame(client) && IsPlayerAlive(client))
            return true;
    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
        if (KMC4_g_bC4[ent] && KMC4_g_bArmed[ent]) return true;
    return false;
}

bool KMC4_RuntimeNeedsHud()
{
    if (!KMC4_g_cvEnable.BoolValue) return false;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client)) continue;
        if (KMC4_g_cvRecharge.BoolValue && KMC4_g_iCharges[client] < KMC4_g_cvMaxCharges.IntValue)
            return true;
        // The charge HUD counts as a feature being actively used.
        if (KMC4_g_cvHud.BoolValue && KMC4_g_bHintRoundReady &&
            !IsFakeClient(client) && GetClientTeam(client) == KMC4_TEAM_SURVIVOR)
            return true;
    }
    return false;
}

bool KMC4_RuntimeNeedsBot()
{
    if (!KMC4_g_cvEnable.BoolValue) return false;
    if (KMC4_g_cvBotAutoPlace.BoolValue) return true;
    if (!KMC4_g_cvBotAvoid.BoolValue) return false;
    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
        if (KMC4_g_bC4[ent] && KMC4_g_bArmed[ent]) return true;
    return false;
}

void KMC4_RuntimeStop()
{
    delete KMC4_g_hThink;
    delete KMC4_g_hHud;
    delete KMC4_g_hBot;
    KMC4_g_hThink = null;
    KMC4_g_hHud = null;
    KMC4_g_hBot = null;
}

void KMC4_RuntimeRefresh()
{
    if (KMC4_RuntimeNeedsThink())
    {
        if (KMC4_g_hThink == null)
            KMC4_g_hThink = CreateTimer(0.10, KMC4_Timer_C4Think, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
    else if (KMC4_g_hThink != null)
    {
        delete KMC4_g_hThink;
        KMC4_g_hThink = null;
    }

    if (KMC4_RuntimeNeedsHud())
    {
        if (KMC4_g_hHud == null)
            KMC4_g_hHud = CreateTimer(1.0, KMC4_Timer_HudAndRecharge, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
    else if (KMC4_g_hHud != null)
    {
        delete KMC4_g_hHud;
        KMC4_g_hHud = null;
    }

    if (KMC4_RuntimeNeedsBot())
    {
        if (KMC4_g_hBot == null)
            KMC4_g_hBot = CreateTimer(2.5, KMC4_Timer_BotThink, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
    }
    else if (KMC4_g_hBot != null)
    {
        delete KMC4_g_hBot;
        KMC4_g_hBot = null;
    }
}

public void KMC4_RuntimeConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    KMC4_RuntimeRefresh();
}

public void KMC4_OnPluginStart()
{
    char game[32];
    GetGameFolderName(game, sizeof(game));

    if (!StrEqual(game, "left4dead2", false))
    {
        SetFailState("Kirin C4 only supports Left 4 Dead 2.");
    }

    CreateConVar("kirin_c4_version", KMC4_PLUGIN_VERSION, "Kirin C4 version.", FCVAR_NOTIFY | FCVAR_DONTRECORD);

    KMC4_g_cvEnable = CreateConVar("kirin_c4_enable", "1", "Enable plugin.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvModel = CreateConVar(
        "kirin_c4_model",
        "models/w_models/weapons/w_eq_pipebomb.mdl",
        "C4 model. Can be changed to a custom C4 model supplied by a VPK."
    );

    KMC4_g_cvBeepSound = CreateConVar("kirin_c4_beep_sound", "buttons/blip1.wav", "Armed C4 beep.");
    KMC4_g_cvExplosionSound = CreateConVar("kirin_c4_explosion_sound", "ambient/explosions/explode_8.wav", "Explosion sound.");

    KMC4_g_cvForceModelPrecache = CreateConVar(
        "kirin_c4_force_model_precache",
        "0",
        "DANGEROUS on model-heavy servers. 0 = never add new model/sprite precache slots; use only assets already precached and fallback visuals. 1 = legacy force-precache behavior.",
        FCVAR_NOTIFY,
        true,
        0.0,
        true,
        1.0
    );

    KMC4_g_cvMaxCharges = CreateConVar("kirin_c4_max_charges", "5", "Maximum carried C4 charges.", FCVAR_NOTIFY, true, 1.0, true, 100.0);
    KMC4_g_cvGlobalLimit = CreateConVar("kirin_c4_global_limit", "40", "Maximum C4 entities on map.", FCVAR_NOTIFY, true, 1.0, true, 200.0);
    KMC4_g_cvPlayerLimit = CreateConVar("kirin_c4_player_limit", "8", "Maximum active C4 per player.", FCVAR_NOTIFY, true, 1.0, true, 50.0);
    KMC4_g_cvCooldown = CreateConVar("kirin_c4_place_cooldown", "1.0", "Placement cooldown.", FCVAR_NOTIFY, true, 0.0, true, 60.0);
    KMC4_g_cvRecharge = CreateConVar("kirin_c4_recharge", "1", "Recharge used C4 charges.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvRechargeTime = CreateConVar("kirin_c4_recharge_time", "60.0", "Seconds per recharge.", FCVAR_NOTIFY, true, 5.0, true, 3600.0);
    KMC4_g_cvRoundReset = CreateConVar("kirin_c4_round_reset", "1", "Reset charges each round.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvPersistCharges = CreateConVar("kirin_c4_persist_charges", "0", "Keep charge count between chapters/rounds.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvDamage = CreateConVar("kirin_c4_damage", "900.0", "Base blast damage.", FCVAR_NOTIFY, true, 0.0, true, 10000.0);
    KMC4_g_cvRadius = CreateConVar("kirin_c4_radius", "350.0", "Blast radius.", FCVAR_NOTIFY, true, 50.0, true, 2000.0);
    KMC4_g_cvForce = CreateConVar("kirin_c4_force", "650.0", "Blast knockback force.", FCVAR_NOTIFY, true, 0.0, true, 5000.0);
    KMC4_g_cvTankScale = CreateConVar("kirin_c4_tank_scale", "0.70", "Tank damage multiplier.", FCVAR_NOTIFY, true, 0.0, true, 10.0);
    KMC4_g_cvWitchScale = CreateConVar("kirin_c4_witch_scale", "0.80", "Witch damage multiplier.", FCVAR_NOTIFY, true, 0.0, true, 10.0);
    KMC4_g_cvFriendlyFire = CreateConVar("kirin_c4_friendly_fire", "0", "Damage Survivors.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvOwnerImmune = CreateConVar("kirin_c4_owner_immune", "1", "Owner immune to own C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvFalloff = CreateConVar("kirin_c4_damage_falloff", "1", "Damage falls with distance.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvTimerSeconds = CreateConVar("kirin_c4_timer", "10.0", "Timer mode seconds.", FCVAR_NOTIFY, true, 1.0, true, 120.0);
    KMC4_g_cvProximityRadius = CreateConVar("kirin_c4_proximity_radius", "220.0", "Proximity trigger radius.", FCVAR_NOTIFY, true, 30.0, true, 1000.0);
    KMC4_g_cvTripLength = CreateConVar("kirin_c4_tripwire_length", "420.0", "Tripwire length.", FCVAR_NOTIFY, true, 50.0, true, 1500.0);
    KMC4_g_cvTripWidth = CreateConVar("kirin_c4_tripwire_width", "26.0", "Tripwire hull width.", FCVAR_NOTIFY, true, 4.0, true, 100.0);
    KMC4_g_cvChain = CreateConVar("kirin_c4_chain_reaction", "1", "Nearby C4 chain react.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvChainRadius = CreateConVar("kirin_c4_chain_radius", "300.0", "Chain reaction radius.", FCVAR_NOTIFY, true, 30.0, true, 2000.0);
    KMC4_g_cvChainDelay = CreateConVar("kirin_c4_chain_delay", "0.20", "Delay between chained C4 explosions.", FCVAR_NOTIFY, true, 0.0, true, 5.0);

    KMC4_g_cvShootDetonate = CreateConVar("kirin_c4_shoot_detonate", "1", "Bullets can detonate armed C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvManualArm = CreateConVar("kirin_c4_manual_arm_default", "0", "Place C4 unarmed by default.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvEnemyDisarm = CreateConVar("kirin_c4_enemy_disarm", "1", "Infected players can hold USE to disarm.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvDisarmTime = CreateConVar("kirin_c4_disarm_time", "3.0", "Seconds to disarm using USE.", FCVAR_NOTIFY, true, 0.5, true, 15.0);
    KMC4_g_cvTeamControl = CreateConVar("kirin_c4_team_detonator", "0", "Teammates can detonate other Survivor C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvTeamDisarm = CreateConVar("kirin_c4_team_disarm", "1", "Teammates can disarm C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvBreakable = CreateConVar("kirin_c4_breakable", "1", "C4 can be destroyed.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvC4Health = CreateConVar("kirin_c4_health", "120", "C4 health.", FCVAR_NOTIFY, true, 1.0, true, 5000.0);
    KMC4_g_cvBulletResistance = CreateConVar("kirin_c4_bullet_resistance", "0.50", "Bullet damage multiplier against C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvFireSensitive = CreateConVar("kirin_c4_fire_sensitive", "1", "Fire can trigger armed C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvBlastSensitive = CreateConVar("kirin_c4_blast_sensitive", "1", "Other explosions can trigger armed C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvPlacementRange = CreateConVar("kirin_c4_place_range", "180.0", "Maximum placement range.", FCVAR_NOTIFY, true, 30.0, true, 1000.0);
    KMC4_g_cvAllowWall = CreateConVar("kirin_c4_allow_wall", "1", "Allow wall placement.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvAllowFloor = CreateConVar("kirin_c4_allow_floor", "1", "Allow floor placement.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvAllowCeiling = CreateConVar("kirin_c4_allow_ceiling", "1", "Allow ceiling placement.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvAllowProp = CreateConVar("kirin_c4_allow_prop", "1", "Allow placement on props/doors.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvWaterproof = CreateConVar("kirin_c4_waterproof", "0", "Allow placement while submerged.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvSaferoomRestrict = CreateConVar("kirin_c4_restrict_saferoom", "0", "Block near checkpoint doors.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvSpawnRestrict = CreateConVar("kirin_c4_restrict_spawn", "0", "Block near spawn entities.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvFinaleRestrict = CreateConVar("kirin_c4_restrict_finale", "0", "Block placement after finale starts.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvRestrictRadius = CreateConVar("kirin_c4_restrict_radius", "250.0", "Saferoom/spawn restriction radius.", FCVAR_NOTIFY, true, 50.0, true, 2000.0);

    KMC4_g_cvGlow = CreateConVar("kirin_c4_glow", "1", "Enable blinking C4 LED/glow.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvGlowVisibility = CreateConVar("kirin_c4_glow_visibility", "2", "LED visibility: 0 all, 1 owner, 2 Survivor team.", FCVAR_NOTIFY, true, 0.0, true, 2.0);
    KMC4_g_cvBeep = CreateConVar("kirin_c4_beep", "1", "Armed C4 beep.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvFastBeep = CreateConVar("kirin_c4_fast_beep", "1", "Timer C4 beeps faster near detonation.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvExplosionLight = CreateConVar("kirin_c4_explosion_light", "1", "Temporary explosion light.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvSmoke = CreateConVar("kirin_c4_smoke", "1", "Smoke after blast.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvDebris = CreateConVar("kirin_c4_debris", "1", "Sparks/debris effect.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvScorch = CreateConVar("kirin_c4_scorch", "1", "Scorch decal.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvShake = CreateConVar("kirin_c4_screen_shake", "1", "Screen shake.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvHud = CreateConVar("kirin_c4_hud", "1", "Show C4 charge/active/armed status in HintText after map intro.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvCountdown = CreateConVar("kirin_c4_countdown_hud", "1", "Show nearest Timer C4 countdown in HintText after map intro.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvSilent = CreateConVar("kirin_c4_silent", "0", "Disable plugin sounds and confirmation chat.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvDisconnectRule = CreateConVar("kirin_c4_disconnect_rule", "1", "Owner disconnect: 0 keep/world, 1 delete, 2 detonate.", FCVAR_NOTIFY, true, 0.0, true, 2.0);
    KMC4_g_cvDeadOwnerRule = CreateConVar("kirin_c4_dead_owner_rule", "0", "Owner dies: 0 keep, 1 delete, 2 detonate.", FCVAR_NOTIFY, true, 0.0, true, 2.0);
    KMC4_g_cvAutoDetonateWipe = CreateConVar("kirin_c4_auto_detonate_wipe", "0", "Detonate all on wipe/round end.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvPhysicsBlast = CreateConVar("kirin_c4_physics_blast", "1", "Push nearby physics props.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvCarAlarm = CreateConVar("kirin_c4_car_alarm", "1", "Interact with nearby alarm cars.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvGascanChain = CreateConVar("kirin_c4_gascan_chain", "1", "Trigger nearby gascans.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvPropaneChain = CreateConVar("kirin_c4_propane_chain", "1", "Trigger propane/oxygen tanks.", FCVAR_NOTIFY, true, 0.0, true, 1.0);

    KMC4_g_cvAllowBots = CreateConVar("kirin_c4_allow_bots", "1", "Allow bots to own C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvBotAutoPlace = CreateConVar("kirin_c4_bot_auto_place", "0", "Survivor bots auto-place emergency timer C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvBotAvoid = CreateConVar("kirin_c4_bot_avoid", "1", "Bots move away from armed C4.", FCVAR_NOTIFY, true, 0.0, true, 1.0);
    KMC4_g_cvVersusDamageScale = CreateConVar("kirin_c4_versus_damage_scale", "0.75", "Damage multiplier in Versus/Scavenge.", FCVAR_NOTIFY, true, 0.0, true, 5.0);

    KMC4_g_cvRandomEventCount = CreateConVar("kirin_c4_random_event_count", "3", "C4 spawned by random event.", FCVAR_NOTIFY, true, 1.0, true, 30.0);

    RegConsoleCmd("sm_c4", KMC4_Command_C4Menu);
    RegConsoleCmd("c4", KMC4_Command_C4Menu);
    RegConsoleCmd("sm_c4place", KMC4_Command_C4Place);
    RegConsoleCmd("sm_c4det", KMC4_Command_C4Detonate);
    RegConsoleCmd("sm_c4arm", KMC4_Command_C4Arm);
    RegConsoleCmd("sm_c4disarm", KMC4_Command_C4Disarm);
    RegConsoleCmd("sm_c4pickup", KMC4_Command_C4Pickup);

    RegAdminCmd("sm_c4clear", KMC4_Command_C4Clear, ADMFLAG_GENERIC);
    RegAdminCmd("sm_c4preset", KMC4_Command_C4Preset, ADMFLAG_GENERIC);
    RegAdminCmd("sm_c4zoneadd", KMC4_Command_C4ZoneAdd, ADMFLAG_GENERIC);
    RegAdminCmd("sm_c4zonesave", KMC4_Command_C4ZoneSave, ADMFLAG_GENERIC);
    RegAdminCmd("sm_c4spotadd", KMC4_Command_C4SpotAdd, ADMFLAG_GENERIC);
    RegAdminCmd("sm_c4spotsave", KMC4_Command_C4SpotSave, ADMFLAG_GENERIC);
    RegAdminCmd("sm_c4event", KMC4_Command_C4Event, ADMFLAG_GENERIC);

    HookEvent("round_start", KMC4_Event_RoundStart, EventHookMode_PostNoCopy);
    HookEvent("round_end", KMC4_Event_RoundEnd, EventHookMode_PostNoCopy);
    HookEvent("player_left_start_area", KMC4_Event_PlayerLeftStartArea, EventHookMode_PostNoCopy);
    HookEvent("player_left_safe_area", KMC4_Event_PlayerLeftStartArea, EventHookMode_PostNoCopy);
    HookEvent("mission_lost", KMC4_Event_MissionLost, EventHookMode_PostNoCopy);
    HookEvent("player_death", KMC4_Event_PlayerDeath, EventHookMode_Post);
    HookEvent("finale_start", KMC4_Event_FinaleStart, EventHookMode_PostNoCopy);
    HookEvent("finale_win", KMC4_Event_FinaleEnd, EventHookMode_PostNoCopy);

    AutoExecConfig(true, "kirin_c4");

    // Create workers only when gameplay/HUD actually needs them.
    KMC4_g_cvEnable.AddChangeHook(KMC4_RuntimeConVarChanged);
    KMC4_g_cvHud.AddChangeHook(KMC4_RuntimeConVarChanged);
    KMC4_g_cvRecharge.AddChangeHook(KMC4_RuntimeConVarChanged);
    KMC4_g_cvBotAvoid.AddChangeHook(KMC4_RuntimeConVarChanged);
    KMC4_g_cvBotAutoPlace.AddChangeHook(KMC4_RuntimeConVarChanged);
    KMC4_RuntimeRefresh();
}

public void KMC4_OnConfigsExecuted()
{
    KMC4_g_cvModel.GetString(KMC4_g_sModel, sizeof(KMC4_g_sModel));
    KMC4_g_cvBeepSound.GetString(KMC4_g_sBeepSound, sizeof(KMC4_g_sBeepSound));
    KMC4_g_cvExplosionSound.GetString(KMC4_g_sExplosionSound, sizeof(KMC4_g_sExplosionSound));

    KMC4_PrecacheAssets();
}

public void KMC4_OnMapStart()
{
    KMC4_RuntimeStop();
    KMC4_g_bFinaleStarted = false;
    KMC4_g_bHintRoundReady = false;

    for (int client = 1; client <= MaxClients; client++)
    {
        KMC4_g_fHintReadyAt[client] = 0.0;
    }

    KMC4_g_cvModel.GetString(KMC4_g_sModel, sizeof(KMC4_g_sModel));
    KMC4_g_cvBeepSound.GetString(KMC4_g_sBeepSound, sizeof(KMC4_g_sBeepSound));
    KMC4_g_cvExplosionSound.GetString(KMC4_g_sExplosionSound, sizeof(KMC4_g_sExplosionSound));

    KMC4_PrecacheAssets();
    KMC4_LoadNoBuildZones();
    KMC4_LoadSavedSpots();

    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientConnected(client) && !KMC4_g_cvPersistCharges.BoolValue)
        {
            KMC4_g_iCharges[client] = KMC4_g_cvMaxCharges.IntValue;
        }
    }
}

public void KMC4_OnMapEnd()
{
    KMC4_RuntimeStop();
    KMC4_CleanupAllC4(false);
    KMC4_g_iZoneCount = 0;
    KMC4_g_iSpotCount = 0;
}

public void KMC4_OnClientConnected(int client)
{
    KMC4_g_iCharges[client] = KMC4_g_cvMaxCharges.IntValue;
    KMC4_g_iClientMode[client] = KMC4_MODE_REMOTE;
    KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_STANDARD;
    KMC4_g_iLastC4Id[client] = 0;
    KMC4_g_bClientSafe[client] = false;
    KMC4_g_bPreview[client] = false;
    KMC4_g_fNextPlace[client] = 0.0;
    KMC4_g_fNextRecharge[client] = GetGameTime() + KMC4_g_cvRechargeTime.FloatValue;

    // Late join/load transition guard.
    KMC4_g_fHintReadyAt[client] = GetGameTime() + 2.0;

    KMC4_g_iLastHudCharges[client] = -999;
    KMC4_g_iLastHudActive[client] = -999;
    KMC4_g_iLastHudArmed[client] = -999;
    KMC4_g_iLastCountdownSecond[client] = -999;

    KMC4_g_iUseTarget[client] = -1;
    KMC4_g_fUseStart[client] = 0.0;
    KMC4_RuntimeRefresh();
}

public void KMC4_OnClientDisconnect(int client)
{
    int rule = KMC4_g_cvDisconnectRule.IntValue;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent) || KMC4_g_iOwner[ent] != client)
        {
            continue;
        }

        if (rule == 1)
        {
            KMC4_RemoveC4(ent);
        }
        else if (rule == 2)
        {
            KMC4_ExplodeC4(ent);
        }
        else
        {
            KMC4_g_iOwner[ent] = 0;
        }
    }
}

public void KMC4_OnEntityDestroyed(int entity)
{
    if (entity <= MaxClients || entity >= KMC4_MAX_TRACKED_ENTS)
    {
        return;
    }

    if (!KMC4_g_bC4[entity])
    {
        return;
    }

    KMC4_ClearC4Data(entity);
}

public Action KMC4_OnClientSayCommand(int client, const char[] command, const char[] sArgs)
{
    if (!KMC4_g_cvEnable.BoolValue || !KMC4_IsValidHuman(client))
    {
        return Plugin_Continue;
    }

    char message[256];
    strcopy(message, sizeof(message), sArgs);
    TrimString(message);

    char args[8][64];
    int count = ExplodeString(message, " ", args, sizeof(args), sizeof(args[]));

    if (count <= 0)
    {
        return Plugin_Continue;
    }

    if (StrEqual(args[0], "c4", false))
    {
        KMC4_ShowC4Menu(client);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4place", false))
    {
        KMC4_TryPlaceC4(client);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4arm", false))
    {
        KMC4_ArmNearestOrAimed(client);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4disarm", false))
    {
        KMC4_DisarmNearestOrAimed(client);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4pickup", false))
    {
        KMC4_PickupNearestOrAimed(client);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4preview", false))
    {
        KMC4_g_bPreview[client] = !KMC4_g_bPreview[client];
        KMC4_RuntimeRefresh();
        KMC4_C4Say(client, "Placement preview: %s", KMC4_g_bPreview[client] ? "ON" : "OFF");
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4safe", false))
    {
        KMC4_g_bClientSafe[client] = !KMC4_g_bClientSafe[client];
        KMC4_C4Say(client, "Safe placement: %s", KMC4_g_bClientSafe[client] ? "ON" : "OFF");
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4mode", false))
    {
        if (count >= 2)
        {
            KMC4_SetClientModeByName(client, args[1]);
        }
        else
        {
            KMC4_CycleClientMode(client);
        }

        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4payload", false))
    {
        if (count >= 2)
        {
            KMC4_SetClientPayloadByName(client, args[1]);
        }
        else
        {
            KMC4_CycleClientPayload(client);
        }

        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4det", false))
    {
        char option[64];
        if (count >= 2)
        {
            strcopy(option, sizeof(option), args[1]);
        }
        else
        {
            strcopy(option, sizeof(option), "last");
        }

        KMC4_HandleDetonateRequest(client, option);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4clear", false) && KMC4_IsC4Admin(client))
    {
        KMC4_CleanupAllC4(false);
        KMC4_C4Say(client, "All C4 cleared.");
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4preset", false) && KMC4_IsC4Admin(client))
    {
        if (count >= 2)
        {
            KMC4_ApplyPreset(args[1]);
            KMC4_C4Say(client, "Preset applied: %s", args[1]);
        }

        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4zoneadd", false) && KMC4_IsC4Admin(client))
    {
        float radius = 250.0;

        if (count >= 2)
        {
            radius = StringToFloat(args[1]);
        }

        KMC4_AddNoBuildZoneFromAim(client, radius);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4zonesave", false) && KMC4_IsC4Admin(client))
    {
        KMC4_SaveNoBuildZones();
        KMC4_C4Say(client, "No-build zones saved.");
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4spotadd", false) && KMC4_IsC4Admin(client))
    {
        KMC4_AddSavedSpotFromAim(client);
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4spotsave", false) && KMC4_IsC4Admin(client))
    {
        KMC4_SaveSpots();
        KMC4_C4Say(client, "C4 spots saved.");
        return Plugin_Handled;
    }

    if (StrEqual(args[0], "c4event", false) && KMC4_IsC4Admin(client))
    {
        int amount = KMC4_g_cvRandomEventCount.IntValue;

        if (count >= 2)
        {
            amount = StringToInt(args[1]);
        }

        KMC4_SpawnRandomC4Event(amount);
        return Plugin_Handled;
    }

    return Plugin_Continue;
}

public Action KMC4_Command_C4Menu(int client, int args)
{
    if (KMC4_IsValidHuman(client))
    {
        KMC4_ShowC4Menu(client);
    }

    return Plugin_Handled;
}

public Action KMC4_Command_C4Place(int client, int args)
{
    if (KMC4_IsValidHuman(client))
    {
        KMC4_TryPlaceC4(client);
    }

    return Plugin_Handled;
}

public Action KMC4_Command_C4Arm(int client, int args)
{
    if (KMC4_IsValidHuman(client))
    {
        KMC4_ArmNearestOrAimed(client);
    }

    return Plugin_Handled;
}

public Action KMC4_Command_C4Disarm(int client, int args)
{
    if (KMC4_IsValidHuman(client))
    {
        KMC4_DisarmNearestOrAimed(client);
    }

    return Plugin_Handled;
}

public Action KMC4_Command_C4Pickup(int client, int args)
{
    if (KMC4_IsValidHuman(client))
    {
        KMC4_PickupNearestOrAimed(client);
    }

    return Plugin_Handled;
}

public Action KMC4_Command_C4Detonate(int client, int args)
{
    if (!KMC4_IsValidHuman(client))
    {
        return Plugin_Handled;
    }

    char option[64];

    if (args >= 1)
    {
        GetCmdArg(1, option, sizeof(option));
    }
    else
    {
        strcopy(option, sizeof(option), "last");
    }

    KMC4_HandleDetonateRequest(client, option);
    return Plugin_Handled;
}

public Action KMC4_Command_C4Clear(int client, int args)
{
    KMC4_CleanupAllC4(false);
    KMC4_C4Say(client, "All C4 cleared.");
    return Plugin_Handled;
}

public Action KMC4_Command_C4Preset(int client, int args)
{
    if (args < 1)
    {
        ReplyToCommand(client, "Usage: sm_c4preset normal|heavy|safe|chaos");
        return Plugin_Handled;
    }

    char preset[32];
    GetCmdArg(1, preset, sizeof(preset));

    KMC4_ApplyPreset(preset);
    KMC4_C4Say(client, "Preset applied: %s", preset);

    return Plugin_Handled;
}

public Action KMC4_Command_C4ZoneAdd(int client, int args)
{
    float radius = 250.0;

    if (args >= 1)
    {
        char value[32];
        GetCmdArg(1, value, sizeof(value));
        radius = StringToFloat(value);
    }

    KMC4_AddNoBuildZoneFromAim(client, radius);
    return Plugin_Handled;
}

public Action KMC4_Command_C4ZoneSave(int client, int args)
{
    KMC4_SaveNoBuildZones();
    KMC4_C4Say(client, "No-build zones saved.");
    return Plugin_Handled;
}

public Action KMC4_Command_C4SpotAdd(int client, int args)
{
    KMC4_AddSavedSpotFromAim(client);
    return Plugin_Handled;
}

public Action KMC4_Command_C4SpotSave(int client, int args)
{
    KMC4_SaveSpots();
    KMC4_C4Say(client, "C4 spots saved.");
    return Plugin_Handled;
}

public Action KMC4_Command_C4Event(int client, int args)
{
    int amount = KMC4_g_cvRandomEventCount.IntValue;

    if (args >= 1)
    {
        char value[32];
        GetCmdArg(1, value, sizeof(value));
        amount = StringToInt(value);
    }

    KMC4_SpawnRandomC4Event(amount);
    return Plugin_Handled;
}

void KMC4_ShowC4Menu(int client)
{
    Menu menu = new Menu(KMC4_MenuHandler_C4);

    char modeName[32];
    char payloadName[32];

    KMC4_GetModeName(KMC4_g_iClientMode[client], modeName, sizeof(modeName));
    KMC4_GetPayloadName(KMC4_g_iClientPayload[client], payloadName, sizeof(payloadName));

    char title[256];
    Format(
        title,
        sizeof(title),
        "KIRIN C4\nCharges: %d/%d | Active: %d | Armed: %d\nMode: %s | Payload: %s",
        KMC4_g_iCharges[client],
        KMC4_g_cvMaxCharges.IntValue,
        KMC4_CountOwnerC4(client),
        KMC4_CountOwnerArmedC4(client),
        modeName,
        payloadName
    );

    menu.SetTitle(title);

    menu.AddItem("place", "1. Place C4");
    menu.AddItem("detonation", "2. Detonation >");
    menu.AddItem("mode", "3. Mode >");
    menu.AddItem("payload", "4. Payload >");
    menu.AddItem("arm", "5. Arm C4");
    menu.AddItem("disarm", "6. Disarm C4");
    menu.AddItem("pickup", "7. Pickup C4");

    char item[128];

    Format(
        item,
        sizeof(item),
        "8. Safe Placement: %s",
        KMC4_g_bClientSafe[client] ? "ON" : "OFF"
    );
    menu.AddItem("safe", item);

    Format(
        item,
        sizeof(item),
        "9. Placement Preview: %s",
        KMC4_g_bPreview[client] ? "ON" : "OFF"
    );
    menu.AddItem("preview", item);

    menu.ExitBackButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KMC4_MenuHandler_C4(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select) KM2_RememberLastPage(client, menu, item);
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KM2_Tools(client, KM2_C4);
        return 0;
    }
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action != MenuAction_Select)
    {
        return 0;
    }

    char info[32];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "place"))
    {
        KMC4_TryPlaceC4(client);
        KMC4_ShowC4Menu(client);
    }
    else if (StrEqual(info, "detonation"))
    {
        KMC4_ShowDetonationMenu(client);
    }
    else if (StrEqual(info, "mode"))
    {
        KMC4_ShowModeMenu(client);
    }
    else if (StrEqual(info, "payload"))
    {
        KMC4_ShowPayloadMenu(client);
    }
    else if (StrEqual(info, "arm"))
    {
        KMC4_ArmNearestOrAimed(client);
        KMC4_ShowC4Menu(client);
    }
    else if (StrEqual(info, "disarm"))
    {
        KMC4_DisarmNearestOrAimed(client);
        KMC4_ShowC4Menu(client);
    }
    else if (StrEqual(info, "pickup"))
    {
        KMC4_PickupNearestOrAimed(client);
        KMC4_ShowC4Menu(client);
    }
    else if (StrEqual(info, "safe"))
    {
        KMC4_g_bClientSafe[client] = !KMC4_g_bClientSafe[client];
        KMC4_ShowC4Menu(client);
    }
    else if (StrEqual(info, "preview"))
    {
        KMC4_g_bPreview[client] = !KMC4_g_bPreview[client];
        KMC4_RuntimeRefresh();
        KMC4_ShowC4Menu(client);
    }

    return 0;
}

void KMC4_ShowDetonationMenu(int client)
{
    Menu menu = new Menu(KMC4_MenuHandler_Detonation);

    char title[192];
    Format(
        title,
        sizeof(title),
        "KIRIN C4 - DETONATION\nActive: %d | Armed: %d",
        KMC4_CountOwnerC4(client),
        KMC4_CountOwnerArmedC4(client)
    );

    menu.SetTitle(title);

    menu.AddItem("last", "1. Detonate Last C4");
    menu.AddItem("nearest", "2. Detonate Nearest C4");
    menu.AddItem("all", "3. Detonate All My C4");
    menu.AddItem("area", "4. Detonate Area");
    menu.AddItem("select", "5. Select C4 by ID >");
    menu.AddItem("back", "<< Back");

    menu.ExitButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KMC4_MenuHandler_Detonation(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select) KM2_RememberLastPage(client, menu, item);
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action != MenuAction_Select)
    {
        return 0;
    }

    char info[32];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "back"))
    {
        KMC4_ShowC4Menu(client);
        return 0;
    }

    if (StrEqual(info, "select"))
    {
        KMC4_ShowC4SelectMenu(client);
        return 0;
    }

    KMC4_HandleDetonateRequest(client, info);
    KMC4_ShowDetonationMenu(client);

    return 0;
}

void KMC4_ShowModeMenu(int client)
{
    Menu menu = new Menu(KMC4_MenuHandler_Mode);

    char current[32];
    KMC4_GetModeName(KMC4_g_iClientMode[client], current, sizeof(current));

    char title[128];
    Format(
        title,
        sizeof(title),
        "KIRIN C4 - MODE\nCurrent: %s",
        current
    );
    menu.SetTitle(title);

    char label[96];

    Format(
        label,
        sizeof(label),
        "Remote%s",
        KMC4_g_iClientMode[client] == KMC4_MODE_REMOTE ? " [CURRENT]" : ""
    );
    menu.AddItem("remote", label);

    Format(
        label,
        sizeof(label),
        "Timer%s",
        KMC4_g_iClientMode[client] == KMC4_MODE_TIMER ? " [CURRENT]" : ""
    );
    menu.AddItem("timer", label);

    Format(
        label,
        sizeof(label),
        "Proximity%s",
        KMC4_g_iClientMode[client] == KMC4_MODE_PROXIMITY ? " [CURRENT]" : ""
    );
    menu.AddItem("proximity", label);

    Format(
        label,
        sizeof(label),
        "Tripwire%s",
        KMC4_g_iClientMode[client] == KMC4_MODE_TRIPWIRE ? " [CURRENT]" : ""
    );
    menu.AddItem("tripwire", label);

    menu.AddItem("back", "<< Back");

    menu.ExitButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KMC4_MenuHandler_Mode(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select) KM2_RememberLastPage(client, menu, item);
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action != MenuAction_Select)
    {
        return 0;
    }

    char info[32];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "back"))
    {
        KMC4_ShowC4Menu(client);
        return 0;
    }

    KMC4_SetClientModeByName(client, info);
    KMC4_ShowModeMenu(client);

    return 0;
}

void KMC4_ShowPayloadMenu(int client)
{
    Menu menu = new Menu(KMC4_MenuHandler_Payload);

    char current[32];
    KMC4_GetPayloadName(KMC4_g_iClientPayload[client], current, sizeof(current));

    char title[128];
    Format(
        title,
        sizeof(title),
        "KIRIN C4 - PAYLOAD\nCurrent: %s",
        current
    );
    menu.SetTitle(title);

    KMC4_AddPayloadMenuItem(menu, client, "standard", KMC4_PAYLOAD_STANDARD, "Standard");
    KMC4_AddPayloadMenuItem(menu, client, "ap", KMC4_PAYLOAD_AP, "Armor-Piercing");
    KMC4_AddPayloadMenuItem(menu, client, "concussion", KMC4_PAYLOAD_CONCUSSION, "Concussion");
    KMC4_AddPayloadMenuItem(menu, client, "incendiary", KMC4_PAYLOAD_INCENDIARY, "Incendiary");
    KMC4_AddPayloadMenuItem(menu, client, "napalm", KMC4_PAYLOAD_NAPALM, "Napalm");
    KMC4_AddPayloadMenuItem(menu, client, "shrapnel", KMC4_PAYLOAD_SHRAPNEL, "Shrapnel");
    KMC4_AddPayloadMenuItem(menu, client, "emp", KMC4_PAYLOAD_EMP, "EMP");
    KMC4_AddPayloadMenuItem(menu, client, "flash", KMC4_PAYLOAD_FLASH, "Flash");

    menu.AddItem("back", "<< Back");

    menu.ExitButton = true;
    KM2_DisplayRemembered(client, menu);
}

void KMC4_AddPayloadMenuItem(
    Menu menu,
    int client,
    const char[] info,
    int payload,
    const char[] name
)
{
    char label[96];

    Format(
        label,
        sizeof(label),
        "%s%s",
        name,
        KMC4_g_iClientPayload[client] == payload ? " [CURRENT]" : ""
    );

    menu.AddItem(info, label);
}

public int KMC4_MenuHandler_Payload(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select) KM2_RememberLastPage(client, menu, item);
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action != MenuAction_Select)
    {
        return 0;
    }

    char info[32];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "back"))
    {
        KMC4_ShowC4Menu(client);
        return 0;
    }

    KMC4_SetClientPayloadByName(client, info);
    KMC4_ShowPayloadMenu(client);

    return 0;
}

void KMC4_ShowC4SelectMenu(int client)
{
    Menu menu = new Menu(KMC4_MenuHandler_C4Select);

    menu.SetTitle("KIRIN C4 - SELECT C4 BY ID");

    bool found = false;

    float clientPos[3];

    if (
        client > 0
        && client <= MaxClients
        && IsClientInGame(client)
    )
    {
        GetClientAbsOrigin(client, clientPos);
    }

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent))
        {
            continue;
        }

        if (!KMC4_CanClientControlC4(client, ent, true))
        {
            continue;
        }

        found = true;

        char info[16];
        IntToString(KMC4_g_iC4Id[ent], info, sizeof(info));

        char modeName[32];
        char payloadName[32];

        KMC4_GetModeName(KMC4_g_iMode[ent], modeName, sizeof(modeName));
        KMC4_GetPayloadName(KMC4_g_iPayload[ent], payloadName, sizeof(payloadName));

        float c4Pos[3];
        KMC4_GetEntityOrigin(ent, c4Pos);

        int distance = RoundToNearest(
            GetVectorDistance(clientPos, c4Pos)
        );

        char label[192];
        Format(
            label,
            sizeof(label),
            "C4 #%d | %s | %s | %du",
            KMC4_g_iC4Id[ent],
            modeName,
            payloadName,
            distance
        );

        menu.AddItem(info, label);
    }

    if (!found)
    {
        menu.AddItem(
            "none",
            "No armed C4 available",
            ITEMDRAW_DISABLED
        );
    }

    menu.AddItem("back", "<< Back");

    menu.ExitButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KMC4_MenuHandler_C4Select(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select) KM2_RememberLastPage(client, menu, item);
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action != MenuAction_Select)
    {
        return 0;
    }

    char info[32];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "back"))
    {
        KMC4_ShowDetonationMenu(client);
        return 0;
    }

    if (StrEqual(info, "none"))
    {
        KMC4_ShowC4SelectMenu(client);
        return 0;
    }

    int id = StringToInt(info);

    if (id <= 0)
    {
        KMC4_ShowC4SelectMenu(client);
        return 0;
    }

    char option[16];
    IntToString(id, option, sizeof(option));

    KMC4_HandleDetonateRequest(client, option);
    KMC4_ShowC4SelectMenu(client);

    return 0;
}

bool KMC4_TryPlaceC4(int client)
{
    if (!KMC4_CanClientPlace(client))
    {
        return false;
    }

    float pos[3];
    float normal[3];
    int hitEnt = -1;

    if (!KMC4_TraceAimSurface(client, pos, normal, hitEnt))
    {
        KMC4_C4Say(client, "Invalid placement surface.");
        return false;
    }

    if (!KMC4_IsSurfaceAllowed(normal))
    {
        KMC4_C4Say(client, "That surface type is disabled.");
        return false;
    }

    if (!KMC4_g_cvAllowProp.BoolValue && hitEnt > 0)
    {
        KMC4_C4Say(client, "Placement on props is disabled.");
        return false;
    }

    if (!KMC4_IsPlacementAreaAllowed(client, pos))
    {
        return false;
    }

    int ent = KMC4_SpawnC4(
        client,
        pos,
        normal,
        hitEnt,
        KMC4_g_iClientMode[client],
        KMC4_g_iClientPayload[client],
        !(KMC4_g_bClientSafe[client] || KMC4_g_cvManualArm.BoolValue)
    );

    if (ent <= MaxClients)
    {
        KMC4_C4Say(client, "Failed to create C4 entity.");
        return false;
    }

    KMC4_g_iCharges[client]--;
    KMC4_RuntimeRefresh();
    KMC4_g_fNextPlace[client] = GetGameTime() + KMC4_g_cvCooldown.FloatValue;
    KMC4_g_iLastC4Id[client] = KMC4_g_iC4Id[ent];

    if (KMC4_g_bFallbackVisual[ent])
    {
        KMC4_C4Say(
            client,
            "Model precache table is full/unavailable: C4 #%d is using safe light-only visual.",
            KMC4_g_iC4Id[ent]
        );
    }

    char modeName[32];
    char payloadName[32];

    KMC4_GetModeName(KMC4_g_iMode[ent], modeName, sizeof(modeName));
    KMC4_GetPayloadName(KMC4_g_iPayload[ent], payloadName, sizeof(payloadName));

    KMC4_C4Say(
        client,
        "C4 #%d placed [%s / %s] %s.",
        KMC4_g_iC4Id[ent],
        modeName,
        payloadName,
        KMC4_g_bArmed[ent] ? "ARMED" : "SAFE"
    );

    KMC4_LogC4(client, "placed", ent);

    return true;
}

bool KMC4_CanClientPlace(int client)
{
    if (!KMC4_g_cvEnable.BoolValue)
    {
        return false;
    }

    if (!IsClientInGame(client) || !IsPlayerAlive(client))
    {
        KMC4_C4Say(client, "You must be alive.");
        return false;
    }

    if (GetClientTeam(client) != KMC4_TEAM_SURVIVOR)
    {
        KMC4_C4Say(client, "Only Survivors can place C4.");
        return false;
    }

    if (IsFakeClient(client) && !KMC4_g_cvAllowBots.BoolValue)
    {
        return false;
    }

    if (KMC4_g_iCharges[client] <= 0)
    {
        KMC4_C4Say(client, "No C4 charges.");
        return false;
    }

    if (GetGameTime() < KMC4_g_fNextPlace[client])
    {
        KMC4_C4Say(client, "C4 placement is cooling down.");
        return false;
    }

    if (KMC4_CountAllC4() >= KMC4_g_cvGlobalLimit.IntValue)
    {
        KMC4_C4Say(client, "Global C4 limit reached.");
        return false;
    }

    if (KMC4_CountOwnerC4(client) >= KMC4_g_cvPlayerLimit.IntValue)
    {
        KMC4_C4Say(client, "Your active C4 limit is reached.");
        return false;
    }

    if (!KMC4_g_cvWaterproof.BoolValue && HasEntProp(client, Prop_Send, "m_nWaterLevel"))
    {
        if (GetEntProp(client, Prop_Send, "m_nWaterLevel") >= 2)
        {
            KMC4_C4Say(client, "C4 is not waterproof.");
            return false;
        }
    }

    if (KMC4_g_cvFinaleRestrict.BoolValue && KMC4_g_bFinaleStarted)
    {
        KMC4_C4Say(client, "C4 placement is disabled during finale.");
        return false;
    }

    return true;
}

bool KMC4_TraceAimSurface(int client, float pos[3], float normal[3], int &hitEnt)
{
    float eyePos[3];
    float eyeAng[3];
    float endPos[3];
    float aimForward[3];

    GetClientEyePosition(client, eyePos);
    GetClientEyeAngles(client, eyeAng);
    GetAngleVectors(eyeAng, aimForward, NULL_VECTOR, NULL_VECTOR);

    ScaleVector(aimForward, KMC4_g_cvPlacementRange.FloatValue);
    AddVectors(eyePos, aimForward, endPos);

    Handle trace = TR_TraceRayFilterEx(
        eyePos,
        endPos,
        MASK_SOLID,
        RayType_EndPoint,
        KMC4_TraceFilter_Placement,
        client
    );

    if (!TR_DidHit(trace))
    {
        delete trace;
        return false;
    }

    TR_GetEndPosition(pos, trace);
    TR_GetPlaneNormal(trace, normal);
    hitEnt = TR_GetEntityIndex(trace);

    delete trace;

    // Offset away from the surface to avoid spawning inside it.
    float offset[3];
    offset[0] = normal[0];
    offset[1] = normal[1];
    offset[2] = normal[2];
    ScaleVector(offset, 2.5);
    AddVectors(pos, offset, pos);

    return true;
}

public bool KMC4_TraceFilter_Placement(int entity, int contentsMask, any data)
{
    int client = data;

    if (entity == client)
    {
        return false;
    }

    if (entity > 0 && entity <= MaxClients)
    {
        return false;
    }

    if (entity > MaxClients && entity < KMC4_MAX_TRACKED_ENTS && KMC4_g_bC4[entity])
    {
        return false;
    }

    return true;
}

bool KMC4_IsSurfaceAllowed(const float normal[3])
{
    // z close to +1 = floor, z close to -1 = ceiling, otherwise wall.
    if (normal[2] > 0.65)
    {
        return KMC4_g_cvAllowFloor.BoolValue;
    }

    if (normal[2] < -0.65)
    {
        return KMC4_g_cvAllowCeiling.BoolValue;
    }

    return KMC4_g_cvAllowWall.BoolValue;
}

bool KMC4_IsPlacementAreaAllowed(int client, const float pos[3])
{
    if (KMC4_IsInsideNoBuildZone(pos))
    {
        KMC4_C4Say(client, "This is a C4 no-build zone.");
        return false;
    }

    float restrictRadius = KMC4_g_cvRestrictRadius.FloatValue;

    if (
        KMC4_g_cvSaferoomRestrict.BoolValue
        && KMC4_IsNearClassname(pos, "prop_door_rotating_checkpoint", restrictRadius)
    )
    {
        KMC4_C4Say(client, "C4 is blocked near saferoom doors.");
        return false;
    }

    if (KMC4_g_cvSpawnRestrict.BoolValue)
    {
        if (
            KMC4_IsNearClassname(pos, "info_survivor_position", restrictRadius)
            || KMC4_IsNearClassname(pos, "info_zombie_spawn", restrictRadius)
        )
        {
            KMC4_C4Say(client, "C4 is blocked near spawn areas.");
            return false;
        }
    }

    return true;
}

int KMC4_SpawnC4(
    int owner,
    const float pos[3],
    const float normal[3],
    int parentEnt,
    int mode,
    int payload,
    bool armed
)
{
    char visualModel[PLATFORM_MAX_PATH];
    bool hasVisualModel = KMC4_ResolveSafeC4Model(visualModel, sizeof(visualModel));

    int ent;

    if (hasVisualModel)
    {
        ent = CreateEntityByName("prop_dynamic_override");
    }
    else
    {
        // Model table can be full on heavily modded servers.
        // info_target needs no model slot; a model-free light is attached below.
        ent = CreateEntityByName("info_target");
    }

    if (ent <= MaxClients)
    {
        return -1;
    }

    if (hasVisualModel)
    {
        DispatchKeyValue(ent, "model", visualModel);
        DispatchKeyValue(ent, "solid", "6");
        DispatchKeyValue(ent, "spawnflags", "256");
    }

    DispatchSpawn(ent);
    ActivateEntity(ent);

    KMC4_g_bFallbackVisual[ent] = !hasVisualModel;

    float ang[3];
    GetVectorAngles(normal, ang);
    ang[0] += 90.0;

    TeleportEntity(ent, pos, ang, NULL_VECTOR);

    if (HasEntProp(ent, Prop_Send, "m_flModelScale"))
    {
        SetEntPropFloat(ent, Prop_Send, "m_flModelScale", 0.70);
    }

    if (parentEnt > MaxClients && IsValidEntity(parentEnt))
    {
        SetVariantString("!activator");
        AcceptEntityInput(ent, "SetParent", parentEnt, ent);

        KMC4_g_iParentEnt[ent] = EntIndexToEntRef(parentEnt);
    }
    else
    {
        KMC4_g_iParentEnt[ent] = INVALID_ENT_REFERENCE;
    }

    KMC4_g_bC4[ent] = true;
    KMC4_g_iOwner[ent] = owner;
    KMC4_g_iC4Id[ent] = KMC4_g_iNextC4Id++;
    KMC4_g_iMode[ent] = mode;
    KMC4_g_iPayload[ent] = payload;
    KMC4_g_iC4Health[ent] = KMC4_g_cvC4Health.IntValue;

    KMC4_g_vSurfaceNormal[ent][0] = normal[0];
    KMC4_g_vSurfaceNormal[ent][1] = normal[1];
    KMC4_g_vSurfaceNormal[ent][2] = normal[2];

    if (KMC4_g_cvBreakable.BoolValue && !KMC4_g_bFallbackVisual[ent])
    {
        if (HasEntProp(ent, Prop_Data, "m_takedamage"))
        {
            SetEntProp(ent, Prop_Data, "m_takedamage", 2, 1);
        }

        SDKHook(ent, SDKHook_OnTakeDamage, KMC4_Hook_C4TakeDamage);
    }

    if (KMC4_g_cvGlow.BoolValue)
    {
        KMC4_CreateC4Led(ent);
    }

    if (armed)
    {
        KMC4_ArmC4(ent);
    }
    else
    {
        KMC4_g_bArmed[ent] = false;
    KMC4_g_bFallbackVisual[ent] = false;
        KMC4_SetC4VisualColor(ent, 180, 180, 180, 255);
    }

    return ent;
}

void KMC4_ArmC4(int ent)
{
    if (!KMC4_IsTrackedC4(ent))
    {
        return;
    }

    KMC4_g_bArmed[ent] = true;

    KMC4_SetC4VisualColor(ent, 255, 255, 255, 255);

    if (KMC4_g_iMode[ent] == KMC4_MODE_TIMER)
    {
        KMC4_g_fTimerEnd[ent] = GetGameTime() + KMC4_g_cvTimerSeconds.FloatValue;
    }
    else
    {
        KMC4_g_fTimerEnd[ent] = 0.0;
    }

    KMC4_g_fLastBeep[ent] = 0.0;
    KMC4_RuntimeRefresh();
}

void KMC4_DisarmC4(int ent)
{
    if (!KMC4_IsTrackedC4(ent))
    {
        return;
    }

    KMC4_g_bArmed[ent] = false;
    KMC4_g_fTimerEnd[ent] = 0.0;
    KMC4_SetC4VisualColor(ent, 180, 180, 180, 255);
}

void KMC4_RemoveC4(int ent)
{
    if (!KMC4_IsTrackedC4(ent))
    {
        return;
    }

    int led = KMC4_GetLedEntity(ent);

    if (led > MaxClients && IsValidEntity(led))
    {
        AcceptEntityInput(led, "Kill");
    }

    KMC4_ClearC4Data(ent);

    if (IsValidEntity(ent))
    {
        AcceptEntityInput(ent, "Kill");
    }
}

void KMC4_ClearC4Data(int ent)
{
    if (ent <= MaxClients || ent >= KMC4_MAX_TRACKED_ENTS)
    {
        return;
    }

    KMC4_g_bC4[ent] = false;
    KMC4_g_bArmed[ent] = false;
    KMC4_g_iOwner[ent] = 0;
    KMC4_g_iC4Id[ent] = 0;
    KMC4_g_iMode[ent] = KMC4_MODE_REMOTE;
    KMC4_g_iPayload[ent] = KMC4_PAYLOAD_STANDARD;
    KMC4_g_iC4Health[ent] = 0;
    KMC4_g_iParentEnt[ent] = INVALID_ENT_REFERENCE;
    KMC4_g_iLedEnt[ent] = INVALID_ENT_REFERENCE;
    KMC4_g_fTimerEnd[ent] = 0.0;
    KMC4_g_fLastBeep[ent] = 0.0;

    KMC4_g_vSurfaceNormal[ent][0] = 0.0;
    KMC4_g_vSurfaceNormal[ent][1] = 0.0;
    KMC4_g_vSurfaceNormal[ent][2] = 1.0;
}

void KMC4_CreateC4Led(int c4)
{
    float pos[3];
    KMC4_GetEntityOrigin(c4, pos);

    int led = -1;

    // Use env_sprite only when the sprite is already in the model table.
    // Otherwise use model-free light_dynamic so a full model table cannot crash the server.
    if (
        KMC4_g_cvForceModelPrecache.BoolValue
        && KMC4_g_iHaloSprite > 0
        && IsModelPrecached("sprites/glow01.vmt")
    )
    {
        led = CreateEntityByName("env_sprite");

        if (led > MaxClients)
        {
            DispatchKeyValue(led, "model", "sprites/glow01.vmt");
            DispatchKeyValue(led, "rendermode", "9");
            DispatchKeyValue(led, "rendercolor", "255 30 30");
            DispatchKeyValue(led, "renderamt", "255");
            DispatchKeyValue(led, "scale", "0.10");
        }
    }
    else
    {
        led = CreateEntityByName("light_dynamic");

        if (led > MaxClients)
        {
            DispatchKeyValue(led, "_light", "255 30 30 255");
            DispatchKeyValue(led, "brightness", "2");
            DispatchKeyValue(led, "distance", "55");
            DispatchKeyValue(led, "style", "0");
        }
    }

    if (led <= MaxClients)
    {
        return;
    }

    DispatchSpawn(led);
    ActivateEntity(led);
    TeleportEntity(led, pos, NULL_VECTOR, NULL_VECTOR);

    SetVariantString("!activator");
    AcceptEntityInput(led, "SetParent", c4, led);

    if (led < KMC4_MAX_TRACKED_ENTS)
    {
        KMC4_g_iLedEnt[c4] = EntIndexToEntRef(led);
        SDKHook(led, SDKHook_SetTransmit, KMC4_Hook_LedTransmit);
    }
}


public Action KMC4_Hook_LedTransmit(int entity, int client)
{
    int c4 = KMC4_FindC4ByLed(entity);

    if (c4 <= MaxClients)
    {
        return Plugin_Continue;
    }

    int visibility = KMC4_g_cvGlowVisibility.IntValue;

    if (visibility == 0)
    {
        return Plugin_Continue;
    }

    int owner = KMC4_g_iOwner[c4];

    if (visibility == 1)
    {
        if (client == owner)
        {
            return Plugin_Continue;
        }

        return Plugin_Handled;
    }

    if (visibility == 2)
    {
        if (
            client > 0
            && client <= MaxClients
            && IsClientInGame(client)
            && GetClientTeam(client) == KMC4_TEAM_SURVIVOR
        )
        {
            return Plugin_Continue;
        }

        return Plugin_Handled;
    }

    return Plugin_Continue;
}

int KMC4_FindC4ByLed(int led)
{
    int ref = EntIndexToEntRef(led);

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (KMC4_g_bC4[ent] && KMC4_g_iLedEnt[ent] == ref)
        {
            return ent;
        }
    }

    return -1;
}

int KMC4_GetLedEntity(int c4)
{
    if (c4 <= MaxClients || c4 >= KMC4_MAX_TRACKED_ENTS)
    {
        return -1;
    }

    if (KMC4_g_iLedEnt[c4] == INVALID_ENT_REFERENCE)
    {
        return -1;
    }

    return EntRefToEntIndex(KMC4_g_iLedEnt[c4]);
}

public Action KMC4_Hook_C4TakeDamage(
    int victim,
    int &attacker,
    int &inflictor,
    float &damage,
    int &damagetype
)
{
    if (!KMC4_IsTrackedC4(victim))
    {
        return Plugin_Continue;
    }

    if (!KMC4_g_cvBreakable.BoolValue)
    {
        return Plugin_Handled;
    }

    float actualDamage = damage;

    if (damagetype & DMG_BULLET)
    {
        actualDamage *= KMC4_g_cvBulletResistance.FloatValue;

        if (KMC4_g_bArmed[victim] && KMC4_g_cvShootDetonate.BoolValue)
        {
            KMC4_ExplodeC4(victim);
            return Plugin_Handled;
        }
    }

    if (
        KMC4_g_bArmed[victim]
        && (damagetype & DMG_BURN)
        && KMC4_g_cvFireSensitive.BoolValue
    )
    {
        KMC4_ExplodeC4(victim);
        return Plugin_Handled;
    }

    if (
        KMC4_g_bArmed[victim]
        && (damagetype & DMG_BLAST)
        && KMC4_g_cvBlastSensitive.BoolValue
    )
    {
        KMC4_ExplodeC4(victim);
        return Plugin_Handled;
    }

    KMC4_g_iC4Health[victim] -= RoundToNearest(actualDamage);

    if (KMC4_g_iC4Health[victim] <= 0)
    {
        if (KMC4_g_bArmed[victim])
        {
            KMC4_ExplodeC4(victim);
        }
        else
        {
            KMC4_RemoveC4(victim);
        }
    }

    return Plugin_Handled;
}

public Action KMC4_Timer_C4Think(Handle timer)
{
    if (!KMC4_RuntimeNeedsThink())
    {
        KMC4_g_hThink = null;
        return Plugin_Stop;
    }
    float now = GetGameTime();

    for (int client = 1; client <= MaxClients; client++)
    {
        if (KMC4_g_bPreview[client] && KMC4_IsValidHuman(client) && IsPlayerAlive(client))
        {
            KMC4_DrawPlacementPreview(client);
        }
    }

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent) || !KMC4_g_bArmed[ent])
        {
            continue;
        }

        KMC4_HandleC4Beep(ent, now);

        if (KMC4_g_iMode[ent] == KMC4_MODE_TIMER)
        {
            if (KMC4_g_fTimerEnd[ent] > 0.0 && now >= KMC4_g_fTimerEnd[ent])
            {
                KMC4_ExplodeC4(ent);
                continue;
            }
        }
        else if (KMC4_g_iMode[ent] == KMC4_MODE_PROXIMITY)
        {
            if (KMC4_HasEnemyNearC4(ent, KMC4_g_cvProximityRadius.FloatValue))
            {
                KMC4_ExplodeC4(ent);
                continue;
            }
        }
        else if (KMC4_g_iMode[ent] == KMC4_MODE_TRIPWIRE)
        {
            if (KMC4_TripwireTriggered(ent))
            {
                KMC4_ExplodeC4(ent);
                continue;
            }
        }
    }

    return Plugin_Continue;
}

void KMC4_HandleC4Beep(int ent, float now)
{
    if (!KMC4_g_cvBeep.BoolValue || KMC4_g_cvSilent.BoolValue)
    {
        return;
    }

    float interval = 1.0;

    if (
        KMC4_g_cvFastBeep.BoolValue
        && KMC4_g_iMode[ent] == KMC4_MODE_TIMER
        && KMC4_g_fTimerEnd[ent] > 0.0
    )
    {
        float remain = KMC4_g_fTimerEnd[ent] - now;

        if (remain <= 3.0)
        {
            interval = 0.25;
        }
        else if (remain <= 6.0)
        {
            interval = 0.50;
        }
    }

    if (now - KMC4_g_fLastBeep[ent] < interval)
    {
        return;
    }

    KMC4_g_fLastBeep[ent] = now;
    EmitSoundToAll(KMC4_g_sBeepSound, ent);
}

bool KMC4_HasEnemyNearC4(int ent, float radius)
{
    float origin[3];
    KMC4_GetEntityOrigin(ent, origin);

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client))
        {
            continue;
        }

        if (GetClientTeam(client) != KMC4_TEAM_INFECTED)
        {
            continue;
        }

        float pos[3];
        GetClientAbsOrigin(client, pos);

        if (GetVectorDistance(origin, pos) <= radius)
        {
            return true;
        }
    }

    int infected = -1;

    while ((infected = FindEntityByClassname(infected, "infected")) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(infected, pos);

        if (GetVectorDistance(origin, pos) <= radius)
        {
            return true;
        }
    }

    int witch = -1;

    while ((witch = FindEntityByClassname(witch, "witch")) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(witch, pos);

        if (GetVectorDistance(origin, pos) <= radius)
        {
            return true;
        }
    }

    return false;
}

bool KMC4_TripwireTriggered(int ent)
{
    float start[3];
    float end[3];
    float dir[3];

    KMC4_GetEntityOrigin(ent, start);

    dir[0] = KMC4_g_vSurfaceNormal[ent][0];
    dir[1] = KMC4_g_vSurfaceNormal[ent][1];
    dir[2] = KMC4_g_vSurfaceNormal[ent][2];

    if (GetVectorLength(dir) < 0.1)
    {
        dir[2] = 1.0;
    }

    NormalizeVector(dir, dir);

    float offset[3];
    offset[0] = dir[0];
    offset[1] = dir[1];
    offset[2] = dir[2];
    ScaleVector(offset, 5.0);
    AddVectors(start, offset, start);

    float lengthVec[3];
    lengthVec[0] = dir[0];
    lengthVec[1] = dir[1];
    lengthVec[2] = dir[2];
    ScaleVector(lengthVec, KMC4_g_cvTripLength.FloatValue);
    AddVectors(start, lengthVec, end);

    if (KMC4_g_iBeamSprite > 0 && KMC4_g_iHaloSprite > 0)
    {
        int color[4] = {255, 30, 30, 200};

        TE_SetupBeamPoints(
            start,
            end,
            KMC4_g_iBeamSprite,
            KMC4_g_iHaloSprite,
            0,
            5,
            0.12,
            1.2,
            1.2,
            1,
            0.0,
            color,
            0
        );
        TE_SendToAll();
    }

    float width = KMC4_g_cvTripWidth.FloatValue;
    float mins[3] = {-1.0, -1.0, -1.0};
    float maxs[3] = {1.0, 1.0, 1.0};

    mins[0] *= width;
    mins[1] *= width;
    mins[2] *= width;

    maxs[0] *= width;
    maxs[1] *= width;
    maxs[2] *= width;

    Handle trace = TR_TraceHullFilterEx(
        start,
        end,
        mins,
        maxs,
        MASK_SHOT,
        KMC4_TraceFilter_Tripwire,
        ent
    );

    bool triggered = false;

    if (TR_DidHit(trace))
    {
        int hit = TR_GetEntityIndex(trace);

        if (KMC4_IsEnemyEntity(hit))
        {
            triggered = true;
        }
    }

    delete trace;
    return triggered;
}

public bool KMC4_TraceFilter_Tripwire(int entity, int contentsMask, any data)
{
    int c4 = data;

    if (entity == c4)
    {
        return false;
    }

    int owner = KMC4_g_iOwner[c4];

    if (entity == owner)
    {
        return false;
    }

    if (entity > 0 && entity <= MaxClients)
    {
        if (!IsClientInGame(entity))
        {
            return false;
        }

        return GetClientTeam(entity) == KMC4_TEAM_INFECTED;
    }

    if (entity > MaxClients)
    {
        char classname[64];
        GetEntityClassname(entity, classname, sizeof(classname));

        if (StrEqual(classname, "infected") || StrEqual(classname, "witch"))
        {
            return true;
        }
    }

    return false;
}

bool KMC4_IsEnemyEntity(int entity)
{
    if (entity > 0 && entity <= MaxClients)
    {
        return (
            IsClientInGame(entity)
            && IsPlayerAlive(entity)
            && GetClientTeam(entity) == KMC4_TEAM_INFECTED
        );
    }

    if (entity > MaxClients && IsValidEntity(entity))
    {
        char classname[64];
        GetEntityClassname(entity, classname, sizeof(classname));

        return (
            StrEqual(classname, "infected")
            || StrEqual(classname, "witch")
        );
    }

    return false;
}

void KMC4_ExplodeC4(int ent)
{
    if (!KMC4_IsTrackedC4(ent))
    {
        return;
    }

    float origin[3];
    KMC4_GetEntityOrigin(ent, origin);

    int owner = KMC4_g_iOwner[ent];
    int payload = KMC4_g_iPayload[ent];

    float damage = KMC4_g_cvDamage.FloatValue;
    float radius = KMC4_g_cvRadius.FloatValue;
    float force = KMC4_g_cvForce.FloatValue;

    if (payload == KMC4_PAYLOAD_AP)
    {
        damage *= 1.50;
        radius *= 0.72;
    }
    else if (payload == KMC4_PAYLOAD_CONCUSSION)
    {
        damage *= 0.40;
        force *= 2.10;
    }
    else if (payload == KMC4_PAYLOAD_SHRAPNEL)
    {
        damage *= 1.15;
        radius *= 1.20;
    }
    else if (payload == KMC4_PAYLOAD_EMP || payload == KMC4_PAYLOAD_FLASH)
    {
        damage *= 0.30;
    }

    if (KMC4_IsVersusLikeMode())
    {
        damage *= KMC4_g_cvVersusDamageScale.FloatValue;
    }

    KMC4_DoExplosionVisuals(origin, radius);
    KMC4_DoBlastDamage(ent, owner, origin, damage, radius, force, payload);
    KMC4_DamageAttachedParent(ent, owner, damage);
    KMC4_TriggerNearbyWorldExplosives(owner, origin, radius);
    KMC4_PushPhysicsProps(origin, radius, force);

    if (payload == KMC4_PAYLOAD_INCENDIARY)
    {
        KMC4_IgniteEnemies(origin, radius, 4.0);
    }
    else if (payload == KMC4_PAYLOAD_NAPALM)
    {
        KMC4_IgniteEnemies(origin, radius * 1.15, 9.0);
    }
    else if (payload == KMC4_PAYLOAD_EMP)
    {
        KMC4_SlowEnemies(origin, radius, 0.45, 3.0);
    }
    else if (payload == KMC4_PAYLOAD_FLASH)
    {
        KMC4_SlowEnemies(origin, radius, 0.25, 1.5);
    }

    int explodedId = KMC4_g_iC4Id[ent];
    KMC4_LogC4(owner, "detonated", ent);

    if (KMC4_g_cvChain.BoolValue)
    {
        KMC4_TriggerC4Chain(ent, origin);
    }

    KMC4_RemoveC4(ent);

    if (owner > 0 && owner <= MaxClients && IsClientInGame(owner))
    {
        KMC4_C4Say(owner, "C4 #%d detonated.", explodedId);
    }
}

void KMC4_DoExplosionVisuals(const float origin[3], float radius)
{
    // IMPORTANT:
    // Do NOT use TE_SetupExplosion / TE_SetupSmoke with custom sprite models here.
    // On model-table-heavy L4D2 servers those sprite materials can render as
    // purple/black checkerboard boxes when the client cannot resolve them.
    //
    // env_explosion uses L4D2's own built-in explosion presentation and does
    // not require this plugin to allocate a new model/sprite precache slot.
    int explosion = CreateEntityByName("env_explosion");

    if (explosion > MaxClients)
    {
        char magnitude[16];
        IntToString(100, magnitude, sizeof(magnitude));

        DispatchKeyValue(explosion, "iMagnitude", magnitude);

        /*
         * Spawnflags:
         * 1  = No Damage        (plugin applies custom C4 damage itself)
         * 64 = No Sound         (plugin plays configured explosion sound)
         *
         * Optional flags:
         * 8  = No Smoke
         * 16 = No Decal
         * 32 = No Sparks
         */
        int flags = 1 | 64;

        if (!KMC4_g_cvSmoke.BoolValue)
        {
            flags |= 8;
        }

        if (!KMC4_g_cvScorch.BoolValue)
        {
            flags |= 16;
        }

        if (!KMC4_g_cvDebris.BoolValue)
        {
            flags |= 32;
        }

        char flagsText[16];
        IntToString(flags, flagsText, sizeof(flagsText));
        DispatchKeyValue(explosion, "spawnflags", flagsText);

        DispatchSpawn(explosion);
        ActivateEntity(explosion);
        TeleportEntity(explosion, origin, NULL_VECTOR, NULL_VECTOR);

        AcceptEntityInput(explosion, "Explode");

        // env_explosion is one-shot here; clean it up shortly after firing.
        CreateTimer(0.20, KMC4_Timer_KillEntRef, EntIndexToEntRef(explosion));
    }

    if (!KMC4_g_cvSilent.BoolValue)
    {
        EmitAmbientSound(KMC4_g_sExplosionSound, origin);
    }

    // Engine spark temp entity is model-free.
    if (KMC4_g_cvDebris.BoolValue)
    {
        float dir[3] = {0.0, 0.0, 1.0};
        TE_SetupSparks(origin, dir, 5, 3);
        TE_SendToAll();
    }

    if (KMC4_g_cvShake.BoolValue)
    {
        KMC4_CreateC4Shake(origin, 18.0, radius * 1.5);
    }

    /*
     * Do not send a custom World Decal unless it was already available.
     * env_explosion can already create the normal engine explosion mark
     * when scorch marks are enabled.
     */
    if (
        KMC4_g_cvScorch.BoolValue
        && KMC4_g_iScorchDecal > 0
        && IsDecalPrecached("decals/scorch1")
    )
    {
        TE_Start("World Decal");
        TE_WriteVector("m_vecOrigin", origin);
        TE_WriteNum("m_nIndex", KMC4_g_iScorchDecal);
        TE_SendToAll();
    }

    // light_dynamic needs no sprite/model material and is safe with a full
    // model precache table.
    if (KMC4_g_cvExplosionLight.BoolValue)
    {
        int light = CreateEntityByName("light_dynamic");

        if (light > MaxClients)
        {
            DispatchKeyValue(light, "_light", "255 120 40 255");
            DispatchKeyValue(light, "brightness", "7");
            DispatchKeyValue(light, "distance", "420");

            DispatchSpawn(light);
            ActivateEntity(light);

            TeleportEntity(light, origin, NULL_VECTOR, NULL_VECTOR);
            AcceptEntityInput(light, "TurnOn");

            CreateTimer(0.25, KMC4_Timer_KillEntRef, EntIndexToEntRef(light));
        }
    }
}

void KMC4_CreateC4Shake(const float origin[3], float intensity, float range)
{
    int shake = CreateEntityByName("env_shake");

    if (shake <= MaxClients)
    {
        return;
    }

    char temp[32];

    FloatToString(intensity, temp, sizeof(temp));
    DispatchKeyValue(shake, "amplitude", temp);

    DispatchKeyValue(shake, "frequency", "1.5");
    DispatchKeyValue(shake, "duration", "0.9");

    FloatToString(range, temp, sizeof(temp));
    DispatchKeyValue(shake, "radius", temp);

    DispatchKeyValue(shake, "spawnflags", "8");

    DispatchSpawn(shake);
    ActivateEntity(shake);

    TeleportEntity(shake, origin, NULL_VECTOR, NULL_VECTOR);

    AcceptEntityInput(shake, "Enable");
    AcceptEntityInput(shake, "StartShake");

    CreateTimer(0.20, KMC4_Timer_KillEntRef, EntIndexToEntRef(shake));
}

public Action KMC4_Timer_KillEntRef(Handle timer, any ref)
{
    int ent = EntRefToEntIndex(ref);

    if (ent > MaxClients && IsValidEntity(ent))
    {
        AcceptEntityInput(ent, "Kill");
    }

    return Plugin_Stop;
}

void KMC4_DoBlastDamage(
    int c4,
    int owner,
    const float origin[3],
    float baseDamage,
    float radius,
    float force,
    int payload
)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client) || !IsPlayerAlive(client))
        {
            continue;
        }

        int team = GetClientTeam(client);

        if (team == KMC4_TEAM_SURVIVOR)
        {
            if (!KMC4_g_cvFriendlyFire.BoolValue)
            {
                continue;
            }

            if (client == owner && KMC4_g_cvOwnerImmune.BoolValue)
            {
                continue;
            }
        }
        else if (team != KMC4_TEAM_INFECTED)
        {
            continue;
        }

        float pos[3];
        GetClientAbsOrigin(client, pos);

        float dist = GetVectorDistance(origin, pos);

        if (dist > radius)
        {
            continue;
        }

        float damage = KMC4_CalculateFalloff(baseDamage, dist, radius);

        if (team == KMC4_TEAM_INFECTED && KMC4_GetZombieClass(client) == 8)
        {
            damage *= KMC4_g_cvTankScale.FloatValue;
        }

        SDKHooks_TakeDamage(client, c4, owner > 0 ? owner : c4, damage, DMG_BLAST);
        KMC4_ApplyBlastVelocity(client, origin, pos, force, dist, radius);

        if (payload == KMC4_PAYLOAD_SHRAPNEL && team == KMC4_TEAM_INFECTED)
        {
            SDKHooks_TakeDamage(client, c4, owner > 0 ? owner : c4, damage * 0.25, DMG_BULLET);
        }
    }

    int infected = -1;

    while ((infected = FindEntityByClassname(infected, "infected")) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(infected, pos);

        float dist = GetVectorDistance(origin, pos);

        if (dist > radius)
        {
            continue;
        }

        float damage = KMC4_CalculateFalloff(baseDamage, dist, radius);
        SDKHooks_TakeDamage(infected, c4, owner > 0 ? owner : c4, damage, DMG_BLAST);
    }

    int witch = -1;

    while ((witch = FindEntityByClassname(witch, "witch")) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(witch, pos);

        float dist = GetVectorDistance(origin, pos);

        if (dist > radius)
        {
            continue;
        }

        float damage = KMC4_CalculateFalloff(baseDamage, dist, radius);
        damage *= KMC4_g_cvWitchScale.FloatValue;

        SDKHooks_TakeDamage(witch, c4, owner > 0 ? owner : c4, damage, DMG_BLAST);
    }
}

float KMC4_CalculateFalloff(float baseDamage, float distance, float radius)
{
    if (!KMC4_g_cvFalloff.BoolValue)
    {
        return baseDamage;
    }

    float factor = 1.0 - (distance / radius);

    if (factor < 0.10)
    {
        factor = 0.10;
    }

    return baseDamage * factor;
}

void KMC4_ApplyBlastVelocity(
    int client,
    const float origin[3],
    const float victimPos[3],
    float force,
    float distance,
    float radius
)
{
    if (force <= 0.0)
    {
        return;
    }

    float dir[3];
    SubtractVectors(victimPos, origin, dir);

    if (GetVectorLength(dir) < 0.1)
    {
        dir[2] = 1.0;
    }

    NormalizeVector(dir, dir);

    float scale = 1.0 - (distance / radius);

    if (scale < 0.20)
    {
        scale = 0.20;
    }

    ScaleVector(dir, force * scale);
    dir[2] += force * 0.35;

    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, dir);
}

void KMC4_DamageAttachedParent(int c4, int owner, float damage)
{
    int parent = EntRefToEntIndex(KMC4_g_iParentEnt[c4]);

    if (parent <= MaxClients || !IsValidEntity(parent))
    {
        return;
    }

    SDKHooks_TakeDamage(
        parent,
        c4,
        owner > 0 ? owner : c4,
        damage * 1.50,
        DMG_BLAST
    );
}

void KMC4_TriggerNearbyWorldExplosives(int owner, const float origin[3], float radius)
{
    if (KMC4_g_cvGascanChain.BoolValue)
    {
        KMC4_DamageNearbyClass(owner, origin, radius, "weapon_gascan", 500.0);
    }

    if (KMC4_g_cvCarAlarm.BoolValue)
    {
        int car = -1;

        while ((car = FindEntityByClassname(car, "prop_car_alarm")) != -1)
        {
            float pos[3];
            KMC4_GetEntityOrigin(car, pos);

            if (GetVectorDistance(origin, pos) <= radius * 1.25)
            {
                AcceptEntityInput(car, "Use", owner, owner);
            }
        }
    }

    if (KMC4_g_cvPropaneChain.BoolValue || KMC4_g_cvGascanChain.BoolValue)
    {
        KMC4_TriggerExplosivePropsByModel(owner, origin, radius);
    }
}

void KMC4_DamageNearbyClass(
    int owner,
    const float origin[3],
    float radius,
    const char[] classname,
    float damage
)
{
    int ent = -1;

    while ((ent = FindEntityByClassname(ent, classname)) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(ent, pos);

        if (GetVectorDistance(origin, pos) <= radius)
        {
            SDKHooks_TakeDamage(ent, 0, owner, damage, DMG_BLAST);
        }
    }
}

void KMC4_TriggerExplosivePropsByModel(int owner, const float origin[3], float radius)
{
    char classes[2][32] =
    {
        "prop_physics",
        "prop_physics_override"
    };

    for (int c = 0; c < 2; c++)
    {
        int ent = -1;

        while ((ent = FindEntityByClassname(ent, classes[c])) != -1)
        {
            float pos[3];
            KMC4_GetEntityOrigin(ent, pos);

            if (GetVectorDistance(origin, pos) > radius)
            {
                continue;
            }

            char model[PLATFORM_MAX_PATH];
            model[0] = '\0';

            if (HasEntProp(ent, Prop_Data, "m_ModelName"))
            {
                GetEntPropString(ent, Prop_Data, "m_ModelName", model, sizeof(model));
            }

            bool trigger = false;

            if (
                KMC4_g_cvGascanChain.BoolValue
                && (StrContains(model, "gascan", false) != -1)
            )
            {
                trigger = true;
            }

            if (
                KMC4_g_cvPropaneChain.BoolValue
                && (
                    StrContains(model, "propane", false) != -1
                    || StrContains(model, "oxygen", false) != -1
                )
            )
            {
                trigger = true;
            }

            if (trigger)
            {
                SDKHooks_TakeDamage(ent, 0, owner, 800.0, DMG_BLAST);
            }
        }
    }
}

void KMC4_PushPhysicsProps(const float origin[3], float radius, float force)
{
    if (!KMC4_g_cvPhysicsBlast.BoolValue)
    {
        return;
    }

    char classes[2][32] =
    {
        "prop_physics",
        "prop_physics_override"
    };

    for (int c = 0; c < 2; c++)
    {
        int ent = -1;

        while ((ent = FindEntityByClassname(ent, classes[c])) != -1)
        {
            float pos[3];
            KMC4_GetEntityOrigin(ent, pos);

            float dist = GetVectorDistance(origin, pos);

            if (dist > radius)
            {
                continue;
            }

            float dir[3];
            SubtractVectors(pos, origin, dir);

            if (GetVectorLength(dir) < 0.1)
            {
                dir[2] = 1.0;
            }

            NormalizeVector(dir, dir);

            float factor = 1.0 - (dist / radius);

            if (factor < 0.20)
            {
                factor = 0.20;
            }

            ScaleVector(dir, force * factor);
            dir[2] += 120.0;

            TeleportEntity(ent, NULL_VECTOR, NULL_VECTOR, dir);
        }
    }
}

void KMC4_IgniteEnemies(const float origin[3], float radius, float duration)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (
            IsClientInGame(client)
            && IsPlayerAlive(client)
            && GetClientTeam(client) == KMC4_TEAM_INFECTED
        )
        {
            float pos[3];
            GetClientAbsOrigin(client, pos);

            if (GetVectorDistance(origin, pos) <= radius)
            {
                IgniteEntity(client, duration);
            }
        }
    }

    int infected = -1;

    while ((infected = FindEntityByClassname(infected, "infected")) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(infected, pos);

        if (GetVectorDistance(origin, pos) <= radius)
        {
            IgniteEntity(infected, duration);
        }
    }

    int witch = -1;

    while ((witch = FindEntityByClassname(witch, "witch")) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(witch, pos);

        if (GetVectorDistance(origin, pos) <= radius)
        {
            IgniteEntity(witch, duration);
        }
    }
}

void KMC4_SlowEnemies(const float origin[3], float radius, float speed, float duration)
{
    for (int client = 1; client <= MaxClients; client++)
    {
        if (
            !IsClientInGame(client)
            || !IsPlayerAlive(client)
            || GetClientTeam(client) != KMC4_TEAM_INFECTED
        )
        {
            continue;
        }

        float pos[3];
        GetClientAbsOrigin(client, pos);

        if (GetVectorDistance(origin, pos) > radius)
        {
            continue;
        }

        if (HasEntProp(client, Prop_Data, "m_flLaggedMovementValue"))
        {
            SetEntPropFloat(client, Prop_Data, "m_flLaggedMovementValue", speed);

            DataPack pack = new DataPack();
            pack.WriteCell(GetClientUserId(client));
            pack.WriteFloat(1.0);

            CreateDataTimer(duration, KMC4_Timer_RestoreMoveSpeed, pack);
        }
    }
}

public Action KMC4_Timer_RestoreMoveSpeed(Handle timer, DataPack pack)
{
    pack.Reset();

    int userId = pack.ReadCell();
    float speed = pack.ReadFloat();

    int client = GetClientOfUserId(userId);

    if (
        client > 0
        && IsClientInGame(client)
        && HasEntProp(client, Prop_Data, "m_flLaggedMovementValue")
    )
    {
        SetEntPropFloat(client, Prop_Data, "m_flLaggedMovementValue", speed);
    }

    return Plugin_Stop;
}

void KMC4_TriggerC4Chain(int source, const float origin[3])
{
    float radius = KMC4_g_cvChainRadius.FloatValue;
    float delay = KMC4_g_cvChainDelay.FloatValue;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent) || ent == source || !KMC4_g_bArmed[ent])
        {
            continue;
        }

        float pos[3];
        KMC4_GetEntityOrigin(ent, pos);

        if (GetVectorDistance(origin, pos) > radius)
        {
            continue;
        }

        CreateTimer(delay, KMC4_Timer_ChainExplode, EntIndexToEntRef(ent));
        delay += KMC4_g_cvChainDelay.FloatValue;
    }
}

public Action KMC4_Timer_ChainExplode(Handle timer, any ref)
{
    int ent = EntRefToEntIndex(ref);

    if (KMC4_IsTrackedC4(ent))
    {
        KMC4_ExplodeC4(ent);
    }

    return Plugin_Stop;
}

void KMC4_HandleDetonateRequest(int client, const char[] option)
{
    if (StrEqual(option, "all", false))
    {
        KMC4_DetonateAllOwned(client);
        return;
    }

    if (StrEqual(option, "last", false))
    {
        int ent = KMC4_FindC4ById(KMC4_g_iLastC4Id[client]);

        if (KMC4_CanClientControlC4(client, ent, true))
        {
            KMC4_ExplodeC4(ent);
        }
        else
        {
            KMC4_C4Say(client, "Last C4 not available.");
        }

        return;
    }

    if (StrEqual(option, "nearest", false))
    {
        int ent = KMC4_FindNearestC4(client, 2000.0);

        if (KMC4_CanClientControlC4(client, ent, true))
        {
            KMC4_ExplodeC4(ent);
        }
        else
        {
            KMC4_C4Say(client, "No controllable C4 nearby.");
        }

        return;
    }

    if (StrEqual(option, "area", false))
    {
        KMC4_DetonateArea(client, 600.0);
        return;
    }

    int id = StringToInt(option);

    if (id > 0)
    {
        int ent = KMC4_FindC4ById(id);

        if (KMC4_CanClientControlC4(client, ent, true))
        {
            KMC4_ExplodeC4(ent);
        }
        else
        {
            KMC4_C4Say(client, "Cannot detonate C4 #%d.", id);
        }

        return;
    }

    KMC4_C4Say(client, "Use: c4det last|nearest|all|area|ID");
}

void KMC4_DetonateAllOwned(int client)
{
    int refs[KMC4_MAX_TRACKED_ENTS];
    int count = 0;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent))
        {
            continue;
        }

        if (KMC4_CanClientControlC4(client, ent, true))
        {
            refs[count++] = EntIndexToEntRef(ent);
        }
    }

    for (int i = 0; i < count; i++)
    {
        int ent = EntRefToEntIndex(refs[i]);

        if (KMC4_IsTrackedC4(ent))
        {
            KMC4_ExplodeC4(ent);
        }
    }
}

void KMC4_DetonateArea(int client, float radius)
{
    float clientPos[3];
    GetClientAbsOrigin(client, clientPos);

    int refs[KMC4_MAX_TRACKED_ENTS];
    int count = 0;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent) || !KMC4_CanClientControlC4(client, ent, true))
        {
            continue;
        }

        float pos[3];
        KMC4_GetEntityOrigin(ent, pos);

        if (GetVectorDistance(clientPos, pos) <= radius)
        {
            refs[count++] = EntIndexToEntRef(ent);
        }
    }

    for (int i = 0; i < count; i++)
    {
        int ent = EntRefToEntIndex(refs[i]);

        if (KMC4_IsTrackedC4(ent))
        {
            KMC4_ExplodeC4(ent);
        }
    }
}

bool KMC4_CanClientControlC4(int client, int ent, bool requireArmed)
{
    if (!KMC4_IsTrackedC4(ent))
    {
        return false;
    }

    if (requireArmed && !KMC4_g_bArmed[ent])
    {
        return false;
    }

    if (KMC4_IsC4Admin(client))
    {
        return true;
    }

    if (KMC4_g_iOwner[ent] == client)
    {
        return true;
    }

    if (KMC4_g_cvTeamControl.BoolValue)
    {
        int owner = KMC4_g_iOwner[ent];

        if (
            owner > 0
            && owner <= MaxClients
            && IsClientInGame(owner)
            && GetClientTeam(owner) == GetClientTeam(client)
        )
        {
            return true;
        }
    }

    return false;
}

void KMC4_ArmNearestOrAimed(int client)
{
    int ent = KMC4_FindAimedOrNearestC4(client, 180.0);

    if (!KMC4_CanClientControlC4(client, ent, false))
    {
        KMC4_C4Say(client, "No controllable C4.");
        return;
    }

    if (KMC4_g_bArmed[ent])
    {
        KMC4_C4Say(client, "C4 #%d is already armed.", KMC4_g_iC4Id[ent]);
        return;
    }

    KMC4_ArmC4(ent);
    KMC4_C4Say(client, "C4 #%d armed.", KMC4_g_iC4Id[ent]);
    KMC4_LogC4(client, "armed", ent);
}

void KMC4_DisarmNearestOrAimed(int client)
{
    int ent = KMC4_FindAimedOrNearestC4(client, 180.0);

    if (!KMC4_IsTrackedC4(ent))
    {
        KMC4_C4Say(client, "No C4 found.");
        return;
    }

    if (!KMC4_CanClientDisarm(client, ent))
    {
        KMC4_C4Say(client, "You cannot disarm this C4.");
        return;
    }

    KMC4_DisarmC4(ent);
    KMC4_C4Say(client, "C4 #%d disarmed.", KMC4_g_iC4Id[ent]);
    KMC4_LogC4(client, "disarmed", ent);
}

void KMC4_PickupNearestOrAimed(int client)
{
    int ent = KMC4_FindAimedOrNearestC4(client, 180.0);

    if (!KMC4_IsTrackedC4(ent))
    {
        KMC4_C4Say(client, "No C4 found.");
        return;
    }

    if (!KMC4_CanClientDisarm(client, ent))
    {
        KMC4_C4Say(client, "You cannot pick up this C4.");
        return;
    }

    if (KMC4_g_bArmed[ent])
    {
        KMC4_C4Say(client, "Disarm it before pickup.");
        return;
    }

    int id = KMC4_g_iC4Id[ent];

    if (KMC4_g_iCharges[client] < KMC4_g_cvMaxCharges.IntValue)
    {
        KMC4_g_iCharges[client]++;
    }

    KMC4_RemoveC4(ent);
    KMC4_C4Say(client, "C4 #%d picked up.", id);
}

bool KMC4_CanClientDisarm(int client, int ent)
{
    if (!KMC4_IsTrackedC4(ent))
    {
        return false;
    }

    if (KMC4_IsC4Admin(client))
    {
        return true;
    }

    if (KMC4_g_iOwner[ent] == client)
    {
        return true;
    }

    int team = GetClientTeam(client);

    if (team == KMC4_TEAM_SURVIVOR && KMC4_g_cvTeamDisarm.BoolValue)
    {
        return true;
    }

    if (team == KMC4_TEAM_INFECTED && KMC4_g_cvEnemyDisarm.BoolValue)
    {
        return true;
    }

    return false;
}

public Action KMC4_OnPlayerRunCmd(
    int client,
    int &buttons,
    int &impulse,
    float vel[3],
    float angles[3],
    int &weapon,
    int &subtype,
    int &cmdnum,
    int &tickcount,
    int &seed,
    int mouse[2]
)
{
    if (
        !KMC4_g_cvEnable.BoolValue
        || !IsClientInGame(client)
        || !IsPlayerAlive(client)
    )
    {
        return Plugin_Continue;
    }

    if (!(buttons & IN_USE))
    {
        KMC4_g_iUseTarget[client] = -1;
        KMC4_g_fUseStart[client] = 0.0;
        return Plugin_Continue;
    }

    int target = GetClientAimTarget(client, false);

    if (!KMC4_IsTrackedC4(target) || !KMC4_CanClientDisarm(client, target))
    {
        KMC4_g_iUseTarget[client] = -1;
        KMC4_g_fUseStart[client] = 0.0;
        return Plugin_Continue;
    }

    float clientPos[3];
    float c4Pos[3];

    GetClientAbsOrigin(client, clientPos);
    KMC4_GetEntityOrigin(target, c4Pos);

    if (GetVectorDistance(clientPos, c4Pos) > 110.0)
    {
        return Plugin_Continue;
    }

    if (KMC4_g_iUseTarget[client] != target)
    {
        KMC4_g_iUseTarget[client] = target;
        KMC4_g_fUseStart[client] = GetGameTime();
        return Plugin_Continue;
    }

    float elapsed = GetGameTime() - KMC4_g_fUseStart[client];
    float needed = KMC4_g_cvDisarmTime.FloatValue;

    PrintCenterText(
        client,
        "Disarming C4 #%d: %.1f / %.1f",
        KMC4_g_iC4Id[target],
        elapsed,
        needed
    );

    if (elapsed >= needed)
    {
        KMC4_DisarmC4(target);
        KMC4_C4Say(client, "C4 #%d disarmed.", KMC4_g_iC4Id[target]);
        KMC4_LogC4(client, "USE-disarmed", target);

        KMC4_g_iUseTarget[client] = -1;
        KMC4_g_fUseStart[client] = 0.0;
    }

    return Plugin_Continue;
}

void KMC4_DrawPlacementPreview(int client)
{
    float pos[3];
    float normal[3];
    int hitEnt = -1;

    bool valid = KMC4_TraceAimSurface(client, pos, normal, hitEnt);

    if (valid)
    {
        valid = KMC4_IsSurfaceAllowed(normal) && KMC4_IsPlacementAreaAllowedSilent(pos);
    }

    int color[4];

    if (valid)
    {
        color[0] = 30;
        color[1] = 255;
        color[2] = 30;
        color[3] = 180;
    }
    else
    {
        color[0] = 255;
        color[1] = 30;
        color[2] = 30;
        color[3] = 180;
    }

    if (KMC4_g_iBeamSprite > 0 && KMC4_g_iHaloSprite > 0)
    {
        TE_SetupBeamRingPoint(
            pos,
            5.0,
            24.0,
            KMC4_g_iBeamSprite,
            KMC4_g_iHaloSprite,
            0,
            5,
            0.12,
            2.0,
            0.0,
            color,
            0,
            0
        );
        TE_SendToClient(client);
    }
    else
    {
        if (valid)
        {
            PrintCenterText(client, "C4 placement: VALID");
        }
        else
        {
            PrintCenterText(client, "C4 placement: INVALID");
        }
    }
}

bool KMC4_IsPlacementAreaAllowedSilent(const float pos[3])
{
    if (KMC4_IsInsideNoBuildZone(pos))
    {
        return false;
    }

    float radius = KMC4_g_cvRestrictRadius.FloatValue;

    if (
        KMC4_g_cvSaferoomRestrict.BoolValue
        && KMC4_IsNearClassname(pos, "prop_door_rotating_checkpoint", radius)
    )
    {
        return false;
    }

    if (
        KMC4_g_cvSpawnRestrict.BoolValue
        && (
            KMC4_IsNearClassname(pos, "info_survivor_position", radius)
            || KMC4_IsNearClassname(pos, "info_zombie_spawn", radius)
        )
    )
    {
        return false;
    }

    if (KMC4_g_cvFinaleRestrict.BoolValue && KMC4_g_bFinaleStarted)
    {
        return false;
    }

    return true;
}

public Action KMC4_Timer_HudAndRecharge(Handle timer)
{
    if (!KMC4_RuntimeNeedsHud())
    {
        KMC4_g_hHud = null;
        return Plugin_Stop;
    }
    float now = GetGameTime();

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!IsClientInGame(client))
        {
            continue;
        }

        if (
            KMC4_g_cvRecharge.BoolValue
            && KMC4_g_iCharges[client] < KMC4_g_cvMaxCharges.IntValue
            && now >= KMC4_g_fNextRecharge[client]
        )
        {
            KMC4_g_iCharges[client]++;
            KMC4_g_fNextRecharge[client] = now + KMC4_g_cvRechargeTime.FloatValue;

            if (!IsFakeClient(client))
            {
                KMC4_C4Say(
                    client,
                    "C4 recharged: %d/%d.",
                    KMC4_g_iCharges[client],
                    KMC4_g_cvMaxCharges.IntValue
                );
            }
        }

        if (
            !KMC4_g_cvHud.BoolValue
            || IsFakeClient(client)
            || GetClientTeam(client) != KMC4_TEAM_SURVIVOR
        )
        {
            continue;
        }

        // Never draw C4 HintText during intro/start-area cinematic.
        if (!KMC4_g_bHintRoundReady || now < KMC4_g_fHintReadyAt[client])
        {
            continue;
        }

        int active = KMC4_CountOwnerC4(client);
        int armed = KMC4_CountOwnerArmedC4(client);

        char hud[256];

        Format(
            hud,
            sizeof(hud),
            "C4: %d/%d | Active: %d | Armed: %d",
            KMC4_g_iCharges[client],
            KMC4_g_cvMaxCharges.IntValue,
            active,
            armed
        );

        int nearest = KMC4_FindNearestOwnedTimerC4(client, 5000.0);

        if (
            KMC4_g_cvCountdown.BoolValue
            && KMC4_IsTrackedC4(nearest)
            && KMC4_g_bArmed[nearest]
            && KMC4_g_iMode[nearest] == KMC4_MODE_TIMER
            && KMC4_g_fTimerEnd[nearest] > 0.0
        )
        {
            float remain = KMC4_g_fTimerEnd[nearest] - now;

            if (remain < 0.0)
            {
                remain = 0.0;
            }

            float clientPos[3];
            float c4Pos[3];

            GetClientAbsOrigin(client, clientPos);
            KMC4_GetEntityOrigin(nearest, c4Pos);

            int distance = RoundToNearest(
                GetVectorDistance(clientPos, c4Pos)
            );

            char extra[96];
            Format(
                extra,
                sizeof(extra),
                "\nTimer #%d: %.1fs | %du",
                KMC4_g_iC4Id[nearest],
                remain,
                distance
            );

            StrCat(hud, sizeof(hud), extra);
        }

        PrintHintText(client, "%s", hud);
    }

    return Plugin_Continue;
}

int KMC4_FindNearestOwnedTimerC4(int client, float maxDistance)
{
    if (
        client <= 0
        || client > MaxClients
        || !IsClientInGame(client)
    )
    {
        return -1;
    }

    float clientPos[3];
    GetClientAbsOrigin(client, clientPos);

    int best = -1;
    float bestDist = maxDistance;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent))
        {
            continue;
        }

        if (KMC4_g_iOwner[ent] != client)
        {
            continue;
        }

        if (!KMC4_g_bArmed[ent] || KMC4_g_iMode[ent] != KMC4_MODE_TIMER)
        {
            continue;
        }

        float c4Pos[3];
        KMC4_GetEntityOrigin(ent, c4Pos);

        float dist = GetVectorDistance(clientPos, c4Pos);

        if (dist < bestDist)
        {
            bestDist = dist;
            best = ent;
        }
    }

    return best;
}

public Action KMC4_Timer_BotThink(Handle timer)
{
    if (!KMC4_RuntimeNeedsBot())
    {
        KMC4_g_hBot = null;
        return Plugin_Stop;
    }
    if (KMC4_g_cvBotAvoid.BoolValue)
    {
        KMC4_HandleBotAvoidance();
    }

    if (KMC4_g_cvBotAutoPlace.BoolValue)
    {
        KMC4_HandleBotAutoPlace();
    }

    return Plugin_Continue;
}

void KMC4_HandleBotAvoidance()
{
    for (int bot = 1; bot <= MaxClients; bot++)
    {
        if (
            !IsClientInGame(bot)
            || !IsFakeClient(bot)
            || !IsPlayerAlive(bot)
            || GetClientTeam(bot) != KMC4_TEAM_SURVIVOR
        )
        {
            continue;
        }

        int nearest = KMC4_FindNearestArmedC4ToPosition(bot, 260.0);

        if (!KMC4_IsTrackedC4(nearest))
        {
            continue;
        }

        float botPos[3];
        float c4Pos[3];
        float away[3];

        GetClientAbsOrigin(bot, botPos);
        KMC4_GetEntityOrigin(nearest, c4Pos);

        SubtractVectors(botPos, c4Pos, away);

        if (GetVectorLength(away) < 0.1)
        {
            away[0] = 1.0;
        }

        NormalizeVector(away, away);
        ScaleVector(away, 260.0);
        away[2] = 120.0;

        TeleportEntity(bot, NULL_VECTOR, NULL_VECTOR, away);
    }
}

void KMC4_HandleBotAutoPlace()
{
    for (int bot = 1; bot <= MaxClients; bot++)
    {
        if (
            !IsClientInGame(bot)
            || !IsFakeClient(bot)
            || !IsPlayerAlive(bot)
            || GetClientTeam(bot) != KMC4_TEAM_SURVIVOR
            || KMC4_g_iCharges[bot] <= 0
            || GetGameTime() < KMC4_g_fNextPlace[bot]
        )
        {
            continue;
        }

        if (!KMC4_EnemyNearClient(bot, 420.0))
        {
            continue;
        }

        float pos[3];
        GetClientAbsOrigin(bot, pos);
        pos[2] += 4.0;

        float normal[3] = {0.0, 0.0, 1.0};

        int ent = KMC4_SpawnC4(
            bot,
            pos,
            normal,
            -1,
            KMC4_MODE_TIMER,
            KMC4_PAYLOAD_STANDARD,
            true
        );

        if (ent > MaxClients)
        {
            KMC4_g_fTimerEnd[ent] = GetGameTime() + 3.0;
            KMC4_g_iCharges[bot]--;
            KMC4_g_fNextPlace[bot] = GetGameTime() + 20.0;
        }
    }
}

bool KMC4_EnemyNearClient(int client, float radius)
{
    float pos[3];
    GetClientAbsOrigin(client, pos);

    for (int target = 1; target <= MaxClients; target++)
    {
        if (
            IsClientInGame(target)
            && IsPlayerAlive(target)
            && GetClientTeam(target) == KMC4_TEAM_INFECTED
        )
        {
            float enemyPos[3];
            GetClientAbsOrigin(target, enemyPos);

            if (GetVectorDistance(pos, enemyPos) <= radius)
            {
                return true;
            }
        }
    }

    return false;
}

int KMC4_FindNearestArmedC4ToPosition(int client, float maxDistance)
{
    float clientPos[3];
    GetClientAbsOrigin(client, clientPos);

    int best = -1;
    float bestDist = maxDistance;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent) || !KMC4_g_bArmed[ent])
        {
            continue;
        }

        float pos[3];
        KMC4_GetEntityOrigin(ent, pos);

        float dist = GetVectorDistance(clientPos, pos);

        if (dist < bestDist)
        {
            bestDist = dist;
            best = ent;
        }
    }

    return best;
}

int KMC4_FindAimedOrNearestC4(int client, float maxDistance)
{
    int aimed = GetClientAimTarget(client, false);

    if (KMC4_IsTrackedC4(aimed))
    {
        return aimed;
    }

    return KMC4_FindNearestC4(client, maxDistance);
}

int KMC4_FindNearestC4(int client, float maxDistance)
{
    float clientPos[3];
    GetClientAbsOrigin(client, clientPos);

    int best = -1;
    float bestDist = maxDistance;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (!KMC4_IsTrackedC4(ent))
        {
            continue;
        }

        float pos[3];
        KMC4_GetEntityOrigin(ent, pos);

        float dist = GetVectorDistance(clientPos, pos);

        if (dist < bestDist)
        {
            bestDist = dist;
            best = ent;
        }
    }

    return best;
}

int KMC4_FindC4ById(int id)
{
    if (id <= 0)
    {
        return -1;
    }

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (KMC4_IsTrackedC4(ent) && KMC4_g_iC4Id[ent] == id)
        {
            return ent;
        }
    }

    return -1;
}

int KMC4_CountAllC4()
{
    int count = 0;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (KMC4_IsTrackedC4(ent))
        {
            count++;
        }
    }

    return count;
}

int KMC4_CountOwnerC4(int client)
{
    int count = 0;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (KMC4_IsTrackedC4(ent) && KMC4_g_iOwner[ent] == client)
        {
            count++;
        }
    }

    return count;
}

int KMC4_CountOwnerArmedC4(int client)
{
    int count = 0;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (
            KMC4_IsTrackedC4(ent)
            && KMC4_g_iOwner[ent] == client
            && KMC4_g_bArmed[ent]
        )
        {
            count++;
        }
    }

    return count;
}

bool KMC4_IsTrackedC4(int ent)
{
    return (
        ent > MaxClients
        && ent < KMC4_MAX_TRACKED_ENTS
        && KMC4_g_bC4[ent]
        && IsValidEntity(ent)
    );
}

void KMC4_CleanupAllC4(bool detonate)
{
    int refs[KMC4_MAX_TRACKED_ENTS];
    int count = 0;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (KMC4_IsTrackedC4(ent))
        {
            refs[count++] = EntIndexToEntRef(ent);
        }
    }

    for (int i = 0; i < count; i++)
    {
        int ent = EntRefToEntIndex(refs[i]);

        if (!KMC4_IsTrackedC4(ent))
        {
            continue;
        }

        if (detonate)
        {
            KMC4_ExplodeC4(ent);
        }
        else
        {
            KMC4_RemoveC4(ent);
        }
    }
}

void KMC4_CycleClientMode(int client)
{
    KMC4_g_iClientMode[client]++;

    if (KMC4_g_iClientMode[client] > KMC4_MODE_TRIPWIRE)
    {
        KMC4_g_iClientMode[client] = KMC4_MODE_REMOTE;
    }

    char name[32];
    KMC4_GetModeName(KMC4_g_iClientMode[client], name, sizeof(name));

    KMC4_C4Say(client, "Mode: %s", name);
}

void KMC4_SetClientModeByName(int client, const char[] value)
{
    if (StrEqual(value, "remote", false))
    {
        KMC4_g_iClientMode[client] = KMC4_MODE_REMOTE;
    }
    else if (StrEqual(value, "timer", false))
    {
        KMC4_g_iClientMode[client] = KMC4_MODE_TIMER;
    }
    else if (StrEqual(value, "proximity", false) || StrEqual(value, "prox", false))
    {
        KMC4_g_iClientMode[client] = KMC4_MODE_PROXIMITY;
    }
    else if (StrEqual(value, "tripwire", false) || StrEqual(value, "trip", false))
    {
        KMC4_g_iClientMode[client] = KMC4_MODE_TRIPWIRE;
    }
    else
    {
        KMC4_C4Say(client, "Modes: remote, timer, proximity, tripwire");
        return;
    }

    char name[32];
    KMC4_GetModeName(KMC4_g_iClientMode[client], name, sizeof(name));
    KMC4_C4Say(client, "Mode: %s", name);
}

void KMC4_CycleClientPayload(int client)
{
    KMC4_g_iClientPayload[client]++;

    if (KMC4_g_iClientPayload[client] > KMC4_PAYLOAD_FLASH)
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_STANDARD;
    }

    char name[32];
    KMC4_GetPayloadName(KMC4_g_iClientPayload[client], name, sizeof(name));
    KMC4_C4Say(client, "Payload: %s", name);
}

void KMC4_SetClientPayloadByName(int client, const char[] value)
{
    if (StrEqual(value, "standard", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_STANDARD;
    }
    else if (StrEqual(value, "ap", false) || StrEqual(value, "armor", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_AP;
    }
    else if (StrEqual(value, "concussion", false) || StrEqual(value, "conc", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_CONCUSSION;
    }
    else if (StrEqual(value, "incendiary", false) || StrEqual(value, "fire", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_INCENDIARY;
    }
    else if (StrEqual(value, "napalm", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_NAPALM;
    }
    else if (StrEqual(value, "shrapnel", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_SHRAPNEL;
    }
    else if (StrEqual(value, "emp", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_EMP;
    }
    else if (StrEqual(value, "flash", false))
    {
        KMC4_g_iClientPayload[client] = KMC4_PAYLOAD_FLASH;
    }
    else
    {
        KMC4_C4Say(client, "Payloads: standard, ap, concussion, incendiary, napalm, shrapnel, emp, flash");
        return;
    }

    char name[32];
    KMC4_GetPayloadName(KMC4_g_iClientPayload[client], name, sizeof(name));
    KMC4_C4Say(client, "Payload: %s", name);
}

void KMC4_GetModeName(int mode, char[] buffer, int maxlen)
{
    switch (mode)
    {
        case KMC4_MODE_REMOTE:
        {
            strcopy(buffer, maxlen, "Remote");
        }
        case KMC4_MODE_TIMER:
        {
            strcopy(buffer, maxlen, "Timer");
        }
        case KMC4_MODE_PROXIMITY:
        {
            strcopy(buffer, maxlen, "Proximity");
        }
        case KMC4_MODE_TRIPWIRE:
        {
            strcopy(buffer, maxlen, "Tripwire");
        }
        default:
        {
            strcopy(buffer, maxlen, "Unknown");
        }
    }
}

void KMC4_GetPayloadName(int payload, char[] buffer, int maxlen)
{
    switch (payload)
    {
        case KMC4_PAYLOAD_STANDARD:
        {
            strcopy(buffer, maxlen, "Standard");
        }
        case KMC4_PAYLOAD_AP:
        {
            strcopy(buffer, maxlen, "Armor-Piercing");
        }
        case KMC4_PAYLOAD_CONCUSSION:
        {
            strcopy(buffer, maxlen, "Concussion");
        }
        case KMC4_PAYLOAD_INCENDIARY:
        {
            strcopy(buffer, maxlen, "Incendiary");
        }
        case KMC4_PAYLOAD_NAPALM:
        {
            strcopy(buffer, maxlen, "Napalm");
        }
        case KMC4_PAYLOAD_SHRAPNEL:
        {
            strcopy(buffer, maxlen, "Shrapnel");
        }
        case KMC4_PAYLOAD_EMP:
        {
            strcopy(buffer, maxlen, "EMP");
        }
        case KMC4_PAYLOAD_FLASH:
        {
            strcopy(buffer, maxlen, "Flash");
        }
        default:
        {
            strcopy(buffer, maxlen, "Unknown");
        }
    }
}

void KMC4_ApplyPreset(const char[] preset)
{
    if (StrEqual(preset, "normal", false))
    {
        KMC4_g_cvDamage.SetFloat(900.0);
        KMC4_g_cvRadius.SetFloat(350.0);
        KMC4_g_cvForce.SetFloat(650.0);
        KMC4_g_cvFriendlyFire.SetBool(false);
        KMC4_g_cvChain.SetBool(true);
    }
    else if (StrEqual(preset, "heavy", false))
    {
        KMC4_g_cvDamage.SetFloat(1600.0);
        KMC4_g_cvRadius.SetFloat(500.0);
        KMC4_g_cvForce.SetFloat(1100.0);
        KMC4_g_cvFriendlyFire.SetBool(false);
        KMC4_g_cvChain.SetBool(true);
    }
    else if (StrEqual(preset, "safe", false))
    {
        KMC4_g_cvDamage.SetFloat(700.0);
        KMC4_g_cvRadius.SetFloat(280.0);
        KMC4_g_cvForce.SetFloat(400.0);
        KMC4_g_cvFriendlyFire.SetBool(false);
        KMC4_g_cvOwnerImmune.SetBool(true);
        KMC4_g_cvChain.SetBool(false);
    }
    else if (StrEqual(preset, "chaos", false))
    {
        KMC4_g_cvDamage.SetFloat(2200.0);
        KMC4_g_cvRadius.SetFloat(650.0);
        KMC4_g_cvForce.SetFloat(1700.0);
        KMC4_g_cvFriendlyFire.SetBool(true);
        KMC4_g_cvOwnerImmune.SetBool(false);
        KMC4_g_cvChain.SetBool(true);
        KMC4_g_cvChainRadius.SetFloat(550.0);
    }
}

void KMC4_AddNoBuildZoneFromAim(int client, float radius)
{
    if (!KMC4_IsValidHuman(client))
    {
        return;
    }

    if (KMC4_g_iZoneCount >= KMC4_MAX_ZONES)
    {
        KMC4_C4Say(client, "No-build zone limit reached.");
        return;
    }

    float pos[3];
    float normal[3];
    int hit = -1;

    if (!KMC4_TraceAimSurface(client, pos, normal, hit))
    {
        KMC4_C4Say(client, "Aim at a surface.");
        return;
    }

    KMC4_g_vZones[KMC4_g_iZoneCount][0] = pos[0];
    KMC4_g_vZones[KMC4_g_iZoneCount][1] = pos[1];
    KMC4_g_vZones[KMC4_g_iZoneCount][2] = pos[2];
    KMC4_g_fZoneRadius[KMC4_g_iZoneCount] = radius;

    KMC4_g_iZoneCount++;

    KMC4_C4Say(client, "No-build zone #%d added (%.0f radius).", KMC4_g_iZoneCount, radius);
}

bool KMC4_IsInsideNoBuildZone(const float pos[3])
{
    for (int i = 0; i < KMC4_g_iZoneCount; i++)
    {
        if (GetVectorDistance(pos, KMC4_g_vZones[i]) <= KMC4_g_fZoneRadius[i])
        {
            return true;
        }
    }

    return false;
}

void KMC4_SaveNoBuildZones()
{
    char path[PLATFORM_MAX_PATH];
    char map[64];

    GetCurrentMap(map, sizeof(map));
    BuildPath(Path_SM, path, sizeof(path), "data/kirin_c4_zones_%s.cfg", map);

    KeyValues kv = new KeyValues("KirinC4Zones");

    for (int i = 0; i < KMC4_g_iZoneCount; i++)
    {
        char key[32];
        Format(key, sizeof(key), "zone_%d", i + 1);

        kv.JumpToKey(key, true);

        kv.SetFloat("x", KMC4_g_vZones[i][0]);
        kv.SetFloat("y", KMC4_g_vZones[i][1]);
        kv.SetFloat("z", KMC4_g_vZones[i][2]);
        kv.SetFloat("radius", KMC4_g_fZoneRadius[i]);

        kv.GoBack();
    }

    kv.ExportToFile(path);
    delete kv;
}

void KMC4_LoadNoBuildZones()
{
    KMC4_g_iZoneCount = 0;

    char path[PLATFORM_MAX_PATH];
    char map[64];

    GetCurrentMap(map, sizeof(map));
    BuildPath(Path_SM, path, sizeof(path), "data/kirin_c4_zones_%s.cfg", map);

    KeyValues kv = new KeyValues("KirinC4Zones");

    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return;
    }

    if (!kv.GotoFirstSubKey())
    {
        delete kv;
        return;
    }

    do
    {
        if (KMC4_g_iZoneCount >= KMC4_MAX_ZONES)
        {
            break;
        }

        KMC4_g_vZones[KMC4_g_iZoneCount][0] = kv.GetFloat("x", 0.0);
        KMC4_g_vZones[KMC4_g_iZoneCount][1] = kv.GetFloat("y", 0.0);
        KMC4_g_vZones[KMC4_g_iZoneCount][2] = kv.GetFloat("z", 0.0);
        KMC4_g_fZoneRadius[KMC4_g_iZoneCount] = kv.GetFloat("radius", 250.0);

        KMC4_g_iZoneCount++;
    }
    while (kv.GotoNextKey());

    delete kv;
}

void KMC4_AddSavedSpotFromAim(int client)
{
    if (!KMC4_IsValidHuman(client))
    {
        return;
    }

    if (KMC4_g_iSpotCount >= KMC4_MAX_SPOTS)
    {
        KMC4_C4Say(client, "Saved spot limit reached.");
        return;
    }

    float pos[3];
    float normal[3];
    int hit = -1;

    if (!KMC4_TraceAimSurface(client, pos, normal, hit))
    {
        KMC4_C4Say(client, "Aim at a surface.");
        return;
    }

    KMC4_g_vSpots[KMC4_g_iSpotCount][0] = pos[0];
    KMC4_g_vSpots[KMC4_g_iSpotCount][1] = pos[1];
    KMC4_g_vSpots[KMC4_g_iSpotCount][2] = pos[2];

    KMC4_g_vSpotNormal[KMC4_g_iSpotCount][0] = normal[0];
    KMC4_g_vSpotNormal[KMC4_g_iSpotCount][1] = normal[1];
    KMC4_g_vSpotNormal[KMC4_g_iSpotCount][2] = normal[2];

    KMC4_g_iSpotCount++;

    KMC4_C4Say(client, "Saved C4 spot #%d.", KMC4_g_iSpotCount);
}

void KMC4_SaveSpots()
{
    char path[PLATFORM_MAX_PATH];
    char map[64];

    GetCurrentMap(map, sizeof(map));
    BuildPath(Path_SM, path, sizeof(path), "data/kirin_c4_spots_%s.cfg", map);

    KeyValues kv = new KeyValues("KirinC4Spots");

    for (int i = 0; i < KMC4_g_iSpotCount; i++)
    {
        char key[32];
        Format(key, sizeof(key), "spot_%d", i + 1);

        kv.JumpToKey(key, true);

        kv.SetFloat("x", KMC4_g_vSpots[i][0]);
        kv.SetFloat("y", KMC4_g_vSpots[i][1]);
        kv.SetFloat("z", KMC4_g_vSpots[i][2]);

        kv.SetFloat("nx", KMC4_g_vSpotNormal[i][0]);
        kv.SetFloat("ny", KMC4_g_vSpotNormal[i][1]);
        kv.SetFloat("nz", KMC4_g_vSpotNormal[i][2]);

        kv.GoBack();
    }

    kv.ExportToFile(path);
    delete kv;
}

void KMC4_LoadSavedSpots()
{
    KMC4_g_iSpotCount = 0;

    char path[PLATFORM_MAX_PATH];
    char map[64];

    GetCurrentMap(map, sizeof(map));
    BuildPath(Path_SM, path, sizeof(path), "data/kirin_c4_spots_%s.cfg", map);

    KeyValues kv = new KeyValues("KirinC4Spots");

    if (!kv.ImportFromFile(path))
    {
        delete kv;
        return;
    }

    if (!kv.GotoFirstSubKey())
    {
        delete kv;
        return;
    }

    do
    {
        if (KMC4_g_iSpotCount >= KMC4_MAX_SPOTS)
        {
            break;
        }

        KMC4_g_vSpots[KMC4_g_iSpotCount][0] = kv.GetFloat("x", 0.0);
        KMC4_g_vSpots[KMC4_g_iSpotCount][1] = kv.GetFloat("y", 0.0);
        KMC4_g_vSpots[KMC4_g_iSpotCount][2] = kv.GetFloat("z", 0.0);

        KMC4_g_vSpotNormal[KMC4_g_iSpotCount][0] = kv.GetFloat("nx", 0.0);
        KMC4_g_vSpotNormal[KMC4_g_iSpotCount][1] = kv.GetFloat("ny", 0.0);
        KMC4_g_vSpotNormal[KMC4_g_iSpotCount][2] = kv.GetFloat("nz", 1.0);

        KMC4_g_iSpotCount++;
    }
    while (kv.GotoNextKey());

    delete kv;
}

void KMC4_SpawnRandomC4Event(int amount)
{
    if (KMC4_g_iSpotCount <= 0)
    {
        PrintToServer("[Kirin C4] No saved spots for random event.");
        return;
    }

    if (amount < 1)
    {
        amount = 1;
    }

    if (amount > KMC4_g_iSpotCount)
    {
        amount = KMC4_g_iSpotCount;
    }

    for (int i = 0; i < amount; i++)
    {
        int spot = GetRandomInt(0, KMC4_g_iSpotCount - 1);
        int mode = GetRandomInt(KMC4_MODE_TIMER, KMC4_MODE_TRIPWIRE);
        int payload = GetRandomInt(KMC4_PAYLOAD_STANDARD, KMC4_PAYLOAD_FLASH);

        int ent = KMC4_SpawnC4(
            0,
            KMC4_g_vSpots[spot],
            KMC4_g_vSpotNormal[spot],
            -1,
            mode,
            payload,
            true
        );

        if (ent > MaxClients && mode == KMC4_MODE_TIMER)
        {
            KMC4_g_fTimerEnd[ent] = GetGameTime() + GetRandomFloat(8.0, 20.0);
        }
    }
}

bool KMC4_IsNearClassname(const float origin[3], const char[] classname, float radius)
{
    int ent = -1;

    while ((ent = FindEntityByClassname(ent, classname)) != -1)
    {
        float pos[3];
        KMC4_GetEntityOrigin(ent, pos);

        if (GetVectorDistance(origin, pos) <= radius)
        {
            return true;
        }
    }

    return false;
}

void KMC4_GetEntityOrigin(int ent, float pos[3])
{
    if (ent > 0 && ent <= MaxClients)
    {
        GetClientAbsOrigin(ent, pos);
        return;
    }

    if (HasEntProp(ent, Prop_Data, "m_vecAbsOrigin"))
    {
        GetEntPropVector(ent, Prop_Data, "m_vecAbsOrigin", pos);
    }
    else if (HasEntProp(ent, Prop_Send, "m_vecOrigin"))
    {
        GetEntPropVector(ent, Prop_Send, "m_vecOrigin", pos);
    }
    else
    {
        pos[0] = 0.0;
        pos[1] = 0.0;
        pos[2] = 0.0;
    }
}

int KMC4_GetZombieClass(int client)
{
    if (
        client <= 0
        || client > MaxClients
        || !IsClientInGame(client)
        || GetClientTeam(client) != KMC4_TEAM_INFECTED
        || !HasEntProp(client, Prop_Send, "m_zombieClass")
    )
    {
        return 0;
    }

    return GetEntProp(client, Prop_Send, "m_zombieClass");
}

bool KMC4_IsVersusLikeMode()
{
    ConVar gameMode = FindConVar("mp_gamemode");

    if (gameMode == null)
    {
        return false;
    }

    char mode[64];
    gameMode.GetString(mode, sizeof(mode));

    return (
        StrContains(mode, "versus", false) != -1
        || StrContains(mode, "scavenge", false) != -1
    );
}

bool KMC4_IsValidHuman(int client)
{
    return (
        client > 0
        && client <= MaxClients
        && IsClientInGame(client)
        && !IsFakeClient(client)
    );
}

bool KMC4_IsC4Admin(int client)
{
    if (client <= 0)
    {
        return true;
    }

    return CheckCommandAccess(
        client,
        "kirin_c4_admin",
        ADMFLAG_GENERIC,
        true
    );
}

void KMC4_C4Say(int client, const char[] format, any ...)
{
    if (KMC4_g_cvSilent.BoolValue)
    {
        return;
    }

    char buffer[256];
    VFormat(buffer, sizeof(buffer), format, 3);

    if (client > 0 && client <= MaxClients && IsClientInGame(client))
    {
        PrintToChat(client, "\x04[Kirin C4]\x01 %s", buffer);
    }
    else
    {
        PrintToServer("[Kirin C4] %s", buffer);
    }
}

void KMC4_LogC4(int client, const char[] action, int ent)
{
    char name[64] = "WORLD";

    if (client > 0 && client <= MaxClients && IsClientInGame(client))
    {
        GetClientName(client, name, sizeof(name));
    }

    char map[64];
    GetCurrentMap(map, sizeof(map));

    LogToFileEx(
        "addons/sourcemod/logs/kirin_c4.log",
        "%s | %s | C4 #%d | ent %d | map %s",
        name,
        action,
        KMC4_IsTrackedC4(ent) ? KMC4_g_iC4Id[ent] : 0,
        ent,
        map
    );
}

void KMC4_PrecacheAssets()
{
    // SOUND TABLE is separate from the model table.
    // Keep the stock sounds available; the crash reported by the server was MODEL overflow.
    if (KMC4_g_sBeepSound[0] != '\0')
    {
        PrecacheSound(KMC4_g_sBeepSound, true);
    }

    if (KMC4_g_sExplosionSound[0] != '\0')
    {
        PrecacheSound(KMC4_g_sExplosionSound, true);
    }

    // IMPORTANT:
    // Safe mode uses ZERO optional model-based VFX.
    // This avoids both model-table overflow and purple/black checkerboard
    // materials on clients. Only legacy force-precache mode enables them.
    if (KMC4_g_cvForceModelPrecache.BoolValue)
    {
        KMC4_g_iBeamSprite = KMC4_SafeModelIndex("sprites/laserbeam.vmt");
        KMC4_g_iHaloSprite = KMC4_SafeModelIndex("sprites/glow01.vmt");
        KMC4_g_iExplosionSprite = KMC4_SafeModelIndex("sprites/sprite_fire01.vmt");
        KMC4_g_iSmokeSprite = KMC4_SafeModelIndex("sprites/steam1.vmt");
    }
    else
    {
        KMC4_g_iBeamSprite = -1;
        KMC4_g_iHaloSprite = -1;
        KMC4_g_iExplosionSprite = -1;
        KMC4_g_iSmokeSprite = -1;
    }

    if (IsDecalPrecached("decals/scorch1"))
    {
        KMC4_g_iScorchDecal = PrecacheDecal("decals/scorch1", false);
    }
    else
    {
        KMC4_g_iScorchDecal = -1;
    }

    if (!KMC4_g_cvForceModelPrecache.BoolValue)
    {
        if (!IsModelPrecached(KMC4_g_sModel))
        {
            LogMessage(
                "[Kirin C4] C4 model is not precached. Safe fallback visual will be used; no new model slot was allocated."
            );
        }

        if (
            KMC4_g_iBeamSprite <= 0
            || KMC4_g_iHaloSprite <= 0
            || KMC4_g_iExplosionSprite <= 0
            || KMC4_g_iSmokeSprite <= 0
        )
        {
            LogMessage(
                "[Kirin C4] One or more optional sprite models are not precached. Related visual effects will gracefully degrade instead of forcing model precache."
            );
        }
    }
}

int KMC4_SafeModelIndex(const char[] model)
{
    if (model[0] == '\0')
    {
        return -1;
    }

    if (IsModelPrecached(model))
    {
        // Already occupies a model-table slot; this does not allocate another one.
        return PrecacheModel(model, false);
    }

    if (KMC4_g_cvForceModelPrecache.BoolValue)
    {
        // Legacy opt-in only. Can still overflow a heavily modded server.
        return PrecacheModel(model, true);
    }

    return -1;
}

bool KMC4_ResolveSafeC4Model(char[] model, int maxlen)
{
    model[0] = '\0';

    // First preference: configured model, but only if it already exists in the table.
    if (KMC4_g_sModel[0] != '\0' && IsModelPrecached(KMC4_g_sModel))
    {
        strcopy(model, maxlen, KMC4_g_sModel);
        return true;
    }

    // Try stock weapon world models that may already be loaded by the current map/game.
    static const char fallbackModels[][] =
    {
        "models/w_models/weapons/w_eq_pipebomb.mdl",
        "models/w_models/weapons/w_eq_molotov.mdl",
        "models/w_models/weapons/w_eq_medkit.mdl",
        "models/w_models/weapons/w_eq_painpills.mdl"
    };

    for (int i = 0; i < sizeof(fallbackModels); i++)
    {
        if (IsModelPrecached(fallbackModels[i]))
        {
            strcopy(model, maxlen, fallbackModels[i]);
            return true;
        }
    }

    if (KMC4_g_cvForceModelPrecache.BoolValue && KMC4_g_sModel[0] != '\0')
    {
        PrecacheModel(KMC4_g_sModel, true);
        strcopy(model, maxlen, KMC4_g_sModel);
        return true;
    }

    return false;
}

void KMC4_SetC4VisualColor(int ent, int r, int g, int b, int a)
{
    if (
        ent <= MaxClients
        || !IsValidEntity(ent)
        || KMC4_g_bFallbackVisual[ent]
    )
    {
        return;
    }

    SetEntityRenderColor(ent, r, g, b, a);
}

public void KMC4_Event_RoundStart(Event event, const char[] name, bool dontBroadcast)
{
    KMC4_g_bFinaleStarted = false;

    // Intro begins: suppress HintText until a survivor leaves start/safe area.
    KMC4_g_bHintRoundReady = false;

    for (int client = 1; client <= MaxClients; client++)
    {
        KMC4_g_fHintReadyAt[client] = 0.0;
    }

    KMC4_CleanupAllC4(false);
    KMC4_RuntimeRefresh();

    if (KMC4_g_cvRoundReset.BoolValue && !KMC4_g_cvPersistCharges.BoolValue)
    {
        for (int client = 1; client <= MaxClients; client++)
        {
            if (IsClientConnected(client))
            {
                KMC4_g_iCharges[client] = KMC4_g_cvMaxCharges.IntValue;
                KMC4_g_fNextRecharge[client] = GetGameTime() + KMC4_g_cvRechargeTime.FloatValue;
            }
        }
    }
}

public void KMC4_Event_PlayerLeftStartArea(Event event, const char[] name, bool dontBroadcast)
{
    if (KMC4_g_bHintRoundReady)
    {
        return;
    }

    KMC4_g_bHintRoundReady = true;
    KMC4_RuntimeRefresh();

    // Small grace period after intro finishes to avoid one-frame overlap.
    float readyAt = GetGameTime() + 0.75;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (
            IsClientInGame(client)
            && !IsFakeClient(client)
            && GetClientTeam(client) == KMC4_TEAM_SURVIVOR
        )
        {
            KMC4_g_fHintReadyAt[client] = readyAt;
        }
    }
}

public void KMC4_Event_RoundEnd(Event event, const char[] name, bool dontBroadcast)
{
    if (KMC4_g_cvAutoDetonateWipe.BoolValue)
    {
        KMC4_CleanupAllC4(true);
    }
}

public void KMC4_Event_MissionLost(Event event, const char[] name, bool dontBroadcast)
{
    if (KMC4_g_cvAutoDetonateWipe.BoolValue)
    {
        KMC4_CleanupAllC4(true);
    }
}

public void KMC4_Event_FinaleStart(Event event, const char[] name, bool dontBroadcast)
{
    KMC4_g_bFinaleStarted = true;
}

public void KMC4_Event_FinaleEnd(Event event, const char[] name, bool dontBroadcast)
{
    KMC4_g_bFinaleStarted = false;
}

public void KMC4_Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));

    if (
        client <= 0
        || client > MaxClients
        || !IsClientInGame(client)
        || GetClientTeam(client) != KMC4_TEAM_SURVIVOR
    )
    {
        return;
    }

    int rule = KMC4_g_cvDeadOwnerRule.IntValue;

    if (rule == 0)
    {
        return;
    }

    int refs[KMC4_MAX_TRACKED_ENTS];
    int count = 0;

    for (int ent = MaxClients + 1; ent < KMC4_MAX_TRACKED_ENTS; ent++)
    {
        if (KMC4_IsTrackedC4(ent) && KMC4_g_iOwner[ent] == client)
        {
            refs[count++] = EntIndexToEntRef(ent);
        }
    }

    for (int i = 0; i < count; i++)
    {
        int ent = EntRefToEntIndex(refs[i]);

        if (!KMC4_IsTrackedC4(ent))
        {
            continue;
        }

        if (rule == 1)
        {
            KMC4_RemoveC4(ent);
        }
        else if (rule == 2)
        {
            KMC4_ExplodeC4(ent);
        }
    }
}
