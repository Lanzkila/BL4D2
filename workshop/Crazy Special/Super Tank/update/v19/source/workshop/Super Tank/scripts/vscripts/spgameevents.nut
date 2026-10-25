::GameEventsRegister <- 
{
	OnGameEvent_round_start_post_nav = function(event)
	{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return;

		KirinSuperTankRuntimeInitialized = true;
		g_ModeScript.SpawnParticles();
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, true, SpawnTankIfnone, Utils.GetRandValueFromArray(Players.Survivors()));
		/* EntFire */ KirinSTToggle_EntFire("worldspawn", "RunScriptCode", "g_ModeScript.ConfigsFilesFunction()", 3.5, null);
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.5, true, SetupDummies, Utils.GetRandValueFromArray(Players.Survivors()));
		/* EntFire */ KirinSTToggle_EntFire("worldspawn", "RunScriptCode", "g_ModeScript.UpdateTankList()", 3.5, null);
		
		if(Utils.HasMapRestarted())
		{
			foreach(players in Players.Survivors())
			{
				if(players.IsEntityValid() && GetGlowColor(players.GetBaseEntity()) > 0)
				{
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(players.GetBaseEntity(), "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(players.GetBaseEntity(), "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(players.GetBaseEntity(), "m_Glow.m_iGlowType", 0);
				}
			}
		}
	}
	OnGameEvent_tank_spawn = function(event)
	{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return;

		if("userid" in event)
		{
			local entity = GetPlayerFromUserID(event.userid);
			if(entity != null && entity.IsValid())
				HasTank = true;
		}
	}
	OnGameEvent_player_incapacitated = function(event)
	{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return;

		if("userid" in event && "attacker" in event)
		{
			local victim = GetPlayerFromUserID(event.userid);
			local atk = GetPlayerFromUserID(event.attacker);
			if(victim == null || atk == null)
				return;
			local TankScope = atk.GetScriptScope();
			if(victim.IsSurvivor() && !atk.IsSurvivor() && atk.GetZombieType() == 8 && (GetEntityColor(atk) == 263173 || (("HasAbilities" in TankScope) && ("police" in TankScope.HasAbilities))))
				SwordsOFTheRevealingLight(victim, atk);
		}
	}
	OnGameEvent_player_spawn = function(event)
	{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return;

		local ent = GetPlayerFromUserID(event.userid);
		local SpawnMethod = null;
		if(TankSettingOption.Spawn_Mod_Tanks_Only)
			SpawnMethod = 1;
		else if(TankSettingOption.Spawn_Custom_Tanks_Only)
			SpawnMethod = 2;
		if(TankSettingOption.Spawn_Both_Tanks || (TankSettingOption.Spawn_Custom_Tanks_Only && TankSettingOption.Spawn_Mod_Tanks_Only))
			SpawnMethod = 3;
			
		if(ent == null || !ent.IsValid())
			return;

		// Human player entities are reused between infected lives. If this player
		// was a SuperTank before, clean the old Tank state before doing anything
		// with the new class.
		if(ent.IsSurvivor() || ent.GetZombieType() != 8)
		{
			CleanupSuperTankPlayer(ent);
			return;
		}

		// A new Tank life must start clean, even if the same human was a Tank
		// earlier in this round.
		CleanupSuperTankPlayer(ent, true);
		if (ent in ::KirinSuperTankToggle.Tanks) delete ::KirinSuperTankToggle.Tanks[ent];
		KirinSTToggle_TrackTank(ent);
		ent.ValidateScriptScope();
		ent.GetScriptScope().SuperTankRuntimeOwner <- true;

		if(TankSettingOption.Disable_All_Powers > 0)
			return;
		if(SpawnMethod == 1)
			RandomTankSkill(ent);
		else if(SpawnMethod == 2)
			RandomCustomTankSkill(ent);
		else
		{
			if(RandomInt(0, 1) > 0)
				RandomTankSkill(ent);
			else
				RandomCustomTankSkill(ent);
		}
	}
	OnGameEvent_player_hurt = function(event)
	{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return;

		if("userid" in event && "attacker" in event)
		{
			local atk = GetPlayerFromUserID(event.attacker);
			local vic = GetPlayerFromUserID(event.userid);
			if(atk == null || vic == null || !atk.IsValid() || !vic.IsValid())
				return;

			local dmgType = GetEventInt(event, "type");
			if(GetEntityColor(atk) == 10066177)
			{
				foreach(victim in Players.All())
				{
					if(victim.GetBaseEntity() == vic)
						victim.HurtTime(RandomInt(1, 2), 8, 0.5, RandomFloat(1.0, 3.0));
				}
			}
			if(atk.GetZombieType() == 9 && vic.GetZombieType() == 8)
			{
				if(dmgType != 8 && dmgType != 2056 && dmgType != 268435464)
					showhud(atk, vic);
			}
		}
	}

	OnGameEvent_player_death = function(event)
	{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return;

		if("userid" in event)
		{
			local _dead = GetPlayerFromUserID(event.userid);
			if(_dead == null || !_dead.IsValid())
				return;

			local _atk = null;
			if("attacker" in event)
				_atk = GetPlayerFromUserID(event.attacker);
			
			_dead.ValidateScriptScope();
			local TankScope = _dead.GetScriptScope();
			if(_dead.GetZombieType() == 8)
			{
				if(("ElementTank" in TankScope))
				{
					local ent = null;
					while(ent = Entities.FindByClassname(ent, "player"))
					{
						if(!ent.IsSurvivor())
							continue;
						if(("Ele_Burn" in ent.GetScriptScope()))
							delete ent.GetScriptScope().Ele_Burn;
						if(("Ele_Shock" in ent.GetScriptScope()))
							delete ent.GetScriptScope().Ele_Shock;
					}
				}
				if(HellfireLimit > 0 && GetEntityColor(_dead) == 10066177 && ("HellfireTank" in TankScope))
					HellfireLimit--;
				
				if(GetEntityColor(_dead) == 16713472 && BinderLimit > 0)
					BinderLimit--;
				
				if(OverlordLimit > 0 && ("ovlclass" in TankScope))
					OverlordLimit--;
				
				if(EXTankLimit > 0 && GetEntityColor(_dead) == 13369345)
					EXTankLimit--;
				
				if(HydroLimit > 0 && GetEntityColor(_dead) == 154 && ("HydroTank" in TankScope))
					HydroLimit--;

				if(DeluTankLimit > 0 && GetEntityColor(_dead) == 26317 && ("DelusionTank" in TankScope))
					DeluTankLimit--;
					
				if(LegionTankLimit > 0 && GetEntityColor(_dead) == 7829365 && (("LegionTank" in TankScope) || ("MechOvl" in TankScope)))
					LegionTankLimit--;
				
				if(EQTankLimit > 0 && GetEntityColor(_dead) == 13395457)
					EQTankLimit--;
				
				if(("ArcanaTank" in _dead.GetScriptScope()))
					ClientPrint(null, 3, "\x03" + "Arcana Tank" + "\x01" + ": I... failed... But I'll keep getting stronger...");
				
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_iGlowType", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_bFlashing", 0);
				local rewards = TankSettingOption.Tank_Rewards_Type;
				if(rewards > 2)
					rewards = RandomInt(1,2);
				if(rewards == 1)
				{
					for(local i = 0; i < RandomInt(3, 5); i++)
						SpawnSingleRandomItem(TankItems, _dead.GetOrigin() + Vector(0, 0, 24));
				}
				if(rewards == 2)
				{
					for(local i = 0; i < RandomInt(3, 5); i++)
						SpawnSingleRandomItem(TankItemsMinor, _dead.GetOrigin() + Vector(0, 0, 24));
				}
				switch(GetEntityColor(_dead))
				{
					case 154:
					{
						foreach(obj in Players.Survivors())
						{
							local base_entity = obj.GetBaseEntity();
							if(GetGlowColor(base_entity) == 13421568)
							{
								/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", 0);
								/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 0);
							}
							if(NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") < 1.0)
								/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", 1.0);
							
							if(GetEntityColor(base_entity) == 3355648)
								/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, base_entity);
						}
						break;
					}
					case 1:
					{
						if(AuthoTankLimit > 0)
							AuthoTankLimit--;
						if(("dheadtank" in _dead.GetScriptScope()))
							ClientPrint(null, 3, "\x03" + "Authority Tank" + "\x01" + ": I... lost? But Arcana Tank will avenge me..");
						break;
					}
				}
			}
			if(!_dead.IsSurvivor() && _dead.GetZombieType() != 8)
			{
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_iGlowType", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_bFlashing", 0);
				if(("NecOvlCurse" in _dead.GetScriptScope()))
					NecroOvlDeathCurse(_dead.GetOrigin());
				local vobj = Utils.GetEntityOrPlayer(_dead);
				if(("SpwOvlMinion" in vobj.GetScriptScope()))
				{
					if((_dead.GetEntityIndex() in MinionLimit))
						delete MinionLimit[_dead.GetEntityIndex()];
				}
			}
			if(_dead.GetZombieType() == 9)
			{
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_iGlowType", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_dead, "m_Glow.m_bFlashing", 0);
				if(_atk != null && _atk.IsValid() && (GetEntityColor(_atk) == 16724890 || ("HasAbilities" in _atk.GetScriptScope() && "nec" in _atk.GetScriptScope().HasAbilities)))
				{
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, VoidBody, _atk);
					ZSpawn({ type = RandomInt(1, 6), pos = _dead.GetOrigin()});
				}
				if(_atk != null && _atk.IsValid() && _atk.GetZombieType() == 8 && IsPlayerABot(_atk) && _dead.GetNetworkIDString().find("81555921") != null)
					ClientPrint(null, 5,"\x03"+GetTankType(_atk) +" Tank: " + "\x01" + "lmao noob " + _dead.GetPlayerName());
			}


			// Final safety cleanup for a human SuperTank death. Repeating timers will
			// also stop because IsTankDying() now rejects dead/non-Tank player lives.
			CleanupSuperTankPlayer(_dead);
		}
		if("entityid" in event)
		{
			local entity = EntIndexToHScript(event.entityid);
			if(entity.IsValid())
			{
				if(GetGlowColor(entity) != 1)
				{
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 0);
				}
				if(entity.GetClassname() == "infected" && ("NecroCommon" in entity.GetScriptScope()) && RandomInt(0, 100) > 90)
					ConvertInfected(entity);
				
				if(entity.GetClassname() == "infected" && ("NecroOvlCommon" in entity.GetScriptScope() && RandomInt(0, 100) > 80))
					ConvertInfectedOvl(entity);
			
				if(entity.GetClassname() == "infected" && ("SpawnSpecial" in entity.GetScriptScope()) && RandomInt(0, 100) > 50)
					ConvertInfectedOvl(entity);
					
				if(entity.GetClassname() == "infected" && ("ShamanBuff" in entity.GetScriptScope()) && RandomInt(0, 100) > 60)
				{
					local EntScope = entity.GetScriptScope();
					if(("BuffBomb" in EntScope))
						ActivateShamanCurse(entity, "bomb");
					
					if(("BuffFire" in EntScope))
						ActivateShamanCurse(entity, "fire");
					
					if(("BuffAcid" in EntScope))
						ActivateShamanCurse(entity, "acid");
					
					if(("BuffGas" in EntScope))
						ActivateShamanCurse(entity, "gas");
					
					if(("BuffMut" in EntScope))
						ActivateShamanCurse(entity, "mutate");
				}
			}
		}
	}
	OnGameEvent_ability_use = function(event)
	{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return;

		if("userid" in event && "ability" in event)
		{	
			local _ability = GetEventString(event, "ability");
			if(_ability == "ability_throw" && Director.IsTankInPlay())
			{
				local entity = GetPlayerFromUserID(event.userid);
				if(entity != null && entity.IsValid() && entity.GetZombieType() == 8)
				{
					entity.ValidateScriptScope();
					local TankScope = entity.GetScriptScope();
					if("ShiftTank" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, true, RockAbilities, entity);
					if("FireTank" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, true, RockAbilities, entity);
					if("NoxiousTank" in TankScope || "AcidTank" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, RockEntity, entity);
					if("dheadtank" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, DheadRockThrow, entity);
					if(("CorruptedTank" in TankScope) || ("boomlord" in TankScope))
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, VomitRock, entity);
					if(("NukeTank" in TankScope) || ("Exsive" in TankScope))
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, ExplosiveRock, entity);
					if("DoomsdayTank" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, DoomsdayRock, entity);
					if("MeteorLord" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, MeteorLordRock, entity);
					if(("HellfireTank" in TankScope) || ("Hellflame" in TankScope))
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, HellfireRock, entity);
					if("HydroTank" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, hydroRock, entity);
					if(("LegionTank" in TankScope) || ("MechOvl" in TankScope))
					{
						if("LegionTank" in TankScope)
							/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, LegionRock, entity);
						else
							/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, MechOvlRock, entity);
					}
					if("Lightning" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, LightningRock, entity);
					if("blacklord" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, BlackRockEntity, entity);
					if("stforge" in TankScope)
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.01, true, SteelTankRock, entity);
				}
			}
		}
	}
}
__CollectEventCallbacks(GameEventsRegister, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);  