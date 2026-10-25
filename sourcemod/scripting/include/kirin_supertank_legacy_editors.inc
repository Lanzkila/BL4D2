#pragma semicolon 1
// Existing EMS editors retained with the new parent navigation and backups.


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
        "== %s Config ==\nApplies to future spawns",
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
        if (!STX_CanEdit(client)) { Menu_EvericeTankConfigDetail(client); return 0; }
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
            STX_Reload(client);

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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_EvericeTankActions(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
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
        if (!STX_CanEdit(client)) { Menu_EvericeGeneralConfig(client); return 0; }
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
            STX_Reload(client);

            CPrintToChat(
                client,
                "{olive}[Everice]{default} Config disimpan. Tetapan spawn digunakan untuk tank seterusnya."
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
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
        if (!STX_CanEdit(client)) { Menu_EvericeGeneralConfig(client); return 0; }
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
            STX_Reload(client);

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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        Menu_EvericeGeneralConfig(client);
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
    else if (action == MenuAction_Cancel && KirinMenu_IsParentReturn(item))
    {
        STX_MenuStatus(client);
    }
    else if (action == MenuAction_End)
    {
        delete menu;
    }

    return 0;
}
