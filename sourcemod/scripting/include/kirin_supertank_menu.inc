#if defined _kirin_supertank_menu_included
    #endinput
#endif
#define _kirin_supertank_menu_included
#pragma semicolon 1

// Shared frontend for Single and Modular. The installed v17 VPK owns abilities.
#define STX_PRESET_SLOTS 20
#define STX_CONFIG_FILES 23
#define STX_INPUT_HEALTH 1
#define STX_INPUT_SAVE 2
#define STX_INPUT_RENAME 3

int g_iSTXCustomGroup[MAXPLAYERS + 1];
int g_iSTXCustomFile[MAXPLAYERS + 1];
int g_iSTXGeneralPage[MAXPLAYERS + 1];
int g_iSTXInput[MAXPLAYERS + 1];
float g_fSTXInputExpiry[MAXPLAYERS + 1];
char g_sSTXLastStatus[80] = "Not checked";
bool g_bSTXRestoring;
int g_iSTXPreset[MAXPLAYERS + 1];
char g_sSTXPresetToken[MAXPLAYERS + 1][48];

bool STX_Client(int client)
{
    return client > 0 && client <= MaxClients && IsClientInGame(client);
}

bool STX_Ready()
{
    // Probe only; opening/redrawing a menu must never bootstrap/reload the VPK.
    g_bEvericeIntegrationChecked = Everice_ProbeRuntime();
    return g_bEvericeIntegrationChecked;
}

bool STX_ConfigFilesExist()
{
    return FileExists(EVERICE_ST_GENERAL_CONFIG)
        && FileExists(EVERICE_ST_TANK_CONFIG)
        && FileExists(EVERICE_ST_POWER_CONFIG);
}

void STX_Display(int client, Menu menu)
{
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

bool STX_CanEdit(int client)
{
    if (!STX_Client(client))
        return false;
    if (g_bEvericeSpawnBusy || g_bSTXRestoring)
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} Tunggu operasi spawn/config selesai.");
        return false;
    }
    if (!STX_Ready() || !STX_ConfigFilesExist())
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} Buka Settings > Status & Help > Check Integration dahulu.");
        return false;
    }
    if (!STX_EnsureOriginal())
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} {red}Salinan config asal belum berjaya disimpan; config tidak diubah.");
        return false;
    }
    return true;
}

bool STX_Reload(int client, bool notify = true)
{
    bool ok = Everice_RunScriptCodeChecked(client,
        "if((\"KirinST3_ReloadConfigs\" in getroottable())&&KirinST3_ReloadConfigs())self.__KeyValueFromString(\"targetname\",\"kirin_everice_ok\");");
    if (!ok && notify && STX_Client(client))
        CPrintToChat(client, "{olive}[SuperTank]{default} {red}Fail disimpan, tetapi runtime belum menerapkannya. Semak Status & Help.");
    return ok;
}

// The VPK owns the state, persistence and cleanup, just like Crazy Jockey.
// Do not use Disable_All_Powers here: that is the original Tank Powers option.
bool STX_GetSystemEnabled(int client, bool &enabled)
{
    char result[64];
    if (!RSCP_QueryScript(client,
        "if((\"KirinSuperTankToggle\" in getroottable())&&(\"Toggle\" in ::KirinSuperTankToggle))self.__KeyValueFromString(\"targetname\",::KirinSuperTankToggle.Enabled?\"kirin_st_on\":\"kirin_st_off\");",
        result, sizeof(result)))
        return false;
    if (StrEqual(result, "kirin_st_on", false)) { enabled = true; return true; }
    if (StrEqual(result, "kirin_st_off", false)) { enabled = false; return true; }
    return false;
}

bool STX_RequireSystemOn(int client)
{
    bool enabled;
    // Older bridge VPKs retain their existing spawn integration. Their missing
    // system toggle is shown as unavailable, never as a fabricated ON/OFF state.
    if (!STX_GetSystemEnabled(client, enabled) || enabled) return true;
    if (STX_Client(client))
        CPrintToChat(client, "{olive}[SuperTank]{default} Integration OFF. Sambungkan melalui toggle Integration dahulu.");
    return false;
}

bool STX_ToggleSystem(int client)
{
    if (!STX_Client(client)) return false;
    if (g_bEvericeSpawnBusy || g_bSTXRestoring)
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} Tunggu operasi spawn/config selesai.");
        return false;
    }
    bool wasEnabled;
    bool known = STX_GetSystemEnabled(client, wasEnabled);
    char result[64];
    if (!RSCP_QueryScript(client,
        "if((\"KirinSuperTankToggle\" in getroottable())&&(\"Toggle\" in ::KirinSuperTankToggle)){::KirinSuperTankToggle.Toggle();self.__KeyValueFromString(\"targetname\",::KirinSuperTankToggle.Enabled?\"kirin_st_on\":\"kirin_st_off\");}",
        result, sizeof(result)) ||
        (!StrEqual(result, "kirin_st_on", false) && !StrEqual(result, "kirin_st_off", false)))
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} {red}Toggle sistem belum tersedia dalam VPK yang dimuatkan.");
        return false;
    }
    if (known && !wasEnabled && StrEqual(result, "kirin_st_off", false))
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} {red}Integration gagal disambungkan. Semak Status & Help.");
        return false;
    }
    g_bEvericeIntegrationChecked = Everice_ProbeRuntime();
    strcopy(g_sSTXLastStatus, sizeof(g_sSTXLastStatus), StrEqual(result, "kirin_st_off", false) ? "Integration OFF" : (g_bEvericeIntegrationChecked ? "Ready" : "Not Ready"));
    CPrintToChat(client, "{olive}[SuperTank]{default} Integration: %s{default}.",
        StrEqual(result, "kirin_st_on", false) ? "{lightgreen}ON" : "{red}OFF");
    return true;
}

void Menu_EvericeSuperTanks(int client)
{
    if (!STX_Client(client))
        return;
    g_iSTXInput[client] = 0;
    bool ready = STX_Ready();
    bool enabled;
    bool toggleReady = STX_GetSystemEnabled(client, enabled);
    Menu menu = new Menu(STX_HandlerRoot);
    menu.SetTitle("SuperTank | %s", toggleReady && !enabled ? "Integration OFF" : (ready ? "Ready" : "Not Ready"));
    char label[64];
    Format(label, sizeof(label), "Integration: %s", toggleReady ? (enabled ? "ON" : "OFF") : "Unavailable");
    menu.AddItem("system_toggle", label, toggleReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("spawn", "Spawn Tank", ready && (!toggleReady || enabled) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("active", "Active Tanks");
    menu.AddItem("settings", "Settings");
    STX_Display(client, menu);
}

public int STX_HandlerRoot(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_Spawn(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "system_toggle")) { STX_ToggleSystem(client); Menu_EvericeSuperTanks(client); }
        else if (StrEqual(info, "spawn")) { if (STX_RequireSystemOn(client)) STX_MenuSpawn(client); else Menu_EvericeSuperTanks(client); }
        else if (StrEqual(info, "active")) STX_MenuActive(client);
        else if (StrEqual(info, "settings")) Menu_EvericeConfig(client);
    }
    return 0;
}

void STX_MenuSpawn(int client)
{
    Menu menu = new Menu(STX_HandlerSpawn);
    menu.SetTitle("SuperTank > Spawn Tank");
    int access = STX_Ready() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;
    menu.AddItem("original", "Original Tanks", access);
    menu.AddItem("hidden", "Hidden Tanks", access);
    menu.AddItem("custom", "Custom Tanks", access);
    menu.AddItem("random", "Random / Native", access);
    STX_Display(client, menu);
}

public int STX_HandlerSpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeSuperTanks(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "original")) Menu_EvericeTankBrowser(client);
        else if (StrEqual(info, "hidden")) Menu_EvericeHiddenTanks(client);
        else if (StrEqual(info, "custom")) Menu_EvericeCustomTanks(client);
        else if (StrEqual(info, "random")) STX_MenuRandom(client);
    }
    return 0;
}

void Menu_EvericeTankBrowser(int client)
{
    g_eEvericeTankCategory[client] = EvericeTankCat_Common;
    Menu menu = new Menu(STX_HandlerOriginal);
    menu.SetTitle("Spawn > Original Tanks");
    for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
        menu.AddItem(g_sEvericeTankIds[i], g_sEvericeTankNames[i]);
    STX_Display(client, menu);
}

public int STX_HandlerOriginal(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuSpawn(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        menu.GetItem(item, g_sEvericeSelectedTank[client], sizeof(g_sEvericeSelectedTank[]));
        Menu_EvericeTankActions(client);
    }
    return 0;
}

void Menu_EvericeTankActions(int client)
{
    int index = Everice_FindTankIndex(g_sEvericeSelectedTank[client]);
    if (index == -1) { Menu_EvericeTankBrowser(client); return; }
    Menu menu = new Menu(STX_HandlerOriginalActions);
    menu.SetTitle("Original > %s", g_sEvericeTankNames[index]);
    char label[112];
    Format(label, sizeof(label), "Spawn Common: %s", g_sEvericeTankNames[index]);
    menu.AddItem("common", label);
    Format(label, sizeof(label), "Spawn Variant: %s", g_sEvericeVariantNames[index]);
    menu.AddItem("variant", label);
    if (g_bEvericeOverlordSupported[index])
    {
        Format(label, sizeof(label), "Spawn Overlord: %s", g_sEvericeOverlordNames[index]);
        menu.AddItem("overlord", label);
    }
    else menu.AddItem("overlord", "Overlord: Not Available", ITEMDRAW_DISABLED);
    menu.AddItem("rules", "Spawn Original Chances");
    menu.AddItem("info", "Ability / Class Info");
    menu.AddItem("config", "Tank Config");
    STX_Display(client, menu);
}

public int STX_HandlerOriginalActions(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeTankBrowser(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        int index = Everice_FindTankIndex(g_sEvericeSelectedTank[client]);
        if (index == -1) { Menu_EvericeTankBrowser(client); return 0; }
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "config")) { Menu_EvericeTankConfigDetail(client); return 0; }
        if (StrEqual(info, "info")) Everice_PrintAbilityInfo(client, g_sEvericeSelectedTank[client]);
        else if (StrEqual(info, "common")) Everice_RequestSpawn(client, g_sEvericeSelectedTank[client], Everice_Common);
        else if (StrEqual(info, "variant")) Everice_RequestSpawn(client, g_sEvericeSelectedTank[client], Everice_Variant);
        else if (StrEqual(info, "overlord") && g_bEvericeOverlordSupported[index])
            Everice_RequestSpawn(client, g_sEvericeSelectedTank[client], Everice_Overlord);
        else if (StrEqual(info, "rules")) Everice_RequestSpawn(client, g_sEvericeSelectedTank[client], Everice_Rules);
        Menu_EvericeTankActions(client);
    }
    return 0;
}

void Menu_EvericeHiddenTanks(int client)
{
    Menu menu = new Menu(STX_HandlerHidden);
    menu.SetTitle("Spawn > Hidden Tanks");
    menu.AddItem("authority", "Authority Tank");
    menu.AddItem("arcana", "Arcana Tank");
    menu.AddItem("everice", "Everice Tank");
    STX_Display(client, menu);
}

public int STX_HandlerHidden(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuSpawn(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        menu.GetItem(item, g_sEvericeSelectedTank[client], sizeof(g_sEvericeSelectedTank[]));
        STX_MenuHiddenDetail(client);
    }
    return 0;
}

void STX_MenuHiddenDetail(int client)
{
    Menu menu = new Menu(STX_HandlerHiddenDetail);
    menu.SetTitle("Hidden > %s", g_sEvericeSelectedTank[client]);
    menu.AddItem("spawn", "Spawn Hidden Tank");
    menu.AddItem("info", "Ability / Class Info");
    STX_Display(client, menu);
}

public int STX_HandlerHiddenDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeHiddenTanks(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "spawn"))
            Everice_RequestSpawn(client, g_sEvericeSelectedTank[client], Everice_Hidden);
        else if (StrEqual(info, "info"))
        {
            if (StrEqual(g_sEvericeSelectedTank[client], "authority"))
                CPrintToChat(client, "{olive}[SuperTank]{default} Authority: native Hidden, AbsoluteAuthority + AuthorityEffect; vulnerable to fire.");
            else if (StrEqual(g_sEvericeSelectedTank[client], "arcana"))
                CPrintToChat(client, "{olive}[SuperTank]{default} Arcana: native Hidden Variant; ArcanaSwitch cycles card powers; immune to fire.");
            else if (StrEqual(g_sEvericeSelectedTank[client], "everice"))
                CPrintToChat(client, "{olive}[SuperTank]{default} Everice: native Rare Hidden; EvericeSettings / FreezingAuraOverlord; immune to fire.");
        }
        STX_MenuHiddenDetail(client);
    }
    return 0;
}

void STX_MenuRandom(int client)
{
    Menu menu = new Menu(STX_HandlerRandom);
    menu.SetTitle("Spawn > Random / Native");
    menu.AddItem("ability", "Random by Ability");
    menu.AddItem("hidden", "Random Hidden Tank");
    menu.AddItem("custom", "Random Custom Tank");
    menu.AddItem("native", "Native Random Super Tank");
    menu.AddItem("original", "Original Tank (No Ability)");
    STX_Display(client, menu);
}

public int STX_HandlerRandom(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuSpawn(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "ability")) { Menu_EvericeRandomAbility(client); return 0; }
        if (StrEqual(info, "hidden")) Everice_RequestSpawn(client, "random", Everice_Hidden);
        else if (StrEqual(info, "custom")) Everice_RequestRandomTank(client, 3);
        else if (StrEqual(info, "native")) Everice_RequestSpawn(client, "", Everice_NativeRandom);
        else if (StrEqual(info, "original")) Everice_RequestSpawn(client, "", Everice_Original);
        STX_MenuRandom(client);
    }
    return 0;
}

void Menu_EvericeRandomAbility(int client)
{
    Menu menu = new Menu(STX_HandlerRandomAbility);
    menu.SetTitle("Random > By Ability");
    menu.AddItem("0", "Random Common Ability");
    menu.AddItem("1", "Random Variant Ability");
    menu.AddItem("2", "Random Overlord Ability");
    menu.AddItem("4", "Random Any Ability (No Custom)");
    STX_Display(client, menu);
}

public int STX_HandlerRandomAbility(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuRandom(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[8]; menu.GetItem(item, info, sizeof(info));
        Everice_RequestRandomTank(client, StringToInt(info));
        Menu_EvericeRandomAbility(client);
    }
    return 0;
}

void Menu_EvericeCustomTanks(int client)
{
    Menu menu = new Menu(STX_HandlerCustomHub);
    menu.SetTitle("Spawn > Custom Tanks");
    menu.AddItem("0", "Base Customs (Common / Variant / Overlord)");
    menu.AddItem("1", "Legacy / Guide Mixes");
    menu.AddItem("2", "Kirin Tanks (Specials / Expansion)");
    STX_Display(client, menu);
}

public int STX_HandlerCustomHub(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuSpawn(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[8]; menu.GetItem(item, info, sizeof(info));
        g_iSTXCustomGroup[client] = StringToInt(info);
        Menu_EvericeCustomTankBrowser(client);
    }
    return 0;
}

bool STX_IsKirinCustom(const char[] id)
{
    return StrContains(id, "Kirin89_", false) == 0
        || StrContains(id, "Kirin99_", false) == 0
        || StrContains(id, "Kirin100_", false) == 0;
}

int STX_AddCustomFile(Menu menu, int fileIndex, int group, StringMap seen)
{
    char path[PLATFORM_MAX_PATH]; Everice_GetCustomConfigPath(fileIndex, path, sizeof(path));
    File file = OpenFile(path, "r");
    if (file == null) return 0;
    char line[512], id[64], name[96], tankClass[32], powers[256];
    id[0] = '\0'; name[0] = '\0'; tankClass[0] = '\0'; powers[0] = '\0';
    int count;
    while (file.ReadLine(line, sizeof(line)))
    {
        TrimString(line);
        if (!line[0] || line[0] == '#') continue;
        int start = StrContains(line, " = {");
        if (start > 0)
        {
            strcopy(id, sizeof(id), line); id[start] = '\0'; TrimString(id);
            name[0] = '\0'; tankClass[0] = '\0'; powers[0] = '\0';
            continue;
        }
        if (!id[0]) continue;
        if (StrEqual(line, "}"))
        {
            bool kirin = STX_IsKirinCustom(id);
            bool known = StrEqual(tankClass, "common", false) || StrEqual(tankClass, "variant", false) || StrEqual(tankClass, "overlord", false);
            bool mix = StrContains(powers, ",") != -1 || !known;
            bool match = group == 2 ? kirin : (group == 1 ? mix && !kirin : !mix && !kirin);
            int previous;
            if (match && Everice_IsSafeCustomTankId(id) && !seen.GetValue(id, previous))
            {
                seen.SetValue(id, fileIndex);
                char label[160], info[96], category[32];
                int expansion = Everice_FindExpansionIndex(id);
                if (!name[0]) strcopy(name, sizeof(name), expansion >= 0 ? g_sEvericeExpansionNames[expansion] : id);
                ReplaceString(name, sizeof(name), "_", " ");
                if (expansion >= 0) Everice_GetExpansionCategoryName(g_eEvericeExpansionCategories[expansion], category, sizeof(category));
                else strcopy(category, sizeof(category), kirin ? "Special" : tankClass);
                Format(label, sizeof(label), "%s [%s]", name, category);
                Format(info, sizeof(info), "%d|%s", fileIndex, id);
                menu.AddItem(info, label);
                count++;
            }
            id[0] = '\0';
            continue;
        }
        char key[128], value[256];
        if (!Everice_ParseSettingLine(line, key, sizeof(key), value, sizeof(value))) continue;
        if (StrEqual(key, "Tank_Name", false)) strcopy(name, sizeof(name), value);
        else if (StrEqual(key, "Tank_Class", false)) strcopy(tankClass, sizeof(tankClass), value);
        else if (StrEqual(key, "Powers", false)) strcopy(powers, sizeof(powers), value);
    }
    delete file;
    return count;
}

void Menu_EvericeCustomTankBrowser(int client)
{
    Menu menu = new Menu(STX_HandlerCustomList);
    if (g_iSTXCustomGroup[client] == 0) menu.SetTitle("Custom > Base Customs");
    else if (g_iSTXCustomGroup[client] == 1) menu.SetTitle("Custom > Legacy / Guide Mixes");
    else menu.SetTitle("Custom > Kirin Tanks");
    StringMap seen = new StringMap();
    int count;
    // The v17 bridge also probes all twenty slots, regardless of the count CVar.
    for (int slot = 20; slot >= 1; slot--) count += STX_AddCustomFile(menu, slot, g_iSTXCustomGroup[client], seen);
    delete seen;
    if (!count) menu.AddItem("none", "(No Custom Tanks Found)", ITEMDRAW_DISABLED);
    STX_Display(client, menu);
}

public int STX_HandlerCustomList(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeCustomTanks(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[96], parts[2][64]; menu.GetItem(item, info, sizeof(info));
        if (ExplodeString(info, "|", parts, 2, 64) != 2) { Menu_EvericeCustomTankBrowser(client); return 0; }
        int slot = StringToInt(parts[0]);
        if (slot < 1 || slot > 20 || !Everice_IsSafeCustomTankId(parts[1])) { Menu_EvericeCustomTankBrowser(client); return 0; }
        g_iSTXCustomFile[client] = slot;
        strcopy(g_sEvericeSelectedTank[client], sizeof(g_sEvericeSelectedTank[]), parts[1]);
        STX_MenuCustomDetail(client);
    }
    return 0;
}

bool STX_CustomPath(int client, char[] path, int maxlen)
{
    int slot = g_iSTXCustomFile[client];
    if (slot < 1 || slot > 20 || !Everice_IsSafeCustomTankId(g_sEvericeSelectedTank[client])) return false;
    Everice_GetCustomConfigPath(slot, path, maxlen);
    char name[96];
    return Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Tank_Name", name, sizeof(name));
}

void STX_MenuCustomDetail(int client)
{
    char path[PLATFORM_MAX_PATH];
    if (!STX_CustomPath(client, path, sizeof(path))) { Menu_EvericeCustomTankBrowser(client); return; }
    char name[96], tankClass[32], powers[256];
    Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Tank_Name", name, sizeof(name));
    Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Tank_Class", tankClass, sizeof(tankClass));
    Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Powers", powers, sizeof(powers));
    ReplaceString(name, sizeof(name), "_", " ");
    Menu menu = new Menu(STX_HandlerCustomDetail);
    menu.SetTitle("Custom > %s\nClass: %s", name, tankClass);
    menu.AddItem("spawn", "Spawn Custom Tank");
    menu.AddItem("info", "Ability / Class Info");
    menu.AddItem("config", "Tank Config");
    STX_Display(client, menu);
}

public int STX_HandlerCustomDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeCustomTankBrowser(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24], path[PLATFORM_MAX_PATH]; menu.GetItem(item, info, sizeof(info));
        if (!STX_CustomPath(client, path, sizeof(path))) { Menu_EvericeCustomTankBrowser(client); return 0; }
        if (StrEqual(info, "spawn")) Everice_RequestSpawn(client, g_sEvericeSelectedTank[client], Everice_Custom);
        else if (StrEqual(info, "config")) { STX_MenuCustomConfig(client); return 0; }
        else if (StrEqual(info, "info"))
        {
            char powers[256], tankClass[32];
            Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Powers", powers, sizeof(powers));
            Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Tank_Class", tankClass, sizeof(tankClass));
            CPrintToChat(client, "{olive}[SuperTank]{default} Class: {blue}%s{default} | Powers: %s", tankClass, powers);
            int index = Everice_FindExpansionIndex(g_sEvericeSelectedTank[client]);
            if (index >= 0) CPrintToChat(client, "{olive}[SuperTank]{default} %s", g_sEvericeExpansionInfo[index]);
        }
        STX_MenuCustomDetail(client);
    }
    return 0;
}

void STX_MenuCustomConfig(int client)
{
    char path[PLATFORM_MAX_PATH];
    if (!STX_CustomPath(client, path, sizeof(path))) { Menu_EvericeCustomTankBrowser(client); return; }
    Menu menu = new Menu(STX_HandlerCustomConfig);
    menu.SetTitle("Custom > Tank Config\nApplies to future spawns");
    char keys[][] = { "Enable", "Fire_Immune", "Variant_Fire_Immune", "Finale_Only" };
    char labels[][] = { "Enabled", "Fire Immune", "Variant Fire Immune", "Finale Only" };
    char value[32], label[112];
    for (int i = 0; i < sizeof(keys); i++)
    {
        bool exists = Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], keys[i], value, sizeof(value));
        Format(label, sizeof(label), "%s: %s", labels[i], exists ? (StrEqual(value, "true", false) ? "ON" : "OFF") : "N/A");
        menu.AddItem(keys[i], label, exists ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    }
    Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Base_Health", value, sizeof(value));
    Format(label, sizeof(label), "Base HP: %s", value); menu.AddItem("hp", label, ITEMDRAW_DISABLED);
    Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], "Base_Damage", value, sizeof(value));
    Format(label, sizeof(label), "Base Damage: %s%%", value); menu.AddItem("damage", label, ITEMDRAW_DISABLED);
    STX_Display(client, menu);
}

public int STX_HandlerCustomConfig(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuCustomDetail(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char key[40], path[PLATFORM_MAX_PATH], value[32]; menu.GetItem(item, key, sizeof(key));
        bool allowed = StrEqual(key, "Enable") || StrEqual(key, "Fire_Immune") || StrEqual(key, "Variant_Fire_Immune") || StrEqual(key, "Finale_Only");
        if (allowed && STX_CanEdit(client) && STX_CustomPath(client, path, sizeof(path))
            && Everice_ReadSectionSetting(path, g_sEvericeSelectedTank[client], key, value, sizeof(value)))
        {
            if (Everice_WriteSectionSetting(path, g_sEvericeSelectedTank[client], key, StrEqual(value, "true", false) ? "false" : "true"))
            {
                STX_Reload(client);
                CPrintToChat(client, "{olive}[SuperTank]{default} Custom config disimpan untuk spawn seterusnya.");
            }
            else CPrintToChat(client, "{olive}[SuperTank]{default} {red}Config tidak dapat ditulis.");
        }
        STX_MenuCustomConfig(client);
    }
    return 0;
}

void Menu_EvericeConfig(int client)
{
    Menu menu = new Menu(STX_HandlerSettings);
    menu.SetTitle("SuperTank > Settings");
    int access = STX_ConfigFilesExist() && STX_Ready() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;
    menu.AddItem("general", "General", access);
    menu.AddItem("spawn", "Spawn & Hidden Settings", access);
    menu.AddItem("presets", "Presets");
    menu.AddItem("status", "Status & Help");
    STX_Display(client, menu);
}

public int STX_HandlerSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeSuperTanks(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "general") || StrEqual(info, "spawn"))
        {
            g_iSTXGeneralPage[client] = StrEqual(info, "spawn") ? 1 : 0;
            Menu_EvericeGeneralConfig(client);
        }
        else if (StrEqual(info, "presets")) STX_MenuPresets(client);
        else if (StrEqual(info, "status")) STX_MenuStatus(client);
    }
    return 0;
}

void Menu_EvericeGeneralConfig(int client)
{
    Menu menu = new Menu(Handler_EvericeGeneralConfig);
    menu.SetTitle(g_iSTXGeneralPage[client] ? "Settings > Spawn & Hidden" : "Settings > General");
    char label[112], name[48];
    if (!g_iSTXGeneralPage[client])
    {
        Format(label, sizeof(label), "Tank Powers: %s", Everice_GetGeneralInt("Disable_All_Powers", 0) ? "OFF" : "ON"); menu.AddItem("gen_powers", label);
        Format(label, sizeof(label), "Health Bar: %s", Everice_GetGeneralInt("Tank_Health_Bar", 1) ? "ON" : "OFF"); menu.AddItem("gen_healthbar", label);
        int reward = Everice_GetGeneralInt("Tank_Rewards_Type", 1);
        Everice_GetRewardTypeName(reward, name, sizeof(name));
        Format(label, sizeof(label), "Rewards: %s", name); menu.AddItem("gen_reward", label);
        Format(label, sizeof(label), "Spawn Notification: %d", Everice_GetGeneralInt("Tank_Spawn_Notify", 3)); menu.AddItem("gen_notify", label);
        Format(label, sizeof(label), "Godmode: %s", Everice_GetGeneralInt("Godmode", 0) ? "ON" : "OFF"); menu.AddItem("gen_godmode", label);
        Format(label, sizeof(label), "Godmode Bots: %s", Everice_GetGeneralInt("Godmode_Bots", 0) ? "ON" : "OFF"); menu.AddItem("gen_godbots", label);
        Format(label, sizeof(label), "Custom Tank Files: %d", Everice_GetGeneralInt("Number_Custom_Tank_File", 6)); menu.AddItem("gen_customfiles", label);
    }
    else
    {
        Format(label, sizeof(label), "Tank Spawner: %s", Everice_GetGeneralInt("Tank_Spawner", 0) ? "ON" : "OFF"); menu.AddItem("gen_spawner", label);
        Everice_GetSpawnModeName(name, sizeof(name)); Format(label, sizeof(label), "Spawn Mode: %s", name); menu.AddItem("gen_spawnmode", label);
        Format(label, sizeof(label), "Hidden Tank: %s", Everice_GetGeneralInt("Hidden_Tank_Enable", 1) ? "ON" : "OFF"); menu.AddItem("gen_hidden", label);
        Format(label, sizeof(label), "Hidden Chance: %d%%", Everice_GetGeneralInt("Hidden_Tank_Chance", 1)); menu.AddItem("gen_hiddenchance", label);
        Format(label, sizeof(label), "Hidden Variant Chance: %d%%", Everice_GetGeneralInt("Hidden_Tank_Variant_Chance", 30)); menu.AddItem("gen_hiddenvariant", label);
        Format(label, sizeof(label), "Hidden Base HP: %d", Everice_GetGeneralInt("Hidden_Tank_Health", 4000)); menu.AddItem("gen_hiddenhealth", label);
        Format(label, sizeof(label), "Hidden HP Multiplier: %.1f", Everice_GetGeneralFloat("Hidden_Tank_Health_Multiply", 0.0)); menu.AddItem("gen_hiddenmult", label);
        Format(label, sizeof(label), "Overlord Limit: %d", Everice_GetGeneralInt("Overlord_Tank_Limit", 1)); menu.AddItem("gen_overlordlimit", label);
        Format(label, sizeof(label), "Hidden Limit: %d", Everice_GetGeneralInt("Hidden_Tank_Limit", 1)); menu.AddItem("gen_hiddenlimit", label);
        Format(label, sizeof(label), "Hidden Restart Block: %d", Everice_GetGeneralInt("No_Hidden_Tank_After_Restart_Times", 1)); menu.AddItem("gen_hiddenretry", label);
    }
    STX_Display(client, menu);
}

void STX_StatusText(const char[] code, char[] output, int maxlen)
{
    if (StrEqual(code, "kirin_st_bootstrap_ready")) strcopy(output, maxlen, "Ready");
    else if (StrEqual(code, "kirin_st_bootstrap_disabled")) strcopy(output, maxlen, "Integration OFF");
    else if (StrContains(code, "core_missing") != -1) strcopy(output, maxlen, "SuperTank core missing");
    else if (StrContains(code, "events_missing") != -1) strcopy(output, maxlen, "SuperTank events missing");
    else if (StrContains(code, "bridge_missing") != -1) strcopy(output, maxlen, "Kirin bridge missing");
    else if (StrContains(code, "expansion_missing") != -1) strcopy(output, maxlen, "Custom expansion missing");
    else if (StrContains(code, "config_not_ready") != -1) strcopy(output, maxlen, "EMS config not ready / not writable");
    else strcopy(output, maxlen, code);
}

void STX_Connect(int client)
{
    if (g_bEvericeSpawnBusy || g_bSTXRestoring)
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} Tunggu operasi spawn/config selesai.");
        return;
    }
    bool enabled;
    if (STX_GetSystemEnabled(client, enabled) && !enabled)
    {
        strcopy(g_sSTXLastStatus, sizeof(g_sSTXLastStatus), "Integration OFF");
        g_bEvericeIntegrationChecked = false;
        CPrintToChat(client, "{olive}[SuperTank]{default} Integration OFF. Gunakan toggle Integration untuk menyambungkannya.");
        return;
    }
    char status[80];
    bool ready = Everice_BootstrapRuntime(status, sizeof(status));
    g_bEvericeIntegrationChecked = ready;
    STX_StatusText(status, g_sSTXLastStatus, sizeof(g_sSTXLastStatus));
    if (ready) KirinVpkGuard_Runtime(KirinVpkGuard_EvericeSuperTanks, true);
    CPrintToChat(client, "{olive}[SuperTank]{default} %s", g_sSTXLastStatus);
    if (!ready) LogError("[SuperTank menu] Integration: %s", status);
}

void STX_MenuStatus(int client)
{
    bool ready = STX_Ready();
    bool enabled;
    bool disconnected = STX_GetSystemEnabled(client, enabled) && !enabled;
    Menu menu = new Menu(STX_HandlerStatus);
    menu.SetTitle("Settings > Status & Help\nRuntime: %s\nLast check: %s", disconnected ? "Integration OFF" : (ready ? "Ready" : "Not Ready"), g_sSTXLastStatus);
    menu.AddItem("check", "Check Integration");
    menu.AddItem("reconnect", "Reconnect SuperTank");
    menu.AddItem("guide", "Ability Guide");
    menu.AddItem("paths", "Config Locations");
    menu.AddItem("apply", "When Changes Apply");
    STX_Display(client, menu);
}

public int STX_HandlerStatus(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeConfig(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "check") || StrEqual(info, "reconnect")) STX_Connect(client);
        else if (StrEqual(info, "guide")) { Menu_EvericeAbilityGuide(client); return 0; }
        else if (StrEqual(info, "paths"))
        {
            Everice_PrintConfigPaths(client);
            CPrintToChat(client, "{olive}[SuperTank]{default} Presets: addons/sourcemod/data/kirin_supertank_presets/");
        }
        else if (StrEqual(info, "apply"))
        {
            CPrintToChat(client, "{olive}[SuperTank]{default} Config: disimpan ke EMS dan dibaca semula oleh VPK; kelas/HP/peluang spawn digunakan untuk tank seterusnya.");
            CPrintToChat(client, "{olive}[SuperTank]{default} Active Tanks > Change Health hanya mengubah HP tank yang dipilih sekarang.");
            CPrintToChat(client, "{olive}[SuperTank]{default} Original preset = config sebelum suntingan pertama melalui menu ini.");
        }
        STX_MenuStatus(client);
    }
    return 0;
}

bool STX_Chat(int client, const char[] args)
{
    if (!STX_Client(client) || !g_iSTXInput[client]) return false;
    if (GetGameTime() > g_fSTXInputExpiry[client])
    {
        g_iSTXInput[client] = 0;
        CPrintToChat(client, "{olive}[SuperTank]{default} Input tamat; buka semula menu untuk mencuba lagi.");
        return false;
    }
    char value[128]; strcopy(value, sizeof(value), args); StripQuotes(value); TrimString(value);
    int kind = g_iSTXInput[client];
    if (StrEqual(value, "cancel", false) || StrEqual(value, "!cancel", false))
    {
        g_iSTXInput[client] = 0;
        if (kind == STX_INPUT_HEALTH) STX_MenuActiveDetail(client);
        else STX_MenuPresets(client);
        return true;
    }
    // A new command exits the prompt instead of being swallowed as a preset name.
    if (value[0] == '!' || value[0] == '/')
    {
        g_iSTXInput[client] = 0;
        return false;
    }
    if (kind == STX_INPUT_HEALTH) return STX_HealthChat(client, value);
    return STX_PresetChat(client, value, kind);
}

#include <kirin_supertank_active>
#include <kirin_supertank_presets>
#include <kirin_supertank_legacy_editors>
