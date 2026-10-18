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
    menu.AddItem("km2_integrated", "Gameplay Addons");
    menu.AddItem("map_control", "Map Control");
    menu.ExitButton = true;
    DisplayMenuRemembered(client, menu);
    return Plugin_Handled;
}

public int Handler_SPMMain(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "spawn")) Menu_Spawn(client);
        else if (StrEqual(info, "warp_menu")) Menu_WarpSettings(client);
        else if (StrEqual(info, "survivor_actions")) Menu_SurvivorActions(client);
		else if (StrEqual(info, "guns")) Menu_Guns(client);
        else if (StrEqual(info, "maps")) Menu_Maps(client);
		else if (StrEqual(info, "safezone")) SafezoneMenu(client);
        else if (StrEqual(info, "display_settings")) Menu_DisplaySettings(client);
        else if (StrEqual(info, "vote")) Menu_VoteSystem(client);
        else if (StrEqual(info, "movement")) Menu_MovementSettings(client);
        else if (StrEqual(info, "woeve")) Menu_WorldEvents(client);
        else if (StrEqual(info, "builder_menu"))
        {
            // Do not hard-gate this bridge on command detection. If Builder is
            // loaded, SourceMod routes the command normally; if it is absent,
            // only this command fails and the rest of Kirin Menu stays intact.
            FakeClientCommand(client, "sm_kirinbuilder");
        }
        else if (StrEqual(info, "km2_integrated")) KM2_Main(client);
        else if (StrEqual(info, "map_control")) Menu_MapControl(client);

    } else if (action == MenuAction_Cancel) {
        if (item == MenuCancel_Timeout || item == MenuCancel_Interrupted) {
            Command_SPMMain(client, 0);
        }
    } 
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}


// -----------------------------------------------------------------------------
// 02A. ADMIN MENU -> DIAGNOSTICS / SCAN
// -----------------------------------------------------------------------------
// Runtime diagnostics only. Reports are written under addons/sourcemod/logs/.
// This does not change gameplay CVar values or spawn/remove entities.

void KirinScan_WriteCommand(File file, const char[] command)
{
    bool ready = KirinExternal_CommandReady(command);
    file.WriteLine("[%s] Command: %s", ready ? "OK" : "MISSING", command);
}

void KirinScan_WriteNative(File file, const char[] nativeName)
{
    bool ready = KirinExternal_NativeReady(nativeName);
    file.WriteLine("[%s] Native : %s", ready ? "OK" : "MISSING", nativeName);
}

void KirinScan_WriteConVar(File file, const char[] cvarName)
{
    ConVar cvar = FindConVar(cvarName);
    if (cvar != null)
    {
        char value[128];
        cvar.GetString(value, sizeof(value));
        file.WriteLine("[OK] CVar   : %s = %s", cvarName, value);
    }
    else
    {
        file.WriteLine("[MISSING] CVar: %s", cvarName);
    }
}

void KirinMenu_RunScan(int client)
{
    char logPath[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, logPath, sizeof(logPath), "logs/kirin_menu_scan.txt");

    File file = OpenFile(logPath, "w");
    if (file == null)
    {
        if (client > 0 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{olive}[Kirin Scan]{default} Gagal buka {red}logs/kirin_menu_scan.txt");
        else
            PrintToServer("[Kirin Scan] Failed to open logs/kirin_menu_scan.txt");
        return;
    }

    char stamp[64], mapName[64];
    FormatTime(stamp, sizeof(stamp), "%Y-%m-%d %H:%M:%S", GetTime());
    GetCurrentMap(mapName, sizeof(mapName));

    file.WriteLine("============================================================");
    file.WriteLine(" KIRIN MENU RUNTIME SCAN");
    file.WriteLine(" Time: %s", stamp);
    file.WriteLine(" Map : %s", mapName);
    file.WriteLine("============================================================");
    file.WriteLine("");

    file.WriteLine("[MAIN MENU ROUTES IN THIS BUILD]");
    file.WriteLine("[BUILT-IN] Admin Menu");
    file.WriteLine("[BUILT-IN] Infected Menu");
    file.WriteLine("[BUILT-IN] Warp Settings");
    file.WriteLine("[BUILT-IN] Survivor Menu");
    file.WriteLine("[BUILT-IN] Survivor Menu -> Gameplay / Fun Player Controls");
    file.WriteLine("[BRIDGE]   Survivor Actions -> Incap / Chase [Admin System]");
    file.WriteLine("[BUILT-IN] Weapons Menu");
    file.WriteLine("[BUILT-IN] Maps Menu");
    file.WriteLine("[BUILT-IN] Safezone Menu");
    file.WriteLine("[BUILT-IN] World Events");
    file.WriteLine("[BUILT-IN] Display Menu");
    file.WriteLine("[BUILT-IN] Display Menu -> CVar Controls");
    file.WriteLine("[BUILT-IN] Movement Menu");
    file.WriteLine("[BRIDGE]   Builder Menu -> sm_kirinbuilder");
    file.WriteLine("[BUILT-IN] Map Control");
    file.WriteLine("[BUILT-IN] Admin Menu -> Diagnostics / Scan");
    file.WriteLine("[BUILT-IN] Admin Menu -> Manage Admins / Ban [SourceMod Native]");
    file.WriteLine("");

    file.WriteLine("[CRITICAL ROUTE CHECKLIST]");
    file.WriteLine("[BUILT-IN] Infected Menu -> Greater Witch");
    file.WriteLine("[BUILT-IN] World Events -> Gun Cabinet Menu");
    file.WriteLine("[BUILT-IN] World Events -> Flare Gun Menu");
    file.WriteLine("[BUILT-IN] World Events -> Flare Manager");
    file.WriteLine("[BUILT-IN] Display Menu -> Flashlight");
    file.WriteLine("[BUILT-IN] Movement Menu -> Noclip Settings");
    file.WriteLine("");

    file.WriteLine("[COMMAND BRIDGES]");
    KirinScan_WriteCommand(file, "sm_menu");
    KirinScan_WriteCommand(file, "sm_spm");
    KirinScan_WriteCommand(file, "sm_kirinmenu_scan");
    KirinScan_WriteCommand(file, "sm_kirinbuilder");
    KirinScan_WriteCommand(file, "sm_kirinbuilder_scan");
    KirinScan_WriteCommand(file, "sm_greaterwitch");
    KirinScan_WriteCommand(file, "sm_ammo_spawn");
    KirinScan_WriteCommand(file, "sm_mg");
    KirinScan_WriteCommand(file, "sm_mgfire");
    KirinScan_WriteCommand(file, "sm_barricade_add");
    KirinScan_WriteCommand(file, "sm_closet");
    KirinScan_WriteCommand(file, "sm_light");
    KirinScan_WriteCommand(file, "sm_lightbow");
    KirinScan_WriteCommand(file, "sm_lightclient");
    KirinScan_WriteCommand(file, "sm_lightbots");
    KirinScan_WriteConVar(file, "l4d_flashlight_bots");
    KirinScan_WriteCommand(file, "sm_flare");
    KirinScan_WriteCommand(file, "sm_flareme");
    KirinScan_WriteCommand(file, "sm_flareclient");
    KirinScan_WriteCommand(file, "sm_flareground");
    KirinScan_WriteCommand(file, "sm_flaresave");
    KirinScan_WriteCommand(file, "sm_flareset");
    KirinScan_WriteCommand(file, "sm_flareglow");
    KirinScan_WriteCommand(file, "sm_flarelist");
    KirinScan_WriteCommand(file, "sm_flaredel");
    KirinScan_WriteCommand(file, "sm_flareclear");
    KirinScan_WriteCommand(file, "sm_flarewipe");
    file.WriteLine("");

    file.WriteLine("[OPTIONAL MENU NATIVES]");
    KirinScan_WriteNative(file, "Lamp_ShowMenu");
    KirinScan_WriteNative(file, "GunCabinet_ShowMenu");
    KirinScan_WriteNative(file, "FlareGun_ShowMenu");
    file.WriteLine("");

    file.WriteLine("[MOVEMENT / NOCLIP]");
    KirinScan_WriteConVar(file, "sv_noclipspeed");
    KirinScan_WriteConVar(file, "l4d2_movement_bhop_speed");
    KirinScan_WriteConVar(file, "l4d2_movement_bhop_maxspeed");
    KirinScan_WriteConVar(file, "l4d2_movement_djump_height");
    KirinScan_WriteConVar(file, "l4d2_movement_climb_speed");
    KirinScan_WriteConVar(file, "l4d2_movement_climb_distance");
    file.WriteLine("");

    file.WriteLine("[NOTES]");
    file.WriteLine("- BUILT-IN = route is part of this Kirin Menu source build.");
    file.WriteLine("- BRIDGE/MISSING status is runtime availability of external commands/natives.");
    file.WriteLine("- This scanner does not alter gameplay state.");
    file.WriteLine("============================================================");

    delete file;

    if (client > 0 && client <= MaxClients && IsClientInGame(client))
        CPrintToChat(client, "{olive}[Kirin Scan]{default} Menu scan siap: {lightgreen}addons/sourcemod/logs/kirin_menu_scan.txt");
    else
        PrintToServer("[Kirin Scan] Menu scan complete: addons/sourcemod/logs/kirin_menu_scan.txt");
}

public Action Command_KirinMenuScan(int client, int args)
{
    KirinMenu_RunScan(client);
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

public int Handler_KirinDiagnostics(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "scan_menu"))
        {
            KirinMenu_RunScan(client);
        }
        else if (StrEqual(info, "scan_builder"))
        {
            if (KirinExternal_CommandReady("sm_kirinbuilder_scan"))
                FakeClientCommand(client, "sm_kirinbuilder_scan");
            else
                CPrintToChat(client, "{olive}[Kirin Scan]{default} Command {red}sm_kirinbuilder_scan{default} tidak dijumpai.");
        }
        else if (StrEqual(info, "scan_both"))
        {
            KirinMenu_RunScan(client);

            if (KirinExternal_CommandReady("sm_kirinbuilder_scan"))
                FakeClientCommand(client, "sm_kirinbuilder_scan");
            else
                CPrintToChat(client, "{olive}[Kirin Scan]{default} Builder scan skipped: {red}sm_kirinbuilder_scan MISSING");
        }

        Menu_KirinDiagnostics(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_VoteSystem(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_VoteSystem(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "v_restart")) Action_VoteRestart(client);
        else if (StrEqual(info, "v_return")) Action_VoteReturn(client);
        else if (StrEqual(info, "kick_menu")) {
            Menu_KickPlayer(client);
            return 0;
        }
        else if (StrEqual(info, "admin_vote_manage")) {
            Menu_AdminVoteManagement(client);
            return 0;
        }
        else if (StrEqual(info, "admin_round")) {
            Menu_AdminRoundManagement(client);
            return 0;
        }
        else if (StrEqual(info, "admin_server")) {
            Menu_AdminServer(client);
            return 0;
        }
        else if (StrEqual(info, "admin_cleanup")) {
            Menu_AdminCleanup(client);
            return 0;
        }
        else if (StrEqual(info, "admin_manage_users")) {
            Menu_KirinManageAdmins(client);
            return 0;
        }
        else if (StrEqual(info, "admin_diagnostics")) {
            Menu_KirinDiagnostics(client);
            return 0;
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Command_SPMMain(client, 0);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_AdminVoteManagement(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "vote_change_map"))
        {
            Menu_AdminVoteMapList(client);
            return 0;
        }
        else if (StrEqual(info, "vote_cancel_sm"))
        {
            Admin_CancelSourceModVote(client);
            Menu_AdminVoteManagement(client);
            return 0;
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_VoteSystem(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminVoteMapList(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char mapCode[64];
        menu.GetItem(item, mapCode, sizeof(mapCode));

        char mapName[96];
        strcopy(mapName, sizeof(mapName), mapCode);

        for (int i = 0; i < sizeof(g_sOfficialMapCodes); i++)
        {
            if (StrEqual(g_sOfficialMapCodes[i], mapCode, false))
            {
                strcopy(mapName, sizeof(mapName), g_sOfficialMapNames[i]);
                break;
            }
        }

        Admin_StartMapVote(client, mapCode, mapName);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_AdminVoteManagement(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

public int Handler_AdminMapVoteResult(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_VoteEnd)
    {
        char winningItem[16];
        menu.GetItem(param1, winningItem, sizeof(winningItem));

        int winningVotes = 0;
        int totalVotes = 0;
        GetMenuVoteInfo(param2, winningVotes, totalVotes);

        int yesVotes = StrEqual(winningItem, "yes", false)
            ? winningVotes
            : totalVotes - winningVotes;

        if (totalVotes > 0 && yesVotes * 2 > totalVotes)
        {
            CPrintToChatAll(
                "{olive}[Admin Vote]{default} PASSED: menukar map ke {lightgreen}%s{default}.",
                g_sAdminVoteMapName
            );
            ServerCommand("changelevel %s", g_sAdminVoteMap);
        }
        else
        {
            CPrintToChatAll(
                "{olive}[Admin Vote]{default} FAILED: {lightgreen}%d{default}/{lightgreen}%d{default} Yes.",
                yesVotes,
                totalVotes
            );
        }
    }
    else if (action == MenuAction_VoteCancel)
    {
        CPrintToChatAll("{olive}[Admin Vote]{default} Vote dibatalkan.");
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminRoundManagement(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "round_restart"))
        {
            Admin_RestartCurrentRound(client);
            return 0;
        }
        else if (StrEqual(info, "round_survivor_win"))
        {
            Admin_ForceVersusRoundEnd(client, true);
            return 0;
        }
        else if (StrEqual(info, "round_infected_win"))
        {
            Admin_ForceVersusRoundEnd(client, false);
            return 0;
        }
        else if (StrEqual(info, "round_swap_teams"))
        {
            Admin_SwapVersusTeams(client);
            return 0;
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_VoteSystem(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminPlayerStatus(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        int target = GetClientOfUserId(StringToInt(info));
        if (target > 0 && IsClientInGame(target))
        {
            Menu_AdminPlayerStatusDetail(client, target);
            return 0;
        }

        Menu_AdminPlayerStatus(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_VoteSystem(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminPlayerStatusDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_AdminPlayerStatus(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminServer(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "server_status"))
        {
            Menu_AdminServerStatus(client);
            return 0;
        }
        else if (StrEqual(info, "integration_overview"))
        {
            Menu_AdminIntegrationOverview(client);
            return 0;
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_VoteSystem(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminServerStatus(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_AdminServer(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminIntegrationOverview(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64];
        menu.GetItem(item, info, sizeof(info));

        // Actionable integration entries can be handled here when required.
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_AdminServer(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_AdminCleanup(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "cleanup_common"))
            Admin_ClearCommonInfected(client);
        else if (StrEqual(info, "cleanup_si"))
            Admin_ClearSpecialInfected(client);
        else if (StrEqual(info, "cleanup_witch"))
            Admin_ClearWitches(client);
        else if (StrEqual(info, "cleanup_loose_items"))
            Admin_ClearLooseDroppedItems(client);
        else if (StrEqual(info, "cleanup_temp"))
            Admin_ClearTemporaryEffects(client);

        Menu_AdminCleanup(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_VoteSystem(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

// -----------------------------------------------------------------------------
// 03. INFECTED / SPAWN / HORDE
// -----------------------------------------------------------------------------

// Hellwitch frontend: exact variants and ConVars belong to Hellwitch_redo.sp.
// Keep the built-in/normal Witch and the plugin's spawn logic unchanged.
void Hellwitch_PrintStatus(int client)
{
    bool special = KirinExternal_CommandReady("sm_hellwitch");
    bool greater = KirinExternal_CommandReady("sm_greaterwitch");
    ConVar variants = FindConVar("hwr_witch_variants");
    ConVar chance = FindConVar("hwr_witch_variant_chance");
    ConVar natural = FindConVar("hwr_witch_special_chance");
    ConVar announce = FindConVar("hwr_witch_variant_announce");

    CPrintToChat(client,
        "{olive}[Hellwitch]{default} Spawn Variants: %s | Greater: %s",
        special ? "{lightgreen}READY" : "{red}MISSING",
        greater ? "{lightgreen}READY" : "{red}MISSING");
    if (variants != null && chance != null && natural != null && announce != null)
    {
        CPrintToChat(client,
            "{olive}[Hellwitch]{default} Variants: %s | Natural Special: {blue}%d%%{default} | Type: {blue}%d%%{default} | Announce: %s",
            variants.BoolValue ? "{lightgreen}ON" : "{red}OFF",
            natural.IntValue, chance.IntValue,
            announce.BoolValue ? "{lightgreen}ON" : "{red}OFF");
    }
    else
        CPrintToChat(client,
            "{olive}[Hellwitch]{default} {red}CVar Hellwitch_redo tidak ditemui. Semak plugin.");
}

// Integration status is displayed in a proper submenu so the menu never
// disappears when an admin checks whether the Hellwitch backend is loaded.
void Menu_HellwitchIntegration(int client, bool fromSettings)
{
    Menu menu = new Menu(Handler_HellwitchIntegration);
    menu.SetTitle("== Hellwitch | Integration ==");

    bool variantsReady = KirinExternal_CommandReady("sm_hellwitch");
    bool greaterReady = KirinExternal_CommandReady("sm_greaterwitch");
    ConVar variants = FindConVar("hwr_witch_variants");
    ConVar natural = FindConVar("hwr_witch_special_chance");
    ConVar chance = FindConVar("hwr_witch_variant_chance");
    ConVar announce = FindConVar("hwr_witch_variant_announce");

    char label[96];
    Format(label, sizeof(label), "Variant command: %s", variantsReady ? "READY" : "MISSING");
    menu.AddItem("status_variant_cmd", label, ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "Greater command: %s", greaterReady ? "READY" : "MISSING");
    menu.AddItem("status_greater_cmd", label, ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "100 variants: %s",
        variants == null ? "MISSING" : (variants.BoolValue ? "ON" : "OFF"));
    menu.AddItem("status_variants", label, ITEMDRAW_DISABLED);

    char naturalValue[20], variantValue[20];
    if (natural != null)
        Format(naturalValue, sizeof(naturalValue), "%d%%", natural.IntValue);
    else
        strcopy(naturalValue, sizeof(naturalValue), "MISSING");

    if (chance != null)
        Format(variantValue, sizeof(variantValue), "%d%%", chance.IntValue);
    else
        strcopy(variantValue, sizeof(variantValue), "MISSING");

    Format(label, sizeof(label), "Chance: Natural %s | Type %s", naturalValue, variantValue);
    menu.AddItem("status_chance", label, ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "Announcements: %s",
        announce == null ? "MISSING" : (announce.BoolValue ? "ON" : "OFF"));
    menu.AddItem("status_announce", label, ITEMDRAW_DISABLED);

    menu.AddItem(fromSettings ? "refresh_settings" : "refresh_main", "Refresh Status");
    menu.AddItem(fromSettings ? "return_settings" : "return_main",
        fromSettings ? "Back to Witch Settings" : "Back to Hellwitch Menu");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

void Hellwitch_ReturnFromIntegration(int client, Menu menu)
{
    char info[32];
    menu.GetItem(menu.ItemCount - 1, info, sizeof(info));
    if (StrEqual(info, "return_settings"))
        Menu_HellwitchSettings(client);
    else
        Menu_Hellwitch(client);
}

public int Handler_HellwitchIntegration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "refresh_settings") || StrEqual(info, "refresh_main"))
            Menu_HellwitchIntegration(client, StrEqual(info, "refresh_settings"));
        else
            Hellwitch_ReturnFromIntegration(client, menu);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Hellwitch_ReturnFromIntegration(client, menu);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_Hellwitch(int client)
{
    Menu menu = new Menu(Handler_Hellwitch);
    menu.SetTitle("== Hellwitch | Main Menu ==");

    bool variantReady = KirinExternal_CommandReady("sm_hellwitch");
    bool greaterReady = KirinExternal_CommandReady("sm_greaterwitch");
    menu.AddItem("spawn", "Spawn Witch Types (102)",
        (variantReady || greaterReady) ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("settings", "Witch Settings",
        FindConVar("hwr_witch_variants") != null ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("check", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_Hellwitch(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "spawn"))
        {
            Menu_HellwitchSpawn(client);
            return 0;
        }
        if (StrEqual(info, "settings"))
        {
            Menu_HellwitchSettings(client);
            return 0;
        }
        if (StrEqual(info, "check"))
        {
            Menu_HellwitchIntegration(client, false);
            return 0;
        }
        Menu_Hellwitch(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_Spawn(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

// SourceMod already numbers the menu rows; variant IDs remain in item data.
// The Hellwitch backend owns IDs 1-100. No variants are implemented here.
void Hellwitch_VariantLabel(int witchType, char[] output, int maxlen)
{
    static const char originals[][] = {"Ember", "Frost", "Storm", "Plague", "Blood", "Shadow", "Berserker", "Siren", "Grave", "Void", "Queen", "Soul"};
    static const char families[][] = {"Cinder", "Glacier", "Volt", "Blight", "Leech", "Wraith", "Fury", "Banshee"};
    static const char traits[][] = {"Swift", "Bulwark", "Reach", "Ruin", "Siphon", "Veil", "Quake", "Scorch", "Chill", "Echo", "Caller"};

    if(witchType >= 1 && witchType <= 12)
        Format(output, maxlen, "%s Witch", originals[witchType - 1]);
    else if(witchType >= 13 && witchType <= 100)
    {
        int index = witchType - 13;
        Format(output, maxlen, "%s %s Witch",
            families[index / 11], traits[index % 11]);
    }
    else
        strcopy(output, maxlen, "Unknown Witch");
}

void Menu_HellwitchSpawn(int client)
{
    Menu menu = new Menu(Handler_HellwitchSpawn);
    menu.SetTitle("== Hellwitch | Spawn Groups ==");

    int variantDraw = KirinExternal_CommandReady("sm_hellwitch") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;
    menu.AddItem("hell", "Hell Witch (Original)", variantDraw);
    menu.AddItem("greater", "Greater Hell Witch (Soul)",
        KirinExternal_CommandReady("sm_greaterwitch") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("classic", "Classic 12 Variants", variantDraw);
    menu.AddItem("0", "Cinder Witches (11 types)", variantDraw);
    menu.AddItem("1", "Glacier Witches (11 types)", variantDraw);
    menu.AddItem("2", "Volt Witches (11 types)", variantDraw);
    menu.AddItem("3", "Blight Witches (11 types)", variantDraw);
    menu.AddItem("4", "Leech Witches (11 types)", variantDraw);
    menu.AddItem("5", "Wraith Witches (11 types)", variantDraw);
    menu.AddItem("6", "Fury Witches (11 types)", variantDraw);
    menu.AddItem("7", "Banshee Witches (11 types)", variantDraw);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_HellwitchSpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "classic"))
        {
            Menu_HellwitchVariantGroup(client, -1);
            return 0;
        }
        if (StrEqual(info, "hell") || StrEqual(info, "greater"))
        {
            if (StrEqual(info, "greater") && KirinExternal_CommandReady("sm_greaterwitch"))
            {
                FakeClientCommand(client, "sm_greaterwitch");
                CPrintToChat(client, "{olive}[Hellwitch]{default} Greater Witch dipanggil secara manual.");
            }
            else if (StrEqual(info, "hell") && KirinExternal_CommandReady("sm_hellwitch"))
            {
                FakeClientCommand(client, "sm_hellwitch hell");
                CPrintToChat(client, "{olive}[Hellwitch]{default} Original Hell Witch dipanggil.");
            }
            else
                Hellwitch_PrintStatus(client);
            Menu_HellwitchSpawn(client);
            return 0;
        }

        int family = StringToInt(info);
        if(family >= 0 && family < 8)
        {
            Menu_HellwitchVariantGroup(client, family);
            return 0;
        }
        Menu_HellwitchSpawn(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_Hellwitch(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_HellwitchVariantGroup(int client, int family)
{
    if(family < -1 || family >= 8)
    {
        Menu_HellwitchSpawn(client);
        return;
    }

    Menu menu = new Menu(Handler_HellwitchVariantGroup);
    static const char families[][] = {"Cinder", "Glacier", "Volt", "Blight", "Leech", "Wraith", "Fury", "Banshee"};
    char title[100];
    if(family == -1)
        strcopy(title, sizeof(title), "== Hellwitch | Classic 1-12 ==");
    else
        Format(title, sizeof(title), "== Hellwitch | %s ==", families[family]);
    menu.SetTitle(title);

    int first = (family == -1) ? 1 : 13 + family * 11;
    int last = (family == -1) ? 12 : first + 10;
    int access = KirinExternal_CommandReady("sm_hellwitch") ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED;
    char id[12], label[64];
    for(int witchType = first; witchType <= last; witchType++)
    {
        IntToString(witchType, id, sizeof(id));
        Hellwitch_VariantLabel(witchType, label, sizeof(label));
        menu.AddItem(id, label, access);
    }
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_HellwitchVariantGroup(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[12];
        menu.GetItem(item, info, sizeof(info));
        int witchType = StringToInt(info);
        if(witchType >= 1 && witchType <= 100 && KirinExternal_CommandReady("sm_hellwitch"))
        {
            FakeClientCommand(client, "sm_hellwitch %d", witchType);
            char label[64];
            Hellwitch_VariantLabel(witchType, label, sizeof(label));
            CPrintToChat(client, "{olive}[Hellwitch]{default} Spawn request: {lightgreen}%s", label);
        }
        else
            Hellwitch_PrintStatus(client);

        if(witchType >= 1 && witchType <= 100)
            Menu_HellwitchVariantGroup(client, witchType <= 12 ? -1 : (witchType - 13) / 11);
        else
            Menu_HellwitchSpawn(client);
    }
    else if(action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_HellwitchSpawn(client);
    else if(action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_HellwitchSettings(int client)
{
    Menu menu = new Menu(Handler_HellwitchSettings);
    menu.SetTitle("== Hellwitch | Settings ==");

    ConVar variants = FindConVar("hwr_witch_variants");
    ConVar announce = FindConVar("hwr_witch_variant_announce");
    ConVar chance = FindConVar("hwr_witch_variant_chance");
    ConVar natural = FindConVar("hwr_witch_special_chance");
    char label[96];

    Format(label, sizeof(label), "Expanded Witch Variants: [%s]",
        variants == null ? "MISSING" : (variants.BoolValue ? "ON" : "OFF"));
    menu.AddItem("variants", label, variants != null ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    Format(label, sizeof(label), "Announce Witch Spawns: [%s]",
        announce == null ? "MISSING" : (announce.BoolValue ? "ON" : "OFF"));
    menu.AddItem("announce", label, announce != null ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    if (natural != null)
        Format(label, sizeof(label), "Natural Hellwitch Chance: %d%%", natural.IntValue);
    else
        strcopy(label, sizeof(label), "Natural Hellwitch Chance: [MISSING]");
    menu.AddItem("natural_chance", label, natural != null ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    if (chance != null)
        Format(label, sizeof(label), "Expanded Type Chance: %d%%", chance.IntValue);
    else
        strcopy(label, sizeof(label), "Expanded Type Chance: [MISSING]");
    menu.AddItem("chance", label, chance != null ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.AddItem("check", "Check Integration");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_HellwitchSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "natural_chance"))
        {
            Menu_HellwitchNaturalChance(client);
            return 0;
        }
        if (StrEqual(info, "chance"))
        {
            Menu_HellwitchChance(client);
            return 0;
        }
        if (StrEqual(info, "check"))
        {
            Menu_HellwitchIntegration(client, true);
            return 0;
        }
        else
        {
            char cvarName[48];
            strcopy(cvarName, sizeof(cvarName), StrEqual(info, "variants") ?
                "hwr_witch_variants" : "hwr_witch_variant_announce");
            ConVar cvar = FindConVar(cvarName);
            if (cvar != null)
                cvar.SetInt(cvar.IntValue == 0 ? 1 : 0);
        }
        Menu_HellwitchSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_Hellwitch(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

// The separate natural spawn chance controls whether ANY Hellwitch is used;
// even an old config with 85% expanded variants cannot override this gate.
void Menu_HellwitchNaturalChance(int client)
{
    Menu menu = new Menu(Handler_HellwitchNaturalChance);
    menu.SetTitle("== Hellwitch | Natural Chance ==");
    menu.AddItem("0", "0% (Vanilla Witch only)");
    menu.AddItem("5", "5% (Very Rare)");
    menu.AddItem("10", "10% (Rare)");
    menu.AddItem("15", "15% (Default)");
    menu.AddItem("20", "20%");
    menu.AddItem("25", "25%");
    menu.AddItem("50", "50%");
    menu.AddItem("75", "75%");
    menu.AddItem("100", "100% (All Witches special)");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_HellwitchNaturalChance(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        ConVar chance = FindConVar("hwr_witch_special_chance");
        if (chance != null)
            chance.SetInt(StringToInt(info));
        Menu_HellwitchSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_HellwitchSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_HellwitchChance(int client)
{
    Menu menu = new Menu(Handler_HellwitchChance);
    menu.SetTitle("== Hellwitch | Expanded Type Chance ==");
    menu.AddItem("0", "0% (Hell Witch Only)");
    menu.AddItem("10", "10%");
    menu.AddItem("25", "25%");
    menu.AddItem("50", "50%");
    menu.AddItem("75", "75%");
    menu.AddItem("85", "85% (Plugin Default)");
    menu.AddItem("100", "100%");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_HellwitchChance(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        ConVar chance = FindConVar("hwr_witch_variant_chance");
        if (chance != null)
            chance.SetInt(StringToInt(info));
        Menu_HellwitchSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_HellwitchSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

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

    menu.AddItem("hellwitch", "Hellwitch");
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

public int Handler_Cat(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "infected_actions")) {
            Menu_InfectedActions(client);
            return 0;
        }
        if (StrEqual(info, "spawn_plus")) {
            Menu_KirinSpawnHub(client);
            return 0;
        }
        if (StrEqual(info, "population_static")) {
            Menu_InfectedPopulation(client);
            return 0;
        }
        if (StrEqual(info, "everice_tanks")) {
            Menu_EvericeSuperTanks(client);
            return 0;
        }
        if (StrEqual(info, "crazy_jockeys")) {
            if (CrazyJockey_IsLoaded())
                Menu_CrazyJockeys(client);
            else
            {
                CrazyJockey_PrintIntegrationStatus(client);
                Menu_Spawn(client);
            }
            return 0;
        }
        if (StrEqual(info, "time_menu")) {
            Menu_TimeSettings(client);
            return 0;
        }
        if (StrEqual(info, "strong_uncommon")) {
            if (StrongUncommon_IsLoaded())
                Menu_StrongUncommon(client);
            else
            {
                StrongUncommon_PrintStatus(client);
                Menu_Spawn(client);
            }
            return 0;
        }
        if (StrEqual(info, "release_victim")) {
            Menu_ReleaseVictim(client);
            return 0;
        }
        if (StrEqual(info, "witch_aggro")) {
            Menu_WitchAggroManager(client);
            return 0;
        }
        if (StrEqual(info, "hellwitch")) {
            Menu_Hellwitch(client);
            return 0;
        }
        if (StrEqual(info, "human_tank")) {
            Menu_HumanTankControl(client);
            return 0;
        }
        if (StrEqual(info, "playable_witch")) {
            if (PlayableWitch_IsLoaded())
                Menu_PlayableWitch(client);
            else
            {
                PlayableWitch_PrintStatus(client);
                Menu_Spawn(client);
            }
            return 0;
        }
        if (StrEqual(info, "infected_camera")) {
            ConVar cvar = FindConVar("z_view_distance");
            if (cvar != null) {
                int flags = cvar.Flags;
                cvar.Flags = flags & ~FCVAR_CHEAT;
                float currentVal = cvar.FloatValue;
                cvar.SetFloat(currentVal < 0.0 ? 0.0 : -100.0);
                cvar.Flags = flags;
            }
            Menu_Spawn(client);
            return 0;
        }
        if (StrEqual(info, "tank_control")) {
            ConVar cvar = FindConVar("z_frustration");
            if (cvar != null)
                SetConVarInt(cvar, (GetConVarInt(cvar) == 0) ? 1 : 0);
            Menu_Spawn(client);
            return 0;
        }
        if (StrEqual(info, "mutants")) {
            if (KirinExternal_CommandReady("sm_mutantbomb") || KirinExternal_CommandReady("sm_mutants"))
                Menu_MutantHub(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Mutant backend: {red}MISSING");
                Menu_Spawn(client);
            }
            return 0;
        }

        strcopy(g_sCategory, sizeof(g_sCategory), info);

        if (StrEqual(info, "gacha")) {
            Menu_Gacha(client);
        }
        else if (StrEqual(info, "mob")) {
            Menu_Horde(client);
        }
        else {
            // common / uncommon / special
            Menu_Names(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}


// -----------------------------------------------------------------------------
// 03A. SPAWN INFECTED+ HUB
// -----------------------------------------------------------------------------

int KirinSpawn_GetDefaultAmount(int client)
{
    if (client < 1 || client > MaxClients)
        return 10;

    if (g_iKirinSpawnDefaultAmount[client] <= 0)
        g_iKirinSpawnDefaultAmount[client] = 10;

    return g_iKirinSpawnDefaultAmount[client];
}

float KirinSpawn_GetSpreadValue(int client)
{
    if (client < 1 || client > MaxClients)
        return 80.0;

    if (g_iKirinSpawnSpreadMode[client] == KIRIN_SPAWN_SPREAD_TIGHT)
        return 30.0;

    if (g_iKirinSpawnSpreadMode[client] == KIRIN_SPAWN_SPREAD_WIDE)
        return 160.0;

    return 80.0;
}

void KirinSpawn_GetSpreadLabel(int client, char[] buffer, int maxlen)
{
    if (g_iKirinSpawnSpreadMode[client] == KIRIN_SPAWN_SPREAD_TIGHT)
        strcopy(buffer, maxlen, "Tight (±30)");
    else if (g_iKirinSpawnSpreadMode[client] == KIRIN_SPAWN_SPREAD_WIDE)
        strcopy(buffer, maxlen, "Wide (±160)");
    else
        strcopy(buffer, maxlen, "Normal (±80)");
}

void KirinSpawn_GetPlacementLabel(int client, char[] buffer, int maxlen)
{
    if (g_iKirinSpawnPlacement[client] == KIRIN_SPAWN_PLACE_FRONT)
        strcopy(buffer, maxlen, "In Front");
    else if (g_iKirinSpawnPlacement[client] == KIRIN_SPAWN_PLACE_AROUND)
        strcopy(buffer, maxlen, "Around Me");
    else
        strcopy(buffer, maxlen, "Crosshair");
}

void KirinSpawn_Record(
    int client,
    const char[] mode,
    const char[] code,
    const char[] displayName,
    int amount
)
{
    if (client < 1 || client > MaxClients || amount <= 0)
        return;

    for (int i = KIRIN_SPAWN_HISTORY_MAX - 1; i > 0; i--)
    {
        strcopy(
            g_sKirinSpawnHistoryMode[client][i],
            KIRIN_SPAWN_MODE_LEN,
            g_sKirinSpawnHistoryMode[client][i - 1]
        );
        strcopy(
            g_sKirinSpawnHistoryCode[client][i],
            KIRIN_SPAWN_CODE_LEN,
            g_sKirinSpawnHistoryCode[client][i - 1]
        );
        strcopy(
            g_sKirinSpawnHistoryName[client][i],
            KIRIN_SPAWN_NAME_LEN,
            g_sKirinSpawnHistoryName[client][i - 1]
        );
        g_iKirinSpawnHistoryAmount[client][i] = g_iKirinSpawnHistoryAmount[client][i - 1];
    }

    strcopy(g_sKirinSpawnHistoryMode[client][0], KIRIN_SPAWN_MODE_LEN, mode);
    strcopy(g_sKirinSpawnHistoryCode[client][0], KIRIN_SPAWN_CODE_LEN, code);
    strcopy(g_sKirinSpawnHistoryName[client][0], KIRIN_SPAWN_NAME_LEN, displayName);
    g_iKirinSpawnHistoryAmount[client][0] = amount;

    if (g_iKirinSpawnHistoryCount[client] < KIRIN_SPAWN_HISTORY_MAX)
        g_iKirinSpawnHistoryCount[client]++;
}

void KirinSpawn_DoSpecialExact(
    int client,
    const char[] code,
    const char[] displayName,
    int amount,
    bool record
)
{
    for (int i = 0; i < amount; i++)
        ExecuteCheatCommand(client, "z_spawn", code);

    if (record)
        KirinSpawn_Record(client, "special_exact", code, displayName, amount);

    CPrintToChat(
        client,
        "{olive}[Spawn]{default} %s x{lightgreen}%d{default}.",
        displayName,
        amount
    );
}

void KirinSpawn_DoModelExact(
    int client,
    const char[] code,
    const char[] displayName,
    int amount,
    bool record
)
{
    for (int i = 0; i < amount; i++)
        SpawnInfectedByModel(client, code);

    if (record)
        KirinSpawn_Record(client, "model_exact", code, displayName, amount);

    CPrintToChat(
        client,
        "{olive}[Spawn]{default} %s x{lightgreen}%d{default}.",
        displayName,
        amount
    );
}

void KirinSpawn_DoRandomCommonGender(int client, bool female, int amount, bool record)
{
    if (client < 1 || client > MaxClients || amount <= 0)
        return;

    for (int i = 0; i < amount; i++)
    {
        if (female)
        {
            int index = GetRandomInt(0, sizeof(g_sRandomCommonFemaleOnly) - 1);
            SpawnInfectedByModel(client, g_sRandomCommonFemaleOnly[index]);
        }
        else
        {
            int index = GetRandomInt(0, sizeof(g_sRandomCommonMaleOnly) - 1);
            SpawnInfectedByModel(client, g_sRandomCommonMaleOnly[index]);
        }
    }

    if (record)
    {
        KirinSpawn_Record(
            client,
            female ? "random_common_female" : "random_common_male",
            "",
            female ? "Random Female" : "Random Male",
            amount
        );
    }

    CPrintToChat(
        client,
        female
            ? "{olive}[Spawn]{default} Random Female x{lightgreen}%d{default}."
            : "{olive}[Spawn]{default} Random Male x{lightgreen}%d{default}.",
        amount
    );
}

void KirinSpawn_DoRandomExtendedGender(int client, bool female, int amount, bool record)
{
    if (client < 1 || client > MaxClients || amount <= 0)
        return;

    for (int i = 0; i < amount; i++)
    {
        if (female)
        {
            int index = GetRandomInt(0, sizeof(g_sRandomExtendedFemaleOnly) - 1);
            SpawnInfectedByModel(client, g_sRandomExtendedFemaleOnly[index]);
        }
        else
        {
            int index = GetRandomInt(0, sizeof(g_sRandomExtendedMaleOnly) - 1);
            SpawnInfectedByModel(client, g_sRandomExtendedMaleOnly[index]);
        }
    }

    if (record)
    {
        KirinSpawn_Record(
            client,
            female ? "random_extended_female" : "random_extended_male",
            "",
            female ? "Random Extended Female" : "Random Extended Male",
            amount
        );
    }

    CPrintToChat(
        client,
        female
            ? "{olive}[Spawn]{default} Random Extended Female x{lightgreen}%d{default}."
            : "{olive}[Spawn]{default} Random Extended Male x{lightgreen}%d{default}.",
        amount
    );
}

void KirinSpawn_DoRandomSpecialPopGender(int client, bool female, int amount, bool record)
{
    if (client < 1 || client > MaxClients || amount <= 0)
        return;

    for (int i = 0; i < amount; i++)
    {
        if (female)
        {
            int index = GetRandomInt(0, sizeof(g_sRandomSpecialPopFemaleOnly) - 1);
            SpawnInfectedByModel(client, g_sRandomSpecialPopFemaleOnly[index]);
        }
        else
        {
            int index = GetRandomInt(0, sizeof(g_sRandomSpecialPopMaleOnly) - 1);
            SpawnInfectedByModel(client, g_sRandomSpecialPopMaleOnly[index]);
        }
    }

    if (record)
    {
        KirinSpawn_Record(
            client,
            female ? "random_pop_female" : "random_pop_male",
            "",
            female ? "Random Pop Female" : "Random Pop Male",
            amount
        );
    }

    CPrintToChat(
        client,
        female
            ? "{olive}[Spawn]{default} Random Pop Female x{lightgreen}%d{default}."
            : "{olive}[Spawn]{default} Random Pop Male x{lightgreen}%d{default}.",
        amount
    );
}

void KirinSpawn_DoRandomSI(int client, int amount, bool record)
{
    for (int i = 0; i < amount; i++)
    {
        int index = GetRandomInt(0, sizeof(g_sRandomSI) - 1);
        ExecuteCheatCommand(client, "z_spawn_old", g_sRandomSI[index]);
    }

    if (record)
        KirinSpawn_Record(client, "random_si", "", "Random SI", amount);

    CPrintToChat(client, "{olive}[Spawn]{default} Random SI x{lightgreen}%d{default}.", amount);
}

void KirinSpawn_DoRandomBoss(int client, int amount, bool record)
{
    for (int i = 0; i < amount; i++)
    {
        int index = GetRandomInt(0, sizeof(g_sRandomBoss) - 1);
        ExecuteCheatCommand(client, "z_spawn_old", g_sRandomBoss[index]);
    }

    if (record)
        KirinSpawn_Record(client, "random_boss", "", "Random Boss", amount);

    CPrintToChat(client, "{olive}[Spawn]{default} Random Boss x{lightgreen}%d{default}.", amount);
}

void KirinSpawn_DoRandomCommon(int client, int amount, bool record)
{
    for (int i = 0; i < amount; i++)
    {
        int index = GetRandomInt(0, sizeof(g_sRandomCommonMix) - 1);
        SpawnInfectedByModel(client, g_sRandomCommonMix[index]);
    }

    if (record)
        KirinSpawn_Record(client, "random_common", "", "Random Common Mix", amount);

    CPrintToChat(client, "{olive}[Spawn]{default} Random Common x{lightgreen}%d{default}.", amount);
}

void KirinSpawn_DoRandomUncommon(int client, int amount, bool record)
{
    for (int i = 0; i < amount; i++)
    {
        int index = GetRandomInt(0, sizeof(g_sRandomUncommon) - 1);
        SpawnInfectedByModel(client, g_sRandomUncommon[index]);
    }

    if (record)
        KirinSpawn_Record(client, "random_uncommon", "", "Random Uncommon Mix", amount);

    CPrintToChat(client, "{olive}[Spawn]{default} Random Uncommon x{lightgreen}%d{default}.", amount);
}

void KirinSpawn_DoMixedHorde(int client, int amount, bool record)
{
    for (int i = 0; i < amount; i++)
    {
        int kind = GetRandomInt(0, 1);

        if (kind == 0)
        {
            int index = GetRandomInt(0, sizeof(g_sRandomCommonMix) - 1);
            SpawnInfectedByModel(client, g_sRandomCommonMix[index]);
        }
        else if (kind == 1)
        {
            int index = GetRandomInt(0, sizeof(g_sRandomUncommon) - 1);
            SpawnInfectedByModel(client, g_sRandomUncommon[index]);
        }
    }

    if (record)
        KirinSpawn_Record(client, "mixed_horde", "", "Mixed Horde", amount);

    CPrintToChat(client, "{olive}[Spawn]{default} Mixed Horde x{lightgreen}%d{default}.", amount);
}

void KirinSpawn_DoSIMix(int client, bool record)
{
    for (int i = 0; i < sizeof(g_sRandomSI); i++)
        ExecuteCheatCommand(client, "z_spawn_old", g_sRandomSI[i]);

    if (record)
        KirinSpawn_Record(client, "si_mix", "", "SI Mix (All 6)", sizeof(g_sRandomSI));

    CPrintToChat(client, "{olive}[Spawn]{default} SI Mix: semua 6 jenis SI dipanggil.");
}

void KirinSpawn_DoBossMix(int client, bool record)
{
    for (int i = 0; i < sizeof(g_sRandomBoss); i++)
        ExecuteCheatCommand(client, "z_spawn_old", g_sRandomBoss[i]);

    if (record)
        KirinSpawn_Record(client, "boss_mix", "", "Boss Mix (All 3)", sizeof(g_sRandomBoss));

    CPrintToChat(client, "{olive}[Spawn]{default} Boss Mix: Tank + Witch + Witch Bride.");
}

void KirinSpawn_DoAllUncommon(int client, bool record)
{
    for (int i = 0; i < sizeof(g_sRandomUncommon); i++)
        SpawnInfectedByModel(client, g_sRandomUncommon[i]);

    if (record)
        KirinSpawn_Record(client, "uncommon_all", "", "One of Every Uncommon", sizeof(g_sRandomUncommon));

    CPrintToChat(
        client,
        "{olive}[Spawn]{default} One of Every Uncommon: {lightgreen}%d{default} jenis.",
        sizeof(g_sRandomUncommon)
    );
}

void KirinSpawn_DoTheme(
    int client,
    const char[] theme,
    const char[] displayName,
    int amount,
    bool record
)
{
    for (int i = 0; i < amount; i++)
    {
        if (StrEqual(theme, "airport"))
        {
            int index = GetRandomInt(0, sizeof(g_sKirinSpawnThemeAirport) - 1);
            SpawnInfectedByModel(client, g_sKirinSpawnThemeAirport[index]);
        }
        else if (StrEqual(theme, "hospital"))
        {
            int index = GetRandomInt(0, sizeof(g_sKirinSpawnThemeHospital) - 1);
            SpawnInfectedByModel(client, g_sKirinSpawnThemeHospital[index]);
        }
        else if (StrEqual(theme, "rural"))
        {
            int index = GetRandomInt(0, sizeof(g_sKirinSpawnThemeRural) - 1);
            SpawnInfectedByModel(client, g_sKirinSpawnThemeRural[index]);
        }
        else if (StrEqual(theme, "swamp"))
        {
            int index = GetRandomInt(0, sizeof(g_sKirinSpawnThemeSwamp) - 1);
            SpawnInfectedByModel(client, g_sKirinSpawnThemeSwamp[index]);
        }
        else if (StrEqual(theme, "city"))
        {
            int index = GetRandomInt(0, sizeof(g_sKirinSpawnThemeCity) - 1);
            SpawnInfectedByModel(client, g_sKirinSpawnThemeCity[index]);
        }
        else if (StrEqual(theme, "mall"))
        {
            int index = GetRandomInt(0, sizeof(g_sKirinSpawnThemeMallFair) - 1);
            SpawnInfectedByModel(client, g_sKirinSpawnThemeMallFair[index]);
        }
        else if (StrEqual(theme, "rain"))
        {
            int index = GetRandomInt(0, sizeof(g_sKirinSpawnThemeRain) - 1);
            SpawnInfectedByModel(client, g_sKirinSpawnThemeRain[index]);
        }
    }

    if (record)
        KirinSpawn_Record(client, "theme", theme, displayName, amount);

    CPrintToChat(
        client,
        "{olive}[Spawn]{default} Theme {lightgreen}%s{default} x%d.",
        displayName,
        amount
    );
}

void KirinSpawn_ReplayHistory(int client, int historyIndex)
{
    if (
        historyIndex < 0 ||
        historyIndex >= g_iKirinSpawnHistoryCount[client] ||
        historyIndex >= KIRIN_SPAWN_HISTORY_MAX
    )
        return;

    // Copy first because recording the replay shifts the history array.
    char mode[KIRIN_SPAWN_MODE_LEN];
    char code[KIRIN_SPAWN_CODE_LEN];
    char displayName[KIRIN_SPAWN_NAME_LEN];
    int amount = g_iKirinSpawnHistoryAmount[client][historyIndex];

    strcopy(mode, sizeof(mode), g_sKirinSpawnHistoryMode[client][historyIndex]);
    strcopy(code, sizeof(code), g_sKirinSpawnHistoryCode[client][historyIndex]);
    strcopy(displayName, sizeof(displayName), g_sKirinSpawnHistoryName[client][historyIndex]);

    if (StrEqual(mode, "special_exact"))
        KirinSpawn_DoSpecialExact(client, code, displayName, amount, true);
    else if (StrEqual(mode, "model_exact"))
        KirinSpawn_DoModelExact(client, code, displayName, amount, true);
    else if (StrEqual(mode, "random_si"))
        KirinSpawn_DoRandomSI(client, amount, true);
    else if (StrEqual(mode, "random_boss"))
        KirinSpawn_DoRandomBoss(client, amount, true);
    else if (StrEqual(mode, "random_common"))
        KirinSpawn_DoRandomCommon(client, amount, true);
    else if (StrEqual(mode, "random_common_male"))
        KirinSpawn_DoRandomCommonGender(client, false, amount, true);
    else if (StrEqual(mode, "random_common_female"))
        KirinSpawn_DoRandomCommonGender(client, true, amount, true);
    else if (StrEqual(mode, "random_extended_male"))
        KirinSpawn_DoRandomExtendedGender(client, false, amount, true);
    else if (StrEqual(mode, "random_extended_female"))
        KirinSpawn_DoRandomExtendedGender(client, true, amount, true);
    else if (StrEqual(mode, "random_pop_male"))
        KirinSpawn_DoRandomSpecialPopGender(client, false, amount, true);
    else if (StrEqual(mode, "random_pop_female"))
        KirinSpawn_DoRandomSpecialPopGender(client, true, amount, true);
    else if (StrEqual(mode, "random_uncommon"))
        KirinSpawn_DoRandomUncommon(client, amount, true);
    else if (StrEqual(mode, "mixed_horde"))
        KirinSpawn_DoMixedHorde(client, amount, true);
    else if (StrEqual(mode, "si_mix"))
        KirinSpawn_DoSIMix(client, true);
    else if (StrEqual(mode, "boss_mix"))
        KirinSpawn_DoBossMix(client, true);
    else if (StrEqual(mode, "uncommon_all"))
        KirinSpawn_DoAllUncommon(client, true);
    else if (StrEqual(mode, "theme"))
        KirinSpawn_DoTheme(client, code, displayName, amount, true);
}

void KirinSpawn_SetPending(
    int client,
    const char[] mode,
    const char[] code,
    const char[] displayName,
    const char[] returnMenu
)
{
    strcopy(g_sKirinSpawnPendingMode[client], KIRIN_SPAWN_MODE_LEN, mode);
    strcopy(g_sKirinSpawnPendingCode[client], KIRIN_SPAWN_CODE_LEN, code);
    strcopy(g_sKirinSpawnPendingName[client], KIRIN_SPAWN_NAME_LEN, displayName);
    strcopy(g_sKirinSpawnPendingReturn[client], KIRIN_SPAWN_RETURN_LEN, returnMenu);
}

void KirinSpawn_ReturnPending(int client)
{
    if (StrEqual(g_sKirinSpawnPendingReturn[client], "occupation"))
        Menu_KirinCommonOccupation(client);
    else if (StrEqual(g_sKirinSpawnPendingReturn[client], "environment"))
        Menu_KirinCommonEnvironment(client);
    else
        Menu_KirinSpawnHub(client);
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

public int Handler_KirinSpawnHub(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "quick")) Menu_KirinQuickSpawn(client);
        else if (StrEqual(info, "random")) Menu_KirinRandomSpawn(client);
        else if (StrEqual(info, "special_plus")) Menu_KirinSpecialPlus(client);
        else if (StrEqual(info, "common_plus")) Menu_KirinCommonPlus(client);
        else if (StrEqual(info, "uncommon_plus")) Menu_KirinUncommonPlus(client);
        else if (StrEqual(info, "settings")) Menu_KirinSpawnSettings(client);
        else if (StrEqual(info, "recent")) Menu_KirinRecentSpawn(client);
        else if (StrEqual(info, "repeat"))
        {
            KirinSpawn_ReplayHistory(client, 0);
            Menu_KirinSpawnHub(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Spawn(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinQuickSpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        int amount = KirinSpawn_GetDefaultAmount(client);

        if (StrEqual(info, "last")) KirinSpawn_ReplayHistory(client, 0);
        else if (StrEqual(info, "random_si")) KirinSpawn_DoRandomSI(client, amount, true);
        else if (StrEqual(info, "random_boss")) KirinSpawn_DoRandomBoss(client, amount, true);
        else if (StrEqual(info, "random_common")) KirinSpawn_DoRandomCommon(client, amount, true);
        else if (StrEqual(info, "random_uncommon")) KirinSpawn_DoRandomUncommon(client, amount, true);
        else if (StrEqual(info, "mixed_horde")) KirinSpawn_DoMixedHorde(client, amount, true);

        Menu_KirinQuickSpawn(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnHub(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinRandomSpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        menu.GetItem(item, g_sKirinRandomSpawnMode[client], KIRIN_SPAWN_MODE_LEN);
        Menu_KirinRandomSpawnAmount(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnHub(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinRandomSpawnAmount(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        int amount = StrEqual(info, "default")
            ? KirinSpawn_GetDefaultAmount(client)
            : StringToInt(info);

        if (StrEqual(g_sKirinRandomSpawnMode[client], "random_si"))
            KirinSpawn_DoRandomSI(client, amount, true);
        else if (StrEqual(g_sKirinRandomSpawnMode[client], "random_boss"))
            KirinSpawn_DoRandomBoss(client, amount, true);
        else if (StrEqual(g_sKirinRandomSpawnMode[client], "random_common"))
            KirinSpawn_DoRandomCommon(client, amount, true);
        else if (StrEqual(g_sKirinRandomSpawnMode[client], "random_uncommon"))
            KirinSpawn_DoRandomUncommon(client, amount, true);
        else if (StrEqual(g_sKirinRandomSpawnMode[client], "mixed_horde"))
            KirinSpawn_DoMixedHorde(client, amount, true);

        Menu_KirinRandomSpawnAmount(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinRandomSpawn(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinSpecialPlus(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        int amount = KirinSpawn_GetDefaultAmount(client);

        if (StrEqual(info, "random_si"))
        {
            KirinSpawn_DoRandomSI(client, amount, true);
            Menu_KirinSpecialPlus(client);
        }
        else if (StrEqual(info, "si_mix"))
        {
            KirinSpawn_DoSIMix(client, true);
            Menu_KirinSpecialPlus(client);
        }
        else if (StrEqual(info, "random_boss"))
        {
            KirinSpawn_DoRandomBoss(client, amount, true);
            Menu_KirinSpecialPlus(client);
        }
        else if (StrEqual(info, "boss_mix"))
        {
            KirinSpawn_DoBossMix(client, true);
            Menu_KirinSpecialPlus(client);
        }
        else if (StrEqual(info, "original"))
        {
            // Ingat dari mana menu legacy Special dibuka.
            // Back: Special list -> Special Infected Plus -> Spawn Infected.
            strcopy(
                g_sKirinSpawnLegacyReturn[client],
                KIRIN_SPAWN_RETURN_LEN,
                "special_plus"
            );
            strcopy(g_sCategory, sizeof(g_sCategory), "special");
            Menu_Names(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnHub(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinCommonPlus(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        int amount = KirinSpawn_GetDefaultAmount(client);

        if (StrEqual(info, "male"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "common");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_cm");
            strcopy(g_sKirinSpawnLegacyReturn[client], KIRIN_SPAWN_RETURN_LEN, "common_plus");
            Menu_SubCommonMale(client);
        }
        else if (StrEqual(info, "female"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "common");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_cf");
            strcopy(g_sKirinSpawnLegacyReturn[client], KIRIN_SPAWN_RETURN_LEN, "common_plus");
            Menu_SubCommonFemale(client);
        }
        else if (StrEqual(info, "random_male"))
        {
            KirinSpawn_DoRandomCommonGender(client, false, amount, true);
            Menu_KirinCommonPlus(client);
        }
        else if (StrEqual(info, "random_female"))
        {
            KirinSpawn_DoRandomCommonGender(client, true, amount, true);
            Menu_KirinCommonPlus(client);
        }
        else if (StrEqual(info, "occupation"))
        {
            Menu_KirinCommonOccupation(client);
        }
        else if (StrEqual(info, "environment"))
        {
            Menu_KirinCommonEnvironment(client);
        }
        else if (StrEqual(info, "extended"))
        {
            strcopy(
                g_sKirinSpawnLegacyReturn[client],
                KIRIN_SPAWN_RETURN_LEN,
                "common_plus"
            );
            Menu_ExtendedCommon(client);
        }
        else if (StrEqual(info, "random_type"))
        {
            int index = GetRandomInt(0, sizeof(g_sRandomCommonMix) - 1);
            KirinSpawn_DoModelExact(client, g_sRandomCommonMix[index], "Random Common Type", amount, true);
            Menu_KirinCommonPlus(client);
        }
        else if (StrEqual(info, "mixed"))
        {
            KirinSpawn_DoRandomCommon(client, amount, true);
            Menu_KirinCommonPlus(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnHub(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinCommonOccupation(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char code[64], name[64];
        menu.GetItem(item, code, sizeof(code), _, name, sizeof(name));
        KirinSpawn_SetPending(client, "model_exact", code, name, "occupation");
        Menu_KirinPendingAmount(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinCommonPlus(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinCommonEnvironment(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char code[32], name[64];
        menu.GetItem(item, code, sizeof(code), _, name, sizeof(name));
        KirinSpawn_SetPending(client, "theme", code, name, "environment");
        Menu_KirinPendingAmount(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinCommonPlus(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinUncommonPlus(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        int amount = KirinSpawn_GetDefaultAmount(client);

        if (StrEqual(info, "l4d1"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "uncommon");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_uc1");
            strcopy(g_sKirinSpawnLegacyReturn[client], KIRIN_SPAWN_RETURN_LEN, "uncommon_plus");
            Menu_SubUncommonL4D1(client);
        }
        else if (StrEqual(info, "l4d2"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "uncommon");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_uc2");
            strcopy(g_sKirinSpawnLegacyReturn[client], KIRIN_SPAWN_RETURN_LEN, "uncommon_plus");
            Menu_SubUncommonL4D2(client);
        }
        else if (StrEqual(info, "random_type"))
        {
            int index = GetRandomInt(0, sizeof(g_sRandomUncommon) - 1);
            KirinSpawn_DoModelExact(client, g_sRandomUncommon[index], "Random Uncommon Type", amount, true);
            Menu_KirinUncommonPlus(client);
        }
        else if (StrEqual(info, "mixed"))
        {
            KirinSpawn_DoRandomUncommon(client, amount, true);
            Menu_KirinUncommonPlus(client);
        }
        else if (StrEqual(info, "all"))
        {
            KirinSpawn_DoAllUncommon(client, true);
            Menu_KirinUncommonPlus(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnHub(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinPendingAmount(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        int amount = StrEqual(info, "default")
            ? KirinSpawn_GetDefaultAmount(client)
            : StringToInt(info);

        if (StrEqual(g_sKirinSpawnPendingMode[client], "model_exact"))
        {
            KirinSpawn_DoModelExact(
                client,
                g_sKirinSpawnPendingCode[client],
                g_sKirinSpawnPendingName[client],
                amount,
                true
            );
        }
        else if (StrEqual(g_sKirinSpawnPendingMode[client], "theme"))
        {
            KirinSpawn_DoTheme(
                client,
                g_sKirinSpawnPendingCode[client],
                g_sKirinSpawnPendingName[client],
                amount,
                true
            );
        }

        KirinSpawn_ReturnPending(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        KirinSpawn_ReturnPending(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinSpawnSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "amount")) Menu_KirinSpawnDefaultAmount(client);
        else if (StrEqual(info, "spread")) Menu_KirinSpawnSpread(client);
        else if (StrEqual(info, "placement")) Menu_KirinSpawnPlacement(client);
        else if (StrEqual(info, "reset"))
        {
            g_iKirinSpawnDefaultAmount[client] = 10;
            g_iKirinSpawnSpreadMode[client] = KIRIN_SPAWN_SPREAD_NORMAL;
            g_iKirinSpawnPlacement[client] = KIRIN_SPAWN_PLACE_CROSSHAIR;
            CPrintToChat(client, "{olive}[Spawn]{default} Settings reset: 10 / Normal ±80 / Crosshair.");
            Menu_KirinSpawnSettings(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnHub(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinSpawnDefaultAmount(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        g_iKirinSpawnDefaultAmount[client] = StringToInt(info);
        Menu_KirinSpawnSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinSpawnSpread(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "tight"))
            g_iKirinSpawnSpreadMode[client] = KIRIN_SPAWN_SPREAD_TIGHT;
        else if (StrEqual(info, "wide"))
            g_iKirinSpawnSpreadMode[client] = KIRIN_SPAWN_SPREAD_WIDE;
        else
            g_iKirinSpawnSpreadMode[client] = KIRIN_SPAWN_SPREAD_NORMAL;

        Menu_KirinSpawnSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinSpawnPlacement(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "front"))
            g_iKirinSpawnPlacement[client] = KIRIN_SPAWN_PLACE_FRONT;
        else if (StrEqual(info, "around"))
            g_iKirinSpawnPlacement[client] = KIRIN_SPAWN_PLACE_AROUND;
        else
            g_iKirinSpawnPlacement[client] = KIRIN_SPAWN_PLACE_CROSSHAIR;

        Menu_KirinSpawnSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_KirinRecentSpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int historyIndex = StringToInt(info);
        KirinSpawn_ReplayHistory(client, historyIndex);
        Menu_KirinRecentSpawn(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinSpawnHub(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_Gacha(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // --- GAcha SI (Hunter, Smoker, dkk) ---
        if (StrEqual(info, "g_si")) {
            int jumlah = GetRandomInt(3, 6); 
            for (int i = 0; i < jumlah; i++) {
                int index = GetRandomInt(0, sizeof(g_sRandomSI) - 1); 
                ExecuteCheatCommand(client, "z_spawn_old", g_sRandomSI[index]);
            }
            KirinSpawn_Record(client, "random_si", "", "Gacha SI", jumlah);
            CPrintToChatAll("{olive}[Lanz]{lightgreen} SI Gacha{default}: %d Special Infected muncul!", jumlah);
            Menu_Gacha(client);
        }

        // --- Gacha Boss (Tank & Witch) ---
        else if (StrEqual(info, "g_boss")) {
            int jumlah = GetRandomInt(2, 4); 
            for (int i = 0; i < jumlah; i++) {
                int index = GetRandomInt(0, sizeof(g_sRandomBoss) - 1); 
                ExecuteCheatCommand(client, "z_spawn_old", g_sRandomBoss[index]);
            }
            KirinSpawn_Record(client, "random_boss", "", "Gacha Boss", jumlah);
            CPrintToChatAll("{olive}[Lanz]{red} Boss Gacha{default}: %d Boss muncul! Hati-hati!", jumlah);
            Menu_Gacha(client);
        }
        else if (StrEqual(info, "g_ci")) {
            // Kirin Better owns z_common_limit. Do not override/reset it here.
            // This event only spawns the requested infected directly through the
            // existing SpawnInfectedByModel helper.
            int jumlah = GetRandomInt(5, 10);
            for (int i = 0; i < jumlah; i++) {
                int jenis = GetRandomInt(1, 2); // Rawak: Common atau Uncommon
                
                if (jenis == 1) {
                    int idx = GetRandomInt(0, sizeof(g_sRandomCommonMix) - 1);
                    SpawnInfectedByModel(client, g_sRandomCommonMix[idx]);
                }
                else {
                    int idx = GetRandomInt(0, sizeof(g_sRandomUncommon) - 1);
                    SpawnInfectedByModel(client, g_sRandomUncommon[idx]);
                }
            }

            KirinSpawn_Record(client, "mixed_horde", "", "Gacha Infected Mix", jumlah);
            CPrintToChatAll("{green}[Kirin]{lightgreen} Infected{default}: Gerombolan campuran muncul!");
            Menu_Gacha(client); 
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_Spawn(client); // Patah balik ke menu utama tadi
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_InfectedPopulation(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "special_pop"))
        {
            g_sKirinSpawnLegacyReturn[client][0] = '\0';
            strcopy(g_sCategory, sizeof(g_sCategory), "pop");
            Menu_Names(client);
        }
        else if (StrEqual(info, "extended_pop"))
        {
            strcopy(
                g_sKirinSpawnLegacyReturn[client],
                KIRIN_SPAWN_RETURN_LEN,
                "population"
            );
            Menu_ExtendedCommon(client);
        }
        else if (StrEqual(info, "kirin_uncommon_pop"))
        {
            Menu_KirinUncommonPopulation(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Spawn(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_KirinUncommonPopulation(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[40];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "retry"))
        {
            KirinUncommon_ResetBridge();
            if (KirinUncommon_RuntimeReady(true))
                CPrintToChat(client, "{olive}[Kirin Uncommon]{default} VPK/runtime berjaya disambungkan.");
            else
                CPrintToChat(client, "{olive}[Kirin Uncommon]{default} VPK belum ditemui. Pastikan VPK aktif, kemudian tukar map atau cuba lagi.");
        }
        else if (StrEqual(info, "status")) KirinUncommon_RunAction(client, "status");
        else if (StrEqual(info, "toggle")) KirinUncommon_RunAction(client, "toggle");
        else if (StrEqual(info, "reload")) KirinUncommon_RunAction(client, "reload");
        else if (StrEqual(info, "reset_cycle")) KirinUncommon_RunAction(client, "reset_cycle");
        else if (StrEqual(info, "random")) KirinUncommon_RunAction(client, "random");
        else if (StrEqual(info, "spawn_special"))
        {
            Menu_KirinUncommonSpecialSpawn(client);
            return 0;
        }
        Menu_KirinUncommonPopulation(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_InfectedPopulation(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_KirinUncommonSpecialSpawn(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char kind[32];
        menu.GetItem(item, kind, sizeof(kind));
        KirinUncommon_RunAction(client, "spawn", kind);
        Menu_KirinUncommonSpecialSpawn(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinUncommonPopulation(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_Name(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[64];
        char name[64];
        menu.GetItem(item, info, sizeof(info), _, name, sizeof(name));
        strcopy(g_sTargetCode, sizeof(g_sTargetCode), info);
        strcopy(g_sTargetName, sizeof(g_sTargetName), name);
        strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), info);

        // Random Common gender uses only the static model lists above.
        if (StrEqual(info, "k_random_male"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "common");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_common_random");
            strcopy(g_sTargetCode, sizeof(g_sTargetCode), "__random_common_male");
            strcopy(g_sTargetName, sizeof(g_sTargetName), "Random Male");
            Menu_Amount(client);
            return 0;
        }
        else if (StrEqual(info, "k_random_female"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "common");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_common_random");
            strcopy(g_sTargetCode, sizeof(g_sTargetCode), "__random_common_female");
            strcopy(g_sTargetName, sizeof(g_sTargetName), "Random Female");
            Menu_Amount(client);
            return 0;
        }
        else if (StrEqual(info, "k_random_pop_male"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "pop");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_pop_random");
            strcopy(g_sTargetCode, sizeof(g_sTargetCode), "__random_pop_male");
            strcopy(g_sTargetName, sizeof(g_sTargetName), "Random Pop Male");
            Menu_Amount(client);
            return 0;
        }
        else if (StrEqual(info, "k_random_pop_female"))
        {
            strcopy(g_sCategory, sizeof(g_sCategory), "pop");
            strcopy(g_sLastSubMenu, sizeof(g_sLastSubMenu), "k_pop_random");
            strcopy(g_sTargetCode, sizeof(g_sTargetCode), "__random_pop_female");
            strcopy(g_sTargetName, sizeof(g_sTargetName), "Random Pop Female");
            Menu_Amount(client);
            return 0;
        }
        // 1. CEK: Jika yang dipilih adalah butang sub-menu
        if (StrContains(info, "k_", false) == 0)
            g_sKirinSpawnLegacyReturn[client][0] = '\0';

        if (StrEqual(info, "k_cm")) Menu_SubCommonMale(client);
        else if (StrEqual(info, "k_cf")) Menu_SubCommonFemale(client);
        else if (StrEqual(info, "k_uc2")) Menu_SubUncommonL4D2(client);
        else if (StrEqual(info, "k_uc1")) Menu_SubUncommonL4D1(client);
        else if (StrEqual(info, "k_pm")) Menu_SubPopMale(client);
        else if (StrEqual(info, "k_pf")) Menu_SubPopFemale(client);
        else if (StrEqual(info, "mob")) Menu_Horde(client); 
        
        else {
            // Ambil info model untuk terus ke menu jumlah
            menu.GetItem(item, g_sTargetCode, sizeof(g_sTargetCode), _, g_sTargetName, sizeof(g_sTargetName));
            Menu_Amount(client);
        }
    } 
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        // Back mesti ikut parent sebenar tempat menu ini dibuka.
        // Contoh: Spawn Infected -> Special Plus -> Original Special -> Back
        //          akan kembali ke Special Plus, bukan melompat ke Infected Menu.
        if (StrEqual(g_sKirinSpawnLegacyReturn[client], "special_plus"))
        {
            g_sKirinSpawnLegacyReturn[client][0] = '\0';
            Menu_KirinSpecialPlus(client);
        }
        else if (StrEqual(g_sCategory, "pop"))
        {
            Menu_InfectedPopulation(client);
        }
        else
        {
            Menu_Spawn(client);
        }
    } 
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

public int Handler_Final_Sub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        menu.GetItem(item, g_sTargetCode, sizeof(g_sTargetCode), _, g_sTargetName, sizeof(g_sTargetName));
        Menu_Amount(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        if (StrEqual(g_sKirinSpawnLegacyReturn[client], "common_plus"))
        {
            g_sKirinSpawnLegacyReturn[client][0] = '\0';
            Menu_KirinCommonPlus(client);
        }
        else if (StrEqual(g_sKirinSpawnLegacyReturn[client], "uncommon_plus"))
        {
            g_sKirinSpawnLegacyReturn[client][0] = '\0';
            Menu_KirinUncommonPlus(client);
        }
        else
        {
            // Original hierarchy:
            // Infected Menu -> Common/Uncommon selector -> model list.
            // Jadi Back dari model list mesti kembali satu level ke Menu_Names.
            Menu_Names(client);
        }
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_Final(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char sAmt[8];
        menu.GetItem(item, sAmt, sizeof(sAmt));
        int count = StringToInt(sAmt);
        
        // Random Male/Female from the Common selector.
        if (StrEqual(g_sTargetCode, "__random_common_male"))
        {
            KirinSpawn_DoRandomCommonGender(client, false, count, true);
            ReturnToLastSubMenu(client);
            return 0;
        }
        else if (StrEqual(g_sTargetCode, "__random_common_female"))
        {
            KirinSpawn_DoRandomCommonGender(client, true, count, true);
            ReturnToLastSubMenu(client);
            return 0;
        }
        else if (StrEqual(g_sTargetCode, "__random_pop_male"))
        {
            KirinSpawn_DoRandomSpecialPopGender(client, false, count, true);
            ReturnToLastSubMenu(client);
            return 0;
        }
        else if (StrEqual(g_sTargetCode, "__random_pop_female"))
        {
            KirinSpawn_DoRandomSpecialPopGender(client, true, count, true);
            ReturnToLastSubMenu(client);
            return 0;
        }
        char cmdType[32];
        if (StrEqual(g_sCategory, "special")) {
        strcopy(cmdType, sizeof(cmdType), "z_spawn");
      } else if (StrEqual(g_sTargetCode, "gnome")) {
        strcopy(cmdType, sizeof(cmdType), "give");
      } else {
        strcopy(cmdType, sizeof(cmdType), "zombie");
      }

      for (int i = 0; i < count; i++) {
      // Common, Uncommon and static Population entries use direct model spawning.
      if (StrEqual(g_sCategory, "common") || StrEqual(g_sCategory, "uncommon") || StrEqual(g_sCategory, "pop")) {
        SpawnInfectedByModel(client, g_sTargetCode);
    } 
    // Kalau selain tu (Special Infected/Gnome), baru guna Executor lama
    else {
        ExecuteCheatCommand(client, cmdType, g_sTargetCode);
     }
 }
        if (StrEqual(g_sCategory, "special"))
            KirinSpawn_Record(client, "special_exact", g_sTargetCode, g_sTargetName, count);
        else if (
            StrEqual(g_sCategory, "common") ||
            StrEqual(g_sCategory, "uncommon") ||
            StrEqual(g_sCategory, "pop")
        )
            KirinSpawn_Record(client, "model_exact", g_sTargetCode, g_sTargetName, count);

        CPrintToChatAll("{olive}[SPM]{default} Berjaya spawn %d Infected %s!", count, g_sTargetName);
        ReturnToLastSubMenu(client); 
    } else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        ReturnToLastSubMenu(client);

    } else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
}

void KirinHorde_GetModeName(KirinHordeEventMode mode, char[] output, int maxlen)
{
    switch (mode)
    {
        case KirinHorde_PanicLoop:   strcopy(output, maxlen, "Panic Loop");
        case KirinHorde_SIMix:       strcopy(output, maxlen, "SI Mix");
        case KirinHorde_BossRush:    strcopy(output, maxlen, "Boss Rush");
        case KirinHorde_WitchParty:  strcopy(output, maxlen, "Witch Party");
        case KirinHorde_AirRaid:     strcopy(output, maxlen, "Air Raid");
        case KirinHorde_L4D1Classic: strcopy(output, maxlen, "L4D1 Classic");
        case KirinHorde_Bodyguard:   strcopy(output, maxlen, "Bodyguard");
        case KirinHorde_Chaos:       strcopy(output, maxlen, "Chaos Rotation");
        default:                     strcopy(output, maxlen, "OFF");
    }
}

float KirinHorde_GetInterval(KirinHordeEventMode mode)
{
    switch (mode)
    {
        case KirinHorde_PanicLoop:   return 30.0;
        case KirinHorde_SIMix:       return 35.0;
        case KirinHorde_BossRush:    return 60.0;
        case KirinHorde_WitchParty:  return 50.0;
        case KirinHorde_AirRaid:     return 40.0;
        case KirinHorde_L4D1Classic: return 35.0;
        case KirinHorde_Bodyguard:   return 60.0;
        case KirinHorde_Chaos:       return 45.0;
    }

    return 30.0;
}

void KirinHorde_AddToggleItem(Menu menu, const char[] info, const char[] name, KirinHordeEventMode mode)
{
    char label[96];
    Format(label, sizeof(label), "%s [%s]", name, g_eKirinHordeMode == mode ? "ON" : "OFF");
    menu.AddItem(info, label);
}

int KirinHorde_GetExecutor()
{
    int owner = GetClientOfUserId(g_iKirinHordeOwnerUserId);
    if (owner > 0 && IsClientInGame(owner))
        return owner;

    // Prefer a real connected player if the admin who enabled the event left.
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && !IsFakeClient(client))
            return client;
    }

    // Last fallback: any in-game client is enough to execute the server cheat command.
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client))
            return client;
    }

    return 0;
}

void KirinHorde_ExecuteWave(int client, KirinHordeEventMode mode)
{
    if (client < 1 || !IsClientInGame(client))
        return;

    // IMPORTANT: Horde Events never writes z_*, survivor_* or Director CVars.
    // Whatever Kirin Better currently configured remains authoritative and the
    // spawned infected naturally inherit those current server values.
    switch (mode)
    {
        case KirinHorde_PanicLoop:
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
        }
        case KirinHorde_SIMix:
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
            for (int i = 0; i < 5; i++)
            {
                int index = GetRandomInt(0, sizeof(g_sRandomSI) - 1);
                ExecuteCheatCommand(client, "z_spawn_old", g_sRandomSI[index]);
            }
        }
        case KirinHorde_BossRush:
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
            ExecuteCheatCommand(client, "z_spawn_old", "tank");
        }
        case KirinHorde_WitchParty:
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
            for (int i = 0; i < 2; i++)
            {
                if (GetRandomInt(0, 1) == 0)
                    ExecuteCheatCommand(client, "z_spawn_old", "witch");
                else
                    ExecuteCheatCommand(client, "z_spawn_old", "witch_bride");
            }
        }
        case KirinHorde_AirRaid:
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
            for (int i = 0; i < 4; i++)
            {
                if ((i % 2) == 0)
                    ExecuteCheatCommand(client, "z_spawn_old", "boomer");
                else
                    ExecuteCheatCommand(client, "z_spawn_old", "spitter");
            }
        }
        case KirinHorde_L4D1Classic:
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
            static const char l4d1SI[][] = { "hunter", "smoker", "boomer" };
            for (int i = 0; i < 6; i++)
                ExecuteCheatCommand(client, "z_spawn_old", l4d1SI[GetRandomInt(0, sizeof(l4d1SI) - 1)]);
        }
        case KirinHorde_Bodyguard:
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
            ExecuteCheatCommand(client, "z_spawn_old", "tank");
            for (int i = 0; i < 4; i++)
                ExecuteCheatCommand(client, "z_spawn_old", "boomer");
        }
        case KirinHorde_Chaos:
        {
            // Choose one of the seven real event waves. Chaos never calls itself.
            KirinHordeEventMode selected = view_as<KirinHordeEventMode>(GetRandomInt(
                view_as<int>(KirinHorde_PanicLoop),
                view_as<int>(KirinHorde_Bodyguard)
            ));
            KirinHorde_ExecuteWave(client, selected);
        }
    }
}

void KirinHorde_Stop(bool announce)
{
    if (g_hKirinHordeTimer != null)
    {
        KillTimer(g_hKirinHordeTimer);
        g_hKirinHordeTimer = null;
    }

    bool wasActive = g_eKirinHordeMode != KirinHorde_None;
    g_eKirinHordeMode = KirinHorde_None;
    g_iKirinHordeOwnerUserId = 0;

    if (announce && wasActive)
        CPrintToChatAll("{olive}[Kirin Horde]{default} Event loop {red}OFF{default}.");
}

void KirinHorde_Toggle(int client, KirinHordeEventMode mode)
{
    if (mode == KirinHorde_None)
        return;

    if (g_eKirinHordeMode == mode)
    {
        KirinHorde_Stop(true);
        return;
    }

    // Only one repeating Horde mode may run at once. Switching mode safely
    // replaces the old timer and prevents stacked event spam.
    KirinHorde_Stop(false);

    g_eKirinHordeMode = mode;
    g_iKirinHordeOwnerUserId = GetClientUserId(client);

    char modeName[48];
    KirinHorde_GetModeName(mode, modeName, sizeof(modeName));

    KirinHorde_ExecuteWave(client, mode);

    float interval = KirinHorde_GetInterval(mode);
    g_hKirinHordeTimer = CreateTimer(
        interval,
        Timer_KirinHordeEvent,
        0,
        TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE
    );

    CPrintToChatAll(
        "{olive}[Kirin Horde]{default} %s {lightgreen}ON{default} | wave setiap %.0f saat.",
        modeName,
        interval
    );
}

public Action Timer_KirinHordeEvent(Handle timer, any data)
{
    if (timer != g_hKirinHordeTimer || g_eKirinHordeMode == KirinHorde_None)
        return Plugin_Stop;

    int client = KirinHorde_GetExecutor();
    if (client > 0)
        KirinHorde_ExecuteWave(client, g_eKirinHordeMode);

    return Plugin_Continue;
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

public int Handler_Horde(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "horde_once"))
        {
            ExecuteCheatCommand(client, "director_force_panic_event", "");
            CPrintToChatAll("{olive}[Kirin Horde]{default} Horde one-shot dipanggil.");
        }
        else if (StrEqual(info, "panic_loop"))
            KirinHorde_Toggle(client, KirinHorde_PanicLoop);
        else if (StrEqual(info, "si_mix"))
            KirinHorde_Toggle(client, KirinHorde_SIMix);
        else if (StrEqual(info, "boss_rush"))
            KirinHorde_Toggle(client, KirinHorde_BossRush);
        else if (StrEqual(info, "witch_party"))
            KirinHorde_Toggle(client, KirinHorde_WitchParty);
        else if (StrEqual(info, "air_raid"))
            KirinHorde_Toggle(client, KirinHorde_AirRaid);
        else if (StrEqual(info, "l4d1_classic"))
            KirinHorde_Toggle(client, KirinHorde_L4D1Classic);
        else if (StrEqual(info, "bodyguard"))
            KirinHorde_Toggle(client, KirinHorde_Bodyguard);
        else if (StrEqual(info, "chaos"))
            KirinHorde_Toggle(client, KirinHorde_Chaos);
        else if (StrEqual(info, "stop_all"))
            KirinHorde_Stop(true);

        Menu_Horde(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Spawn(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_ExtCommonNav(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "male")) Menu_ExtCommonMale(client);
        else if (StrEqual(info, "female")) Menu_ExtCommonFemale(client);
        else if (StrEqual(info, "random_male"))
        {
            KirinSpawn_DoRandomExtendedGender(client, false, 1, true);
            Menu_ExtendedCommon(client);
        }
        else if (StrEqual(info, "random_female"))
        {
            KirinSpawn_DoRandomExtendedGender(client, true, 1, true);
            Menu_ExtendedCommon(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        if (StrEqual(g_sKirinSpawnLegacyReturn[client], "population"))
        {
            g_sKirinSpawnLegacyReturn[client][0] = '\0';
            Menu_InfectedPopulation(client);
        }
        else
        {
            g_sKirinSpawnLegacyReturn[client][0] = '\0';
            Menu_KirinCommonPlus(client);
        }
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

public int Handler_ExtSpawnAction(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[64], title[64];
        menu.GetItem(item, info, sizeof(info));
        menu.GetTitle(title, sizeof(title));
        
        FakeClientCommand(client, "play buttons/button14");
        
        // --- TUKAR DI SINI ---
        // Kita panggil fungsi "Pure Spawn" supaya model tak jadi random
        SpawnInfectedByModel(client, info);
        
        // LOGIK STAY (Tetap kekal di menu supaya senang nak spawn banyak kali)
        if (StrContains(title, "Male") != -1) {
            Menu_ExtCommonMale(client);
        } else {
            Menu_ExtCommonFemale(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_ExtendedCommon(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_EvericeSuperTanks(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "eve_check"))
        {
            Everice_CheckIntegration(client);
            Menu_EvericeSuperTanks(client);
            return 0;
        }

        if (!g_bEvericeIntegrationChecked || !Everice_IsLoaded())
        {
            CPrintToChat(
                client,
                "{olive}[Everice]{default} Tekan {lightgreen}Check Integration{default} dahulu."
            );
            Menu_EvericeSuperTanks(client);
            return 0;
        }

        if (StrEqual(info, "eve_common"))
        {
            g_eEvericeTankCategory[client] = EvericeTankCat_Common;
            Menu_EvericeTankBrowser(client);
            return 0;
        }
        else if (StrEqual(info, "eve_variant"))
        {
            g_eEvericeTankCategory[client] = EvericeTankCat_Variant;
            Menu_EvericeTankBrowser(client);
            return 0;
        }
        else if (StrEqual(info, "eve_overlord"))
        {
            g_eEvericeTankCategory[client] = EvericeTankCat_Overlord;
            Menu_EvericeTankBrowser(client);
            return 0;
        }
        else if (StrEqual(info, "eve_hidden"))
        {
            Menu_EvericeHiddenTanks(client);
            return 0;
        }
        else if (StrEqual(info, "eve_custom"))
        {
            Menu_EvericeCustomTanks(client);
            return 0;
        }
        else if (StrEqual(info, "eve_random_ability"))
        {
            Menu_EvericeRandomAbility(client);
            return 0;
        }
        else if (StrEqual(info, "eve_native_original"))
        {
            Menu_EvericeNativeOriginal(client);
            return 0;
        }
        else if (StrEqual(info, "eve_config"))
        {
            Menu_EvericeConfig(client);
            return 0;
        }

        Menu_EvericeSuperTanks(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Spawn(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeHiddenTanks(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "authority"))
            Everice_RequestSpawn(client, "authority", Everice_Hidden);
        else if (StrEqual(info, "arcana"))
            Everice_RequestSpawn(client, "arcana", Everice_Hidden);
        else if (StrEqual(info, "everice"))
            Everice_RequestSpawn(client, "everice", Everice_Hidden);
        else if (StrEqual(info, "random"))
            Everice_RequestSpawn(client, "", Everice_Hidden);

        Menu_EvericeHiddenTanks(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeSuperTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeRandomAbility(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "rand_common"))
            Everice_RequestRandomTank(client, 0);
        else if (StrEqual(info, "rand_variant"))
            Everice_RequestRandomTank(client, 1);
        else if (StrEqual(info, "rand_overlord"))
            Everice_RequestRandomTank(client, 2);
        else if (StrEqual(info, "rand_any"))
            Everice_RequestRandomTank(client, 4);

        Menu_EvericeRandomAbility(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeSuperTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeNativeOriginal(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "spawn_native"))
            Everice_RequestSpawn(client, "", Everice_NativeRandom);
        else if (StrEqual(info, "spawn_original"))
            Everice_RequestSpawn(client, "", Everice_Original);

        Menu_EvericeNativeOriginal(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeSuperTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeTankBrowser(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char tankId[48];
        menu.GetItem(item, tankId, sizeof(tankId));

        strcopy(
            g_sEvericeSelectedTank[client],
            sizeof(g_sEvericeSelectedTank[]),
            tankId
        );

        Menu_EvericeTankActions(client);
        return 0;
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeSuperTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeTankActions(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char actionName[32];
        menu.GetItem(item, actionName, sizeof(actionName));

        char tankId[48];
        strcopy(
            tankId,
            sizeof(tankId),
            g_sEvericeSelectedTank[client]
        );

        if (StrEqual(actionName, "spawn_common"))
            Everice_RequestSpawn(client, tankId, Everice_Common);
        else if (StrEqual(actionName, "spawn_variant"))
            Everice_RequestSpawn(client, tankId, Everice_Variant);
        else if (StrEqual(actionName, "spawn_rules"))
            Everice_RequestSpawn(client, tankId, Everice_Rules);
        else if (StrEqual(actionName, "spawn_overlord"))
            Everice_RequestSpawn(client, tankId, Everice_Overlord);
        else if (StrEqual(actionName, "ability_info"))
            Everice_PrintAbilityInfo(client, tankId);
        else if (StrEqual(actionName, "config_info"))
        {
            Menu_EvericeTankConfigDetail(client);
            return 0;
        }
        else if (StrEqual(actionName, "toggle_enable"))
            Everice_ToggleTankConfigEnabled(client, tankId);

        Menu_EvericeTankActions(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeTankBrowser(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeTankConfigDetail(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char actionName[32];
        menu.GetItem(item, actionName, sizeof(actionName));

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
            return 0;
        }

        bool changed = false;

        if (StrEqual(actionName, "cfg_enable"))
        {
            char current[16];
            Everice_ReadSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Enable",
                current,
                sizeof(current)
            );

            changed = Everice_WriteSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Enable",
                StrEqual(current, "true", false) ? "false" : "true"
            );
        }
        else if (StrEqual(actionName, "cfg_variant"))
        {
            char current[32];
            Everice_ReadSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Variant_Chance",
                current,
                sizeof(current)
            );

            int chance = StringToInt(current) + 10;

            if (chance > 100)
                chance = 0;

            char value[16];
            IntToString(chance, value, sizeof(value));

            changed = Everice_WriteSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Variant_Chance",
                value
            );
        }
        else if (
            StrEqual(actionName, "cfg_overlord") &&
            g_bEvericeOverlordSupported[index]
        )
        {
            char current[32];
            Everice_ReadSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Overlord_Chance",
                current,
                sizeof(current)
            );

            int chance = StringToInt(current) + 10;

            if (chance > 100)
                chance = 0;

            char value[16];
            IntToString(chance, value, sizeof(value));

            changed = Everice_WriteSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Overlord_Chance",
                value
            );
        }
        else if (StrEqual(actionName, "cfg_fire"))
        {
            char current[16];
            Everice_ReadSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Fire_Immune",
                current,
                sizeof(current)
            );

            changed = Everice_WriteSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Fire_Immune",
                StrEqual(current, "true", false) ? "false" : "true"
            );
        }
        else if (StrEqual(actionName, "cfg_vfire"))
        {
            char current[16];
            Everice_ReadSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Variant_Fire_Immune",
                current,
                sizeof(current)
            );

            changed = Everice_WriteSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Variant_Fire_Immune",
                StrEqual(current, "true", false) ? "false" : "true"
            );
        }
        else if (StrEqual(actionName, "cfg_finale"))
        {
            char current[16];
            Everice_ReadSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Finale_Only",
                current,
                sizeof(current)
            );

            changed = Everice_WriteSectionSetting(
                EVERICE_ST_TANK_CONFIG,
                tankId,
                "Finale_Only",
                StrEqual(current, "true", false) ? "false" : "true"
            );
        }

        if (changed)
        {
            Everice_RequestConfigReload(client);

            CPrintToChat(
                client,
                "{olive}[Everice]{default} Tank config updated: {lightgreen}%s",
                tankId
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[Everice]{default} {red}Tank config tidak berubah."
            );
        }

        Menu_EvericeTankConfigDetail(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeTankActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeAbilityGuide(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char tankId[48];
        menu.GetItem(item, tankId, sizeof(tankId));

        Everice_PrintAbilityInfo(client, tankId);
        Menu_EvericeAbilityGuide(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeConfig(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "cfg_general"))
        {
            Menu_EvericeGeneralConfig(client);
            return 0;
        }
        else if (StrEqual(info, "cfg_tanks"))
        {
            Menu_EvericeTankEnableConfig(client);
            return 0;
        }
        else if (StrEqual(info, "cfg_abilities"))
        {
            Menu_EvericeAbilityGuide(client);
            return 0;
        }
        else if (StrEqual(info, "cfg_paths"))
        {
            Everice_PrintConfigPaths(client);
        }

        Menu_EvericeConfig(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeSuperTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeGeneralConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        bool changed = false;

        if (StrEqual(info, "gen_powers"))
            changed = Everice_ToggleGeneral01("Disable_All_Powers");
        else if (StrEqual(info, "gen_healthbar"))
            changed = Everice_ToggleGeneral01("Tank_Health_Bar");
        else if (StrEqual(info, "gen_reward"))
        {
            int rewardType = Everice_GetGeneralInt("Tank_Rewards_Type", 1);
            rewardType++;

            if (rewardType > 3)
                rewardType = 0;

            char value[8];
            IntToString(rewardType, value, sizeof(value));
            changed = Everice_WriteFlatSetting(
                EVERICE_ST_GENERAL_CONFIG,
                "Tank_Rewards_Type",
                value
            );
        }
        else if (StrEqual(info, "gen_spawner"))
            changed = Everice_ToggleGeneral01("Tank_Spawner");
        else if (StrEqual(info, "gen_hidden"))
            changed = Everice_ToggleGeneral01("Hidden_Tank_Enable");
        else if (StrEqual(info, "gen_godmode"))
            changed = Everice_ToggleGeneral01("Godmode");
        else if (StrEqual(info, "gen_godbots"))
            changed = Everice_ToggleGeneral01("Godmode_Bots");
        else if (StrEqual(info, "gen_notify"))
        {
            int notify = Everice_GetGeneralInt("Tank_Spawn_Notify", 3);
            notify++;

            if (notify > 3)
                notify = 0;

            char value[8];
            IntToString(notify, value, sizeof(value));
            changed = Everice_WriteFlatSetting(
                EVERICE_ST_GENERAL_CONFIG,
                "Tank_Spawn_Notify",
                value
            );
        }
        else if (StrEqual(info, "gen_spawnmode"))
        {
            changed = Everice_CycleSpawnMode();
        }
        else if (StrEqual(info, "gen_hiddenchance"))
        {
            Menu_EvericeGeneralNumberEditor(client, "Hidden_Tank_Chance");
            return 0;
        }
        else if (StrEqual(info, "gen_hiddenvariant"))
        {
            Menu_EvericeGeneralNumberEditor(client, "Hidden_Tank_Variant_Chance");
            return 0;
        }
        else if (StrEqual(info, "gen_hiddenhealth"))
        {
            Menu_EvericeGeneralNumberEditor(client, "Hidden_Tank_Health");
            return 0;
        }
        else if (StrEqual(info, "gen_hiddenmult"))
        {
            Menu_EvericeGeneralNumberEditor(client, "Hidden_Tank_Health_Multiply");
            return 0;
        }
        else if (StrEqual(info, "gen_overlordlimit"))
        {
            Menu_EvericeGeneralNumberEditor(client, "Overlord_Tank_Limit");
            return 0;
        }
        else if (StrEqual(info, "gen_hiddenlimit"))
        {
            Menu_EvericeGeneralNumberEditor(client, "Hidden_Tank_Limit");
            return 0;
        }
        else if (StrEqual(info, "gen_hiddenretry"))
        {
            Menu_EvericeGeneralNumberEditor(client, "No_Hidden_Tank_After_Restart_Times");
            return 0;
        }
        else if (StrEqual(info, "gen_customfiles"))
        {
            Menu_EvericeGeneralNumberEditor(client, "Number_Custom_Tank_File");
            return 0;
        }

        if (changed)
        {
            Everice_RequestConfigReload(client);

            CPrintToChat(
                client,
                "{olive}[Everice]{default} Config updated. Disimpan tanpa reload Everice asal."
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[Everice]{default} {red}Config tidak dapat dikemas kini."
            );
        }

        Menu_EvericeGeneralConfig(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeConfig(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeGeneralNumberEditor(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[96];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][64];

        if (ExplodeString(info, "|", parts, 2, 64) != 2)
        {
            Menu_EvericeGeneralConfig(client);
            return 0;
        }

        char settingName[64];
        bool isFloat;
        float minValue;
        float maxValue;
        float smallStep;
        float largeStep;
        float defaultValue;

        if (!Everice_GetGeneralNumericMeta(
            parts[1],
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
            return 0;
        }

        float currentValue;

        if (isFloat)
            currentValue = Everice_GetGeneralFloat(parts[1], defaultValue);
        else
            currentValue = float(Everice_GetGeneralInt(parts[1], RoundToNearest(defaultValue)));

        float newValue = currentValue;

        if (StrEqual(parts[0], "decsmall"))
            newValue -= smallStep;
        else if (StrEqual(parts[0], "incsmall"))
            newValue += smallStep;
        else if (StrEqual(parts[0], "declarge"))
            newValue -= largeStep;
        else if (StrEqual(parts[0], "inclarge"))
            newValue += largeStep;
        else if (StrEqual(parts[0], "reset"))
            newValue = defaultValue;

        if (newValue < minValue)
            newValue = minValue;

        if (maxValue >= 0.0 && newValue > maxValue)
            newValue = maxValue;

        char value[32];

        if (isFloat)
            Format(value, sizeof(value), "%.1f", newValue);
        else
            IntToString(RoundToNearest(newValue), value, sizeof(value));

        bool changed = Everice_WriteFlatSetting(
            EVERICE_ST_GENERAL_CONFIG,
            parts[1],
            value
        );

        if (changed)
        {
            Everice_RequestConfigReload(client);

            CPrintToChat(
                client,
                "{olive}[Everice]{default} %s = {lightgreen}%s",
                settingName,
                value
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[Everice]{default} {red}Config tidak dapat dikemas kini."
            );
        }

        Menu_EvericeGeneralNumberEditor(client, parts[1]);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeGeneralConfig(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeTankEnableConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char tankId[48];
        menu.GetItem(item, tankId, sizeof(tankId));

        Everice_ToggleTankConfigEnabled(client, tankId);
        Menu_EvericeTankEnableConfig(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeConfig(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeCustomTanks(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "custom_common"))
            g_eEvericeCustomCategory[client] = EvericeCustomCat_Common;
        else if (StrEqual(info, "custom_variant"))
            g_eEvericeCustomCategory[client] = EvericeCustomCat_Variant;
        else if (StrEqual(info, "custom_overlord"))
            g_eEvericeCustomCategory[client] = EvericeCustomCat_Overlord;
        else if (StrEqual(info, "custom_legacy"))
            g_eEvericeCustomCategory[client] = EvericeCustomCat_LegacyMix;
        else if (StrEqual(info, "custom_kirin"))
            g_eEvericeCustomCategory[client] = EvericeCustomCat_KirinSpecial;
        else if (StrEqual(info, "custom_expansion"))
        {
            Menu_EvericeExpansionGroups(client);
            return 0;
        }
        else if (StrEqual(info, "custom_random"))
        {
            Everice_RequestRandomTank(client, 3);
            Menu_EvericeCustomTanks(client);
            return 0;
        }
        else
        {
            Menu_EvericeCustomTanks(client);
            return 0;
        }

        Menu_EvericeCustomTankBrowser(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeSuperTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeCustomTankBrowser(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[96];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][64];
        if (ExplodeString(info, "|", parts, 2, 64) != 2)
        {
            Menu_EvericeCustomTankBrowser(client);
            return 0;
        }

        int fileIndex = StringToInt(parts[0]);
        if (fileIndex <= 0 || parts[1][0] == '\0')
        {
            Menu_EvericeCustomTankBrowser(client);
            return 0;
        }

        Everice_RequestSpawn(client, parts[1], Everice_Custom);
        Menu_EvericeCustomTankBrowser(client);
        return 0;
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeCustomTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeExpansionGroups(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "exp_common"))
            g_eEvericeExpansionMenuCategory[client] = EvericeExpansion_Common;
        else if (StrEqual(info, "exp_variant"))
            g_eEvericeExpansionMenuCategory[client] = EvericeExpansion_Variant;
        else if (StrEqual(info, "exp_overlord"))
            g_eEvericeExpansionMenuCategory[client] = EvericeExpansion_Overlord;
        else if (StrEqual(info, "exp_hidden"))
            g_eEvericeExpansionMenuCategory[client] = EvericeExpansion_Hidden;
        else if (StrEqual(info, "exp_owner"))
            g_eEvericeExpansionMenuCategory[client] = EvericeExpansion_Owner;
        else
        {
            Menu_EvericeExpansionGroups(client);
            return 0;
        }

        Menu_EvericeExpansionBrowser(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeCustomTanks(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_EvericeExpansionBrowser(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char tankId[64];
        menu.GetItem(item, tankId, sizeof(tankId));

        if (Everice_FindExpansionIndex(tankId) == -1)
        {
            Menu_EvericeExpansionBrowser(client);
            return 0;
        }

        strcopy(g_sEvericeSelectedTank[client], sizeof(g_sEvericeSelectedTank[]), tankId);
        Menu_EvericeExpansionActions(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeExpansionGroups(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_EvericeExpansionActions(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char actionName[32];
        menu.GetItem(item, actionName, sizeof(actionName));

        int index = Everice_FindExpansionIndex(g_sEvericeSelectedTank[client]);
        if (index == -1)
        {
            Menu_EvericeExpansionGroups(client);
            return 0;
        }

        if (StrEqual(actionName, "spawn_expansion"))
        {
            // Spawn through the normal Everice Custom Tank path. The Powers are read
            // from custom_tank_6.txt exactly like the black-metal custom tanks.
            Everice_RequestSpawn(client, g_sEvericeExpansionIds[index], Everice_Custom);
        }
        else if (StrEqual(actionName, "ability_info"))
        {
            char category[24];
            Everice_GetExpansionCategoryName(g_eEvericeExpansionCategories[index], category, sizeof(category));
            CPrintToChat(client, "{olive}[Kirin]{default} {lightgreen}%s{default} | %s",
                g_sEvericeExpansionNames[index], category);
            CPrintToChat(client, "{olive}[Ability]{default} %s", g_sEvericeExpansionInfo[index]);
        }

        Menu_EvericeExpansionActions(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeExpansionBrowser(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_EvericeCnCWeapons(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[48];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");

        if (StrEqual(info, "cnc_general"))
        {
            Menu_EvericeCnCGeneral(client);
            return 0;
        }

        if (StrEqual(info, "cnc_vacuum"))
            strcopy(g_sEvericeCnCSelectedWeapon[client], 32, "Vacuum_imploder");
        else if (StrEqual(info, "cnc_ion"))
            strcopy(g_sEvericeCnCSelectedWeapon[client], 32, "Ion_cannon");
        else if (StrEqual(info, "cnc_scud"))
            strcopy(g_sEvericeCnCSelectedWeapon[client], 32, "Scud_storm");
        else if (StrEqual(info, "cnc_cryo"))
            strcopy(g_sEvericeCnCSelectedWeapon[client], 32, "Cryoshot");
        else if (StrEqual(info, "cnc_lightning"))
            strcopy(g_sEvericeCnCSelectedWeapon[client], 32, "Lightning_storm");
        else if (StrEqual(info, "cnc_path"))
        {
            CPrintToChat(
                client,
                "{olive}[CnC]{default} Config: {blue}%s",
                EVERICE_CNC_CONFIG_FILE
            );
            Menu_EvericeCnCWeapons(client);
            return 0;
        }

        if (g_sEvericeCnCSelectedWeapon[client][0] != '\0')
        {
            Menu_EvericeCnCWeaponConfig(client);
            return 0;
        }

        Menu_EvericeCnCWeapons(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_WorldEvents(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeCnCGeneral(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[96];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_host"))
        {
            if (EvericeCnC_Toggle01("HostOnly"))
            {
                CPrintToChat(
                    client,
                    "{olive}[CnC]{default} Host Only: %s",
                    EvericeCnC_GetInt("HostOnly", 1) > 0
                        ? "{lightgreen}ON"
                        : "{red}OFF"
                );
            }
        }
        else if (StrEqual(info, "Weapon_Cooldown", false))
        {
            strcopy(g_sEvericeCnCSelectedKey[client], 64, info);
            Menu_EvericeCnCNumberEditor(client);
            return 0;
        }

        Menu_EvericeCnCGeneral(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeCnCWeapons(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeCnCWeaponConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[96];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_enable"))
        {
            char key[64];
            Format(
                key,
                sizeof(key),
                "%s_enable",
                g_sEvericeCnCSelectedWeapon[client]
            );

            if (EvericeCnC_Toggle01(key))
            {
                char weaponName[48];
                EvericeCnC_GetWeaponDisplayName(
                    g_sEvericeCnCSelectedWeapon[client],
                    weaponName,
                    sizeof(weaponName)
                );

                CPrintToChat(
                    client,
                    "{olive}[CnC]{default} %s: %s",
                    weaponName,
                    EvericeCnC_GetInt(key, 0) > 0
                        ? "{lightgreen}ON"
                        : "{red}OFF"
                );
            }
        }
        else
        {
            strcopy(g_sEvericeCnCSelectedKey[client], 64, info);
            Menu_EvericeCnCNumberEditor(client);
            return 0;
        }

        Menu_EvericeCnCWeaponConfig(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EvericeCnCWeapons(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EvericeCnCNumberEditor(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char op[32];
        menu.GetItem(item, op, sizeof(op));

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
            EvericeCnC_ReturnFromEditor(client);
            return 0;
        }

        float value = isFloat
            ? EvericeCnC_GetFloat(key, defaultValue)
            : float(EvericeCnC_GetInt(key, RoundToNearest(defaultValue)));

        if (StrEqual(op, "sub_large"))
            value -= largeStep;
        else if (StrEqual(op, "sub_small"))
            value -= smallStep;
        else if (StrEqual(op, "reset"))
            value = defaultValue;
        else if (StrEqual(op, "add_small"))
            value += smallStep;
        else if (StrEqual(op, "add_large"))
            value += largeStep;

        if (value < minValue)
            value = minValue;
        if (maxValue >= minValue && value > maxValue)
            value = maxValue;

        if (!isFloat)
            value = float(RoundToNearest(value));

        char newValue[32];
        EvericeCnC_FormatNumber(value, isFloat, newValue, sizeof(newValue));

        if (Everice_WriteFlatSetting(EVERICE_CNC_CONFIG_FILE, key, newValue))
        {
            CPrintToChat(
                client,
                "{olive}[CnC]{default} %s = {lightgreen}%s{default}. Config disimpan; tiada forced reload.",
                settingName,
                newValue
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{olive}[CnC]{default} {red}Gagal simpan %s.",
                settingName
            );
        }

        Menu_EvericeCnCNumberEditor(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        EvericeCnC_ReturnFromEditor(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_KirinCrash(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        ClientCommand(client, "play buttons/button14");

        // Kurochama Turret menu disabled while scripts are stored as .bak.
        // if (StrEqual(info, "kc_kuro_turret"))
        // {
        //     Menu_KirinCrashKuroTurret(client);
        //     return 0;
        // }
        if (StrEqual(info, "kc_crash_turret"))
        {
            Menu_KirinCrashTurret(client);
            return 0;
        }
        else if (StrEqual(info, "kc_selfie"))
        {
            Menu_KirinCrashSelfie(client);
            return 0;
        }
        else if (StrEqual(info, "kc_bridge"))
        {
            g_eKirinCrashSelectedEvent[client] = KirinCrash_Bridge;
            Menu_KirinCrashConfig(client);
            return 0;
        }
        else if (StrEqual(info, "kc_plane"))
        {
            g_eKirinCrashSelectedEvent[client] = KirinCrash_Plane;
            Menu_KirinCrashConfig(client);
            return 0;
        }
        else if (StrEqual(info, "kc_gas"))
        {
            g_eKirinCrashSelectedEvent[client] = KirinCrash_Gas;
            Menu_KirinCrashConfig(client);
            return 0;
        }
        else if (StrEqual(info, "kc_auto"))
        {
            bool value = !KirinCrash_GetControlBool("AutoEvents", true);
            if (KirinCrash_SetControlBool(client, "AutoEvents", value))
            {
                CPrintToChat(
                    client,
                    "{olive}[Kirin Crash]{default} Auto map events: %s",
                    value ? "{lightgreen}ON" : "{red}OFF"
                );
            }
            else
            {
                CPrintToChat(client, "{olive}[Kirin Crash]{default} {red}Gagal update control_settings.nut.");
            }
        }
        else if (StrEqual(info, "kc_commands"))
        {
            bool value = !KirinCrash_GetControlBool("Commands", true);
            if (KirinCrash_SetControlBool(client, "Commands", value))
            {
                CPrintToChat(
                    client,
                    "{olive}[Kirin Crash]{default} Manual commands: %s",
                    value ? "{lightgreen}ON" : "{red}OFF"
                );
            }
            else
            {
                CPrintToChat(client, "{olive}[Kirin Crash]{default} {red}Gagal update control_settings.nut.");
            }
        }
        else if (StrEqual(info, "kc_check"))
        {
            KirinCrash_PrintIntegrationStatus(client);
            KirinCrash_PrintAddonStatus(client);
        }

        Menu_KirinCrash(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_DisplaySettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_KirinCrashConfig(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char key[32];
        menu.GetItem(item, key, sizeof(key));

        KirinCrashEventType eventType = g_eKirinCrashSelectedEvent[client];
        char path[PLATFORM_MAX_PATH];
        KirinCrash_GetConfigPath(eventType, path, sizeof(path));

        if (StrEqual(key, "Allow") || StrEqual(key, "AllowDamage"))
        {
            bool current = KirinCrash_GetBool(path, key, true);
            bool next = !current;

            if (KirinCrash_WriteBoolSetting(client, eventType, key, next))
            {
                CPrintToChat(
                    client,
                    "{olive}[Kirin Crash]{default} %s: %s",
                    key,
                    next ? "{lightgreen}ON" : "{red}OFF"
                );
            }
            else
            {
                CPrintToChat(client, "{olive}[Kirin Crash]{default} {red}Gagal update %s.", key);
            }

            Menu_KirinCrashConfig(client);
            return 0;
        }

        g_eKirinCrashEditEvent[client] = eventType;
        strcopy(g_sKirinCrashEditKey[client], sizeof(g_sKirinCrashEditKey[]), key);
        Menu_KirinCrashNumberEditor(client);
        return 0;
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinCrash(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_KirinCrashNumberEditor(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char actionName[32];
        menu.GetItem(item, actionName, sizeof(actionName));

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
            return 0;
        }

        char path[PLATFORM_MAX_PATH];
        KirinCrash_GetConfigPath(eventType, path, sizeof(path));

        float value = isFloat
            ? KirinCrash_GetFloat(path, key, defaultValue)
            : float(KirinCrash_GetInt(path, key, RoundToNearest(defaultValue)));

        if (StrEqual(actionName, "dec_large"))
            value -= largeStep;
        else if (StrEqual(actionName, "dec_small"))
            value -= smallStep;
        else if (StrEqual(actionName, "inc_small"))
            value += smallStep;
        else if (StrEqual(actionName, "inc_large"))
            value += largeStep;

        // Match the original VScript parser's own validation only:
        // Chance = 0..100; Limit cannot be lower than 1.
        if (StrEqual(key, "Chance"))
        {
            if (value < 0.0) value = 0.0;
            if (value > 100.0) value = 100.0;
        }
        else if (StrEqual(key, "Limit") && value < 1.0)
        {
            value = 1.0;
        }

        bool changed;

        if (isFloat)
            changed = KirinCrash_WriteFloatSetting(client, eventType, key, value);
        else
            changed = KirinCrash_WriteIntSetting(client, eventType, key, RoundToNearest(value));

        if (!changed)
        {
            CPrintToChat(client, "{olive}[Kirin Crash]{default} {red}Gagal update %s.", key);
        }

        Menu_KirinCrashNumberEditor(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        g_eKirinCrashSelectedEvent[client] = g_eKirinCrashEditEvent[client];
        Menu_KirinCrashConfig(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

// -----------------------------------------------------------------------------
