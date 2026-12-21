// ============================================================================
// KIRIN SUPERTANK BRIDGE v17 - v16 STABLE CORE + CUSTOM20
// Unique file so it can still load when another VPK shadows spmainfile.nut.
// Manual Kirin readiness is based on the real core symbols, not on optional
// particle/timer initialization.
// ============================================================================
if ("KirinSuperTankBridgeVersion" in getroottable())
    KirinSuperTankBridgeVersion = 17;
else
    ::KirinSuperTankBridgeVersion <- 17;

if (!("KirinSuperTankRuntimeInitialized" in getroottable()))
    ::KirinSuperTankRuntimeInitialized <- false;
if (!("KirinManualSuperTankApply" in getroottable()))
    ::KirinManualSuperTankApply <- false;
if (!("KirinSuperTankOptionalInitialized" in getroottable()))
    ::KirinSuperTankOptionalInitialized <- false;

::KirinST3_MinCustomFiles <- 6;
::KirinST3_MaxCustomFiles <- 20;

::KirinST17_CustomExpansionIds <- [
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
];

::KirinST17_CustomExpansionReady <- function()
{
    if(!("CustomTankTable" in getroottable()))
        return false;

    foreach(tankId in KirinST17_CustomExpansionIds)
    {
        if(!(tankId in CustomTankTable))
            return false;
    }
    return true;
}


::KirinST3_OverlordCallbacksReady <- function()
{
    local root = getroottable();
    local required =
    [
        "FireRains", "FlameSpin", "FlameCloack", "HellFlameWave",
        "LightningZap", "ThunderStorm", "ElectricFieldOverlord",
        "TeleportToSomeone", "ShiftToward", "DeathCurse", "DeathHole",
        "VomitOverlord", "SpawnBoomerOverlord", "LetMeProtectYou",
        "DeathBlackHole", "ExplosivePath", "NecroOvlAura", "CallUndead",
        "MeteorStormOverlord", "StartMeteor", "Immortality",
        "FreezingAuraOvl", "SpawnOvlMinion", "SpawnOvlDirector",
        "CommandInfected", "CreateIonCannon", "BeamIon", "LaserDefense",
        "ReflecShieldOvl"
    ];

    foreach(name in required)
    {
        if(!(name in root))
            return false;
    }
    return true;
}

::KirinST3_CoreReady <- function()
{
    return ("SuperTankScript" in getroottable()) &&
           ("RandomTankSkill" in getroottable()) &&
           ("RandomCustomTankSkill" in getroottable()) &&
           ("OverLordTank" in getroottable()) &&
           ("SpecialTank" in getroottable()) &&
           ("TankSettingsTable" in getroottable()) &&
           ("TankPowerSetting" in getroottable()) &&
           ("TankSettingOption" in getroottable()) &&
           ("TankList" in getroottable()) &&
           ("CustomTankTable" in getroottable()) &&
           ("CustomList" in getroottable()) &&
           ("LagacyLoader" in getroottable()) &&
           ("LoadConfig" in getroottable()) &&
           ("LoadSuperTankSetting" in getroottable()) &&
           ("SaveScriptTable" in getroottable()) &&
           KirinST3_OverlordCallbacksReady();
}

::KirinST3_IsReady <- function()
{
    return KirinST3_CoreReady() && ("GameEventsRegister" in getroottable());
}

::KirinST3_ClearTable <- function(tbl)
{
    if(tbl == null)
        return;
    local keys = [];
    foreach(k, v in tbl)
        keys.append(k);
    foreach(k in keys)
    {
        if(k in tbl)
            delete tbl[k];
    }
}


::KirinST3_RestoreTable <- function(dst, snapshot)
{
    // Preserve the original table object. Other Everice code may retain a
    // reference to TankList/CustomList, so replacing the root slot can leave
    // those references pointing at a temporary, modified table.
    if(dst == null || snapshot == null)
        return false;

    KirinST3_ClearTable(dst);
    foreach(k, v in snapshot)
        dst[k] <- v;
    return true;
}

::KirinST3_SyncLists <- function()
{
    if(!("TankSettingsTable" in getroottable()) || !("TankList" in getroottable()) ||
       !("CustomTankTable" in getroottable()) || !("CustomList" in getroottable()))
        return false;

    foreach(Tank, idx in TankSettingsTable)
    {
        local enabled = ("Enable" in idx) ? idx.Enable : true;
        if(enabled)
        {
            if(!(Tank in TankList)) TankList[Tank] <- 0;
        }
        else if(Tank in TankList)
            delete TankList[Tank];
    }

    foreach(Tank, idx in CustomTankTable)
    {
        local enabled = ("Enable" in idx) ? idx.Enable : true;
        if(enabled)
        {
            if(!(Tank in CustomList)) CustomList[Tank] <- 0;
        }
        else if(Tank in CustomList)
            delete CustomList[Tank];
    }
    return true;
}

::KirinST3_CustomFileHasEntries <- function(raw)
{
    if(raw == null)
        return false;

    try
    {
        local parsed = LoadConfig(raw);
        return parsed != null && parsed.len() > 0;
    }
    catch(error)
    {
        return false;
    }
}

::KirinST3_CustomFileHasContent <- function(raw)
{
    if(raw == null)
        return false;

    local lines = split(raw, "\n");
    foreach(line in lines)
    {
        line = strip(line);
        if(line.len() > 0 && line.find("#") != 0)
            return true;
    }

    return false;
}

::KirinST3_DefaultFilesExist <- function()
{
    try
    {
        if(FileToString("evericemod/super_tanks/general_setting.txt") == null) return false;
        if(FileToString("evericemod/super_tanks/tank_setting.txt") == null) return false;
        if(FileToString("evericemod/super_tanks/tank_power_setting.txt") == null) return false;
        local count = KirinST3_MinCustomFiles;
        if(("TankSettingOption" in getroottable()) && ("Number_Custom_Tank_File" in TankSettingOption))
            count = TankSettingOption.Number_Custom_Tank_File;
        if(count < KirinST3_MinCustomFiles) count = KirinST3_MinCustomFiles;
        if(count > KirinST3_MaxCustomFiles) count = KirinST3_MaxCustomFiles;
        for(local i = 1; i <= count; ++i)
        {
            local p = "evericemod/super_tanks/custom_tanks/custom_tank_" + i.tostring() + ".txt";
            local raw = FileToString(p);
            if(raw == null) return false;
            if(i <= KirinST3_MinCustomFiles && !KirinST3_CustomFileHasEntries(raw)) return false;
        }
        return true;
    }
    catch(error)
    {
        printl("Kirin ST16 file verify: " + error);
        return false;
    }
}

::KirinST3_LoadBundledCustomDefaults <- function()
{
    if(!("KirinST3_CustomDefaults" in getroottable()))
    {
        try { IncludeScript("kirin_supertank_custom_defaults", getroottable()); }
        catch(error) { printl("Kirin ST16 bundled custom defaults: " + error); }
    }

    return ("KirinST3_CustomDefaults" in getroottable()) &&
           KirinST3_CustomDefaults != null &&
           KirinST3_CustomDefaults.len() >= KirinST3_MinCustomFiles;
}

::KirinST3_WriteMissingCustomFile <- function(index, path)
{
    local raw = FileToString(path);

    if(raw != null)
    {
        if(index > KirinST3_MinCustomFiles ||
           KirinST3_CustomFileHasEntries(raw) ||
           KirinST3_CustomFileHasContent(raw))
        {
            // Never overwrite a user-authored file. A malformed non-empty file
            // remains NOT READY so the owner can repair it manually.
            return true;
        }
    }

    if(index <= KirinST3_MinCustomFiles && KirinST3_LoadBundledCustomDefaults())
        StringToFile(path, KirinST3_CustomDefaults[index - 1]);
    else
    {
        // Always serialize an empty table for a missing numbered file. Using
        // CustomTankTable here would duplicate tanks loaded from earlier files.
        local emptyCustomTable = {};
        SaveScriptTable(emptyCustomTable, "Custom", "", path);
    }

    return FileToString(path) != null;
}

::KirinST3_GenerateDefaultConfigs <- function()
{
    if(!KirinST3_CoreReady()) return false;
    try
    {
        // Preserve Everice's own serializers/default tables. The SourceMod side
        // only creates the missing directory chain; Everice writes file content.
        LagacyLoader();
        local tankPath = "evericemod/super_tanks/tank_setting.txt";
        local powerPath = "evericemod/super_tanks/tank_power_setting.txt";
        LoadSuperTankSetting(FileToString(tankPath), "Tank", tankPath);
        LoadSuperTankSetting(FileToString(powerPath), "Power", powerPath);

        local count = TankSettingOption.Number_Custom_Tank_File;
        if(count < KirinST3_MinCustomFiles) count = KirinST3_MinCustomFiles;
        if(count > KirinST3_MaxCustomFiles) count = KirinST3_MaxCustomFiles;
        for(local i = 1; i <= count; ++i)
        {
            local p = "evericemod/super_tanks/custom_tanks/custom_tank_" + i.tostring() + ".txt";
            if(!KirinST3_WriteMissingCustomFile(i, p))
                return false;
        }
    }
    catch(error)
    {
        printl("Kirin ST16 default config generation: " + error);
        return false;
    }
    return KirinST3_DefaultFilesExist();
}

::KirinST3_ReloadConfigs <- function()
{
    if(!KirinST3_CoreReady())
        return false;

    local ok = true;
    try { LagacyLoader(); }
    catch(error) { printl("Kirin ST16 legacy loader: " + error); ok = false; }
    try { LoadSuperTankSetting(FileToString("evericemod/super_tanks/tank_setting.txt"), "Tank", "evericemod/super_tanks/tank_setting.txt"); }
    catch(error) { printl("Kirin ST3 tank config: " + error); ok = false; }
    try { LoadSuperTankSetting(FileToString("evericemod/super_tanks/tank_power_setting.txt"), "Power", "evericemod/super_tanks/tank_power_setting.txt"); }
    catch(error) { printl("Kirin ST3 power config: " + error); ok = false; }

    // A config reload must reflect the files that exist NOW. Probe every
    // supported numbered slot so custom files are still detected when the
    // configured count is stale. One bad file cannot block the later files.
    KirinST3_ClearTable(CustomTankTable);
    KirinST3_ClearTable(CustomList);

    local highestCustomFile = 0;
    for(local i = 1; i <= KirinST3_MaxCustomFiles; ++i)
    {
        local p = "evericemod/super_tanks/custom_tanks/custom_tank_" + i.tostring() + ".txt";
        local raw = null;
        try { raw = FileToString(p); }
        catch(readError) { raw = null; }
        if(raw == null)
            continue;

        highestCustomFile = i;
        try { LoadSuperTankSetting(raw, "Custom", p); }
        catch(error)
        {
            printl("Kirin ST16 custom file " + i.tostring() + ": " + error);
            ok = false;
        }
    }

    if(highestCustomFile > TankSettingOption.Number_Custom_Tank_File)
        TankSettingOption.Number_Custom_Tank_File = highestCustomFile;

    if(!KirinST3_SyncLists()) ok = false;
    return ok;
}

::KirinST3_LateInit <- function()
{
    // A disconnected integration must not be reported or initialized as Ready.
    if (("KirinSuperTankToggle" in getroottable()) && !::KirinSuperTankToggle.Enabled) return false;

    // spgameevents may have been shadowed/missed. Register it explicitly.
    if(!("GameEventsRegister" in getroottable()))
    {
        try { IncludeScript("spgameevents", getroottable()); }
        catch(error) { printl("Kirin ST3 event include: " + error); }
    }

    if(!KirinST3_CoreReady())
        return false;

    // First-run must physically generate the original Everice config files.
    // Runtime is NOT marked ready until those files are verified readable.
    local configOK = false;
    try
    {
        if(!KirinST3_DefaultFilesExist())
            configOK = KirinST3_GenerateDefaultConfigs();
        else
            configOK = true;
        if(configOK)
            configOK = KirinST3_ReloadConfigs();
    }
    catch(error)
    {
        printl("Kirin ST16 config init: " + error);
        configOK = false;
    }

    if(configOK && !KirinSuperTankOptionalInitialized)
    {
        KirinSuperTankOptionalInitialized = true;

        try
        {
            if("SpawnParticles" in getroottable()) SpawnParticles();
        }
        catch(error) { printl("Kirin ST3 particle init: " + error); }

        try
        {
            if(("SetupDummies" in getroottable()) && ("Players" in getroottable()) && ("Timers" in getroottable()))
            {
                local s = Utils.GetRandValueFromArray(Players.Survivors());
                if(s != null) /* Timers.AddTimer */ KirinSTToggle_AddTimer(1.5, true, SetupDummies, s);
            }
        }
        catch(error) { printl("Kirin ST3 dummy init: " + error); }
    }

    KirinSuperTankRuntimeInitialized = configOK && KirinST3_IsReady() && KirinST3_DefaultFilesExist();
    return KirinSuperTankRuntimeInitialized;
}

::KirinST3_RuntimeReady <- function()
{
    // A disconnected integration must not be reported or initialized as Ready.
    if (("KirinSuperTankToggle" in getroottable()) && !::KirinSuperTankToggle.Enabled) return false;

    return KirinSuperTankRuntimeInitialized &&
           KirinST3_IsReady() &&
           KirinST3_DefaultFilesExist() &&
           CustomTankTable.len() > 0 &&
           CustomList.len() > 0 &&
           KirinST17_CustomExpansionReady();
}

::KirinST3_EnsureReady <- function()
{
    if(KirinST3_RuntimeReady()) return true;
    return KirinST3_LateInit();
}

::KirinST3_ApplyBase <- function(ent, tankId, mode)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    // v16: the core RandomTankSkill/RandomCustomTankSkill/SpecialTank gates now
    // accept KirinManualSuperTankApply. This keeps the forced TankList/CustomList
    // active until the selected tank is initialized synchronously, matching the
    // stable v7.1 menu contract instead of falling into a delayed random retry.
    if(!KirinST3_EnsureReady() || ent == null || !ent.IsValid() || !(tankId in TankSettingsTable))
        return false;

    local oldList = clone TankList;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldHidden = TankSettingOption.Hidden_Tank_Enable;
    local oldVariant = TankSettingsTable[tankId].Variant_Chance;
    local oldOverlord = TankSettingsTable[tankId].Overlord_Chance;
    local hadDifficulty = ("Difficulty_Appearance" in TankSettingsTable[tankId]);
    local oldDifficulty = hadDifficulty ? TankSettingsTable[tankId].Difficulty_Appearance : null;
    local ok = true;

    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Hidden_Tank_Enable = 0;
    if(hadDifficulty) TankSettingsTable[tankId].Difficulty_Appearance = 5;
    else TankSettingsTable[tankId].Difficulty_Appearance <- 5;
    foreach(k, v in TankList) TankList[k] = 1;
    if(tankId in TankList) TankList[tankId] = 0; else TankList[tankId] <- 0;

    if(mode == 0)
    {
        TankSettingsTable[tankId].Variant_Chance = 0;
        TankSettingsTable[tankId].Overlord_Chance = 0;
    }
    else if(mode == 1)
    {
        TankSettingsTable[tankId].Variant_Chance = 99;
        TankSettingsTable[tankId].Overlord_Chance = 0;
    }

    KirinManualSuperTankApply = true;
    try { RandomTankSkill(ent); }
    catch(error) { printl("Kirin ST3 base apply: " + error); ok = false; }
    KirinManualSuperTankApply = false;

    TankSettingsTable[tankId].Variant_Chance = oldVariant;
    TankSettingsTable[tankId].Overlord_Chance = oldOverlord;
    if(hadDifficulty) TankSettingsTable[tankId].Difficulty_Appearance = oldDifficulty;
    else delete TankSettingsTable[tankId].Difficulty_Appearance;
    TankSettingOption.Hidden_Tank_Enable = oldHidden;
    TankSettingOption.Disable_All_Powers = oldDisable;
    if(!KirinST3_RestoreTable(TankList, oldList)) ok = false;
    return ok;
}

::KirinST3_ApplyOverlord <- function(ent, tankId)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(!KirinST3_EnsureReady() || ent == null || !ent.IsValid() || !(tankId in TankSettingsTable))
        return false;

    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldO = TankSettingOption.Overlord_Tank_Limit;
    local oldH = TankSettingOption.Hidden_Tank_Limit;
    local ok = true;
    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Overlord_Tank_Limit = 999;
    TankSettingOption.Hidden_Tank_Limit = 999;
    KirinManualSuperTankApply = true;
    try { OverLordTank(ent, tankId); }
    catch(error) { printl("Kirin ST3 overlord apply: " + error); ok = false; }
    KirinManualSuperTankApply = false;

    if(ok)
    {
        local markers =
        {
            Shield_Tank = "shieldlord",
            Swift_Tank = "flashtank",
            Black_Hole_Tank = "blacklord",
            Boomer_Tank = "boomlord",
            Lightning_Tank = "Lightning",
            Death_Tank = "deathlord",
            Fire_Tank = "Hellflame",
            Spawner_Tank = "SpawnOvl",
            Explosive_Tank = "Exsive",
            Meteor_Tank = "MeteorLord",
            Reflector_Tank = "ReflectOvl",
            Immortal_Tank = "ImmTimer",
            Freezing_Tank = "Freezelord",
            Necromancer_Tank = "NecOvl",
            Mech_Tank = "MechOvl"
        };

        ent.ValidateScriptScope();
        local scope = ent.GetScriptScope();
        if(!(tankId in markers) || !("ovlclass" in scope) || !(markers[tankId] in scope))
        {
            printl("Kirin ST16 overlord marker missing: " + tankId);
            ok = false;
        }
    }

    TankSettingOption.Overlord_Tank_Limit = oldO;
    TankSettingOption.Hidden_Tank_Limit = oldH;
    TankSettingOption.Disable_All_Powers = oldDisable;
    return ok;
}

::KirinST3_LoadCustomTankById <- function(tankId)
{
    if(tankId == null || tankId == "")
        return false;
    if(tankId in CustomTankTable)
        return true;

    // Manual Kirin spawn must not depend on a stale Number_Custom_Tank_File.
    // Search every supported numbered slot, but only parse files that exist.
    for(local i = 1; i <= KirinST3_MaxCustomFiles; ++i)
    {
        local p = "evericemod/super_tanks/custom_tanks/custom_tank_" + i.tostring() + ".txt";
        local raw = null;
        try { raw = FileToString(p); }
        catch(error) { raw = null; }
        if(raw == null)
            continue;

        try { LoadSuperTankSetting(raw, "Custom", p); }
        catch(error)
        {
            printl("Kirin ST16 custom file " + i.tostring() + ": " + error);
            continue;
        }
        if(tankId in CustomTankTable)
        {
            KirinST3_SyncLists();
            return true;
        }
    }
    printl("Kirin ST16 custom id not found: " + tankId);
    return false;
}

::KirinST3_ApplyCustom <- function(ent, tankId)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(!KirinST3_EnsureReady() || ent == null || !ent.IsValid())
        return false;
    if(!(tankId in CustomTankTable)) KirinST3_ReloadConfigs();
    if(!(tankId in CustomTankTable) && !KirinST3_LoadCustomTankById(tankId))
        return false;

    local oldList = clone CustomList;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldO = TankSettingOption.Overlord_Tank_Limit;
    local hadDifficulty = ("Difficulty_Appearance" in CustomTankTable[tankId]);
    local oldDifficulty = hadDifficulty ? CustomTankTable[tankId].Difficulty_Appearance : null;
    local ok = true;

    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Overlord_Tank_Limit = 999;
    if(hadDifficulty) CustomTankTable[tankId].Difficulty_Appearance = 5;
    else CustomTankTable[tankId].Difficulty_Appearance <- 5;
    foreach(k, v in CustomList) CustomList[k] = 1;
    if(tankId in CustomList) CustomList[tankId] = 0; else CustomList[tankId] <- 0;

    KirinManualSuperTankApply = true;
    try { RandomCustomTankSkill(ent); }
    catch(error) { printl("Kirin ST3 custom apply: " + error); ok = false; }
    KirinManualSuperTankApply = false;

    if(hadDifficulty) CustomTankTable[tankId].Difficulty_Appearance = oldDifficulty;
    else delete CustomTankTable[tankId].Difficulty_Appearance;
    TankSettingOption.Overlord_Tank_Limit = oldO;
    TankSettingOption.Disable_All_Powers = oldDisable;
    if(!KirinST3_RestoreTable(CustomList, oldList)) ok = false;
    return ok;
}

::KirinST3_ApplyHidden <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(!KirinST3_EnsureReady() || ent == null || !ent.IsValid()) return false;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldHidden = TankSettingOption.Hidden_Tank_Limit;
    local ok = true;
    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Hidden_Tank_Limit = 999;
    KirinManualSuperTankApply = true;
    try { SpecialTank(ent); }
    catch(error) { printl("Kirin ST3 hidden apply: " + error); ok = false; }
    KirinManualSuperTankApply = false;
    TankSettingOption.Hidden_Tank_Limit = oldHidden;
    TankSettingOption.Disable_All_Powers = oldDisable;
    return ok;
}

::KirinST3_ApplyHiddenType <- function(ent, hiddenType)
{
    if (!::KirinSuperTankToggle.Enabled) return false;
    if(!KirinST3_EnsureReady() || ent == null || !ent.IsValid() ||
       hiddenType < 1 || hiddenType > 3)
        return false;

    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldHidden = TankSettingOption.Hidden_Tank_Limit;
    local oldManual = KirinManualSuperTankApply;
    local ok = true;

    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Hidden_Tank_Limit = 999;
    KirinManualSuperTankApply = true;
    try { SpecialTank(ent, hiddenType); }
    catch(error) { printl("Kirin ST3 hidden type apply: " + error); ok = false; }
    KirinManualSuperTankApply = oldManual;
    TankSettingOption.Hidden_Tank_Limit = oldHidden;
    TankSettingOption.Disable_All_Powers = oldDisable;

    if(!ok || ent == null || !ent.IsValid())
        return false;

    ent.ValidateScriptScope();
    local scope = ent.GetScriptScope();
    if(scope == null)
        return false;

    local markerReady = false;
    if(hiddenType == 1)
        markerReady = ("dheadtank" in scope) && ("autholive" in scope);
    else if(hiddenType == 2)
        markerReady = ("ovlclass" in scope) && ("ArcanaTank" in scope);
    else if(hiddenType == 3)
        markerReady = ("ovlclass" in scope) && ("EvericeTank" in scope);

    if(!markerReady)
        printl("Kirin ST3 hidden type marker missing: " + hiddenType.tostring());
    return markerReady;
}

::KirinST3_ApplyRandom <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(!KirinST3_EnsureReady() || ent == null || !ent.IsValid()) return false;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local ok = true;
    TankSettingOption.Disable_All_Powers = 0;
    KirinManualSuperTankApply = true;
    try { RandomTankSkill(ent); }
    catch(error) { printl("Kirin ST3 random apply: " + error); ok = false; }
    KirinManualSuperTankApply = false;
    TankSettingOption.Disable_All_Powers = oldDisable;
    return ok;
}

// v18/v19 keep the integration switch independent from original Tank Powers.
// v20 adds the deterministic Authority / Arcana / Everice manual endpoint.
KirinSuperTankBridgeVersion = 20;
