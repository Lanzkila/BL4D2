#if defined _kirin_menu_event_effects_data_included
    #endinput
#endif
#define _kirin_menu_event_effects_data_included

// ============================================================================
// EVENT SETTINGS: PERSISTENT DATA (data/kirin/event_effects)
// One folder with exactly three effect config files. Each file stores a
// separate section per map so saved XYZ never leaks into another map.
// ============================================================================
#define KIRIN_EVENT_EFFECTS_DATA_DIR      "data/kirin/event_effects"
#define KIRIN_EVENT_GAS_FIRE_DATA_FILE    "data/kirin/event_effects/gascan_fire.cfg"
#define KIRIN_EVENT_SMOKER_DATA_FILE      "data/kirin/event_effects/smoker_smoke.cfg"
#define KIRIN_EVENT_SPITTER_DATA_FILE     "data/kirin/event_effects/spitter_acid.cfg"

void EventEffectsData_GetMapKey(char[] map, int maxlen)
{
    GetCurrentMap(map, maxlen);
    SanitizeMapName(map, maxlen);
}

void EventEffectsData_EnsureFile(const char[] relativePath, const char[] rootName)
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), relativePath);
    if (FileExists(path))
        return;

    KeyValues kv = new KeyValues(rootName);
    kv.SetNum("version", 1);
    kv.ExportToFile(path);
    delete kv;
}

void EventEffectsData_EnsureStorage()
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), "data/kirin");
    if (!DirExists(path)) CreateDirectory(path, 511);

    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_EFFECTS_DATA_DIR);
    if (!DirExists(path)) CreateDirectory(path, 511);

    EventEffectsData_EnsureFile(KIRIN_EVENT_GAS_FIRE_DATA_FILE, "KirinGascanFire");
    EventEffectsData_EnsureFile(KIRIN_EVENT_SMOKER_DATA_FILE, "KirinSmokerSmoke");
    EventEffectsData_EnsureFile(KIRIN_EVENT_SPITTER_DATA_FILE, "KirinSpitterAcid");
}

void EventEffectsData_SaveGascan()
{
    EventEffectsData_EnsureStorage();
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_GAS_FIRE_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    KeyValues kv = new KeyValues("KirinGascanFire");
    if (FileExists(path)) kv.ImportFromFile(path);
    kv.Rewind(); kv.JumpToKey(map, true);
    kv.SetNum("has_coordinate", g_bGasFireHasSavedPos ? 1 : 0);
    kv.SetFloat("x", g_vGasFireSavedPos[0]); kv.SetFloat("y", g_vGasFireSavedPos[1]); kv.SetFloat("z", g_vGasFireSavedPos[2]);
    kv.SetNum("auto_spawn", g_bGasFireAutoSpawnOnSet ? 1 : 0);
    kv.SetNum("target", g_iGasFireTargetMode); kv.SetNum("preset", g_iGasFirePreset);
    kv.SetFloat("damage", g_fGasFireDamage); kv.SetFloat("radius", g_fGasFireRadius); kv.SetFloat("height", g_fGasFireHeight); kv.SetFloat("duration", g_fGasFireDuration);
    kv.Rewind(); kv.ExportToFile(path); delete kv;
}

void EventEffectsData_LoadGascan()
{
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_GAS_FIRE_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    if (!FileExists(path)) return;
    KeyValues kv = new KeyValues("KirinGascanFire");
    if (!kv.ImportFromFile(path)) { delete kv; return; }
    if (!kv.JumpToKey(map, false)) { delete kv; return; }
    int preset = kv.GetNum("preset", 0); if (preset < 0 || preset > 14) preset = 0;
    g_iGasFirePreset = preset;
    g_bGasFireHasSavedPos = kv.GetNum("has_coordinate", 0) != 0;
    g_vGasFireSavedPos[0] = kv.GetFloat("x", 0.0); g_vGasFireSavedPos[1] = kv.GetFloat("y", 0.0); g_vGasFireSavedPos[2] = kv.GetFloat("z", 0.0);
    g_bGasFireAutoSpawnOnSet = kv.GetNum("auto_spawn", 1) != 0;
    g_iGasFireTargetMode = kv.GetNum("target", KIRIN_GAS_FIRE_TARGET_BOTH);
    if (g_iGasFireTargetMode != KIRIN_GAS_FIRE_TARGET_TEAM2 && g_iGasFireTargetMode != KIRIN_GAS_FIRE_TARGET_TEAM3) g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH;
    g_fGasFireDamage = kv.GetFloat("damage", 5.0); g_fGasFireRadius = kv.GetFloat("radius", 150.0); g_fGasFireHeight = kv.GetFloat("height", 100.0); g_fGasFireDuration = kv.GetFloat("duration", 15.0);
    if (g_fGasFireDamage < 0.0) g_fGasFireDamage = 0.0; if (g_fGasFireRadius < 1.0) g_fGasFireRadius = 1.0; if (g_fGasFireHeight < 1.0) g_fGasFireHeight = 1.0; if (g_fGasFireDuration < 0.0) g_fGasFireDuration = 0.0;
    delete kv;
}

void EventEffectsData_SaveSmoker()
{
    EventEffectsData_EnsureStorage();
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SMOKER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    KeyValues kv = new KeyValues("KirinSmokerSmoke");
    if (FileExists(path)) kv.ImportFromFile(path);
    kv.Rewind(); kv.JumpToKey(map, true);
    kv.SetNum("has_coordinate", g_bSmokerSmokeHasSavedPos ? 1 : 0);
    kv.SetFloat("x", g_vSmokerSmokeSavedPos[0]); kv.SetFloat("y", g_vSmokerSmokeSavedPos[1]); kv.SetFloat("z", g_vSmokerSmokeSavedPos[2]);
    kv.SetNum("auto_spawn", g_bSmokerSmokeAutoSpawnOnSet ? 1 : 0); kv.SetNum("target", g_iSmokerSmokeTargetMode);
    kv.SetFloat("damage", g_fSmokerSmokeDamage); kv.SetFloat("radius", g_fSmokerSmokeRadius); kv.SetFloat("height", g_fSmokerSmokeHeight); kv.SetFloat("duration", g_fSmokerSmokeDuration); kv.SetFloat("tick", g_fSmokerSmokeTick);
    kv.Rewind(); kv.ExportToFile(path); delete kv;
}

void EventEffectsData_LoadSmoker()
{
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SMOKER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    if (!FileExists(path)) return;
    KeyValues kv = new KeyValues("KirinSmokerSmoke");
    if (!kv.ImportFromFile(path)) { delete kv; return; }
    if (!kv.JumpToKey(map, false)) { delete kv; return; }
    g_bSmokerSmokeHasSavedPos = kv.GetNum("has_coordinate", 0) != 0;
    g_vSmokerSmokeSavedPos[0] = kv.GetFloat("x", 0.0); g_vSmokerSmokeSavedPos[1] = kv.GetFloat("y", 0.0); g_vSmokerSmokeSavedPos[2] = kv.GetFloat("z", 0.0);
    g_bSmokerSmokeAutoSpawnOnSet = kv.GetNum("auto_spawn", 1) != 0;
    g_iSmokerSmokeTargetMode = kv.GetNum("target", KIRIN_SMOKE_TARGET_BOTH);
    if (g_iSmokerSmokeTargetMode != KIRIN_SMOKE_TARGET_TEAM2 && g_iSmokerSmokeTargetMode != KIRIN_SMOKE_TARGET_TEAM3) g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH;
    g_fSmokerSmokeDamage = kv.GetFloat("damage", 3.0); g_fSmokerSmokeRadius = kv.GetFloat("radius", 180.0); g_fSmokerSmokeHeight = kv.GetFloat("height", 140.0); g_fSmokerSmokeDuration = kv.GetFloat("duration", 20.0); g_fSmokerSmokeTick = kv.GetFloat("tick", 1.0);
    if (g_fSmokerSmokeDamage < 0.0) g_fSmokerSmokeDamage = 0.0; if (g_fSmokerSmokeRadius < 1.0) g_fSmokerSmokeRadius = 1.0; if (g_fSmokerSmokeHeight < 1.0) g_fSmokerSmokeHeight = 1.0; if (g_fSmokerSmokeDuration < 0.0) g_fSmokerSmokeDuration = 0.0; if (g_fSmokerSmokeTick < 0.25) g_fSmokerSmokeTick = 0.25;
    delete kv;
}

void EventEffectsData_SaveSpitter()
{
    EventEffectsData_EnsureStorage();
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SPITTER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    KeyValues kv = new KeyValues("KirinSpitterAcid");
    if (FileExists(path)) kv.ImportFromFile(path);
    kv.Rewind(); kv.JumpToKey(map, true);
    kv.SetNum("has_coordinate", g_bSpitterAcidHasSavedPos ? 1 : 0);
    kv.SetFloat("x", g_vSpitterAcidSavedPos[0]); kv.SetFloat("y", g_vSpitterAcidSavedPos[1]); kv.SetFloat("z", g_vSpitterAcidSavedPos[2]);
    kv.SetNum("auto_spawn", g_bSpitterAcidAutoSpawnOnSet ? 1 : 0); kv.SetNum("target", g_iSpitterAcidTargetMode);
    kv.SetFloat("damage", g_fSpitterAcidDamage); kv.SetFloat("radius", g_fSpitterAcidRadius); kv.SetFloat("height", g_fSpitterAcidHeight); kv.SetFloat("duration", g_fSpitterAcidDuration); kv.SetFloat("tick", g_fSpitterAcidTick);
    kv.Rewind(); kv.ExportToFile(path); delete kv;
}

void EventEffectsData_LoadSpitter()
{
    char path[PLATFORM_MAX_PATH], map[64];
    BuildPath(Path_SM, path, sizeof(path), KIRIN_EVENT_SPITTER_DATA_FILE);
    EventEffectsData_GetMapKey(map, sizeof(map));
    if (!FileExists(path)) return;
    KeyValues kv = new KeyValues("KirinSpitterAcid");
    if (!kv.ImportFromFile(path)) { delete kv; return; }
    if (!kv.JumpToKey(map, false)) { delete kv; return; }
    g_bSpitterAcidHasSavedPos = kv.GetNum("has_coordinate", 0) != 0;
    g_vSpitterAcidSavedPos[0] = kv.GetFloat("x", 0.0); g_vSpitterAcidSavedPos[1] = kv.GetFloat("y", 0.0); g_vSpitterAcidSavedPos[2] = kv.GetFloat("z", 0.0);
    g_bSpitterAcidAutoSpawnOnSet = kv.GetNum("auto_spawn", 1) != 0;
    g_iSpitterAcidTargetMode = kv.GetNum("target", KIRIN_ACID_TARGET_BOTH);
    if (g_iSpitterAcidTargetMode != KIRIN_ACID_TARGET_TEAM2 && g_iSpitterAcidTargetMode != KIRIN_ACID_TARGET_TEAM3) g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH;
    g_fSpitterAcidDamage = kv.GetFloat("damage", 4.0); g_fSpitterAcidRadius = kv.GetFloat("radius", 170.0); g_fSpitterAcidHeight = kv.GetFloat("height", 90.0); g_fSpitterAcidDuration = kv.GetFloat("duration", 12.0); g_fSpitterAcidTick = kv.GetFloat("tick", 0.50);
    if (g_fSpitterAcidDamage < 0.0) g_fSpitterAcidDamage = 0.0; if (g_fSpitterAcidRadius < 1.0) g_fSpitterAcidRadius = 1.0; if (g_fSpitterAcidHeight < 1.0) g_fSpitterAcidHeight = 1.0; if (g_fSpitterAcidDuration < 0.0) g_fSpitterAcidDuration = 0.0; if (g_fSpitterAcidTick < 0.25) g_fSpitterAcidTick = 0.25;
    delete kv;
}

void EventEffectsData_ResetDefaultsForMap()
{
    GascanFire_ApplyPresetDefaults(0); g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH; g_bGasFireAutoSpawnOnSet = true; g_bGasFireHasSavedPos = false;
    g_vGasFireSavedPos[0] = 0.0; g_vGasFireSavedPos[1] = 0.0; g_vGasFireSavedPos[2] = 0.0;

    g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH; g_bSmokerSmokeAutoSpawnOnSet = true; g_bSmokerSmokeHasSavedPos = false;
    g_fSmokerSmokeDamage = 3.0; g_fSmokerSmokeRadius = 180.0; g_fSmokerSmokeHeight = 140.0; g_fSmokerSmokeDuration = 20.0; g_fSmokerSmokeTick = 1.0;
    g_vSmokerSmokeSavedPos[0] = 0.0; g_vSmokerSmokeSavedPos[1] = 0.0; g_vSmokerSmokeSavedPos[2] = 0.0;

    g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH; g_bSpitterAcidAutoSpawnOnSet = true; g_bSpitterAcidHasSavedPos = false;
    g_fSpitterAcidDamage = 4.0; g_fSpitterAcidRadius = 170.0; g_fSpitterAcidHeight = 90.0; g_fSpitterAcidDuration = 12.0; g_fSpitterAcidTick = 0.50;
    g_vSpitterAcidSavedPos[0] = 0.0; g_vSpitterAcidSavedPos[1] = 0.0; g_vSpitterAcidSavedPos[2] = 0.0;
}

void EventEffectsData_LoadCurrentMap()
{
    EventEffectsData_EnsureStorage();
    EventEffectsData_ResetDefaultsForMap();
    EventEffectsData_LoadGascan(); EventEffectsData_LoadSmoker(); EventEffectsData_LoadSpitter();
}
