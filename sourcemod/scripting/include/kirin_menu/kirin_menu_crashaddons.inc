#if defined _kirin_menu_crashaddons_included
    #endinput
#endif
#define _kirin_menu_crashaddons_included

#pragma semicolon 1
#pragma newdecls required

// -----------------------------------------------------------------------------
// KIRIN CRASH BUNDLE ADD-ONS
// Kurochama Turret bridge (menu disabled), isolated Kirin Crash Turret, World Items and Selfie Camera controls.
// Gameplay remains inside each VScript. Kirin Menu is only the frontend.
// -----------------------------------------------------------------------------


char g_sKirinTurretEditFamily[MAXPLAYERS + 1][16];
char g_sKirinTurretEditKey[MAXPLAYERS + 1][24];

bool KirinCrashAddon_FilePresent(const char[] path)
{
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
    char result[64];
    if (!RSCP_QueryScript(
            0,
            "if((\"KirinCrashTurret_SetEnabled\" in getroottable())&&(\"KirinCrashTurret_GetEnabled\" in getroottable())&&(\"KirinCrashTurret_SetWeaponType\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_kct_ready\");",
            result,
            sizeof(result)
        ))
    {
        return false;
    }
    return StrEqual(result, "kirin_kct_ready", false);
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

bool KirinWCI_RuntimeReady()
{
    char result[64];
    if (!RSCP_QueryScript(
            0,
            "if((\"KirinWCI_SetEnabled\" in getroottable())&&(\"KirinWCI_GetEnabled\" in getroottable()))self.__KeyValueFromString(\"targetname\",\"kirin_wci_ready\");",
            result,
            sizeof(result)
        ))
    {
        return false;
    }
    return StrEqual(result, "kirin_wci_ready", false);
}

bool KirinWCI_GetEnabled()
{
    char result[64];
    if (!RSCP_QueryScript(
            0,
            "if((\"KirinWCI_GetEnabled\" in getroottable()))self.__KeyValueFromString(\"targetname\",::KirinWCI_GetEnabled()?\"kirin_wci_on\":\"kirin_wci_off\");",
            result,
            sizeof(result)
        ))
    {
        return false;
    }
    return StrEqual(result, "kirin_wci_on", false);
}

bool KirinWCI_SetEnabled(bool enabled)
{
    char code[480];
    char result[64];
    Format(
        code,
        sizeof(code),
        "if((\"KirinWCI_SetEnabled\" in getroottable())){local v=::KirinWCI_SetEnabled(%s);self.__KeyValueFromString(\"targetname\",v?\"kirin_wci_on\":\"kirin_wci_off\");}",
        enabled ? "true" : "false"
    );
    if (!RSCP_QueryScript(0, code, result, sizeof(result)))
        return false;
    return StrEqual(result, enabled ? "kirin_wci_on" : "kirin_wci_off", false);
}

void KirinCrash_PrintAddonStatus(int client)
{
    bool kuroFiles = KirinKuroTurret_FilesPresent();
    bool kuroBridge = KirinKuroTurret_RuntimeReady();
    bool kctFile = KirinCrashAddon_FilePresent(KIRIN_CRASH_TURRET_SCRIPT);
    bool kctBridge = KirinCrashTurret_RuntimeReady();
    bool wciFile = KirinCrashAddon_FilePresent(KIRIN_CRASH_WCI_SCRIPT);
    bool wciBridge = KirinWCI_RuntimeReady();
    bool selfie = KirinCrashAddon_FilePresent(KIRIN_CRASH_SELFIE_SCRIPT);

    CPrintToChat(client, "{olive}[Kirin Crash]{default} Kuro Turret: %s | Bridge:%s",
        kuroFiles ? "{lightgreen}FOUND" : "{red}MISSING",
        kuroBridge ? "{lightgreen}READY" : "{yellow}WAIT");
    CPrintToChat(client, "{olive}[Kirin Crash]{default} Crash Turret: %s | Bridge:%s",
        kctFile ? "{lightgreen}FOUND" : "{red}MISSING",
        kctBridge ? "{lightgreen}READY" : "{yellow}WAIT");
    CPrintToChat(client, "{olive}[Kirin Crash]{default} WCI: %s | Bridge:%s | Selfie:%s",
        wciFile ? "{lightgreen}FOUND" : "{red}MISSING",
        wciBridge ? "{lightgreen}READY" : "{yellow}WAIT",
        selfie ? "{lightgreen}FOUND" : "{red}MISSING");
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_KirinCrashTurret(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void Menu_KirinCrashWCI(int client)
{
    bool ready = KirinWCI_RuntimeReady();
    bool enabled = ready && KirinWCI_GetEnabled();

    Menu menu = new Menu(Handler_KirinCrashWCI);
    menu.SetTitle("== World Items / WCI ==\nMaster:%s | Bridge:%s", enabled ? "ON" : "OFF", ready ? "READY" : "WAIT");

    char label[80];
    Format(label, sizeof(label), "Master: [%s]", enabled ? "ON" : "OFF");
    menu.AddItem("master", label, ready ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("drop", "Drop Current World Item", enabled ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    menu.AddItem("status", "Check Integration");
    menu.ExitBackButton = true;
    DisplayMenuRemembered(client, menu);
}

public int Handler_KirinCrashWCI(Menu menu, MenuAction action, int client, int item)
{
    if (action == MenuAction_Select)
    {
        RememberMenuPage(client, menu, item);
        char info[24];
        menu.GetItem(item, info, sizeof(info));

        if (StrEqual(info, "master"))
        {
            bool next = !KirinWCI_GetEnabled();
            bool ok = KirinWCI_SetEnabled(next);
            CPrintToChat(client, "{olive}[WCI]{default} Master: %s",
                ok && next ? "{lightgreen}ON" : (!next && ok ? "{red}OFF" : "{yellow}FAILED"));
        }
        else if (StrEqual(info, "drop"))
            FakeClientCommand(client, "say !drop");
        else if (StrEqual(info, "status"))
            KirinCrash_PrintAddonStatus(client);

        Menu_KirinCrashWCI(client);
    }
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_KirinCrash(client);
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
    else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
        Menu_KirinCrash(client);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}
