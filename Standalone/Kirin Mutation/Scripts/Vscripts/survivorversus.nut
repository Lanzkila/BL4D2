DirectorOptions <- 
{
	BoomerLimit = 0
	ChargerLimit = 0
	JockeyLimit = 4
	HunterLimit = 0
	SmokerLimit = 0
	SpitterLimit = 0
	cm_TankLimit = 2
    cm_WitchLimit = 0
    cm_MaxSpecials = 4

    cm_AggressiveSpecials = false
	DominatorLimit = 4
	cm_SpecialRespawnInterval = 10
    SpecialInitialSpawnDelayMin = 8
    SpecialInitialSpawnDelayMax = 15
    RelaxMinInterval = 30
    RelaxMaxInterval = 45
}

SurVersus <-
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

    survivordamagemult = 0.04
    survivordamagemultoptions = [0.04, 0.08, 0.12, 0.17]
    survivorrange = 750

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

    niDeathSounds = [
        "Gambler_DeathScream01",
        "Gambler_DeathScream02",
        "Gambler_DeathScream03",
        "Gambler_DeathScream04",
        "Gambler_DeathScream05",
        "Gambler_DeathScream06",
        "Gambler_DeathScream07",
        "Gambler_IncapacitatedInjury01",
        "Gambler_IncapacitatedInjury02",
        "Gambler_IncapacitatedInjury03",
        "Gambler_IncapacitatedInjury04",
        "Gambler_IncapacitatedInjury05",
    ]

    roDeathSounds = [
        "Producer_DeathScream01",
        "Producer_DeathScream02",
        "Producer_IncapacitatedInjury01",
        "Producer_IncapacitatedInjury02",
        "Producer_IncapacitatedInjury03",
        "Producer_IncapacitatedInjury04",
    ]

    elDeathSounds = [
        "Mechanic_DeathScream01",
        "Mechanic_DeathScream02",
        "Mechanic_DeathScream03",
        "Mechanic_DeathScream04",
        "Mechanic_DeathScream05",
        "Mechanic_DeathScream06",
        "Mechanic_IncapacitatedInjury01",
        "Mechanic_IncapacitatedInjury02",
        "Mechanic_IncapacitatedInjury03",
        "Mechanic_IncapacitatedInjury04",
        "Mechanic_IncapacitatedInjury05",
        "Mechanic_IncapacitatedInjury06",
    ]

    coDeathSounds = [
        "Coach_DeathScream01",
        "Coach_DeathScream02",
        "Coach_DeathScream03",
        "Coach_DeathScream04",
        "Coach_DeathScream05",
        "Coach_DeathScream06",
        "Coach_DeathScream07",
        "Coach_DeathScream08",
        "Coach_DeathScream09",
        "Coach_IncapacitatedInjury01",
        "Coach_IncapacitatedInjury02",
        "Coach_IncapacitatedInjury03",
        "Coach_IncapacitatedInjury04",
        "Coach_IncapacitatedInjury05",
        "Coach_IncapacitatedInjury06",
        "Coach_IncapacitatedInjury07",
        "Coach_IncapacitatedInjury08",
        "Coach_IncapacitatedInjury09",
        "Coach_IncapacitatedInjury10",
        "Coach_IncapacitatedInjury11",
    ]

    biDeathSounds = [
        "Player.NamVet_DeathScream01",
        "Player.NamVet_DeathScream02",
        "Player.NamVet_DeathScream03",
        "Player.NamVet_DeathScream04",
        "Player.NamVet_DeathScream05",
        "Player.NamVet_DeathScream06",
        "Player.NamVet_DeathScream07",
        "Player.NamVet_DeathScream08",
        "Player.NamVet_IncapacitatedInjury01",
        "Player.NamVet_IncapacitatedInjury02",
        "Player.NamVet_IncapacitatedInjury03",
        "Player.NamVet_IncapacitatedInjury04",
        "Player.NamVet_IncapacitatedInjury05",
    ]

    zoDeathSounds = [
        "Player.TeenGirl_DeathScream01",
        "Player.TeenGirl_DeathScream02",
        "Player.TeenGirl_DeathScream03",
        "Player.TeenGirl_DeathScream04",
        "Player.TeenGirl_DeathScream05",
        "Player.TeenGirl_DeathScream06",
        "Player.TeenGirl_DeathScream07",
        "Player.TeenGirl_DeathScream08",
        "Player.TeenGirl_DeathScream09",
        "Player.TeenGirl_DeathScream10",
        "Player.TeenGirl_DeathScream11",
        "Player.TeenGirl_IncapacitatedInjury01",
        "Player.TeenGirl_IncapacitatedInjury02",
        "Player.TeenGirl_IncapacitatedInjury03",
        "Player.TeenGirl_IncapacitatedInjury04",
    ]

    loDeathSounds = [
        "Player.Manager_DeathScream01",
        "Player.Manager_DeathScream02",
        "Player.Manager_DeathScream03",
        "Player.Manager_DeathScream04",
        "Player.Manager_DeathScream05",
        "Player.Manager_DeathScream06",
        "Player.Manager_DeathScream07",
        "Player.Manager_DeathScream08",
        "Player.Manager_DeathScream09",
        "Player.Manager_DeathScream10",
        "Player.Manager_DeathScream11",
        "Player.Manager_IncapacitatedInjury01",
        "Player.Manager_IncapacitatedInjury02",
        "Player.Manager_IncapacitatedInjury03",
    ]

    frDeathSounds = [
        "Player.Biker_DeathScream01",
        "Player.Biker_DeathScream02",
        "Player.Biker_DeathScream03",
        "Player.Biker_DeathScream04",
        "Player.Biker_DeathScream05",
        "Player.Biker_DeathScream06",
        "Player.Biker_DeathScream07",
        "Player.Biker_DeathScream08",
        "Player.Biker_DeathScream09",
        "Player.Biker_DeathScream10",
        "Player.Biker_IncapacitatedInjury01",
        "Player.Biker_IncapacitatedInjury02",
        "Player.Biker_IncapacitatedInjury03",
        "Player.Biker_IncapacitatedInjury04",
        "Player.Biker_IncapacitatedInjury05",
        "Player.Biker_IncapacitatedInjury06",
    ]

	g_L4D2AvailableModels = {}
	g_L4D1AvailableModels = {}
	
	function ResetModelPool()
	{
		g_L4D2AvailableModels = [
			"models/survivors/survivor_gambler.mdl",
			"models/survivors/survivor_producer.mdl",
			"models/survivors/survivor_coach.mdl",
			"models/survivors/survivor_mechanic.mdl"
		]
		
		g_L4D1AvailableModels = [
			"models/survivors/survivor_namvet.mdl",
			"models/survivors/survivor_teenangst.mdl",
			"models/survivors/survivor_manager.mdl",
			"models/survivors/survivor_biker.mdl"
		]
	}
	
	function GetRandomModel()
	{
		// Reset if empty
		if (g_L4D2AvailableModels.len() == 0 || g_L4D1AvailableModels.len() == 0)
		{
			printl("Resetting Model Pool");
			ResetModelPool()
		}
	
		local set = Director.GetSurvivorSet();
				
		if (set == 1)
		{
			local index = RandomInt(0, g_L4D2AvailableModels.len() - 1)
			local model = g_L4D2AvailableModels[index]
		
			g_L4D2AvailableModels.remove(index)
			return model
		}
		else if (set == 2)
		{
			local index = RandomInt(0, g_L4D1AvailableModels.len() - 1)
			local model = g_L4D1AvailableModels[index]
		
			g_L4D1AvailableModels.remove(index)
			return model
		}
	}
	
    function OnGameEvent_round_start( params )
    {
        local ModelCaches = [
            "models/survivors/survivor_gambler.mdl",
            "models/survivors/survivor_producer.mdl",
            "models/survivors/survivor_mechanic.mdl",
            "models/survivors/survivor_coach.mdl",
            "models/survivors/survivor_namvet.mdl",
            "models/survivors/survivor_teenangst.mdl",
            "models/survivors/survivor_biker.mdl",
            "models/survivors/survivor_manager.mdl",
        ]
        foreach(dingle in ModelCaches)
        {
            if(!IsModelPrecached(dingle))
            {
                PrecacheModel(dingle)
            }
        }

        survivordamagemult = survivordamagemultoptions[GetDifficulty()]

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

        local rorevthinker = SpawnEntityFromTable("info_target", {targetname = "ChCh_SV_Thinker"} )
        if( rorevthinker.ValidateScriptScope() )
        {
        	rorevthinker.GetScriptScope()["Think"] <- function()
        	{
        		g_ModeScript.SurVersus.Thinkorz()
                return 0.2
        	}
        	AddThinkToEnt(rorevthinker, "Think")
        }

        local wepchecker = SpawnEntityFromTable("info_target", {targetname = "ChCh_SV_WepThinker"} )
        if( wepchecker.ValidateScriptScope() )
        {
        	wepchecker.GetScriptScope()["Think"] <- function()
        	{
        		g_ModeScript.SurVersus.WepThinkorz()
                return 3
        	}
        	AddThinkToEnt(wepchecker, "Think")
        }

        local jockeystfuthinker = SpawnEntityFromTable("info_target", {targetname = "ChCh_SV_SoundThinker"} )
        if( jockeystfuthinker.ValidateScriptScope() )
        {
        	jockeystfuthinker.GetScriptScope()["Think"] <- function()
        	{
                //for reasons i could not fathom, on map transition this specific function gives an error saying that "SurVersus" does not exist
                //the script then continues as normal
                //why this instance of SurVersus is said to not exist while the 2 before it are just fine i wish i knew
        		g_ModeScript.SurVersus.JockeyShuterUpperer()
                return 0.01
        	}
        	AddThinkToEnt(jockeystfuthinker, "Think")
        }

        for (local spawn; spawn = Entities.FindByClassname(spawn, "info_survivor_position"); )
        {
            local name = NetProps.GetPropString(spawn, "m_iszSurvivorName").tolower()
            if(Director.GetMapName().slice(0,3) == "c6m" && (spawn.GetName().tolower().find("zoey") != null || spawn.GetName().tolower().find("francis") != null || (name == "zoey" || name == "teengirl" || name == "teenangst" || name == "francis" || name == "biker")))
            {
                spawn.Kill()
            }
        }

        for (local l4d1; l4d1 = Entities.FindByClassname(l4d1, "info_l4d1_survivor_spawn"); )
        {
			l4d1.Kill()
        }
		
        if(Director.GetMapName().find("c7m1") != null)
        {
            EntFire("tank_touch_test", "Kill", "", 0, null)
            EntFire("tankdoorout_button", "Unlock", "", 1, null)
        }
    }

    function OnGameEvent_difficulty_changed( params )
    {
        survivordamagemult = survivordamagemultoptions[params.newDifficulty]
    }

    function OnGameEvent_player_spawn( params )
    {
    	if("userid" in params)
        {
            if(params.userid)
            {
                local player = GetPlayerFromUserID(params.userid)
				local set = Director.GetSurvivorSet();
				
				local id = player.GetEntityIndex()
				
				local team = NetProps.GetPropInt(player, "m_iTeamNum");
				
				if (team == 3)
				{
					local model = GetRandomModel()
					
					if (set == 2)
					{
						if (player.GetZombieType() == 5)
						{
							if (model == "models/survivors/survivor_teenangst.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "TeenGirl", -1)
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
								
								SetCustomNameFor(player, GetNameFromWep(weptouse) + " Zoey")
								
								ConvertToRochWithWep(player,weptouse)
							}
							else if (model == "models/survivors/survivor_namvet.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "Namvet", -1)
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
								
								SetCustomNameFor(player, GetNameFromWep(weptouse) + " Bill")
								
								ConvertToRochWithWep(player,weptouse)
							}
							else if (model == "models/survivors/survivor_biker.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "Biker", -1)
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
								
								SetCustomNameFor(player, GetNameFromWep(weptouse) + " Francis")
								
								ConvertToRochWithWep(player,weptouse)
							}
							else if (model == "models/survivors/survivor_manager.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "Manager", -1)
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
								
								SetCustomNameFor(player, GetNameFromWep(weptouse) + " Louis")
								
								ConvertToRochWithWep(player,weptouse)
							}
							else if (player.IsBot())
							{
								KickPlayer(player)
							}
						}
						else if(player.GetZombieType() == 8)
						{	
							if (model == "models/survivors/survivor_teenangst.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "TeenGirl", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								
								local tanktype = RandomInt(0,1)
								switch(tanktype)
								{
									case 0:
										SetCustomNameFor(player, "Chainsaw Zoey")
										player.SetMaxHealth(1600 + (600 * GetDifficulty()))
										player.SetHealth(1600 + (600 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
								
										ConvertToRochWithWep(player, "weapon_chainsaw")
										break
									case 1:
										SetCustomNameFor(player, "M60 Zoey")
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (model == "models/survivors/survivor_namvet.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "NamVet", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								
								local tanktype = RandomInt(0,1)
								switch(tanktype)
								{
									case 0:
										SetCustomNameFor(player, "Chainsaw Bill")
										player.SetMaxHealth(1600 + (600 * GetDifficulty()))
										player.SetHealth(1600 + (600 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
								
										ConvertToRochWithWep(player, "weapon_chainsaw")
										break
									case 1:
										SetCustomNameFor(player, "M60 Bill")
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (model == "models/survivors/survivor_manager.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "Manager", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								
								local tanktype = RandomInt(0,1)
								switch(tanktype)
								{
									case 0:
										SetCustomNameFor(player, "Chainsaw Louis")
										player.SetMaxHealth(1600 + (600 * GetDifficulty()))
										player.SetHealth(1600 + (600 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
								
										ConvertToRochWithWep(player, "weapon_chainsaw")
										break
									case 1:
										SetCustomNameFor(player, "M60 Louis")
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (model == "models/survivors/survivor_biker.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "Biker", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								player.SetModel("models/survivors/survivor_biker.mdl")
								
								local tanktype = RandomInt(0,1)
								switch(tanktype)
								{
									case 0:
										SetCustomNameFor(player, "Chainsaw Francis")
										player.SetMaxHealth(1600 + (600 * GetDifficulty()))
										player.SetHealth(1600 + (600 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
								
										ConvertToRochWithWep(player, "weapon_chainsaw")
										break
									case 1:
										SetCustomNameFor(player, "M60 Francis")
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (player.IsBot())
							{
								KickPlayer(player)
							}
						}
					}
					else if (set == 1)
					{
						if (player.GetZombieType() == 5)
						{
							if (model == "models/survivors/survivor_producer.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "Producer", -1)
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
							else if (model == "models/survivors/survivor_gambler.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "gambler", -1)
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
								
								SetCustomNameFor(player, GetNameFromWep(weptouse) + " Nick")
								
								ConvertToRochWithWep(player,weptouse)
							}
							else if (model == "models/survivors/survivor_mechanic.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "mechanic", -1)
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
								
								SetCustomNameFor(player, GetNameFromWep(weptouse) + " Ellis")
								
								ConvertToRochWithWep(player,weptouse)
							}
							else if (model == "models/survivors/survivor_coach.mdl")
							{
								player.SetModel(model)
								player.SetMaxHealth(100)
								player.SetHealth(100)
								player.SetContext("who", "coach", -1)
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
								
								SetCustomNameFor(player, GetNameFromWep(weptouse) + " Coach")
								
								ConvertToRochWithWep(player,weptouse)
							}
							else if (player.IsBot())
							{
								KickPlayer(player)
							}
						}
						else if(player.GetZombieType() == 8)
						{
							if (model == "models/survivors/survivor_producer.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "Producer", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								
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
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (model == "models/survivors/survivor_gambler.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "gambler", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								
								local tanktype = RandomInt(0,1)
								switch(tanktype)
								{
									case 0:
										SetCustomNameFor(player, "Chainsaw Nick")
										player.SetMaxHealth(1600 + (600 * GetDifficulty()))
										player.SetHealth(1600 + (600 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
								
										ConvertToRochWithWep(player, "weapon_chainsaw")
										break
									case 1:
										SetCustomNameFor(player, "M60 Nick")
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (model == "models/survivors/survivor_coach.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "coach", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								
								local tanktype = RandomInt(0,1)
								switch(tanktype)
								{
									case 0:
										SetCustomNameFor(player, "Chainsaw Coach")
										player.SetMaxHealth(1600 + (600 * GetDifficulty()))
										player.SetHealth(1600 + (600 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
								
										ConvertToRochWithWep(player, "weapon_chainsaw")
										break
									case 1:
										SetCustomNameFor(player, "M60 Coach")
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (model == "models/survivors/survivor_mechanic.mdl")
							{
								player.SetModel(model)
								player.SetContext("who", "mechanic", -1)
								DisableButton(player, 2048)
								DisableAbilityFor(player)
								
								local tanktype = RandomInt(0,1)
								switch(tanktype)
								{
									case 0:
										SetCustomNameFor(player, "Chainsaw Ellis")
										player.SetMaxHealth(1600 + (600 * GetDifficulty()))
										player.SetHealth(1600 + (600 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.88)
								
										ConvertToRochWithWep(player, "weapon_chainsaw")
										break
									case 1:
										SetCustomNameFor(player, "M60 Ellis")
										player.SetMaxHealth(1240 + (240 * GetDifficulty()))
										player.SetHealth(1240 + (240 * GetDifficulty()))
										NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.74)
								
										ConvertToRochWithWep(player, "weapon_rifle_m60")
										break
								}
							}
							else if (player.IsBot())
							{
								KickPlayer(player)
							}
						}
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
                    //QueueSpeak(queuetarget, "ChCh_SV_Death", 0, "")
                    EntFire("worldspawn", "Runscriptcode", "EntIndexToHScript(" + queuetarget.GetEntityIndex() + ").Kill()", 5, null)
					
					local model = player.GetModelName()
					if (model == "models/survivors/survivor_producer.mdl")
					{
						EmitSoundOn(roDeathSounds[RandomInt(0,roDeathSounds.len()-1)], queuetarget)
					}
					if (model == "models/survivors/survivor_gambler.mdl")
					{
						EmitSoundOn(niDeathSounds[RandomInt(0, niDeathSounds.len()-1)], queuetarget)
					}
					if (model == "models/survivors/survivor_coach.mdl")
					{
						EmitSoundOn(coDeathSounds[RandomInt(0, coDeathSounds.len()-1)], queuetarget)
					}
					if (model == "models/survivors/survivor_mechanic.mdl")
					{
						EmitSoundOn(elDeathSounds[RandomInt(0, elDeathSounds.len()-1)], queuetarget)
					}
					if (model == "models/survivors/survivor_teenangst.mdl")
					{
						EmitSoundOn(zoDeathSounds[RandomInt(0, zoDeathSounds.len()-1)], queuetarget)
					}
					if (model == "models/survivors/survivor_namvet.mdl")
					{
						EmitSoundOn(biDeathSounds[RandomInt(0, biDeathSounds.len()-1)], queuetarget)
					}
					if (model == "models/survivors/survivor_manager.mdl")
					{
						EmitSoundOn(loDeathSounds[RandomInt(0, loDeathSounds.len()-1)], queuetarget)
					}
					if (model == "models/survivors/survivor_biker.mdl")
					{
						EmitSoundOn(frDeathSounds[RandomInt(0, frDeathSounds.len()-1)], queuetarget)
					}

                    local fakewep = GetVariableFrom(player, "ChCh_SV_FakeWeapon")

                    if(fakewep)
                    {
                        EntIndexToHScript(fakewep).Kill()
                    }
                }
                else if(player.IsSurvivor())
                {
                    if(attacker.GetZombieType() == 5 || attacker.GetZombieType() == 8)
                    {
                        QueueSpeak(attacker, "ChCh_SV_Hurrah", 0, "")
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
                    QueueSpeak(attackchelle, "ChCh_SV_Hurrah", 0, "")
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
                    QueueSpeak(player, "ChCh_SV_Pain", 0, "")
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
                    QueueSpeak(player, "ChCh_SV_Reload", 0, "")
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

        EntFire("worldspawn", "RunScriptCode", "g_ModeScript.SurVersus.ConvertToRochWithWepRound2(GetPlayerFromUserID(" + player.GetPlayerUserId() + "))", 0.1, null)
    }

    function ConvertToRochWithWepRound2(player)
    {
        NetProps.SetPropInt(player, "m_iInitialTeamNum", 3)
        NetProps.SetPropInt(player, "m_iTeamNum", 3)
        local activewep = player.GetActiveWeapon()
        NetProps.SetPropInt(activewep, "m_upgradeBitVec", 4)

        //for some reason both prop dynamic and prop physics refuse to actually bonemerge
        local fakewep = SpawnEntityFromTable("commentary_dummy", { targetname = "ChCh_SV_FakeWeapon", origin = player.GetOrigin(), model = GetWorldFromView(activewep.GetModelName()), solid = 0, disableshadows = 1, spawnflags = 8192 })
        NetProps.SetPropInt(fakewep, "m_fEffects", 1|128|512)
        NetProps.SetPropEntity(fakewep, "moveparent", player)

        SetVariableOn(player, "ChCh_SV_FakeWeapon", fakewep.GetEntityIndex())

        local wepclass = activewep.GetClassname()

        if(wepclass == "weapon_chainsaw")
        {
            QueueSpeak(player, "ChCh_SV_Spawn_Chainsaw", 0, "")
        }
        else if(wepclass == "weapon_rifle_m60")
        {
            QueueSpeak(player, "ChCh_SV_Spawn_M60", 0, "")
        }
        else
        {
            if(RandomInt(0,3) == 0)
            {
                QueueSpeak(player, GetSpawnLine(wepclass), 0, "")
            }
            else
            {
                QueueSpeak(player, "ChCh_SV_Spawn", 0, "")
            }
        }
    }

    function StartFiringForTime(player, toim)
    {
        if(GetVariableFrom(player, "ChCh_SV_StartedFiring") != 1 && !player.IsStaggering())
        {
            SetVariableOn(player, "ChCh_SV_StartedFiring", 1)
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") | 1) //enable
            //EntFire("worldspawn", "RunScriptCode", "NetProps.SetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\", NetProps.GetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\") & ~1)", toim, null)
            EntFire("worldspawn", "RunScriptCode", "g_ModeScript.SurVersus.StopFiring(" + player.GetPlayerUserId() + ")", toim, null)
            QueueSpeak(player, "ChCh_SV_Attack", 0, "")
        }
    }

    function StopFiring(playerr)
    {
        local player = GetPlayerFromUserID(playerr)
        if(player)
        {
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") & ~1)
            SetVariableOn(player, "ChCh_SV_StartedFiring", 0)
        }
    }

    function StartFiringForTimeM60(player, toim)
    {
        if(GetVariableFrom(player, "ChCh_SV_StartedFiring") != 1 && !player.IsStaggering())
        {
            SetVariableOn(player, "ChCh_SV_StartedFiring", 1)
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") | 1) //enable
            //EntFire("worldspawn", "RunScriptCode", "NetProps.SetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\", NetProps.GetPropInt(GetPlayerFromUserID(" + player.GetPlayerUserId() + "), \"m_afButtonForced\") & ~1)", toim, null)
            EntFire("worldspawn", "RunScriptCode", "g_ModeScript.SurVersus.StartCrouchingM60(" + player.GetPlayerUserId() + ", 5)", toim, null)
            QueueSpeak(player, "ChCh_SV_Attack", 0, "")
        }
    }

    function StartCrouchingM60(playerr, toim)
    {
        local player = GetPlayerFromUserID(playerr)
        if(player)
        {
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") & ~1)
            NetProps.SetPropInt(player, "m_afButtonDisabled", NetProps.GetPropInt(player, "m_afButtonDisabled") | 1)
            QueueSpeak(player, "ChCh_SV_M60Stop", 0, "")
            EnactAnim(player, "ACT_RELOAD_M4", 6)
            NetProps.SetPropInt(player, "m_afButtonForced", NetProps.GetPropInt(player, "m_afButtonForced") | 4)
            //NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 0.001)
            player.SetFriction(9999)
            QueueSpeak(player, "ChCh_SV_M60Go", toim - 1, "")
            EntFire("worldspawn", "RunScriptCode", "g_ModeScript.SurVersus.StopFiringM60(" + player.GetPlayerUserId() + ")", toim, null)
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
            SetVariableOn(player, "ChCh_SV_StartedFiring", 0)
        }
    }

    function WepThinkorz() //and door thinkorz :osaka:
    {
        for (local wep; wep = Entities.FindByName(wep, "ChCh_SV_FakeWeapon"); )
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
					local aimPos = closevivor.GetBoneOrigin(closevivor.LookupBone("ValveBiped.Bip01_Spine1"))
					
                    if(closevivor && NetProps.GetPropInt(player, "movetype") != 9)
                    {
						if (GetDistBetween(player.GetOrigin(), closevivor.GetOrigin()) < survivorrange)
						{
							if (HasLOS(player, closevivor) == true)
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
							}
							
							aimPos.x += RandomFloat(-8, 8)
							aimPos.y += RandomFloat(-8, 8)
							aimPos.z += RandomFloat(-4, 4)
							
							FaceSpot(player, aimPos)
						}
                        else
                        {
                            local eligibletarget = null
                            for (local surv; surv = Entities.FindByClassname(surv, "player"); )
                            {
                                if(surv.IsSurvivor() && !surv.IsIncapacitated() && surv != closevivor && eligibletarget == null)
                                {
                                    if(GetDistBetween(player.GetOrigin(), surv.GetOrigin()) < survivorrange)
                                    {
										aimPos.x += RandomFloat(-8, 8)
										aimPos.y += RandomFloat(-8, 8)
										aimPos.z += RandomFloat(-4, 4)
										
										FaceSpot(player, aimPos)
										
										if(HasLOS(player, surv) == true)
										{
											eligibletarget = surv
										}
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
                    if(closevivor && !player.IsIncapacitated())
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
                return "ChCh_SV_Spawn_SMG"
                break
            case "weapon_pumpshotgun":
            case "weapon_shotgun_chrome":
            case "weapon_shotgun_spas":
            case "weapon_autoshotgun":
                return "ChCh_SV_Spawn_Shotgun"
                break
            case "weapon_pistol":
            case "weapon_pistol_magnum":
                return "ChCh_SV_Spawn_Pistol"
                break
            case "weapon_rifle":
            case "weapon_rifle_ak47":
            case "weapon_rifle_desert":
            case "weapon_rifle_sg552":
                return "ChCh_SV_Spawn_Rifle"
                break
            case "weapon_hunting_rifle":
            case "weapon_sniper_military":
            case "weapon_sniper_awp":
            case "weapon_sniper_scout":
                return "ChCh_SV_Spawn_Sniper"
                break
            case "weapon_chainsaw":
                return "ChCh_SV_Spawn_Chainsaw"
                break
            case "weapon_rifle_m60":
                return "ChCh_SV_Spawn_M60"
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
__CollectGameEventCallbacks(SurVersus);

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
                    damageTable.DamageDone = damageTable.DamageDone * g_ModeScript.SurVersus.survivordamagemult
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

local function ChCh_SV_HasSaidAttackedLine(query)
{
    local newquery = {}

    foreach(key,val in query)
    {
        newquery.rawset(key.tolower(),val)
    }

    if("chch_sv_hassaidattack" in newquery)
    {
        if(newquery.chch_sv_hassaidattack.tointeger() != 1)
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
		name = "ChCh_SV_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "producer" ],
		],
		responses =
		[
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
		name = "ChCh_SV_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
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
		name = "ChCh_SV_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/TakeSubMachineGun01.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_SV_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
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
		name = "ChCh_SV_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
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
		name = "ChCh_SV_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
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
		name = "ChCh_SV_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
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
		name = "ChCh_SV_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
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
		name = "ChCh_SV_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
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

	{
		name = "ChCh_SV_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "producer" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/Producer/BattleCry01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Producer/BattleCry02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Producer/BattleCryTank01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot it! Shoot it!
            {   scenename = "scenes/Producer/BattleCryTank04.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/Producer/BattleCryTank05.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Don't stop shooting!
            {   scenename = "scenes/Producer/BattleCryTank06.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Kill it! Kill it!
            {   scenename = "scenes/Producer/BattleCryTank07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot the shit out of that thing.
            {   scenename = "scenes/Producer/BattleCryTank08.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Okay, shoot the shit out of that thing.
            {   scenename = "scenes/Producer/WorldC1M2B27.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //You're a nice one.
            {   scenename = "scenes/Producer/WorldC1M2B28.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
            {   scenename = "scenes/Producer/ReviveFriendA05.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //What's up?
            {   scenename = "scenes/Producer/ReviveFriendA06.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Can you move your legs?
            {   scenename = "scenes/Producer/ReviveFriendA07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Are you done laying around now?
            {   scenename = "scenes/Producer/ReviveFriendA09.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //What's up with that?
            {   scenename = "scenes/Producer/ReviveFriendA10.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //So what is wrong with you?
            {   scenename = "scenes/Producer/ReviveFriendA13.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Can't you suck it up?
            {   scenename = "scenes/Producer/ReviveFriendA16.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Are you crying?
            {   scenename = "scenes/Producer/ReviveFriendA22.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Can you man up?
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_SV_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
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
		name = "ChCh_SV_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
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
		name = "ChCh_SV_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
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
		name = "ChCh_SV_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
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
		name = "ChCh_GG_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/ScenarioJoin01.vcd",   }  //What's up?
            {   scenename = "scenes/Gambler/ScenarioJoin02.vcd",   }  //Hello!
            {   scenename = "scenes/Gambler/ScenarioJoin03.vcd",   }  //Hello!
            {   scenename = "scenes/Gambler/ScenarioJoin04.vcd",   }  //Hey.
            {   scenename = "scenes/Gambler/ScenarioJoin05.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/Gambler/ScenarioJoin06.vcd",   }  //Hey, I'm here.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/TakePistol01.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/Gambler/WorldC1M1B31.vcd",   }  //Pistol!
            {   scenename = "scenes/Gambler/WorldC1M1B32.vcd",   }  //Grabbing a pistol.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/TakeSubMachineGun01.vcd",   }  //A machinegun.
            {   scenename = "scenes/Gambler/TakeSubMachineGun02.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/TakeShotgun01.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/Gambler/TakeShotgun02.vcd",   }  //Shotgun.
            {   scenename = "scenes/Gambler/TakeShotgun03.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/Gambler/TakeAutoShotgun01.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/Gambler/TakeAutoShotgun02.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/Gambler/TakeAutoShotgun03.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/Gambler/WorldC1M1B25.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/TakeAssaultRifle01.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/Gambler/TakeAssaultRifle02.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/Gambler/TakeAssaultRifle03.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Gambler/TakeAssaultRifle04.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/Gambler/TakeSniper02.vcd",   }  //I'll snipe.
            {   scenename = "scenes/Gambler/TakeSniper03.vcd",   }  //I'll snipe.
            {   scenename = "scenes/Gambler/TakeSniper04.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/MeleeWeapons04.vcd",   }  //Got a chainsaw.
            {   scenename = "scenes/Gambler/WorldC1M1B24.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Gambler/WorldC1M1B27.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Gambler/WorldC1M1B34.vcd",   }  //I'm not playing now.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/DLC1_M6004.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Gambler/DLC1_M6005.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Gambler/DLC1_M6006.vcd",   }  //Taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
			[ "who", "gambler" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Gambler/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Gambler/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Gambler/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Gambler/HurtCritical05.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Gambler/HurtCritical06.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Gambler/HurtCritical07.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Gambler/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/Gambler/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/Gambler/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/Gambler/HurtMajor04.vcd",   }  //[pain noise - ugh]
            {   scenename = "scenes/Gambler/HurtMajor05.vcd",   }
            {   scenename = "scenes/Gambler/HurtMajor06.vcd",   }
            {   scenename = "scenes/Gambler/HurtMajor07.vcd",   }
            {   scenename = "scenes/Gambler/HurtMajor08.vcd",   }
            {   scenename = "scenes/Gambler/HurtMajor09.vcd",   }
            {   scenename = "scenes/Gambler/HurtMajor10.vcd",   }
            {   scenename = "scenes/Gambler/HurtMajor11.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "gambler" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/Gambler/BattleCry01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Gambler/BattleCry02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Gambler/BattleCry03.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Gambler/BattleCry04.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Gambler/BattleCryTank04.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot it! Shoot it!
            {   scenename = "scenes/Gambler/BattleCryTank07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/Gambler/WorldC1M1B24.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //You're a nice one.
            {   scenename = "scenes/Gambler/WorldC1M1B34.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
			[ "who", "gambler" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/Taunt01.vcd",   }  //Who's barking now?
            {   scenename = "scenes/Gambler/Taunt02.vcd",   }  //Oh hell yes!
            {   scenename = "scenes/Gambler/Taunt03.vcd",   }  //What's up with that?
            {   scenename = "scenes/Gambler/Taunt04.vcd",   }  //Where's the love, where's the love?!
            {   scenename = "scenes/Gambler/Taunt05.vcd",   }  //Yeah right.
            {   scenename = "scenes/Gambler/Taunt06.vcd",   }  //Yeah, thats right. [grim, determined]
            {   scenename = "scenes/Gambler/Taunt07.vcd",   }  //Forget about it.
            {   scenename = "scenes/Gambler/Taunt08.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Gambler/Taunt09.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Gambler/Hurrah01.vcd",   }  //Woo - haha, we are kickin' it!
            {   scenename = "scenes/Gambler/Hurrah02.vcd",   }  //We're really doing this!
            {   scenename = "scenes/Gambler/Hurrah03.vcd",   }  //We kicked some ass.
            {   scenename = "scenes/Gambler/Hurrah04.vcd",   }  //We kick ass, yes we did. Woo!
            {   scenename = "scenes/Gambler/Hurrah05.vcd",   }  //Alright, this party is over.
            {   scenename = "scenes/Gambler/Hurrah06.vcd",   }  //Woo! We are going to make it!
            {   scenename = "scenes/Gambler/Hurrah07.vcd",   }  //Shit, we re all right!
            {   scenename = "scenes/Gambler/Hurrah08.vcd",   }  //Woo - we are doing all right.
            {   scenename = "scenes/Gambler/Hurrah09.vcd",   }  //Okay. We can do this, we can do this.
            {   scenename = "scenes/Gambler/Hurrah10.vcd",   }  //Oh yeah, oh yeah, oh yeah.
            {   scenename = "scenes/Gambler/Hurrah11.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Gambler/PositiveNoise03.vcd",   }  //Thanks to you guys, I am the baddest woman alive!
            {   scenename = "scenes/Gambler/PositiveNoise07.vcd",   }  //That is what we're here for!
            {   scenename = "scenes/Gambler/PositiveNoise08.vcd",   }  //Woo! Keep that up and we are out of here!
            {   scenename = "scenes/Gambler/TransitionClose04.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/Gambler/TransitionClose05.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/Reloading03.vcd",   }  //I'm Reloading!
            {   scenename = "scenes/Gambler/Reloading04.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/Reloading05.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/Reloading06.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/Reloading07.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/ReloadingQuiet01.vcd",   }  //Reloading.
            {   scenename = "scenes/Gambler/ReloadingQuiet02.vcd",   }  //Reloading.
            {   scenename = "scenes/Gambler/ReloadingQuiet03.vcd",   }  //Wait, reloading.
            {   scenename = "scenes/Gambler/ReloadIntense01.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/ReloadIntense02.vcd",   }  //Reloading!
            {   scenename = "scenes/Gambler/ReloadIntense03.vcd",   }  //Reloading here!
            {   scenename = "scenes/Gambler/ReloadIntense04.vcd",   }  //Reloading here!
            {   scenename = "scenes/Gambler/ReloadIntense05.vcd",   }  //Reloading here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/WaitHere01.vcd",   }  //Wait here!
            {   scenename = "scenes/Gambler/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Gambler/WaitHere03.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Gambler/WaitHere04.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Gambler/WaitHere05.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Gambler/HealOtherCombat01.vcd",   }  //Hold on!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_GG_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
			[ "who", "gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/MoveOn02.vcd",   }  //Time to get going.
            {   scenename = "scenes/Gambler/MoveOn03.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/Gambler/MoveOn01.vcd",   }  //Let's go.
            {   scenename = "scenes/Gambler/ReviveFriendB01.vcd",   }  //Well let's go.
            {   scenename = "scenes/Gambler/ReviveFriendB09.vcd",   }  //And let's go!
            {   scenename = "scenes/Gambler/HurryUp04.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/Gambler/ImWithYou04.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/ScenarioJoin01.vcd",   }  //What's up?
            {   scenename = "scenes/Coach/ScenarioJoin02.vcd",   }  //Hello!
            {   scenename = "scenes/Coach/ScenarioJoin03.vcd",   }  //Hello!
            {   scenename = "scenes/Coach/ScenarioJoin04.vcd",   }  //Hey.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/TakePistol01.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/Coach/TakePistol02.vcd",   }  //Pistol!
            {   scenename = "scenes/Coach/TakePistol03.vcd",   }  //Grabbing a pistol.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/TakeSubMachineGun01.vcd",   }  //A machinegun.
            {   scenename = "scenes/Coach/TakeSubMachineGun02.vcd",   }  //A machinegun.
            {   scenename = "scenes/Coach/TakeSubMachineGun03.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/TakeShotgun01.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/Coach/TakeShotgun02.vcd",   }  //Shotgun.
            {   scenename = "scenes/Coach/TakeShotgun03.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/Coach/TakeAutoShotgun01.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/Coach/TakeAutoShotgun02.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/Coach/TakeAutoShotgun03.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/TakeAssaultRifle01.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/Coach/TakeAssaultRifle02.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/Coach/TakeAssaultRifle03.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Coach/TakeAssaultRifle04.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Coach/TakeAssaultRifle05.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/Coach/TakeSniper02.vcd",   }  //I'll snipe.
            {   scenename = "scenes/Coach/TakeSniper03.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/MeleeWeapons04.vcd",   }  //Got a chainsaw.
            {   scenename = "scenes/Coach/TakeMelee04.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Coach/TakeAssaultRifle02.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Coach/WorldC1M1B80.vcd",   }  //I'm not playing now.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/DLC1_M6002.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Coach/DLC1_M6003.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Coach/DLC1_M6004.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Coach/DLC1_M6005.vcd",   }  //Taking the big gun.
            {   scenename = "scenes/Coach/DLC1_M6006.vcd",   }  //Taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
			[ "who", "Coach" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtCritical05.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtCritical06.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtCritical07.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtCritical08.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Coach/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/Coach/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/Coach/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/Coach/HurtMajor04.vcd",   }  //[pain noise - ugh]
            {   scenename = "scenes/Coach/HurtMajor05.vcd",   }
            {   scenename = "scenes/Coach/HurtMajor06.vcd",   }
            {   scenename = "scenes/Coach/HurtMajor07.vcd",   }
            {   scenename = "scenes/Coach/HurtMajor08.vcd",   }
            {   scenename = "scenes/Coach/HurtMajor09.vcd",   }
            {   scenename = "scenes/Coach/HurtMajor10.vcd",   }
            {   scenename = "scenes/Coach/HurtMajor11.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "Coach" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/Coach/BattleCry01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry03.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry04.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry05.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry06.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry08.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCry09.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Coach/BattleCryTank01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot it! Shoot it!
            {   scenename = "scenes/Coach/BattleCryTank02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/Coach/BattleCryTank05.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/Coach/BattleCryTank05.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
			[ "who", "Coach" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/Taunt01.vcd",   }  //Who's barking now?
            {   scenename = "scenes/Coach/Taunt02.vcd",   }  //Oh hell yes!
            {   scenename = "scenes/Coach/Taunt03.vcd",   }  //What's up with that?
            {   scenename = "scenes/Coach/Taunt04.vcd",   }  //Where's the love, where's the love?!
            {   scenename = "scenes/Coach/Taunt05.vcd",   }  //Yeah right.
            {   scenename = "scenes/Coach/Taunt06.vcd",   }  //Yeah, thats right. [grim, determined]
            {   scenename = "scenes/Coach/Taunt07.vcd",   }  //Forget about it.
            {   scenename = "scenes/Coach/Taunt08.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Coach/Hurrah19.vcd",   }  //Woo - haha, we are kickin' it!
            {   scenename = "scenes/Coach/Hurrah06.vcd",   }  //We're really doing this!
            {   scenename = "scenes/Coach/Hurrah12.vcd",   }  //We kicked some ass.
            {   scenename = "scenes/Coach/Hurrah21.vcd",   }  //We kick ass, yes we did. Woo!
            {   scenename = "scenes/Coach/Hurrah05.vcd",   }  //Alright, this party is over.
            {   scenename = "scenes/Coach/Hurrah06.vcd",   }  //Woo! We are going to make it!
            {   scenename = "scenes/Coach/Hurrah07.vcd",   }  //Shit, we re all right!
            {   scenename = "scenes/Coach/Hurrah08.vcd",   }  //Woo - we are doing all right.
            {   scenename = "scenes/Coach/Hurrah09.vcd",   }  //Okay. We can do this, we can do this.
            {   scenename = "scenes/Coach/Hurrah10.vcd",   }  //Oh yeah, oh yeah, oh yeah.
            {   scenename = "scenes/Coach/Hurrah11.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Coach/PositiveNoise03.vcd",   }  //Thanks to you guys, I am the baddest woman alive!
            {   scenename = "scenes/Coach/PositiveNoise07.vcd",   }  //That is what we're here for!
            {   scenename = "scenes/Coach/PositiveNoise08.vcd",   }  //Woo! Keep that up and we are out of here!
            {   scenename = "scenes/Coach/Laughter22.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/Coach/Laughter23.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/Reloading03.vcd",   }  //I'm Reloading!
            {   scenename = "scenes/Coach/Reloading04.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/Reloading05.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/Reloading06.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/Reloading07.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/ReloadingQuiet01.vcd",   }  //Reloading.
            {   scenename = "scenes/Coach/ReloadingQuiet02.vcd",   }  //Reloading.
            {   scenename = "scenes/Coach/ReloadingQuiet03.vcd",   }  //Wait, reloading.
            {   scenename = "scenes/Coach/ReloadingQuiet04.vcd",   }  //Wait, reloading.
            {   scenename = "scenes/Coach/ReloadingQuiet05.vcd",   }  //Wait, reloading.
            {   scenename = "scenes/Coach/ReloadingQuiet06.vcd",   }  //Wait, reloading.
            {   scenename = "scenes/Coach/ReloadIntense01.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/ReloadIntense02.vcd",   }  //Reloading!
            {   scenename = "scenes/Coach/ReloadIntense03.vcd",   }  //Reloading here!
            {   scenename = "scenes/Coach/ReloadIntense04.vcd",   }  //Reloading here!
            {   scenename = "scenes/Coach/ReloadIntense05.vcd",   }  //Reloading here!
            {   scenename = "scenes/Coach/ReloadIntense06.vcd",   }  //Reloading here!
            {   scenename = "scenes/Coach/ReloadIntense07.vcd",   }  //Reloading here!
            {   scenename = "scenes/Coach/ReloadIntense08.vcd",   }  //Reloading here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/WaitHere01.vcd",   }  //Wait here!
            {   scenename = "scenes/Coach/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Coach/WaitHere03.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Coach/WaitHere04.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Coach/WaitHere05.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Coach/WaitHere06.vcd",   }  //Hold on!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_CC_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/MoveOn01.vcd",   }  //Time to get going.
            {   scenename = "scenes/Coach/MoveOn03.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/Coach/MoveOn04.vcd",   }  //Let's go.
            {   scenename = "scenes/Coach/MoveOn07.vcd",   }  //Well let's go.
            {   scenename = "scenes/Coach/MoveOn08.vcd",   }  //And let's go!
            {   scenename = "scenes/Coach/HurryUp06.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/Coach/ImWithYou05.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/ScenarioJoin01.vcd",   }  //What's up?
            {   scenename = "scenes/Mechanic/ScenarioJoin02.vcd",   }  //Hello!
            {   scenename = "scenes/Mechanic/ScenarioJoin03.vcd",   }  //Hello!
            {   scenename = "scenes/Mechanic/ScenarioJoin04.vcd",   }  //Hey.
            {   scenename = "scenes/Mechanic/ScenarioJoin05.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/Mechanic/ScenarioJoin06.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/Mechanic/ScenarioJoin07.vcd",   }  //Hey, I'm here.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/TakePistol01.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/Mechanic/TakePistol05.vcd",   }  //Pistol!
            {   scenename = "scenes/Mechanic/TakeMelee05.vcd",   }  //Grabbing a pistol.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/TakeSubMachineGun01.vcd",   }  //A machinegun.
            {   scenename = "scenes/Mechanic/TakeSubMachineGun02.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/TakeShotgun01.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/Mechanic/TakeShotgun02.vcd",   }  //Shotgun.
            {   scenename = "scenes/Mechanic/TakeShotgun03.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/Mechanic/TakeAutoShotgun01.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/Mechanic/TakeAutoShotgun02.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/Mechanic/TakeAutoShotgun03.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/TakeAssaultRifle01.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/Mechanic/TakeAssaultRifle02.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/Mechanic/TakeAssaultRifle03.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Mechanic/TakeAssaultRifle04.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Mechanic/TakeAssaultRifle05.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/Mechanic/TakeSniper02.vcd",   }  //I'll snipe.
            {   scenename = "scenes/Mechanic/TakeSniper03.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/MeleeWeapons06.vcd",   }  //Got a chainsaw.
            {   scenename = "scenes/Mechanic/MeleeWeapons41.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Mechanic/TakeMelee04.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Mechanic/MeleeWeapons42.vcd",   }  //I'm not playing now.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/DLC1_M6007.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Mechanic/DLC1_M6010.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Mechanic/DLC1_M6011.vcd",   }  //Taking the big gun.
            {   scenename = "scenes/Mechanic/DLC1_M6012.vcd",   }  //Taking the big gun.
            {   scenename = "scenes/Mechanic/DLC1_M6013.vcd",   }  //Taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
			[ "who", "mechanic" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Mechanic/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Mechanic/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Mechanic/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Mechanic/HurtCritical05.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Mechanic/HurtCritical06.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Mechanic/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/Mechanic/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/Mechanic/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/Mechanic/HurtMajor04.vcd",   }  //[pain noise - ugh]
            {   scenename = "scenes/Mechanic/HurtMajor05.vcd",   }
            {   scenename = "scenes/Mechanic/HurtMajor06.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "mechanic" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/BattleCry01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Mechanic/BattleCry02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Mechanic/BattleCry03.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Mechanic/BattleCry04.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Mechanic/BattleCryTank01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot it! Shoot it!
            {   scenename = "scenes/Mechanic/BattleCryTank02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/Mechanic/BattleCryTank03.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //You're a nice one.
            {   scenename = "scenes/Mechanic/BattleCryTank04.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
            {   scenename = "scenes/Mechanic/BattleCryTank05.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
            {   scenename = "scenes/Mechanic/BattleCryTank06.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
            {   scenename = "scenes/Mechanic/BattleCryTank07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
            {   scenename = "scenes/Mechanic/BattleCryTank08.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
			[ "who", "mechanic" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/Taunt01.vcd",   }  //Who's barking now?
            {   scenename = "scenes/Mechanic/Taunt02.vcd",   }  //Oh hell yes!
            {   scenename = "scenes/Mechanic/Taunt03.vcd",   }  //What's up with that?
            {   scenename = "scenes/Mechanic/Taunt04.vcd",   }  //Where's the love, where's the love?!
            {   scenename = "scenes/Mechanic/Taunt05.vcd",   }  //Yeah right.
            {   scenename = "scenes/Mechanic/Taunt06.vcd",   }  //Yeah, thats right. [grim, determined]
            {   scenename = "scenes/Mechanic/Taunt07.vcd",   }  //Forget about it.
            {   scenename = "scenes/Mechanic/Taunt08.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Mechanic/Hurrah08.vcd",   }  //Woo - haha, we are kickin' it!
            {   scenename = "scenes/Mechanic/Hurrah09.vcd",   }  //We're really doing this!
            {   scenename = "scenes/Mechanic/Hurrah10.vcd",   }  //We kicked some ass.
            {   scenename = "scenes/Mechanic/Hurrah11.vcd",   }  //We kick ass, yes we did. Woo!
            {   scenename = "scenes/Mechanic/Hurrah14.vcd",   }  //Alright, this party is over.
            {   scenename = "scenes/Mechanic/Hurrah06.vcd",   }  //Woo! We are going to make it!
            {   scenename = "scenes/Mechanic/Hurrah07.vcd",   }  //Shit, we re all right!
            {   scenename = "scenes/Mechanic/PositiveNoise02.vcd",   }  //Woo - we are doing all right.
            {   scenename = "scenes/Mechanic/PositiveNoise04.vcd",   }  //Okay. We can do this, we can do this.
            {   scenename = "scenes/Mechanic/PositiveNoise07.vcd",   }  //Oh yeah, oh yeah, oh yeah.
            {   scenename = "scenes/Mechanic/Hurrah18.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Mechanic/PositiveNoise03.vcd",   }  //Thanks to you guys, I am the baddest woman alive!
            {   scenename = "scenes/Mechanic/PositiveNoise01.vcd",   }  //That is what we're here for!
            {   scenename = "scenes/Mechanic/PositiveNoise03.vcd",   }  //Woo! Keep that up and we are out of here!
            {   scenename = "scenes/Mechanic/TransitionClose04.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/Mechanic/DLC1_C6M1_Celebration02.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/Mechanic/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/Mechanic/Reloading03.vcd",   }  //I'm Reloading!
            {   scenename = "scenes/Mechanic/Reloading04.vcd",   }  //Reloading!
            {   scenename = "scenes/Mechanic/Reloading05.vcd",   }  //Reloading!
            {   scenename = "scenes/Mechanic/Reloading06.vcd",   }  //Reloading!
            {   scenename = "scenes/Mechanic/ReloadingQuiet01.vcd",   }  //Reloading.
            {   scenename = "scenes/Mechanic/ReloadingQuiet02.vcd",   }  //Reloading.
            {   scenename = "scenes/Mechanic/ReloadIntense01.vcd",   }  //Reloading!
            {   scenename = "scenes/Mechanic/ReloadIntense02.vcd",   }  //Reloading!
            {   scenename = "scenes/Mechanic/ReloadIntense03.vcd",   }  //Reloading here!
            {   scenename = "scenes/Mechanic/ReloadIntense04.vcd",   }  //Reloading here!
            {   scenename = "scenes/Mechanic/ReloadIntense05.vcd",   }  //Reloading here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/WaitHere01.vcd",   }  //Wait here!
            {   scenename = "scenes/Mechanic/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Mechanic/WaitHere03.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Mechanic/WaitHere04.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Mechanic/HealOtherCombat01.vcd",   }  //Hold on!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MM_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
			[ "who", "mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/MoveOn01.vcd",   }  //Time to get going.
            {   scenename = "scenes/Mechanic/MoveOn02.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/Mechanic/LeadOn01.vcd",   }  //Let's go.
            {   scenename = "scenes/Mechanic/ReviveFriendB01.vcd",   }  //Well let's go.
            {   scenename = "scenes/Mechanic/ReviveFriendB03.vcd",   }  //And let's go!
            {   scenename = "scenes/Mechanic/HurryUp03.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/Mechanic/ImWithYou03.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/ScenarioJoin02.vcd",   }  //What's up?
            {   scenename = "scenes/TeenGirl/ScenarioJoin07.vcd",   }  //Hello!
            {   scenename = "scenes/TeenGirl/ScenarioJoin12.vcd",   }  //Hello!
            {   scenename = "scenes/TeenGirl/ScenarioJoin13.vcd",   }  //Hey.
            {   scenename = "scenes/TeenGirl/ScenarioJoin14.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/TeenGirl/ScenarioJoin15.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/TeenGirl/ScenarioJoin16.vcd",   }  //Hey, I'm here.
            {   scenename = "scenes/TeenGirl/ScenarioJoin21.vcd",   }  //Hey, I'm here.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/TakePistol03.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/TeenGirl/ReactionNegativeSpecial11.vcd",   }  //Pistol!
            {   scenename = "scenes/TeenGirl/YouAreWelcome16.vcd",   }  //Grabbing a pistol.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/TakeSubMachineGun03.vcd",   }  //A machinegun.
            {   scenename = "scenes/TeenGirl/TakeSubMachineGun04.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/TakeShotgun01.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/TeenGirl/TakeShotgun02.vcd",   }  //Shotgun.
            {   scenename = "scenes/TeenGirl/TakeShotgun03.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/TeenGirl/TakeShotgun04.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/TeenGirl/TakeShotgun05.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/TeenGirl/TakeAutoShotgun01.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/TeenGirl/TakeAutoShotgun02.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/TeenGirl/TakeAutoShotgun03.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/TeenGirl/TakeAutoShotgun04.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/TeenGirl/TakeAutoShotgun05.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/TeenGirl/TakeAutoShotgun06.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle01.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle02.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle03.vcd",   }  //Rifle for me.
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle04.vcd",   }  //Rifle for me.
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle05.vcd",   }  //Rifle for me.
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle06.vcd",   }  //Rifle for me.
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle07.vcd",   }  //Rifle for me.
            {   scenename = "scenes/TeenGirl/TakeAssaultRifle08.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/TeenGirl/TakeSniper02.vcd",   }  //I'll snipe.
            {   scenename = "scenes/TeenGirl/TakeSniper04.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/Taunt29.vcd",   }  //Got a chainsaw.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/TakeSubMachineGun01.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/TeenGirl/TakeSubMachineGun05.vcd",   }  //I'm taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
			[ "who", "teengirl" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/TeenGirl/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/TeenGirl/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/TeenGirl/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/TeenGirl/HurtCritical05.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/TeenGirl/HurtCritical06.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/TeenGirl/HurtCritical07.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/TeenGirl/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/TeenGirl/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/TeenGirl/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/TeenGirl/HurtMajor04.vcd",   }  //[pain noise - ugh]
            {   scenename = "scenes/TeenGirl/HurtMajor05.vcd",   }
            {   scenename = "scenes/TeenGirl/HurtMajor06.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "teengirl" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/Taunt02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/TeenGirl/Taunt20.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/TeenGirl/Taunt25.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot it! Shoot it!
            {   scenename = "scenes/TeenGirl/Taunt28.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/TeenGirl/Taunt29.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Don't stop shooting!
            {   scenename = "scenes/TeenGirl/Taunt31.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Kill it! Kill it!
            {   scenename = "scenes/TeenGirl/Taunt34.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot the shit out of that thing.
            {   scenename = "scenes/TeenGirl/Taunt39.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Okay, shoot the shit out of that thing.
            {   scenename = "scenes/TeenGirl/positivenoise02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  
            {   scenename = "scenes/TeenGirl/positivenoise14.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  
            {   scenename = "scenes/TeenGirl/negativenoise07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
            {   scenename = "scenes/TeenGirl/negativenoise09.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
            {   scenename = "scenes/TeenGirl/negativenoise10.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
            {   scenename = "scenes/TeenGirl/negativenoise15.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
            {   scenename = "scenes/TeenGirl/genericresponses37.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
            {   scenename = "scenes/TeenGirl/genericresponses32.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
            {   scenename = "scenes/TeenGirl/dlc1_c6m1_initialmeeting14.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
            {   scenename = "scenes/TeenGirl/dlc1_c6m1_initialmeeting15.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  } 
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
			[ "who", "teengirl" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/Hurrah22.vcd",   } 
            {   scenename = "scenes/TeenGirl/Hurrah34.vcd",   } 
            {   scenename = "scenes/TeenGirl/hurrah56.vcd",   } 
            {   scenename = "scenes/TeenGirl/NiceJob01.vcd",   } 
            {   scenename = "scenes/TeenGirl/NiceJob06.vcd",   } 
            {   scenename = "scenes/TeenGirl/NiceJob08.vcd",   } 
            {   scenename = "scenes/TeenGirl/NiceJob21.vcd",   } 
            {   scenename = "scenes/TeenGirl/NiceJob22.vcd",   } 
            {   scenename = "scenes/TeenGirl/NiceJob23.vcd",   } 
            {   scenename = "scenes/TeenGirl/NiceJob43.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt02.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt18.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt20.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt28.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt29.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt30.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt31.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt34.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt35.vcd",   } 
            {   scenename = "scenes/TeenGirl/Taunt39.vcd ",   } 
            {   scenename = "scenes/TeenGirl/SafeSpotAheadReaction08.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/TeenGirl/SafeSpotAheadReaction14.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/TeenGirl/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/TeenGirl/Reloading03.vcd",   }  //I'm Reloading!
            {   scenename = "scenes/TeenGirl/Reloading04.vcd",   }  //Reloading!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/WaitHere01.vcd",   }  //Wait here!
            {   scenename = "scenes/TeenGirl/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/TeenGirl/HealOtherCombat01.vcd",   }  //Hold on!
            {   scenename = "scenes/TeenGirl/CoverMe05.vcd",   }  //Cover me please.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_ZZ_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
			[ "who", "teengirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/MoveOn02.vcd",   }  //Time to get going.
            {   scenename = "scenes/TeenGirl/MoveOn03.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/TeenGirl/MoveOn05.vcd",   }  //Let's go.
            {   scenename = "scenes/TeenGirl/ReviveFriendB01.vcd",   }  //Well let's go.
            {   scenename = "scenes/TeenGirl/ReviveFriendB04.vcd",   }  //And let's go!
            {   scenename = "scenes/TeenGirl/HurryUp01.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/TeenGirl/ImWithYou10.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/ScenarioJoin01.vcd",   }  //What's up?
            {   scenename = "scenes/NamVet/ScenarioJoin02.vcd",   }  //Hello!
            {   scenename = "scenes/NamVet/ScenarioJoin03.vcd",   }  //Hello!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/TakePistol01.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/NamVet/TakePistol02.vcd",   }  //Pistol!
            {   scenename = "scenes/NamVet/TakePistol04.vcd",   }  //Grabbing a pistol.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/TakeSubMachineGun01.vcd",   }  //A machinegun.
            {   scenename = "scenes/NamVet/TakeSubMachineGun02.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/TakeShotgun01.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/NamVet/TakeShotgun02.vcd",   }  //Shotgun.
            {   scenename = "scenes/NamVet/TakeShotgun03.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/NamVet/GnericWeaponPickup01.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/NamVet/TakeAutoShotgun01.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/NamVet/TakeAutoShotgun02.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/NamVet/TakeAutoShotgun05.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/TakeAssaultRifle01.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/NamVet/TakeAssaultRifle02.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/NamVet/TakeAssaultRifle03.vcd",   }  //Rifle for me.
            {   scenename = "scenes/NamVet/TakeAssaultRifle04.vcd",   }  //Rifle for me.
            {   scenename = "scenes/NamVet/TakeAssaultRifle05.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/NamVet/TakeSniper02.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Hurrah18.vcd",   }  //Got a chainsaw.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Hurrah18.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/NamVet/Laughter04.vcd",   }  //I'm taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
			[ "who", "namvet" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical05.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical06.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical07.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical08.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtCritical09.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/NamVet/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/NamVet/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/NamVet/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/NamVet/HurtMajor04.vcd",   }  //[pain noise - ugh]
            {   scenename = "scenes/NamVet/HurtMajor05.vcd",   }
            {   scenename = "scenes/NamVet/HurtMajor06.vcd",   }
            {   scenename = "scenes/NamVet/HurtMajor07.vcd",   }
            {   scenename = "scenes/NamVet/HurtMajor08.vcd",   }
            {   scenename = "scenes/NamVet/HurtMajor09.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "namvet" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Taunt01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/NamVet/Taunt02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/NamVet/Taunt07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/NamVet/Taunt08.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/NamVet/Taunt09.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
			[ "who", "namvet" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Taunt01.vcd",   }  //Who's barking now?
            {   scenename = "scenes/NamVet/Taunt02.vcd",   }  //Oh hell yes!
            {   scenename = "scenes/NamVet/Taunt07.vcd",   }  //What's up with that?
            {   scenename = "scenes/NamVet/Taunt08.vcd",   }  //Where's the love, where's the love?!
            {   scenename = "scenes/NamVet/Taunt09.vcd",   }  //Yeah right.
            {   scenename = "scenes/NamVet/PositiveNoise03.vcd",   }  //Yeah, thats right. [grim, determined]
            {   scenename = "scenes/NamVet/Hurrah02.vcd",   }  //We kicked some ass.
            {   scenename = "scenes/NamVet/Hurrah03.vcd",   }  //We kick ass, yes we did. Woo!
            {   scenename = "scenes/NamVet/Hurrah05.vcd",   }  //Alright, this party is over.
            {   scenename = "scenes/NamVet/Hurrah20.vcd",   }  //Woo! We are going to make it!
            {   scenename = "scenes/NamVet/Hurrah18.vcd",   }  //Shit, we re all right!
            {   scenename = "scenes/NamVet/PlayerTransitionClose03.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/NamVet/SafeSpotAheadReaction04.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/NamVet/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/NamVet/Reloading03.vcd",   }  //I'm Reloading!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/WaitHere01.vcd",   }  //Wait here!
            {   scenename = "scenes/NamVet/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/NamVet/WaitHere03.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/NamVet/WaitHere04.vcd",   }  //Okay, wait here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_QX_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
			[ "who", "namvet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/MoveOn03.vcd",   }  //Time to get going.
            {   scenename = "scenes/NamVet/MoveOn04.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/NamVet/MoveOn06.vcd",   }  //Let's go.
            {   scenename = "scenes/NamVet/MoveOn08.vcd",   }  //Well let's go.
            {   scenename = "scenes/NamVet/MoveOn09.vcd",   }  //And let's go!
            {   scenename = "scenes/NamVet/HurryUp04.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/NamVet/PlayerTransitionClose02.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/ScenarioJoin01.vcd",   }  //What's up?
            {   scenename = "scenes/Manager/ScenarioJoin02.vcd",   }  //Hello!
            {   scenename = "scenes/Manager/ScenarioJoin03.vcd",   }  //Hello!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/TakePistol01.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/Manager/TakePistol02.vcd",   }  //Pistol!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/TakeSubMachineGun01.vcd",   }  //A machinegun.
            {   scenename = "scenes/Manager/TakeSubMachineGun02.vcd",   }  //A machinegun.
            {   scenename = "scenes/Manager/TakeSubMachineGun03.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/TakeShotgun01.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/Manager/TakeAutoShotgun04.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/Manager/TakeAutoShotgun01.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/Manager/TakeAutoShotgun02.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/Manager/TakeAutoShotgun03.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/Manager/TakeAutoShotgun05.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/TakeAssaultRifle01.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/Manager/TakeAssaultRifle02.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/Manager/TakeAssaultRifle03.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Manager/TakeAssaultRifle04.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Manager/TakeAssaultRifle05.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/Manager/TakeSniper02.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/Taunt07.vcd",   }  //Got a chainsaw.
            {   scenename = "scenes/Manager/Taunt08.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Manager/Taunt09.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Manager/Taunt10.vcd",   }  //I'm not playing now.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/WorldHospital0509.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Manager/Generic16.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Manager/WorldHospital0504.vcd",   }  //Taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
			[ "who", "manager" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Manager/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Manager/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Manager/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Manager/HurtCritical05.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Manager/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/Manager/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/Manager/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/Manager/HurtMajor04.vcd",   }  //[pain noise - ugh]
            {   scenename = "scenes/Manager/HurtMajor05.vcd",   }
            {   scenename = "scenes/Manager/HurtMajor06.vcd",   }
            {   scenename = "scenes/Manager/HurtMajor07.vcd",   }
            {   scenename = "scenes/Manager/HurtMajor08.vcd",   }
            {   scenename = "scenes/Manager/HurtMajor09.vcd",   }
            {   scenename = "scenes/Manager/HurtMajor10.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "manager" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/Manager/Hurrah14.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Manager/Hurrah15.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Manager/Taunt03.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Manager/Taunt05.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Manager/Taunt06.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Shoot it! Shoot it!
            {   scenename = "scenes/Manager/Taunt07.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Light it up!
            {   scenename = "scenes/Manager/Taunt08.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //You're a nice one.
            {   scenename = "scenes/Manager/Taunt09.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
            {   scenename = "scenes/Manager/Taunt10.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //Let's see how you handle.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
			[ "who", "manager" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/Taunt01.vcd",   }  //Who's barking now?
            {   scenename = "scenes/Manager/Taunt02.vcd",   }  //Oh hell yes!
            {   scenename = "scenes/Manager/Taunt03.vcd",   }  //What's up with that?
            {   scenename = "scenes/Manager/Taunt04.vcd",   }  //Where's the love, where's the love?!
            {   scenename = "scenes/Manager/Taunt05.vcd",   }  //Yeah right.
            {   scenename = "scenes/Manager/Taunt06.vcd",   }  //Yeah, thats right. [grim, determined]
            {   scenename = "scenes/Manager/Taunt07.vcd",   }  //Forget about it.
            {   scenename = "scenes/Manager/Taunt08.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Manager/Taunt09.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Manager/Taunt10.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Manager/Hurrah01.vcd",   }  //Woo - haha, we are kickin' it!
            {   scenename = "scenes/Manager/Hurrah02.vcd",   }  //We're really doing this!
            {   scenename = "scenes/Manager/Hurrah03.vcd",   }  //We kicked some ass.
            {   scenename = "scenes/Manager/Hurrah05.vcd",   }  //We kick ass, yes we did. Woo!
            {   scenename = "scenes/Manager/Hurrah06.vcd",   }  //Alright, this party is over.
            {   scenename = "scenes/Manager/Hurrah07.vcd",   }  //Woo! We are going to make it!
            {   scenename = "scenes/Manager/Hurrah08.vcd",   }  //Shit, we re all right!
            {   scenename = "scenes/Manager/Hurrah09.vcd",   }  //Woo - we are doing all right.
            {   scenename = "scenes/Manager/Hurrah10.vcd",   }  //Okay. We can do this, we can do this.
            {   scenename = "scenes/Manager/Hurrah11.vcd",   }  //Oh yeah, oh yeah, oh yeah.
            {   scenename = "scenes/Manager/Hurrah12.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Manager/Hurrah13.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Manager/Hurrah14.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Manager/Hurrah15.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Manager/Hurrah16.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Manager/positivenoise02.vcd",   }  //Thanks to you guys, I am the baddest woman alive!
            {   scenename = "scenes/Manager/positivenoise03.vcd",   }  //That is what we're here for!
            {   scenename = "scenes/Manager/positivenoise04.vcd",   }  //Woo! Keep that up and we are out of here!
            {   scenename = "scenes/Manager/PlayerTransitionClose04.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/Manager/PlayerTransitionClose02.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/Manager/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/Manager/Reloading03.vcd",   }  //I'm Reloading!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/WaitHere01.vcd",   }  //Wait here!
            {   scenename = "scenes/Manager/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Manager/WaitHere03.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Manager/WaitHere04.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Manager/WaitHere05.vcd",   }  //Okay, wait here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_MA_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
			[ "who", "manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/MoveOn02.vcd",   }  //Time to get going.
            {   scenename = "scenes/Manager/MoveOn03.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/Manager/MoveOn04.vcd",   }  //Let's go.
            {   scenename = "scenes/Manager/MoveOn08.vcd",   }  //Well let's go.
            {   scenename = "scenes/Manager/MoveOn01.vcd",   }  //And let's go!
            {   scenename = "scenes/Manager/HurryUp10.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/Manager/HurryUp06.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/ScenarioJoin01.vcd",   }  //What's up?
            {   scenename = "scenes/Biker/ScenarioJoin02.vcd",   }  //Hello!
            {   scenename = "scenes/Biker/ScenarioJoin03.vcd",   }  //Hello!
            {   scenename = "scenes/Biker/ScenarioJoin04.vcd",   }  //Hey.
            {   scenename = "scenes/Biker/DLC1_C6M3_FinaleChat44.vcd",   }  //Hey.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn_Pistol",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Pistol" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/TakePistol01.vcd",   }  //Grabbing the pistol!
            {   scenename = "scenes/Biker/TakePistol02.vcd",   }  //Pistol!
            {   scenename = "scenes/Biker/TakePistol04.vcd",   }  //Grabbing a pistol.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn_SMG",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_SMG" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/TakeSubMachineGun01.vcd",   }  //A machinegun.
            {   scenename = "scenes/Biker/TakeSubMachineGun03.vcd",   }  //A machinegun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn_Shotgun",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Shotgun" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/TakeShotgun02.vcd",   }  //I'll try this shotgun.
            {   scenename = "scenes/Biker/TakeShotgun03.vcd",   }  //Shotgun.
            {   scenename = "scenes/Biker/TakeShotgun04.vcd",   }  //I'll take the shotgun.
            {   scenename = "scenes/Biker/TakeAutoShotgun01.vcd",   }  //Taking the shotgun.
            {   scenename = "scenes/Biker/TakeAutoShotgun02.vcd",   }  //Going with the shotgun.
            {   scenename = "scenes/Biker/TakeAutoShotgun03.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/Biker/TakeAutoShotgun05.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/Biker/TakeAutoShotgun06.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/Biker/TakeAutoShotgun07.vcd",   }  //Shotgun for me.
            {   scenename = "scenes/Biker/TakeAutoShotgun08.vcd",   }  //Shotgun for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn_Rifle",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Rifle" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/TakeAssaultRifle02.vcd",   }  //I'll try this rifle.
            {   scenename = "scenes/Biker/TakeAssaultRifle03.vcd",   }  //Taking the rifle.
            {   scenename = "scenes/Biker/TakeAssaultRifle04.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Biker/TakeAssaultRifle05.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Biker/TakeAssaultRifle07.vcd",   }  //Rifle for me.
            {   scenename = "scenes/Biker/TakeAssaultRifle08.vcd",   }  //Rifle for me.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn_Sniper",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Sniper" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/TakeSniper01.vcd",   }  //I'm going to try this scope out..
            {   scenename = "scenes/Biker/TakeSniper02.vcd",   }  //I'll snipe.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn_Chainsaw",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_Chainsaw" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/Taunt05.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Biker/Taunt06.vcd",   }  //I'm not playing now.
            {   scenename = "scenes/Biker/Taunt07.vcd",   }  //I'm not playing now.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Spawn_M60",
		criteria =
		[
			[ "concept", "ChCh_SV_Spawn_M60" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/TakeAutoShotgun04.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Biker/TakeAssaultRifle01.vcd",   }  //I'm taking the big gun.
            {   scenename = "scenes/Biker/TakeAssaultRifle06.vcd",   }  //Taking the big gun.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Pain",
		criteria =
		[
			[ "concept", "ChCh_SV_Pain" ],
			[ "who", "biker" ],
            [ "speaking", 0 ],
            [ "randomnum", 0, 40 ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/HurtCritical01.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical02.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical03.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical04.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical05.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical06.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical07.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical08.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical09.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical10.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtCritical11.vcd",   }  //[pain noise - loud major pain]
            {   scenename = "scenes/Biker/HurtMajor01.vcd",   }  //[pain noise - huh]
            {   scenename = "scenes/Biker/HurtMajor02.vcd",   }  //[pain noise - ahh]
            {   scenename = "scenes/Biker/HurtMajor03.vcd",   }  //[pain noise - oy]
            {   scenename = "scenes/Biker/HurtMajor04.vcd",   }  //[pain noise - ugh]
            {   scenename = "scenes/Biker/HurtMajor05.vcd",   }
            {   scenename = "scenes/Biker/HurtMajor06.vcd",   }
            {   scenename = "scenes/Biker/HurtMajor07.vcd",   }
            {   scenename = "scenes/Biker/HurtMajor08.vcd",   }
            {   scenename = "scenes/Biker/HurtMajor09.vcd",   }
            {   scenename = "scenes/Biker/HurtMajor10.vcd",   }
            {   scenename = "scenes/Biker/HurtMajor11.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Attack",
		criteria =
		[
			[ "concept", "ChCh_SV_Attack" ],
			[ "who", "biker" ],
            [ "randomnum", 0, 30 ],
            [ "speaking", 0 ],
            [ ChCh_SV_HasSaidAttackedLine ]
		],
		responses =
		[
            {   scenename = "scenes/Biker/Hurrah19.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Hurrah20.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Taunt01.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Taunt02.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Taunt03.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Taunt04.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Taunt08.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Taunt09.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
            {   scenename = "scenes/Biker/Taunt10.vcd", applycontext = {context = "ChCh_SV_HasSaidAttackedLine", value = 1, duration = 10}  }  //[Yell while firing a gun for an extended period of ttime]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Hurrah",
		criteria =
		[
			[ "concept", "ChCh_SV_Hurrah" ],
			[ "who", "biker" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/Taunt01.vcd",   }  //Who's barking now?
            {   scenename = "scenes/Biker/Taunt02.vcd",   }  //Oh hell yes!
            {   scenename = "scenes/Biker/Taunt03.vcd",   }  //What's up with that?
            {   scenename = "scenes/Biker/Taunt04.vcd",   }  //Where's the love, where's the love?!
            {   scenename = "scenes/Biker/Taunt05.vcd",   }  //Yeah right.
            {   scenename = "scenes/Biker/Taunt06.vcd",   }  //Yeah, thats right. [grim, determined]
            {   scenename = "scenes/Biker/Taunt07.vcd",   }  //Forget about it.
            {   scenename = "scenes/Biker/Taunt08.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Biker/Taunt09.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Biker/Taunt10.vcd",   }  //Ohhh shut up!
            {   scenename = "scenes/Biker/Hurrah01.vcd",   }  //Woo - haha, we are kickin' it!
            {   scenename = "scenes/Biker/Hurrah02.vcd",   }  //We're really doing this!
            {   scenename = "scenes/Biker/Hurrah03.vcd",   }  //We kicked some ass.
            {   scenename = "scenes/Biker/Hurrah04.vcd",   }  //We kick ass, yes we did. Woo!
            {   scenename = "scenes/Biker/Hurrah16.vcd",   }  //Alright, this party is over.
            {   scenename = "scenes/Biker/Hurrah11.vcd",   }  //Woo! We are going to make it!
            {   scenename = "scenes/Biker/Hurrah17.vcd",   }  //Shit, we re all right!
            {   scenename = "scenes/Biker/Hurrah18.vcd",   }  //Woo - we are doing all right.
            {   scenename = "scenes/Biker/Hurrah20.vcd",   }  //Okay. We can do this, we can do this.
            {   scenename = "scenes/Biker/Hurrah23.vcd",   }  //Oh yeah, oh yeah, oh yeah.
            {   scenename = "scenes/Biker/Hurrah24.vcd",   }  //Ha! Oh yeah, oh yeah!
            {   scenename = "scenes/Biker/positivenoise02.vcd",   }  //Thanks to you guys, I am the baddest woman alive!
            {   scenename = "scenes/Biker/positivenoise05.vcd",   }  //That is what we're here for!
            {   scenename = "scenes/Biker/ReactionPositive03.vcd",   }  //Live and in the flesh!
            {   scenename = "scenes/Biker/ReactionPositive06.vcd",   }  //All bark, no bite!
            {   scenename = "scenes/Biker/ReactionPositive10.vcd",   }  //All bark, no bite!
            {   scenename = "scenes/Biker/ReactionPositive11.vcd",   }  //All bark, no bite!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_Reload",
		criteria =
		[
			[ "concept", "ChCh_SV_Reload" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/Reloading01.vcd",   }  //Reloading!
            {   scenename = "scenes/Biker/Reloading02.vcd",   }  //Reloading!
            {   scenename = "scenes/Biker/Reloading03.vcd",   }  //I'm Reloading!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_M60Stop",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Stop" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/WaitHere04.vcd",   }  //Wait here!
            {   scenename = "scenes/Biker/WaitHere02.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Biker/WaitHere05.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Biker/WaitHere07.vcd",   }  //Okay, wait here!
            {   scenename = "scenes/Biker/HealOtherCombat01.vcd",   }  //Okay, wait here!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_BB_M60Go",
		criteria =
		[
			[ "concept", "ChCh_SV_M60Go" ],
			[ "who", "biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/MoveOn01.vcd",   }  //Time to get going.
            {   scenename = "scenes/Biker/MoveOn03.vcd",   }  //Come on, lets go!
            {   scenename = "scenes/Biker/MoveOn04.vcd",   }  //Let's go.
            {   scenename = "scenes/Biker/MoveOn05.vcd",   }  //Well let's go.
            {   scenename = "scenes/Biker/MoveOn11.vcd",   }  //And let's go!
            {   scenename = "scenes/Biker/HurryUp04.vcd",   }  //C'mon, let's go!
            {   scenename = "scenes/Biker/ImWithYou10.vcd",   }  //I'm here. Let's go.
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_SV_JockeySpotBlocker",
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
		name = "ChCh_SV_TankSpotBlocker",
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
		name = "ChCh_SV_JockeyAlsoSpotBlocker",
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
		name = "ChCh_SV_JockeyHearBlocker",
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
		name = "ChCh_SV_JockeySpotGambler",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Gambler" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/LookOut01.vcd",   } 
            {   scenename = "scenes/Gambler/LookOut02.vcd",   } 
            {   scenename = "scenes/Gambler/LookOut03.vcd",   } 
            {   scenename = "scenes/Gambler/SeeFallen02.vcd",   } 
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotAutoGambler",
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
            {   scenename = "scenes/Gambler/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  } 
            {   scenename = "scenes/Gambler/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  } 
            {   scenename = "scenes/Gambler/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  } 
            {   scenename = "scenes/Gambler/SeeFallen02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  } 
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotGambler",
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
            {   scenename = "scenes/Gambler/BattleCryTank07.vcd",   }  //HOLY SHIT! BIG FREAKING ZOMBIE!
            {   scenename = "scenes/Gambler/WarnTankC103.vcd",   }  //We have a problem!
            {   scenename = "scenes/Gambler/HeardTanklC102.vcd",   }  //HOLY SHIT! BIG FREAKING ZOMBIE!
            {   scenename = "scenes/Gambler/HeardTanklC110.vcd",   }  //HOLY SHIT! BIG FREAKING ZOMBIE!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotAutoGambler",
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
            {   scenename = "scenes/Gambler/BattleCryTank07.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HOLY SHIT! BIG FREAKING ZOMBIE!
            {   scenename = "scenes/Gambler/WarnTankC103.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //We have a problem!
            {   scenename = "scenes/Gambler/HeardTanklC102.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HOLY SHIT! BIG FREAKING ZOMBIE!
            {   scenename = "scenes/Gambler/HeardTanklC110.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HOLY SHIT! BIG FREAKING ZOMBIE!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotCoach",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Coach" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/LookOut01.vcd",   }
            {   scenename = "scenes/Coach/LookOut02.vcd",   }
            {   scenename = "scenes/Coach/LookOut03.vcd",   }
            {   scenename = "scenes/Coach/LookOut04.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotAutoCoach",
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
            {   scenename = "scenes/Coach/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }
            {   scenename = "scenes/Coach/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }
            {   scenename = "scenes/Coach/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }
            {   scenename = "scenes/Coach/LookOut04.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotCoach",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Coach" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/BattleCryTank01.vcd",   }  //Some kind of super ass zombie.
            {   scenename = "scenes/Coach/BattleCryTank02.vcd",   }  //Gigantic thing!
            {   scenename = "scenes/Coach/BattleCryTank03.vcd",   }  //Gigantic thing!
            {   scenename = "scenes/Coach/BattleCryTank04.vcd",   }  //Gigantic thing!
            {   scenename = "scenes/Coach/BattleCryTank05.vcd",   }  //Gigantic thing!
            {   scenename = "scenes/Coach/BattleCryTank06.vcd",   }  //Gigantic thing!
            {   scenename = "scenes/Coach/WarnTankC103.vcd",   }  //HOLY SHIT WHAT IS THAT?!?!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotAutoCoach",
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
            {   scenename = "scenes/Coach/BattleCryTank01.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  } 
            {   scenename = "scenes/Coach/BattleCryTank02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  } 
            {   scenename = "scenes/Coach/BattleCryTank03.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  } 
            {   scenename = "scenes/Coach/BattleCryTank04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  } 
            {   scenename = "scenes/Coach/BattleCryTank05.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  } 
            {   scenename = "scenes/Coach/BattleCryTank06.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  } 
            {   scenename = "scenes/Coach/WarnTankC103.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //HOLY SHIT WHAT IS THAT?!?!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotMechanic",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Mechanic" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/LookOut01.vcd",   }
            {   scenename = "scenes/Mechanic/LookOut02.vcd",   }
            {   scenename = "scenes/Mechanic/LookOut03.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotAutoMechanic",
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
            {   scenename = "scenes/Mechanic/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }
            {   scenename = "scenes/Mechanic/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }
            {   scenename = "scenes/Mechanic/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotMechanic",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Mechanic" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/DLC1_L4D1Tank02.vcd",   }
            {   scenename = "scenes/Mechanic/DLC1_L4D1Tank04.vcd",   }
            {   scenename = "scenes/Mechanic/BattleCryTank01.vcd",   }
            {   scenename = "scenes/Mechanic/BattleCryTank02.vcd",   }
            {   scenename = "scenes/Mechanic/BattleCryTank03.vcd",   }
            {   scenename = "scenes/Mechanic/BattleCryTank04.vcd",   }
            {   scenename = "scenes/Mechanic/BattleCryTank06.vcd",   }
            {   scenename = "scenes/Mechanic/BattleCryTank07.vcd",   }
            {   scenename = "scenes/Mechanic/BattleCryTank08.vcd",   }
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotAutoMechanic",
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
            {   scenename = "scenes/Mechanic/DLC1_L4D1Tank02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/DLC1_L4D1Tank04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/BattleCryTank01.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/BattleCryTank02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/BattleCryTank03.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/BattleCryTank04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/BattleCryTank06.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/BattleCryTank07.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
            {   scenename = "scenes/Mechanic/BattleCryTank08.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }
		],
		group_params = g_rr.RGroupParams({})
	}
	
	{
		name = "ChCh_RR_JockeySpotProducer",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Producer" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/LookOut01.vcd",   } 
            {   scenename = "scenes/Producer/LookOut02.vcd",   } 
            {   scenename = "scenes/Producer/LookOut03.vcd",   } 
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_JockeySpotAutoProducer",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Producer" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Jockey" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  } 
            {   scenename = "scenes/Producer/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  } 
            {   scenename = "scenes/Producer/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  } 
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotProducer",
		criteria =
		[
			[ "concept", "PlayerWarnTank" ],
			[ "who", "Producer" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/Incoming01.vcd",   }  //Incoming!
            {   scenename = "scenes/Producer/Incoming02.vcd",   }  //They're coming!
            {   scenename = "scenes/Producer/Incoming03.vcd",   }  //Here they come!
            {   scenename = "scenes/Producer/Incoming04.vcd",   }  //Get ready!
            {   scenename = "scenes/Producer/Incoming05.vcd",   }  //Oh god, get ready, here they come!
            {   scenename = "scenes/Producer/Incoming06.vcd",   }  //They're coming!
            {   scenename = "scenes/Producer/Incoming07.vcd",   }  //Here they come!
            {   scenename = "scenes/Producer/Incoming08.vcd",   }  //Incoming!
            {   scenename = "scenes/Producer/WarnSpitterIncoming01.vcd",   }  //Ohhh crap, get ready!
            {   scenename = "scenes/Producer/BattleCryTank01.vcd",   }  //Here they come, boys!
            {   scenename = "scenes/Producer/BattleCryTank05.vcd",   }  //Get ready!
            {   scenename = "scenes/Producer/BattleCryTank06.vcd",   }  //Get ready, here they come!
            {   scenename = "scenes/Producer/BattleCryTank07.vcd",   }  //Hold on, here they come!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_RR_TankSpotAutoProducer",
		criteria =
		[
			[ "concept", "PlayerWarnSpecial" ],
			[ "who", "Producer" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
			[ "SpecialType", "Tank" ],
            [ "speaking", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/Incoming01.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Incoming!
            {   scenename = "scenes/Producer/Incoming02.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //They're coming!
            {   scenename = "scenes/Producer/Incoming03.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come!
            {   scenename = "scenes/Producer/Incoming04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Get ready!
            {   scenename = "scenes/Producer/Incoming05.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Oh god, get ready, here they come!
            {   scenename = "scenes/Producer/Incoming06.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //They're coming!
            {   scenename = "scenes/Producer/Incoming07.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come!
            {   scenename = "scenes/Producer/Incoming08.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Incoming!
            {   scenename = "scenes/Producer/WarnSpitterIncoming01.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Ohhh crap, get ready!
            {   scenename = "scenes/Producer/BattleCryTank01.vcd ", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Here they come, boys!
            {   scenename = "scenes/Producer/BattleCryTank05.vcd ", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Get ready!
            {   scenename = "scenes/Producer/BattleCryTank06.vcd ", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Get ready, here they come!
            {   scenename = "scenes/Producer/BattleCryTank07.vcd ", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Hold on, here they come!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotNamVet",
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
		name = "ChCh_SV_JockeySpotAutoNamVet",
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
		name = "ChCh_SV_TankSpotNamVet",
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
		name = "ChCh_SV_TankSpotAutoNamVet",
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
		name = "ChCh_SV_JockeySpotTeenGirl",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "TeenGirl" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/LookOut01.vcd",   }  //Look out!
            {   scenename = "scenes/TeenGirl/LookOut03.vcd",   }  //Watch out!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotAutoTeenGirl",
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
            {   scenename = "scenes/TeenGirl/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/TeenGirl/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotTeenGirl",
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
            {   scenename = "scenes/TeenGirl/TankPound04.vcd",   }  //Hold on, here they come!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotAutoTeenGirl",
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
            {   scenename = "scenes/TeenGirl/TankPound04.vcd", applycontext = {context1 = {context = "SaidTankWarn", value = 1, duration = 20}, context2 = {context = "SaidTankWarn2", value = 1, duration = 60}}  }  //Hold on, here they come!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotManager",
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
		name = "ChCh_SV_JockeySpotAutoManager",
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
		name = "ChCh_SV_TankSpotManager",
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
		name = "ChCh_SV_TankSpotAutoManager",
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
		name = "ChCh_SV_JockeySpotBiker",
		criteria =
		[
			[ "concept", "PlayerWarnJockey" ],
			[ "who", "Biker" ],
			[ "coughing", 0 ],
			[ "incapacitated", 0 ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/LookOut01.vcd",   }  //Look out!
            {   scenename = "scenes/Biker/LookOut02.vcd",   }  //Look out!
            {   scenename = "scenes/Biker/LookOut03.vcd",   }  //Watch out!
            {   scenename = "scenes/Biker/LookOut04.vcd",   }  //Watch out!
            {   scenename = "scenes/Biker/LookOut06.vcd",   }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_JockeySpotAutoBiker",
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
            {   scenename = "scenes/Biker/LookOut01.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/Biker/LookOut02.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Look out!
            {   scenename = "scenes/Biker/LookOut03.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/Biker/LookOut04.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Watch out!
            {   scenename = "scenes/Biker/LookOut06.vcd", applycontext = {context1 = {context = "SaidJockeyWarn", value = 1, duration = 20}, context2 = {context = "SaidSpecialWarn", value = 1, duration = 30}}  }  //Heads up!
		],
		group_params = g_rr.RGroupParams({})
	}

    {
		name = "ChCh_SV_TankSpotBiker",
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
		name = "ChCh_SV_TankSpotAutoBiker",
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
