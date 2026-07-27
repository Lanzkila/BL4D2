ChCh_FallingRework <-
{
    function OnGameEvent_round_start( params )
    {
        //SpawnEntityFromTable("logic_timer", { RefireTime = 0.01, OnTimer = "!self,runscriptcode,DirectorScript.ChCh_FallingRework.FallingThinker()"});
        local timethinker = SpawnEntityFromTable("info_target", {} )
        if( timethinker.ValidateScriptScope() )
        {
        	timethinker.GetScriptScope()["Think"] <- function()
        	{
        		DirectorScript.ChCh_FallingRework.FallingThinker()
				return 0.01
        	}
        	AddThinkToEnt(timethinker, "Think")
        }
        //yes officer calling this function 100 times a second is very important trust
    }

    function FallingThinker()
    {
        for (local player; player = Entities.FindByClassname(player, "player"); )
        {
            if(player.IsSurvivor() && NetProps.GetPropInt(player, "m_MoveType") != 8 && !player.IsSuppressingFallingDamage())
            {
				if(DirectorScript.ChCh_FallingRework.Settings.ReplaceFallSounds >= 1)
				{
                    if(NetProps.GetPropFloat(player, "m_Local.m_flFallVelocity").tointeger() >= Convars.GetFloat("fall_speed_safe").tointeger() && ResponseCriteria.GetValue(player, "ChCh_FalledBefore") != "1")
                    {
                        StopSoundOn("Player.Fall", player)

                        player.SetContext("ChCh_FalledBefore", "1", -1)
    
                        if(DirectorScript.ChCh_FallingRework.GetDistanceToGround(player).tointeger() < 768)
                        {
                            QueueSpeak(player, "ChCh_FallShort", 0, "")
                        }
                        else
                        {
                            QueueSpeak(player, "ChCh_Fall", 0, "")
                        }
                    }
                    else if(player.GetVelocity().z == 0 && ResponseCriteria.GetValue(player, "ChCh_FalledBefore") != "0")
                    {
                        player.SetContext("ChCh_FalledBefore", "0", -1)
                        NetProps.SetPropInt(player, "m_isFallingFromLedge", 0)
                        //StopAmbientSoundOn("player/survivor/voice/coach/Fall01.wav", player)
                        //StopAmbientSoundOn("player/survivor/voice/coach/Fall02.wav", player)
                        //StopAmbientSoundOn("player/survivor/voice/coach/Fall03.wav", player)
                        //StopAmbientSoundOn("player/survivor/voice/coach/Fall04.wav", player)
    
				    	//local scene = player.GetCurrentScene()
				    	//if(scene)
				    	//{
				    	//	if(NetProps.GetPropString(scene, "m_iszSceneFile").tolower().find("fall") != null || NetProps.GetPropString(scene, "m_iszSceneFile").tolower().find("grabbed") != null)
				    	//	{
				    			player.PlayScene("scenes/" + ResponseCriteria.GetValue(player, "who") + "/blank.vcd", 0)
				    	//	}
				    	//}
                    }
				}

                if(NetProps.GetPropFloat(player, "m_Local.m_flFallVelocity").tointeger() >= Convars.GetFloat("fall_speed_fatal").tointeger())
                {
                    NetProps.SetPropInt(player, "m_isFallingFromLedge", 1)
                }
            }
        }
    }

	function OnGameEvent_player_hurt( params )
	{
        if("userid" in params && "dmg_health" in params)
        {
            if(params.userid && params.dmg_health)
            {
				local player = GetPlayerFromUserID(params.userid)
				
				if(NetProps.GetPropInt(player, "m_isFallingFromLedge") == 1 && player.IsSurvivor() && Settings.SurvivorExplodes == 1)
				{
					if((player.GetHealth() + player.GetHealthBuffer()).tointeger() - params.dmg_health <= 0)
					{
						NetProps.SetPropInt(player, "m_isFallingFromLedge", 0)

						EntFire("worldspawn", "RunScriptCode", "DirectorScript.ChCh_FallingRework.ExplodeGuy(" + player.GetPlayerUserId() + ")", 0.01, null)
					}
				}
			}
		}
	}

	function ExplodeGuy(whom2)
	{
		local whom = GetPlayerFromUserID(whom2)

		for (local deathmodel; deathmodel = Entities.FindByClassname(deathmodel, "survivor_death_model"); )
		{
			if(NetProps.GetPropInt(deathmodel, "m_nCharacterType") == NetProps.GetPropInt(whom, "m_survivorCharacter"))
			{
				deathmodel.Kill()

				local particle = SpawnEntityFromTable("info_particle_system", { origin = whom.GetOrigin(), angles = "0 0 0", effect_name = "boomer_explode_D", start_active = 1, flag_as_weather = 0})

				EntFire("!activator", "Kill", "", 5, particle)

                local BoomLines = 
                [
                  "player/survivor/splat/zombie_blood_spray_01.wav",
                  "player/survivor/splat/zombie_blood_spray_02.wav",
                  "player/survivor/splat/zombie_blood_spray_03.wav",
                  "player/survivor/splat/zombie_blood_spray_04.wav",
                  "player/survivor/splat/zombie_blood_spray_05.wav",
                  "player/survivor/splat/zombie_blood_spray_06.wav",
                ]
            
                g_rr.rr_PlaySoundFile(whom, 0, BoomLines[RandomInt(0,BoomLines.len()-1)], 0, 0, 1.0, 0)

				SpawnEntityFromTable("info_particle_system", { origin = whom.GetOrigin(), angles = "0 0 0", effect_name = "blood_bleedout_3", start_active = 1, flag_as_weather = 0})
			}
		}
	}

    function GetDistanceToGround(whom)
    {
        traceTable <-
        {
        	start = whom.GetOrigin(),
        	end =  whom.GetOrigin() - Vector( 0,0,99999 ),
            ignore = whom
        }
        
        if(TraceLine(traceTable))
        {
        	if(traceTable.hit)
        	{
        		return whom.GetOrigin().z - traceTable.pos.z
        	}
        }
    }

    Settings = 
    {
        SurvivorExplodes = 1,
        ReplaceFallSounds = 1,
    }

    function ParseSettings()
    {
        local SettingsFileName = "ExpandedDeathFalls/Settings.cfg"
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
__CollectGameEventCallbacks(ChCh_FallingRework);
ChCh_FallingRework.ParseSettings()

//been a while since ive done talker things
IncludeScript("response_testbed", this)

//local function PlayCoachFalls(speaker, query)
//{
//    local FallLines = 
//    [
//      "player/survivor/voice/coach/Fall01.wav",
//      "player/survivor/voice/coach/Fall02.wav",
//      "player/survivor/voice/coach/Fall03.wav",
//      "player/survivor/voice/coach/Fall04.wav",
//    ]
//
//    g_rr.rr_PlaySoundFile(speaker, 0, FallLines[RandomInt(0,FallLines.len()-1)], 0, 0, 1.0, 0)
//}

local newrules =
[
	{
		name = "ChCh_FallGambler",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "Gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/LedgeHangFall01.vcd",   }  //HEEEEEEEELLLLLPPPPP!!!!!
            {   scenename = "scenes/Gambler/LedgeHangFall02.vcd",   }  //NOOOOOOOOOOOOOOOO!!!!
            {   scenename = "scenes/Gambler/LedgeHangFall03.vcd",   }  //WOOOOOAAAAAHHHHHH!!!!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallProducer",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "Producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/LedgeHangFall01.vcd",   }  //HEEEEEEEELLLLLPPPPP!!!!!
            {   scenename = "scenes/Producer/LedgeHangFall02.vcd",   }  //NOOOOOOOOOOOOOOOO!!!!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallCoach",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            //{   func = PlayCoachFalls   }
            {   scenename = "scenes/Coach/DeathScream01.vcd",   }  //[Loud painful death scream]
            {   scenename = "scenes/Coach/IncapacitatedInjury10.vcd",   }  //[Ahhhh - terrified yell]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallMechanic",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "Mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/LedgeHangFall01.vcd",   }  //HEEEEEEEELLLLLPPPPP!!!!!
            {   scenename = "scenes/Mechanic/LedgeHangFall02.vcd",   }  //NOOOOOOOOOOOOOOOO!!!!
            {   scenename = "scenes/Mechanic/LedgeHangFall03.vcd",   }  //WOOOOOAAAAAHHHHHH!!!!
            {   scenename = "scenes/Mechanic/LedgeHangFall04.vcd",   }  //GOOD-BYYYYYYYYYYYE!!
            {   scenename = "scenes/Mechanic/LedgeHangFall05.vcd",   }  //SORRY Y'AAAAAAAAAALLL!!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallNamVet",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "NamVet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/Fall01.vcd",   }  //[Death scream as you fall]
            {   scenename = "scenes/NamVet/Fall02.vcd",   }  //[Death scream as you fall]
            {   scenename = "scenes/NamVet/Fall03.vcd",   }  //[Death scream as you fall]
            {   scenename = "scenes/NamVet/Fall04.vcd",   }  //[Death scream as you fall]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallTeenGirl",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "TeenGirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/Fall01.vcd",   }  //[Death scream as you fall]
            {   scenename = "scenes/TeenGirl/Fall02.vcd",   }  //[Death scream as you fall]
            {   scenename = "scenes/TeenGirl/Fall03.vcd",   }  //[Death scream as you fall]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallManager",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "Manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/Fall01.vcd",   }  //[Falling-to-Death scream]
            {   scenename = "scenes/Manager/Fall02.vcd",   }  //[Falling-to-Death scream]
            {   scenename = "scenes/Manager/Fall03.vcd",   }  //[Falling-to-Death scream]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallBiker",
		criteria =
		[
			[ "concept", "ChCh_Fall" ],
			[ "who", "Biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/Fall01.vcd",   }  //[Death scream as you fall]
            {   scenename = "scenes/Biker/Fall02.vcd",   }  //[Death scream as you fall]
            {   scenename = "scenes/Biker/Fall03.vcd",   }  //[Death scream as you fall]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortGambler",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "Gambler" ],
		],
		responses =
		[
            {   scenename = "scenes/Gambler/GrabbedBySmoker01a.vcd",   }  //No, No!
            {   scenename = "scenes/Gambler/GrabbedBySmoker04.vcd",   }  //No,  No, NO!
            {   scenename = "scenes/Gambler/GrabbedBySmoker04a.vcd",   }  //NO, NO, NO!!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortProducer",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "Producer" ],
		],
		responses =
		[
            {   scenename = "scenes/Producer/GrabbedBySmoker03b.vcd",   }  //NO, NO!!!!!!!!
            {   scenename = "scenes/Producer/GrabbedBySmoker04.vcd",   }  //no, No,  No, NO!!!!!!!!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortCoach",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "Coach" ],
		],
		responses =
		[
            {   scenename = "scenes/Coach/GrabbedBySmoker01a.vcd",   }  //No...
            {   scenename = "scenes/Coach/GrabbedBySmoker01d.vcd",   }  //NOOOOOOO!!!!!!!!!
            {   scenename = "scenes/Coach/GrabbedBySmoker03a.vcd",   }  //No!
            {   scenename = "scenes/Coach/Exclamation01.vcd",   }  //Oh Shit!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortMechanic",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "Mechanic" ],
		],
		responses =
		[
            {   scenename = "scenes/Mechanic/GrabbedBySmoker01.vcd",   }  //NO!
            {   scenename = "scenes/Mechanic/GrabbedBySmoker02.vcd",   }  //No!
            {   scenename = "scenes/Mechanic/GrabbedBySmoker03.vcd",   }  //NO!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortNamVet",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "NamVet" ],
		],
		responses =
		[
            {   scenename = "scenes/NamVet/FallShort01.vcd",   }  //Wooaaah
            {   scenename = "scenes/NamVet/FallShort02.vcd",   }  //ohhh nooooo
            {   scenename = "scenes/NamVet/FallShort03.vcd",   }  //[Yelp]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortTeenGirl",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "TeenGirl" ],
		],
		responses =
		[
            {   scenename = "scenes/TeenGirl/FallShort01.vcd",   }  //Wooaaah
            {   scenename = "scenes/TeenGirl/FallShort02.vcd",   }  //ohhh nooooo
            {   scenename = "scenes/TeenGirl/FallShort03.vcd",   }  //[improv quick yelp]
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortManager",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "Manager" ],
		],
		responses =
		[
            {   scenename = "scenes/Manager/FallShort01.vcd",   }  //Wooaaah
            {   scenename = "scenes/Manager/FallShort02.vcd",   }  //ohhh nooooo
            {   scenename = "scenes/Manager/FallShort03.vcd",   }  //YAH!
            {   scenename = "scenes/Manager/FallShort04.vcd",   }  //YAH!
		],
		group_params = g_rr.RGroupParams({})
	}

	{
		name = "ChCh_FallShortBiker",
		criteria =
		[
			[ "concept", "ChCh_FallShort" ],
			[ "who", "Biker" ],
		],
		responses =
		[
            {   scenename = "scenes/Biker/FallShort01.vcd",   }  //oh no
            {   scenename = "scenes/Biker/FallShort02.vcd",   }  //Wooaaah
            {   scenename = "scenes/Biker/FallShort03.vcd",   }  //Whoahh
		],
		group_params = g_rr.RGroupParams({})
	}
]
g_rr.rr_ProcessRules( newrules );