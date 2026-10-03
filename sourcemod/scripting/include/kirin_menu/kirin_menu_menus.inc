#if defined _kirin_menu_menus_included
    #endinput
#endif
#define _kirin_menu_menus_included

#pragma semicolon 1
#pragma newdecls required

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
    menu.AddItem("admin_player_status", "Player Status");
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
        else if (StrEqual(info, "admin_player_status")) {
            Menu_AdminPlayerStatus(client);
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

    Everice_IsLoaded();
    bool crazyJockeyReady = CrazyJockey_IsLoaded();
    // Keep the frontend alive even while the VPK runtime is reconnecting.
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
        if (StrEqual(info, "greater_witch")) {
            if (KirinExternal_CommandReady("sm_greaterwitch"))
            {
                FakeClientCommand(client, "sm_greaterwitch");
                CPrintToChat(client, "{green}[SPM] {default}Greater Witch dipanggil!");
            }
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Greater Witch plugin/command {red}MISSING{default}.");
            }
            Menu_Spawn(client);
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
    menu.AddItem("kirin_uncommon_pop", kirinUncommonReady ? "Kirin Uncommon Population" : "Kirin Uncommon Population [MISSING]");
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

public int Handler_GunsMain(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "give_hub")) Menu_WeaponGiveHub(client);
        else if (StrEqual(info, "drop_spawn")) Menu_Unlimited(client);
        else if (StrEqual(info, "upgrades")) Menu_SubUpgrades(client);
        else if (StrEqual(info, "ammo_spawn"))
        {
            if (KirinExternal_CommandReady("sm_ammo_spawn")) Menu_AmmoSpawn(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} Ammo Pile Spawner: {red}MISSING");
        }
        else if (StrEqual(info, "mounted_hub"))
        {
            if (KirinExternal_CommandReady("sm_mg") || KirinExternal_CommandReady("sm_mgfire")) Menu_MountedWeaponsHub(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} Mounted Gun backend: {red}MISSING");
        }
        else if (StrEqual(info, "cabinet"))
        {
            if (KirinExternal_NativeReady("GunCabinet_ShowMenu")) Menu_GunCabinetManager(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Gun Cabinet.sp tidak dijumpai / belum load.");
                Menu_Guns(client);
            }
        }
        else if (StrEqual(info, "health_cabinet"))
        {
            if (KirinExternal_CommandReady("sm_cabinet") || KirinExternal_CommandReady("sm_cabinetsave")) Menu_HealthCabinetManager(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Health Cabinet plugin: {red}MISSING");
                Menu_Guns(client);
            }
        }
        else if (StrEqual(info, "flaregun"))
        {
            if (KirinExternal_NativeReady("FlareGun_ShowMenu")) Menu_FlareGunManager(client);
            else
            {
                CPrintToChat(client, "{olive}[Kirin]{default} Flare Gun.sp tidak dijumpai / belum load.");
                Menu_Guns(client);
            }
        }
        else if (StrEqual(info, "grenade"))
        {
            Menu_GrenadeHub(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_WeaponGiveHub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "guns")) Menu_GunsCategory(client);
        else if (StrEqual(info, "melee")) Menu_SubMelee(client);
        else if (StrEqual(info, "bombs")) Menu_SubBombs(client);
        else if (StrEqual(info, "meds")) Menu_SubItems(client);
        else if (StrEqual(info, "misc")) Menu_SubMisc(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_MountedWeaponsHub(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "standard"))
        {
            if (KirinExternal_CommandReady("sm_mg")) Menu_SubMinigun(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} sm_mg backend {red}MISSING");
        }
        else if (StrEqual(info, "fire"))
        {
            if (KirinExternal_CommandReady("sm_mgfire")) Menu_SubMinigunFire(client);
            else CPrintToChat(client, "{olive}[Kirin]{default} sm_mgfire backend {red}MISSING");
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GunsCat(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "rifles")) Menu_SubRifles(client);
        else if (StrEqual(info, "shotguns")) Menu_SubShotguns(client);
        else if (StrEqual(info, "snipers")) Menu_SubSnipers(client);
        else if (StrEqual(info, "smgs")) Menu_SubSMG(client); // Khusus SMG
        else if (StrEqual(info, "pistols")) Menu_SubPistols(client); // Khusus Pistol
        else if (StrEqual(info, "special")) Menu_SubSpecial(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_WeaponGiveHub(client);
    }
    return 0;
}

public int Handler_GunsAction(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char weapon[64];
        menu.GetItem(item, weapon, sizeof(weapon));
        if (StrEqual(weapon, "infinite_incendiary") ||
            StrEqual(weapon, "infinite_explosive") ||
            StrEqual(weapon, "infinite_laser") ||
            StrEqual(weapon, "infinite_stop"))
        {
            if (StrEqual(weapon, "infinite_incendiary"))
                SetInfiniteUpgrade(client, 1);
            else if (StrEqual(weapon, "infinite_explosive"))
                SetInfiniteUpgrade(client, 2);
            else if (StrEqual(weapon, "infinite_laser"))
                SetInfiniteUpgrade(client, 3);
            else
                SetInfiniteUpgrade(client, 0);

            Menu_SubUpgrades(client);
        }
        else if (StrEqual(weapon, "auto_incendiary") || StrEqual(weapon, "auto_explosive") || StrEqual(weapon, "auto_laser")) {
            
            int flags = GetCommandFlags("upgrade_add");
            SetCommandFlags("upgrade_add", flags & ~FCVAR_CHEAT);           
            if (StrEqual(weapon, "auto_incendiary")) {
                FakeClientCommand(client, "upgrade_add incendiary_ammo");
                CPrintToChat(client, "{olive}[SPM]{default} Peluru {lightgreen}Berapi{default} diaktifkan!");
            }
            else if (StrEqual(weapon, "auto_explosive")) {
                FakeClientCommand(client, "upgrade_add explosive_ammo");
                CPrintToChat(client, "{olive}[SPM]{default} Peluru {lightgreen}Meletup{default} diaktifkan!");
            }
            else if (StrEqual(weapon, "auto_laser")) {
                FakeClientCommand(client, "upgrade_add laser_sight");
                CPrintToChat(client, "{olive}[SPM]{default} {lightgreen}Laser Sight{default} dipasang!");
            }

            SetCommandFlags("upgrade_add", flags);
        }
        else {
              if (StrEqual(weapon, "upgrade_laser_sight")) {
                int entity = CreateEntityByName("upgrade_laser_sight");
                if (entity != -1) {
                DispatchKeyValue(entity, "model", "models/w_models/weapons/w_laser_sights.mdl");
                DispatchSpawn(entity);
        
                // --- Guna Logik TraceRay (macam SpawnInfectedByModel) ---
                float vecOrigin[3], vecAngles[3], vecEnd[3];
                GetClientEyePosition(client, vecOrigin);
                GetClientEyeAngles(client, vecAngles);
        
                TR_TraceRayFilter(vecOrigin, vecAngles, MASK_SOLID, RayType_Infinite, TraceEntityFilterPlayer);
        
                if (TR_DidHit()) {
                TR_GetEndPosition(vecEnd);
                 vecEnd[2] += 2.0; // Naik sikit supaya tak terbenam
        } else {
                 // Fallback kalau tembak langit
                 GetClientAbsOrigin(client, vecEnd);
                 float fwd[3];
                 GetAngleVectors(vecAngles, fwd, NULL_VECTOR, NULL_VECTOR);
                 vecEnd[0] += fwd[0] * 100.0;
                 vecEnd[1] += fwd[1] * 100.0;
                 vecEnd[2] += 5.0;
           }
        
                TeleportEntity(entity, vecEnd, NULL_VECTOR, NULL_VECTOR);
                CPrintToChat(client, "{olive}[SPM]{default} {lightgreen}Laser Box{default} berjaya muncul di lantai!");
               }
           } 
          else {
                int flags = GetCommandFlags("give");
                SetCommandFlags("give", flags & ~FCVAR_CHEAT);
                FakeClientCommand(client, "give %s", weapon);
                SetCommandFlags("give", flags);

                char cleanName[64];
                strcopy(cleanName, sizeof(cleanName), weapon);
                
                ReplaceString(cleanName, sizeof(cleanName), "weapon_", "");
                ReplaceString(cleanName, sizeof(cleanName), "upgrade_", "");
                ReplaceString(cleanName, sizeof(cleanName), "_", " ");
                
                // 3. --- LOGIK HURUF BESAR (TITLE CASE) ---
                if (cleanName[0] != '\0') {
                    cleanName[0] = CharToUpper(cleanName[0]);
                    for (int i = 1; i < strlen(cleanName); i++) {
                        if (cleanName[i-1] == ' ') {
                            cleanName[i] = CharToUpper(cleanName[i]);
                        }
                    }
                }

              CPrintToChat(client, "{olive}[SPM]{default} Berjaya ambil: {lightgreen}%s", cleanName);
            }
        }

        // --- TAMBAH LOGIK NI KAT BAWAH SEKALI DALAM Handler_GunsAction ---
        if (StrEqual(g_sCategory, "rifles")) Menu_SubRifles(client);
        else if (StrEqual(g_sCategory, "shotguns")) Menu_SubShotguns(client); // Tambah ni
        else if (StrEqual(g_sCategory, "snipers")) Menu_SubSnipers(client);   // Tambah ni
        else if (StrEqual(g_sCategory, "smgs")) Menu_SubSMG(client);         // Tambah ni
        else if (StrEqual(g_sCategory, "pistols")) Menu_SubPistols(client);   // Tambah ni
        else if (StrEqual(g_sCategory, "special")) Menu_SubSpecial(client);   // Tambah ni
        else if (StrEqual(g_sCategory, "melee")) Menu_SubMelee(client);
        else if (StrEqual(g_sCategory, "bombs")) Menu_SubBombs(client);
        else if (StrEqual(g_sCategory, "items")) Menu_SubItems(client);
        else if (StrEqual(g_sCategory, "upgrades")) Menu_SubUpgrades(client); // Tambah ni
        else if (StrEqual(g_sCategory, "misc")) Menu_SubMisc(client);         // Tambah ni

    } 
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        // Keep the original action backend; only return through the new UI hierarchy.
        if (StrEqual(g_sCategory, "rifles") || StrEqual(g_sCategory, "shotguns") ||
            StrEqual(g_sCategory, "snipers") || StrEqual(g_sCategory, "smgs") ||
            StrEqual(g_sCategory, "pistols") || StrEqual(g_sCategory, "special")) {
            Menu_GunsCategory(client);
        }
        else if (StrEqual(g_sCategory, "melee") || StrEqual(g_sCategory, "bombs") ||
                 StrEqual(g_sCategory, "items") || StrEqual(g_sCategory, "misc")) {
            Menu_WeaponGiveHub(client);
        }
        else {
            Menu_Guns(client);
        }
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_AmmoSpawn(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // Pelaksanaan Command menggunakan FakeClientCommandEx
        if (StrEqual(info, "spawn_1"))      FakeClientCommandEx(client, "sm_ammo_spawn 1");
        else if (StrEqual(info, "spawn_2")) FakeClientCommandEx(client, "sm_ammo_spawn 2");
        else if (StrEqual(info, "spawn_3")) FakeClientCommandEx(client, "sm_ammo_spawn 3");
        
        else if (StrEqual(info, "save_1"))  FakeClientCommandEx(client, "sm_ammo_spawn_save 1");
        else if (StrEqual(info, "save_2"))  FakeClientCommandEx(client, "sm_ammo_spawn_save 2");
        else if (StrEqual(info, "save_3"))  FakeClientCommandEx(client, "sm_ammo_spawn_save 3");

        else if (StrEqual(info, "del"))     FakeClientCommandEx(client, "sm_ammo_spawn_del");
        else if (StrEqual(info, "clear"))   FakeClientCommandEx(client, "sm_ammo_spawn_clear");
        else if (StrEqual(info, "wipe"))    FakeClientCommandEx(client, "sm_ammo_spawn_wipe");
        else if (StrEqual(info, "glow"))    FakeClientCommandEx(client, "sm_ammo_spawn_glow");
        else if (StrEqual(info, "list"))    FakeClientCommandEx(client, "sm_ammo_spawn_list");
        else if (StrEqual(info, "ang"))     FakeClientCommandEx(client, "sm_ammo_spawn_ang");
        else if (StrEqual(info, "pos"))     FakeClientCommandEx(client, "sm_ammo_spawn_pos");

        // Buka semula menu supaya pemain boleh terus menggunakan tool
        Menu_AmmoSpawn(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_UnlimitedWeapon(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "unlimited_rifles")) Menu_Unlimited_Rifles(client);
        else if (StrEqual(info, "unlimited_shotguns")) Menu_Unlimited_Shotguns(client);
        else if (StrEqual(info, "unlimited_snipers")) Menu_Unlimited_Snipers(client);
        else if (StrEqual(info, "unlimited_smgs")) Menu_Unlimited_SMG(client);
        else if (StrEqual(info, "unlimited_pistols")) Menu_Unlimited_Pistols(client);
        else if (StrEqual(info, "unlimited_special")) Menu_Unlimited_Special(client);
        else if (StrEqual(info, "unlimited_melee")) Menu_Unlimited_Melee(client);
        else if (StrEqual(info, "unlimited_bombs")) Menu_Unlimited_Bombs(client);
        else if (StrEqual(info, "unlimited_items")) Menu_Unlimited_Items(client);
        else if (StrEqual(info, "unlimited_upgrades")) Menu_Unlimited_Upgrades(client);
        else if (StrEqual(info, "unlimited_misc")) Menu_Unlimited_Misc(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_Guns(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_GunsActionUnlimited(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[64];
        char displayName[64];
        menu.GetItem(item, info, sizeof(info), _, displayName, sizeof(displayName));

        // Drop item guna logik TraceRay Crosshair (Maksimum 200 unit)
        SpawnUnlimitedItem(client, info, g_sCategory, displayName);

        // Buka semula menu unlimited kategori semasa
        ReopenUnlimitedCategoryMenu(client, g_sCategory);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        // DIBAIKI: Kembali ke Menu Kategori Unlimited Items
        Menu_Unlimited(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_SubMinigun(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "mg_0")) FakeClientCommand(client, "sm_mg 0");
        else if (StrEqual(info, "mg_1")) FakeClientCommand(client, "sm_mg 1");
        else if (StrEqual(info, "mgsave_0")) FakeClientCommand(client, "sm_mgsave 0");
        else if (StrEqual(info, "mgsave_1")) FakeClientCommand(client, "sm_mgsave 1");
        else if (StrEqual(info, "mglist")) FakeClientCommand(client, "sm_mglist");
        else if (StrEqual(info, "mgdel")) FakeClientCommand(client, "sm_mgdel");
        else if (StrEqual(info, "mgclear")) FakeClientCommand(client, "sm_mgclear");
        else if (StrEqual(info, "mgwipe")) FakeClientCommand(client, "sm_mgwipe");

        // Buka semula menu mounted gun biasa selepas pilih item
        Menu_SubMinigun(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_MountedWeaponsHub(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SubMinigunFire(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // Guna command backend flamethrower asal; hanya UI dipisahkan.
        if (StrEqual(info, "mgfire_0")) FakeClientCommand(client, "sm_mgfire o");
        else if (StrEqual(info, "mgfire_1")) FakeClientCommand(client, "sm_mgfire 1");
        else if (StrEqual(info, "mgfire_save_0")) FakeClientCommand(client, "sm_mgfire_save 0");
        else if (StrEqual(info, "mgfire_save_1")) FakeClientCommand(client, "sm_mgfire_save 1");
        else if (StrEqual(info, "mgfire_list")) FakeClientCommand(client, "sm_mgfire_list");
        else if (StrEqual(info, "mgfire_del")) FakeClientCommand(client, "sm_mgfire_del");
        else if (StrEqual(info, "mgfire_clear")) FakeClientCommand(client, "sm_mgfire_clear");
        else if (StrEqual(info, "mgfire_wipe")) FakeClientCommand(client, "sm_mgfire_wipe");

        Menu_SubMinigunFire(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_MountedWeaponsHub(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_RSCPSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "auto"))
        {
            RSCP_SetAutoResume(client, !RSCP_IsAutoResumeEnabled(client));
            Menu_RSCPSettings(client);
        }
        else if (StrEqual(info, "save_settings"))
        {
            Menu_RSCPSaveSettings(client);
        }
        else if (StrEqual(info, "restore_settings"))
        {
            Menu_RSCPRestoreSettings(client);
        }
        else if (StrEqual(info, "notify_settings"))
        {
            Menu_RSCPNotifySettings(client);
        }
        else if (StrEqual(info, "sync"))
        {
            RSCP_SyncCurrentStocks(client, true);
            Menu_RSCPSettings(client);
        }
        else if (StrEqual(info, "check"))
        {
            RSCP_PrintIntegrationStatus(client);
            Menu_RSCPSettings(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_RSCPSaveSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "load_flow"))
        {
            int choices[8] = {5, 10, 15, 20, 25, 30, 40, 50};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("loadIntervalFlow", 20),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "loadIntervalFlow", next);
        }
        else if (StrEqual(info, "stock_flow"))
        {
            int choices[7] = {1, 2, 3, 5, 10, 15, 20};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("stockFlow", 5),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "stockFlow", next);
        }
        else if (StrEqual(info, "think"))
        {
            float choices[6] = {1.0, 2.0, 3.0, 5.0, 8.0, 10.0};
            float next = RSCP_NextFloatChoice(
                RSCP_GetFloatSetting("thinkInterval", 5.0),
                choices,
                sizeof(choices)
            );
            RSCP_WriteFloat(client, "thinkInterval", next);
        }
        else if (StrEqual(info, "horde"))
        {
            int choices[6] = {-1, 3, 5, 10, 15, 20};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("hordeBehindFlow", 5),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "hordeBehindFlow", next);
        }
        else if (StrEqual(info, "panic"))
        {
            float choices[5] = {5.0, 10.0, 15.0, 20.0, 30.0};
            float next = RSCP_NextFloatChoice(
                RSCP_GetFloatSetting("disablePanicDelay", 15.0),
                choices,
                sizeof(choices)
            );
            RSCP_WriteFloat(client, "disablePanicDelay", next);
        }
        else if (StrEqual(info, "reference"))
        {
            int current = RSCP_GetIntSetting("getSurvFlowType", 1);
            RSCP_WriteInt(client, "getSurvFlowType", current == 2 ? 1 : 2);
        }
        else if (StrEqual(info, "incap"))
        {
            RSCP_ToggleBool(client, "exclude_IncapSurv", false);
        }
        else if (StrEqual(info, "pinned"))
        {
            RSCP_ToggleBool(client, "exclude_DominatedSurv", false);
        }
        else if (StrEqual(info, "tank"))
        {
            RSCP_ToggleBool(client, "noSave_DuringTankInPlay", true);
        }
        else if (StrEqual(info, "stop_flow"))
        {
            int choices[6] = {-1, 70, 80, 90, 95, 100};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("noSave_AfterFlow", -1),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "noSave_AfterFlow", next);
        }

        Menu_RSCPSaveSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_RSCPSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_RSCPRestoreSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "timing"))
        {
            int current = RSCP_GetIntSetting("restoreTiming", 1);
            RSCP_WriteInt(client, "restoreTiming", current == 2 ? 1 : 2);
        }
        else if (StrEqual(info, "hp"))
        {
            RSCP_ToggleBool(client, "restoreHP", true);
        }
        else if (StrEqual(info, "hp_min"))
        {
            int choices[5] = {-1, 30, 50, 80, 100};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("restoreHP_AtLeast", 80),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "restoreHP_AtLeast", next);
        }
        else if (StrEqual(info, "hp_type"))
        {
            int current = RSCP_GetIntSetting("restoreHP_Type", 0);
            RSCP_WriteInt(client, "restoreHP_Type", (current + 1) % 4);
        }
        else if (StrEqual(info, "weapon"))
        {
            int current = RSCP_GetIntSetting("giveWepapon_AtLeast", 2);
            RSCP_WriteInt(client, "giveWepapon_AtLeast", (current + 1) % 3);
        }
        else if (StrEqual(info, "ammo"))
        {
            float choices[6] = {-1.0, 0.0, 0.25, 0.50, 0.75, 1.0};
            float next = RSCP_NextFloatChoice(
                RSCP_GetFloatSetting("giveAmmo_Multiply", 1.0),
                choices,
                sizeof(choices)
            );
            RSCP_WriteFloat(client, "giveAmmo_Multiply", next);
        }
        else if (StrEqual(info, "fade"))
        {
            RSCP_ToggleBool(client, "fadeOut_Restore", true);
        }
        else if (StrEqual(info, "behind"))
        {
            int choices[6] = {-1, 30, 60, 120, 180, 300};
            int next = RSCP_NextIntChoice(
                RSCP_GetIntSetting("prohibitBehindTime", 120),
                choices,
                sizeof(choices)
            );
            RSCP_WriteInt(client, "prohibitBehindTime", next);
        }

        Menu_RSCPRestoreSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_RSCPSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_RSCPNotifySettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "announce"))
        {
            int current = RSCP_GetIntSetting("saveAnnounce", 2);
            RSCP_WriteInt(client, "saveAnnounce", (current + 1) % 3);
        }
        else if (StrEqual(info, "debug"))
        {
            RSCP_ToggleBool(client, "debug", false);
        }

        Menu_RSCPNotifySettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_RSCPSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_RSCPCheckpointLibrary(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "_previous"))
        {
            RSCP_RestorePrevious(client);
            Menu_RSCPCheckpointLibrary(client);
        }
        else if (StrEqual(info, "_sync"))
        {
            RSCP_SyncCurrentStocks(client, true);
            Menu_RSCPCheckpointLibrary(client);
        }
        else if (info[0] != '_')
        {
            g_iRscpSelectedFlow[client] = StringToInt(info);
            Menu_RSCPCheckpointDetail(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_RSCPCheckpointDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "restore"))
        {
            RSCP_RestoreFlow(client, g_iRscpSelectedFlow[client]);
            Menu_RSCPCheckpointDetail(client);
        }
        else if (StrEqual(info, "previous"))
        {
            RSCP_RestorePrevious(client);
            Menu_RSCPCheckpointDetail(client);
        }
        else if (StrEqual(info, "info"))
        {
            CPrintToChat(
                client,
                "{green}[Kirin RSCP] {default}Restore Library bucket: {olive}Flow %d%%{default}. Data posisi/HP/inventory datang dari VScript asal.",
                g_iRscpSelectedFlow[client]
            );
            Menu_RSCPCheckpointDetail(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_RSCPCheckpointLibrary(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapsMain(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[40];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "checkpoint_backend"))
        {
            // RSCP -> Manual is always allowed. Manual -> missing RSCP is not.
            if (!g_bMapUseRSCP && !RSCP_IsLoaded())
            {
                RSCP_PrintIntegrationStatus(client);
                Menu_Maps(client);
                return 0;
            }

            g_bMapUseRSCP = !g_bMapUseRSCP;

            // MANUAL is the safe/default backend. Disable automatic RSCP restore
            // when leaving RSCP so both systems never restore the same wipe.
            if (!g_bMapUseRSCP && RSCP_IsLoaded())
                RSCP_SetAutoResume(client, false);

            if (!g_bMapUseRSCP && g_bMapResumePersist)
                MapResume_LoadPersistent();

            MapResume_SaveHistory();

            CPrintToChat(
                client,
                "{green}[Kirin CP] {default}Checkpoint backend: {olive}%s{default}.",
                g_bMapUseRSCP ? "RSCP" : "MANUAL"
            );

            Menu_Maps(client);
        }
        else if (StrEqual(info, "resume_run"))
        {
            if (g_bMapUseRSCP)
                RSCP_RestoreLatest(client);
            else
                MapResume_RestoreLatest(client);

            Menu_Maps(client);
        }
        else if (StrEqual(info, "manual_save"))
        {
            if (!g_bMapUseRSCP)
                MapResume_SaveCheckpoint(client, true);

            Menu_Maps(client);
        }
        else if (StrEqual(info, "checkpoint_library"))
        {
            if (g_bMapUseRSCP)
                Menu_RSCPCheckpointLibrary(client);
            else
                Menu_MapCheckpointLibrary(client);
        }
        else if (StrEqual(info, "resume_settings"))
        {
            if (g_bMapUseRSCP)
                Menu_RSCPSettings(client);
            else
                Menu_MapResumeSettings(client);
        }
        else if (StrEqual(info, "current_map"))
        {
            Menu_CurrentMap(client);
        }
        else if (StrEqual(info, "campaigns"))
        {
            Menu_MapCampaignCategories(client);
        }
        else if (StrEqual(info, "map_filter"))
        {
            Menu_MapFilter(client);
        }
        else if (StrEqual(info, "random_maps"))
        {
            Menu_MapRandom(client);
        }
        else if (StrEqual(info, "recent_maps"))
        {
            Menu_MapRecent(client);
        }
        else if (StrEqual(info, "favorite_maps"))
        {
            Menu_MapFavorites(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapCampaignCategories(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "cat_l4d1"))
            Menu_SubL4D1(client);
        else if (StrEqual(info, "cat_l4d2"))
            Menu_SubL4D2(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapResumeSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "mode"))
        {
            g_eMapResumeMode = view_as<MapResumeMode>((view_as<int>(g_eMapResumeMode) + 1) % 5);
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "save_now"))
        {
            MapResume_SaveCheckpoint(client, true);
        }
        else if (StrEqual(info, "restore_health"))
        {
            g_bMapResumeRestoreHealth = !g_bMapResumeRestoreHealth;
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "restore_inventory"))
        {
            g_bMapResumeRestoreInventory = !g_bMapResumeRestoreInventory;
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "sound"))
        {
            g_bMapResumeSound = !g_bMapResumeSound;
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "persist"))
        {
            g_bMapResumePersist = !g_bMapResumePersist;
            MapResume_SaveHistory();

            if (g_bMapResumePersist && g_iMapResumeCount > 0)
                MapResume_SavePersistent();
        }
        else if (StrEqual(info, "step"))
        {
            Menu_MapResumeAutoStep(client);
            return 0;
        }
        else if (StrEqual(info, "combat_delay"))
        {
            if (g_fMapResumeCombatDelay < 4.0)
                g_fMapResumeCombatDelay = 5.0;
            else if (g_fMapResumeCombatDelay < 7.0)
                g_fMapResumeCombatDelay = 8.0;
            else if (g_fMapResumeCombatDelay < 10.0)
                g_fMapResumeCombatDelay = 12.0;
            else
                g_fMapResumeCombatDelay = 3.0;

            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "safe_radius"))
        {
            if (g_fMapResumeSafeRadius < 600.0)
                g_fMapResumeSafeRadius = 700.0;
            else if (g_fMapResumeSafeRadius < 800.0)
                g_fMapResumeSafeRadius = 900.0;
            else if (g_fMapResumeSafeRadius < 1000.0)
                g_fMapResumeSafeRadius = 1200.0;
            else
                g_fMapResumeSafeRadius = 500.0;

            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "cp_limit"))
        {
            if (g_iMapResumeLimit <= 4)
                g_iMapResumeLimit = 6;
            else if (g_iMapResumeLimit <= 6)
                g_iMapResumeLimit = 8;
            else if (g_iMapResumeLimit <= 8)
                g_iMapResumeLimit = 12;
            else
                g_iMapResumeLimit = 4;

            MapResume_TrimToLimit();
            MapResume_SaveHistory();
        }
        else if (StrEqual(info, "clear_target"))
        {
            g_iMapResumeTargetSerial = 0;

            if (g_bMapResumePersist && g_iMapResumeCount > 0)
                MapResume_SavePersistent();

            CPrintToChat(client, "{green}[Kirin CP] {default}Resume target kembali ke Auto Latest.");
        }
        else if (StrEqual(info, "clear_cp"))
        {
            MapResume_ClearCheckpoints(true);
            CPrintToChat(client, "{green}[Kirin CP] {default}Semua checkpoint map ini dibuang.");
        }

        Menu_MapResumeSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapCheckpointLibrary(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        int checkpoint = StringToInt(info);

        if (checkpoint >= 0 && checkpoint < g_iMapResumeCount)
        {
            g_iMapResumeMenuCheckpoint[client] = checkpoint + 1;
            Menu_MapCheckpointDetail(client);
        }
        else
        {
            Menu_MapCheckpointLibrary(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapCheckpointDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        int checkpoint = g_iMapResumeMenuCheckpoint[client] - 1;

        if (checkpoint < 0 || checkpoint >= g_iMapResumeCount)
        {
            g_iMapResumeMenuCheckpoint[client] = 0;
            Menu_MapCheckpointLibrary(client);
            return 0;
        }

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "restore"))
        {
            MapResume_RestoreCheckpoint(client, checkpoint);
            Menu_MapCheckpointDetail(client);
        }
        else if (StrEqual(info, "target"))
        {
            int serial = g_iMapResumeSerial[checkpoint];

            if (g_iMapResumeTargetSerial == serial)
            {
                g_iMapResumeTargetSerial = 0;
                CPrintToChat(client, "{green}[Kirin CP] {default}Resume target kembali ke Auto Latest.");
            }
            else
            {
                g_iMapResumeTargetSerial = serial;
                CPrintToChat(
                    client,
                    "{green}[Kirin CP] {default}Checkpoint {olive}#%d{default} dijadikan Resume Target.",
                    serial
                );
            }

            if (g_bMapResumePersist)
                MapResume_SavePersistent();

            Menu_MapCheckpointDetail(client);
        }
        else if (StrEqual(info, "info"))
        {
            MapResume_PrintCheckpointInfo(client, checkpoint);
            Menu_MapCheckpointDetail(client);
        }
        else if (StrEqual(info, "delete"))
        {
            int serial = g_iMapResumeSerial[checkpoint];

            if (MapResume_DeleteCheckpointAt(checkpoint, true))
            {
                CPrintToChat(
                    client,
                    "{green}[Kirin CP] {default}Checkpoint {olive}#%d{default} dibuang.",
                    serial
                );
            }

            g_iMapResumeMenuCheckpoint[client] = 0;
            Menu_MapCheckpointLibrary(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        g_iMapResumeMenuCheckpoint[client] = 0;
        Menu_MapCheckpointLibrary(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapResumeAutoStep(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        g_fMapResumeStep = StringToFloat(info);

        if (g_fMapResumeStep < 0.0)
            g_fMapResumeStep = 0.0;
        else if (g_fMapResumeStep > 2000.0)
            g_fMapResumeStep = 2000.0;

        MapResume_SaveHistory();

        if (g_fMapResumeStep <= 0.0)
        {
            CPrintToChat(
                client,
                "{green}[Kirin CP] {default}Auto Step: {olive}Adaptive{default} | Current {blue}%.0f units{default}.",
                MapResume_GetEffectiveAutoStep()
            );
        }
        else
        {
            CPrintToChat(
                client,
                "{green}[Kirin CP] {default}Auto Step: {blue}%.0f units{default}.",
                g_fMapResumeStep
            );
        }

        Menu_MapResumeAutoStep(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_MapResumeSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_CurrentMap(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24], current[64], adjacent[64];
        menu.GetItem(item, info, sizeof(info));
        GetCurrentMap(current, sizeof(current));

        if (StrEqual(info, "info"))
        {
            char display[96];
            Map_GetDisplayName(current, display, sizeof(display));

            int flows[KIRIN_RSCP_MAX_LIBRARY];
            int count = RSCP_IsLoaded()
                ? RSCP_GetLibraryFlows(client, flows, sizeof(flows), true)
                : 0;

            CPrintToChat(
                client,
                "{green}[Kirin Map] {default}%s {olive}(%s){default} | RSCP:%s | Library:%d",
                display,
                current,
                RSCP_IsLoaded() ? (RSCP_IsAutoResumeEnabled(client) ? "AUTO" : "MANUAL") : "MISSING",
                count
            );
        }
        else if (StrEqual(info, "restart"))
        {
            Map_ChangeTo(current);
            return 0;
        }
        else if (StrEqual(info, "previous"))
        {
            if (Map_GetAdjacentChapter(current, -1, adjacent, sizeof(adjacent)))
            {
                Map_ChangeTo(adjacent);
                return 0;
            }
        }
        else if (StrEqual(info, "next"))
        {
            if (Map_GetAdjacentChapter(current, 1, adjacent, sizeof(adjacent)))
            {
                Map_ChangeTo(adjacent);
                return 0;
            }
        }
        else if (StrEqual(info, "save_cp"))
        {
            RSCP_SyncCurrentStocks(client, true);
        }
        else if (StrEqual(info, "favorite"))
        {
            MapHistory_ToggleFavorite(current);
        }

        Menu_CurrentMap(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapFilter(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "first"))
            Menu_MapFilterList(client, 0, 0);
        else if (StrEqual(info, "middle"))
            Menu_MapFilterList(client, 1, 0);
        else if (StrEqual(info, "finale"))
            Menu_MapFilterList(client, 2, 0);
        else if (StrEqual(info, "l4d1"))
            Menu_MapFilterList(client, -1, 1);
        else if (StrEqual(info, "l4d2"))
            Menu_MapFilterList(client, -1, 2);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapDirectSelection(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char map[64];
        menu.GetItem(item, map, sizeof(map));

        Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_MapFilter(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapRandom(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16], map[64];
        menu.GetItem(item, info, sizeof(info));

        int type = -1;
        int game = 0;

        if (StrEqual(info, "l4d1"))
            game = 1;
        else if (StrEqual(info, "l4d2"))
            game = 2;
        else if (StrEqual(info, "finale"))
            type = 2;
        else if (StrEqual(info, "first"))
            type = 0;

        if (Map_GetRandomOfficial(type, game, map, sizeof(map)))
            Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapRecent(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char map[64];
        menu.GetItem(item, map, sizeof(map));

        if (map[0] != '_')
            Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_MapFavorites(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char map[64];
        menu.GetItem(item, map, sizeof(map));

        if (map[0] != '_')
            Map_ChangeTo(map);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_Maps(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_L4D2Campaigns(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // Semak mana satu kempen yang diklik
        if (StrEqual(info, "map_dc"))        Menu_MapDeadCenter(client);
        else if (StrEqual(info, "map_tp"))   Menu_MapThePassing(client);
        else if (StrEqual(info, "map_dcarn")) Menu_MapDarkCarnival(client);
        else if (StrEqual(info, "map_sf"))    Menu_MapSwampFever(client);
        else if (StrEqual(info, "map_hr"))    Menu_MapHardRain(client);
        else if (StrEqual(info, "map_pr"))    Menu_MapTheParish(client);
        else if (StrEqual(info, "map_cs"))    Menu_MapColdSteam(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_MapCampaignCategories(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_L4D1Campaigns(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "map_nm")) Menu_MapNoMercy(client);
        else if (StrEqual(info, "map_cc")) Menu_MapCrashCourse(client);
        else if (StrEqual(info, "map_dt")) Menu_MapDeathToll(client);
        else if (StrEqual(info, "map_da")) Menu_MapDeadAir(client);
        else if (StrEqual(info, "map_bh")) Menu_MapBloodHarvest(client);
        else if (StrEqual(info, "map_ts")) Menu_MapTheSacrifice(client);
        else if (StrEqual(info, "map_tls")) Menu_MapTheLastStand(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_MapCampaignCategories(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

public int Handler_MapsAction(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char map[64];
        menu.GetItem(item, map, sizeof(map));
        
        Map_ChangeTo(map);
    } 
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        // Patah balik ke menu kategori map (L4D1/L4D2)
        Menu_Maps(client); 
    } 
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_WarpSettings(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        // Kekal seperti logik asal: tiada target submenu.
        if (StrEqual(info, "warp_to_battle")) {
            ExecuteCheatCommand(client, "warp_all_survivors_to_battlefield", "");
            Menu_WarpSettings(client);
        }
        else if (StrEqual(info, "warp_to_finale")) {
            ExecuteCheatCommand(client, "warp_all_survivors_to_finale", "");
            Menu_WarpSettings(client);
        }
        else if (StrEqual(info, "siwarp")) {
            Menu_InfectedWarpSettings(client);
        }
        else if (StrEqual(info, "warp_far_here")) {
            // Farthest Survivor kekal guna submenu/logik asal.
            strcopy(g_sSelectedWarpType, sizeof(g_sSelectedWarpType), info);
            Menu_WarpCharacterList(client);
        }
        else if (StrEqual(info, "warp_here")
              || StrEqual(info, "warp_to_cp")
              || StrEqual(info, "warp_to_start")) {

            strcopy(g_sWarpTargetType[client], sizeof(g_sWarpTargetType[]), info);
            Menu_WarpSurvivorTargets(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_WarpSurvivorTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char targetCode[32];
        menu.GetItem(item, targetCode, sizeof(targetCode));

        ApplyWarpTarget(client, g_sWarpTargetType[client], targetCode);
        Menu_WarpSurvivorTargets(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_WarpSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

// Handler submenu karakter khusus untuk Farthest Survivor
public int Handler_WarpCharacterList(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char charName[32];
        menu.GetItem(item, charName, sizeof(charName));
        
        if (StrEqual(g_sSelectedWarpType, "warp_far_here")) {
            WarpSpecificSurvivorByName(client, charName);
        }
        
        CPrintToChat(client, "{green}[SPM] {default}Warp dilaksanakan untuk: {olive}%s", charName);
        Menu_WarpSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_WarpSettings(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

// Handler untuk pilihan Infected Warp Utama
public int Handler_InfectedWarpSettings(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        
        // 0 = Semua, 1 = Smoker, 2 = Boomer, 3 = Hunter, 4 = Spitter, 5 = Jockey, 6 = Charger, 8 = Tank
        if (StrEqual(info, "inf_all")) {
            WarpInfectedByClass(client, 0);
            CPrintToChat(client, "{green}[SPM] {default}Semua Special Infected di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_smoker")) {
            WarpInfectedByClass(client, 1);
            CPrintToChat(client, "{green}[SPM] {default}Smoker di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_boomer")) {
            WarpInfectedByClass(client, 2);
            CPrintToChat(client, "{green}[SPM] {default}Boomer di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_hunter")) {
            WarpInfectedByClass(client, 3);
            CPrintToChat(client, "{green}[SPM] {default}Hunter di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_spitter")) {
            WarpInfectedByClass(client, 4);
            CPrintToChat(client, "{green}[SPM] {default}Spitter di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_jockey")) {
            WarpInfectedByClass(client, 5);
            CPrintToChat(client, "{green}[SPM] {default}Jockey di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_charger")) {
            WarpInfectedByClass(client, 6);
            CPrintToChat(client, "{green}[SPM] {default}Charger di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_tank")) {
            WarpInfectedByClass(client, 8);
            CPrintToChat(client, "{green}[SPM] {default}Tank di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_witch")) {
            WarpWitchByType(client, false); // Normal Witch
            CPrintToChat(client, "{green}[SPM] {default}Witch di-warp ke arah aim anda!");
        }
        else if (StrEqual(info, "inf_witch_bride")) {
            WarpWitchByType(client, true); // Witch Bride (The Passing)
            CPrintToChat(client, "{green}[SPM] {default}Witch Bride di-warp ke arah aim anda!");
        }
        
        Menu_InfectedWarpSettings(client); // Refresh menu
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        // Kembali ke menu utama jika perlu
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_TimeSettings(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        
        // Panggil cheat untuk tukar masa
        ExecuteCheatCommand(client, "sv_force_time_of_day", info);
        
        Menu_TimeSettings(client); // Refresh menu sub supaya user nampak perubahan
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_Spawn(client); // Kembali ke Infected Menu
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_KickPlayer(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[10];
        menu.GetItem(item, info, sizeof(info));
        int target = GetClientOfUserId(StringToInt(info));
        
        if (target != 0 && IsClientInGame(target)) {
            char targetName[MAX_NAME_LENGTH];
            GetClientName(target, targetName, sizeof(targetName));
            
            // Kick player manusia
            KickClient(target, "Kicked by Kirin Admin");
            
            CPrintToChat(client, "{olive}[SPM]{default} You kicked: %s", targetName);
        }
        
        Menu_KickPlayer(client); // Refresh senarai
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_VoteSystem(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_AddBotSettings(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        
        int flags = GetCommandFlags("sb_add");
        SetCommandFlags("sb_add", flags & ~FCVAR_CHEAT);
        
        // ================= KUMPULAN =================
        if (StrEqual(info, "add_4_l4d1")) {
            ServerCommand("sb_add NamVet");
            ServerCommand("sb_add TeenGirl");
            ServerCommand("sb_add Manager");
            ServerCommand("sb_add Biker");
            CPrintToChat(client, "{olive}[Menu]{default} Added 4 L4D1 Survivors.");
        }
        else if (StrEqual(info, "add_4_l4d2")) {
            ServerCommand("sb_add Gambler");
            ServerCommand("sb_add Mechanic");
            ServerCommand("sb_add Coach");
            ServerCommand("sb_add Producer");
            CPrintToChat(client, "{olive}[Menu]{default} Added 4 L4D2 Survivors.");
        }
        
        // ================= INDIVIDU L4D1 =================
        else if (StrEqual(info, "bot_bill")) {
            ServerCommand("sb_add NamVet");
            CPrintToChat(client, "{olive}[Menu]{default} Added Bill.");
        }
        else if (StrEqual(info, "bot_zoey")) {
            ServerCommand("sb_add TeenGirl");
            CPrintToChat(client, "{olive}[Menu]{default} Added Zoey.");
        }
        else if (StrEqual(info, "bot_louis")) {
            ServerCommand("sb_add Manager");
            CPrintToChat(client, "{olive}[Menu]{default} Added Louis.");
        }
        else if (StrEqual(info, "bot_francis")) {
            ServerCommand("sb_add Biker");
            CPrintToChat(client, "{olive}[Menu]{default} Added Francis.");
        }
        
        // ================= INDIVIDU L4D2 =================
        else if (StrEqual(info, "bot_nick")) {
            ServerCommand("sb_add Gambler");
            CPrintToChat(client, "{olive}[Menu]{default} Added Nick.");
        }
        else if (StrEqual(info, "bot_ellis")) {
            ServerCommand("sb_add Mechanic");
            CPrintToChat(client, "{olive}[Menu]{default} Added Ellis.");
        }
        else if (StrEqual(info, "bot_coach")) {
            ServerCommand("sb_add Coach");
            CPrintToChat(client, "{olive}[Menu]{default} Added Coach.");
        }
        else if (StrEqual(info, "bot_rochelle")) {
            ServerCommand("sb_add Producer");
            CPrintToChat(client, "{olive}[Menu]{default} Added Rochelle.");
        }
        
        // ================= SUBMENU KICK BY NAME =================
        else if (StrEqual(info, "kick_single_menu")) {
            SetCommandFlags("sb_add", flags);
            Menu_KickBotByName(client);
            return 0;
        }

        // ================= KICK ALL BOTS =================
        else if (StrEqual(info, "kick_all_bots")) {
            for (int i = 1; i <= MaxClients; i++) {
                if (IsClientInGame(i) && IsFakeClient(i)) {
                    KickClient(i, "Kicked by Admin");
                }
            }
            CPrintToChat(client, "{olive}[Menu]{default} All bots kicked.");
        }
        
        SetCommandFlags("sb_add", flags);
        Menu_AddBotSettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_SurvivorBotManagement(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_KickBotByName(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char targetName[32];
        menu.GetItem(item, targetName, sizeof(targetName));

        bool found = false;

        // Cari bot dalam server yang sepadan dengan nama dipilih
        for (int i = 1; i <= MaxClients; i++) {
            if (IsClientInGame(i) && IsFakeClient(i)) {
                char clientName[32];
                GetClientName(i, clientName, sizeof(clientName));

                if (StrContains(clientName, targetName, false) != -1) {
                    KickClient(i, "Kicked by Admin");
                    CPrintToChat(client, "{olive}[Menu]{default} Bot '%s' telah dikick.", clientName);
                    found = true;
                    break;
                }
            }
        }

        if (!found) {
            CPrintToChat(client, "{olive}[Menu]{default} Bot '%s' tidak dijumpai dalam game.", targetName);
        }

        Menu_KickBotByName(client); // Refresh menu kick
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_SurvivorBotManagement(client);
    }
    else if (action == MenuAction_End) {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorActions(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "survivor_action_menu"))
            Menu_SurvivorActionCommands(client);
        else if (StrEqual(info, "survivor_settings"))
            Menu_SurvivorSettings(client);
        else if (StrEqual(info, "survivor_gameplay"))
            Menu_SurvivorGameplaySettings(client);
        else if (StrEqual(info, "survivor_fun"))
            Menu_SurvivorFunControls(client);
        else if (StrEqual(info, "survivor_powers"))
            Menu_SurvivorPowers(client);
        else if (StrEqual(info, "survivor_support"))
            Menu_SurvivorSupport(client);
        else if (StrEqual(info, "bot_management"))
            Menu_SurvivorBotManagement(client);
        else if (StrEqual(info, "speak_player"))
            Menu_SpeakPlayer(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Command_SPMMain(client, 0);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_SurvivorPowers(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "toggle_ammo"))
        {
            ConVar cvar = FindConVar("sv_infinite_ammo");
            if (cvar != null)
                SetConVarInt(cvar, cvar.BoolValue ? 0 : 1);
            Menu_SurvivorPowers(client);
        }
        else if (StrEqual(info, "toggle_god"))
        {
            int val = (GetEntProp(client, Prop_Data, "m_takedamage") == 0) ? 2 : 0;
            SetEntProp(client, Prop_Data, "m_takedamage", val);
            Menu_SurvivorPowers(client);
        }
        else if (StrEqual(info, "toggle_sb_fire"))
        {
            ConVar cvar = FindConVar("sb_open_fire");
            if (cvar != null)
                SetConVarInt(cvar, (cvar.IntValue == 1) ? 0 : 1);
            Menu_SurvivorPowers(client);
        }
        else if (StrEqual(info, "supershove"))
        {
            if (SuperShoveIntegration_IsLoaded())
                Menu_SuperShoveIntegration(client);
            else
            {
                SuperShoveIntegration_PrintStatus(client);
                Menu_SurvivorPowers(client);
            }
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorSupport(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "guardcat"))
        {
            if (GuardCat_IsLoaded())
                Menu_GuardCatDrone(client);
            else
            {
                GuardCat_PrintIntegrationStatus(client);
                Menu_SurvivorSupport(client);
            }
        }
        else if (StrEqual(info, "undeadsurvivors"))
        {
            if (UndeadSurvivorsIntegration_IsLoaded())
                Menu_UndeadSurvivorsIntegration(client);
            else
            {
                UndeadSurvivorsIntegration_PrintStatus(client);
                Menu_SurvivorSupport(client);
            }
        }
        else if (StrEqual(info, "cfmenu"))
        {
            Menu_CFSettings(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorActionCommands(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64];
        menu.GetItem(item, info, sizeof(info));

        ActionType selected = Action_Kill;

        if (StrEqual(info, "surv_action_ignite"))
            selected = Action_Ignite;
        else if (StrEqual(info, "surv_action_extinguish"))
            selected = Action_Extinguish;
        else if (StrEqual(info, "surv_action_stagger"))
            selected = Action_Stagger;
        else if (StrEqual(info, "surv_action_vomit"))
            selected = Action_Vomit;
        else if (StrEqual(info, "surv_action_incap"))
        {
            Menu_SurvivorPunishTargets(client, "incap", "Incap Player");
            return 0;
        }
        else if (StrEqual(info, "surv_action_chase"))
        {
            Menu_SurvivorPunishTargets(client, "chase", "Chase Player");
            return 0;
        }

        Menu_SurvivorActionTargets(client, selected);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

// --------------------------------------------------------------------------
// ClientMenu Torture/Punish parity: Incap Player + Chase Player.
// Pure SourceMod/SDK implementation; admin_system.nut is reference only.
// --------------------------------------------------------------------------
void Kirin_IncapSurvivorNative(int admin, int target)
{
    if (target <= 0 || target > MaxClients || !IsClientInGame(target) || !IsPlayerAlive(target) || GetClientTeam(target) != 2)
        return;

    if (HasEntProp(target, Prop_Send, "m_isIncapacitated") && GetEntProp(target, Prop_Send, "m_isIncapacitated") != 0)
        return;

    ConVar god = FindConVar("god");
    if (god != null && god.BoolValue)
        return;

    if (HasEntProp(target, Prop_Send, "m_healthBuffer"))
        SetEntPropFloat(target, Prop_Send, "m_healthBuffer", 0.0);
    if (HasEntProp(target, Prop_Send, "m_healthBufferTime"))
        SetEntPropFloat(target, Prop_Send, "m_healthBufferTime", GetGameTime());

    int attacker = admin;
    if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker))
        attacker = target;

    // Let the L4D2 engine enter its normal incapacitated state instead of
    // manually forcing animation/netprops.
    SetEntityHealth(target, 1);
    SDKHooks_TakeDamage(target, attacker, attacker, 100.0, DMG_GENERIC);
}

void Kirin_RemoveChaseGoals()
{
    int entity = -1;
    char name[64];
    while ((entity = FindEntityByClassname(entity, "info_goal_infected_chase")) != -1)
    {
        if (!IsValidEntity(entity) || !HasEntProp(entity, Prop_Data, "m_iName"))
            continue;
        GetEntPropString(entity, Prop_Data, "m_iName", name, sizeof(name));
        if (StrEqual(name, "kirin_admin_chase", false))
            AcceptEntityInput(entity, "Kill");
    }
}

int Kirin_CreateChaseGoalForTarget(int target)
{
    if (target <= 0 || target > MaxClients || !IsClientInGame(target) || !IsPlayerAlive(target) || GetClientTeam(target) != 2)
        return -1;

    int chase = CreateEntityByName("info_goal_infected_chase");
    if (chase == -1)
        return -1;

    DispatchKeyValue(chase, "targetname", "kirin_admin_chase");
    DispatchSpawn(chase);
    ActivateEntity(chase);

    float origin[3];
    GetClientAbsOrigin(target, origin);
    TeleportEntity(chase, origin, NULL_VECTOR, NULL_VECTOR);

    SetVariantString("!activator");
    AcceptEntityInput(chase, "SetParent", target, chase);
    AcceptEntityInput(chase, "Enable");
    return chase;
}

void Kirin_ChaseTargetNative(int target)
{
    Kirin_RemoveChaseGoals();
    Kirin_CreateChaseGoalForTarget(target);
}

void Kirin_ChaseAllNative()
{
    Kirin_RemoveChaseGoals();
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientInGame(i) && IsPlayerAlive(i) && GetClientTeam(i) == 2)
            Kirin_CreateChaseGoalForTarget(i);
    }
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

public int Handler_SurvivorPunishTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64], parts[2][32];
        menu.GetItem(item, info, sizeof(info));
        if (ExplodeString(info, "|", parts, 2, 32) < 2)
        {
            Menu_SurvivorActionCommands(client);
            return 0;
        }

        char actionName[32], targetCode[32];
        strcopy(actionName, sizeof(actionName), parts[0]);
        strcopy(targetCode, sizeof(targetCode), parts[1]);

        if (StrEqual(actionName, "incap"))
        {
            if (StrEqual(targetCode, "all"))
            {
                for (int i = 1; i <= MaxClients; i++)
                    if (IsClientInGame(i) && IsPlayerAlive(i) && GetClientTeam(i) == 2)
                        Kirin_IncapSurvivorNative(client, i);
            }
            else if (StrEqual(targetCode, "bots"))
            {
                for (int i = 1; i <= MaxClients; i++)
                    if (IsClientInGame(i) && IsFakeClient(i) && IsPlayerAlive(i) && GetClientTeam(i) == 2)
                        Kirin_IncapSurvivorNative(client, i);
            }
            else
            {
                int target = StrEqual(targetCode, "me") ? client : GetClientOfUserId(StringToInt(targetCode));
                Kirin_IncapSurvivorNative(client, target);
            }
        }
        else if (StrEqual(actionName, "chase"))
        {
            if (StrEqual(targetCode, "all"))
                Kirin_ChaseAllNative();
            else if (StrEqual(targetCode, "stop"))
                Kirin_RemoveChaseGoals();
            else
            {
                int target = StrEqual(targetCode, "me") ? client : GetClientOfUserId(StringToInt(targetCode));
                Kirin_ChaseTargetNative(target);
            }
        }

        if (StrEqual(actionName, "incap"))
            Menu_SurvivorPunishTargets(client, "incap", "Incap Player");
        else
            Menu_SurvivorPunishTargets(client, "chase", "Chase Player");
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActionCommands(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_SurvivorBotManagement(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "add_bot_settings"))
        {
            Menu_AddBotSettings(client);
            return 0;
        }
        if (StrEqual(info, "take_control"))
        {
            int flags = GetCommandFlags("sb_takecontrol");
            SetCommandFlags("sb_takecontrol", flags & ~FCVAR_CHEAT);
            FakeClientCommand(client, "sb_takecontrol");
            SetCommandFlags("sb_takecontrol", flags);
            Menu_SurvivorBotManagement(client);
            return 0;
        }
        if (StrEqual(info, "kick_bot"))
        {
            Menu_KickBotByName(client);
            return 0;
        }
        if (StrEqual(info, "kick_all_bots"))
        {
            int kicked = 0;
            for (int i = 1; i <= MaxClients; i++)
            {
                if (IsClientInGame(i) && IsFakeClient(i) && GetClientTeam(i) == 2)
                {
                    KickClient(i, "Kicked by Admin");
                    kicked++;
                }
            }
            CPrintToChat(client, "{olive}[Menu]{default} Survivor bots kicked: {lightgreen}%d", kicked);
            Menu_SurvivorBotManagement(client);
            return 0;
        }
        if (StrEqual(info, "left4bots"))
        {
            Menu_BotsManager(client);
            return 0;
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorActionTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64], actionText[16], target[32];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][32];
        ExplodeString(info, "|", parts, 2, 32);
        strcopy(actionText, sizeof(actionText), parts[0]);
        strcopy(target, sizeof(target), parts[1]);

        ActionType selected = view_as<ActionType>(StringToInt(actionText));

        if (StrEqual(target, "all"))
            ApplyActionAllSurvivors(client, selected);
        else if (StrEqual(target, "bot"))
            ApplyActionSurvivorBots(client, selected);
        else if (StrEqual(target, "me"))
            ApplyActionToTarget(client, client, selected);
        else
            ApplyActionSurvivorCharacter(client, target, selected);

        Menu_SurvivorActionTargets(client, selected);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActionCommands(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_InfectedActions(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64];
        menu.GetItem(item, info, sizeof(info));

        ActionType selected = Action_Kill;

        if (StrEqual(info, "inf_action_ignite"))
            selected = Action_Ignite;
        else if (StrEqual(info, "inf_action_extinguish"))
            selected = Action_Extinguish;
        else if (StrEqual(info, "inf_action_stagger"))
            selected = Action_Stagger;
        else if (StrEqual(info, "inf_action_vomit"))
            selected = Action_Vomit;

        Menu_InfectedActionTargets(client, selected);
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

public int Handler_InfectedActionTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64], actionText[16], target[32];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][32];
        ExplodeString(info, "|", parts, 2, 32);
        strcopy(actionText, sizeof(actionText), parts[0]);
        strcopy(target, sizeof(target), parts[1]);

        ActionType selected = view_as<ActionType>(StringToInt(actionText));

        if (StrEqual(target, "all"))
        {
            ApplyActionAllInfected(client, selected);
        }
        else if (StrEqual(target, "boomer"))
        {
            ApplyActionInfectedType(client, 2, selected);
        }
        else if (StrEqual(target, "smoker"))
        {
            ApplyActionInfectedType(client, 1, selected);
        }
        else if (StrEqual(target, "hunter"))
        {
            ApplyActionInfectedType(client, 3, selected);
        }
        else if (StrEqual(target, "spitter"))
        {
            ApplyActionInfectedType(client, 4, selected);
        }
        else if (StrEqual(target, "jockey"))
        {
            ApplyActionInfectedType(client, 5, selected);
        }
        else if (StrEqual(target, "charger"))
        {
            ApplyActionInfectedType(client, 6, selected);
        }
        else if (StrEqual(target, "tank"))
        {
            ApplyActionInfectedType(client, 8, selected);
        }
        else if (StrEqual(target, "witch"))
        {
            ApplyActionWitches(client, false, selected);
        }
        else if (StrEqual(target, "witch_bride"))
        {
            ApplyActionWitches(client, true, selected);
        }

        Menu_InfectedActionTargets(client, selected);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_InfectedActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_ReleaseVictim(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        int filter = 0;
        if (StrEqual(info, "smoker")) filter = 1;
        else if (StrEqual(info, "hunter")) filter = 3;
        else if (StrEqual(info, "jockey")) filter = 5;
        else if (StrEqual(info, "charger")) filter = 6;

        int released = Kirin_ReleasePinnedVictims(filter);
        CPrintToChat(client, "{olive}[Kirin]{default} Released pinned victims: {lightgreen}%d", released);
        Menu_ReleaseVictim(client);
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

public int Handler_WitchAggroManager(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "calm_witch"))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Calm Witch: {lightgreen}%d", Kirin_WitchCalm(1));
            Menu_WitchAggroManager(client);
        }
        else if (StrEqual(info, "calm_bride"))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Calm Bride: {lightgreen}%d", Kirin_WitchCalm(2));
            Menu_WitchAggroManager(client);
        }
        else if (StrEqual(info, "calm_all"))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Calm all Witches: {lightgreen}%d", Kirin_WitchCalm(0));
            Menu_WitchAggroManager(client);
        }
        else
        {
            if (StrEqual(info, "aggro_witch")) g_iKirinWitchAggroMode[client] = 1;
            else if (StrEqual(info, "aggro_bride")) g_iKirinWitchAggroMode[client] = 2;
            else g_iKirinWitchAggroMode[client] = 0;

            Menu_WitchAggroTargets(client);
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

public int Handler_WitchAggroTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));

        int target = GetClientOfUserId(StringToInt(info));
        if (target > 0 && IsClientInGame(target) && IsPlayerAlive(target) && GetClientTeam(target) == 2)
        {
            int changed = Kirin_WitchAggroTarget(g_iKirinWitchAggroMode[client], target);
            CPrintToChat(client, "{olive}[Kirin]{default} Witches targeted to {lightgreen}%N{default}: %d", target, changed);
        }
        Menu_WitchAggroTargets(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_WitchAggroManager(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_HumanTankControl(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "human_tank_toggle"))
        {
            g_bKirinHumanPlayerTank = !g_bKirinHumanPlayerTank;
            if (g_bKirinHumanPlayerTank)
                KirinTank_AssignCurrentBotToHuman(client, true);
        }
        else if (StrEqual(info, "instant_swap_toggle"))
        {
            g_bKirinInstantTankSwap = !g_bKirinInstantTankSwap;
        }
        else if (StrEqual(info, "swap_tank") && g_bKirinInstantTankSwap)
        {
            Menu_TankSwapTargets(client);
            return 0;
        }

        Menu_HumanTankControl(client);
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

public int Handler_TankSwapTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        if (!g_bKirinInstantTankSwap)
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Instant Tank Swap is OFF.");
            Menu_HumanTankControl(client);
            return 0;
        }

        char info[24];
        menu.GetItem(item, info, sizeof(info));
        int tank = KirinTank_FindCurrentTank();

        if (tank <= 0)
        {
            CPrintToChat(client, "{olive}[Kirin]{default} No active Tank found.");
            Menu_HumanTankControl(client);
            return 0;
        }

        if (StrEqual(info, "ai"))
        {
            if (!IsFakeClient(tank))
            {
                L4D_ReplaceWithBot(tank);
                CPrintToChatAll("{olive}[Kirin]{default} Tank control returned to {lightgreen}AI Bot{default}.");
            }
        }
        else
        {
            int target = GetClientOfUserId(StringToInt(info));
            if (target > 0 && IsClientInGame(target) && !IsFakeClient(target) && GetClientTeam(target) == 3)
            {
                if (KirinTank_ReplaceController(tank, target))
                    CPrintToChatAll("{olive}[Kirin]{default} Tank control swapped to {lightgreen}%N{default}.", target);
            }
        }

        Menu_HumanTankControl(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_HumanTankControl(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_PlayableWitch(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "enable"))
        {
            int value = PlayableWitch_GetInt("l4d_witch_enable", 2) + 1;
            if (value > 2) value = 0;
            PlayableWitch_SetInt("l4d_witch_enable", value);
        }
        else if (StrEqual(info, "team"))
        {
            int value = PlayableWitch_GetInt("l4d_witch_team", 1) + 1;
            if (value > 3) value = 1;
            PlayableWitch_SetInt("l4d_witch_team", value);
        }
        else if (StrEqual(info, "primary"))
        {
            Menu_PlayableWitchDamage(client, true);
            return 0;
        }
        else if (StrEqual(info, "secondary"))
        {
            Menu_PlayableWitchDamage(client, false);
            return 0;
        }
        else if (StrEqual(info, "help"))
        {
            CPrintToChat(client, "{olive}[Playable Witch]{default} Aim at a Witch within 200 units, hold {lightgreen}Duck or Zoom{default}, then {lightgreen}Jump{default} to take/release control.");
        }
        else if (StrEqual(info, "status"))
        {
            PlayableWitch_PrintStatus(client);
        }

        Menu_PlayableWitch(client);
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

public int Handler_PlayableWitchDamage(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24], parts[2][16];
        menu.GetItem(item, info, sizeof(info));
        ExplodeString(info, "|", parts, 2, 16);

        int value = StringToInt(parts[1]);
        if (StrEqual(parts[0], "p"))
            PlayableWitch_SetInt("l4d_witch_damage_primary", value);
        else
            PlayableWitch_SetInt("l4d_witch_damage_secondary", value);

        Menu_PlayableWitch(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_PlayableWitch(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        SurvivorActionType selected = Survivor_MaxHealth;

        if (StrEqual(info, "surv_defib"))
            selected = Survivor_Defib;
        else if (StrEqual(info, "surv_respawn"))
            selected = Survivor_Respawn;
        else if (StrEqual(info, "surv_freeze"))
            selected = Survivor_Freeze;
        else if (StrEqual(info, "surv_hurt"))
            selected = Survivor_Hurt;
        else if (StrEqual(info, "surv_revive"))
            selected = Survivor_Revive;

        Menu_SurvivorTargets(client, selected);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_SurvivorTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[64];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][32];
        int count = ExplodeString(info, "|", parts, 2, 32);
        if (count < 2)
        {
            Menu_SurvivorSettings(client);
            return 0;
        }

        SurvivorActionType selected = view_as<SurvivorActionType>(StringToInt(parts[0]));
        char targetCode[32];
        strcopy(targetCode, sizeof(targetCode), parts[1]);

        if (StrEqual(targetCode, "all"))
        {
            for (int i = 1; i <= MaxClients; i++)
            {
                if (IsClientInGame(i) && GetClientTeam(i) == 2)
                    ApplySurvivorAction(client, i, selected);
            }
        }
        else if (StrEqual(targetCode, "bot"))
        {
            for (int i = 1; i <= MaxClients; i++)
            {
                if (IsClientInGame(i) && IsFakeClient(i) && GetClientTeam(i) == 2)
                    ApplySurvivorAction(client, i, selected);
            }
        }
        else if (StrEqual(targetCode, "me"))
        {
            if (IsClientInGame(client) && GetClientTeam(client) == 2)
                ApplySurvivorAction(client, client, selected);
        }
        else
        {
            for (int i = 1; i <= MaxClients; i++)
            {
                if (!IsClientInGame(i) || GetClientTeam(i) != 2)
                    continue;

                if (SurvivorCharacterMatches(i, targetCode))
                {
                    ApplySurvivorAction(client, i, selected);
                    break;
                }
            }
        }

        Menu_SurvivorTargets(client, selected);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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

public int Handler_EventSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "event_finale"))
        {
            EventAction_StartFinale(client);
        }
        else if (StrEqual(info, "event_gascanfire"))
        {
            Menu_GascanFire(client);
            return 0;
        }
        else if (StrEqual(info, "event_smokersmoke"))
        {
            Menu_SmokerSmoke(client);
            return 0;
        }
        else if (StrEqual(info, "event_spitteracid"))
        {
            Menu_SpitterAcid(client);
            return 0;
        }
        else if (StrEqual(info, "event_dropfire"))
        {
            EventAction_DropFire(client);
        }
        else if (StrEqual(info, "event_spit"))
        {
            EventAction_DropSpit(client);
        }
        else if (StrEqual(info, "event_rescue"))
        {
            EventAction_Rescue(client);
        }
        else if (StrEqual(info, "event_timescale"))
        {
            Menu_EventTimescale(client);
            return 0;
        }
        else if (StrEqual(info, "event_fog"))
        {
            Menu_EventFogPresets(client);
            return 0;
        }

        Menu_EventSettings(client);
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


// =============================================================================
// CLIENTMENU SELECTED PORTS (1,2,3,7,8) - PURE SOURCEMOD
// clientmenu.txt/admin_system.nut are reference material only. No VScript or
// scripted_user_func dependency is used by these ports.
// =============================================================================

bool Kirin_SetCvarPresetValue(int client, const char[] cvarName, const char[] value)
{
    if (client < 1 || client > MaxClients)
        return false;

    ConVar cvar = FindConVar(cvarName);
    if (cvar == null)
        return false;

    cvar.SetString(value);
    return true;
}

int Kirin_GetCvarIntValue(const char[] cvarName, int fallback = 0)
{
    ConVar cvar = FindConVar(cvarName);
    return cvar != null ? cvar.IntValue : fallback;
}

float Kirin_GetCvarFloatValue(const char[] cvarName, float fallback = 0.0)
{
    ConVar cvar = FindConVar(cvarName);
    return cvar != null ? cvar.FloatValue : fallback;
}

void Kirin_GetNativeAdminPath(char[] path, int maxlen)
{
    BuildPath(Path_SM, path, maxlen, KIRIN_NATIVE_ADMIN_FILE);
}

bool Kirin_GetSteam2Id(int client, char[] auth, int maxlen)
{
    auth[0] = '\0';
    return client > 0 && client <= MaxClients && IsClientInGame(client) && !IsFakeClient(client) &&
           GetClientAuthId(client, AuthId_Steam2, auth, maxlen, true);
}

bool Kirin_NativeAdminFileContains(const char[] auth)
{
    char path[PLATFORM_MAX_PATH];
    Kirin_GetNativeAdminPath(path, sizeof(path));
    if (!FileExists(path))
        return false;

    File file = OpenFile(path, "r");
    if (file == null)
        return false;

    char line[128];
    bool found = false;
    while (file.ReadLine(line, sizeof(line)))
    {
        TrimString(line);
        if (line[0] == '\0' || line[0] == ';' || (line[0] == '/' && line[1] == '/'))
            continue;
        if (StrEqual(line, auth, false))
        {
            found = true;
            break;
        }
    }
    delete file;
    return found;
}

bool Kirin_NativeAdminFileAdd(const char[] auth)
{
    if (Kirin_NativeAdminFileContains(auth))
        return true;

    char path[PLATFORM_MAX_PATH];
    Kirin_GetNativeAdminPath(path, sizeof(path));
    File file = OpenFile(path, "a");
    if (file == null)
        return false;
    file.WriteLine("%s", auth);
    delete file;
    return true;
}

bool Kirin_NativeAdminFileRemove(const char[] auth)
{
    char path[PLATFORM_MAX_PATH];
    Kirin_GetNativeAdminPath(path, sizeof(path));
    if (!FileExists(path))
        return false;

    File file = OpenFile(path, "r");
    if (file == null)
        return false;

    ArrayList keep = new ArrayList(ByteCountToCells(128));
    char line[128];
    bool removed = false;
    while (file.ReadLine(line, sizeof(line)))
    {
        TrimString(line);
        if (line[0] == '\0')
            continue;
        if (StrEqual(line, auth, false))
        {
            removed = true;
            continue;
        }
        keep.PushString(line);
    }
    delete file;

    if (!removed)
    {
        delete keep;
        return false;
    }

    file = OpenFile(path, "w");
    if (file == null)
    {
        delete keep;
        return false;
    }

    for (int i = 0; i < keep.Length; i++)
    {
        keep.GetString(i, line, sizeof(line));
        file.WriteLine("%s", line);
    }
    delete file;
    delete keep;
    return true;
}

void Kirin_ApplyPersistedNativeAdmin(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || IsFakeClient(client))
        return;

    char auth[64];
    if (!Kirin_GetSteam2Id(client, auth, sizeof(auth)) || !Kirin_NativeAdminFileContains(auth))
        return;

    if ((GetUserFlagBits(client) & ADMFLAG_ROOT) == 0)
    {
        AddUserFlags(client, Admin_Root);
        g_bKirinNativeAdminApplied[client] = true;
    }
}

void Kirin_NativeAdminAdd(int admin, int target)
{
    char auth[64];
    if (!Kirin_GetSteam2Id(target, auth, sizeof(auth)))
    {
        CPrintToChat(admin, "{olive}[Kirin]{default} SteamID target belum tersedia.");
        return;
    }

    if (!Kirin_NativeAdminFileAdd(auth))
    {
        CPrintToChat(admin, "{olive}[Kirin]{default} Gagal menyimpan admin ke config SourceMod Kirin.");
        return;
    }

    if ((GetUserFlagBits(target) & ADMFLAG_ROOT) == 0)
    {
        AddUserFlags(target, Admin_Root);
        g_bKirinNativeAdminApplied[target] = true;
    }
    CPrintToChat(admin, "{olive}[Kirin]{default} Admin ditambah: {lightgreen}%N{default}.", target);
}

void Kirin_NativeAdminRemove(int admin, int target)
{
    char auth[64];
    if (!Kirin_GetSteam2Id(target, auth, sizeof(auth)))
    {
        CPrintToChat(admin, "{olive}[Kirin]{default} SteamID target belum tersedia.");
        return;
    }

    bool removed = Kirin_NativeAdminFileRemove(auth);
    if (g_bKirinNativeAdminApplied[target])
    {
        RemoveUserFlags(target, Admin_Root);
        g_bKirinNativeAdminApplied[target] = false;
    }

    CPrintToChat(admin, "{olive}[Kirin]{default} %s: {lightgreen}%N{default}.", removed ? "Admin dibuang" : "Target tidak ada dalam Kirin admin list", target);
}

void Kirin_NativeBanClient(int admin, int target)
{
    if (target <= 0 || target > MaxClients || !IsClientInGame(target) || IsFakeClient(target))
        return;
    if (target == admin)
    {
        CPrintToChat(admin, "{olive}[Kirin]{default} Kau tidak boleh ban diri sendiri dari menu ini.");
        return;
    }

    char name[MAX_NAME_LENGTH];
    GetClientName(target, name, sizeof(name));
    BanClient(target, 0, BANFLAG_AUTO, "Banned by Kirin Menu", "Banned by Kirin Menu", "kirin_menu", admin);
    CPrintToChat(admin, "{olive}[Kirin]{default} Ban permanent dihantar untuk {lightgreen}%s{default}.", name);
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

public int Handler_KirinManageAdmins(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "add"))
            Menu_KirinNativeAdminTargets(client, "add", "Add Admin");
        else if (StrEqual(info, "remove"))
            Menu_KirinNativeAdminTargets(client, "remove", "Remove Admin");
        else if (StrEqual(info, "ban"))
            Menu_KirinNativeAdminTargets(client, "ban", "Ban Player");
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

public int Handler_KirinNativeAdminTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[64], parts[2][32];
        menu.GetItem(item, info, sizeof(info));
        if (ExplodeString(info, "|", parts, 2, 32) < 2)
        {
            Menu_KirinManageAdmins(client);
            return 0;
        }

        int target = GetClientOfUserId(StringToInt(parts[1]));
        if (target <= 0 || !IsClientInGame(target) || IsFakeClient(target))
        {
            CPrintToChat(client, "{olive}[Kirin]{default} Target sudah tidak tersedia.");
            Menu_KirinManageAdmins(client);
            return 0;
        }

        if (StrEqual(parts[0], "add"))
            Kirin_NativeAdminAdd(client, target);
        else if (StrEqual(parts[0], "remove"))
            Kirin_NativeAdminRemove(client, target);
        else if (StrEqual(parts[0], "ban"))
            Kirin_NativeBanClient(client, target);

        Menu_KirinManageAdmins(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_KirinManageAdmins(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorGameplaySettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "crawling"))
        {
            bool on = Kirin_GetCvarIntValue("survivor_allow_crawling", 0) != 0;
            Kirin_SetCvarPresetValue(client, "survivor_allow_crawling", on ? "0" : "1");
        }
        else if (StrEqual(info, "fast_crawl"))
        {
            bool on = Kirin_GetCvarFloatValue("survivor_crouch_speed", 75.0) > 100.0 ||
                      Kirin_GetCvarFloatValue("survivor_crawl_speed", 15.0) > 30.0;
            Kirin_SetCvarPresetValue(client, "survivor_crouch_speed", on ? "75" : "150");
            Kirin_SetCvarPresetValue(client, "survivor_crawl_speed", on ? "15" : "75");
        }
        else if (StrEqual(info, "bleed"))
        {
            bool on = Kirin_GetCvarFloatValue("pain_pills_decay_rate", 0.0) > 0.01 ||
                      Kirin_GetCvarFloatValue("survivor_incap_decay_rate", 0.0) > 0.01;
            Kirin_SetCvarPresetValue(client, "pain_pills_decay_rate", on ? "0" : "0.27");
            Kirin_SetCvarPresetValue(client, "survivor_incap_decay_rate", on ? "0" : "3");
        }
        else if (StrEqual(info, "fast_heal"))
        {
            bool on = Kirin_GetCvarFloatValue("first_aid_kit_use_duration", 5.0) <= 3.0 &&
                      Kirin_GetCvarFloatValue("survivor_revive_duration", 5.0) <= 3.0;
            Kirin_SetCvarPresetValue(client, "first_aid_kit_use_duration", on ? "5" : "2.5");
            Kirin_SetCvarPresetValue(client, "survivor_revive_duration", on ? "5" : "2.5");
        }
        else if (StrEqual(info, "upgrade_hp"))
        {
            bool on = Kirin_GetCvarFloatValue("first_aid_heal_percent", 0.8) >= 0.99 &&
                      Kirin_GetCvarIntValue("pain_pills_health_value", 50) >= 100;
            Kirin_SetCvarPresetValue(client, "first_aid_heal_percent", on ? "0.8" : "1");
            Kirin_SetCvarPresetValue(client, "pain_pills_health_value", on ? "50" : "100");
            Kirin_SetCvarPresetValue(client, "adrenaline_health_buffer", on ? "25" : "50");
            Kirin_SetCvarPresetValue(client, "z_survivor_respawn_health", on ? "50" : "100");
            Kirin_SetCvarPresetValue(client, "survivor_limp_health", on ? "40" : "20");
            Kirin_SetCvarPresetValue(client, "survivor_revive_health", on ? "30" : "60");
            Kirin_SetCvarPresetValue(client, "survivor_incap_health", on ? "300" : "600");
            Kirin_SetCvarPresetValue(client, "survivor_ledge_grab_health", on ? "300" : "600");
        }
        else if (StrEqual(info, "survivor_glow"))
        {
            bool on = Kirin_GetCvarIntValue("sv_disable_glow_survivors", 0) == 0;
            Kirin_SetCvarPresetValue(client, "sv_disable_glow_survivors", on ? "1" : "0");
            Kirin_SetCvarPresetValue(client, "sv_rescue_disabled", on ? "1" : "0");
        }

        Menu_SurvivorGameplaySettings(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorFunControls(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "fly"))
            Menu_SurvivorFunTargets(client, "fly", "Fly Player");
        else if (StrEqual(info, "eject"))
            Menu_SurvivorFunTargets(client, "eject", "Eject Player");
        else if (StrEqual(info, "bash"))
            Menu_SurvivorBashMode(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorBashMode(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        Menu_SurvivorFunTargets(client, info, "Bash Target");
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorFunControls(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_SurvivorFunTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[64], parts[2][32];
        menu.GetItem(item, info, sizeof(info));
        if (ExplodeString(info, "|", parts, 2, 32) < 2)
        {
            Menu_SurvivorFunControls(client);
            return 0;
        }

        char actionName[32], targetCode[32];
        strcopy(actionName, sizeof(actionName), parts[0]);
        strcopy(targetCode, sizeof(targetCode), parts[1]);

        if (StrEqual(targetCode, "all"))
        {
            for (int i = 1; i <= MaxClients; i++)
            {
                if (!IsClientInGame(i) || !IsPlayerAlive(i) || GetClientTeam(i) != 2)
                    continue;
                if (StrEqual(actionName, "fly"))
                    Kirin_ToggleFlyNative(client, i);
                else if (StrEqual(actionName, "eject"))
                    Kirin_EjectSurvivorNative(i);
                else if (StrEqual(actionName, "bash_enable"))
                    Kirin_SetBashModeNative(i, 0);
                else if (StrEqual(actionName, "bash_disable"))
                    Kirin_SetBashModeNative(i, 1);
                else if (StrEqual(actionName, "bash_limit"))
                    Kirin_SetBashModeNative(i, 2);
            }
        }
        else
        {
            int target = StrEqual(targetCode, "me") ? client : GetClientOfUserId(StringToInt(targetCode));
            if (target > 0 && IsClientInGame(target) && IsPlayerAlive(target) && GetClientTeam(target) == 2)
            {
                if (StrEqual(actionName, "fly"))
                    Kirin_ToggleFlyNative(client, target);
                else if (StrEqual(actionName, "eject"))
                    Kirin_EjectSurvivorNative(target);
                else if (StrEqual(actionName, "bash_enable"))
                    Kirin_SetBashModeNative(target, 0);
                else if (StrEqual(actionName, "bash_disable"))
                    Kirin_SetBashModeNative(target, 1);
                else if (StrEqual(actionName, "bash_limit"))
                    Kirin_SetBashModeNative(target, 2);
            }
        }

        Menu_SurvivorFunControls(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_SurvivorFunControls(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

void Kirin_ToggleFlyNative(int admin, int target)
{
    if (target <= 0 || target > MaxClients || !IsClientInGame(target) || !IsPlayerAlive(target) || GetClientTeam(target) != 2)
        return;

    g_bKirinFlyEnabled[target] = !g_bKirinFlyEnabled[target];
    CPrintToChat(admin, "{olive}[Kirin]{default} Fly {lightgreen}%s{default} -> %N", g_bKirinFlyEnabled[target] ? "ON" : "OFF", target);
}

void Kirin_SetBashModeNative(int target, int mode)
{
    if (target <= 0 || target > MaxClients || !IsClientInGame(target) || GetClientTeam(target) != 2)
        return;
    g_iKirinBashMode[target] = mode;
}

void Kirin_EjectSurvivorNative(int target)
{
    if (target <= 0 || !IsClientInGame(target) || !IsPlayerAlive(target) || GetClientTeam(target) != 2)
        return;

    float velocity[3] = {0.0, 0.0, 500.0};
    TeleportEntity(target, NULL_VECTOR, NULL_VECTOR, velocity);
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

public int Handler_EventTimescale(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char value[16];
        menu.GetItem(item, value, sizeof(value));

        Kirin_SetCvarPresetValue(client, "cl_phys_timescale", value);
        ConVar hostTimescale = FindConVar("host_timescale");
        if (hostTimescale != null)
            hostTimescale.SetFloat(StringToFloat(value));

        CPrintToChat(client, "{olive}[Kirin]{default} Timescale -> {lightgreen}%sx", value);
        Menu_EventTimescale(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EventSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

// -----------------------------------------------------------------------------
// 8. EVENT SETTINGS -> FOG PRESETS
// -----------------------------------------------------------------------------
void Kirin_ApplyFogPreset(int client, int preset)
{
    if (preset == 0) // Default fog
    {
        Kirin_SetCvarPresetValue(client, "fog_override", "0");
        Kirin_SetCvarPresetValue(client, "fog_enable", "1");
        Kirin_SetCvarPresetValue(client, "fog_start", "-1");
        Kirin_SetCvarPresetValue(client, "fog_end", "-1");
        Kirin_SetCvarPresetValue(client, "fog_startskybox", "-1");
        Kirin_SetCvarPresetValue(client, "fog_endskybox", "-1");
        Kirin_SetCvarPresetValue(client, "fog_enableskybox", "1");
    }
    else if (preset == 1) // More fog
    {
        Kirin_SetCvarPresetValue(client, "fog_override", "1");
        Kirin_SetCvarPresetValue(client, "fog_enable", "1");
        Kirin_SetCvarPresetValue(client, "fog_start", "242");
        Kirin_SetCvarPresetValue(client, "fog_end", "730");
        Kirin_SetCvarPresetValue(client, "fog_startskybox", "-10000");
        Kirin_SetCvarPresetValue(client, "fog_endskybox", "-10000");
        Kirin_SetCvarPresetValue(client, "fog_enableskybox", "1");
    }
    else // No fog
    {
        Kirin_SetCvarPresetValue(client, "fog_override", "1");
        Kirin_SetCvarPresetValue(client, "fog_enable", "0");
        Kirin_SetCvarPresetValue(client, "fog_start", "-1");
        Kirin_SetCvarPresetValue(client, "fog_end", "-1");
        Kirin_SetCvarPresetValue(client, "fog_startskybox", "-1");
        Kirin_SetCvarPresetValue(client, "fog_endskybox", "-1");
        Kirin_SetCvarPresetValue(client, "fog_enableskybox", "0");
    }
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

public int Handler_EventFogPresets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int preset = StringToInt(info);
        Kirin_ApplyFogPreset(client, preset);

        if (preset == 0) CPrintToChat(client, "{olive}[Kirin]{default} Fog preset -> {lightgreen}Default");
        else if (preset == 1) CPrintToChat(client, "{olive}[Kirin]{default} Fog preset -> {lightgreen}More Fog");
        else CPrintToChat(client, "{olive}[Kirin]{default} Fog preset -> {lightgreen}No Fog");

        Menu_EventFogPresets(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_EventSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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
    Menu menu = new Menu(Handler_SafezoneMain);
    char preset[48], core[48], title[192];
    SafezoneGetPresetName(g_iSafezonePreset, preset, sizeof(preset));
    SafezoneGetCoreModeName(g_iSafezoneMode, core, sizeof(core));
    Format(
        title,
        sizeof(title),
        "== Safezone 2.0 ==\n%s | %s | Core: %s | %.0f/%.0f",
        g_bSafeZoneActive ? "ACTIVE" : "INACTIVE",
        preset,
        core,
        g_fSafezoneIntegrity,
        g_fSafezoneIntegrityMax
    );
    menu.SetTitle(title);

    menu.AddItem("create", g_bSafeZoneActive ? "Move Safezone Here" : "Create Safezone Here");
    menu.AddItem("presets", "Special Safezone Modes");
    menu.AddItem("core", "Core Effect v1.0");

    menu.AddItem("marks_random", "Saved Marks / Auto / Random [BUILT-IN]");
    menu.AddItem("offensive", "Offensive Effects");
    menu.AddItem("defensive", "Defensive Effects");
    menu.AddItem("support", "Survivor Support");
    menu.AddItem("behavior", "Special Behaviors");
    menu.AddItem("filters", "Target Filters");
    menu.AddItem("geometry", "Radius / Height / Duration");
    menu.AddItem("integrity", "Integrity / Auto Regen");
    menu.AddItem("presentation", "Visual / Sound / Chat");
    menu.AddItem("builder", "Custom Safezone Builder");
    menu.AddItem("status", "Status / Warp");
    menu.AddItem("clear_inf", "Clear Infected Inside", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("heal_inside", "Heal Survivors Inside", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("revive_inside", "Revive Survivors Inside", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("remove", "Remove Safezone", g_bSafeZoneActive ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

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
        else if (StrEqual(info, "marks_random"))
        {
            ShowMainMenu(client);
        }
        else if (StrEqual(info, "offensive")) Menu_SafezoneOffensive(client);
        else if (StrEqual(info, "defensive")) Menu_SafezoneDefensive(client);
        else if (StrEqual(info, "support")) Menu_SafezoneSupport(client);
        else if (StrEqual(info, "behavior")) Menu_SafezoneBehavior(client);
        else if (StrEqual(info, "filters")) Menu_SafezoneFilters(client);
        else if (StrEqual(info, "geometry")) Menu_SafezoneGeometry(client);
        else if (StrEqual(info, "integrity")) Menu_SafezoneIntegrity(client);
        else if (StrEqual(info, "presentation")) Menu_SafezonePresentation(client);
        else if (StrEqual(info, "builder")) Menu_SafezoneBuilder(client);
        else if (StrEqual(info, "status")) Menu_SafezoneStatusWarp(client);
        else if (StrEqual(info, "clear_inf")) { ClearInfectedInsideSafezone(client); SafezoneMenu(client); }
        else if (StrEqual(info, "heal_inside")) { HealSurvivorsInsideSafezone(client); SafezoneMenu(client); }
        else if (StrEqual(info, "revive_inside")) { ReviveSurvivorsInsideSafezone(client); SafezoneMenu(client); }
        else if (StrEqual(info, "remove")) { RemoveSafezone(client); SafezoneMenu(client); }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Command_SPMMain(client, 0);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_SafezonePresets(int client)
{
    Menu menu = new Menu(Handler_SafezonePresets);
    char info[8], name[64], label[96];
    menu.SetTitle("== Special Safezone Modes ==\nON resumes the last preset and position");

    if (g_iSafezonePreset > 0)
        SafezoneAddToggleItem(menu, "toggle", "Special Safezone Power", g_bSafeZoneActive);
    else
        menu.AddItem("toggle", "[OFF] Power (Select a mode first)", ITEMDRAW_DISABLED);

    menu.AddItem(
        "controls",
        "Selected Preset Controls",
        g_iSafezonePreset >= 7 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    );

    for (int preset = 1; preset <= SAFEZONE_SPECIAL_MAX_PRESET; preset++)
    {
        IntToString(preset, info, sizeof(info));
        SafezoneGetPresetName(preset, name, sizeof(name));
        Format(label, sizeof(label), "%s%d. %s", g_iSafezonePreset == preset ? "[X] " : "", preset, name);
        menu.AddItem(info, label);
    }
    menu.AddItem("custom", "Custom Safezone Builder");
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
        if (StrEqual(info, "toggle"))
        {
            SafezoneToggleSpecialPreset(client);
            Menu_SafezonePresets(client);
        }
        else if (StrEqual(info, "controls"))
            Menu_SafezonePresetControls(client);
        else if (StrEqual(info, "custom"))
            Menu_SafezoneBuilder(client);
        else
        {
            SafezoneApplyPreset(client, StringToInt(info));
            Menu_SafezonePresets(client);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
    else if (action == MenuAction_End) delete menu;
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_SafezonePresets(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_SafezoneMode(int client)
{
    Menu menu = new Menu(Handler_SafezoneMode);
    menu.SetTitle("== Core Effect v1.0 ==\nSatu core aktif pada satu masa");
    char info[8], label[72], name[48];
    for (int mode = 0; mode <= SAFEZONE_CORE_MAX_MODE; mode++)
    {
        if (!SafezoneCoreModeValid(mode))
            continue;
        IntToString(mode, info, sizeof(info));
        SafezoneGetCoreModeName(mode, name, sizeof(name));
        // Keep the C identifier visible. The normal numbered Mark/Random pack
        // is a separate selection group and must not be confused with these
        // Core Effect IDs.
        Format(label, sizeof(label), "%s%s", g_iSafezoneMode == mode ? "[X] " : "", name);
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
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int mode = StringToInt(info);
        if (!SafezoneCoreModeValid(mode))
        {
            CPrintToChat(client, "{green}[SafeZone]{default} Core ID tidak sah; pilihan tidak diubah.");
            Menu_SafezoneMode(client);
            return 0;
        }

        SafezoneResetCoreRuntime();
        g_iSafezoneMode = mode;
        if (g_iSafezoneMode == 33 && IsPlayerAlive(client))
        {
            float angles[3];
            GetClientEyeAngles(client, angles);
            g_fSafezoneCoreWindYaw = angles[1];
        }
        if (g_iSafezoneMode == 3)
            g_iSafezoneExtraEffects &= ~SZFX_REVERSE;
        SafezoneMarkCustom();
        Menu_SafezoneMode(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
    else if (action == MenuAction_End) delete menu;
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SafezoneGeometry(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SafezoneGeometry(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SafezoneGeometry(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_SafezonePresentation(int client)
{
    Menu menu = new Menu(Handler_SafezonePresentation);
    char visual[64];
    if (g_iSafezoneVisualStyle == 0) strcopy(visual, sizeof(visual), "Visual: OFF");
    else if (g_iSafezoneVisualStyle == 1) strcopy(visual, sizeof(visual), "Visual: Ring");
    else if (g_iSafezoneVisualStyle == 2) strcopy(visual, sizeof(visual), "Visual: Dome");
    else strcopy(visual, sizeof(visual), "Visual: Pulse");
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
        if (StrEqual(info, "visual")) g_iSafezoneVisualStyle = (g_iSafezoneVisualStyle + 1) % 4;
        else if (StrEqual(info, "sound")) g_bSafezoneSound = !g_bSafezoneSound;
        else if (StrEqual(info, "chat")) g_bSafezoneChat = !g_bSafezoneChat;
        SafezoneMarkCustom();
        Menu_SafezonePresentation(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
    else if (action == MenuAction_End) delete menu;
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SafezonePresets(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) SafezoneMenu(client);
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
        else if (StrEqual(info, "mic_manager")) Menu_MicManager(client);
        else if (StrEqual(info, "gift_tree")) Menu_GiftTreeManager(client);
        else if (StrEqual(info, "airstrike")) Menu_AirstrikeManager(client);
        else if (StrEqual(info, "locker")) Menu_LockerManager(client);
        else if (StrEqual(info, "barrel")) Menu_BarrelManager(client);
        else if (StrEqual(info, "storm"))
        {
            if (KirinWeather_IsLoaded())
                Menu_StormHub(client);
            else
            {
                CPrintToChat(client, "{olive}[Weather]{default} Weather Control addon/commands {red}MISSING{default}.");
                Menu_WorldEvents(client);
            }
        }
        else if (StrEqual(info, "anomaly")) Menu_AnomalyControl(client);
        else if (StrEqual(info, "strongman")) Menu_StrongmanManager(client);
        else if (StrEqual(info, "mustachio")) Menu_MustachioManager(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
        Menu_BotTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
        Menu_BotTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
        Menu_BotTargetSelection(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
            Menu_BotsKirinCommands(client);
        }
        else
        {
            KirinL4B2_StartCommand(client, info);
        }
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
        
        Menu_BotsManager(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_BotsManager(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_BotsManager(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_BotsManager(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_BotsManager(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_Guns(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_GrenadeHub(client);
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_Anomaly(Menu menu, MenuAction action, int client, int item) {
    if (action == MenuAction_Select) {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        
        // Hantar ke chat
        FakeClientCommand(client, "say %s", info);
        
        // Refresh menu
        Menu_AnomalyControl(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
        Menu_WorldEvents(client); // Balik ke menu utama
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}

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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_Spawn(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_MutantHub(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) {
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
// No flashlight CVars are changed here; this menu only executes the plugin's
// own sm_light / sm_lightbow / sm_lightclient commands.
// -----------------------------------------------------------------------------
void Menu_FlashlightSettings(int client)
{
    Menu menu = new Menu(Handler_FlashlightSettings);
    menu.SetTitle("== Flashlight ==");

    bool lightReady = KirinExternal_CommandReady("sm_light");
    bool bowReady = KirinExternal_CommandReady("sm_lightbow");
    bool clientReady = KirinExternal_CommandReady("sm_lightclient");
    bool canTarget = clientReady && CheckCommandAccess(client, "sm_lightclient", ADMFLAG_ROOT, true);

    char botsOnlyLabel[64];
    Format(
        botsOnlyLabel,
        sizeof(botsOnlyLabel),
        "Bots Only: [%s]",
        g_bKirinFlashlightBotsOnly ? "ON" : "OFF"
    );

    menu.AddItem("toggle", "My Flashlight: Toggle", lightReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("bots_only", botsOnlyLabel, canTarget ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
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
            if (!KirinExternal_CommandReady("sm_lightclient") ||
                !CheckCommandAccess(client, "sm_lightclient", ADMFLAG_ROOT, true))
            {
                CPrintToChat(client, "{olive}[SPM]{default} Bot Flashlight: {red}sm_lightclient tidak tersedia / tiada akses.");
                Menu_FlashlightSettings(client);
                return 0;
            }

            // Manual master switch for Survivor bots only. OFF stays OFF until
            // the admin presses this same button again; ON explicitly restores
            // bot flashlights. Spawn/team sync only preserves this chosen state.
            g_bKirinFlashlightBotsOnly = !g_bKirinFlashlightBotsOnly;
            g_iKirinFlashlightControllerUserId = GetClientUserId(client);
            int changed = KirinFlashlight_ApplyBotsOnly(client, g_bKirinFlashlightBotsOnly);

            // Silvers Flashlight 2.23+ creates/restores the light about 1 second
            // after spawn. Re-assert the selected Bots Only state after that
            // delayed creation window so OFF cannot be overwritten back to ON.
            CreateTimer(1.35, Timer_KirinFlashlightBotStateSync, 0, TIMER_FLAG_NO_MAPCHANGE);

            CPrintToChat(
                client,
                "{olive}[SPM]{default} Bot Flashlight: %s {default}(%d survivor bot)",
                g_bKirinFlashlightBotsOnly ? "{lightgreen}ON" : "{red}OFF",
                changed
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

// Find a real in-game admin that can execute Silvers' sm_lightclient.
// Prefer the admin who last changed Bots Only so delayed spawn/bot-replace sync
// behaves exactly like the working manual menu command path.
int KirinFlashlight_FindController()
{
    int client = GetClientOfUserId(g_iKirinFlashlightControllerUserId);
    if (client > 0 && client <= MaxClients && IsClientInGame(client) && !IsFakeClient(client) &&
        CheckCommandAccess(client, "sm_lightclient", ADMFLAG_ROOT, true))
    {
        return client;
    }

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i))
            continue;

        if (!CheckCommandAccess(i, "sm_lightclient", ADMFLAG_ROOT, true))
            continue;

        g_iKirinFlashlightControllerUserId = GetClientUserId(i);
        return i;
    }

    return 0;
}

// Apply an explicit state to every alive Survivor bot (L4D1 + L4D2 models).
// IMPORTANT: use FakeClientCommand from a valid admin client. The previous 0.3
// regression changed this to ServerCommand, which can leave sm_lightclient
// doing nothing on setups where the plugin expects a client/admin command context.
// "white" is used for ON so we never depend on toggle state.
int KirinFlashlight_ApplyBotsOnly(int client, bool enable)
{
    if (!KirinExternal_CommandReady("sm_lightclient"))
        return 0;

    if (client <= 0 || client > MaxClients || !IsClientInGame(client) || IsFakeClient(client) ||
        !CheckCommandAccess(client, "sm_lightclient", ADMFLAG_ROOT, true))
    {
        return 0;
    }

    int changed = 0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || !IsFakeClient(i) || GetClientTeam(i) != 2 || !IsPlayerAlive(i))
            continue;

        int userid = GetClientUserId(i);
        if (userid <= 0)
            continue;

        if (enable)
            FakeClientCommand(client, "sm_lightclient #%d white", userid);
        else
            FakeClientCommand(client, "sm_lightclient #%d off", userid);

        changed++;
    }

    return changed;
}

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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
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
            g_bShowRadar[client] = !g_bShowRadar[client];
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
            g_bShowStats[client] = !g_bShowStats[client];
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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

        if (StrEqual(info, "cj_spawn"))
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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

    menu.AddItem("class_rifle", "Rifle Class >");
    menu.AddItem("class_marksman", "Marksman Class >");
    menu.AddItem("class_shotgun", "Shotgun Class >");
    menu.AddItem("class_special", "Special Class >");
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_MovementSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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

public int Handler_NoclipSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "toggle"))
        {
            SetEntityMoveType(client, (GetEntityMoveType(client) == MOVETYPE_NOCLIP) ? MOVETYPE_WALK : MOVETYPE_NOCLIP);
            Menu_NoclipSettings(client);
        }
        else if (StrEqual(info, "speed"))
            Menu_NoclipSpeed(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_NoclipSettings(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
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

public int Handler_WallPhase(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "phase"))
            Movement_TryWallPhase(client);
        else
            g_fWallPhaseDistance[client] = StringToFloat(info);
        Menu_WallPhase(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
    {
        Menu_MapControl(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_MapControl(client);
    else if (action == MenuAction_End)
        delete menu;

    return 0;
}


// -----------------------------------------------------------------------------
// 14. PRESET BUILDER
// -----------------------------------------------------------------------------
