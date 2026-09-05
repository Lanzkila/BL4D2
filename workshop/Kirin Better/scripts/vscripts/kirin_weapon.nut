// ============================================================================
// Kirin Weapon standalone module
// Extracted from director_base_addon.nut
// Contains: Melee Spawn Randomizer, RandomWeapons
// ============================================================================

Msg("Melee Spawn Randomizer Mod Is Applied!\n");

function ResetMeleeSpawns() {
    local currentEnt = null;
    local spawnEntities = [];

    // Snapshot first. Never read origin/angles from an entity after it was killed.
    while (currentEnt = Entities.Next(currentEnt)) {
        if (currentEnt == null || !currentEnt.IsValid())
            continue;

        if (currentEnt.GetClassname() == "weapon_melee_spawn") {
            try {
                spawnEntities.push({
                    ent = currentEnt,
                    pos = currentEnt.GetOrigin(),
                    ang = currentEnt.GetAngles(),
                    spawnFlags = NetProps.GetPropInt(currentEnt, "m_spawnflags")
                });
            }
            catch (error) {
                printl("[Kirin Weapon] Skipped invalid melee spawn: " + error);
            }
        }
    }

    foreach (spawnData in spawnEntities) {
        if (spawnData.ent != null && spawnData.ent.IsValid())
            DoEntFire("!self", "kill", "", 0.0, spawnData.ent, spawnData.ent);

        CreateMeleeSpawn(spawnData.pos, spawnData.ang, spawnData.spawnFlags);
    }
}

function CreateMeleeSpawn(pos, ang, spawnFlags) {
	local flags = 2;
	if (spawnFlags & 1)
	{
		flags=flags|1
	}

    local entityDefinition = {
        name = "custom_melee_spawn",
        classname = "weapon_melee_spawn",
        count = 1,
        origin = pos,
        solid = 6,
        melee_weapon = "any",
        spawnflags = flags
    };

    local newEntity = g_ModeScript.CreateSingleSimpleEntityFromTable(entityDefinition);

    if (newEntity.GetModelName() == "models/weapons/melee/w_crowbar.mdl") {
        local randomValue = (rand() % 5);
        if (randomValue == 0) {
            DoEntFire("!self", "addoutput", "weaponskin 1", 0.1, newEntity, newEntity);
            DoEntFire("!self", "skin", "1", 0.1, newEntity, newEntity);
        }
    }

    newEntity.SetOrigin(pos);
    newEntity.SetAngles(ang);
}

function OnGameEvent_round_start(params) {
    EntFire("worldspawn", "RunScriptCode", "DirectorScript.ResetMeleeSpawns()", 0.05, null);
}

Msg("Weapons Randomizer Mod Is Applied!\n");

::RandomWeapons <- 
{
    WeaponsList =
    {
        weapon_hunting_rifle_spawn    = 1,
        weapon_sniper_military_spawn  = 1,
        weapon_sniper_scout_spawn     = 1,
        weapon_sniper_awp_spawn       = 1,
        weapon_rifle_spawn            = 1,
        weapon_rifle_ak47_spawn       = 1,
        weapon_rifle_desert_spawn     = 1,
        weapon_rifle_sg552_spawn      = 1,
        weapon_smg_spawn              = 1,
        weapon_smg_silenced_spawn     = 1,
        weapon_smg_mp5_spawn          = 1,
        weapon_pumpshotgun_spawn      = 1,
        weapon_shotgun_chrome_spawn   = 1,
        weapon_autoshotgun_spawn      = 1,
        weapon_shotgun_spas_spawn     = 1,
        weapon_grenade_launcher_spawn = 1,
        weapon_rifle_m60_spawn        = 1,
        weapon_pistol_spawn           = 1,
        weapon_pistol_magnum_spawn    = 1
    },

    WeaponListArray = [],

    function GenerateWeaponListArray()
    {
        this.WeaponListArray.clear();
        this.WeaponListArray.push("weapon_hunting_rifle");
        this.WeaponListArray.push("weapon_sniper_military");
        this.WeaponListArray.push("weapon_sniper_scout");
        this.WeaponListArray.push("weapon_sniper_awp");
        this.WeaponListArray.push("weapon_rifle");
        this.WeaponListArray.push("weapon_rifle_ak47");
        this.WeaponListArray.push("weapon_rifle_desert");
        this.WeaponListArray.push("weapon_rifle_sg552");
        this.WeaponListArray.push("weapon_smg");
        this.WeaponListArray.push("weapon_smg_silenced");
        this.WeaponListArray.push("weapon_smg_mp5");
        this.WeaponListArray.push("weapon_pumpshotgun");
        this.WeaponListArray.push("weapon_shotgun_chrome");
        this.WeaponListArray.push("weapon_autoshotgun");
        this.WeaponListArray.push("weapon_shotgun_spas");
        this.WeaponListArray.push("weapon_grenade_launcher");
        this.WeaponListArray.push("weapon_rifle_m60");
        this.WeaponListArray.push("weapon_pistol");
        this.WeaponListArray.push("weapon_pistol_magnum");
    },

    function GetRandomWeaponString()
    {
        local thisNum = this.getthisNumber(this.WeaponListArray.len());
        return this.WeaponListArray[thisNum];
    },

    function getthisNumber(max)
    {
        return (rand() % max);
    },

    function SetWeapons()
    {
        this.GenerateWeaponListArray();

        // Store values while the entity is valid. round_start may invalidate
        // weapon spawn handles before a later loop reaches GetAngles().
        local tempEnt = null;
        local weaponList = [];

        while (tempEnt = Entities.Next(tempEnt))
        {
            if (tempEnt == null || !tempEnt.IsValid())
                continue;

            local entClassname = tempEnt.GetClassname();
            if (entClassname != "weapon_spawn" && !(entClassname in this.WeaponsList))
                continue;

            try
            {
                weaponList.push({
                    ent = tempEnt,
                    pos = tempEnt.GetOrigin(),
                    rot = tempEnt.GetAngles(),
                    spawnFlags = NetProps.GetPropInt(tempEnt, "m_spawnflags")
                });
            }
            catch (error)
            {
                printl("[Kirin Weapon] Skipped invalid weapon spawn: " + error);
            }
        }

        foreach (weaponData in weaponList)
        {
            if (weaponData.ent != null && weaponData.ent.IsValid())
                DoEntFire("!self", "kill", "", 0.0, weaponData.ent, weaponData.ent);

            this.WeaponSpawn(weaponData.pos, weaponData.rot, weaponData.spawnFlags);
        }
    },

    function WeaponSpawn(Position, Rotation, spawnFlags)
    {
        local weaponClass = this.GetRandomWeaponString();

        local entTable =
        {
            name       = "custom_weapon_spawn",
            classname  = weaponClass + "_spawn",
            count      = 6,
            origin     = Position,
            solid      = 6,
            spawnflags = spawnFlags
        };

        local newEnt = g_ModeScript.CreateSingleSimpleEntityFromTable(entTable);
        newEnt.SetOrigin(Position);
        newEnt.SetAngles(Rotation);
    },

    function OnGameEvent_round_start(params)
    {
        EntFire("worldspawn", "RunScriptCode", "RandomWeapons.SetWeapons()", 0.10, null);
    }
};

__CollectEventCallbacks(RandomWeapons, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
