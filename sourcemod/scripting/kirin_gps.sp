#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <sdkhooks>

#define _NATIVE_ONLY
#include "l4d_path_to_goal"

#include "kirin_gps.inc"

#define PLUGIN_VERSION "1.0.0"

#define PARTICLE_WAYPOINT "mini_fireworks"
#define MODEL_CEDA "models/infected/common_male_ceda.mdl"

KirinGPSSettings g_GPS[MAXPLAYERS + 1];

Handle g_hArrowTimer[MAXPLAYERS + 1];

int g_iWaypoint[MAXPLAYERS + 1];

public Plugin myinfo =
{
    name = "Kirin GPS",
    author = "Kirin",
    description = "Kirin GPS using Path To Goal route engine",
    version = PLUGIN_VERSION
};

public void OnPluginStart()
{
    RegConsoleCmd("sm_gps", Command_GPS);

    HookEvent(
        "round_start",
        Event_RoundStart,
        EventHookMode_PostNoCopy
    );

    HookEvent(
        "round_end",
        Event_RoundEnd,
        EventHookMode_PostNoCopy
    );

    for (int client = 1; client <= MaxClients; client++)
    {
        KirinGPS_DefaultSettings(g_GPS[client]);
        g_iWaypoint[client] = -1;
    }
}

public void OnMapStart()
{
    PrecacheModel(MODEL_CEDA, true);
    PrecacheParticle(PARTICLE_WAYPOINT);
}

void PrecacheParticle(const char[] name)
{
    int table = FindStringTable("ParticleEffectNames");

    if (table == INVALID_STRING_TABLE)
        return;

    int count = GetStringTableNumStrings(table);

    for (int i = 0; i < count; i++)
    {
        char buffer[256];

        ReadStringTable(
            table,
            i,
            buffer,
            sizeof(buffer)
        );

        if (StrEqual(buffer, name))
            return;
    }

    AddToStringTable(table, name);
}

public Action Command_GPS(
    int client,
    int args
)
{
    if (!IsValidClient(client))
        return Plugin_Handled;

    ShowGPSMenu(client);

    return Plugin_Handled;
}

void ShowGPSMenu(int client)
{
    Menu menu = new Menu(MenuHandler_GPS);

    menu.SetTitle("KIRIN GPS\n ");

    menu.AddItem(
        "start",
        g_GPS[client].Enabled
            ? "GPS: RUNNING"
            : "Start GPS"
    );

    menu.AddItem(
        "stop",
        "Stop GPS"
    );

    char text[64];

    Format(
        text,
        sizeof(text),
        "Ghost Waypoint: %s",
        g_GPS[client].Ghost
            ? "ON"
            : "OFF"
    );

    menu.AddItem("ghost", text);

    Format(
        text,
        sizeof(text),
        "Moving Arrows: %s",
        g_GPS[client].Arrows
            ? "ON"
            : "OFF"
    );

    menu.AddItem("arrows", text);

    Format(
        text,
        sizeof(text),
        "Temporary Beam: %s",
        g_GPS[client].Beam
            ? "ON"
            : "OFF"
    );

    menu.AddItem("beam", text);

    menu.ExitButton = true;

    menu.Display(
        client,
        MENU_TIME_FOREVER
    );
}

public int MenuHandler_GPS(
    Menu menu,
    MenuAction action,
    int client,
    int item
)
{
    if (action == MenuAction_End)
    {
        delete menu;
        return 0;
    }

    if (action != MenuAction_Select)
        return 0;

    char info[32];

    menu.GetItem(
        item,
        info,
        sizeof(info)
    );

    if (StrEqual(info, "start"))
    {
        StartGPS(client);
    }
    else if (StrEqual(info, "stop"))
    {
        StopGPS(client);
    }
    else if (StrEqual(info, "ghost"))
    {
        g_GPS[client].Ghost =
            !g_GPS[client].Ghost;

        ShowGPSMenu(client);
    }
    else if (StrEqual(info, "arrows"))
    {
        g_GPS[client].Arrows =
            !g_GPS[client].Arrows;

        UpdateArrowTimer(client);

        ShowGPSMenu(client);
    }
    else if (StrEqual(info, "beam"))
    {
        g_GPS[client].Beam =
            !g_GPS[client].Beam;

        ShowGPSMenu(client);
    }

    return 0;
}

void StartGPS(int client)
{
    if (!IsValidClient(client))
        return;

    if (g_GPS[client].Enabled)
    {
        PrintToChat(
            client,
            "\x04[Kirin GPS]\x01 GPS sudah aktif."
        );

        return;
    }

    g_GPS[client].Enabled = true;

    PrintToChat(
        client,
        "\x04[Kirin GPS]\x01 GPS dimulakan."
    );

    /*
     * Path To Goal hanya dipanggil di sini.
     * Tidak ada beam automatik ketika map start.
     */
    if (g_GPS[client].Beam)
    {
        KirinGPS_DrawPath(
            client,
            g_GPS[client].BeamDuration
        );
    }

    UpdateArrowTimer(client);

    /*
     * Ghost waypoint sementara.
     *
     * Buat masa ini kita letakkan waypoint
     * pada posisi player sebagai prototype.
     *
     * Selepas route-point API PTG kita expose,
     * ini akan dipindahkan ke setiap point route.
     */
    if (g_GPS[client].Ghost)
    {
        CreateGhostWaypoint(client);
    }
}

void StopGPS(int client)
{
    if (!IsValidClient(client))
        return;

    g_GPS[client].Enabled = false;

    StopArrowTimer(client);

    RemoveGhostWaypoint(client);

    PrintToChat(
        client,
        "\x04[Kirin GPS]\x01 GPS dihentikan."
    );
}

void UpdateArrowTimer(int client)
{
    StopArrowTimer(client);

    if (!g_GPS[client].Enabled)
        return;

    if (!g_GPS[client].Arrows)
        return;

    g_hArrowTimer[client] = CreateTimer(
        0.10,
        Timer_Arrows,
        GetClientUserId(client),
        TIMER_REPEAT
    );
}

void StopArrowTimer(int client)
{
    if (g_hArrowTimer[client] != null)
    {
        delete g_hArrowTimer[client];
        g_hArrowTimer[client] = null;
    }
}

public Action Timer_Arrows(
    Handle timer,
    int userid
)
{
    int client =
        GetClientOfUserId(userid);

    if (!IsValidClient(client))
        return Plugin_Stop;

    if (!g_GPS[client].Enabled)
        return Plugin_Stop;

    if (!g_GPS[client].Arrows)
        return Plugin_Continue;

    /*
     * 3 arrow visual akan dipasang
     * apabila route-point data PTG diexpose.
     *
     * Kita sengaja tidak buat route palsu
     * berdasarkan garis lurus.
     */

    return Plugin_Continue;
}

void CreateGhostWaypoint(int client)
{
    RemoveGhostWaypoint(client);

    float pos[3];

    GetClientAbsOrigin(
        client,
        pos
    );

    pos[2] += 25.0;

    int particle =
        CreateEntityByName(
            "info_particle_system"
        );

    if (particle == -1)
        return;

    DispatchKeyValue(
        particle,
        "effect_name",
        PARTICLE_WAYPOINT
    );

    DispatchSpawn(particle);

    ActivateEntity(particle);

    TeleportEntity(
        particle,
        pos,
        NULL_VECTOR,
        NULL_VECTOR
    );

    AcceptEntityInput(
        particle,
        "Start"
    );

    SetEntPropEnt(
        particle,
        Prop_Send,
        "m_hOwnerEntity",
        client
    );

    SDKHook(
        particle,
        SDKHook_SetTransmit,
        GPS_SetTransmit
    );

    g_iWaypoint[client] = EntIndexToEntRef(
        particle
    );
}

void RemoveGhostWaypoint(int client)
{
    int entity =
        EntRefToEntIndex(
            g_iWaypoint[client]
        );

    if (entity != INVALID_ENT_REFERENCE)
    {
        if (IsValidEntity(entity))
            RemoveEntity(entity);
    }

    g_iWaypoint[client] = -1;
}

public Action GPS_SetTransmit(
    int entity,
    int client
)
{
    if (!IsValidClient(client))
        return Plugin_Handled;

    int owner = -1;

    if (HasEntProp(
        entity,
        Prop_Send,
        "m_hOwnerEntity"
    ))
    {
        owner = GetEntPropEnt(
            entity,
            Prop_Send,
            "m_hOwnerEntity"
        );
    }

    if (owner != -1 &&
        owner != client)
    {
        return Plugin_Handled;
    }

    return Plugin_Continue;
}

public void Event_RoundStart(
    Event event,
    const char[] name,
    bool dontBroadcast
)
{
    for (int client = 1;
         client <= MaxClients;
         client++)
    {
        if (IsClientInGame(client))
        {
            StopArrowTimer(client);
            RemoveGhostWaypoint(client);

            KirinGPS_DefaultSettings(
                g_GPS[client]
            );
        }
    }
}

public void Event_RoundEnd(
    Event event,
    const char[] name,
    bool dontBroadcast
)
{
    for (int client = 1;
         client <= MaxClients;
         client++)
    {
        if (IsClientInGame(client))
            StopGPS(client);
    }
}

bool IsValidClient(int client)
{
    return client >= 1 &&
           client <= MaxClients &&
           IsClientInGame(client) &&
           !IsFakeClient(client);
}
