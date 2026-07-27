//first time truly messing with contexts

IncludeScript("response_testbed", null);

printl("===========================");
printl("SHOVABLE SURVIVORS by tomaz");
printl("===========================");

const SHOVSURV_giver_context_name = "shovsurv_giver";

SHOVSURV <-
{	
	/*
	====================================================================
	CONFIG
	====================================================================
	*/

	Config =
	{
		shove_humans = true,
		shove_with_items = false,
		shove_in_combat = true,
		bots_can_shove = false,
		shove_type = "stagger"
	}
	
	// originally from Shadowysn, edited by me with the help of Interneted
	function ParseConfigFile()
	{
		local cfg_data;

		// write parameters to cfg
		local function SerializeConfig()
		{
			local s_data = "{\n";

			foreach (key, val in Config)
			{
				if(typeof(val) == "string")
				{
					s_data = s_data + "\t" + key + " = \"" + val + "\"\n";
				}
				else
				{
					s_data = s_data + "\t" + key + " = " + val + "\n";
				}
			}
            s_data = s_data + "}";
			StringToFile("SHOVABLE_SURVIVORS/config.cfg", s_data);
		}

		// read parameters from cfg
		if (cfg_data = FileToString("SHOVABLE_SURVIVORS/config.cfg"))
		{
			// printl("READ FILE!!!");
			try
			{
				cfg_data = compilestring("return " + cfg_data)();
				local has_missing_key = false;

				foreach (key, val in Config)
				{
					if (key in cfg_data)
					{
						Config[key] = cfg_data[key];
					}
					else if (!has_missing_key)
					{
						has_missing_key = true;
					}
				}
				if (has_missing_key)
				{
					printl("[SHOVABLE SURVIVORS] Missing key error!!!");
					SerializeConfig();
				}
			}
			catch (error)
			{
				printl("[SHOVABLE SURVIVORS] Caught error: " + error);
				SerializeConfig();
			}
		}
		else
		{
			printl("[SHOVABLE SURVIVORS] Unable to find .cfg file, creating one!!!");
			SerializeConfig();
		}
	}
	
	/*
	====================================================================
	MAIN
	====================================================================
	*/
	
	function OnGameEvent_player_shoved(params)
	{
		if("userid" in params && "attacker" in params)
		{
			local shoved = GetPlayerFromUserID(params.userid);
			local shover = GetPlayerFromUserID(params.attacker);
			
			if(!shoved.IsSurvivor() || shoved.IsImmobilized() || shoved.IsDominatedBySpecialInfected()) return;
			
			if(!Config.bots_can_shove && IsPlayerABot(shover)) return;
			if(!Config.shove_humans && !IsPlayerABot(shoved)) return;	
			if(!Config.shove_in_combat && shoved.IsInCombat()) return;
			
			local shover_weapon = shover.GetActiveWeapon().GetClassname();
			
			switch(shover_weapon)
			{
				case "weapon_molotov":
				case "weapon_pipe_bomb":
				case "weapon_vomitjar":
				
				case "weapon_first_aid_kit":
				case "weapon_defibrillator":
				case "weapon_upgradepack_explosive":
				case "weapon_upgradepack_incendiary":
				
				case "weapon_pain_pills":
				case "weapon_adrenaline":
					if(!Config.shove_with_items) return;

				default:
					//don't shove this survivor or anyone else nearby if we're currently giving them an item and holding attack2 for too long
					if(ResponseCriteria.HasCriterion(shover, SHOVSURV_giver_context_name)) return;
			}
			
			if(Config.shove_type == "stagger")
			{
				if(!shoved.IsStaggering()) shoved.Stagger(shover.GetOrigin());
			}
			else if(Config.shove_type == "repulse")
			{
				// IMPULSE
				
				// this is simple and works but i don't really like the result, so i'm gonna overcomplicate it a bit
				/*
				shoved.OverrideFriction(0.45, 0);
				
				local dir = shoved.GetOrigin() - shover.GetOrigin();
				dir.z = 0; // prevent upward force
				dir.Norm();
				local force_vec = dir * 300;
				
				NetProps.SetPropVector(shoved, "m_vecBaseVelocity", force_vec);
				NetProps.SetPropVector(shoved, "m_vecAbsVelocity", force_vec);
				*/
				
				local shoved_origin = shoved.GetOrigin();
				local shover_angles = shover.GetAngles();
				local new_angles = QAngle(shover_angles.x - 20, shover_angles.y, shover_angles.z);
				
				local context_name = "shovsurv_shoved_" + params.userid;
				local filter_name = "shovsurv_filter_" + params.userid;
				
				//					   time, friction
				shoved.OverrideFriction(0.45, 0.25);
				NetProps.SetPropVector(shoved, "m_vecBaseVelocity", Vector(0, 0, 0));
				NetProps.SetPropVector(shoved, "m_vecAbsVelocity", Vector(0, 0, 0));
				shoved.SetContext(context_name, "1", 1);
				
				local filter_ent = SpawnEntityFromTable("filter_activator_context",
				{
					targetname = filter_name,
					ResponseContext = context_name,
					Negated = "Allow entities that match criteria"
				});

				local push_ent = SpawnEntityFromTable("script_trigger_push",
				{ 
					origin = shoved_origin,
					angles = new_angles.ToKVString(),
					pushdir = new_angles.ToKVString(),
					extent = Vector(16, 16, 64),
					speed = 250,
					filtername = filter_name,
					spawnflags = 192
				});
				
				// play anim, method discovered by Shadowysn
				local slot = 6;
				local animation = "ACT_TERROR_FLINCH";

				NetProps.SetPropIntArray(shoved, "m_NetGestureSequence", shoved.LookupSequence(animation), slot);
				NetProps.SetPropIntArray(shoved, "m_NetGestureActivity", shoved.LookupActivity(animation), slot);
				NetProps.SetPropFloatArray(shoved, "m_NetGestureStartTime", Time(), slot);
				
				// Kill input doesn't work for some reason??
				// EntFire("!self", "Kill", "", 0.5, filter_ent);
				// EntFire("!self", "Kill", "", 0.5, push_ent);
				DoEntFire( "!self", "RunScriptCode", "self.Kill()" , 0.5 , null, filter_ent);
				DoEntFire( "!self", "RunScriptCode", "self.Kill()" , 0.5 , null, push_ent);
			}
			else
			{
				ClientPrint(null, 3, "\x04" + "[SHOVABLE SURVIVORS] " + "\x03" + "WARNING: \"" + Config.shove_type + "\" is an invalid shove type!!! Please check the .cfg file");
				return;
			}
			
			if(!IsPlayerABot(shoved)) EmitSoundOnClient("Weapon.HitSurvivor", shoved);
			
			//stupid
			if(!ResponseCriteria.HasCriterion(shoved, "FriendlyFire"))
			{
				QueueSpeak(shoved, "Shoved", 0, "shover:" + ResponseCriteria.GetValue(shover, "who"));
			}
		}
	}
	
	// if we hold attack2 for a little too long while giving someone an item, they'll get shoved. we're doing this jank to counter that.
	// i know that the weapon_given game event exists, but that doesn't fire for throwables and stuff (which is kinda to be expected). i'm just taking other scripts such as give n take and left 4 bots into account
	// item_pickup works but is inconsistent, shoving can still happen because sometimes the giving of the item is delayed for some reason
	
	function OnGameEvent_weapon_drop(params)
	{
		if("userid" in params && "item" in params)
		{
			local giver = GetPlayerFromUserID(params.userid);
		
			switch(params.item)
			{
				case "molotov":
				case "pipe_bomb":
				case "vomitjar":
				
				case "first_aid_kit":
				case "defibrillator":
				case "upgradepack_explosive":
				case "upgradepack_incendiary":
				
				case "pain_pills":
				case "adrenaline":
					local buttons_pressed = NetProps.GetPropInt(giver, "m_nButtons");
					
					// check if we're pressing the melee button. pressing any other button while doing so will fail, so do this
					// BITWISE OR
					if(buttons_pressed == (buttons_pressed | DirectorScript.IN_ATTACK2))
					{
						giver.SetContext(SHOVSURV_giver_context_name, "1", 1);
						// printl("GIVER ASSIGNED!!!");
					}
					
					break;
				
				default:
					break;
			}
		}
	}
}

/*
====================================================================
CONCEPTS
====================================================================
*/

function IsNotHotel(query)
{
    if(Director.GetMapName() == "c1m1_hotel")
	{
		return false;
	}
	else
	{
		return true;
	}
}

function IsBackTurned(query)
{
	local survivors = rr_GetResponseTargets();
	
	// foreach(k, v in survivors)
	// {
		// printl(k + ": " + v);
	// }
	
	local shoved = survivors[query.who];
	local shover = survivors[query.shover];
	
	//i do NOT take credit for this at all, i just looked at a post from unity forums and sloppily translated it to vscript
	//https://forum.unity.com/threads/using-gameobject-forward-to-determine-another-object-is-in-front-behind-below.769631/#post-5125832 
	return shoved.GetForwardVector().Dot(shover.GetOrigin() - shoved.GetOrigin()) <= 0;
}

local newrules =
[
	// =========================================================L4D2=========================================================
	// ==========================COACH==========================
	{
		name = "shovsurv_coach_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Coach" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			{	scenename = "scenes/Coach/FriendlyFire02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Excuse me? EXCUSE ME?!?!
			{	scenename = "scenes/Coach/FriendlyFire05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Cut that shit out!
			{	scenename = "scenes/Coach/FriendlyFire07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //There's gonna be some biblical shit happening to you if you do that again.
			{	scenename = "scenes/Coach/FriendlyFire17.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Will you cut that shit out?
			{	scenename = "scenes/Coach/FriendlyFire26.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That's some bullshit!
			{	scenename = "scenes/Coach/FriendlyFire27.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Do that again and I'll come back on you.
			{	scenename = "scenes/Coach/FriendlyFireC109.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Come on now, seriously.
			{	scenename = "scenes/Coach/FriendlyFireC110.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //STOP! I am getting pissed off!
			{	scenename = "scenes/Coach/ReactionNegative03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Damn!
			{	scenename = "scenes/Coach/ReactionNegative08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Goddamnit!
			{   scenename = "scenes/Coach/ReactionNegative11.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //What the? hhhhhhh [frustrated]
			{	scenename = "scenes/Coach/ReactionNegative12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Bullshit.
			{	scenename = "scenes/Coach/ReactionNegative16.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Son of a bitch.
			{	scenename = "scenes/Coach/TeamKillAccident06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey! Don't be doin that.
			
			// GRUNTS/SIMILAR
			{	scenename = "scenes/Coach/BoomerReaction01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Coach/BoomerReaction06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Coach/BoomerReaction07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Coach/BoomerReaction08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Coach/HurtMinor05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Coach/HurtMinor09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Coach/HurtMajor04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Coach/HurtMajor07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{   scenename = "scenes/Coach/GrabbedBySmoker01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{   scenename = "scenes/Coach/GrabbedBySmoker01c.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //NO...
			{   scenename = "scenes/Coach/GrabbedBySmoker02a.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Nah...
			{   scenename = "scenes/Coach/GrabbedBySmoker02d.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //AUGH!
			{   scenename = "scenes/Coach/GrabbedBySmoker03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Mmnnhh!
			{   scenename = "scenes/Coach/GrabbedBySmoker04b.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //No!
			{   scenename = "scenes/Coach/GrabbedBySmoker04b.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //No!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_coach_from_nick_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Coach" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Gambler" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Coach/NameNick01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nick!
			{	scenename = "scenes/Coach/NameNick05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nick!
			{	scenename = "scenes/Coach/NameNick08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nicolas!
			{	scenename = "scenes/Coach/NameNick09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //NI-colas!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_coach_from_ellis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Coach" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Mechanic" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Coach/FriendlyFire10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Youngin, stop that shit.
			{	scenename = "scenes/Coach/NameEllis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Damn. Ellis!
			{	scenename = "scenes/Coach/NameEllis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis!
			{	scenename = "scenes/Coach/NameEllis03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis.
			{	scenename = "scenes/Coach/NameEllis04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis!
			{	scenename = "scenes/Coach/NameEllis06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //ELLIS!
			{   scenename = "scenes/Coach/DLC1_C6M2_Phase2InWater07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Oh, Jesus! Ellis!
            {   scenename = "scenes/Coach/DLC1_C6M2_Phase2InWater08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Oh, come on! Jesus! Ellis!
			{   scenename = "scenes/Coach/NoEllis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Ahhh hell no, boy.
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_coach_from_ellis_shoved_oddly_specific",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Coach" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Mechanic" ],
			[ "randomnum", 0,10 ],
			[ IsNotHotel ],
			[ IsBackTurned ]
		],
		responses =
		[
			{	scenename = "scenes/Coach/GrabbedByJockey06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}, speakonce = true	}  //Ellis is that you? What the hell!?!?
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_coach_from_rochelle_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Coach" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Producer" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Coach/FriendlyFireC1Producer03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ro! What's gotten into you girl?
			{	scenename = "scenes/Coach/FriendlyFireC1Producer04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ro! You know damn well better than that.
			{	scenename = "scenes/Coach/NameRochelle07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ro!
			{	scenename = "scenes/Coach/NameRochelle08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //ROCHELLE!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	// ==========================NICK==========================
	{
		name = "shovsurv_nick_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Gambler" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			{	scenename = "scenes/Gambler/FriendlyFire01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Do that again and I'll bury you alive.
			{	scenename = "scenes/Gambler/ReactionNegative04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //God damn it.
			{	scenename = "scenes/Gambler/ReactionNegative10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Son of a bitch.
			{	scenename = "scenes/Gambler/ReactionNegative25.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Is this some kind of sick joke?
			{	scenename = "scenes/Gambler/ReactionNegative29.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Asshat.
			{	scenename = "scenes/Gambler/ReactionNegative30.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Bitch.
			{	scenename = "scenes/Gambler/ReactionNegative31.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Asshole.
			{	scenename = "scenes/Gambler/ReactionNegative33.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Dumbshit.
			{   scenename = "scenes/Gambler/GrabbedBySmokerC101.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //What the hell?
			{   scenename = "scenes/Gambler/World219.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //WHAT THE - 
			{   scenename = "scenes/Gambler/WorldMisc12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //You are messed up.
	
			// GRUNTS/SIMILAR
			{	scenename = "scenes/Gambler/BoomerReaction01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ohh god damn it!
			{	scenename = "scenes/Gambler/HurtMinor06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Gambler/HurtMajor09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_nick_from_coach_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Gambler" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Coach" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Gambler/FriendlyFireC1Coach02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach! Come on.
			{	scenename = "scenes/Gambler/NameCoach01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Gambler/NameCoach06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Gambler/NameCoach07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_nick_from_ellis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Gambler" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Mechanic" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Gambler/FriendlyFireMechanic01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis, come on man.
			{	scenename = "scenes/Gambler/NameEllis04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis!
			{	scenename = "scenes/Gambler/NameEllis13.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis!
			{   scenename = "scenes/Gambler/World132.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}	//Ellis! ELLIS!  We don't have time for that right now!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_nick_from_rochelle_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Gambler" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Producer" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Gambler/FriendlyFireC1Producer01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //ROCHELLE!
			{	scenename = "scenes/Gambler/FriendlyFireC1Producer02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ro! Just... just stop okay?
			{	scenename = "scenes/Gambler/FriendlyFireC1Producer03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //ROCHELLE!
			{	scenename = "scenes/Gambler/NameRochelle12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Rochelle!
			{   scenename = "scenes/Gambler/WorldC2M3B05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Not the time, Rochelle.
            {   scenename = "scenes/Gambler/WorldC2M3B06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Not cool, Rochelle.
		],
		group_params = g_rr.RGroupParams({})
	},
	
	// ==========================ELLIS==========================
	{
		name = "shovsurv_ellis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Mechanic" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			{	scenename = "scenes/Mechanic/FriendlyFire03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Come on, its not funny anymore!
			{	scenename = "scenes/Mechanic/FriendlyFire05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That's not cool.  Seriously.
			{	scenename = "scenes/Mechanic/FriendlyFire09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What was that for?
			{	scenename = "scenes/Mechanic/FriendlyFire11.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Come on, watch it! Damn.
			// {	scenename = "scenes/Mechanic/FriendlyFire16.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //I'm gettin' so mad I could shit a squealin' worm.
			{	scenename = "scenes/Mechanic/FriendlyFire17.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Did y'all take leave of your senses?
			{	scenename = "scenes/Mechanic/FriendlyFire21.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Do that again and I'll knock you into next week.
			// {	scenename = "scenes/Mechanic/FriendlyFire22.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //I'm gettin' so mad I could shit a squealin' worm, man.
			{	scenename = "scenes/Mechanic/ReactionNegative03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //God DAMN!
			{	scenename = "scenes/Mechanic/ReactionNegative05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Jesus NO, man!
			{	scenename = "scenes/Mechanic/ReactionNegative12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //BULLSHIT!
			{	scenename = "scenes/Mechanic/ReactionNegative13.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Oh, hogwash, man!
			{	scenename = "scenes/Mechanic/TeamKillAccident02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That's just straight messed up, man.
			{	scenename = "scenes/Mechanic/TeamKillAccident03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Jumpin' Jesus! What are you doin'!?!?!
			{	scenename = "scenes/Mechanic/TeamKillAccident04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Yo we're on the same team aren't we?
			{	scenename = "scenes/Mechanic/TeamKillAccident05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Jesus Christ, man!
	
			// GRUNTS/SIMILAR
			{	scenename = "scenes/Mechanic/HurtMinor05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Mechanic/HurtMinor07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Mechanic/HurtMajor04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{   scenename = "scenes/Mechanic/GrabbedBySmoker01a.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Ugh!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_ellis_from_coach_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Mechanic" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Coach" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Mechanic/NameCoach03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Mechanic/NameCoach04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Mechanic/NameCoach07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{   scenename = "scenes/Mechanic/DLC1_C6M1_InitialMeeting17.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //COACH, come on, man!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_ellis_from_nick_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Mechanic" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Gambler" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Mechanic/FriendlyFireC1Gambler01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nick! Did you mean to do that?
			{	scenename = "scenes/Mechanic/NameNick01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nick!
			{	scenename = "scenes/Mechanic/NameNick02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey, Nick!
			{	scenename = "scenes/Mechanic/NameNick11.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Come on now, Nick.
			{	scenename = "scenes/Mechanic/NameNick12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That's not cool, Nick.
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_ellis_from_rochelle_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Mechanic" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Producer" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Mechanic/FriendlyFireC1Producer02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Rochelle, STOP GIRL!
			{	scenename = "scenes/Mechanic/FriendlyFireFemale01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Come on girl, I thought we were closer than that.
			{	scenename = "scenes/Mechanic/NameRochelle02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Rochelle!
			{	scenename = "scenes/Mechanic/NameRochelle03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey, Ro!
			{	scenename = "scenes/Mechanic/NameRochelle11.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey Rochelle!
			{	scenename = "scenes/Mechanic/NameRochelle12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Rochelle!
			{	scenename = "scenes/Mechanic/NameRochelle14.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ro!
			{	scenename = "scenes/Mechanic/NameRochelle15.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ro!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	// ==========================ROCHELLE==========================
	{
		name = "shovsurv_rochelle_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Producer" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			{	scenename = "scenes/Producer/FriendlyFire01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That better have been an accident!
			{	scenename = "scenes/Producer/FriendlyFire04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Have you lost your mind?
			{	scenename = "scenes/Producer/FriendlyFire06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey!
			{	scenename = "scenes/Producer/FriendlyFire08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What the hell are you doing?
			{	scenename = "scenes/Producer/FriendlyFire09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //ow! HEY!
			{	scenename = "scenes/Producer/FriendlyFire11.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Watch it!
			{	scenename = "scenes/Producer/FriendlyFire12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey, hey, hey, hey, seriously?
			{	scenename = "scenes/Producer/FriendlyFire14.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //STOP IT!
			{	scenename = "scenes/Producer/FriendlyFire24.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Don't make me get ugly with you!
			{	scenename = "scenes/Producer/ReactionNegative16.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //We do not have time for this shit.
			{	scenename = "scenes/Producer/ReactionNegative17.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //We don't have time for this shit.
			{	scenename = "scenes/Producer/ReactionNegative18.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Goddamnit!
			{	scenename = "scenes/Producer/ReactionNegative21.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Jesus Christ!
			{	scenename = "scenes/Producer/TeamKillAccident02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What is going on inside that head of yours?
			{	scenename = "scenes/Producer/TeamKillAccident03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //JESUS! We are on the same team here!
			{	scenename = "scenes/Producer/GrabbedBySmokerC101.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What the hell?!?!
	
			// GRUNTS/SIMILAR
			{	scenename = "scenes/Producer/HurtMinor01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Producer/HurtMinor05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Producer/HurtMajor02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_rochelle_from_coach_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Producer" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Coach" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Producer/NameCoach01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Producer/NameCoach03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Producer/NameCoach04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Producer/NameCoach05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
			{	scenename = "scenes/Producer/NameCoach10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Coach!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_rochelle_from_nick_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Producer" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Gambler" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Producer/NameNick01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nick!
			{	scenename = "scenes/Producer/NameNick03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nicolas!
			{	scenename = "scenes/Producer/NameNick09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Nick!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_rochelle_from_ellis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Producer" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Mechanic" ],
			[ "randomnum", 0,25 ],
			[ IsNotHotel ]
		],
		responses =
		[
			{	scenename = "scenes/Producer/NameEllis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis!
			{	scenename = "scenes/Producer/NameEllis05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis!
			{	scenename = "scenes/Producer/NameEllis06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ellis!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	// =========================================================L4D1=========================================================
	// ==========================FRANCIS==========================
	{
		name = "shovsurv_francis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Biker" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			// {	scenename = "scenes/Biker/FriendlyFire01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That hurt.
			{	scenename = "scenes/Biker/FriendlyFire02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Dammit! Will you knock it off!
			{	scenename = "scenes/Biker/FriendlyFire03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Will you knock it off!
			{	scenename = "scenes/Biker/ReactionNegative07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Damnit.
			{	scenename = "scenes/Biker/ReactionNegative08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Damnit.
			{	scenename = "scenes/Biker/ReactionNegative10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Effin hell.
			{   scenename = "scenes/Biker/ReactionStartled03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Whoah! Jesus...
			{   scenename = "scenes/Biker/ReactionStartled04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //What the?
			{	scenename = "scenes/Biker/TeamKillAccident01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Be careful!
			{	scenename = "scenes/Biker/TeamKillAccident03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That was not cool.
			{	scenename = "scenes/Biker/TeamKillAccident04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Pull yer head outta yer ass.
			{	scenename = "scenes/Biker/TeamKillAccident05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Careful!
			{	scenename = "scenes/Biker/TeamKillAccident06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey! Careful!
			{	scenename = "scenes/Biker/TeamKillOnPurpose09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey! hey!
			{   scenename = "scenes/Biker/Swear01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Goddammit.
			{   scenename = "scenes/Biker/Swear04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ah hell.
			{   scenename = "scenes/Biker/Swear08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ah bullshit.
			{   scenename = "scenes/Biker/Swear09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Dammit.
			{   scenename = "scenes/Biker/Swear15.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Son of a bitch.

			// GRUNTS/SIMILAR
			{	scenename = "scenes/Biker/Shoved01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			// {	scenename = "scenes/Biker/Shoved02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/Shoved03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/Shoved04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/Shoved05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/Shoved06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/Shoved07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/HurtMinor04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/HurtMajor01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/HurtMajor05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Biker/NegativeNoise08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{   scenename = "scenes/Biker/ReactionStartled01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Whoah!
			{   scenename = "scenes/Biker/ReactionStartled02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //AHHHH!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_francis_from_louis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Biker" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Manager" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/Biker/Biker_FriendlyFireLouis03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //OW! Louis!
			{	scenename = "scenes/Biker/NameLouis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Louis! (loud)
			{	scenename = "scenes/Biker/NameLouis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Louissss! (loud)
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_francis_from_bill_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Biker" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "NamVet" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/Biker/Biker_FriendlyFireBill01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //AH! You havin' some kinda flashback Old Man?
			{	scenename = "scenes/Biker/Biker_FriendlyFireBill02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //God DAMMIT, Bill.
			{	scenename = "scenes/Biker/NameBill01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Bill! (loud)
			{	scenename = "scenes/Biker/NameBill02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Billllll! (loud)
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_francis_from_zoey_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Biker" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "TeenGirl" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/Biker/Biker_FriendlyFireZoey02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Knock it off, Zoey.
			{	scenename = "scenes/Biker/NameZoey01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Zoey! (loud)
			{	scenename = "scenes/Biker/NameZoey02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Zoeyyyyy! (loud)
		],
		group_params = g_rr.RGroupParams({})
	},
	
	// ==========================LOUIS==========================
	{
		name = "shovsurv_louis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Manager" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			// {	scenename = "scenes/Manager/FriendlyFire01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey, man, that hurt.
			{	scenename = "scenes/Manager/FriendlyFire02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //AH! Will you knock it off?
			{	scenename = "scenes/Manager/FriendlyFire03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Do I look like one of them?
			{	scenename = "scenes/Manager/FriendlyFire06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey, man, that's not cool.
			{	scenename = "scenes/Manager/FriendlyFire10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Look at my face, do I look like them?
			{	scenename = "scenes/Manager/FriendlyFire13.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ahhh Mother
			{	scenename = "scenes/Manager/TeamKillAccident01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Woah man, you gotta be careful.
			{	scenename = "scenes/Manager/TeamKillAccident02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Woah man, you gotta be careful.
			{	scenename = "scenes/Manager/TeamKillAccident03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What the hell man?
			{	scenename = "scenes/Manager/TeamKillAccident04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Be careful, what are you doing?
			{   scenename = "scenes/Manager/Swears02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Dammit.
			{   scenename = "scenes/Manager/C6DLC3SECONDSAFEROOM37.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Are you joking?

			// GRUNTS/SIMILAR
			{	scenename = "scenes/Manager/Shoved01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			// {	scenename = "scenes/Manager/Shoved02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			// {	scenename = "scenes/Manager/Shoved03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Manager/Shoved04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Manager/Shoved05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Manager/HurtMinor01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Manager/HurtMinor03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/Manager/HurtMinor06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_louis_from_francis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Manager" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Biker" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/Manager/Manager_FriendlyFireFrancis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Francis, What the HELL is wrong with you?
			{	scenename = "scenes/Manager/Manager_FriendlyFireFrancis06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //[angry] Francis!
			{	scenename = "scenes/Manager/Manager_FriendlyFireFrancis07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Go on do it one more time, fat man.
			{	scenename = "scenes/Manager/Manager_FriendlyFireFrancis08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //[angry] Francis!
			{	scenename = "scenes/Manager/NameFrancis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Francis! (loud)
			{   scenename = "scenes/Manager/C6DLC3SECONDSAFEROOM36.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Come on, Francis. Give it a rest.
			{   scenename = "scenes/Manager/HunterFrancisPounced01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Francis!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_louis_from_bill_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Manager" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "NamVet" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/Manager/Manager_FriendlyFireBill02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Whoah, whoah whoah! Jesus, Bill, what are you doing?
			{	scenename = "scenes/Manager/Manager_FriendlyFireBill03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //William! Come on, man!
			{	scenename = "scenes/Manager/Manager_FriendlyFireBill04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Watch it, Bill!
			{	scenename = "scenes/Manager/Manager_FriendlyFireBill05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //[angry] Bill!
			{	scenename = "scenes/Manager/Manager_FriendlyFireBill08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //[angry] Bill!
			{	scenename = "scenes/Manager/Manager_FriendlyFireBill09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //[angry] Bill!
			{	scenename = "scenes/Manager/NameBill01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Bill! (loud)
			{	scenename = "scenes/Manager/NameBill02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Bill! (loud)
			{   scenename = "scenes/Manager/HunterBillPounced01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Bill!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_louis_from_zoey_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "Manager" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "TeenGirl" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/Manager/Manager_FriendlyFireZoey02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //You gotta stop that shit, Zoey!
			{	scenename = "scenes/Manager/Manager_FriendlyFireZoey05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //[angry] Zoey!
			{	scenename = "scenes/Manager/Manager_FriendlyFireZoey07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //[angry] Zoey!
			{	scenename = "scenes/Manager/NameZoey02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Zoey! (loud)
			{   scenename = "scenes/Manager/HunterZoeyPounced02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Zoey!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	// ==========================BILL==========================
	{
		name = "shovsurv_bill_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "NamVet" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			{	scenename = "scenes/NamVet/FriendlyFire01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ahh! That hurt!
			{	scenename = "scenes/NamVet/FriendlyFire02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ah! Knock it off!
			{	scenename = "scenes/NamVet/FriendlyFire07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Jesus H Christ, I'm on your side.
			{	scenename = "scenes/NamVet/FriendlyFire17.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Who's side are you on, kid?
			{	scenename = "scenes/NamVet/ReactionNegative07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //God dammit
			{	scenename = "scenes/NamVet/ReactionNegative09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Son of a bitch
			{	scenename = "scenes/NamVet/ReactionNegative10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Dammit
			{	scenename = "scenes/NamVet/ReactionStartled01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Whoah!
			{	scenename = "scenes/NamVet/TeamKillAccident01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Be careful!
			{	scenename = "scenes/NamVet/TeamKillAccident02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Have you lost your mind?
			{	scenename = "scenes/NamVet/TeamKillAccident04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Watch it, Watch it!
			{   scenename = "scenes/NamVet/SwearCoupdeGrace02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Go to hell.
			{   scenename = "scenes/NamVet/Swears03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Son of a bitch.
			{   scenename = "scenes/NamVet/Swears04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Bull-frickin-horseshit.
			{   scenename = "scenes/NamVet/Swears08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Dammit.
			{   scenename = "scenes/NamVet/Swears09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //God DAMMIT.

			// GRUNTS/SIMILAR
			{	scenename = "scenes/NamVet/Shoved01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/Shoved02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/Shoved03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/Shoved04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/Shoved05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/HurtMinor03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/HurtMinor04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/HurtMinor05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/HurtMinor06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/NamVet/HurtMinor07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_bill_from_francis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "NamVet" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Biker" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/NamVet/FriendlyFireFrancis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Jesus H Christ, Francis!
			{	scenename = "scenes/NamVet/NamVet_FriendlyFireFrancis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What the hell are you doin' Francis?
			{	scenename = "scenes/NamVet/NamVet_FriendlyFireFrancis03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Francis! [through gritted teeth]
			{	scenename = "scenes/NamVet/NameFrancis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Francis! (loud)
			{	scenename = "scenes/NamVet/NameFrancis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Fraaaaancis! (loud)
			{   scenename = "scenes/NamVet/C6DLC3SECONDSAFEROOM12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Cut the horseshit, Francis.
			{   scenename = "scenes/NamVet/Generic14.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Don't be an ass, Francis.
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_bill_from_louis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "NamVet" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Manager" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/NamVet/NamVet_FriendlyFireLouis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Knock it off, Louis!
			{	scenename = "scenes/NamVet/NamVet_FriendlyFireLouis03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Louis! [through gritted teeth]
			{	scenename = "scenes/NamVet/NameLouis01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Louis! (loud)
			{	scenename = "scenes/NamVet/NameLouis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Looooouis! (loud)
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_bill_from_zoey_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "NamVet" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "TeenGirl" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/NamVet/NamVet_FriendlyFireZoey04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Zoey! [through gritted teeth]
			{	scenename = "scenes/NamVet/NameZoey01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Zoey! (loud)
			{	scenename = "scenes/NamVet/NameZoey02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Zooooooey! (loud)
		],
		group_params = g_rr.RGroupParams({})
	},
	
	// ==========================ZOEY==========================
	{
		name = "shovsurv_zoey_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "TeenGirl" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
		],
		responses =
		[
			// LINES
			// {	scenename = "scenes/TeenGirl/FriendlyFire02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey, that hurt!
			{	scenename = "scenes/TeenGirl/FriendlyFire03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Watch it!
			{	scenename = "scenes/TeenGirl/FriendlyFire07.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //ow! HEY!
			{	scenename = "scenes/TeenGirl/FriendlyFire08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Stop it already!
			{	scenename = "scenes/TeenGirl/FriendlyFire10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey!
			{	scenename = "scenes/TeenGirl/FriendlyFire11.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //That's not funny.
			{	scenename = "scenes/TeenGirl/FriendlyFire12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //STOP IT!
			{	scenename = "scenes/TeenGirl/FriendlyFire14.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Hey, come on! Stop!
			{	scenename = "scenes/TeenGirl/FriendlyFire17.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What the hell?
			{	scenename = "scenes/TeenGirl/FriendlyFire18.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //What the!
			// {	scenename = "scenes/TeenGirl/FriendlyFire22.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ow! that hurt!
			{	scenename = "scenes/TeenGirl/FriendlyFire23.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ow!
			{	scenename = "scenes/TeenGirl/FriendlyFire24.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Why would you do that to me?
			{	scenename = "scenes/TeenGirl/ReactionNegative11.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Are you kidding me?
			{	scenename = "scenes/TeenGirl/TeamKillAccident03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //You REALLY have to be more careful!
			{	scenename = "scenes/TeenGirl/TeamKillAccident05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Be careful!
			{	scenename = "scenes/TeenGirl/TeamKillAccident06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Stop Stop!
			{	scenename = "scenes/TeenGirl/TeamKillAccident08.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Woah.  Careful!
			{	scenename = "scenes/TeenGirl/HordeAttack04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Shit!
			{	scenename = "scenes/TeenGirl/HordeAttack14.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Dammit!
			{   scenename = "scenes/TeenGirl/Swear02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Shit.
			{   scenename = "scenes/TeenGirl/Swear09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Ah bullshit.
			{   scenename = "scenes/TeenGirl/Swear10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Dammit.

			// GRUNTS/SIMILAR
			{	scenename = "scenes/TeenGirl/HordeAttack05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HordeAttack10.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HordeAttack13.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HordeAttack21.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HordeAttack22.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HordeAttack25.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HordeAttack28.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HordeAttack30.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/Shoved01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/Shoved02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/Shoved03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/Shoved04.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/Shoved05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/Shoved06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HurtMajor01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/HurtMajor02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{	scenename = "scenes/TeenGirl/NegativeNoise13.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}
			{   scenename = "scenes/TeenGirl/ReactionNegativeSpecial01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //[Frustration sound]
            {   scenename = "scenes/TeenGirl/ReactionNegativeSpecial03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //[Frustration sound]
            {   scenename = "scenes/TeenGirl/ReactionNegativeSpecial05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //[Frustration sound]
            {   scenename = "scenes/TeenGirl/ReactionNegativeSpecial06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //[Frustration sound]
            {   scenename = "scenes/TeenGirl/ReactionNegativeSpecial09.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //[Frustration sound]
            {   scenename = "scenes/TeenGirl/ReactionNegativeSpecial12.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //[Frustration sound]
            {   scenename = "scenes/TeenGirl/ReactionNegativeSpecial13.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //[Frustration sound]
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_zoey_from_francis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "TeenGirl" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Biker" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/TeenGirl/TeenGirl_FriendlyFireFrancis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ow. Knock that shit off, Francis.
			{	scenename = "scenes/TeenGirl/NameFrancis03.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Francis! (loud)
			{	scenename = "scenes/TeenGirl/NameFrancis05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Francis! (loud)
			{   scenename = "scenes/TeenGirl/C6DLC3FRANCISDIES01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //FRANCIS!
			{   scenename = "scenes/TeenGirl/C6DLC3FRANCISDIES02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //FRANCIS!
			{   scenename = "scenes/TeenGirl/HunterFrancisPounced01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Francis!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_zoey_from_louis_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "TeenGirl" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "Manager" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/TeenGirl/NameLouis02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Louis (quiet)
			{	scenename = "scenes/TeenGirl/NameLouis05.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Louis! (loud)
			{	scenename = "scenes/TeenGirl/NameLouis06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Louis! (loud)
			{   scenename = "scenes/TeenGirl/HunterLouisPounced01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Louis!
		],
		group_params = g_rr.RGroupParams({})
	},
	
	{
		name = "shovsurv_zoey_from_bill_shoved_lines",
		criteria =
		[
			[ "concept", "Shoved" ],
			[ "who", "TeenGirl" ],
			[ "speaking", 0 ],
			[ "coughing", 0 ],
			[ "shover", "NamVet" ],
			[ "randomnum", 0,25 ],
		],
		responses =
		[
			{	scenename = "scenes/TeenGirl/TeenGirl_FriendlyFireBill01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Bill, come on Bill!
			{	scenename = "scenes/TeenGirl/TeenGirl_FriendlyFireBill02.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Ow. Dammit. Bill!
			{	scenename = "scenes/TeenGirl/NameBill06.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	} //Bill! (loud)
			{   scenename = "scenes/TeenGirl/HunterBillPounced01.vcd", applycontext = {context = "FriendlyFire", value = 1, duration = 5}	}  //Bill!
		],
		group_params = g_rr.RGroupParams({})
	},
];

g_rr.rr_ProcessRules( newrules );

SHOVSURV.ParseConfigFile();

__CollectGameEventCallbacks(SHOVSURV);