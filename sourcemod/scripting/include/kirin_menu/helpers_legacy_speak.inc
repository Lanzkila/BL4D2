// ============================================================================
//
// maps.txt menggunakan root KeyValues yang sama "InfectedConfig".
// Jadi loader sedia ada akan merge map alias bersama config lain.
//
// Contoh section:
// "hotel"
// {
//     "mode"   "map"
//     "target" "c1m1_hotel"
// }
// ============================================================================
bool TryChangeMapFromConfig(int client, const char[] mapKey)
{
    if (g_kvInfected == null)
        return false;

    g_kvInfected.Rewind();

    if (!g_kvInfected.JumpToKey(mapKey, false))
    {
        g_kvInfected.Rewind();
        return false;
    }

    char mode[32], target[64];
    g_kvInfected.GetString("mode", mode, sizeof(mode), "");
    g_kvInfected.GetString("target", target, sizeof(target), "");

    g_kvInfected.Rewind();

    if (!StrEqual(mode, "map", false) || target[0] == '\0')
        return false;

    if (!IsMapValid(target))
    {
        CPrintToChat(
            client,
            "{olive}[MAP]{default} Alias {red}%s{default} menunjuk ke map tidak sah: {red}%s",
            mapKey,
            target
        );
        return true;
    }

    CPrintToChatAll(
        "{olive}[MAP]{default} {blue}%s{default} -> {olive}%s{default}. Menukar map...",
        mapKey,
        target
    );

    ServerCommand("changelevel %s", target);
    return true;
}


// Kirin Better internal CVar editor helper group removed.
// Generic Kirin Better detection/RSCP bridge helpers above remain intact.

void ExecuteDirectorToggleCommand(int client, const char[] command) {
    if (!IsClientInGame(client)) return;
    
    int flags = GetCommandFlags(command);
    SetCommandFlags(command, flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "%s", command);
    SetCommandFlags(command, flags);
}

void GetSurvivorActionName(SurvivorActionType action, char[] buffer, int maxlen)
{
    switch (action)
    {
        case Survivor_MaxHealth: strcopy(buffer, maxlen, "Max Health");
        case Survivor_Defib:     strcopy(buffer, maxlen, "Defibrillator");
        case Survivor_Respawn:   strcopy(buffer, maxlen, "Respawn");
        case Survivor_Freeze:    strcopy(buffer, maxlen, "Freeze");
        case Survivor_Hurt:      strcopy(buffer, maxlen, "Hurt");
        case Survivor_Revive:    strcopy(buffer, maxlen, "Revive");
    }
}

bool SurvivorCharacterMatches(int client, const char[] code)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return false;

    char model[128];
    GetClientModel(client, model, sizeof(model));

    return StrContains(model, code, false) != -1;
}


void ApplySurvivorAction(int admin, int target, SurvivorActionType action)
{
    if (target < 1 || target > MaxClients || !IsClientInGame(target) || GetClientTeam(target) != 2)
        return;

    switch (action)
    {
        case Survivor_MaxHealth:
        {
            if (!IsPlayerAlive(target))
                return;

            int maxHealth = GetEntProp(target, Prop_Send, "m_iMaxHealth");
            if (maxHealth <= 0)
                maxHealth = 100;

            SetEntityHealth(target, maxHealth);

            // Buang temporary health supaya betul-betul penuh dengan permanent HP.
            SetEntPropFloat(target, Prop_Send, "m_healthBuffer", 0.0);
            SetEntPropFloat(target, Prop_Send, "m_healthBufferTime", GetGameTime());
        }

        case Survivor_Defib:
        {
            if (IsPlayerAlive(target))
                return;

            // Engine-side defib through Left4DHooks. Uses the survivor death model
            // and plays the proper revive-by-defib path when a death model exists.
            int reviver = admin;

            if (reviver < 1 || reviver > MaxClients || !IsClientInGame(reviver)
                || GetClientTeam(reviver) != 2 || !IsPlayerAlive(reviver))
            {
                reviver = 0;

                for (int i = 1; i <= MaxClients; i++)
                {
                    if (IsClientInGame(i) && GetClientTeam(i) == 2 && IsPlayerAlive(i))
                    {
                        reviver = i;
                        break;
                    }
                }
            }

            if (reviver > 0)
                L4D2_DefibByDeadBody(target, reviver, true);
        }

        case Survivor_Respawn:
        {
            if (!IsPlayerAlive(target))
            {
                // Current Left4DHooks supports reset-stats bool.
                L4D_RespawnPlayer(target);
            }
        }

        case Survivor_Freeze:
        {
            if (!IsPlayerAlive(target))
                return;

            g_bSurvivorFrozen[target] = !g_bSurvivorFrozen[target];

            if (g_bSurvivorFrozen[target])
            {
                SetEntityMoveType(target, MOVETYPE_NONE);

                float zero[3] = {0.0, 0.0, 0.0};
                TeleportEntity(target, NULL_VECTOR, NULL_VECTOR, zero);
            }
            else
            {
                SetEntityMoveType(target, MOVETYPE_WALK);
            }
        }

        case Survivor_Hurt:
        {
            if (!IsPlayerAlive(target))
                return;

            int attacker = admin;
            if (attacker < 1 || attacker > MaxClients || !IsClientInGame(attacker))
                attacker = target;

            SDKHooks_TakeDamage(target, attacker, attacker, 10.0, DMG_GENERIC);
        }

        case Survivor_Revive:
        {
            if (!IsPlayerAlive(target))
                return;

            if (GetEntProp(target, Prop_Send, "m_isIncapacitated") != 0)
            {
                // Native engine revive; no VScript wrapper.
                L4D_ReviveSurvivor(target);
            }
        }

    }
}

// Start finale melalui trigger_finale map.
// Ini lebih dekat dengan map behaviour asal kerana trigger map sendiri yang
// memulakan finale, bukannya memaksa stage nombor tertentu.
void EventAction_StartFinale(int client)
{
    int finale = -1;
    bool found = false;

    while ((finale = FindEntityByClassname(finale, "trigger_finale")) != -1)
    {
        if (!IsValidEntity(finale))
            continue;

        AcceptEntityInput(finale, "ForceFinaleStart", client, client);
        found = true;
    }

    if (!found)
    {
        CPrintToChat(client, "{olive}[Kirin]{default} Finale trigger tidak dijumpai pada map ini.");
    }
}

// Cari titik bidik admin dan jatuhkan projectile Molotov terus ke titik itu.
// Left4DHooks mencipta projectile engine sebenar; projectile kemudian pecah
// pada lantai dan menghasilkan inferno game.
void EventAction_DropFire(int client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    float pos[3];
    GetCollisionPoint(client, pos);
    pos[2] += 12.0;

    float ang[3] = {90.0, 0.0, 0.0};
    float vel[3] = {0.0, 0.0, -200.0};
    float rot[3] = {0.0, 0.0, 0.0};

    int entity = L4D_MolotovPrj(client, pos, ang, vel, rot);

    if (entity <= MaxClients || !IsValidEntity(entity))
    {
        CPrintToChat(client, "{olive}[Kirin]{default} Gagal membuat fire pada titik bidik.");
    }
}

// Sama seperti Drop Fire tetapi menggunakan projectile Spitter engine.
// Apabila projectile menyentuh lantai, acid pool/insect_swarm dibuat oleh game.
void EventAction_DropSpit(int client)
{
    if (!IsClientInGame(client) || !IsPlayerAlive(client))
        return;

    float pos[3];
    GetCollisionPoint(client, pos);
    pos[2] += 12.0;

    float ang[3] = {90.0, 0.0, 0.0};
    float vel[3] = {0.0, 0.0, -200.0};
    float rot[3] = {0.0, 0.0, 0.0};

    int entity = L4D2_SpitterPrj(client, pos, ang, vel, rot);

    if (entity <= MaxClients || !IsValidEntity(entity))
    {
        CPrintToChat(client, "{olive}[Kirin]{default} Gagal membuat spit pada titik bidik.");
    }
}

// Panggil rescue vehicle melalui Director, sama seperti saat finale mencapai
// bahagian rescue. Native ini tidak memerlukan kita mengubah finale stage.
void EventAction_Rescue(int client)
{
    if (!L4D_IsMissionFinalMap(true))
    {
        CPrintToChat(client, "{olive}[Kirin]{default} Rescue hanya boleh digunakan pada finale map.");
        return;
    }

    L4D2_SendInRescueVehicle();
}


// >>> HELPER GROUP: World Event Integration Helpers
// WORLD EVENT INTEGRATION HELPERS
// -----------------------------------------------------------------------------

bool UniversalDownpour_IsLoaded()
{
    char result[64];

    if (!RSCP_QueryScript(
            0,
            "if((\"KIRIN_UNIVERSAL_DOWNPOUR_INTERNAL\" in getroottable())&&(KIRIN_UNIVERSAL_DOWNPOUR_INTERNAL==\"Universal Downpour\"))self.__KeyValueFromString(\"targetname\",\"kirin_downpour_ready\");",
            result,
            sizeof(result)
        ))
    {
        return KirinVpkGuard_Runtime(KirinVpkGuard_UniversalDownpour, false);
    }

    return KirinVpkGuard_Runtime(
        KirinVpkGuard_UniversalDownpour,
        StrEqual(result, "kirin_downpour_ready", false)
    );
}

bool UniversalDownpour_GetEnabled()
{
    if (!UniversalDownpour_IsLoaded())
        return false;

    char result[64];

    if (!RSCP_QueryScript(
            0,
            "if((\"UniversalDownpour\" in getroottable())&&(\"GetEnabled\" in ::UniversalDownpour)){local v=::UniversalDownpour.GetEnabled();self.__KeyValueFromString(\"targetname\",v?\"kirin_downpour_on\":\"kirin_downpour_off\");}",
            result,
            sizeof(result)
        ))
    {
        return false;
    }

    return StrEqual(result, "kirin_downpour_on", false);
}

bool UniversalDownpour_SetEnabled(bool enabled)
{
    if (!UniversalDownpour_IsLoaded())
        return false;

    char code[512];
    char result[64];

    Format(
        code,
        sizeof(code),
        "if((\"UniversalDownpour\" in getroottable())&&(\"SetEnabled\" in ::UniversalDownpour)){local ok=::UniversalDownpour.SetEnabled(%s);self.__KeyValueFromString(\"targetname\",ok?\"kirin_downpour_ok\":\"kirin_downpour_fail\");}",
        enabled ? "true" : "false"
    );

    // Runtime bridge lives in root VScript scope; no player activator needed.
    if (!RSCP_QueryScript(0, code, result, sizeof(result)))
        return false;

    return StrEqual(result, "kirin_downpour_ok", false);
}

bool GasPour_IsLoaded()
{
    char result[64];

    if (!RSCP_QueryScript(
            0,
            "if((\"DirectorScript\" in getroottable())&&(\"ChCh_GasPourTrap\" in DirectorScript))self.__KeyValueFromString(\"targetname\",\"kirin_gaspour_ready\");",
            result,
            sizeof(result)
        ))
    {
        return KirinVpkGuard_Runtime(KirinVpkGuard_GasPour, false);
    }

    bool runtimeReady = StrEqual(result, "kirin_gaspour_ready", false);
    runtimeReady = KirinVpkGuard_Runtime(KirinVpkGuard_GasPour, runtimeReady);
    return Integration_CheckKirinBetter(runtimeReady);
}

bool GasPour_EnsureConfig(int client)
{
    if (FileExists(KIRIN_GASPOUR_CONFIG_FILE))
        return true;

    if (GasPour_IsLoaded())
    {
        char result[64];
        RSCP_QueryScript(
            client,
            "if((\"DirectorScript\" in getroottable())&&(\"ChCh_GasPourTrap\" in DirectorScript))DirectorScript.ChCh_GasPourTrap.ParseSettings();",
            result,
            sizeof(result)
        );
    }

    return FileExists(KIRIN_GASPOUR_CONFIG_FILE);
}

float GasPour_GetFloatSetting(const char[] key, float fallback)
{
    if (
        !StrEqual(key, "FireDuration") &&
        !StrEqual(key, "TotalGasUses") &&
        !StrEqual(key, "FlameDamage")
    )
    {
        return fallback;
    }

    if (GasPour_IsLoaded())
    {
        char code[320];
        char result[96];

        Format(
            code,
            sizeof(code),
            "if((\"DirectorScript\" in getroottable())&&(\"ChCh_GasPourTrap\" in DirectorScript)){local v=DirectorScript.ChCh_GasPourTrap.Settings.%s;self.__KeyValueFromString(\"targetname\",\"kirin_gaspour_value_\"+v.tostring());}",
            key
        );

        if (RSCP_QueryScript(0, code, result, sizeof(result)))
        {
            if (StrContains(result, "kirin_gaspour_value_", false) == 0)
            {
                ReplaceString(result, sizeof(result), "kirin_gaspour_value_", "", false);
                return StringToFloat(result);
            }
        }
    }

    char value[64];
    if (Everice_ReadFlatSetting(KIRIN_GASPOUR_CONFIG_FILE, key, value, sizeof(value)))
        return StringToFloat(value);

    return fallback;
}

int GasPour_GetIntSetting(const char[] key, int fallback)
{
    return RoundToNearest(GasPour_GetFloatSetting(key, float(fallback)));
}

bool GasPour_WriteSetting(int client, const char[] key, float value)
{
    if (
        !StrEqual(key, "FireDuration") &&
        !StrEqual(key, "TotalGasUses") &&
        !StrEqual(key, "FlameDamage")
    )
    {
        return false;
    }

    if (!GasPour_IsLoaded())
    {
        CPrintToChat(
            client,
            "{olive}[GasPour]{default} {red}VScript ChCh_GasPourTrap belum loaded."
        );
        return false;
    }

    char valueText[32];

    if (StrEqual(key, "TotalGasUses") || StrEqual(key, "FlameDamage"))
        Format(valueText, sizeof(valueText), "%d", RoundToNearest(value));
    else
        Format(valueText, sizeof(valueText), "%.2f", value);

    char code[512];
    char result[96];

    Format(
        code,
        sizeof(code),
        "if((\"DirectorScript\" in getroottable())&&(\"ChCh_GasPourTrap\" in DirectorScript)){if(\"SetSetting\" in DirectorScript.ChCh_GasPourTrap){local ok=DirectorScript.ChCh_GasPourTrap.SetSetting(\"%s\",%s);self.__KeyValueFromString(\"targetname\",ok?\"kirin_gaspour_ok\":\"kirin_gaspour_fail\");}else self.__KeyValueFromString(\"targetname\",\"kirin_gaspour_backend_missing\");}",
        key,
        valueText
    );

    if (!RSCP_QueryScript(client, code, result, sizeof(result)))
    {
        CPrintToChat(client, "{olive}[GasPour]{default} {red}Backend tidak memberi respon.");
        return false;
    }

    if (StrEqual(result, "kirin_gaspour_backend_missing", false))
    {
        CPrintToChat(
            client,
            "{olive}[GasPour]{default} {red}Backend config bridge belum ada. Gunakan kirin better VPK terbaru."
        );
        return false;
    }

    if (!StrEqual(result, "kirin_gaspour_ok", false))
    {
        CPrintToChat(client, "{olive}[GasPour]{default} {red}Gagal apply %s.", key);
        return false;
    }

    CPrintToChat(
        client,
        "{olive}[GasPour]{default} %s = {lightgreen}%s",
        key,
        valueText
    );

    return true;
}

void GasPour_ResetDefaults(int client)
{
    float fireDefault = 15.0;
    ConVar infernoLife = FindConVar("inferno_flame_lifetime");

    if (infernoLife != null)
        fireDefault = infernoLife.FloatValue;

    GasPour_WriteSetting(client, "FireDuration", fireDefault);
    GasPour_WriteSetting(client, "TotalGasUses", 3.0);
    GasPour_WriteSetting(client, "FlameDamage", 10.0);
}

void GasPour_PrintStatus(int client)
{
    bool loaded = GasPour_IsLoaded();
    bool backend = false;

    if (loaded)
    {
        char result[64];
        backend = RSCP_QueryScript(
            client,
            "if((\"DirectorScript\" in getroottable())&&(\"ChCh_GasPourTrap\" in DirectorScript)&&(\"SetSetting\" in DirectorScript.ChCh_GasPourTrap))self.__KeyValueFromString(\"targetname\",\"kirin_gaspour_bridge_ready\");",
            result,
            sizeof(result)
        ) && StrEqual(result, "kirin_gaspour_bridge_ready", false);
    }

    CPrintToChat(
        client,
        "{olive}[GasPour]{default} VScript:%s | Bridge:%s | Config:%s",
        loaded ? "{lightgreen}READY" : "{red}MISSING",
        backend ? "{lightgreen}READY" : "{red}MISSING",
        FileExists(KIRIN_GASPOUR_CONFIG_FILE) ? "{lightgreen}READY" : "{red}MISSING"
    );

    CPrintToChat(
        client,
        "{olive}[GasPour]{default} Path: {blue}%s",
        KIRIN_GASPOUR_CONFIG_FILE
    );
}

bool GuardCat_ApplyDamageFactor(int client, bool notify)
{
    if (g_fGuardCatDamageFactor < 0.0)
        g_fGuardCatDamageFactor = 0.0;
    else if (g_fGuardCatDamageFactor > 2.0)
        g_fGuardCatDamageFactor = 2.0;

    char code[256];
    Format(
        code,
        sizeof(code),
        "if ((\"GC_DMG_FACTOR\" in getroottable())) { GC_DMG_FACTOR = %.3f; }",
        g_fGuardCatDamageFactor
    );

    // Reuse helper RunScriptCode yang sudah ada. Guard Cat sendiri memang VScript;
    // Kirin tidak reload atau replace lifecycle drone.vpk.
    bool accepted = Everice_RunScriptCode(client, code);

    if (notify && client > 0 && client <= MaxClients && IsClientInGame(client))
    {
        int pistolDamage = RoundToNearest(2000.0 * g_fGuardCatDamageFactor);
        int autoDamage = RoundToNearest(2500.0 * g_fGuardCatDamageFactor);

        CPrintToChat(
            client,
            "{olive}[GuardCat]{default} Damage Factor: {lightgreen}%.2fx{default} | Pistol: {lightgreen}%d{default} | Auto: {lightgreen}%d",
            g_fGuardCatDamageFactor,
            pistolDamage,
            autoDamage
        );
    }

    return accepted;
}

public Action Timer_GuardCatApplyDamage(Handle timer, any data)
{
    GuardCat_ApplyDamageFactor(0, false);
    return Plugin_Stop;
}

void GuardCat_SendCommand(int client, const char[] arg)
{
    if (client <= 0 || !IsClientInGame(client))
        return;

    // Jika map baru membuat semula GC_DMG_FACTOR = 0.5, pastikan pilihan Kirin
    // dipakai semula tepat sebelum drone dihidupkan / weapon ditukar.
    GuardCat_ApplyDamageFactor(client, false);

    if (arg[0] == '\0')
        FakeClientCommand(client, "say gc");
    else
        FakeClientCommand(client, "say gc %s", arg);
}


// >>> HELPER GROUP: Prop Library Helpers
// PROP LIBRARY HELPERS
// -----------------------------------------------------------------------------


// Spawn a deliberately movable VPhysics prop. This helper is separate from
// SpawnPropByModel(), so the existing fixed prop behavior remains untouched.


// Filter untuk mengabaikan pemain semasa imbasan TraceRay


// ============================================================================
// CHECKPOINT SAFEROOM CROSSBAR
// ============================================================================
//
// MODEL SET:
//   models/props_doors/checkpoint_door_01.mdl
//   models/props_doors/checkpoint_crossbar_01.mdl
//
// Main door is locked while crossbar is attached.
// +USE crossbar -> ClearParent + EnableMotion + fall -> unlock door.
// Same behavior pattern as Lighthouse plank.
// ============================================================================


// ============================================================================
// LIGHTHOUSE SAFEROOM COMPOSITE DOOR
// ============================================================================
//
// Model set:
//   Main  : checkpoint_door_lighthouse01.mdl
//   Metal : checkpoint_door_lighthouse01_metal.mdl
//   Plank : checkpoint_door_lighthouse01_plank.mdl
//
// Urutan:
//   1. Main door spawn sebagai prop_door_rotating dan terus LOCK.
//   2. Metal diparent pada main door -> sentiasa ikut pergerakan pintu.
//   3. Plank diparent pada main door -> nampak melekat ketika pintu terkunci.
//   4. Player +USE plank -> plank ClearParent + EnableMotion lalu jatuh.
//   5. Main door di-UNLOCK -> selepas itu +USE pintu berfungsi normal.
// ============================================================================


// Cari entity yang sedang dipandang player ketika menekan +USE.


// Fallback jika m_hMoveParent tidak tersedia / sudah hilang.


void GetCollisionPoint(int client, float pos[3])
{
    float vOrigin[3];
    float vAngles[3];

    GetClientEyePosition(client, vOrigin);
    GetClientEyeAngles(client, vAngles);

    Handle trace = TR_TraceRayFilterEx(
        vOrigin,
        vAngles,
        MASK_SOLID,
        RayType_Infinite,
        TraceEntityFilterPlayer
    );

    if (TR_DidHit(trace)) {
        TR_GetEndPosition(pos, trace);
    }

    delete trace;
}

void RegisterSpawnedObject(int entity)
{
    if (entity != -1 && IsValidEntity(entity))
    {
        g_hSpawnedObjects.Push(EntIndexToEntRef(entity));
    }
}


void SecurityCheckpoint_TriggerAlarm(int trigger, int client)
{
    if (trigger <= 0 || trigger >= 2048)
        return;

    if (!IsValidEntity(trigger))
        return;

    if (g_bSecurityAlarm[trigger])
        return;

    g_bSecurityAlarm[trigger] = true;

    // ==============================
    // 1. BUTTON / ERROR BEEP
    // ==============================

    EmitSoundToAll(
        "buttons/button10.wav",
        trigger,
        SNDCHAN_AUTO,
        SNDLEVEL_RAIDSIREN
    );

    // ==============================
    // 2. SECURITY METAL MUSIC
    // ==============================
    // Custom Kirin metal/noise track.

    EmitSoundToAll(
        KIRIN_SECURITY_MUSIC,
        trigger,
        SNDCHAN_STATIC,
        SNDLEVEL_RAIDSIREN
    );

    // ==============================
    // 3. HORDE
    // ==============================

    L4D_ForcePanicEvent();

    // ==============================
    // MESSAGE
    // ==============================

    CPrintToChat(
        client,
        "{green}[SPM] {default}Security checkpoint: {red}METAL DETECTED!"
    );

    // ==============================
    // 4. ALARM SELESAI
    // ==============================

    CreateTimer(
        3.0,
        Timer_ResetSecurityAlarm,
        EntIndexToEntRef(trigger)
    );
}


public Action Timer_ResetSecurityAlarm(
    Handle timer,
    any ref
)
{
    int trigger = EntRefToEntIndex(ref);

    if (
        trigger != INVALID_ENT_REFERENCE &&
        IsValidEntity(trigger)
    )
    {
        g_bSecurityAlarm[trigger] = false;
    }

    return Plugin_Stop;
}


// ============================================================================
// DISABLED / LEGACY APPENDIX (UNCHANGED)
// ============================================================================
// Disabled/commented source is retained here as backup/reference.
// Kod di bawah memang disabled dalam fail asal. Isi dikekalkan, cuma dikumpulkan di sini.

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
        Menu_WorldEvents(client); // Balik ke menu utama
    }
    else if (action == MenuAction_End) delete menu;
    return 0;
}
*/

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

/*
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
    menu.SetTitle("Storm Selection");
    menu.AddItem("control", "Storm Control");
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
*/

/*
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack) Menu_WorldEvents(client);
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
*/

/*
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
*/


// ==========================================================================
// Speak Player (pure SourceMod)
// ==========================================================================
// The old ClientMenu used:
//   scripted_user_func speak,<character>,<scene>
// This implementation directly creates instanced_scripted_scene entities
// from SourcePawn through SDKTools. It does not call VScript at all.
// ==========================================================================

bool Speak_IsValidSurvivor(int client)
{
    return client > 0
        && client <= MaxClients
        && IsClientInGame(client)
        && GetClientTeam(client) == 2;
}

int Speak_GetCharacterId(int client)
{
    if (!Speak_IsValidSurvivor(client))
        return -1;

    char model[PLATFORM_MAX_PATH];
    GetClientModel(client, model, sizeof(model));

    for (int i = 0; i < SPEAK_CHAR_COUNT; i++)
    {
        if (StrContains(model, g_sSpeakCharModels[i], false) != -1)
            return i;
    }

    if (HasEntProp(client, Prop_Send, "m_survivorCharacter"))
    {
        int survivorId = GetEntProp(client, Prop_Send, "m_survivorCharacter");

        for (int i = 0; i < SPEAK_CHAR_COUNT; i++)
        {
            if (g_iSpeakSurvivorIds[i] == survivorId)
                return i;
        }
    }

    return -1;
}

int Speak_FindCharacterClient(int characterId)
{
    if (characterId < 0 || characterId >= SPEAK_CHAR_COUNT)
        return 0;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!Speak_IsValidSurvivor(i))
            continue;

        if (Speak_GetCharacterId(i) == characterId)
            return i;
    }

    return 0;
}

void Speak_BuildScenePath(int characterId, const char[] sceneSpec, char[] scenePath, int maxlen)
{
    scenePath[0] = '\0';

    if (characterId < 0 || characterId >= SPEAK_CHAR_COUNT || sceneSpec[0] == '\0')
        return;

    if (StrContains(sceneSpec, "scenes/", false) == 0)
    {
        strcopy(scenePath, maxlen, sceneSpec);
    }
    else
    {
        FormatEx(scenePath, maxlen, "scenes/%s/%s", g_sSpeakCharFolders[characterId], sceneSpec);
    }

    int len = strlen(scenePath);
    bool hasVcd = len >= 4
        && scenePath[len - 4] == '.'
        && (scenePath[len - 3] == 'v' || scenePath[len - 3] == 'V')
        && (scenePath[len - 2] == 'c' || scenePath[len - 2] == 'C')
        && (scenePath[len - 1] == 'd' || scenePath[len - 1] == 'D');

    if (!hasVcd)
    {
        StrCat(scenePath, maxlen, ".vcd");
    }
}

bool Speak_PlaySceneOnClient(int actor, int characterId, const char[] sceneSpec)
{
    if (!Speak_IsValidSurvivor(actor))
        return false;

    char scenePath[PLATFORM_MAX_PATH];
    Speak_BuildScenePath(characterId, sceneSpec, scenePath, sizeof(scenePath));
    if (scenePath[0] == '\0')
        return false;

    int oldScene = INVALID_ENT_REFERENCE;
    if (g_iSpeakSceneRef[actor] != 0 && g_iSpeakSceneRef[actor] != INVALID_ENT_REFERENCE)
    {
        oldScene = EntRefToEntIndex(g_iSpeakSceneRef[actor]);
    }

    if (oldScene > MaxClients && oldScene != INVALID_ENT_REFERENCE && IsValidEntity(oldScene))
    {
        AcceptEntityInput(oldScene, "Kill");
    }
    g_iSpeakSceneRef[actor] = INVALID_ENT_REFERENCE;

    int scene = CreateEntityByName("instanced_scripted_scene");
    if (scene == -1)
        return false;

    DispatchKeyValue(scene, "SceneFile", scenePath);

    if (!DispatchSpawn(scene))
    {
        AcceptEntityInput(scene, "Kill");
        return false;
    }

    SetEntPropEnt(scene, Prop_Data, "m_hOwner", actor);
    ActivateEntity(scene);

    // Remove the temporary scene entity when playback finishes.
    SetVariantString("OnCompletion !self:Kill::0:-1");
    AcceptEntityInput(scene, "AddOutput");

    g_iSpeakSceneRef[actor] = EntIndexToEntRef(scene);
    AcceptEntityInput(scene, "Start", actor, actor);

    return true;
}

void Speak_PlayCharacterLine(int requester, int characterId, int lineIndex)
{
    if (characterId < 0 || characterId >= SPEAK_CHAR_COUNT
        || lineIndex < 0 || lineIndex >= SPEAK_CHAR_LINES)
    {
        return;
    }

    int actor = Speak_FindCharacterClient(characterId);
    if (actor <= 0)
    {
        CPrintToChat(requester,
            "{olive}[Speak]{default} %s tidak ada dalam survivor sekarang.",
            g_sSpeakCharNames[characterId]);
        return;
    }

    int dataIndex = (characterId * SPEAK_CHAR_LINES) + lineIndex;
    if (!Speak_PlaySceneOnClient(actor, characterId, g_sSpeakLineScenes[dataIndex]))
    {
        CPrintToChat(requester,
            "{olive}[Speak]{default} Gagal memainkan scene %s.",
            g_sSpeakCharNames[characterId]);
    }
}

void Speak_PlayAllAction(int requester, int actionIndex)
{
    if (actionIndex < 0 || actionIndex >= SPEAK_ALL_ACTIONS)
        return;

    int played = 0;

    for (int characterId = 0; characterId < SPEAK_CHAR_COUNT; characterId++)
    {
        int actor = Speak_FindCharacterClient(characterId);
        if (actor <= 0)
            continue;

        int dataIndex = (actionIndex * SPEAK_CHAR_COUNT) + characterId;
        if (Speak_PlaySceneOnClient(actor, characterId, g_sSpeakAllScenes[dataIndex]))
            played++;
    }

    if (played == 0)
    {
        CPrintToChat(requester,
            "{olive}[Speak]{default} Tiada survivor yang boleh memainkan scene.");
    }
}

void Speak_PlayBotsAction(int requester, int actionIndex)
{
    if (actionIndex < 0 || actionIndex >= SPEAK_BOT_ACTIONS)
        return;

    int played = 0;

    for (int actor = 1; actor <= MaxClients; actor++)
    {
        if (!Speak_IsValidSurvivor(actor) || !IsFakeClient(actor))
            continue;

        int characterId = Speak_GetCharacterId(actor);
        if (characterId < 0)
            continue;

        if (Speak_PlaySceneOnClient(actor, characterId, g_sSpeakBotsScenes[actionIndex]))
            played++;
    }

    if (played == 0)
    {
        CPrintToChat(requester,
            "{olive}[Speak]{default} Tiada survivor bot yang sesuai.");
    }
}

void Menu_SpeakPlayer(int client)
{
    Menu menu = new Menu(Handler_SpeakPlayer);
    menu.SetTitle("== Speak Player ==");

    menu.AddItem("pair_0", "Nick / Bill");
    menu.AddItem("pair_1", "Rochelle / Zoey");
    menu.AddItem("pair_2", "Coach / Louis");
    menu.AddItem("pair_3", "Ellis / Francis");
    menu.AddItem("speak_all", "All");
    menu.AddItem("speak_bots", "Bots");

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SpeakPlayer(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "speak_all"))
        {
            Menu_SpeakAll(client);
            return 0;
        }

        if (StrEqual(info, "speak_bots"))
        {
            Menu_SpeakBots(client);
            return 0;
        }

        if (StrContains(info, "pair_", false) == 0)
        {
            int pair = info[5] - '0';
            Menu_SpeakPair(client, pair);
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

void Menu_SpeakPair(int client, int pair)
{
    if (pair < 0 || pair > 3)
    {
        Menu_SpeakPlayer(client);
        return;
    }

    int first = pair * 2;
    int second = first + 1;

    Menu menu = new Menu(Handler_SpeakPair);

    char title[96];
    FormatEx(title, sizeof(title), "== %s / %s ==",
        g_sSpeakCharNames[first],
        g_sSpeakCharNames[second]);
    menu.SetTitle(title);

    char info[16];
    FormatEx(info, sizeof(info), "char_%d", first);
    menu.AddItem(info, g_sSpeakCharNames[first]);

    FormatEx(info, sizeof(info), "char_%d", second);
    menu.AddItem(info, g_sSpeakCharNames[second]);

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SpeakPair(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        if (StrContains(info, "char_", false) == 0)
        {
            int characterId = info[5] - '0';
            Menu_SpeakCharacter(client, characterId);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_SpeakPlayer(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_SpeakCharacter(int client, int characterId)
{
    if (characterId < 0 || characterId >= SPEAK_CHAR_COUNT)
    {
        Menu_SpeakPlayer(client);
        return;
    }

    g_iSpeakSelectedChar[client] = characterId;

    Menu menu = new Menu(Handler_SpeakCharacter);

    char title[96];
    FormatEx(title, sizeof(title), "== Speak: %s ==", g_sSpeakCharNames[characterId]);
    menu.SetTitle(title);

    for (int lineIndex = 0; lineIndex < SPEAK_CHAR_LINES; lineIndex++)
    {
        char info[24];
        FormatEx(info, sizeof(info), "%d|%d", characterId, lineIndex);

        int dataIndex = (characterId * SPEAK_CHAR_LINES) + lineIndex;
        menu.AddItem(info, g_sSpeakLineLabels[dataIndex]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SpeakCharacter(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[24];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][12];
        int count = ExplodeString(info, "|", parts, sizeof(parts), sizeof(parts[]));
        if (count == 2)
        {
            int characterId = StringToInt(parts[0]);
            int lineIndex = StringToInt(parts[1]);

            Speak_PlayCharacterLine(client, characterId, lineIndex);
            Menu_SpeakCharacter(client, characterId);
        }
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        // Character IDs are paired in the same order as the root menu.
        int characterId = g_iSpeakSelectedChar[client];

        if (characterId >= 0 && characterId < SPEAK_CHAR_COUNT)
            Menu_SpeakPair(client, characterId / 2);
        else
            Menu_SpeakPlayer(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_SpeakAll(int client)
{
    Menu menu = new Menu(Handler_SpeakAll);
    menu.SetTitle("== Speak: All ==");

    for (int i = 0; i < SPEAK_ALL_ACTIONS; i++)
    {
        char info[16];
        FormatEx(info, sizeof(info), "all_%d", i);
        menu.AddItem(info, g_sSpeakAllLabels[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SpeakAll(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][12];
        int count = ExplodeString(info, "_", parts, sizeof(parts), sizeof(parts[]));
        int actionIndex = (count == 2) ? StringToInt(parts[1]) : -1;
        Speak_PlayAllAction(client, actionIndex);
        Menu_SpeakAll(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_SpeakPlayer(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}

void Menu_SpeakBots(int client)
{
    Menu menu = new Menu(Handler_SpeakBots);
    menu.SetTitle("== Speak: Bots ==");

    for (int i = 0; i < SPEAK_BOT_ACTIONS; i++)
    {
        char info[16];
        FormatEx(info, sizeof(info), "bot_%d", i);
        menu.AddItem(info, g_sSpeakBotsLabels[i]);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_SpeakBots(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);

        char info[16];
        menu.GetItem(item, info, sizeof(info));

        char parts[2][12];
        int count = ExplodeString(info, "_", parts, sizeof(parts), sizeof(parts[]));
        int actionIndex = (count == 2) ? StringToInt(parts[1]) : -1;
        Speak_PlayBotsAction(client, actionIndex);
        Menu_SpeakBots(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_SpeakPlayer(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}


/*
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
*/

// Shared trace filter retained by Kirin Menu after Builder split.
public bool TraceEntityFilterPlayer(int entity, int mask) {
    return entity > MaxClients; 
}

// -----------------------------------------------------------------------------
// KIRIN CRASH BUNDLE ADD-ONS
// Kurochama Turret bridge (menu disabled), isolated Kirin Crash Turret and Selfie Camera controls.
// Gameplay remains inside each VScript. Kirin Menu is only the frontend.
// -----------------------------------------------------------------------------


char g_sKirinTurretEditFamily[MAXPLAYERS + 1][16];
char g_sKirinTurretEditKey[MAXPLAYERS + 1][24];

bool KirinCrashAddon_FilePresent(const char[] path)
{
    // Keep the old helper name for compatibility with existing menu code, but
    // do not make availability depend on FileExists() alone. VPK-internal files
    // can be invisible to SourceMod while their VScript runtime is already live.
    if (StrEqual(path, KIRIN_CRASH_TURRET_SCRIPT, false))
        return KirinIntegration_IsAvailable(KirinIntegration_CrashTurret);

    if (StrEqual(path, KIRIN_CRASH_SELFIE_SCRIPT, false))
        return KirinIntegration_IsAvailable(KirinIntegration_SelfieCamera);

    return FileExists(path, true);
}

bool KirinKuroTurret_FilesPresent()
{
    return GnomeTurretIntegration_IsLoaded() && TurretCoreIntegration_IsLoaded();
}

bool KirinKuroTurret_RuntimeReady()
{
    char result[64];
    if (!RSCP_QueryScript(
            0,
            "if((\"KirinKuroTurret_SetEnabled\" in getroottable())&&(\"KirinKuroTurret_GetEnabled\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_kuro_turret_ready\");else if((\"DirectorScript\" in getroottable())&&(\"KirinKuroTurret_SetEnabled\" in DirectorScript)&&(\"KirinKuroTurret_GetEnabled\" in DirectorScript))self.__KeyValueFromString(\"targetname\",\"kirin_kuro_turret_ready\");",
            result,
            sizeof(result)
        ))
    {
        return false;
    }
    return StrEqual(result, "kirin_kuro_turret_ready", false);
}

bool KirinKuroTurret_GetEnabled()
{
    char result[64];
    if (!RSCP_QueryScript(
            0,
            "if((\"KirinKuroTurret_GetEnabled\" in getroottable()))self.__KeyValueFromString(\"targetname\",::KirinKuroTurret_GetEnabled()?\"kirin_kuro_turret_on\":\"kirin_kuro_turret_off\");else if((\"DirectorScript\" in getroottable())&&(\"KirinKuroTurret_GetEnabled\" in DirectorScript))self.__KeyValueFromString(\"targetname\",DirectorScript.KirinKuroTurret_GetEnabled()?\"kirin_kuro_turret_on\":\"kirin_kuro_turret_off\");",
            result,
            sizeof(result)
        ))
    {
        return false;
    }
    return StrEqual(result, "kirin_kuro_turret_on", false);
}

bool KirinKuroTurret_SetEnabled(bool enabled)
{
    // SourceMod also shuts the other family down first. The VScript bridge repeats
    // the same safety check, so both sides remain mutually exclusive.
    if (enabled && KirinCrashTurret_RuntimeReady())
        KirinCrashTurret_SetEnabled(false);

    char code[768];
    char result[64];
    Format(
        code,
        sizeof(code),
        "if((\"KirinKuroTurret_SetEnabled\" in getroottable())){local v=::KirinKuroTurret_SetEnabled(%s);self.__KeyValueFromString(\"targetname\",v?\"kirin_kuro_turret_on\":\"kirin_kuro_turret_off\");}else if((\"DirectorScript\" in getroottable())&&(\"KirinKuroTurret_SetEnabled\" in DirectorScript)){local v=DirectorScript.KirinKuroTurret_SetEnabled(%s);self.__KeyValueFromString(\"targetname\",v?\"kirin_kuro_turret_on\":\"kirin_kuro_turret_off\");}",
        enabled ? "true" : "false",
        enabled ? "true" : "false"
    );
    if (!RSCP_QueryScript(0, code, result, sizeof(result)))
        return false;
    return StrEqual(result, enabled ? "kirin_kuro_turret_on" : "kirin_kuro_turret_off", false);
}

bool KirinCrashTurret_RuntimeReady()
{
    return KirinIntegration_RuntimeReady(KirinIntegration_CrashTurret, true);
}

bool KirinCrashTurret_GetEnabled()
{
    char result[64];
    if (!RSCP_QueryScript(
            0,
            "if((\"KirinCrashTurret_GetEnabled\" in getroottable()))self.__KeyValueFromString(\"targetname\",::KirinCrashTurret_GetEnabled()?\"kirin_kct_on\":\"kirin_kct_off\");",
            result,
            sizeof(result)
        ))
    {
        return false;
    }
    return StrEqual(result, "kirin_kct_on", false);
}

bool KirinCrashTurret_SetEnabled(bool enabled)
{
    if (enabled && KirinKuroTurret_RuntimeReady())
        KirinKuroTurret_SetEnabled(false);

    char code[512];
    char result[64];
    Format(
        code,
        sizeof(code),
        "if((\"KirinCrashTurret_SetEnabled\" in getroottable())){local v=::KirinCrashTurret_SetEnabled(%s);self.__KeyValueFromString(\"targetname\",v?\"kirin_kct_on\":\"kirin_kct_off\");}",
        enabled ? "true" : "false"
    );
    if (!RSCP_QueryScript(0, code, result, sizeof(result)))
        return false;
    return StrEqual(result, enabled ? "kirin_kct_on" : "kirin_kct_off", false);
}

void KirinCrash_PrintAddonStatus(int client)
{
    bool kuroFiles = KirinKuroTurret_FilesPresent();
    bool kuroBridge = KirinKuroTurret_RuntimeReady();
    bool kctFile = KirinCrashAddon_FilePresent(KIRIN_CRASH_TURRET_SCRIPT);
    bool kctBridge = KirinCrashTurret_RuntimeReady();
    bool selfie = KirinCrashAddon_FilePresent(KIRIN_CRASH_SELFIE_SCRIPT);
    char kctState[24], selfieState[24];
    KirinIntegration_GetStatusText(KirinIntegration_CrashTurret, kctState, sizeof(kctState));
    KirinIntegration_GetStatusText(KirinIntegration_SelfieCamera, selfieState, sizeof(selfieState));

    CPrintToChat(client, "{olive}[Kirin Crash]{default} Kuro Turret: %s | Bridge:%s",
        kuroFiles ? "{lightgreen}FOUND" : "{red}MISSING",
        kuroBridge ? "{lightgreen}READY" : "{yellow}WAIT");
    CPrintToChat(client, "{olive}[Kirin Crash]{default} Crash Turret: %s | Bridge:%s",
        kctFile ? "{lightgreen}FOUND" : "{red}MISSING",
        kctBridge ? "{lightgreen}READY" : "{yellow}WAIT");
    CPrintToChat(client, "{olive}[Kirin Crash]{default} Selfie: %s",
        selfie ? "{lightgreen}FOUND" : "{red}MISSING");
    CPrintToChat(client, "{olive}[Kirin Crash]{default} Registry: Crash Turret={lightgreen}%s {default}| Selfie={lightgreen}%s",
        kctState, selfieState);
}

void KirinTurret_GetMeta(const char[] key, int &minValue, int &maxValue, int &defaultValue)
{
    minValue = 0;
    maxValue = 0;
    defaultValue = 0;

    if (StrEqual(key, "damage"))
    {
        minValue = 500;
        maxValue = 5000;
        defaultValue = 500;
    }
    else if (StrEqual(key, "range"))
    {
        minValue = 500;
        maxValue = 9999;
        defaultValue = 1000;
    }
    else if (StrEqual(key, "ammo"))
    {
        minValue = 999;
        maxValue = 9999;
        defaultValue = 999;
    }
    else if (StrEqual(key, "angle"))
    {
        minValue = 180;
        maxValue = 360;
        defaultValue = 180;
    }
}

void KirinTurret_GetLabel(const char[] key, char[] output, int maxlen)
{
    if (StrEqual(key, "damage")) strcopy(output, maxlen, "Damage");
    else if (StrEqual(key, "range")) strcopy(output, maxlen, "Range");
    else if (StrEqual(key, "ammo")) strcopy(output, maxlen, "Ammo");
    else if (StrEqual(key, "angle")) strcopy(output, maxlen, "View Angle");
    else strcopy(output, maxlen, key);
}

int KirinTurret_GetValue(const char[] family, const char[] key)
{
    int minValue, maxValue, defaultValue;
    KirinTurret_GetMeta(key, minValue, maxValue, defaultValue);

    if (StrEqual(family, "kuro"))
    {
        if (StrEqual(key, "damage"))
            return KuroDisplay_GetSetting("turret", "sv_turret_damage", 500);
        if (StrEqual(key, "range"))
            return KuroDisplay_GetSetting("turret", "sv_turret_max_range", 6666);
        if (StrEqual(key, "ammo"))
            return KuroDisplay_GetSetting("turret", "sv_turret_max_ammo", 999);
        if (StrEqual(key, "angle"))
            return KuroDisplay_GetSetting("turret", "sv_turret_view_angle", 180);
    }
    else if (StrEqual(family, "kct"))
    {
        char cvarName[64];
        if (StrEqual(key, "damage")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_damage");
        else if (StrEqual(key, "range")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_max_range");
        else if (StrEqual(key, "ammo")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_max_ammo");
        else if (StrEqual(key, "angle")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_view_angle");
        else return defaultValue;

        ConVar cvar = FindConVar(cvarName);
        if (cvar != null)
            return RoundToNearest(cvar.FloatValue);
    }

    return defaultValue;
}

bool KirinTurret_SetValue(int client, const char[] family, const char[] key, int value, bool notify)
{
    int minValue, maxValue, defaultValue;
    KirinTurret_GetMeta(key, minValue, maxValue, defaultValue);
    if (value < minValue) value = minValue;
    if (value > maxValue) value = maxValue;

    bool ok = false;

    if (StrEqual(family, "kuro"))
    {
        if (StrEqual(key, "damage"))
        {
            bool a = KuroDisplay_SetSetting(client, "turret", "sv_turret_damage", value, false);
            bool b = KuroDisplay_SetSetting(client, "gnome", "GnomeTurretDamage", value, false);
            ok = a || b;
        }
        else if (StrEqual(key, "ammo"))
        {
            bool a = KuroDisplay_SetSetting(client, "turret", "sv_turret_max_ammo", value, false);
            bool b = KuroDisplay_SetSetting(client, "gnome", "GnomeTurretAmmoBase", value, false);
            ok = a || b;
        }
        else if (StrEqual(key, "range"))
            ok = KuroDisplay_SetSetting(client, "turret", "sv_turret_max_range", value, false);
        else if (StrEqual(key, "angle"))
            ok = KuroDisplay_SetSetting(client, "turret", "sv_turret_view_angle", value, false);
    }
    else if (StrEqual(family, "kct"))
    {
        char cvarName[64];
        if (StrEqual(key, "damage")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_damage");
        else if (StrEqual(key, "range")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_max_range");
        else if (StrEqual(key, "ammo")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_max_ammo");
        else if (StrEqual(key, "angle")) strcopy(cvarName, sizeof(cvarName), "sv_kirin_crash_turret_view_angle");
        else return false;

        ConVar cvar = FindConVar(cvarName);
        if (cvar != null)
        {
            cvar.SetFloat(float(value));
            ok = true;
        }
    }

    if (notify)
    {
        char label[32];
        KirinTurret_GetLabel(key, label, sizeof(label));
        CPrintToChat(
            client,
            "{olive}[Kirin Turret]{default} %s = {lightgreen}%d{default} [%s]",
            label,
            value,
            ok ? "LIVE" : "WAITING"
        );
    }
    return ok;
}

void Menu_KirinTurretValueEditor(int client, const char[] family, const char[] key)
{
    strcopy(g_sKirinTurretEditFamily[client], sizeof(g_sKirinTurretEditFamily[]), family);
    strcopy(g_sKirinTurretEditKey[client], sizeof(g_sKirinTurretEditKey[]), key);

    int minValue, maxValue, defaultValue;
    KirinTurret_GetMeta(key, minValue, maxValue, defaultValue);
    if (StrEqual(family, "kuro") && StrEqual(key, "range"))
        defaultValue = 6666;
    int current = KirinTurret_GetValue(family, key);

    char labelName[32];
    KirinTurret_GetLabel(key, labelName, sizeof(labelName));

    Menu menu = new Menu(Handler_KirinTurretValueEditor);
    menu.SetTitle("== %s ==\nCurrent: %d | Range: %d-%d", labelName, current, minValue, maxValue);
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

public int Handler_KirinTurretValueEditor(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        char family[16], key[24];
        strcopy(family, sizeof(family), g_sKirinTurretEditFamily[client]);
        strcopy(key, sizeof(key), g_sKirinTurretEditKey[client]);

        int minValue, maxValue, defaultValue;
        KirinTurret_GetMeta(key, minValue, maxValue, defaultValue);
        if (StrEqual(family, "kuro") && StrEqual(key, "range"))
            defaultValue = 6666;
        int next = KirinTurret_GetValue(family, key);

        if (StrEqual(info, "m1000")) next -= 1000;
        else if (StrEqual(info, "m100")) next -= 100;
        else if (StrEqual(info, "m10")) next -= 10;
        else if (StrEqual(info, "m1")) next -= 1;
        else if (StrEqual(info, "p1")) next += 1;
        else if (StrEqual(info, "p10")) next += 10;
        else if (StrEqual(info, "p100")) next += 100;
        else if (StrEqual(info, "p1000")) next += 1000;
        else if (StrEqual(info, "default")) next = defaultValue;

        KirinTurret_SetValue(client, family, key, next, true);
        Menu_KirinTurretValueEditor(client, family, key);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        if (StrEqual(g_sKirinTurretEditFamily[client], "kuro"))
            Menu_KirinCrashKuroTurret(client);
        else
            Menu_KirinCrashTurret(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }
    return 0;
}

void KirinKuroTurret_Reset(int client)
{
    KuroDisplay_SetSetting(client, "gnome", "DemolitionShot", 1, false);
    KirinTurret_SetValue(client, "kuro", "damage", 500, false);
    KirinTurret_SetValue(client, "kuro", "ammo", 999, false);
    KirinTurret_SetValue(client, "kuro", "range", 6666, false);
    KirinTurret_SetValue(client, "kuro", "angle", 180, false);
    KuroDisplay_ApplySystem(client, "gnome", false);
    CPrintToChat(client, "{olive}[Kurochama Turret]{default} Setting direset. Master kekal seperti keadaan semasa.");
}

void Menu_KirinCrashKuroTurret(int client)
{
    KuroDisplay_EnsureConfig("gnome");

    bool runtimeReady = KirinKuroTurret_RuntimeReady();
    bool enabled = runtimeReady && KirinKuroTurret_GetEnabled();

    Menu menu = new Menu(Handler_KirinCrashKuroTurret);
    menu.SetTitle("== Kurochama Turret ==\nMaster:%s | Bridge:%s",
        enabled ? "ON" : "OFF",
        runtimeReady ? "READY" : "WAIT");

    char label[96];
    Format(label, sizeof(label), "Master: [%s]", enabled ? "ON" : "OFF");
    menu.AddItem("master", label, runtimeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);

    int demolition = KuroDisplay_GetSetting("gnome", "DemolitionShot", 1);
    Format(label, sizeof(label), "Demolition Shot: [%s]", demolition > 0 ? "ON" : "OFF");
    menu.AddItem("demolition", label);

    Format(label, sizeof(label), "Damage: %d", KirinTurret_GetValue("kuro", "damage"));
    menu.AddItem("damage", label);
    Format(label, sizeof(label), "Ammo: %d", KirinTurret_GetValue("kuro", "ammo"));
    menu.AddItem("ammo", label);
    Format(label, sizeof(label), "Range: %d", KirinTurret_GetValue("kuro", "range"));
    menu.AddItem("range", label);
    Format(label, sizeof(label), "View Angle: %d", KirinTurret_GetValue("kuro", "angle"));
    menu.AddItem("angle", label);

    menu.AddItem("apply", "Apply Current Settings");
    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_KirinCrashKuroTurret(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "master"))
        {
            bool next = !KirinKuroTurret_GetEnabled();
            bool ok = KirinKuroTurret_SetEnabled(next);
            CPrintToChat(client, "{olive}[Kurochama Turret]{default} Master: %s",
                ok && next ? "{lightgreen}ON" : (!next && ok ? "{red}OFF" : "{yellow}FAILED"));
        }
        else if (StrEqual(info, "demolition"))
            KuroDisplay_ToggleSetting(client, "gnome", "DemolitionShot");
        else if (StrEqual(info, "damage"))
        {
            Menu_KirinTurretValueEditor(client, "kuro", "damage");
            return 0;
        }
        else if (StrEqual(info, "ammo"))
        {
            Menu_KirinTurretValueEditor(client, "kuro", "ammo");
            return 0;
        }
        else if (StrEqual(info, "range"))
        {
            Menu_KirinTurretValueEditor(client, "kuro", "range");
            return 0;
        }
        else if (StrEqual(info, "angle"))
        {
            Menu_KirinTurretValueEditor(client, "kuro", "angle");
            return 0;
        }
        else if (StrEqual(info, "apply"))
            KuroDisplay_ApplySystem(client, "gnome", true);
        else if (StrEqual(info, "reset"))
            KirinKuroTurret_Reset(client);
        else if (StrEqual(info, "status"))
        {
            GnomeTurretIntegration_PrintStatus(client);
            TurretCoreIntegration_PrintStatus(client);
            CPrintToChat(client, "{olive}[Kurochama Turret]{default} Master bridge: %s",
                KirinKuroTurret_RuntimeReady() ? "{lightgreen}READY" : "{yellow}WAITING");
        }

        Menu_KirinCrashKuroTurret(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_KirinCrash(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void KirinCrashTurret_GetWeaponType(char[] output, int maxlen)
{
    strcopy(output, maxlen, "m60");
    char result[80];
    if (!RSCP_QueryScript(
            0,
            "if((\"KirinCrashTurret_GetWeaponType\" in getroottable())){local v=::KirinCrashTurret_GetWeaponType();self.__KeyValueFromString(\"targetname\",\"kirin_kct_weapon_\"+v);}",
            result,
            sizeof(result)
        ))
    {
        return;
    }

    char prefix[32] = "kirin_kct_weapon_";
    if (StrContains(result, prefix, false) == 0)
    {
        strcopy(output, maxlen, result[strlen(prefix)]);
    }
}

void KirinCrashTurret_GetWeaponName(const char[] id, char[] output, int maxlen)
{
    if (StrEqual(id, "m60")) strcopy(output, maxlen, "M60");
    else if (StrEqual(id, "m16")) strcopy(output, maxlen, "M16");
    else if (StrEqual(id, "ak47")) strcopy(output, maxlen, "AK-47");
    else if (StrEqual(id, "scar")) strcopy(output, maxlen, "SCAR");
    else if (StrEqual(id, "sg552")) strcopy(output, maxlen, "SG552");
    else if (StrEqual(id, "smg")) strcopy(output, maxlen, "SMG");
    else if (StrEqual(id, "smg_silenced")) strcopy(output, maxlen, "Silenced SMG");
    else if (StrEqual(id, "mp5")) strcopy(output, maxlen, "MP5");
    else if (StrEqual(id, "hunting")) strcopy(output, maxlen, "Hunting Rifle");
    else if (StrEqual(id, "military")) strcopy(output, maxlen, "Military Sniper");
    else if (StrEqual(id, "random")) strcopy(output, maxlen, "Random");
    else strcopy(output, maxlen, id);
}

bool KirinCrashTurret_SetWeaponType(const char[] id)
{
    char code[512];
    char result[64];
    Format(
        code,
        sizeof(code),
        "if((\"KirinCrashTurret_SetWeaponType\" in getroottable())){local ok=::KirinCrashTurret_SetWeaponType(\"%s\");self.__KeyValueFromString(\"targetname\",ok?\"kirin_kct_weapon_ok\":\"kirin_kct_weapon_fail\");}",
        id
    );
    return RSCP_QueryScript(0, code, result, sizeof(result)) && StrEqual(result, "kirin_kct_weapon_ok", false);
}

bool KirinCrashTurret_RemoveForClient(int client, bool removeAll)
{
    if (client <= 0 || !IsClientInGame(client))
        return false;

    int userid = GetClientUserId(client);
    char code[640];
    char result[64];
    Format(
        code,
        sizeof(code),
        "if((\"KirinCrashTurret_RemoveForPlayer\" in getroottable())){local p=GetPlayerFromUserID(%d);local n=(p!=null)?::KirinCrashTurret_RemoveForPlayer(p,%s):0;self.__KeyValueFromString(\"targetname\",n>0?\"kirin_kct_removed\":\"kirin_kct_none\");}",
        userid,
        removeAll ? "true" : "false"
    );
    return RSCP_QueryScript(client, code, result, sizeof(result)) && StrEqual(result, "kirin_kct_removed", false);
}

void KirinCrashTurret_Reset(int client)
{
    KirinTurret_SetValue(client, "kct", "damage", 500, false);
    KirinTurret_SetValue(client, "kct", "ammo", 999, false);
    KirinTurret_SetValue(client, "kct", "range", 1000, false);
    KirinTurret_SetValue(client, "kct", "angle", 180, false);
    KirinCrashTurret_SetWeaponType("m60");
    CPrintToChat(client, "{olive}[Kirin Crash Turret]{default} Setting direset. Master kekal seperti keadaan semasa.");
}

void Menu_KirinCrashTurret(int client)
{
    bool runtimeReady = KirinCrashTurret_RuntimeReady();
    bool enabled = runtimeReady && KirinCrashTurret_GetEnabled();

    char weaponId[32], weaponName[48];
    KirinCrashTurret_GetWeaponType(weaponId, sizeof(weaponId));
    KirinCrashTurret_GetWeaponName(weaponId, weaponName, sizeof(weaponName));

    Menu menu = new Menu(Handler_KirinCrashTurret);
    menu.SetTitle("== Kirin Crash Turret ==\nMaster:%s | Bridge:%s", enabled ? "ON" : "OFF", runtimeReady ? "READY" : "WAIT");

    char label[96];
    Format(label, sizeof(label), "Master: [%s]", enabled ? "ON" : "OFF");
    menu.AddItem("master", label, runtimeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    Format(label, sizeof(label), "Weapon Type: %s", weaponName);
    menu.AddItem("weapon", label, runtimeReady ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    Format(label, sizeof(label), "Damage: %d", KirinTurret_GetValue("kct", "damage"));
    menu.AddItem("damage", label);
    Format(label, sizeof(label), "Range: %d", KirinTurret_GetValue("kct", "range"));
    menu.AddItem("range", label);
    Format(label, sizeof(label), "Ammo: %d", KirinTurret_GetValue("kct", "ammo"));
    menu.AddItem("ammo", label);
    Format(label, sizeof(label), "View Angle: %d", KirinTurret_GetValue("kct", "angle"));
    menu.AddItem("angle", label);

    menu.AddItem("ammo_type", "Ammo Type", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("mode", "Toggle Carry / Turret Mode", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("remove", "Remove My Turret", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("remove_all", "Remove All My Turrets", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("reset", "Reset Defaults");
    menu.AddItem("status", "Check Integration");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_KirinCrashTurret(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[32];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "master"))
        {
            bool next = !KirinCrashTurret_GetEnabled();
            bool ok = KirinCrashTurret_SetEnabled(next);
            CPrintToChat(client, "{olive}[Kirin Crash Turret]{default} Master: %s",
                ok && next ? "{lightgreen}ON" : (!next && ok ? "{red}OFF" : "{yellow}FAILED"));
        }
        else if (StrEqual(info, "weapon"))
        {
            Menu_KirinCrashTurretWeapon(client);
            return 0;
        }
        else if (StrEqual(info, "damage"))
        {
            Menu_KirinTurretValueEditor(client, "kct", "damage");
            return 0;
        }
        else if (StrEqual(info, "range"))
        {
            Menu_KirinTurretValueEditor(client, "kct", "range");
            return 0;
        }
        else if (StrEqual(info, "ammo"))
        {
            Menu_KirinTurretValueEditor(client, "kct", "ammo");
            return 0;
        }
        else if (StrEqual(info, "angle"))
        {
            Menu_KirinTurretValueEditor(client, "kct", "angle");
            return 0;
        }
        else if (StrEqual(info, "ammo_type"))
        {
            Menu_KirinCrashTurretAmmoType(client);
            return 0;
        }
        else if (StrEqual(info, "mode"))
            FakeClientCommand(client, "say !kctmode");
        else if (StrEqual(info, "remove"))
        {
            bool ok = KirinCrashTurret_RemoveForClient(client, false);
            CPrintToChat(client, "{olive}[Kirin Crash Turret]{default} %s", ok ? "Turret dibuang." : "Tiada turret milik kau.");
        }
        else if (StrEqual(info, "remove_all"))
        {
            bool ok = KirinCrashTurret_RemoveForClient(client, true);
            CPrintToChat(client, "{olive}[Kirin Crash Turret]{default} %s", ok ? "Semua turret milik kau dibuang." : "Tiada turret milik kau.");
        }
        else if (StrEqual(info, "reset"))
            KirinCrashTurret_Reset(client);
        else if (StrEqual(info, "status"))
            KirinCrash_PrintAddonStatus(client);

        Menu_KirinCrashTurret(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_KirinCrash(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_KirinCrashTurretWeapon(int client)
{
    char current[32];
    KirinCrashTurret_GetWeaponType(current, sizeof(current));

    Menu menu = new Menu(Handler_KirinCrashTurretWeapon);
    menu.SetTitle("== Kirin Crash Turret - Weapon ==\nUsed by newly placed turrets");

    static const char ids[][] = {"m60", "m16", "ak47", "scar", "sg552", "smg", "smg_silenced", "mp5", "hunting", "military", "random"};
    static const char names[][] = {"M60", "M16", "AK-47", "SCAR", "SG552", "SMG", "Silenced SMG", "MP5", "Hunting Rifle", "Military Sniper", "Random"};

    char label[64];
    for (int i = 0; i < sizeof(ids); i++)
    {
        Format(label, sizeof(label), "%s%s", StrEqual(current, ids[i]) ? "[X] " : "", names[i]);
        menu.AddItem(ids[i], label);
    }

    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_KirinCrashTurretWeapon(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char id[32];
        menu.GetItem(item, id, sizeof(id));
        bool ok = KirinCrashTurret_SetWeaponType(id);
        CPrintToChat(client, "{olive}[Kirin Crash Turret]{default} Weapon: %s", ok ? "{lightgreen}UPDATED" : "{yellow}WAITING");
        Menu_KirinCrashTurretWeapon(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_KirinCrashTurret(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_KirinCrashTurretAmmoType(int client)
{
    Menu menu = new Menu(Handler_KirinCrashTurretAmmoType);
    menu.SetTitle("== Kirin Crash Turret - Ammo Type ==\nApplies to your placed turrets");
    menu.AddItem("default", "Default");
    menu.AddItem("explosive", "Explosive");
    menu.AddItem("fire", "Fire");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_KirinCrashTurretAmmoType(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char id[24];
        menu.GetItem(item, id, sizeof(id));
        FakeClientCommand(client, "say !kctammo %s", id);
        Menu_KirinCrashTurretAmmoType(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_KirinCrashTurret(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

// Cinematic Camera integration removed.

void Menu_KirinCrashSelfie(int client)
{
    Menu menu = new Menu(Handler_KirinCrashSelfie);
    menu.SetTitle("== Selfie Camera ==");
    menu.AddItem("toggle", "Selfie Camera ON / OFF");
    menu.AddItem("d0", "Distance 0");
    menu.AddItem("d10", "Distance 10");
    menu.AddItem("d25", "Distance 25");
    menu.AddItem("d40", "Distance 40");
    menu.AddItem("d60", "Distance 60");
    menu.AddItem("d80", "Distance 80");
    menu.AddItem("d100", "Distance 100");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_KirinCrashSelfie(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));
        if (StrEqual(info, "toggle")) FakeClientCommand(client, "say !sc");
        else if (StrEqual(info, "d0")) FakeClientCommand(client, "say !sc_dist 0");
        else if (StrEqual(info, "d10")) FakeClientCommand(client, "say !sc_dist 10");
        else if (StrEqual(info, "d25")) FakeClientCommand(client, "say !sc_dist 25");
        else if (StrEqual(info, "d40")) FakeClientCommand(client, "say !sc_dist 40");
        else if (StrEqual(info, "d60")) FakeClientCommand(client, "say !sc_dist 60");
        else if (StrEqual(info, "d80")) FakeClientCommand(client, "say !sc_dist 80");
        else if (StrEqual(info, "d100")) FakeClientCommand(client, "say !sc_dist 100");
        Menu_KirinCrashSelfie(client);
    }
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
        Menu_KirinCrash(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}
