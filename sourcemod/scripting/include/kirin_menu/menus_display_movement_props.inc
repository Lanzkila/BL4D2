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

public int Handler_DisplaySettings(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        
        if (StrEqual(info, "world_scanner")) {
            Menu_WorldScanner(client);
            return 0;
        }
        else if (StrEqual(info, "damage_stats")) {
            Menu_DamageStats(client);
            return 0;
        }
        else if (StrEqual(info, "toggle_blind")) {
            ConVar cvar = FindConVar("nb_blind");
            SetConVarInt(cvar, (GetConVarInt(cvar) == 1) ? 0 : 1);
        }
        else if (StrEqual(info, "director_toggle")) {
            if (g_bDirectorActive) {
                ExecuteDirectorToggleCommand(client, "director_stop");
                g_bDirectorActive = false;
            } else {
                ExecuteDirectorToggleCommand(client, "director_start");
                g_bDirectorActive = true;
            }
        }
        else if (StrEqual(info, "event_settings")) {
            Menu_EventSettings(client);
            return 0;
        }
        else if (StrEqual(info, "kirin_crash")) {
            if (KirinCrash_IsLoaded())
                Menu_KirinCrash(client);
            else
            {
                KirinCrash_PrintIntegrationStatus(client);
                Menu_DisplaySettings(client);
            }
            return 0;
        }
        else if (StrEqual(info, "ptg")) { // Logik ikut greater witch
            FakeClientCommand(client, "say !ptg"); // !path_to_goal, !pathtogoal, !wheretogo, !imlost, !guide
            CPrintToChat(client, "{green}[SPM] {default}Navmesh Path dipanggil!");
        }
        else if (StrEqual(info, "fullbright")) {
            ConVar cvar = FindConVar("mat_fullbright");
            if (cvar != null) {
               int flags = cvar.Flags;
               cvar.Flags = flags & ~FCVAR_CHEAT;
               int currentValue = cvar.IntValue;
               cvar.SetInt(currentValue > 0 ? 0 : 1);
               cvar.Flags = flags;
            }
        }
        else if (StrEqual(info, "thirdperson")) {
            g_bThirdPerson[client] = !g_bThirdPerson[client];

            if (g_bThirdPerson[client]) {
                // Final logic v73.20:
                // thirdpersonshoulder; cam_idealyaw -4; cam_idealpitch -4
                ClientCommand(client, "thirdpersonshoulder; cam_idealyaw -4; cam_idealpitch -4");
            }
            else {
                ClientCommand(client, "firstperson");
            }

            CPrintToChat(
                client,
                "{olive}[SPM]{default} 3rd Person: {red}%s",
                g_bThirdPerson[client] ? "HIDUP" : "MATI"
            );
        }
        else if (StrEqual(info, "downpour")) {
            if (!UniversalDownpour_IsLoaded())
            {
                CPrintToChat(
                    client,
                    "{olive}[SPM]{default} Universal Downpour: {red}MISSING"
                );
                Menu_DisplaySettings(client);
                return 0;
            }

            bool newState = !UniversalDownpour_GetEnabled();

            if (UniversalDownpour_SetEnabled(newState))
            {
                CPrintToChat(
                    client,
                    "{olive}[SPM]{default} Universal Downpour: %s",
                    newState ? "{lightgreen}HIDUP" : "{red}MATI"
                );
            }
            else
            {
                CPrintToChat(
                    client,
                    "{olive}[SPM]{default} Universal Downpour toggle gagal."
                );
            }
        }
        else if (StrEqual(info, "gaspour")) {
            if (!GasPour_IsLoaded())
            {
                GasPour_PrintStatus(client);
                Menu_DisplaySettings(client);
                return 0;
            }

            Menu_GasPourTrap(client);
            return 0;
        }
        else if (StrEqual(info, "flashlight")) {
            Menu_FlashlightSettings(client);
            return 0;
        }
        // Refresh menu ni balik supaya status [HIDUP/MATI] terupdate
        Menu_DisplaySettings(client);
    } 
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Command_SPMMain(client, 0); // Patah balik ke menu utama kau
    } 
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_FlashlightSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "toggle"))
        {
            FakeClientCommand(client, "sm_light");
        }
        else if (StrEqual(info, "bots_only"))
        {
            ConVar botMaster = FindConVar("l4d_flashlight_bots");
            if (botMaster == null || !CheckCommandAccess(client, "sm_lightclient", ADMFLAG_ROOT, true))
            {
                CPrintToChat(client, "{olive}[SPM]{default} Bot Light: {red}Flashlight bot master tidak tersedia / tiada akses.");
                Menu_FlashlightSettings(client);
                return 0;
            }

            bool newState = !botMaster.BoolValue;
            botMaster.SetBool(newState);

            int bots = 0;
            for (int i = 1; i <= MaxClients; i++)
            {
                if (IsClientInGame(i) && IsFakeClient(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i))
                    bots++;
            }

            CPrintToChat(
                client,
                "{olive}[SPM]{default} Bot Light: %s {default}(%d survivor bot)",
                newState ? "{lightgreen}ON" : "{red}OFF",
                bots
            );
        }
        else if (StrEqual(info, "random"))
        {
            FakeClientCommand(client, "sm_light random");
        }
        else if (StrEqual(info, "rainbow"))
        {
            FakeClientCommand(client, "sm_lightbow");
        }
        else if (StrEqual(info, "colors"))
        {
            Menu_FlashlightSelfColors(client);
            return 0;
        }
        else if (StrEqual(info, "clients"))
        {
            Menu_FlashlightClients(client);
            return 0;
        }

        Menu_FlashlightSettings(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_DisplaySettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_FlashlightSelfColors(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));
        FakeClientCommand(client, "sm_light %s", info);
        ClientCommand(client, "play buttons/button14");
        Menu_FlashlightSelfColors(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_FlashlightSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_FlashlightClients(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));
        int userid = StringToInt(info);

        if (userid > 0 && GetClientOfUserId(userid) > 0)
        {
            Menu_FlashlightClientActions(client, userid);
            return 0;
        }

        CPrintToChat(client, "{olive}[SPM]{default} Target flashlight sudah tidak tersedia.");
        Menu_FlashlightClients(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_FlashlightSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_FlashlightClientActions(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[48], parts[2][32];
        menu.GetItem(item, info, sizeof(info));
        ExplodeString(info, "|", parts, sizeof(parts), sizeof(parts[]));

        int userid = StringToInt(parts[0]);
        int target = GetClientOfUserId(userid);
        if (target <= 0 || !IsClientInGame(target) || !IsPlayerAlive(target))
        {
            CPrintToChat(client, "{olive}[SPM]{default} Target flashlight sudah tidak tersedia / mati.");
            Menu_FlashlightClients(client);
            return 0;
        }

        if (StrEqual(parts[1], "colors"))
        {
            Menu_FlashlightClientColors(client, userid);
            return 0;
        }
        else if (StrEqual(parts[1], "toggle"))
        {
            FakeClientCommand(client, "sm_lightclient #%d", userid);
        }
        else
        {
            FakeClientCommand(client, "sm_lightclient #%d %s", userid, parts[1]);
        }

        ClientCommand(client, "play buttons/button14");
        Menu_FlashlightClientActions(client, userid);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_FlashlightClients(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

void Menu_FlashlightClientColors(int client, int userid)
{
    int target = GetClientOfUserId(userid);
    if (target <= 0 || !IsClientInGame(target))
    {
        Menu_FlashlightClients(client);
        return;
    }

    g_iKirinFlashlightColorUserid[client] = userid;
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

public int Handler_FlashlightClientColors(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[48], parts[2][32];
        menu.GetItem(item, info, sizeof(info));
        ExplodeString(info, "|", parts, sizeof(parts), sizeof(parts[]));

        int userid = StringToInt(parts[0]);
        int target = GetClientOfUserId(userid);
        if (target <= 0 || !IsClientInGame(target) || !IsPlayerAlive(target))
        {
            CPrintToChat(client, "{olive}[SPM]{default} Target flashlight sudah tidak tersedia / mati.");
            Menu_FlashlightClients(client);
            return 0;
        }

        FakeClientCommand(client, "sm_lightclient #%d %s", userid, parts[1]);
        ClientCommand(client, "play buttons/button14");
        Menu_FlashlightClientColors(client, userid);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        int userid = g_iKirinFlashlightColorUserid[client];
        if (userid > 0 && GetClientOfUserId(userid) > 0)
            Menu_FlashlightClientActions(client, userid);
        else
            Menu_FlashlightClients(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

// -----------------------------------------------------------------------------
// v202.1.10 - WORLD SCANNER / DAMAGE STATS SUBMENUS
// -----------------------------------------------------------------------------
void KirinDisplay_ResetClientSettings(int client)
{
    if (client <= 0 || client > MaxClients)
        return;

    g_bShowRadar[client] = false;
    g_bShowStats[client] = false;

    g_eKirinScannerRange[client] = KirinScannerRange_Wide;
    g_bKirinScannerSI[client] = true;
    g_bKirinScannerItems[client] = true;
    g_bKirinScannerSaferoom[client] = true;
    g_bKirinScannerRadio[client] = true;
    g_bKirinScannerGenerator[client] = true;

    g_bKirinDamageMine[client] = true;
    g_bKirinDamageBots[client] = true;
    g_bKirinDamageTeam[client] = true;
    g_bKirinDamageEnemy[client] = true;
    g_bKirinDamageExact[client] = false;
}

void KirinScanner_GetRangeName(int client, char[] output, int maxlen)
{
    switch (g_eKirinScannerRange[client])
    {
        case KirinScannerRange_Near: strcopy(output, maxlen, "Near ~50m");
        case KirinScannerRange_Medium: strcopy(output, maxlen, "Medium ~150m");
        case KirinScannerRange_Wide: strcopy(output, maxlen, "Wide ~300m");
        case KirinScannerRange_Unlimited: strcopy(output, maxlen, "Unlimited");
        default: strcopy(output, maxlen, "Wide ~300m");
    }
}

float KirinScanner_GetRangeUnits(int client)
{
    switch (g_eKirinScannerRange[client])
    {
        case KirinScannerRange_Near: return 50.0 * 39.0;
        case KirinScannerRange_Medium: return 150.0 * 39.0;
        case KirinScannerRange_Wide: return 300.0 * 39.0;
        case KirinScannerRange_Unlimited: return -1.0;
    }
    return 300.0 * 39.0;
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

public int Handler_WorldScanner(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle"))
        {
            g_bShowRadar[client] = !g_bShowRadar[client];
            KirinDisplay_UpdateRuntime();
        }
        else if (StrEqual(info, "si"))
            g_bKirinScannerSI[client] = !g_bKirinScannerSI[client];
        else if (StrEqual(info, "items"))
            g_bKirinScannerItems[client] = !g_bKirinScannerItems[client];
        else if (StrEqual(info, "saferoom"))
            g_bKirinScannerSaferoom[client] = !g_bKirinScannerSaferoom[client];
        else if (StrEqual(info, "radio"))
            g_bKirinScannerRadio[client] = !g_bKirinScannerRadio[client];
        else if (StrEqual(info, "generator"))
            g_bKirinScannerGenerator[client] = !g_bKirinScannerGenerator[client];
        else if (StrEqual(info, "range"))
        {
            int next = view_as<int>(g_eKirinScannerRange[client]) + 1;
            if (next > view_as<int>(KirinScannerRange_Unlimited))
                next = view_as<int>(KirinScannerRange_Near);
            g_eKirinScannerRange[client] = view_as<KirinScannerRangeMode>(next);
        }
        else if (StrEqual(info, "defaults"))
        {
            bool wasEnabled = g_bShowRadar[client];
            g_eKirinScannerRange[client] = KirinScannerRange_Wide;
            g_bKirinScannerSI[client] = true;
            g_bKirinScannerItems[client] = true;
            g_bKirinScannerSaferoom[client] = true;
            g_bKirinScannerRadio[client] = true;
            g_bKirinScannerGenerator[client] = true;
            g_bShowRadar[client] = wasEnabled;
        }

        Menu_WorldScanner(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_DisplaySettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

void KirinDamage_ResetClient(int client)
{
    if (client <= 0 || client > MaxClients)
        return;
    g_iMeS[client] = 0;
    g_iMeI[client] = 0;
    g_iSBotToIBot[client] = 0;
    g_iIBotToSBot[client] = 0;
}

public int Handler_DamageStats(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle"))
        {
            g_bShowStats[client] = !g_bShowStats[client];
            KirinDisplay_UpdateRuntime();
        }
        else if (StrEqual(info, "mine"))
            g_bKirinDamageMine[client] = !g_bKirinDamageMine[client];
        else if (StrEqual(info, "bots"))
            g_bKirinDamageBots[client] = !g_bKirinDamageBots[client];
        else if (StrEqual(info, "team"))
            g_bKirinDamageTeam[client] = !g_bKirinDamageTeam[client];
        else if (StrEqual(info, "enemy"))
            g_bKirinDamageEnemy[client] = !g_bKirinDamageEnemy[client];
        else if (StrEqual(info, "format"))
            g_bKirinDamageExact[client] = !g_bKirinDamageExact[client];
        else if (StrEqual(info, "reset_me"))
        {
            KirinDamage_ResetClient(client);
            CPrintToChat(client, "{olive}[Kirin Display]{default} Damage Stats kau sudah direset.");
        }
        else if (StrEqual(info, "reset_all") && CheckCommandAccess(client, "kirin_damage_reset_all", ADMFLAG_GENERIC, true))
        {
            for (int i = 1; i <= MaxClients; i++)
                KirinDamage_ResetClient(i);
            CPrintToChatAll("{olive}[Kirin Display]{default} Semua Damage Stats sudah direset.");
        }

        Menu_DamageStats(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_DisplaySettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_GnomeTurretIntegration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "demolition"))
        {
            KuroDisplay_ToggleSetting(client, "gnome", "DemolitionShot");
            Menu_GnomeTurretIntegration(client);
        }
        else if (StrEqual(info, "damage"))
        {
            KuroDisplay_OpenValueMenu(client, "gnome", "GnomeTurretDamage");
        }
        else if (StrEqual(info, "ammo"))
        {
            KuroDisplay_OpenValueMenu(client, "gnome", "GnomeTurretAmmoBase");
        }
        else if (StrEqual(info, "apply"))
        {
            KuroDisplay_ApplySystem(client, "gnome", true);
            Menu_GnomeTurretIntegration(client);
        }
        else if (StrEqual(info, "reset"))
        {
            KuroDisplay_ResetSystem(client, "gnome");
            Menu_GnomeTurretIntegration(client);
        }
        else if (StrEqual(info, "status"))
        {
            GnomeTurretIntegration_PrintStatus(client);
            Menu_GnomeTurretIntegration(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_DisplaySettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_TurretCoreIntegration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "damage"))
            KuroDisplay_OpenValueMenu(client, "turret", "sv_turret_damage");
        else if (StrEqual(info, "ammo"))
            KuroDisplay_OpenValueMenu(client, "turret", "sv_turret_max_ammo");
        else if (StrEqual(info, "range"))
            KuroDisplay_OpenValueMenu(client, "turret", "sv_turret_max_range");
        else if (StrEqual(info, "angle"))
            KuroDisplay_OpenValueMenu(client, "turret", "sv_turret_view_angle");
        else if (StrEqual(info, "reset"))
        {
            KuroDisplay_ResetSystem(client, "turret");
            Menu_TurretCoreIntegration(client);
        }
        else if (StrEqual(info, "status"))
        {
            TurretCoreIntegration_PrintStatus(client);
            Menu_TurretCoreIntegration(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_DisplaySettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SuperShoveIntegration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "user"))
            KuroDisplay_CycleSetting(client, "shove", "SuperShoveUser", 0, 3);
        else if (StrEqual(info, "damage"))
        {
            KuroDisplay_OpenValueMenu(client, "shove", "SuperShoveDamage");
            return 0;
        }
        else if (StrEqual(info, "gore"))
            KuroDisplay_ToggleSetting(client, "shove", "SuperShoveGoreMode");
        else if (StrEqual(info, "effect"))
            KuroDisplay_CycleSetting(client, "shove", "SuperShoveExtraEffect", 0, 9);
        else if (StrEqual(info, "power"))
        {
            KuroDisplay_OpenValueMenu(client, "shove", "ShovePushbackPower");
            return 0;
        }
        else if (StrEqual(info, "survivor"))
            KuroDisplay_CycleSetting(client, "shove", "ShovePushbackSurvivor", 0, 3);
        else if (StrEqual(info, "si"))
            KuroDisplay_CycleSetting(client, "shove", "ShovePushbackSI", 0, 2);
        else if (StrEqual(info, "tank"))
            KuroDisplay_ToggleSetting(client, "shove", "ShovePushbackTank");
        else if (StrEqual(info, "object"))
            KuroDisplay_ToggleSetting(client, "shove", "ShovePushbackObject");
        else if (StrEqual(info, "infinite"))
            KuroDisplay_ToggleSetting(client, "shove", "InfiniteShoveMode");
        else if (StrEqual(info, "damageobject"))
            KuroDisplay_ToggleSetting(client, "shove", "ApplyDamageOnObject");
        else if (StrEqual(info, "apply"))
            KuroDisplay_ApplySystem(client, "shove", true);
        else if (StrEqual(info, "reset"))
            KuroDisplay_ResetSystem(client, "shove");
        else if (StrEqual(info, "status"))
            SuperShoveIntegration_PrintStatus(client);

        Menu_SuperShoveIntegration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_SurvivorPowers(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_UndeadSurvivorsIntegration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "mode"))
            KuroDisplay_CycleSetting(client, "undead", "AutoReviveMode", 1, 3);
        else if (StrEqual(info, "user"))
            KuroDisplay_CycleSetting(client, "undead", "AutoReviveUser", 0, 3);
        else if (StrEqual(info, "interval"))
        {
            KuroDisplay_OpenValueMenu(client, "undead", "AutoReviveInterval");
            return 0;
        }
        else if (StrEqual(info, "fullhealth"))
            KuroDisplay_ToggleSetting(client, "undead", "AutoReviveInFullHealth");
        else if (StrEqual(info, "items"))
            KuroDisplay_CycleSetting(client, "undead", "ItemAutoGrab", 0, 5);
        else if (StrEqual(info, "notify"))
            KuroDisplay_ToggleSetting(client, "undead", "AutoReviveNotification");
        else if (StrEqual(info, "apply"))
            KuroDisplay_ApplySystem(client, "undead", true);
        else if (StrEqual(info, "reset"))
            KuroDisplay_ResetSystem(client, "undead");
        else if (StrEqual(info, "status"))
            UndeadSurvivorsIntegration_PrintStatus(client);

        Menu_UndeadSurvivorsIntegration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_SurvivorSupport(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KuroDisplayValueMenu(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        char system[24], key[40];
        strcopy(system, sizeof(system), g_sDisplayVScriptEditSystem[client]);
        strcopy(key, sizeof(key), g_sDisplayVScriptEditKey[client]);

        int current = KuroDisplay_GetSetting(system, key, KuroDisplay_GetDefault(system, key));
        int next = current;

        if (StrEqual(info, "m1000")) next -= 1000;
        else if (StrEqual(info, "m100")) next -= 100;
        else if (StrEqual(info, "m10")) next -= 10;
        else if (StrEqual(info, "m1")) next -= 1;
        else if (StrEqual(info, "p1")) next += 1;
        else if (StrEqual(info, "p10")) next += 10;
        else if (StrEqual(info, "p100")) next += 100;
        else if (StrEqual(info, "p1000")) next += 1000;
        else if (StrEqual(info, "default")) next = KuroDisplay_GetDefault(system, key);

        KuroDisplay_SetSetting(client, system, key, next, true);
        KuroDisplay_OpenValueMenu(client, system, key);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        KuroDisplay_ReturnToSystemMenu(client, g_sDisplayVScriptEditSystem[client]);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_GasPourTrap(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (
            StrEqual(info, "FireDuration") ||
            StrEqual(info, "TotalGasUses") ||
            StrEqual(info, "FlameDamage")
        )
        {
            strcopy(g_sGasPourEditKey[client], sizeof(g_sGasPourEditKey[]), info);
            Menu_GasPourValue(client);
            return 0;
        }
        else if (StrEqual(info, "reset"))
        {
            GasPour_ResetDefaults(client);
        }
        else if (StrEqual(info, "status"))
        {
            GasPour_PrintStatus(client);
        }

        Menu_GasPourTrap(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_DisplaySettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_GasPourValue(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        char key[32];
        strcopy(key, sizeof(key), g_sGasPourEditKey[client]);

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

        float next = current;

        if (StrEqual(info, "-5"))
            next -= 5.0;
        else if (StrEqual(info, "-1"))
            next -= 1.0;
        else if (StrEqual(info, "+1"))
            next += 1.0;
        else if (StrEqual(info, "+5"))
            next += 5.0;
        else if (StrEqual(info, "reset"))
            next = original;

        if (next < minimum)
            next = minimum;
        else if (next > maximum)
            next = maximum;

        if (StrEqual(key, "TotalGasUses") || StrEqual(key, "FlameDamage"))
            next = float(RoundToNearest(next));

        GasPour_WriteSetting(client, key, next);
        Menu_GasPourValue(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_GasPourTrap(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_GuardCatDrone(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "gc_toggle"))
        {
            GuardCat_SendCommand(client, "");
            Menu_GuardCatDrone(client);
        }
        else if (StrEqual(info, "gc_weapon"))
        {
            Menu_GuardCatWeapon(client);
        }
        else if (StrEqual(info, "gc_projectile"))
        {
            Menu_GuardCatProjectile(client);
        }
        else if (StrEqual(info, "gc_damage"))
        {
            Menu_GuardCatDamage(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_SurvivorSupport(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_GuardCatWeapon(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        GuardCat_SendCommand(client, info);
        Menu_GuardCatWeapon(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_GuardCatDrone(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_GuardCatProjectile(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[8];
        menu.GetItem(item, info, sizeof(info));

        GuardCat_SendCommand(client, info);
        Menu_GuardCatProjectile(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_GuardCatDrone(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_GuardCatDamage(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "dmg_010"))
            g_fGuardCatDamageFactor = 0.10;
        else if (StrEqual(info, "dmg_025"))
            g_fGuardCatDamageFactor = 0.25;
        else if (StrEqual(info, "dmg_050"))
            g_fGuardCatDamageFactor = 0.50;
        else if (StrEqual(info, "dmg_075"))
            g_fGuardCatDamageFactor = 0.75;
        else if (StrEqual(info, "dmg_100"))
            g_fGuardCatDamageFactor = 1.00;
        else if (StrEqual(info, "dmg_minus"))
            g_fGuardCatDamageFactor -= 0.05;
        else if (StrEqual(info, "dmg_plus"))
            g_fGuardCatDamageFactor += 0.05;
        else if (StrEqual(info, "dmg_reset"))
            g_fGuardCatDamageFactor = 0.50;

        if (g_fGuardCatDamageFactor < 0.0)
            g_fGuardCatDamageFactor = 0.0;
        else if (g_fGuardCatDamageFactor > 2.0)
            g_fGuardCatDamageFactor = 2.0;

        GuardCat_ApplyDamageFactor(client, true);
        Menu_GuardCatDamage(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_GuardCatDrone(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

    bool crazyEnabled = false;
    bool toggleReady = CrazyJockey_GetToggleEnabled(client, crazyEnabled);
    char toggleLabel[96];
    Format(toggleLabel, sizeof(toggleLabel), "Crazy Jockey Ability: [%s]",
        !toggleReady ? "UNAVAILABLE" : (crazyEnabled ? "ON" : "OFF"));
    menu.AddItem("cj_toggle", toggleLabel, toggleReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("cj_spawn", "Spawn Jockey");
    menu.AddItem("cj_random", "Random Jockey");
    menu.AddItem("cj_info", "Jockey Ability Info");
    menu.AddItem("cj_status", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_CrazyJockeys(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (!CrazyJockey_IsLoaded())
        {
            CrazyJockey_PrintIntegrationStatus(client);
            Menu_Spawn(client);
            return 0;
        }

        if (StrEqual(info, "cj_toggle"))
        {
            CrazyJockey_ToggleEnabled(client);
        }
        else if (StrEqual(info, "cj_spawn"))
        {
            Menu_CrazyJockeySpawn(client);
            return 0;
        }
        else if (StrEqual(info, "cj_random"))
        {
            CrazyJockey_SpawnVariant(client, -1);
        }
        else if (StrEqual(info, "cj_info"))
        {
            Menu_CrazyJockeyInfo(client);
            return 0;
        }
        else if (StrEqual(info, "cj_status"))
        {
            CrazyJockey_PrintIntegrationStatus(client);
        }

        Menu_CrazyJockeys(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Spawn(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CrazyJockeySpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        if (!CrazyJockey_IsLoaded())
        {
            CrazyJockey_PrintIntegrationStatus(client);
            Menu_Spawn(client);
            return 0;
        }

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        CrazyJockey_SpawnVariant(client, StringToInt(info));

        Menu_CrazyJockeySpawn(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_CrazyJockeys(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CrazyJockeyInfo(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        if (!CrazyJockey_IsLoaded())
        {
            CrazyJockey_PrintIntegrationStatus(client);
            Menu_Spawn(client);
            return 0;
        }

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        int variantId = StringToInt(info);
        char name[48];
        char ability[192];

        CrazyJockey_GetVariantName(variantId, name, sizeof(name));
        CrazyJockey_GetVariantAbility(variantId, ability, sizeof(ability));

        CPrintToChat(
            client,
            "{olive}[Crazy Jockeys]{default} {lightgreen}%s{default}: %s",
            name,
            ability
        );

        Menu_CrazyJockeyInfo(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_CrazyJockeys(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_StrongUncommon(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (!StrongUncommon_IsLoaded())
        {
            StrongUncommon_PrintStatus(client);
            Menu_Spawn(client);
            return 0;
        }

        if (StrEqual(info, "health"))
        {
            Menu_StrongUncommonHealth(client);
            return 0;
        }
        else if (StrEqual(info, "ceda"))
        {
            Menu_StrongUncommonCeda(client);
            return 0;
        }
        else if (StrEqual(info, "clown"))
        {
            Menu_StrongUncommonClown(client);
            return 0;
        }
        else if (StrEqual(info, "mudman"))
        {
            Menu_StrongUncommonMudman(client);
            return 0;
        }
        else if (StrEqual(info, "worker"))
        {
            Menu_StrongUncommonWorker(client);
            return 0;
        }
        else if (StrEqual(info, "general"))
        {
            Menu_StrongUncommonGeneral(client);
            return 0;
        }
        else if (StrEqual(info, "reload"))
        {
            StrongUncommon_Reload(client, true);
        }
        else if (StrEqual(info, "reset"))
        {
            StrongUncommon_ResetDefaults(client);
        }
        else if (StrEqual(info, "status"))
        {
            StrongUncommon_PrintStatus(client);
        }

        Menu_StrongUncommon(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_Spawn(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_StrongUncommonHealth(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_IncreasedHP"))
        {
            StrongUncommon_ToggleSetting(client, "IncreasedHP");
            Menu_StrongUncommonHealth(client);
            return 0;
        }

        StrongUncommon_OpenValueMenu(client, info);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_StrongUncommon(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_StrongUncommonCeda(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_CedaBurnEnabled"))
        {
            StrongUncommon_ToggleSetting(client, "CedaBurnEnabled");
            Menu_StrongUncommonCeda(client);
            return 0;
        }

        StrongUncommon_OpenValueMenu(client, info);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_StrongUncommon(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_StrongUncommonClown(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_ClownSwarmEnabled"))
        {
            StrongUncommon_ToggleSetting(client, "ClownSwarmEnabled");
            Menu_StrongUncommonClown(client);
            return 0;
        }

        StrongUncommon_OpenValueMenu(client, info);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_StrongUncommon(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_StrongUncommonMudman(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_MudManWaterEnabled"))
            StrongUncommon_ToggleSetting(client, "MudManWaterEnabled");

        Menu_StrongUncommonMudman(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_StrongUncommon(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_StrongUncommonWorker(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_WorkerNoShove"))
            StrongUncommon_ToggleSetting(client, "WorkerNoShove");

        Menu_StrongUncommonWorker(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_StrongUncommon(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_StrongUncommonGeneral(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_NewDeathSounds"))
            StrongUncommon_ToggleSetting(client, "NewDeathSounds");

        Menu_StrongUncommonGeneral(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_StrongUncommon(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void StrongUncommon_OpenValueMenu(int client, const char[] key)
{
    strcopy(
        g_sStrongUncommonEditKey[client],
        sizeof(g_sStrongUncommonEditKey[]),
        key
    );

    Menu_StrongUncommonValue(client);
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

public int Handler_StrongUncommonValue(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        char key[32];
        strcopy(key, sizeof(key), g_sStrongUncommonEditKey[client]);

        int next;

        if (StrEqual(info, "default"))
        {
            next = StrongUncommon_GetDefaultValue(key);
        }
        else
        {
            int current = StrongUncommon_GetIntSetting(
                key,
                StrongUncommon_GetDefaultValue(key)
            );
            next = current + StringToInt(info);
        }

        StrongUncommon_ClampValue(key, next);
        StrongUncommon_SetIntSetting(client, key, next, true);
        Menu_StrongUncommonValue(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        StrongUncommon_ReturnFromValueMenu(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CFSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        char displayName[64];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        if (StrEqual(info, "cfspawnmenu"))
        {
            Menu_CFSpawn(client);
            return 0;
        }
        else if (StrEqual(info, "cfmarkmenu"))
        {
            Menu_CFMark(client);
            return 0;
        }
        else if (StrEqual(info, "cfcontrolsmenu"))
        {
            Menu_CFSoldierControls(client);
            return 0;
        }
        else if (StrEqual(info, "cfspawncontrolsmenu"))
        {
            Menu_CFSpawnControls(client);
            return 0;
        }
        else if (StrEqual(info, "cfslotsmenu"))
        {
            Menu_CFSlotsReserve(client);
            return 0;
        }
        else if (StrEqual(info, "cfdelete"))
        {
            FakeClientCommand(client, "say !cfdelete");
        }
        else if (StrEqual(info, "cfammo"))
        {
            FakeClientCommand(client, "say !cfammo");
        }
        else if (StrEqual(info, "cfmortal"))
        {
            FakeClientCommand(client, "say !cfmortal");
        }

        CPrintToChat(client, "{olive}[CF]{default} Command dilancarkan: {lightgreen}%s{default}!", displayName);
        Menu_CFSettings(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_SurvivorSupport(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CFSpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        char displayName[64];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        if (StrEqual(info, "class_rifle"))
        {
            Menu_CFSpawnRifle(client);
            return 0;
        }
        else if (StrEqual(info, "class_marksman"))
        {
            Menu_CFSpawnMarksman(client);
            return 0;
        }
        else if (StrEqual(info, "class_shotgun"))
        {
            Menu_CFSpawnShotgun(client);
            return 0;
        }
        else if (StrEqual(info, "class_special"))
        {
            Menu_CFSpawnSpecial(client);
            return 0;
        }
        else if (StrEqual(info, "cfremove"))
            FakeClientCommand(client, "say !cfremove");
        else if (StrEqual(info, "cfautospawn"))
            FakeClientCommand(client, "say !cfautospawn");
        else if (StrEqual(info, "cffinalespawn"))
            FakeClientCommand(client, "say !cffinalespawn");

        CPrintToChat(client, "{olive}[CF]{default} Spawn dilancarkan: {lightgreen}%s{default}!", displayName);
        Menu_CFSpawn(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_CFSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

bool CF_FinaleSoldiers_RunScriptCode(int activator, const char[] code)
{
    int script = CreateEntityByName("logic_script");
    if (script == -1)
        return false;

    DispatchSpawn(script);
    ActivateEntity(script);

    SetVariantString(code);

    int caller = -1;
    if (activator > 0 && activator <= MaxClients && IsClientInGame(activator))
        caller = activator;

    bool accepted = AcceptEntityInput(script, "RunScriptCode", caller, caller);
    AcceptEntityInput(script, "Kill");
    return accepted;
}

bool CF_FinaleSoldiers_IsLoaded()
{
    int script = CreateEntityByName("logic_script");
    if (script == -1)
        return false;

    DispatchKeyValue(script, "targetname", "kirin_cf_probe");
    DispatchSpawn(script);
    ActivateEntity(script);

    SetVariantString(
        "if(((\"cf_soldier_spawner\" in getroottable())&&(\"SpawnFromOwner\" in cf_soldier_spawner))||((\"cf_textmenu\" in getroottable())&&(\"RunCommand\" in cf_textmenu)))self.__KeyValueFromString(\"targetname\",\"kirin_cf_ready\");"
    );
    AcceptEntityInput(script, "RunScriptCode");

    char name[64];
    name[0] = '\0';
    if (HasEntProp(script, Prop_Data, "m_iName"))
        GetEntPropString(script, Prop_Data, "m_iName", name, sizeof(name));

    bool ready = StrEqual(name, "kirin_cf_ready", false);
    AcceptEntityInput(script, "Kill");
    return ready;
}

void CF_SpawnForcedWeapon(int client, const char[] soldierType, const char[] weapon, const char[] label)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client))
        return;

    // Workshop-safe integration: never patch/repack Finale Soldiers itself.
    // Kirin only talks to the public cf_soldier_spawner table that the currently
    // loaded Workshop version exposes, the same runtime-bridge pattern used by
    // the Everice SuperTank integration.
    if (!CF_FinaleSoldiers_IsLoaded())
    {
        CPrintToChat(client, "{olive}[CF]{default} {red}Finale Soldiers belum ready / API spawn Finale Soldiers tidak ditemui.");
        return;
    }

    int userid = GetClientUserId(client);
    if (userid <= 0)
    {
        CPrintToChat(client, "{olive}[CF]{default} Gagal mendapatkan userid untuk spawn soldier.");
        return;
    }

    char code[640];
    Format(
        code,
        sizeof(code),
        "local p=GetPlayerFromUserID(%d);if(p!=null){if((\"cf_soldier_spawner\" in getroottable())&&(\"SpawnFromOwner\" in cf_soldier_spawner))cf_soldier_spawner.SpawnFromOwner(p,\"%s\",\"%s\");else if((\"cf_textmenu\" in getroottable())&&(\"RunCommand\" in cf_textmenu))cf_textmenu.RunCommand(p,\"spawnweapon\",\"%s|%s\");}",
        userid,
        soldierType,
        weapon,
        soldierType,
        weapon
    );

    if (!CF_FinaleSoldiers_RunScriptCode(client, code))
    {
        CPrintToChat(client, "{olive}[CF]{default} {red}VScript call gagal untuk %s.", label);
        return;
    }

    CPrintToChat(client, "{olive}[CF]{default} Spawn: {lightgreen}%s{default}.", label);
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

public int Handler_CFSpawnRifle(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        char info[64], label[64];
        menu.GetItem(item, info, sizeof(info), _, label, sizeof(label));
        if (StrEqual(info, "random"))
            FakeClientCommand(client, "say !cfrifle");
        else
            CF_SpawnForcedWeapon(client, "rifle", info, label);
        Menu_CFSpawnRifle(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_CFSpawn(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_CFSpawnMarksman(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        char info[64], label[64];
        menu.GetItem(item, info, sizeof(info), _, label, sizeof(label));
        if (StrEqual(info, "random"))
            FakeClientCommand(client, "say !cfsniper");
        else
            CF_SpawnForcedWeapon(client, "sniper", info, label);
        Menu_CFSpawnMarksman(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_CFSpawn(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_CFSpawnShotgun(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        char info[64], label[64];
        menu.GetItem(item, info, sizeof(info), _, label, sizeof(label));
        if (StrEqual(info, "random"))
            FakeClientCommand(client, "say !cfshotgun");
        else
            CF_SpawnForcedWeapon(client, "shotgun", info, label);
        Menu_CFSpawnShotgun(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_CFSpawn(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_CFSpawnSpecial(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        char info[64], label[64];
        menu.GetItem(item, info, sizeof(info), _, label, sizeof(label));
        if (StrEqual(info, "random"))
            FakeClientCommand(client, "say !cfmg");
        else
            CF_SpawnForcedWeapon(client, "mg", info, label);
        Menu_CFSpawnSpecial(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_CFSpawn(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_CFMark(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        char displayName[64];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        if (StrEqual(info, "cfmark_rifle"))
            FakeClientCommand(client, "say !cfmark rifle");
        else if (StrEqual(info, "cfmark_sniper"))
            FakeClientCommand(client, "say !cfmark sniper");
        else if (StrEqual(info, "cfmark_mg"))
            FakeClientCommand(client, "say !cfmark mg");
        else if (StrEqual(info, "cfmark_sg"))
            FakeClientCommand(client, "say !cfmark shotgun");
        else if (StrEqual(info, "cfmarkfinale_rifle"))
            FakeClientCommand(client, "say !cfmarkfinale rifle");
        else if (StrEqual(info, "cfmarkfinale_sniper"))
            FakeClientCommand(client, "say !cfmarkfinale sniper");
        else if (StrEqual(info, "cfmarkfinale_mg"))
            FakeClientCommand(client, "say !cfmarkfinale mg");
        else if (StrEqual(info, "cfmarkfinale_sg"))
            FakeClientCommand(client, "say !cfmarkfinale shotgun");
        else if (StrEqual(info, "cfmarklist"))
            FakeClientCommand(client, "say !cfmarklist");
        else if (StrEqual(info, "cfshowmarks"))
            FakeClientCommand(client, "say !cfshowmarks");
        else if (StrEqual(info, "cfshowmarks_on"))
            FakeClientCommand(client, "say !cfshowmarks on");
        else if (StrEqual(info, "cfshowmarks_off"))
            FakeClientCommand(client, "say !cfshowmarks off");
        else if (StrEqual(info, "cfmarkremove"))
            FakeClientCommand(client, "say !cfmarkremove");
        else if (StrEqual(info, "cfmarkclear"))
            FakeClientCommand(client, "say !cfmarkclear");
        else if (StrEqual(info, "cfmarkvehicle"))
            FakeClientCommand(client, "say !cfmarkvehicle");
        else if (StrEqual(info, "cfmarkvehicleclear"))
            FakeClientCommand(client, "say !cfmarkvehicleclear");

        CPrintToChat(client, "{olive}[CF]{default} Command dilancarkan: {lightgreen}%s{default}!", displayName);
        Menu_CFMark(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_CFSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CFSoldierControls(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        char displayName[96];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        if (StrEqual(info, "cfnorevive"))
            FakeClientCommand(client, "say !cfnorevive");
        else if (StrEqual(info, "cfreclaim"))
            FakeClientCommand(client, "say !cfreclaim");
        else if (StrEqual(info, "cffollowstop"))
            FakeClientCommand(client, "say !cffollowstop");
        else if (StrEqual(info, "cforderall"))
            FakeClientCommand(client, "say !cforderall");
        else if (StrEqual(info, "cfhelpcall"))
            FakeClientCommand(client, "say help!");
        else if (StrEqual(info, "cfhelp"))
            FakeClientCommand(client, "say !cfhelp");

        CPrintToChat(client, "{olive}[CF]{default} Command dilancarkan: {lightgreen}%s{default}!", displayName);
        Menu_CFSoldierControls(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_CFSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CFSpawnControls(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        char displayName[80];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        if (StrEqual(info, "cfautospawn"))
            FakeClientCommand(client, "say !cfautospawn");
        else if (StrEqual(info, "cfautospawn_on"))
            FakeClientCommand(client, "say !cfautospawn on");
        else if (StrEqual(info, "cfautospawn_off"))
            FakeClientCommand(client, "say !cfautospawn off");
        else if (StrEqual(info, "cffinalespawn"))
            FakeClientCommand(client, "say !cffinalespawn");
        else if (StrEqual(info, "cffinalespawn_on"))
            FakeClientCommand(client, "say !cffinalespawn on");
        else if (StrEqual(info, "cffinalespawn_off"))
            FakeClientCommand(client, "say !cffinalespawn off");

        CPrintToChat(client, "{olive}[CF]{default} Spawn setting: {lightgreen}%s{default}.", displayName);
        Menu_CFSpawnControls(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_CFSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CFSlotsReserve(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        char displayName[96];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        if (StrEqual(info, "status"))
        {
            FakeClientCommand(client, "say !cfslots");
        }
        else if (StrEqual(info, "reserve_status"))
        {
            FakeClientCommand(client, "say !cfreserve");
        }
        else if (StrEqual(info, "slots_auto"))
            FakeClientCommand(client, "say !cfslots auto");
        else if (StrEqual(info, "reserve_auto"))
            FakeClientCommand(client, "say !cfreserve auto");
        else if (StrEqual(info, "reserve_0"))
            FakeClientCommand(client, "say !cfreserve 0");
        else if (StrEqual(info, "reserve_1"))
            FakeClientCommand(client, "say !cfreserve 1");
        else if (StrEqual(info, "reserve_2"))
            FakeClientCommand(client, "say !cfreserve 2");
        else if (StrEqual(info, "reserve_3"))
            FakeClientCommand(client, "say !cfreserve 3");
        else if (StrEqual(info, "reserve_4"))
            FakeClientCommand(client, "say !cfreserve 4");
        else if (StrEqual(info, "reserve_5"))
            FakeClientCommand(client, "say !cfreserve 5");

        if (!StrEqual(info, "status") && !StrEqual(info, "reserve_status"))
        {
            CPrintToChat(client, "{olive}[CF]{default} Slot setting: {lightgreen}%s{default}.", displayName);
        }

        Menu_CFSlotsReserve(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_CFSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

// -----------------------------------------------------------------------------
// 10. MOVEMENT
// -----------------------------------------------------------------------------

void KirinAirJump_GetModeName(int mode, char[] output, int maxlen)
{
    switch (mode)
    {
        case 0: strcopy(output, maxlen, "OFF");
        case 1: strcopy(output, maxlen, "4 Air Jumps");
        case 2: strcopy(output, maxlen, "Infinite Jump");
        case 3: strcopy(output, maxlen, "Low Gravity");
        case 4: strcopy(output, maxlen, "Vertical Boost");
        case 5: strcopy(output, maxlen, "Forward Dash");
        case 6: strcopy(output, maxlen, "Ground Stomp");
        case 7: strcopy(output, maxlen, "Float");
        case 8: strcopy(output, maxlen, "Reverse Vertical");
        case 9: strcopy(output, maxlen, "Blink Forward");
        case 10: strcopy(output, maxlen, "Super Wave");
        default: strcopy(output, maxlen, "Unknown");
    }
}

void KirinAirJump_RestoreMovementGravity(int client)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client))
        return;

    SetEntityGravity(client, g_fMovementGravity[client]);
}

void KirinAirJump_Reset(int client, bool notify)
{
    if (client <= 0 || client > MaxClients || !IsClientInGame(client))
        return;

    g_bAirJumpEnabled[client] = false;
    g_iAirJumpMode[client] = 0;
    g_iAirJumpCount[client] = 0;
    g_iLastButtons[client] = 0;
    KirinAirJump_RestoreMovementGravity(client);

    if (notify)
        CPrintToChat(client, "{olive}[KM]{default} Air Jump dikembalikan ke {red}OFF{default}.");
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

    Format(buffer, sizeof(buffer), "Wall/Fence Phase: [%s]", g_bGhostWalkEnabled[client] ? "ON" : "OFF");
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

public int Handler_MovementSpeed(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        float scale = StringToFloat(info);
        Movement_SetSpeed(client, scale);
        Menu_MovementSpeed(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MovementSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_MovementGravity(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        float gravity = StringToFloat(info);
        Movement_SetGravity(client, gravity);
        Menu_MovementGravity(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MovementSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_BhopConfig(int client)
{
    Menu menu = new Menu(Handler_BhopConfig);
    menu.SetTitle("== cfg/sourcemod/KirinMenu.cfg ==");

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

public int Handler_BhopConfig(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        strcopy(g_sMovementCfgKey[client], sizeof(g_sMovementCfgKey[]), info);
        Menu_BhopConfigValues(client, info);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MovementSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_BhopConfigValues(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        Movement_SetBhopConfigValue(client, g_sMovementCfgKey[client], StringToFloat(info));
        Menu_BhopConfigValues(client, g_sMovementCfgKey[client]);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_BhopConfig(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_NoclipSettings(int client)
{
    Menu menu = new Menu(Handler_NoclipSettings);
    menu.SetTitle("== Noclip Settings ==");

    char text[96];
    Format(text, sizeof(text), "Noclip: [%s]", (GetEntityMoveType(client) == MOVETYPE_NOCLIP && !g_bGhostWalkEnabled[client]) ? "HIDUP" : "MATI");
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

public int Handler_NoclipSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "toggle"))
        {
            if (!GhostWalk_Stop(client, false, true))
            {
                Menu_NoclipSettings(client);
                return 0;
            }
            SetEntityMoveType(client, (GetEntityMoveType(client) == MOVETYPE_NOCLIP) ? MOVETYPE_WALK : MOVETYPE_NOCLIP);
            Menu_NoclipSettings(client);
        }
        else if (StrEqual(info, "speed"))
            Menu_NoclipSpeed(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MovementSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_NoclipSpeed(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        ConVar speed = FindConVar("sv_noclipspeed");
        if (speed != null)
        {
            speed.SetFloat(StringToFloat(info));
            CPrintToChat(client, "{olive}[KM]{default} Noclip speed: {lightgreen}%s", info);
        }
        Menu_NoclipSpeed(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_NoclipSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_WallPhase(int client)
{
    Menu menu = new Menu(Handler_WallPhase);
    menu.SetTitle("== Wall / Fence Phase ==\nGhost Walk | WASD");
    menu.AddItem("toggle", g_bGhostWalkEnabled[client] ? "Ghost Walk: ON" : "Ghost Walk: OFF");
    menu.AddItem("help", "Controls / Help");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_WallPhase(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "toggle"))
        {
            if (g_bGhostWalkEnabled[client]) GhostWalk_Stop(client, false, true);
            else GhostWalk_Start(client);
        }
        else if (StrEqual(info, "help"))
        {
            CPrintToChat(client, "{olive}[KM]{default} Ghost Walk: ON sekali, kemudian jalan WASD untuk tembus dinding/pagar. Space = lompat, Ctrl = tunduk, Shift = jalan perlahan.");
            CPrintToChat(client, "{olive}[KM]{default} Keluar dari dinding sebelum OFF. Arah pandangan atas/bawah tidak menerbangkan pemain.");
        }
        Menu_WallPhase(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MovementSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_AirJumpList(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle"))
        {
            if (g_bAirJumpEnabled[client] && g_iAirJumpMode[client] > 0)
            {
                if (g_iAirJumpMode[client] == 3)
                    KirinAirJump_RestoreMovementGravity(client);

                g_bAirJumpEnabled[client] = false;
                g_iAirJumpCount[client] = 0;
                CPrintToChat(client, "{olive}[KM]{default} Air Jump kini: {red}OFF");
            }
            else
            {
                if (g_iAirJumpMode[client] <= 0)
                    g_iAirJumpMode[client] = 1;

                g_bAirJumpEnabled[client] = true;

                char modeName[40];
                KirinAirJump_GetModeName(g_iAirJumpMode[client], modeName, sizeof(modeName));
                CPrintToChat(client, "{olive}[KM]{default} Air Jump kini: {lightgreen}ON {default}(%s)", modeName);
            }

            Menu_AirJumpList(client);
            return 0;
        }

        if (StrEqual(info, "reset"))
        {
            KirinAirJump_Reset(client, true);
            Menu_AirJumpList(client);
            return 0;
        }

        if (StrEqual(info, "current"))
        {
            Menu_AirJumpList(client);
            return 0;
        }

        int pickedMode = StringToInt(info);
        if (pickedMode >= 1 && pickedMode <= 10)
        {
            int oldMode = g_iAirJumpMode[client];

            if (oldMode == 3 && pickedMode != 3)
                KirinAirJump_RestoreMovementGravity(client);

            g_iAirJumpMode[client] = pickedMode;
            g_bAirJumpEnabled[client] = true;
            g_iAirJumpCount[client] = 0;

            char modeName[40];
            KirinAirJump_GetModeName(pickedMode, modeName, sizeof(modeName));
            CPrintToChat(client, "{olive}[KM]{default} Air Jump Mode: {lightgreen}%s", modeName);
        }

        Menu_AirJumpList(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MovementSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

public int Handler_MovementSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "speed_menu"))
        {
            Menu_MovementSpeed(client);
            return 0;
        }
        else if (StrEqual(info, "gravity_menu"))
        {
            Menu_MovementGravity(client);
            return 0;
        }
        else if (StrEqual(info, "noclip_menu"))
        {
            Menu_NoclipSettings(client);
            return 0;
        }
        else if (StrEqual(info, "bhop_cfg"))
        {
            Menu_BhopConfig(client);
            return 0;
        }
        else if (StrEqual(info, "bhop_toggle"))
        {
            g_bBhopEnabled[client] = !g_bBhopEnabled[client];
            CPrintToChat(client, "{olive}[KM]{default} Auto Bhop kini: %s", g_bBhopEnabled[client] ? "{olive}HIDUP" : "{red}MATI");
        }
        else if (StrEqual(info, "djump_toggle"))
        {
            g_bDJumpEnabled[client] = !g_bDJumpEnabled[client];
            CPrintToChat(client, "{olive}[KM]{default} Double Jump kini: %s", g_bDJumpEnabled[client] ? "{olive}HIDUP" : "{red}MATI");
        }
        else if (StrEqual(info, "climb_toggle"))
        {
            g_bClimbEnabled[client] = !g_bClimbEnabled[client];
            CPrintToChat(client, "{olive}[KM]{default} Wall Climb kini: %s", g_bClimbEnabled[client] ? "{olive}HIDUP" : "{red}MATI");
        }
        else if (StrEqual(info, "open_airjump_menu"))
        {
            Menu_AirJumpList(client);
            return 0;
        }
        else if (StrEqual(info, "phase_menu"))
        {
            Menu_WallPhase(client);
            return 0;
        }
        else if (StrEqual(info, "reset_move"))
        {
            Movement_Reset(client);
        }

        Menu_MovementSettings(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Command_SPMMain(client, 0);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_MapControl(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "mc_checkpoint"))
        {
            Menu_MapControlCheckpoint(client);
            return 0;
        }
        else if (StrEqual(info, "mc_door"))
        {
            Menu_MapControlDoor(client);
            return 0;
        }
        else if (StrEqual(info, "mc_elevator"))
        {
            Menu_MapControlElevator(client);
            return 0;
        }
        else if (StrEqual(info, "mc_button"))
        {
            Menu_MapControlButton(client);
            return 0;
        }
        else if (StrEqual(info, "mc_relay"))
        {
            Menu_MapControlRelay(client);
            return 0;
        }
        else if (StrEqual(info, "mc_finale"))
        {
            Menu_MapControlFinale(client);
            return 0;
        }
        else if (StrEqual(info, "mc_car_alarm"))
        {
            Menu_MapControlCarAlarm(client);
            return 0;
        }
        else if (StrEqual(info, "mc_security_alarm"))
        {
            Menu_MapControlSecurityAlarm(client);
            return 0;
        }
        else if (StrEqual(info, "mc_trigger"))
        {
            Menu_MapControlTrigger(client);
            return 0;
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlBrowser(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        MapControlType filter = MapCtrl_None;

        if (StrEqual(info, "browse_checkpoint"))
            filter = MapCtrl_Checkpoint;
        else if (StrEqual(info, "browse_door"))
            filter = MapCtrl_Door;
        else if (StrEqual(info, "browse_mover"))
            filter = MapCtrl_Mover;
        else if (StrEqual(info, "browse_button"))
            filter = MapCtrl_Button;
        else if (StrEqual(info, "browse_relay"))
            filter = MapCtrl_Relay;
        else if (StrEqual(info, "browse_finale"))
            filter = MapCtrl_Finale;
        else if (StrEqual(info, "browse_trigger"))
            filter = MapCtrl_Trigger;
        else if (StrEqual(info, "browse_caralarm"))
            filter = MapCtrl_CarAlarm;
        else if (StrEqual(info, "browse_security"))
            filter = MapCtrl_SecurityAlarm;

        Menu_MapControlBrowserEntities(client, filter);
        return 0;
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControl(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_MapControlBrowserEntities(int client, MapControlType filter)
{
    g_iKirinMapBrowserFilter[client] = view_as<int>(filter);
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

public int Handler_MapControlBrowserEntities(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        int entity = EntRefToEntIndex(StringToInt(info));

        if (
            entity <= MaxClients ||
            !IsValidEntity(entity) ||
            !MapControl_IsInteractable(entity)
        )
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} {red}Entity sudah tidak sah."
            );

            Menu_MapControlBrowser(client);
            return 0;
        }

        MapControl_PinEntity(client, entity, true);

        // No-aim flow: selecting from browser immediately opens the same
        // context control used by aimed Scan/Pin. Existing aimed flow remains.
        Menu_MapControlContext(client);
        return 0;
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControlBrowser(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlContext(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[48];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "finale_normal_use"))
            MapControl_NormalUseSelectedFinale(client);
        else if (StrEqual(info, "finale_force_start"))
            MapControl_ForceSelectedFinale(client);
        else if (StrEqual(info, "finale_event_info"))
            MapControl_ShowFinaleEventInfo(client);
        else if (StrEqual(info, "checkpoint_use"))
            MapControl_CheckpointUse(client);
        else if (StrEqual(info, "checkpoint_unlock_open"))
            MapControl_CheckpointUnlockOpen(client);
        else if (StrEqual(info, "checkpoint_close_lock"))
            MapControl_CheckpointCloseLock(client);
        else if (StrEqual(info, "elevator_top"))
            MapControl_MoveElevatorFloor(client, "top");
        else if (StrEqual(info, "elevator_bottom"))
            MapControl_MoveElevatorFloor(client, "bottom");
        else if (StrEqual(info, "button_related_info"))
            MapControl_ShowRelatedRelay(client);
        else if (StrEqual(info, "button_related_pin"))
            MapControl_PinRelatedRelay(client);
        else if (StrEqual(info, "button_related_trigger"))
            MapControl_TriggerRelatedRelay(client);
        else if (StrEqual(info, "relay_smart_info"))
            MapControl_ShowRelayInfo(client);
        else if (StrEqual(info, "caralarm_use"))
            MapControl_TriggerCarAlarm(client);
        else if (StrEqual(info, "caralarm_trigger"))
            MapControl_TriggerCarAlarm(client);
        else if (StrEqual(info, "securityalarm_trigger"))
            MapControl_TriggerSecurityAlarm(client);
        else if (StrEqual(info, "securityalarm_reset"))
            MapControl_ResetSecurityAlarm(client);
        else if (StrEqual(info, "input_open"))
            MapControl_RunInput(client, "Open", "OPEN");
        else if (StrEqual(info, "input_close"))
            MapControl_RunInput(client, "Close", "CLOSE");
        else if (StrEqual(info, "input_toggle"))
            MapControl_RunInput(client, "Toggle", "TOGGLE");
        else if (StrEqual(info, "input_lock"))
            MapControl_RunInput(client, "Lock", "LOCK");
        else if (StrEqual(info, "input_unlock"))
            MapControl_RunInput(client, "Unlock", "UNLOCK");
        else if (StrEqual(info, "input_press"))
            MapControl_RunInput(client, "Press", "PRESS");
        else if (StrEqual(info, "input_enable"))
            MapControl_RunInput(client, "Enable", "ENABLE");
        else if (StrEqual(info, "input_disable"))
            MapControl_RunInput(client, "Disable", "DISABLE");
        else if (StrEqual(info, "input_start"))
            MapControl_RunInput(client, "Start", "START");
        else if (StrEqual(info, "input_stop"))
            MapControl_RunInput(client, "Stop", "STOP");
        else if (StrEqual(info, "input_startforward"))
            MapControl_RunInput(client, "StartForward", "START FORWARD");
        else if (StrEqual(info, "input_startbackward"))
            MapControl_RunInput(client, "StartBackward", "START BACKWARD");
        else if (StrEqual(info, "input_trigger"))
            MapControl_RunInput(client, "Trigger", "TRIGGER");
        else if (StrEqual(info, "input_cancelpending"))
            MapControl_RunInput(client, "CancelPending", "CANCEL PENDING");
        else if (StrEqual(info, "input_use"))
            MapControl_RunInput(client, "Use", "USE");

        Menu_MapControlContext(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControlBrowserEntities(client, view_as<MapControlType>(g_iKirinMapBrowserFilter[client]));
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlCheckpoint(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "cp_scan"))
            MapControl_SelectAimedCheckpoint(client);
        else if (StrEqual(info, "cp_use"))
            MapControl_CheckpointUse(client);
        else if (StrEqual(info, "cp_open"))
            MapControl_RunInput(client, "Open", "OPEN");
        else if (StrEqual(info, "cp_close"))
            MapControl_RunInput(client, "Close", "CLOSE");
        else if (StrEqual(info, "cp_lock"))
            MapControl_RunInput(client, "Lock", "LOCK");
        else if (StrEqual(info, "cp_unlock"))
            MapControl_RunInput(client, "Unlock", "UNLOCK");
        else if (StrEqual(info, "cp_info"))
            MapControl_ShowInfo(client);
        else if (StrEqual(info, "cp_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlCheckpoint(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControl(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlDoor(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "door_scan"))
            MapControl_SelectAimedType(client, MapCtrl_Door, "door");
        else if (StrEqual(info, "door_open"))
            MapControl_RunInput(client, "Open", "OPEN");
        else if (StrEqual(info, "door_close"))
            MapControl_RunInput(client, "Close", "CLOSE");
        else if (StrEqual(info, "door_toggle"))
            MapControl_RunInput(client, "Toggle", "TOGGLE");
        else if (StrEqual(info, "door_lock"))
            MapControl_RunInput(client, "Lock", "LOCK");
        else if (StrEqual(info, "door_unlock"))
            MapControl_RunInput(client, "Unlock", "UNLOCK");
        else if (StrEqual(info, "door_info"))
            MapControl_ShowInfo(client);
        else if (StrEqual(info, "door_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlDoor(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControl(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlElevator(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "elev_scan"))
            MapControl_SelectAimedMover(client);
        else if (StrEqual(info, "elev_top"))
            MapControl_MoveElevatorFloor(client, "top");
        else if (StrEqual(info, "elev_bottom"))
            MapControl_MoveElevatorFloor(client, "bottom");
        else if (StrEqual(info, "elev_start"))
            MapControl_RunInput(client, "Start", "START");
        else if (StrEqual(info, "elev_stop"))
            MapControl_RunInput(client, "Stop", "STOP");
        else if (StrEqual(info, "elev_open"))
            MapControl_RunInput(client, "Open", "OPEN");
        else if (StrEqual(info, "elev_close"))
            MapControl_RunInput(client, "Close", "CLOSE");
        else if (StrEqual(info, "elev_info"))
            MapControl_ShowInfo(client);
        else if (StrEqual(info, "elev_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlElevator(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControl(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlFinale(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[48];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "fe_scan"))
            MapControl_SelectFinaleSmart(client);
        else if (StrEqual(info, "fe_use_selected"))
            MapControl_NormalUseSelectedFinale(client);
        else if (StrEqual(info, "fe_force_selected"))
            MapControl_ForceSelectedFinale(client);
        else if (StrEqual(info, "fe_trigger_selected"))
            MapControl_TriggerSelectedEvent(client);
        else if (StrEqual(info, "fe_info"))
            MapControl_ShowFinaleEventInfo(client);
        else if (StrEqual(info, "fe_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlFinale(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControl(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlFinaleBrowser(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        int ref = StringToInt(info);
        int entity = EntRefToEntIndex(ref);

        if (
            entity > MaxClients &&
            IsValidEntity(entity) &&
            MapControl_GetType(entity) == MapCtrl_Finale
        )
        {
            MapControl_PinEntity(client, entity, false);

            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Finale trigger dipin: {lightgreen}#%d",
                entity
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} {red}Finale trigger sudah tidak sah."
            );
        }

        Menu_MapControlFinaleBrowser(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControlFinale(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlEventBrowser(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        int ref = StringToInt(info);
        int entity = EntRefToEntIndex(ref);

        if (
            entity > MaxClients &&
            IsValidEntity(entity) &&
            MapControl_IsEventBrowserEntity(entity)
        )
        {
            MapControl_PinEntity(client, entity, false);

            char classname[64];
            GetEntityClassname(entity, classname, sizeof(classname));

            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} Event entity dipin: {lightgreen}%s",
                classname
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[MapCtrl]{default} {red}Event entity sudah tidak sah."
            );
        }

        Menu_MapControlEventBrowser(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_MapControlFinale(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapControlButton(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[48];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "btn_scan"))
            MapControl_SelectAimedButton(client);
        else if (StrEqual(info, "btn_press"))
            MapControl_RunInput(client, "Press", "PRESS");
        else if (StrEqual(info, "btn_related_trigger"))
            MapControl_TriggerRelatedRelay(client);
        else if (StrEqual(info, "btn_info"))
            MapControl_ShowInfo(client);
        else if (StrEqual(info, "btn_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlButton(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MapControl(client);
    else if (action == MenuAction_End)
        delete menu;

    return 0;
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

public int Handler_MapControlRelay(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[48];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "relay_scan"))
            MapControl_SelectAimedRelay(client);
        else if (StrEqual(info, "relay_trigger"))
            MapControl_RunInput(client, "Trigger", "TRIGGER");
        else if (StrEqual(info, "relay_cancel"))
            MapControl_RunInput(client, "CancelPending", "CANCEL PENDING");
        else if (StrEqual(info, "relay_info"))
            MapControl_ShowRelayInfo(client);
        else if (StrEqual(info, "relay_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlRelay(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MapControl(client);
    else if (action == MenuAction_End)
        delete menu;

    return 0;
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

public int Handler_MapControlCarAlarm(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "car_scan"))
            MapControl_SelectAimedCarAlarm(client);
        else if (StrEqual(info, "car_use"))
            MapControl_TriggerCarAlarm(client);
        else if (StrEqual(info, "car_trigger"))
            MapControl_TriggerCarAlarm(client);
        else if (StrEqual(info, "car_info"))
            MapControl_ShowInfo(client);
        else if (StrEqual(info, "car_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlCarAlarm(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MapControl(client);
    else if (action == MenuAction_End)
        delete menu;

    return 0;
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

public int Handler_MapControlSecurityAlarm(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "sec_scan"))
            MapControl_SelectAimedSecurityAlarm(client);
        else if (StrEqual(info, "sec_trigger"))
            MapControl_TriggerSecurityAlarm(client);
        else if (StrEqual(info, "sec_reset"))
            MapControl_ResetSecurityAlarm(client);
        else if (StrEqual(info, "sec_use"))
            MapControl_RunInput(client, "Use", "USE");
        else if (StrEqual(info, "sec_info"))
            MapControl_ShowInfo(client);
        else if (StrEqual(info, "sec_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlSecurityAlarm(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MapControl(client);
    else if (action == MenuAction_End)
        delete menu;

    return 0;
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

public int Handler_MapControlTrigger(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "trigger_scan"))
            MapControl_SelectAimedType(client, MapCtrl_Trigger, "trigger");
        else if (StrEqual(info, "trigger_toggle"))
            MapControl_RunInput(client, "Toggle", "TOGGLE");
        else if (StrEqual(info, "trigger_enable"))
            MapControl_RunInput(client, "Enable", "ENABLE");
        else if (StrEqual(info, "trigger_disable"))
            MapControl_RunInput(client, "Disable", "DISABLE");
        else if (StrEqual(info, "trigger_info"))
            MapControl_ShowInfo(client);
        else if (StrEqual(info, "trigger_release"))
            MapControl_ReleaseTarget(client, true);

        Menu_MapControlTrigger(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_MapControl(client);
    else if (action == MenuAction_End)
        delete menu;

    return 0;
}


// -----------------------------------------------------------------------------
// 14. PRESET BUILDER
// -----------------------------------------------------------------------------

