#if defined _kirin_menu_spitter_acid_included
    #endinput
#endif
#define _kirin_menu_spitter_acid_included

// ============================================================================
// EVENT SETTINGS: SPITTER ACID ZONE
// Uses the stock L4D2 spitter_areaofdenial particle as visual only.
// Gameplay damage is handled by SourceMod so Team 2 / Team 3 / Both can be
// targeted consistently without relying on the stock Spitter ownership rules.
// Drop Spit remains a separate original projectile action in Event Settings.
// ============================================================================
#define KIRIN_SPITTER_ACID_MAX_ACTIVE 16
#define KIRIN_SPITTER_ACID_PARTICLE "spitter_areaofdenial"
#define KIRIN_ACID_TARGET_BOTH 0
#define KIRIN_ACID_TARGET_TEAM2 2
#define KIRIN_ACID_TARGET_TEAM3 3

float g_vSpitterAcidSavedPos[3];
bool  g_bSpitterAcidHasSavedPos = false;
bool  g_bSpitterAcidAutoSpawnOnSet = true;
int   g_iSpitterAcidTargetMode = KIRIN_ACID_TARGET_BOTH;
float g_fSpitterAcidDamage = 4.0;
float g_fSpitterAcidRadius = 170.0;
float g_fSpitterAcidHeight = 90.0;
float g_fSpitterAcidDuration = 12.0;
float g_fSpitterAcidTick = 0.50;

bool  g_bSpitterAcidActive[KIRIN_SPITTER_ACID_MAX_ACTIVE];
int   g_iSpitterAcidEntityRef[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidCreatedAt[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_vSpitterAcidCenter[KIRIN_SPITTER_ACID_MAX_ACTIVE][3];
float g_fSpitterAcidSlotDamage[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotRadius[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotHeight[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotExpireAt[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidSlotTick[KIRIN_SPITTER_ACID_MAX_ACTIVE];
float g_fSpitterAcidNextDamage[KIRIN_SPITTER_ACID_MAX_ACTIVE];
int   g_iSpitterAcidSlotTargetMode[KIRIN_SPITTER_ACID_MAX_ACTIVE];
int   g_iSpitterAcidLastSlot[MAXPLAYERS + 1];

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

public Action Timer_SpitterAcidTick(Handle timer)
{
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_EventSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcid(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcidSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcidSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcidSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcidSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcidSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcid(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SpitterAcidConfig(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}
