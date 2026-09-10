// -----------------------------------------------------------------------------
// Kirin CnC Direct Launch Bridge v2
// -----------------------------------------------------------------------------
// Public API:
//   ::KirinCnCLaunch(player, weaponId)
//
// Return values are short status strings consumed by Kirin Menu. This keeps
// the external chat config data separate from the original weapon functions.
// -----------------------------------------------------------------------------

local KirinCnCRoot = getroottable();

if ("KirinCnCBridgeVersion" in KirinCnCRoot)
    KirinCnCRoot.KirinCnCBridgeVersion = 2;
else
    KirinCnCRoot.KirinCnCBridgeVersion <- 2;

// CnCWeapons is included from scriptedmode_addon.nut. Depending on how the
// active game mode was initialized, its members can live in g_ModeScript, the
// root table, or DirectorScript. Do not assume all members share one scope.
local KirinCnCFindScope = function(symbol)
{
    if (
        ("g_ModeScript" in KirinCnCRoot) &&
        KirinCnCRoot.g_ModeScript != null &&
        (symbol in KirinCnCRoot.g_ModeScript)
    )
    {
        return KirinCnCRoot.g_ModeScript;
    }

    if (symbol in KirinCnCRoot)
        return KirinCnCRoot;

    if (
        ("DirectorScript" in KirinCnCRoot) &&
        KirinCnCRoot.DirectorScript != null &&
        (symbol in KirinCnCRoot.DirectorScript)
    )
    {
        return KirinCnCRoot.DirectorScript;
    }

    return null;
};

local KirinCnCLaunchImpl = function(player, weaponId)
{
    if (player == null || !player.IsValid())
        return "invalid_player";

    if (player.GetClassname() != "player" || IsPlayerABot(player) || player.IsDead())
        return "invalid_player";

    local settingsScope = KirinCnCFindScope("ModSettingTable");

    if (settingsScope == null)
        return "not_ready_settings";

    local targetScope = KirinCnCFindScope("GetLookingLoc");

    if (targetScope == null)
        return "not_ready_target";

    local settings = settingsScope.ModSettingTable;

    if (settings.HostOnly > 0)
    {
        local manager = Entities.FindByClassname(null, "terror_player_manager");
        local owner = null;

        if (manager != null)
        {
            local index = 1;
            local size = NetProps.GetPropArraySize(manager, "m_listenServerHost");

            while (index < size)
            {
                if (NetProps.GetPropIntArray(manager, "m_listenServerHost", index))
                {
                    owner = PlayerInstanceFromIndex(index);
                    break;
                }

                index++;
            }
        }

        if (owner != null && player.GetEntityIndex() != owner.GetEntityIndex())
            return "host_only";
    }

    local cooldownScope = KirinCnCFindScope("Cooldown");

    if (cooldownScope == null)
    {
        KirinCnCRoot.Cooldown <- 0;
        cooldownScope = KirinCnCRoot;
    }

    if (cooldownScope.Cooldown > 0)
        return "cooldown_" + cooldownScope.Cooldown.tointeger();

    if (weaponId == null)
        return "invalid_weapon";

    local weapon = weaponId.tostring().tolower();
    local launchName = null;

    if (weapon == "vacuum_imploder")
    {
        if (settings.Vacuum_imploder_enable < 1)
            return "disabled";
        launchName = "VacuumImploderStrike";
    }
    else if (weapon == "ion_cannon")
    {
        if (settings.Ion_cannon_enable < 1)
            return "disabled";
        launchName = "CreateIonCannon";
    }
    else if (weapon == "scud_storm")
    {
        if (settings.Scud_storm_enable < 1)
            return "disabled";
        launchName = "ScudStormStrike";
    }
    else if (weapon == "cryoshot")
    {
        if (settings.Cryoshot_enable < 1)
            return "disabled";
        launchName = "Cryogeddon";
    }
    else if (weapon == "lightning_storm")
    {
        if (settings.Lightning_storm_enable < 1)
            return "disabled";
        launchName = "CreateLightningStorm";
    }
    else
    {
        return "invalid_weapon";
    }

    local launchScope = KirinCnCFindScope(launchName);

    if (launchScope == null)
        return "not_ready_launch";

    local location = targetScope.GetLookingLoc(player);

    if (location == null)
        return "no_target";

    launchScope[launchName](location);

    local cooldown = settings.Weapon_Cooldown;
    if (cooldown < 20)
        cooldown = 20;

    cooldownScope.Cooldown = cooldown;
    return "ok";
};

if ("KirinCnCLaunch" in KirinCnCRoot)
    KirinCnCRoot.KirinCnCLaunch = KirinCnCLaunchImpl;
else
    KirinCnCRoot.KirinCnCLaunch <- KirinCnCLaunchImpl;
