IncludeScript( "adrenaline" )
IncludeScript( "bilebomb" )
IncludeScript( "chainsaw" )
IncludeScript( "defib" )
IncludeScript( "devlosglm60fix" )
IncludeScript( "falldmg" )
IncludeScript( "flashlight" )
IncludeScript( "glauncher" )
IncludeScript( "incap" )
IncludeScript( "maxammo" )
IncludeScript( "medkit" )
IncludeScript( "molotov" )
IncludeScript( "pain pills" )
IncludeScript( "pipebomb" )
IncludeScript( "shoves" )
IncludeScript( "upgrades" )
IncludeScript( "cvar/barrel" )
IncludeScript( "cvar/smoker" )
IncludeScript( "cvar/boomer" )
IncludeScript( "cvar/hunter" )
IncludeScript( "cvar/charger" )
IncludeScript( "cvar/spitter" )
IncludeScript( "cvar/jockey" )
IncludeScript( "cvar/tank" )
IncludeScript( "cvar/witch" )
IncludeScript( "cvar/setting" )
IncludeScript( "cvar/common" )
IncludeScript( "cvar/limit" )
IncludeScript( "cvar/fallen" )
IncludeScript( "cvar/versus" )
IncludeScript( "cvar/survival" )
IncludeScript( "cvar/scavenge" )
IncludeScript( "cvar/minigun" )
IncludeScript( "cvar/turret" )
IncludeScript( "cvar/alarmcar" )
IncludeScript( "cvar/ghost" )
IncludeScript( "cvar/density" )
IncludeScript( "glow/itemg" )
IncludeScript( "glow/survivor" )
IncludeScript( "glow/special" )
IncludeScript( "glow/shealth" )
IncludeScript("restore_checkpoint/restore_checkpoint");
IncludeScript( "restarea" )

DirectorOptions.ZombieDiscardRange <- 6000000
DirectorOptions.ShouldIgnoreClearStateForSpawn <- 1
DirectorOptions.ShouldAllowMobsWithTank <- 1
DirectorOptions.ShouldAllowSpecialsWithTank <- 1

Msg("Melee Spawn Randomizer Mod Is Applied!\n");

function ResetMeleeSpawns() {
    local currentEnt = null;
    local spawnEntities = [];

    while (currentEnt = Entities.Next(currentEnt)) {
        if (currentEnt != null && currentEnt.IsValid()) {
            if (currentEnt.GetClassname() == "weapon_melee_spawn") {
                spawnEntities.push(currentEnt);
                DoEntFire("!self", "kill", "", 0.0, currentEnt, currentEnt);
            }
        }
    }

    for (local idx = 0; idx < spawnEntities.len(); idx++) {
        local original = spawnEntities[idx];
        local spawnPos = original.GetOrigin();
        local spawnAng = original.GetAngles();
        CreateMeleeSpawn(original, spawnPos, spawnAng);
    }
}

function CreateMeleeSpawn(ent, pos, ang) {
	local spawnFlags = NetProps.GetPropInt(ent, "m_spawnflags");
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
    ResetMeleeSpawns();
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

        local tempEnt = null;
        local weaponList = [];

        while (tempEnt = Entities.Next(tempEnt))
        {
            if (tempEnt != null && tempEnt.IsValid())
            {
                local entClassname = tempEnt.GetClassname();
                if (entClassname == "weapon_spawn" || (entClassname in this.WeaponsList))
                {
                    weaponList.push(tempEnt);
                }
            }
        }

        local index = 0;
        local maxIndex = weaponList.len();
        while (index < maxIndex)
        {
            tempEnt = weaponList[index];
            local pos = tempEnt.GetOrigin();
            local rot = tempEnt.GetAngles();

            DoEntFire("!self", "kill", "", 0.0, tempEnt, tempEnt);
            this.WeaponSpawn(tempEnt, pos, rot);
            index += 1;
        }
    },

    function WeaponSpawn(ent, Position, Rotation)
    {
        local weaponClass = this.GetRandomWeaponString();
        local spawnFlags = NetProps.GetPropInt(ent, "m_spawnflags");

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
        this.SetWeapons();
    }
};

__CollectEventCallbacks(RandomWeapons, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);

ChCh_GasPourTrap <-
{
    Settings = {
        FireDuration = Convars.GetFloat("inferno_flame_lifetime"),
        TotalGasUses = 3,
        FlameDamage = 10,
    }

    function OnGameEvent_round_start( params )
    {
        local puddlethinker = SpawnEntityFromTable("info_target", {targetname = "ChCh_GasPourThinker"} )
        if( puddlethinker.ValidateScriptScope() )
        {
        	puddlethinker.GetScriptScope()["Think"] <- function()
        	{
        		DirectorScript.ChCh_GasPourTrap.Thinkorz()
                return 0.2
        	}
        	AddThinkToEnt(puddlethinker, "Think")
        }
    }

    function OnGameEvent_bullet_impact( params )
    {
    	if("userid" in params)
        {
            if(params.userid)
            {
                local player = GetPlayerFromUserID(params.userid)
                local spothit = Vector(params.x, params.y, params.z)

                FindPuddlesToAlight(spothit, 192)
            }
        }
    }

    function Thinkorz()
    {
        for (local foire; foire = Entities.FindByClassname(foire, "env_fire"); )
        {
            FindPuddlesToAlight(foire.GetOrigin(), 192)
        }

        for (local de_inferno; de_inferno = Entities.FindByClassname(de_inferno, "inferno"); )
        {
            FindPuddlesToAlight(de_inferno.GetOrigin(), 300)
        }

        for (local puddles; puddles = Entities.FindByName(puddles, "ChCh_GasPuddle"); )
        {
            local flame = GetVariableFrom(puddles, "ChCh_GasPour_Flame")
            if(flame != null)
            {
                if(Time() - GetVariableFrom(puddles, "ChCh_GasPour_AlightTime") >= Settings.FireDuration)
                {
                    flame.Kill()
                    puddles.Kill()
                    GetVariableFrom(puddles, "ChCh_GasPour_FlameTrigger").Kill()
                    GetVariableFrom(puddles, "ChCh_GasPour_FlameSound").Kill()
                }
            }
        }

        for (local player; player = Entities.FindByClassname(player, "player"); )
        {
            if(player.IsSurvivor() && NetProps.GetPropInt(player, "m_lifeState") == 0 && !IsPlayerABot(player))
            {
                local wep = player.GetActiveWeapon()
                if(wep)
                {
                    if(wep.GetClassname() == "weapon_gascan")
                    {
                        //printl(player.GetButtonMask())
                        if(!player.IsIncapacitated() && !player.IsDominatedBySpecialInfected() && (player.GetButtonMask() == (player.GetButtonMask() | 8192)) && GetVariableFrom(player, "ChCh_GasPouring") != 1)
                        {
                            EnactPourStart(player)
                        }
                    }
                }
            }
        }
    }

    function EnactPourStart(player)
    {
		NetProps.SetPropIntArray(player, "m_NetGestureSequence", player.LookupSequence("ACT_TERROR_USE_GAS_CAN"), 6);
	    NetProps.SetPropIntArray(player, "m_NetGestureActivity", player.LookupActivity("ACT_TERROR_USE_GAS_CAN"), 6);
	    NetProps.SetPropFloatArray(player, "m_NetGestureStartTime", Time(), 6);

        SetVariableOn(player, "ChCh_GasPouring", 1)

        local timetoworkit = player.IsAdrenalineActive() == 0 ? Convars.GetFloat("gas_can_use_duration") : Convars.GetFloat("gas_can_use_duration") * Convars.GetFloat("adrenaline_backpack_speedup")

        NetProps.SetPropFloat(player, "m_TimeForceExternalView", Time() + timetoworkit)
        NetProps.SetPropInt(player, "m_fFlags", NetProps.GetPropInt(player, "m_fFlags") | (1 << 5))
        EmitSoundOn("Player.UsingGasCan", player)

        EntFire("worldspawn", "runscriptcode", "DirectorScript.ChCh_GasPourTrap.FinishUpPour(GetPlayerFromUserID(" + player.GetPlayerUserId() + "))", timetoworkit, null)
    }

    function FinishUpPour(player)
    {
        local gas = player.GetActiveWeapon()
        SetVariableOn(gas, "ChCh_GasUses", GetVariableFromGas(gas, "ChCh_GasUses") + 1)

        if(GetVariableFromGas(gas, "ChCh_GasUses") >= Settings.TotalGasUses)
        {
            local gaspour = Entities.FindByClassname(null, "point_prop_use_target")
            if(NetProps.GetPropInt(gaspour, "m_spawnflags") != 1)
            {
                gas.Kill()
            }
        }

        StopSoundOn("Player.UsingGasCan", player)
        EmitSoundOn("Player.UsingGasCanStop", player)

        SpawnPuddle(player)
        NetProps.SetPropInt(player, "m_fFlags", NetProps.GetPropInt(player, "m_fFlags") & ~(1 << 5))
        SetVariableOn(player, "ChCh_GasPouring", 0)
    }

    function SpawnPuddle(player)
    {
        SpawnEntityFromTable("prop_dynamic", { origin = player.GetOrigin(), angles = "0 " + RandomInt(0,360) + " 0", model = "models/effects/urban_puddle_model03a.mdl", fademindist = -1, fademaxdist = 0, solid = 0, disableshadows = 1, rendercolor = "0 0 0", targetname = "ChCh_GasPuddle" })
    }

    function FindPuddlesToAlight(spot, range)
    {
        for (local puddle; puddle = Entities.FindByClassnameWithin(puddle, "prop_dynamic", spot, range); )
        {
            if(puddle.GetName() == "ChCh_GasPuddle")
            {
                if(GetVariableFrom(puddle, "ChCh_GasPour_Flame") == null)
                {
                    AlightPuddle(puddle)
                }
            }
        }
    }

    function AlightPuddle(puddle)
    {
        //local fireahhh = SpawnEntityFromTable("env_fire", { origin = puddle.GetOrigin(), angles = "0 " + RandomInt(0,360) + " 0", damagescale = 1, fireattack = 2, firesize = 192, health = 30, ignitionpoint = 32, spawnflags = 133 })
        local fireparticle = SpawnEntityFromTable("info_particle_system", { origin = puddle.GetOrigin(), angles = "0 " + RandomInt(0,360) + " 0", effect_name = "fire_large_01", start_active = 1 })
        local firetrigger = SpawnEntityFromTable("script_trigger_hurt", { origin = puddle.GetOrigin() + Vector(0, 48, 0), angles = "0 0 0", extent = "82 82 48", damage = Settings.FlameDamage, damagetype = 8, spawnflags = 75 })
        local firesound = SpawnEntityFromTable("ambient_generic", { origin = puddle.GetOrigin(), spawnflags = 1, message = "c1m1.Fireloop0" + RandomInt(1,3).tostring(), radius = 10000, pitch = "100", pitchstart = "100", health = 10  } )
        SetVariableOn(puddle, "ChCh_GasPour_AlightTime", Time())
        SetVariableOn(puddle, "ChCh_GasPour_Flame", fireparticle)
        SetVariableOn(puddle, "ChCh_GasPour_FlameTrigger", firetrigger)
        SetVariableOn(puddle, "ChCh_GasPour_FlameSound", firesound)

        EmitSoundOn("Inferno.Fire.Ignite", puddle)
        //c1m1.Fireloop01 - 3
    }

    function SetVariableOn(whom, var, val)
    {
        if(whom.ValidateScriptScope())
        {
            if(var in whom.GetScriptScope())
            {
                if(whom.GetScriptScope()[var] != val)
                {
                    whom.GetScriptScope()[var] = val
                }
            }
            else
            {
                whom.GetScriptScope()[var] <- val
            }
        }
    }

    function GetVariableFrom(whom, var)
    {
        if(whom.ValidateScriptScope())
        {
            if(var in whom.GetScriptScope())
            {
                return whom.GetScriptScope()[var]
            }
            else
            {
                return null
            }
        }
    }

    function GetVariableFromGas(whom, var)
    {
        if(whom.ValidateScriptScope())
        {
            if(var in whom.GetScriptScope())
            {
                return whom.GetScriptScope()[var]
            }
            else
            {
                return 0
            }
        }
    }

    function ParseSettings()
    {
        local SettingsFileName = "kirin weapon/pour_gas_traps/Settings.cfg"
        local file = FileToString(SettingsFileName)
    
        local tData;
        local function SerializeSettings() {
            local sData = "{"
            foreach (key, val in Settings) {
                if (type(val) == "string") {
                    val = "\"" + val + "\""
                } else if (type(val) == "array") {
                    local newValue = "["
                    for (local i = 0; i < val.len(); i++) {
                        if (type(val[i]) == "string") {
                            newValue += "\"" + val[i] + "\""
                        } else {
                            newValue += val[i].tostring()
                        }
                        if (i < val.len() - 1) {
                            newValue += ", "
                        }
                    }
                    newValue += "]"
                    val = newValue
                }
                sData += "\n\t" + key + " = " + val
            }
            sData += "\n}"
            StringToFile(SettingsFileName, sData)
        }
        if (tData = file){
            try {
                tData = compilestring("return " + tData)()
                local hasMissingKey = false
                foreach (key, val in Settings){
                    if (key in tData){
                        Settings[key] = tData[key]
                    }
                    else if (!hasMissingKey){
                        hasMissingKey = true 
                    }
                }
                if (hasMissingKey)
                { SerializeSettings() }
            }
            catch (error) {
                SerializeSettings()
            }
        }
        else{
            SerializeSettings();
        }
    }
}

__CollectGameEventCallbacks(ChCh_GasPourTrap);
ChCh_GasPourTrap.ParseSettings()
