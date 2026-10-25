#if defined _kirin_supertank_active_included
    #endinput
#endif
#define _kirin_supertank_active_included
#pragma semicolon 1

int g_iSTXLife[MAXPLAYERS + 1];
int g_iSTXTargetUserId[MAXPLAYERS + 1];
int g_iSTXTargetRef[MAXPLAYERS + 1];
int g_iSTXTargetLife[MAXPLAYERS + 1];

void STX_ResetClient(int client)
{
    g_iSTXInput[client] = 0;
    g_fSTXInputExpiry[client] = 0.0;
    g_iSTXTargetUserId[client] = 0;
    g_iSTXTargetRef[client] = INVALID_ENT_REFERENCE;
    g_iSTXTargetLife[client] = -1;
    g_iSTXGeneralPage[client] = 0;
    g_iSTXCustomFile[client] = 0;
    g_iSTXCustomGroup[client] = 0;
    g_iSTXPreset[client] = 0;
    g_sSTXPresetToken[client][0] = '\0';
    g_iSTXLife[client]++;
}

void STX_Init()
{
    HookEvent("player_spawn", STX_EventLife, EventHookMode_Post);
    HookEvent("player_death", STX_EventLife, EventHookMode_Post);
    for (int i = 1; i <= MaxClients; i++) STX_ResetClient(i);
}

void STX_ResetMap()
{
    for (int i = 1; i <= MaxClients; i++) STX_ResetClient(i);
    strcopy(g_sSTXLastStatus, sizeof(g_sSTXLastStatus), "Not checked on this map");
}

public void STX_EventLife(Event event, const char[] name, bool dontBroadcast)
{
    int target = GetClientOfUserId(event.GetInt("userid"));
    if (target > 0 && target <= MaxClients) g_iSTXLife[target]++;
}

bool STX_IsTank(int tank)
{
    return STX_Client(tank) && IsPlayerAlive(tank) && GetClientTeam(tank) == 3
        && HasEntProp(tank, Prop_Send, "m_zombieClass")
        && GetEntProp(tank, Prop_Send, "m_zombieClass") == 8
        && (!HasEntProp(tank, Prop_Send, "m_isGhost") || !GetEntProp(tank, Prop_Send, "m_isGhost"));
}

int STX_ActiveTarget(int client)
{
    int tank = GetClientOfUserId(g_iSTXTargetUserId[client]);
    if (!STX_IsTank(tank) || EntRefToEntIndex(g_iSTXTargetRef[client]) != tank
        || g_iSTXTargetLife[client] != g_iSTXLife[tank]) return 0;
    return tank;
}

bool STX_TankQuery(int tank, const char[] expression, char[] output, int maxlen)
{
    output[0] = '\0';
    if (!STX_IsTank(tank)) return false;
    char code[1024], result[384];
    Format(code, sizeof(code),
        "try{local e=EntIndexToHScript(%d);if(e!=null&&e.IsValid()){local s=e.GetScriptScope();local v=%s;self.__KeyValueFromString(\"targetname\",\"stx:\"+v.tostring());}}catch(x){}",
        tank, expression);
    if (!RSCP_QueryScript(0, code, result, sizeof(result)) || StrContains(result, "stx:") != 0) return false;
    strcopy(output, maxlen, result[4]);
    ReplaceString(output, maxlen, "\n", " ");
    ReplaceString(output, maxlen, "\r", " ");
    return output[0] != '\0';
}

void STX_TankIdentity(int tank, char[] name, int nameLen, char[] tankClass, int classLen)
{
    if (!STX_TankQuery(tank, "(\"GetTankType\" in getroottable())?GetTankType(e):\"Tank\"", name, nameLen))
        strcopy(name, nameLen, "Tank");
    ReplaceString(name, nameLen, "_", " ");
    if (!STX_TankQuery(tank,
        "(s==null)?\"Native / Original\":((\"dheadtank\" in s)||(\"ArcanaTank\" in s)||(\"EvericeTank\" in s))?\"Hidden\":(\"TankClassString\" in s)?\"Custom\":(\"ovlclass\" in s)?\"Overlord\":\"Common / Variant\"",
        tankClass, classLen))
        strcopy(tankClass, classLen, "Unknown");
    if (StrEqual(tankClass, "Common / Variant"))
    {
        char compare[96], other[96];
        strcopy(compare, sizeof(compare), name);
        ReplaceString(compare, sizeof(compare), " Tank", "", false);
        for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
        {
            strcopy(other, sizeof(other), g_sEvericeVariantNames[i]);
            ReplaceString(other, sizeof(other), " Tank", "", false);
            if (StrEqual(compare, other, false)) { strcopy(tankClass, classLen, "Variant"); return; }
            strcopy(other, sizeof(other), g_sEvericeTankNames[i]);
            ReplaceString(other, sizeof(other), " Tank", "", false);
            if (StrEqual(compare, other, false)) { strcopy(tankClass, classLen, "Common"); return; }
        }
    }
}

int STX_MaxHealth(int tank)
{
    int value = HasEntProp(tank, Prop_Data, "m_iMaxHealth") ? GetEntProp(tank, Prop_Data, "m_iMaxHealth") : GetClientHealth(tank);
    return value > 0 ? value : GetClientHealth(tank);
}

void STX_MenuActive(int client)
{
    g_iSTXInput[client] = 0;
    Menu menu = new Menu(STX_HandlerActive);
    menu.SetTitle("SuperTank > Active Tanks");
    menu.AddItem("refresh", "Refresh List");
    int count;
    for (int tank = 1; tank <= MaxClients; tank++)
    {
        if (!STX_IsTank(tank)) continue;
        char name[96], tankClass[32], label[192], info[48];
        STX_TankIdentity(tank, name, sizeof(name), tankClass, sizeof(tankClass));
        Format(label, sizeof(label), "%s [%s] HP %d/%d", name, tankClass, GetClientHealth(tank), STX_MaxHealth(tank));
        Format(info, sizeof(info), "%d|%d", GetClientUserId(tank), g_iSTXLife[tank]);
        menu.AddItem(info, label);
        count++;
    }
    if (!count) menu.AddItem("none", "(No Living Tanks)", ITEMDRAW_DISABLED);
    STX_Display(client, menu);
}

public int STX_HandlerActive(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) Menu_EvericeSuperTanks(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        char info[48], parts[2][24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "refresh")) { STX_MenuActive(client); return 0; }
        if (ExplodeString(info, "|", parts, 2, 24) != 2) { STX_MenuActive(client); return 0; }
        int tank = GetClientOfUserId(StringToInt(parts[0]));
        if (!STX_IsTank(tank) || StringToInt(parts[1]) != g_iSTXLife[tank])
        {
            CPrintToChat(client, "{olive}[SuperTank]{default} Tank itu sudah mati atau bertukar; senarai diperbaharui.");
            STX_MenuActive(client); return 0;
        }
        g_iSTXTargetUserId[client] = GetClientUserId(tank);
        g_iSTXTargetRef[client] = EntIndexToEntRef(tank);
        g_iSTXTargetLife[client] = g_iSTXLife[tank];
        STX_MenuActiveDetail(client);
    }
    return 0;
}

void STX_MenuActiveDetail(int client)
{
    int tank = STX_ActiveTarget(client);
    if (!tank) { STX_MenuActive(client); return; }
    Menu menu = new Menu(STX_HandlerActiveDetail);
    char name[96], tankClass[32];
    STX_TankIdentity(tank, name, sizeof(name), tankClass, sizeof(tankClass));
    menu.SetTitle("Active > %s\nClass: %s | HP: %d/%d", name, tankClass, GetClientHealth(tank), STX_MaxHealth(tank));
    menu.AddItem("info", "Tank Info / Abilities");
    menu.AddItem("health", "Change Health");
    menu.AddItem("remove", "Remove This Tank");
    menu.AddItem("refresh", "Refresh");
    STX_Display(client, menu);
}

public int STX_HandlerActiveDetail(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuActive(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        int tank = STX_ActiveTarget(client);
        if (!tank) { STX_MenuActive(client); return 0; }
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "health")) { STX_MenuHealth(client); return 0; }
        if (StrEqual(info, "remove")) { STX_MenuRemove(client); return 0; }
        if (StrEqual(info, "info"))
        {
            char name[96], tankClass[32], abilities[256];
            STX_TankIdentity(tank, name, sizeof(name), tankClass, sizeof(tankClass));
            CPrintToChat(client, "{olive}[SuperTank]{default} %s [%s] | HP %d/%d | UserID %d", name, tankClass, GetClientHealth(tank), STX_MaxHealth(tank), GetClientUserId(tank));
            if (STX_TankQuery(tank,
                "(s!=null&&(\"TankClassString\" in s)&&(\"CustomTankTable\" in getroottable())&&(s.TankClassString in CustomTankTable))?CustomTankTable[s.TankClassString].Powers:\"\"",
                abilities, sizeof(abilities)))
                CPrintToChat(client, "{olive}[SuperTank]{default} Powers: %s", abilities);
            else
            {
                for (int i = 0; i < sizeof(g_sEvericeTankIds); i++)
                {
                    char base[96]; strcopy(base, sizeof(base), g_sEvericeTankNames[i]);
                    ReplaceString(base, sizeof(base), " Tank", "", false);
                    if (StrEqual(name, base, false) || StrEqual(name, g_sEvericeTankNames[i], false)
                        || StrEqual(name, g_sEvericeVariantNames[i], false) || StrEqual(name, g_sEvericeOverlordNames[i], false))
                    {
                        Everice_PrintAbilityInfo(client, g_sEvericeTankIds[i]);
                        break;
                    }
                }
            }
        }
        STX_MenuActiveDetail(client);
    }
    return 0;
}

void STX_MenuHealth(int client)
{
    int tank = STX_ActiveTarget(client);
    if (!tank) { STX_MenuActive(client); return; }
    Menu menu = new Menu(STX_HandlerHealth);
    menu.SetTitle("Active > Change Health\nHP: %d/%d", GetClientHealth(tank), STX_MaxHealth(tank));
    menu.AddItem("-100", "- 100 HP"); menu.AddItem("100", "+ 100 HP");
    menu.AddItem("-1000", "- 1000 HP"); menu.AddItem("1000", "+ 1000 HP");
    menu.AddItem("full", "Heal To Maximum");
    menu.AddItem("input", "Set Exact Health...");
    STX_Display(client, menu);
}

bool STX_SetHealth(int client, int value)
{
    int tank = STX_ActiveTarget(client);
    if (!tank) { CPrintToChat(client, "{olive}[SuperTank]{default} Tank itu tidak lagi aktif."); return false; }
    if (value < 1) value = 1;
    if (value > 2000000) value = 2000000;
    if (value > STX_MaxHealth(tank) && HasEntProp(tank, Prop_Data, "m_iMaxHealth"))
        SetEntProp(tank, Prop_Data, "m_iMaxHealth", value);
    SetEntityHealth(tank, value);
    CPrintToChat(client, "{olive}[SuperTank]{default} HP tank dipilih: {lightgreen}%d", GetClientHealth(tank));
    return true;
}

public int STX_HandlerHealth(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuActiveDetail(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        RememberMenuPage(client, menu, item);
        int tank = STX_ActiveTarget(client);
        if (!tank) { STX_MenuActive(client); return 0; }
        char info[24]; menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "input"))
        {
            g_iSTXInput[client] = STX_INPUT_HEALTH;
            g_fSTXInputExpiry[client] = GetGameTime() + 60.0;
            CPrintToChat(client, "{olive}[SuperTank]{default} Taip HP dalam chat (1 - 2000000), atau cancel. Masa: 60 saat.");
            return 0;
        }
        int value = StrEqual(info, "full") ? STX_MaxHealth(tank) : GetClientHealth(tank) + StringToInt(info);
        STX_SetHealth(client, value);
        STX_MenuHealth(client);
    }
    return 0;
}

bool STX_HealthChat(int client, const char[] value)
{
    int number;
    int consumed = StringToIntEx(value, number);
    if (!consumed || consumed != strlen(value) || number < 1 || number > 2000000)
    {
        CPrintToChat(client, "{olive}[SuperTank]{default} Guna nombor 1 - 2000000, atau cancel.");
        return true;
    }
    g_iSTXInput[client] = 0;
    STX_SetHealth(client, number);
    STX_MenuActiveDetail(client);
    return true;
}

void STX_MenuRemove(int client)
{
    if (!STX_ActiveTarget(client)) { STX_MenuActive(client); return; }
    Menu menu = new Menu(STX_HandlerRemove);
    menu.SetTitle("Remove the selected living tank?");
    menu.AddItem("yes", "Remove This Tank");
    menu.AddItem("no", "Cancel");
    STX_Display(client, menu);
}

public int STX_HandlerRemove(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_End) delete menu;
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item)) STX_MenuActiveDetail(client);
    else if (action == MenuAction_Select && STX_Client(client))
    {
        char info[8]; menu.GetItem(item, info, sizeof(info));
        if (!StrEqual(info, "yes")) { STX_MenuActiveDetail(client); return 0; }
        int tank = STX_ActiveTarget(client);
        if (tank)
        {
            // Native death invokes the VPK's existing death/ability cleanup.
            ForcePlayerSuicide(tank);
            CPrintToChat(client, "{olive}[SuperTank]{default} %s", IsPlayerAlive(tank) ? "Tank masih hidup; semak ability/plugin yang melindunginya." : "Tank yang dipilih dibuang.");
        }
        else CPrintToChat(client, "{olive}[SuperTank]{default} Tank itu sudah tidak aktif.");
        STX_MenuActive(client);
    }
    return 0;
}
