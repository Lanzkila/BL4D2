DirectorOptions <- 
{
	BoomerLimit = 0
	ChargerLimit = 0
	JockeyLimit = 2
	HunterLimit = 0
	SmokerLimit = 0
	SpitterLimit = 0
	cm_TankLimit = 1
    cm_WitchLimit = 0
    cm_MaxSpecials = 2

    cm_AggressiveSpecials = false
    cm_SpecialRespawnInterval = 15
    SpecialInitialSpawnDelayMin = 10
    SpecialInitialSpawnDelayMax = 20
}

RochRevenge <-
{
    shouldusetier2s = 0
    weaponchoicetier1 = [
        "weapon_smg",
        "weapon_smg_silenced",
        "weapon_smg_mp5",
        "weapon_pumpshotgun",
        "weapon_shotgun_chrome",
        "weapon_pistol",
        "weapon_sniper_scout"]

    weaponchoicetier2 = [
        "weapon_pistol_magnum",
        "weapon_rifle",
        "weapon_rifle_ak47",
        "weapon_rifle_desert",
        "weapon_rifle_sg552",
        "weapon_hunting_rifle",
        "weapon_sniper_military",
        "weapon_sniper_awp",
        "weapon_shotgun_spas",
        "weapon_autoshotgun"]

    autofireres = [
                "weapon_smg",
                "weapon_smg_silenced",
                "weapon_smg_mp5",
                
                "weapon_rifle",
                "weapon_rifle_ak47",
                "weapon_rifle_desert",
                "weapon_rifle_sg552",
                //"weapon_rifle_m60",
    ]

    rochdamagemult = 0.04
    rochdamagemultoptions = [0.04, 0.08, 0.12, 0.17]
    rochrange = 750

    jockeySounds = [
        "JockeyZombie.Voice",
        "JockeyZombie.Growl",
        "JockeyZombie.Pain",
        "JockeyZombie.PainShort",
        "JockeyZombie.Death",
        "JockeyZombie.Alert",
        "JockeyZombie.Warn",
        "JockeyZombie.Recognize",
        //"JockeyZombie.Pounce",
        //"JockeyZombie.Ride",
    ]

    tankSounds = [
        //"HulkZombie.Voice",
        "HulkZombie.Breathe",
        "HulkZombie.Growl",
        "HulkZombie.Yell",
        "HulkZombie.Attack",
        "HulkZombie.StartLedgeClimb",
        "HulkZombie.Die",
        "HulkZombie.Pain",
        "HulkZombie.PainFire",
    ]

    roDeathSounds = [
        "Producer_DeathScream01",
        "Producer_DeathScream02",
        "Producer_IncapacitatedInitial01",
        "Producer_IncapacitatedInitial02",
        "Producer_IncapacitatedInitial03",
        "Producer_IncapacitatedInitial04",
        "Producer_IncapacitatedInjury01",
        "Producer_IncapacitatedInjury02",
        //"Producer_IncapacitatedInjury03",
        "Producer_IncapacitatedInjury04",
        "Producer_TankPound04",
        "Producer_GrabbedByCharger04",
        "Producer_GrabbedByCharger05",
        "Producer_GrabbedByCharger06",
        //"Producer_GrabbedByCharger07",
        "Producer_GrabbedByCharger08",
        "Producer_GrabbedBySmoker02",
        "Producer_GrabbedBySmoker02a",
        "Producer_GrabbedBySmoker02b",
        "Producer_GrabbedBySmoker02c",
        "Producer_GrabbedBySmoker02d",
        "Producer_GrabbedBySmoker02e",
    ]

    function OnGameEvent_round_start( params )
    {
        local ModelCaches = [
            "models/survivors/survivor_producer.mdl",
            "models/survivors/survivor_teenangst.mdl",
        ]
        foreach(dingle in ModelCaches)
        {
            if(!IsModelPrecached(dingle))
            {
                PrecacheModel(dingle)
            }
        }

        rochdamagemult = rochdamagemultoptions[GetDifficulty()]

        local sliced = ""
        if(Director.GetMapName().len() > 4)
        {
            sliced = Director.GetMapName().slice(0,5)
        }
        if(Director.GetMapNumber() > 1 || sliced == "c6m2_" || sliced == "c7m2_" || sliced == "c9m2_" || sliced == "c14m2")
        {
            shouldusetier2s = 1
        }

        //if(Director.GetMapNumber() < 2)
        //{
        //    weaponchoice = [
        //        "weapon_smg",
        //        "weapon_smg_silenced",
        //        "weapon_smg_mp5",
        //        "weapon_pumpshotgun",
        //        "weapon_shotgun_chrome",
        //        "weapon_pistol",
        //        "weapon_sniper_scout"]
        //}
        //else
        //{
        //    weaponchoice = [
        //        //"weapon_smg",
        //        //"weapon_smg_silenced",
        //        //"weapon_smg_mp5",
        //        //"weapon_pumpshotgun",
        //        //"weapon_shotgun_chrome",
        //        //"weapon_pistol",
        //        "weapon_pistol_magnum",
        //        //"weapon_sniper_scout",
        //        
        //        "weapon_rifle",
        //        "weapon_rifle_ak47",
        //        "weapon_rifle_desert",
        //        "weapon_rifle_sg552",
        //        "weapon_hunting_rifle",
        //        "weapon_sniper_military",
        //        "weapon_sniper_awp",
        //        "weapon_shotgun_spas",
        //        "weapon_autoshotgun"]
        //}

        local rorevthinker = SpawnEntityFromTable("info_target", {targetname = "ChCh_RR_Thinker"} )
        if( rorevthinker.ValidateScriptScope() )
        {
        	rorevthinker.GetScriptScope()["Think"] <- function()
        	{
        		g_ModeScript.RochRevenge.Thinkorz()
                return 0.2
        	}
        	AddThinkToEnt(rorevthinker, "Think")
        }

        local wepchecker = SpawnEntityFromTable("info_target", {targetname = "ChCh_RR_WepThinker"} )
        if( wepchecker.ValidateScriptScope() )
        {
        	wepchecker.GetScriptScope()["Think"] <- function()
        	{
        		g_ModeScript.RochRevenge.WepThinkorz()
                return 3
        	}
        	AddThinkToEnt(wepchecker, "Think")
        }

        local jockeystfuthinker = SpawnEntityFromTable("info_target", {targetname = "ChCh_RR_SoundThinker"} )
        if( jockeystfuthinker.ValidateScriptScope() )
        {
        	jockeystfuthinker.GetScriptScope()["Think"] <- function()
        	{
                //for reasons i could not fathom, on map transition this specific function gives an error saying that "RochRevenge" does not exist
                //the script then continues as normal
                //why this instance of RochRevenge is said to not exist while the 2 before it are just fine i wish i knew
        		g_ModeScript.RochRevenge.JockeyShuterUpperer()
                return 0.01
        	}
        	AddThinkToEnt(jockeystfuthinker, "Think")
        }

        for (local spawn; spawn = Entities.FindByClassname(spawn, "info_survivor_position"); )
        {
            local name = NetProps.GetPropString(spawn, "m_iszSurvivorName").tolower()
            if(name == "rochelle" || name == "producer")
            {
                SpawnEntityFromTable("info_survivor_position", { origin = spawn.GetOrigin(), angles = spawn.GetAngles().ToKVString(), Order = NetProps.GetPropInt(spawn, "m_order"), SurvivorIntroSequence = NetProps.GetPropString(spawn, "m_iszSurvivorIntroSequence"), HideWeapons = NetProps.GetPropInt(spawn, "m_bHideWeapons"), SurvivorName = "Zoey" })
            }
            else if(Director.GetMapName().slice(0,3) == "c6m" && (spawn.GetName().tolower().find("zoey") != null || (name == "zoey" || name == "teengirl" || name == "teenangst")))
            {
                spawn.Kill()
            }
        }

        for (local zoey; zoey = Entities.FindByClassname(zoey, "info_l4d1_survivor_spawn"); )
        {
            if(NetProps.GetPropInt(zoey, "m_character") == 5)
            {
                zoey.Kill()
            }
        }

        if(Director.GetMapName().find("c7m1") != null)
        {
            EntFire("tank_touch_test", "Kill", "", 0, null)
            EntFire("tankdoorout_button", "Unlock", "", 1, null)
        }
    }

    function OnGameEvent_difficulty_changed( params )
    {
        rochdamagemult = rochdamagemultoptions[params.newDifficulty]
    }

    function OnGameEvent_player_spawn( params )
    {
    	if("userid" in params)
        {
            if(params.userid)
            {
                local player = GetPlayerFromUserID(params.userid)

                if(player.GetZombieType() == 5)
                {
                    player.SetModel("models/survivors/survivor_producer.mdl")
                    player.SetMaxHealth(100)
                    player.SetHealth(100)
                    player.SetContext("who", "producer", -1)
                    DisableButton(player, 2048)
                    DisableAbilityFor(player)

                    StopSoundOn("JockeyZombie.Alert", player)

                    local weptouse = ""

                    if(shouldusetier2s == 1 && RandomInt(0,4) < 4)
                    {
                        weptouse = weaponchoicetier2[RandomInt(0, weaponchoicetier2.len()-1)]
                    }
                    else
                    {
                        weptouse = weaponchoicetier1[RandomInt(0, weaponchoicetier1.len()-1)]
                    }

                    SetCustomNameFor(player, GetNameFromWep(weptouse) + " Rochelle")

                    ConvertToRochWithWep(player,weptouse)
                }
                else if(player.GetZombieType() == 8)
                {
                    player.SetContext("who", "producer", -1)
                    DisableButton(player, 2048)
                    DisableAbilityFor(player)
                    player.SetModel("models/survivors/survivor_producer.mdl")

                    local tanktype = RandomInt(0,1)
                    switch(tanktype)
                    {
                        case 0:
                            SetCustomNameFor(player, "Chainsaw Rochelle")
                            player.SetMaxHealth(1600 + (600 * GetDifficulty()))
                            player.SetHealth(1600 + (600 * GetDifficulty()))
                            NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
        
                            ConvertToRochWithWep(player, "weapon_chainsaw")
                            break
                        case 1:
                            SetCustomNameFor(player, "M60 Rochelle")
                            player.SetMaxHealth(1220 + (240 * GetDifficulty()))
                            player.SetHealth(1220 + (240 * GetDifficulty()))
                            NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
        
                            ConvertToRochWithWep(player, "weapon_rifle_m60")
                            break
                        //case 2:
                        //    SetCustomNameFor(player, "Grenade Launcher Rochelle")
                        //    player.SetMaxHealth(800 + (250 * GetDifficulty()))
                        //    player.SetHealth(800 + (250 * GetDifficulty()))
        
                        //    ConvertToRochWithWep(player, "weapon_grenade_launcher")
                        //    break
                    }

                    //NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") | 1)
                }
                else if(player.IsSurvivor())
                {
                    if(player.GetModelName() == "models/survivors/survivor_producer.mdl")
                    {
	                    EntFire("worldspawn", "RunScriptCode", "g_ModeScript.RochRevenge.ConvertToZoey(GetPlayerFromUserID(" + player.GetPlayerUserId() + "))", 0.1, null)
                    }
                }
            }
        }
    }

    function OnGameEvent_player_death( params )
    {
    	if("userid" in params && "attacker" in params)
        {
            if(params.userid && params.attacker)
            {
                local player = GetPlayerFromUserID(params.userid)
                local attacker = GetPlayerFromUserID(params.attacker)

                if((player.GetZombieType() == 5 || player.GetZombieType() == 8) && attacker.IsSurvivor())
                {
                    local queuetarget = SpawnEntityFromTable("info_target", {spawnflags = 2, origin = player.GetOrigin()} )
                    //QueueSpeak(queuetarget, "ChCh_RR_Death", 0, "")
                    EntFire("worldspawn", "Runscriptcode", "EntIndexToHScript(" + queuetarget.GetEntityIndex() + ").Kill()", 5, null)
                    EmitSoundOn(roDeathSounds[RandomInt(0,roDeathSounds.len()-1)], queuetarget)

                    local fakewep = GetVariableFrom(player, "ChCh_RR_FakeWeapon")

                    if(fakewep)
                    {
                        EntIndexToHScript(fakewep).Kill()
                    }
                }
                else if(player.IsSurvivor())
                {
                    if(attacker.GetZombieType() == 5 || attacker.GetZombieType() == 8)
                    {
                        QueueSpeak(attacker, "ChCh_RR_Hurrah", 0, "")
                    }
                }
            }
        }
    }

    function OnGameEvent_player_incapacitated( params )
    {
    	if("attacker" in params)
        {
            if(params.attacker)
            {
                local attackchelle = GetPlayerFromUserID(params.attacker)

                if(attackchelle.GetZombieType() == 5 || attackchelle.GetZombieType() == 8)
                {
                    QueueSpeak(attackchelle, "ChCh_RR_Hurrah", 0, "")
                }
            }
        }
    }

    function OnGameEvent_player_hurt( params )
    {
    	if("userid" in params)
        {
            if(params.userid)
            {
                local player = GetPlayerFromUserID(params.userid)

                if(player.GetZombieType() == 5 || player.GetZombieType() == 8)
                {
                    QueueSpeak(player, "ChCh_RR_Pain", 0, "")
                }
            }
        }
    }


    function OnGameEvent_weapon_reload( params )
    {
    	if("userid" in params)
        {
            if(params.userid)
            {
                local player = GetPlayerFromUserID(params.userid)

                if(player.GetZombieType() == 5 || player.GetZombieType() == 8)
                {
                    QueueSpeak(player, "ChCh_RR_Reload", 0, "")
                }
            }
        }
    }

    function OnGameEvent_weapon_fire( params )
    {
    	if("userid" in params)
        {
            if(params.userid)
            {
                local player = GetPlayerFromUserID(params.userid)
                local wep = player.GetActiveWeapon()

                if(wep)
                {
                    if(!player.IsSurvivor())
                    {
                        switch(wep.GetClassname())
                        {
                            case "weapon_pistol":
                            case "weapon_pistol_magnum":
                                EnactAnim(player, "ACT_PRIMARYATTACK_PISTOL", 6)
                            case "weapon_smg":
                            case "weapon_smg_silenced":
                            case "weapon_smg_mp5":
                                EnactAnim(player, "ACT_PRIMARYATTACK_SMG", 6)
                            case "weapon_pumpshotgun":
                            case "weapon_shotgun_chrome":
                                EnactAnim(player, "ACT_PRIMARYATTACK_PUMPSHOTGUN", 6)
                            case "weapon_sniper_scout":
                            case "weapon_rifle":
                            case "weapon_rifle_ak47":
                            case "weapon_rifle_desert":
                            case "weapon_rifle_sg552":
                            case "weapon_hunting_rifle":
                            case "weapon_sniper_military":
                            case "weapon_sniper_awp":
                            case "weapon_rifle_m60":
                                EnactAnim(player, "ACT_PRIMARYATTACK_RIFLE", 6)
                            case "weapon_shotgun_spas":
                            case "weapon_autoshotgun":
                            case "weapon_grenade_launcher":
                                EnactAnim(player, "ACT_PRIMARYATTACK_XM1014", 6)
                        }
                    }
                }
            }
        }
    }

    function OnGameEvent_player_left_safe_area( params )
    {
        g_ModeScript.DirectorOptions.cm_AggressiveSpecials = true
    }

    function ConvertToRochWithWep(player, wep)
    {
        NetProps.SetPropInt(player, "m_iInitialTeamNum", 4)
        NetProps.SetPropInt(player, "m_iTeamNum", 4)

        local hands = player.GetActiveWeapon()
        if(hands)
        {
            hands.Kill()
        }

        local wep = SpawnEntityFromTable(wep, { origin = player.GetOrigin() })
        NetProps.SetPropIntArray(player, "m_iAmmo", -1, NetProps.GetPropInt(wep, "m_iPrimaryAmmoType"))
        DoEntFire("!caller", "Use", "", 0, player, wep)
        player.SwitchToItem(wep.GetClassname())

        if(wep.GetClassname() == "weapon_chainsaw" || wep.GetClassname() == "weapon_rifle_m60")
        {
            wep.SetClip1(9999)
        }

        EntFire("worldspawn", "RunScriptCode", "g_ModeScript.RochRevenge.ConvertToRochWithWepRound2(GetPlayerFromUserID(" + player.GetPlayerUserId() + "))", 0.1, null)
    }

    function ConvertToRochWithWepRound2(player)
    {
        NetProps.SetPropInt(player, "m_iInitialTeamNum", 3)
        NetProps.SetPropInt(player, "m_iTeamNum", 3)
        local activewep = player.GetActiveWeapon()
        NetProps.SetPropInt(activewep, "m_upgradeBitVec", 4)

        //for some reason both prop dynamic and prop physics refuse to actually bonemerge
        local fakewep = SpawnEntityFromTable("commentary_dummy", { targetname = "ChCh_RR_FakeWeapon", origin = player.GetOrigin(), model = GetWorldFromView(activewep.GetModelName()), solid = 0, disableshadows = 1, spawnflags = 8192 })
        NetProps.SetPropInt(fakewep, "m_fEffects", 1|128|512)
        NetProps.SetPropEntity(fakewep, "moveparent", player)

        SetVariableOn(player, "ChCh_RR_FakeWeapon", fakewep.GetEntityIndex())

        local wepclass = activewep.GetClassname()

        if(wepclass == "weapon_chainsaw")
        {
            QueueSpeak(player, "ChCh_RR_Spawn_Chainsaw", 0, "")
        }
        else if(wepclass == "weapon_rifle_m60")
        {
            QueueSpeak(player, "ChCh_RR_Spawn_M60", 0, "")
        }
        else
        {
            if(RandomInt(0,3) == 0)
            {
                QueueSpeak(player, GetSpawnLine(wepclass), 0, "")
            }
            else
            {
                QueueSpeak(player, "ChCh_RR_Spawn", 0, "")
            }
        }
    }

    function StartFiringForTime(player, toim)
    {
        if(GetVariableFrom(player, "ChCh_RR_StartedFiring") != 1 && !player.IsStaggering())
        {
            SetVariableOn(player, "ChCh_RR_StartedFiring", 1)
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") | 1) //enable
            //EntFire("worldspawn", "RunScriptCode", "NetProps.SetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\", NetProps.GetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\") & ~1)", toim, null)
            EntFire("worldspawn", "RunScriptCode", "g_ModeScript.RochRevenge.StopFiring(" + player.GetPlayerUserId() + ")", toim, null)
            QueueSpeak(player, "ChCh_RR_Attack", 0, "")
        }
    }

    function StopFiring(playerr)
    {
        local player = GetPlayerFromUserID(playerr)
        if(player)
        {
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") & ~1)
            SetVariableOn(player, "ChCh_RR_StartedFiring", 0)
        }
    }

    function StartFiringForTimeM60(player, toim)
    {
        if(GetVariableFrom(player, "ChCh_RR_StartedFiring") != 1 && !player.IsStaggering())
        {
            SetVariableOn(player, "ChCh_RR_StartedFiring", 1)
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") | 1) //enable
            //EntFire("worldspawn", "RunScriptCode", "NetProps.SetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\", NetProps.GetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\") & ~1)", toim, null)
            EntFire("worldspawn", "RunScriptCode", "g_ModeScript.RochRevenge.StartCrouchingM60(" + player.GetPlayerUserId() + ", 5)", toim, null)
            QueueSpeak(player, "ChCh_RR_Attack", 0, "")
        }
    }

    function StartCrouchingM60(playerr, toim)
    {
        local player = GetPlayerFromUserID(playerr)
        if(player)
        {
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") & ~1)
            NetProps.SetPropInt(player, "m_afButtonDisabled", NetProps.GetPropInt(player, "m_afButtonDisabled") | 1)
            QueueSpeak(player, "ChCh_RR_M60Stop", 0, "")
            EnactAnim(player, "ACT_RELOAD_M4", 6)
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") | 4)
            //NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.001)
            player.SetFriction(9999)
            QueueSpeak(player, "ChCh_RR_M60Go", toim - 1, "")
            EntFire("worldspawn", "RunScriptCode", "g_ModeScript.RochRevenge.StopFiringM60(" + player.GetPlayerUserId() + ")", toim, null)
        }
    }

    function StopFiringM60(playerr)
    {
        local player = GetPlayerFromUserID(playerr)
        if(player)
        {
            NetProps.SetPropInt(player, "m_afButtonDisabled", NetProps.GetPropInt(player, "m_afButtonDisabled") & ~1)
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") & ~4)
            NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
            player.SetFriction(1)
            SetVariableOn(player, "ChCh_RR_StartedFiring", 0)
        }
    }

    function WepThinkorz() //and door thinkorz :osaka:
    {
        for (local wep; wep = Entities.FindByName(wep, "ChCh_RR_FakeWeapon"); )
        {
            local parent = wep.GetMoveParent()

            if(parent)
            {
                if(NetProps.GetPropInt(parent, "m_lifeState") != 0)
                {
                    wep.Kill()
                }
            }
            else
            {
                wep.Kill()
            }
        }

        for (local player; player = Entities.FindByClassname(player, "player"); )
        {
            if(NetProps.GetPropInt(player, "m_lifeState") == 0)
            {
                if(player.GetZombieType() == 5 || player.GetZombieType() == 8)
                {
                    local traceTable =
                    {
                    	start = player.EyePosition(),
                    	end = player.EyePosition() + player.EyeAngles().Forward().Scale(64),
                        ignore = player,
                        mask = 1174421507
                    }
                    
                    if(TraceLine(traceTable))
                    {
                    	if(traceTable.hit)
                    	{
                    		if(traceTable.enthit.GetClassname() == "prop_door_rotating")
                            {
                                EntFire("!activator", "Close", "", 0, traceTable.enthit)
                            }
                        }
                    }
                }

                if(player.GetZombieType() == 8) //tank is stuck wawawa
                {
                    if(player.GetVelocity().Length() < 20)
                    {
                        local currentnav = NavMesh.GetNavArea(player.GetOrigin(), 256)
                        local nextnav = NavMesh.GetNavArea(player.EyePosition() + player.EyeAngles().Forward().Scale(128) + Vector(0,0,32), 256)
    
                        if(currentnav && nextnav)
                        {
                            local distbetween = nextnav.GetCenter().z - currentnav.GetCenter().z 
                            if(distbetween > 64)
                            {
                                player.ApplyAbsVelocityImpulse(Vector(0, 0, distbetween * 1.33))
                            }
                        }
                    }
                }
            }
        }
    }

    function Thinkorz()
    {
        for (local player; player = Entities.FindByClassname(player, "player"); )
        {
            if(NetProps.GetPropInt(player, "m_lifeState") == 0 && !player.IsSurvivor())
            {
                if(player.GetZombieType() == 5 || (player.GetZombieType() == 8 && player.GetActiveWeapon().GetClassname() != "weapon_chainsaw"))
                {
                    for (local door; door = Entities.FindByClassname(door, "prop_door_rotating"); )
                    {
                        if(GetDistBetween(player.GetOrigin(), door.GetOrigin()) < 72)
                        {
                            DoEntFire("!activator", "OpenAwayFrom", "!Caller", 0, door, player)
                        }
                    }

                    local closevivor = Director.GetClosestSurvivor(player.GetOrigin(), false, true)
                    if(closevivor)
                    {
                        if(GetDistBetween(player.GetOrigin(), closevivor.GetOrigin()) < rochrange && HasLOS(player, closevivor) == true)
                        {
                            if(autofireres.find(player.GetActiveWeapon().GetClassname()) != null)
                            {
                                StartFiringForTime(player, 2)
                            }
                            else if(player.GetActiveWeapon().GetClassname() == "weapon_rifle_m60")
                            {
                                StartFiringForTimeM60(player, 5)
                            }
                            else
                            {
                                StartFiringForTime(player, 0.2)
                            }
                            FaceSpot(player, closevivor.GetBoneOrigin(closevivor.LookupBone("ValveBiped.Bip01_Spine1")))
                        }
                        else
                        {
                            local eligibletarget = null
                            for (local surv; surv = Entities.FindByClassname(surv, "player"); )
                            {
                                if(surv.IsSurvivor() && !surv.IsIncapacitated() && surv != closevivor && eligibletarget == null)
                                {
                                    if(GetDistBetween(player.GetOrigin(), surv.GetOrigin()) < rochrange && HasLOS(player, surv) == true)
                                    {
                                        eligibletarget = surv
                                    }
                                }
                            }
            
                            if(eligibletarget)
                            {
                                if(autofireres.find(player.GetActiveWeapon().GetClassname()) != null)
                                {
                                    StartFiringForTime(player, 2)
                                }
                                else if(player.GetActiveWeapon().GetClassname() == "weapon_rifle_m60")
                                {
                                    StartFiringForTimeM60(player, 5)
                                }
                                else
                                {
                                    StartFiringForTime(player, 0.2)
                                }
                                FaceSpot(player, eligibletarget.GetBoneOrigin(eligibletarget.LookupBone("ValveBiped.Bip01_Spine1")))
                            }
                        }
                    }
                }
                else if(player.GetActiveWeapon().GetClassname() == "weapon_chainsaw")
                {
                    for (local door; door = Entities.FindByClassname(door, "prop_door_rotating"); )
                    {
                        if(GetDistBetween(player.GetOrigin(), door.GetOrigin()) < 72)
                        {
                            DoEntFire("!activator", "OpenAwayFrom", "!Caller", 0, door, player)
                        }
                    }

                    local closevivor = Director.GetClosestSurvivor(player.GetOrigin(), false, true)
                    if(closevivor)
                    {
                        if(GetDistBetween(player.GetOrigin(), closevivor.GetOrigin()) < 256)
                        {
                            StartFiringForTime(player, 3)
                        }
                    }
                }

                if(player.GetZombieType() == 8)
                {
                    for (local physprop; physprop = Entities.FindByClassnameWithin(physprop, "prop_physics", player.GetOrigin(), 135); )
                    {
                        physprop.ApplyAbsVelocityImpulse(((player.GetOrigin() - physprop.GetOrigin()) * -1) * 0.5)
                    }
                }
            }
        }
    }

    function JockeyShuterUpperer()
    {
        for (local player; player = Entities.FindByClassname(player, "player"); )
        {
            if(player.GetZombieType() == 5)
            {
                foreach(dingle in jockeySounds)
                {
                    StopSoundOn(dingle, player)
                }
            }
            else if(player.GetZombieType() == 8)
            {
                foreach(dingle in tankSounds)
                {
                    StopSoundOn(dingle, player)
                }
            }
        }
    }

    function HasLOS(whom, with)
    {
        local traceTable =
        {
        	start = whom.EyePosition(),
        	end = with.GetBoneOrigin(with.LookupBone("ValveBiped.Bip01_Spine1")),
            ignore = whom,
            mask = 1174421507
        }
        
        if(TraceLine(traceTable))
        {
        	if(traceTable.hit)
        	{
        		if(traceTable.enthit == with)
                {
                    return true
                }
            }
        }
    }

    function ConvertToZoey(player)
    {
        NetProps.SetPropInt(player, "m_survivorCharacter", 5)
	    player.SetContext("who","TeenGirl",-1);
	    player.SetModel("models/survivors/survivor_teenangst.mdl")
        SetFakeClientConVarValue(player, "name", "Zoey")
    }

    function SetCustomNameFor(player, name)
    {
		NetProps.SetPropInt(player, "m_fFlags", NetProps.GetPropInt(player, "m_fFlags") & ~256);

        local instances = 0
        local saulgood = 0
        local name2 = name
        local allnames = []

        for (local player; player = Entities.FindByClassname(player, "player"); )
        {
            allnames.append(Convars.GetClientConvarValue("name", player.GetEntityIndex()))
        }

        while(saulgood == 0)
        {

            if(allnames.find(name2) != null)
            {
                name2 = name2 + " "
            }
            else
            {
                saulgood = 1
            }
        }

        SetFakeClientConVarValue(player, "name", name2)
    }

    function GetDistBetween(pointa, pointb)
    {
        return abs((pointb - pointa).Length())
    }

    function DisableAbilityFor(player)
    {
        local ability = NetProps.GetPropEntity(player, "m_customAbility")

		NetProps.SetPropFloatArray(ability, "m_nextActivationTimer", 999999, 0)
		NetProps.SetPropFloatArray(ability, "m_nextActivationTimer", Time() + 999999, 1)
		NetProps.SetPropInt(ability, "m_hasBeenUsed", 1)
    }

    function DisableButton(whom, button)
    {
        NetProps.SetPropInt(whom, "m_afButtonDisabled", NetProps.GetPropInt(whom, "m_afButtonDisabled") | button)
    }

    function FaceSpot(player, spot)
    {
        //interneted wrote this
        local function VectorToQAngle(v)
        {
            local angles = QAngle(0.0, 0.0, 0.0);
            // not sure where to snap when your eyes are literally on the object
            if(v.x == 0.0 && v.y == 0.0 && v.z == 0.0) { return angles; }
            // I want to consider the case where the denominator is 0.
            // but squirrel doesn't scream at you when using 0.0 on atan2.
        
            local l = sqrt(v.x * v.x + v.y * v.y); // pow function for losers.
        
            // bruh valve, stop using degrees, radians is better.
            angles.x = atan2(l, v.z) * 180.0 / PI - 90.0;
            angles.y = atan2((-1.0 * v.y), (-1.0 * v.x)) * 180.0 / PI - 180.0;
        
            return angles;
        }
        local angles = VectorToQAngle(spot - player.EyePosition());
        player.SnapEyeAngles(angles);
    }

    //interneted wrote this also
    function IsInsideFOV(survivor, entity, fov = PI / 2.0)
    {
        local v1 = null
        local v2 = null

        if(survivor.GetClassname() == "player")
        {
            v1 = survivor.EyeAngles().Forward();
            v2 = entity - survivor.EyePosition();
        }
    
        local angles = acos(v1.Dot(v2) / (v1.Length() * v2.Length()));
    
        return angles < fov;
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

    function EnactAnim(whom, anim, layer)
    {
		NetProps.SetPropIntArray(whom, "m_NetGestureSequence", -1, layer);
	    NetProps.SetPropIntArray(whom, "m_NetGestureActivity", -1, layer);
		NetProps.SetPropIntArray(whom, "m_NetGestureSequence", whom.LookupSequence(anim), layer);
	    NetProps.SetPropIntArray(whom, "m_NetGestureActivity", whom.LookupActivity(anim), layer);
	    NetProps.SetPropFloatArray(whom, "m_NetGestureStartTime", Time(), layer);
    }

    function GetNameFromWep(wep)
    {
        switch(wep)
        {
            case "weapon_smg":
                return "SMG"
                break
            case "weapon_smg_silenced":
                return "Silenced SMG"
                break
            case "weapon_smg_mp5":
                return "MP5"
                break
            case "weapon_pumpshotgun":
                return "Pumpshotgun"
                break
            case "weapon_shotgun_chrome":
                return "Chrome Shotgun"
                break
            case "weapon_pistol":
                return "Pistol"
                break
            case "weapon_pistol_magnum":
                return "Magnum"
                break
            case "weapon_sniper_scout":
                return "Scout"
                break
            case "weapon_rifle":
                return "Rifle"
                break
            case "weapon_rifle_ak47":
                return "AK47"
                break
            case "weapon_rifle_desert":
                return "Desert Rifle"
                break
            case "weapon_rifle_sg552":
                return "SG552"
                break
            case "weapon_hunting_rifle":
                return "Hunting Rifle"
                break
            case "weapon_sniper_military":
                return "Military Sniper"
                break
            case "weapon_sniper_awp":
                return "AWP"
                break
            case "weapon_shotgun_spas":
               return "Combat Shotgun"
               break
            case "weapon_autoshotgun":
                return "Autoshotgun"
                break
            case "weapon_chainsaw":
                return "Chainsaw"
                break
            case "weapon_rifle_m60":
                return "M60"
                break
            case "weapon_grenade_launcher":
                return "Grenade Launcher"
                break
        }
    }

    function GetSpawnLine(wep)
    {
        switch(wep)
        {
            case "weapon_smg":
            case "weapon_smg_silenced":
            case "weapon_smg_mp5":
                return "ChCh_RR_Spawn_SMG"
                break
            case "weapon_pumpshotgun":
            case "weapon_shotgun_chrome":
            case "weapon_shotgun_spas":
            case "weapon_autoshotgun":
                return "ChCh_RR_Spawn_Shotgun"
                break
            case "weapon_pistol":
            case "weapon_pistol_magnum":
                return "ChCh_RR_Spawn_Pistol"
                break
            case "weapon_rifle":
            case "weapon_rifle_ak47":
            case "weapon_rifle_desert":
            case "weapon_rifle_sg552":
                return "ChCh_RR_Spawn_Rifle"
                break
            case "weapon_hunting_rifle":
            case "weapon_sniper_military":
            case "weapon_sniper_awp":
            case "weapon_sniper_scout":
                return "ChCh_RR_Spawn_Sniper"
                break
            case "weapon_chainsaw":
                return "ChCh_RR_Spawn_Chainsaw"
                break
            case "weapon_rifle_m60":
                return "ChCh_RR_Spawn_M60"
                break
        }
    }

    function GetWorldFromView(model)
    {
        switch(model.tolower())
        {
            case "models/v_models/v_autoshotgun.mdl":
                return "models/w_models/weapons/w_autoshot_m4super.mdl"
                break
            case "models/v_models/v_desert_eagle.mdl":
                return "models/w_models/weapons/w_desert_eagle.mdl"
                break
            case "models/v_models/v_desert_rifle.mdl":
                return "models/w_models/weapons/w_desert_rifle.mdl"
                break
            case "models/v_models/v_huntingrifle.mdl":
                return "models/w_models/weapons/w_sniper_mini14.mdl"
                break
            case "models/v_models/v_pistola.mdl":
                return "models/w_models/weapons/w_pistol_a.mdl"
                break
            case "models/v_models/v_pumpshotgun.mdl":
                return "models/w_models/weapons/w_shotgun.mdl"
                break
            case "models/v_models/v_rif_sg552.mdl":
                return "models/w_models/weapons/w_rifle_sg552.mdl"
                break
            case "models/v_models/v_rifle.mdl":
                return "models/w_models/weapons/w_rifle_m16a2.mdl"
                break
            case "models/v_models/v_rifle_ak47.mdl":
                return "models/w_models/weapons/w_rifle_ak47.mdl"
                break
            case "models/v_models/v_shotgun_chrome.mdl":
                return "models/w_models/weapons/w_pumpshotgun_a.mdl"
                break
            case "models/v_models/v_shotgun_spas.mdl":
                return "models/w_models/weapons/w_shotgun_spas.mdl"
                break
            case "models/v_models/v_silenced_smg.mdl":
                return "models/w_models/weapons/w_smg_a.mdl"
                break
            case "models/v_models/v_smg.mdl":
                return "models/w_models/weapons/w_smg_uzi.mdl"
                break
            case "models/v_models/v_smg_mp5.mdl":
                return "models/w_models/weapons/w_smg_mp5.mdl"
                break
            case "models/v_models/v_snip_awp.mdl":
                return "models/w_models/weapons/w_sniper_awp.mdl"
                break
            case "models/v_models/v_snip_scout.mdl":
                return "models/w_models/weapons/w_sniper_scout.mdl"
                break
            case "models/v_models/v_sniper_military.mdl":
                return "models/w_models/weapons/w_sniper_military.mdl"
                break
            case "models/weapons/melee/v_chainsaw.mdl":
                return "models/weapons/melee/w_chainsaw.mdl"
                break
            case "models/v_models/v_m60.mdl":
                return "models/w_models/weapons/w_m60.mdl"
                break
            case "models/v_models/v_grenade_launcher.mdl":
                return "models/w_models/weapons/w_grenade_launcher.mdl"
                break
        }
    }
}
__CollectGameEventCallbacks(RochRevenge);

function AllowTakeDamage(damageTable)
{
	if("Victim" in damageTable && "Attacker" in damageTable)
	{
		local victim = damageTable.Victim
        local attacker = damageTable.Attacker

		if(attacker.GetClassname() == "player")
		{
			if(victim.GetClassname() == "player")
            {
                if(!attacker.IsSurvivor() && victim.IsSurvivor())
                {
                    damageTable.DamageDone = damageTable.DamageDone * g_ModeScript.RochRevenge.rochdamagemult
                    if("Weapon" in damageTable)
                    {
                        local wep = damageTable.Weapon
                        if(wep)
                        {
                            local wepclass = wep.GetClassname().tolower()

                            if(wepclass.find("shotgun") != null)
                            {
                                damageTable.DamageDone = damageTable.DamageDone * 0.82
                            }
                            else if(wepclass == "weapon_rifle_m60")
                            {
                                damageTable.DamageDone = damageTable.DamageDone * 0.55
                            }
                            else if(wepclass == "weapon_chainsaw")
                            {
                                damageTable.DamageDone = damageTable.DamageDone * 0.5
                            }
                        }
                    }

                    QueueSpeak(victim, "Pain", 0, (victim.GetHealth() + victim.GetHealthBuffer()) < 30 ? "PainLevel:Critical" : "PainLevel:Major")
                }
                if(attacker.GetActiveWeapon().GetClassname() == "weapon_chainsaw" && !attacker.IsSurvivor() && !victim.IsSurvivor())
                {
                    return false
                }
            }
		    else if(victim.GetClassname() == "infected" && !attacker.IsSurvivor())
		    {
                if(attacker.GetActiveWeapon().GetClassname() == "weapon_chainsaw")
                {
                    EntFire("!activator", "BecomeRagdoll", "", 0, victim)
                }
		    	return false
		    }
            else if(attacker.GetActiveWeapon().GetClassname() == "weapon_chainsaw")
            {
                return false
            }
		}
	}

	return true
}

local function ChCh_RR_HasSaidAttackedLine(query)
{
    local newquery = {}

    foreach(key,val in query)
    {
        newquery.rawset(key.tolower(),val)
    }

    if("chch_rr_hassaidattack" in newquery)
    {
        if(newquery.chch_rr_hassaidattack.tointeger() != 1)
        {
            return true
        }
        else
        {
            return false
        }
    }
    else
    {
        return true
    }
}

local newrules =
[
	{
		name = "ChCh_RR_Spawn",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/AskReady01.vcd",   }  //Alright, you guys ready?
            {   scenename = "scenes/Producer/AskReady02.vcd",   }  //Ready?
            {   scenename = "scenes/Producer/AskReady03.vcd",   }  //Ready for this?
            {   scenename = "scenes/Producer/Laughter01.vcd",   }  //<Short laugh>
            {   scenename = "scenes/Producer/Laughter02.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter03.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter05.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter06.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter07.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter08.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter09.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter10.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter11.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter12.vcd",   }  //<Short laugh>
            {   scenename = "scenes/Producer/Laughter14.vcd",   }  //<Short laugh>
            {   scenename = "scenes/Producer/Laughter15.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter16.vcd",   }  //[Laughter]
            {   scenename = "scenes/Producer/Laughter17.vcd",   }  //<Short laugh>
            {   scenename = "scenes/Producer/ToTheRescue02.vcd",   }  //Hold on, I'm coming!
            {   scenename = "scenes/Producer/ToTheRescue03.vcd",   }  //I'm on the way!
            {   scenename = "scenes/Producer/ToTheRescue05.vcd",   }  //I'm coming!
            {   scenename = "scenes/Producer/ScenarioJoin01.vcd",   }  //What's up?
            {   scenename = "scenes/Producer/ScenarioJoin02.vcd",   }  //Hello!
            {   scenename = "scenes/Producer/ScenarioJoin03.vcd",   }  //Hello!
            {   scenename = "scenes/Producer/ScenarioJoin04.vcd",   }  //Hey.
            {   scenename = "scenes/Producer/ScenarioJoin05.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/Producer/ScenarioJoin06.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/Producer/ScenarioJoin07.vcd",   }  //I'm here!
            {   scenename = "scenes/Producer/ScenarioJoin08.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/Producer/ScenarioJoin09.vcd",   }  //I'm here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn_Pistol" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/TakePistol01.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/Producer/TakePistol02.vcd",   }  //Pistol!
            {   scenename = "scenes/Producer/TakePistol04.vcd",   }  //Grabbing a pistol.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn_SMG" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/TakeSubMachineGun01.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn_Shotgun" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/TakeShotgun01.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/Producer/TakeShotgun02.vcd",   }  //Shotgun.
            {   scenename = "scenes/Producer/TakeShotgun03.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/Producer/TakeAutoShotgun01.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/Producer/TakeAutoShotgun02.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/Producer/TakeAutoShotgun03.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn_Rifle" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/TakeAssaultRifle01.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/Producer/TakeAssaultRifle02.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/Producer/TakeAssaultRifle03.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn_Sniper" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/Producer/TakeSniper02.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn_Chainsaw" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/MeleeWeapons07.vcd",   }  //Got a chainsaw.
            {   scenename = "scenes/Producer/IncendAmmo05.vcd",   }  //I'm not playing now.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_RR_Spawn_M60" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/DLC1_M6006.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Producer/DLC1_M6007.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Producer/DLC1_M6008.vcd",   }  //Taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Pain",
		criteria =
		[
			[ "concept", "ChCh_RR_Pain" ],
			[ "who", "producer" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Producer/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Producer/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Producer/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Producer/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/Producer/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/Producer/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/Producer/HurtMajor04.vcd",   }  //[pain noise - ugh]
		],
		group_params = g_rr.RGroupParams({})
	}

	//{
	//	name = "ChCh_RR_Death",
	//	criteria =
	//	[
	//		[ "concept", "ChCh_RR_Death" ],
	//	],
	//	responses =
	//	[
    //        {   scenename = "scenes/Producer/DeathScream01.vcd",   }  //[Short quick death scream]
    //        {   scenename = "scenes/Producer/DeathScream02.vcd",   }  //[Loud painful death scream]
    //        {   scenename = "scenes/Producer/IncapacitatedInitial01.vcd",   }  //I'm down!
    //        {   scenename = "scenes/Producer/IncapacitatedInitial02.vcd",   }  //Boys, I'm down!
    //        {   scenename = "scenes/Producer/IncapacitatedInitial03.vcd",   }  //Shit, I'm down.
    //        {   scenename = "scenes/Producer/IncapacitatedInitial04.vcd",   }  //Ah, I'm down!
    //        {   scenename = "scenes/Producer/IncapacitatedInjury01.vcd",   }  //AHHHHH [terrified yell]
    //        {   scenename = "scenes/Producer/IncapacitatedInjury02.vcd",   }  //AHHHHH [terrified yell]
    //        {   scenename = "scenes/Producer/IncapacitatedInjury03.vcd",   }  //AHHHHH [terrified yell]
    //        {   scenename = "scenes/Producer/IncapacitatedInjury04.vcd",   }  //AHHHHH [terrified yell]
    //        {   scenename = "scenes/Producer/TankPound01.vcd",   }  //Oh, Jesus, sweet Jesus get this thing off me!
    //        {   scenename = "scenes/Producer/TankPound02.vcd",   }  //Get him off me! Get him off me!
    //        {   scenename = "scenes/Producer/TankPound03.vcd",   }  //Kill him! KILL HIM! KILL HIM!  KILL HIM!  KILL HIM!  KILL HIM!  OH GOD KILL HIM!
    //        {   scenename = "scenes/Producer/TankPound04.vcd",   }  //Kill him! KILL HIM!
	//	],
	//	group_params = g_rr.RGroupParams({})
	//}

	{
		name = "ChCh_RR_Attack",
		criteria =
		[
			[ "concept", "ChCh_RR_Attack" ],
			[ "who", "producer" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_RR_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/Producer/BattleCry01.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Producer/BattleCry02.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Producer/BattleCryTank01.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot it! Shoot it!
            {   scenename = "scenes/Producer/BattleCryTank04.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/Producer/BattleCryTank05.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Don't stop shooting!
            {   scenename = "scenes/Producer/BattleCryTank06.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Kill it! Kill it!
            {   scenename = "scenes/Producer/BattleCryTank07.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot the shit out of that thing.
            {   scenename = "scenes/Producer/BattleCryTank08.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Okay, shoot the shit out of that thing.
            {   scenename = "scenes/Producer/WorldC1M2B27.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //You're a nice one.
            {   scenename = "scenes/Producer/WorldC1M2B28.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
            {   scenename = "scenes/Producer/ReviveFriendA05.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //What's up?
            {   scenename = "scenes/Producer/ReviveFriendA06.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Can you move your legs?
            {   scenename = "scenes/Producer/ReviveFriendA07.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Are you done laying around now?
            {   scenename = "scenes/Producer/ReviveFriendA09.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //What's up with that?
            {   scenename = "scenes/Producer/ReviveFriendA10.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //So what is wrong with you?
            {   scenename = "scenes/Producer/ReviveFriendA13.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Can't you suck it up?
            {   scenename = "scenes/Producer/ReviveFriendA16.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Are you crying?
            {   scenename = "scenes/Producer/ReviveFriendA22.vcd", applycontext = {context = "ChCh_RR_HasSaidAttackedLine", value = 1, duration = 10}  }  //Can you man up?
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_RR_Hurrah" ],
			[ "who", "producer" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/WorldSigns05.vcd",   }  //I thought all you yokels already had guns.
            {   scenename = "scenes/Producer/WorldC1M2B25.vcd",   }  //Why didn't anyone TELL me shooting these things felt like this?
            {   scenename = "scenes/Producer/WorldC1M2B39.vcd",   }  //This one's got some nice action!
            {   scenename = "scenes/Producer/WorldC1M2B41.vcd",   }  //Jesus, this thing's accurate!
            {   scenename = "scenes/Producer/WorldC1M2B45.vcd",   }  //Woo! I LOVE this gun!
            {   scenename = "scenes/Producer/WorldC1M2B46.vcd",   }  //I am in love with this gun.
            {   scenename = "scenes/Producer/WorldC1M2B47.vcd",   }  //BOOM! Headshot!
            {   scenename = "scenes/Producer/WorldC1M2B48.vcd",   }  //*kkt* Headshot.
            {   scenename = "scenes/Producer/WorldC1M2B49.vcd",   }  //All other guns… bow before this gun.
            {   scenename = "scenes/Producer/Taunt01.vcd",   }  //Who's barking now?
            {   scenename = "scenes/Producer/Taunt02.vcd",   }  //Oh hell yes!
            {   scenename = "scenes/Producer/Taunt03.vcd",   }  //What's up with that?
            {   scenename = "scenes/Producer/Taunt04.vcd",   }  //Where's the love, where's the love?!
            {   scenename = "scenes/Producer/Taunt05.vcd",   }  //Yeah right.
            {   scenename = "scenes/Producer/Taunt06.vcd",   }  //Yeah, thats right. [grim, determined]
            {   scenename = "scenes/Producer/Taunt07.vcd",   }  //Forget about it.
            {   scenename = "scenes/Producer/Taunt08.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Producer/Hurrah01.vcd",   }  //Woo - haha, we are kickin' it!
            {   scenename = "scenes/Producer/Hurrah02.vcd",   }  //We're really doing this!
            {   scenename = "scenes/Producer/Hurrah03.vcd",   }  //We kicked some ass.
            {   scenename = "scenes/Producer/Hurrah04.vcd",   }  //We kick ass, yes we did. Woo!
            {   scenename = "scenes/Producer/Hurrah05.vcd",   }  //Alright, this party is over.
            {   scenename = "scenes/Producer/Hurrah06.vcd",   }  //Woo! We are going to make it!
            {   scenename = "scenes/Producer/Hurrah07.vcd",   }  //Shit, we re all right!
            {   scenename = "scenes/Producer/Hurrah08.vcd",   }  //Woo - we are doing all right.
            {   scenename = "scenes/Producer/Hurrah09.vcd",   }  //Okay. We can do this, we can do this.
            {   scenename = "scenes/Producer/Hurrah10.vcd",   }  //Oh yeah, oh yeah, oh yeah.
            {   scenename = "scenes/Producer/Hurrah11.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Producer/Hurrah12.vcd",   }  //Thanks to you guys, I am the baddest woman alive!
            {   scenename = "scenes/Producer/Hurrah14.vcd",   }  //That is what we're here for!
            {   scenename = "scenes/Producer/Hurrah15.vcd",   }  //Woo! Keep that up and we are out of here!
            {   scenename = "scenes/Producer/TransitionClose06.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/Producer/TransitionClose07.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_Reload",
		criteria =
		[
			[ "concept", "ChCh_RR_Reload" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/Producer/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/Producer/Reloading03.vcd",   }  //I'm Reloading!
            {   scenename = "scenes/Producer/Reloading04.vcd",   }  //Reloading!
            {   scenename = "scenes/Producer/Reloading05.vcd",   }  //Reloading!
            {   scenename = "scenes/Producer/Reloading06.vcd",   }  //Reloading!
            {   scenename = "scenes/Producer/ReloadingQuiet01.vcd",   }  //Reloading.
            {   scenename = "scenes/Producer/ReloadingQuiet02.vcd",   }  //Reloading.
            {   scenename = "scenes/Producer/ReloadingQuiet03.vcd",   }  //Wait, reloading.
            {   scenename = "scenes/Producer/ReloadingQuiet04.vcd",   }  //I'm reloading.
            {   scenename = "scenes/Producer/ReloadingQuiet05.vcd",   }  //Reloading.
            {   scenename = "scenes/Producer/ReloadIntense01.vcd",   }  //Reloading!
            {   scenename = "scenes/Producer/ReloadIntense02.vcd",   }  //Reloading!
            {   scenename = "scenes/Producer/ReloadIntense03.vcd",   }  //Reloading here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_RR_M60Stop" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/WaitHere01.vcd",   }  //Wait here!
            {   scenename = "scenes/Producer/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Producer/HealOtherCombat04.vcd",   }  //Hold on!
            {   scenename = "scenes/Producer/CoverMe04.vcd",   }  //Cover me please.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_M60Go",
		criteria =
		[
			[ "concept", "ChCh_RR_M60Go" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/MoveOn02.vcd",   }  //Time to get going.
            {   scenename = "scenes/Producer/MoveOn03.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/Producer/MoveOn05.vcd",   }  //Let's go.
            {   scenename = "scenes/Producer/ReviveFriendB01.vcd",   }  //Well let's go.
            {   scenename = "scenes/Producer/WorldC5M2B05.vcd",   }  //And let's go!
            {   scenename = "scenes/Producer/HurryUp04.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/Producer/ImWithYou06.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_JockeySpotBlocker",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "SpecialType", "Jockey" ],
		],
		responses =
		[
            {   scenename = "",   }  //
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_TankSpotBlocker",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "SpecialType", "Tank" ],
		],
		responses =
		[
            {   scenename = "",   }  //
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_JockeyAlsoSpotBlocker",
		criteria =
		[
			[ "concept", "PlayerAlsoWarnSpecial" ],
			[ "SpecialType", "Jockey" ],
		],
		responses =
		[
            {   scenename = "",   }  //
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_RR_JockeyHearBlocker",
		criteria =
		[
			[ "concept", "PlayerWarnHearZombie" ],
			[ "zombieclass", "Jockey" ],
		],
		responses =
		[
            {   scenename = "",   }  //
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotGambler",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Gambler" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/NameRochelle01.vcd",   }  //Rochelle!
            {   scenename = "scenes/Gambler/NameRochelle05.vcd",   }  //Ro!
            {   scenename = "scenes/Gambler/NameRochelle12.vcd",   }  //Rochelle!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoGambler",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Gambler" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/NameRochelle01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Rochelle!
            {   scenename = "scenes/Gambler/NameRochelle05.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Ro!
            {   scenename = "scenes/Gambler/NameRochelle12.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Rochelle!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotGambler",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Gambler" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/WarnTankC101.vcd",   }  //We have a problem!
            {   scenename = "scenes/Gambler/WarnTankC102.vcd",   }  //HOLY SHIT! BIG FREAKING ZOMBIE!
            {   scenename = "scenes/Gambler/WarnTankC103.vcd",   }  //We have a problem!
            {   scenename = "scenes/Gambler/WarnTankC104.vcd",   }  //HOLY SHIT! BIG FREAKING ZOMBIE!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoGambler",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Gambler" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/WarnTankC101.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //We have a problem!
            {   scenename = "scenes/Gambler/WarnTankC102.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HOLY SHIT! BIG FREAKING ZOMBIE!
            {   scenename = "scenes/Gambler/WarnTankC103.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //We have a problem!
            {   scenename = "scenes/Gambler/WarnTankC104.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HOLY SHIT! BIG FREAKING ZOMBIE!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotCoach",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Coach" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/NameRochelle07.vcd",   }  //Ro!
            {   scenename = "scenes/Coach/NameRochelle08.vcd",   }  //ROCHELLE!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoCoach",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Coach" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/NameRochelle07.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Ro!
            {   scenename = "scenes/Coach/NameRochelle08.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //ROCHELLE!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotCoach",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Coach" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/WarnTankC101.vcd",   }  //Some kind of super ass zombie.
            {   scenename = "scenes/Coach/WarnTankC102.vcd",   }  //Gigantic thing!
            {   scenename = "scenes/Coach/WarnTankC103.vcd",   }  //HOLY SHIT WHAT IS THAT?!?!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoCoach",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Coach" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/WarnTankC101.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Some kind of super ass zombie.
            {   scenename = "scenes/Coach/WarnTankC102.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Gigantic thing!
            {   scenename = "scenes/Coach/WarnTankC103.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HOLY SHIT WHAT IS THAT?!?!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotMechanic",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Mechanic" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/NameRochelle02.vcd",   }  //Rochelle!
            {   scenename = "scenes/Mechanic/NameRochelle03.vcd",   }  //Hey, Ro!
            {   scenename = "scenes/Mechanic/NameRochelle11.vcd",   }  //Hey Rochelle!
            {   scenename = "scenes/Mechanic/NameRochelle13.vcd",   }  //Rochelle!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoMechanic",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Mechanic" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/NameRochelle02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Rochelle!
            {   scenename = "scenes/Mechanic/NameRochelle03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Hey, Ro!
            {   scenename = "scenes/Mechanic/NameRochelle11.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Hey Rochelle!
            {   scenename = "scenes/Mechanic/NameRochelle13.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Rochelle!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotMechanic",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Mechanic" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/WarnTankC102.vcd",   }  //GIANT THING!
            {   scenename = "scenes/Mechanic/WarnTankC103.vcd",   }  //Oh lordy! Big ass thing!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoMechanic",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Mechanic" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/WarnTankC102.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //GIANT THING!
            {   scenename = "scenes/Mechanic/WarnTankC103.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Oh lordy! Big ass thing!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotNamVet",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "NamVet" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/LookOut01.vcd",   }  //Look out!
            {   scenename = "scenes/NamVet/LookOut02.vcd",   }  //Watch out!
            {   scenename = "scenes/NamVet/LookOut03.vcd",   }  //Watch out!
            {   scenename = "scenes/NamVet/LookOut05.vcd",   }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoNamVet",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "NamVet" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/NamVet/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/NamVet/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/NamVet/LookOut05.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotNamVet",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "NamVet" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Incoming01.vcd",   }  //Here they come!
            {   scenename = "scenes/NamVet/Incoming03.vcd",   }  //INCOMING!
            {   scenename = "scenes/NamVet/Incoming05.vcd",   }  //HERE THEY COME!
            {   scenename = "scenes/NamVet/Incoming07.vcd",   }  //INCOMING!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoNamVet",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "NamVet" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Incoming01.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come!
            {   scenename = "scenes/NamVet/Incoming03.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //INCOMING!
            {   scenename = "scenes/NamVet/Incoming05.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HERE THEY COME!
            {   scenename = "scenes/NamVet/Incoming07.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //INCOMING!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotTeenGirl",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "TeenGirl" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/DLC1_C6M3_L4D11stSpot02.vcd",   }  //Watch out Rochelle!
            {   scenename = "scenes/TeenGirl/LookOut01.vcd",   }  //Look out!
            {   scenename = "scenes/TeenGirl/LookOut03.vcd",   }  //Watch out!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoTeenGirl",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "TeenGirl" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/DLC1_C6M3_L4D11stSpot02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out Rochelle!
            {   scenename = "scenes/TeenGirl/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/TeenGirl/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotTeenGirl",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "TeenGirl" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/Incoming02.vcd",   }  //Incoming!
            {   scenename = "scenes/TeenGirl/Incoming04.vcd",   }  //They're coming!
            {   scenename = "scenes/TeenGirl/Incoming05.vcd",   }  //Here they come!
            {   scenename = "scenes/TeenGirl/Incoming06.vcd",   }  //Get ready!
            {   scenename = "scenes/TeenGirl/Incoming07.vcd",   }  //Oh god, get ready, here they come!
            {   scenename = "scenes/TeenGirl/Incoming12.vcd",   }  //They're coming!
            {   scenename = "scenes/TeenGirl/Incoming13.vcd",   }  //Here they come!
            {   scenename = "scenes/TeenGirl/Incoming17.vcd",   }  //Incoming!
            {   scenename = "scenes/TeenGirl/Incoming18.vcd",   }  //Ohhh crap, get ready!
            {   scenename = "scenes/TeenGirl/Incoming21.vcd",   }  //Here they come, boys!
            {   scenename = "scenes/TeenGirl/Incoming23.vcd",   }  //Get ready!
            {   scenename = "scenes/TeenGirl/Incoming24.vcd",   }  //Get ready, here they come!
            {   scenename = "scenes/TeenGirl/Incoming25.vcd",   }  //Hold on, here they come!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoTeenGirl",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "TeenGirl" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/Incoming02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Incoming!
            {   scenename = "scenes/TeenGirl/Incoming04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //They're coming!
            {   scenename = "scenes/TeenGirl/Incoming05.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come!
            {   scenename = "scenes/TeenGirl/Incoming06.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Get ready!
            {   scenename = "scenes/TeenGirl/Incoming07.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Oh god, get ready, here they come!
            {   scenename = "scenes/TeenGirl/Incoming12.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //They're coming!
            {   scenename = "scenes/TeenGirl/Incoming13.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come!
            {   scenename = "scenes/TeenGirl/Incoming17.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Incoming!
            {   scenename = "scenes/TeenGirl/Incoming18.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Ohhh crap, get ready!
            {   scenename = "scenes/TeenGirl/Incoming21.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come, boys!
            {   scenename = "scenes/TeenGirl/Incoming23.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Get ready!
            {   scenename = "scenes/TeenGirl/Incoming24.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Get ready, here they come!
            {   scenename = "scenes/TeenGirl/Incoming25.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Hold on, here they come!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotManager",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Manager" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/LookOut01.vcd",   }  //Look out!
            {   scenename = "scenes/Manager/LookOut02.vcd",   }  //Look out!
            {   scenename = "scenes/Manager/LookOut03.vcd",   }  //Watch out!
            {   scenename = "scenes/Manager/LookOut04.vcd",   }  //Watch out!
            {   scenename = "scenes/Manager/LookOut05.vcd",   }  //Heads up!
            {   scenename = "scenes/Manager/LookOut06.vcd",   }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoManager",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Manager" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/Manager/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/Manager/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/Manager/LookOut04.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/Manager/LookOut05.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Heads up!
            {   scenename = "scenes/Manager/LookOut06.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotManager",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Manager" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/Incoming01.vcd",   }  //Here they come!
            {   scenename = "scenes/Manager/Incoming02.vcd",   }  //They're comin'!
            {   scenename = "scenes/Manager/Incoming03.vcd",   }  //Incoming!
            {   scenename = "scenes/Manager/Incoming04.vcd",   }  //Oh shit, here they come!
            {   scenename = "scenes/Manager/HordeAttack02.vcd",   }  //Oh my god, here they come!
            {   scenename = "scenes/Manager/HordeAttack03.vcd",   }  //They're coming ! You guys ready?
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoManager",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Manager" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/Incoming01.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come!
            {   scenename = "scenes/Manager/Incoming02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //They're comin'!
            {   scenename = "scenes/Manager/Incoming03.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Incoming!
            {   scenename = "scenes/Manager/Incoming04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Oh shit, here they come!
            {   scenename = "scenes/Manager/HordeAttack02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Oh my god, here they come!
            {   scenename = "scenes/Manager/HordeAttack03.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //They're coming ! You guys ready?
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotBiker",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Biker" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/DLC1_C6M3_FinaleChat29.vcd",   }  //Hey Rochelle. Dee-Peck Mode. I love that guy.
            {   scenename = "scenes/Biker/DLC1_C6M3_FinaleChat30.vcd",   }  //Hey Rochelle. Dee-Peck Mode. Classy.
            {   scenename = "scenes/Biker/LookOut01.vcd",   }  //Look out!
            {   scenename = "scenes/Biker/LookOut02.vcd",   }  //Look out!
            {   scenename = "scenes/Biker/LookOut03.vcd",   }  //Watch out!
            {   scenename = "scenes/Biker/LookOut04.vcd",   }  //Watch out!
            {   scenename = "scenes/Biker/LookOut06.vcd",   }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoBiker",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Biker" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/DLC1_C6M3_FinaleChat29.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Hey Rochelle. Dee-Peck Mode. I love that guy.
            {   scenename = "scenes/Biker/DLC1_C6M3_FinaleChat30.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Hey Rochelle. Dee-Peck Mode. Classy.
            {   scenename = "scenes/Biker/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/Biker/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/Biker/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/Biker/LookOut04.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/Biker/LookOut06.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotBiker",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Biker" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/Incoming01.vcd",   }  //Here they come!
            {   scenename = "scenes/Biker/Incoming02.vcd",   }  //Holy shit, here they come!
            {   scenename = "scenes/Biker/Incoming03.vcd",   }  //They're coming!
            {   scenename = "scenes/Biker/Incoming04.vcd",   }  //Incoming!
            {   scenename = "scenes/Biker/Incoming05.vcd",   }  //Get ready ladies!
            {   scenename = "scenes/Biker/Incoming06.vcd",   }  //INCOMING!
            {   scenename = "scenes/Biker/Incoming07.vcd",   }  //This is gonna be good.
            {   scenename = "scenes/Biker/Incoming08.vcd",   }  //Shit, Get ready!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoBiker",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Biker" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/Incoming01.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come!
            {   scenename = "scenes/Biker/Incoming02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Holy shit, here they come!
            {   scenename = "scenes/Biker/Incoming03.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //They're coming!
            {   scenename = "scenes/Biker/Incoming04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Incoming!
            {   scenename = "scenes/Biker/Incoming05.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Get ready ladies!
            {   scenename = "scenes/Biker/Incoming06.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //INCOMING!
            {   scenename = "scenes/Biker/Incoming07.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //This is gonna be good.
            {   scenename = "scenes/Biker/Incoming08.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Shit, Get ready!
		],
		group_params = g_rr.RGroupParams({})
	}
]
g_rr.rr_ProcessRules( newrules );
