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
char g_sSelectedBotCmd[128];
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
bool  g_bSafezoneHasStoredCenter = false;
int   g_iSafezoneMode = 0;
float g_fSafezoneEffectCooldown[MAXPLAYERS + 1];
bool  g_bSafezoneFrozen[MAXPLAYERS + 1];
bool  g_bSafezoneSlowed[MAXPLAYERS + 1];
float g_fSafezonePreviousSpeed[MAXPLAYERS + 1];
int   g_iSafezonePreviousMoveType[MAXPLAYERS + 1];
int   g_iBeamSprite;
int   g_iFireSprite;
bool g_bDirectorActive = true;

// Safezone 2.0 keeps one legacy core mode and layers optional effects on top.
// This avoids duplicating Fire/Push/Holy/Regen/Barrier while still allowing
// compatible effects to run together from one shared timer.
#define SAFEZONE_DEFAULT_RADIUS 1000.0
#define SAFEZONE_DEFAULT_HEIGHT 500.0
#define SAFEZONE_MIN_RADIUS      150.0
#define SAFEZONE_MAX_RADIUS     2000.0
#define SAFEZONE_ENTITY_LIMIT     2049

// Stable Safezone API. Numeric IDs remain fixed so saved map data and
// third-party callers survive updates of either the full or modular parent.
#define KIRIN_SAFEZONE_API_VERSION 2
#define SAFEZONE_CORE_MAX_MODE    35

#define KIRIN_SZ_FLAG_TARGET_COMMON     (1 << 0)
#define KIRIN_SZ_FLAG_TARGET_SPECIAL    (1 << 1)
#define KIRIN_SZ_FLAG_TARGET_BOSS       (1 << 2)
#define KIRIN_SZ_FLAG_TARGET_PROJECTILE (1 << 3)
#define KIRIN_SZ_FLAG_AUTO_REGEN        (1 << 4)
#define KIRIN_SZ_FLAG_SOUND             (1 << 5)
#define KIRIN_SZ_FLAG_CHAT              (1 << 6)

#define SZFX_ELECTRIC          (1 << 0)
#define SZFX_SLOW              (1 << 1)
#define SZFX_GRAVITY_REPULSE   (1 << 2)
#define SZFX_WEAKNESS          (1 << 3)
#define SZFX_DAMAGE_SHIELD     (1 << 4)
#define SZFX_ANTI_PIN          (1 << 5)
#define SZFX_PROJECTILE_SHIELD (1 << 6)
#define SZFX_REFLECT_SHIELD    (1 << 7)
#define SZFX_CLEANSE           (1 << 8)
#define SZFX_RECOVERY          (1 << 9)
#define SZFX_SUPPLY            (1 << 10)
#define SZFX_THREAT_SCANNER    (1 << 11)
#define SZFX_BOSS_REFUGE       (1 << 12)
#define SZFX_COMMON_REFUGE     (1 << 13)
#define SZFX_ONE_WAY           (1 << 14)
#define SZFX_PEACE             (1 << 15)
#define SZFX_ADAPTIVE          (1 << 16)
#define SZFX_DUAL_RING         (1 << 17)
#define SZFX_CHARGE            (1 << 18)
#define SZFX_ROTATING          (1 << 19)
#define SZFX_REVERSE           (1 << 20)
#define SZFX_RESCUE_BEACON     (1 << 21)
#define SZFX_FALL_RESCUE       (1 << 22)
#define SZFX_QUICK_RELOAD      (1 << 23)
#define SZFX_FAST_REVIVE       (1 << 24)
#define SZFX_ENTRY_ARMOR       (1 << 25)
#define SZFX_EXIT_SPRINT       (1 << 26)
#define SZFX_FF_GUARD          (1 << 27)
#define SZFX_BOUNDARY_ALARM    (1 << 28)
#define SZFX_HEALING_LINK      (1 << 29)

#define SAFEZONE_GUARDIAN_MODEL          "models/props_junk/gnome.mdl"
#define SAFEZONE_GUARDIAN_HEALTH         500
#define SAFEZONE_SHRINK_MIN_RADIUS       150.0
#define SAFEZONE_PULSE_ON_TIME             6.0
#define SAFEZONE_PULSE_OFF_TIME            4.0
#define SAFEZONE_RELAY_ACTIVE_TIME         12.0
#define SAFEZONE_RELAY_COOLDOWN            10.0
#define SAFEZONE_OVERLOAD_ON_TIME          15.0
#define SAFEZONE_OVERLOAD_COOLDOWN         45.0
#define SAFEZONE_KILL_CHARGE_BOOST_TIME    15.0
#define SAFEZONE_ENTRY_ARMOR_TIME           8.0
#define SAFEZONE_EXIT_SPRINT_TIME           4.0
#define SAFEZONE_RELOAD_FACTOR              0.60
#define SAFEZONE_FAST_ACTION_FACTOR         0.55
#define SAFEZONE_ALARM_COOLDOWN              4.0
#define SOUND_SAFEZONE_ALARM "buttons/blip1.wav"

float g_fSafezoneRadius = SAFEZONE_DEFAULT_RADIUS;
float g_fSafezoneHeight = SAFEZONE_DEFAULT_HEIGHT;
float g_fSafezoneDuration = 0.0;
float g_fSafezoneExpiresAt = 0.0;
float g_fSafezoneIntegrity = 100.0;
float g_fSafezoneIntegrityMax = 100.0;
float g_fSafezoneLastIntegrityHit = 0.0;
float g_fSafezoneNextNpcScan = 0.0;
float g_fSafezoneNextProjectileScan = 0.0;
float g_fSafezoneNextScannerChat = 0.0;
float g_fSafezoneNextRotation = 0.0;
float g_fSafezoneNextRescueScan = 0.0;
float g_fSafezoneNextAdaptiveCheck = 0.0;
float g_fSafezoneEntityNextTick[SAFEZONE_ENTITY_LIMIT];
float g_fSafezoneNextSupply[MAXPLAYERS + 1];
float g_fSafezoneCharge[MAXPLAYERS + 1];
float g_vSafezoneLastSafePos[MAXPLAYERS + 1][3];
bool  g_bSafezoneHasLastSafePos[MAXPLAYERS + 1];
bool  g_bSafezoneNpcDamageHooked[SAFEZONE_ENTITY_LIMIT];
bool  g_bSafezoneAutoRegen = true;
bool  g_bSafezoneCollapsed = false;
bool  g_bSafezoneSound = true;
bool  g_bSafezoneChat = true;
bool  g_bSafezoneTargetCommon = true;
bool  g_bSafezoneTargetSpecial = true;
bool  g_bSafezoneTargetBoss = true;
bool  g_bSafezoneTargetProjectile = true;
bool  g_bSafezoneReflecting = false;
int   g_iSafezoneExtraEffects = 0;
int   g_iSafezonePreset = 0;
int   g_iSafezoneVisualStyle = 1;
int   g_iSafezoneFollowUserId = 0;
int   g_iSafezoneRotationIndex = 0;
int   g_iSafezoneAdaptiveStage = 0;
int   g_iSafezoneMoriaLastCountdown = -1;
float g_fSafezoneMoriaNextFrame = 0.0;
float g_vSafezoneMoriaLastOutside[SAFEZONE_ENTITY_LIMIT][3];
bool  g_bSafezoneMoriaHasLastOutside[SAFEZONE_ENTITY_LIMIT];
int   g_iSafezoneMoriaHardReturns = 0;
int   g_iSafezoneMoriaSoftStops = 0;

// Safezone expansion state. Preset IDs 7-16 are the ten optional special
// modes selected by Kirin; effect bits 23-29 are the seven selected normal
// effects. Excluded suggestions 16, 18 and 20 are intentionally absent.
int   g_iSafezoneGuardianRef = INVALID_ENT_REFERENCE;
int   g_iSafezoneGuardianEntity = -1;
int   g_iSafezoneGuardianHealth = 0;
float g_fSafezonePresetBaseRadius = SAFEZONE_DEFAULT_RADIUS;
float g_fSafezoneActivatedAt = 0.0;
bool  g_bSafezonePulseProtection = true;
float g_fSafezoneNextPulseSwitch = 0.0;
float g_vSafezoneTwinCenter[2][3];
bool  g_bSafezoneTwinSet[2];
int   g_iSafezoneTwinActive = 0;
float g_fSafezoneKillCharge = 0.0;
float g_fSafezoneKillChargeBoostUntil = 0.0;
float g_vSafezoneRelayHome[3];
bool  g_bSafezoneRelayHomeSet = false;
int   g_iSafezoneRelayTargetUserId = 0;
float g_fSafezoneRelayReturnAt = 0.0;
float g_fSafezoneRelayNextScan = 0.0;
bool  g_bSafezoneOverloadProtection = true;
float g_fSafezoneNextOverloadSwitch = 0.0;
float g_fSafezoneNextBoundaryAlarm = 0.0;
bool  g_bSafezoneWasInside[MAXPLAYERS + 1];
float g_fSafezoneEntryArmorUntil[MAXPLAYERS + 1];
bool  g_bSafezoneExitSprintActive[MAXPLAYERS + 1];
float g_fSafezoneExitSprintUntil[MAXPLAYERS + 1];
float g_fSafezoneExitSprintPreviousSpeed[MAXPLAYERS + 1];
float g_fSafezoneExitSprintAppliedSpeed[MAXPLAYERS + 1];
int   g_iSafezoneReviveSerial[MAXPLAYERS + 1];
ConVar g_hSafezoneFirstAidDuration = null;
bool  g_bSafezoneRestoreFirstAidDuration = false;
float g_fSafezoneSavedFirstAidDuration = 0.0;
int   g_iSafezoneFirstAidOwnerUserId = 0;

// Core Effect v1.0 expansion state. C26 is intentionally reserved so the
// selected C27-C35 IDs remain stable.
float g_fSafezoneCoreNextPulse = 0.0;
float g_fSafezoneCoreNextMagnet = 0.0;
float g_fSafezoneCoreWindYaw = 0.0;
float g_fSafezoneCoreArmor[MAXPLAYERS + 1];
bool  g_bSafezoneCoreArmorInitialized[MAXPLAYERS + 1];
float g_fSafezoneCoreReviveAt[MAXPLAYERS + 1];
bool  g_bSafezoneCoreNoTargetApplied[MAXPLAYERS + 1];
bool  g_bSafezoneCoreNoTargetWasSet[MAXPLAYERS + 1];
bool  g_bSafezoneCoreSpeedApplied[MAXPLAYERS + 1];
float g_fSafezoneCorePreviousSpeed[MAXPLAYERS + 1];
float g_fSafezoneCoreAppliedSpeed[MAXPLAYERS + 1];
bool  g_bSafezoneCoreContained[SAFEZONE_ENTITY_LIMIT];
float g_vSafezoneCoreLastInside[SAFEZONE_ENTITY_LIMIT][3];
bool  g_bSafezoneCoreWasInside[SAFEZONE_ENTITY_LIMIT];
float g_fSafezoneCoreBoundaryReady[SAFEZONE_ENTITY_LIMIT];
float g_fSafezoneCoreMarkedAt[SAFEZONE_ENTITY_LIMIT];

// Special Safezone 17-52 runtime state. Presets with similar themes use
// distinct state machines (handoff, triage, routes, outer patrol, corridor).
#define SAFEZONE_SPECIAL_MAX_PRESET 52
#define SAFEZONE_SPECIAL_NODE_MAX 8
#define SAFEZONE_SPECIAL_MARK_MAX 64
#define SAFEZONE_SPECIAL_RESCUE_CHARGES 3
#define SAFEZONE_SPECIAL_MINE_CHARGES 8

float g_vSafezoneSpecialNodes[SAFEZONE_SPECIAL_NODE_MAX][3];
int   g_iSafezoneSpecialNodeCount = 0;
int   g_iSafezoneSpecialNode = 0;
bool  g_bSafezoneSpecialVisited[SAFEZONE_SPECIAL_MARK_MAX];
float g_vSafezoneSpecialSecondary[3];
bool  g_bSafezoneSpecialSecondarySet = false;
float g_vSafezoneSpecialRecall[3];
bool  g_bSafezoneSpecialRecallSet = false;
float g_vSafezoneSpecialFallback[3];
bool  g_bSafezoneSpecialFallbackSet = false;
float g_fSafezoneSpecialNextThink = 0.0;
float g_fSafezoneSpecialNextAction = 0.0;
float g_fSafezoneSpecialPhaseEnd = 0.0;
float g_fSafezoneSpecialProgress = 0.0;
float g_fSafezoneSpecialPower = 0.0;
float g_fSafezoneSpecialReserve = 0.0;
float g_fSafezoneSpecialSharedPool = 0.0;
float g_fSafezoneSpecialLastShot = 0.0;
float g_fSafezoneSpecialClientReady[MAXPLAYERS + 1];
float g_fSafezoneSpecialMineReady[SAFEZONE_ENTITY_LIMIT];
bool  g_bSafezoneSpecialMineInside[SAFEZONE_ENTITY_LIMIT];
int   g_iSafezoneSpecialPhase = 0;
int   g_iSafezoneSpecialCharges = 0;
int   g_iSafezoneSpecialUpgradeBranch = 0;
int   g_iSafezoneSpecialUpgradeLevel = 0;
int   g_iSafezoneSpecialFinaleStage = 0;
int   g_iSafezoneSpecialCarrierUserId = 0;
int   g_iSafezoneSpecialLastPopulation = -1;
int   g_iSafezoneSpecialCounterClass = 0;
int   g_iSafezoneSpecialThreatPeak = 0;
int   g_iSafezoneSpecialBaseEffects = 0;
float g_fSafezoneSpecialBaseRadius = SAFEZONE_DEFAULT_RADIUS;
float g_fSafezoneSpecialBaseHeight = SAFEZONE_DEFAULT_HEIGHT;
float g_fSafezoneSpecialBaseIntegrity = 100.0;
bool  g_bSafezoneSpecialProtection = true;
bool  g_bSafezoneSpecialFallbackUsed = false;
bool  g_bSafezoneSpecialHordeSeen = false;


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
bool g_bKirinFlashlightBotsOnly = true;
// Last human admin who used Bots Only. Delayed sync uses the same client command
// context because Silvers' sm_lightclient is a client/admin command, not a
// reliable ServerCommand path on every build.
int g_iKirinFlashlightControllerUserId = 0;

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
#define KIRIN_SECURITY_MUSIC "kirin/kirin_noisy_metal_loop_l4d2.wav"
#define KIRIN_SECURITY_MUSIC_DOWNLOAD "sound/kirin/kirin_noisy_metal_loop_l4d2.wav"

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

#define PI 3.14159265
#define SOUND_CLIMB "player/footsteps/concrete/run1.wav"

// Real l4d2_lotrm1_moria data: eight hidden func_brush segments (*168-*175)
// form an octagonal protection wall with an inner radius near 250 units and a
// full vertical span of about 719 units. The portable SourceMod version uses
// a positional clamp because inline BSP brush models cannot be moved safely
// between arbitrary maps.
#define SAFEZONE_MORIA_RADIUS             250.0
#define SAFEZONE_MORIA_HEIGHT             719.0
#define SAFEZONE_MORIA_DURATION            37.0
#define SAFEZONE_MORIA_INTEGRITY          200.0
#define SAFEZONE_MORIA_GUARD_MARGIN         72.0
#define SAFEZONE_MORIA_TICK                  0.04
#define SAFEZONE_MORIA_BOTTOM_MARGIN        48.0
#define SAFEZONE_MORIA_COMMON_PADDING       20.0
#define SAFEZONE_MORIA_SPECIAL_PADDING      36.0
#define SAFEZONE_MORIA_BOSS_PADDING         52.0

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
KeyValues g_kvMovement = null; // Dedicated Movement command slot; never enters zombie spawn fallback.

// Unified external chat-command database.
// New configs live below gamedata/kirin_commands/* and are loaded recursively.
// The old infected_spawner folder remains a compatibility fallback for one-way
// migration; entries from kirin_commands override legacy aliases with same name.
#define KIRIN_COMMANDS_ROOT          "gamedata/kirin_commands"
#define KIRIN_COMMANDS_LEGACY_ROOT   "gamedata/infected_spawner"
#define KIRIN_MOVEMENT_COMMANDS_FILE "gamedata/kirin_commands/movement/movement.txt"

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
#define KIRIN_CRASH_TURRET_SCRIPT    "scripts/vscripts/kirin_crash_turret.nut"
#define KIRIN_CRASH_SELFIE_SCRIPT    "scripts/vscripts/selfie_camera.nut"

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

// Kirin Better internal CVar editor frontend removed.
// Restore Checkpoint / Gas Pour integrations remain active and independent.

// Finale Soldiers Kirin frontend state.

// v73.68.30.22.5.4 - Survivor/Infected menu rework + Tank/Witch controls.
bool g_bKirinHumanPlayerTank = false;
bool g_bKirinInstantTankSwap = false;
int  g_iKirinWitchAggroMode[MAXPLAYERS + 1]; // 0=all, 1=normal Witch, 2=Witch Bride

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
// Kirin v17 merged: v16 stable manual-spawn contract + v17 expansion 81-100.
// -----------------------------------------------------------------------------
// Verified against the Kirin standalone SuperTank VPK:
//   external filename is not used for runtime detection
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
    Everice_NativeRandom,
    Everice_Original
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
    "Fortress", "Shift", "Singularity Tank", "Corrupted", "Delusion",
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

// Kirin custom expansion entries.
// These are REAL Everice custom tanks loaded from custom_tank_6.txt.
// Each uses up to 3 official Powers from the Workshop guide.
// The native Hidden trio (Authority / Arcana / Everice) remains untouched.
enum EvericeExpansionCategory
{
    EvericeExpansion_Common = 0,
    EvericeExpansion_Variant,
    EvericeExpansion_Overlord,
    EvericeExpansion_Hidden,
    EvericeExpansion_Owner
};

char g_sEvericeExpansionIds[][] =
{
    "Kirin100_081_Harpoon_Tank",
    "Kirin100_082_Shockwave_Tank",
    "Kirin100_083_Leech_Tank",
    "Kirin100_084_Sentinel_Tank",
    "Kirin100_085_Ruin_Tank",
    "Kirin100_086_Obsidian_Tank",
    "Kirin100_087_Hex_Tank",
    "Kirin100_088_Reaper_Tank",
    "Kirin100_089_Echo_Tank",
    "Kirin100_090_Bastion_Tank",
    "Kirin100_091_Dreadnought_Tank",
    "Kirin100_092_Sanguine_Tank",
    "Kirin100_093_Resonance_Tank",
    "Kirin100_094_Maelstrom_Tank",
    "Kirin100_095_Eclipse_Tank",
    "Kirin100_096_Judicator_Tank",
    "Kirin100_097_Paradox_Tank",
    "Kirin100_098_Pandemonium_Tank",
    "Kirin100_099_Abyss_Tank",
    "Kirin100_100_Lanz_Magick_Tank"
};

char g_sEvericeExpansionNames[][] =
{
    "Harpoon Tank", "Shockwave Tank", "Leech Tank", "Sentinel Tank", "Ruin Tank",
    "Obsidian Tank", "Hex Tank", "Reaper Tank", "Echo Tank", "Bastion Tank",
    "Dreadnought Tank", "Sanguine Tank", "Resonance Tank", "Maelstrom Tank",
    "Eclipse Tank", "Judicator Tank", "Paradox Tank", "Pandemonium Tank", "Abyss Tank",
    "Lanz Magick Tank"
};

EvericeExpansionCategory g_eEvericeExpansionCategories[] =
{
    EvericeExpansion_Common, EvericeExpansion_Common, EvericeExpansion_Common,
    EvericeExpansion_Common, EvericeExpansion_Common,
    EvericeExpansion_Variant, EvericeExpansion_Variant, EvericeExpansion_Variant,
    EvericeExpansion_Variant, EvericeExpansion_Variant,
    EvericeExpansion_Overlord, EvericeExpansion_Overlord,
    EvericeExpansion_Overlord, EvericeExpansion_Overlord,
    EvericeExpansion_Hidden, EvericeExpansion_Hidden, EvericeExpansion_Hidden,
    EvericeExpansion_Hidden, EvericeExpansion_Hidden,
    EvericeExpansion_Owner
};

char g_sEvericeExpansionInfo[][] =
{
    "Binder Variant + Thief + Wind Variant.",
    "Earthquake Variant + Explosive + Wind.",
    "Bloodlust Variant + Injury + Poison.",
    "Shield Variant + Police + Spawner.",
    "Enrage Variant + Earthquake + Explosive.",
    "Shield Overlord + Reflector Variant + Steelweaver.",
    "Binder Variant + Phantom + Poison Variant.",
    "Death Variant + Phantom Variant + Thief.",
    "Illusion Variant + Trickster + Explosive Variant.",
    "Shield Variant + Steelweaver Variant + Police.",
    "Mech Overlord + Explosive Overlord + Steelweaver Variant.",
    "Bloodlust Variant + Binder + Poison.",
    "Lightning Overlord + Earthquake Variant + Wind Variant.",
    "Black Hole Overlord + Wind Variant + Freezing Variant.",
    "Fire Overlord + Freezing Overlord + Phantom Variant.",
    "Admin Variant + Binder Variant + Police Variant.",
    "Illusion Variant + Black Hole Variant + Trickster Variant.",
    "Alchemist Variant + Spawner Overlord + Explosive Variant.",
    "Black Hole Overlord + Death Overlord + Phantom Variant.",
    "Lanz Magick: Alchemist Variant + Lightning Overlord + Necromancer Overlord."
};

enum EvericeTankMenuCategory
{
    EvericeTankCat_Common = 0,
    EvericeTankCat_Variant,
    EvericeTankCat_Overlord
};

enum EvericeCustomMenuCategory
{
    EvericeCustomCat_Common = 0,
    EvericeCustomCat_Variant,
    EvericeCustomCat_Overlord,
    EvericeCustomCat_LegacyMix,
    EvericeCustomCat_KirinSpecial
};

EvericeTankMenuCategory g_eEvericeTankCategory[MAXPLAYERS + 1];
EvericeCustomMenuCategory g_eEvericeCustomCategory[MAXPLAYERS + 1];
char g_sEvericeSelectedTank[MAXPLAYERS + 1][64];
EvericeExpansionCategory g_eEvericeExpansionMenuCategory[MAXPLAYERS + 1];

bool g_bEvericeSpawnBusy = false;
bool g_bEvericeIntegrationChecked = false;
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
// Static Common gender pools for Random Male / Random Female. They reuse the
// models already present in the original Common Male/Female menus.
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

// Static Extended Common pools that mirror the existing Extended Common menus.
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

// Static Special Population pools. These fixed model lists are used only by
// the spawn menus below and never touch an external Population data source.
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

// ClientMenu ports are implemented natively in SourceMod.
#define KIRIN_NATIVE_ADMIN_FILE "configs/kirin_menu_admins.txt"
bool  g_bKirinNativeAdminApplied[MAXPLAYERS + 1];
bool  g_bKirinFlyEnabled[MAXPLAYERS + 1];
int   g_iKirinBashMode[MAXPLAYERS + 1]; // 0=normal, 1=disabled, 2=push-only
float g_fKirinBashDamageWindow[MAXPLAYERS + 1];

// Map/environment themed model pools used by Common Plus.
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


public int Handler_MapsAction(Menu menu, MenuAction action, int client, int item);
public int Handler_MapsMain(Menu menu, MenuAction action, int client, int item);
public int Handler_L4D2Campaigns(Menu menu, MenuAction action, int client, int item);
public int Handler_L4D1Campaigns(Menu menu, MenuAction action, int client, int item);

// Forward Declaration (Guna public)
public void LoadAllInfectedConfigs();
public bool IsValidInfected(const char[] name);
void KirinCommands_LoadMovementConfig();
bool KirinCommands_TryMovementAlias(int client, const char[] chatText);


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

bool g_bKirinUncommonRuntimeSeen;
float g_fKirinUncommonNextRecovery;
int g_iKirinUncommonRecoveryAttempts;

char g_sKirinUncommonModels[][] =
{
    "models/kirin_uncommon/arsonist/ku_arsonist.mdl",
    "models/kirin_uncommon/cultist/ku_cultist.mdl",
    "models/kirin_uncommon/corpse_eater/ku_corpse_eater.mdl",
    "models/kirin_uncommon/kamikaze/ku_kamikaze.mdl",
    "models/kirin_uncommon/paramedic/ku_paramedic.mdl",
    "models/kirin_uncommon/park_ranger/ku_park_ranger.mdl",
    "models/kirin_uncommon/prisoner/ku_prisoner.mdl",
    "models/kirin_uncommon/scientist/ku_scientist.mdl",
    "models/kirin_uncommon/sewer_worker/ku_sewer_worker.mdl",
    "models/kirin_uncommon/soldier/ku_soldier.mdl"
};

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

// ============================================================================
// TYPE DECLARATIONS MOVED FROM LOWER SECTIONS
// ============================================================================


// ============================================================================
