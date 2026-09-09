#if defined _kirin_menu_state_included
    #endinput
#endif
#define _kirin_menu_state_included

#pragma semicolon 1
#pragma newdecls required

#define KIRIN_DMG_STUMBLE (1 << 25)

// Disediakan oleh Lamp.sp. Optional supaya Kirin Menu masih boleh load
// walaupun plugin Lamp tidak dipasang.
native bool Lamp_ShowMenu(int client);

// Disediakan oleh Gun Cabinet.sp. Optional supaya Kirin Menu masih boleh load
// walaupun plugin Gun Cabinet tidak dipasang.
native bool GunCabinet_ShowMenu(int client);

// Disediakan oleh Flare Gun.sp. Optional supaya Kirin Menu masih boleh load
// walaupun plugin Flare Gun tidak dipasang.
native bool FlareGun_ShowMenu(int client);

// ============================================================================
// KIRIN MENU SOURCE LAYOUT - FULL REORGANIZATION
//   BLOCK 1: VARIABLE / CONFIG / STATE
//   BLOCK 2: MAIN MENU / SUBMENUS / MENU HANDLERS
//   BLOCK 3: LOGIC / COMMANDS / EVENTS / HOOKS
//   BLOCK 4: HELPER / UTILITIES / INTEGRATION / LEGACY APPENDIX
//
// Structural reorganization only. Gameplay/menu behavior is intentionally
// preserved; helper code is moved verbatim and no feature is intentionally removed.
// ============================================================================

// ============================================================================
// BLOCK 1 - VARIABLE / CONFIG / STATE
// ============================================================================
// Includes/defines/natives remain above this block. All global state and static
// data used by the menus and runtime logic are kept before executable functions.

// Admin vote state (moved from the old Admin Menu block).
char g_sAdminVoteMap[64];
char g_sAdminVoteMapName[96];

// Special infected selector constants (moved from the old Infected Menu block).
#define KIRIN_SPECIAL_TANK 8
#define KIRIN_SPECIAL_WITCH 9
#define KIRIN_SPECIAL_WITCH_BRIDE 10


char g_sCategory[32], g_sTargetCode[64], g_sTargetName[64];
float g_fLastMenuTime[MAXPLAYERS + 1];
char g_sLastSubMenu[64];
char g_sSelectedBotCmd[32];
char g_sCancelSwitch[32];
char g_sAdminCmd[32];
char g_sAutoSwitch[32];
char g_sSelectedWarpType[32];
char g_sWarpTargetType[MAXPLAYERS + 1][32];

// Simpan halaman terakhir untuk SETIAP menu, setiap client.
// Key = title menu, Value = item pertama pada halaman terakhir.
StringMap g_mMenuPages[MAXPLAYERS + 1];

int g_iMeS[MAXPLAYERS+1], g_iMeI[MAXPLAYERS+1]; 
int g_iSBotToIBot[MAXPLAYERS+1], g_iIBotToSBot[MAXPLAYERS+1];

int g_iJumpCount[MAXPLAYERS + 1];
bool g_bCanDoubleJump[MAXPLAYERS + 1];
float g_fNextClimbTick[MAXPLAYERS + 1]; 

int g_iAirJumpMode[MAXPLAYERS + 1];  
int g_iAirJumpCount[MAXPLAYERS + 1]; 
int g_iLastButtons[MAXPLAYERS + 1];

float g_vSafeZoneCenter[3];
bool  g_bSafeZoneActive = false;
int   g_iSafezoneMode = 0;
float g_fSafezoneEffectCooldown[MAXPLAYERS + 1];
bool  g_bSafezoneFrozen[MAXPLAYERS + 1]; 
int   g_iBeamSprite;
int   g_iFireSprite;
bool g_bDirectorActive = true;


enum KirinHordeEventMode
{
    KirinHorde_None = 0,
    KirinHorde_PanicLoop,
    KirinHorde_SIMix,
    KirinHorde_BossRush,
    KirinHorde_WitchParty,
    KirinHorde_AirRaid,
    KirinHorde_L4D1Classic,
    KirinHorde_Bodyguard,
    KirinHorde_Chaos
};

KirinHordeEventMode g_eKirinHordeMode = KirinHorde_None;
Handle g_hKirinHordeTimer = null;
int g_iKirinHordeOwnerUserId = 0;

bool g_bShowRadar[MAXPLAYERS+1] = {false, ...};
bool g_bSurvivorFrozen[MAXPLAYERS + 1] = {false, ...};
bool g_bShowStats[MAXPLAYERS+1] = {false, ...};
bool g_bThirdPerson[MAXPLAYERS+1] = {false, ...};
// Server-wide Kirin menu state for survivor BOT flashlights only.
// Reset every map because flashlight entities do not survive transitions.
bool g_bKirinFlashlightBotsOnly = false;

// v202.1.10 - Display / World Scanner rework.
// These are per-client display preferences only; no gameplay CVar is changed.
enum KirinScannerRangeMode
{
    KirinScannerRange_Near = 0,
    KirinScannerRange_Medium,
    KirinScannerRange_Wide,
    KirinScannerRange_Unlimited
};

KirinScannerRangeMode g_eKirinScannerRange[MAXPLAYERS + 1];
bool g_bKirinScannerSI[MAXPLAYERS + 1];
bool g_bKirinScannerItems[MAXPLAYERS + 1];
bool g_bKirinScannerSaferoom[MAXPLAYERS + 1];
bool g_bKirinScannerRadio[MAXPLAYERS + 1];
bool g_bKirinScannerGenerator[MAXPLAYERS + 1];

bool g_bKirinDamageMine[MAXPLAYERS + 1];
bool g_bKirinDamageBots[MAXPLAYERS + 1];
bool g_bKirinDamageTeam[MAXPLAYERS + 1];
bool g_bKirinDamageEnemy[MAXPLAYERS + 1];
bool g_bKirinDamageExact[MAXPLAYERS + 1];

bool g_bBhopEnabled[MAXPLAYERS+1] = {false, ...};
bool g_bDJumpEnabled[MAXPLAYERS+1] = {false, ...};
bool g_bClimbEnabled[MAXPLAYERS+1] = {false, ...};
bool g_bAirJumpEnabled[MAXPLAYERS + 1] = {false, ...};
float g_fMovementSpeedScale[MAXPLAYERS + 1] = {1.0, ...};
float g_fMovementGravity[MAXPLAYERS + 1] = {1.0, ...};
float g_fWallPhaseDistance[MAXPLAYERS + 1] = {192.0, ...};

// Guard Cat original VScript default: GC_DMG_FACTOR <- 0.5
float g_fGuardCatDamageFactor = 0.50;


// ============================================================================
// MAPS + RESUME CHECKPOINT SYSTEM
// ============================================================================
#define MAPRESUME_MAX_CHECKPOINTS 12
#define MAPRESUME_MAX_SURVIVOR_CHARS 8
#define MAPRESUME_WEAPON_SLOTS 5
#define MAPRESUME_DATA_DIR "data/kirin/map_resume"
#define MAPRESUME_HISTORY_FILE "data/kirin/map_resume/history.cfg"
#define SOUND_MAP_CP_SAVE "buttons/button14.wav"
#define SOUND_MAP_CP_RESTORE "buttons/button10.wav"

enum MapResumeMode
{
    MapResume_Off = 0,
    MapResume_Manual,
    MapResume_Auto,
    MapResume_SafeAuto,
    MapResume_Practice
};

MapResumeMode g_eMapResumeMode = MapResume_Manual;
bool g_bMapUseRSCP = false; // false = SourceMod manual backend, true = kirin better RSCP
bool g_bMapResumeRestoreHealth = true;
bool g_bMapResumeRestoreInventory = true;
bool g_bMapResumeSound = true;
bool g_bMapResumePersist = true;
float g_fMapResumeStep = 0.0; // 0 = Adaptive by map Flow length
float g_fMapResumeCombatDelay = 5.0;
float g_fMapResumeSafeRadius = 700.0;
int g_iMapResumeLimit = MAPRESUME_MAX_CHECKPOINTS;
int g_iMapResumeTargetSerial = 0;
int g_iMapResumeMenuCheckpoint[MAXPLAYERS + 1];

int g_iMapResumeCount = 0;
int g_iMapResumeNextSerial = 1;
int g_iMapResumeSerial[MAPRESUME_MAX_CHECKPOINTS];
float g_fMapResumeMetric[MAPRESUME_MAX_CHECKPOINTS];
float g_fMapResumeFlowPct[MAPRESUME_MAX_CHECKPOINTS];
bool g_bMapResumeSafe[MAPRESUME_MAX_CHECKPOINTS];
float g_vMapResumeAnchor[MAPRESUME_MAX_CHECKPOINTS][3];

bool g_bMapResumePresent[MAPRESUME_MAX_CHECKPOINTS][MAPRESUME_MAX_SURVIVOR_CHARS];
float g_vMapResumePos[MAPRESUME_MAX_CHECKPOINTS][MAPRESUME_MAX_SURVIVOR_CHARS][3];
float g_vMapResumeAng[MAPRESUME_MAX_CHECKPOINTS][MAPRESUME_MAX_SURVIVOR_CHARS][3];
int g_iMapResumeHealth[MAPRESUME_MAX_CHECKPOINTS][MAPRESUME_MAX_SURVIVOR_CHARS];
float g_fMapResumeTempHealth[MAPRESUME_MAX_CHECKPOINTS][MAPRESUME_MAX_SURVIVOR_CHARS];
char g_sMapResumeWeapon[MAPRESUME_MAX_CHECKPOINTS][MAPRESUME_MAX_SURVIVOR_CHARS][MAPRESUME_WEAPON_SLOTS][64];
int g_iMapResumeClip[MAPRESUME_MAX_CHECKPOINTS][MAPRESUME_MAX_SURVIVOR_CHARS][MAPRESUME_WEAPON_SLOTS];

char g_sMapResumeMap[64];
bool g_bMapResumePendingRestore = false;
float g_fMapResumeLastSavedMetric = 0.0;
float g_fMapResumeFallbackTravel = 0.0;
float g_vMapResumeLastTeamCenter[3];
bool g_bMapResumeHaveTeamCenter = false;
float g_fMapResumeLastCombatTime = -9999.0;

ArrayList g_hMapRecent = null;
ArrayList g_hMapFavorites = null;

char g_sOfficialMapCodes[][] =
{
    "c1m1_hotel",
    "c1m2_streets",
    "c1m3_mall",
    "c1m4_atrium",
    "c6m1_riverbank",
    "c6m2_bedlam",
    "c6m3_port",
    "c2m1_highway",
    "c2m2_fairgrounds",
    "c2m3_coaster",
    "c2m4_barns",
    "c2m5_concert",
    "c3m1_plankcountry",
    "c3m2_swamp",
    "c3m3_shantytown",
    "c3m4_plantation",
    "c4m1_milltown_a",
    "c4m2_sugarmill_a",
    "c4m3_sugarmill_b",
    "c4m4_milltown_b",
    "c4m5_milltown_escape",
    "c5m1_waterfront",
    "c5m2_park",
    "c5m3_cemetery",
    "c5m4_quarter",
    "c5m5_bridge",
    "c13m1_alpinecreek",
    "c13m2_southpinedraw",
    "c13m3_memorialbridge",
    "c13m4_cutthroatcreek",
    "c8m1_apartment",
    "c8m2_subway",
    "c8m3_sewers",
    "c8m4_interior",
    "c8m5_rooftop",
    "c9m1_alleys",
    "c9m2_lots",
    "c10m1_caves",
    "c10m2_drainage",
    "c10m3_ranchhouse",
    "c10m4_mainstreet",
    "c10m5_houseboat",
    "c11m1_greenhouse",
    "c11m2_offices",
    "c11m3_garage",
    "c11m4_terminal",
    "c11m5_runway",
    "c12m1_hilltop",
    "c12m2_traintunnel",
    "c12m3_bridge",
    "c12m4_barn",
    "c12m5_cornfield",
    "c7m1_docks",
    "c7m2_barge",
    "c7m3_port",
    "c14m1_junkyard",
    "c14m2_lighthouse"
};

char g_sOfficialMapNames[][] =
{
    "Dead Center - Hotel",
    "Dead Center - Streets",
    "Dead Center - Mall",
    "Dead Center - Atrium",
    "The Passing - Riverbank",
    "The Passing - Underground",
    "The Passing - Port",
    "Dark Carnival - Highway",
    "Dark Carnival - Fairgrounds",
    "Dark Carnival - Coaster",
    "Dark Carnival - Barns",
    "Dark Carnival - Concert",
    "Swamp Fever - Plank Country",
    "Swamp Fever - Swamp",
    "Swamp Fever - Shanty Town",
    "Swamp Fever - Plantation",
    "Hard Rain - Milltown",
    "Hard Rain - Sugar Mill",
    "Hard Rain - Mill Escape",
    "Hard Rain - Return to Town",
    "Hard Rain - Town Escape",
    "The Parish - Waterfront",
    "The Parish - Park",
    "The Parish - Cemetery",
    "The Parish - Quarter",
    "The Parish - Bridge",
    "Cold Stream - Alpine Creek",
    "Cold Stream - South Pine Draw",
    "Cold Stream - Memorial Bridge",
    "Cold Stream - Cutthroat Creek",
    "No Mercy - Apartments",
    "No Mercy - Subway",
    "No Mercy - Sewers",
    "No Mercy - Hospital",
    "No Mercy - Rooftop",
    "Crash Course - Alleys",
    "Crash Course - Truck Depot",
    "Death Toll - Caves",
    "Death Toll - Drainage",
    "Death Toll - Church",
    "Death Toll - Town",
    "Death Toll - Boathouse",
    "Dead Air - Greenhouse",
    "Dead Air - Crane",
    "Dead Air - Construction",
    "Dead Air - Terminal",
    "Dead Air - Runway",
    "Blood Harvest - Hilltop",
    "Blood Harvest - Train Tunnel",
    "Blood Harvest - Bridge",
    "Blood Harvest - Station",
    "Blood Harvest - Farmhouse",
    "The Sacrifice - Docks",
    "The Sacrifice - Barge",
    "The Sacrifice - Port",
    "The Last Stand - Junkyard",
    "The Last Stand - Lighthouse"
};

// 1 = L4D1, 2 = L4D2
int g_iOfficialMapGame[] =
{
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
};

// 0 = first chapter, 1 = middle chapter, 2 = finale
int g_iOfficialMapType[] =
{
    0, 1, 1, 2, 0, 1, 2, 0, 1, 1, 1, 2, 0, 1, 1, 2, 0, 1, 1, 1, 2, 0, 1, 1, 1, 2, 0, 1, 1, 2, 0, 1, 1, 1, 2, 0, 2, 0, 1, 1, 1, 2, 0, 1, 1, 1, 2, 0, 1, 1, 1, 2, 0, 1, 2, 0, 2
};

char g_sMapResumeModeNames[][] =
{
    "OFF",
    "Manual",
    "Auto",
    "Safe Auto",
    "Practice"
};


char g_sMovementCfgKey[MAXPLAYERS + 1][32];
bool g_bInfiniteIncendiary[MAXPLAYERS + 1] = {false, ...};
bool g_bInfiniteExplosive[MAXPLAYERS + 1] = {false, ...};
bool g_bInfiniteLaser[MAXPLAYERS + 1] = {false, ...};

#define SAFEZONE_RADIUS 1000.0
#define PI 3.14159265
#define SOUND_CLIMB "player/footsteps/concrete/run1.wav"

ConVar g_hCvarBhopSpeed;
ConVar g_hCvarBhopMaxSpeed;
ConVar g_hCvarDJumpHeight;
ConVar g_hCvarClimbSpeed;
ConVar g_hCvarClimbDistance;

float  g_fBhopSpeed;
float  g_fBhopMaxSpeed;
float  g_fDJumpHeight;
float  g_fClimbSpeed;
float  g_fClimbDistance;

KeyValues g_kvInfected = null;

// Unified external chat-command database.
// New configs live below gamedata/kirin_commands/* and are loaded recursively.
// The old infected_spawner folder remains a compatibility fallback for one-way
// migration; entries from kirin_commands override legacy aliases with same name.
#define KIRIN_COMMANDS_ROOT        "gamedata/kirin_commands"
#define KIRIN_COMMANDS_LEGACY_ROOT "gamedata/infected_spawner"

ArrayList g_hSpawnedObjects;
bool g_bSecurityAlarm[2048];

// Entity Manager: koleksi prop runtime dari official/custom map.
// Collection kekal sepanjang plugin hidup (map change tidak memadam koleksi).
#define EVERICE_CNC_CONFIG_FILE "ems/cncsuperweapons/modsetting.txt"
#define EVERICE_ST_GENERAL_CONFIG "ems/evericemod/super_tanks/general_setting.txt"
#define EVERICE_ST_TANK_CONFIG "ems/evericemod/super_tanks/tank_setting.txt"
#define EVERICE_ST_POWER_CONFIG "ems/evericemod/super_tanks/tank_power_setting.txt"
#define EVERICE_ST_CUSTOM_CONFIG_FMT "ems/evericemod/super_tanks/custom_tanks/custom_tank_%d.txt"

// Kirin Crash VSLU addon (kirin crash.vpk) - original EMS settings files.
#define KIRIN_CRASH_DIR            "ems/kirin crash"
#define KIRIN_CRASH_CONTROL_CONFIG "ems/kirin crash/control_settings.nut"
#define KIRIN_CRASH_BRIDGE_CONFIG  "ems/kirin crash/bridge_settings.nut"
#define KIRIN_CRASH_PLANE_CONFIG   "ems/kirin crash/plane_settings.nut"
#define KIRIN_CRASH_GAS_CONFIG     "ems/kirin crash/gas_settings.nut"

// Restore Checkpoint System from kirin better.vpk.
// Kirin Menu is only a SourceMod frontend; the actual save/restore logic stays
// inside scripts/vscripts/restore_checkpoint/restore_checkpoint.nut.
#define KIRIN_RSCP_CONFIG_FILE "ems/kirin weapon/restore_checkpoint_system/rscp_settings.txt"
#define KIRIN_RSCP_MAX_LIBRARY 24
#define KIRIN_GASPOUR_CONFIG_FILE "ems/kirin weapon/pour_gas_traps/Settings.cfg"
#define KIRIN_STRONG_UNCOMMON_SCRIPT "scripts/vscripts/chch_uncommons.nut"
#define KIRIN_STRONG_UNCOMMON_CONFIG "ems/kirin crash/stronguncommon/Settings.cfg"

// Kirin All VScript integrations. Detection uses INTERNAL VScript filenames only.
// The external VPK filename is intentionally ignored.
#define KIRIN_GNOME_TURRET_TRIGGER_SCRIPT "scripts/vscripts/gnome_turret_trigger.nut"
#define KIRIN_TURRET_SCRIPT               "scripts/vscripts/turret.nut"
#define KIRIN_SUPER_SHOVE_SCRIPT          "scripts/vscripts/super_shove.nut"
#define KIRIN_UNDEAD_SURVIVORS_SCRIPT     "scripts/vscripts/undead_survivors.nut"

#define KIRIN_GNOME_TURRET_CONFIG     "ems/kurochama/gnome turret/gnome turret.txt"
#define KIRIN_SUPER_SHOVE_CONFIG      "ems/kurochama/super shove cfg/super shove.txt"
#define KIRIN_UNDEAD_SURVIVORS_CONFIG "ems/kurochama/undead survivors cfg/undead survivors.txt"

int g_iRscpSelectedFlow[MAXPLAYERS + 1];
char g_sGasPourEditKey[MAXPLAYERS + 1][32];
char g_sStrongUncommonEditKey[MAXPLAYERS + 1][32];
char g_sDisplayVScriptEditSystem[MAXPLAYERS + 1][24];
char g_sDisplayVScriptEditKey[MAXPLAYERS + 1][40];

#define KIRIN_BETTER_OVERRIDE_FILE "data/kirin/kirin_better_cvars.cfg"

int  g_iKirinBetterConfigGroup[MAXPLAYERS + 1];
char g_sKirinBetterSelectedCVar[MAXPLAYERS + 1][96];
char g_sKirinBetterSelectedDefault[MAXPLAYERS + 1][192];
bool g_bKirinBetterAwaitValue[MAXPLAYERS + 1];

// Finale Soldiers Kirin frontend state.

// v73.68.30.22.5.4 - Survivor/Infected menu rework + Tank/Witch controls.
bool g_bKirinHumanPlayerTank = false;
bool g_bKirinInstantTankSwap = false;
int  g_iKirinWitchAggroMode[MAXPLAYERS + 1]; // 0=all, 1=normal Witch, 2=Witch Bride

char g_sKirinBetterConfigPaths[][] =
{
    "scripts/vscripts/adrenaline.nut",
    "scripts/vscripts/bilebomb.nut",
    "scripts/vscripts/chainsaw.nut",
    "scripts/vscripts/defib.nut",
    "scripts/vscripts/devlosglm60fix.nut",
    "scripts/vscripts/falldmg.nut",
    "scripts/vscripts/flashlight.nut",
    "scripts/vscripts/glauncher.nut",
    "scripts/vscripts/incap.nut",
    "scripts/vscripts/maxammo.nut",
    "scripts/vscripts/medkit.nut",
    "scripts/vscripts/molotov.nut",
    "scripts/vscripts/pain pills.nut",
    "scripts/vscripts/pipebomb.nut",
    "scripts/vscripts/shoves.nut",
    "scripts/vscripts/upgrades.nut",
    "scripts/vscripts/cvar/alarmcar.nut",
    "scripts/vscripts/cvar/barrel.nut",
    "scripts/vscripts/cvar/boomer.nut",
    "scripts/vscripts/cvar/charger.nut",
    "scripts/vscripts/cvar/common.nut",
    "scripts/vscripts/cvar/density.nut",
    "scripts/vscripts/cvar/fallen.nut",
    "scripts/vscripts/cvar/ghost.nut",
    "scripts/vscripts/cvar/hunter.nut",
    "scripts/vscripts/cvar/jockey.nut",
    "scripts/vscripts/cvar/limit.nut",
    "scripts/vscripts/cvar/minigun.nut",
    "scripts/vscripts/cvar/scavenge.nut",
    "scripts/vscripts/cvar/setting.nut",
    "scripts/vscripts/cvar/smoker.nut",
    "scripts/vscripts/cvar/spitter.nut",
    "scripts/vscripts/cvar/survival.nut",
    "scripts/vscripts/cvar/tank.nut",
    "scripts/vscripts/cvar/turret.nut",
    "scripts/vscripts/cvar/versus.nut",
    "scripts/vscripts/cvar/witch.nut",
    "scripts/vscripts/glow/itemg.nut",
    "scripts/vscripts/glow/shealth.nut",
    "scripts/vscripts/glow/special.nut",
    "scripts/vscripts/glow/survivor.nut"
};

char g_sKirinBetterConfigLabels[][] =
{
    "Adrenaline",
    "Bile Bomb",
    "Chainsaw",
    "Defibrillator",
    "GL / M60 Fix",
    "Fall Damage",
    "Flashlight",
    "Grenade Launcher",
    "Incapacitated",
    "Max Ammo",
    "Medkit",
    "Molotov",
    "Pain Pills",
    "Pipe Bomb",
    "Shoves",
    "Upgrades",
    "Alarm Car",
    "Barrel",
    "Boomer",
    "Charger",
    "Common Infected",
    "Density",
    "Fallen Survivor",
    "Ghost",
    "Hunter",
    "Jockey",
    "Limits",
    "Minigun",
    "Scavenge",
    "General Setting",
    "Smoker",
    "Spitter",
    "Survival",
    "Tank",
    "Turret",
    "Versus",
    "Witch",
    "Glow - Items",
    "Glow - Health",
    "Glow - Special",
    "Glow - Survivor"
};

char g_sEvericeCnCSelectedWeapon[MAXPLAYERS + 1][32];
char g_sEvericeCnCSelectedKey[MAXPLAYERS + 1][64];


// -----------------------------------------------------------------------------
// KIRIN CRASH WORLD EVENTS
// 0 = Bridge Destruction, 1 = Plane Crash, 2 = Gas Station Explosion.
// Kirin only controls the original VPK commands/settings; event logic stays VSLU.
// -----------------------------------------------------------------------------
enum KirinCrashEventType
{
    KirinCrash_Bridge = 0,
    KirinCrash_Plane,
    KirinCrash_Gas
};

KirinCrashEventType g_eKirinCrashSelectedEvent[MAXPLAYERS + 1];
KirinCrashEventType g_eKirinCrashEditEvent[MAXPLAYERS + 1];
char g_sKirinCrashEditKey[MAXPLAYERS + 1][32];



// -----------------------------------------------------------------------------
// EVERICE SUPER TANKS [SCRIPT] v7.1 BRIDGE
// -----------------------------------------------------------------------------
// Verified against Workshop addon 2945298750:
//   addon title : Super Tanks[Script]
//   author      : Everice
//   version     : 7.1
//
// Kirin talks directly to the original Everice VScript. The VPK owns every
// Tank power. Kirin only:
//   1) pauses Everice auto assignment,
//   2) spawns a normal Tank,
//   3) calls Everice's own RandomTankSkill / OverLordTank / SpecialTank,
//   4) restores the user's Everice setting.
enum EvericeTankMode
{
    Everice_Common = 0,
    Everice_Variant,
    Everice_Rules,
    Everice_Overlord,
    Everice_Custom,
    Everice_Hidden,
    Everice_NativeRandom
};

char g_sEvericeTankIds[][] =
{
    "Shield_Tank",
    "Swift_Tank",
    "Black_Hole_Tank",
    "Boomer_Tank",
    "Illusion_Tank",
    "Lightning_Tank",
    "Death_Tank",
    "Fire_Tank",
    "Spawner_Tank",
    "Injury_Tank",
    "Explosive_Tank",
    "Earthquake_Tank",
    "Bloodlust_Tank",
    "Alchemist_Tank",
    "Meteor_Tank",
    "Reflector_Tank",
    "Immortal_Tank",
    "Acid_Tank",
    "Freezing_Tank",
    "Necromancer_Tank",
    "Mech_Tank",
    "Trickster_Tank",
    "Admin_Tank",
    "Phantom_Tank",
    "Enrage_Tank",
    "Wind_Tank",
    "Steelweaver_Tank",
    "Thief_Tank",
    "Binder_Tank",
    "Poison_Tank",
    "Police_Tank"
};

char g_sEvericeTankNames[][] =
{
    "Shield Tank",
    "Swift Tank",
    "Black Hole Tank",
    "Boomer Tank",
    "Illusion Tank",
    "Lightning Tank",
    "Death Tank",
    "Fire Tank",
    "Spawner Tank",
    "Injury Tank",
    "Explosive Tank",
    "Earthquake Tank",
    "Bloodlust Tank",
    "Alchemist Tank",
    "Meteor Tank",
    "Reflector Tank",
    "Immortal Tank",
    "Acid Tank",
    "Freezing Tank",
    "Necromancer Tank",
    "Mech Tank",
    "Trickster Tank",
    "Admin Tank",
    "Phantom Tank",
    "Enrage Tank",
    "Wind Tank",
    "Steelweaver Tank",
    "Thief Tank",
    "Binder Tank",
    "Poison Tank",
    "Police Tank"
};

char g_sEvericeCommonInfo[][] =
{
    "Shield pertahanan melalui ActivateShield.",
    "Kelajuan bergerak tinggi + SwiftImpact.",
    "Mencipta black hole secara berkala.",
    "Kuasa Boomer/vomit pada serangan.",
    "Illusion/misdirection pada survivor.",
    "Electrocute + lightning effect.",
    "Death-type/curse behavior dan pergerakan khas.",
    "FireGround + FlameCloak.",
    "Spawn minion dan arah infected.",
    "Fog berjangkit yang mencederakan kawasan.",
    "Letupan berkala MeguminExplosion.",
    "Gelombang/ring gempa bumi.",
    "Regen HP dengan skala attack/speed.",
    "Alchemist effect asas.",
    "Serangan meteor berkala.",
    "ReflectShield memantulkan/menahan serangan.",
    "Immortality timer sebelum boleh ditumbangkan.",
    "Burning acid + AcidPath.",
    "Freezing aura pada kawasan sekitar.",
    "Necromancer aura.",
    "Laser + air strike mekanikal.",
    "JesterRoulette / trick effect.",
    "CuteCommands ala admin.",
    "Phantom/stealth behavior + movement boost.",
    "Enrage meter menaikkan kekuatan bila tertekan.",
    "Wind force secara berkala.",
    "SwordGuardian + RealityMarble.",
    "Thief mencuri/merampas melalui sistem Thief.",
    "Binder mengikat survivor dan pindah damage.",
    "Poison/Venom effect.",
    "Police armor/flash behavior."
};

char g_sEvericeVariantInfo[][] =
{
    "Fortress: versi shield yang lebih kuat.",
    "Shift Tank: Hyperdrive/teleport berkala.",
    "Singularity: Event Horizon lebih agresif.",
    "Corrupted: VomitBomb berkala.",
    "Delusion: ghost/decoy + doppelganger.",
    "Thunder: zap + electric minefield.",
    "Void Tank: smoke/void variant.",
    "Hellfire: flame pillar + flame cloak.",
    "General: minion/command infected lebih agresif.",
    "Infect Tank: fog + InfectiousArea.",
    "Nuke Tank: corak letupan tambahan.",
    "Rupture: DisruptionWorld + RuptureEffect.",
    "Hunger: regen/drain health dan speed lebih tinggi.",
    "Element Tank: kitaran elemental skills.",
    "Doomsday: meteor + MeteorStorm.",
    "Disarm Tank: DisarmShield.",
    "Samsara: Nirvana + beberapa lives.",
    "Noxious: acid path + AcidArea.",
    "Hydro: freezing aura + HydroBomb/impact.",
    "Shaman: buff + CallUndead.",
    "Legion: laser, sentry/flask dan air strike.",
    "Jester: roulette variant.",
    "Abusive Admin: AdminCommands.",
    "Wraith: stealth/phantom variant.",
    "Berserk: enrage lebih pantas/agresif.",
    "Tempest: storm current + wind.",
    "Steel Forge: SwordGuardian + GateOfBabylon.",
    "Purloiner: versi Thief khusus.",
    "Linker: membahagi/menyambung damage.",
    "Venom: poison variant lebih kuat.",
    "SWAT: Police variant dengan behavior armor khas."
};

bool g_bEvericeOverlordSupported[] =
{
    true,   // Shield
    true,   // Swift
    true,   // Black Hole
    true,   // Boomer
    false,  // Illusion
    true,   // Lightning
    true,   // Death
    true,   // Fire
    true,   // Spawner
    false,  // Injury
    true,   // Explosive
    false,  // Earthquake
    false,  // Bloodlust
    false,  // Alchemist
    true,   // Meteor
    true,   // Reflector
    true,   // Immortal
    false,  // Acid
    true,   // Freezing
    true,   // Necromancer
    true,   // Mech
    false,  // Trickster
    false,  // Admin
    false,  // Phantom
    false,  // Enrage
    false,  // Wind
    false,  // Steelweaver
    false,  // Thief
    false,  // Binder
    false,  // Poison
    false   // Police
};

// Names below come from Everice's original GetTankType() logic.
char g_sEvericeVariantNames[][] =
{
    "Fortress", "Shift", "Singularity", "Corrupted", "Delusion",
    "Thunderstorm", "Void", "Hellfire", "General", "Infectious",
    "Nuke", "Disruptive", "Bloodhunger", "Elementalist", "Doomsday",
    "Disarm", "Samsara", "Corrosive", "Hydrofrost", "Shaman",
    "Legion", "Jester", "Abusive", "Wraith", "Berserker",
    "Tempest", "Steelforge", "Purloiner", "Linker", "Venomous",
    "SWAT"
};

char g_sEvericeOverlordNames[][] =
{
    "Aegisbreaker", "Voidwalker", "Eventhorizon", "Cataclysm", "",
    "Thunderwrath", "Soulrender", "Inferno", "Broodlord", "",
    "Annihilator", "", "", "", "Armageddon",
    "Mirrorbane", "Eternaldread", "", "Frostreaper", "Gravecaller",
    "Aetherion", "", "", "", "",
    "", "", "", "", "", ""
};

char g_sEvericeOverlordInfo[][] =
{
    "Heavy shield pool + damage reduction aura.",
    "Teleport/shift movement + electrical pressure.",
    "Large damaging black-hole / event-horizon field.",
    "Overlord vomit pressure + reinforced Boomer minions.",
    "",
    "Electrocute + lightning strikes + thunderstorm field.",
    "Death curse + death-hole control effects.",
    "Fire rain + flame spin + flame cloak + hellfire wave.",
    "Repeated minion/director spawning + infected command.",
    "",
    "Moving explosions + stronger rock/explosion damage.",
    "", "", "",
    "Continuous meteor storm + large meteor events.",
    "Overlord reflection shield with stronger reflected damage.",
    "Extended immortality timer / Eternaldread behavior.",
    "",
    "Freezing aura + Overlord hydro/freezing pressure.",
    "Necromancer Overlord aura + CallUndead.",
    "Ion Cannon / beam / laser-defense mechanical package.",
    "", "", "", "", "", "", "", "", "", ""
};

char g_sEvericeKirin84Sections[][] =
{
    "Kirin84_001_Shield_Tank",
    "Kirin84_002_Swift_Tank",
    "Kirin84_003_Illusion_Tank",
    "Kirin84_004_Black_Hole_Tank",
    "Kirin84_005_Boomer_Tank",
    "Kirin84_006_Lightning_Tank",
    "Kirin84_007_Death_Tank",
    "Kirin84_008_Fire_Tank",
    "Kirin84_009_Spawner_Tank",
    "Kirin84_010_Injury_Tank",
    "Kirin84_011_Explosive_Tank",
    "Kirin84_012_Earthquake_Tank",
    "Kirin84_013_Bloodlust_Tank",
    "Kirin84_014_Alchemist_Tank",
    "Kirin84_015_Meteor_Tank",
    "Kirin84_016_Reflector_Tank",
    "Kirin84_017_Immortal_Tank",
    "Kirin84_018_Acid_Tank",
    "Kirin84_019_Freezing_Tank",
    "Kirin84_020_Necromancer_Tank",
    "Kirin84_021_Mech_Tank",
    "Kirin84_022_Trickster_Tank",
    "Kirin84_023_Admin_Tank",
    "Kirin84_024_Phantom_Tank",
    "Kirin84_025_Enrage_Tank",
    "Kirin84_026_Wind_Tank",
    "Kirin84_027_Steelweaver_Tank",
    "Kirin84_028_Thief_Tank",
    "Kirin84_029_Binder_Tank",
    "Kirin84_030_Poison_Tank",
    "Kirin84_031_Police_Tank",
    "Kirin84_032_Fortress_Tank",
    "Kirin84_033_Shift_Tank",
    "Kirin84_034_Singularity_Tank",
    "Kirin84_035_Corrupted_Tank",
    "Kirin84_036_Thunderstorm_Tank",
    "Kirin84_037_Void_Tank",
    "Kirin84_038_Hellfire_Tank",
    "Kirin84_039_General_Tank",
    "Kirin84_040_Nuke_Tank",
    "Kirin84_041_Doomsday_Tank",
    "Kirin84_042_Rupture_Tank",
    "Kirin84_043_Elementalist_Tank",
    "Kirin84_044_Infectious_Tank",
    "Kirin84_045_Bloodhunger_Tank",
    "Kirin84_046_Samsara_Tank",
    "Kirin84_047_Hydrofrost_Tank",
    "Kirin84_048_Corrosive_Tank",
    "Kirin84_049_Delusion_Tank",
    "Kirin84_050_Disarm_Tank",
    "Kirin84_051_Legion_Tank",
    "Kirin84_052_Jester_Tank",
    "Kirin84_053_Shaman_Tank",
    "Kirin84_054_Abusive_Tank",
    "Kirin84_055_Wraith_Tank",
    "Kirin84_056_Berserker_Tank",
    "Kirin84_057_Tempest_Tank",
    "Kirin84_058_Steelforge_Tank",
    "Kirin84_059_Purloiner_Tank",
    "Kirin84_060_Linker_Tank",
    "Kirin84_061_Venomous_Tank",
    "Kirin84_062_SWAT_Tank",
    "Kirin84_063_Inferno_Tank",
    "Kirin84_064_Thunderwrath_Tank",
    "Kirin84_065_Voidwalker_Tank",
    "Kirin84_066_Soulrender_Tank",
    "Kirin84_067_Cataclysm_Tank",
    "Kirin84_068_Aegisbreaker_Tank",
    "Kirin84_069_Eventhorizon_Tank",
    "Kirin84_070_Annihilator_Tank",
    "Kirin84_071_Gravecaller_Tank",
    "Kirin84_072_Armageddon_Tank",
    "Kirin84_073_Eternaldread_Tank",
    "Kirin84_074_Frostreaper_Tank",
    "Kirin84_075_Broodlord_Tank",
    "Kirin84_076_Atherion_Tank",
    "Kirin84_077_Mirrorbane_Tank",
    "Kirin84_078_Authority_Tank",
    "Kirin84_079_Arcana_Tank",
    "Kirin84_080_Sorcerer_Tank",
    "Kirin84_081_Blaze_Tank",
    "Kirin84_082_Destroyer_Tank",
    "Kirin84_083_Spectre_Tank",
    "Kirin84_084_Abyssal_Tank"
};

enum EvericeKirin84Category
{
    EvericeKirin84_Common = 0,
    EvericeKirin84_Variant,
    EvericeKirin84_Overlord,
    EvericeKirin84_HiddenInspired,
    EvericeKirin84_Suggestions
};

enum EvericeTankMenuCategory
{
    EvericeTankCat_Common = 0,
    EvericeTankCat_Variant,
    EvericeTankCat_Overlord
};

EvericeTankMenuCategory g_eEvericeTankCategory[MAXPLAYERS + 1];
EvericeKirin84Category g_eEvericeKirin84Category[MAXPLAYERS + 1];
char g_sEvericeSelectedTank[MAXPLAYERS + 1][48];
char g_sEvericeSelectedCustom[MAXPLAYERS + 1][64];
int  g_iEvericeSelectedCustomFile[MAXPLAYERS + 1];

bool g_bEvericeSpawnBusy = false;
bool g_bEvericeTankBefore[MAXPLAYERS + 1];
int  g_iEvericeRequesterUserId = 0;
int  g_iEvericeSpawnChecks = 0;
char g_sEvericePendingTank[96];
EvericeTankMode g_iEvericePendingMode = Everice_Common;
float g_vEvericeSpawnPos[3];


// Entity Manager action feedback:
// MOVE = cyan/blue glow, ROTATE = orange glow.
// Previous glow state is restored automatically after a short time.
Handle g_hEntityActionGlowTimer[2048];
bool   g_bEntityActionGlowSaved[2048];
int    g_iEntityActionGlowRef[2048];
int    g_iEntityActionGlowOldType[2048];
int    g_iEntityActionGlowOldColor[2048];
int    g_iEntityActionGlowOldRange[2048];


// -----------------------------------------------------------------------------
// MAP CONTROL
// -----------------------------------------------------------------------------
// Aimed interactable is pinned by EntRef, so the player can open the menu and
// move the crosshair without losing the selected button/door/platform.
enum MapControlType
{
    MapCtrl_None = 0,
    MapCtrl_Checkpoint,
    MapCtrl_Finale,
    MapCtrl_CarAlarm,
    MapCtrl_SecurityAlarm,
    MapCtrl_Door,
    MapCtrl_Button,
    MapCtrl_Mover,
    MapCtrl_Relay,
    MapCtrl_Trigger,
    MapCtrl_Generic
};

int g_iMapControlTargetRef[MAXPLAYERS + 1];

char g_sRandomSI[][] = { "hunter", "smoker", "boomer", "charger", "jockey", "spitter" };
char g_sRandomBoss[][] = { "tank", "witch", "witch_bride" };

char g_sRandomUncommon[][] = {
    "common_male_ceda", "common_male_clown", "common_male_mud", "common_male_roadcrew",
    "common_male_riot", "common_male_jimmy", "common_male_parachutist", "common_male_fallen_survivor",
    "common_male_ceda_l4d1", "common_male_mud_l4d1", "common_male_roadcrew_l4d1",
    "common_male_riot_l4d1", "common_male_fallen_survivor_l4d1"
};
char g_sRandomCommonMix[][] = {
    "common_male_polo_generic", "common_male_hoodie", "common_male_trackjacket", "common_female_polo_generic",
    "common_female_hoodie", "common_female_biker", "common_male01", "common_male02", "common_male_tshirt_cargos", "common_male_suit", 
    "common_police_male01", "common_military_male01", 
    "common_worker_male01", "common_patient_male01", "common_surgeon_male01", "common_patient_male01_l4d2",
    "common_male_baggagehandler_01", "common_tsaagent_male01", "common_male_pilot", "common_male_rural01",
    "common_male_tankTop_overalls", "common_male_formal", "common_male_tankTop_jeans", "common_male_biker", "common_male_polo_jeans",
    "common_male_tshirt_cargos_swamp", "common_male_tankTop_overalls_swamp", "common_male_tankTop_jeans_rain", 
    "common_male_roadcrew_rain", "common_male_baggagehandler_02", "common_male_dressShirt_jeans", "common_female01", "common_female_nurse01",
    "common_female_rural01", "common_female_tankTop_jeans", "common_female_tshirt_skirt", "common_female_formal",
    "common_female_tshirt_skirt_swamp", "common_female_tankTop_jeans_rain", "common_female01_suit", "common_female_baggagehandler_01"
};
// Static Common gender pools for Random Male / Random Female.
// These are intentionally independent from scripts/population.txt and only
// reuse the models already present in the original Common Male/Female menus.
char g_sRandomCommonMaleOnly[][] = {
    "common_male01", "common_male02", "common_male_tshirt_cargos", "common_male_suit",
    "common_police_male01", "common_military_male01", "common_worker_male01",
    "common_patient_male01", "common_surgeon_male01", "common_patient_male01_l4d2",
    "common_male_baggagehandler_01", "common_tsaagent_male01", "common_male_pilot",
    "common_male_rural01", "common_male_tankTop_overalls", "common_male_formal",
    "common_male_tankTop_jeans", "common_male_biker", "common_male_polo_jeans",
    "common_male_tshirt_cargos_swamp", "common_male_tankTop_overalls_swamp",
    "common_male_tankTop_jeans_rain", "common_male_roadcrew_rain",
    "common_male_baggagehandler_02", "common_male_dressShirt_jeans"
};

char g_sRandomCommonFemaleOnly[][] = {
    "common_female01", "common_female_nurse01", "common_female_rural01",
    "common_female_tankTop_jeans", "common_female_tshirt_skirt", "common_female_formal",
    "common_female_tshirt_skirt_swamp", "common_female_tankTop_jeans_rain",
    "common_female01_suit", "common_female_baggagehandler_01"
};

// Static Extended Common pools. These mirror the existing Extended Common menus
// and do NOT read/reload scripts/population.txt.
char g_sRandomExtendedMaleOnly[][] = {
    "common_military_male_l4d2", "common_police_male_l4d2", "common_male_inmate",
    "common_male_hoodie", "common_male_tshirt_jeans", "common_male_trackjacket",
    "common_male_polo_generic", "common_male_roadcrew02", "common_worker_male_l4d2",
    "common_male_fireman", "common_male_fireman_l4d1", "common_male_fisherman",
    "common_male_sanitation", "common_male_burger_tank", "common_male_militia"
};

char g_sRandomExtendedFemaleOnly[][] = {
    "common_female_tshirt_jeans", "common_female_biker", "common_female_burger_tank",
    "common_female_hoodie", "common_female_polo", "common_female_polo_generic"
};

// Static Special Populations gender pools. These mirror Menu_SubPopMale/Female
// only; Map Population Control and population.txt parsing remain untouched.
char g_sRandomSpecialPopMaleOnly[][] = {
    "common_male_inmate", "common_male_sanitation", "common_male_roadcrew02",
    "common_worker_male_l4d2", "common_male_roadcrew_rain02", "common_male_hoodie",
    "common_military_male_l4d2", "common_male_trackjacket", "common_male_polo_generic",
    "common_male_fireman", "common_police_male_l4d2", "common_male_militia",
    "common_male_fireman_l4d1", "common_male_burger_tank", "common_male_fisherman",
    "common_shadertest"
};

char g_sRandomSpecialPopFemaleOnly[][] = {
    "common_female_hoodie", "common_female_biker", "common_female_polo",
    "common_female_polo_generic", "common_female_burger_tank"
};

char g_sRandomPop[][] = {
    "common_male_inmate", "common_male_sanitation", "common_male_roadcrew02", "common_worker_male_l4d2",
    "common_male_roadcrew_rain02", "common_male_hoodie", "common_military_male_l4d2", "common_male_trackjacket",
    "common_male_polo_generic", "common_male_fireman", "common_police_male_l4d2",
    "common_male_militia", "common_male_fireman_l4d1", "common_male_burger_tank", "common_male_fisherman",
    "common_shadertest", "common_female_hoodie", "common_female_biker", "common_female_polo", "common_female_polo_generic", 
    "common_female_burger_tank"
};


// -----------------------------------------------------------------------------
// KIRIN SPAWN INFECTED+ (v202.1)
// Extended spawn hub layered on top of the original Special/Common/Uncommon
// menus. Original spawn paths remain available from Menu_Spawn.
// -----------------------------------------------------------------------------
#define KIRIN_SPAWN_HISTORY_MAX 8
#define KIRIN_SPAWN_MODE_LEN 32
#define KIRIN_SPAWN_CODE_LEN 64
#define KIRIN_SPAWN_NAME_LEN 72
#define KIRIN_SPAWN_RETURN_LEN 24

// Keep NORMAL as zero so late-loaded/existing clients retain the old ±80 spread
// even before OnClientPutInServer initializes their state.
#define KIRIN_SPAWN_SPREAD_NORMAL 0
#define KIRIN_SPAWN_SPREAD_TIGHT  1
#define KIRIN_SPAWN_SPREAD_WIDE   2

#define KIRIN_SPAWN_PLACE_CROSSHAIR 0
#define KIRIN_SPAWN_PLACE_FRONT     1
#define KIRIN_SPAWN_PLACE_AROUND    2

int g_iKirinSpawnDefaultAmount[MAXPLAYERS + 1];
int g_iKirinSpawnSpreadMode[MAXPLAYERS + 1];
int g_iKirinSpawnPlacement[MAXPLAYERS + 1];

char g_sKirinRandomSpawnMode[MAXPLAYERS + 1][KIRIN_SPAWN_MODE_LEN];
char g_sKirinSpawnPendingMode[MAXPLAYERS + 1][KIRIN_SPAWN_MODE_LEN];
char g_sKirinSpawnPendingCode[MAXPLAYERS + 1][KIRIN_SPAWN_CODE_LEN];
char g_sKirinSpawnPendingName[MAXPLAYERS + 1][KIRIN_SPAWN_NAME_LEN];
char g_sKirinSpawnPendingReturn[MAXPLAYERS + 1][KIRIN_SPAWN_RETURN_LEN];
char g_sKirinSpawnLegacyReturn[MAXPLAYERS + 1][KIRIN_SPAWN_RETURN_LEN];

int  g_iKirinSpawnHistoryCount[MAXPLAYERS + 1];
char g_sKirinSpawnHistoryMode[MAXPLAYERS + 1][KIRIN_SPAWN_HISTORY_MAX][KIRIN_SPAWN_MODE_LEN];
char g_sKirinSpawnHistoryCode[MAXPLAYERS + 1][KIRIN_SPAWN_HISTORY_MAX][KIRIN_SPAWN_CODE_LEN];
char g_sKirinSpawnHistoryName[MAXPLAYERS + 1][KIRIN_SPAWN_HISTORY_MAX][KIRIN_SPAWN_NAME_LEN];
int  g_iKirinSpawnHistoryAmount[MAXPLAYERS + 1][KIRIN_SPAWN_HISTORY_MAX];

// Map/environment themed model pools used by Common Plus and Population Plus.
char g_sKirinSpawnThemeAirport[][] = {
    "common_male_baggagehandler_01", "common_male_baggagehandler_02",
    "common_female_baggagehandler_01", "common_tsaagent_male01", "common_male_pilot"
};
char g_sKirinSpawnThemeHospital[][] = {
    "common_patient_male01", "common_patient_male01_l4d2",
    "common_surgeon_male01", "common_female_nurse01"
};
char g_sKirinSpawnThemeRural[][] = {
    "common_male_rural01", "common_female_rural01", "common_male_militia",
    "common_male_fisherman", "common_worker_male_l4d2"
};
char g_sKirinSpawnThemeSwamp[][] = {
    "common_male_tshirt_cargos_swamp", "common_male_tankTop_overalls_swamp",
    "common_female_tshirt_skirt_swamp", "common_male_mud"
};
char g_sKirinSpawnThemeCity[][] = {
    "common_male_suit", "common_male_formal", "common_female_formal",
    "common_male_hoodie", "common_female_hoodie", "common_police_male01",
    "common_male_polo_generic", "common_female_polo_generic"
};
char g_sKirinSpawnThemeMallFair[][] = {
    "common_male_clown", "common_male_burger_tank", "common_female_burger_tank",
    "common_male_jimmy", "common_male_polo_jeans", "common_female_tshirt_skirt"
};
char g_sKirinSpawnThemeRain[][] = {
    "common_male_tankTop_jeans_rain", "common_male_roadcrew_rain",
    "common_male_roadcrew_rain02", "common_female_tankTop_jeans_rain"
};


// -----------------------------------------------------------------------------
// KIRIN MAP POPULATION CONTROL (v202.1.6)
// Single source of truth: scripts/population.txt
// - Reads population blocks dynamically from Valve's GAME filesystem.
// - Saves only map -> population name mappings.
// - Native mode leaves Director population behavior untouched.
// - Selected mode re-rolls newly spawned common infected models from the
//   selected population pool. Special/boss blocks are exposed separately in SI / Boss Population Control.
// -----------------------------------------------------------------------------
#define KIRIN_POP_SOURCE_FILE "scripts/population.txt"
#define KIRIN_POP_MAP_FILE "data/kirin/population/map_population.cfg"
#define KIRIN_SPECIAL_MAP_FILE "data/kirin/population/special_population.cfg"
#define KIRIN_MODEL_OVERRIDE_FILE "data/kirin/population/model_overrides.cfg"
#define KIRIN_EVENT_CHURCH_FILE "data/kirin/population/events/church_guy.cfg"
#define KIRIN_EVENT_TRAIN_FILE "data/kirin/population/events/train_trap.cfg"

// Legacy paths are migration-only. New writes always use the organized layout.
#define KIRIN_OLD_POP_MAP_FILE "data/kirin/population_maps.cfg"
#define KIRIN_OLD_SPECIAL_MAP_FILE "data/kirin/special_population_maps.cfg"
#define KIRIN_OLD_MAPRESUME_HISTORY_FILE "data/kirin/map_resume_history.cfg"

#define KIRIN_POP_NAME_LEN 64
#define KIRIN_POP_MODEL_LEN 72
#define KIRIN_SPECIAL_MODE_LEN 96
#define KIRIN_MODEL_SCOPE_LEN 24
#define KIRIN_EVENT_MODE_LEN 96
#define KIRIN_EVENT_CHURCH 0
#define KIRIN_EVENT_TRAIN 1
#define KIRIN_EVENT_COUNT 2

ArrayList g_hKirinPopNames = null;
StringMap g_hKirinPopCounts = null;
StringMap g_hKirinPopModels = null;
StringMap g_hKirinPopWeights = null;

bool g_bKirinPopLoaded = false;
char g_sKirinPopActive[KIRIN_POP_NAME_LEN];
char g_sKirinPopMissing[KIRIN_POP_NAME_LEN];
char g_sKirinPopSuspended[KIRIN_POP_NAME_LEN];
int g_iKirinPopCommonModels = 0;

// v202.1.6.4.2: runtime cache for the ONE active weighted common population.
// This avoids rescanning population.txt data twice for every common infected spawn.
ArrayList g_hKirinRuntimePopModels = null;
ArrayList g_hKirinRuntimePopCumulative = null;
char g_sKirinRuntimePopName[KIRIN_POP_NAME_LEN];
float g_fKirinRuntimePopTotal = 0.0;

// v202.1.6.3: special/boss populations are read from the SAME population.txt.
// A map can either force one type (Smoker/Tank/Witch/Bride/etc.) or use a
// weighted special population block such as church/new_special/river_docks_trap.
ArrayList g_hKirinSpecialNames = null;
StringMap g_hKirinSpecialCounts = null;
StringMap g_hKirinSpecialTypes = null;
StringMap g_hKirinSpecialWeights = null;

bool g_bKirinSpecialLoaded = false;
bool g_bKirinSpecialInternalSpawn = false;
char g_sKirinSpecialActive[KIRIN_SPECIAL_MODE_LEN];
char g_sKirinSpecialMissing[KIRIN_SPECIAL_MODE_LEN];

// v202.1.6.4: exact-model population override. This sits above the weighted
// Map Population Control and never edits scripts/population.txt.
char g_sKirinModelOverrideActive[KIRIN_POP_MODEL_LEN];
char g_sKirinModelOverrideScope[KIRIN_MODEL_SCOPE_LEN];
char g_sKirinModelOverrideTemp[KIRIN_POP_MODEL_LEN];
char g_sKirinModelPending[MAXPLAYERS + 1][KIRIN_POP_MODEL_LEN];
char g_sKirinModelPendingLabel[MAXPLAYERS + 1][96];
int  g_iKirinModelSelectContext[MAXPLAYERS + 1]; // 1=100% override, 2=church, 3=train
bool g_bKirinModelReplacementEnabled = true; // runtime ON/OFF; saved data is preserved until Reset

// Event-local overrides. Church Guy and the Sacrifice train trap use their own
// data files and stats; they do not modify population.txt or global SI settings.
char g_sKirinEventMode[KIRIN_EVENT_COUNT][KIRIN_EVENT_MODE_LEN];
int  g_iKirinEventHealth[KIRIN_EVENT_COUNT];
float g_fKirinEventDamage[KIRIN_EVENT_COUNT];
float g_fKirinEventSpeed[KIRIN_EVENT_COUNT];
float g_fKirinEventDefense[KIRIN_EVENT_COUNT];
int  g_iKirinEventEntityRef[KIRIN_EVENT_COUNT];
int  g_iKirinEventSpawnerRef[KIRIN_EVENT_COUNT];
int  g_iKirinEventTarget[MAXPLAYERS + 1];
int  g_iKirinEventStatTarget[MAXPLAYERS + 1];
bool g_bKirinEventInternalSpawn = false;
bool g_bKirinEventInternalCommonSpawn = false;
bool g_bKirinChurchSpawnerFound = false;
bool g_bKirinTrainSpawnerFound = false;
float g_vKirinChurchSpawner[3];
float g_vKirinTrainSpawner[3];


public int Handler_MapsAction(Menu menu, MenuAction action, int client, int item);
public int Handler_MapsMain(Menu menu, MenuAction action, int client, int item);
public int Handler_L4D2Campaigns(Menu menu, MenuAction action, int client, int item);
public int Handler_L4D1Campaigns(Menu menu, MenuAction action, int client, int item);

// Forward Declaration (Guna public)
public void LoadAllInfectedConfigs();
public bool IsValidInfected(const char[] name);


// --------------------------------------------------------------------------
// Speak Player - pure SourceMod scene playback.
// Data below is ported from the user's clientmenu Speak section.
// No scripted_user_func / VScript dependency is used.
// --------------------------------------------------------------------------
#define SPEAK_CHAR_COUNT 8
#define SPEAK_CHAR_LINES 7
#define SPEAK_ALL_ACTIONS 14
#define SPEAK_BOT_ACTIONS 14

int g_iSpeakSceneRef[MAXPLAYERS + 1];
int g_iSpeakSelectedChar[MAXPLAYERS + 1];

char g_sSpeakCharNames[][] =
{
    "Nick",
    "Bill",
    "Rochelle",
    "Zoey",
    "Coach",
    "Louis",
    "Ellis",
    "Francis"
};

char g_sSpeakCharModels[][] =
{
    "survivor_gambler",
    "survivor_namvet",
    "survivor_producer",
    "survivor_teenangst",
    "survivor_coach",
    "survivor_manager",
    "survivor_mechanic",
    "survivor_biker"
};

char g_sSpeakCharFolders[][] =
{
    "Gambler",
    "NamVet",
    "Producer",
    "TeenGirl",
    "Coach",
    "Manager",
    "Mechanic",
    "Biker"
};

int g_iSpeakSurvivorIds[] = { 0, 4, 1, 5, 2, 7, 3, 6 };

char g_sSpeakLineLabels[][] =
{
    "OH COME ON",
    "Tattoo NO",
    "I hate you Ellis",
    "Cupcake",
    "Low bridge",
    "Not die",
    "Get room",
    "Whoa-ho-ho",
    "Son of a bitch",
    "I'll see peace",
    "Bare Hands",
    "Shut up birds!",
    "My job done",
    "Zombie apocalypses",
    "Aye",
    "We made it",
    "Kiddie Land",
    "Popcorn!",
    "Kitchen",
    "Hate",
    "Tits",
    "I love Steam",
    "I could shoot you",
    "God damn you",
    "Miss Ellis",
    "Buddy Ellis",
    "God is dead",
    "Chickenshits",
    "Singing 1",
    "Singing 2",
    "Singing 3",
    "Funny",
    "Louis!",
    "Leave Ellis",
    "Cheeseburger Apocalypse",
    "Gordon Freeman",
    "Counter-Strike",
    "Hero",
    "Wall Street",
    "Rifle range",
    "Prison Francis",
    "Back to normal",
    "Singing 1",
    "Singing 2",
    "Singing 3",
    "CANNONBALL!",
    "Team Fortress 2",
    "Tattoos Nick",
    "Zoey!",
    "What's up?",
    "Groovy",
    "I hate Tank",
    "I hate Ellis hat",
    "Beard Frozen",
    "Cop",
    "Love Ro"
};

char g_sSpeakLineScenes[][] =
{
    "scenes/Gambler/WorldC5M3B24",
    "scenes/Gambler/DLC1_C6M2_Tattoo12",
    "scenes/Gambler/DLC1_C6M2_FinalWater02",
    "scenes/Gambler/DLC1_C6M1_InitialMeeting18",
    "scenes/Gambler/DLC1_C6M1_InitialMeeting07",
    "scenes/Gambler/WorldC5MGoingToDie02",
    "scenes/Gambler/DLC1_C6M3_FinaleChat12",
    "scenes/NamVet/ViolenceAwe06",
    "scenes/NamVet/ReactionNegative09",
    "scenes/NamVet/gamespeech01",
    "scenes/NamVet/C6DLC3MovieLine10",
    "scenes/NamVet/C6DLC3GravelHill05",
    "scenes/NamVet/C6DLC3MovieLine02",
    "generic49",
    "scenes/Producer/DLC1_C6M2_StartingJukeBox03",
    "scenes/Producer/TransitionClose08",
    "scenes/Producer/WorldC2M2B24",
    "scenes/Producer/DLC1_CommunityR15",
    "scenes/Producer/TakeFryingPan01",
    "scenes/Producer/DLC1_C6M3_FinaleChat05",
    "scenes/Producer/World04",
    "scenes/TeenGirl/DLC2Steam01",
    "scenes/TeenGirl/DLC1_C6M1_InitialMeeting14",
    "scenes/TeenGirl/DLC1_C6M3_L4D1FinaleCinematic16",
    "scenes/TeenGirl/DLC1_C6M3_L4D1FinaleCinematic06",
    "scenes/TeenGirl/DLC1_C6M3_L4D1FinaleCinematic21",
    "scenes/TeenGirl/WorldAirport0403",
    "scenes/TeenGirl/C6DLC3OpeningDoor06",
    "scenes/Coach/WorldC2M2B06",
    "scenes/Coach/WorldC2M2B05",
    "scenes/Coach/DLC1_C6M2_SuitcasePistols01",
    "scenes/Coach/WorldC2M1B11",
    "scenes/Coach/DLC1_C6M3_FinaleL4D1Killing02",
    "scenes/Coach/DLC1_C6M3_FinaleChat11",
    "scenes/Coach/WorldC2M2B23",
    "scenes/Manager/DLC1_CommunityL4D110",
    "scenes/Manager/TakeSubMachineGun03",
    "scenes/Manager/ReviveFriend18",
    "scenes/Manager/DLC2MagazineRack01",
    "scenes/Manager/Generic20",
    "scenes/Manager/Generic22",
    "scenes/Manager/ZombieGenericLong15",
    "scenes/Mechanic/WorldC2M2B06",
    "scenes/Mechanic/WorldC2M2B05",
    "scenes/Mechanic/MeleeWeapons13",
    "scenes/Mechanic/DLC1_C6M2_Phase2JumpInWater06",
    "scenes/Mechanic/DLC1_CommunityE20",
    "scenes/Mechanic/DLC1_C6M2_Tattoo01",
    "scenes/Mechanic/DLC1_C6M3_FinaleL4D1Killing10",
    "scenes/Biker/DLC1_C6M3_FinaleChat44",
    "scenes/Biker/Generic63",
    "scenes/Biker/DLC1_KillFinalTank01",
    "scenes/Biker/DLC1_C6M3_L4D1FinaleBridgeRun06",
    "scenes/Biker/DLC1_CommunityL4D101",
    "scenes/Biker/DLC1_C6M3_FinaleChat22",
    "scenes/Biker/DLC1_C6M3_L4D1FinaleCinematic17"
};

char g_sSpeakAllLabels[][] =
{
    "Laught",
    "Scream",
    "Pills Here",
    "aaahh!",
    "Help",
    "HELP ME NOW",
    "I'm Dying",
    "Tank",
    "Witch",
    "Incoming",
    "Reloading",
    "Grenade",
    "Friendly Fire",
    "Call Rescue"
};

char g_sSpeakAllScenes[][] =
{
    "laughter03",
    "laughter04",
    "laughter04",
    "laughter02",
    "laughter04",
    "laughter04",
    "laughter13b",
    "laughter15",
    "deathscream02",
    "deathscream03",
    "deathscream02",
    "deathscream10",
    "deathscream03",
    "deathscream02",
    "deathscream02",
    "deathscream08",
    "spotpills01",
    "spotpills01",
    "spotpills01",
    "spotpills01",
    "spotpills01",
    "spotpills01",
    "spotpills01",
    "spotpills01",
    "adrenaline03",
    "painreliefsigh01",
    "adrenaline06",
    "painreliefsigh01",
    "painrelieftfirstaid01",
    "painreliefsigh01",
    "adrenaline03",
    "painreliefsigh01",
    "help01",
    "help03",
    "help01",
    "help16",
    "help05",
    "help11",
    "help01",
    "help07",
    "ledgehangmiddle02",
    "ledgehangmiddle02",
    "ledgehangmiddle02",
    "ledgehangmiddle09",
    "ledgehangmiddle01",
    "ledgehangmiddle05",
    "ledgehangmiddle03",
    "ledgehangmiddle04",
    "ledgehangend03",
    "ledgehangend03",
    "ledgehangend01",
    "ledgehangend06",
    "ledgehangend03",
    "ledgehangend03",
    "ledgehangend02",
    "ledgehangend01",
    "warntank03",
    "warntank03",
    "warntank01",
    "warntank04",
    "warntank03",
    "warntank02",
    "warntank03",
    "warntank03",
    "warnwitch02",
    "warnwitch03",
    "warnwitch03",
    "warnwitch01",
    "warnwitch05",
    "warnwitch03",
    "warnwitch06",
    "warnwitch03",
    "incoming04",
    "incoming05",
    "incoming05",
    "incoming07",
    "incoming08",
    "incoming03",
    "incoming03",
    "incoming04",
    "reloading02",
    "reloading02",
    "reloading04",
    "reloading02",
    "reloading06",
    "reloading02",
    "reloading06",
    "reloading03",
    "grenade02",
    "grenade02",
    "grenade01",
    "grenade02",
    "grenade06",
    "grenade03",
    "grenade02",
    "grenade04",
    "friendlyfire01",
    "friendlyfire04",
    "friendlyfire12",
    "friendlyfire11",
    "friendlyfire02",
    "friendlyfire10",
    "friendlyfire03",
    "friendlyfire19",
    "callforrescue01",
    "callforrescue10",
    "callforrescue07",
    "callforrescue02",
    "callforrescue15",
    "callforrescue01",
    "callforrescue15",
    "callforrescue04"
};

char g_sSpeakBotsLabels[][] =
{
    "Laught",
    "Scream",
    "Fall",
    "Pills Here",
    "Help",
    "HELP ME NOW",
    "I'm dying",
    "Tank",
    "Witch",
    "Incoming",
    "Reloading",
    "Grenade",
    "Friendly Fire",
    "Call Rescue"
};

char g_sSpeakBotsScenes[][] =
{
    "laughter04",
    "deathscream06",
    "fall06",
    "spotpills01",
    "help01",
    "ledgehangmiddle01",
    "ledgehangend01",
    "warntank01",
    "warnwitch01",
    "incoming04",
    "reloading02",
    "grenade02",
    "friendlyfire01",
    "callforrescue01"
};



// ============================================================================
// GLOBAL DATA TABLES - PROP AUDIT / PRECACHE
// ============================================================================
