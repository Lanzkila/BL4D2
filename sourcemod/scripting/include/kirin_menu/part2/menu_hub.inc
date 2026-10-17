// Integrated gameplay hub for BL4D2 modular.





// Ditakrif sebelum include: submenu embedded memerlukan index ini.







// Enam backend dijadikan modul dalaman; tidak memerlukan 6 plugin .smx lagi.







// Kirin Menu 2.0 - Part 2
// Menu penghubung untuk plugin sedia ada. Semua gameplay kekal pada
// Drum Fire, Explosive Cars, Gift Invasion, Kirin C4, Firezone, Generator.






StringMap g_KM2MenuPages[MAXPLAYERS + 1];
int g_KM2SelectedSection[MAXPLAYERS + 1];

public void KM2_Integrated_OnPluginStart()
{
    KMD_OnPluginStart();
    KME_OnPluginStart();
    KMGI_OnPluginStart();
    KMC4_OnPluginStart();
    KMFZ_OnPluginStart();
    KMGEN_OnPluginStart();
    RegAdminCmd("sm_kirinpart2", KM2_CommandOpen, ADMFLAG_CHEATS, "Buka Kirin Menu 2.0 Part 2.");
    RegAdminCmd("sm_km2", KM2_CommandOpen, ADMFLAG_CHEATS, "Alias Kirin Menu Part 2.");
    RegAdminCmd("sm_kirinmenu_part2", KM2_CommandOpen, ADMFLAG_CHEATS, "Alias Kirin Menu Part 2.");

    // Late load: tetapkan memory untuk pemain yang sudah berada di server.
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client))
            KM2_ResetClient(client);
    }
}


public void KM2_Integrated_OnClientDisconnect(int client)
{
    KMD_OnClientDisconnect(client);
    KMC4_OnClientDisconnect(client);
    KMFZ_OnClientDisconnect(client);
    KMGEN_OnClientDisconnect(client);
    if (g_KM2MenuPages[client] != null)
    {
        delete g_KM2MenuPages[client];
        g_KM2MenuPages[client] = null;
    }
    g_KM2SelectedSection[client] = KM2_DRUM;
}

void KM2_ResetClient(int client)
{
    if (g_KM2MenuPages[client] != null)
        delete g_KM2MenuPages[client];

    g_KM2MenuPages[client] = new StringMap();
    g_KM2SelectedSection[client] = KM2_DRUM;
}

bool KM2_IsClient(int client)
{
    return client > 0 && client <= MaxClients && IsClientInGame(client);
}

bool KM2_CommandExists(const char[] command)
{
    return GetCommandFlags(command) != -1;
}

// Identiti menu = baris pertama tajuk, supaya perubahan status pada
// baris kedua tidak membuang kedudukan page yang disimpan.
void KM2_GetPageKey(Menu menu, char[] buffer, int maxlen)
{
    menu.GetTitle(buffer, maxlen);
    int newline = FindCharInString(buffer, '\n');
    if (newline != -1)
        buffer[newline] = '\0';
}

// RememberLastPage: simpan posisi sebenar daripada SourceMod.
// Setiap player dan setiap submenu mempunyai posisi tersendiri.
void KM2_RememberLastPage(int client, Menu menu, int item)
{
    if (!KM2_IsClient(client) || g_KM2MenuPages[client] == null || item < 0)
        return;

    char key[128];
    KM2_GetPageKey(menu, key, sizeof(key));
    g_KM2MenuPages[client].SetValue(key, GetMenuSelectionPosition(), true);
}

void KM2_DisplayRemembered(int client, Menu menu)
{
    if (!KM2_IsClient(client))
    {
        delete menu;
        return;
    }

    if (g_KM2MenuPages[client] != null)
    {
        char key[128];
        KM2_GetPageKey(menu, key, sizeof(key));

        int firstItem;
        if (g_KM2MenuPages[client].GetValue(key, firstItem)
            && firstItem >= 0 && firstItem < menu.ItemCount)
        {
            menu.DisplayAt(client, firstItem, MENU_TIME_FOREVER);
            return;
        }
    }

    menu.Display(client, MENU_TIME_FOREVER);
}

// Tiada fake-command jika plugin tujuan belum dipasang.
// Semua permission gameplay tetap diperiksa oleh plugin asal.
bool KM2_Run(int client, const char[] command)
{
    if (!KM2_IsClient(client))
        return false;

    char name[64];
    strcopy(name, sizeof(name), command);
    int space = FindCharInString(name, ' ');
    if (space != -1)
        name[space] = '\0';

    if (!KM2_CommandExists(name))
    {
        PrintToChat(client, "\x04[Kirin Part 2]\x01 Plugin/command \x03%s\x01 belum tersedia.", name);
        return false;
    }

    FakeClientCommand(client, "%s", command);
    return true;
}

public Action KM2_CommandOpen(int client, int args)
{
    if (KM2_IsClient(client))
        KM2_Main(client);
    else
        ReplyToCommand(client, "[Kirin Part 2] Menu hanya untuk pemain dalam game.");

    return Plugin_Handled;
}

void KM2_Main(int client)
{
    Menu menu = new Menu(KM2_MainHandler);
    menu.SetTitle("== Kirin Menu | Gameplay Addons ==");

    menu.AddItem("drum", "Drum Fire", KM2_CommandExists("sm_drum_menu") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("cars", "Explosive Cars", KM2_CommandExists("sm_excar") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("gift", "Gift Invasion", KM2_CommandExists("sm_gift") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("c4", "Kirin C4", KM2_CommandExists("sm_c4") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("firezone", "Kirin Firezone", KM2_CommandExists("sm_zone") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("generator", "Kirin Generator", KM2_CommandExists("sm_kgo") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("status", "Plugin Status / Diagnostics");
    menu.ExitBackButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KM2_MainHandler(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action == MenuAction_Cancel)
    {
        if (item == MenuCancel_ExitBack)
            Command_SPMMain(client, 0);
        return 0;
    }

    if (action != MenuAction_Select || !KM2_IsClient(client))
        return 0;

    KM2_RememberLastPage(client, menu, item);
    char info[32];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "status"))
    {
        KM2_Status(client);
    }
    else
    {
        int section = -1;
        if (StrEqual(info, "drum")) section = KM2_DRUM;
        else if (StrEqual(info, "cars")) section = KM2_CARS;
        else if (StrEqual(info, "gift")) section = KM2_GIFT;
        else if (StrEqual(info, "c4")) section = KM2_C4;
        else if (StrEqual(info, "firezone")) section = KM2_FIREZONE;
        else if (StrEqual(info, "generator")) section = KM2_GENERATOR;
        if (section != -1)
            KM2_Tools(client, section);
    }
    return 0;
}

void KM2_AddAction(Menu menu, const char[] command, const char[] label)
{
    char name[64];
    strcopy(name, sizeof(name), command);
    int space = FindCharInString(name, ' ');
    if (space != -1)
        name[space] = '\0';
    menu.AddItem(command, label, KM2_CommandExists(name) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
}

void KM2_Tools(int client, int section)
{
    if (!KM2_IsClient(client))
        return;

    g_KM2SelectedSection[client] = section;
    Menu menu = new Menu(KM2_ToolHandler);

    switch (section)
    {
        case KM2_DRUM:
        {
            menu.SetTitle("KM2 | Drum Fire");
            KM2_AddAction(menu, "sm_drum_menu", "Open Full Drum Menu >");
            KM2_AddAction(menu, "sm_drum", "Place Drum at Crosshair");
            KM2_AddAction(menu, "sm_drum_toggle", "Toggle Aimed Drum Fire");
            KM2_AddAction(menu, "sm_drum_health", "Check Aimed Drum Health");
            KM2_AddAction(menu, "sm_drum_move", "Move Aimed Drum");
            KM2_AddAction(menu, "sm_drum_move_cancel", "Cancel Drum Move");
            KM2_AddAction(menu, "sm_drum_save", "Save Drum Layout");
            KM2_AddAction(menu, "sm_drum_remove", "Remove Aimed Drum");
            KM2_AddAction(menu, "sm_drum_remove_all", "Remove All Plugin Drums");
        }
        case KM2_CARS:
        {
            menu.SetTitle("KM2 | Explosive Cars");
            KM2_AddAction(menu, "sm_excar", "Explode Aimed Car");
            KM2_AddAction(menu, "sm_excar_reset", "Reset Aimed Car Damage");
        }
        case KM2_GIFT:
        {
            menu.SetTitle("KM2 | Gift Invasion");
            menu.AddItem("km2_gifts", "Choose Gift from gifts.cfg >");
            KM2_AddAction(menu, "sm_gift_status", "Gift Queue / Spawn Status");
            KM2_AddAction(menu, "sm_gift_stats", "Donator Statistics");
            KM2_AddAction(menu, "sm_gift_list", "List Configured Gifts (Console)");
            KM2_AddAction(menu, "sm_gift_check", "Check Plugin / Config");
            KM2_AddAction(menu, "sm_gift_reload", "Reload Gift Config");
        }
        case KM2_C4:
        {
            menu.SetTitle("KM2 | Kirin C4");
            KM2_AddAction(menu, "sm_c4", "Open Full C4 Menu >");
            KM2_AddAction(menu, "sm_c4place", "Place C4");
            KM2_AddAction(menu, "sm_c4arm", "Arm Aimed / Nearest C4");
            KM2_AddAction(menu, "sm_c4disarm", "Disarm Aimed / Nearest C4");
            KM2_AddAction(menu, "sm_c4pickup", "Pickup C4");
            KM2_AddAction(menu, "sm_c4det", "Detonate C4");
            KM2_AddAction(menu, "sm_c4clear", "Clear C4 (Admin)");
        }
        case KM2_FIREZONE:
        {
            menu.SetTitle("KM2 | Kirin Firezone");
            KM2_AddAction(menu, "sm_zone", "Open Full Zone Menu >");
            KM2_AddAction(menu, "sm_zonemark", "Mark Zone at Crosshair");
            KM2_AddAction(menu, "sm_zonepreview", "Preview All Zone Marks");
            KM2_AddAction(menu, "sm_zonetrigger", "Trigger Nearest Zone");
            KM2_AddAction(menu, "sm_zonelist", "List Zones (Console)");
            KM2_AddAction(menu, "sm_zoneglobalon", "Global Zone Processing ON");
            KM2_AddAction(menu, "sm_zoneglobaloff", "Global Zone Processing OFF");
            KM2_AddAction(menu, "sm_zonereload", "Reload Saved Zones");
        }
        case KM2_GENERATOR:
        {
            menu.SetTitle("KM2 | Kirin Generator");
            KM2_AddAction(menu, "sm_kgo", "Open Full Generator Menu >");
            KM2_AddAction(menu, "sm_kgo_spawn", "Spawn Generator");
            KM2_AddAction(menu, "sm_kgo_select", "Select Generator >");
            KM2_AddAction(menu, "sm_kgo_link", "Link Aimed Gate");
            KM2_AddAction(menu, "sm_kgo_status", "Selected Objective Status");
            KM2_AddAction(menu, "sm_kgo_cans", "Respawn Objective Gascans");
            KM2_AddAction(menu, "sm_kgo_save", "Save Generator Objectives");
            KM2_AddAction(menu, "sm_kgo_reload", "Reload Generator Objectives");
        }
        default:
        {
            delete menu;
            KM2_Main(client);
            return;
        }
    }

    menu.ExitBackButton = true;
    KM2_DisplayRemembered(client, menu);
}

bool KM2_IsOriginalMenu(const char[] command)
{
    return StrEqual(command, "sm_drum_menu")
        || StrEqual(command, "sm_c4")
        || StrEqual(command, "sm_zone")
        || StrEqual(command, "sm_kgo")
        || StrEqual(command, "sm_kgo_select");
}

public int KM2_ToolHandler(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action == MenuAction_Cancel)
    {
        if (item == MenuCancel_ExitBack)
            KM2_Main(client);
        return 0;
    }

    if (action != MenuAction_Select || !KM2_IsClient(client))
        return 0;

    KM2_RememberLastPage(client, menu, item);
    char info[96];
    menu.GetItem(item, info, sizeof(info));

    if (StrEqual(info, "km2_gifts"))
    {
        KM2_GiftLibrary(client);
        return 0;
    }

    bool success = KM2_Run(client, info);
    if (KM2_IsClient(client) && (!success || !KM2_IsOriginalMenu(info)))
        KM2_Tools(client, g_KM2SelectedSection[client]);

    return 0;
}

// Baca terus data/gift_invasion/gifts.cfg. Tiada senarai gift hardcode.
void KM2_GiftLibrary(int client)
{
    Menu menu = new Menu(KM2_GiftHandler);
    menu.SetTitle("KM2 | Gift Library");

    char file[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, file, sizeof(file), "data/gift_invasion/gifts.cfg");

    KeyValues kv = new KeyValues("Gifts");
    int found = 0;
    if (kv.ImportFromFile(file) && kv.GotoFirstSubKey(false))
    {
        do
        {
            char gift[64];
            kv.GetSectionName(gift, sizeof(gift));
            if (gift[0] != '\0')
            {
                menu.AddItem(gift, gift);
                found++;
            }
        }
        while (kv.GotoNextKey(false));
    }
    delete kv;

    if (found == 0)
        menu.AddItem("empty", "No Gifts: check gifts.cfg", ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KM2_GiftHandler(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action == MenuAction_Cancel)
    {
        if (item == MenuCancel_ExitBack)
            KM2_Tools(client, KM2_GIFT);
        return 0;
    }

    if (action != MenuAction_Select || !KM2_IsClient(client))
        return 0;

    KM2_RememberLastPage(client, menu, item);
    char gift[64];
    menu.GetItem(item, gift, sizeof(gift));

    // Nama gift daripada CFG, bukan input command pemain.
    // Buang aksara pemisah untuk mengelak suntikan command.
    ReplaceString(gift, sizeof(gift), "\"", "");
    ReplaceString(gift, sizeof(gift), ";", "");
    ReplaceString(gift, sizeof(gift), "\n", "");
    ReplaceString(gift, sizeof(gift), "\r", "");

    if (gift[0] != '\0' && KM2_CommandExists("sm_gift"))
        FakeClientCommand(client, "sm_gift \"%s\" 1", gift);
    else
        PrintToChat(client, "\x04[Kirin Part 2]\x01 Gift Invasion tidak tersedia.");

    if (KM2_IsClient(client))
        KM2_GiftLibrary(client);
    return 0;
}

void KM2_Status(int client)
{
    if (!KM2_IsClient(client))
        return;

    Menu menu = new Menu(KM2_StatusHandler);
    menu.SetTitle("KM2 | Plugin Status");
    menu.AddItem("drum", KM2_CommandExists("sm_drum_menu") ? "Drum Fire: READY" : "Drum Fire: MISSING", ITEMDRAW_DISABLED);
    menu.AddItem("cars", KM2_CommandExists("sm_excar") ? "Explosive Cars: READY" : "Explosive Cars: MISSING", ITEMDRAW_DISABLED);
    menu.AddItem("gift", KM2_CommandExists("sm_gift") ? "Gift Invasion: READY" : "Gift Invasion: MISSING", ITEMDRAW_DISABLED);
    menu.AddItem("c4", KM2_CommandExists("sm_c4") ? "Kirin C4: READY" : "Kirin C4: MISSING", ITEMDRAW_DISABLED);
    menu.AddItem("zone", KM2_CommandExists("sm_zone") ? "Kirin Firezone: READY" : "Kirin Firezone: MISSING", ITEMDRAW_DISABLED);
    menu.AddItem("gen", KM2_CommandExists("sm_kgo") ? "Kirin Generator: READY" : "Kirin Generator: MISSING", ITEMDRAW_DISABLED);
    menu.ExitBackButton = true;
    KM2_DisplayRemembered(client, menu);
}

public int KM2_StatusHandler(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End)
        delete menu;
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        KM2_Main(client);
    return 0;
}


// Berbilang plugin kini hidup di dalam satu SMX.
// Forward yang asal didispatch kepada modul yang menggunakannya.
public APLRes KM2_Integrated_AskPluginLoad2(Handle myself, bool late, char[] error, int maxlen)
{
    return KMFZ_AskPluginLoad2(myself, late, error, maxlen);
}

public void KM2_Integrated_OnConfigsExecuted()
{
    KMD_OnConfigsExecuted();
    KMC4_OnConfigsExecuted();
    KMFZ_OnConfigsExecuted();
}

public void KM2_Integrated_OnMapStart()
{
    KMD_OnMapStart();
    KME_OnMapStart();
    KMGI_OnMapStart();
    KMC4_OnMapStart();
    KMFZ_OnMapStart();
    KMGEN_OnMapStart();
}

public void KM2_Integrated_OnMapEnd()
{
    KMD_OnMapEnd();
    KME_OnMapEnd();
    KMGI_OnMapEnd();
    KMC4_OnMapEnd();
    KMFZ_RuntimeStop(); // Explicitly close NO_MAPCHANGE handles before the new map.
    KMGEN_OnMapEnd();
}

public void KM2_Integrated_OnPluginEnd()
{
    KMD_OnPluginEnd();
    KMGI_OnPluginEnd();
    KMFZ_OnPluginEnd();
}

public void KM2_Integrated_OnClientConnected(int client)
{
    KMC4_OnClientConnected(client);
}

public void KM2_Integrated_OnClientPutInServer(int client)
{
    KMFZ_OnClientPutInServer(client);
    KMGEN_OnClientPutInServer(client);
    KM2_ResetClient(client);
}

public void KM2_Integrated_OnEntityCreated(int entity, const char[] classname)
{
    KME_OnEntityCreated(entity, classname);
    KMGI_OnEntityCreated(entity, classname);
}

public void KM2_Integrated_OnEntityDestroyed(int entity)
{
    KME_OnEntityDestroyed(entity);
    KMC4_OnEntityDestroyed(entity);
}

public Action KM2_Integrated_OnClientSayCommand(int client, const char[] command, const char[] args)
{
    return KMC4_OnClientSayCommand(client, command, args);
}

public Action KM2_Integrated_OnPlayerRunCmd(int client, int &buttons, int &impulse,
    float vel[3], float angles[3], int &weapon, int &subtype,
    int &cmdnum, int &tickcount, int &seed, int mouse[2])
{
    Action outcome = KMC4_OnPlayerRunCmd(client, buttons, impulse, vel, angles,
        weapon, subtype, cmdnum, tickcount, seed, mouse);
    Action generatorResult = KMGEN_OnPlayerRunCmd(client, buttons, impulse, vel, angles, weapon);
    if (generatorResult == Plugin_Handled || generatorResult == Plugin_Stop)
        return generatorResult;
    if (outcome == Plugin_Handled || outcome == Plugin_Stop)
        return outcome;
    if (outcome == Plugin_Changed || generatorResult == Plugin_Changed)
        return Plugin_Changed;
    return Plugin_Continue;
}
