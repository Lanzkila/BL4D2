#if defined _kirin_anomaly_menu_included
    #endinput
#endif
#define _kirin_anomaly_menu_included

// ADL4D2 Anomaly Unlimited 2.16, blob 8c7660eefbe5be8b847212b973de8b3d90c972ea.
// sm_anomtype <ID> spawns the selected type at the caller's crosshair.
// sm_anom <seconds> is a delayed RANDOM spawn; it must never receive a type ID.
// The backend owns enabled types, abilities, placement and spawn feedback.
static const char g_sKirinAnomalyTypes[56][] = {
    "Invalid", "Normal", "Hunter", "Frenzy", "Heavy", "Blink", "Storm", "Vortex", "Repulsor", "Leech", "Chaos",
    "Phantom", "Static", "Orbiter", "Stalker", "Rusher", "Pulse", "Chain", "Overcharger", "Unstable", "Splitter",
    "Twin", "Magnet", "Disruptor", "Sniper", "Berserker", "Guardian", "Drifter", "Swarm", "Singularity", "Omega",
    "Arc Reactor", "Teleporter", "Predator", "Shock Mine", "Accelerator", "Decelerator", "Ricochet", "Satellite", "Conductor", "Parasite",
    "Sentinel", "Cyclone", "Tremor", "Surge", "Mimic", "Fusion", "Nova", "Eclipse", "Nemesis", "Apocalypse",
    "Cataclysm", "Void Emperor", "Thunder God", "World Eater", "Anomaly Overlord"
};
static const char g_sKirinAnomalyRarities[][] = {"Invalid", "C", "UC", "R", "SR", "SSR", "SSS"};
static const int g_iKirinAnomalyFirst[] = {0, 1, 11, 24, 36, 46, 51};
static const int g_iKirinAnomalyLast[] = {0, 10, 23, 35, 45, 50, 55};

int KirinAnomaly_GetTypeRarity(int type)
{
    if (type < 1 || type >= sizeof(g_sKirinAnomalyTypes)) return 0;
    for (int rarity = 1; rarity < sizeof(g_sKirinAnomalyRarities); rarity++)
        if (type >= g_iKirinAnomalyFirst[rarity] && type <= g_iKirinAnomalyLast[rarity])
            return rarity;
    return 0;
}

void KirinAnomaly_RunCommand(int client, const char[] command)
{
    if (!KirinExternal_CommandReady(command))
    {
        CPrintToChat(client, "{olive}[Anomaly]{default} Command {red}%s{default} MISSING. Semak plugin Anomaly.", command);
        return;
    }
    FakeClientCommand(client, "%s", command);
}

void KirinAnomaly_SpawnType(int client, int type)
{
    if (KirinAnomaly_GetTypeRarity(type) == 0) return;
    if (!KirinExternal_CommandReady("sm_anomtype"))
    {
        CPrintToChat(client, "{olive}[Anomaly]{default} Spawn by Type perlukan {red}Anomaly Unlimited{default} (sm_anomtype).");
        return;
    }

    ConVar allow = FindConVar("l4d_anomaly_allow");
    if (allow != null && !allow.BoolValue)
    {
        CPrintToChat(client, "{olive}[Anomaly]{default} Plugin dimatikan: l4d_anomaly_allow = 0.");
        return;
    }

    // Keep the player's own command permissions; never change admin/command flags.
    FakeClientCommand(client, "sm_anomtype %d", type);
}

void Menu_AnomalyControl(int client)
{
    Menu menu = new Menu(Handler_Anomaly);
    menu.SetTitle("Anomaly");

    bool typesReady = KirinExternal_CommandReady("sm_anomtype");
    bool aimReady = KirinExternal_CommandReady("sm_anomaly");
    bool randomReady = KirinExternal_CommandReady("sm_anom");
    bool removeReady = KirinExternal_CommandReady("sm_anomoff");
    menu.AddItem("types", typesReady ? "Spawn by Type (55 / Aim)" : "Spawn by Type (55 / Aim) [MISSING]", typesReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_anomaly", aimReady ? "Create Anomaly (Aim / Random Type)" : "Create Anomaly (Aim) [MISSING]", aimReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_anom", randomReady ? "Spawn Anomaly (Random Position)" : "Spawn Anomaly (Random Position) [MISSING]", randomReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("sm_anomoff", removeReady ? "Remove All Active Anomalies" : "Remove All Active Anomalies [MISSING]", removeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_Anomaly(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        if (StrEqual(info, "types"))
        {
            Menu_AnomalyRarities(client);
            return 0;
        }
        if (StrEqual(info, "sm_anomaly") || StrEqual(info, "sm_anom") || StrEqual(info, "sm_anomoff"))
            KirinAnomaly_RunCommand(client, info);
        Menu_AnomalyControl(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_WorldEvents(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_AnomalyRarities(int client)
{
    Menu menu = new Menu(Handler_AnomalyRarities);
    menu.SetTitle("Anomaly / Spawn by Type (Aim)");
    bool ready = KirinExternal_CommandReady("sm_anomtype");
    for (int rarity = 1; rarity < sizeof(g_sKirinAnomalyRarities); rarity++)
    {
        char key[8], label[64];
        IntToString(rarity, key, sizeof(key));
        Format(label, sizeof(label), "%s (%d Types)%s", g_sKirinAnomalyRarities[rarity],
            g_iKirinAnomalyLast[rarity] - g_iKirinAnomalyFirst[rarity] + 1, ready ? "" : " [MISSING]");
        menu.AddItem(key, label, ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    }
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_AnomalyRarities(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        Menu_AnomalyTypes(client, StringToInt(info));
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_AnomalyControl(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}

void Menu_AnomalyTypes(int client, int rarity)
{
    if (rarity < 1 || rarity >= sizeof(g_sKirinAnomalyRarities))
    {
        Menu_AnomalyRarities(client);
        return;
    }

    Menu menu = new Menu(Handler_AnomalyTypes);
    menu.SetTitle("Anomaly / %s / Spawn at Crosshair", g_sKirinAnomalyRarities[rarity]);
    bool ready = KirinExternal_CommandReady("sm_anomtype");
    for (int type = g_iKirinAnomalyFirst[rarity]; type <= g_iKirinAnomalyLast[rarity]; type++)
    {
        char key[8], label[64];
        IntToString(type, key, sizeof(key));
        Format(label, sizeof(label), "%s%s", g_sKirinAnomalyTypes[type], ready ? "" : " [MISSING]");
        menu.AddItem(key, label, ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    }
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_AnomalyTypes(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[8];
        menu.GetItem(item, info, sizeof(info));
        ClientCommand(client, "play buttons/button14");
        int type = StringToInt(info);
        KirinAnomaly_SpawnType(client, type);
        // Derive the group from this menu's item: no shared selection between admins.
        Menu_AnomalyTypes(client, KirinAnomaly_GetTypeRarity(type));
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_AnomalyRarities(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}
