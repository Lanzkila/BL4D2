#if defined _kirin_menu_smoker_smoke_included
    #endinput
#endif
#define _kirin_menu_smoker_smoke_included

// ============================================================================
// EVENT SETTINGS: DEFAULT SMOKER SMOKE + DAMAGE ZONE
// Visual stays the stock L4D2 smoker_smokecloud particle (no density/color
// variants). Gameplay damage is handled by SourceMod in a cylinder so Team 2
// and Team 3 can be targeted consistently, similar to Gascan Fire.
// ============================================================================
#define KIRIN_SMOKER_SMOKE_MAX_ACTIVE 16
#define KIRIN_SMOKER_SMOKE_PARTICLE "smoker_smokecloud"
#define KIRIN_SMOKE_TARGET_BOTH 0
#define KIRIN_SMOKE_TARGET_TEAM2 2
#define KIRIN_SMOKE_TARGET_TEAM3 3

float g_vSmokerSmokeSavedPos[3];
bool  g_bSmokerSmokeHasSavedPos = false;
bool  g_bSmokerSmokeAutoSpawnOnSet = true;
int   g_iSmokerSmokeTargetMode = KIRIN_SMOKE_TARGET_BOTH;
float g_fSmokerSmokeDamage = 3.0;
float g_fSmokerSmokeRadius = 180.0;
float g_fSmokerSmokeHeight = 140.0;
float g_fSmokerSmokeDuration = 20.0;
float g_fSmokerSmokeTick = 1.0;

bool  g_bSmokerSmokeActive[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
int   g_iSmokerSmokeEntityRef[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeCreatedAt[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_vSmokerSmokeCenter[KIRIN_SMOKER_SMOKE_MAX_ACTIVE][3];
float g_fSmokerSmokeSlotDamage[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotRadius[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotHeight[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotExpireAt[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeSlotTick[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
float g_fSmokerSmokeNextDamage[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
int   g_iSmokerSmokeSlotTargetMode[KIRIN_SMOKER_SMOKE_MAX_ACTIVE];
int   g_iSmokerSmokeLastSlot[MAXPLAYERS + 1];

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

public Action Timer_SmokerSmokeTick(Handle timer)
{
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_EventSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmoke(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmokeSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmokeSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmokeSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmokeSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmokeSettings(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmoke(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_SmokerSmokeConfig(client);
    else if (action == MenuAction_End) delete menu;
    return 0;
}
