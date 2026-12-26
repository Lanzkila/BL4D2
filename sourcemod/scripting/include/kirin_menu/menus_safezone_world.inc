#pragma semicolon 1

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

int SafezoneEffectFromInfo(const char[] info)
{
    if (StrEqual(info, "electric")) return SZFX_ELECTRIC;
    if (StrEqual(info, "slow")) return SZFX_SLOW;
    if (StrEqual(info, "gravity")) return SZFX_GRAVITY_REPULSE;
    if (StrEqual(info, "weakness")) return SZFX_WEAKNESS;
    if (StrEqual(info, "damage_shield")) return SZFX_DAMAGE_SHIELD;
    if (StrEqual(info, "anti_pin")) return SZFX_ANTI_PIN;
    if (StrEqual(info, "projectile")) return SZFX_PROJECTILE_SHIELD;
    if (StrEqual(info, "reflect")) return SZFX_REFLECT_SHIELD;
    if (StrEqual(info, "cleanse")) return SZFX_CLEANSE;
    if (StrEqual(info, "recovery")) return SZFX_RECOVERY;
    if (StrEqual(info, "supply")) return SZFX_SUPPLY;
    if (StrEqual(info, "scanner")) return SZFX_THREAT_SCANNER;
    if (StrEqual(info, "boss_refuge")) return SZFX_BOSS_REFUGE;
    if (StrEqual(info, "common_refuge")) return SZFX_COMMON_REFUGE;
    if (StrEqual(info, "one_way")) return SZFX_ONE_WAY;
    if (StrEqual(info, "peace")) return SZFX_PEACE;
    if (StrEqual(info, "adaptive")) return SZFX_ADAPTIVE;
    if (StrEqual(info, "dual_ring")) return SZFX_DUAL_RING;
    if (StrEqual(info, "charge")) return SZFX_CHARGE;
    if (StrEqual(info, "rotating")) return SZFX_ROTATING;
    if (StrEqual(info, "reverse")) return SZFX_REVERSE;
    if (StrEqual(info, "rescue")) return SZFX_RESCUE_BEACON;
    if (StrEqual(info, "fall_rescue")) return SZFX_FALL_RESCUE;
    if (StrEqual(info, "quick_reload")) return SZFX_QUICK_RELOAD;
    if (StrEqual(info, "fast_revive")) return SZFX_FAST_REVIVE;
    if (StrEqual(info, "entry_armor")) return SZFX_ENTRY_ARMOR;
    if (StrEqual(info, "exit_sprint")) return SZFX_EXIT_SPRINT;
    if (StrEqual(info, "ff_guard")) return SZFX_FF_GUARD;
    if (StrEqual(info, "boundary_alarm")) return SZFX_BOUNDARY_ALARM;
    if (StrEqual(info, "healing_link")) return SZFX_HEALING_LINK;
    return 0;
}

void SafezoneToggleEffectInfo(const char[] info)
{
    int effect = SafezoneEffectFromInfo(info);
    if (effect != 0)
        SafezoneToggleExtraEffect(effect);
}

void SafezoneMenu(int client)
{
    g_iSafezoneBackOrigin[client] = 0;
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

public int Handler_SafezoneMain(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "create")) { SetZoneHere(client); SafezoneMenu(client); }
        else if (StrEqual(info, "presets")) Menu_SafezonePresets(client);
        else if (StrEqual(info, "core")) Menu_SafezoneMode(client);
        else if (StrEqual(info, "marks_random")) ShowMainMenu(client);
        else if (StrEqual(info, "effects_hub")) Menu_SafezoneEffectsHub(client);
        else if (StrEqual(info, "settings_hub")) Menu_SafezoneSettingsHub(client);
        else if (StrEqual(info, "actions_hub")) Menu_SafezoneActionsHub(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Command_SPMMain(client, 0);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_SafezoneEffectsHub(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "offensive")) Menu_SafezoneOffensive(client);
        else if (StrEqual(info, "defensive")) Menu_SafezoneDefensive(client);
        else if (StrEqual(info, "support")) Menu_SafezoneSupport(client);
        else if (StrEqual(info, "behavior")) Menu_SafezoneBehavior(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        SafezoneMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

// Back returns to the menu that opened this shared Settings/Builder submenu.
void SafezoneBackToMenuParent(int client)
{
    switch (g_iSafezoneBackOrigin[client])
    {
        case 1: Menu_SafezoneSettingsHub(client);
        case 2: Menu_SafezoneBuilder(client);
        default: SafezoneMenu(client);
    }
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

public int Handler_SafezoneSettingsHub(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));
        g_iSafezoneBackOrigin[client] = 1;
        if (StrEqual(info, "builder"))
            g_bSafezoneBuilderFromSettings[client] = true;
        if (StrEqual(info, "filters")) Menu_SafezoneFilters(client);
        else if (StrEqual(info, "geometry")) Menu_SafezoneGeometry(client);
        else if (StrEqual(info, "integrity")) Menu_SafezoneIntegrity(client);
        else if (StrEqual(info, "presentation")) Menu_SafezonePresentation(client);
        else if (StrEqual(info, "builder")) Menu_SafezoneBuilder(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        SafezoneMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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
    menu.AddItem("manual_restarea", "Manual Rest Area (Aim Prop)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SafezoneActionsHub(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "status")) Menu_SafezoneStatusWarp(client);
        else if (StrEqual(info, "clear_inf")) { ClearInfectedInsideSafezone(client); Menu_SafezoneActionsHub(client); }
        else if (StrEqual(info, "heal_inside")) { HealSurvivorsInsideSafezone(client); Menu_SafezoneActionsHub(client); }
        else if (StrEqual(info, "revive_inside")) { ReviveSurvivorsInsideSafezone(client); Menu_SafezoneActionsHub(client); }
        else if (StrEqual(info, "remove")) { RemoveSafezone(client); Menu_SafezoneActionsHub(client); }
        else if (StrEqual(info, "manual_restarea")) Menu_SafezoneManualRestArea(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        SafezoneMenu(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}


void Menu_SafezoneManualRestArea(int client)
{
    Menu menu = new Menu(Handler_SafezoneManualRestArea);
    menu.SetTitle("== Manual Rest Area ==\\nAim at a prop, then toggle it ON/OFF.");
    menu.AddItem("toggle_aim", "Toggle Aimed Prop ON/OFF");
    menu.AddItem("clear_all", "Clear All Manual Areas");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SafezoneManualRestArea(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_aim"))
        {
            KirinRestArea_ToggleAimedProp(client);
            Menu_SafezoneManualRestArea(client);
        }
        else if (StrEqual(info, "clear_all"))
        {
            KirinRestArea_ClearManual(client);
            Menu_SafezoneManualRestArea(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_SafezoneActionsHub(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

int SafezoneGetPresetCategory(int preset)
{
    if (preset == 1 || preset == 2 || preset == 3 || preset == 4 || preset == 6 || preset == 14 || preset == 54)
        return 1; // Classic Sanctuary
    if (preset == 7 || preset == 9 || preset == 13 || preset == 16 || preset == 17 || preset == 25 || preset == 35 || preset == 42)
        return 2; // Fortress / Defense
    if (preset == 12 || preset == 20 || preset == 29 || preset == 30 || preset == 32 || preset == 37 || preset == 46 || preset == 47 || preset == 53)
        return 3; // Combat / Containment
    if (preset == 11 || preset == 15 || preset == 23 || preset == 24 || preset == 26 || preset == 27 || preset == 28 || preset == 36 || preset == 38 || preset == 41)
        return 4; // Medical / Support
    if (preset == 5 || preset == 19 || preset == 31 || preset == 40 || preset == 43 || preset == 44 || preset == 45 || preset == 49 || preset == 50 || preset == 51)
        return 5; // Mobile / Route
    if (preset == 10 || preset == 21 || preset == 33 || preset == 34 || preset == 39 || preset == 55)
        return 6; // Network / Multi-Zone
    if (preset == 18 || preset == 22)
        return 7; // Objective / Mission
    if (preset == 8 || preset == 48 || preset == 52)
        return 8; // Dynamic / Adaptive
    return 0;
}

void SafezoneGetPresetCategoryName(int category, char[] output, int maxlen)
{
    switch (category)
    {
        case 1: strcopy(output, maxlen, "Classic Sanctuary");
        case 2: strcopy(output, maxlen, "Fortress / Defense");
        case 3: strcopy(output, maxlen, "Combat / Containment");
        case 4: strcopy(output, maxlen, "Medical / Support");
        case 5: strcopy(output, maxlen, "Mobile / Route");
        case 6: strcopy(output, maxlen, "Network / Multi-Zone");
        case 7: strcopy(output, maxlen, "Objective / Mission");
        case 8: strcopy(output, maxlen, "Dynamic / Adaptive");
        default: strcopy(output, maxlen, "Unknown Category");
    }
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

public int Handler_SafezonePresets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "options"))
        {
            Menu_SafezonePresetOptions(client);
        }
        else
        {
            int category = StringToInt(info);
            if (category >= 1 && category <= 8)
                Menu_SafezonePresetCategory(client, category);
            else
                Menu_SafezonePresets(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneMenu(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezonePresetOptions(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "toggle"))
        {
            SafezoneToggleSpecialPreset(client);
            Menu_SafezonePresetOptions(client);
        }
        else if (StrEqual(info, "controls"))
            Menu_SafezonePresetControls(client);
        else if (StrEqual(info, "custom"))
        {
            g_bSafezoneBuilderFromSettings[client] = false;
            g_iSafezoneBackOrigin[client] = 0;
            Menu_SafezoneBuilder(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_SafezonePresets(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_SafezonePresetCategory(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        int encoded = StringToInt(info);
        int category = encoded / 100;
        int preset = encoded - (category * 100);

        if (category >= 1 && category <= 8 && preset >= 1 && preset <= SAFEZONE_SPECIAL_MAX_PRESET && SafezoneGetPresetCategory(preset) == category)
        {
            SafezoneApplyPreset(client, preset);
            Menu_SafezonePresetCategory(client, category);
        }
        else
        {
            Menu_SafezonePresets(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_SafezonePresets(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_SafezonePresetControls(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "move"))
            SetZoneHere(client);
        else if (StrEqual(info, "guardian_rebuild") || StrEqual(info, "shrink_restart"))
            SetZoneHere(client);
        else if (StrEqual(info, "pulse_flip"))
            SafezoneForcePulseSwitch();
        else if (StrEqual(info, "twin_a"))
            SafezoneSetTwinPointHere(client, 0);
        else if (StrEqual(info, "twin_b"))
            SafezoneSetTwinPointHere(client, 1);
        else if (StrEqual(info, "twin_switch"))
            SafezoneSwitchTwinPoint(client);
        else if (StrEqual(info, "charge_reset"))
        {
            g_fSafezoneKillCharge = 0.0;
            g_fSafezoneKillChargeBoostUntil = 0.0;
        }
        else if (StrEqual(info, "relay_home"))
            SafezoneSetRelayHomeHere(client);
        else if (StrEqual(info, "relay_return"))
            SafezoneReturnRelayHome(true);
        else if (StrEqual(info, "overload_restart"))
            SafezoneRestartOverload();
        else if (g_iSafezonePreset >= 17 && g_iSafezonePreset <= SAFEZONE_SPECIAL_MAX_PRESET)
            SafezoneSpecialHandlePresetControl(client, info);

        Menu_SafezonePresetControls(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_SafezonePresetOptions(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

#define SAFEZONE_CORE_CATEGORY_MAX 6

void SafezoneCoreGetCategoryName(int category, char[] output, int maxlen)
{
    switch (category)
    {
        case 1: strcopy(output, maxlen, "Elemental / Damage");
        case 2: strcopy(output, maxlen, "Force / Control");
        case 3: strcopy(output, maxlen, "Suppression / Purge");
        case 4: strcopy(output, maxlen, "Defense / Survival");
        case 5: strcopy(output, maxlen, "Recovery / Resource");
        case 6: strcopy(output, maxlen, "Tactical / Zone");
        default: strcopy(output, maxlen, "Unknown");
    }
}

bool SafezoneCoreInCategory(int category, int mode)
{
    switch (category)
    {
        case 1: return mode == 1 || mode == 11 || mode == 12 || mode == 13 || mode == 14 || mode == 35;
        case 2: return mode == 2 || mode == 8 || mode == 9 || mode == 10 || mode == 15 || mode == 16;
        case 3: return mode == 3 || mode == 17 || mode == 18 || mode == 19 || mode == 20 || mode == 21;
        case 4: return mode == 4 || mode == 7 || mode == 23 || mode == 24 || mode == 25 || mode == 27;
        case 5: return mode == 5 || mode == 6 || mode == 22 || mode == 32 || mode == 34;
        case 6: return mode == 28 || mode == 29 || mode == 30 || mode == 31 || mode == 33;
    }
    return false;
}

bool SafezoneCoreCategoryHasActive(int category)
{
    for (int mode = 1; mode <= SAFEZONE_CORE_MAX_MODE; mode++)
    {
        if (SafezoneCoreModeValid(mode) && SafezoneCoreInCategory(category, mode) && SafezoneCoreEnabled(mode))
            return true;
    }
    return false;
}

void SafezoneCoreToggleSelection(int client, int mode)
{
    if (!SafezoneCoreModeValid(mode))
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Core ID tidak sah; pilihan tidak diubah.");
        return;
    }

    // Core toggles keep the selected preset and preserve runtime state of every
    // other enabled core. Only the core being changed is cleaned/reinitialized.
    if (mode == 0)
    {
        if (SafezoneCoreCount() > 0)
        {
            SafezoneResetCoreRuntime();
            SafezoneCoreSetSingleRaw(0);
        }
        return;
    }

    if (SafezoneCoreEnabled(mode))
    {
        SafezoneResetCoreModeRuntime(mode);
        SafezoneCoreSetEnabledRaw(mode, false);
        SafezoneCoreSyncLegacyPrimary();
        return;
    }

    if (SafezoneCoreCount() >= SAFEZONE_MULTI_CORE_MAX)
    {
        CPrintToChat(client, "{green}[SafeZone]{default} Multi Core maksimum {lightgreen}%d{default} serentak.", SAFEZONE_MULTI_CORE_MAX);
        return;
    }

    int conflict = SafezoneCoreFindConflict(mode);
    if (conflict > 0)
    {
        char picked[48], other[48];
        SafezoneGetCoreModeName(mode, picked, sizeof(picked));
        SafezoneGetCoreModeName(conflict, other, sizeof(other));
        CPrintToChat(client, "{green}[SafeZone]{default} {lightgreen}%s{default} konflik dengan {olive}%s{default}; matikan salah satu dulu.", picked, other);
        return;
    }

    SafezoneResetCoreModeRuntime(mode);
    SafezoneCoreSetEnabledRaw(mode, true);
    g_iSafezoneMode = mode;

    if (mode == 33 && IsPlayerAlive(client))
    {
        float angles[3];
        GetClientEyeAngles(client, angles);
        g_fSafezoneCoreWindYaw = angles[1];
    }
    if (mode == 3)
        g_iSafezoneExtraEffects &= ~SZFX_REVERSE;
}
void Menu_SafezoneMode(int client)
{
    Menu menu = new Menu(Handler_SafezoneMode);
    int count = SafezoneCoreCount();

    char mapShort[16], title[160];
    GetCurrentMap(mapShort, sizeof(mapShort));
    int mapCut = FindCharInString(mapShort, '_');
    if (mapCut != -1)
        mapShort[mapCut] = '\0';

    Format(
        title,
        sizeof(title),
        "== Core Effects ==\nC:%d/%d | R:%.0f | S:%s | I:%.0f/%.0f | %s",
        count,
        SAFEZONE_MULTI_CORE_MAX,
        g_fSafezoneRadius,
        g_bSafeZoneActive ? "ON" : "OFF",
        g_fSafezoneIntegrity,
        g_fSafezoneIntegrityMax,
        mapShort
    );
    menu.SetTitle(title);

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

public int Handler_SafezoneMode(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "clear"))
        {
            SafezoneCoreToggleSelection(client, 0);
            Menu_SafezoneMode(client);
            return 0;
        }

        int category = StringToInt(info);
        if (category >= 1 && category <= SAFEZONE_CORE_CATEGORY_MAX)
            Menu_SafezoneCoreCategory(client, category);
        else
            Menu_SafezoneMode(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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
    char mapShort[16], title[192];
    SafezoneCoreGetCategoryName(category, categoryName, sizeof(categoryName));

    GetCurrentMap(mapShort, sizeof(mapShort));
    int mapCut = FindCharInString(mapShort, '_');
    if (mapCut != -1)
        mapShort[mapCut] = '\0';

    Format(
        title,
        sizeof(title),
        "== %s ==\nC:%d/%d | R:%.0f | S:%s | I:%.0f/%.0f | %s",
        categoryName,
        count,
        SAFEZONE_MULTI_CORE_MAX,
        g_fSafezoneRadius,
        g_bSafeZoneActive ? "ON" : "OFF",
        g_fSafezoneIntegrity,
        g_fSafezoneIntegrityMax,
        mapShort
    );
    menu.SetTitle(title);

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

public int Handler_SafezoneCoreCategory(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16], parts[2][8];
        menu.GetItem(item, info, sizeof(info));
        int pieces = ExplodeString(info, ":", parts, sizeof(parts), sizeof(parts[]));
        if (pieces == 2)
        {
            int category = StringToInt(parts[0]);
            int mode = StringToInt(parts[1]);
            if (category >= 1 && category <= SAFEZONE_CORE_CATEGORY_MAX && SafezoneCoreInCategory(category, mode))
            {
                SafezoneCoreToggleSelection(client, mode);
                Menu_SafezoneCoreCategory(client, category);
                return 0;
            }
        }
        Menu_SafezoneMode(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_SafezoneMode(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_SafezoneOffensive(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32]; menu.GetItem(item, info, sizeof(info));
        SafezoneToggleEffectInfo(info);
        Menu_SafezoneOffensive(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneDefensive(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32]; menu.GetItem(item, info, sizeof(info));
        SafezoneToggleEffectInfo(info);
        Menu_SafezoneDefensive(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneSupport(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32]; menu.GetItem(item, info, sizeof(info));
        SafezoneToggleEffectInfo(info);
        Menu_SafezoneSupport(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneBehavior(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "mobile"))
        {
            g_iSafezoneFollowUserId = g_iSafezoneFollowUserId == 0 ? GetClientUserId(client) : 0;
            SafezoneMarkCustom();
        }
        else SafezoneToggleEffectInfo(info);
        Menu_SafezoneBehavior(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneFilters(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "common")) g_bSafezoneTargetCommon = !g_bSafezoneTargetCommon;
        else if (StrEqual(info, "special")) g_bSafezoneTargetSpecial = !g_bSafezoneTargetSpecial;
        else if (StrEqual(info, "boss")) g_bSafezoneTargetBoss = !g_bSafezoneTargetBoss;
        else if (StrEqual(info, "projectile")) g_bSafezoneTargetProjectile = !g_bSafezoneTargetProjectile;
        SafezoneMarkCustom();
        Menu_SafezoneFilters(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneGeometry(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "radius")) Menu_SafezoneRadius(client);
        else if (StrEqual(info, "height")) Menu_SafezoneHeight(client);
        else if (StrEqual(info, "duration")) Menu_SafezoneDuration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneRadius(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSafezoneRadius = StringToFloat(info);
        SafezoneMarkCustom();
        Menu_SafezoneRadius(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SafezoneGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneHeight(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSafezoneHeight = StringToFloat(info);
        SafezoneMarkCustom();
        Menu_SafezoneHeight(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SafezoneGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneDuration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSafezoneDuration = StringToFloat(info);
        SafezoneRefreshExpiry();
        SafezoneMarkCustom();
        Menu_SafezoneDuration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SafezoneGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneIntegrity(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "regen")) g_bSafezoneAutoRegen = !g_bSafezoneAutoRegen;
        else if (StrEqual(info, "restore"))
        {
            g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
            g_bSafezoneCollapsed = false;
        }
        else
        {
            g_fSafezoneIntegrityMax = StringToFloat(info);
            g_fSafezoneIntegrity = g_fSafezoneIntegrityMax;
            g_bSafezoneCollapsed = false;
        }
        SafezoneMarkCustom();
        Menu_SafezoneIntegrity(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

// This table mirrors the 0..19 options in authoritative ADL4D2 Single.
// Do not regress to the older ADL4D2 modular copy that stopped at style 10.
void SafezoneGetVisualStyleName(int style, char[] output, int maxlen)
{
    switch (style)
    {
        case 0: strcopy(output, maxlen, "OFF");
        case 1: strcopy(output, maxlen, "Ring");
        case 2: strcopy(output, maxlen, "Dome");
        case 3: strcopy(output, maxlen, "Pulse Ring");
        case 4: strcopy(output, maxlen, "Double Ring");
        case 5: strcopy(output, maxlen, "Triple Ring");
        case 6: strcopy(output, maxlen, "Vertical Beam");
        case 7: strcopy(output, maxlen, "Rotating Ring");
        case 8: strcopy(output, maxlen, "Shockwave");
        case 9: strcopy(output, maxlen, "Grid Dome");
        case 10: strcopy(output, maxlen, "Invisible");
        case 11: strcopy(output, maxlen, "Triangle");
        case 12: strcopy(output, maxlen, "Square");
        case 13: strcopy(output, maxlen, "Pentagon");
        case 14: strcopy(output, maxlen, "Hexagon");
        case 15: strcopy(output, maxlen, "Heptagon");
        case 16: strcopy(output, maxlen, "Octagon");
        case 17: strcopy(output, maxlen, "Decagon");
        case 18: strcopy(output, maxlen, "Star");
        case 19: strcopy(output, maxlen, "Firework (Upward)");
        case 20: strcopy(output, maxlen, "Rest Area Firework");
        default: strcopy(output, maxlen, "Ring");
    }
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

public int Handler_SafezonePresentation(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "visual"))
        {
            Menu_SafezoneVisualStyles(client);
            return 0;
        }
        else if (StrEqual(info, "sound")) g_bSafezoneSound = !g_bSafezoneSound;
        else if (StrEqual(info, "chat")) g_bSafezoneChat = !g_bSafezoneChat;
        SafezoneMarkCustom();
        Menu_SafezonePresentation(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) SafezoneBackToMenuParent(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_SafezoneVisualStyles(int client)
{
    Menu menu = new Menu(Handler_SafezoneVisualStyles);
    menu.SetTitle("== Safezone Visual ==");
    char info[8], label[64], name[48];
    for (int style = 0; style <= KIRIN_SAFEZONE_VISUAL_MAX; style++)
    {
        IntToString(style, info, sizeof(info));
        SafezoneGetVisualStyleName(style, name, sizeof(name));
        Format(label, sizeof(label), "%s%s", g_iSafezoneVisualStyle == style ? "[X] " : "", name);
        menu.AddItem(info, label);
    }
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SafezoneVisualStyles(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int style = StringToInt(info);
        if (style >= 0 && style <= KIRIN_SAFEZONE_VISUAL_MAX)
        {
            if (style != g_iSafezoneVisualStyle || (style != 19 && style != 20))
                SafezoneClearFireworks();
            g_iSafezoneVisualStyle = style;
        }
        SafezoneMarkCustom();
        Menu_SafezoneVisualStyles(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_SafezonePresentation(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_SafezoneBuilder(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        g_iSafezoneBackOrigin[client] = 2;
        if (StrEqual(info, "blank")) { SafezoneResetCustomSettings(); Menu_SafezoneBuilder(client); }
        else if (StrEqual(info, "activate")) { SetZoneHere(client); Menu_SafezoneBuilder(client); }
        else if (StrEqual(info, "core")) Menu_SafezoneMode(client);
        else if (StrEqual(info, "offensive")) Menu_SafezoneOffensive(client);
        else if (StrEqual(info, "defensive")) Menu_SafezoneDefensive(client);
        else if (StrEqual(info, "support")) Menu_SafezoneSupport(client);
        else if (StrEqual(info, "behavior")) Menu_SafezoneBehavior(client);
        else if (StrEqual(info, "filters")) Menu_SafezoneFilters(client);
        else if (StrEqual(info, "geometry")) Menu_SafezoneGeometry(client);
        else if (StrEqual(info, "integrity")) Menu_SafezoneIntegrity(client);
        else if (StrEqual(info, "presentation")) Menu_SafezonePresentation(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        if (g_bSafezoneBuilderFromSettings[client])
        {
            g_iSafezoneBackOrigin[client] = 1;
            Menu_SafezoneSettingsHub(client);
        }
        else
        {
            g_iSafezoneBackOrigin[client] = 0;
            Menu_SafezonePresets(client);
        }
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SafezoneStatusWarp(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "info")) ShowSafezoneInfo(client);
        else if (StrEqual(info, "warp")) WarpToSafezone(client);
        else if (StrEqual(info, "warp_all")) WarpAllSurvivorsToSafezone(client);
        Menu_SafezoneStatusWarp(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SafezoneActionsHub(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

// -----------------------------------------------------------------------------
// 08. WORLD EVENTS
// -----------------------------------------------------------------------------

bool KirinWeather_IsLoaded()
{
    return
        KirinExternal_CommandReady("sm_stormstart") ||
        KirinExternal_CommandReady("sm_stormstop") ||
        KirinExternal_CommandReady("sm_stormrefresh") ||
        KirinExternal_CommandReady("sm_stormreset") ||
        KirinExternal_CommandReady("sm_lightning") ||
        KirinExternal_CommandReady("sm_stormpreset") ||
        KirinExternal_CommandReady("sm_stormconfig") ||
        KirinExternal_CommandReady("sm_stormset");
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
    // Sementara dimatikan: Mic Stand readiness.
    // bool micReady = KirinExternal_CommandReady("sm_mic") || KirinExternal_CommandReady("sm_micstand");
    // Sementara dimatikan: Christmas Tree readiness.
    // bool giftTreeReady = KirinExternal_CommandReady("sm_tree_spawn") || KirinExternal_CommandReady("sm_tree_save");
    // Sementara dimatikan: Airstrike readiness.
    // bool airstrikeReady = KirinExternal_CommandReady("sm_strike") || KirinExternal_CommandReady("sm_strikes") || KirinExternal_CommandReady("sm_strike_triggers");
    // Sementara dimatikan: Strongman readiness.
    // bool strongmanReady = KirinExternal_CommandReady("sm_strong") || KirinExternal_CommandReady("sm_strongman");
    // Sementara dimatikan: Mustachio readiness.
    // bool mustachioReady = KirinExternal_CommandReady("sm_must") || KirinExternal_CommandReady("sm_mustachio");
    // Sementara dimatikan: Weather readiness.
    // bool weatherReady = KirinWeather_IsLoaded();

    menu.AddItem("everice_cnc", "CnC Superweapons", cncReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("bridge", "Bridge Destruction", crashReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("gas", "Gas Station", crashReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("plane", "Plane Crash", crashReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    // Sementara dimatikan: Mic Stand.
    // menu.AddItem("mic_manager", micReady ? "Mic Stand" : "Mic Stand [MISSING]", micReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    // Sementara dimatikan: Christmas Tree.
    // menu.AddItem("gift_tree", giftTreeReady ? "Christmas Tree" : "Christmas Tree [MISSING]", giftTreeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    // Sementara dimatikan: Airstrike.
    // menu.AddItem("airstrike", airstrikeReady ? "Airstrike" : "Airstrike [MISSING]", airstrikeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("flare", "Flare", fireFlareReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("barricade", barricadeReady ? "Barricade" : "Barricade [MISSING]", barricadeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("lamp", "Lamp", lampReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("locker", "Footlocker");
    menu.AddItem("barrel", "Barrel");
    // Sementara dimatikan: Weather Control.
    // menu.AddItem("storm", weatherReady ? "Weather Control" : "Weather Control [MISSING]", weatherReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("anomaly", "Anomaly");
    // Sementara dimatikan: Strongman.
    // menu.AddItem("strongman", strongmanReady ? "Strongman" : "Strongman [MISSING]", strongmanReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    // Sementara dimatikan: Mustachio.
    // menu.AddItem("mustachio", mustachioReady ? "Mustachio" : "Mustachio [MISSING]", mustachioReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("closet", closetReady ? "Rescue Closet" : "Rescue Closet [MISSING]", closetReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_WorldEvents(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "everice_cnc"))
        {
            if (EvericeCnC_IsLoaded())
                Menu_EvericeCnCWeapons(client);
            else
            {
                EvericeCnC_PrintIntegrationStatus(client);
                Menu_WorldEvents(client);
            }
            return 0;
        }
        if (StrEqual(info, "bridge") || StrEqual(info, "gas") || StrEqual(info, "plane"))
        {
            if (!KirinCrash_IsLoaded())
            {
                KirinCrash_PrintIntegrationStatus(client);
                Menu_WorldEvents(client);
            }
            else if (StrEqual(info, "bridge")) Menu_BridgeControl(client);
            else if (StrEqual(info, "gas")) Menu_GasControl(client);
            else Menu_PlaneControl(client);
        }
        else if (StrEqual(info, "flare"))
        {
            if (KirinExternal_CommandReady("sm_flare"))
                Menu_FlareManager(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Flare plugin tidak dijumpai / belum load.");
                Menu_WorldEvents(client);
            }
        }
        else if (StrEqual(info, "barricade"))
        {
            if (KirinExternal_CommandReady("sm_barricade_add")) Menu_BarricadeControl(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Barricades plugin: {red}MISSING");
                Menu_WorldEvents(client);
            }
        }
        else if (StrEqual(info, "lamp"))
        {
            if (KirinExternal_NativeReady("Lamp_ShowMenu"))
                Lamp_ShowMenu(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Lamp.sp tidak dijumpai / belum load.");
                Menu_WorldEvents(client);
            }
        }
    // SEMENTARA DIMATIKAN: Mic Stand handler
    //         else if (StrEqual(info, "mic_manager")) Menu_MicManager(client);
    // SEMENTARA DIMATIKAN: Christmas Tree handler
    //         else if (StrEqual(info, "gift_tree")) Menu_GiftTreeManager(client);
    // SEMENTARA DIMATIKAN: Airstrike handler
    //         else if (StrEqual(info, "airstrike")) Menu_AirstrikeManager(client);
        else if (StrEqual(info, "locker")) Menu_LockerManager(client);
        else if (StrEqual(info, "barrel")) Menu_BarrelManager(client);
    // SEMENTARA DIMATIKAN: Weather Control handler
    //         else if (StrEqual(info, "storm"))
    //         {
    //             if (KirinWeather_IsLoaded())
    //                 Menu_StormHub(client);
    //             else
    //             {
    //                 CPrintToChat(client, "{olive}[Weather]{default} Weather Control addon/commands {red}MISSING{default}.");
    //                 Menu_WorldEvents(client);
    //             }
    //         }
        else if (StrEqual(info, "anomaly")) Menu_AnomalyControl(client);
    // SEMENTARA DIMATIKAN: Strongman handler
    //         else if (StrEqual(info, "strongman")) Menu_StrongmanManager(client);
    // SEMENTARA DIMATIKAN: Mustachio handler
    //         else if (StrEqual(info, "mustachio")) Menu_MustachioManager(client);
        else if (StrEqual(info, "closet"))
        {
            if (KirinExternal_CommandReady("sm_closet")) Menu_ClosetControl(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Rescue Closet plugin: {red}MISSING");
                Menu_WorldEvents(client);
            }
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}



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

public int Handler_AirstrikeManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "original"))
        {
            if (KirinExternal_CommandReady("sm_strike"))
                FakeClientCommand(client, "sm_strike");
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Airstrike core command {red}sm_strike{default}: MISSING");
                Menu_AirstrikeManager(client);
            }
        }
        else if (StrEqual(info, "my_aim") || StrEqual(info, "my_pos"))
        {
            if (KirinExternal_CommandReady("sm_strikes"))
            {
                int type = StrEqual(info, "my_aim") ? 1 : 2;
                FakeClientCommand(client, "sm_strikes #%d %d", GetClientUserId(client), type);
                Menu_AirstrikeManager(client);
            }
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Airstrike core command {red}sm_strikes{default}: MISSING");
                Menu_AirstrikeManager(client);
            }
        }
        else if (StrEqual(info, "player"))
        {
            Menu_AirstrikeTargets(client);
        }
        else if (StrEqual(info, "triggers"))
        {
            if (KirinExternal_CommandReady("sm_strike_triggers"))
                FakeClientCommand(client, "sm_strike_triggers");
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} l4d2_airstrike.triggers module: {red}MISSING");
                Menu_AirstrikeManager(client);
            }
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_AirstrikeTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        int userid = StringToInt(info);
        int target = GetClientOfUserId(userid);

        if (!KirinExternal_CommandReady("sm_strikes"))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Airstrike core command {red}sm_strikes{default}: MISSING");
            Menu_AirstrikeManager(client);
        }
        else if (target <= 0 || !IsClientInGame(target) || !IsPlayerAlive(target))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Target sudah tidak tersedia / tidak hidup.");
            Menu_AirstrikeTargets(client);
        }
        else
        {
            g_iKirinAirstrikeTargetUserId[client] = userid;
            Menu_AirstrikeTargetMode(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_AirstrikeManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_AirstrikeTargetMode(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        g_iKirinAirstrikeTargetType[client] = StringToInt(info);
        Menu_AirstrikeAmount(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_AirstrikeTargets(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_AirstrikeAmount(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));

        int userid = g_iKirinAirstrikeTargetUserId[client];
        int type = g_iKirinAirstrikeTargetType[client];
        int amount = StringToInt(info);
        int target = GetClientOfUserId(userid);

        if (!KirinExternal_CommandReady("sm_strikes"))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Airstrike core command {red}sm_strikes{default}: MISSING");
            Menu_AirstrikeManager(client);
        }
        else if (target <= 0 || !IsClientInGame(target) || !IsPlayerAlive(target))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Target sudah tidak tersedia / tidak hidup.");
            Menu_AirstrikeTargets(client);
        }
        else
        {
            FakeClientCommand(client, "sm_strikes #%d %d %d", userid, type, amount);
            CPrintToChat(client, "{olive}[Kirin]{default} Airstrike dihantar ke {lightgreen}%N{default} x%d.", target, amount);
            Menu_AirstrikeAmount(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_AirstrikeTargetMode(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_MicManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[64];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "attach"))
        {
            Menu_MicTargets(client);
        }
        else if (KirinExternal_CommandReady(info))
        {
            FakeClientCommand(client, "%s", info);
            Menu_MicManager(client);
        }
        else
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Mic command {red}%s{default} tidak dijumpai / belum load.", info);
            Menu_MicManager(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_MicTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        int userid = StringToInt(info);
        int target = GetClientOfUserId(userid);

        if (!KirinExternal_CommandReady("sm_mic"))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Mic plugin: {red}MISSING");
            Menu_MicManager(client);
        }
        else if (target <= 0 || !IsClientInGame(target))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Player sudah tidak tersedia.");
            Menu_MicTargets(client);
        }
        else
        {
            FakeClientCommand(client, "sm_mic #%d", userid);
            Menu_MicTargets(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MicManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_HealthCabinetManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[64];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "save"))
        {
            Menu_HealthCabinetSavePresets(client);
        }
        else if (StrEqual(info, "tele"))
        {
            Menu_HealthCabinetTeleport(client);
        }
        else if (KirinExternal_CommandReady(info))
        {
            FakeClientCommand(client, "%s", info);
            Menu_HealthCabinetManager(client);
        }
        else
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Cabinet command {red}%s{default} tidak dijumpai / belum load.", info);
            Menu_HealthCabinetManager(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_HealthCabinetSavePresets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[64];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "custom"))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Custom: {lightgreen}sm_cabinetsave <first> <pills> <adren> <defib>");
            Menu_HealthCabinetSavePresets(client);
        }
        else if (KirinExternal_CommandReady("sm_cabinetsave"))
        {
            FakeClientCommand(client, "%s", info);
            Menu_HealthCabinetManager(client);
        }
        else
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Health Cabinet plugin: {red}MISSING");
            Menu_Guns(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_HealthCabinetManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_HealthCabinetTeleport(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (KirinExternal_CommandReady("sm_cabinettele"))
        {
            FakeClientCommand(client, "sm_cabinettele %s", info);
            Menu_HealthCabinetTeleport(client);
        }
        else
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Health Cabinet plugin: {red}MISSING");
            Menu_Guns(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_HealthCabinetManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_GiftTreeManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[64];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "spawn"))
        {
            Menu_GiftTreeType(client, false);
        }
        else if (StrEqual(info, "save"))
        {
            Menu_GiftTreeType(client, true);
        }
        else if (StrEqual(info, "tele"))
        {
            Menu_GiftTreeTeleport(client);
        }
        else if (KirinExternal_CommandReady(info))
        {
            FakeClientCommand(client, "%s", info);
            Menu_GiftTreeManager(client);
        }
        else
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Gift/Tree command {red}%s{default} tidak dijumpai / belum load.", info);
            Menu_GiftTreeManager(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_GiftTreeType(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[64];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        bool save = StrContains(info, "sm_tree_save") == 0;
        char command[32];
        strcopy(command, sizeof(command), save ? "sm_tree_save" : "sm_tree_spawn");

        if (KirinExternal_CommandReady(command))
        {
            FakeClientCommand(client, "%s", info);
            Menu_GiftTreeManager(client);
        }
        else
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Gift/Tree plugin: {red}MISSING");
            Menu_WorldEvents(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_GiftTreeManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_GiftTreeTeleport(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (KirinExternal_CommandReady("sm_tree_tele"))
        {
            FakeClientCommand(client, "sm_tree_tele %s", info);
            Menu_GiftTreeTeleport(client);
        }
        else
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Gift/Tree plugin: {red}MISSING");
            Menu_WorldEvents(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_GiftTreeManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_BriGasPla(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char command[32], buffer[64];
        menu.GetItem(item, command, sizeof(command));
        
        ClientCommand(client, "play buttons/button14");
        
        Format(buffer, sizeof(buffer), "say %s", command);
        FakeClientCommand(client, buffer);
        
        // STAY LOGIC: Cek keyword dalam command untuk buka balik menu yang betul
        if (StrContains(command, "bridge") != -1 || StrContains(command, "bd_") != -1) {
            Menu_BridgeControl(client);
        }
        else if (StrContains(command, "gas") != -1 || StrContains(command, "gs_") != -1) {
            Menu_GasControl(client);
        }
        else if (StrContains(command, "plane") != -1 || StrContains(command, "pc_") != -1) {
            Menu_PlaneControl(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client); // Patah balik ke VSLU Hub
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GunCabinetManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "spawn_original"))
        {
            if (KirinExternal_NativeReady("GunCabinet_ShowMenu"))
            {
                GunCabinet_ShowMenu(client);
            }
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Gun Cabinet.sp tidak dijumpai / belum load.");
                Menu_GunCabinetManager(client);
            }
        }
        else
        {
            // Kekalkan command original Gun Cabinet untuk fungsi pengurusan lain.
            FakeClientCommand(client, "%s", info);

            // Angle/Position membuka submenu ORIGINAL Gun Cabinet.
            // Jangan timpa submenu itu dengan menu Kirin.
            if (!StrEqual(info, "sm_gun_cabinet_ang") && !StrEqual(info, "sm_gun_cabinet_pos"))
            {
                // Aksi satu-langkah (delete/clear/glow/list/reload) kekalkan menu ini terbuka.
                Menu_GunCabinetManager(client);
            }
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_FlareGunManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "flare_type"))
        {
            Menu_FlareGunType(client);
            return 0;
        }

        Menu_FlareGunManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_FlareGunType(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "open_original"))
        {
            if (KirinExternal_NativeReady("FlareGun_ShowMenu"))
            {
                if (!FlareGun_ShowMenu(client))
                {
                    CPrintToChat(client, "{olive}[Kirin]{default} Flare Gun menu tidak tersedia untuk pemain ini.");
                    Menu_FlareGunType(client);
                }
            }
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Flare Gun.sp tidak dijumpai / belum load.");
                Menu_FlareGunType(client);
            }
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_FlareGunManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_FlareManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "spawn"))
            Menu_FlareActionColor(client, "spawn", 0);
        else if (StrEqual(info, "self"))
            Menu_FlareActionColor(client, "self", 0);
        else if (StrEqual(info, "client"))
            Menu_FlareTarget(client, true);
        else if (StrEqual(info, "ground"))
            Menu_FlareTarget(client, false);
        else if (StrEqual(info, "save"))
            Menu_FlareActionColor(client, "save", 0);
        else if (StrEqual(info, "set"))
            Menu_FlareActionColor(client, "set", 0);
        else if (StrEqual(info, "glow"))
        {
            FakeClientCommand(client, "sm_flareglow");
            Menu_FlareManager(client);
        }
        else if (StrEqual(info, "list"))
        {
            FakeClientCommand(client, "sm_flarelist");
            Menu_FlareManager(client);
        }
        else if (StrEqual(info, "del"))
        {
            FakeClientCommand(client, "sm_flaredel");
            Menu_FlareManager(client);
        }
        else if (StrEqual(info, "clear"))
        {
            FakeClientCommand(client, "sm_flareclear");
            Menu_FlareManager(client);
        }
        else if (StrEqual(info, "wipe"))
        {
            FakeClientCommand(client, "sm_flarewipe");
            Menu_FlareManager(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_FlareTarget(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32], parts[2][16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "none"))
            return 0;

        if (ExplodeString(info, ":", parts, sizeof(parts), sizeof(parts[])) != 2)
        {
            Menu_FlareManager(client);
            return 0;
        }

        int userid = StringToInt(parts[1]);
        int target = GetClientOfUserId(userid);
        if (target <= 0 || !IsClientInGame(target))
        {
            CPrintToChat(client, "{olive}[Flare]{default} Player sudah tidak tersedia.");
            Menu_FlareTarget(client, StrEqual(parts[0], "attach"));
            return 0;
        }

        ClientCommand(client, "play buttons/button14");
        Menu_FlareActionColor(client, parts[0], userid);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_FlareManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

bool KirinFlare_GetPresetRGB(const char[] color, char[] rgb, int maxlen)
{
    if (StrEqual(color, "red"))
        strcopy(rgb, maxlen, "255 0 0");
    else if (StrEqual(color, "green"))
        strcopy(rgb, maxlen, "0 255 0");
    else if (StrEqual(color, "blue"))
        strcopy(rgb, maxlen, "0 0 255");
    else if (StrEqual(color, "purple"))
        strcopy(rgb, maxlen, "255 0 255");
    else if (StrEqual(color, "orange"))
        strcopy(rgb, maxlen, "255 128 0");
    else if (StrEqual(color, "yellow"))
        strcopy(rgb, maxlen, "255 255 0");
    else if (StrEqual(color, "white"))
        strcopy(rgb, maxlen, "255 255 255");
    else
        return false;

    return true;
}

void KirinFlare_PrintCustomRGBHelp(int client, const char[] mode, int userid)
{
    if (StrEqual(mode, "spawn"))
        CPrintToChat(client, "{olive}[Flare]{default} Custom RGB: {lightgreen}!flare <R> <G> <B>{default}");
    else if (StrEqual(mode, "self"))
        CPrintToChat(client, "{olive}[Flare]{default} Custom RGB: {lightgreen}!flareme <R> <G> <B>{default}");
    else if (StrEqual(mode, "save"))
        CPrintToChat(client, "{olive}[Flare]{default} Custom RGB: {lightgreen}!flaresave <R> <G> <B>{default}");
    else if (StrEqual(mode, "set"))
        CPrintToChat(client, "{olive}[Flare]{default} Custom RGB: {lightgreen}!flareset <R> <G> <B>{default}");
    else if (StrEqual(mode, "attach"))
    {
        int target = GetClientOfUserId(userid);
        if (target > 0 && IsClientInGame(target))
            CPrintToChat(client, "{olive}[Flare]{default} Custom RGB: {lightgreen}!flareclient #%d <R> <G> <B>{default}", userid);
    }
    else if (StrEqual(mode, "ground"))
    {
        int target = GetClientOfUserId(userid);
        if (target > 0 && IsClientInGame(target))
            CPrintToChat(client, "{olive}[Flare]{default} Custom RGB: {lightgreen}!flareground #%d <R> <G> <B>{default}", userid);
    }
}

public int Handler_FlareActionColor(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64], parts[3][24];
        menu.GetItem(item, info, sizeof(info));
        if (ExplodeString(info, "|", parts, sizeof(parts), sizeof(parts[])) != 3)
        {
            Menu_FlareManager(client);
            return 0;
        }

        int userid = StringToInt(parts[1]);
        bool targetMode = StrEqual(parts[0], "attach") || StrEqual(parts[0], "ground");

        if (targetMode)
        {
            int target = GetClientOfUserId(userid);
            if (target <= 0 || !IsClientInGame(target))
            {
                CPrintToChat(client, "{olive}[Flare]{default} Player sudah tidak tersedia.");
                Menu_FlareTarget(client, StrEqual(parts[0], "attach"));
                return 0;
            }
        }

        ClientCommand(client, "play buttons/button14");

        if (StrEqual(parts[2], "custom"))
        {
            KirinFlare_PrintCustomRGBHelp(client, parts[0], userid);
            Menu_FlareActionColor(client, parts[0], userid);
            return 0;
        }

        // Normal Flare commands accept color names directly, same style as Flashlight.
        if (StrEqual(parts[0], "spawn"))
        {
            FakeClientCommand(client, "sm_flare %s", parts[2]);
        }
        else if (StrEqual(parts[0], "self"))
        {
            FakeClientCommand(client, "sm_flareme %s", parts[2]);
        }
        else if (StrEqual(parts[0], "attach"))
        {
            FakeClientCommand(client, "sm_flareclient #%d %s", userid, parts[2]);
        }
        else if (StrEqual(parts[0], "ground"))
        {
            FakeClientCommand(client, "sm_flareground #%d %s", userid, parts[2]);
        }
        // Saved-map flare commands only accept explicit RGB values.
        else if (StrEqual(parts[0], "save") || StrEqual(parts[0], "set"))
        {
            char rgb[32];
            if (!KirinFlare_GetPresetRGB(parts[2], rgb, sizeof(rgb)))
            {
                Menu_FlareActionColor(client, parts[0], userid);
                return 0;
            }

            if (StrEqual(parts[0], "save"))
                FakeClientCommand(client, "sm_flaresave %s", rgb);
            else
                FakeClientCommand(client, "sm_flareset %s", rgb);
        }

        // Stay on the same color submenu, like Flashlight color presets.
        Menu_FlareActionColor(client, parts[0], userid);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        // Target color -> target list -> Flare Manager.
        // Self/spawn/save/set color -> Flare Manager.
        // The menu item itself contains the mode, but Cancel has no selected item;
        // infer parent from title text is unreliable. Store parent by reading a hidden
        // disabled marker is unnecessary, so rebuild from the menu title.
        char title[160];
        menu.GetTitle(title, sizeof(title));

        if (StrContains(title, "Attach Flare: Color") != -1)
            Menu_FlareTarget(client, true);
        else if (StrContains(title, "Ground Flare: Color") != -1)
            Menu_FlareTarget(client, false);
        else
            Menu_FlareManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_Barricade(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        
        if (StrEqual(info, "add_s_break")) {
            FakeClientCommand(client, "sm_barricade_add -1");
            CPrintToChat(client, "{green}[BARRICADE]{default} Added: {lightgreen}Small Breakable");
        }
        else if (StrEqual(info, "add_l_break")) {
            FakeClientCommand(client, "sm_barricade_add -2");
            CPrintToChat(client, "{green}[BARRICADE]{default} Added: {lightgreen}Large Breakable");
        }
        else if (StrEqual(info, "add_s_plank")) {
            FakeClientCommand(client, "sm_barricade_add 1");
            CPrintToChat(client, "{green}[BARRICADE]{default} Added: {lightgreen}Small Planks");
        }
        else if (StrEqual(info, "add_l_plank")) {
            FakeClientCommand(client, "sm_barricade_add 2");
            CPrintToChat(client, "{green}[BARRICADE]{default} Added: {lightgreen}Large Planks");
        }
        else if (StrEqual(info, "del")) {
            FakeClientCommand(client, "sm_barricade_del");
            CPrintToChat(client, "{green}[BARRICADE]{default} Deleted: {lightgreen}Nearby Barricade");
        }
        else if (StrEqual(info, "glow_d")) {
            // FakeClientCommand(client, "sm_doors_glow"); // Legacy glow command
            FakeClientCommand(client, "sm_barricade_doors_glow");
            CPrintToChat(client, "{green}[BARRICADE]{default} Toggled: {lightgreen}Doors Glow");
        }
        else if (StrEqual(info, "glow_w")) {
            // FakeClientCommand(client, "sm_winds_glow"); // Legacy glow command
            FakeClientCommand(client, "sm_barricade_windows_glow");
            CPrintToChat(client, "{green}[BARRICADE]{default} Toggled: {lightgreen}Windows Glow");
        }
        else if (StrEqual(info, "glow_wa")) {
            // FakeClientCommand(client, "sm_walls_glow"); // Legacy glow command
            FakeClientCommand(client, "sm_barricade_walls_glow");
            CPrintToChat(client, "{green}[BARRICADE]{default} Toggled: {lightgreen}Walls Glow");
        }
        
        // Buka semula menu supaya boleh sambung kerja
        Menu_BarricadeControl(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_LockerManager(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        // Terus gunakan info sebagai command
        FakeClientCommand(client, "say %s", info);
        
        // Print feedback ke chat
        CPrintToChat(client, "{olive}[LOCKER]{default} Executed: {lightgreen}%s", info);
        
        // Buka balik menu supaya senang nak spawn banyak kali
        Menu_LockerManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_BotsManager(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "kirin")) Menu_BotsKirinCommands(client);
        else if (StrEqual(info, "movement")) Menu_BotsMovement(client);
        else if (StrEqual(info, "items")) Menu_BotsItems(client);
        else if (StrEqual(info, "combat")) Menu_BotsCombat(client);
        else if (StrEqual(info, "orders")) Menu_BotsOrdersAI(client);
        else if (StrEqual(info, "admin")) Menu_BotsAdminDebug(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_SurvivorBotManagement(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_BotsMovement(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        strcopy(g_sSelectedBotCmd, sizeof(g_sSelectedBotCmd), info);
        g_iKirinBotTargetMenuParent[client] = 1;
        Menu_BotTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_BotsItems(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        strcopy(g_sSelectedBotCmd, sizeof(g_sSelectedBotCmd), info);
        g_iKirinBotTargetMenuParent[client] = 2;
        Menu_BotTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_BotsCombat(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        strcopy(g_sSelectedBotCmd, sizeof(g_sSelectedBotCmd), info);
        g_iKirinBotTargetMenuParent[client] = 3;
        Menu_BotTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

void Menu_BotsOrdersAI(int client) {
    Menu menu = new Menu(Handler_BotsOrdersAI);
    menu.SetTitle("== Left4Bots: Orders & AI ==");

    menu.AddItem("cancel_menu", "Cancel Orders");
    menu.AddItem("auto_menu", "AI Automation");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_BotsOrdersAI(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "cancel_menu")) Menu_CancelSwitchSelection(client);
        else if (StrEqual(info, "auto_menu")) Menu_AutoSwitchSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

void Menu_BotsAdminDebug(int client) {
    Menu menu = new Menu(Handler_BotsAdminDebug);
    menu.SetTitle("== Left4Bots: Admin / Debug ==");

    menu.AddItem("admin_menu", "Admin Commands");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_BotsAdminDebug(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "admin_menu")) Menu_AdminCmdSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}


// ============================================================================
// LEFT4BOTS2 MANAGER - KIRIN COMMAND MENU (README v3.0.0)
// Commands are grouped to mirror KIRIN_L4B2_COMMANDS_README.txt.
// Commands requiring arbitrary text/setting/player/zone input show chat syntax
// instead of inventing a parameter. All executable commands keep the original
// Left4Bots source format: bot / bots / survivor name + command.
// ============================================================================

void KirinL4B2_StartCommand(int client, const char[] command)
{
    strcopy(g_sSelectedBotCmd, sizeof(g_sSelectedBotCmd), command);
    Menu_BotTargetSelection(client);
}

void KirinL4B2_ShowManualSyntax(int client, const char[] packed)
{
    char syntax[128];
    strcopy(syntax, sizeof(syntax), packed);
    ReplaceString(syntax, sizeof(syntax), "manual|", "", false);

    CPrintToChat(client,
        "{olive}[KIRIN L4B2]{default} Type in chat: {lightgreen}bots %s",
        syntax);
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

public int Handler_BotsKirinCommands(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "system")) Menu_BotsKirinSystem(client);
        else if (StrEqual(info, "squad")) Menu_BotsKirinSquad(client);
        else if (StrEqual(info, "combat")) Menu_BotsKirinCombat(client);
        else if (StrEqual(info, "itemnav")) Menu_BotsKirinItemNav(client);
        else if (StrEqual(info, "tactics")) Menu_BotsKirinTactics(client);
        else if (StrEqual(info, "operations")) Menu_BotsKirinOperations(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

public int Handler_BotsKirinCommandList(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[128];
        menu.GetItem(item, info, sizeof(info));

        if (StrContains(info, "manual|", false) == 0)
        {
            KirinL4B2_ShowManualSyntax(client, info);
            KirinBotTargetReturn(client);
        }
        else
        {
            KirinL4B2_StartCommand(client, info);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_BotsKirinCommands(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

void Menu_BotsKirinSystem(int client)
{
    g_iKirinBotTargetMenuParent[client] = 4;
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
    g_iKirinBotTargetMenuParent[client] = 5;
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
    g_iKirinBotTargetMenuParent[client] = 6;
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
    g_iKirinBotTargetMenuParent[client] = 7;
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
    g_iKirinBotTargetMenuParent[client] = 8;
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
    g_iKirinBotTargetMenuParent[client] = 9;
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

void KirinBotTargetReturn(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;

    // A target menu can be entered by both legacy Left4Bots and Kirin command groups.
    switch (g_iKirinBotTargetMenuParent[client])
    {
        case 1: Menu_BotsMovement(client);
        case 2: Menu_BotsItems(client);
        case 3: Menu_BotsCombat(client);
        case 4: Menu_BotsKirinSystem(client);
        case 5: Menu_BotsKirinSquad(client);
        case 6: Menu_BotsKirinCombat(client);
        case 7: Menu_BotsKirinItemNav(client);
        case 8: Menu_BotsKirinTactics(client);
        case 9: Menu_BotsKirinOperations(client);
        default: Menu_BotsManager(client);
    }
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

public int Handler_BotTarget(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        
        if (StrEqual(info, "bot")) {
            // 1. Bot automatik dipilih oleh sistem
            FakeClientCommand(client, "say bot %s", g_sSelectedBotCmd);
            CPrintToChat(client, "{olive}[BOTS]{default} Executed for {lightgreen}Auto-Bot{default}: %s", g_sSelectedBotCmd);
        }
        else if (StrEqual(info, "bots")) {
            // 2. Kesemua bot serentak
            FakeClientCommand(client, "say bots %s", g_sSelectedBotCmd);
            CPrintToChat(client, "{olive}[BOTS]{default} Executed for {lightgreen}All Bots{default}: %s", g_sSelectedBotCmd);
        }
        else {
            // 3. Nama individu spesifik (botname - cth: Nick, Zoey, dll)
            FakeClientCommand(client, "say %s %s", info, g_sSelectedBotCmd);
            CPrintToChat(client, "{olive}[BOTS]{default} Executed: {lightgreen}%s %s", info, g_sSelectedBotCmd);
        }
        
        KirinBotTargetReturn(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        KirinBotTargetReturn(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_CancelSwitch(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        strcopy(g_sCancelSwitch, sizeof(g_sCancelSwitch), info);
        
        // Selepas pilih switch cancel, terus buka menu target khusus untuk cancel (Tanpa pilihan 'bot' tunggal)
        Menu_CancelTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsOrdersAI(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_CancelTarget(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char targetInfo[32];
        menu.GetItem(item, targetInfo, sizeof(targetInfo));
        
        // Hantar command chat mengikut format: <botsource> cancel [switch]
        // Contoh hasil: "say bots cancel current" atau "say Nick cancel all"
        FakeClientCommand(client, "say %s cancel %s", targetInfo, g_sCancelSwitch);
        CPrintToChat(client, "{olive}[BOTS]{default} Cancel executed for {lightgreen}%s{default} (Switch: %s)", targetInfo, g_sCancelSwitch);
        
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_CancelSwitchSelection(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_AdminCmd(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        strcopy(g_sAdminCmd, sizeof(g_sAdminCmd), info);
        
        // Selepas pilih command admin, buka menu target (Menyokong bot, bots, & botname)
        Menu_AdminTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsAdminDebug(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_AdminTarget(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char targetInfo[32];
        menu.GetItem(item, targetInfo, sizeof(targetInfo));
        
        // Hantar command chat mengikut format: <botsource> <admincommand>
        // Contoh: "say bot die", "say bots dump", atau "say Nick pause"
        FakeClientCommand(client, "say %s %s", targetInfo, g_sAdminCmd);
        CPrintToChat(client, "{olive}[ADMIN BOTS]{default} Executed: {lightgreen}%s %s", targetInfo, g_sAdminCmd);
        
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_AdminCmdSelection(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_AutoSwitch(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        strcopy(g_sAutoSwitch, sizeof(g_sAutoSwitch), info);
        
        // Selepas pilih switch, buka menu target (boleh guna bots, bot, atau individu)
        Menu_AutoTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_BotsOrdersAI(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_AutoTarget(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char targetInfo[32];
        menu.GetItem(item, targetInfo, sizeof(targetInfo));
        
        // Hantar command chat mengikut format: <botsource> automation [switch]
        // Contoh hasil: "say bots automation all" atau "say Nick automation stop"
        FakeClientCommand(client, "say %s automation %s", targetInfo, g_sAutoSwitch);
        CPrintToChat(client, "{olive}[AUTOMATION]{default} Executed for {red}%s{default} (Switch: %s)", targetInfo, g_sAutoSwitch);
        
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_AutoSwitchSelection(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_Storm(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        
        // Hantar ke chat macam style Lamp (say !command)
        FakeClientCommand(client, "say %s", info);
        
        // Refresh menu asal (Panggil balik menu yang kau tengah pakai)
        char title[32];
        menu.GetTitle(title, sizeof(title));
        if (StrEqual(title, "Storm Control")) Menu_StormControl(client);
        else if (StrEqual(title, "Weather Environment")) Menu_StormEnvironment(client);
        else if (StrEqual(title, "Storm Advanced")) Menu_StormAdvanced(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_StormHub(client); // Balik ke Hub
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_StormHub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "control")) Menu_StormControl(client);
        else if (StrEqual(info, "env")) Menu_StormEnvironment(client);
        else if (StrEqual(info, "adv")) Menu_StormAdvanced(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GrenadeHub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "molotov")) Menu_GrenadeSelect(client, 1); // 1 = Molotov Group
        else if (StrEqual(info, "pipe")) Menu_GrenadeSelect(client, 2); // 2 = Pipe Group
        else if (StrEqual(info, "vomit")) Menu_GrenadeSelect(client, 3); // 3 = Vomit Group
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_Guns(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GrenadeExec(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        
        // Pecahkan string "group:type"
        char buffer[2][8];
        ExplodeString(info, ":", buffer, 2, 8);
        int group = StringToInt(buffer[0]);
        int type = StringToInt(buffer[1]);
        
        // Hantar command (guna type yang dah di-split)
        FakeClientCommand(client, "say !grenade %d", type);
        
        // Refresh menu (Panggil balik fungsi asal dengan group yang betul)
        Menu_GrenadeSelect(client, group);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_GrenadeHub(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

#include <kirin_anomaly_menu>



void Menu_MutantHub(int client) {
    Menu menu = new Menu(Handler_MutantHub);
    menu.SetTitle("Mutant");
    menu.AddItem("spawner", "Spawn Mutants");
    menu.AddItem("utility", "Utility Settings");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_MutantHub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "spawner")) Menu_MutantControl(client);
        else if (StrEqual(info, "utility")) Menu_MutantUtility(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_Spawn(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_Mutant(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        FakeClientCommand(client, "say %s", info);
        
        char title[32];
        menu.GetTitle(title, sizeof(title));
        if (StrEqual(title, "Mutant Spawner")) Menu_MutantControl(client);
        else if (StrEqual(title, "Mutant Utility")) Menu_MutantUtility(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_MutantHub(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_StrongmanManager(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        FakeClientCommand(client, "say %s", info);
        
        // Refresh menu supaya tetap stay
        Menu_StrongmanManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_MustachioManager(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        FakeClientCommand(client, "say %s", info);
        
        // Refresh menu supaya tetap stay
        Menu_MustachioManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_BarrelManager(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        
        // Hantar arahan sebagai Mesej Chat (!perintah) terus dari pemain
        FakeClientCommand(client, "say !%s", info);

        // Buka semula menu Barrel untuk kemudahan penggunaan
        Menu_BarrelManager(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client); // Patah balik ke menu World Events
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_ClosetControl(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        
        if (StrEqual(info, "sm_closet") || StrEqual(info, "sm_closet_save")) {
            Menu_ClosetModelSelect(client, info);
        }
        else if (StrEqual(info, "sm_closet_tele")) {
            CPrintToChat(client, "{olive}[Kirin]{default} Taip di chat: {lightgreen}sm_closet_tele <index 1-32>");
            Menu_ClosetControl(client);
        }
        else {
            FakeClientCommand(client, info);
            Menu_ClosetControl(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_ClosetModelSelect(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        
        FakeClientCommand(client, info);
        
        // Buka semula menu model ini (menggunakan ingatan page/item terkini)
        // supaya pemain tidak terkeluar balik ke ClosetControl secara paksa
        char commandType[32];
        if (StrContains(info, "sm_closet_save") != -1) {
            strcopy(commandType, sizeof(commandType), "sm_closet_save");
        } else {
            strcopy(commandType, sizeof(commandType), "sm_closet");
        }
        
        Menu_ClosetModelSelect(client, commandType);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        // Bila tekan Back di menu model, baru dia kembali ke Menu_ClosetControl
        Menu_ClosetControl(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}


// -----------------------------------------------------------------------------
// UNIVERSAL DOWNPOUR - INTERNAL RUNTIME SIGNATURE + TOGGLE
// -----------------------------------------------------------------------------
// Detection is based only on a unique name published INSIDE the VScript.
// The external VPK filename can be renamed freely.
// -----------------------------------------------------------------------------


// -----------------------------------------------------------------------------
