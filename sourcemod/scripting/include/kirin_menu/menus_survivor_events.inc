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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
        Menu_WarpSettings(client);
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) {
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

    // SEMENTARA DIMATIKAN: Super Shove menu item
    //     menu.AddItem(
    //         "supershove",
    //         "Super Shove",
    //         SuperShoveIntegration_IsLoaded() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    //     );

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
    // SEMENTARA DIMATIKAN: Super Shove handler
    //         else if (StrEqual(info, "supershove"))
    //         {
    //             if (SuperShoveIntegration_IsLoaded())
    //                 Menu_SuperShoveIntegration(client);
    //             else
    //             {
    //                 SuperShoveIntegration_PrintStatus(client);
    //                 Menu_SurvivorPowers(client);
    //             }
    //         }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    // SEMENTARA DIMATIKAN: Undead Survivors menu item
    //     menu.AddItem(
    //         "undeadsurvivors",
    //         "Undead Survivors",
    //         UndeadSurvivorsIntegration_IsLoaded() ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED
    //     );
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
    // SEMENTARA DIMATIKAN: Undead Survivors handler
    //         else if (StrEqual(info, "undeadsurvivors"))
    //         {
    //             if (UndeadSurvivorsIntegration_IsLoaded())
    //                 Menu_UndeadSurvivorsIntegration(client);
    //             else
    //             {
    //                 UndeadSurvivorsIntegration_PrintStatus(client);
    //                 Menu_SurvivorSupport(client);
    //             }
    //         }
        else if (StrEqual(info, "cfmenu"))
        {
            Menu_CFSettings(client);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
// EVENT SETTINGS -> GASCAN FIRE
// ============================================================================

void GascanFire_GetPreset(
    int preset,
    char[] name,
    int nameLen,
    int color[4],
    float &damage,
    float &radius,
    float &height,
    float &duration
)
{
    color[3] = 255;

    switch (preset)
    {
        case 0:
        {
            strcopy(name, nameLen, "Orange - Gascan");
            color[0] = 255; color[1] = 110; color[2] = 20;
            damage = 5.0; radius = 150.0; height = 100.0; duration = 15.0;
        }
        case 1:
        {
            strcopy(name, nameLen, "Red - Inferno");
            color[0] = 255; color[1] = 35; color[2] = 25;
            damage = 8.0; radius = 170.0; height = 120.0; duration = 14.0;
        }
        case 2:
        {
            strcopy(name, nameLen, "Blue - Frostfire");
            color[0] = 70; color[1] = 135; color[2] = 255;
            damage = 4.0; radius = 160.0; height = 110.0; duration = 18.0;
        }
        case 3:
        {
            strcopy(name, nameLen, "Green - Toxic Flame");
            color[0] = 45; color[1] = 255; color[2] = 80;
            damage = 4.0; radius = 180.0; height = 120.0; duration = 20.0;
        }
        case 4:
        {
            strcopy(name, nameLen, "Purple - Void Fire");
            color[0] = 165; color[1] = 65; color[2] = 255;
            damage = 6.0; radius = 150.0; height = 150.0; duration = 16.0;
        }
        case 5:
        {
            strcopy(name, nameLen, "White - Holy Fire");
            color[0] = 245; color[1] = 245; color[2] = 255;
            damage = 5.0; radius = 190.0; height = 140.0; duration = 12.0;
        }
        case 6:
        {
            strcopy(name, nameLen, "Black - Abyss Fire");
            color[0] = 45; color[1] = 35; color[2] = 60;
            damage = 7.0; radius = 135.0; height = 160.0; duration = 18.0;
        }
        case 7:
        {
            strcopy(name, nameLen, "Yellow - Shock Fire");
            color[0] = 255; color[1] = 225; color[2] = 35;
            damage = 5.0; radius = 165.0; height = 120.0; duration = 15.0;
        }
        case 8:
        {
            strcopy(name, nameLen, "Cyan - Plasma Fire");
            color[0] = 40; color[1] = 245; color[2] = 255;
            damage = 6.0; radius = 200.0; height = 130.0; duration = 10.0;
        }
        case 9:
        {
            strcopy(name, nameLen, "Pink - Chaos Fire");
            color[0] = 255; color[1] = 65; color[2] = 185;
            damage = 6.0; radius = 170.0; height = 130.0; duration = 17.0;
        }
        case 10:
        {
            strcopy(name, nameLen, "Lime - Acid Fire");
            color[0] = 155; color[1] = 255; color[2] = 35;
            damage = 4.0; radius = 155.0; height = 100.0; duration = 22.0;
        }
        case 11:
        {
            strcopy(name, nameLen, "Gold - Solar Fire");
            color[0] = 255; color[1] = 185; color[2] = 25;
            damage = 9.0; radius = 120.0; height = 180.0; duration = 10.0;
        }
        case 12:
        {
            strcopy(name, nameLen, "Silver - Storm Fire");
            color[0] = 190; color[1] = 215; color[2] = 235;
            damage = 5.0; radius = 185.0; height = 170.0; duration = 13.0;
        }
        case 13:
        {
            strcopy(name, nameLen, "Crimson - Blood Fire");
            color[0] = 185; color[1] = 15; color[2] = 45;
            damage = 6.0; radius = 145.0; height = 120.0; duration = 20.0;
        }
        default:
        {
            strcopy(name, nameLen, "Rainbow - Prismatic Fire");
            color[0] = 255; color[1] = 90; color[2] = 255;
            damage = 5.0; radius = 210.0; height = 150.0; duration = 18.0;
        }
    }
}

void GascanFire_ApplyPresetDefaults(int preset)
{
    char name[48];
    int color[4];
    float damage, radius, height, duration;
    GascanFire_GetPreset(preset, name, sizeof(name), color, damage, radius, height, duration);

    g_iGasFirePreset = preset;
    g_fGasFireDamage = damage;
    g_fGasFireRadius = radius;
    g_fGasFireHeight = height;
    g_fGasFireDuration = duration;
}

void GascanFire_GetTargetName(int mode, char[] output, int maxlen)
{
    if (mode == KIRIN_GAS_FIRE_TARGET_TEAM2)
        strcopy(output, maxlen, "Team 2");
    else if (mode == KIRIN_GAS_FIRE_TARGET_TEAM3)
        strcopy(output, maxlen, "Team 3");
    else
        strcopy(output, maxlen, "Both");
}

void GascanFire_ResetRuntime(bool killVisuals)
{
    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (killVisuals && g_bGasFireActive[slot])
        {
            for (int v = 0; v < KIRIN_GAS_FIRE_VISUALS; v++)
            {
                int entity = EntRefToEntIndex(g_iGasFireVisualRef[slot][v]);
                if (entity > MaxClients && IsValidEntity(entity))
                    AcceptEntityInput(entity, "Kill");
            }
        }

        g_bGasFireActive[slot] = false;
        g_fGasFireSlotExpireAt[slot] = 0.0;
        g_fGasFireNextDamage[slot] = 0.0;
        g_fGasFireNextVisual[slot] = 0.0;
        g_fGasFireNextSpecial[slot] = 0.0;

        for (int v = 0; v < KIRIN_GAS_FIRE_VISUALS; v++)
            g_iGasFireVisualRef[slot][v] = INVALID_ENT_REFERENCE;

        for (int client = 1; client <= MaxClients; client++)
            g_fGasFireExposure[slot][client] = 0.0;
    }

    for (int client = 1; client <= MaxClients; client++)
        g_iGasFireLastSlot[client] = -1;

    GascanFire_StopRuntime();
}

void GascanFire_RemoveSlot(int slot)
{
    if (slot < 0 || slot >= KIRIN_GAS_FIRE_MAX_ACTIVE || !g_bGasFireActive[slot])
        return;

    for (int v = 0; v < KIRIN_GAS_FIRE_VISUALS; v++)
    {
        int entity = EntRefToEntIndex(g_iGasFireVisualRef[slot][v]);
        if (entity > MaxClients && IsValidEntity(entity))
            AcceptEntityInput(entity, "Kill");
        g_iGasFireVisualRef[slot][v] = INVALID_ENT_REFERENCE;
    }

    g_bGasFireActive[slot] = false;
    for (int client = 1; client <= MaxClients; client++)
    {
        g_fGasFireExposure[slot][client] = 0.0;
        if (g_iGasFireLastSlot[client] == slot)
            g_iGasFireLastSlot[client] = -1;
    }
}

int GascanFire_FindSlot()
{
    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (!g_bGasFireActive[slot])
            return slot;
    }

    int oldest = 0;
    for (int slot = 1; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (g_fGasFireSlotCreatedAt[slot] < g_fGasFireSlotCreatedAt[oldest])
            oldest = slot;
    }

    GascanFire_RemoveSlot(oldest);
    return oldest;
}

void GascanFire_GetPrismaticColor(int phase, int color[4])
{
    color[3] = 255;
    switch (phase % 6)
    {
        case 0: { color[0] = 255; color[1] = 50;  color[2] = 50;  }
        case 1: { color[0] = 255; color[1] = 220; color[2] = 45;  }
        case 2: { color[0] = 55;  color[1] = 255; color[2] = 80;  }
        case 3: { color[0] = 45;  color[1] = 210; color[2] = 255; }
        case 4: { color[0] = 80;  color[1] = 90;  color[2] = 255; }
        default:{ color[0] = 220; color[1] = 70;  color[2] = 255; }
    }
}

void GascanFire_GetSlotColor(int slot, int color[4])
{
    if (g_iGasFireSlotPreset[slot] == 14)
    {
        int phase = RoundToFloor((GetGameTime() - g_fGasFireSlotCreatedAt[slot]) / 2.0);
        GascanFire_GetPrismaticColor(phase, color);
        return;
    }

    char name[48];
    float damage, radius, height, duration;
    GascanFire_GetPreset(g_iGasFireSlotPreset[slot], name, sizeof(name), color, damage, radius, height, duration);
}

int GascanFire_CreateEnvFire(const float position[3], float height, const int color[4])
{
    int entity = CreateEntityByName("env_fire");
    if (entity == -1)
        return INVALID_ENT_REFERENCE;

    int fireSize = RoundToNearest(height * 0.55);
    if (fireSize < 48) fireSize = 48;
    if (fireSize > 220) fireSize = 220;

    char sizeText[16];
    IntToString(fireSize, sizeText, sizeof(sizeText));

    DispatchKeyValue(entity, "firesize", sizeText);
    DispatchKeyValue(entity, "fireattack", "4");
    DispatchKeyValue(entity, "firetype", "Natural");
    DispatchKeyValue(entity, "health", "9999");
    DispatchKeyValue(entity, "damagescale", "0.0");
    DispatchSpawn(entity);
    TeleportEntity(entity, position, NULL_VECTOR, NULL_VECTOR);
    SetEntityRenderColor(entity, color[0], color[1], color[2], 255);
    AcceptEntityInput(entity, "StartFire");

    return EntIndexToEntRef(entity);
}

int GascanFire_CreateLight(const float position[3], float radius, const int color[4])
{
    int entity = CreateEntityByName("light_dynamic");
    if (entity == -1)
        return INVALID_ENT_REFERENCE;

    char lightColor[48], distance[16];
    Format(lightColor, sizeof(lightColor), "%d %d %d 255", color[0], color[1], color[2]);
    IntToString(RoundToNearest(radius * 1.35), distance, sizeof(distance));

    DispatchKeyValue(entity, "_light", lightColor);
    DispatchKeyValue(entity, "brightness", "2");
    DispatchKeyValue(entity, "distance", distance);
    DispatchKeyValue(entity, "style", "0");
    DispatchSpawn(entity);
    TeleportEntity(entity, position, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(entity, "TurnOn");

    return EntIndexToEntRef(entity);
}

void GascanFire_CreateVisuals(int slot)
{
    int color[4];
    GascanFire_GetSlotColor(slot, color);

    float position[3];
    position[2] = g_vGasFireCenter[slot][2] + 2.0;

    float spread = g_fGasFireSlotRadius[slot] * 0.55;
    if (spread > 220.0)
        spread = 220.0;

    for (int i = 0; i < 7; i++)
    {
        position[0] = g_vGasFireCenter[slot][0];
        position[1] = g_vGasFireCenter[slot][1];

        if (i > 0)
        {
            float angle = float((i - 1) * 60) * (PI / 180.0);
            position[0] += Cosine(angle) * spread;
            position[1] += Sine(angle) * spread;
        }

        g_iGasFireVisualRef[slot][i] = GascanFire_CreateEnvFire(position, g_fGasFireSlotHeight[slot], color);
    }

    float lightPos[3];
    lightPos[0] = g_vGasFireCenter[slot][0];
    lightPos[1] = g_vGasFireCenter[slot][1];
    lightPos[2] = g_vGasFireCenter[slot][2] + 36.0;
    g_iGasFireVisualRef[slot][7] = GascanFire_CreateLight(lightPos, g_fGasFireSlotRadius[slot], color);
}

void GascanFire_UpdateRenderColor(int slot, const int color[4])
{
    for (int i = 0; i < 7; i++)
    {
        int entity = EntRefToEntIndex(g_iGasFireVisualRef[slot][i]);
        if (entity > MaxClients && IsValidEntity(entity))
            SetEntityRenderColor(entity, color[0], color[1], color[2], 255);
    }
}

void GascanFire_SendRing(int slot)
{
    if (g_iBeamSprite <= 0)
        return;

    int color[4];
    GascanFire_GetSlotColor(slot, color);
    GascanFire_UpdateRenderColor(slot, color);

    float center[3];
    center[0] = g_vGasFireCenter[slot][0];
    center[1] = g_vGasFireCenter[slot][1];
    center[2] = g_vGasFireCenter[slot][2] + 4.0;

    float radius = g_fGasFireSlotRadius[slot];
    float startRadius = radius - 2.0;
    if (startRadius < 1.0)
        startRadius = 1.0;

    TE_SetupBeamRingPoint(center, startRadius, radius, g_iBeamSprite, 0, 0, 0, 1.05, 3.0, 0.0, color, 0, 0);
    TE_SendToAll();
}

bool GascanFire_ClientMatchesTarget(int client, int mode)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return false;

    int team = GetClientTeam(client);

    // Team 3 ghost mode is not physically spawned yet; never burn ghosts.
    if (team == 3 && HasEntProp(client, Prop_Send, "m_isGhost") && GetEntProp(client, Prop_Send, "m_isGhost") != 0)
        return false;

    if (mode == KIRIN_GAS_FIRE_TARGET_TEAM2)
        return team == 2;
    if (mode == KIRIN_GAS_FIRE_TARGET_TEAM3)
        return team == 3;
    return team == 2 || team == 3;
}

bool GascanFire_ClientInside(int slot, int client, float &horizontalDistance)
{
    float position[3];
    GetClientAbsOrigin(client, position);

    if (FloatAbs(position[2] - g_vGasFireCenter[slot][2]) > g_fGasFireSlotHeight[slot])
        return false;

    float x = position[0] - g_vGasFireCenter[slot][0];
    float y = position[1] - g_vGasFireCenter[slot][1];
    horizontalDistance = SquareRoot((x * x) + (y * y));
    return horizontalDistance <= g_fGasFireSlotRadius[slot];
}

void GascanFire_AddVelocity(int client, int slot, float power, float lift, bool inward)
{
    float position[3], direction[3], velocity[3];
    GetClientAbsOrigin(client, position);

    if (inward)
    {
        direction[0] = g_vGasFireCenter[slot][0] - position[0];
        direction[1] = g_vGasFireCenter[slot][1] - position[1];
    }
    else
    {
        direction[0] = position[0] - g_vGasFireCenter[slot][0];
        direction[1] = position[1] - g_vGasFireCenter[slot][1];
    }
    direction[2] = 0.0;

    if (GetVectorLength(direction) < 1.0)
    {
        direction[0] = 1.0;
        direction[1] = 0.0;
    }
    NormalizeVector(direction, direction);
    ScaleVector(direction, power);

    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
    velocity[0] += direction[0];
    velocity[1] += direction[1];
    velocity[2] += lift;
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
}

void GascanFire_DampenVelocity(int client, float scale)
{
    float velocity[3];
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", velocity);
    velocity[0] *= scale;
    velocity[1] *= scale;
    TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
}

void GascanFire_ProcessDamageTick(int slot, float now)
{
    int preset = g_iGasFireSlotPreset[slot];
    bool specialPulse = now >= g_fGasFireNextSpecial[slot];

    for (int client = 1; client <= MaxClients; client++)
    {
        if (!GascanFire_ClientMatchesTarget(client, g_iGasFireSlotTargetMode[slot]))
        {
            g_fGasFireExposure[slot][client] = 0.0;
            continue;
        }

        float distance;
        if (!GascanFire_ClientInside(slot, client, distance))
        {
            g_fGasFireExposure[slot][client] = 0.0;
            continue;
        }

        float damage = g_fGasFireSlotDamage[slot];
        int damageType = DMG_BURN;

        if (preset == 1 && distance <= g_fGasFireSlotRadius[slot] * 0.45)
            damage *= 1.5;
        else if (preset == 3 || preset == 10)
            damageType = DMG_ACID;
        else if (preset == 7)
            damageType = DMG_SHOCK;
        else if (preset == 8)
            damageType = DMG_ENERGYBEAM;
        else if (preset == 9)
            damage = GetRandomFloat(3.0, 9.0);
        else if (preset == 11 && distance <= g_fGasFireSlotRadius[slot] * 0.50)
            damage += 2.0;
        else if (preset == 13)
        {
            g_fGasFireExposure[slot][client] += 1.0;
            float bonus = g_fGasFireExposure[slot][client] * 0.75;
            if (bonus > 6.0) bonus = 6.0;
            damage += bonus;
        }

        SDKHooks_TakeDamage(client, 0, 0, damage, damageType);

        switch (preset)
        {
            case 2: GascanFire_DampenVelocity(client, 0.65);
            case 4: GascanFire_AddVelocity(client, slot, 120.0, 20.0, true);
            case 5: GascanFire_AddVelocity(client, slot, 150.0, 55.0, false);
            case 6: GascanFire_DampenVelocity(client, 0.82);
            case 7:
            {
                if (specialPulse)
                    L4D_StaggerPlayer(client, 0, g_vGasFireCenter[slot]);
            }
            case 9:
            {
                if (specialPulse)
                    GascanFire_AddVelocity(client, slot, 110.0, 30.0, GetRandomInt(0, 1) == 1);
            }
            case 12:
            {
                if (specialPulse)
                    GascanFire_AddVelocity(client, slot, 135.0, 90.0, false);
            }
            case 14:
            {
                if (specialPulse)
                {
                    int phase = RoundToFloor((now - g_fGasFireSlotCreatedAt[slot]) / 2.0) % 4;
                    if (phase == 0)
                        GascanFire_DampenVelocity(client, 0.70);
                    else if (phase == 1)
                        GascanFire_AddVelocity(client, slot, 110.0, 25.0, true);
                    else if (phase == 2)
                        GascanFire_AddVelocity(client, slot, 130.0, 60.0, false);
                    else
                        L4D_StaggerPlayer(client, 0, g_vGasFireCenter[slot]);
                }
            }
        }
    }

    if (specialPulse)
    {
        float interval = 3.0;
        if (preset == 9 || preset == 12 || preset == 14)
            interval = 2.0;
        g_fGasFireNextSpecial[slot] = now + interval;
    }
}

bool GascanFire_HasActiveRuntime()
{
    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (g_bGasFireActive[slot])
            return true;
    }
    return false;
}

void GascanFire_EnsureRuntime()
{
    if (g_hGascanFireRuntimeTimer == null)
        g_hGascanFireRuntimeTimer = CreateTimer(0.25, Timer_GascanFireTick, 0, TIMER_REPEAT);
}

void GascanFire_StopRuntime()
{
    if (g_hGascanFireRuntimeTimer != null)
    {
        delete g_hGascanFireRuntimeTimer;
        g_hGascanFireRuntimeTimer = null;
    }
}

public Action Timer_GascanFireTick(Handle timer)
{
    if (!GascanFire_HasActiveRuntime())
    {
        g_hGascanFireRuntimeTimer = null;
        return Plugin_Stop;
    }
    float now = GetGameTime();

    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (!g_bGasFireActive[slot])
            continue;

        if (g_fGasFireSlotExpireAt[slot] > 0.0 && now >= g_fGasFireSlotExpireAt[slot])
        {
            GascanFire_RemoveSlot(slot);
            continue;
        }

        if (now >= g_fGasFireNextVisual[slot])
        {
            GascanFire_SendRing(slot);
            g_fGasFireNextVisual[slot] = now + 1.0;
        }

        if (now >= g_fGasFireNextDamage[slot])
        {
            GascanFire_ProcessDamageTick(slot, now);
            g_fGasFireNextDamage[slot] = now + 1.0;
        }
    }

    if (!GascanFire_HasActiveRuntime())
    {
        g_hGascanFireRuntimeTimer = null;
        return Plugin_Stop;
    }
    return Plugin_Continue;
}

int GascanFire_SpawnAt(int client, const float position[3])
{
    int slot = GascanFire_FindSlot();
    float now = GetGameTime();

    g_bGasFireActive[slot] = true;
    g_vGasFireCenter[slot][0] = position[0];
    g_vGasFireCenter[slot][1] = position[1];
    g_vGasFireCenter[slot][2] = position[2];
    g_fGasFireSlotRadius[slot] = g_fGasFireRadius;
    g_fGasFireSlotHeight[slot] = g_fGasFireHeight;
    g_fGasFireSlotDamage[slot] = g_fGasFireDamage;
    g_fGasFireSlotCreatedAt[slot] = now;
    g_fGasFireSlotExpireAt[slot] = g_fGasFireDuration > 0.0 ? now + g_fGasFireDuration : 0.0;
    g_fGasFireNextDamage[slot] = now;
    g_fGasFireNextVisual[slot] = now;
    g_fGasFireNextSpecial[slot] = now;
    g_iGasFireSlotPreset[slot] = g_iGasFirePreset;
    g_iGasFireSlotTargetMode[slot] = g_iGasFireTargetMode;
    GascanFire_EnsureRuntime();

    for (int target = 1; target <= MaxClients; target++)
        g_fGasFireExposure[slot][target] = 0.0;

    GascanFire_CreateVisuals(slot);
    GascanFire_SendRing(slot);

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        g_iGasFireLastSlot[client] = slot;

    return slot;
}

void GascanFire_SpawnAtAim(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    float position[3];
    GetCollisionPoint(client, position);
    position[2] += 2.0;
    GascanFire_SpawnAt(client, position);
}

void GascanFire_SetCoordinate(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    GetCollisionPoint(client, g_vGasFireSavedPos);
    g_vGasFireSavedPos[2] += 2.0;
    g_bGasFireHasSavedPos = true;
    EventEffectsData_SaveGascan();

    CPrintToChat(
        client,
        "{olive}[Gascan Fire]{default} Coordinate: {lightgreen}%.1f %.1f %.1f{default}.",
        g_vGasFireSavedPos[0], g_vGasFireSavedPos[1], g_vGasFireSavedPos[2]
    );

    if (g_bGasFireAutoSpawnOnSet)
    {
        GascanFire_SpawnAt(client, g_vGasFireSavedPos);
        CPrintToChat(client, "{olive}[Gascan Fire]{default} Auto Spawn: {lightgreen}ON{default} - fire terus dibuat pada coordinate baru.");
    }
}

void GascanFire_RemoveLast(int client)
{
    int slot = (client >= 1 && client <= MaxClients) ? g_iGasFireLastSlot[client] : -1;
    if (slot < 0 || slot >= KIRIN_GAS_FIRE_MAX_ACTIVE || !g_bGasFireActive[slot])
    {
        if (client >= 1 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{olive}[Gascan Fire]{default} Tiada last fire aktif.");
        return;
    }

    GascanFire_RemoveSlot(slot);
    g_iGasFireLastSlot[client] = -1;
}

void GascanFire_RemoveAll(int client)
{
    int count = 0;
    for (int slot = 0; slot < KIRIN_GAS_FIRE_MAX_ACTIVE; slot++)
    {
        if (g_bGasFireActive[slot])
        {
            GascanFire_RemoveSlot(slot);
            count++;
        }
    }

    for (int i = 1; i <= MaxClients; i++)
        g_iGasFireLastSlot[i] = -1;

    if (!GascanFire_HasActiveRuntime())
        GascanFire_StopRuntime();

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        CPrintToChat(client, "{olive}[Gascan Fire]{default} Removed: {lightgreen}%d{default} fire.", count);
}

void GascanFire_ShowInfo(int client)
{
    char preset[48], target[24], durationText[24];
    int color[4];
    float defaultDamage, defaultRadius, defaultHeight, defaultDuration;
    GascanFire_GetPreset(g_iGasFirePreset, preset, sizeof(preset), color, defaultDamage, defaultRadius, defaultHeight, defaultDuration);
    GascanFire_GetTargetName(g_iGasFireTargetMode, target, sizeof(target));

    if (g_fGasFireDuration <= 0.0)
        strcopy(durationText, sizeof(durationText), "Unlimited");
    else
        Format(durationText, sizeof(durationText), "%.0fs", g_fGasFireDuration);

    CPrintToChat(client, "{olive}[Gascan Fire]{default} %s | Target: {lightgreen}%s", preset, target);
    CPrintToChat(client, "{olive}[Gascan Fire]{default} Damage %.0f | Radius %.0f | Height %.0f | Duration %s", g_fGasFireDamage, g_fGasFireRadius, g_fGasFireHeight, durationText);
    CPrintToChat(client, "{olive}[Gascan Fire]{default} Auto Spawn on Set: %s", g_bGasFireAutoSpawnOnSet ? "{lightgreen}ON" : "{red}OFF");

    if (g_bGasFireHasSavedPos)
        CPrintToChat(client, "{olive}[Gascan Fire]{default} XYZ: {blue}%.1f %.1f %.1f", g_vGasFireSavedPos[0], g_vGasFireSavedPos[1], g_vGasFireSavedPos[2]);
    else
        CPrintToChat(client, "{olive}[Gascan Fire]{default} XYZ: {red}belum diset");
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

public int Handler_GascanFire(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "spawn_aim")) GascanFire_SpawnAtAim(client);
        else if (StrEqual(info, "set_coord")) GascanFire_SetCoordinate(client);
        else if (StrEqual(info, "spawn_saved") && g_bGasFireHasSavedPos) GascanFire_SpawnAt(client, g_vGasFireSavedPos);
        else if (StrEqual(info, "color")) { Menu_GascanFireColors(client); return 0; }
        else if (StrEqual(info, "geometry")) { Menu_GascanFireGeometry(client); return 0; }
        else if (StrEqual(info, "config")) { Menu_GascanFireConfig(client); return 0; }
        else if (StrEqual(info, "info")) GascanFire_ShowInfo(client);
        else if (StrEqual(info, "remove_last")) GascanFire_RemoveLast(client);
        else if (StrEqual(info, "remove_all")) GascanFire_RemoveAll(client);

        Menu_GascanFire(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_EventSettings(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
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

public int Handler_GascanFireColors(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        int preset = StringToInt(info);
        if (preset >= 0 && preset < 15)
        {
            GascanFire_ApplyPresetDefaults(preset);
            EventEffectsData_SaveGascan();
        }
        Menu_GascanFireColors(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_GascanFire(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GascanFireGeometry(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "radius")) Menu_GascanFireRadius(client);
        else if (StrEqual(info, "height")) Menu_GascanFireHeight(client);
        else if (StrEqual(info, "duration")) Menu_GascanFireDuration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_GascanFire(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GascanFireRadius(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fGasFireRadius = StringToFloat(info);
        EventEffectsData_SaveGascan();
        Menu_GascanFireRadius(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_GascanFireGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GascanFireHeight(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fGasFireHeight = StringToFloat(info);
        EventEffectsData_SaveGascan();
        Menu_GascanFireHeight(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_GascanFireGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GascanFireDuration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fGasFireDuration = StringToFloat(info);
        EventEffectsData_SaveGascan();
        Menu_GascanFireDuration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_GascanFireGeometry(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GascanFireConfig(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "target")) { Menu_GascanFireTargets(client); return 0; }
        else if (StrEqual(info, "autospawn")) g_bGasFireAutoSpawnOnSet = !g_bGasFireAutoSpawnOnSet;
        else if (StrEqual(info, "reset")) GascanFire_ApplyPresetDefaults(g_iGasFirePreset);
        else if (StrEqual(info, "clear_coord")) g_bGasFireHasSavedPos = false;
        EventEffectsData_SaveGascan();
        Menu_GascanFireConfig(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_GascanFire(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_GascanFireTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8]; menu.GetItem(item, info, sizeof(info));
        int mode = StringToInt(info);
        if (mode == 2 || mode == 3) g_iGasFireTargetMode = mode;
        else g_iGasFireTargetMode = KIRIN_GAS_FIRE_TARGET_BOTH;
        EventEffectsData_SaveGascan();
        Menu_GascanFireTargets(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_GascanFireConfig(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}


// ============================================================================
// SMOKER SMOKE EVENT - STOCK DEFAULT CLOUD
// ============================================================================
void SmokerSmoke_GetTargetName(int mode, char[] output, int maxlen)
{
    if (mode == KIRIN_SMOKE_TARGET_TEAM2)
        strcopy(output, maxlen, "Team 2");
    else if (mode == KIRIN_SMOKE_TARGET_TEAM3)
        strcopy(output, maxlen, "Team 3");
    else
        strcopy(output, maxlen, "Both");
}

void SmokerSmoke_ClearSlotState(int slot)
{
    if (slot < 0 || slot >= KIRIN_SMOKER_SMOKE_MAX_ACTIVE)
        return;

    g_bSmokerSmokeActive[slot] = false;
    g_iSmokerSmokeEntityRef[slot] = INVALID_ENT_REFERENCE;
    g_fSmokerSmokeCreatedAt[slot] = 0.0;
    g_fSmokerSmokeSlotExpireAt[slot] = 0.0;
    g_fSmokerSmokeNextDamage[slot] = 0.0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (g_iSmokerSmokeLastSlot[client] == slot)
            g_iSmokerSmokeLastSlot[client] = -1;
    }
}

void SmokerSmoke_ResetRuntime(bool killEntities)
{
    for (int slot = 0; slot < KIRIN_SMOKER_SMOKE_MAX_ACTIVE; slot++)
    {
        int entity = EntRefToEntIndex(g_iSmokerSmokeEntityRef[slot]);
        if (killEntities && entity > MaxClients && IsValidEntity(entity))
        {
            AcceptEntityInput(entity, "Stop");
            RemoveEntity(entity);
        }

        g_bSmokerSmokeActive[slot] = false;
        g_iSmokerSmokeEntityRef[slot] = INVALID_ENT_REFERENCE;
        g_fSmokerSmokeCreatedAt[slot] = 0.0;
        g_fSmokerSmokeSlotExpireAt[slot] = 0.0;
        g_fSmokerSmokeNextDamage[slot] = 0.0;
    }

    for (int client = 1; client <= MaxClients; client++)
        g_iSmokerSmokeLastSlot[client] = -1;

    SmokerSmoke_StopRuntime();
}

int SmokerSmoke_FindSlot()
{
    int oldest = 0;
    float oldestTime = 0.0;
    bool haveOldest = false;

    for (int slot = 0; slot < KIRIN_SMOKER_SMOKE_MAX_ACTIVE; slot++)
    {
        if (!g_bSmokerSmokeActive[slot])
            return slot;

        int entity = EntRefToEntIndex(g_iSmokerSmokeEntityRef[slot]);
        if (entity == INVALID_ENT_REFERENCE || entity <= MaxClients || !IsValidEntity(entity))
        {
            SmokerSmoke_ClearSlotState(slot);
            return slot;
        }

        if (!haveOldest || g_fSmokerSmokeCreatedAt[slot] < oldestTime)
        {
            haveOldest = true;
            oldestTime = g_fSmokerSmokeCreatedAt[slot];
            oldest = slot;
        }
    }

    SmokerSmoke_RemoveSlot(oldest);
    return oldest;
}

void SmokerSmoke_RemoveSlot(int slot)
{
    if (slot < 0 || slot >= KIRIN_SMOKER_SMOKE_MAX_ACTIVE)
        return;

    int entity = EntRefToEntIndex(g_iSmokerSmokeEntityRef[slot]);
    if (entity > MaxClients && IsValidEntity(entity))
    {
        AcceptEntityInput(entity, "Stop");
        RemoveEntity(entity);
    }

    SmokerSmoke_ClearSlotState(slot);
}

bool SmokerSmoke_ClientMatchesTarget(int client, int mode)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return false;

    int team = GetClientTeam(client);
    if (team != 2 && team != 3)
        return false;

    // Ghost infected are not physically spawned yet; don't damage them.
    if (team == 3 && HasEntProp(client, Prop_Send, "m_isGhost") && GetEntProp(client, Prop_Send, "m_isGhost") != 0)
        return false;

    if (mode == KIRIN_SMOKE_TARGET_TEAM2)
        return team == 2;
    if (mode == KIRIN_SMOKE_TARGET_TEAM3)
        return team == 3;
    return true;
}

bool SmokerSmoke_ClientInside(int slot, int client)
{
    float position[3];
    GetClientAbsOrigin(client, position);

    if (FloatAbs(position[2] - g_vSmokerSmokeCenter[slot][2]) > g_fSmokerSmokeSlotHeight[slot])
        return false;

    float x = position[0] - g_vSmokerSmokeCenter[slot][0];
    float y = position[1] - g_vSmokerSmokeCenter[slot][1];
    return SquareRoot((x * x) + (y * y)) <= g_fSmokerSmokeSlotRadius[slot];
}

bool SmokerSmoke_HasActiveRuntime()
{
    for (int slot = 0; slot < KIRIN_SMOKER_SMOKE_MAX_ACTIVE; slot++)
    {
        if (g_bSmokerSmokeActive[slot])
            return true;
    }
    return false;
}

void SmokerSmoke_EnsureRuntime()
{
    if (g_hSmokerSmokeRuntimeTimer == null)
        g_hSmokerSmokeRuntimeTimer = CreateTimer(0.25, Timer_SmokerSmokeTick, 0, TIMER_REPEAT);
}

void SmokerSmoke_StopRuntime()
{
    if (g_hSmokerSmokeRuntimeTimer != null)
    {
        delete g_hSmokerSmokeRuntimeTimer;
        g_hSmokerSmokeRuntimeTimer = null;
    }
}

public Action Timer_SmokerSmokeTick(Handle timer)
{
    if (!SmokerSmoke_HasActiveRuntime())
    {
        g_hSmokerSmokeRuntimeTimer = null;
        return Plugin_Stop;
    }
    float now = GetGameTime();

    for (int slot = 0; slot < KIRIN_SMOKER_SMOKE_MAX_ACTIVE; slot++)
    {
        if (!g_bSmokerSmokeActive[slot])
            continue;

        int entity = EntRefToEntIndex(g_iSmokerSmokeEntityRef[slot]);
        if (entity == INVALID_ENT_REFERENCE || entity <= MaxClients || !IsValidEntity(entity))
        {
            SmokerSmoke_ClearSlotState(slot);
            continue;
        }

        if (g_fSmokerSmokeSlotExpireAt[slot] > 0.0 && now >= g_fSmokerSmokeSlotExpireAt[slot])
        {
            SmokerSmoke_RemoveSlot(slot);
            continue;
        }

        if (now < g_fSmokerSmokeNextDamage[slot])
            continue;

        g_fSmokerSmokeNextDamage[slot] = now + g_fSmokerSmokeSlotTick[slot];

        if (g_fSmokerSmokeSlotDamage[slot] <= 0.0)
            continue;

        for (int client = 1; client <= MaxClients; client++)
        {
            if (!SmokerSmoke_ClientMatchesTarget(client, g_iSmokerSmokeSlotTargetMode[slot]))
                continue;
            if (!SmokerSmoke_ClientInside(slot, client))
                continue;

            // Toxic world damage: independent of SI ownership/team relationships.
            SDKHooks_TakeDamage(client, 0, 0, g_fSmokerSmokeSlotDamage[slot], DMG_ACID);
        }
    }

    if (!SmokerSmoke_HasActiveRuntime())
    {
        g_hSmokerSmokeRuntimeTimer = null;
        return Plugin_Stop;
    }
    return Plugin_Continue;
}

int SmokerSmoke_SpawnAt(int client, const float position[3])
{
    int particle = CreateEntityByName("info_particle_system");
    if (particle <= MaxClients || !IsValidEntity(particle))
    {
        if (client >= 1 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{olive}[Smoker Smoke]{default} Gagal membuat smoke particle.");
        return -1;
    }

    int slot = SmokerSmoke_FindSlot();
    float now = GetGameTime();

    DispatchKeyValue(particle, "effect_name", KIRIN_SMOKER_SMOKE_PARTICLE);
    DispatchSpawn(particle);
    ActivateEntity(particle);
    TeleportEntity(particle, position, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(particle, "Start");

    g_bSmokerSmokeActive[slot] = true;
    g_iSmokerSmokeEntityRef[slot] = EntIndexToEntRef(particle);
    g_fSmokerSmokeCreatedAt[slot] = now;
    g_vSmokerSmokeCenter[slot][0] = position[0];
    g_vSmokerSmokeCenter[slot][1] = position[1];
    g_vSmokerSmokeCenter[slot][2] = position[2];
    g_fSmokerSmokeSlotDamage[slot] = g_fSmokerSmokeDamage;
    g_fSmokerSmokeSlotRadius[slot] = g_fSmokerSmokeRadius;
    g_fSmokerSmokeSlotHeight[slot] = g_fSmokerSmokeHeight;
    g_fSmokerSmokeSlotTick[slot] = g_fSmokerSmokeTick;
    g_fSmokerSmokeSlotExpireAt[slot] = g_fSmokerSmokeDuration > 0.0 ? now + g_fSmokerSmokeDuration : 0.0;
    g_fSmokerSmokeNextDamage[slot] = now;
    g_iSmokerSmokeSlotTargetMode[slot] = g_iSmokerSmokeTargetMode;
    SmokerSmoke_EnsureRuntime();

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        g_iSmokerSmokeLastSlot[client] = slot;

    return slot;
}

void SmokerSmoke_SpawnAtAim(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    float position[3];
    GetCollisionPoint(client, position);
    position[2] += 2.0;
    SmokerSmoke_SpawnAt(client, position);
}

void SmokerSmoke_SetCoordinate(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    GetCollisionPoint(client, g_vSmokerSmokeSavedPos);
    g_vSmokerSmokeSavedPos[2] += 2.0;
    g_bSmokerSmokeHasSavedPos = true;
    EventEffectsData_SaveSmoker();

    CPrintToChat(
        client,
        "{olive}[Smoker Smoke]{default} Coordinate: {lightgreen}%.1f %.1f %.1f{default}.",
        g_vSmokerSmokeSavedPos[0], g_vSmokerSmokeSavedPos[1], g_vSmokerSmokeSavedPos[2]
    );

    if (g_bSmokerSmokeAutoSpawnOnSet)
    {
        SmokerSmoke_SpawnAt(client, g_vSmokerSmokeSavedPos);
        CPrintToChat(client, "{olive}[Smoker Smoke]{default} Auto Spawn: {lightgreen}ON{default}.");
    }
}

void SmokerSmoke_RemoveLast(int client)
{
    int slot = (client >= 1 && client <= MaxClients) ? g_iSmokerSmokeLastSlot[client] : -1;
    if (slot < 0 || slot >= KIRIN_SMOKER_SMOKE_MAX_ACTIVE || !g_bSmokerSmokeActive[slot])
    {
        if (client >= 1 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{olive}[Smoker Smoke]{default} Tiada last smoke aktif.");
        return;
    }

    SmokerSmoke_RemoveSlot(slot);
}

void SmokerSmoke_RemoveAll(int client)
{
    int count = 0;
    for (int slot = 0; slot < KIRIN_SMOKER_SMOKE_MAX_ACTIVE; slot++)
    {
        if (g_bSmokerSmokeActive[slot])
        {
            SmokerSmoke_RemoveSlot(slot);
            count++;
        }
    }

    if (!SmokerSmoke_HasActiveRuntime())
        SmokerSmoke_StopRuntime();

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        CPrintToChat(client, "{olive}[Smoker Smoke]{default} Removed: {lightgreen}%d{default} cloud.", count);
}

void SmokerSmoke_ShowInfo(int client)
{
    char duration[24], target[24];
    if (g_fSmokerSmokeDuration <= 0.0)
        strcopy(duration, sizeof(duration), "Unlimited");
    else
        Format(duration, sizeof(duration), "%.0fs", g_fSmokerSmokeDuration);
    SmokerSmoke_GetTargetName(g_iSmokerSmokeTargetMode, target, sizeof(target));

    CPrintToChat(client, "{olive}[Smoker Smoke]{default} Particle: {lightgreen}%s{default} | Target: {lightgreen}%s", KIRIN_SMOKER_SMOKE_PARTICLE, target);
    CPrintToChat(client, "{olive}[Smoker Smoke]{default} Damage %.1f/tick | Tick %.2fs | Radius %.0f | Height %.0f | Duration %s", g_fSmokerSmokeDamage, g_fSmokerSmokeTick, g_fSmokerSmokeRadius, g_fSmokerSmokeHeight, duration);
    CPrintToChat(client, "{olive}[Smoker Smoke]{default} Auto Spawn on Set: %s", g_bSmokerSmokeAutoSpawnOnSet ? "{lightgreen}ON" : "{red}OFF");
    if (g_bSmokerSmokeHasSavedPos)
        CPrintToChat(client, "{olive}[Smoker Smoke]{default} XYZ: {blue}%.1f %.1f %.1f", g_vSmokerSmokeSavedPos[0], g_vSmokerSmokeSavedPos[1], g_vSmokerSmokeSavedPos[2]);
    else
        CPrintToChat(client, "{olive}[Smoker Smoke]{default} XYZ: {red}belum diset");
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

public int Handler_SmokerSmoke(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "spawn_aim")) SmokerSmoke_SpawnAtAim(client);
        else if (StrEqual(info, "set_coord")) SmokerSmoke_SetCoordinate(client);
        else if (StrEqual(info, "spawn_saved") && g_bSmokerSmokeHasSavedPos) SmokerSmoke_SpawnAt(client, g_vSmokerSmokeSavedPos);
        else if (StrEqual(info, "settings")) { Menu_SmokerSmokeSettings(client); return 0; }
        else if (StrEqual(info, "config")) { Menu_SmokerSmokeConfig(client); return 0; }
        else if (StrEqual(info, "info")) SmokerSmoke_ShowInfo(client);
        else if (StrEqual(info, "remove_last")) SmokerSmoke_RemoveLast(client);
        else if (StrEqual(info, "remove_all")) SmokerSmoke_RemoveAll(client);

        Menu_SmokerSmoke(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EventSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "damage")) { Menu_SmokerSmokeDamage(client); return 0; }
        else if (StrEqual(info, "radius")) { Menu_SmokerSmokeRadius(client); return 0; }
        else if (StrEqual(info, "height")) { Menu_SmokerSmokeHeight(client); return 0; }
        else if (StrEqual(info, "duration")) { Menu_SmokerSmokeDuration(client); return 0; }
        else if (StrEqual(info, "tick")) { Menu_SmokerSmokeTickInterval(client); return 0; }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmoke(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeDamage(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSmokerSmokeDamage = StringToFloat(info);
        EventEffectsData_SaveSmoker();
        Menu_SmokerSmokeDamage(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmokeSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeRadius(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSmokerSmokeRadius = StringToFloat(info);
        EventEffectsData_SaveSmoker();
        Menu_SmokerSmokeRadius(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmokeSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeHeight(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSmokerSmokeHeight = StringToFloat(info);
        EventEffectsData_SaveSmoker();
        Menu_SmokerSmokeHeight(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmokeSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeDuration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSmokerSmokeDuration = StringToFloat(info);
        EventEffectsData_SaveSmoker();
        Menu_SmokerSmokeDuration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmokeSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeTickInterval(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSmokerSmokeTick = StringToFloat(info);
        if (g_fSmokerSmokeTick < 0.25)
            g_fSmokerSmokeTick = 0.25;
        EventEffectsData_SaveSmoker();
        Menu_SmokerSmokeTickInterval(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmokeSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeConfig(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "target")) { Menu_SmokerSmokeTargets(client); return 0; }
        else if (StrEqual(info, "autospawn")) g_bSmokerSmokeAutoSpawnOnSet = !g_bSmokerSmokeAutoSpawnOnSet;
        else if (StrEqual(info, "reset"))
        {
            g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH;
            g_fSmokerSmokeDamage = 3.0;
            g_fSmokerSmokeRadius = 180.0;
            g_fSmokerSmokeHeight = 140.0;
            g_fSmokerSmokeDuration = 20.0;
            g_fSmokerSmokeTick = 1.0;
        }
        else if (StrEqual(info, "clear_coord")) g_bSmokerSmokeHasSavedPos = false;
        EventEffectsData_SaveSmoker();
        Menu_SmokerSmokeConfig(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmoke(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SmokerSmokeTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8]; menu.GetItem(item, info, sizeof(info));
        int mode = StringToInt(info);
        if (mode == KIRIN_SMOKE_TARGET_TEAM2 || mode == KIRIN_SMOKE_TARGET_TEAM3)
            g_iSmokerSmokeTargetMode = mode;
        else
            g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH;
        EventEffectsData_SaveSmoker();
        Menu_SmokerSmokeTargets(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SmokerSmokeConfig(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void SpitterAcid_GetTargetName(int mode, char[] output, int maxlen)
{
    if (mode == KIRIN_ACID_TARGET_TEAM2)
        strcopy(output, maxlen, "Team 2");
    else if (mode == KIRIN_ACID_TARGET_TEAM3)
        strcopy(output, maxlen, "Team 3");
    else
        strcopy(output, maxlen, "Both");
}

void SpitterAcid_ClearSlotState(int slot)
{
    if (slot < 0 || slot >= KIRIN_SPITTER_ACID_MAX_ACTIVE)
        return;

    g_bSpitterAcidActive[slot] = false;
    g_iSpitterAcidEntityRef[slot] = INVALID_ENT_REFERENCE;
    g_fSpitterAcidCreatedAt[slot] = 0.0;
    g_fSpitterAcidSlotExpireAt[slot] = 0.0;
    g_fSpitterAcidNextDamage[slot] = 0.0;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (g_iSpitterAcidLastSlot[client] == slot)
            g_iSpitterAcidLastSlot[client] = -1;
    }
}

void SpitterAcid_ResetRuntime(bool killEntities)
{
    for (int slot = 0; slot < KIRIN_SPITTER_ACID_MAX_ACTIVE; slot++)
    {
        int entity = EntRefToEntIndex(g_iSpitterAcidEntityRef[slot]);
        if (killEntities && entity > MaxClients && IsValidEntity(entity))
        {
            AcceptEntityInput(entity, "Stop");
            AcceptEntityInput(entity, "Kill");
        }

        g_bSpitterAcidActive[slot] = false;
        g_iSpitterAcidEntityRef[slot] = INVALID_ENT_REFERENCE;
        g_fSpitterAcidCreatedAt[slot] = 0.0;
        g_fSpitterAcidSlotExpireAt[slot] = 0.0;
        g_fSpitterAcidNextDamage[slot] = 0.0;
    }

    for (int client = 1; client <= MaxClients; client++)
        g_iSpitterAcidLastSlot[client] = -1;

    SpitterAcid_StopRuntime();
}

void SpitterAcid_RemoveSlot(int slot)
{
    if (slot < 0 || slot >= KIRIN_SPITTER_ACID_MAX_ACTIVE)
        return;

    int entity = EntRefToEntIndex(g_iSpitterAcidEntityRef[slot]);
    if (entity > MaxClients && IsValidEntity(entity))
    {
        AcceptEntityInput(entity, "Stop");
        AcceptEntityInput(entity, "Kill");
    }

    SpitterAcid_ClearSlotState(slot);
}

int SpitterAcid_FindSlot()
{
    int oldest = 0;
    float oldestTime = 0.0;
    bool haveOldest = false;

    for (int slot = 0; slot < KIRIN_SPITTER_ACID_MAX_ACTIVE; slot++)
    {
        if (!g_bSpitterAcidActive[slot])
            return slot;

        int entity = EntRefToEntIndex(g_iSpitterAcidEntityRef[slot]);
        if (entity == INVALID_ENT_REFERENCE || entity <= MaxClients || !IsValidEntity(entity))
        {
            SpitterAcid_ClearSlotState(slot);
            return slot;
        }

        if (!haveOldest || g_fSpitterAcidCreatedAt[slot] < oldestTime)
        {
            haveOldest = true;
            oldestTime = g_fSpitterAcidCreatedAt[slot];
            oldest = slot;
        }
    }

    SpitterAcid_RemoveSlot(oldest);
    return oldest;
}

bool SpitterAcid_ClientMatchesTarget(int client, int mode)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return false;

    int team = GetClientTeam(client);
    if (team != 2 && team != 3)
        return false;

    if (team == 3 && HasEntProp(client, Prop_Send, "m_isGhost") && GetEntProp(client, Prop_Send, "m_isGhost") != 0)
        return false;

    if (mode == KIRIN_ACID_TARGET_TEAM2)
        return team == 2;
    if (mode == KIRIN_ACID_TARGET_TEAM3)
        return team == 3;
    return true;
}

bool SpitterAcid_ClientInside(int slot, int client)
{
    float position[3];
    GetClientAbsOrigin(client, position);

    if (FloatAbs(position[2] - g_vSpitterAcidCenter[slot][2]) > g_fSpitterAcidSlotHeight[slot])
        return false;

    float x = position[0] - g_vSpitterAcidCenter[slot][0];
    float y = position[1] - g_vSpitterAcidCenter[slot][1];
    return SquareRoot((x * x) + (y * y)) <= g_fSpitterAcidSlotRadius[slot];
}

bool SpitterAcid_HasActiveRuntime()
{
    for (int slot = 0; slot < KIRIN_SPITTER_ACID_MAX_ACTIVE; slot++)
    {
        if (g_bSpitterAcidActive[slot])
            return true;
    }
    return false;
}

void SpitterAcid_EnsureRuntime()
{
    if (g_hSpitterAcidRuntimeTimer == null)
        g_hSpitterAcidRuntimeTimer = CreateTimer(0.25, Timer_SpitterAcidTick, 0, TIMER_REPEAT);
}

void SpitterAcid_StopRuntime()
{
    if (g_hSpitterAcidRuntimeTimer != null)
    {
        delete g_hSpitterAcidRuntimeTimer;
        g_hSpitterAcidRuntimeTimer = null;
    }
}

public Action Timer_SpitterAcidTick(Handle timer)
{
    if (!SpitterAcid_HasActiveRuntime())
    {
        g_hSpitterAcidRuntimeTimer = null;
        return Plugin_Stop;
    }
    float now = GetGameTime();

    for (int slot = 0; slot < KIRIN_SPITTER_ACID_MAX_ACTIVE; slot++)
    {
        if (!g_bSpitterAcidActive[slot])
            continue;

        int entity = EntRefToEntIndex(g_iSpitterAcidEntityRef[slot]);
        if (entity == INVALID_ENT_REFERENCE || entity <= MaxClients || !IsValidEntity(entity))
        {
            SpitterAcid_ClearSlotState(slot);
            continue;
        }

        if (g_fSpitterAcidSlotExpireAt[slot] > 0.0 && now >= g_fSpitterAcidSlotExpireAt[slot])
        {
            SpitterAcid_RemoveSlot(slot);
            continue;
        }

        if (now < g_fSpitterAcidNextDamage[slot])
            continue;

        g_fSpitterAcidNextDamage[slot] = now + g_fSpitterAcidSlotTick[slot];

        if (g_fSpitterAcidSlotDamage[slot] <= 0.0)
            continue;

        for (int client = 1; client <= MaxClients; client++)
        {
            if (!SpitterAcid_ClientMatchesTarget(client, g_iSpitterAcidSlotTargetMode[slot]))
                continue;
            if (!SpitterAcid_ClientInside(slot, client))
                continue;

            SDKHooks_TakeDamage(client, 0, 0, g_fSpitterAcidSlotDamage[slot], DMG_ACID);
        }
    }

    if (!SpitterAcid_HasActiveRuntime())
    {
        g_hSpitterAcidRuntimeTimer = null;
        return Plugin_Stop;
    }
    return Plugin_Continue;
}

int SpitterAcid_SpawnAt(int client, const float position[3])
{
    int particle = CreateEntityByName("info_particle_system");
    if (particle <= MaxClients || !IsValidEntity(particle))
    {
        if (client >= 1 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{olive}[Spitter Acid]{default} Gagal membuat acid particle.");
        return -1;
    }

    int slot = SpitterAcid_FindSlot();
    float now = GetGameTime();

    DispatchKeyValue(particle, "effect_name", KIRIN_SPITTER_ACID_PARTICLE);
    DispatchSpawn(particle);
    ActivateEntity(particle);
    TeleportEntity(particle, position, NULL_VECTOR, NULL_VECTOR);
    AcceptEntityInput(particle, "Start");

    g_bSpitterAcidActive[slot] = true;
    g_iSpitterAcidEntityRef[slot] = EntIndexToEntRef(particle);
    g_fSpitterAcidCreatedAt[slot] = now;
    g_vSpitterAcidCenter[slot][0] = position[0];
    g_vSpitterAcidCenter[slot][1] = position[1];
    g_vSpitterAcidCenter[slot][2] = position[2];
    g_fSpitterAcidSlotDamage[slot] = g_fSpitterAcidDamage;
    g_fSpitterAcidSlotRadius[slot] = g_fSpitterAcidRadius;
    g_fSpitterAcidSlotHeight[slot] = g_fSpitterAcidHeight;
    g_fSpitterAcidSlotTick[slot] = g_fSpitterAcidTick;
    g_fSpitterAcidSlotExpireAt[slot] = g_fSpitterAcidDuration > 0.0 ? now + g_fSpitterAcidDuration : 0.0;
    g_fSpitterAcidNextDamage[slot] = now;
    g_iSpitterAcidSlotTargetMode[slot] = g_iSpitterAcidTargetMode;
    SpitterAcid_EnsureRuntime();

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        g_iSpitterAcidLastSlot[client] = slot;

    return slot;
}

void SpitterAcid_SpawnAtAim(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    float position[3];
    GetCollisionPoint(client, position);
    position[2] += 2.0;
    SpitterAcid_SpawnAt(client, position);
}

void SpitterAcid_SetCoordinate(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    GetCollisionPoint(client, g_vSpitterAcidSavedPos);
    g_vSpitterAcidSavedPos[2] += 2.0;
    g_bSpitterAcidHasSavedPos = true;
    EventEffectsData_SaveSpitter();

    CPrintToChat(
        client,
        "{olive}[Spitter Acid]{default} Coordinate: {lightgreen}%.1f %.1f %.1f{default}.",
        g_vSpitterAcidSavedPos[0], g_vSpitterAcidSavedPos[1], g_vSpitterAcidSavedPos[2]
    );

    if (g_bSpitterAcidAutoSpawnOnSet)
    {
        SpitterAcid_SpawnAt(client, g_vSpitterAcidSavedPos);
        CPrintToChat(client, "{olive}[Spitter Acid]{default} Auto Spawn: {lightgreen}ON{default}.");
    }
}

void SpitterAcid_RemoveLast(int client)
{
    int slot = (client >= 1 && client <= MaxClients) ? g_iSpitterAcidLastSlot[client] : -1;
    if (slot < 0 || slot >= KIRIN_SPITTER_ACID_MAX_ACTIVE || !g_bSpitterAcidActive[slot])
    {
        if (client >= 1 && client <= MaxClients && IsClientInGame(client))
            CPrintToChat(client, "{olive}[Spitter Acid]{default} Tiada last acid aktif.");
        return;
    }

    SpitterAcid_RemoveSlot(slot);
}

void SpitterAcid_RemoveAll(int client)
{
    int count = 0;
    for (int slot = 0; slot < KIRIN_SPITTER_ACID_MAX_ACTIVE; slot++)
    {
        if (g_bSpitterAcidActive[slot])
        {
            SpitterAcid_RemoveSlot(slot);
            count++;
        }
    }

    if (!SpitterAcid_HasActiveRuntime())
        SpitterAcid_StopRuntime();

    if (client >= 1 && client <= MaxClients && IsClientInGame(client))
        CPrintToChat(client, "{olive}[Spitter Acid]{default} Removed: {lightgreen}%d{default} acid zone.", count);
}

void SpitterAcid_ShowInfo(int client)
{
    char duration[24], target[24];
    if (g_fSpitterAcidDuration <= 0.0)
        strcopy(duration, sizeof(duration), "Unlimited");
    else
        Format(duration, sizeof(duration), "%.0fs", g_fSpitterAcidDuration);
    SpitterAcid_GetTargetName(g_iSpitterAcidTargetMode, target, sizeof(target));

    CPrintToChat(client, "{olive}[Spitter Acid]{default} Particle: {lightgreen}%s{default} | Target: {lightgreen}%s", KIRIN_SPITTER_ACID_PARTICLE, target);
    CPrintToChat(client, "{olive}[Spitter Acid]{default} Damage %.1f/tick | Tick %.2fs | Radius %.0f | Height %.0f | Duration %s", g_fSpitterAcidDamage, g_fSpitterAcidTick, g_fSpitterAcidRadius, g_fSpitterAcidHeight, duration);
    CPrintToChat(client, "{olive}[Spitter Acid]{default} Auto Spawn on Set: %s", g_bSpitterAcidAutoSpawnOnSet ? "{lightgreen}ON" : "{red}OFF");
    if (g_bSpitterAcidHasSavedPos)
        CPrintToChat(client, "{olive}[Spitter Acid]{default} XYZ: {blue}%.1f %.1f %.1f", g_vSpitterAcidSavedPos[0], g_vSpitterAcidSavedPos[1], g_vSpitterAcidSavedPos[2]);
    else
        CPrintToChat(client, "{olive}[Spitter Acid]{default} XYZ: {red}belum diset");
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

public int Handler_SpitterAcid(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "spawn_aim")) SpitterAcid_SpawnAtAim(client);
        else if (StrEqual(info, "set_coord")) SpitterAcid_SetCoordinate(client);
        else if (StrEqual(info, "spawn_saved") && g_bSpitterAcidHasSavedPos) SpitterAcid_SpawnAt(client, g_vSpitterAcidSavedPos);
        else if (StrEqual(info, "settings")) { Menu_SpitterAcidSettings(client); return 0; }
        else if (StrEqual(info, "config")) { Menu_SpitterAcidConfig(client); return 0; }
        else if (StrEqual(info, "info")) SpitterAcid_ShowInfo(client);
        else if (StrEqual(info, "remove_last")) SpitterAcid_RemoveLast(client);
        else if (StrEqual(info, "remove_all")) SpitterAcid_RemoveAll(client);

        Menu_SpitterAcid(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EventSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidSettings(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "damage")) { Menu_SpitterAcidDamage(client); return 0; }
        else if (StrEqual(info, "radius")) { Menu_SpitterAcidRadius(client); return 0; }
        else if (StrEqual(info, "height")) { Menu_SpitterAcidHeight(client); return 0; }
        else if (StrEqual(info, "duration")) { Menu_SpitterAcidDuration(client); return 0; }
        else if (StrEqual(info, "tick")) { Menu_SpitterAcidTickInterval(client); return 0; }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcid(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidDamage(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSpitterAcidDamage = StringToFloat(info);
        EventEffectsData_SaveSpitter();
        Menu_SpitterAcidDamage(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcidSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidRadius(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSpitterAcidRadius = StringToFloat(info);
        EventEffectsData_SaveSpitter();
        Menu_SpitterAcidRadius(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcidSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidHeight(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSpitterAcidHeight = StringToFloat(info);
        EventEffectsData_SaveSpitter();
        Menu_SpitterAcidHeight(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcidSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidDuration(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSpitterAcidDuration = StringToFloat(info);
        EventEffectsData_SaveSpitter();
        Menu_SpitterAcidDuration(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcidSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidTickInterval(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[16]; menu.GetItem(item, info, sizeof(info));
        g_fSpitterAcidTick = StringToFloat(info);
        if (g_fSpitterAcidTick < 0.25)
            g_fSpitterAcidTick = 0.25;
        EventEffectsData_SaveSpitter();
        Menu_SpitterAcidTickInterval(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcidSettings(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidConfig(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "target")) { Menu_SpitterAcidTargets(client); return 0; }
        else if (StrEqual(info, "autospawn")) g_bSpitterAcidAutoSpawnOnSet = !g_bSpitterAcidAutoSpawnOnSet;
        else if (StrEqual(info, "reset"))
        {
            g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH;
            g_fSpitterAcidDamage = 4.0;
            g_fSpitterAcidRadius = 170.0;
            g_fSpitterAcidHeight = 90.0;
            g_fSpitterAcidDuration = 12.0;
            g_fSpitterAcidTick = 0.50;
        }
        else if (StrEqual(info, "clear_coord")) g_bSpitterAcidHasSavedPos = false;
        EventEffectsData_SaveSpitter();
        Menu_SpitterAcidConfig(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcid(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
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

public int Handler_SpitterAcidTargets(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8]; menu.GetItem(item, info, sizeof(info));
        int mode = StringToInt(info);
        if (mode == KIRIN_ACID_TARGET_TEAM2 || mode == KIRIN_ACID_TARGET_TEAM3)
            g_iSpitterAcidTargetMode = mode;
        else
            g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH;
        EventEffectsData_SaveSpitter();
        Menu_SpitterAcidTargets(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_SpitterAcidConfig(client);
    else if (action == MenuAction_End) delete menu;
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
