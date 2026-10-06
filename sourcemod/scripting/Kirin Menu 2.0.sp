// Kirin Menu - modular source (one plugin).
// All original global state, constants and menu definitions are kept here.
// Gameplay, action handlers, hooks, timers and backend helpers: kirin_runtime.inc.
// Compile this .sp only; install only the resulting Kirin_Menu.smx.

#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <multicolors>
#include <sdktools>
#include <sdkhooks>
#include <float>
#include <left4dhooks>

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
// PLUGIN INFO
// ============================================================================
public Plugin myinfo =
{
    name = "[SPM] Spawn Menu Master",
    author = "Kirin & Gemini AI",
    description = "Script Khas Untuk Menu - v16 Stable + v17 SuperTank100 Merge",
    version = "73.68.30.22.5.7.0.40.12.2"
};

// ============================================================================
// KIRIN MENU SOURCE LAYOUT - FULL REORGANIZATION
// Reorganized full-source layout only:
//   1. Variable / config / state / type declarations
//   2. Main menu / submenus / menu handlers
//   3. Runtime logic / commands / events / hooks
//   4. Helpers / utilities / integrations / legacy appendix
// No gameplay behavior is intentionally changed by this structural pass.
// Safezone Marks and Special52 are embedded in this source and produce no
// additional runtime plugin.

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

// ============================================================================
// EVENT SETTINGS: CUSTOM GASCan FIRE
// Colored gascan-style fire volume. Damage is handled by SourceMod so Team 2
// and Team 3 can be targeted consistently; env_fire is visual-only.
// ============================================================================
#define KIRIN_GAS_FIRE_MAX_ACTIVE 16
#define KIRIN_GAS_FIRE_VISUALS 8
#define KIRIN_GAS_FIRE_TARGET_BOTH 0
#define KIRIN_GAS_FIRE_TARGET_TEAM2 2
#define KIRIN_GAS_FIRE_TARGET_TEAM3 3

float g_vGasFireSavedPos[3];
bool  g_bGasFireHasSavedPos = false;
bool  g_bGasFireAutoSpawnOnSet = false;
int   g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH;
int   g_iGasFirePreset = 0;
float g_fGasFireRadius = 150.0;
float g_fGasFireHeight = 100.0;
float g_fGasFireDuration = 15.0;
float g_fGasFireDamage = 5.0;

bool  g_bGasFireActive[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_vGasFireCenter[KIRIN_GAS_FIRE_MAX_ACTIVE][3];
float g_fGasFireSlotRadius[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotHeight[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotDamage[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotExpireAt[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireSlotCreatedAt[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireNextDamage[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireNextVisual[KIRIN_GAS_FIRE_MAX_ACTIVE];
float g_fGasFireNextSpecial[KIRIN_GAS_FIRE_MAX_ACTIVE];
int   g_iGasFireSlotPreset[KIRIN_GAS_FIRE_MAX_ACTIVE];
int   g_iGasFireSlotTargetMode[KIRIN_GAS_FIRE_MAX_ACTIVE];
int   g_iGasFireVisualRef[KIRIN_GAS_FIRE_MAX_ACTIVE][KIRIN_GAS_FIRE_VISUALS];
float g_fGasFireExposure[KIRIN_GAS_FIRE_MAX_ACTIVE][MAXPLAYERS + 1];
int   g_iGasFireLastSlot[MAXPLAYERS + 1];

// ============================================================================
// EVENT SETTINGS: DEFAULT SMOKER SMOKE + DAMAGE ZONE
// Visual stays the stock L4D2 smoker_smokecloud particle (no density/color
// variants). Gameplay damage is handled by SourceMod in a cylinder so Team 2
// and Team 3 can be targeted consistently, similar to Gascan Fire.
// ============================================================================
#define KIRIN_SMOKER_SMOKE_MAX_ACTIVE 16
#define KIRIN_SMOKER_SMOKE_PARTICLE "smoker_smokecloud"
#define KIRIN_SMOKE_TARGET_BOTH 0
#define KIRIN_SMOKE_TARGET_TEAM2 2
#define KIRIN_SMOKE_TARGET_TEAM3 3

float g_vSmokerSmokeSavedPos[3];
bool  g_bSmokerSmokeHasSavedPos = false;
bool  g_bSmokerSmokeAutoSpawnOnSet = false;
int   g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH;
float g_fSmokerSmokeDamage = 3.0;
float g_fSmokerSmokeRadius = 180.0;
float g_fSmokerSmokeHeight = 140.0;
float g_fSmokerSmokeDuration = 20.0;
float g_fSmokerSmokeTick = 1.0;

bool  g_bSmokerSmokeActive[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
int   g_iSmokerSmokeEntityRef[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeCreatedAt[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_vSmokerSmokeCenter[KIRIN_SMOKER_SMOKE_MAX_ACTIVE][3];
float g_fSmokerSmokeSlotDamage[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotRadius[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotHeight[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotExpireAt[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotTick[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeNextDamage[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
int   g_iSmokerSmokeSlotTargetMode[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
int   g_iSmokerSmokeLastSlot[MAXPLAYERS + 1];

// ============================================================================
// EVENT SETTINGS: SPITTER ACID ZONE
// Uses the stock L4D2 spitter_areaofdenial particle as visual only.
// Gameplay damage is handled by SourceMod so Team 2 / Team 3 / Both can be
// targeted consistently without relying on the stock Spitter ownership rules.
// Drop Spit remains a separate original projectile action in Event Settings.
// ============================================================================
#define KIRIN_SPITTER_ACID_MAX_ACTIVE 16
#define KIRIN_SPITTER_ACID_PARTICLE "spitter_areaofdenial"
#define KIRIN_ACID_TARGET_BOTH 0
#define KIRIN_ACID_TARGET_TEAM2 2
#define KIRIN_ACID_TARGET_TEAM3 3

// Persistent Event Effects data: one folder, three files.
#define KIRIN_EVENT_EFFECTS_DATA_DIR      "data/kirin/event_effects"
#define KIRIN_EVENT_GAS_FIRE_DATA_FILE    "data/kirin/event_effects/gascan_fire.cfg"
#define KIRIN_EVENT_SMOKER_DATA_FILE      "data/kirin/event_effects/smoker_smoke.cfg"
#define KIRIN_EVENT_SPITTER_DATA_FILE     "data/kirin/event_effects/spitter_acid.cfg"

float g_vSpitterAcidSavedPos[3];
bool  g_bSpitterAcidHasSavedPos = false;
bool  g_bSpitterAcidAutoSpawnOnSet = false;
int   g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH;
float g_fSpitterAcidDamage = 4.0;
float g_fSpitterAcidRadius = 170.0;
float g_fSpitterAcidHeight = 90.0;
float g_fSpitterAcidDuration = 12.0;
float g_fSpitterAcidTick = 0.50;

bool  g_bSpitterAcidActive[KIRIN_SPITTER_ACID_MAX_ACTIVE];
int   g_iSpitterAcidEntityRef[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidCreatedAt[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_vSpitterAcidCenter[KIRIN_SPITTER_ACID_MAX_ACTIVE][3];
float g_fSpitterAcidSlotDamage[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotRadius[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotHeight[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotExpireAt[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotTick[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidNextDamage[KIRIN_SPITTER_ACID_MAX_ACTIVE];
int   g_iSpitterAcidSlotTargetMode[KIRIN_SPITTER_ACID_MAX_ACTIVE];
int   g_iSpitterAcidLastSlot[MAXPLAYERS + 1];

// v0.40.8 PERFORMANCE SLEEP
// Heavy workers do not exist while their feature is OFF. Menus/config/logic
// remain intact; the worker is created lazily when the feature is used.
Handle g_hGascanFireRuntimeTimer = null;
Handle g_hSmokerSmokeRuntimeTimer = null;
Handle g_hSpitterAcidRuntimeTimer = null;
Handle g_hSafezoneCheckRuntimeTimer = null;
Handle g_hSafezoneVisualRuntimeTimer = null;
Handle g_hSafezoneHealRuntimeTimer = null;
Handle g_hKirinDisplayRuntimeTimer = null;
bool g_bSafezoneRuntimeAwake = false;
bool g_bSafezoneEventsHooked = false;
bool g_bKirinDamageRuntimeActive = false;
bool g_bKirinDamageEventsHooked = false;

float g_vSafeZoneCenter[3];
bool  g_bSafeZoneActive = false;
bool  g_bSafezoneHasStoredCenter = false;
// g_iSafezoneMode remains the legacy/primary core ID exposed through the
// v2 public API. The two masks below are the authoritative multi-core state.
int   g_iSafezoneMode = 0;
int   g_iSafezoneCoreMaskA = 0; // modes 1-16 -> bits 0-15
int   g_iSafezoneCoreMaskB = 0; // modes 17-35 -> bits 0-18 (26 remains reserved)
float g_fSafezoneEffectCooldown[MAXPLAYERS + 1];
bool  g_bSafezoneFrozen[MAXPLAYERS + 1];
bool  g_bSafezoneSlowed[MAXPLAYERS + 1];
float g_fSafezonePreviousSpeed[MAXPLAYERS + 1];
int   g_iSafezonePreviousMoveType[MAXPLAYERS + 1];
int   g_iBeamSprite;
int   g_iFireSprite;
bool g_bDirectorActive = true;

// Safezone 2.0 supports up to five Core Effects at once while preserving
// g_iSafezoneMode as a backward-compatible primary core for old snapshots/API.
// Optional Offensive/Defensive/Support layers continue to stack independently.
#define SAFEZONE_DEFAULT_RADIUS   92.0
#define SAFEZONE_DEFAULT_HEIGHT 500.0
#define SAFEZONE_MIN_RADIUS       92.0
#define SAFEZONE_MAX_RADIUS     2000.0
#define SAFEZONE_ENTITY_LIMIT     2049

// Stable public API used by the external mark/random module. Keep the numeric
// mode IDs stable so saved per-map data survives future Kirin Menu updates.
#define KIRIN_SAFEZONE_API_VERSION 2
#define SAFEZONE_CORE_MAX_MODE    35
#define SAFEZONE_MULTI_CORE_MAX    5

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

// Core Effect v1.0 expansion state (C11-C25 and C27-C35; C26 intentionally
// reserved because it was not selected). These values are runtime-only. The
// external module persists the selected configuration and restores it through
// the guarded public API.
float g_fSafezoneCoreNextPulse = 0.0;       // Explosive Pulse cooldown
float g_fSafezoneCoreNextChain = 0.0;       // Chain Lightning cooldown (separate for multi-core)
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

// Multi-core v2 unique runtime state. These arrays keep formerly overlapping
// cores independent from Push/Weakness/Recovery and from Special Presets.
int   g_iSafezoneCoreCorrosionStacks[SAFEZONE_ENTITY_LIMIT];
float g_fSafezoneCoreCorrosionLast[SAFEZONE_ENTITY_LIMIT];
int   g_iSafezoneCoreVulnerabilityHits[SAFEZONE_ENTITY_LIMIT];
float g_fSafezoneCoreCommonPurgeAt[SAFEZONE_ENTITY_LIMIT];
float g_fSafezoneCoreStaggerReady[SAFEZONE_ENTITY_LIMIT];
float g_fSafezoneCoreVomitReady[SAFEZONE_ENTITY_LIMIT];

// Special Safezone expansion 17-55. These are complete presets/state machines,
// not additional Core Effect IDs. Similar ideas from 1-16 were deliberately
// reshaped (caravan handoff, priority triage, multi-node routes, outer patrol)
// so the menu does not contain duplicate behavior under a different name.
#define SAFEZONE_SPECIAL_MAX_PRESET 55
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


// Mark / Auto / Random is an internal compile-time module again. There is no
// second .smx and therefore no optional-native/load-order failure path.
// ============================================================================
// EMBEDDED MODULE: SAFEZONE MARKS / AUTO / RANDOM
// ============================================================================
// Kirin Safezone Marks / Auto / Random - internal module.
// v0.33: all embedded Safezone menus remember their last opened page per client.
// This file is compiled into Kirin Menu and never becomes a second plugin.
#define MAX_SAFEZONE_MARKS 64
#define SAFEZONE_DATA_DIR "data/kirin/safezone_marks"
#define REQUIRED_CORE_API KIRIN_SAFEZONE_API_VERSION

enum SafezoneField
{
    Field_X = 0,
    Field_Y,
    Field_Z,
    Field_Core,
    Field_Preset,
    Field_Effects,
    Field_Radius,
    Field_Height,
    Field_Duration,
    Field_Integrity,
    Field_Visual,
    Field_Flags,
    Field_WindYaw,
    Field_CoreMaskA,
    Field_CoreMaskB,
    SafezoneField_Count
};

enum RandomType
{
    Random_CoreOnly = 0,
    Random_SpecialPreset,
    Random_Full
};

enum RandomProfile
{
    Profile_Balanced = 0,
    Profile_Support,
    Profile_Chaos
};

int g_Marks[MAX_SAFEZONE_MARKS][SafezoneField_Count];
int g_iMarkCount;
int g_Preview[SafezoneField_Count];
int g_iPreviewMark = -1;
bool g_bPreviewValid;

int g_LastRandom[SafezoneField_Count];
int g_iLastRandomMark = -1;
bool g_bLastRandomValid;

int g_iRandomType = view_as<int>(Random_Full);
int g_iRandomProfile = view_as<int>(Profile_Balanced);
int g_iAutoMode; // 0 OFF, 1 Mark #1, 2 Random saved mark
float g_fAutoDelay = 3.0;
int g_iMapSerial;
bool g_bAutoScheduled;
Handle g_hAutoTimer;
int g_iAutoRetries;
char g_sCurrentMap[64];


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
// Survivor BOT flashlight state is owned by patched Flashlight.sp through
// l4d_flashlight_bots. Kirin Menu only toggles that master cvar; it no longer
// schedules per-spawn command storms or owns a duplicate state variable.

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
KeyValues g_kvMovement = null; // Dedicated Movement command slot (never routed to zombie spawn).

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

// -----------------------------------------------------------------------------
// INTEGRATION STABILITY REGISTRY
// One source of truth for fragile Kirin All / Kirin Crash VScript bridges.
// Stability Guard v2 also protects every known SP->VPK runtime frontend and
// centralizes live SP->SP command/native/CVar checks.
// Menus call the legacy wrapper names, but those wrappers now route here.
// This prevents a future menu rework from silently falling back to FileExists()
// only and turning a working integration white/MISSING.
// -----------------------------------------------------------------------------
enum KirinIntegrationId
{
    KirinIntegration_GnomeTurret = 0,
    KirinIntegration_TurretCore,
    KirinIntegration_SuperShove,
    KirinIntegration_UndeadSurvivors,
    KirinIntegration_CrashTurret,
    KirinIntegration_SelfieCamera,
    KirinIntegration_Count
};

enum KirinIntegrationState
{
    KirinIntegrationState_Unknown = 0,
    KirinIntegrationState_Missing,
    KirinIntegrationState_File,
    KirinIntegrationState_Runtime
};

KirinIntegrationState g_eKirinIntegrationState[KirinIntegration_Count];
float g_fKirinIntegrationNextProbe[KirinIntegration_Count];
int g_iKirinIntegrationIncludeAttempts[KirinIntegration_Count];

// Additional runtime latches for VPK integrations whose lifecycle is owned by
// another addon. Once a UNIQUE runtime signature is seen on the current map,
// Kirin Menu keeps that integration READY until the next map. This prevents a
// one-frame / late-load probe failure from turning a working menu white.
enum KirinVpkGuardId
{
    KirinVpkGuard_EvericeSuperTanks = 0,
    KirinVpkGuard_CrazyJockeys,
    KirinVpkGuard_StrongUncommon,
    KirinVpkGuard_KirinCrashCore,
    KirinVpkGuard_CnCSuperweapons,
    KirinVpkGuard_GuardCat,
    KirinVpkGuard_RSCP,
    KirinVpkGuard_UniversalDownpour,
    KirinVpkGuard_GasPour,
    KirinVpkGuard_Count
};

bool g_bKirinVpkRuntimeSeen[KirinVpkGuard_Count];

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

enum SurvivorActionType
{
    Survivor_MaxHealth = 0,
    Survivor_Defib,
    Survivor_Respawn,
    Survivor_Freeze,
    Survivor_Hurt,
    Survivor_Revive
};
enum ActionType
{
    Action_Kill = 0,
    Action_Ignite,
    Action_Extinguish,
    Action_Stagger,
    Action_Vomit
};

#define SAFEZONE_CORE_CATEGORY_MAX 6



// -----------------------------------------------------------------------------
// World Events -> Airstrike Manager
// Bridge for Silver's L4D2 Airstrike plugin:
//   sm_strike          = original core menu
//   sm_strikes         = direct player/position strike command
//   sm_strike_triggers = original saved map trigger editor (optional module)
// Kirin only wraps these commands; Airstrike logic/config remains in the plugin.
// -----------------------------------------------------------------------------
int g_iKirinAirstrikeTargetUserId[MAXPLAYERS + 1];
int g_iKirinAirstrikeTargetType[MAXPLAYERS + 1];

// -----------------------------------------------------------------------------
// KIRIN CRASH BUNDLE ADD-ONS
// Kurochama Turret bridge (menu disabled), isolated Kirin Crash Turret and Selfie Camera controls.
// Gameplay remains inside each VScript. Kirin Menu is only the frontend.
// -----------------------------------------------------------------------------


char g_sKirinTurretEditFamily[MAXPLAYERS + 1][16];
char g_sKirinTurretEditKey[MAXPLAYERS + 1][24];


// ================= MENU BUILDERS / UI HELPERS =================


public Action Command_OpenMenu(int client, int args)
{
    if (!ValidMenuClient(client))
        return Plugin_Handled;
    ShowMainMenu(client);
    return Plugin_Handled;
}

void ShowMainMenu(int client)
{
    if (!ValidMenuClient(client))
        return;

    bool ready = CoreReady();
    char mapShort[16], autoShort[4], title[128];
    strcopy(mapShort, sizeof(mapShort), g_sCurrentMap[0] != '\0' ? g_sCurrentMap : "?");
    int mapCut = FindCharInString(mapShort, '_');
    if (mapCut != -1)
        mapShort[mapCut] = '\0';

    if (g_iAutoMode == 1)
        strcopy(autoShort, sizeof(autoShort), "1");
    else if (g_iAutoMode == 2)
        strcopy(autoShort, sizeof(autoShort), "R");
    else
        strcopy(autoShort, sizeof(autoShort), "0");

    Format(
        title,
        sizeof(title),
        "== Safezone Marks ==\nM:%d/64 | R:%.0f | A:%s | API:%s | %s",
        g_iMarkCount,
        g_fSafezoneRadius,
        autoShort,
        ready ? "OK" : "X",
        mapShort
    );

    Menu menu = new Menu(Handler_MainMenu);
    menu.SetTitle(title);
    menu.AddItem("create_mark", "Create Mark", ready && g_iMarkCount < MAX_SAFEZONE_MARKS ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("list", "Saved Marks", g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("auto_random", "Auto / Random");
    menu.AddItem("remove", "Remove Marks", g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reload", "Reload Data");
    if (!ready)
        menu.AddItem("core_missing", "Core API unavailable", ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowCreateMarkMenu(int client)
{
    bool ready = CoreReady();
    char title[160];
    Format(
        title,
        sizeof(title),
        "== Create Mark ==\nHere | Aim | %d/64 | API:%s | R%.0f",
        g_iMarkCount,
        ready ? "READY" : "MISSING",
        g_fSafezoneRadius
    );

    Menu menu = new Menu(Handler_CreateMarkMenu);
    menu.SetTitle(title);
    menu.AddItem("mark_here", "Mark Here", ready && IsPlayerAlive(client) && g_iMarkCount < MAX_SAFEZONE_MARKS ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("mark_aim", "Mark Aim", ready && IsPlayerAlive(client) && g_iMarkCount < MAX_SAFEZONE_MARKS ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowAutoRandomMenu(int client)
{
    bool ready = CoreReady();
    char autoName[32], title[192];
    GetAutoModeName(autoName, sizeof(autoName));
    Format(
        title,
        sizeof(title),
        "== Auto / Random ==\nAuto:%s | Marks:%d | API:%s | R%.0f | %s",
        autoName,
        g_iMarkCount,
        ready ? "READY" : "MISSING",
        g_fSafezoneRadius,
        g_sCurrentMap[0] != '\0' ? g_sCurrentMap : "unknown"
    );

    Menu menu = new Menu(Handler_AutoRandomMenu);
    menu.SetTitle(title);
    menu.AddItem("auto", "Auto Load");
    menu.AddItem("random", "Random Safezone", ready && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowMarkList(int client)
{
    Menu menu = new Menu(Handler_MarkList);
    char title[160];
    Format(title, sizeof(title), "== Saved Marks ==\n%d saved | Preview | Confirm | Core | R%.0f", g_iMarkCount, g_fSafezoneRadius);
    menu.SetTitle(title);

    char info[12], label[128], coreName[48];
    for (int index = 0; index < g_iMarkCount; index++)
    {
        IntToString(index, info, sizeof(info));
        SafezoneSnapshotGetCoreLabel(g_Marks[index], coreName, sizeof(coreName));

        Format(
            label,
            sizeof(label),
            "#%d | %.0f,%.0f,%.0f | %s",
            index + 1,
            SnapshotFloat(g_Marks[index], Field_X),
            SnapshotFloat(g_Marks[index], Field_Y),
            SnapshotFloat(g_Marks[index], Field_Z),
            coreName
        );
        menu.AddItem(info, label);
    }

    if (g_iMarkCount == 0)
        menu.AddItem("none", "No saved marks", ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowPreviewMenu(int client)
{
    Menu menu = new Menu(Handler_PreviewMenu);
    char title[192];
    if (g_bPreviewValid)
    {
        char coreName[48];
        SafezoneSnapshotGetCoreLabel(g_Preview, coreName, sizeof(coreName));
        Format(
            title,
            sizeof(title),
            "== Preview #%d ==\n%.0f,%.0f,%.0f | R%.0f | H%.0f | %s | P%d",
            g_iPreviewMark + 1,
            SnapshotFloat(g_Preview, Field_X),
            SnapshotFloat(g_Preview, Field_Y),
            SnapshotFloat(g_Preview, Field_Z),
            SnapshotFloat(g_Preview, Field_Radius),
            SnapshotFloat(g_Preview, Field_Height),
            coreName,
            g_Preview[Field_Preset]
        );
    }
    else
    {
        strcopy(title, sizeof(title), "== Preview Expired ==");
    }
    menu.SetTitle(title);
    menu.AddItem("activate", "Activate", g_bPreviewValid && CoreReady() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("preview_again", "Preview Again", g_bPreviewValid && CoreReady() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("cancel", "Back To Marks");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowRemoveMenu(int client)
{
    Menu menu = new Menu(Handler_RemoveMenu);
    char title[192];
    Format(
        title,
        sizeof(title),
        "== Remove Marks ==\n%d saved | %s | Nearest | Aim | Clear",
        g_iMarkCount,
        g_sCurrentMap[0] != '\0' ? g_sCurrentMap : "unknown"
    );
    menu.SetTitle(title);
    menu.AddItem("nearest", "Nearest", g_iMarkCount > 0 && IsPlayerAlive(client) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("aimed", "Aimed", g_iMarkCount > 0 && IsPlayerAlive(client) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("clear", "Clear All", g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowClearConfirm(int client)
{
    Menu menu = new Menu(Handler_ClearConfirm);
    menu.SetTitle("Clear all %d marks for %s?", g_iMarkCount, g_sCurrentMap);
    menu.AddItem("yes", "YES - Clear All");
    menu.AddItem("no", "NO - Cancel");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowAutoMenu(int client)
{
    char mode[32], label[96], title[192];
    GetAutoModeName(mode, sizeof(mode));
    Menu menu = new Menu(Handler_AutoMenu);
    Format(
        title,
        sizeof(title),
        "== Auto Load ==\nMode:%s | %.0fs | Marks:%d | %s | R%.0f",
        mode,
        g_fAutoDelay,
        g_iMarkCount,
        CoreReady() ? "READY" : "MISSING",
        g_fSafezoneRadius
    );
    menu.SetTitle(title);
    Format(label, sizeof(label), "Mode: %s", mode);
    menu.AddItem("mode", label);
    Format(label, sizeof(label), "Delay: %.0fs", g_fAutoDelay);
    menu.AddItem("delay", label);
    menu.AddItem("run", "Run Now", CoreReady() && g_iAutoMode > 0 && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowRandomMenu(int client)
{
    char type[48], profile[24], label[96], title[192];
    GetRandomTypeName(type, sizeof(type));
    GetRandomProfileName(profile, sizeof(profile));

    Menu menu = new Menu(Handler_RandomMenu);
    Format(
        title,
        sizeof(title),
        "== Random Safezone ==\n%s | %s | Marks:%d | %s | R%.0f",
        type,
        profile,
        g_iMarkCount,
        CoreReady() ? "READY" : "MISSING",
        g_fSafezoneRadius
    );
    menu.SetTitle(title);
    Format(label, sizeof(label), "Type: %s", type);
    menu.AddItem("type", label);
    Format(label, sizeof(label), "Profile: %s", profile);
    menu.AddItem("profile", label, g_iRandomType == view_as<int>(Random_SpecialPreset) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
    menu.AddItem("run", "Random Now", CoreReady() && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reroll", "Reroll", CoreReady() && g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("last", "Last Random Info", CoreReady() && g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void ShowRerollMenu(int client)
{
    Menu menu = new Menu(Handler_RerollMenu);
    menu.SetTitle("== Random Reroll ==\nLocation | Core | Effects | All | Last");
    menu.AddItem("location", "Location", g_bLastRandomValid && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("core", "Core", g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("effects", "Effects", g_bLastRandomValid ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("all", "Everything", g_bLastRandomValid && g_iMarkCount > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void SafezoneSpecialAddStatus(Menu menu, const char[] text)
{
    menu.AddItem("special_status", text, ITEMDRAW_DISABLED);
}

void SafezoneSpecialAddPresetControls(Menu menu)
{
    char status[128];
    float now = GetGameTime();
    float remaining = g_fSafezoneSpecialPhaseEnd - now;
    if (remaining < 0.0)
        remaining = 0.0;

    switch (g_iSafezonePreset)
    {
        case 17:
        {
            Format(status, sizeof(status), "%s | %.0fs", g_bSafezoneSpecialProtection ? "SIEGE" : "REPAIR", remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_phase", "Switch Siege / Repair Now");
        }
        case 18:
        {
            Format(status, sizeof(status), "Evacuation: %.1f / 20s", g_fSafezoneSpecialProgress);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_reset", "Reset Countdown");
        }
        case 19:
        {
            int carrier = GetClientOfUserId(g_iSafezoneFollowUserId);
            if (carrier > 0 && IsClientInGame(carrier))
                Format(status, sizeof(status), "Carrier: %N", carrier);
            else
                strcopy(status, sizeof(status), "Carrier: DROPPED");
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_claim", "Claim Caravan Carrier");
        }
        case 20:
        {
            Format(status, sizeof(status), "Lockdown: %.1f / 8s", g_fSafezoneSpecialProgress);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_purge", "Run Quarantine Purge Now");
        }
        case 21:
        {
            Format(status, sizeof(status), "Network node %d/%d", g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Activate Next Saved Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
            menu.AddItem("sp_reload_nodes", "Reload Nodes From Saved Marks");
        }
        case 22:
        {
            Format(status, sizeof(status), "Capture: %.0f%%", g_fSafezoneSpecialProgress);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_reset", "Reset Capture Progress");
        }
        case 23:
        {
            Format(status, sizeof(status), "Rescue charges: %d/%d", g_iSafezoneSpecialCharges, SAFEZONE_SPECIAL_RESCUE_CHARGES);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recharge", "Recharge Rescue Anchor");
        }
        case 24:
        {
            Format(status, sizeof(status), "Forge charge: %.0f%%", g_fSafezoneSpecialPower);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_forge", "Forge Supply Now", g_fSafezoneSpecialPower >= 100.0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 25:
        {
            Format(status, sizeof(status), "Layer: %s | %.0fs", g_iSafezoneSpecialPhase == 0 ? "OUTER" : "INNER", remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_layer", "Switch Shield Layer");
        }
        case 26:
        {
            Format(status, sizeof(status), "Ritual phase: %d/3 | %.0fs", g_iSafezoneSpecialPhase + 1, remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_ritual", "Run Current Ritual Phase");
        }
        case 27:
        {
            Format(status, sizeof(status), "Dynamic radius: %.0f", g_fSafezoneRadius);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recalc", "Recalculate Casualty Scale");
        }
        case 28:
        {
            Format(status, sizeof(status), "Recovery pool: %.0f/300", g_fSafezoneSpecialSharedPool);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_refill_pool", "Refill Shared Pool");
        }
        case 29:
        {
            Format(status, sizeof(status), "Boundary mines: %d/%d", g_iSafezoneSpecialCharges, SAFEZONE_SPECIAL_MINE_CHARGES);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recharge", "Recharge Mine Network");
        }
        case 30:
            SafezoneSpecialAddStatus(menu, "Tank/Witch contained; common/SI ignored");
        case 31:
        {
            Format(status, sizeof(status), "Silence: %.1f/8s | Node %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Advance Passage Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
            menu.AddItem("sp_reset", "Reset Silence Timer");
        }
        case 32:
        {
            Format(status, sizeof(status), "Storm move in %.0fs | Nodes %d", g_fSafezoneSpecialNextAction > now ? g_fSafezoneSpecialNextAction - now : 0.0, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_random_node", "Relocate Randomly Now", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 33:
        {
            Format(status, sizeof(status), "Checkpoint %.1f/10s | %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Advance Checkpoint", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 34:
        {
            Format(status, sizeof(status), "Powered node %d/%d", g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_transfer", "Transfer To Most Populated Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 35:
        {
            Format(status, sizeof(status), "Level %d/3 | Charge %.0f%% | Branch %d", g_iSafezoneSpecialUpgradeLevel, g_fSafezoneSpecialPower, g_iSafezoneSpecialUpgradeBranch);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_branch_heal", "Branch: Recovery");
            menu.AddItem("sp_branch_barrier", "Branch: Barrier");
            menu.AddItem("sp_branch_offense", "Branch: Offensive");
        }
        case 36:
            SafezoneSpecialAddStatus(menu, "Auto-targets lowest health ratio");
        case 37:
        {
            Format(status, sizeof(status), "Countering SI class: %d", g_iSafezoneSpecialCounterClass);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recalc", "Rescan Infected Classes");
        }
        case 38:
        {
            Format(status, sizeof(status), "Reserve: %.0f / %.0f", g_fSafezoneSpecialReserve, g_fSafezoneSpecialBaseIntegrity);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_refill_reserve", "Fill Reserve Bank");
        }
        case 39:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialSecondarySet ? "Point A + Point B active" : "Point B not set");
            menu.AddItem("sp_set_secondary", "Set Point B Here");
        }
        case 40:
        {
            int carrier = GetClientOfUserId(g_iSafezoneFollowUserId);
            if (carrier > 0 && IsClientInGame(carrier))
                Format(status, sizeof(status), "Beacon carrier: %N", carrier);
            else
                strcopy(status, sizeof(status), "Beacon: DROPPED");
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_claim", "Claim Beacon");
            menu.AddItem("sp_drop", "Drop Beacon");
        }
        case 41:
        {
            Format(status, sizeof(status), "Fallback: %s | Used: %s", g_bSafezoneSpecialFallbackSet ? "SET" : "EMPTY", g_bSafezoneSpecialFallbackUsed ? "YES" : "NO");
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_set_fallback", "Set Fallback Here");
            menu.AddItem("sp_reset_fallback", "Re-arm Fallback");
        }
        case 42:
        {
            Format(status, sizeof(status), "Finale stage: %d/3", g_iSafezoneSpecialFinaleStage);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_finale_stage", "Test / Advance Finale Stage");
        }
        case 43:
            SafezoneSpecialAddStatus(menu, "Patrol annulus: 72%-145% radius");
        case 44:
        {
            Format(status, sizeof(status), "Procession: %.1f/8s | Node %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_next", "Advance Procession", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 45:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialSecondarySet ? "Corridor start + end active" : "Corridor end not set");
            menu.AddItem("sp_set_secondary", "Set Corridor End Here");
        }
        case 46:
        {
            Format(status, sizeof(status), "Rest shield: %s | Peak %d", g_bSafezoneSpecialProtection ? "ON" : "WAITING", g_iSafezoneSpecialThreatPeak);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_horde_break", "Activate 15s Rest Shield");
        }
        case 47:
        {
            Format(status, sizeof(status), "Gate: %s | %.0fs", g_iSafezoneSpecialPhase == 0 ? "CLOSED" : "OPEN", remaining);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_gate", "Toggle Wave Gate");
        }
        case 48:
        {
            Format(status, sizeof(status), "Population %d | Radius %.0f", g_iSafezoneSpecialLastPopulation, g_fSafezoneRadius);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_recalc", "Recalculate Population");
        }
        case 49:
            SafezoneSpecialAddStatus(menu, "Warn + sprint support beyond 140% radius");
        case 50:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialRecallSet ? "Recall point: SET" : "Recall point: EMPTY");
            menu.AddItem("sp_save_recall", "Save Recall Point Here");
            menu.AddItem("sp_recall", "Recall Sanctuary", g_bSafezoneSpecialRecallSet ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 51:
        {
            Format(status, sizeof(status), "Expedition: %.1f/8s | Node %d/%d", g_fSafezoneSpecialProgress, g_iSafezoneSpecialNode + 1, g_iSafezoneSpecialNodeCount);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_random_unvisited", "Next Unvisited Node", g_iSafezoneSpecialNodeCount > 1 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 52:
        {
            Format(status, sizeof(status), "Map-aware profile ID: %d", g_iSafezoneSpecialPhase);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_map_scan", "Rescan Map Profile");
        }
        case 53:
        {
            Format(status, sizeof(status), "Obelisk charge: %.0f%%", g_fSafezoneSpecialPower);
            SafezoneSpecialAddStatus(menu, status);
            menu.AddItem("sp_obelisk", "Discharge Obelisk", g_fSafezoneSpecialPower >= 100.0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 54:
            SafezoneSpecialAddStatus(menu, "PHANTOM | NOTARGET | Damage Shield");
        case 55:
        {
            SafezoneSpecialAddStatus(menu, g_bSafezoneSpecialSecondarySet ? "Rift A + Rift B READY" : "Rift B not set");
            menu.AddItem("sp_set_secondary", "Set Rift B Here");
        }
    }
}

// ============================================================================
// BLOCK 2 - MAIN MENU / SUBMENUS / MENU HANDLERS
// ============================================================================
// -----------------------------------------------------------------------------
// 01. MAIN MENU
// -----------------------------------------------------------------------------

public Action Command_SPMMain(int client, int args) {
    Menu menu = new Menu(Handler_SPMMain);
    menu.SetTitle("== [KM] Kirin Menu ==");
    menu.AddItem("vote", "Admin Menu");
    menu.AddItem("spawn", "Infected Menu");

    menu.AddItem("warp_menu", "Warp Settings");
    menu.AddItem("survivor_actions", "Survivor Menu");
	menu.AddItem("guns", "Weapons Menu");
    menu.AddItem("maps", "Maps Menu");
    menu.AddItem("safezone", "Safezone Menu");
    menu.AddItem("woeve", "World Events");
    menu.AddItem("display_settings", "Display Menu");
    menu.AddItem("movement", "Movement Menu");
    // Builder bridge is intentionally fail-open. This menu item stays available
    // and forwards the command directly; diagnostics may still report whether
    // the external Builder plugin is loaded.
    menu.AddItem("builder_menu", "Builder Menu");
    menu.AddItem("map_control", "Map Control");
    menu.ExitButton = true;
    DisplayMenuRemembered(client, menu);
    return Plugin_Handled;
}

void Menu_KirinDiagnostics(int client)
{
    Menu menu = new Menu(Handler_KirinDiagnostics);
    menu.SetTitle("== Diagnostics / Scan ==");

    bool builderScanReady = KirinExternal_CommandReady("sm_kirinbuilder_scan");

    menu.AddItem("scan_menu", "Scan Kirin Menu");
    menu.AddItem(
        "scan_builder",
        builderScanReady ? "Scan Kirin Builder" : "Scan Kirin Builder [MISSING]",
        builderScanReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem("scan_both", "Scan Both");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 02. ADMIN MENU
// -----------------------------------------------------------------------------

void Menu_VoteSystem(int client) {
    Menu menu = new Menu(Handler_VoteSystem);
    menu.SetTitle("== [KM] Admin Menu ==");
    
    // Existing Admin Menu items are intentionally kept exactly as before.
    menu.AddItem("v_restart", "Vote Restart Campaign");
    menu.AddItem("v_return", "Vote Return to Lobby");
    menu.AddItem("kick_menu", "Kick Player");

    // v202.1.5: NEW-ONLY admin expansion.
    // Features that already exist in another Kirin menu are not duplicated here.
    menu.AddItem("admin_vote_manage", "Vote Management");
    menu.AddItem("admin_round", "Round / Match Admin");
    menu.AddItem("admin_server", "Server Admin");
    menu.AddItem("admin_cleanup", "Cleanup / Emergency");
    menu.AddItem("admin_manage_users", "Manage Admins / Ban");
    menu.AddItem("admin_diagnostics", "Diagnostics / Scan");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 02A. ADMIN MENU EXPANSION (v202.1.5 - NEW FEATURES ONLY)
// Existing functions in Survivor/Infected/Props/CVar/Map Control are not moved,
// removed or duplicated here.
// -----------------------------------------------------------------------------


void Menu_AdminVoteManagement(int client)
{
    Menu menu = new Menu(Handler_AdminVoteManagement);
    menu.SetTitle("== Admin: Vote Management ==");

    menu.AddItem("vote_change_map", "Vote Change Map");

    char cancelLabel[64];
    Format(cancelLabel, sizeof(cancelLabel), "Cancel Active SM Vote: %s", IsVoteInProgress() ? "ACTIVE" : "NONE");
    menu.AddItem(
        "vote_cancel_sm",
        cancelLabel,
        IsVoteInProgress() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminVoteMapList(int client)
{
    Menu menu = new Menu(Handler_AdminVoteMapList);
    menu.SetTitle("== Vote Change Map ==");

    for (int i = 0; i < sizeof(g_sOfficialMapCodes); i++)
    {
        menu.AddItem(g_sOfficialMapCodes[i], g_sOfficialMapNames[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminRoundManagement(int client)
{
    Menu menu = new Menu(Handler_AdminRoundManagement);
    menu.SetTitle("== Admin: Round / Match ==");

    bool versus = L4D_IsVersusMode();

    menu.AddItem("round_restart", "Restart Current Round");
    menu.AddItem(
        "round_survivor_win",
        "Force Survivor Win",
        versus ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem(
        "round_infected_win",
        "Force Infected Win",
        versus ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem(
        "round_swap_teams",
        "Swap Teams",
        versus ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    // "End Current Round" is intentionally skipped because its practical result
    // overlaps with existing Kill-All/Force-Infected-Win behavior.

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminPlayerStatus(int client)
{
    Menu menu = new Menu(Handler_AdminPlayerStatus);
    menu.SetTitle("== Admin: Player Status ==");

    int found = 0;
    char info[16];
    char label[160];
    char teamName[24];
    char roleName[48];

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i))
            continue;

        Admin_GetTeamName(i, teamName, sizeof(teamName));
        Admin_GetPlayerRoleName(i, roleName, sizeof(roleName));

        int hp = IsPlayerAlive(i) ? GetClientHealth(i) : 0;
        IntToString(GetClientUserId(i), info, sizeof(info));

        Format(
            label,
            sizeof(label),
            "%N [%s] | %s | %s | HP:%d",
            i,
            IsFakeClient(i) ? "BOT" : "HUMAN",
            teamName,
            IsPlayerAlive(i) ? "ALIVE" : "DEAD",
            hp
        );

        menu.AddItem(info, label);
        found++;
    }

    if (found == 0)
        menu.AddItem("none", "No players in game", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminPlayerStatusDetail(int client, int target)
{
    Menu menu = new Menu(Handler_AdminPlayerStatusDetail);

    char title[128];
    Format(title, sizeof(title), "== Player: %N ==", target);
    menu.SetTitle(title);

    char teamName[24];
    char roleName[48];
    char line[160];

    Admin_GetTeamName(target, teamName, sizeof(teamName));
    Admin_GetPlayerRoleName(target, roleName, sizeof(roleName));

    Format(line, sizeof(line), "Type: %s", IsFakeClient(target) ? "BOT" : "HUMAN");
    menu.AddItem("type", line, ITEMDRAW_DISABLED);

    Format(line, sizeof(line), "Team: %s", teamName);
    menu.AddItem("team", line, ITEMDRAW_DISABLED);

    Format(line, sizeof(line), "Role: %s", roleName);
    menu.AddItem("role", line, ITEMDRAW_DISABLED);

    Format(line, sizeof(line), "State: %s", IsPlayerAlive(target) ? "ALIVE" : "DEAD");
    menu.AddItem("state", line, ITEMDRAW_DISABLED);

    Format(line, sizeof(line), "Health: %d", IsPlayerAlive(target) ? GetClientHealth(target) : 0);
    menu.AddItem("health", line, ITEMDRAW_DISABLED);

    Format(line, sizeof(line), "Client Index: %d", target);
    menu.AddItem("index", line, ITEMDRAW_DISABLED);

    Format(line, sizeof(line), "UserID: %d", GetClientUserId(target));
    menu.AddItem("userid", line, ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminServer(int client)
{
    Menu menu = new Menu(Handler_AdminServer);
    menu.SetTitle("== Admin: Server ==");

    menu.AddItem("server_status", "Server Status");
    menu.AddItem("integration_overview", "Integration Overview");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminServerStatus(int client)
{
    Menu menu = new Menu(Handler_AdminServerStatus);
    menu.SetTitle("== Admin: Server Status ==");

    char map[64];
    char mode[64];
    char line[160];
    GetCurrentMap(map, sizeof(map));

    ConVar gameMode = FindConVar("mp_gamemode");
    if (gameMode != null)
        gameMode.GetString(mode, sizeof(mode));
    else
        strcopy(mode, sizeof(mode), "unknown");

    int humans = 0;
    int bots = 0;
    int survivors = 0;
    int infected = 0;
    int spectators = 0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i))
            continue;

        if (IsFakeClient(i)) bots++;
        else humans++;

        int team = GetClientTeam(i);
        if (team == 2) survivors++;
        else if (team == 3) infected++;
        else spectators++;
    }

    Format(line, sizeof(line), "Map: %s", map);
    menu.AddItem("map", line, ITEMDRAW_DISABLED);
    Format(line, sizeof(line), "Mode: %s", mode);
    menu.AddItem("mode", line, ITEMDRAW_DISABLED);
    Format(line, sizeof(line), "Humans: %d | Bots: %d", humans, bots);
    menu.AddItem("clients", line, ITEMDRAW_DISABLED);
    Format(line, sizeof(line), "Survivor: %d | Infected: %d | Spec: %d", survivors, infected, spectators);
    menu.AddItem("teams", line, ITEMDRAW_DISABLED);
    Format(line, sizeof(line), "Director Spawn: %s", g_bDirectorActive ? "ON" : "OFF");
    menu.AddItem("director", line, ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminIntegrationOverview(int client)
{
    Menu menu = new Menu(Handler_AdminIntegrationOverview);
    menu.SetTitle("== Admin: Integration Overview ==");

    // Admin_AddIntegrationStatus(menu, "Kirin Better", Integration_KirinBetterFilePresent()); // frontend hidden

    Admin_AddIntegrationStatus(menu, "Everice Super Tanks", Everice_IsLoaded());
    Admin_AddIntegrationStatus(menu, "Crazy Jockeys", CrazyJockey_IsLoaded());
    Admin_AddIntegrationStatus(menu, "Strong Uncommon", StrongUncommon_IsLoaded());
    Admin_AddIntegrationStatus(menu, "Playable Witch", PlayableWitch_IsLoaded());
    Admin_AddIntegrationStatus(menu, "Kirin Crash", KirinCrash_IsLoaded());
    Admin_AddIntegrationStatus(menu, "CnC Superweapons", EvericeCnC_IsLoaded());
    // Admin_AddIntegrationStatus(menu, "Gnome Turret", GnomeTurretIntegration_IsLoaded()); // Kurochama turret .bak
    // Admin_AddIntegrationStatus(menu, "Turret Core", TurretCoreIntegration_IsLoaded()); // Kurochama turret .bak
    Admin_AddIntegrationStatus(menu, "Super Shove", SuperShoveIntegration_IsLoaded());
    Admin_AddIntegrationStatus(menu, "Undead Survivors", UndeadSurvivorsIntegration_IsLoaded());
    Admin_AddIntegrationStatus(menu, "RSCP", RSCP_IsLoaded());
    Admin_AddIntegrationStatus(menu, "Universal Downpour", UniversalDownpour_IsLoaded());
    Admin_AddIntegrationStatus(menu, "Gas Pour", GasPour_IsLoaded());

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AdminCleanup(int client)
{
    Menu menu = new Menu(Handler_AdminCleanup);
    menu.SetTitle("== Admin: Cleanup / Emergency ==");

    // No duplicate "Clear All Infected", "Remove All Props" or Director Stop.
    menu.AddItem("cleanup_common", "Clear Common / Uncommon");
    menu.AddItem("cleanup_si", "Clear Special Infected");
    menu.AddItem("cleanup_witch", "Clear Witches");
    menu.AddItem("cleanup_loose_items", "Clear Loose Dropped Items");
    menu.AddItem("cleanup_temp", "Clear Temporary Effects");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 03. INFECTED / SPAWN / HORDE
// -----------------------------------------------------------------------------

void Menu_Spawn(int client) {
    Menu menu = new Menu(Handler_Cat);
    menu.SetTitle("== Infected Menu ==");

    // Core categories are kept together; management/integration items follow.
    menu.AddItem("infected_actions", "Infected Actions");
    menu.AddItem("spawn_plus", "Spawn Infected");
    menu.AddItem("special", "Special Infected");
    menu.AddItem("common", "Common Infected");
    menu.AddItem("uncommon", "Uncommon Infected");
    menu.AddItem("population_static", "Population Menu");

    bool crazyJockeyReady = CrazyJockey_IsLoaded();
    // Keep the frontend reachable while disconnected. The Super Tanks submenu
    // owns the explicit Check Integration action and unlocks itself on READY.
    menu.AddItem("everice_tanks", "Super Tanks");
    menu.AddItem("crazy_jockeys", "Crazy Jockeys", crazyJockeyReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.AddItem(
        "strong_uncommon",
        "Strong Uncommon",
        StrongUncommon_IsLoaded() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    menu.AddItem("mob", "Horde / Panic Events");
    menu.AddItem("gacha", "Gacha Menu");
    menu.AddItem("time_menu", "Time of Day");
    menu.AddItem("release_victim", "Release Victim");
    menu.AddItem("witch_aggro", "Witch Aggro Manager");

    bool greaterWitchReady = KirinExternal_CommandReady("sm_greaterwitch");
    menu.AddItem(
        "greater_witch",
        greaterWitchReady ? "Spawn Greater Witch" : "Spawn Greater Witch [MISSING]",
        greaterWitchReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem("human_tank", "Human Tank Control");

    menu.AddItem(
        "playable_witch",
        "Playable Witch",
        PlayableWitch_IsLoaded() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    // v0.28: infected-specific display/control entries moved here from Display/World Events.
    char infectedCameraLabel[64];
    ConVar cvarView = FindConVar("z_view_distance");
    bool infectedCameraOn = (cvarView != null && cvarView.FloatValue < 0.0);
    Format(infectedCameraLabel, sizeof(infectedCameraLabel), "Infected Camera: %s", infectedCameraOn ? "ON" : "OFF");
    menu.AddItem("infected_camera", infectedCameraLabel);

    char tankControlLabel[64];
    ConVar cvarTank = FindConVar("z_frustration");
    bool tankControlOn = (cvarTank != null && cvarTank.IntValue == 0);
    Format(tankControlLabel, sizeof(tankControlLabel), "Tank Control: %s", tankControlOn ? "ON" : "OFF");
    menu.AddItem("tank_control", tankControlLabel);

    bool mutantReady = KirinExternal_CommandReady("sm_mutantbomb") || KirinExternal_CommandReady("sm_mutants");
    menu.AddItem(
        "mutants",
        mutantReady ? "Mutant" : "Mutant [MISSING]",
        mutantReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinSpawnHub(int client)
{
    Menu menu = new Menu(Handler_KirinSpawnHub);
    menu.SetTitle("== Spawn Infected ==");

    menu.AddItem("quick", "Quick Spawn");
    menu.AddItem("random", "Random Spawn");
    menu.AddItem("special_plus", "Special Infected Plus");
    menu.AddItem("common_plus", "Common Plus");
    menu.AddItem("uncommon_plus", "Uncommon Plus");
    menu.AddItem("settings", "Spawn Settings");
    menu.AddItem("recent", "Recent Spawn / History");
    menu.AddItem(
        "repeat",
        "Repeat Last Spawn",
        g_iKirinSpawnHistoryCount[client] > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinQuickSpawn(int client)
{
    Menu menu = new Menu(Handler_KirinQuickSpawn);
    int amount = KirinSpawn_GetDefaultAmount(client);
    char label[64];

    menu.SetTitle("== Quick Spawn ==\nDefault Amount: %d", amount);
    menu.AddItem(
        "last",
        "Last Spawn",
        g_iKirinSpawnHistoryCount[client] > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem("random_si", "Random SI");
    menu.AddItem("random_boss", "Random Boss");
    menu.AddItem("random_common", "Random Common");
    menu.AddItem("random_uncommon", "Random Uncommon");
    Format(label, sizeof(label), "Mixed Horde x%d", amount);
    menu.AddItem("mixed_horde", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinRandomSpawn(int client)
{
    Menu menu = new Menu(Handler_KirinRandomSpawn);
    menu.SetTitle("== Random Spawn: Type ==");
    menu.AddItem("random_si", "Special Infected");
    menu.AddItem("random_boss", "Boss");
    menu.AddItem("random_common", "Common");
    menu.AddItem("random_uncommon", "Uncommon");
    menu.AddItem("mixed_horde", "Mixed Horde");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinRandomSpawnAmount(int client)
{
    Menu menu = new Menu(Handler_KirinRandomSpawnAmount);
    char label[48];
    int amount = KirinSpawn_GetDefaultAmount(client);

    menu.SetTitle("== Random Spawn: Amount ==");
    Format(label, sizeof(label), "Use Default (%d)", amount);
    menu.AddItem("default", label);
    menu.AddItem("1", "1");
    menu.AddItem("3", "3");
    menu.AddItem("5", "5");
    menu.AddItem("10", "10");
    menu.AddItem("20", "20");
    menu.AddItem("30", "30");
    menu.AddItem("50", "50");
    menu.AddItem("100", "100");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinSpecialPlus(int client)
{
    Menu menu = new Menu(Handler_KirinSpecialPlus);
    int amount = KirinSpawn_GetDefaultAmount(client);
    char label[64];

    menu.SetTitle("== Special Infected Plus ==");
    Format(label, sizeof(label), "Random SI x%d", amount);
    menu.AddItem("random_si", label);
    menu.AddItem("si_mix", "SI Mix (All 6)");
    Format(label, sizeof(label), "Random Boss x%d", amount);
    menu.AddItem("random_boss", label);
    menu.AddItem("boss_mix", "Boss Mix (Tank/Witch/Bride)");
    menu.AddItem("original", "Original Special Infected Menu");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCommonPlus(int client)
{
    Menu menu = new Menu(Handler_KirinCommonPlus);
    int amount = KirinSpawn_GetDefaultAmount(client);
    char label[64];

    menu.SetTitle("== Common Plus ==");
    menu.AddItem("male", "Male (Original)");
    menu.AddItem("female", "Female (Original)");
    Format(label, sizeof(label), "Random Male x%d", amount);
    menu.AddItem("random_male", label);
    Format(label, sizeof(label), "Random Female x%d", amount);
    menu.AddItem("random_female", label);
    menu.AddItem("occupation", "Occupation");
    menu.AddItem("environment", "Environment");
    menu.AddItem("extended", "Extended Common Models");
    Format(label, sizeof(label), "Random Type x%d", amount);
    menu.AddItem("random_type", label);
    Format(label, sizeof(label), "Mixed Common x%d", amount);
    menu.AddItem("mixed", label);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCommonOccupation(int client)
{
    Menu menu = new Menu(Handler_KirinCommonOccupation);
    menu.SetTitle("== Common: Occupation ==");
    menu.AddItem("common_police_male01", "Police");
    menu.AddItem("common_military_male01", "Military");
    menu.AddItem("common_worker_male01", "Worker");
    menu.AddItem("common_patient_male01", "Patient");
    menu.AddItem("common_surgeon_male01", "Surgeon");
    menu.AddItem("common_male_baggagehandler_01", "Baggage Handler");
    menu.AddItem("common_tsaagent_male01", "TSA Agent");
    menu.AddItem("common_male_pilot", "Pilot");
    menu.AddItem("common_male_roadcrew", "Roadcrew");
    menu.AddItem("common_male_fireman", "Fireman");
    menu.AddItem("common_male_sanitation", "Sanitation");
    menu.AddItem("common_male_burger_tank", "Burger Tank Staff");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCommonEnvironment(int client)
{
    Menu menu = new Menu(Handler_KirinCommonEnvironment);
    menu.SetTitle("== Common: Environment ==");
    menu.AddItem("airport", "Airport");
    menu.AddItem("hospital", "Hospital");
    menu.AddItem("rural", "Rural");
    menu.AddItem("swamp", "Swamp");
    menu.AddItem("city", "City");
    menu.AddItem("rain", "Rain / Storm");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinUncommonPlus(int client)
{
    Menu menu = new Menu(Handler_KirinUncommonPlus);
    int amount = KirinSpawn_GetDefaultAmount(client);
    char label[64];

    menu.SetTitle("== Uncommon Plus ==");
    menu.AddItem("l4d1", "L4D1 (Original)");
    menu.AddItem("l4d2", "L4D2 (Original)");
    Format(label, sizeof(label), "Random Type x%d", amount);
    menu.AddItem("random_type", label);
    Format(label, sizeof(label), "Mixed Uncommon x%d", amount);
    menu.AddItem("mixed", label);
    menu.AddItem("all", "Spawn One of Every Type");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_KirinPendingAmount(int client)
{
    Menu menu = new Menu(Handler_KirinPendingAmount);
    char label[64];
    int amount = KirinSpawn_GetDefaultAmount(client);

    menu.SetTitle("== Amount: %s ==", g_sKirinSpawnPendingName[client]);
    Format(label, sizeof(label), "Use Default (%d)", amount);
    menu.AddItem("default", label);
    menu.AddItem("1", "1");
    menu.AddItem("3", "3");
    menu.AddItem("5", "5");
    menu.AddItem("10", "10");
    menu.AddItem("20", "20");
    menu.AddItem("30", "30");
    menu.AddItem("50", "50");
    menu.AddItem("100", "100");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinSpawnSettings(int client)
{
    Menu menu = new Menu(Handler_KirinSpawnSettings);
    char spread[32], placement[32], label[80];
    KirinSpawn_GetSpreadLabel(client, spread, sizeof(spread));
    KirinSpawn_GetPlacementLabel(client, placement, sizeof(placement));

    menu.SetTitle("== Spawn Settings ==");
    Format(label, sizeof(label), "Default Amount: %d", KirinSpawn_GetDefaultAmount(client));
    menu.AddItem("amount", label);
    Format(label, sizeof(label), "Spread: %s", spread);
    menu.AddItem("spread", label);
    Format(label, sizeof(label), "Placement: %s", placement);
    menu.AddItem("placement", label);
    menu.AddItem("reset", "Reset Spawn Settings");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinSpawnDefaultAmount(int client)
{
    Menu menu = new Menu(Handler_KirinSpawnDefaultAmount);
    menu.SetTitle("== Default Spawn Amount ==");
    menu.AddItem("1", "1");
    menu.AddItem("3", "3");
    menu.AddItem("5", "5");
    menu.AddItem("10", "10");
    menu.AddItem("20", "20");
    menu.AddItem("30", "30");
    menu.AddItem("50", "50");
    menu.AddItem("100", "100");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinSpawnSpread(int client)
{
    Menu menu = new Menu(Handler_KirinSpawnSpread);
    menu.SetTitle("== Spawn Spread ==");
    menu.AddItem("tight", "Tight (±30)");
    menu.AddItem("normal", "Normal (±80) [Original]");
    menu.AddItem("wide", "Wide (±160)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinSpawnPlacement(int client)
{
    Menu menu = new Menu(Handler_KirinSpawnPlacement);
    menu.SetTitle("== Spawn Placement ==\nApplies to model/Common/Uncommon spawn");
    menu.AddItem("crosshair", "Crosshair [Original]");
    menu.AddItem("front", "In Front of Player");
    menu.AddItem("around", "Around Player");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinRecentSpawn(int client)
{
    Menu menu = new Menu(Handler_KirinRecentSpawn);
    menu.SetTitle("== Recent Spawn ==");

    if (g_iKirinSpawnHistoryCount[client] <= 0)
    {
        menu.AddItem("none", "No spawn history yet", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = 0; i < g_iKirinSpawnHistoryCount[client]; i++)
        {
            char info[8], label[112];
            IntToString(i, info, sizeof(info));
            Format(
                label,
                sizeof(label),
                "%d. %s x%d",
                i + 1,
                g_sKirinSpawnHistoryName[client][i],
                g_iKirinSpawnHistoryAmount[client][i]
            );
            menu.AddItem(info, label);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_Gacha(int client) {
    Menu menu = new Menu(Handler_Gacha);
    menu.SetTitle("== Gacha Selection ==");
    
    menu.AddItem("g_si", "Specials Gacha (SI)");
    menu.AddItem("g_boss", "Boss Gacha (Tank/Witch)");
    menu.AddItem("g_ci", "Infected Gacha (Mix)");
    
    menu.ExitBackButton = true; // Supaya boleh patah balik ke Category Spawn
    DisplayMenuRemembered(client, menu);
}

void Menu_InfectedPopulation(int client)
{
    Menu menu = new Menu(Handler_InfectedPopulation);
    menu.SetTitle("== Population Menu ==");
    menu.AddItem("special_pop", "Special Populations");
    menu.AddItem("extended_pop", "Extended Population");

    bool kirinUncommonReady = KirinUncommon_RuntimeReady(true);
    menu.AddItem("kirin_uncommon_pop", kirinUncommonReady ? "Kirin Population" : "Kirin Population [MISSING]");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinUncommonPopulation(int client)
{
    bool ready = KirinUncommon_RuntimeReady(true);
    bool autoRunning = false;
    bool autoKnown = ready && KirinUncommon_GetAutoRunning(autoRunning);
    char title[128], autoText[16];
    if (!ready) strcopy(autoText, sizeof(autoText), "WAIT");
    else if (!autoKnown) strcopy(autoText, sizeof(autoText), "UNKNOWN");
    else strcopy(autoText, sizeof(autoText), autoRunning ? "ON" : "OFF");
    FormatEx(title, sizeof(title), "== Kirin Uncommon Population ==\nVPK: %s | Auto: %s", ready ? "READY" : "MISSING", autoText);

    Menu menu = new Menu(Handler_KirinUncommonPopulation);
    menu.SetTitle(title);
    menu.AddItem("retry", "Load / Retry VPK");
    menu.AddItem("status", "Runtime Status", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("toggle", autoKnown && autoRunning ? "Auto Population: ON -> OFF" : "Auto Population: OFF -> ON", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reload", "Reload Settings", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reset_cycle", "Reset Rare Cycle", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("random", "Spawn Random", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("spawn_special", "Spawn Zombie Special (10)", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinUncommonSpecialSpawn(int client)
{
    bool ready = KirinUncommon_RuntimeReady(true);
    Menu menu = new Menu(Handler_KirinUncommonSpecialSpawn);
    menu.SetTitle("== Kirin Uncommon | Spawn Zombie Special ==\nPilih 1 daripada 10 jenis");
    menu.AddItem("arsonist", "1. Arsonist", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("cultist", "2. Cultist", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("corpse_eater", "3. Corpse Eater", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("kamikaze", "4. Kamikaze", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("paramedic", "5. Paramedic", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("park_ranger", "6. Park Ranger", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("prisoner", "7. Prisoner", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("scientist", "8. Scientist", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sewer_worker", "9. Sewer Worker", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("soldier", "10. Soldier", ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Names(int client) {
    Menu menu = new Menu(Handler_Name);
    menu.SetTitle("== Pilih Sub-Kategori ==");
    
    if (StrEqual(g_sCategory, "common")) {
        menu.AddItem("k_cm", "Common: Male");
        menu.AddItem("k_cf", "Common: Female");
        menu.AddItem("k_random_male", "Random Male");
        menu.AddItem("k_random_female", "Random Female");
    } 
    else if (StrEqual(g_sCategory, "uncommon")) {
        menu.AddItem("k_uc1", "Uncommon: L4D1");
        menu.AddItem("k_uc2", "Uncommon: L4D2");
    }
    else if (StrEqual(g_sCategory, "pop")) {
        menu.AddItem("k_pm", "Pop: Male");
        menu.AddItem("k_pf", "Pop: Female");
        menu.AddItem("k_random_pop_male", "Random Male");
        menu.AddItem("k_random_pop_female", "Random Female");
    }
    else {
        menu.AddItem("hunter", "Hunter");
        menu.AddItem("smoker", "Smoker");
        menu.AddItem("boomer", "Boomer");
        menu.AddItem("charger", "Charger");
        menu.AddItem("jockey", "Jockey");
        menu.AddItem("spitter", "Spitter");
        menu.AddItem("tank", "Tank");
        menu.AddItem("witch", "Witch");
        menu.AddItem("witch_bride", "Witch Bride");
    }
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- COMMON MALE ---
void Menu_SubCommonMale(int client) {
    Menu menu = new Menu(Handler_Final_Sub);
    menu.SetTitle("Jenis: Common Male");
    menu.AddItem("common_male01", "Male 01");
    menu.AddItem("common_male02", "Male 02");
    menu.AddItem("common_male_tshirt_cargos", "Tshirt Cargos");
    menu.AddItem("common_male_suit", "Suit");
    menu.AddItem("common_police_male01", "Police");
    menu.AddItem("common_military_male01", "Military");
    menu.AddItem("common_worker_male01", "Worker");
    menu.AddItem("common_patient_male01", "Patient");
    menu.AddItem("common_surgeon_male01", "Surgeon");
    menu.AddItem("common_patient_male01_l4d2", "Hospital Patient");
    menu.AddItem("common_male_baggagehandler_01", "Baggage 01");
    menu.AddItem("common_tsaagent_male01", "TSA Agent");
    menu.AddItem("common_male_pilot", "Pilot");
    menu.AddItem("common_male_rural01", "Rural");
    menu.AddItem("common_male_tankTop_overalls", "TankTop Overalls");
    menu.AddItem("common_male_formal", "Formal");
    menu.AddItem("common_male_tankTop_jeans", "TankTop Jeans");
    menu.AddItem("common_male_biker", "Biker");
    menu.AddItem("common_male_polo_jeans", "Polo");
    menu.AddItem("common_male_tshirt_cargos_swamp", "Swamp Cargos");
    menu.AddItem("common_male_tankTop_overalls_swamp", "Swamp TankTop");
    menu.AddItem("common_male_tankTop_jeans_rain", "TankTop Rain");
    menu.AddItem("common_male_roadcrew_rain", "Roadcrew Rain");
    menu.AddItem("common_male_baggagehandler_02", "Baggage 02");
    menu.AddItem("common_male_dressShirt_jeans", "Dress Shirt Jeans");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- COMMON FEMALE ---
void Menu_SubCommonFemale(int client) {
    Menu menu = new Menu(Handler_Final_Sub);
    menu.SetTitle("Jenis: Common Female");
    menu.AddItem("common_female01", "Female 01");
    menu.AddItem("common_female_nurse01", "Nurse");
    menu.AddItem("common_female_rural01", "Rural");
    menu.AddItem("common_female_tankTop_jeans", "TankTop Jeans");
    menu.AddItem("common_female_tshirt_skirt", "Tshirt Skirt");
    menu.AddItem("common_female_formal", "Formal");
    menu.AddItem("common_female_tshirt_skirt_swamp", "Swamp Tshirt");
    menu.AddItem("common_female_tankTop_jeans_rain", "TankTop Rain");
    menu.AddItem("common_female01_suit", "Suit");
    menu.AddItem("common_female_baggagehandler_01", "Baggage 01");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- UNCOMMON L4D2 ---
void Menu_SubUncommonL4D2(int client) {
    Menu menu = new Menu(Handler_Final_Sub);
    menu.SetTitle("Jenis: Uncommon L4D2");
    menu.AddItem("common_male_jimmy", "Jimmy Gibbs Jr");
    menu.AddItem("common_male_riot", "Riot Police");
    menu.AddItem("common_male_ceda", "CEDA Hazmat");
    menu.AddItem("common_male_clown", "Clown");
    menu.AddItem("common_male_mud", "Mudman");
    menu.AddItem("common_male_roadcrew", "Roadcrew");
    menu.AddItem("common_male_parachutist", "Parachutist");
    menu.AddItem("common_male_fallen_survivor", "Fallen Survivor L4D2");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- UNCOMMON L4D1 ---
void Menu_SubUncommonL4D1(int client) {
    Menu menu = new Menu(Handler_Final_Sub);
    menu.SetTitle("Jenis: Uncommon L4D1");
    menu.AddItem("common_male_fallen_survivor_l4d1", "Fallen Survivor L4D1");
    menu.AddItem("common_male_mud_l4d1", "Mudman L4D1");
    menu.AddItem("common_male_ceda_l4d1", "CEDA Hazmat L4D1");
    menu.AddItem("common_male_roadcrew_l4d1", "Roadcrew L4D1");
    menu.AddItem("common_male_riot_l4d1", "Riot Police L4D1");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- STATIC SPECIAL POPULATION: MALE ---
void Menu_SubPopMale(int client) {
    Menu menu = new Menu(Handler_Final_Sub);
    menu.SetTitle("Jenis: Pop Male");
    menu.AddItem("common_male_inmate", "Inmate");
    menu.AddItem("common_male_sanitation", "Sanitation");
    menu.AddItem("common_male_roadcrew02", "Roadcrew 02");
    menu.AddItem("common_worker_male_l4d2", "Worker 02");
    menu.AddItem("common_male_roadcrew_rain02", "Roadcrew Rain 02");
    menu.AddItem("common_male_hoodie", "Hoodie");
    menu.AddItem("common_military_male_l4d2", "Military L4D2");
    menu.AddItem("common_male_trackjacket", "Track Jacket");
    menu.AddItem("common_male_polo_generic", "Polo Generic");
    menu.AddItem("common_male_fireman", "Fireman L4D2");
    menu.AddItem("common_police_male_l4d2", "Police L4D2");
    menu.AddItem("common_male_militia", "Militia");
    menu.AddItem("common_male_fireman_l4d1", "Fireman L4D1");
    menu.AddItem("common_male_burger_tank", "Burger Tank");
    menu.AddItem("common_male_fisherman", "Fisherman");
    menu.AddItem("common_shadertest", "Shadertest");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- STATIC SPECIAL POPULATION: FEMALE ---
void Menu_SubPopFemale(int client) {
    Menu menu = new Menu(Handler_Final_Sub);
    menu.SetTitle("Jenis: Pop Female");
    menu.AddItem("common_female_hoodie", "Hoodie");
    menu.AddItem("common_female_biker", "Biker");
    menu.AddItem("common_female_polo", "Polo");
    menu.AddItem("common_female_polo_generic", "Polo Generic");
    menu.AddItem("common_female_burger_tank", "Burger Tank");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Amount(int client) {
    Menu menu = new Menu(Handler_Final);
    menu.SetTitle("== Jumlah: %s ==", g_sTargetName);

    // LOGIK: Kesan kalau target adalah Witch atau Witch Bride
    if (StrContains(g_sTargetName, "Witch", false) != -1) {
        // Kita bagi limit sampai 10 sebab Witch (termasuk Bride) boleh spawn banyak
        for (int i = 1; i <= 100; i++) {
            char s[8], lbl[64];
            IntToString(i, s, sizeof(s));
            Format(lbl, sizeof(lbl), "%d %s", i, g_sTargetName);
            menu.AddItem(s, lbl);
        }
    } 
    // LOGIK: Kalau SI lain (Hunter, Tank, etc.) - Ikut limit 3 yang kau nak
    else if (StrEqual(g_sCategory, "special")) {
        menu.AddItem("1", "1 Infected");
        menu.AddItem("2", "2 Infected");
        menu.AddItem("3", "3 Infected (Max SI)");
    } 
    // LOGIK: Kalau Common Infected (10-100)
    else {
        for (int i = 10; i <= 100; i += 10) {
            char s[8], lbl[16];
            IntToString(i, s, sizeof(s));
            Format(lbl, sizeof(lbl), "%d Infected", i);
            menu.AddItem(s, lbl);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void KirinHorde_AddToggleItem(Menu menu, const char[] info, const char[] name, KirinHordeEventMode mode)
{
    char label[96];
    Format(label, sizeof(label), "%s [%s]", name, g_eKirinHordeMode == mode ? "ON" : "OFF");
    menu.AddItem(info, label);
}

void Menu_Horde(int client)
{
    Menu menu = new Menu(Handler_Horde);

    char activeName[48];
    KirinHorde_GetModeName(g_eKirinHordeMode, activeName, sizeof(activeName));

    char cvarSource[64];
    if (Integration_KirinBetterFilePresent())
        strcopy(cvarSource, sizeof(cvarSource), "Kirin Better (untouched)");
    else
        strcopy(cvarSource, sizeof(cvarSource), "Current Server Values");

    char title[160];
    Format(
        title,
        sizeof(title),
        "== Horde Events ==\nActive: %s\nCVar: %s",
        activeName,
        cvarSource
    );
    menu.SetTitle(title);

    // One-shot panic remains available and never changes the active toggle mode.
    menu.AddItem("horde_once", "Horde Now (One Shot)");

    KirinHorde_AddToggleItem(menu, "panic_loop", "Panic Loop", KirinHorde_PanicLoop);
    KirinHorde_AddToggleItem(menu, "si_mix", "SI Mix", KirinHorde_SIMix);
    KirinHorde_AddToggleItem(menu, "boss_rush", "Boss Rush", KirinHorde_BossRush);
    KirinHorde_AddToggleItem(menu, "witch_party", "Witch Party", KirinHorde_WitchParty);
    KirinHorde_AddToggleItem(menu, "air_raid", "Air Raid", KirinHorde_AirRaid);
    KirinHorde_AddToggleItem(menu, "l4d1_classic", "L4D1 Classic", KirinHorde_L4D1Classic);
    KirinHorde_AddToggleItem(menu, "bodyguard", "Bodyguard", KirinHorde_Bodyguard);
    KirinHorde_AddToggleItem(menu, "chaos", "Chaos Rotation", KirinHorde_Chaos);

    menu.AddItem(
        "stop_all",
        g_eKirinHordeMode != KirinHorde_None ? "Stop Horde Event [ACTIVE]" : "Stop Horde Event [OFF]",
        g_eKirinHordeMode != KirinHorde_None ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- MENU UTAMA PILIH JANTINA ---
void Menu_ExtendedCommon(int client) {
    Menu menu = new Menu(Handler_ExtCommonNav);
    menu.SetTitle("== Extended Population ==");
    menu.AddItem("male",   "Male");
    menu.AddItem("female", "Female");
    menu.AddItem("random_male", "Random Male");
    menu.AddItem("random_female", "Random Female");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- MENU MALE SKIN ---
void Menu_ExtCommonMale(int client) {
    Menu menu = new Menu(Handler_ExtSpawnAction);
    menu.SetTitle("== Extended Population Male ==");
    menu.AddItem("common_military_male_l4d2", "Military");
    menu.AddItem("common_police_male_l4d2", "Police");
    menu.AddItem("common_male_inmate", "Inmate");
    menu.AddItem("common_male_hoodie", "Hoodie");
    menu.AddItem("common_male_tshirt_jeans", "Tshirt With Jeans");
    menu.AddItem("common_male_trackjacket", "Trackjacket");
    menu.AddItem("common_male_polo_generic", "Civilian Polo");
    menu.AddItem("common_male_roadcrew02", "Roadcrew (No Ear Prot)");
    menu.AddItem("common_worker_male_l4d2", "Worker");
    menu.AddItem("common_male_fireman", "L4D2 Firefighters");
    menu.AddItem("common_male_fireman_l4d1", "L4D1 Firefighters");
    menu.AddItem("common_male_fisherman", "Fishermen");
    menu.AddItem("common_male_sanitation", "Sanitation");
    menu.AddItem("common_male_burger_tank", "Male Burger Tank");
    menu.AddItem("common_male_militia", "Militia Members");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- MENU FEMALE SKIN ---
void Menu_ExtCommonFemale(int client) {
    Menu menu = new Menu(Handler_ExtSpawnAction);
    menu.SetTitle("== Extended Population Female ==");
    menu.AddItem("common_female_tshirt_jeans", "Tshirt With Jeans");
    menu.AddItem("common_female_biker", "Biker");
    menu.AddItem("common_female_burger_tank", "Burger Tank");
    menu.AddItem("common_female_hoodie", "Hoodie");
    menu.AddItem("common_female_polo", "Polo");
    menu.AddItem("common_female_polo_generic", "Polo Generic");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// 03B. EVERICE SUPER TANKS [SCRIPT] v8.0
// -----------------------------------------------------------------------------

void Menu_EvericeSuperTanks(int client)
{
    Everice_EnsureEmsDirectories();
    bool ready = g_bEvericeIntegrationChecked && Everice_IsLoaded();

    Menu menu = new Menu(Handler_EvericeSuperTanks);

    menu.SetTitle(ready ? "Supertank | Ready" : "Supertank | Not Ready");

    int access = ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;

    // Main structure: built-in classes, original Hidden trio, Custom,
    // random-by-ability, native/original, then Config and Integration.
    menu.AddItem("eve_common", "Common Tanks", access);
    menu.AddItem("eve_variant", "Variant Tanks", access);
    menu.AddItem("eve_overlord", "Overlord Tanks", access);
    menu.AddItem("eve_hidden", "Hidden Tank", access);
    menu.AddItem("eve_custom", "Custom Tanks", access);
    menu.AddItem("eve_random_ability", "Random Tank by Ability", access);
    menu.AddItem("eve_native_original", "Native / Original Tank", access);
    menu.AddItem("eve_config", "Config", access);

    char integrationLabel[64];
    Format(
        integrationLabel,
        sizeof(integrationLabel),
        "Check Integration [%s]",
        ready ? "READY" : "CONNECT"
    );
    menu.AddItem("eve_check", integrationLabel);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeHiddenTanks(int client)
{
    Menu menu = new Menu(Handler_EvericeHiddenTanks);
    menu.SetTitle("== Hidden Tank ==");

    // The three ORIGINAL Everice hidden tanks. VPK bridge v17 can force each
    // one for manual spawn while Random Hidden keeps the original SpecialTank RNG.
    menu.AddItem("authority", "Authority Tank");
    menu.AddItem("arcana", "Arcana Tank");
    menu.AddItem("everice", "Everice Tank");
    menu.AddItem("random", "Random Hidden Tank");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeRandomAbility(int client)
{
    Menu menu = new Menu(Handler_EvericeRandomAbility);
    menu.SetTitle("== Random Tank by Ability ==");

    menu.AddItem("rand_common", "Random Common Ability");
    menu.AddItem("rand_variant", "Random Variant Ability");
    menu.AddItem("rand_overlord", "Random Overlord Ability");
    menu.AddItem("rand_any", "Random Any Ability (No Custom)");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeNativeOriginal(int client)
{
    Menu menu = new Menu(Handler_EvericeNativeOriginal);
    menu.SetTitle("== Native / Original Tank ==");

    menu.AddItem("spawn_native", "Native Random Super Tank");
    menu.AddItem("spawn_original", "Original Tank (No Ability)");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}



void Menu_EvericeTankBrowser(int client)
{
    Menu menu = new Menu(Handler_EvericeTankBrowser);

    if (g_eEvericeTankCategory[client] == EvericeTankCat_Common)
        menu.SetTitle("== Everice Common Tanks ==\n31 base classes");
    else if (g_eEvericeTankCategory[client] == EvericeTankCat_Variant)
        menu.SetTitle("== Everice Variant Tanks ==\n31 variant classes");
    else
        menu.SetTitle("== Everice Overlord Tanks ==\n15 addon-implemented classes");

    for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
    {
        if (
            g_eEvericeTankCategory[client] == EvericeTankCat_Overlord &&
            !g_bEvericeOverlordSupported[i]
        )
        {
            continue;
        }

        char label[96];

        // v14: browser is a spawn picker, not an enable-state dashboard.
        // Keep only the Tank name here; enable/disable remains in Super Tank Config.
        if (g_eEvericeTankCategory[client] == EvericeTankCat_Common)
            strcopy(label, sizeof(label), g_sEvericeTankNames[i]);
        else if (g_eEvericeTankCategory[client] == EvericeTankCat_Variant)
            strcopy(label, sizeof(label), g_sEvericeVariantNames[i]);
        else
            strcopy(label, sizeof(label), g_sEvericeOverlordNames[i]);

        menu.AddItem(g_sEvericeTankIds[i], label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeTankActions(int client)
{
    char tankId[48];
    strcopy(
        tankId,
        sizeof(tankId),
        g_sEvericeSelectedTank[client]
    );

    int index = Everice_FindTankIndex(tankId);

    if (index == -1)
    {
        Menu_EvericeTankBrowser(client);
        return;
    }

    Menu menu = new Menu(Handler_EvericeTankActions);
    char actionLabel[112];

    if (g_eEvericeTankCategory[client] == EvericeTankCat_Common)
    {
        menu.SetTitle(
            "== Common: %s ==\nBase Everice class",
            g_sEvericeTankNames[index]
        );

        Format(
            actionLabel,
            sizeof(actionLabel),
            "Spawn Common: %s",
            g_sEvericeTankNames[index]
        );
        menu.AddItem("spawn_common", actionLabel);

        menu.AddItem(
            "spawn_rules",
            "Spawn Original Chances"
        );
    }
    else if (g_eEvericeTankCategory[client] == EvericeTankCat_Variant)
    {
        menu.SetTitle(
            "== Variant: %s ==\nBase: %s",
            g_sEvericeVariantNames[index],
            g_sEvericeTankNames[index]
        );

        Format(
            actionLabel,
            sizeof(actionLabel),
            "Spawn Variant: %s",
            g_sEvericeVariantNames[index]
        );
        menu.AddItem("spawn_variant", actionLabel);

        menu.AddItem(
            "spawn_rules",
            "Spawn Original Chances"
        );
    }
    else
    {
        menu.SetTitle(
            "== Overlord: %s ==\nBase: %s",
            g_sEvericeOverlordNames[index],
            g_sEvericeTankNames[index]
        );

        Format(
            actionLabel,
            sizeof(actionLabel),
            "Spawn Overlord: %s",
            g_sEvericeOverlordNames[index]
        );
        menu.AddItem("spawn_overlord", actionLabel);
    }

    menu.AddItem("ability_info", "Ability / Class Info");
    menu.AddItem("config_info", "Tank Config / Chances");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeTankConfigDetail(int client)
{
    char tankId[48];
    strcopy(
        tankId,
        sizeof(tankId),
        g_sEvericeSelectedTank[client]
    );

    int index = Everice_FindTankIndex(tankId);

    if (index == -1)
    {
        Menu_EvericeTankBrowser(client);
        return;
    }

    char enabled[16];
    char variantChanceText[32];
    char overlordChanceText[32];
    char fireImmune[16];
    char variantFireText[16];
    char finaleOnlyText[16];
    char health[32];
    char healthMultiplyText[32];
    char damage[32];

    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Enable",
        enabled,
        sizeof(enabled)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Variant_Chance",
        variantChanceText,
        sizeof(variantChanceText)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Overlord_Chance",
        overlordChanceText,
        sizeof(overlordChanceText)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Fire_Immune",
        fireImmune,
        sizeof(fireImmune)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Variant_Fire_Immune",
        variantFireText,
        sizeof(variantFireText)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Finale_Only",
        finaleOnlyText,
        sizeof(finaleOnlyText)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Base_Health",
        health,
        sizeof(health)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Health_Multiply",
        healthMultiplyText,
        sizeof(healthMultiplyText)
    );
    Everice_ReadSectionSetting(
        EVERICE_ST_TANK_CONFIG,
        tankId,
        "Base_Damage",
        damage,
        sizeof(damage)
    );

    Menu menu = new Menu(Handler_EvericeTankConfigDetail);

    menu.SetTitle(
        "== %s Config ==\nOriginal tank_setting.txt",
        g_sEvericeTankNames[index]
    );

    char label[112];

    Format(
        label,
        sizeof(label),
        "Enable: %s",
        StrEqual(enabled, "true", false) ? "ON" : "OFF"
    );
    menu.AddItem("cfg_enable", label);

    Format(
        label,
        sizeof(label),
        "Variant Chance: %s%% [select +10]",
        variantChanceText[0] != '\0' ? variantChanceText : "0"
    );
    menu.AddItem("cfg_variant", label);

    if (g_bEvericeOverlordSupported[index])
    {
        Format(
            label,
            sizeof(label),
            "Overlord Chance: %s%% [select +10]",
            overlordChanceText[0] != '\0' ? overlordChanceText : "0"
        );
        menu.AddItem("cfg_overlord", label);
    }
    else
    {
        menu.AddItem(
            "cfg_overlord",
            "Overlord Chance: N/A [no addon implementation]",
            ITEMDRAW_DISABLED
        );
    }

    Format(
        label,
        sizeof(label),
        "Fire Immune: %s",
        StrEqual(fireImmune, "true", false) ? "ON" : "OFF"
    );
    menu.AddItem("cfg_fire", label);

    Format(
        label,
        sizeof(label),
        "Variant Fire Immune: %s",
        StrEqual(variantFireText, "true", false) ? "ON" : "OFF"
    );
    menu.AddItem("cfg_vfire", label);

    Format(
        label,
        sizeof(label),
        "Finale Only: %s",
        StrEqual(finaleOnlyText, "true", false) ? "ON" : "OFF"
    );
    menu.AddItem("cfg_finale", label);

    Format(
        label,
        sizeof(label),
        "Base HP: %s | Health Multiply: %s",
        health[0] != '\0' ? health : "-",
        healthMultiplyText[0] != '\0' ? healthMultiplyText : "-"
    );
    menu.AddItem("info_hp", label, ITEMDRAW_DISABLED);

    Format(
        label,
        sizeof(label),
        "Base Damage: %s%%",
        damage[0] != '\0' ? damage : "-"
    );
    menu.AddItem("info_damage", label, ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeAbilityGuide(int client)
{
    Menu menu = new Menu(Handler_EvericeAbilityGuide);
    menu.SetTitle("== Everice Ability Guide ==\n31 base powers + variants");

    for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
        menu.AddItem(g_sEvericeTankIds[i], g_sEvericeTankNames[i]);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeConfig(int client)
{
    Menu menu = new Menu(Handler_EvericeConfig);

    menu.SetTitle(
        "== Everice Super Tank Config ==\nOriginal EMS files"
    );

    menu.AddItem("cfg_general", "General Settings");
    menu.AddItem("cfg_tanks", "Tank Enable / Disable");
    menu.AddItem("cfg_abilities", "Ability Guide");
    menu.AddItem("cfg_paths", "Config Paths / Apply Info");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeGeneralConfig(int client)
{
    Menu menu = new Menu(Handler_EvericeGeneralConfig);

    int disablePowers = Everice_GetGeneralInt("Disable_All_Powers", 0);
    int healthBar = Everice_GetGeneralInt("Tank_Health_Bar", 1);
    int rewardType = Everice_GetGeneralInt("Tank_Rewards_Type", 1);
    int spawner = Everice_GetGeneralInt("Tank_Spawner", 0);
    int notify = Everice_GetGeneralInt("Tank_Spawn_Notify", 3);
    int hidden = Everice_GetGeneralInt("Hidden_Tank_Enable", 1);
    int hiddenChance = Everice_GetGeneralInt("Hidden_Tank_Chance", 1);
    int hiddenVariantChance = Everice_GetGeneralInt("Hidden_Tank_Variant_Chance", 30);
    int hiddenHealth = Everice_GetGeneralInt("Hidden_Tank_Health", 4000);
    float hiddenHealthMultiply = Everice_GetGeneralFloat("Hidden_Tank_Health_Multiply", 0.0);
    int godmode = Everice_GetGeneralInt("Godmode", 0);
    int godbots = Everice_GetGeneralInt("Godmode_Bots", 0);
    int overlordLimit = Everice_GetGeneralInt("Overlord_Tank_Limit", 1);
    int hiddenLimit = Everice_GetGeneralInt("Hidden_Tank_Limit", 1);
    int hiddenRetryBlock = Everice_GetGeneralInt("No_Hidden_Tank_After_Restart_Times", 1);
    int customFiles = Everice_GetGeneralInt("Number_Custom_Tank_File", 5);

    char spawnMode[32];
    Everice_GetSpawnModeName(spawnMode, sizeof(spawnMode));

    char rewardName[48];
    Everice_GetRewardTypeName(rewardType, rewardName, sizeof(rewardName));

    menu.SetTitle(
        "== Super Tank General Config ==\nCustom files: %d",
        customFiles
    );

    char label[112];

    Format(label, sizeof(label), "Tank Powers: %s", disablePowers > 0 ? "OFF" : "ON");
    menu.AddItem("gen_powers", label);

    Format(label, sizeof(label), "Health Bar: %s", healthBar > 0 ? "ON" : "OFF");
    menu.AddItem("gen_healthbar", label);

    Format(label, sizeof(label), "Tank Reward Type: %d - %s", rewardType, rewardName);
    menu.AddItem("gen_reward", label);

    Format(label, sizeof(label), "Tank Spawner: %s", spawner > 0 ? "ON" : "OFF");
    menu.AddItem("gen_spawner", label);

    Format(label, sizeof(label), "Spawn Notify Level: %d", notify);
    menu.AddItem("gen_notify", label);

    Format(label, sizeof(label), "Hidden Tank: %s", hidden > 0 ? "ON" : "OFF");
    menu.AddItem("gen_hidden", label);

    Format(label, sizeof(label), "Hidden Chance: %d%%", hiddenChance);
    menu.AddItem("gen_hiddenchance", label);

    Format(label, sizeof(label), "Hidden Variant: %d%%", hiddenVariantChance);
    menu.AddItem("gen_hiddenvariant", label);

    Format(label, sizeof(label), "Hidden HP: %d", hiddenHealth);
    menu.AddItem("gen_hiddenhealth", label);

    Format(label, sizeof(label), "Hidden HP Mult: %.1f", hiddenHealthMultiply);
    menu.AddItem("gen_hiddenmult", label);

    Format(label, sizeof(label), "Spawn Mode: %s", spawnMode);
    menu.AddItem("gen_spawnmode", label);

    Format(label, sizeof(label), "Godmode: %s", godmode > 0 ? "ON" : "OFF");
    menu.AddItem("gen_godmode", label);

    Format(label, sizeof(label), "Godmode Bots: %s", godbots > 0 ? "ON" : "OFF");
    menu.AddItem("gen_godbots", label);

    Format(label, sizeof(label), "Overlord Limit: %d", overlordLimit);
    menu.AddItem("gen_overlordlimit", label);

    Format(label, sizeof(label), "Hidden Limit: %d", hiddenLimit);
    menu.AddItem("gen_hiddenlimit", label);

    Format(label, sizeof(label), "Hidden Retry Block: %d", hiddenRetryBlock);
    menu.AddItem("gen_hiddenretry", label);

    Format(label, sizeof(label), "Custom Tank Files: %d", customFiles);
    menu.AddItem("gen_customfiles", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeGeneralNumberEditor(int client, const char[] key)
{
    char settingName[64];
    bool isFloat;
    float minValue;
    float maxValue;
    float smallStep;
    float largeStep;
    float defaultValue;

    if (!Everice_GetGeneralNumericMeta(
        key,
        settingName,
        sizeof(settingName),
        isFloat,
        minValue,
        maxValue,
        smallStep,
        largeStep,
        defaultValue
    ))
    {
        Menu_EvericeGeneralConfig(client);
        return;
    }

    Menu menu = new Menu(Handler_EvericeGeneralNumberEditor);

    if (isFloat)
    {
        float current = Everice_GetGeneralFloat(key, defaultValue);
        menu.SetTitle(
            "== %s ==\nCurrent: %.1f",
            settingName,
            current
        );
    }
    else
    {
        int current = Everice_GetGeneralInt(key, RoundToNearest(defaultValue));
        menu.SetTitle(
            "== %s ==\nCurrent: %d",
            settingName,
            current
        );
    }

    char info[96];
    char label[64];

    Format(info, sizeof(info), "decsmall|%s", key);
    if (isFloat)
        Format(label, sizeof(label), "- %.1f", smallStep);
    else
        Format(label, sizeof(label), "- %d", RoundToNearest(smallStep));
    menu.AddItem(info, label);

    Format(info, sizeof(info), "incsmall|%s", key);
    if (isFloat)
        Format(label, sizeof(label), "+ %.1f", smallStep);
    else
        Format(label, sizeof(label), "+ %d", RoundToNearest(smallStep));
    menu.AddItem(info, label);

    Format(info, sizeof(info), "declarge|%s", key);
    if (isFloat)
        Format(label, sizeof(label), "- %.1f", largeStep);
    else
        Format(label, sizeof(label), "- %d", RoundToNearest(largeStep));
    menu.AddItem(info, label);

    Format(info, sizeof(info), "inclarge|%s", key);
    if (isFloat)
        Format(label, sizeof(label), "+ %.1f", largeStep);
    else
        Format(label, sizeof(label), "+ %d", RoundToNearest(largeStep));
    menu.AddItem(info, label);

    Format(info, sizeof(info), "reset|%s", key);
    if (isFloat)
        Format(label, sizeof(label), "Reset Default: %.1f", defaultValue);
    else
        Format(label, sizeof(label), "Reset Default: %d", RoundToNearest(defaultValue));
    menu.AddItem(info, label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeTankEnableConfig(int client)
{
    Menu menu = new Menu(Handler_EvericeTankEnableConfig);
    menu.SetTitle("== Everice Tank Enable / Disable ==");

    for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
    {
        char label[96];

        Format(
            label,
            sizeof(label),
            "%s: [%s]",
            g_sEvericeTankNames[i],
            Everice_IsTankConfigEnabled(g_sEvericeTankIds[i]) ? "ON" : "OFF"
        );

        menu.AddItem(g_sEvericeTankIds[i], label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeCustomTanks(int client)
{
    Menu menu = new Menu(Handler_EvericeCustomTanks);
    menu.SetTitle("== Custom Tanks ==");

    menu.AddItem("custom_common", "Common Customs");
    menu.AddItem("custom_variant", "Variant Customs");
    menu.AddItem("custom_overlord", "Overlord Customs");
    menu.AddItem("custom_legacy", "Legacy / Guide Mixes");
    menu.AddItem("custom_kirin", "Kirin Specials");
    menu.AddItem("custom_expansion", "Kirin Custom Expansion");
    menu.AddItem("custom_random", "Random Custom Tank");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeCustomTankBrowser(int client)
{
    Menu menu = new Menu(Handler_EvericeCustomTankBrowser);

    if (g_eEvericeCustomCategory[client] == EvericeCustomCat_Common)
        menu.SetTitle("== Custom: Common ==");
    else if (g_eEvericeCustomCategory[client] == EvericeCustomCat_Variant)
        menu.SetTitle("== Custom: Variant ==");
    else if (g_eEvericeCustomCategory[client] == EvericeCustomCat_Overlord)
        menu.SetTitle("== Custom: Overlord ==");
    else if (g_eEvericeCustomCategory[client] == EvericeCustomCat_LegacyMix)
        menu.SetTitle("== Custom: Legacy / Guide ==");
    else
        menu.SetTitle("== Custom: Kirin Specials ==");

    int fileCount = Everice_GetGeneralInt("Number_Custom_Tank_File", 6);
    if (fileCount < 6)
        fileCount = 6;
    else if (fileCount > 20)
        fileCount = 20;

    int count = 0;
    for (int i = 1; i <= fileCount; i++)
        count += Everice_AddCustomFileToMenuFiltered(menu, i, g_eEvericeCustomCategory[client]);

    if (count == 0)
        menu.AddItem("none", "(No Custom Tanks Found)", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}




// -----------------------------------------------------------------------------
// KIRIN v17 EXPANSION 81-100
// Kept under Custom so the v16 main-menu structure and original Hidden trio
// (Authority / Arcana / Everice via SpecialTank) remain unchanged.
// -----------------------------------------------------------------------------
void Menu_EvericeExpansionGroups(int client)
{
    Menu menu = new Menu(Handler_EvericeExpansionGroups);
    menu.SetTitle("== Kirin Custom Expansion ==");

    menu.AddItem("exp_common", "Control / Utility");
    menu.AddItem("exp_variant", "Assault / Curse");
    menu.AddItem("exp_overlord", "Heavy / Overlord Mix");
    menu.AddItem("exp_hidden", "Dark / Special Mix");
    menu.AddItem("exp_owner", "Lanz Magick");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeExpansionBrowser(int client)
{
    Menu menu = new Menu(Handler_EvericeExpansionBrowser);
    char category[24];
    Everice_GetExpansionCategoryName(
        g_eEvericeExpansionMenuCategory[client],
        category,
        sizeof(category)
    );

    char title[96];
    Format(title, sizeof(title), "== Custom: %s ==", category);
    menu.SetTitle(title);

    int count = 0;
    for (int i = 0; i < sizeof(g_sEvericeExpansionIds); i++)
    {
        if (g_eEvericeExpansionCategories[i] != g_eEvericeExpansionMenuCategory[client])
            continue;

        char label[96];
        Format(label, sizeof(label), "%s", g_sEvericeExpansionNames[i]);
        menu.AddItem(g_sEvericeExpansionIds[i], label);
        count++;
    }

    if (count == 0)
        menu.AddItem("none", "(No Custom Tanks)", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeExpansionActions(int client)
{
    int index = Everice_FindExpansionIndex(g_sEvericeSelectedTank[client]);
    if (index == -1)
    {
        Menu_EvericeExpansionGroups(client);
        return;
    }

    char category[24];
    Everice_GetExpansionCategoryName(g_eEvericeExpansionCategories[index], category, sizeof(category));

    Menu menu = new Menu(Handler_EvericeExpansionActions);
    menu.SetTitle("== %s ==\n%s", g_sEvericeExpansionNames[index], category);

    char label[112];
    Format(label, sizeof(label), "Spawn %s", g_sEvericeExpansionNames[index]);
    menu.AddItem("spawn_expansion", label);
    menu.AddItem("ability_info", "Ability / Class Info");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 03C. EVERICE CnC SUPERWEAPONS - KNOWN CONFIG INTEGRATION
// -----------------------------------------------------------------------------
// v73.68.24: same safe method as the Everice SuperTank menu.
// Kirin knows the exact original keys in ems/cncsuperweapons/modsetting.txt,
// edits only those keys, never resets them at startup, and never forces the
// original CnC addon/VScript lifecycle to reload.

void Menu_EvericeCnCWeapons(int client)
{
    if (!EvericeCnC_IsLoaded())
    {
        EvericeCnC_PrintIntegrationStatus(client);
        Menu_WorldEvents(client);
        return;
    }

    Menu menu = new Menu(Handler_EvericeCnCWeapons);
    menu.SetTitle("== CnC Superweapons ==");

    menu.AddItem("cnc_general", "General Settings");
    menu.AddItem("cnc_vacuum", "Vacuum Imploder");
    menu.AddItem("cnc_ion", "Ion Cannon");
    menu.AddItem("cnc_scud", "Scud Storm");
    menu.AddItem("cnc_cryo", "Cryoshot");
    menu.AddItem("cnc_lightning", "Lightning Storm");
    menu.AddItem("cnc_path", "Config Path");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeCnCGeneral(int client)
{
    Menu menu = new Menu(Handler_EvericeCnCGeneral);
    menu.SetTitle("== CnC General ==");

    bool hostOnly = EvericeCnC_GetInt("HostOnly", 1) > 0;
    int cooldown = EvericeCnC_GetInt("Weapon_Cooldown", 90);

    char label[96];
    Format(label, sizeof(label), "Host Only: [%s]", hostOnly ? "ON" : "OFF");
    menu.AddItem("toggle_host", label);

    Format(label, sizeof(label), "Weapon Cooldown: %d", cooldown);
    menu.AddItem("Weapon_Cooldown", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EvericeCnCWeaponConfig(int client)
{
    char weapon[32];
    strcopy(weapon, sizeof(weapon), g_sEvericeCnCSelectedWeapon[client]);

    if (weapon[0] == '\0')
    {
        Menu_EvericeCnCWeapons(client);
        return;
    }

    char weaponName[48];
    EvericeCnC_GetWeaponDisplayName(weapon, weaponName, sizeof(weaponName));

    Menu menu = new Menu(Handler_EvericeCnCWeaponConfig);

    char title[96];
    Format(title, sizeof(title), "== CnC: %s ==", weaponName);
    menu.SetTitle(title);

    char enableKey[64];
    Format(enableKey, sizeof(enableKey), "%s_enable", weapon);

    char label[128];
    Format(
        label,
        sizeof(label),
        "Enable: [%s]",
        EvericeCnC_GetInt(enableKey, 0) > 0 ? "ON" : "OFF"
    );
    menu.AddItem("toggle_enable", label);

    if (StrEqual(weapon, "Vacuum_imploder"))
    {
        EvericeCnC_AddNumericItem(menu, "Vacuum_imploder_interval", "Interval");
        EvericeCnC_AddNumericItem(menu, "Vacuum_imploder_damage", "Damage");
        EvericeCnC_AddNumericItem(menu, "Vacuum_imploder_radius", "Radius");
        EvericeCnC_AddNumericItem(menu, "Vacuum_imploder_damage_tick", "Damage Tick");
    }
    else if (StrEqual(weapon, "Ion_cannon"))
    {
        EvericeCnC_AddNumericItem(menu, "Ion_cannon_damage_radius", "Damage Radius");
        EvericeCnC_AddNumericItem(menu, "Ion_cannon_damage", "Damage");
    }
    else if (StrEqual(weapon, "Scud_storm"))
    {
        EvericeCnC_AddNumericItem(menu, "Scud_storm_radius", "Storm Radius");
        EvericeCnC_AddNumericItem(menu, "Scud_storm_damage", "Damage");
        EvericeCnC_AddNumericItem(menu, "Scud_storm_missiles", "Missiles");
        EvericeCnC_AddNumericItem(menu, "Scud_storm_missile_radius", "Missile Radius");
        EvericeCnC_AddNumericItem(menu, "Scud_storm_toxin_radius", "Toxin Radius");
        EvericeCnC_AddNumericItem(menu, "Scud_storm_toxin_damage", "Toxin Damage");
        EvericeCnC_AddNumericItem(menu, "Scud_storm_toxin_damage_interval", "Toxin Interval");
        EvericeCnC_AddNumericItem(menu, "Scud_storm_toxin_lifetime", "Toxin Lifetime");
    }
    else if (StrEqual(weapon, "Cryoshot"))
    {
        EvericeCnC_AddNumericItem(menu, "Cryoshot_radius", "Radius");
        EvericeCnC_AddNumericItem(menu, "Cryoshot_damage", "Damage");
        EvericeCnC_AddNumericItem(menu, "Cryoshot_lifetime", "Lifetime");
        EvericeCnC_AddNumericItem(menu, "Cryoshot_damage_interval", "Damage Interval");
    }
    else if (StrEqual(weapon, "Lightning_storm"))
    {
        EvericeCnC_AddNumericItem(menu, "Lightning_storm_radius", "Storm Radius");
        EvericeCnC_AddNumericItem(menu, "Lightning_storm_damage_radius", "Damage Radius");
        EvericeCnC_AddNumericItem(menu, "Lightning_storm_damage", "Damage");
        EvericeCnC_AddNumericItem(menu, "Lightning_storm_duration", "Duration");
        EvericeCnC_AddNumericItem(menu, "Lightning_storm_interval", "Interval");
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_EvericeCnCNumberEditor(int client)
{
    char key[64];
    strcopy(key, sizeof(key), g_sEvericeCnCSelectedKey[client]);

    char settingName[64];
    bool isFloat;
    float minValue;
    float maxValue;
    float smallStep;
    float largeStep;
    float defaultValue;

    if (!EvericeCnC_GetNumericMeta(
        key,
        settingName,
        sizeof(settingName),
        isFloat,
        minValue,
        maxValue,
        smallStep,
        largeStep,
        defaultValue
    ))
    {
        CPrintToChat(client, "{olive}[CnC]{default} {red}Setting tidak dikenali.");
        EvericeCnC_ReturnFromEditor(client);
        return;
    }

    float currentValue = isFloat
        ? EvericeCnC_GetFloat(key, defaultValue)
        : float(EvericeCnC_GetInt(key, RoundToNearest(defaultValue)));

    char current[32];
    EvericeCnC_FormatNumber(currentValue, isFloat, current, sizeof(current));

    Menu menu = new Menu(Handler_EvericeCnCNumberEditor);

    char title[128];
    Format(title, sizeof(title), "== %s ==\nCurrent: %s", settingName, current);
    menu.SetTitle(title);

    char label[64];
    EvericeCnC_FormatStepLabel("-", largeStep, isFloat, label, sizeof(label));
    menu.AddItem("sub_large", label);

    EvericeCnC_FormatStepLabel("-", smallStep, isFloat, label, sizeof(label));
    menu.AddItem("sub_small", label);

    menu.AddItem("reset", "Reset Default");

    EvericeCnC_FormatStepLabel("+", smallStep, isFloat, label, sizeof(label));
    menu.AddItem("add_small", label);

    EvericeCnC_FormatStepLabel("+", largeStep, isFloat, label, sizeof(label));
    menu.AddItem("add_large", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// 03D. KIRIN CRASH - CONFIG & SETTINGS (VSLU)
// -----------------------------------------------------------------------------
// Source: kirin crash.vpk
// Original event scripts:
//   - Bridge Destruction
//   - Plane Crash
//   - Gas Station Explosion
// The menu calls the addon's existing chat commands and edits its original
// EMS .nut config files. Kirin does not replace the event implementation.

void Menu_KirinCrash(int client)
{
    if (!KirinCrash_IsLoaded())
    {
        KirinCrash_PrintIntegrationStatus(client);
        Menu_DisplaySettings(client);
        return;
    }

    KirinCrash_EnsureConfigFiles();

    Menu menu = new Menu(Handler_KirinCrash);

    bool autoEvents = KirinCrash_GetControlBool("AutoEvents", true);
    bool commands = KirinCrash_GetControlBool("Commands", true);

    char title[160];
    Format(
        title,
        sizeof(title),
        "== Kirin Crash ==\nAuto:%s | Commands:%s",
        autoEvents ? "ON" : "OFF",
        commands ? "ON" : "OFF"
    );
    menu.SetTitle(title);

    // bool kuroReady = KirinKuroTurret_FilesPresent(); // Kurochama Turret disabled (.bak)
    // bool kuroRuntime = KirinKuroTurret_RuntimeReady(); // Kurochama Turret disabled (.bak)
    // bool kuroEnabled = kuroRuntime && KirinKuroTurret_GetEnabled(); // Kurochama Turret disabled (.bak)
    bool kctFile = KirinCrashAddon_FilePresent(KIRIN_CRASH_TURRET_SCRIPT);
    bool kctRuntime = KirinCrashTurret_RuntimeReady();
    bool kctEnabled = kctRuntime && KirinCrashTurret_GetEnabled();
    bool selfieReady = KirinCrashAddon_FilePresent(KIRIN_CRASH_SELFIE_SCRIPT);

    char addonLabel[96];
    // Format(addonLabel, sizeof(addonLabel), "Kurochama Turret [%s]", kuroRuntime ? (kuroEnabled ? "ON" : "OFF") : "WAIT");
    // menu.AddItem("kc_kuro_turret", addonLabel, kuroReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    Format(addonLabel, sizeof(addonLabel), "Kirin Crash Turret [%s]", kctRuntime ? (kctEnabled ? "ON" : "OFF") : "WAIT");
    menu.AddItem("kc_crash_turret", addonLabel, kctFile ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.AddItem("kc_selfie", "Selfie Camera", selfieReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.AddItem("kc_bridge", "Bridge Config");
    menu.AddItem("kc_plane", "Plane Config");
    menu.AddItem("kc_gas", "Gas Config");

    char label[80];
    Format(label, sizeof(label), "Auto Events: [%s]", autoEvents ? "ON" : "OFF");
    menu.AddItem("kc_auto", label);

    Format(label, sizeof(label), "Manual Commands: [%s]", commands ? "ON" : "OFF");
    menu.AddItem("kc_commands", label);

    menu.AddItem("kc_check", "Check");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_KirinCrashConfig(int client)
{
    KirinCrash_EnsureConfigFiles();

    KirinCrashEventType eventType = g_eKirinCrashSelectedEvent[client];
    char eventName[64];
    KirinCrash_GetEventName(eventType, eventName, sizeof(eventName));

    Menu menu = new Menu(Handler_KirinCrashConfig);
    menu.SetTitle("== %s Config ==", eventName);

    char path[PLATFORM_MAX_PATH];
    KirinCrash_GetConfigPath(eventType, path, sizeof(path));

    bool allow = KirinCrash_GetBool(path, "Allow", true);
    int chance = KirinCrash_GetInt(path, "Chance", 90);
    float clearTime = KirinCrash_GetFloat(path, "ClearTime", 0.0);
    int limit = KirinCrash_GetInt(
        path,
        "Limit",
        eventType == KirinCrash_Plane ? 5 : 10
    );
    float hordeDelay = KirinCrash_GetFloat(
        path,
        "HordeDelay",
        eventType == KirinCrash_Bridge ? 10.5 : (eventType == KirinCrash_Plane ? 24.0 : 2.0)
    );

    char label[96];

    Format(label, sizeof(label), "Allow: [%s]", allow ? "ON" : "OFF");
    menu.AddItem("Allow", label);

    Format(label, sizeof(label), "Chance: %d%%", chance);
    menu.AddItem("Chance", label);

    Format(label, sizeof(label), "Clear Time: %.1f", clearTime);
    menu.AddItem("ClearTime", label);

    if (eventType == KirinCrash_Plane)
    {
        float damageAmount = KirinCrash_GetFloat(path, "DamageAmount", 20.0);
        Format(label, sizeof(label), "Damage Amount: %.1f", damageAmount);
        menu.AddItem("DamageAmount", label);
    }
    else
    {
        bool allowDamage = KirinCrash_GetBool(path, "AllowDamage", true);
        Format(label, sizeof(label), "Allow Damage: [%s]", allowDamage ? "ON" : "OFF");
        menu.AddItem("AllowDamage", label);
    }

    Format(label, sizeof(label), "Limit: %d", limit);
    menu.AddItem("Limit", label);

    Format(label, sizeof(label), "Horde Delay: %.1f", hordeDelay);
    menu.AddItem("HordeDelay", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCrashNumberEditor(int client)
{
    KirinCrashEventType eventType = g_eKirinCrashEditEvent[client];
    char key[32];
    strcopy(key, sizeof(key), g_sKirinCrashEditKey[client]);

    char displayName[48];
    bool isFloat;
    float smallStep;
    float largeStep;
    float defaultValue;

    if (!KirinCrash_GetNumericMeta(
        eventType,
        key,
        displayName,
        sizeof(displayName),
        isFloat,
        smallStep,
        largeStep,
        defaultValue
    ))
    {
        Menu_KirinCrashConfig(client);
        return;
    }

    char path[PLATFORM_MAX_PATH];
    KirinCrash_GetConfigPath(eventType, path, sizeof(path));

    float current = isFloat
        ? KirinCrash_GetFloat(path, key, defaultValue)
        : float(KirinCrash_GetInt(path, key, RoundToNearest(defaultValue)));

    Menu menu = new Menu(Handler_KirinCrashNumberEditor);

    if (isFloat)
        menu.SetTitle("== %s ==\nCurrent: %.2f", displayName, current);
    else
        menu.SetTitle("== %s ==\nCurrent: %d", displayName, RoundToNearest(current));

    char label[64];
    Format(label, sizeof(label), "- %.2f", largeStep);
    menu.AddItem("dec_large", label);

    Format(label, sizeof(label), "- %.2f", smallStep);
    menu.AddItem("dec_small", label);

    Format(label, sizeof(label), "+ %.2f", smallStep);
    menu.AddItem("inc_small", label);

    Format(label, sizeof(label), "+ %.2f", largeStep);
    menu.AddItem("inc_large", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 04. WEAPONS
// -----------------------------------------------------------------------------

void Menu_Guns(int client) {
    Menu menu = new Menu(Handler_GunsMain);
    menu.SetTitle("== Weapons & Items ==");

    menu.AddItem("give_hub", "Give Weapons & Items");
    menu.AddItem("drop_spawn", "Drop / Spawn Items");
    menu.AddItem("upgrades", "Ammo & Upgrades");

    bool ammoSpawnReady = KirinExternal_CommandReady("sm_ammo_spawn");
    bool mountedReady = KirinExternal_CommandReady("sm_mg") || KirinExternal_CommandReady("sm_mgfire");
    bool cabinetReady = KirinExternal_NativeReady("GunCabinet_ShowMenu");
    bool healthCabinetReady = KirinExternal_CommandReady("sm_cabinet") || KirinExternal_CommandReady("sm_cabinetsave");
    bool flareGunReady = KirinExternal_NativeReady("FlareGun_ShowMenu");

    menu.AddItem(
        "ammo_spawn",
        ammoSpawnReady ? "Ammo Spawn Tools" : "Ammo Spawn Tools [MISSING]",
        ammoSpawnReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem(
        "mounted_hub",
        mountedReady ? "Mounted Weapons" : "Mounted Weapons [MISSING]",
        mountedReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    // v0.28: weapon/item placement tools moved from World Events.
    menu.AddItem("cabinet", cabinetReady ? "Gun Cabinet" : "Gun Cabinet [MISSING]", cabinetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("health_cabinet", healthCabinetReady ? "Health Cabinet" : "Health Cabinet [MISSING]", healthCabinetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("flaregun", flareGunReady ? "Flare Gun" : "Flare Gun [MISSING]", flareGunReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("grenade", "Grenade");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_WeaponGiveHub(int client) {
    Menu menu = new Menu(Handler_WeaponGiveHub);
    menu.SetTitle("== Give Weapons & Items ==");

    menu.AddItem("guns", "Guns");
    menu.AddItem("melee", "Melee Weapons");
    menu.AddItem("bombs", "Explosives & Throwables");
    menu.AddItem("meds", "Medical Supplies");
    menu.AddItem("misc", "Quest & Misc");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MountedWeaponsHub(int client) {
    Menu menu = new Menu(Handler_MountedWeaponsHub);
    menu.SetTitle("== Mounted Weapons ==");

    bool standardReady = KirinExternal_CommandReady("sm_mg");
    bool fireReady = KirinExternal_CommandReady("sm_mgfire");
    menu.AddItem("standard", standardReady ? "Standard Mounted Guns" : "Standard Mounted Guns [MISSING]", standardReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("fire", fireReady ? "Flamethrower Mounted Guns" : "Flamethrower Mounted Guns [MISSING]", fireReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GunsCategory(int client) {
    Menu menu = new Menu(Handler_GunsCat);
    menu.SetTitle("== Pilih Jenis Senjata ==");
    
    menu.AddItem("rifles", "Assault Rifles");
    menu.AddItem("shotguns", "Shotguns");
    menu.AddItem("snipers", "Snipers");
    menu.AddItem("smgs", "SMGs"); // Dah asing
    menu.AddItem("pistols", "Pistols"); // Menu baru
    menu.AddItem("special", "Special Weapons");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- RIFLES ---
void Menu_SubRifles(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "rifles");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Assault Rifles ==");
    menu.AddItem("weapon_rifle_ak47", "AK-47");
    menu.AddItem("weapon_rifle", "Assault Rifle (M16)");
    menu.AddItem("weapon_rifle_desert", "Desert Rifle (SCAR)");
    menu.AddItem("weapon_rifle_sg552", "SG-552");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SHOTGUNS ---
void Menu_SubShotguns(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "shotguns");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Shotguns ==");
    menu.AddItem("weapon_autoshotgun", "Tactical Shotgun");
    menu.AddItem("weapon_pumpshotgun", "Pump Shotgun");
    menu.AddItem("weapon_shotgun_chrome", "Chrome Shotgun");
    menu.AddItem("weapon_shotgun_spas", "Combat Shotgun (SPAS)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SNIPERS ---
void Menu_SubSnipers(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "snipers");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Snipers ==");
    menu.AddItem("weapon_sniper_scout", "Scout");
    menu.AddItem("weapon_sniper_awp", "AWP Sniper");
    menu.AddItem("weapon_hunting_rifle", "Hunting Rifle");
    menu.AddItem("weapon_sniper_military", "Military Sniper");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SMG ---
void Menu_SubSMG(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "smgs");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== SMG List ==");
    menu.AddItem("weapon_smg", "Mini Uzi");
    menu.AddItem("weapon_smg_silenced", "Silenced SMG");
    menu.AddItem("weapon_smg_mp5", "MP5");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- PISTOLS ---
void Menu_SubPistols(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "pistols");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Pistols List ==");
    menu.AddItem("weapon_pistol", "Pistol (Dual)");
    menu.AddItem("weapon_pistol_magnum", "Magnum");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- SPECIAL ---
void Menu_SubSpecial(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "special");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Special Weapons ==");
    menu.AddItem("weapon_rifle_m60", "M60 Machine Gun");
    menu.AddItem("weapon_grenade_launcher", "Grenade Launcher");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubMelee(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "melee");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Melee Weapons ==");
    menu.AddItem("chainsaw", "Chainsaw");
    menu.AddItem("frying_pan", "Frying Pan");
    menu.AddItem("katana", "Katana");
    menu.AddItem("machete", "Machete");
    menu.AddItem("fireaxe", "Fire Axe");
    menu.AddItem("crowbar", "Crowbar");
    menu.AddItem("cricket_bat", "Cricket Bat");
    menu.AddItem("baseball_bat", "Baseball Bat");
    menu.AddItem("golfclub", "Golf Club");
    menu.AddItem("electric_guitar", "Electric Guitar");
    menu.AddItem("tonfa", "Tonfa");
    menu.AddItem("knife", "Knife");
    menu.AddItem("pitchfork", "Pitchfork");
    menu.AddItem("shovel", "Shovel");
    menu.AddItem("riotshield", "Riot Shield");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubBombs(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "bombs");
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Explosives Items ==");
	menu.AddItem("weapon_pipe_bomb", "Pipe Bomb");
    menu.AddItem("weapon_molotov", "Molotov");
    menu.AddItem("weapon_vomitjar", "Vomit Jar");
	menu.AddItem("weapon_gascan", "Gascan");
    menu.AddItem("weapon_propanetank", "Propane Tank");
    menu.AddItem("weapon_oxygentank", "Oxygen Tank");
    menu.AddItem("weapon_fireworkcrate", "Firework Crate");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Guna nama Menu_SubItems supaya baris 1057 tak error
void Menu_SubItems(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "items"); 
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Medical Supplies ==");

    menu.AddItem("weapon_first_aid_kit", "First-aid Kit");
    menu.AddItem("weapon_defibrillator", "Defibrillator");
    menu.AddItem("weapon_pain_pills", "Pain Pills");
    menu.AddItem("weapon_adrenaline", "Adrenaline");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- UPGRADES ---
void Menu_SubUpgrades(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "upgrades"); // Set kategori kat sini
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Ammo & Upgrades ==");
    menu.AddItem("weapon_upgradepack_incendiary", "Incendiary Pack");
    menu.AddItem("weapon_upgradepack_explosive", "Explosive Pack");
    menu.AddItem("auto_incendiary", "Incendiary Ammo (Instant)");
    menu.AddItem("auto_explosive", "Explosive Ammo (Instant)");
    menu.AddItem("upgrade_laser_sight", "Laser Box");
    menu.AddItem("auto_laser", "Laser Sight (Instant)");

    // Infinite Upgrade - port SourceMod dari Admin System VSLib
    menu.AddItem("infinite_incendiary", "Infinite Incendiary Ammo");
    menu.AddItem("infinite_explosive", "Infinite Explosive Ammo");
    menu.AddItem("infinite_laser", "Infinite Laser Sight");
    menu.AddItem("infinite_stop", "Stop Infinite Upgrade");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- MISC ---
void Menu_SubMisc(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "misc"); // Set kategori kat sini
    Menu menu = new Menu(Handler_GunsAction);
    menu.SetTitle("== Quest & Misc Items ==");
    menu.AddItem("gnome", "Gnome");
    menu.AddItem("weapon_cola_bottles", "Cola Bottles");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AmmoSpawn(int client) {
    Menu menu = new Menu(Handler_AmmoSpawn);
    menu.SetTitle("== Ammo Spawn Tools ==");

    // Spawn Types
    menu.AddItem("spawn_1", "Spawn Temp (L4D Model)");
    menu.AddItem("spawn_2", "Spawn Temp (L4D2 Model)");
    menu.AddItem("spawn_3", "Spawn Temp (L4D2 Crate)");
    
    // Save Types
    menu.AddItem("save_1", "Spawn & Save (L4D Model)");
    menu.AddItem("save_2", "Spawn & Save (L4D2 Model)");
    menu.AddItem("save_3", "Spawn & Save (L4D2 Crate)");

    // Management Commands
    menu.AddItem("del", "Delete Aimed Ammo");
    menu.AddItem("clear", "Clear All Map Ammo");
    menu.AddItem("wipe", "Wipe All Map & Config");
    menu.AddItem("glow", "Toggle Ammo Glow");
    menu.AddItem("list", "List Ammo Positions");
    menu.AddItem("ang", "Adjust Aimed Angle");
    menu.AddItem("pos", "Adjust Aimed Position");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited(int client) {
    Menu menu = new Menu(Handler_UnlimitedWeapon);
    menu.SetTitle("== Drop / Spawn Items ==");

    menu.AddItem("unlimited_rifles", "Assault Rifles");
    menu.AddItem("unlimited_shotguns", "Shotguns");
    menu.AddItem("unlimited_snipers", "Snipers");
    menu.AddItem("unlimited_smgs", "SMG List");
    menu.AddItem("unlimited_pistols", "Pistols");
    menu.AddItem("unlimited_special", "Special Weapons");
    menu.AddItem("unlimited_melee", "Melee Weapons");
    menu.AddItem("unlimited_bombs", "Explosives");
    menu.AddItem("unlimited_items", "Medical Supplies");
    menu.AddItem("unlimited_upgrades", "Ammo & Upgrades");
    menu.AddItem("unlimited_misc", "Quest & Misc");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Rifles(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "rifles");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Assault Rifles (Unlimited) ==");
    menu.AddItem("weapon_rifle_ak47", "AK-47");
    menu.AddItem("weapon_rifle", "Assault Rifle (M16)");
    menu.AddItem("weapon_rifle_desert", "Desert Rifle (SCAR)");
    menu.AddItem("weapon_rifle_sg552", "SG-552");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Shotguns(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "shotguns");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Shotguns (Unlimited) ==");
    menu.AddItem("weapon_autoshotgun", "Tactical Shotgun");
    menu.AddItem("weapon_pumpshotgun", "Pump Shotgun");
    menu.AddItem("weapon_shotgun_chrome", "Chrome Shotgun");
    menu.AddItem("weapon_shotgun_spas", "Combat Shotgun (SPAS)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Snipers(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "snipers");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Snipers (Unlimited) ==");
    menu.AddItem("weapon_sniper_scout", "Scout");
    menu.AddItem("weapon_sniper_awp", "AWP Sniper");
    menu.AddItem("weapon_hunting_rifle", "Hunting Rifle");
    menu.AddItem("weapon_sniper_military", "Military Sniper");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_SMG(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "smgs");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== SMG List (Unlimited) ==");
    menu.AddItem("weapon_smg", "Mini Uzi");
    menu.AddItem("weapon_smg_silenced", "Silenced SMG");
    menu.AddItem("weapon_smg_mp5", "MP5");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Pistols(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "pistols");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Pistols List (Unlimited) ==");
    menu.AddItem("weapon_pistol", "Pistol (Dual)");
    menu.AddItem("weapon_pistol_magnum", "Magnum");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Special(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "special");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Special Weapons (Unlimited) ==");
    menu.AddItem("weapon_rifle_m60", "M60 Machine Gun");
    menu.AddItem("weapon_grenade_launcher", "Grenade Launcher");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Melee(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "melee");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Melee Weapons (Unlimited) ==");
    menu.AddItem("chainsaw", "Chainsaw");
    menu.AddItem("frying_pan", "Frying Pan");
    menu.AddItem("katana", "Katana");
    menu.AddItem("machete", "Machete");
    menu.AddItem("fireaxe", "Fire Axe");
    menu.AddItem("crowbar", "Crowbar");
    menu.AddItem("cricket_bat", "Cricket Bat");
    menu.AddItem("baseball_bat", "Baseball Bat");
    menu.AddItem("golfclub", "Golf Club");
    menu.AddItem("electric_guitar", "Electric Guitar");
    menu.AddItem("tonfa", "Tonfa");
    menu.AddItem("knife", "Knife");
    menu.AddItem("pitchfork", "Pitchfork");
    menu.AddItem("shovel", "Shovel");
    menu.AddItem("riotshield", "Riot Shield");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Bombs(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "bombs");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Explosives Items (Unlimited) ==");
    menu.AddItem("weapon_pipe_bomb", "Pipe Bomb");
    menu.AddItem("weapon_molotov", "Molotov");
    menu.AddItem("weapon_vomitjar", "Vomit Jar");
    menu.AddItem("weapon_gascan", "Gascan");
    menu.AddItem("weapon_propanetank", "Propane Tank");
    menu.AddItem("weapon_oxygentank", "Oxygen Tank");
    menu.AddItem("weapon_fireworkcrate", "Firework Crate");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Items(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "items"); 
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Medical Supplies (Unlimited) ==");
    menu.AddItem("weapon_first_aid_kit", "First-aid Kit");
    menu.AddItem("weapon_defibrillator", "Defibrillator");
    menu.AddItem("weapon_pain_pills", "Pain Pills");
    menu.AddItem("weapon_adrenaline", "Adrenaline");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Upgrades(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "upgrades");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Ammo & Upgrades (Unlimited) ==");
    menu.AddItem("weapon_upgradepack_incendiary", "Incendiary Pack");
    menu.AddItem("weapon_upgradepack_explosive", "Explosive Pack");
    menu.AddItem("upgrade_laser_sight", "Laser Box");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_Unlimited_Misc(int client) {
    strcopy(g_sCategory, sizeof(g_sCategory), "misc");
    Menu menu = new Menu(Handler_GunsActionUnlimited);
    menu.SetTitle("== Quest & Misc Items (Unlimited) ==");
    menu.AddItem("gnome", "Gnome");
    menu.AddItem("weapon_cola_bottles", "Cola Bottles");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubMinigun(int client) {
    Menu menu = new Menu(Handler_SubMinigun);
    menu.SetTitle("== Mounted Guns / Minigun ==");

    menu.AddItem("mg_0", "Spawn .50 Cal");
    menu.AddItem("mg_1", "Spawn Minigun");
    menu.AddItem("mgsave_0", "Save .50 Cal");
    menu.AddItem("mgsave_1", "Save Minigun");
    menu.AddItem("mglist", "List Mounted Guns");
    menu.AddItem("mgdel", "Delete Nearest Gun");
    menu.AddItem("mgclear", "Clear All Guns (Map)");
    menu.AddItem("mgwipe", "Wipe All Guns");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubMinigunFire(int client) {
    Menu menu = new Menu(Handler_SubMinigunFire);
    menu.SetTitle("== Flamethrower Minigun ==");

    menu.AddItem("mgfire_0", "Spawn .50 Cal Fire");
    menu.AddItem("mgfire_1", "Spawn Minigun Fire");
    menu.AddItem("mgfire_save_0", "Save .50 Cal Fire");
    menu.AddItem("mgfire_save_1", "Save Minigun Fire");
    menu.AddItem("mgfire_list", "List Flamethrowers");
    menu.AddItem("mgfire_del", "Delete Flamethrowers");
    menu.AddItem("mgfire_clear", "Clear Flamethrowers (Map)");
    menu.AddItem("mgfire_wipe", "Wipe Flamethrowers");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// ============================================================================
// RESTORE CHECKPOINT SYSTEM (kirin better.vpk) - SOURCEMOD FRONTEND
// ============================================================================
// The VScript remains the only checkpoint backend. Kirin Menu only:
//   - reads/writes known rscp_settings.txt keys,
//   - reads the VScript restore library,
//   - asks the VScript to restore a selected Flow,
//   - toggles automatic restore state.
// No SourceMod position/HP/inventory checkpoint is created here.


void Menu_RSCPSettings(int client)
{
    bool loaded = RSCP_IsLoaded();

    if (!loaded)
    {
        RSCP_PrintIntegrationStatus(client);
        Menu_Maps(client);
        return;
    }

    if (loaded)
        RSCP_EnsureConfig(client);

    bool autoResume = loaded && RSCP_IsAutoResumeEnabled(client);

    Menu menu = new Menu(Handler_RSCPSettings);

    char title[160];
    Format(
        title,
        sizeof(title),
        "== RSCP ==\n%s | Auto:%s",
        loaded ? "READY" : "MISSING",
        autoResume ? "ON" : "OFF"
    );
    menu.SetTitle(title);

    char label[96];

    Format(
        label,
        sizeof(label),
        "Auto: [%s]",
        autoResume ? "ON" : "OFF"
    );
    menu.AddItem("auto", label, loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.AddItem("save_settings", "Save / Flow", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("restore_settings", "Restore", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("notify_settings", "Notify", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sync", "Sync Stocks", loaded ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("check", "Check");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_RSCPSaveSettings(int client)
{
    RSCP_EnsureConfig(client);

    int loadFlow = RSCP_GetIntSetting("loadIntervalFlow", 20);
    int stockFlow = RSCP_GetIntSetting("stockFlow", 5);
    float think = RSCP_GetFloatSetting("thinkInterval", 5.0);
    int horde = RSCP_GetIntSetting("hordeBehindFlow", 5);
    float panic = RSCP_GetFloatSetting("disablePanicDelay", 15.0);
    int refType = RSCP_GetIntSetting("getSurvFlowType", 1);
    bool incap = RSCP_GetBoolSetting("exclude_IncapSurv", false);
    bool dominated = RSCP_GetBoolSetting("exclude_DominatedSurv", false);
    bool noTank = RSCP_GetBoolSetting("noSave_DuringTankInPlay", true);
    int stopFlow = RSCP_GetIntSetting("noSave_AfterFlow", -1);

    Menu menu = new Menu(Handler_RSCPSaveSettings);

    char title[128];
    Format(
        title,
        sizeof(title),
        "== RSCP Save / Flow ==\nCheckpoint:%d%% | Stock:%d%%",
        loadFlow,
        stockFlow
    );
    menu.SetTitle(title);

    char label[96];

    Format(label, sizeof(label), "Checkpoint Flow: %d%%", loadFlow);
    menu.AddItem("load_flow", label);

    Format(label, sizeof(label), "Stock Flow: %d%%", stockFlow);
    menu.AddItem("stock_flow", label);

    Format(label, sizeof(label), "Think Interval: %.1fs", think);
    menu.AddItem("think", label);

    if (horde < 0)
        strcopy(label, sizeof(label), "Horde Fallback: OFF");
    else
        Format(label, sizeof(label), "Horde Fallback: %d%%", horde);
    menu.AddItem("horde", label);

    Format(label, sizeof(label), "Panic Delay: %.0fs", panic);
    menu.AddItem("panic", label);

    Format(label, sizeof(label), "Reference Survivor: %s", refType == 2 ? "BACK" : "FRONT");
    menu.AddItem("reference", label);

    Format(label, sizeof(label), "Exclude Incap: [%s]", incap ? "ON" : "OFF");
    menu.AddItem("incap", label);

    Format(label, sizeof(label), "Exclude Pinned: [%s]", dominated ? "ON" : "OFF");
    menu.AddItem("pinned", label);

    Format(label, sizeof(label), "No Save During Tank: [%s]", noTank ? "ON" : "OFF");
    menu.AddItem("tank", label);

    if (stopFlow < 0)
        strcopy(label, sizeof(label), "Stop Save After: OFF");
    else
        Format(label, sizeof(label), "Stop Save After: %d%%", stopFlow);
    menu.AddItem("stop_flow", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_RSCPRestoreSettings(int client)
{
    RSCP_EnsureConfig(client);

    int timing = RSCP_GetIntSetting("restoreTiming", 1);
    bool restoreHP = RSCP_GetBoolSetting("restoreHP", true);
    int hpAtLeast = RSCP_GetIntSetting("restoreHP_AtLeast", 80);
    int hpType = RSCP_GetIntSetting("restoreHP_Type", 0);
    int minWeapon = RSCP_GetIntSetting("giveWepapon_AtLeast", 2);
    float ammo = RSCP_GetFloatSetting("giveAmmo_Multiply", 1.0);
    bool fade = RSCP_GetBoolSetting("fadeOut_Restore", true);
    int behind = RSCP_GetIntSetting("prohibitBehindTime", 120);

    Menu menu = new Menu(Handler_RSCPRestoreSettings);
    menu.SetTitle("== RSCP Restore Settings ==");

    char label[96];

    Format(
        label,
        sizeof(label),
        "Restore Timing: %s",
        timing == 2 ? "LEAVE SAFEROOM" : "ROUND START"
    );
    menu.AddItem("timing", label);

    Format(label, sizeof(label), "Restore HP: [%s]", restoreHP ? "ON" : "OFF");
    menu.AddItem("hp", label);

    if (hpAtLeast < 0)
        strcopy(label, sizeof(label), "Minimum HP: OFF");
    else
        Format(label, sizeof(label), "Minimum HP: %d", hpAtLeast);
    menu.AddItem("hp_min", label);

    Format(label, sizeof(label), "HP Type: %d", hpType);
    menu.AddItem("hp_type", label);

    Format(label, sizeof(label), "Minimum Weapon: %d", minWeapon);
    menu.AddItem("weapon", label);

    if (ammo < 0.0)
        strcopy(label, sizeof(label), "Ammo Multiplier: KEEP");
    else
        Format(label, sizeof(label), "Ammo Multiplier: %.2fx", ammo);
    menu.AddItem("ammo", label);

    Format(label, sizeof(label), "Fade Restore: [%s]", fade ? "ON" : "OFF");
    menu.AddItem("fade", label);

    if (behind < 0)
        strcopy(label, sizeof(label), "Back-Spawn Protect: OFF");
    else
        Format(label, sizeof(label), "Back-Spawn Protect: %ds", behind);
    menu.AddItem("behind", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_RSCPNotifySettings(int client)
{
    RSCP_EnsureConfig(client);

    int announce = RSCP_GetIntSetting("saveAnnounce", 2);
    bool debug = RSCP_GetBoolSetting("debug", false);

    char saveSound[96];
    char restoreSound[96];

    if (!Everice_ReadFlatSetting(
        KIRIN_RSCP_CONFIG_FILE,
        "sndName_Notice",
        saveSound,
        sizeof(saveSound)
    ))
    {
        strcopy(saveSound, sizeof(saveSound), "\"EDIT_PLACE_PICK\"");
    }

    if (!Everice_ReadFlatSetting(
        KIRIN_RSCP_CONFIG_FILE,
        "sndName_Restore",
        restoreSound,
        sizeof(restoreSound)
    ))
    {
        strcopy(restoreSound, sizeof(restoreSound), "\"Event.LargeAreaRevealed\"");
    }

    Menu menu = new Menu(Handler_RSCPNotifySettings);

    char title[160];
    Format(
        title,
        sizeof(title),
        "== RSCP Notify ==\nSave:%s",
        announce == 0 ? "OFF" : (announce == 1 ? "CHAT" : "CHAT + SOUND")
    );
    menu.SetTitle(title);

    char label[128];

    Format(
        label,
        sizeof(label),
        "Save Announce: %s",
        announce == 0 ? "OFF" : (announce == 1 ? "CHAT" : "CHAT + SOUND")
    );
    menu.AddItem("announce", label);

    Format(label, sizeof(label), "Save Sound: %s", saveSound);
    menu.AddItem("save_sound", label, ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "Restore Sound: %s", restoreSound);
    menu.AddItem("restore_sound", label, ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "Debug: [%s]", debug ? "ON" : "OFF");
    menu.AddItem("debug", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_RSCPCheckpointLibrary(int client)
{
    int flows[KIRIN_RSCP_MAX_LIBRARY];
    int count = RSCP_GetLibraryFlows(
        client,
        flows,
        sizeof(flows),
        true
    );

    int last = RSCP_GetLastRestoreFlow(client);

    Menu menu = new Menu(Handler_RSCPCheckpointLibrary);

    char title[128];
    Format(
        title,
        sizeof(title),
        "== RSCP Library ==\nCP:%d | Last:%d",
        count,
        last
    );
    menu.SetTitle(title);

    if (count <= 0)
    {
        menu.AddItem("_empty", "No restore point", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = count - 1; i >= 0; i--)
        {
            char info[16];
            char label[80];

            IntToString(flows[i], info, sizeof(info));

            if (flows[i] == last)
                Format(label, sizeof(label), "%d%% [LAST]", flows[i]);
            else
                Format(label, sizeof(label), "%d%%", flows[i]);

            menu.AddItem(info, label);
        }
    }

    if (last >= 0)
        menu.AddItem("_previous", "Previous");
    else
        menu.AddItem("_previous", "Previous [NONE]", ITEMDRAW_DISABLED);

    menu.AddItem("_sync", "Sync Stocks");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_RSCPCheckpointDetail(int client)
{
    int flow = g_iRscpSelectedFlow[client];

    Menu menu = new Menu(Handler_RSCPCheckpointDetail);

    char title[96];
    Format(title, sizeof(title), "== Restore Point ==\nFlow %d%%", flow);
    menu.SetTitle(title);

    menu.AddItem("restore", "Restore This Flow");
    menu.AddItem("previous", "Previous");
    menu.AddItem("info", "Flow Info");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 05. MAPS
// -----------------------------------------------------------------------------


void Menu_Maps(int client)
{
    Menu menu = new Menu(Handler_MapsMain);

    char current[64];
    GetCurrentMap(current, sizeof(current));

    bool rscpLoaded = RSCP_IsLoaded();

    int cpCount = 0;
    int latestFlow = -1;

    if (g_bMapUseRSCP)
    {
        int flows[KIRIN_RSCP_MAX_LIBRARY];

        if (rscpLoaded)
        {
            cpCount = RSCP_GetLibraryFlows(
                client,
                flows,
                sizeof(flows),
                true
            );

            if (cpCount > 0)
                latestFlow = flows[cpCount - 1];
        }
    }
    else
    {
        cpCount = g_iMapResumeCount;
    }

    char title[180];
    Format(
        title,
        sizeof(title),
        "== Maps ==\n%s | CP:%d",
        g_bMapUseRSCP ? "RSCP" : "MANUAL",
        cpCount
    );
    menu.SetTitle(title);

    char label[112];

    if (g_bMapUseRSCP && !rscpLoaded)
        Format(label, sizeof(label), "Backend: RSCP -> Manual");
    else if (!g_bMapUseRSCP && !rscpLoaded)
        Format(label, sizeof(label), "Backend: Manual");
    else
        Format(label, sizeof(label), "Backend: %s", g_bMapUseRSCP ? "RSCP" : "Manual");

    // Keep this selectable when RSCP disappears while active so one click can
    // safely return to Manual. Manual -> unavailable RSCP is blocked in handler.
    menu.AddItem("checkpoint_backend", label);

    if (g_bMapUseRSCP)
    {
        if (!rscpLoaded)
        {
            menu.AddItem(
                "resume_run",
                "Resume",
                ITEMDRAW_DISABLED
            );
        }
        else if (cpCount <= 0)
        {
            menu.AddItem(
                "resume_run",
                "Resume [NONE]",
                ITEMDRAW_DISABLED
            );
        }
        else
        {
            Format(
                label,
                sizeof(label),
                "Resume [Flow %d%%]",
                latestFlow
            );
            menu.AddItem("resume_run", label);
        }

        menu.AddItem(
            "manual_save",
            "Save CP [MANUAL ONLY]",
            ITEMDRAW_DISABLED
        );
    }
    else
    {
        if (g_iMapResumeCount > 0)
        {
            int checkpoint = MapResume_GetResumeRunIndex();

            if (checkpoint >= 0)
            {
                Format(
                    label,
                    sizeof(label),
                    "Resume [CP #%d]",
                    g_iMapResumeSerial[checkpoint]
                );
                menu.AddItem("resume_run", label);
            }
            else
            {
                menu.AddItem(
                    "resume_run",
                    "Resume [NONE]",
                    ITEMDRAW_DISABLED
                );
            }
        }
        else
        {
            menu.AddItem(
                "resume_run",
                "Resume [NONE]",
                ITEMDRAW_DISABLED
            );
        }

        menu.AddItem("manual_save", "Save CP");
    }

    if (g_bMapUseRSCP && !rscpLoaded)
    {
        menu.AddItem("checkpoint_library", "CP Library", ITEMDRAW_DISABLED);
        menu.AddItem("resume_settings", "CP Settings", ITEMDRAW_DISABLED);
    }
    else
    {
        menu.AddItem("checkpoint_library", "CP Library");
        menu.AddItem("resume_settings", "CP Settings");
    }
    menu.AddItem("current_map", "Current");
    menu.AddItem("campaigns", "Campaign");
    menu.AddItem("map_filter", "Filter");
    menu.AddItem("random_maps", "Random");
    menu.AddItem("recent_maps", "Recent");
    menu.AddItem("favorite_maps", "Favourite");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapCampaignCategories(int client)
{
    Menu menu = new Menu(Handler_MapCampaignCategories);
    menu.SetTitle("== Campaigns ==");
    menu.AddItem("cat_l4d1", "Campaigns L4D1");
    menu.AddItem("cat_l4d2", "Campaigns L4D2");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapResumeSettings(int client)
{
    Menu menu = new Menu(Handler_MapResumeSettings);

    char title[160];
    char stepText[32];

    if (g_fMapResumeStep <= 0.0)
        Format(stepText, sizeof(stepText), "AUTO %.0f", MapResume_GetEffectiveAutoStep());
    else
        Format(stepText, sizeof(stepText), "%.0f", g_fMapResumeStep);

    Format(
        title,
        sizeof(title),
        "== CP Settings ==\n%s | CP:%d | Step:%s",
        g_sMapResumeModeNames[view_as<int>(g_eMapResumeMode)],
        g_iMapResumeCount,
        stepText
    );
    menu.SetTitle(title);

    char label[96];

    Format(label, sizeof(label), "Mode: %s", g_sMapResumeModeNames[view_as<int>(g_eMapResumeMode)]);
    menu.AddItem("mode", label);

    menu.AddItem("save_now", "Save Now");

    Format(label, sizeof(label), "Health: %s", g_bMapResumeRestoreHealth ? "ON" : "OFF");
    menu.AddItem("restore_health", label);

    Format(label, sizeof(label), "Inventory: %s", g_bMapResumeRestoreInventory ? "ON" : "OFF");
    menu.AddItem("restore_inventory", label);

    Format(label, sizeof(label), "Sound: %s", g_bMapResumeSound ? "ON" : "OFF");
    menu.AddItem("sound", label);

    Format(label, sizeof(label), "Persist: %s", g_bMapResumePersist ? "ON" : "OFF");
    menu.AddItem("persist", label);

    if (g_fMapResumeStep <= 0.0)
        Format(label, sizeof(label), "Step: Auto (%.0f)", MapResume_GetEffectiveAutoStep());
    else
        Format(label, sizeof(label), "Step: %.0f", g_fMapResumeStep);
    menu.AddItem("step", label);

    Format(label, sizeof(label), "Combat: %.0fs", g_fMapResumeCombatDelay);
    menu.AddItem("combat_delay", label);

    Format(label, sizeof(label), "SI Radius: %.0f", g_fMapResumeSafeRadius);
    menu.AddItem("safe_radius", label);

    Format(label, sizeof(label), "Max CP: %d", g_iMapResumeLimit);
    menu.AddItem("cp_limit", label);

    if (g_iMapResumeTargetSerial > 0)
    {
        Format(label, sizeof(label), "Target: CP #%d", g_iMapResumeTargetSerial);
        menu.AddItem("clear_target", label);
    }
    else
    {
        menu.AddItem("clear_target", "Target: Auto", ITEMDRAW_DISABLED);
    }

    menu.AddItem("clear_cp", "Clear CP");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapCheckpointLibrary(int client)
{
    Menu menu = new Menu(Handler_MapCheckpointLibrary);

    char current[64];
    GetCurrentMap(current, sizeof(current));

    char title[128];
    Format(title, sizeof(title), "== CP Library ==\n%s | %d saved", current, g_iMapResumeCount);
    menu.SetTitle(title);

    if (g_iMapResumeCount <= 0)
    {
        menu.AddItem("_none", "No CP", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = g_iMapResumeCount - 1; i >= 0; i--)
        {
            char info[24], label[128];
            IntToString(i, info, sizeof(info));

            char targetMark[16];
            targetMark[0] = '\0';

            if (g_iMapResumeTargetSerial == g_iMapResumeSerial[i])
                strcopy(targetMark, sizeof(targetMark), " | TGT");

            if (g_fMapResumeFlowPct[i] >= 0.0)
            {
                Format(
                    label,
                    sizeof(label),
                    "#%d | %.0f%% | %s%s",
                    g_iMapResumeSerial[i],
                    g_fMapResumeFlowPct[i],
                    g_bMapResumeSafe[i] ? "SAFE" : "MANUAL",
                    targetMark
                );
            }
            else
            {
                Format(
                    label,
                    sizeof(label),
                    "#%d | R%.0f | %s%s",
                    g_iMapResumeSerial[i],
                    g_fMapResumeMetric[i],
                    g_bMapResumeSafe[i] ? "SAFE" : "MANUAL",
                    targetMark
                );
            }

            menu.AddItem(info, label);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_MapCheckpointDetail(int client)
{
    int checkpoint = g_iMapResumeMenuCheckpoint[client] - 1;

    if (checkpoint < 0 || checkpoint >= g_iMapResumeCount)
    {
        g_iMapResumeMenuCheckpoint[client] = 0;
        Menu_MapCheckpointLibrary(client);
        return;
    }

    Menu menu = new Menu(Handler_MapCheckpointDetail);

    char title[192];
    int survivorCount = MapResume_CountCheckpointSurvivors(checkpoint);

    if (g_fMapResumeFlowPct[checkpoint] >= 0.0)
    {
        Format(
            title,
            sizeof(title),
            "== Checkpoint #%d ==\nFlow:%.0f%% | %s | Survivors:%d",
            g_iMapResumeSerial[checkpoint],
            g_fMapResumeFlowPct[checkpoint],
            g_bMapResumeSafe[checkpoint] ? "SAFE" : "MANUAL",
            survivorCount
        );
    }
    else
    {
        Format(
            title,
            sizeof(title),
            "== Checkpoint #%d ==\nRoute:%.0f | %s | Survivors:%d",
            g_iMapResumeSerial[checkpoint],
            g_fMapResumeMetric[checkpoint],
            g_bMapResumeSafe[checkpoint] ? "SAFE" : "MANUAL",
            survivorCount
        );
    }

    menu.SetTitle(title);
    menu.AddItem("restore", "Restore This Checkpoint");

    if (g_iMapResumeTargetSerial == g_iMapResumeSerial[checkpoint])
        menu.AddItem("target", "Resume Target [SELECTED]");
    else
        menu.AddItem("target", "Set As Resume Target");

    menu.AddItem("info", "Checkpoint Info");
    menu.AddItem("delete", "Delete Checkpoint");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_MapResumeAutoStep(int client)
{
    Menu menu = new Menu(Handler_MapResumeAutoStep);

    char title[128];
    if (g_fMapResumeStep <= 0.0)
    {
        Format(
            title,
            sizeof(title),
            "== Auto Checkpoint Step ==\nAdaptive now: %.0f units",
            MapResume_GetEffectiveAutoStep()
        );
    }
    else
    {
        Format(title, sizeof(title), "== Auto Checkpoint Step ==\nCurrent: %.0f units", g_fMapResumeStep);
    }
    menu.SetTitle(title);

    menu.AddItem("0", "0 - Adaptive to map length");
    menu.AddItem("100", "100 units");
    menu.AddItem("200", "200 units");
    menu.AddItem("300", "300 units");
    menu.AddItem("400", "400 units");
    menu.AddItem("500", "500 units");
    menu.AddItem("750", "750 units");
    menu.AddItem("1000", "1000 units");
    menu.AddItem("1250", "1250 units");
    menu.AddItem("1500", "1500 units");
    menu.AddItem("1750", "1750 units");
    menu.AddItem("2000", "2000 units");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_CurrentMap(int client)
{
    Menu menu = new Menu(Handler_CurrentMap);

    char current[64], display[96];
    GetCurrentMap(current, sizeof(current));
    Map_GetDisplayName(current, display, sizeof(display));

    char title[160];
    Format(title, sizeof(title), "== Current ==\n%s | %s", display, current);
    menu.SetTitle(title);

    menu.AddItem("info", "Info");
    menu.AddItem("restart", "Restart");

    char adjacent[64];

    if (Map_GetAdjacentChapter(current, -1, adjacent, sizeof(adjacent)))
        menu.AddItem("previous", "Previous");
    else
        menu.AddItem("previous", "Previous [NONE]", ITEMDRAW_DISABLED);

    if (Map_GetAdjacentChapter(current, 1, adjacent, sizeof(adjacent)))
        menu.AddItem("next", "Next");
    else
        menu.AddItem("next", "Next [NONE]", ITEMDRAW_DISABLED);

    menu.AddItem("save_cp", "Sync CP");

    char favLabel[96];
    Format(
        favLabel,
        sizeof(favLabel),
        "Favourite: %s",
        MapHistory_IsFavorite(current) ? "Remove" : "Add"
    );
    menu.AddItem("favorite", favLabel);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapFilter(int client)
{
    Menu menu = new Menu(Handler_MapFilter);
    menu.SetTitle("== Filter ==");
    menu.AddItem("first", "First");
    menu.AddItem("middle", "Middle");
    menu.AddItem("finale", "Finale");
    menu.AddItem("l4d1", "L4D1");
    menu.AddItem("l4d2", "L4D2");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapFilterList(int client, int chapterType, int game)
{
    Menu menu = new Menu(Handler_MapDirectSelection);

    char title[96];

    if (chapterType == 0)
        strcopy(title, sizeof(title), "== First Chapters ==");
    else if (chapterType == 1)
        strcopy(title, sizeof(title), "== Middle Chapters ==");
    else if (chapterType == 2)
        strcopy(title, sizeof(title), "== Finale Maps ==");
    else if (game == 1)
        strcopy(title, sizeof(title), "== All L4D1 Maps ==");
    else
        strcopy(title, sizeof(title), "== All L4D2 Maps ==");

    menu.SetTitle(title);

    for (int i = 0; i < sizeof(g_sOfficialMapCodes); i++)
    {
        if (chapterType >= 0 && g_iOfficialMapType[i] != chapterType)
            continue;

        if (game > 0 && g_iOfficialMapGame[i] != game)
            continue;

        menu.AddItem(g_sOfficialMapCodes[i], g_sOfficialMapNames[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapRandom(int client)
{
    Menu menu = new Menu(Handler_MapRandom);
    menu.SetTitle("== Random ==");
    menu.AddItem("all", "All");
    menu.AddItem("l4d1", "L4D1");
    menu.AddItem("l4d2", "L4D2");
    menu.AddItem("finale", "Finale");
    menu.AddItem("first", "First");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapRecent(int client)
{
    Menu menu = new Menu(Handler_MapRecent);
    menu.SetTitle("== Recent Maps ==");

    if (g_hMapRecent == null || g_hMapRecent.Length <= 0)
    {
        menu.AddItem("_none", "No recent maps", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = g_hMapRecent.Length - 1; i >= 0; i--)
        {
            char map[64], display[96];
            g_hMapRecent.GetString(i, map, sizeof(map));
            Map_GetDisplayName(map, display, sizeof(display));
            menu.AddItem(map, display);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapFavorites(int client)
{
    Menu menu = new Menu(Handler_MapFavorites);
    menu.SetTitle("== Favourite Maps ==");

    if (g_hMapFavorites == null || g_hMapFavorites.Length <= 0)
    {
        menu.AddItem("_none", "No favourite maps", ITEMDRAW_DISABLED);
    }
    else
    {
        for (int i = 0; i < g_hMapFavorites.Length; i++)
        {
            char map[64], display[96];
            g_hMapFavorites.GetString(i, map, sizeof(map));
            Map_GetDisplayName(map, display, sizeof(display));
            menu.AddItem(map, display);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_SubL4D2(int client) {
    Menu menu = new Menu(Handler_L4D2Campaigns); 
    menu.SetTitle("== Select Maps (L4D2) ==");

    menu.AddItem("map_dc", "Dead Center");
    menu.AddItem("map_tp", "The Passing");
    menu.AddItem("map_dcarn", "Dark Carnival");
    menu.AddItem("map_sf", "Swamp Fever");
    menu.AddItem("map_hr", "Hard Rain");
    menu.AddItem("map_pr", "The Parish");
    menu.AddItem("map_cs", "Cold Steam");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SubL4D1(int client) {
    Menu menu = new Menu(Handler_L4D1Campaigns); 
    menu.SetTitle("== Select Maps (L4D1) ==");

    menu.AddItem("map_nm", "No Mercy");
    menu.AddItem("map_cc", "Crash Course");
    menu.AddItem("map_dt", "Death Toll");
    menu.AddItem("map_da", "Dead Air");
    menu.AddItem("map_bh", "Blood Harvest");
    menu.AddItem("map_ts", "The Sacrifice");
    menu.AddItem("map_tls", "The Last Stand");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDeadCenter(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Dead Center ==");
    menu.AddItem("c1m1_hotel", "Hotel");
    menu.AddItem("c1m2_streets", "Streets");
    menu.AddItem("c1m3_mall", "Mall");
    menu.AddItem("c1m4_atrium", "Atrium (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapThePassing(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Passing ==");
    menu.AddItem("c6m1_riverbank", "Riverbank");
    menu.AddItem("c6m2_bedlam", "Underground");
    menu.AddItem("c6m3_port", "Port (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDarkCarnival(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Dark Carnival ==");
    menu.AddItem("c2m1_highway", "Highway");
    menu.AddItem("c2m2_fairgrounds", "Fairgrounds");
    menu.AddItem("c2m3_coaster", "Coaster");
    menu.AddItem("c2m4_barns", "Barns");
    menu.AddItem("c2m5_concert", "Concert (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapSwampFever(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Swamp Fever ==");
    menu.AddItem("c3m1_plankcountry", "Plank Country");
    menu.AddItem("c3m2_swamp", "Swamp");
    menu.AddItem("c3m3_shantytown", "Shanty Town");
    menu.AddItem("c3m4_plantation", "Plantation (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapHardRain(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Hard Rain ==");
    menu.AddItem("c4m1_milltown_a", "Milltown");
    menu.AddItem("c4m2_sugarmill_a", "Sugar Mill");
    menu.AddItem("c4m3_sugarmill_b", "Mill Escape");
    menu.AddItem("c4m4_milltown_b", "Return to Town");
    menu.AddItem("c4m5_milltown_escape", "Town Escape (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapTheParish(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Parish ==");
    menu.AddItem("c5m1_waterfront", "Waterfront");
    menu.AddItem("c5m2_park", "Park");
    menu.AddItem("c5m3_cemetery", "Cemetery");
    menu.AddItem("c5m4_quarter", "Quarter");
    menu.AddItem("c5m5_bridge", "Bridge (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapColdSteam(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Cold Steam ==");
    menu.AddItem("c13m1_alpinecreek", "Alpine Creek");
    menu.AddItem("c13m2_southpinedraw", "South Pine Draw");
    menu.AddItem("c13m3_memorialbridge", "Memorial Bridge");
    menu.AddItem("c13m4_cutthroatcreek", "Cutthroat (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapNoMercy(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== No Mercy ==");
    menu.AddItem("c8m1_apartment", "Apartments");
    menu.AddItem("c8m2_subway", "Subway");
    menu.AddItem("c8m3_sewers", "Sewers");
    menu.AddItem("c8m4_interior", "Hospital");
    menu.AddItem("c8m5_rooftop", "Rooftop (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapCrashCourse(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Crash Course ==");
    menu.AddItem("c9m1_alleys", "The Alleys");
    menu.AddItem("c9m2_lots", "Truck Depot (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDeathToll(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Death Toll ==");
    menu.AddItem("c10m1_caves", "The Caves");
    menu.AddItem("c10m2_drainage", "The Drainage");
    menu.AddItem("c10m3_ranchhouse", "The Church");
    menu.AddItem("c10m4_mainstreet", "The Town");
    menu.AddItem("c10m5_houseboat", "Boathouse (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapDeadAir(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Dead Air ==");
    menu.AddItem("c11m1_greenhouse", "Greenhouse");
    menu.AddItem("c11m2_offices", "The Crane");
    menu.AddItem("c11m3_garage", "Construction");
    menu.AddItem("c11m4_terminal", "Terminal");
    menu.AddItem("c11m5_runway", "Runway (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapBloodHarvest(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== Blood Harvest ==");
    menu.AddItem("c12m1_hilltop", "Hilltop");
    menu.AddItem("c12m2_traintunnel", "Train Tunnel");
    menu.AddItem("c12m3_bridge", "Bridge");
    menu.AddItem("c12m4_barn", "The Station");
    menu.AddItem("c12m5_cornfield", "Farmhouse (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapTheSacrifice(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Sacrifice ==");
    menu.AddItem("c7m1_docks", "The Docks");
    menu.AddItem("c7m2_barge", "The Barge");
    menu.AddItem("c7m3_port", "The Port (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapTheLastStand(int client) {
    Menu menu = new Menu(Handler_MapsAction);
    menu.SetTitle("== The Last Stand ==");
    menu.AddItem("c14m1_junkyard", "The Junkyard");
    menu.AddItem("c14m2_lighthouse", "Lighthouse (Finale)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// ============================================================================
// ============================================================================


// -----------------------------------------------------------------------------
// 06. LEGACY CVAR MENU REMOVED
// -----------------------------------------------------------------------------
// All former CVar Settings controls now live directly inside Display Settings.
// No standalone CVar menu route remains.

// Kirin Better internal CVar config frontend removed by request.
// Restore Checkpoint and other independent Kirin Better-backed integrations are preserved.

public void Menu_WarpSettings(int client) {
    Menu menu = new Menu(Handler_WarpSettings);
    menu.SetTitle("== Warp Settings ==");

    menu.AddItem("warp_here", "Warp Here");
    menu.AddItem("warp_to_battle", "Warp to Battlefield");
    menu.AddItem("warp_to_cp", "Warp to Saferoom");
    menu.AddItem("warp_to_finale", "Warp to Finale");
    menu.AddItem("warp_far_here", "Warp Farthest Survivor Here");
    menu.AddItem("warp_to_start", "Warp To Start Area");
    menu.AddItem("siwarp", "SI Warp");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// ============================================================================
// WARP TARGET SUBMENU
// Digunakan hanya oleh:
//   Warp Here
//   Warp to Saferoom
//   Warp To Start Area
// ============================================================================
void Menu_WarpSurvivorTargets(int client)
{
    Menu menu = new Menu(Handler_WarpSurvivorTargets);

    if (StrEqual(g_sWarpTargetType[client], "warp_here"))
        menu.SetTitle("== Warp Here: Target ==");
    else if (StrEqual(g_sWarpTargetType[client], "warp_to_cp"))
        menu.SetTitle("== Warp Saferoom: Target ==");
    else
        menu.SetTitle("== Warp Start Area: Target ==");

    menu.AddItem("all", "All");
    menu.AddItem("bot", "Bot");
    menu.AddItem("me", "Only Me");

    menu.AddItem("coach", "Coach");
    menu.AddItem("gambler", "Nick");
    menu.AddItem("producer", "Rochelle");
    menu.AddItem("mechanic", "Ellis");
    menu.AddItem("namvet", "Bill");
    menu.AddItem("teenangst", "Zoey");
    menu.AddItem("manager", "Louis");
    menu.AddItem("biker", "Francis");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Submenu senarai 8 karakter (Dipanggil khas untuk warp_far_here)
void Menu_WarpCharacterList(int client) {
    Menu menu = new Menu(Handler_WarpCharacterList);
    menu.SetTitle("== Pilih Karakter Survivor ==");

    menu.AddItem("ellis", "Ellis");
    menu.AddItem("coach", "Coach");
    menu.AddItem("rochelle", "Rochelle");
    menu.AddItem("nick", "Nick");
    menu.AddItem("zoey", "Zoey");
    menu.AddItem("bill", "Bill");
    menu.AddItem("francis", "Francis");
    menu.AddItem("louis", "Louis");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Buka Menu Utama Infected Warp
public void Menu_InfectedWarpSettings(int client) {
    Menu menu = new Menu(Handler_InfectedWarpSettings);
    menu.SetTitle("== Special Infected Warp ==");
    
    menu.AddItem("inf_all", "All SI");
    menu.AddItem("inf_smoker", "Smoker");
    menu.AddItem("inf_boomer", "Boomer");
    menu.AddItem("inf_hunter", "Hunter");
    menu.AddItem("inf_spitter", "Spitter");
    menu.AddItem("inf_jockey", "Jockey");
    menu.AddItem("inf_charger", "Charger");
    menu.AddItem("inf_tank", "Tank");
    menu.AddItem("inf_witch", "Witch");
    menu.AddItem("inf_witch_bride", "Witch Bride");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public void Menu_TimeSettings(int client) {
    Menu menu = new Menu(Handler_TimeSettings);
    menu.SetTitle("== Select Time of Day ==");
    
    menu.AddItem("0", "Midnight (Witch)");
    menu.AddItem("1", "Dawn");
    menu.AddItem("2", "Morning");
    menu.AddItem("3", "Afternoon");
    menu.AddItem("4", "Dusk");
    menu.AddItem("5", "Evening");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public void Menu_KickPlayer(int client) {
    Menu menu = new Menu(Handler_KickPlayer);
    menu.SetTitle("Select Player to Kick:");
    
    char userid[10], name[MAX_NAME_LENGTH];
    
    for (int i = 1; i <= MaxClients; i++) {
        // Tambah syarat !IsFakeClient(i) supaya BOT DIBUANG dari senarai
        if (IsClientInGame(i) && !IsFakeClient(i)) { 
            GetClientName(i, name, sizeof(name));
            IntToString(GetClientUserId(i), userid, sizeof(userid));
            menu.AddItem(userid, name);
        }
    }
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public void Menu_AddBotSettings(int client) {
    Menu menu = new Menu(Handler_AddBotSettings);
    menu.SetTitle("== Add Bot Settings ==");
    
    // --- PILIHAN KUMPULAN (GROUP) ---
    menu.AddItem("add_4_l4d1", "[Group] Add 4 L4D1 Survivors");
    menu.AddItem("add_4_l4d2", "[Group] Add 4 L4D2 Survivors");
    
    // --- PILIHAN INDIVIDU L4D1 SURVIVORS ---
    menu.AddItem("bot_bill", "Add Bot: Bill");
    menu.AddItem("bot_zoey", "Add Bot: Zoey");
    menu.AddItem("bot_louis", "Add Bot: Louis");
    menu.AddItem("bot_francis", "Add Bot: Francis");
    
    // --- PILIHAN INDIVIDU L4D2 SURVIVORS ---
    menu.AddItem("bot_nick", "Add Bot: Nick");
    menu.AddItem("bot_ellis", "Add Bot: Ellis");
    menu.AddItem("bot_coach", "Add Bot: Coach");
    menu.AddItem("bot_rochelle", "Add Bot: Rochelle");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KickBotByName(int client) {
    Menu menu = new Menu(Handler_KickBotByName);
    menu.SetTitle("== Kick Bot ==");

    menu.AddItem("Bill", "Kick Bot: Bill");
    menu.AddItem("Zoey", "Kick Bot: Zoey");
    menu.AddItem("Louis", "Kick Bot: Louis");
    menu.AddItem("Francis", "Kick Bot: Francis");
    menu.AddItem("Nick", "Kick Bot: Nick");
    menu.AddItem("Ellis", "Kick Bot: Ellis");
    menu.AddItem("Coach", "Kick Bot: Coach");
    menu.AddItem("Rochelle", "Kick Bot: Rochelle");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --------------------------------------------------------------------------
// Menu utama.
// Nama function lama dikekalkan supaya menu lain dalam plugin tidak perlu
// diubah.
// --------------------------------------------------------------------------
// Survivor action menu.
// --------------------------------------------------------------------------
public void Menu_SurvivorActions(int client)
{
    Menu menu = new Menu(Handler_SurvivorActions);
    menu.SetTitle("== Survivor Menu ==");

    menu.AddItem("survivor_action_menu", "Survivor Actions");
    menu.AddItem("survivor_settings", "Survivor Status");
    menu.AddItem("survivor_gameplay", "Survivor Gameplay");
    menu.AddItem("survivor_fun", "Fun Player Controls");
    menu.AddItem("survivor_powers", "Survivor Powers");
    menu.AddItem("survivor_support", "Survivor Support / Companion");
    menu.AddItem("bot_management", "Bot Management");
    menu.AddItem("speak_player", "Speak Player");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --------------------------------------------------------------------------
// v0.28 Survivor menu reorganization.
// Gameplay backends stay unchanged; only their menu entry points moved here.
// --------------------------------------------------------------------------
void Menu_SurvivorPowers(int client)
{
    Menu menu = new Menu(Handler_SurvivorPowers);
    menu.SetTitle("== Survivor Powers ==");

    char label[96];

    ConVar infiniteAmmo = FindConVar("sv_infinite_ammo");
    bool infiniteOn = (infiniteAmmo != null && infiniteAmmo.BoolValue);
    Format(label, sizeof(label), "Infinite Ammo: %s", infiniteOn ? "ON" : "OFF");
    menu.AddItem("toggle_ammo", label);

    bool godOn = (GetEntProp(client, Prop_Data, "m_takedamage") == 0);
    Format(label, sizeof(label), "Godmode: %s", godOn ? "ON" : "OFF");
    menu.AddItem("toggle_god", label);

    ConVar openFire = FindConVar("sb_open_fire");
    bool openFireOn = (openFire != null && openFire.IntValue == 1);
    Format(label, sizeof(label), "Open Fire: %s", openFireOn ? "ON" : "OFF");
    menu.AddItem("toggle_sb_fire", label);

    menu.AddItem(
        "supershove",
        "Super Shove",
        SuperShoveIntegration_IsLoaded() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SurvivorSupport(int client)
{
    Menu menu = new Menu(Handler_SurvivorSupport);
    menu.SetTitle("== Survivor Support / Companion ==");

    menu.AddItem(
        "guardcat",
        "Guard Cat Drone",
        GuardCat_IsLoaded() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem(
        "undeadsurvivors",
        "Undead Survivors",
        UndeadSurvivorsIntegration_IsLoaded() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem("cfmenu", "Finale Soldiers");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_SurvivorActionCommands(int client)
{
    Menu menu = new Menu(Handler_SurvivorActionCommands);
    menu.SetTitle("== Survivor Actions ==");

    menu.AddItem("surv_action_kill", "Kill");
    menu.AddItem("surv_action_ignite", "Ignite");
    menu.AddItem("surv_action_extinguish", "Extinguish");
    menu.AddItem("surv_action_vomit", "Vomit");
    menu.AddItem("surv_action_stagger", "Stagger");
    menu.AddItem("surv_action_incap", "Incap Player");
    menu.AddItem("surv_action_chase", "Chase Player");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SurvivorPunishTargets(int client, const char[] actionName, const char[] titleText)
{
    Menu menu = new Menu(Handler_SurvivorPunishTargets);
    menu.SetTitle("== %s ==", titleText);

    char info[64], label[96];

    Format(info, sizeof(info), "%s|all", actionName);
    menu.AddItem(info, "All Survivors");

    if (StrEqual(actionName, "incap"))
    {
        Format(info, sizeof(info), "%s|bots", actionName);
        menu.AddItem(info, "Bots");
    }
    else if (StrEqual(actionName, "chase"))
    {
        Format(info, sizeof(info), "%s|stop", actionName);
        menu.AddItem(info, "Stop Chase");
    }

    Format(info, sizeof(info), "%s|me", actionName);
    menu.AddItem(info, "Only Me");

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 2)
            continue;

        Format(info, sizeof(info), "%s|%d", actionName, GetClientUserId(i));
        Format(label, sizeof(label), "%N%s", i, IsFakeClient(i) ? " [BOT]" : "");
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SurvivorBotManagement(int client)
{
    Menu menu = new Menu(Handler_SurvivorBotManagement);
    menu.SetTitle("== Bot Management ==");
    menu.AddItem("add_bot_settings", "Add Bot Settings");
    menu.AddItem("take_control", "Take Control Bot");
    menu.AddItem("kick_bot", "Kick Bot");
    menu.AddItem("kick_all_bots", "Kick All Bots");
    menu.AddItem("left4bots", "Left4Bots2 / L4B2");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --------------------------------------------------------------------------
// Survivor target menu.
// Kill retains Bot + Only Me exactly as requested. Other actions also expose
// Bot + Only Me so every action uses the same target system.
// --------------------------------------------------------------------------
void Menu_SurvivorActionTargets(int client, ActionType action)
{
    Menu menu = new Menu(Handler_SurvivorActionTargets);

    char actionName[32];
    GetActionName(action, actionName, sizeof(actionName));

    char title[128];
    Format(title, sizeof(title), "== %s Survivor ==", actionName);
    menu.SetTitle(title);

    char info[64];

    Format(info, sizeof(info), "%d|all", action);
    menu.AddItem(info, "All");

    Format(info, sizeof(info), "%d|bot", action);
    menu.AddItem(info, "Bot");

    Format(info, sizeof(info), "%d|me", action);
    menu.AddItem(info, "Only Me");

    Format(info, sizeof(info), "%d|coach", action);
    menu.AddItem(info, "Coach");
    Format(info, sizeof(info), "%d|gambler", action);
    menu.AddItem(info, "Nick");
    Format(info, sizeof(info), "%d|producer", action);
    menu.AddItem(info, "Rochelle");
    Format(info, sizeof(info), "%d|mechanic", action);
    menu.AddItem(info, "Ellis");
    Format(info, sizeof(info), "%d|namvet", action);
    menu.AddItem(info, "Bill");
    Format(info, sizeof(info), "%d|teenangst", action);
    menu.AddItem(info, "Zoey");
    Format(info, sizeof(info), "%d|manager", action);
    menu.AddItem(info, "Louis");
    Format(info, sizeof(info), "%d|biker", action);
    menu.AddItem(info, "Francis");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --------------------------------------------------------------------------
// Infected action menu.
// --------------------------------------------------------------------------
public void Menu_InfectedActions(int client)
{
    Menu menu = new Menu(Handler_InfectedActions);
    menu.SetTitle("== Infected Actions ==");

    menu.AddItem("inf_action_kill", "Kill");
    menu.AddItem("inf_action_ignite", "Ignite");
    menu.AddItem("inf_action_extinguish", "Extinguish");
    menu.AddItem("inf_action_vomit", "Vomit");
    menu.AddItem("inf_action_stagger", "Stagger");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --------------------------------------------------------------------------
// Infected target menu.
// --------------------------------------------------------------------------
void Menu_InfectedActionTargets(int client, ActionType action)
{
    Menu menu = new Menu(Handler_InfectedActionTargets);

    char actionName[32];
    GetActionName(action, actionName, sizeof(actionName));

    char title[128];
    Format(title, sizeof(title), "== %s Infected ==", actionName);
    menu.SetTitle(title);

    char info[64];

    Format(info, sizeof(info), "%d|all", action);
    menu.AddItem(info, "All");

    Format(info, sizeof(info), "%d|boomer", action);
    menu.AddItem(info, "Boomer");
    Format(info, sizeof(info), "%d|smoker", action);
    menu.AddItem(info, "Smoker");
    Format(info, sizeof(info), "%d|hunter", action);
    menu.AddItem(info, "Hunter");
    Format(info, sizeof(info), "%d|spitter", action);
    menu.AddItem(info, "Spitter");
    Format(info, sizeof(info), "%d|jockey", action);
    menu.AddItem(info, "Jockey");
    Format(info, sizeof(info), "%d|charger", action);
    menu.AddItem(info, "Charger");
    Format(info, sizeof(info), "%d|tank", action);
    menu.AddItem(info, "Tank");
    Format(info, sizeof(info), "%d|witch", action);
    menu.AddItem(info, "Witch");
    Format(info, sizeof(info), "%d|witch_bride", action);
    menu.AddItem(info, "Witch Bride");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// --------------------------------------------------------------------------
// v73.68.30.22.5.4 - Infected management additions.
// --------------------------------------------------------------------------
void Menu_ReleaseVictim(int client)
{
    Menu menu = new Menu(Handler_ReleaseVictim);
    menu.SetTitle("== Release Victim ==");
    menu.AddItem("all", "All Pinners");
    menu.AddItem("smoker", "Smoker");
    menu.AddItem("hunter", "Hunter");
    menu.AddItem("jockey", "Jockey");
    menu.AddItem("charger", "Charger");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_WitchAggroManager(int client)
{
    Menu menu = new Menu(Handler_WitchAggroManager);
    menu.SetTitle("== Witch Aggro Manager ==");
    menu.AddItem("calm_witch", "Calm Witch");
    menu.AddItem("calm_bride", "Calm Witch Bride");
    menu.AddItem("calm_all", "Calm All Witches");
    menu.AddItem("aggro_witch", "Aggro Witch -> Survivor");
    menu.AddItem("aggro_bride", "Aggro Bride -> Survivor");
    menu.AddItem("aggro_all", "Aggro All -> Survivor");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_WitchAggroTargets(int client)
{
    Menu menu = new Menu(Handler_WitchAggroTargets);
    menu.SetTitle("== Witch Target Survivor ==");

    int count = 0;
    char info[16], name[MAX_NAME_LENGTH];
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i))
            continue;

        IntToString(GetClientUserId(i), info, sizeof(info));
        GetClientName(i, name, sizeof(name));
        menu.AddItem(info, name);
        count++;
    }

    if (count == 0)
        menu.AddItem("none", "No alive survivor", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_HumanTankControl(int client)
{
    Menu menu = new Menu(Handler_HumanTankControl);
    menu.SetTitle("== Human Tank Control ==");

    char label[96];
    Format(label, sizeof(label), "Human Player Tank: [%s]", g_bKirinHumanPlayerTank ? "ON" : "OFF");
    menu.AddItem("human_tank_toggle", label);

    Format(label, sizeof(label), "Instant Tank Swap: [%s]", g_bKirinInstantTankSwap ? "ON" : "OFF");
    menu.AddItem("instant_swap_toggle", label);

    int tank = KirinTank_FindCurrentTank();
    menu.AddItem(
        "swap_tank",
        "Swap Tank To...",
        (g_bKirinInstantTankSwap && tank > 0) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    if (tank > 0)
    {
        Format(label, sizeof(label), "Current Tank: %N%s", tank, IsFakeClient(tank) ? " [BOT]" : " [HUMAN]");
        menu.AddItem("status", label, ITEMDRAW_DISABLED);
    }
    else
    {
        menu.AddItem("status", "Current Tank: None", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_TankSwapTargets(int client)
{
    Menu menu = new Menu(Handler_TankSwapTargets);
    menu.SetTitle("== Swap Tank To ==");

    int tank = KirinTank_FindCurrentTank();
    if (tank <= 0)
    {
        menu.AddItem("none", "No active Tank", ITEMDRAW_DISABLED);
    }
    else
    {
        menu.AddItem("ai", "AI Bot", IsFakeClient(tank) ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);

        int count = 0;
        char info[16], label[MAX_NAME_LENGTH + 24];
        for (int i = 1; i <= MaxClients; i++)
        {
            if (i == tank || !IsClientInGame(i) || IsFakeClient(i) || GetClientTeam(i) != 3)
                continue;

            if (IsPlayerAlive(i) && GetEntProp(i, Prop_Send, "m_zombieClass") == 8)
                continue;

            IntToString(GetClientUserId(i), info, sizeof(info));
            Format(label, sizeof(label), "%N [HUMAN]", i);
            menu.AddItem(info, label);
            count++;
        }

        if (count == 0)
            menu.AddItem("nohuman", "No other human infected", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_PlayableWitch(int client)
{
    if (!PlayableWitch_IsLoaded())
    {
        PlayableWitch_PrintStatus(client);
        Menu_Spawn(client);
        return;
    }

    Menu menu = new Menu(Handler_PlayableWitch);
    menu.SetTitle("== Playable Witch Integration ==");

    int enable = PlayableWitch_GetInt("l4d_witch_enable", 2);
    int team = PlayableWitch_GetInt("l4d_witch_team", 1);
    char label[128], mode[32], teamText[32];

    if (enable == 0) strcopy(mode, sizeof(mode), "Disabled");
    else if (enable == 1) strcopy(mode, sizeof(mode), "Coop Only");
    else strcopy(mode, sizeof(mode), "All Modes");

    if (team == 2) strcopy(teamText, sizeof(teamText), "Survivor Only");
    else if (team == 3) strcopy(teamText, sizeof(teamText), "Infected Only");
    else strcopy(teamText, sizeof(teamText), "Both Teams");

    Format(label, sizeof(label), "Enable: %s", mode);
    menu.AddItem("enable", label);
    Format(label, sizeof(label), "Allowed Team: %s", teamText);
    menu.AddItem("team", label);

    Format(label, sizeof(label), "Primary Damage: %d", PlayableWitch_GetInt("l4d_witch_damage_primary", 100));
    menu.AddItem("primary", label);
    Format(label, sizeof(label), "Secondary Damage: %d", PlayableWitch_GetInt("l4d_witch_damage_secondary", 20));
    menu.AddItem("secondary", label);

    menu.AddItem("help", "Control Help");
    menu.AddItem("status", "Check Integration");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_PlayableWitchDamage(int client, bool primary)
{
    Menu menu = new Menu(Handler_PlayableWitchDamage);
    if (primary)
        menu.SetTitle("== Witch Primary Damage ==");
    else
        menu.SetTitle("== Witch Secondary Damage ==");

    static const int primaryValues[] = {25, 50, 75, 100, 125, 150, 200, 300, 500};
    static const int secondaryValues[] = {5, 10, 15, 20, 25, 30, 40, 50, 75, 100};

    char info[24], label[32];
    if (primary)
    {
        for (int i = 0; i < sizeof(primaryValues); i++)
        {
            Format(info, sizeof(info), "p|%d", primaryValues[i]);
            IntToString(primaryValues[i], label, sizeof(label));
            menu.AddItem(info, label);
        }
    }
    else
    {
        for (int i = 0; i < sizeof(secondaryValues); i++)
        {
            Format(info, sizeof(info), "s|%d", secondaryValues[i]);
            IntToString(secondaryValues[i], label, sizeof(label));
            menu.AddItem(info, label);
        }
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public void Menu_SurvivorSettings(int client)
{
    Menu menu = new Menu(Handler_SurvivorSettings);
    menu.SetTitle("== Survivor Status ==");

    menu.AddItem("surv_maxhealth", "Max Health");
    menu.AddItem("surv_defib", "Defibrillator");
    menu.AddItem("surv_respawn", "Respawn");
    menu.AddItem("surv_freeze", "Freeze");
    menu.AddItem("surv_hurt", "Hurt");
    menu.AddItem("surv_revive", "Revive");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SurvivorTargets(int client, SurvivorActionType action)
{
    Menu menu = new Menu(Handler_SurvivorTargets);

    char actionName[32];
    GetSurvivorActionName(action, actionName, sizeof(actionName));

    char title[96];
    Format(title, sizeof(title), "== %s Survivor ==", actionName);
    menu.SetTitle(title);

    char info[64];

    Format(info, sizeof(info), "%d|all", action);
    menu.AddItem(info, "All");

    Format(info, sizeof(info), "%d|bot", action);
    menu.AddItem(info, "Bot");

    Format(info, sizeof(info), "%d|me", action);
    menu.AddItem(info, "Only Me");

    Format(info, sizeof(info), "%d|coach", action);
    menu.AddItem(info, "Coach");

    Format(info, sizeof(info), "%d|gambler", action);
    menu.AddItem(info, "Nick");

    Format(info, sizeof(info), "%d|producer", action);
    menu.AddItem(info, "Rochelle");

    Format(info, sizeof(info), "%d|mechanic", action);
    menu.AddItem(info, "Ellis");

    Format(info, sizeof(info), "%d|namvet", action);
    menu.AddItem(info, "Bill");

    Format(info, sizeof(info), "%d|teenangst", action);
    menu.AddItem(info, "Zoey");

    Format(info, sizeof(info), "%d|manager", action);
    menu.AddItem(info, "Louis");

    Format(info, sizeof(info), "%d|biker", action);
    menu.AddItem(info, "Francis");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFire(int client)
{
    char preset[48], target[24], label[128];
    int color[4];
    float defaultDamage, defaultRadius, defaultHeight, defaultDuration;
    GascanFire_GetPreset(g_iGasFirePreset, preset, sizeof(preset), color, defaultDamage, defaultRadius, defaultHeight, defaultDuration);
    GascanFire_GetTargetName(g_iGasFireTargetMode, target, sizeof(target));

    Menu menu = new Menu(Handler_GascanFire);
    menu.SetTitle(
        "== Gascan Fire ==\n%s | %s\nD%.0f R%.0f H%.0f T%.0fs",
        preset,
        target,
        g_fGasFireDamage,
        g_fGasFireRadius,
        g_fGasFireHeight,
        g_fGasFireDuration
    );

    menu.AddItem("spawn_aim", "Spawn at Aim");
    Format(label, sizeof(label), "Set Coordinate [Auto Spawn %s]", g_bGasFireAutoSpawnOnSet ? "ON" : "OFF");
    menu.AddItem("set_coord", label);
    menu.AddItem("spawn_saved", "Spawn Saved Coordinate", g_bGasFireHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("color", "Fire Color / Type");
    menu.AddItem("geometry", "Radius / Height / Duration");
    menu.AddItem("config", "Config / Target Teams");
    menu.AddItem("info", "Info / Coordinate");
    menu.AddItem("remove_last", "Remove Last Fire");
    menu.AddItem("remove_all", "Remove All Fire");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFireColors(int client)
{
    Menu menu = new Menu(Handler_GascanFireColors);
    menu.SetTitle("== Gascan Fire: 15 Colors ==");

    for (int preset = 0; preset < 15; preset++)
    {
        char name[48], info[8], label[128];
        int color[4];
        float damage, radius, height, duration;
        GascanFire_GetPreset(preset, name, sizeof(name), color, damage, radius, height, duration);
        IntToString(preset, info, sizeof(info));
        Format(label, sizeof(label), "%s [D%.0f R%.0f H%.0f T%.0fs]%s", name, damage, radius, height, duration, preset == g_iGasFirePreset ? " *" : "");
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFireGeometry(int client)
{
    Menu menu = new Menu(Handler_GascanFireGeometry);
    char label[96];
    menu.SetTitle("== Gascan Fire Geometry ==");
    Format(label, sizeof(label), "Radius: %.0f", g_fGasFireRadius); menu.AddItem("radius", label);
    Format(label, sizeof(label), "Height: %.0f", g_fGasFireHeight); menu.AddItem("height", label);
    if (g_fGasFireDuration <= 0.0) strcopy(label, sizeof(label), "Duration: Unlimited");
    else Format(label, sizeof(label), "Duration: %.0f sec", g_fGasFireDuration);
    menu.AddItem("duration", label);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFireRadius(int client)
{
    Menu menu = new Menu(Handler_GascanFireRadius);
    menu.SetTitle("== Gascan Fire Radius ==\nCurrent: %.0f", g_fGasFireRadius);
    menu.AddItem("92", "92 (Compact)");
    menu.AddItem("120", "120");
    menu.AddItem("150", "150");
    menu.AddItem("170", "170");
    menu.AddItem("200", "200");
    menu.AddItem("250", "250");
    menu.AddItem("350", "350");
    menu.AddItem("500", "500");
    menu.AddItem("750", "750");
    menu.AddItem("1000", "1000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFireHeight(int client)
{
    Menu menu = new Menu(Handler_GascanFireHeight);
    menu.SetTitle("== Gascan Fire Height ==\nCurrent: %.0f", g_fGasFireHeight);
    menu.AddItem("75", "75");
    menu.AddItem("100", "100");
    menu.AddItem("120", "120");
    menu.AddItem("150", "150");
    menu.AddItem("180", "180");
    menu.AddItem("250", "250");
    menu.AddItem("300", "300");
    menu.AddItem("500", "500");
    menu.AddItem("719", "719");
    menu.AddItem("1000", "1000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFireDuration(int client)
{
    Menu menu = new Menu(Handler_GascanFireDuration);
    menu.SetTitle("== Gascan Fire Duration ==\nCurrent: %.0f", g_fGasFireDuration);
    menu.AddItem("0", "Unlimited");
    menu.AddItem("5", "5 seconds");
    menu.AddItem("10", "10 seconds");
    menu.AddItem("12", "12 seconds");
    menu.AddItem("15", "15 seconds");
    menu.AddItem("18", "18 seconds");
    menu.AddItem("20", "20 seconds");
    menu.AddItem("30", "30 seconds");
    menu.AddItem("45", "45 seconds");
    menu.AddItem("60", "60 seconds");
    menu.AddItem("120", "2 minutes");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFireConfig(int client)
{
    Menu menu = new Menu(Handler_GascanFireConfig);
    char label[96], target[24];
    GascanFire_GetTargetName(g_iGasFireTargetMode, target, sizeof(target));
    menu.SetTitle("== Gascan Fire Config ==");
    Format(label, sizeof(label), "Target Teams: %s", target); menu.AddItem("target", label);
    Format(label, sizeof(label), "Auto Spawn on Set: %s", g_bGasFireAutoSpawnOnSet ? "ON" : "OFF"); menu.AddItem("autospawn", label);
    menu.AddItem("reset", "Reset Current Color Defaults");
    menu.AddItem("clear_coord", "Clear Saved Coordinate", g_bGasFireHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GascanFireTargets(int client)
{
    Menu menu = new Menu(Handler_GascanFireTargets);
    menu.SetTitle("== Gascan Fire Target ==");
    menu.AddItem("0", "Both: Team 2 + Team 3");
    menu.AddItem("2", "Team 2 Only");
    menu.AddItem("3", "Team 3 Only");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmoke(int client)
{
    char label[128], target[24], duration[24];
    SmokerSmoke_GetTargetName(g_iSmokerSmokeTargetMode, target, sizeof(target));
    if (g_fSmokerSmokeDuration <= 0.0)
        strcopy(duration, sizeof(duration), "INF");
    else
        Format(duration, sizeof(duration), "%.0fs", g_fSmokerSmokeDuration);

    Menu menu = new Menu(Handler_SmokerSmoke);
    menu.SetTitle(
        "== Smoker Smoke ==\nDefault Cloud | %s\nD%.1f R%.0f H%.0f T%s @ %.2fs",
        target,
        g_fSmokerSmokeDamage,
        g_fSmokerSmokeRadius,
        g_fSmokerSmokeHeight,
        duration,
        g_fSmokerSmokeTick
    );
    menu.AddItem("spawn_aim", "Spawn at Aim");
    Format(label, sizeof(label), "Set Coordinate [Auto Spawn %s]", g_bSmokerSmokeAutoSpawnOnSet ? "ON" : "OFF");
    menu.AddItem("set_coord", label);
    menu.AddItem("spawn_saved", "Spawn Saved Coordinate", g_bSmokerSmokeHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("settings", "Damage / Geometry / Tick");
    menu.AddItem("config", "Config / Target Teams");
    menu.AddItem("info", "Info / Coordinate");
    menu.AddItem("remove_last", "Remove Last Smoke");
    menu.AddItem("remove_all", "Remove All Smoke");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeSettings(int client)
{
    char label[96];
    Menu menu = new Menu(Handler_SmokerSmokeSettings);
    menu.SetTitle("== Smoker Smoke Settings ==");
    Format(label, sizeof(label), "Damage / Tick: %.1f", g_fSmokerSmokeDamage); menu.AddItem("damage", label);
    Format(label, sizeof(label), "Radius: %.0f", g_fSmokerSmokeRadius); menu.AddItem("radius", label);
    Format(label, sizeof(label), "Height: %.0f", g_fSmokerSmokeHeight); menu.AddItem("height", label);
    if (g_fSmokerSmokeDuration <= 0.0) strcopy(label, sizeof(label), "Duration: Unlimited");
    else Format(label, sizeof(label), "Duration: %.0f sec", g_fSmokerSmokeDuration);
    menu.AddItem("duration", label);
    Format(label, sizeof(label), "Tick Interval: %.2f sec", g_fSmokerSmokeTick); menu.AddItem("tick", label);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeDamage(int client)
{
    Menu menu = new Menu(Handler_SmokerSmokeDamage);
    menu.SetTitle("== Smoke Damage / Tick ==\nCurrent: %.1f", g_fSmokerSmokeDamage);
    menu.AddItem("0", "0 (Visual only)");
    menu.AddItem("1", "1");
    menu.AddItem("2", "2");
    menu.AddItem("3", "3 (Default)");
    menu.AddItem("5", "5");
    menu.AddItem("8", "8");
    menu.AddItem("10", "10");
    menu.AddItem("15", "15");
    menu.AddItem("20", "20");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeRadius(int client)
{
    Menu menu = new Menu(Handler_SmokerSmokeRadius);
    menu.SetTitle("== Smoke Radius ==\nCurrent: %.0f", g_fSmokerSmokeRadius);
    menu.AddItem("100", "100");
    menu.AddItem("140", "140");
    menu.AddItem("180", "180 (Default)");
    menu.AddItem("220", "220");
    menu.AddItem("300", "300");
    menu.AddItem("400", "400");
    menu.AddItem("500", "500");
    menu.AddItem("750", "750");
    menu.AddItem("1000", "1000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeHeight(int client)
{
    Menu menu = new Menu(Handler_SmokerSmokeHeight);
    menu.SetTitle("== Smoke Height ==\nCurrent: %.0f", g_fSmokerSmokeHeight);
    menu.AddItem("60", "60");
    menu.AddItem("100", "100");
    menu.AddItem("140", "140 (Default)");
    menu.AddItem("180", "180");
    menu.AddItem("250", "250");
    menu.AddItem("350", "350");
    menu.AddItem("500", "500");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeDuration(int client)
{
    Menu menu = new Menu(Handler_SmokerSmokeDuration);
    menu.SetTitle("== Smoke Duration ==\nCurrent: %.0f", g_fSmokerSmokeDuration);
    menu.AddItem("0", "Unlimited");
    menu.AddItem("5", "5 seconds");
    menu.AddItem("10", "10 seconds");
    menu.AddItem("15", "15 seconds");
    menu.AddItem("20", "20 seconds (Default)");
    menu.AddItem("30", "30 seconds");
    menu.AddItem("45", "45 seconds");
    menu.AddItem("60", "60 seconds");
    menu.AddItem("120", "2 minutes");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeTickInterval(int client)
{
    Menu menu = new Menu(Handler_SmokerSmokeTickInterval);
    menu.SetTitle("== Smoke Tick Interval ==\nCurrent: %.2f sec", g_fSmokerSmokeTick);
    menu.AddItem("0.25", "0.25 sec");
    menu.AddItem("0.50", "0.50 sec");
    menu.AddItem("0.75", "0.75 sec");
    menu.AddItem("1.00", "1.00 sec (Default)");
    menu.AddItem("1.50", "1.50 sec");
    menu.AddItem("2.00", "2.00 sec");
    menu.AddItem("3.00", "3.00 sec");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeConfig(int client)
{
    char label[96], target[24];
    SmokerSmoke_GetTargetName(g_iSmokerSmokeTargetMode, target, sizeof(target));

    Menu menu = new Menu(Handler_SmokerSmokeConfig);
    menu.SetTitle("== Smoker Smoke Config ==");
    Format(label, sizeof(label), "Target Teams: %s", target); menu.AddItem("target", label);
    Format(label, sizeof(label), "Auto Spawn on Set: %s", g_bSmokerSmokeAutoSpawnOnSet ? "ON" : "OFF"); menu.AddItem("autospawn", label);
    menu.AddItem("reset", "Reset Smoke Defaults");
    menu.AddItem("clear_coord", "Clear Saved Coordinate", g_bSmokerSmokeHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SmokerSmokeTargets(int client)
{
    Menu menu = new Menu(Handler_SmokerSmokeTargets);
    menu.SetTitle("== Smoker Smoke Target ==");
    menu.AddItem("0", "Both: Team 2 + Team 3");
    menu.AddItem("2", "Team 2 Only");
    menu.AddItem("3", "Team 3 Only");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcid(int client)
{
    char label[128], target[24], duration[24];
    SpitterAcid_GetTargetName(g_iSpitterAcidTargetMode, target, sizeof(target));
    if (g_fSpitterAcidDuration <= 0.0)
        strcopy(duration, sizeof(duration), "INF");
    else
        Format(duration, sizeof(duration), "%.0fs", g_fSpitterAcidDuration);

    Menu menu = new Menu(Handler_SpitterAcid);
    menu.SetTitle(
        "== Spitter Acid ==\nOriginal Acid Pool | %s\nD%.1f R%.0f H%.0f T%s @ %.2fs",
        target,
        g_fSpitterAcidDamage,
        g_fSpitterAcidRadius,
        g_fSpitterAcidHeight,
        duration,
        g_fSpitterAcidTick
    );
    menu.AddItem("spawn_aim", "Spawn at Aim");
    Format(label, sizeof(label), "Set Coordinate [Auto Spawn %s]", g_bSpitterAcidAutoSpawnOnSet ? "ON" : "OFF");
    menu.AddItem("set_coord", label);
    menu.AddItem("spawn_saved", "Spawn Saved Coordinate", g_bSpitterAcidHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("settings", "Damage / Geometry / Tick");
    menu.AddItem("config", "Config / Target Teams");
    menu.AddItem("info", "Info / Coordinate");
    menu.AddItem("remove_last", "Remove Last Acid");
    menu.AddItem("remove_all", "Remove All Acid");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidSettings(int client)
{
    char label[96];
    Menu menu = new Menu(Handler_SpitterAcidSettings);
    menu.SetTitle("== Spitter Acid Settings ==");
    Format(label, sizeof(label), "Damage / Tick: %.1f", g_fSpitterAcidDamage); menu.AddItem("damage", label);
    Format(label, sizeof(label), "Radius: %.0f", g_fSpitterAcidRadius); menu.AddItem("radius", label);
    Format(label, sizeof(label), "Height: %.0f", g_fSpitterAcidHeight); menu.AddItem("height", label);
    if (g_fSpitterAcidDuration <= 0.0) strcopy(label, sizeof(label), "Duration: Unlimited");
    else Format(label, sizeof(label), "Duration: %.0f sec", g_fSpitterAcidDuration);
    menu.AddItem("duration", label);
    Format(label, sizeof(label), "Tick Interval: %.2f sec", g_fSpitterAcidTick); menu.AddItem("tick", label);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidDamage(int client)
{
    Menu menu = new Menu(Handler_SpitterAcidDamage);
    menu.SetTitle("== Acid Damage / Tick ==\nCurrent: %.1f", g_fSpitterAcidDamage);
    menu.AddItem("0", "0 (Visual only)");
    menu.AddItem("1", "1");
    menu.AddItem("2", "2");
    menu.AddItem("4", "4 (Default)");
    menu.AddItem("6", "6");
    menu.AddItem("8", "8");
    menu.AddItem("10", "10");
    menu.AddItem("15", "15");
    menu.AddItem("20", "20");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidRadius(int client)
{
    Menu menu = new Menu(Handler_SpitterAcidRadius);
    menu.SetTitle("== Acid Radius ==\nCurrent: %.0f", g_fSpitterAcidRadius);
    menu.AddItem("100", "100");
    menu.AddItem("140", "140");
    menu.AddItem("170", "170 (Default)");
    menu.AddItem("220", "220");
    menu.AddItem("300", "300");
    menu.AddItem("400", "400");
    menu.AddItem("500", "500");
    menu.AddItem("750", "750");
    menu.AddItem("1000", "1000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidHeight(int client)
{
    Menu menu = new Menu(Handler_SpitterAcidHeight);
    menu.SetTitle("== Acid Height ==\nCurrent: %.0f", g_fSpitterAcidHeight);
    menu.AddItem("40", "40");
    menu.AddItem("60", "60");
    menu.AddItem("90", "90 (Default)");
    menu.AddItem("120", "120");
    menu.AddItem("180", "180");
    menu.AddItem("250", "250");
    menu.AddItem("350", "350");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidDuration(int client)
{
    Menu menu = new Menu(Handler_SpitterAcidDuration);
    menu.SetTitle("== Acid Duration ==\nCurrent: %.0f", g_fSpitterAcidDuration);
    menu.AddItem("0", "Unlimited");
    menu.AddItem("5", "5 seconds");
    menu.AddItem("8", "8 seconds");
    menu.AddItem("12", "12 seconds (Default)");
    menu.AddItem("15", "15 seconds");
    menu.AddItem("20", "20 seconds");
    menu.AddItem("30", "30 seconds");
    menu.AddItem("45", "45 seconds");
    menu.AddItem("60", "60 seconds");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidTickInterval(int client)
{
    Menu menu = new Menu(Handler_SpitterAcidTickInterval);
    menu.SetTitle("== Acid Tick Interval ==\nCurrent: %.2f sec", g_fSpitterAcidTick);
    menu.AddItem("0.25", "0.25 sec");
    menu.AddItem("0.50", "0.50 sec (Default)");
    menu.AddItem("0.75", "0.75 sec");
    menu.AddItem("1.00", "1.00 sec");
    menu.AddItem("1.50", "1.50 sec");
    menu.AddItem("2.00", "2.00 sec");
    menu.AddItem("3.00", "3.00 sec");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidConfig(int client)
{
    char label[96], target[24];
    SpitterAcid_GetTargetName(g_iSpitterAcidTargetMode, target, sizeof(target));

    Menu menu = new Menu(Handler_SpitterAcidConfig);
    menu.SetTitle("== Spitter Acid Config ==");
    Format(label, sizeof(label), "Target Teams: %s", target); menu.AddItem("target", label);
    Format(label, sizeof(label), "Auto Spawn on Set: %s", g_bSpitterAcidAutoSpawnOnSet ? "ON" : "OFF"); menu.AddItem("autospawn", label);
    menu.AddItem("reset", "Reset Acid Defaults");
    menu.AddItem("clear_coord", "Clear Saved Coordinate", g_bSpitterAcidHasSavedPos ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpitterAcidTargets(int client)
{
    Menu menu = new Menu(Handler_SpitterAcidTargets);
    menu.SetTitle("== Spitter Acid Target ==");
    menu.AddItem("0", "Both: Team 2 + Team 3");
    menu.AddItem("2", "Team 2 Only");
    menu.AddItem("3", "Team 3 Only");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// ============================================================================
// EVENT SETTINGS
// ============================================================================
public void Menu_EventSettings(int client)
{
    Menu menu = new Menu(Handler_EventSettings);
    menu.SetTitle("== Event Settings ==");

    // Event order: campaign controls first, then fire/environment tools.
    menu.AddItem("event_finale", "Finale");
    menu.AddItem("event_rescue", "Rescue");
    menu.AddItem("event_gascanfire", "Gascan Fire");
    menu.AddItem("event_smokersmoke", "Smoker Smoke");
    menu.AddItem("event_spitteracid", "Spitter Acid");
    menu.AddItem("event_dropfire", "Drop Fire");
    menu.AddItem("event_spit", "Drop Spit");
    menu.AddItem("event_timescale", "Timescale / Motion");
    menu.AddItem("event_fog", "Fog Presets");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 1. ADMIN MENU -> MANAGE ADMINS / BAN (SourceMod-native)
// -----------------------------------------------------------------------------
void Menu_KirinManageAdmins(int client)
{
    Menu menu = new Menu(Handler_KirinManageAdmins);
    menu.SetTitle("== Admin: Manage Admins ==");

    menu.AddItem("add", "Add Admin");
    menu.AddItem("remove", "Remove Admin");
    menu.AddItem("ban", "Ban Player");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinNativeAdminTargets(int client, const char[] command, const char[] titleText)
{
    Menu menu = new Menu(Handler_KirinNativeAdminTargets);
    menu.SetTitle("== %s ==", titleText);

    char info[64], label[96];
    bool any = false;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i))
            continue;
        if (StrEqual(command, "ban") && i == client)
            continue;

        Format(info, sizeof(info), "%s|%d", command, GetClientUserId(i));
        Format(label, sizeof(label), "%N", i);
        menu.AddItem(info, label);
        any = true;
    }

    if (!any)
        menu.AddItem("none", "No human targets available", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 2. SURVIVOR MENU -> GAMEPLAY SETTINGS (only missing ClientMenu presets)
// -----------------------------------------------------------------------------
void Menu_SurvivorGameplaySettings(int client)
{
    Menu menu = new Menu(Handler_SurvivorGameplaySettings);
    menu.SetTitle("== Survivor Gameplay ==");

    char label[96];
    bool crawling = Kirin_GetCvarIntValue("survivor_allow_crawling", 0) != 0;
    Format(label, sizeof(label), "Crawling: [%s]", crawling ? "ON" : "OFF");
    menu.AddItem("crawling", label);

    bool fastCrawl = Kirin_GetCvarFloatValue("survivor_crouch_speed", 75.0) > 100.0 ||
                     Kirin_GetCvarFloatValue("survivor_crawl_speed", 15.0) > 30.0;
    Format(label, sizeof(label), "Fast Crouch/Crawl: [%s]", fastCrawl ? "ON" : "OFF");
    menu.AddItem("fast_crawl", label);

    bool bleed = Kirin_GetCvarFloatValue("pain_pills_decay_rate", 0.0) > 0.01 ||
                 Kirin_GetCvarFloatValue("survivor_incap_decay_rate", 0.0) > 0.01;
    Format(label, sizeof(label), "Bleed Out: [%s]", bleed ? "ON" : "OFF");
    menu.AddItem("bleed", label);

    bool fastHeal = Kirin_GetCvarFloatValue("first_aid_kit_use_duration", 5.0) <= 3.0 &&
                    Kirin_GetCvarFloatValue("survivor_revive_duration", 5.0) <= 3.0;
    Format(label, sizeof(label), "Fast Heal/Revive: [%s]", fastHeal ? "ON" : "OFF");
    menu.AddItem("fast_heal", label);

    bool hpUpgrade = Kirin_GetCvarFloatValue("first_aid_heal_percent", 0.8) >= 0.99 &&
                     Kirin_GetCvarIntValue("pain_pills_health_value", 50) >= 100;
    Format(label, sizeof(label), "Upgrade HP Preset: [%s]", hpUpgrade ? "ON" : "OFF");
    menu.AddItem("upgrade_hp", label);

    bool glow = Kirin_GetCvarIntValue("sv_disable_glow_survivors", 0) == 0;
    Format(label, sizeof(label), "Survivor Glow: [%s]", glow ? "ON" : "OFF");
    menu.AddItem("survivor_glow", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 3. SURVIVOR MENU -> FUN PLAYER (missing only: Fly, Eject, Bash)
// Max Health already exists in Survivor Status; Speed/Gravity stay in Movement.
// -----------------------------------------------------------------------------
void Menu_SurvivorFunControls(int client)
{
    Menu menu = new Menu(Handler_SurvivorFunControls);
    menu.SetTitle("== Survivor Fun Controls ==");

    menu.AddItem("fly", "Fly Player");
    menu.AddItem("eject", "Eject Player");
    menu.AddItem("bash", "Bash Control");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SurvivorBashMode(int client)
{
    Menu menu = new Menu(Handler_SurvivorBashMode);
    menu.SetTitle("== Bash Control ==");

    menu.AddItem("bash_enable", "Enable Bash");
    menu.AddItem("bash_disable", "Disable Bash");
    menu.AddItem("bash_limit", "Push Only / Limit");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SurvivorFunTargets(int client, const char[] actionName, const char[] titleText)
{
    Menu menu = new Menu(Handler_SurvivorFunTargets);
    menu.SetTitle("== %s ==", titleText);

    char info[64], label[96];
    Format(info, sizeof(info), "%s|all", actionName);
    menu.AddItem(info, "All Survivors");
    Format(info, sizeof(info), "%s|me", actionName);
    menu.AddItem(info, "Only Me");

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) != 2)
            continue;

        Format(info, sizeof(info), "%s|%d", actionName, GetClientUserId(i));
        Format(label, sizeof(label), "%N%s", i, IsFakeClient(i) ? " [BOT]" : "");
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 7. EVENT SETTINGS -> TIMESCALE
// -----------------------------------------------------------------------------
void Menu_EventTimescale(int client)
{
    Menu menu = new Menu(Handler_EventTimescale);
    menu.SetTitle("== Event: Timescale ==");

    menu.AddItem("1.0", "Normal Motion [1.0x]");
    menu.AddItem("0.5", "Slow Motion [0.5x]");
    menu.AddItem("2.5", "Fast Motion [2.5x]");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_EventFogPresets(int client)
{
    Menu menu = new Menu(Handler_EventFogPresets);
    menu.SetTitle("== Event: Fog Presets ==");

    menu.AddItem("0", "Default Fog");
    menu.AddItem("1", "More Fog");
    menu.AddItem("2", "No Fog");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// 07. SAFEZONE
// -----------------------------------------------------------------------------

// ============================================================================
// SAFEZONE MENU REWORK
// ============================================================================


// SAFEZONE 2.0 MENUS

void SafezoneAddToggleItem(Menu menu, const char[] info, const char[] name, bool enabled)
{
    char label[96];
    Format(label, sizeof(label), "[%s] %s", enabled ? "ON" : "OFF", name);
    menu.AddItem(info, label);
}

void SafezoneAddEffectItem(Menu menu, const char[] info, const char[] name, int effect)
{
    SafezoneAddToggleItem(menu, info, name, (g_iSafezoneExtraEffects & effect) != 0);
}

void SafezoneMenu(int client)
{
    Menu menu = new Menu(Handler_SafezoneMain);
    char title[128], presetSlot[12], coreName[64];

    // Compact status row: State | Preset ID | Core summary | Integrity.
    // Multi-core stays short, for example: ON | 3 | Fire+2 | 100/100
    if (g_iSafezonePreset > 0)
        IntToString(g_iSafezonePreset, presetSlot, sizeof(presetSlot));
    else
        strcopy(presetSlot, sizeof(presetSlot), "-");

    SafezoneGetCoreStatusLabel(coreName, sizeof(coreName));

    Format(
        title,
        sizeof(title),
        "== Safezone 2.0 ==\n%s | %s | %s | %.0f/%.0f",
        g_bSafeZoneActive ? "ON" : "OFF",
        presetSlot,
        coreName,
        g_fSafezoneIntegrity,
        g_fSafezoneIntegrityMax
    );
    menu.SetTitle(title);

    // Keep the main Safezone menu to one page. Detailed controls live in hubs.
    menu.AddItem("create", g_bSafeZoneActive ? "Move Safezone Here" : "Create Safezone Here");
    menu.AddItem("presets", "Special Modes");
    menu.AddItem("core", "Core Effect");
    menu.AddItem("marks_random", "Safezone Marks");
    menu.AddItem("effects_hub", "Effects");
    menu.AddItem("settings_hub", "Zone Settings");
    menu.AddItem("actions_hub", "Actions / Warp");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}



// Compact Safezone 2.0 hubs. These keep the main menu at seven entries while
// preserving every existing effect, setting and one-shot action.
void Menu_SafezoneEffectsHub(int client)
{
    Menu menu = new Menu(Handler_SafezoneEffectsHub);
    menu.SetTitle("== Safezone Effects ==");
    menu.AddItem("offensive", "Offensive Effects");
    menu.AddItem("defensive", "Defensive Effects");
    menu.AddItem("support", "Survivor Support");
    menu.AddItem("behavior", "Special Behaviors");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneSettingsHub(int client)
{
    Menu menu = new Menu(Handler_SafezoneSettingsHub);
    menu.SetTitle("== Zone Settings ==");
    menu.AddItem("filters", "Target Filters");
    menu.AddItem("geometry", "Radius / Height / Duration");
    menu.AddItem("integrity", "Integrity / Auto Regen");
    menu.AddItem("presentation", "Visual / Sound / Chat");
    menu.AddItem("builder", "Custom Safezone Builder");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneActionsHub(int client)
{
    Menu menu = new Menu(Handler_SafezoneActionsHub);
    menu.SetTitle("== Safezone Actions ==");
    menu.AddItem("status", "Status / Warp", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("clear_inf", "Clear Infected Inside", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("heal_inside", "Heal Survivors Inside", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("revive_inside", "Revive Survivors Inside", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("remove", "Remove Safezone", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezonePresets(int client)
{
    Menu menu = new Menu(Handler_SafezonePresets);
    char info[8], categoryName[48], label[96];
    menu.SetTitle("== Special Modes ==");

    int selectedCategory = SafezoneGetPresetCategory(g_iSafezonePreset);
    for (int category = 1; category <= 8; category++)
    {
        IntToString(category, info, sizeof(info));
        SafezoneGetPresetCategoryName(category, categoryName, sizeof(categoryName));
        Format(label, sizeof(label), "%s%s", selectedCategory == category ? "[X] " : "", categoryName);
        menu.AddItem(info, label);
    }

    // Preset power, selected controls and the custom builder are isolated from
    // the category list so they cannot steal a quick-select number by accident.
    menu.AddItem("options", "Preset Options");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}



void Menu_SafezonePresetOptions(int client)
{
    Menu menu = new Menu(Handler_SafezonePresetOptions);
    char preset[64];
    if (g_iSafezonePreset > 0)
        SafezoneGetPresetName(g_iSafezonePreset, preset, sizeof(preset));
    else
        strcopy(preset, sizeof(preset), "None");

    menu.SetTitle("== Preset Options ==\n%s", preset);

    if (g_iSafezonePreset > 0)
        SafezoneAddToggleItem(menu, "toggle", "Special Safezone Power", g_bSafeZoneActive);
    else
        menu.AddItem("toggle", "[OFF] Power (Select preset first)", ITEMDRAW_DISABLED);

    menu.AddItem(
        "controls",
        "Selected Preset Controls",
        g_iSafezonePreset >= 7 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );
    menu.AddItem("custom", "Custom Safezone Builder");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezonePresetCategory(int client, int category)
{
    Menu menu = new Menu(Handler_SafezonePresetCategory);
    char info[16], name[64], label[96], categoryName[48];
    SafezoneGetPresetCategoryName(category, categoryName, sizeof(categoryName));
    menu.SetTitle("== %s ==", categoryName);

    for (int preset = 1; preset <= SAFEZONE_SPECIAL_MAX_PRESET; preset++)
    {
        if (SafezoneGetPresetCategory(preset) != category)
            continue;

        // Encode category + preset internally. Preset IDs stay stable but are
        // never shown to players in the menu.
        IntToString((category * 100) + preset, info, sizeof(info));
        SafezoneGetPresetName(preset, name, sizeof(name));
        Format(label, sizeof(label), "%s%s", g_iSafezonePreset == preset ? "[X] " : "", name);
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezonePresetControls(int client)
{
    Menu menu = new Menu(Handler_SafezonePresetControls);
    char preset[48], label[96];
    SafezoneGetPresetName(g_iSafezonePreset, preset, sizeof(preset));
    menu.SetTitle("== Preset Controls ==\n%s", preset);

    menu.AddItem("move", g_bSafeZoneActive ? "Move / Rebuild Here" : "Activate Here");

    if (g_iSafezonePreset >= 17 && g_iSafezonePreset <= SAFEZONE_SPECIAL_MAX_PRESET)
    {
        SafezoneSpecialAddPresetControls(menu);
    }
    else switch (g_iSafezonePreset)
    {
        case 7:
        {
            Format(label, sizeof(label), "Guardian Health: %d/%d", SafezoneGetGuardianHealth(), SAFEZONE_GUARDIAN_HEALTH);
            menu.AddItem("status", label, ITEMDRAW_DISABLED);
            menu.AddItem("guardian_rebuild", "Rebuild Guardian Here");
        }
        case 8:
        {
            Format(label, sizeof(label), "Current Radius: %.0f / %.0f", g_fSafezoneRadius, g_fSafezonePresetBaseRadius);
            menu.AddItem("status", label, ITEMDRAW_DISABLED);
            menu.AddItem("shrink_restart", "Restart At Full Radius Here");
        }
        case 9:
        {
            Format(label, sizeof(label), "Pulse Protection: %s", g_bSafezonePulseProtection ? "ON" : "OFF");
            menu.AddItem("status", label, ITEMDRAW_DISABLED);
            menu.AddItem("pulse_flip", "Switch Pulse Phase Now");
        }
        case 10:
        {
            Format(label, sizeof(label), "Active Point: %s", g_iSafezoneTwinActive == 0 ? "A" : "B");
            menu.AddItem("status", label, ITEMDRAW_DISABLED);
            menu.AddItem("twin_a", "Set Point A Here");
            menu.AddItem("twin_b", "Set Point B Here");
            menu.AddItem("twin_switch", "Switch A / B", g_bSafezoneTwinSet[1] ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 11:
            menu.AddItem("status", "Medic support runs automatically", ITEMDRAW_DISABLED);
        case 12:
        {
            Format(label, sizeof(label), "Kill Charge: %.0f%%", g_fSafezoneKillCharge);
            menu.AddItem("status", label, ITEMDRAW_DISABLED);
            menu.AddItem("charge_reset", "Reset Kill Charge");
        }
        case 13:
            menu.AddItem("status", "Only Tank / Witch are blocked", ITEMDRAW_DISABLED);
        case 14:
            menu.AddItem("status", "No visual, sound or chat", ITEMDRAW_DISABLED);
        case 15:
        {
            menu.AddItem("relay_home", "Set Relay Home Here");
            menu.AddItem("relay_return", "Return To Home Now", g_bSafezoneRelayHomeSet ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
        }
        case 16:
        {
            Format(label, sizeof(label), "Dome Phase: %s", g_bSafezoneOverloadProtection ? "OVERLOAD" : "COOLDOWN");
            menu.AddItem("status", label, ITEMDRAW_DISABLED);
            menu.AddItem("overload_restart", "Restart 15s Overload Now");
        }
        default:
            menu.AddItem("status", "Select a new preset first", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneMode(int client)
{
    Menu menu = new Menu(Handler_SafezoneMode);
    int count = SafezoneCoreCount();
    menu.SetTitle("== Core Effects ==\nMulti Core: %d/%d", count, SAFEZONE_MULTI_CORE_MAX);

    char info[8], label[96], name[48];
    Format(label, sizeof(label), "%sNone / Clear All", count == 0 ? "[X] " : "");
    menu.AddItem("clear", label);

    for (int category = 1; category <= SAFEZONE_CORE_CATEGORY_MAX; category++)
    {
        IntToString(category, info, sizeof(info));
        SafezoneCoreGetCategoryName(category, name, sizeof(name));
        Format(label, sizeof(label), "%s%s", SafezoneCoreCategoryHasActive(category) ? "[X] " : "", name);
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneCoreCategory(int client, int category)
{
    if (category < 1 || category > SAFEZONE_CORE_CATEGORY_MAX)
    {
        Menu_SafezoneMode(client);
        return;
    }

    Menu menu = new Menu(Handler_SafezoneCoreCategory);
    int count = SafezoneCoreCount();
    char categoryName[48], info[16], label[96], coreName[48];
    SafezoneCoreGetCategoryName(category, categoryName, sizeof(categoryName));
    menu.SetTitle("== %s ==\nMulti Core: %d/%d", categoryName, count, SAFEZONE_MULTI_CORE_MAX);

    for (int mode = 1; mode <= SAFEZONE_CORE_MAX_MODE; mode++)
    {
        if (!SafezoneCoreModeValid(mode) || !SafezoneCoreInCategory(category, mode))
            continue;

        Format(info, sizeof(info), "%d:%d", category, mode);
        SafezoneGetCoreModeName(mode, coreName, sizeof(coreName));
        Format(label, sizeof(label), "%s%s", SafezoneCoreEnabled(mode) ? "[X] " : "", coreName);
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneOffensive(int client)
{
    Menu menu = new Menu(Handler_SafezoneOffensive);
    menu.SetTitle("== Offensive Effects ==");
    SafezoneAddEffectItem(menu, "electric", "Electric Fence", SZFX_ELECTRIC);
    SafezoneAddEffectItem(menu, "slow", "Slow Field", SZFX_SLOW);
    SafezoneAddEffectItem(menu, "gravity", "Gravity Repulse", SZFX_GRAVITY_REPULSE);
    SafezoneAddEffectItem(menu, "weakness", "Weakness Field", SZFX_WEAKNESS);
    SafezoneAddEffectItem(menu, "boss_refuge", "Boss Refuge", SZFX_BOSS_REFUGE);
    SafezoneAddEffectItem(menu, "common_refuge", "Common Refuge", SZFX_COMMON_REFUGE);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneDefensive(int client)
{
    Menu menu = new Menu(Handler_SafezoneDefensive);
    menu.SetTitle("== Defensive Effects ==\nProjectile and Reflect are mutually exclusive");
    SafezoneAddEffectItem(menu, "damage_shield", "Damage Shield", SZFX_DAMAGE_SHIELD);
    SafezoneAddEffectItem(menu, "anti_pin", "Anti-Pin Ward", SZFX_ANTI_PIN);
    SafezoneAddEffectItem(menu, "projectile", "Projectile Shield", SZFX_PROJECTILE_SHIELD);
    SafezoneAddEffectItem(menu, "reflect", "Reflect Shield", SZFX_REFLECT_SHIELD);
    SafezoneAddEffectItem(menu, "one_way", "One-Way Sanctuary", SZFX_ONE_WAY);
    SafezoneAddEffectItem(menu, "peace", "Peace Zone", SZFX_PEACE);
    SafezoneAddEffectItem(menu, "adaptive", "Adaptive Defense", SZFX_ADAPTIVE);
    SafezoneAddEffectItem(menu, "dual_ring", "Dual Ring", SZFX_DUAL_RING);
    SafezoneAddEffectItem(menu, "entry_armor", "Entry Armor (8s)", SZFX_ENTRY_ARMOR);
    SafezoneAddEffectItem(menu, "ff_guard", "Friendly Fire Guard", SZFX_FF_GUARD);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneSupport(int client)
{
    Menu menu = new Menu(Handler_SafezoneSupport);
    menu.SetTitle("== Survivor Support ==");
    SafezoneAddEffectItem(menu, "cleanse", "Cleanse Ward", SZFX_CLEANSE);
    SafezoneAddEffectItem(menu, "recovery", "Recovery Ward", SZFX_RECOVERY);
    SafezoneAddEffectItem(menu, "supply", "Supply Station", SZFX_SUPPLY);
    SafezoneAddEffectItem(menu, "charge", "Charge Zone", SZFX_CHARGE);
    SafezoneAddEffectItem(menu, "rescue", "Rescue Beacon", SZFX_RESCUE_BEACON);
    SafezoneAddEffectItem(menu, "fall_rescue", "Fall Rescue", SZFX_FALL_RESCUE);
    SafezoneAddEffectItem(menu, "quick_reload", "Quick Reload", SZFX_QUICK_RELOAD);
    SafezoneAddEffectItem(menu, "fast_revive", "Fast Revive / Heal", SZFX_FAST_REVIVE);
    SafezoneAddEffectItem(menu, "exit_sprint", "Exit Sprint (4s)", SZFX_EXIT_SPRINT);
    SafezoneAddEffectItem(menu, "healing_link", "Healing Link", SZFX_HEALING_LINK);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneBehavior(int client)
{
    Menu menu = new Menu(Handler_SafezoneBehavior);
    menu.SetTitle("== Special Behaviors ==\nReverse disables Eliminate core");
    SafezoneAddEffectItem(menu, "scanner", "Threat Scanner", SZFX_THREAT_SCANNER);
    SafezoneAddEffectItem(menu, "rotating", "Rotating Effects", SZFX_ROTATING);
    SafezoneAddEffectItem(menu, "reverse", "Reverse Quarantine", SZFX_REVERSE);
    SafezoneAddEffectItem(menu, "boundary_alarm", "Boundary Alarm", SZFX_BOUNDARY_ALARM);
    SafezoneAddToggleItem(menu, "mobile", "Follow Menu User", g_iSafezoneFollowUserId != 0);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneFilters(int client)
{
    Menu menu = new Menu(Handler_SafezoneFilters);
    menu.SetTitle("== Safezone Target Filters ==");
    SafezoneAddToggleItem(menu, "common", "Common Infected", g_bSafezoneTargetCommon);
    SafezoneAddToggleItem(menu, "special", "Special Infected", g_bSafezoneTargetSpecial);
    SafezoneAddToggleItem(menu, "boss", "Tank / Witch", g_bSafezoneTargetBoss);
    SafezoneAddToggleItem(menu, "projectile", "Rock / Acid", g_bSafezoneTargetProjectile);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneGeometry(int client)
{
    Menu menu = new Menu(Handler_SafezoneGeometry);
    char label[96];
    menu.SetTitle("== Safezone Geometry ==");
    Format(label, sizeof(label), "Radius: %.0f", g_fSafezoneRadius); menu.AddItem("radius", label);
    Format(label, sizeof(label), "Height: %.0f", g_fSafezoneHeight); menu.AddItem("height", label);
    if (g_fSafezoneDuration <= 0.0) strcopy(label, sizeof(label), "Duration: Unlimited");
    else Format(label, sizeof(label), "Duration: %.0f sec", g_fSafezoneDuration);
    menu.AddItem("duration", label);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneRadius(int client)
{
    Menu menu = new Menu(Handler_SafezoneRadius);
    menu.SetTitle("== Safezone Radius ==\nCurrent: %.0f", g_fSafezoneRadius);
    menu.AddItem("92", "92 (Viy compact)");
    menu.AddItem("150", "150");
    menu.AddItem("250", "250 (Moria inner radius)");
    menu.AddItem("350", "350");
    menu.AddItem("500", "500");
    menu.AddItem("750", "750");
    menu.AddItem("1000", "1000");
    menu.AddItem("1500", "1500");
    menu.AddItem("2000", "2000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneHeight(int client)
{
    Menu menu = new Menu(Handler_SafezoneHeight);
    menu.SetTitle("== Safezone Height ==\nCurrent: %.0f", g_fSafezoneHeight);
    menu.AddItem("150", "150");
    menu.AddItem("300", "300");
    menu.AddItem("357", "357 (Viy)");
    menu.AddItem("500", "500");
    menu.AddItem("719", "719 (Moria)");
    menu.AddItem("1000", "1000");
    menu.AddItem("2000", "2000");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneDuration(int client)
{
    Menu menu = new Menu(Handler_SafezoneDuration);
    menu.SetTitle("== Safezone Duration ==");
    menu.AddItem("0", "Unlimited");
    menu.AddItem("30", "30 seconds");
    menu.AddItem("37", "37 seconds (Moria)");
    menu.AddItem("45", "45 seconds");
    menu.AddItem("60", "60 seconds");
    menu.AddItem("120", "2 minutes");
    menu.AddItem("300", "5 minutes");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneIntegrity(int client)
{
    Menu menu = new Menu(Handler_SafezoneIntegrity);
    char label[96];
    menu.SetTitle("== Safezone Integrity ==\nCurrent %.0f / %.0f", g_fSafezoneIntegrity, g_fSafezoneIntegrityMax);
    SafezoneAddToggleItem(menu, "regen", "Auto Regen", g_bSafezoneAutoRegen);
    menu.AddItem("restore", "Restore Integrity Now");
    Format(label, sizeof(label), "%sMax 100", g_fSafezoneIntegrityMax == 100.0 ? "[X] " : ""); menu.AddItem("100", label);
    Format(label, sizeof(label), "%sMax 250", g_fSafezoneIntegrityMax == 250.0 ? "[X] " : ""); menu.AddItem("250", label);
    Format(label, sizeof(label), "%sMax 500", g_fSafezoneIntegrityMax == 500.0 ? "[X] " : ""); menu.AddItem("500", label);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezonePresentation(int client)
{
    Menu menu = new Menu(Handler_SafezonePresentation);
    char style[48], visual[64];
    SafezoneGetVisualStyleName(g_iSafezoneVisualStyle, style, sizeof(style));
    Format(visual, sizeof(visual), "Visual: %s", style);
    menu.SetTitle("== Visual / Sound / Chat ==");
    menu.AddItem("visual", visual);
    SafezoneAddToggleItem(menu, "sound", "Activation Sound", g_bSafezoneSound);
    SafezoneAddToggleItem(menu, "chat", "Chat Notifications", g_bSafezoneChat);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneVisualStyles(int client)
{
    Menu menu = new Menu(Handler_SafezoneVisualStyles);
    menu.SetTitle("== Safezone Visual ==");
    char info[8], label[64], name[48];
    for (int style = 0; style <= 10; style++)
    {
        IntToString(style, info, sizeof(info));
        SafezoneGetVisualStyleName(style, name, sizeof(name));
        Format(label, sizeof(label), "%s%s", g_iSafezoneVisualStyle == style ? "[X] " : "", name);
        menu.AddItem(info, label);
    }
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneBuilder(int client)
{
    Menu menu = new Menu(Handler_SafezoneBuilder);
    menu.SetTitle("== Custom Safezone Builder ==\nBuild with compatible effect layers");
    menu.AddItem("blank", "Start Blank Custom");
    menu.AddItem("activate", g_bSafeZoneActive ? "Move / Rebuild Here" : "Create Here");
    menu.AddItem("core", "Core Effect");
    menu.AddItem("offensive", "Offensive Effects");
    menu.AddItem("defensive", "Defensive Effects");
    menu.AddItem("support", "Survivor Support");
    menu.AddItem("behavior", "Special Behaviors");
    menu.AddItem("filters", "Target Filters");
    menu.AddItem("geometry", "Radius / Height / Duration");
    menu.AddItem("integrity", "Integrity / Auto Regen");
    menu.AddItem("presentation", "Visual / Sound / Chat");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SafezoneStatusWarp(int client)
{
    Menu menu = new Menu(Handler_SafezoneStatusWarp);
    menu.SetTitle("== Safezone Status / Warp ==");
    menu.AddItem("info", "Print Full Status To Chat", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("warp", "Warp Me To Safezone", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("warp_all", "Warp All Survivors", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_WorldEvents(int client) {
    Menu menu = new Menu(Handler_WorldEvents);
    menu.SetTitle("== World Events ==");

    bool crashReady = KirinCrash_IsLoaded();
    bool cncReady = EvericeCnC_IsLoaded();
    bool lampReady = KirinExternal_NativeReady("Lamp_ShowMenu");
    bool fireFlareReady = KirinExternal_CommandReady("sm_flare");
    bool barricadeReady = KirinExternal_CommandReady("sm_barricade_add");
    bool closetReady = KirinExternal_CommandReady("sm_closet");
    bool micReady = KirinExternal_CommandReady("sm_mic") || KirinExternal_CommandReady("sm_micstand");
    bool giftTreeReady = KirinExternal_CommandReady("sm_tree_spawn") || KirinExternal_CommandReady("sm_tree_save");
    bool airstrikeReady = KirinExternal_CommandReady("sm_strike") || KirinExternal_CommandReady("sm_strikes") || KirinExternal_CommandReady("sm_strike_triggers");
    bool strongmanReady = KirinExternal_CommandReady("sm_strong") || KirinExternal_CommandReady("sm_strongman");
    bool mustachioReady = KirinExternal_CommandReady("sm_must") || KirinExternal_CommandReady("sm_mustachio");
    bool weatherReady = KirinWeather_IsLoaded();

    menu.AddItem("everice_cnc", "CnC Superweapons", cncReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("bridge", "Bridge Destruction", crashReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("gas", "Gas Station", crashReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("plane", "Plane Crash", crashReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("mic_manager", micReady ? "Mic Stand" : "Mic Stand [MISSING]", micReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("gift_tree", giftTreeReady ? "Christmas Tree" : "Christmas Tree [MISSING]", giftTreeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("airstrike", airstrikeReady ? "Airstrike" : "Airstrike [MISSING]", airstrikeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("flare", "Flare", fireFlareReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("barricade", barricadeReady ? "Barricade" : "Barricade [MISSING]", barricadeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("lamp", "Lamp", lampReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("locker", "Footlocker");
    menu.AddItem("barrel", "Barrel");
    menu.AddItem("storm", weatherReady ? "Weather Control" : "Weather Control [MISSING]", weatherReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("anomaly", "Anomaly");
    menu.AddItem("strongman", strongmanReady ? "Strongman" : "Strongman [MISSING]", strongmanReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("mustachio", mustachioReady ? "Mustachio" : "Mustachio [MISSING]", mustachioReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("closet", closetReady ? "Rescue Closet" : "Rescue Closet [MISSING]", closetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AirstrikeManager(int client)
{
    Menu menu = new Menu(Handler_AirstrikeManager);
    menu.SetTitle("== Airstrike ==");

    bool originalReady = KirinExternal_CommandReady("sm_strike");
    bool directReady = KirinExternal_CommandReady("sm_strikes");
    bool triggerReady = KirinExternal_CommandReady("sm_strike_triggers");

    menu.AddItem("original", originalReady ? "Original Airstrike Menu" : "Original Airstrike Menu [MISSING]", originalReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("my_aim", directReady ? "Manual: Strike At My Crosshair" : "Manual: Strike At My Crosshair [MISSING]", directReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("my_pos", directReady ? "Manual: Strike At My Position" : "Manual: Strike At My Position [MISSING]", directReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("player", directReady ? "Player / Bot Airstrike..." : "Player / Bot Airstrike... [MISSING]", directReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("triggers", triggerReady ? "Trigger / Map Event Editor" : "Trigger / Map Event Editor [TRIGGERS MISSING]", triggerReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AirstrikeTargets(int client)
{
    Menu menu = new Menu(Handler_AirstrikeTargets);
    menu.SetTitle("== Airstrike Target: Player / Bot ==");

    int count = 0;
    for (int target = 1; target <= MaxClients; target++)
    {
        if (!IsClientInGame(target) || !IsPlayerAlive(target))
            continue;

        char userid[16];
        char name[MAX_NAME_LENGTH];
        char label[128];
        IntToString(GetClientUserId(target), userid, sizeof(userid));
        GetClientName(target, name, sizeof(name));
        Format(label, sizeof(label), "%s%s", name, IsFakeClient(target) ? " [BOT]" : "");
        menu.AddItem(userid, label);
        count++;
    }

    if (count == 0)
        menu.AddItem("0", "No alive players available", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AirstrikeTargetMode(int client)
{
    int userid = g_iKirinAirstrikeTargetUserId[client];
    int target = GetClientOfUserId(userid);
    if (target <= 0 || !IsClientInGame(target) || !IsPlayerAlive(target))
    {
        CPrintToChat(client, "{olive}[Kirin]{default} Target sudah tidak tersedia / tidak hidup.");
        Menu_AirstrikeTargets(client);
        return;
    }

    char name[MAX_NAME_LENGTH];
    GetClientName(target, name, sizeof(name));

    Menu menu = new Menu(Handler_AirstrikeTargetMode);
    menu.SetTitle("== Airstrike Target Mode ==\nTarget: %s", name);
    menu.AddItem("1", "At Target Crosshair / Aim Position");
    menu.AddItem("2", "On Target Position");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AirstrikeAmount(int client)
{
    int userid = g_iKirinAirstrikeTargetUserId[client];
    int target = GetClientOfUserId(userid);
    if (target <= 0 || !IsClientInGame(target) || !IsPlayerAlive(target))
    {
        CPrintToChat(client, "{olive}[Kirin]{default} Target sudah tidak tersedia / tidak hidup.");
        Menu_AirstrikeTargets(client);
        return;
    }

    char name[MAX_NAME_LENGTH];
    GetClientName(target, name, sizeof(name));

    Menu menu = new Menu(Handler_AirstrikeAmount);
    menu.SetTitle("== Airstrike Amount ==\nTarget: %s\nMode: %s", name, g_iKirinAirstrikeTargetType[client] == 1 ? "Aim" : "Position");
    menu.AddItem("1", "1 Airstrike");
    menu.AddItem("2", "2 Airstrikes");
    menu.AddItem("3", "3 Airstrikes");
    menu.AddItem("5", "5 Airstrikes");
    menu.AddItem("8", "8 Airstrikes");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// World Events -> Mic / Mic Stand Manager
// External plugin bridge. Commands are checked live so a missing/reloaded plugin
// cannot break the Kirin Menu runtime.
// -----------------------------------------------------------------------------
void Menu_MicManager(int client)
{
    Menu menu = new Menu(Handler_MicManager);
    menu.SetTitle("== Mic Stand ==");

    bool micReady = KirinExternal_CommandReady("sm_mic");
    bool standReady = KirinExternal_CommandReady("sm_micstand");
    bool saveReady = KirinExternal_CommandReady("sm_micsave");
    bool listReady = KirinExternal_CommandReady("sm_miclist");
    bool delReady = KirinExternal_CommandReady("sm_micdel");
    bool clearReady = KirinExternal_CommandReady("sm_micclear");
    bool wipeReady = KirinExternal_CommandReady("sm_micwipe");

    menu.AddItem("attach", micReady ? "Attach Mic Effect To Player" : "Attach Mic Effect To Player [MISSING]", micReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_micstand", standReady ? "Spawn Temporary Mic Stand" : "Spawn Temporary Mic Stand [MISSING]", standReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_micsave", saveReady ? "Spawn & Save Mic Stand" : "Spawn & Save Mic Stand [MISSING]", saveReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_miclist", listReady ? "List Mic Stands" : "List Mic Stands [MISSING]", listReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_micdel", delReady ? "Delete Nearest Mic Stand" : "Delete Nearest Mic Stand [MISSING]", delReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_micclear", clearReady ? "Clear Mic Stands (Map)" : "Clear Mic Stands (Map) [MISSING]", clearReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_micwipe", wipeReady ? "Wipe Mic Stands + Config" : "Wipe Mic Stands + Config [MISSING]", wipeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MicTargets(int client)
{
    Menu menu = new Menu(Handler_MicTargets);
    menu.SetTitle("== Attach Mic Effect: Player ==");

    int count = 0;
    for (int target = 1; target <= MaxClients; target++)
    {
        if (!IsClientInGame(target))
            continue;

        char userid[16];
        char name[MAX_NAME_LENGTH];
        char label[128];
        IntToString(GetClientUserId(target), userid, sizeof(userid));
        GetClientName(target, name, sizeof(name));
        Format(label, sizeof(label), "%s%s", name, IsFakeClient(target) ? " [BOT]" : "");
        menu.AddItem(userid, label);
        count++;
    }

    if (count == 0)
        menu.AddItem("0", "No players available", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// World Events -> Health Cabinet Manager
// -----------------------------------------------------------------------------
void Menu_HealthCabinetManager(int client)
{
    Menu menu = new Menu(Handler_HealthCabinetManager);
    menu.SetTitle("== Health Cabinet ==");

    bool spawnReady = KirinExternal_CommandReady("sm_cabinet");
    bool saveReady = KirinExternal_CommandReady("sm_cabinetsave");
    bool listReady = KirinExternal_CommandReady("sm_cabinetlist");
    bool glowReady = KirinExternal_CommandReady("sm_cabinetglow");
    bool teleReady = KirinExternal_CommandReady("sm_cabinettele");
    bool delReady = KirinExternal_CommandReady("sm_cabinetdel");
    bool clearReady = KirinExternal_CommandReady("sm_cabinetclear");
    bool wipeReady = KirinExternal_CommandReady("sm_cabinetwipe");
    bool angReady = KirinExternal_CommandReady("sm_cabinetang");
    bool posReady = KirinExternal_CommandReady("sm_cabinetpos");

    menu.AddItem("sm_cabinet", spawnReady ? "Spawn Temporary Cabinet" : "Spawn Temporary Cabinet [MISSING]", spawnReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("save", saveReady ? "Spawn & Save Cabinet..." : "Spawn & Save Cabinet... [MISSING]", saveReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_cabinetlist", listReady ? "List Cabinets" : "List Cabinets [MISSING]", listReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_cabinetglow", glowReady ? "Toggle Cabinet Glow" : "Toggle Cabinet Glow [MISSING]", glowReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("tele", teleReady ? "Teleport To Cabinet..." : "Teleport To Cabinet... [MISSING]", teleReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_cabinetdel", delReady ? "Delete Aimed Cabinet" : "Delete Aimed Cabinet [MISSING]", delReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_cabinetclear", clearReady ? "Clear Cabinets (Map)" : "Clear Cabinets (Map) [MISSING]", clearReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_cabinetwipe", wipeReady ? "Wipe Cabinets + Config" : "Wipe Cabinets + Config [MISSING]", wipeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_cabinetang", angReady ? "Adjust Cabinet Angles" : "Adjust Cabinet Angles [MISSING]", angReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_cabinetpos", posReady ? "Adjust Cabinet Position" : "Adjust Cabinet Position [MISSING]", posReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_HealthCabinetSavePresets(int client)
{
    Menu menu = new Menu(Handler_HealthCabinetSavePresets);
    menu.SetTitle("== Cabinet Save: Contents ==\nFirst Aid / Pills / Adren / Defib");

    menu.AddItem("sm_cabinetsave -1 -1 -1 -1", "Use CVAR Defaults [-1/-1/-1/-1]");
    menu.AddItem("sm_cabinetsave 1 1 1 1", "Equal Random Chance [1/1/1/1]");
    menu.AddItem("sm_cabinetsave 100 100 100 100", "Maximum All [100/100/100/100]");
    menu.AddItem("sm_cabinetsave 100 0 0 0", "First Aid Only [100/0/0/0]");
    menu.AddItem("sm_cabinetsave 0 100 0 0", "Pills Only [0/100/0/0]");
    menu.AddItem("sm_cabinetsave 0 0 100 0", "Adrenaline Only [0/0/100/0]");
    menu.AddItem("sm_cabinetsave 0 0 0 100", "Defibrillator Only [0/0/0/100]");
    menu.AddItem("sm_cabinetsave 50 100 100 0", "Mixed Example [50/100/100/0]");
    menu.AddItem("custom", "Custom Values - Show Usage");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_HealthCabinetTeleport(int client)
{
    Menu menu = new Menu(Handler_HealthCabinetTeleport);
    menu.SetTitle("== Teleport To Cabinet ==");

    for (int i = 1; i <= 32; i++)
    {
        char info[8];
        char label[32];
        IntToString(i, info, sizeof(info));
        Format(label, sizeof(label), "Cabinet #%d", i);
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// World Events -> Gift / Tree Manager
// -----------------------------------------------------------------------------
void Menu_GiftTreeManager(int client)
{
    Menu menu = new Menu(Handler_GiftTreeManager);
    menu.SetTitle("== Christmas Tree ==");

    bool spawnReady = KirinExternal_CommandReady("sm_tree_spawn");
    bool saveReady = KirinExternal_CommandReady("sm_tree_save");
    bool delReady = KirinExternal_CommandReady("sm_tree_del");
    bool clearReady = KirinExternal_CommandReady("sm_tree_clear");
    bool wipeReady = KirinExternal_CommandReady("sm_tree_wipe");
    bool reloadReady = KirinExternal_CommandReady("sm_tree_reload");
    bool glowReady = KirinExternal_CommandReady("sm_tree_glow");
    bool listReady = KirinExternal_CommandReady("sm_tree_list");
    bool teleReady = KirinExternal_CommandReady("sm_tree_tele");
    bool angReady = KirinExternal_CommandReady("sm_tree_ang");
    bool posReady = KirinExternal_CommandReady("sm_tree_pos");

    menu.AddItem("spawn", spawnReady ? "Spawn Temporary Gift/Tree..." : "Spawn Temporary Gift/Tree... [MISSING]", spawnReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("save", saveReady ? "Spawn & Save Gift/Tree..." : "Spawn & Save Gift/Tree... [MISSING]", saveReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_del", delReady ? "Delete Aimed Gift/Tree" : "Delete Aimed Gift/Tree [MISSING]", delReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_clear", clearReady ? "Clear Gifts/Trees (Map)" : "Clear Gifts/Trees (Map) [MISSING]", clearReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_wipe", wipeReady ? "Wipe Gifts/Trees + Config" : "Wipe Gifts/Trees + Config [MISSING]", wipeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_reload", reloadReady ? "Reload Tree Config/Spawns" : "Reload Tree Config/Spawns [MISSING]", reloadReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_glow", glowReady ? "Toggle Gift/Tree Glow" : "Toggle Gift/Tree Glow [MISSING]", glowReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_list", listReady ? "List Gift/Tree Positions" : "List Gift/Tree Positions [MISSING]", listReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("tele", teleReady ? "Teleport To Gift/Tree..." : "Teleport To Gift/Tree... [MISSING]", teleReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_ang", angReady ? "Adjust Gift/Tree Angles" : "Adjust Gift/Tree Angles [MISSING]", angReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_tree_pos", posReady ? "Adjust Gift/Tree Position" : "Adjust Gift/Tree Position [MISSING]", posReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GiftTreeType(int client, bool save)
{
    Menu menu = new Menu(Handler_GiftTreeType);
    menu.SetTitle(save ? "== Save Gift / Tree ==" : "== Spawn Gift / Tree ==");
    menu.AddItem(save ? "sm_tree_save 0" : "sm_tree_spawn 0", "Gift");
    menu.AddItem(save ? "sm_tree_save 1" : "sm_tree_spawn 1", "Tree");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GiftTreeTeleport(int client)
{
    Menu menu = new Menu(Handler_GiftTreeTeleport);
    menu.SetTitle("== Teleport To Gift / Tree ==");

    for (int i = 1; i <= 32; i++)
    {
        char info[8];
        char label[32];
        IntToString(i, info, sizeof(info));
        Format(label, sizeof(label), "Gift/Tree #%d", i);
        menu.AddItem(info, label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BridgeControl(int client) {
    Menu menu = new Menu(Handler_BriGasPla);
    menu.SetTitle("Bridge Destruction Control");
    
    menu.AddItem("!bridge",  "Spawn (Forward)");
    menu.AddItem("!bbridge", "Spawn (Behind)");
    menu.AddItem("!lbridge", "Spawn (Left)");
    menu.AddItem("!rbridge", "Spawn (Right)");
    menu.AddItem("!bd_mode", "Switch Mode");
    menu.AddItem("!bd_clear", "Clear All");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GasControl(int client) {
    Menu menu = new Menu(Handler_BriGasPla);
    menu.SetTitle("Gas Station Control");
    
    menu.AddItem("!gas",  "Spawn (Forward)");
    menu.AddItem("!bgas", "Spawn (Behind)");
    menu.AddItem("!lgas", "Spawn (Left)");
    menu.AddItem("!rgas", "Spawn (Right)");
    menu.AddItem("!gs_mode", "Switch Mode");
    menu.AddItem("!gs_clear", "Clear All");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_PlaneControl(int client) {
    Menu menu = new Menu(Handler_BriGasPla);
    menu.SetTitle("Plane Crash Control");
    
    menu.AddItem("!plane",  "Spawn (Forward)");
    menu.AddItem("!bplane", "Spawn (Behind)");
    menu.AddItem("!lplane", "Spawn (Left)");
    menu.AddItem("!rplane", "Spawn (Right)");
    menu.AddItem("!pc_mode", "Switch Mode");
    menu.AddItem("!pc_clear", "Clear All");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

/*
void Menu_GunCabinetManager(int client) {
    Menu menu = new Menu(Handler_GunCabinetManager);
    menu.SetTitle("Gun Cabinet Control");
    
    menu.AddItem("!gun_cabinet",        "Spawn Cabinet");
    menu.AddItem("!gun_cabinet_del",    "Delete Aimed");
    menu.AddItem("!gun_cabinet_clear",  "Clear All");
    menu.AddItem("!gun_cabinet_glow",   "Toggle Glow");
    menu.AddItem("!gun_cabinet_list",   "List Positions");
    menu.AddItem("!gun_cabinet_reload", "Reload Plugin");
    menu.AddItem("!gun_cabinet_ang",    "Adjust Angles");
    menu.AddItem("!gun_cabinet_pos",    "Adjust Position");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_GunCabinetManager(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        // Terus gunakan info (contoh: !gun_cabinet) sebagai perintah
        FakeClientCommand(client, "say %s", info);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_Guns(client); // Balik ke menu utama
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}
*/


// -----------------------------------------------------------------------------
// GUN CABINET MANAGER - KIRIN WRAPPER
// Flow:
// World Events -> Gun Cabinet Menu (Kirin) -> Spawn Cabinet -> original menu
// Original menu Back -> Gun Cabinet Menu (Kirin) -> Back -> World Events
// -----------------------------------------------------------------------------
void Menu_GunCabinetManager(int client)
{
    Menu menu = new Menu(Handler_GunCabinetManager);
    menu.SetTitle("== Gun Cabinet ==");

    bool cabinetReady = KirinExternal_NativeReady("GunCabinet_ShowMenu");
    int draw = cabinetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;

    // Spawn membuka menu preset ORIGINAL daripada Gun Cabinet.sp melalui native.
    menu.AddItem("spawn_original",       "Spawn Cabinet", draw);
    menu.AddItem("sm_gun_cabinet_del",   "Delete Aimed", draw);
    menu.AddItem("sm_gun_cabinet_clear", "Clear All", draw);
    menu.AddItem("sm_gun_cabinet_glow",  "Toggle Glow", draw);
    menu.AddItem("sm_gun_cabinet_list",  "List Positions", draw);
    menu.AddItem("sm_gun_cabinet_reload","Reload Plugin", draw);
    menu.AddItem("sm_gun_cabinet_ang",   "Adjust Angles", draw);
    menu.AddItem("sm_gun_cabinet_pos",   "Adjust Position", draw);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// FLARE GUN MANAGER - KIRIN WRAPPER
// Exact path:
// Kirin Menu -> Weapons Menu -> Flare Gun -> Flare Gun Type -> Menu Flare Gun
// Back:
// Menu Flare Gun -> Flare Gun Type -> Flare Gun -> Weapons Menu -> Kirin Menu
// All Kirin-side menus use DisplayMenuRemembered()/RememberMenuPage().
// -----------------------------------------------------------------------------
void Menu_FlareGunManager(int client)
{
    Menu menu = new Menu(Handler_FlareGunManager);
    menu.SetTitle("== Flare Gun ==");

    bool flareReady = KirinExternal_NativeReady("FlareGun_ShowMenu");
    int draw = flareReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;

    menu.AddItem("flare_type", "Flare Gun Type", draw);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_FlareGunType(int client)
{
    Menu menu = new Menu(Handler_FlareGunType);
    menu.SetTitle("== Flare Gun Type ==");

    bool flareReady = KirinExternal_NativeReady("FlareGun_ShowMenu");
    int draw = flareReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;

    // This opens the original 50-type Flare Gun menu.
    menu.AddItem("open_original", "Menu Flare Gun", draw);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// FLARE MANAGER - KIRIN WRAPPER
// Commands:
// sm_flare, sm_flareme, sm_flareclient, sm_flareground,
// sm_flaresave, sm_flareset, sm_flareglow, sm_flarelist,
// sm_flaredel, sm_flareclear, sm_flarewipe
//
// Color logic follows Silvers' Flare command style:
//   sm_flare <color>
//   sm_flareme <color>
//   sm_flareclient <target> <color>
//   sm_flareground <target> <color>
// where color = red/green/blue/purple/orange/yellow/white or custom RGB.
// sm_flaresave / sm_flareset are different: they require 3 RGB numbers.
//
// Flow:
// World Events -> Flare Manager -> Action/Target -> Color -> Back step-by-step.
// -----------------------------------------------------------------------------
void Menu_FlareManager(int client)
{
    Menu menu = new Menu(Handler_FlareManager);
    menu.SetTitle("== Flare ==");

    bool flareReady = KirinExternal_CommandReady("sm_flare");
    bool flareMeReady = KirinExternal_CommandReady("sm_flareme");
    bool flareClientReady = KirinExternal_CommandReady("sm_flareclient");
    bool flareGroundReady = KirinExternal_CommandReady("sm_flareground");
    bool flareSaveReady = KirinExternal_CommandReady("sm_flaresave");
    bool flareSetReady = KirinExternal_CommandReady("sm_flareset");

    menu.AddItem("spawn",  "Spawn Flare (Ground)", flareReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("self",   "Attach Flare To Me", flareMeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("client", "Attach Flare To Player", flareClientReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("ground", "Drop Flare Next To Player", flareGroundReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("save",   "Save Flare At Crosshair", flareSaveReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("set",    "Set Nearest Flare Color", flareSetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.AddItem("glow",  "Toggle Placed Flare Glow", KirinExternal_CommandReady("sm_flareglow") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("list",  "List Flare Positions", KirinExternal_CommandReady("sm_flarelist") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("del",   "Delete Nearest Flare", KirinExternal_CommandReady("sm_flaredel") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("clear", "Clear Flares (Current Map)", KirinExternal_CommandReady("sm_flareclear") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("wipe",  "Wipe Flares + Config (Current Map)", KirinExternal_CommandReady("sm_flarewipe") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Attach/ground target selection. After selecting a target, open the color menu
// instead of executing immediately. This mirrors the Flashlight target flow.
void Menu_FlareTarget(int client, bool attach)
{
    Menu menu = new Menu(Handler_FlareTarget);
    if (attach)
        menu.SetTitle("== Attach Flare To Player ==");
    else
        menu.SetTitle("== Drop Flare Next To Player ==");

    char info[32], label[96];
    bool found = false;

    for (int target = 1; target <= MaxClients; target++)
    {
        if (!IsClientInGame(target))
            continue;

        int userid = GetClientUserId(target);
        if (userid <= 0)
            continue;

        if (attach)
            Format(info, sizeof(info), "attach:%d", userid);
        else
            Format(info, sizeof(info), "ground:%d", userid);
        Format(label, sizeof(label), "%N%s", target, IsFakeClient(target) ? " [BOT]" : "");
        menu.AddItem(info, label);
        found = true;
    }

    if (!found)
        menu.AddItem("none", "No Players Available", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void KirinFlare_AddColorItems(Menu menu, const char[] mode, int userid)
{
    static const char colors[][] = {
        "red", "green", "blue", "purple", "orange", "yellow", "white", "custom"
    };
    static const char labels[][] = {
        "Red", "Green", "Blue", "Purple", "Orange", "Yellow", "White", "Custom RGB (R G B)"
    };

    char info[64];
    for (int i = 0; i < sizeof(colors); i++)
    {
        Format(info, sizeof(info), "%s|%d|%s", mode, userid, colors[i]);
        menu.AddItem(info, labels[i]);
    }
}

void Menu_FlareActionColor(int client, const char[] mode, int userid)
{
    if ((StrEqual(mode, "attach") || StrEqual(mode, "ground")) &&
        (userid <= 0 || GetClientOfUserId(userid) <= 0))
    {
        CPrintToChat(client, "{olive}[Flare]{default} Player sudah tidak tersedia.");
        Menu_FlareTarget(client, StrEqual(mode, "attach"));
        return;
    }

    Menu menu = new Menu(Handler_FlareActionColor);
    char title[160];

    if (StrEqual(mode, "spawn"))
        strcopy(title, sizeof(title), "== Spawn Flare: Color ==");
    else if (StrEqual(mode, "self"))
        strcopy(title, sizeof(title), "== Attach Flare To Me: Color ==");
    else if (StrEqual(mode, "save"))
        strcopy(title, sizeof(title), "== Save Flare: Color ==");
    else if (StrEqual(mode, "set"))
        strcopy(title, sizeof(title), "== Set Nearest Flare: Color ==");
    else
    {
        int target = GetClientOfUserId(userid);
        if (target > 0 && IsClientInGame(target))
            Format(title, sizeof(title), "%s\nTarget: %N", StrEqual(mode, "attach") ? "== Attach Flare: Color ==" : "== Ground Flare: Color ==", target);
        else
            strcopy(title, sizeof(title), "== Flare Color ==");
    }

    menu.SetTitle(title);
    KirinFlare_AddColorItems(menu, mode, userid);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BarricadeControl(int client) {
    Menu menu = new Menu(Handler_Barricade);
    menu.SetTitle("== Barricade ==");
    
    menu.AddItem("add_s_break", "Add: Small Breakable");
    menu.AddItem("add_l_break", "Add: Large Breakable");
    menu.AddItem("add_s_plank", "Add: Small Planks");
    menu.AddItem("add_l_plank", "Add: Large Planks");
    menu.AddItem("del", "Delete Nearby Barricade");
    menu.AddItem("glow_d", "Glow: Doors");
    menu.AddItem("glow_w", "Glow: Windows");
    menu.AddItem("glow_wa", "Glow: Walls");

    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

/*
void Menu_LampControl(int client) {
    Menu menu = new Menu(Handler_Lamp);
    menu.SetTitle("== Lamp ==");
    
    // Menggunakan format yang sama seperti Gun Cabinet (terus letak command ! di AddItem)
    menu.AddItem("!lamp",         "Spawn Lamp");
    menu.AddItem("!lampset",      "Lamp Settings"); // Buka menu sub-settings
    menu.AddItem("!lampdel",      "Delete Lamp (Aimed)");
    menu.AddItem("!lampclear",    "Clear All (Local)");
    menu.AddItem("!lampwipe",     "Wipe All (Save File)");
    menu.AddItem("!lamprefresh",  "Refresh All Lamps");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_Lamp(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        
        // Jika pilih Settings, buka sub-menu, jika tidak, terus hantar command melalui chat
        if (StrEqual(info, "!lampset")) {
            Menu_LampSettings(client);
        } else {
            FakeClientCommand(client, "say %s", info);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_WorldEvents(client); // Patah balik ke menu utama
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

// Sub-menu untuk settings (masih perlukan input manual di chat)
void Menu_LampSettings(int client) {
    Menu menu = new Menu(Handler_LampSettings);
    menu.SetTitle("== Set Values ==");
    
    menu.AddItem("!lampset bright",   "Brightness");
    menu.AddItem("!lampset beam",     "Beam Opacity");
    menu.AddItem("!lampset halo",     "Halo Size");
    menu.AddItem("!lampset length",   "Length");
    menu.AddItem("!lampset width",    "Width");
    menu.AddItem("!lampset speed",    "Speed (Spin)");
    menu.AddItem("!lampset break",    "Breakable (0/1)");
    menu.AddItem("!lampset color",    "Set Color (R G B)");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_LampSettings(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        
        // Jika pilih Color, bagi arahan khas
        if (StrEqual(info, "!lampset color")) {
            CPrintToChat(client, "{olive}[VSLU]{default} Taip di chat: !lampset <R> <G> <B>");
        } else {
            // Hantar command contoh !lampset bright <value>
            CPrintToChat(client, "{olive}[VSLU]{default} Taip di chat: %s <value>", info);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_LampControl(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}
*/

void Menu_LockerManager(int client) {
    Menu menu = new Menu(Handler_LockerManager);
    menu.SetTitle("Footlocker");
    
    // Semua command diletak terus sebagai info (termasuk parameter)
    menu.AddItem("!sm_locker 1 0",    "Spawn: Molotov");
    menu.AddItem("!sm_locker 2 0",    "Spawn: Pipebomb");
    menu.AddItem("!sm_locker 4 0",    "Spawn: Vomitjar");
    menu.AddItem("!sm_locker 8 0",    "Spawn: Adrenaline");
    menu.AddItem("!sm_locker 16 0",   "Spawn: Pills");
    menu.AddItem("!sm_locker w 0",    "Spawn: Witch");
    menu.AddItem("!sm_lockerdel",     "Delete Aimed");
    menu.AddItem("!sm_lockerclear",   "Clear Map Lockers");
    menu.AddItem("!sm_lockerwipe",    "Wipe All (Config)");
    menu.AddItem("!sm_lockerglow",    "Toggle Glow");
    menu.AddItem("!sm_lockerlist",    "List Positions");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsManager(int client) {
    Menu menu = new Menu(Handler_BotsManager);
    menu.SetTitle("== Left4Bots Control ==");

    // v202.1.6.4.3.1.11: Susun 23 arahan asal ke kategori sahaja.
    // Backend command, target selection dan format chat Left4Bots kekal seperti asal.
    menu.AddItem("kirin", "Kirin Commands (01-100)");
    menu.AddItem("movement", "Movement & Position");
    menu.AddItem("items", "Items & Interaction");
    menu.AddItem("combat", "Combat & Support");
    menu.AddItem("orders", "Orders & AI");
    menu.AddItem("admin", "Admin / Debug");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsMovement(int client) {
    Menu menu = new Menu(Handler_BotsMovement);
    menu.SetTitle("== Left4Bots: Movement & Position ==");

    menu.AddItem("come", "Come to Me");
    menu.AddItem("follow", "Follow Target (follow)");
    menu.AddItem("goto", "Go to Location (goto)");
    menu.AddItem("hurry", "Hurry/Pause");
    menu.AddItem("lead", "Lead the Way");
    menu.AddItem("wait", "Wait/Hold");
    menu.AddItem("warp", "Warp/Teleport");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsItems(int client) {
    Menu menu = new Menu(Handler_BotsItems);
    menu.SetTitle("== Left4Bots: Items & Interaction ==");

    menu.AddItem("carry", "Carry Item");
    menu.AddItem("deploy", "Deploy Item");
    menu.AddItem("give", "Give Item");
    menu.AddItem("scavenge", "Scavenge");
    menu.AddItem("swap", "Swap Item");
    menu.AddItem("throw", "Throw Item");
    menu.AddItem("use", "Use/Press Button");
    menu.AddItem("usereset", "Reset Weapons");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsCombat(int client) {
    Menu menu = new Menu(Handler_BotsCombat);
    menu.SetTitle("== Left4Bots: Combat & Support ==");

    menu.AddItem("destroy", "Destroy Barricade");
    menu.AddItem("heal", "Heal Target");
    menu.AddItem("lock", "Lock Target/Shoot (lock)");
    menu.AddItem("tempheal", "Use Pills/Adrenaline");
    menu.AddItem("witch", "Kill Witch");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsOrdersAI(int client) {
    Menu menu = new Menu(Handler_BotsOrdersAI);
    menu.SetTitle("== Left4Bots: Orders & AI ==");

    menu.AddItem("cancel_menu", "Cancel Orders");
    menu.AddItem("auto_menu", "AI Automation");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsAdminDebug(int client) {
    Menu menu = new Menu(Handler_BotsAdminDebug);
    menu.SetTitle("== Left4Bots: Admin / Debug ==");

    menu.AddItem("admin_menu", "Admin Commands");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsKirinCommands(int client)
{
    Menu menu = new Menu(Handler_BotsKirinCommands);
    menu.SetTitle("== Left4Bots: Kirin Commands ==");

    menu.AddItem("system", "System / Settings");
    menu.AddItem("squad", "Squad / Rescue / Formation");
    menu.AddItem("combat", "Combat / Safety");
    menu.AddItem("itemnav", "Items / Objectives / Navigation");
    menu.AddItem("tactics", "Tactics 51-75");
    menu.AddItem("operations", "Operations 76-100");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsKirinSystem(int client)
{
    Menu menu = new Menu(Handler_BotsKirinCommandList);
    menu.SetTitle("== Kirin: System / Settings ==");

    menu.AddItem("khelp", "Help / Command List (khelp)");
    menu.AddItem("kstatus", "Status (kstatus)");
    menu.AddItem("kdebug", "Debug: Show State");
    menu.AddItem("kdebug on", "Debug: ON [Admin]");
    menu.AddItem("kdebug off", "Debug: OFF [Admin]");
    menu.AddItem("manual|kget <setting>", "kget <setting> (chat input)");
    menu.AddItem("manual|kfind <word>", "kfind <word> (chat input)");
    menu.AddItem("manual|kset <setting> <value>", "kset <setting> <value> [Admin]");
    menu.AddItem("kreload", "Reload Kirin Config [Admin]");
    menu.AddItem("kreset all", "Reset ALL Kirin Settings [Admin]");
    menu.AddItem("kpreset safe", "Preset: Safe [Admin]");
    menu.AddItem("kpreset balanced", "Preset: Balanced [Admin]");
    menu.AddItem("kpreset strong", "Preset: Strong [Admin]");
    menu.AddItem("kpreset performance", "Preset: Performance [Admin]");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsKirinSquad(int client)
{
    Menu menu = new Menu(Handler_BotsKirinCommandList);
    menu.SetTitle("== Kirin: Squad / Rescue / Formation ==");

    menu.AddItem("rescue", "Rescue Now");
    menu.AddItem("role auto", "Role: Auto");
    menu.AddItem("role medic", "Role: Medic");
    menu.AddItem("role assault", "Role: Assault");
    menu.AddItem("role support", "Role: Support");
    menu.AddItem("role scavenger", "Role: Scavenger");
    menu.AddItem("formation auto", "Formation: Auto");
    menu.AddItem("formation tight", "Formation: Tight");
    menu.AddItem("formation normal", "Formation: Normal");
    menu.AddItem("formation spread", "Formation: Spread");
    menu.AddItem("regroup", "Regroup");
    menu.AddItem("cover", "Cover Player");
    menu.AddItem("guard", "Bodyguard Player");
    menu.AddItem("escort", "Escort Player");
    menu.AddItem("squad", "Recalculate Squad Roles");
    menu.AddItem("focus", "Focus Aimed / Nearest SI");
    menu.AddItem("retreat", "Retreat to Safe Ground");
    menu.AddItem("support", "Immediate Fire Support");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsKirinCombat(int client)
{
    Menu menu = new Menu(Handler_BotsKirinCommandList);
    menu.SetTitle("== Kirin: Combat / Safety ==");

    menu.AddItem("tankmode auto", "Tank Mode: Auto");
    menu.AddItem("tankmode kite", "Tank Mode: Kite");
    menu.AddItem("tankmode hold", "Tank Mode: Hold");
    menu.AddItem("tankmode focus", "Tank Mode: Focus");
    menu.AddItem("rockguard", "Tank Rock Guard");
    menu.AddItem("witchmode auto", "Witch Mode: Auto");
    menu.AddItem("witchmode avoid", "Witch Mode: Avoid");
    menu.AddItem("witchmode crown", "Witch Mode: Crown");
    menu.AddItem("combatmode auto", "Combat Mode: Auto");
    menu.AddItem("combatmode safe", "Combat Mode: Safe");
    menu.AddItem("combatmode normal", "Combat Mode: Normal");
    menu.AddItem("combatmode aggressive", "Combat Mode: Aggressive");
    menu.AddItem("aggression auto", "Aggression: Auto");
    menu.AddItem("aggression safe", "Aggression: Safe");
    menu.AddItem("aggression normal", "Aggression: Normal");
    menu.AddItem("aggression strong", "Aggression: Strong");
    menu.AddItem("firesafe on", "Fire Safety: ON");
    menu.AddItem("firesafe off", "Fire Safety: OFF");
    menu.AddItem("throwmode auto", "Throw Mode: Auto");
    menu.AddItem("throwmode hold", "Throw Mode: Hold");
    menu.AddItem("throwmode safe", "Throw Mode: Safe");
    menu.AddItem("throwmode normal", "Throw Mode: Normal");
    menu.AddItem("throwmode free", "Throw Mode: Free");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsKirinItemNav(int client)
{
    Menu menu = new Menu(Handler_BotsKirinCommandList);
    menu.SetTitle("== Kirin: Items / Objective / Navigation ==");

    menu.AddItem("share", "Share Item");
    menu.AddItem("fetch", "Fetch Aimed Item");
    menu.AddItem("ammo on", "Ammo Reservation: ON");
    menu.AddItem("ammo off", "Ammo Reservation: OFF");
    menu.AddItem("weaponlock on", "Weapon Lock: ON");
    menu.AddItem("weaponlock off", "Weapon Lock: OFF");
    menu.AddItem("weaponlock rare", "Weapon Lock: Rare / T3");
    menu.AddItem("t3mode conserve", "T3 Mode: Conserve");
    menu.AddItem("t3mode normal", "T3 Mode: Normal");
    menu.AddItem("t3mode free", "T3 Mode: Free");
    menu.AddItem("defib", "Defib Target");
    menu.AddItem("carriercover", "Carrier Cover");
    menu.AddItem("objective", "Queue Aimed Objective");
    menu.AddItem("doorguard on", "Door Guard: ON");
    menu.AddItem("doorguard off", "Door Guard: OFF");
    menu.AddItem("interactmode queue", "Interact Mode: Queue");
    menu.AddItem("interactmode free", "Interact Mode: Free");
    menu.AddItem("unstuck", "Safe Unstuck");
    menu.AddItem("route record", "Route: Record");
    menu.AddItem("route mark", "Route: Mark");
    menu.AddItem("route undo", "Route: Undo Last Marker");
    menu.AddItem("route status", "Route: Status");
    menu.AddItem("route save", "Route: Save [Admin]");
    menu.AddItem("route load", "Route: Load");
    menu.AddItem("route play", "Route: Play");
    menu.AddItem("route mode once", "Route Mode: Once");
    menu.AddItem("route mode loop", "Route Mode: Loop");
    menu.AddItem("route mode patrol", "Route Mode: Patrol");
    menu.AddItem("route stop", "Route: Stop");
    menu.AddItem("route clear", "Route: Clear [Admin]");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsKirinTactics(int client)
{
    Menu menu = new Menu(Handler_BotsKirinCommandList);
    menu.SetTitle("== Kirin: Tactics 51-75 ==");

    menu.AddItem("holdpos", "Hold Position (default radius)");
    menu.AddItem("holdpos off", "Hold Position: OFF");
    menu.AddItem("guardpoint", "Guard Aimed Point");
    menu.AddItem("guardpoint off", "Guard Point: OFF");
    menu.AddItem("kfollow me", "Follow Me");
    menu.AddItem("kfollow off", "Follow Human: OFF");
    menu.AddItem("manual|kfollow <player_name>", "Follow Named Player (chat input)");
    menu.AddItem("fallback", "Fallback to Safe Position");
    menu.AddItem("emergency", "Emergency Cancel + Regroup");
    menu.AddItem("aipause", "Pause Kirin AI");
    menu.AddItem("airesume", "Resume Kirin AI");
    menu.AddItem("finalemode off", "Finale Mode: OFF");
    menu.AddItem("finalemode auto", "Finale Mode: Auto");
    menu.AddItem("finalemode hold", "Finale Mode: Hold");
    menu.AddItem("finalemode escape", "Finale Mode: Escape");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotsKirinOperations(int client)
{
    Menu menu = new Menu(Handler_BotsKirinCommandList);
    menu.SetTitle("== Kirin: Operations 76-100 ==");

    menu.AddItem("ping auto", "Ping: Auto");
    menu.AddItem("ping enemy", "Ping: Enemy");
    menu.AddItem("ping item", "Ping: Item");
    menu.AddItem("ping location", "Ping: Location");
    menu.AddItem("ping clear", "Ping: Clear");
    menu.AddItem("orders", "Inspect Orders");
    menu.AddItem("priority", "Priority: +1");
    menu.AddItem("priority up", "Priority: Up");
    menu.AddItem("priority down", "Priority: Down");
    menu.AddItem("priority 0", "Priority: 0");
    menu.AddItem("priority 3", "Priority: 3");
    menu.AddItem("priority 5", "Priority: 5");
    menu.AddItem("priority 7", "Priority: 7");
    menu.AddItem("priority 9", "Priority: 9");
    menu.AddItem("skiporder", "Skip Current Order");
    menu.AddItem("leader me", "Leader: Me");
    menu.AddItem("leader off", "Leader: Auto / OFF");
    menu.AddItem("manual|leader <player_name>", "Leader: Named Player (chat input)");
    menu.AddItem("leash", "Leash: Show Current");
    menu.AddItem("leash 500", "Leash: 500");
    menu.AddItem("leash 900", "Leash: 900");
    menu.AddItem("leash 1500", "Leash: 1500");
    menu.AddItem("leash 3000", "Leash: 3000");
    menu.AddItem("leash 5000", "Leash: 5000");
    menu.AddItem("nogo add", "No-Go: Add (default radius)");
    menu.AddItem("nogo list", "No-Go: List");
    menu.AddItem("manual|nogo remove <number>", "No-Go: Remove # (chat input)");
    menu.AddItem("nogo clear", "No-Go: Clear");
    menu.AddItem("singlefile on", "Single File: ON");
    menu.AddItem("singlefile off", "Single File: OFF");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BotTargetSelection(int client) {
    Menu menu = new Menu(Handler_BotTarget);
    menu.SetTitle("Target for: %s", g_sSelectedBotCmd);
    
    // Kekalkan pilihan untuk semua bot
    menu.AddItem("bot", "Random Bot (bot)"); // bot (automatik dipilih)
    menu.AddItem("bots", "All Bots (bots)"); // bots (semua bot)
    menu.AddItem("Nick", "Nick");
    menu.AddItem("Rochelle", "Rochelle");
    menu.AddItem("Coach", "Coach");
    menu.AddItem("Ellis", "Ellis");
    menu.AddItem("Bill", "Bill");
    menu.AddItem("Zoey", "Zoey");
    menu.AddItem("Francis", "Francis");
    menu.AddItem("Louis", "Louis");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- MENU PILIHAN SWITCH CANCEL ---
void Menu_CancelSwitchSelection(int client) {
    Menu menu = new Menu(Handler_CancelSwitch);
    menu.SetTitle("== Cancel Orders (Switch) ==");
    
    menu.AddItem("current", "Current (Abort current order)");
    menu.AddItem("orders", "Orders (Abort all orders/queue)");
    menu.AddItem("defib", "Defib (Abort pending defib)");
    menu.AddItem("all", "All / Empty (Abort everything)");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- MENU TARGET KHUSUS CANCEL (Hanya 'bots' & 8 Individu - 'bot' dilarang) ---
void Menu_CancelTargetSelection(int client) {
    Menu menu = new Menu(Handler_CancelTarget);
    menu.SetTitle("Cancel Target for: %s", g_sCancelSwitch);
    
    menu.AddItem("bots", "All Bots (bots)");
    menu.AddItem("Nick", "Nick");
    menu.AddItem("Rochelle", "Rochelle");
    menu.AddItem("Coach", "Coach");
    menu.AddItem("Ellis", "Ellis");
    menu.AddItem("Bill", "Bill");
    menu.AddItem("Zoey", "Zoey");
    menu.AddItem("Francis", "Francis");
    menu.AddItem("Louis", "Louis");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- 1. MENU PILIHAN ARAHAN ADMIN ---
void Menu_AdminCmdSelection(int client) {
    Menu menu = new Menu(Handler_AdminCmd);
    menu.SetTitle("== Left4Bots Admin Commands ==");
    
    menu.AddItem("die", "Die (Kill bot instantly)");
    menu.AddItem("dump", "Dump AI Data (To console)");
    menu.AddItem("pause", "Pause (Force bot pause)");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- 2. MENU TARGET ADMIN (Menyokong 'bot', 'bots', dan 8 Individu) ---
void Menu_AdminTargetSelection(int client) {
    Menu menu = new Menu(Handler_AdminTarget);
    menu.SetTitle("Admin Target for: %s", g_sAdminCmd);
    
    // Menyokong ketiga-tengah sumber seperti dokumentasi GitHub
    menu.AddItem("bot", "Aimed Bot (bot)");     // Bot yang sedang dipandang
    menu.AddItem("bots", "All Bots (bots)");     // Kesemua bot
    menu.AddItem("Nick", "Nick");
    menu.AddItem("Rochelle", "Rochelle");
    menu.AddItem("Coach", "Coach");
    menu.AddItem("Ellis", "Ellis");
    menu.AddItem("Bill", "Bill");
    menu.AddItem("Zoey", "Zoey");
    menu.AddItem("Francis", "Francis");
    menu.AddItem("Louis", "Louis");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- 1. MENU PILIHAN SWITCH AUTOMATION ---
void Menu_AutoSwitchSelection(int client) {
    Menu menu = new Menu(Handler_AutoSwitch);
    menu.SetTitle("== AI Automation (Switch) ==");
    
    menu.AddItem("current", "Current (Start current task only)");
    menu.AddItem("all", "All (Start current & next tasks)");
    menu.AddItem("stop", "Stop (Halt automation system)");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// --- 2. MENU TARGET AUTOMATION ---
void Menu_AutoTargetSelection(int client) {
    Menu menu = new Menu(Handler_AutoTarget);
    menu.SetTitle("Automation Target for: %s", g_sAutoSwitch);
    
    menu.AddItem("bots", "All Bots (bots)");
    menu.AddItem("bot", "Aimed Bot (bot)");
    menu.AddItem("Nick", "Nick");
    menu.AddItem("Rochelle", "Rochelle");
    menu.AddItem("Coach", "Coach");
    menu.AddItem("Ellis", "Ellis");
    menu.AddItem("Bill", "Bill");
    menu.AddItem("Zoey", "Zoey");
    menu.AddItem("Francis", "Francis");
    menu.AddItem("Louis", "Louis");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StormControl(int client) {
    Menu menu = new Menu(Handler_Storm);
    menu.SetTitle("Storm Control");
    
    menu.AddItem("!stormstart",   "Start Storm");
    menu.AddItem("!stormstop",    "Stop Storm");
    menu.AddItem("!stormrefresh", "Refresh Plugin");
    menu.AddItem("!stormreset",   "Reset Weather");
    menu.AddItem("!lightning",    "Lightning Strike");
    menu.AddItem("!lightningaim", "Lightning (Aim)");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StormEnvironment(int client) {
    Menu menu = new Menu(Handler_Storm);
    menu.SetTitle("Weather Environment");
    
    menu.AddItem("!rains", "Toggle Rain");
    menu.AddItem("!snows", "Toggle Snow");
    menu.AddItem("!wind",  "Toggle Wind");
    menu.AddItem("!fog",   "Toggle Fog");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StormAdvanced(int client) {
    Menu menu = new Menu(Handler_Storm);
    menu.SetTitle("Storm Advanced");
    menu.AddItem("!stormpreset",   "Select Preset");
    menu.AddItem("!stormconfig",   "Display Config");
    menu.AddItem("!maplight",      "Map Lighting");
    menu.AddItem("!stormset",      "Set Weather");
    menu.AddItem("!background",    "Background Color");
    menu.AddItem("!farz",          "Far Z-Clip");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StormHub(int client) {
    Menu menu = new Menu(Handler_StormHub);
    menu.SetTitle("== Weather Control ==");
    menu.AddItem("control", "Storm Controls");
    menu.AddItem("env",     "Environment Settings");
    menu.AddItem("adv",     "Advanced Settings");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GrenadeHub(int client) {
    Menu menu = new Menu(Handler_GrenadeHub);
    menu.SetTitle("Grenade Categories");
    menu.AddItem("molotov", "Molotov Effects");
    menu.AddItem("pipe",    "PipeBomb Effects");
    menu.AddItem("vomit",   "VomitJar Effects");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GrenadeSelect(int client, int group) {
    Menu menu = new Menu(Handler_GrenadeExec);
    menu.SetTitle("Select Grenade Mode");
    
    // Kita buat string "group:type", contoh: "1:1"
    if (group == 1) { 
        menu.AddItem("1:1", "Bomb");
        menu.AddItem("1:2", "Cluster");
        menu.AddItem("1:3", "Firework");
        menu.AddItem("1:4", "Smoke");
        menu.AddItem("1:16", "Fire Cluster");
        menu.AddItem("1:18", "Flak");
        menu.AddItem("1:19", "Airstrike");
    } else if (group == 2) { 
        menu.AddItem("2:5", "Black Hole");
        menu.AddItem("2:6", "Flashbang");
        menu.AddItem("2:7", "Shield");
        menu.AddItem("2:8", "Tesla");
        menu.AddItem("2:17", "Bullets");
        menu.AddItem("2:14", "Glow");
        menu.AddItem("2:20", "Weapon");
    } else if (group == 3) {
        menu.AddItem("3:9", "Chemical");
        menu.AddItem("3:10", "Freeze");
        menu.AddItem("3:11", "Medic");
        menu.AddItem("3:12", "Vaporizer");
        menu.AddItem("3:13", "Extinguisher");
        menu.AddItem("3:15", "Anti-Gravity");
    }
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AnomalyControl(int client) {
    Menu menu = new Menu(Handler_Anomaly);
    menu.SetTitle("Anomaly");
    
    menu.AddItem("!anomaly",   "Create Anomaly (Aim)");
    menu.AddItem("!anom",      "Spawn Anomaly (Random)");
    menu.AddItem("!anomoff",   "Remove Active Anomaly");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MutantHub(int client) {
    Menu menu = new Menu(Handler_MutantHub);
    menu.SetTitle("Mutant");
    menu.AddItem("spawner", "Spawn Mutants");
    menu.AddItem("utility", "Utility Settings");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MutantControl(int client) {
    Menu menu = new Menu(Handler_Mutant);
    menu.SetTitle("Mutant Spawner");
    
    menu.AddItem("!mutantbomb",   "Spawn Bomb Zombie");
    menu.AddItem("!mutantfire",   "Spawn Fire Zombie");
    menu.AddItem("!mutantghost",  "Spawn Ghost Zombie");
    menu.AddItem("!mutantmind",   "Spawn Mind Zombie");
    menu.AddItem("!mutantsmoke",  "Spawn Smoke Zombie");
    menu.AddItem("!mutantspit",   "Spawn Spit Zombie");
    menu.AddItem("!mutanttesla",  "Spawn Tesla Zombie");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MutantUtility(int client) {
    Menu menu = new Menu(Handler_Mutant);
    menu.SetTitle("Mutant Utility");
    
    menu.AddItem("!mutants",        "Spawn ALL Mutants");
    menu.AddItem("!mutantsrefresh", "Refresh Mutants Config");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongmanManager(int client) {
    Menu menu = new Menu(Handler_StrongmanManager);
    menu.SetTitle("Strongman Control");
    
    // Ikut format GunCabinet: Guna tanda '!'
    menu.AddItem("!strong",        "Spawn Strongman");
    menu.AddItem("!strongman",     "Save & Spawn Strongman");
    menu.AddItem("!strong_del",    "Delete Aimed");
    menu.AddItem("!strong_clear",  "Clear Map Only");
    menu.AddItem("!strong_wipe",   "Wipe All (Save)");
    menu.AddItem("!strong_list",   "List Positions");
    menu.AddItem("!strong_pos",    "Adjust Position/Angle");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MustachioManager(int client) {
    Menu menu = new Menu(Handler_MustachioManager);
    menu.SetTitle("Mustachio Control");
    
    // Format ikut gaya GunCabinet
    menu.AddItem("!must",        "Spawn Mustachio");
    menu.AddItem("!mustachio",   "Save & Spawn Mustachio");
    menu.AddItem("!must_del",    "Delete Aimed");
    menu.AddItem("!must_clear",  "Clear Map Only");
    menu.AddItem("!must_wipe",   "Wipe All (Save)");
    menu.AddItem("!must_list",   "List Positions");
    menu.AddItem("!must_pos",    "Adjust Position/Angle");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BarrelManager(int client) {
    Menu menu = new Menu(Handler_BarrelManager);
    menu.SetTitle("== Barrel ==");
    
    menu.AddItem("barrel", "Spawn Barrel");
    menu.AddItem("barrelsave", "Spawn & Save Barrel");
    menu.AddItem("barrellist", "List All Barrels");
    menu.AddItem("barreldel", "Delete Nearest Barrel");
    menu.AddItem("barrelclear", "Clear Map Barrels");
    menu.AddItem("barrelwipe", "Wipe All & Config");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public void Menu_ClosetControl(int client) {
    Menu menu = new Menu(Handler_ClosetControl);
    menu.SetTitle("== Rescue Closet ==");
    
    menu.AddItem("sm_closet", "Spawn Temp Closet");
    menu.AddItem("sm_closet_save", "Spawn & Save Closet");
    menu.AddItem("sm_closet_del", "Delete Closet (Aimed)");
    menu.AddItem("sm_closet_pos", "Adjust Origin/Pos");
    menu.AddItem("sm_closet_glow", "Toggle Glow");
    menu.AddItem("sm_closet_list", "List All Closets");
    menu.AddItem("sm_closet_tele", "Teleport to Closet");
    menu.AddItem("sm_closet_clear", "Clear Map Closets");
    menu.AddItem("sm_closet_wipe", "Wipe All & Config");
    menu.AddItem("sm_closet_reload", "Reload Config Data");
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Sub-Menu Pemilihan Model (Menggunakan Remember & DisplayRemembered sepenuhnya)
public void Menu_ClosetModelSelect(int client, const char[] command) {
    Menu menu = new Menu(Handler_ClosetModelSelect);
    
    if (StrEqual(command, "sm_closet_save")) {
        menu.SetTitle("== Select Model (Save) ==");
        menu.AddItem("sm_closet_save 0", "Toilet Model");
        menu.AddItem("sm_closet_save 1", "Gun Cabinet Model");
        menu.AddItem("sm_closet_save 2", "Invisible Model");
    } else {
        menu.SetTitle("== Select Model (Temp) ==");
        menu.AddItem("sm_closet 0", "Toilet Model");
        menu.AddItem("sm_closet 1", "Gun Cabinet Model");
        menu.AddItem("sm_closet 2", "Invisible Model");
    }
    
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// UNIVERSAL DOWNPOUR - INTERNAL RUNTIME SIGNATURE + TOGGLE
// -----------------------------------------------------------------------------
// Detection is based only on a unique name published INSIDE the VScript.
// The external VPK filename can be renamed freely.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// 09. DISPLAY + FINALE SOLDIERS
// -----------------------------------------------------------------------------

// --- MENU UTAMA DISPLAY ---
void Menu_DisplaySettings(int client) {
    Menu menu = new Menu(Handler_DisplaySettings);
    menu.SetTitle("== [SPM] Display Settings ==");

    char radarLabel[64], statsLabel[64], ptgLabel[64], fbLabel[64], thirdPersonLabel[64], downpourLabel[96];
    char blind[64], directorToggle[64];
    Format(radarLabel, sizeof(radarLabel), "World Scanner: [%s]", g_bShowRadar[client] ? "HIDUP" : "MATI");
    Format(statsLabel, sizeof(statsLabel), "Damage Stats: [%s]", g_bShowStats[client] ? "HIDUP" : "MATI");
    Format(ptgLabel, sizeof(ptgLabel), "Spawn PTG");
    ConVar cvarFB = FindConVar("mat_fullbright");
    bool isFullbrightOn = (cvarFB != null && cvarFB.IntValue > 0);
    Format(fbLabel, sizeof(fbLabel), "Fullbright Mode: %s", isFullbrightOn ? "ON" : "OFF");
    Format(thirdPersonLabel, sizeof(thirdPersonLabel), "3rd Person: [%s]", g_bThirdPerson[client] ? "HIDUP" : "MATI");

    // Display-only CVar rows. Survivor/Infected controls moved to their own menus.
    Format(blind, sizeof(blind), "Blind (Idle): %s", (GetConVarInt(FindConVar("nb_blind")) == 1) ? "ON" : "OFF");
    Format(directorToggle, sizeof(directorToggle), "Director Spawn: %s", g_bDirectorActive ? "ON" : "OFF");

    menu.AddItem("world_scanner", radarLabel);
    menu.AddItem("damage_stats", statsLabel);
    menu.AddItem("ptg", ptgLabel);
    menu.AddItem("fullbright", fbLabel);
    menu.AddItem("thirdperson", thirdPersonLabel);

    // CVar Settings merged into Display Menu.
    menu.AddItem("toggle_blind", blind);
    menu.AddItem("director_toggle", directorToggle);
    menu.AddItem("event_settings", "Event Settings");
    bool crashReady = KirinCrash_IsLoaded();
    menu.AddItem(
        "kirin_crash",
        "Kirin Crash",
        crashReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    // Flashlight controls live inside the dedicated Flashlight menu.
    bool flashlightReady = KirinExternal_CommandReady("sm_light");
    menu.AddItem(
        "flashlight",
        "Flashlight",
        flashlightReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    bool downpourReady = UniversalDownpour_IsLoaded();
    bool downpourEnabled = downpourReady && UniversalDownpour_GetEnabled();

    Format(
        downpourLabel,
        sizeof(downpourLabel),
        "Universal Downpour: [%s]",
        downpourEnabled ? "HIDUP" : "MATI"
    );

    menu.AddItem(
        "downpour",
        downpourLabel,
        downpourReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    bool gasPourReady = GasPour_IsLoaded();

    menu.AddItem(
        "gaspour",
        "Gas Pour Trap",
        gasPourReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );


    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// FLASHLIGHT MENU BRIDGE
// Bridges Silvers' l4d_flashlight commands into Display Settings.
// Personal light options use the plugin commands. Bot Light uses the patched
// l4d_flashlight_bots master CVar so OFF creates no bot waist/light entities
// and avoids the old per-bot command/recreate loop.
// -----------------------------------------------------------------------------
void Menu_FlashlightSettings(int client)
{
    Menu menu = new Menu(Handler_FlashlightSettings);
    menu.SetTitle("== Flashlight ==");

    bool lightReady = KirinExternal_CommandReady("sm_light");
    bool bowReady = KirinExternal_CommandReady("sm_lightbow");
    bool clientReady = KirinExternal_CommandReady("sm_lightclient");
    bool canTarget = clientReady && CheckCommandAccess(client, "sm_lightclient", ADMFLAG_ROOT, true);

    ConVar botMaster = FindConVar("l4d_flashlight_bots");
    bool canBots = botMaster != null && CheckCommandAccess(client, "sm_lightclient", ADMFLAG_ROOT, true);
    bool botsOn = botMaster != null && botMaster.BoolValue;

    char botsOnlyLabel[64];
    Format(
        botsOnlyLabel,
        sizeof(botsOnlyLabel),
        "Bot Light: [%s]",
        botsOn ? "ON" : "OFF"
    );

    menu.AddItem("toggle", "My Flashlight: Toggle", lightReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("bots_only", botsOnlyLabel, canBots ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("random", "My Light: Random Color", lightReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("rainbow", "My Light: Rainbow Toggle", bowReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("colors", "My Light: Color Presets", lightReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("clients", "Client Flashlight [Admin]", canTarget ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Bot master state is applied inside patched Flashlight.sp. No per-bot
// sm_lightclient loop is needed here, which avoids repeated entity recreation.

void KirinFlashlight_AddColorItems(Menu menu)
{
    menu.AddItem("red", "Red");
    menu.AddItem("green", "Green");
    menu.AddItem("blue", "Blue");
    menu.AddItem("purple", "Purple");
    menu.AddItem("cyan", "Cyan");
    menu.AddItem("orange", "Orange");
    menu.AddItem("white", "White");
    menu.AddItem("pink", "Pink");
    menu.AddItem("lime", "Lime");
    menu.AddItem("maroon", "Maroon");
    menu.AddItem("teal", "Teal");
    menu.AddItem("yellow", "Yellow");
    menu.AddItem("grey", "Grey");
    menu.AddItem("random", "Random");
    menu.AddItem("bow", "Rainbow (Bow)");
    menu.AddItem("off", "Off");
}

void Menu_FlashlightSelfColors(int client)
{
    Menu menu = new Menu(Handler_FlashlightSelfColors);
    menu.SetTitle("== My Flashlight Color ==");
    KirinFlashlight_AddColorItems(menu);
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_FlashlightClients(int client)
{
    Menu menu = new Menu(Handler_FlashlightClients);
    menu.SetTitle("== Client Flashlight ==\nSelect alive player");

    char userid[16], label[96];
    bool found = false;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsPlayerAlive(i))
            continue;

        IntToString(GetClientUserId(i), userid, sizeof(userid));
        Format(label, sizeof(label), "%N%s", i, IsFakeClient(i) ? " [BOT]" : "");
        menu.AddItem(userid, label);
        found = true;
    }

    if (!found)
        menu.AddItem("none", "No alive players", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_FlashlightClientActions(int client, int userid)
{
    int target = GetClientOfUserId(userid);
    if (target <= 0 || !IsClientInGame(target))
    {
        CPrintToChat(client, "{olive}[SPM]{default} Target flashlight sudah tidak tersedia.");
        Menu_FlashlightClients(client);
        return;
    }

    Menu menu = new Menu(Handler_FlashlightClientActions);

    char title[128], info[48];
    Format(title, sizeof(title), "== Client Flashlight ==\nTarget: %N", target);
    menu.SetTitle(title);

    Format(info, sizeof(info), "%d|toggle", userid);
    menu.AddItem(info, "Toggle Light");
    Format(info, sizeof(info), "%d|random", userid);
    menu.AddItem(info, "Random Color");
    Format(info, sizeof(info), "%d|bow", userid);
    menu.AddItem(info, "Rainbow (Bow)");
    Format(info, sizeof(info), "%d|off", userid);
    menu.AddItem(info, "Off");
    Format(info, sizeof(info), "%d|colors", userid);
    menu.AddItem(info, "Color Presets");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_FlashlightClientColors(int client, int userid)
{
    int target = GetClientOfUserId(userid);
    if (target <= 0 || !IsClientInGame(target))
    {
        Menu_FlashlightClients(client);
        return;
    }

    Menu menu = new Menu(Handler_FlashlightClientColors);
    char title[128], info[48];
    Format(title, sizeof(title), "== Client Light Color ==\nTarget: %N", target);
    menu.SetTitle(title);

    static const char colors[][] = {
        "red", "green", "blue", "purple", "cyan", "orange", "white", "pink",
        "lime", "maroon", "teal", "yellow", "grey", "random", "bow", "off"
    };
    static const char labels[][] = {
        "Red", "Green", "Blue", "Purple", "Cyan", "Orange", "White", "Pink",
        "Lime", "Maroon", "Teal", "Yellow", "Grey", "Random", "Rainbow (Bow)", "Off"
    };

    for (int i = 0; i < sizeof(colors); i++)
    {
        Format(info, sizeof(info), "%d|%s", userid, colors[i]);
        menu.AddItem(info, labels[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_WorldScanner(int client)
{
    Menu menu = new Menu(Handler_WorldScanner);

    char title[128], rangeName[32], label[96];
    KirinScanner_GetRangeName(client, rangeName, sizeof(rangeName));
    Format(title, sizeof(title), "== World Scanner ==\nRange: %s\nCombined HUD: Auto", rangeName);
    menu.SetTitle(title);

    Format(label, sizeof(label), "Scanner: [%s]", g_bShowRadar[client] ? "HIDUP" : "MATI");
    menu.AddItem("toggle", label);

    Format(label, sizeof(label), "Special Infected: [%s]", g_bKirinScannerSI[client] ? "ON" : "OFF");
    menu.AddItem("si", label);
    Format(label, sizeof(label), "Items: [%s]", g_bKirinScannerItems[client] ? "ON" : "OFF");
    menu.AddItem("items", label);
    Format(label, sizeof(label), "Saferoom: [%s]", g_bKirinScannerSaferoom[client] ? "ON" : "OFF");
    menu.AddItem("saferoom", label);
    Format(label, sizeof(label), "Radio / Rescue: [%s]", g_bKirinScannerRadio[client] ? "ON" : "OFF");
    menu.AddItem("radio", label);
    Format(label, sizeof(label), "Generator: [%s]", g_bKirinScannerGenerator[client] ? "ON" : "OFF");
    menu.AddItem("generator", label);

    Format(label, sizeof(label), "Scanner Range: %s", rangeName);
    menu.AddItem("range", label);
    menu.AddItem("defaults", "Reset Scanner Defaults");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_DamageStats(int client)
{
    Menu menu = new Menu(Handler_DamageStats);
    menu.SetTitle("== Damage Stats ==\nCombined HUD: Auto");

    char label[96];
    Format(label, sizeof(label), "Damage Stats: [%s]", g_bShowStats[client] ? "HIDUP" : "MATI");
    menu.AddItem("toggle", label);
    Format(label, sizeof(label), "My Damage: [%s]", g_bKirinDamageMine[client] ? "ON" : "OFF");
    menu.AddItem("mine", label);
    Format(label, sizeof(label), "Bot Damage: [%s]", g_bKirinDamageBots[client] ? "ON" : "OFF");
    menu.AddItem("bots", label);
    Format(label, sizeof(label), "Team Total: [%s]", g_bKirinDamageTeam[client] ? "ON" : "OFF");
    menu.AddItem("team", label);
    Format(label, sizeof(label), "Enemy Damage: [%s]", g_bKirinDamageEnemy[client] ? "ON" : "OFF");
    menu.AddItem("enemy", label);
    Format(label, sizeof(label), "Number Format: %s", g_bKirinDamageExact[client] ? "Exact" : "Short");
    menu.AddItem("format", label);

    menu.AddItem("reset_me", "Reset My Stats");
    menu.AddItem(
        "reset_all",
        "Reset All Stats [Admin]",
        CheckCommandAccess(client, "kirin_damage_reset_all", ADMFLAG_GENERIC, true) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// KIRIN ALL - DISPLAY MENU VScript INTEGRATIONS
// -----------------------------------------------------------------------------
// These menus are intentionally exposed ONLY from Display Menu.
// Detection is based only on the internal VScript filenames.
// -----------------------------------------------------------------------------

void Menu_GnomeTurretIntegration(int client)
{
    if (!GnomeTurretIntegration_IsLoaded())
    {
        GnomeTurretIntegration_PrintStatus(client);
        Menu_DisplaySettings(client);
        return;
    }

    KuroDisplay_EnsureConfig("gnome");

    Menu menu = new Menu(Handler_GnomeTurretIntegration);
    menu.SetTitle("== Gnome Turret [Integration] ==");

    char label[96];
    int demolition = KuroDisplay_GetSetting("gnome", "DemolitionShot", 1);
    int damage = KuroDisplay_GetSetting("gnome", "GnomeTurretDamage", 500);
    int ammo = KuroDisplay_GetSetting("gnome", "GnomeTurretAmmoBase", 999);

    Format(label, sizeof(label), "Demolition Shot: [%s]", demolition > 0 ? "ON" : "OFF");
    menu.AddItem("demolition", label);

    Format(label, sizeof(label), "Turret Damage: %d", damage);
    menu.AddItem("damage", label);

    Format(label, sizeof(label), "Base Ammo: %d", ammo);
    menu.AddItem("ammo", label);

    menu.AddItem("apply", "Apply Current Settings");
    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_TurretCoreIntegration(int client)
{
    if (!TurretCoreIntegration_IsLoaded())
    {
        TurretCoreIntegration_PrintStatus(client);
        Menu_DisplaySettings(client);
        return;
    }

    Menu menu = new Menu(Handler_TurretCoreIntegration);
    menu.SetTitle("== Turret Core [Integration] ==");

    char label[96];
    int damage = KuroDisplay_GetSetting("turret", "sv_turret_damage", 500);
    int ammo = KuroDisplay_GetSetting("turret", "sv_turret_max_ammo", 999);
    int range = KuroDisplay_GetSetting("turret", "sv_turret_max_range", 6666);
    int angle = KuroDisplay_GetSetting("turret", "sv_turret_view_angle", 180);

    Format(label, sizeof(label), "Damage: %d", damage);
    menu.AddItem("damage", label);

    Format(label, sizeof(label), "Max Ammo: %d", ammo);
    menu.AddItem("ammo", label);

    Format(label, sizeof(label), "Max Range: %d", range);
    menu.AddItem("range", label);

    Format(label, sizeof(label), "View Angle: %d", angle);
    menu.AddItem("angle", label);

    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SuperShoveIntegration(int client)
{
    if (!SuperShoveIntegration_IsLoaded())
    {
        SuperShoveIntegration_PrintStatus(client);
        Menu_SurvivorPowers(client);
        return;
    }

    KuroDisplay_EnsureConfig("shove");

    Menu menu = new Menu(Handler_SuperShoveIntegration);
    menu.SetTitle("== Super Shove [Integration] ==");

    char label[112];
    char mode[48];

    int user = KuroDisplay_GetSetting("shove", "SuperShoveUser", 3);
    KuroDisplay_GetUserModeName(user, mode, sizeof(mode));
    Format(label, sizeof(label), "Users: %s", mode);
    menu.AddItem("user", label);

    Format(label, sizeof(label), "Damage: %d", KuroDisplay_GetSetting("shove", "SuperShoveDamage", 30));
    menu.AddItem("damage", label);

    Format(label, sizeof(label), "Gore Mode: [%s]", KuroDisplay_GetSetting("shove", "SuperShoveGoreMode", 1) > 0 ? "ON" : "OFF");
    menu.AddItem("gore", label);

    Format(label, sizeof(label), "Extra Effect: %d", KuroDisplay_GetSetting("shove", "SuperShoveExtraEffect", 1));
    menu.AddItem("effect", label);

    Format(label, sizeof(label), "Pushback Power: %d", KuroDisplay_GetSetting("shove", "ShovePushbackPower", 300));
    menu.AddItem("power", label);

    int surv = KuroDisplay_GetSetting("shove", "ShovePushbackSurvivor", 0);
    KuroDisplay_GetUserModeName(surv, mode, sizeof(mode));
    Format(label, sizeof(label), "Push Survivor: %s", mode);
    menu.AddItem("survivor", label);

    int si = KuroDisplay_GetSetting("shove", "ShovePushbackSI", 1);
    Format(label, sizeof(label), "Push SI Mode: %d", si);
    menu.AddItem("si", label);

    Format(label, sizeof(label), "Push Tank: [%s]", KuroDisplay_GetSetting("shove", "ShovePushbackTank", 1) > 0 ? "ON" : "OFF");
    menu.AddItem("tank", label);

    Format(label, sizeof(label), "Push Object: [%s]", KuroDisplay_GetSetting("shove", "ShovePushbackObject", 1) > 0 ? "ON" : "OFF");
    menu.AddItem("object", label);

    Format(label, sizeof(label), "Infinite Shove: [%s]", KuroDisplay_GetSetting("shove", "InfiniteShoveMode", 0) > 0 ? "ON" : "OFF");
    menu.AddItem("infinite", label);

    Format(label, sizeof(label), "Damage Objects: [%s]", KuroDisplay_GetSetting("shove", "ApplyDamageOnObject", 0) > 0 ? "ON" : "OFF");
    menu.AddItem("damageobject", label);

    menu.AddItem("apply", "Apply Current Settings");
    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_UndeadSurvivorsIntegration(int client)
{
    if (!UndeadSurvivorsIntegration_IsLoaded())
    {
        UndeadSurvivorsIntegration_PrintStatus(client);
        Menu_SurvivorSupport(client);
        return;
    }

    KuroDisplay_EnsureConfig("undead");

    Menu menu = new Menu(Handler_UndeadSurvivorsIntegration);
    menu.SetTitle("== Undead Survivors [Integration] ==");

    char label[112];
    char mode[56];

    int reviveMode = KuroDisplay_GetSetting("undead", "AutoReviveMode", 1);
    KuroDisplay_GetReviveModeName(reviveMode, mode, sizeof(mode));
    Format(label, sizeof(label), "Revive Mode: %s", mode);
    menu.AddItem("mode", label);

    int user = KuroDisplay_GetSetting("undead", "AutoReviveUser", 3);
    KuroDisplay_GetUserModeName(user, mode, sizeof(mode));
    Format(label, sizeof(label), "Revive Users: %s", mode);
    menu.AddItem("user", label);

    Format(label, sizeof(label), "Revive Interval: %d sec", KuroDisplay_GetSetting("undead", "AutoReviveInterval", 10));
    menu.AddItem("interval", label);

    Format(label, sizeof(label), "Revive Full Health: [%s]", KuroDisplay_GetSetting("undead", "AutoReviveInFullHealth", 0) > 0 ? "ON" : "OFF");
    menu.AddItem("fullhealth", label);

    Format(label, sizeof(label), "Item Auto Grab: %d", KuroDisplay_GetSetting("undead", "ItemAutoGrab", 0));
    menu.AddItem("items", label);

    Format(label, sizeof(label), "Revive Notification: [%s]", KuroDisplay_GetSetting("undead", "AutoReviveNotification", 0) > 0 ? "ON" : "OFF");
    menu.AddItem("notify", label);

    menu.AddItem("apply", "Apply Current Settings");
    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void KuroDisplay_OpenValueMenu(int client, const char[] system, const char[] key)
{
    strcopy(g_sDisplayVScriptEditSystem[client], sizeof(g_sDisplayVScriptEditSystem[]), system);
    strcopy(g_sDisplayVScriptEditKey[client], sizeof(g_sDisplayVScriptEditKey[]), key);

    int fallback = KuroDisplay_GetDefault(system, key);
    int current = KuroDisplay_GetSetting(system, key, fallback);

    char niceName[64];
    KuroDisplay_GetSettingName(key, niceName, sizeof(niceName));

    Menu menu = new Menu(Handler_KuroDisplayValueMenu);
    menu.SetTitle("== %s ==\nCurrent: %d", niceName, current);

    menu.AddItem("m1000", "-1000");
    menu.AddItem("m100", "-100");
    menu.AddItem("m10", "-10");
    menu.AddItem("m1", "-1");
    menu.AddItem("p1", "+1");
    menu.AddItem("p10", "+10");
    menu.AddItem("p100", "+100");
    menu.AddItem("p1000", "+1000");
    menu.AddItem("default", "Reset This Value");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// GAS POUR TRAP (kirin better.vpk / chch_gas_pour_trap.nut)
// Kirin only controls the three known Settings keys used by the original addon.
// The actual pour/puddle/ignite gameplay remains entirely in the VScript.
// -----------------------------------------------------------------------------


void Menu_GasPourTrap(int client)
{
    if (!GasPour_IsLoaded())
    {
        GasPour_PrintStatus(client);
        Menu_DisplaySettings(client);
        return;
    }

    GasPour_EnsureConfig(client);

    float fireDuration = GasPour_GetFloatSetting("FireDuration", 15.0);
    int totalUses = GasPour_GetIntSetting("TotalGasUses", 3);
    int damage = GasPour_GetIntSetting("FlameDamage", 10);

    Menu menu = new Menu(Handler_GasPourTrap);

    char title[160];
    Format(
        title,
        sizeof(title),
        "== Gas Pour Trap ==\nFire:%.1fs | Uses:%d | Damage:%d",
        fireDuration,
        totalUses,
        damage
    );
    menu.SetTitle(title);

    char label[96];

    Format(label, sizeof(label), "Fire Duration: %.1f sec", fireDuration);
    menu.AddItem("FireDuration", label);

    Format(label, sizeof(label), "Gas Uses: %d", totalUses);
    menu.AddItem("TotalGasUses", label);

    Format(label, sizeof(label), "Flame Damage: %d", damage);
    menu.AddItem("FlameDamage", label);

    menu.AddItem("reset", "Reset Original Defaults");
    menu.AddItem("status", "Check");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GasPourValue(int client)
{
    char key[32];
    strcopy(key, sizeof(key), g_sGasPourEditKey[client]);

    Menu menu = new Menu(Handler_GasPourValue);

    float current;
    float minimum;
    float maximum;
    float original;

    if (StrEqual(key, "FireDuration"))
    {
        current = GasPour_GetFloatSetting(key, 15.0);
        minimum = 1.0;
        maximum = 120.0;

        ConVar infernoLife = FindConVar("inferno_flame_lifetime");
        original = infernoLife != null ? infernoLife.FloatValue : 15.0;
    }
    else if (StrEqual(key, "TotalGasUses"))
    {
        current = float(GasPour_GetIntSetting(key, 3));
        minimum = 1.0;
        maximum = 20.0;
        original = 3.0;
    }
    else
    {
        current = float(GasPour_GetIntSetting("FlameDamage", 10));
        minimum = 0.0;
        maximum = 100.0;
        original = 10.0;
    }

    char title[128];
    Format(title, sizeof(title), "== Gas Pour: %s ==\nCurrent: %.2f", key, current);
    menu.SetTitle(title);

    menu.AddItem("-5", "-5");
    menu.AddItem("-1", "-1");
    menu.AddItem("+1", "+1");
    menu.AddItem("+5", "+5");

    char resetLabel[64];
    Format(resetLabel, sizeof(resetLabel), "Reset: %.2f", original);
    menu.AddItem("reset", resetLabel);

    menu.ExitBackButton = true;

    // Keep compiler aware that bounds are deliberately defined here.
    if (minimum > maximum)
        menu.AddItem("_invalid", "Invalid Range", ITEMDRAW_DISABLED);

    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// GUARD CAT DRONE (drone.vpk)
// Command asal addon:
//   gc
//   gc pistol / smg / mp5 / silenced / random
//   gc a / b / e
// Damage asal addon:
//   GC_DMG_FACTOR <- 0.5
// Kirin memanggil command chat asal dan hanya expose damage factor yang memang
// sudah wujud dalam VScript Guard Cat. Tiada weapon damage table yang diganti.
// -----------------------------------------------------------------------------


void Menu_GuardCatDrone(int client)
{
    if (!GuardCat_IsLoaded())
    {
        GuardCat_PrintIntegrationStatus(client);
        Menu_SurvivorSupport(client);
        return;
    }

    Menu menu = new Menu(Handler_GuardCatDrone);
    menu.SetTitle("== Guard Cat Drone ==");

    char damageLabel[64];
    Format(damageLabel, sizeof(damageLabel), "Damage [%.2fx]", g_fGuardCatDamageFactor);

    menu.AddItem("gc_toggle", "Toggle Drone");
    menu.AddItem("gc_weapon", "Weapon");
    menu.AddItem("gc_projectile", "Projectile");
    menu.AddItem("gc_damage", damageLabel);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GuardCatWeapon(int client)
{
    if (!GuardCat_IsLoaded())
    {
        GuardCat_PrintIntegrationStatus(client);
        Menu_SurvivorSupport(client);
        return;
    }

    Menu menu = new Menu(Handler_GuardCatWeapon);
    menu.SetTitle("== Drone Weapon ==");

    menu.AddItem("random", "Random");
    menu.AddItem("pistol", "Pistol");
    menu.AddItem("smg", "SMG");
    menu.AddItem("mp5", "MP5");
    menu.AddItem("silenced", "Silenced SMG");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GuardCatProjectile(int client)
{
    if (!GuardCat_IsLoaded())
    {
        GuardCat_PrintIntegrationStatus(client);
        Menu_SurvivorSupport(client);
        return;
    }

    Menu menu = new Menu(Handler_GuardCatProjectile);
    menu.SetTitle("== Drone Projectile ==");

    menu.AddItem("a", "Lightning Tracer");
    menu.AddItem("b", "Weapon Tracer");
    menu.AddItem("e", "Laser");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_GuardCatDamage(int client)
{
    if (!GuardCat_IsLoaded())
    {
        GuardCat_PrintIntegrationStatus(client);
        Menu_SurvivorSupport(client);
        return;
    }

    Menu menu = new Menu(Handler_GuardCatDamage);

    int pistolDamage = RoundToNearest(2000.0 * g_fGuardCatDamageFactor);
    int autoDamage = RoundToNearest(2500.0 * g_fGuardCatDamageFactor);

    menu.SetTitle(
        "== Drone Damage ==\nFactor: %.2fx | Pistol:%d | Auto:%d",
        g_fGuardCatDamageFactor,
        pistolDamage,
        autoDamage
    );

    menu.AddItem("dmg_010", "Very Low [0.10x]");
    menu.AddItem("dmg_025", "Low [0.25x]");
    menu.AddItem("dmg_050", "Original [0.50x]");
    menu.AddItem("dmg_075", "High [0.75x]");
    menu.AddItem("dmg_100", "Full [1.00x]");
    menu.AddItem("dmg_minus", "- 0.05x");
    menu.AddItem("dmg_plus", "+ 0.05x");
    menu.AddItem("dmg_reset", "Reset Original");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// CRAZY JOCKEYS! - VPK INTEGRATION BRIDGE
// Workshop 3594895614. Verified against the supplied crazy jockey.vpk.
//
// Kirin only provides a frontend:
//   * addon unavailable -> disabled;
//   * random spawn -> lets the original addon choose the variant;
//   * forced one-shot spawn -> temporarily asks the original SelectJockeyVariant
//     to return one requested variant, then it automatically returns to normal;
//   * no Crazy Jockey CVar is created or written here.
// The original VScript remains responsible for stats, glow, ride logic, abilities,
// difficulty multipliers, probability tables and cleanup.
// -----------------------------------------------------------------------------


// Temporarily forces the ORIGINAL Crazy Jockey probability table instead of
// replacing SelectJockeyVariant().  This keeps all spawn-time setup (including
// Tank Jockey bookkeeping, glow, health and ability state) inside the addon.


void Menu_CrazyJockeys(int client)
{
    if (!CrazyJockey_IsLoaded())
    {
        CrazyJockey_PrintIntegrationStatus(client);
        Menu_Spawn(client);
        return;
    }

    Menu menu = new Menu(Handler_CrazyJockeys);
    menu.SetTitle("== Crazy Jockeys [Integration] ==");

    menu.AddItem("cj_spawn", "Spawn Jockey");
    menu.AddItem("cj_random", "Random Jockey");
    menu.AddItem("cj_info", "Jockey Ability Info");
    menu.AddItem("cj_status", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_CrazyJockeySpawn(int client)
{
    if (!CrazyJockey_IsLoaded())
    {
        CrazyJockey_PrintIntegrationStatus(client);
        Menu_Spawn(client);
        return;
    }

    Menu menu = new Menu(Handler_CrazyJockeySpawn);
    menu.SetTitle("== Crazy Jockeys | Spawn Jockey ==");

    menu.AddItem("0", "Bunny Jockey");
    menu.AddItem("1", "Sonic Jockey");
    menu.AddItem("2", "Boomer Jockey");
    menu.AddItem("3", "Acid Jockey");
    menu.AddItem("4", "Sneaky Jockey");
    menu.AddItem("5", "Propane Jockey");
    menu.AddItem("6", "Ender-Jockey");
    menu.AddItem("7", "Rocket Jockey");
    menu.AddItem("8", "Killer Jockey");
    menu.AddItem("9", "Flicker Jockey");
    menu.AddItem("10", "Inverted Jockey");
    menu.AddItem("12", "Stealer Jockey");
    menu.AddItem("13", "Tank Jockey");
    menu.AddItem("11", "Default Jockey");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_CrazyJockeyInfo(int client)
{
    if (!CrazyJockey_IsLoaded())
    {
        CrazyJockey_PrintIntegrationStatus(client);
        Menu_Spawn(client);
        return;
    }

    Menu menu = new Menu(Handler_CrazyJockeyInfo);
    menu.SetTitle("== Crazy Jockeys | Jockey Ability ==");

    menu.AddItem("0", "Bunny Jockey");
    menu.AddItem("1", "Sonic Jockey");
    menu.AddItem("2", "Boomer Jockey");
    menu.AddItem("3", "Acid Jockey");
    menu.AddItem("4", "Sneaky Jockey");
    menu.AddItem("5", "Propane Jockey");
    menu.AddItem("6", "Ender-Jockey");
    menu.AddItem("7", "Rocket Jockey");
    menu.AddItem("8", "Killer Jockey");
    menu.AddItem("9", "Flicker Jockey");
    menu.AddItem("10", "Inverted Jockey");
    menu.AddItem("12", "Stealer Jockey");
    menu.AddItem("13", "Tank Jockey");
    menu.AddItem("11", "Default Jockey");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


// -----------------------------------------------------------------------------
// STRONG UNCOMMON - chch_uncommons.nut INTEGRATION
// -----------------------------------------------------------------------------
// Detection intentionally uses ONLY the unique internal script path:
// scripts/vscripts/chch_uncommons.nut
// The external VPK/addon filename is never checked.
// Gameplay remains entirely inside the original VScript.
// -----------------------------------------------------------------------------

void Menu_StrongUncommon(int client)
{
    if (!StrongUncommon_IsLoaded())
    {
        StrongUncommon_PrintStatus(client);
        Menu_Spawn(client);
        return;
    }

    StrongUncommon_EnsureConfig();
    // Reload original Settings table when the integration is opened.
    // Also applies the tiny compatibility alias for the supplied script's
    // CedaBurnDMGExpert/CedaBurnDMGHard naming mismatch.
    StrongUncommon_Reload(client, false);

    Menu menu = new Menu(Handler_StrongUncommon);
    menu.SetTitle("== Strong Uncommon [Integration] ==");

    menu.AddItem("health", "Health Settings");
    menu.AddItem("ceda", "CEDA Burn");
    menu.AddItem("clown", "Clown Swarm");
    menu.AddItem("mudman", "Mudman");
    menu.AddItem("worker", "Worker");
    menu.AddItem("general", "General");
    menu.AddItem("reload", "Reload Settings");
    menu.AddItem("reset", "Reset Original Defaults");
    menu.AddItem("status", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongUncommonHealth(int client)
{
    Menu menu = new Menu(Handler_StrongUncommonHealth);
    menu.SetTitle("== Strong Uncommon | Health ==");

    char label[96];

    Format(
        label,
        sizeof(label),
        "Increased HP: [%s]",
        StrongUncommon_GetIntSetting("IncreasedHP", 1) >= 1 ? "ON" : "OFF"
    );
    menu.AddItem("toggle_IncreasedHP", label);

    Format(label, sizeof(label), "CEDA HP: %d", StrongUncommon_GetIntSetting("CedaHP", 250));
    menu.AddItem("CedaHP", label);

    Format(label, sizeof(label), "Mudman HP: %d", StrongUncommon_GetIntSetting("MudManHP", 200));
    menu.AddItem("MudManHP", label);

    Format(label, sizeof(label), "Worker HP: %d", StrongUncommon_GetIntSetting("WorkerHP", 400));
    menu.AddItem("WorkerHP", label);

    Format(label, sizeof(label), "Riot HP: %d", StrongUncommon_GetIntSetting("RiotHP", 200));
    menu.AddItem("RiotHP", label);

    Format(label, sizeof(label), "Clown HP: %d", StrongUncommon_GetIntSetting("ClownHP", 300));
    menu.AddItem("ClownHP", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongUncommonCeda(int client)
{
    Menu menu = new Menu(Handler_StrongUncommonCeda);
    menu.SetTitle("== Strong Uncommon | CEDA Burn ==");

    char label[112];

    Format(
        label,
        sizeof(label),
        "Burn Enabled: [%s]",
        StrongUncommon_GetIntSetting("CedaBurnEnabled", 1) >= 1 ? "ON" : "OFF"
    );
    menu.AddItem("toggle_CedaBurnEnabled", label);

    Format(label, sizeof(label), "Burn Time: %d sec", StrongUncommon_GetIntSetting("CedaBurnTime", 10));
    menu.AddItem("CedaBurnTime", label);

    Format(label, sizeof(label), "Normal Damage: %d", StrongUncommon_GetIntSetting("CedaBurnDMGNormal", 2));
    menu.AddItem("CedaBurnDMGNormal", label);

    Format(label, sizeof(label), "Expert Damage: %d", StrongUncommon_GetIntSetting("CedaBurnDMGExpert", 5));
    menu.AddItem("CedaBurnDMGExpert", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongUncommonClown(int client)
{
    Menu menu = new Menu(Handler_StrongUncommonClown);
    menu.SetTitle("== Strong Uncommon | Clown ==");

    char label[112];

    Format(
        label,
        sizeof(label),
        "Swarm Enabled: [%s]",
        StrongUncommon_GetIntSetting("ClownSwarmEnabled", 1) >= 1 ? "ON" : "OFF"
    );
    menu.AddItem("toggle_ClownSwarmEnabled", label);

    Format(label, sizeof(label), "Swarm Range: %d", StrongUncommon_GetIntSetting("ClownSwarmRange", 1000));
    menu.AddItem("ClownSwarmRange", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongUncommonMudman(int client)
{
    Menu menu = new Menu(Handler_StrongUncommonMudman);
    menu.SetTitle("== Strong Uncommon | Mudman ==");

    char label[112];
    Format(
        label,
        sizeof(label),
        "Water Bonus Damage: [%s]",
        StrongUncommon_GetIntSetting("MudManWaterEnabled", 1) >= 1 ? "ON" : "OFF"
    );
    menu.AddItem("toggle_MudManWaterEnabled", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongUncommonWorker(int client)
{
    Menu menu = new Menu(Handler_StrongUncommonWorker);
    menu.SetTitle("== Strong Uncommon | Worker ==");

    char label[112];
    Format(
        label,
        sizeof(label),
        "No Shove: [%s]",
        StrongUncommon_GetIntSetting("WorkerNoShove", 1) >= 1 ? "ON" : "OFF"
    );
    menu.AddItem("toggle_WorkerNoShove", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongUncommonGeneral(int client)
{
    Menu menu = new Menu(Handler_StrongUncommonGeneral);
    menu.SetTitle("== Strong Uncommon | General ==");

    char label[112];
    Format(
        label,
        sizeof(label),
        "New Death Sounds: [%s]",
        StrongUncommon_GetIntSetting("NewDeathSounds", 1) >= 1 ? "ON" : "OFF"
    );
    menu.AddItem("toggle_NewDeathSounds", label);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_StrongUncommonValue(int client)
{
    char key[32];
    strcopy(key, sizeof(key), g_sStrongUncommonEditKey[client]);

    int current = StrongUncommon_GetIntSetting(
        key,
        StrongUncommon_GetDefaultValue(key)
    );

    Menu menu = new Menu(Handler_StrongUncommonValue);

    char title[128];
    Format(
        title,
        sizeof(title),
        "== Strong Uncommon | %s ==\nCurrent: %d",
        key,
        current
    );
    menu.SetTitle(title);

    menu.AddItem("-100", "-100");
    menu.AddItem("-25", "-25");
    menu.AddItem("-5", "-5");
    menu.AddItem("-1", "-1");
    menu.AddItem("+1", "+1");
    menu.AddItem("+5", "+5");
    menu.AddItem("+25", "+25");
    menu.AddItem("+100", "+100");
    menu.AddItem("default", "Reset This Setting");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// FINALE SOLDIERS - ORIGINAL CHAT COMMAND MENU
// -----------------------------------------------------------------------------
// Kirin only provides the menu UI. Finale Soldiers remains the owner of every
// chat command/gameplay action. Debug, Numpad, !cfmenu, !cfinfo and !cfwelcome
// are intentionally not exposed here.
// -----------------------------------------------------------------------------

void Menu_CFSettings(int client)
{
    Menu menu = new Menu(Handler_CFSettings);
    menu.SetTitle("== [CF] Finale Soldiers ==");

    menu.AddItem("cfspawnmenu", "Spawn Menu");
    menu.AddItem("cfmarkmenu", "Mark Menu");
    menu.AddItem("cfcontrolsmenu", "Soldier Controls");
    menu.AddItem("cfspawncontrolsmenu", "Spawn Controls");
    menu.AddItem("cfslotsmenu", "Player Slots / Reserve");
    menu.AddItem("cfdelete", "Delete");
    menu.AddItem("cfammo", "Ammo");
    menu.AddItem("cfmortal", "Mortal");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// FINALE SOLDIERS - CLASS / WEAPON SPAWN MENU
// -----------------------------------------------------------------------------
// Finale Soldiers exposes forcedWeapon through cf_soldier_spawner.SpawnFromOwner().
// Kirin calls that runtime API without modifying or repacking the Workshop VPK,
// so Steam Workshop updates remain intact. "Random" deliberately keeps using
// the addon's original chat commands.
// -----------------------------------------------------------------------------

void Menu_CFSpawn(int client)
{
    Menu menu = new Menu(Handler_CFSpawn);
    menu.SetTitle("== [CF] Spawn Menu ==");

    menu.AddItem("class_rifle", "Rifle Class");
    menu.AddItem("class_marksman", "Marksman Class");
    menu.AddItem("class_shotgun", "Shotgun Class");
    menu.AddItem("class_special", "Special Class");
    menu.AddItem("cfremove", "Remove NPC");
    menu.AddItem("cfautospawn", "Auto Spawn");
    menu.AddItem("cffinalespawn", "Finale Spawn");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_CFSpawnRifle(int client)
{
    Menu menu = new Menu(Handler_CFSpawnRifle);
    menu.SetTitle("== [CF] Rifle Class ==");
    menu.AddItem("random", "Random Weapon");
    menu.AddItem("weapon_rifle", "M16");
    menu.AddItem("weapon_rifle_ak47", "AK47");
    menu.AddItem("weapon_rifle_desert", "Desert Rifle");
    menu.AddItem("weapon_rifle_sg552", "SG552");
    menu.ExitBackButton = true;
    menu.Display(client, MENU_TIME_FOREVER);
}

void Menu_CFSpawnMarksman(int client)
{
    Menu menu = new Menu(Handler_CFSpawnMarksman);
    menu.SetTitle("== [CF] Marksman Class ==");
    menu.AddItem("random", "Random Weapon");
    menu.AddItem("weapon_hunting_rifle", "Hunting Rifle");
    menu.AddItem("weapon_sniper_military", "Military Sniper");
    menu.AddItem("weapon_sniper_scout", "Scout");
    menu.AddItem("weapon_sniper_awp", "AWP");
    menu.ExitBackButton = true;
    menu.Display(client, MENU_TIME_FOREVER);
}

void Menu_CFSpawnShotgun(int client)
{
    Menu menu = new Menu(Handler_CFSpawnShotgun);
    menu.SetTitle("== [CF] Shotgun Class ==");
    menu.AddItem("random", "Random Weapon");
    menu.AddItem("weapon_pumpshotgun", "Pump Shotgun");
    menu.AddItem("weapon_shotgun_chrome", "Chrome Shotgun");
    menu.AddItem("weapon_autoshotgun", "Auto Shotgun");
    menu.AddItem("weapon_shotgun_spas", "SPAS-12");
    menu.ExitBackButton = true;
    menu.Display(client, MENU_TIME_FOREVER);
}

void Menu_CFSpawnSpecial(int client)
{
    Menu menu = new Menu(Handler_CFSpawnSpecial);
    menu.SetTitle("== [CF] Special Class ==");
    menu.AddItem("random", "Random Weapon");
    menu.AddItem("weapon_rifle_m60", "M60");
    menu.AddItem("weapon_grenade_launcher", "Grenade Launcher");
    menu.ExitBackButton = true;
    menu.Display(client, MENU_TIME_FOREVER);
}

void Menu_CFMark(int client)
{
    Menu menu = new Menu(Handler_CFMark);
    menu.SetTitle("== [CF] Mark Menu ==");

    menu.AddItem("cfmark_rifle", "Mark Rifle");
    menu.AddItem("cfmark_sniper", "Mark Sniper");
    menu.AddItem("cfmark_mg", "Mark Machinegun");
    menu.AddItem("cfmark_sg", "Mark Shotgun");
    menu.AddItem("cfmarkfinale_rifle", "Mark Finale Rifle");
    menu.AddItem("cfmarkfinale_sniper", "Mark Finale Sniper");
    menu.AddItem("cfmarkfinale_mg", "Mark Finale Machinegun");
    menu.AddItem("cfmarkfinale_sg", "Mark Finale Shotgun");
    menu.AddItem("cfmarklist", "Mark List");
    menu.AddItem("cfshowmarks", "Show Marks: Toggle");
    menu.AddItem("cfshowmarks_on", "Show Marks: ON");
    menu.AddItem("cfshowmarks_off", "Show Marks: OFF");
    menu.AddItem("cfmarkremove", "Mark Remove");
    menu.AddItem("cfmarkclear", "Mark Clear");
    menu.AddItem("cfmarkvehicle", "Mark Vehicle Spawn");
    menu.AddItem("cfmarkvehicleclear", "Clear Vehicle Spawn Mark");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// FINALE SOLDIERS - SOLDIER CONTROLS
// -----------------------------------------------------------------------------

void Menu_CFSoldierControls(int client)
{
    Menu menu = new Menu(Handler_CFSoldierControls);
    menu.SetTitle("== [CF] Soldier Controls ==");

    menu.AddItem("cfnorevive", "No Revive");
    menu.AddItem("cfreclaim", "Reclaim Retired Soldiers");
    menu.AddItem("cffollowstop", "Stop All Followers");
    menu.AddItem("cforderall", "Order All Soldiers");
    menu.AddItem("cfhelpcall", "Call Reinforcements [help!]");
    menu.AddItem("cfhelp", "Command Help");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// FINALE SOLDIERS - SPAWN CONTROLS
// -----------------------------------------------------------------------------

void Menu_CFSpawnControls(int client)
{
    Menu menu = new Menu(Handler_CFSpawnControls);
    menu.SetTitle("== [CF] Spawn Controls ==");

    menu.AddItem("cfautospawn", "AutoSpawn: Toggle");
    menu.AddItem("cfautospawn_on", "AutoSpawn: ON");
    menu.AddItem("cfautospawn_off", "AutoSpawn: OFF");
    menu.AddItem("cffinalespawn", "FinaleSpawn: Toggle");
    menu.AddItem("cffinalespawn_on", "FinaleSpawn: ON");
    menu.AddItem("cffinalespawn_off", "FinaleSpawn: OFF");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// FINALE SOLDIERS - PLAYER SLOTS / RESERVE
// -----------------------------------------------------------------------------
// !cfslots changes Finale Soldiers' internal slot ceiling only; it does not
// change the engine/server's real maxplayers value.
// -----------------------------------------------------------------------------

void Menu_CFSlotsReserve(int client)
{
    Menu menu = new Menu(Handler_CFSlotsReserve);
    menu.SetTitle("== [CF] Player Slots / Reserve ==");

    menu.AddItem("status", "Show Slot Status");
    menu.AddItem("reserve_status", "Show Reserve Status");
    menu.AddItem("slots_auto", "Slot Ceiling: Auto");
    menu.AddItem("reserve_auto", "Reserve Slots: Auto");
    menu.AddItem("reserve_0", "Reserve Slots: 0 [Max Soldiers]");
    menu.AddItem("reserve_1", "Reserve Slots: 1");
    menu.AddItem("reserve_2", "Reserve Slots: 2");
    menu.AddItem("reserve_3", "Reserve Slots: 3");
    menu.AddItem("reserve_4", "Reserve Slots: 4");
    menu.AddItem("reserve_5", "Reserve Slots: 5");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MovementSettings(int client)
{
    Menu menu = new Menu(Handler_MovementSettings);
    menu.SetTitle("== Movement Settings ==");

    char buffer[96];

    // Toggle hidup/mati sentiasa di bahagian atas.
    Format(buffer, sizeof(buffer), "Auto Bhop: [%s]", g_bBhopEnabled[client] ? "HIDUP" : "MATI");
    menu.AddItem("bhop_toggle", buffer);

    Format(buffer, sizeof(buffer), "Double Jump: [%s]", g_bDJumpEnabled[client] ? "HIDUP" : "MATI");
    menu.AddItem("djump_toggle", buffer);

    Format(buffer, sizeof(buffer), "Wall Climb: [%s]", g_bClimbEnabled[client] ? "HIDUP" : "MATI");
    menu.AddItem("climb_toggle", buffer);

    char airJumpModeName[40];
    KirinAirJump_GetModeName(g_iAirJumpMode[client], airJumpModeName, sizeof(airJumpModeName));
    if (g_bAirJumpEnabled[client] && g_iAirJumpMode[client] > 0)
        Format(buffer, sizeof(buffer), "Air Jump: [%s]", airJumpModeName);
    else
        Format(buffer, sizeof(buffer), "Air Jump: [OFF]");
    menu.AddItem("open_airjump_menu", buffer);

    // Menu konfigurasi/bernilai diturunkan ke bawah toggle.
    Format(buffer, sizeof(buffer), "Speed: %.2fx", g_fMovementSpeedScale[client]);
    menu.AddItem("speed_menu", buffer);

    Format(buffer, sizeof(buffer), "Gravity: %.2fx", g_fMovementGravity[client]);
    menu.AddItem("gravity_menu", buffer);

    menu.AddItem("noclip_menu", "Noclip Settings");
    menu.AddItem("bhop_cfg", "Bhop Config");

    Format(buffer, sizeof(buffer), "Wall/Fence Phase: %.0f u", g_fWallPhaseDistance[client]);
    menu.AddItem("phase_menu", buffer);

    menu.AddItem("reset_move", "Reset Movement");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MovementSpeed(int client)
{
    Menu menu = new Menu(Handler_MovementSpeed);
    menu.SetTitle("== Movement Speed ==");

    char text[64];
    float values[7] = {0.50, 0.75, 1.00, 1.25, 1.50, 2.00, 3.00};
    char ids[7][8] = {"0.50", "0.75", "1.00", "1.25", "1.50", "2.00", "3.00"};

    for (int i = 0; i < 7; i++)
    {
        Format(text, sizeof(text), (FloatAbs(g_fMovementSpeedScale[client] - values[i]) < 0.001) ? "[X] %.2fx" : "%.2fx", values[i]);
        menu.AddItem(ids[i], text);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MovementGravity(int client)
{
    Menu menu = new Menu(Handler_MovementGravity);
    menu.SetTitle("== Player Gravity ==");

    char text[64];
    float values[7] = {1.50, 1.00, 0.75, 0.50, 0.25, 0.10, 0.00};
    char ids[7][8] = {"1.50", "1.00", "0.75", "0.50", "0.25", "0.10", "0.00"};

    for (int i = 0; i < 7; i++)
    {
        Format(text, sizeof(text), (FloatAbs(g_fMovementGravity[client] - values[i]) < 0.001) ? "[X] %.2fx" : "%.2fx", values[i]);
        menu.AddItem(ids[i], text);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BhopConfig(int client)
{
    Menu menu = new Menu(Handler_BhopConfig);
    menu.SetTitle("== cfg/sourcemod/KirinBhop.cfg ==");

    char text[96];
    Format(text, sizeof(text), "Bhop Boost: %.0f", g_hCvarBhopSpeed.FloatValue);
    menu.AddItem("bhop_speed", text);
    Format(text, sizeof(text), "Bhop Max: %.0f", g_hCvarBhopMaxSpeed.FloatValue);
    menu.AddItem("bhop_max", text);
    Format(text, sizeof(text), "Double Jump: %.0f", g_hCvarDJumpHeight.FloatValue);
    menu.AddItem("djump_height", text);
    Format(text, sizeof(text), "Climb Speed: %.0f", g_hCvarClimbSpeed.FloatValue);
    menu.AddItem("climb_speed", text);
    Format(text, sizeof(text), "Climb Distance: %.0f", g_hCvarClimbDistance.FloatValue);
    menu.AddItem("climb_distance", text);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_BhopConfigValues(int client, const char[] key)
{
    Menu menu = new Menu(Handler_BhopConfigValues);
    char title[96];
    Format(title, sizeof(title), "== %s ==", key);
    menu.SetTitle(title);

    if (StrEqual(key, "bhop_speed"))
    {
        menu.AddItem("20", "20"); menu.AddItem("45", "45 [Default]"); menu.AddItem("70", "70"); menu.AddItem("100", "100");
    }
    else if (StrEqual(key, "bhop_max"))
    {
        menu.AddItem("300", "300"); menu.AddItem("450", "450 [Default]"); menu.AddItem("600", "600"); menu.AddItem("800", "800"); menu.AddItem("1000", "1000");
    }
    else if (StrEqual(key, "djump_height"))
    {
        menu.AddItem("200", "200"); menu.AddItem("300", "300 [Default]"); menu.AddItem("400", "400"); menu.AddItem("500", "500");
    }
    else if (StrEqual(key, "climb_speed"))
    {
        menu.AddItem("150", "150"); menu.AddItem("250", "250 [Default]"); menu.AddItem("350", "350"); menu.AddItem("500", "500");
    }
    else
    {
        menu.AddItem("24", "24"); menu.AddItem("40", "40 [Default]"); menu.AddItem("56", "56"); menu.AddItem("72", "72");
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_NoclipSettings(int client)
{
    Menu menu = new Menu(Handler_NoclipSettings);
    menu.SetTitle("== Noclip Settings ==");

    char text[96];
    Format(text, sizeof(text), "Noclip: [%s]", (GetEntityMoveType(client) == MOVETYPE_NOCLIP) ? "HIDUP" : "MATI");
    menu.AddItem("toggle", text);

    ConVar speed = FindConVar("sv_noclipspeed");
    if (speed != null)
    {
        Format(text, sizeof(text), "Speed: %.2f", speed.FloatValue);
        menu.AddItem("speed", text);
    }
    else
        menu.AddItem("speed", "Speed: unavailable", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_NoclipSpeed(int client)
{
    Menu menu = new Menu(Handler_NoclipSpeed);
    menu.SetTitle("== sv_noclipspeed ==");
    menu.AddItem("2.5", "Slow - 2.5");
    menu.AddItem("5.0", "Normal - 5.0");
    menu.AddItem("10.0", "Fast - 10.0");
    menu.AddItem("20.0", "Very Fast - 20.0");
    menu.AddItem("40.0", "Extreme - 40.0");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_WallPhase(int client)
{
    Menu menu = new Menu(Handler_WallPhase);
    menu.SetTitle("== Wall / Fence Phase ==");
    menu.AddItem("phase", "Phase Wall / Fence");
    menu.AddItem("96", (FloatAbs(g_fWallPhaseDistance[client] - 96.0) < 0.1) ? "[X] Short - 96" : "Short - 96");
    menu.AddItem("192", (FloatAbs(g_fWallPhaseDistance[client] - 192.0) < 0.1) ? "[X] Normal - 192" : "Normal - 192");
    menu.AddItem("320", (FloatAbs(g_fWallPhaseDistance[client] - 320.0) < 0.1) ? "[X] Long - 320" : "Long - 320");
    menu.AddItem("512", (FloatAbs(g_fWallPhaseDistance[client] - 512.0) < 0.1) ? "[X] Skip - 512" : "Skip - 512");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_AirJumpList(int client)
{
    Menu menu = new Menu(Handler_AirJumpList);

    char modeName[40];
    KirinAirJump_GetModeName(g_iAirJumpMode[client], modeName, sizeof(modeName));

    char title[128];
    Format(
        title,
        sizeof(title),
        "== Air Jump ==\nStatus: %s | Mode: %s",
        (g_bAirJumpEnabled[client] && g_iAirJumpMode[client] > 0) ? "ON" : "OFF",
        (g_iAirJumpMode[client] > 0) ? modeName : "None"
    );
    menu.SetTitle(title);

    char buffer[96];

    Format(
        buffer,
        sizeof(buffer),
        "Air Jump: [%s]",
        (g_bAirJumpEnabled[client] && g_iAirJumpMode[client] > 0) ? "ON" : "OFF"
    );
    menu.AddItem("toggle", buffer);

    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 1) ? "[X] 4 Air Jumps" : "4 Air Jumps");
    menu.AddItem("1", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 2) ? "[X] Infinite Jump" : "Infinite Jump");
    menu.AddItem("2", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 3) ? "[X] Low Gravity" : "Low Gravity");
    menu.AddItem("3", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 4) ? "[X] Vertical Boost" : "Vertical Boost");
    menu.AddItem("4", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 5) ? "[X] Forward Dash" : "Forward Dash");
    menu.AddItem("5", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 6) ? "[X] Ground Stomp" : "Ground Stomp");
    menu.AddItem("6", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 7) ? "[X] Float" : "Float");
    menu.AddItem("7", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 8) ? "[X] Reverse Vertical" : "Reverse Vertical");
    menu.AddItem("8", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 9) ? "[X] Blink Forward" : "Blink Forward");
    menu.AddItem("9", buffer);
    Format(buffer, sizeof(buffer), (g_iAirJumpMode[client] == 10) ? "[X] Super Wave" : "Super Wave");
    menu.AddItem("10", buffer);

    menu.AddItem("reset", "Reset Air Jump");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 11. PROPS
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// PROP SUBMENU DELETE CONTROLS
// Same delete logic as the main Props menu, exposed inside every Prop submenu.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// 11P. PROP PHYSICS (MOVABLE)
// Curated from models with physics collision (.phy). Heavy map structures,
// vehicles, doors and weapon-related models are intentionally excluded.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// 11A. PROP LIBRARY CATEGORIES
// Model paths are stored directly in menu item info. This keeps the library
// easy to extend without adding a long if/else chain for every single prop.
// -----------------------------------------------------------------------------

// Return helper for Prop Library submenus.
// Fixed Prop Library still returns here; movable physics props use Menu_Props_Physics().


// -----------------------------------------------------------------------------
// v73.68.30.14 - CS / Trailer / F18 / Building stock prop libraries.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// 11A. DEAD BODIES
// Official L4D2 dead-body scene props. Reuse SpawnPropByModel so these objects
// stay inside the same tracked/delete/remove-all flow as the rest of Prop Menu.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// v73.68.30.8 - Additional stock L4D2 prop library categories.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// v73.68.30.10 - More stock L4D2 props for prop_dynamic_override library.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// v73.68.30.11 - Expanded stock DeadBodies from pak01_dir.vpk.
// CEDA and Riot scene sets are kept inside the Dead Bodies library so all
// models under models/deadbodies/ are reachable from the same menu family.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// 12. ENTITY MANAGER
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
// 13. MAP CONTROL
// -----------------------------------------------------------------------------

void Menu_MapControl(int client)
{
    Menu menu = new Menu(Handler_MapControl);

    menu.SetTitle(
        "== Map Control ==\nChoose category"
    );

    // v73.68.1: main page is category-only; obsolete unreachable Map Control helpers removed. Each category owns its own
    // Scan/Pin action and the controls for the pinned entity.
    menu.AddItem("mc_checkpoint", "Checkpoint");
    menu.AddItem("mc_door", "Doors");
    menu.AddItem("mc_elevator", "Elevator");
    menu.AddItem("mc_button", "Button");
    menu.AddItem("mc_relay", "Relay");
    menu.AddItem("mc_finale", "Finale");
    menu.AddItem("mc_car_alarm", "Car Alarm");
    menu.AddItem("mc_security_alarm", "Security Alarm");
    menu.AddItem("mc_trigger", "Trigger");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlBrowser(int client)
{
    Menu menu = new Menu(Handler_MapControlBrowser);

    int allCount = MapControl_CountBrowseableType(MapCtrl_None);

    menu.SetTitle(
        "== Map Browser ==\nNo Aim | Found:%d",
        allCount
    );

    menu.AddItem("browse_all", "All");
    menu.AddItem("browse_checkpoint", "Checkpoint");
    menu.AddItem("browse_door", "Doors");
    menu.AddItem("browse_mover", "Elevator");
    menu.AddItem("browse_button", "Button");
    menu.AddItem("browse_relay", "Relay");
    menu.AddItem("browse_finale", "Finale");
    menu.AddItem("browse_trigger", "Triggers");
    menu.AddItem("browse_caralarm", "Car Alarm");
    menu.AddItem("browse_security", "Security Alarm");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlBrowserEntities(int client, MapControlType filter)
{
    Menu menu = new Menu(Handler_MapControlBrowserEntities);

    char filterName[40];

    if (filter == MapCtrl_None)
        strcopy(filterName, sizeof(filterName), "All");
    else
        MapControl_GetTypeName(filter, filterName, sizeof(filterName));

    menu.SetTitle(
        "== Entity Browser ==\nFilter:%s | Select=Pin",
        filterName
    );

    int count = 0;
    int maxEntries = 128;
    int maxEntities = GetMaxEntities();

    for (int entity = MaxClients + 1; entity < maxEntities; entity++)
    {
        if (!IsValidEntity(entity))
            continue;

        if (!MapControl_IsInteractable(entity))
            continue;

        MapControlType type = MapControl_GetType(entity);

        if (filter != MapCtrl_None && type != filter)
            continue;

        char info[24];
        char classname[64];
        char targetname[64];
        char typeName[32];
        char label[220];

        IntToString(EntIndexToEntRef(entity), info, sizeof(info));
        GetEntityClassname(entity, classname, sizeof(classname));
        MapControl_GetTargetName(entity, targetname, sizeof(targetname));
        MapControl_GetTypeName(type, typeName, sizeof(typeName));

        Format(
            label,
            sizeof(label),
            "#%d [%s] %s | %s",
            entity,
            typeName,
            classname,
            targetname
        );

        menu.AddItem(info, label);
        count++;

        if (count >= maxEntries)
            break;
    }

    if (count == 0)
        menu.AddItem("none", "(None Found)", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlContext(int client)
{
    Menu menu = new Menu(Handler_MapControlContext);

    int entity = MapControl_GetTarget(client);

    if (entity == -1)
    {
        menu.SetTitle("== Map Control ==\nTarget: LOST");
        menu.AddItem("none", "(No Target)", ITEMDRAW_DISABLED);

        menu.ExitBackButton = true;
        DisplayMenuRemembered(client, menu);
        return;
    }

    char classname[64];
    char typeName[32];

    GetEntityClassname(entity, classname, sizeof(classname));
    MapControl_GetTypeName(
        MapControl_GetType(entity),
        typeName,
        sizeof(typeName)
    );

    menu.SetTitle(
        "== %s Control ==\n#%d %s",
        typeName,
        entity,
        classname
    );

    MapControlType type = MapControl_GetType(entity);

    if (type == MapCtrl_Finale)
    {
        menu.AddItem("finale_normal_use", "Normal USE");
        menu.AddItem("finale_force_start", "Force Start");
        menu.AddItem("input_trigger", "Trigger");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
        menu.AddItem("finale_event_info", "Info");
    }
    else if (type == MapCtrl_Checkpoint)
    {
        menu.AddItem("checkpoint_use", "USE");
        menu.AddItem("checkpoint_unlock_open", "Unlock + Open");
        menu.AddItem("checkpoint_close_lock", "Close + Lock");
        menu.AddItem("input_open", "Open");
        menu.AddItem("input_close", "Close");
        menu.AddItem("input_lock", "Lock");
        menu.AddItem("input_unlock", "Unlock");
    }
    else if (type == MapCtrl_Door)
    {
        menu.AddItem("input_open", "Open");
        menu.AddItem("input_close", "Close");
        menu.AddItem("input_toggle", "Toggle");
        menu.AddItem("input_lock", "Lock");
        menu.AddItem("input_unlock", "Unlock");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }
    else if (type == MapCtrl_Button)
    {
        menu.AddItem("input_press", "Press");
        menu.AddItem("button_related_info", "Find Relay");
        menu.AddItem("button_related_pin", "Pin Relay");
        menu.AddItem("button_related_trigger", "Trigger Relay");
        menu.AddItem("input_lock", "Lock");
        menu.AddItem("input_unlock", "Unlock");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }
    else if (type == MapCtrl_Mover)
    {
        if (StrEqual(classname, "func_elevator", false))
        {
            menu.AddItem("elevator_top", "Top");
            menu.AddItem("elevator_bottom", "Bottom");
            menu.AddItem("input_stop", "Stop");
        }
        else if (
            StrContains(classname, "tracktrain", false) != -1 ||
            StrEqual(classname, "func_train", false)
        )
        {
            menu.AddItem("input_startforward", "Forward");
            menu.AddItem("input_startbackward", "Backward");
            menu.AddItem("input_stop", "Stop");
        }
        else
        {
            menu.AddItem("input_open", "Open/Go");
            menu.AddItem("input_close", "Close/Back");
            menu.AddItem("input_toggle", "Toggle");
            menu.AddItem("input_start", "Start");
            menu.AddItem("input_stop", "Stop");
        }

        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }
    else if (type == MapCtrl_Relay)
    {
        menu.AddItem("input_trigger", "Trigger");
        menu.AddItem("relay_smart_info", "Info");
        menu.AddItem("input_cancelpending", "Cancel");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }
    else if (type == MapCtrl_Trigger)
    {
        menu.AddItem("input_toggle", "Toggle");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }
    else if (type == MapCtrl_CarAlarm)
    {
        menu.AddItem("caralarm_use", "USE");
        menu.AddItem("caralarm_trigger", "Trigger");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }
    else if (type == MapCtrl_SecurityAlarm)
    {
        menu.AddItem("securityalarm_trigger", "Trigger");
        menu.AddItem("securityalarm_reset", "Reset");
        menu.AddItem("input_use", "USE");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }
    else
    {
        menu.AddItem("input_use", "USE");
        menu.AddItem("input_toggle", "Toggle");
        menu.AddItem("input_enable", "Enable");
        menu.AddItem("input_disable", "Disable");
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}


void Menu_MapControlCheckpoint(int client)
{
    Menu menu = new Menu(Handler_MapControlCheckpoint);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_Checkpoint
    );

    menu.SetTitle(
        "== Checkpoint ==\nTarget:%s",
        selected ? "PINNED" : "NONE"
    );

    menu.AddItem("cp_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("cp_use", "USE");
        menu.AddItem("cp_open", "Open");
        menu.AddItem("cp_close", "Close");
        menu.AddItem("cp_lock", "Lock");
        menu.AddItem("cp_unlock", "Unlock");
        menu.AddItem("cp_info", "Info");
        menu.AddItem("cp_release", "Release");
    }
    else
    {
        menu.AddItem("cp_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlDoor(int client)
{
    Menu menu = new Menu(Handler_MapControlDoor);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_Door
    );

    menu.SetTitle(
        "== Door Control ==\nTarget: %s",
        selected ? "PINNED" : "NONE"
    );

    menu.AddItem("door_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("door_open", "Open");
        menu.AddItem("door_close", "Close");
        menu.AddItem("door_toggle", "Toggle");
        menu.AddItem("door_lock", "Lock");
        menu.AddItem("door_unlock", "Unlock");
        menu.AddItem("door_info", "Info");
        menu.AddItem("door_release", "Release");
    }
    else
    {
        menu.AddItem("door_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlElevator(int client)
{
    Menu menu = new Menu(Handler_MapControlElevator);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_Mover
    );

    char classname[64];
    strcopy(classname, sizeof(classname), "NONE");
    if (selected)
        GetEntityClassname(entity, classname, sizeof(classname));

    menu.SetTitle("== Elevator ==\nTarget:%s", selected ? classname : "NONE");
    menu.AddItem("elev_scan", "Scan Aimed");

    if (selected)
    {
        if (StrEqual(classname, "func_elevator", false))
        {
            menu.AddItem("elev_top", "Top");
            menu.AddItem("elev_bottom", "Bottom");
        }
        menu.AddItem("elev_start", "Start");
        menu.AddItem("elev_stop", "Stop");
        menu.AddItem("elev_open", "Open/Go");
        menu.AddItem("elev_close", "Close/Back");
        menu.AddItem("elev_info", "Info");
        menu.AddItem("elev_release", "Release");
    }
    else
    {
        menu.AddItem("elev_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlFinale(int client)
{
    Menu menu = new Menu(Handler_MapControlFinale);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_Finale
    );

    menu.SetTitle("== Finale ==\nTarget:%s", selected ? "PINNED" : "NONE");
    menu.AddItem("fe_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("fe_use_selected", "Normal USE");
        menu.AddItem("fe_force_selected", "Force Start");
        menu.AddItem("fe_trigger_selected", "Trigger");
        menu.AddItem("fe_info", "Info");
        menu.AddItem("fe_release", "Release");
    }
    else
    {
        menu.AddItem("fe_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlFinaleBrowser(int client)
{
    Menu menu = new Menu(Handler_MapControlFinaleBrowser);
    menu.SetTitle("== Finale Browser ==");

    int entity = -1;
    int count = 0;

    while ((entity = FindEntityByClassname(entity, "trigger_finale")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        char info[24];
        char label[160];
        char targetname[64];

        IntToString(EntIndexToEntRef(entity), info, sizeof(info));
        MapControl_GetTargetName(entity, targetname, sizeof(targetname));

        Format(
            label,
            sizeof(label),
            "#%d | %s",
            entity,
            targetname
        );

        menu.AddItem(info, label);
        count++;
    }

    if (count == 0)
        menu.AddItem("none", "(No Finale)", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlEventBrowser(int client)
{
    Menu menu = new Menu(Handler_MapControlEventBrowser);
    menu.SetTitle("== Event Browser ==");

    int entity = -1;
    int count = 0;
    int maxEntries = 96;

    while ((entity = FindEntityByClassname(entity, "*")) != -1)
    {
        if (!IsValidEntity(entity))
            continue;

        if (!MapControl_IsEventBrowserEntity(entity))
            continue;

        char info[24];
        char classname[64];
        char targetname[64];
        char label[180];

        IntToString(EntIndexToEntRef(entity), info, sizeof(info));
        GetEntityClassname(entity, classname, sizeof(classname));
        MapControl_GetTargetName(entity, targetname, sizeof(targetname));

        Format(
            label,
            sizeof(label),
            "#%d %s | %s",
            entity,
            classname,
            targetname
        );

        menu.AddItem(info, label);
        count++;

        if (count >= maxEntries)
            break;
    }

    if (count == 0)
        menu.AddItem("none", "(None Found)", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlButton(int client)
{
    Menu menu = new Menu(Handler_MapControlButton);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_Button
    );

    menu.SetTitle("== Button ==\nTarget:%s", selected ? "PINNED" : "NONE");
    menu.AddItem("btn_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("btn_press", "Press");
        menu.AddItem("btn_related_trigger", "Trigger Relay");
        menu.AddItem("btn_info", "Info");
        menu.AddItem("btn_release", "Release");
    }
    else
    {
        menu.AddItem("btn_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlRelay(int client)
{
    Menu menu = new Menu(Handler_MapControlRelay);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_Relay
    );

    menu.SetTitle("== Relay ==\nTarget:%s", selected ? "PINNED" : "NONE");
    menu.AddItem("relay_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("relay_trigger", "Trigger");
        menu.AddItem("relay_cancel", "Cancel");
        menu.AddItem("relay_info", "Info");
        menu.AddItem("relay_release", "Release");
    }
    else
    {
        menu.AddItem("relay_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlCarAlarm(int client)
{
    Menu menu = new Menu(Handler_MapControlCarAlarm);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_CarAlarm
    );

    menu.SetTitle("== Car Alarm ==\nTarget:%s", selected ? "PINNED" : "NONE");
    menu.AddItem("car_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("car_use", "USE");
        menu.AddItem("car_trigger", "Trigger");
        menu.AddItem("car_info", "Info");
        menu.AddItem("car_release", "Release");
    }
    else
    {
        menu.AddItem("car_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlSecurityAlarm(int client)
{
    Menu menu = new Menu(Handler_MapControlSecurityAlarm);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_SecurityAlarm
    );

    menu.SetTitle("== Security Alarm ==\nTarget:%s", selected ? "PINNED" : "NONE");
    menu.AddItem("sec_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("sec_trigger", "Trigger");
        menu.AddItem("sec_reset", "Reset");
        menu.AddItem("sec_use", "USE");
        menu.AddItem("sec_info", "Info");
        menu.AddItem("sec_release", "Release");
    }
    else
    {
        menu.AddItem("sec_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_MapControlTrigger(int client)
{
    Menu menu = new Menu(Handler_MapControlTrigger);

    int entity = MapControl_GetTarget(client);
    bool selected = (
        entity != -1 &&
        MapControl_GetType(entity) == MapCtrl_Trigger
    );

    menu.SetTitle("== Trigger ==\nTarget:%s", selected ? "PINNED" : "NONE");
    menu.AddItem("trigger_scan", "Scan Aimed");

    if (selected)
    {
        menu.AddItem("trigger_toggle", "Toggle");
        menu.AddItem("trigger_enable", "Enable");
        menu.AddItem("trigger_disable", "Disable");
        menu.AddItem("trigger_info", "Info");
        menu.AddItem("trigger_release", "Release");
    }
    else
    {
        menu.AddItem("trigger_none", "(Scan First)", ITEMDRAW_DISABLED);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// -----------------------------------------------------------------------------
// 02A. ADMIN MENU EXPANSION LOGIC (v202.1.5)
// -----------------------------------------------------------------------------

void Admin_StartMapVote(int client, const char[] mapCode, const char[] mapName)
{
    if (IsVoteInProgress())
    {
        CPrintToChat(client, "{olive}[Admin Vote]{default} Masih ada SourceMod vote yang aktif.");
        Menu_AdminVoteMapList(client);
        return;
    }

    if (!IsMapValid(mapCode))
    {
        CPrintToChat(client, "{olive}[Admin Vote]{default} Map tidak valid: {red}%s{default}.", mapCode);
        Menu_AdminVoteMapList(client);
        return;
    }

    strcopy(g_sAdminVoteMap, sizeof(g_sAdminVoteMap), mapCode);
    strcopy(g_sAdminVoteMapName, sizeof(g_sAdminVoteMapName), mapName);

    Menu vote = new Menu(Handler_AdminMapVoteResult);

    char title[160];
    Format(title, sizeof(title), "Change map to %s?", mapName);
    vote.SetTitle(title);
    vote.AddItem("yes", "Yes");
    vote.AddItem("no", "No");
    vote.ExitButton = false;

    if (!vote.DisplayVoteToAll(20))
    {
        CPrintToChat(client, "{olive}[Admin Vote]{default} Gagal memulakan vote.");
        delete vote;
        Menu_AdminVoteMapList(client);
        return;
    }

    CPrintToChatAll(
        "{olive}[Admin Vote]{default} %N memulakan vote map: {lightgreen}%s{default}.",
        client,
        mapName
    );
}

void Admin_AddIntegrationStatus(Menu menu, const char[] name, bool ready)
{
    char label[128];
    Format(label, sizeof(label), "%s: [%s]", name, ready ? "READY" : "MISSING");
    menu.AddItem("status", label, ITEMDRAW_DISABLED);
}

void ShowSafezoneInfo(int client)
{
    if (!g_bSafeZoneActive)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Safezone belum dicipta.");
        return;
    }

    char preset[48], mode[192], duration[32];
    SafezoneGetPresetName(g_iSafezonePreset, preset, sizeof(preset));
    SafezoneGetCoreList(mode, sizeof(mode));

    if (g_fSafezoneExpiresAt > 0.0)
    {
        float remaining = g_fSafezoneExpiresAt - GetGameTime();
        if (remaining < 0.0)
            remaining = 0.0;
        Format(duration, sizeof(duration), "%.0fs", remaining);
    }
    else
        strcopy(duration, sizeof(duration), "Unlimited");

    CPrintToChat(client, "{green}[SafeZone]{default} %s | Cores(%d): {blue}%s{default} | Extra: %d", preset, SafezoneCoreCount(), mode, SafezoneCountEffects());
    CPrintToChat(client, "{green}[SafeZone]{default} Radius %.0f | Height %.0f | Duration %s", g_fSafezoneRadius, g_fSafezoneHeight, duration);
    CPrintToChat(client, "{green}[SafeZone]{default} Integrity %.0f/%.0f | Auto Regen: %s | State: %s", g_fSafezoneIntegrity, g_fSafezoneIntegrityMax, g_bSafezoneAutoRegen ? "ON" : "OFF", g_bSafezoneCollapsed ? "COLLAPSED" : "ACTIVE");
    if (g_iSafezonePreset == 2)
    {
        CPrintToChat(
            client,
            "{green}[Moria]{default} Invisible one-way boundary | Infected stay outside | Rock/Acid Shield | Rescue Beacon."
        );
    }

    float now = GetGameTime();
    switch (g_iSafezonePreset)
    {
        case 7:
        {
            CPrintToChat(client, "{green}[Guardian]{default} Totem HP: %d/%d", SafezoneGetGuardianHealth(), SAFEZONE_GUARDIAN_HEALTH);
        }
        case 8:
        {
            CPrintToChat(client, "{green}[Shrinking]{default} Radius semasa: %.0f / %.0f | Minimum: %.0f", g_fSafezoneRadius, g_fSafezonePresetBaseRadius, SAFEZONE_SHRINK_MIN_RADIUS);
        }
        case 9:
        {
            float phaseLeft = g_fSafezoneNextPulseSwitch - now;
            if (phaseLeft < 0.0)
                phaseLeft = 0.0;
            CPrintToChat(client, "{green}[Pulse]{default} Protection: %s | Tukar fasa dalam %.1fs", g_bSafezonePulseProtection ? "{lightgreen}ON" : "{olive}OFF", phaseLeft);
        }
        case 10:
        {
            CPrintToChat(client, "{green}[Twin]{default} Point aktif: %s | A: %s | B: %s", g_iSafezoneTwinActive == 0 ? "A" : "B", g_bSafezoneTwinSet[0] ? "SET" : "EMPTY", g_bSafezoneTwinSet[1] ? "SET" : "EMPTY");
        }
        case 12:
        {
            float boostLeft = g_fSafezoneKillChargeBoostUntil - now;
            if (boostLeft > 0.0)
                CPrintToChat(client, "{green}[Kill-Charge]{default} Charge: %.0f%% | Powered defense: %.1fs", g_fSafezoneKillCharge, boostLeft);
            else
                CPrintToChat(client, "{green}[Kill-Charge]{default} Charge: %.0f%% | Powered defense: READY AT 100%%", g_fSafezoneKillCharge);
        }
        case 15:
        {
            int relayTarget = GetClientOfUserId(g_iSafezoneRelayTargetUserId);
            if (relayTarget > 0 && IsClientInGame(relayTarget))
                CPrintToChat(client, "{green}[Relay]{default} Sedang melindungi: %N | Home: %s", relayTarget, g_bSafezoneRelayHomeSet ? "SET" : "EMPTY");
            else
                CPrintToChat(client, "{green}[Relay]{default} Menunggu survivor jatuh | Home: %s", g_bSafezoneRelayHomeSet ? "SET" : "EMPTY");
        }
        case 16:
        {
            float phaseLeft = g_fSafezoneNextOverloadSwitch - now;
            if (phaseLeft < 0.0)
                phaseLeft = 0.0;
            CPrintToChat(client, "{green}[Overload]{default} Fasa: %s | Tukar dalam %.1fs", g_bSafezoneOverloadProtection ? "OVERLOAD" : "COOLDOWN", phaseLeft);
        }
    }
}

public int DummyHandler(Menu menu, MenuAction action, int param1, int param2)
{
    return 0;
}

// ============================================================================

// BLOCK 4 - HELPER / UTILITIES / INTEGRATION / LEGACY APPENDIX
// ============================================================================
// Helper blocks below are moved verbatim from their old positions so runtime
// logic above remains easier to follow.


// >>> HELPER GROUP: Menu Page Memory

// ============================================================================
// MENU PAGE MEMORY
// ============================================================================
// Setiap menu menyimpan posisi halaman terakhir berdasarkan title menu.
// Jadi bila masuk submenu dan tekan Back, parent menu dibuka semula pada
// halaman yang sama. Sistem ini dipakai oleh semua menu dalam plugin.
void GetMenuPageMemoryKey(Menu menu, char[] key, int maxlen)
{
    menu.GetTitle(key, maxlen);

    // Jangan gunakan seluruh title sebagai key kerana banyak menu mempunyai
    // status dinamik pada baris kedua (contoh Track/Col/Undo, PINNED/NONE).
    // Baris pertama ialah identiti menu yang stabil.
    int newline = FindCharInString(key, '\n');
    if (newline != -1)
        key[newline] = '\0';
}

void RememberMenuPage(int client, Menu menu, int item)
{
    if (client <= 0 || client > MaxClients || g_mMenuPages[client] == null || item < 0)
        return;

    char key[128];
    GetMenuPageMemoryKey(menu, key, sizeof(key));

    // SourceMod sendiri beritahu item pertama pada page yang sedang dibuka.
    // Ini lebih tepat daripada mengira berdasarkan jumlah item per page.
    int pageStart = GetMenuSelectionPosition();
    g_mMenuPages[client].SetValue(key, pageStart, true);
}

void DisplayMenuRemembered(int client, Menu menu)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client) || g_mMenuPages[client] == null)
    {
        menu.Display(client, MENU_TIME_FOREVER);
        return;
    }

    char key[128];
    GetMenuPageMemoryKey(menu, key, sizeof(key));

    int pageStart = 0;
    if (g_mMenuPages[client].GetValue(key, pageStart))
    {
        int itemCount = menu.ItemCount;
        if (itemCount <= 0)
        {
            menu.Display(client, MENU_TIME_FOREVER);
            return;
        }

        // Kalau jumlah item menu berubah dan page lama sudah tidak wujud,
        // jatuhkan ke item terakhir yang masih valid.
        if (pageStart >= itemCount)
            pageStart = 0;

        // DisplayAt(client, first_item, time)
        menu.DisplayAt(client, pageStart, MENU_TIME_FOREVER);
        return;
    }

    menu.Display(client, MENU_TIME_FOREVER);
}

void ResetMenuPages(int client)
{
    if (client <= 0 || client > MaxClients)
        return;

    if (g_mMenuPages[client] != null)
        delete g_mMenuPages[client];

    g_mMenuPages[client] = new StringMap();
}


int Everice_AddCustomFileToMenuFiltered(
    Menu menu,
    int fileIndex,
    EvericeCustomMenuCategory category
)
{
    char path[PLATFORM_MAX_PATH];
    Everice_GetCustomConfigPath(fileIndex, path, sizeof(path));

    File file = OpenFile(path, "r");
    if (file == null)
        return 0;

    char line[512];
    char section[64];
    char tankName[96];
    char tankClass[32];
    char powers[256];

    section[0] = '\0';
    tankName[0] = '\0';
    tankClass[0] = '\0';
    powers[0] = '\0';

    int count = 0;

    while (ReadFileLine(file, line, sizeof(line)))
    {
        ReplaceString(line, sizeof(line), "\r", "");
        ReplaceString(line, sizeof(line), "\n", "");
        TrimString(line);

        if (line[0] == '\0' || line[0] == '#')
            continue;

        int sectionPos = StrContains(line, " = {", false);
        if (sectionPos != -1)
        {
            strcopy(section, sizeof(section), line);
            section[sectionPos] = '\0';
            TrimString(section);

            tankName[0] = '\0';
            tankClass[0] = '\0';
            powers[0] = '\0';
            continue;
        }

        if (section[0] != '\0' && StrEqual(line, "}", false))
        {
            bool classCommon = StrEqual(tankClass, "common", false);
            bool classVariant = StrEqual(tankClass, "variant", false);
            bool classOverlord = StrEqual(tankClass, "overlord", false);
            bool knownClass = classCommon || classVariant || classOverlord;

            // Multi-power builds are separated from the single-power lineage.
            // Kirin's own mixes (85-99) get their own compact submenu so the
            // Legacy/Guide list does not become several pages long.
            bool special = StrContains(powers, ",", false) != -1 || !knownClass;
            bool kirinSpecial =
                StrContains(section, "Kirin89_", false) == 0 ||
                StrContains(section, "Kirin99_", false) == 0;
            bool match = false;

            if (category == EvericeCustomCat_KirinSpecial)
                match = special && kirinSpecial;
            else if (category == EvericeCustomCat_LegacyMix)
                match = special && !kirinSpecial;
            else if (!special && category == EvericeCustomCat_Common)
                match = classCommon;
            else if (!special && category == EvericeCustomCat_Variant)
                match = classVariant;
            else if (!special && category == EvericeCustomCat_Overlord)
                match = classOverlord;

            if (match && Everice_IsSafeCustomTankId(section))
            {
                char prettyName[96];
                if (tankName[0] != '\0')
                    strcopy(prettyName, sizeof(prettyName), tankName);
                else
                    strcopy(prettyName, sizeof(prettyName), section);

                ReplaceString(prettyName, sizeof(prettyName), "_", " ");

                char info[96];
                Format(info, sizeof(info), "%d|%s", fileIndex, section);
                menu.AddItem(info, prettyName);
                count++;
            }

            section[0] = '\0';
            continue;
        }

        if (section[0] != '\0')
        {
            char key[128];
            char value[256];
            if (!Everice_ParseSettingLine(line, key, sizeof(key), value, sizeof(value)))
                continue;

            if (StrEqual(key, "Tank_Name", false))
                strcopy(tankName, sizeof(tankName), value);
            else if (StrEqual(key, "Tank_Class", false))
                strcopy(tankClass, sizeof(tankClass), value);
            else if (StrEqual(key, "Powers", false))
                strcopy(powers, sizeof(powers), value);
        }
    }

    delete file;
    return count;
}

// >>> HELPER GROUP: CnC Config Helpers
// CnC CONFIG HELPERS
// -----------------------------------------------------------------------------

void EvericeCnC_AddNumericItem(Menu menu, const char[] key, const char[] labelName)
{
    char current[48];
    EvericeCnC_GetValueText(key, current, sizeof(current));

    char label[128];
    Format(label, sizeof(label), "%s: %s", labelName, current);

    menu.AddItem(key, label);
}

void Menu_SpeakPlayer(int client)
{
    Menu menu = new Menu(Handler_SpeakPlayer);
    menu.SetTitle("== Speak Player ==");

    menu.AddItem("pair_0", "Nick / Bill");
    menu.AddItem("pair_1", "Rochelle / Zoey");
    menu.AddItem("pair_2", "Coach / Louis");
    menu.AddItem("pair_3", "Ellis / Francis");
    menu.AddItem("speak_all", "All");
    menu.AddItem("speak_bots", "Bots");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpeakPair(int client, int pair)
{
    if (pair < 0 || pair > 3)
    {
        Menu_SpeakPlayer(client);
        return;
    }

    int first = pair * 2;
    int second = first + 1;

    Menu menu = new Menu(Handler_SpeakPair);

    char title[96];
    FormatEx(title, sizeof(title), "== %s / %s ==",
        g_sSpeakCharNames[first],
        g_sSpeakCharNames[second]);
    menu.SetTitle(title);

    char info[16];
    FormatEx(info, sizeof(info), "char_%d", first);
    menu.AddItem(info, g_sSpeakCharNames[first]);

    FormatEx(info, sizeof(info), "char_%d", second);
    menu.AddItem(info, g_sSpeakCharNames[second]);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpeakCharacter(int client, int characterId)
{
    if (characterId < 0 || characterId >= SPEAK_CHAR_COUNT)
    {
        Menu_SpeakPlayer(client);
        return;
    }

    g_iSpeakSelectedChar[client] = characterId;

    Menu menu = new Menu(Handler_SpeakCharacter);

    char title[96];
    FormatEx(title, sizeof(title), "== Speak: %s ==", g_sSpeakCharNames[characterId]);
    menu.SetTitle(title);

    for (int lineIndex = 0; lineIndex < SPEAK_CHAR_LINES; lineIndex++)
    {
        char info[24];
        FormatEx(info, sizeof(info), "%d|%d", characterId, lineIndex);

        int dataIndex = (characterId * SPEAK_CHAR_LINES) + lineIndex;
        menu.AddItem(info, g_sSpeakLineLabels[dataIndex]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpeakAll(int client)
{
    Menu menu = new Menu(Handler_SpeakAll);
    menu.SetTitle("== Speak: All ==");

    for (int i = 0; i < SPEAK_ALL_ACTIONS; i++)
    {
        char info[16];
        FormatEx(info, sizeof(info), "all_%d", i);
        menu.AddItem(info, g_sSpeakAllLabels[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_SpeakBots(int client)
{
    Menu menu = new Menu(Handler_SpeakBots);
    menu.SetTitle("== Speak: Bots ==");

    for (int i = 0; i < SPEAK_BOT_ACTIONS; i++)
    {
        char info[16];
        FormatEx(info, sizeof(info), "bot_%d", i);
        menu.AddItem(info, g_sSpeakBotsLabels[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinTurretValueEditor(int client, const char[] family, const char[] key)
{
    strcopy(g_sKirinTurretEditFamily[client], sizeof(g_sKirinTurretEditFamily[]), family);
    strcopy(g_sKirinTurretEditKey[client], sizeof(g_sKirinTurretEditKey[]), key);

    int minValue, maxValue, defaultValue;
    KirinTurret_GetMeta(key, minValue, maxValue, defaultValue);
    if (StrEqual(family, "kuro") && StrEqual(key, "range"))
        defaultValue = 6666;
    int current = KirinTurret_GetValue(family, key);

    char labelName[32];
    KirinTurret_GetLabel(key, labelName, sizeof(labelName));

    Menu menu = new Menu(Handler_KirinTurretValueEditor);
    menu.SetTitle("== %s ==\nCurrent: %d | Range: %d-%d", labelName, current, minValue, maxValue);
    menu.AddItem("m1000", "-1000");
    menu.AddItem("m100", "-100");
    menu.AddItem("m10", "-10");
    menu.AddItem("m1", "-1");
    menu.AddItem("p1", "+1");
    menu.AddItem("p10", "+10");
    menu.AddItem("p100", "+100");
    menu.AddItem("p1000", "+1000");
    menu.AddItem("default", "Reset This Value");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCrashKuroTurret(int client)
{
    KuroDisplay_EnsureConfig("gnome");

    bool runtimeReady = KirinKuroTurret_RuntimeReady();
    bool enabled = runtimeReady && KirinKuroTurret_GetEnabled();

    Menu menu = new Menu(Handler_KirinCrashKuroTurret);
    menu.SetTitle("== Kurochama Turret ==\nMaster:%s | Bridge:%s",
        enabled ? "ON" : "OFF",
        runtimeReady ? "READY" : "WAIT");

    char label[96];
    Format(label, sizeof(label), "Master: [%s]", enabled ? "ON" : "OFF");
    menu.AddItem("master", label, runtimeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    int demolition = KuroDisplay_GetSetting("gnome", "DemolitionShot", 1);
    Format(label, sizeof(label), "Demolition Shot: [%s]", demolition > 0 ? "ON" : "OFF");
    menu.AddItem("demolition", label);

    Format(label, sizeof(label), "Damage: %d", KirinTurret_GetValue("kuro", "damage"));
    menu.AddItem("damage", label);
    Format(label, sizeof(label), "Ammo: %d", KirinTurret_GetValue("kuro", "ammo"));
    menu.AddItem("ammo", label);
    Format(label, sizeof(label), "Range: %d", KirinTurret_GetValue("kuro", "range"));
    menu.AddItem("range", label);
    Format(label, sizeof(label), "View Angle: %d", KirinTurret_GetValue("kuro", "angle"));
    menu.AddItem("angle", label);

    menu.AddItem("apply", "Apply Current Settings");
    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCrashTurret(int client)
{
    bool runtimeReady = KirinCrashTurret_RuntimeReady();
    bool enabled = runtimeReady && KirinCrashTurret_GetEnabled();

    char weaponId[32], weaponName[48];
    KirinCrashTurret_GetWeaponType(weaponId, sizeof(weaponId));
    KirinCrashTurret_GetWeaponName(weaponId, weaponName, sizeof(weaponName));

    Menu menu = new Menu(Handler_KirinCrashTurret);
    menu.SetTitle("== Kirin Crash Turret ==\nMaster:%s | Bridge:%s", enabled ? "ON" : "OFF", runtimeReady ? "READY" : "WAIT");

    char label[96];
    Format(label, sizeof(label), "Master: [%s]", enabled ? "ON" : "OFF");
    menu.AddItem("master", label, runtimeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    Format(label, sizeof(label), "Weapon Type: %s", weaponName);
    menu.AddItem("weapon", label, runtimeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    Format(label, sizeof(label), "Damage: %d", KirinTurret_GetValue("kct", "damage"));
    menu.AddItem("damage", label);
    Format(label, sizeof(label), "Range: %d", KirinTurret_GetValue("kct", "range"));
    menu.AddItem("range", label);
    Format(label, sizeof(label), "Ammo: %d", KirinTurret_GetValue("kct", "ammo"));
    menu.AddItem("ammo", label);
    Format(label, sizeof(label), "View Angle: %d", KirinTurret_GetValue("kct", "angle"));
    menu.AddItem("angle", label);

    menu.AddItem("ammo_type", "Ammo Type", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("mode", "Toggle Carry / Turret Mode", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("remove", "Remove My Turret", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("remove_all", "Remove All My Turrets", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCrashTurretWeapon(int client)
{
    char current[32];
    KirinCrashTurret_GetWeaponType(current, sizeof(current));

    Menu menu = new Menu(Handler_KirinCrashTurretWeapon);
    menu.SetTitle("== Kirin Crash Turret - Weapon ==\nUsed by newly placed turrets");

    static const char ids[][] = {"m60", "m16", "ak47", "scar", "sg552", "smg", "smg_silenced", "mp5", "hunting", "military", "random"};
    static const char names[][] = {"M60", "M16", "AK-47", "SCAR", "SG552", "SMG", "Silenced SMG", "MP5", "Hunting Rifle", "Military Sniper", "Random"};

    char label[64];
    for (int i = 0; i < sizeof(ids); i++)
    {
        Format(label, sizeof(label), "%s%s", StrEqual(current, ids[i]) ? "[X] " : "", names[i]);
        menu.AddItem(ids[i], label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Menu_KirinCrashTurretAmmoType(int client)
{
    Menu menu = new Menu(Handler_KirinCrashTurretAmmoType);
    menu.SetTitle("== Kirin Crash Turret - Ammo Type ==\nApplies to your placed turrets");
    menu.AddItem("default", "Default");
    menu.AddItem("explosive", "Explosive");
    menu.AddItem("fire", "Fire");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// Cinematic Camera integration removed.

void Menu_KirinCrashSelfie(int client)
{
    Menu menu = new Menu(Handler_KirinCrashSelfie);
    menu.SetTitle("== Selfie Camera ==");
    menu.AddItem("toggle", "Selfie Camera ON / OFF");
    menu.AddItem("d0", "Distance 0");
    menu.AddItem("d10", "Distance 10");
    menu.AddItem("d25", "Distance 25");
    menu.AddItem("d40", "Distance 40");
    menu.AddItem("d60", "Distance 60");
    menu.AddItem("d80", "Distance 80");
    menu.AddItem("d100", "Distance 100");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

// ================= MENU CALLBACK ROUTERS =================


// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CreateMarkMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CreateMarkMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AutoRandomMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AutoRandomMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MainMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MainMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MarkList(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MarkList(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_PreviewMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_PreviewMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RemoveMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RemoveMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_ClearConfirm(Menu menu, MenuAction action, int client, int item)
{
    return KRH_ClearConfirm(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AutoMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AutoMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RandomMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RandomMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RerollMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RerollMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SPMMain(Menu menu, MenuAction action, int client, int item) {
    return KRH_SPMMain(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinDiagnostics(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinDiagnostics(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_VoteSystem(Menu menu, MenuAction action, int client, int item) {
    return KRH_VoteSystem(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminVoteManagement(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminVoteManagement(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminVoteMapList(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminVoteMapList(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminMapVoteResult(Menu menu, MenuAction action, int param1, int param2)
{
    return KRH_AdminMapVoteResult(menu, action, param1, param2);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminRoundManagement(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminRoundManagement(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminPlayerStatus(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminPlayerStatus(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminPlayerStatusDetail(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminPlayerStatusDetail(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminServer(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminServer(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminServerStatus(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminServerStatus(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminIntegrationOverview(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminIntegrationOverview(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminCleanup(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AdminCleanup(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Cat(Menu menu, MenuAction action, int client, int item) {
    return KRH_Cat(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinSpawnHub(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinSpawnHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinQuickSpawn(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinQuickSpawn(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinRandomSpawn(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinRandomSpawn(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinRandomSpawnAmount(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinRandomSpawnAmount(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinSpecialPlus(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinSpecialPlus(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCommonPlus(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCommonPlus(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCommonOccupation(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCommonOccupation(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCommonEnvironment(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCommonEnvironment(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinUncommonPlus(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinUncommonPlus(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinPendingAmount(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinPendingAmount(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinSpawnSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinSpawnSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinSpawnDefaultAmount(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinSpawnDefaultAmount(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinSpawnSpread(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinSpawnSpread(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinSpawnPlacement(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinSpawnPlacement(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinRecentSpawn(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinRecentSpawn(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Gacha(Menu menu, MenuAction action, int client, int item) {
    return KRH_Gacha(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_InfectedPopulation(Menu menu, MenuAction action, int client, int item)
{
    return KRH_InfectedPopulation(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinUncommonPopulation(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinUncommonPopulation(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinUncommonSpecialSpawn(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinUncommonSpecialSpawn(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Name(Menu menu, MenuAction action, int client, int item) {
    return KRH_Name(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Final_Sub(Menu menu, MenuAction action, int client, int item) {
    return KRH_Final_Sub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Final(Menu menu, MenuAction action, int client, int item) {
    return KRH_Final(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Horde(Menu menu, MenuAction action, int client, int item)
{
    return KRH_Horde(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_ExtCommonNav(Menu menu, MenuAction action, int client, int item) {
    return KRH_ExtCommonNav(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_ExtSpawnAction(Menu menu, MenuAction action, int client, int item) {
    return KRH_ExtSpawnAction(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeSuperTanks(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeSuperTanks(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeHiddenTanks(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeHiddenTanks(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeRandomAbility(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeRandomAbility(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeNativeOriginal(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeNativeOriginal(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeTankBrowser(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeTankBrowser(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeTankActions(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeTankActions(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeTankConfigDetail(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeTankConfigDetail(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeAbilityGuide(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeAbilityGuide(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeGeneralConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeGeneralConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeGeneralNumberEditor(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeGeneralNumberEditor(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeTankEnableConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeTankEnableConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeCustomTanks(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeCustomTanks(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeCustomTankBrowser(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeCustomTankBrowser(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeExpansionGroups(Menu menu, MenuAction action, int client, int item)
{
    return KRH_EvericeExpansionGroups(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeExpansionBrowser(Menu menu, MenuAction action, int client, int item)
{
    return KRH_EvericeExpansionBrowser(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeExpansionActions(Menu menu, MenuAction action, int client, int item)
{
    return KRH_EvericeExpansionActions(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeCnCWeapons(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeCnCWeapons(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeCnCGeneral(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeCnCGeneral(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeCnCWeaponConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeCnCWeaponConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EvericeCnCNumberEditor(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_EvericeCnCNumberEditor(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrash(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_KirinCrash(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrashConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_KirinCrashConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrashNumberEditor(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    return KRH_KirinCrashNumberEditor(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GunsMain(Menu menu, MenuAction action, int client, int item) {
    return KRH_GunsMain(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WeaponGiveHub(Menu menu, MenuAction action, int client, int item) {
    return KRH_WeaponGiveHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MountedWeaponsHub(Menu menu, MenuAction action, int client, int item) {
    return KRH_MountedWeaponsHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GunsCat(Menu menu, MenuAction action, int client, int item) {
    return KRH_GunsCat(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GunsAction(Menu menu, MenuAction action, int client, int item) {
    return KRH_GunsAction(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AmmoSpawn(Menu menu, MenuAction action, int client, int item) {
    return KRH_AmmoSpawn(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_UnlimitedWeapon(Menu menu, MenuAction action, int client, int item) {
    return KRH_UnlimitedWeapon(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GunsActionUnlimited(Menu menu, MenuAction action, int client, int item) {
    return KRH_GunsActionUnlimited(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SubMinigun(Menu menu, MenuAction action, int client, int item) {
    return KRH_SubMinigun(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SubMinigunFire(Menu menu, MenuAction action, int client, int item) {
    return KRH_SubMinigunFire(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RSCPSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RSCPSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RSCPSaveSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RSCPSaveSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RSCPRestoreSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RSCPRestoreSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RSCPNotifySettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RSCPNotifySettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RSCPCheckpointLibrary(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RSCPCheckpointLibrary(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_RSCPCheckpointDetail(Menu menu, MenuAction action, int client, int item)
{
    return KRH_RSCPCheckpointDetail(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapsMain(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapsMain(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapCampaignCategories(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapCampaignCategories(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapResumeSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapResumeSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapCheckpointLibrary(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapCheckpointLibrary(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapCheckpointDetail(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapCheckpointDetail(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapResumeAutoStep(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapResumeAutoStep(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CurrentMap(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CurrentMap(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapFilter(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapFilter(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapDirectSelection(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapDirectSelection(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapRandom(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapRandom(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapRecent(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapRecent(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapFavorites(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapFavorites(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_L4D2Campaigns(Menu menu, MenuAction action, int client, int item) {
    return KRH_L4D2Campaigns(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_L4D1Campaigns(Menu menu, MenuAction action, int client, int item) {
    return KRH_L4D1Campaigns(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapsAction(Menu menu, MenuAction action, int client, int item) {
    return KRH_MapsAction(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WarpSettings(Menu menu, MenuAction action, int client, int item) {
    return KRH_WarpSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WarpSurvivorTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_WarpSurvivorTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WarpCharacterList(Menu menu, MenuAction action, int client, int item) {
    return KRH_WarpCharacterList(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_InfectedWarpSettings(Menu menu, MenuAction action, int client, int item) {
    return KRH_InfectedWarpSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_TimeSettings(Menu menu, MenuAction action, int client, int item) {
    return KRH_TimeSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KickPlayer(Menu menu, MenuAction action, int client, int item) {
    return KRH_KickPlayer(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AddBotSettings(Menu menu, MenuAction action, int client, int item) {
    return KRH_AddBotSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KickBotByName(Menu menu, MenuAction action, int client, int item) {
    return KRH_KickBotByName(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorActions(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorActions(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorPowers(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorPowers(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorSupport(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorSupport(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorActionCommands(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorActionCommands(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorPunishTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorPunishTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorBotManagement(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorBotManagement(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorActionTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorActionTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_InfectedActions(Menu menu, MenuAction action, int client, int item)
{
    return KRH_InfectedActions(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_InfectedActionTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_InfectedActionTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_ReleaseVictim(Menu menu, MenuAction action, int client, int item)
{
    return KRH_ReleaseVictim(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WitchAggroManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_WitchAggroManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WitchAggroTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_WitchAggroTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_HumanTankControl(Menu menu, MenuAction action, int client, int item)
{
    return KRH_HumanTankControl(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_TankSwapTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_TankSwapTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_PlayableWitch(Menu menu, MenuAction action, int client, int item)
{
    return KRH_PlayableWitch(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_PlayableWitchDamage(Menu menu, MenuAction action, int client, int item)
{
    return KRH_PlayableWitchDamage(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFire(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFire(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFireColors(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFireColors(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFireGeometry(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFireGeometry(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFireRadius(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFireRadius(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFireHeight(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFireHeight(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFireDuration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFireDuration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFireConfig(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFireConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GascanFireTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GascanFireTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmoke(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmoke(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeDamage(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeDamage(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeRadius(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeRadius(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeHeight(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeHeight(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeDuration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeDuration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeTickInterval(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeTickInterval(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeConfig(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SmokerSmokeTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SmokerSmokeTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcid(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcid(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidDamage(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidDamage(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidRadius(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidRadius(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidHeight(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidHeight(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidDuration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidDuration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidTickInterval(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidTickInterval(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidConfig(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpitterAcidTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpitterAcidTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EventSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_EventSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinManageAdmins(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinManageAdmins(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinNativeAdminTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinNativeAdminTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorGameplaySettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorGameplaySettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorFunControls(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorFunControls(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorBashMode(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorBashMode(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SurvivorFunTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SurvivorFunTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EventTimescale(Menu menu, MenuAction action, int client, int item)
{
    return KRH_EventTimescale(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_EventFogPresets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_EventFogPresets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneMain(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneMain(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneEffectsHub(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneEffectsHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneSettingsHub(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneSettingsHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneActionsHub(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneActionsHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezonePresets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezonePresets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezonePresetOptions(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezonePresetOptions(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezonePresetCategory(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezonePresetCategory(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezonePresetControls(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezonePresetControls(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneMode(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneMode(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneCoreCategory(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneCoreCategory(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneOffensive(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneOffensive(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneDefensive(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneDefensive(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneSupport(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneSupport(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneBehavior(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneBehavior(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneFilters(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneFilters(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneGeometry(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneGeometry(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneRadius(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneRadius(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneHeight(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneHeight(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneDuration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneDuration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneIntegrity(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneIntegrity(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezonePresentation(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezonePresentation(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneVisualStyles(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneVisualStyles(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneBuilder(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneBuilder(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SafezoneStatusWarp(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SafezoneStatusWarp(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WorldEvents(Menu menu, MenuAction action, int client, int item) {
    return KRH_WorldEvents(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AirstrikeManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AirstrikeManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AirstrikeTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AirstrikeTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AirstrikeTargetMode(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AirstrikeTargetMode(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AirstrikeAmount(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AirstrikeAmount(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MicManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MicManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MicTargets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MicTargets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_HealthCabinetManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_HealthCabinetManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_HealthCabinetSavePresets(Menu menu, MenuAction action, int client, int item)
{
    return KRH_HealthCabinetSavePresets(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_HealthCabinetTeleport(Menu menu, MenuAction action, int client, int item)
{
    return KRH_HealthCabinetTeleport(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GiftTreeManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GiftTreeManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GiftTreeType(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GiftTreeType(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GiftTreeTeleport(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GiftTreeTeleport(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BriGasPla(Menu menu, MenuAction action, int client, int item) {
    return KRH_BriGasPla(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GunCabinetManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GunCabinetManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlareGunManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlareGunManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlareGunType(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlareGunType(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlareManager(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlareManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlareTarget(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlareTarget(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlareActionColor(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlareActionColor(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Barricade(Menu menu, MenuAction action, int client, int item) {
    return KRH_Barricade(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_LockerManager(Menu menu, MenuAction action, int client, int item) {
    return KRH_LockerManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsManager(Menu menu, MenuAction action, int client, int item) {
    return KRH_BotsManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsMovement(Menu menu, MenuAction action, int client, int item) {
    return KRH_BotsMovement(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsItems(Menu menu, MenuAction action, int client, int item) {
    return KRH_BotsItems(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsCombat(Menu menu, MenuAction action, int client, int item) {
    return KRH_BotsCombat(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsOrdersAI(Menu menu, MenuAction action, int client, int item) {
    return KRH_BotsOrdersAI(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsAdminDebug(Menu menu, MenuAction action, int client, int item) {
    return KRH_BotsAdminDebug(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsKirinCommands(Menu menu, MenuAction action, int client, int item)
{
    return KRH_BotsKirinCommands(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotsKirinCommandList(Menu menu, MenuAction action, int client, int item)
{
    return KRH_BotsKirinCommandList(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BotTarget(Menu menu, MenuAction action, int client, int item) {
    return KRH_BotTarget(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CancelSwitch(Menu menu, MenuAction action, int client, int item) {
    return KRH_CancelSwitch(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CancelTarget(Menu menu, MenuAction action, int client, int item) {
    return KRH_CancelTarget(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminCmd(Menu menu, MenuAction action, int client, int item) {
    return KRH_AdminCmd(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AdminTarget(Menu menu, MenuAction action, int client, int item) {
    return KRH_AdminTarget(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AutoSwitch(Menu menu, MenuAction action, int client, int item) {
    return KRH_AutoSwitch(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AutoTarget(Menu menu, MenuAction action, int client, int item) {
    return KRH_AutoTarget(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Storm(Menu menu, MenuAction action, int client, int item) {
    return KRH_Storm(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StormHub(Menu menu, MenuAction action, int client, int item) {
    return KRH_StormHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GrenadeHub(Menu menu, MenuAction action, int client, int item) {
    return KRH_GrenadeHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GrenadeExec(Menu menu, MenuAction action, int client, int item) {
    return KRH_GrenadeExec(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Anomaly(Menu menu, MenuAction action, int client, int item) {
    return KRH_Anomaly(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MutantHub(Menu menu, MenuAction action, int client, int item) {
    return KRH_MutantHub(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_Mutant(Menu menu, MenuAction action, int client, int item) {
    return KRH_Mutant(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongmanManager(Menu menu, MenuAction action, int client, int item) {
    return KRH_StrongmanManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MustachioManager(Menu menu, MenuAction action, int client, int item) {
    return KRH_MustachioManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BarrelManager(Menu menu, MenuAction action, int client, int item) {
    return KRH_BarrelManager(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_ClosetControl(Menu menu, MenuAction action, int client, int item) {
    return KRH_ClosetControl(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_ClosetModelSelect(Menu menu, MenuAction action, int client, int item) {
    return KRH_ClosetModelSelect(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_DisplaySettings(Menu menu, MenuAction action, int client, int item) {
    return KRH_DisplaySettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlashlightSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlashlightSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlashlightSelfColors(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlashlightSelfColors(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlashlightClients(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlashlightClients(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlashlightClientActions(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlashlightClientActions(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_FlashlightClientColors(Menu menu, MenuAction action, int client, int item)
{
    return KRH_FlashlightClientColors(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WorldScanner(Menu menu, MenuAction action, int client, int item)
{
    return KRH_WorldScanner(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_DamageStats(Menu menu, MenuAction action, int client, int item)
{
    return KRH_DamageStats(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GnomeTurretIntegration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GnomeTurretIntegration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_TurretCoreIntegration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_TurretCoreIntegration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SuperShoveIntegration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SuperShoveIntegration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_UndeadSurvivorsIntegration(Menu menu, MenuAction action, int client, int item)
{
    return KRH_UndeadSurvivorsIntegration(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KuroDisplayValueMenu(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KuroDisplayValueMenu(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GasPourTrap(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GasPourTrap(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GasPourValue(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GasPourValue(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GuardCatDrone(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GuardCatDrone(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GuardCatWeapon(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GuardCatWeapon(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GuardCatProjectile(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GuardCatProjectile(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_GuardCatDamage(Menu menu, MenuAction action, int client, int item)
{
    return KRH_GuardCatDamage(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CrazyJockeys(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CrazyJockeys(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CrazyJockeySpawn(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CrazyJockeySpawn(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CrazyJockeyInfo(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CrazyJockeyInfo(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommon(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommon(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommonHealth(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommonHealth(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommonCeda(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommonCeda(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommonClown(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommonClown(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommonMudman(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommonMudman(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommonWorker(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommonWorker(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommonGeneral(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommonGeneral(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_StrongUncommonValue(Menu menu, MenuAction action, int client, int item)
{
    return KRH_StrongUncommonValue(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSpawn(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSpawn(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSpawnRifle(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSpawnRifle(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSpawnMarksman(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSpawnMarksman(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSpawnShotgun(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSpawnShotgun(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSpawnSpecial(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSpawnSpecial(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFMark(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFMark(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSoldierControls(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSoldierControls(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSpawnControls(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSpawnControls(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_CFSlotsReserve(Menu menu, MenuAction action, int client, int item)
{
    return KRH_CFSlotsReserve(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MovementSpeed(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MovementSpeed(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MovementGravity(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MovementGravity(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BhopConfig(Menu menu, MenuAction action, int client, int item)
{
    return KRH_BhopConfig(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_BhopConfigValues(Menu menu, MenuAction action, int client, int item)
{
    return KRH_BhopConfigValues(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_NoclipSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_NoclipSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_NoclipSpeed(Menu menu, MenuAction action, int client, int item)
{
    return KRH_NoclipSpeed(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_WallPhase(Menu menu, MenuAction action, int client, int item)
{
    return KRH_WallPhase(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_AirJumpList(Menu menu, MenuAction action, int client, int item)
{
    return KRH_AirJumpList(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MovementSettings(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MovementSettings(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControl(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControl(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlBrowser(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlBrowser(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlBrowserEntities(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlBrowserEntities(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlContext(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlContext(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlCheckpoint(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlCheckpoint(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlDoor(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlDoor(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlElevator(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlElevator(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlFinale(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlFinale(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlFinaleBrowser(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlFinaleBrowser(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlEventBrowser(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlEventBrowser(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlButton(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlButton(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlRelay(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlRelay(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlCarAlarm(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlCarAlarm(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlSecurityAlarm(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlSecurityAlarm(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_MapControlTrigger(Menu menu, MenuAction action, int client, int item)
{
    return KRH_MapControlTrigger(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpeakPlayer(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpeakPlayer(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpeakPair(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpeakPair(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpeakCharacter(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpeakCharacter(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpeakAll(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpeakAll(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_SpeakBots(Menu menu, MenuAction action, int client, int item)
{
    return KRH_SpeakBots(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinTurretValueEditor(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinTurretValueEditor(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrashKuroTurret(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCrashKuroTurret(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrashTurret(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCrashTurret(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrashTurretWeapon(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCrashTurretWeapon(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrashTurretAmmoType(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCrashTurretAmmoType(menu, action, client, item);
}

// UI callback; the original action logic lives in kirin_runtime.inc.
public int Handler_KirinCrashSelfie(Menu menu, MenuAction action, int client, int item)
{
    return KRH_KirinCrashSelfie(menu, action, client, item);
}

#include "kirin_runtime.inc"
