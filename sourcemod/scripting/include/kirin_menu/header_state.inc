// Kirin Safezone visual index from ADL4D2 Single v0.40.12.16.
// Keep selector and renderer aligned; 11-18 polygon/star, 19 upward firework, 20 Kirin Better Rest Area.
#define KIRIN_SAFEZONE_VISUAL_MAX 20
// v0.40.12.14: Restore automatic chat notices using one dropped-item total.
// v0.40.12.8: Auto Clean uses item count + seconds, all modes, chat notifications and detached Fallen loot.
// v0.40.1: Multi Core menu grouped into six compact categories; every category fits on one menu page.
// v0.40.0: Safezone Core Effect is now multi-select (max 5), with per-map mark persistence and legacy API compatibility.
// v0.40.12.7: Audit nested Back routes globally; fix campaign, Left4Bots, Safezone Actions, flashlight and map browser return paths.
// v0.40.12.6: Fix every Zone Settings Back path, including Builder-origin nested menus.
// v0.40.12.5: Restore old instant Kill (Core 3) and fix Presentation Back to Zone Settings.
// v0.40.12.4: Core menus use the same compact white status style as Marks; modular audited/synced to Single.
// v0.40.12.2: removes the Invisible Special Safezone completely.
// Obelisk / Phantom / Rift remain; Invisible remains only as a visual style.
// v0.40.12.1: compiler fix for Rift direction vector; Special Safezone names remain number-free in menus.
// v0.40.9: Safezone default/minimum radius changed to 92 (Viy compact); v0.40.8 runtime sleep retained.
// v0.40.8: Heavy menu runtimes sleep while OFF and wake only on use/ON (Safezone, Event Effects, Scanner/Stats).
// v0.40.7: Flare Gun external menu remembers its 50-type page and returns through the exact Kirin parent path on Back.
// v0.40.6: Flashlight bot OFF now hard-blocks stale creation, cleans entities/hooks on disconnect, and avoids unnecessary bot timers.
// v0.40.5: Flashlight bot master moved into Flashlight.sp; bots default OFF with no waist model, and repeated spawn-sync timers removed to reduce entity/command churn.
// v0.40.4: Loose-item cleanup removes dynamic weapons/items/bombs + Fallen loot while preserving held and map-authored items.
// v0.40.3: Protect original LOTD Moria #2 and VIY #1 logic while retaining Core logic fixes.
// v0.40.2: Safezone Core logic audit/fix: unique duplicate cores, true Stagger/Vomit, preset-safe multi-core runtime.
// v0.39.8: Safezone status row now shows State | Preset ID | Core name | Integrity.
// v0.39.7: Compact Safezone main menu; short ON/OFF header; preset options split from category list.
// v0.39.6: Safezone 52 presets grouped into 8 categories; visible preset numbers removed.
// v0.39.4: Spitter Acid submenu added; Drop Spit remains separate original projectile action.
// v0.39.3: Compact Smoker Smoke parent setting label; 5 settings remain separate inside submenu.
// v0.39.1: Smoker Smoke event submenu using the original smoker_smokecloud particle, saved XYZ and auto-spawn.
// v0.39.0: Gascan Fire event submenu with 15 colored presets, saved XYZ, auto-spawn, geometry and Team 2/3 targeting.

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


// Menu navigation breadcrumbs. Reset on client leave; only used to restore the actual parent.
int g_iKirinCampaignMenuParent[MAXPLAYERS + 1]; // 1=L4D1, 2=L4D2
int g_iKirinBotTargetMenuParent[MAXPLAYERS + 1]; // Movement/Items/Combat/Kirin groups
int g_iKirinFlashlightColorUserid[MAXPLAYERS + 1];
int g_iKirinMapBrowserFilter[MAXPLAYERS + 1];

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
// Per-player parent path for shared Safezone menus:
// 0 = Safezone main, 1 = Zone Settings, 2 = Custom Safezone Builder.
int   g_iSafezoneBackOrigin[MAXPLAYERS + 1];
bool  g_bSafezoneBuilderFromSettings[MAXPLAYERS + 1];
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
int   g_iSafezoneFireworkRefs[6] = { INVALID_ENT_REFERENCE, ... };
float g_fSafezoneFireworkNextAt = 0.0;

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
