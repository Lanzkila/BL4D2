::TankList <- {};
::CustomList <- {};
::RandomTankSkill <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;
	KirinSTToggle_TrackTank(ent);

	if(ent == null || !ent.IsValid())
		return;
	
	local map_name = Director.GetMapName().tolower();
	if(map_name == "c1m1_hotel" && !("KirinManualSuperTankApply" in getroottable() && KirinManualSuperTankApply))
		return;
	if(TankSettingOption.Disable_All_Powers > 0)
		return;
	if(ent.GetZombieType() == 8 && (Director.IsTankInPlay() || ("KirinManualSuperTankApply" in getroottable() && KirinManualSuperTankApply)))
	{	
		local TankID = GetTankSpawnName("def");
		local OVL_CHANCE = RandomInt(0, 99);
		local Notice = TankSettingOption.Tank_Spawn_Notify;
		local DScript = DirectorScript.GetDirectorOptions();
		local ovllim = TankSettingOption.Overlord_Tank_Limit;
		local hiddenlim = TankSettingOption.Hidden_Tank_Limit;
		local HiddenCon = TankSettingOption.No_Hidden_Tank_After_Restart_Times;
		local ExtraHealth = 0;
		local healthmult = 0;
		local Fire = false;
		if(TankID == null)
		{
			for(local i = 0; i < 100; ++i)
			{
				if(TankID != null)
					break;
				TankID = GetTankSpawnName("def");
			}
		}
		if(TankSettingOption.Hidden_Tank_Enable > 0 && RandomInt(0, 99) < TankSettingOption.Hidden_Tank_Chance && hiddenlim > AuthoTankLimit && Utils.GetMapRestarts() < HiddenCon)
		{
			SpecialTank(ent);
			return;
		}
		if(TankID == null)
			return;
		
		ent.ValidateScriptScope();
		local TankScope = ent.GetScriptScope();
		if(TankID.find("Shield") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Shield_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Shield_Tank.Variant_Chance) 
			{
				TankScope.ShieldTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, ActivateShield, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 178 102", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Shield Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
			}
			else
			{
				Fire = TankSettingsTable.Shield_Tank.Variant_Fire_Immune;
				TankScope.IsFortress <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, ActivateShield, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 178 102", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "Fortress Tank " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Shield Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Shield_Tank.Base_Health;
			healthmult = TankSettingsTable.Shield_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Swift") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Swift_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Swift_Tank.Variant_Chance)
			{
				local speed = TankPowerSetting.Swift.Move_Speed;
				if(speed < 1)
					speed = 1;
				Fire = TankSettingsTable.Swift_Tank.Fire_Immune;
				TankScope.SwiftTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.35, false, SwiftImpact, ent);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", speed);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 102 255", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Swift Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				local timer = TankPowerSetting.Swift.Shift_Teleport_Interval;
				Fire = TankSettingsTable.Swift_Tank.Variant_Fire_Immune;
				if(timer <= 3)
					timer = 3;
				TankScope.ShiftTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, true, Hyperdrive, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 102 255", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Shift Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Swift Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Swift_Tank.Base_Health;
			healthmult = TankSettingsTable.Swift_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Black_Hole") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Black_Hole_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Black_Hole_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Black_Hole_Tank.Fire_Immune;
				local timer = TankPowerSetting.Black_Hole.Black_Hole_Interval;
				if(timer < 5)
					timer = 5
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, true, ActivateBlackHole, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "64 64 64", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Black Hole Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Black_Hole_Tank.Variant_Fire_Immune;
				local Black_hole_prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(blackhole_prop);
				Black_hole_prop.SetOrigin(ent.GetOrigin() + Vector(0,0,-120));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, Black_hole_prop);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "10", 0, null, Black_hole_prop);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, Black_hole_prop, Black_hole_prop);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Black_hole_prop, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, ent, Black_hole_prop);
				TankScope.SingularityTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, true, SingularityEventHorizon, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "64 64 64", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Singularity Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Black Hole Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Black_Hole_Tank.Base_Health;
			healthmult = TankSettingsTable.Black_Hole_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Boomer") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Boomer_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Boomer_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Boomer_Tank.Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "178 102 255", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Boomer Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Boomer_Tank.Variant_Fire_Immune;
				local timer = TankPowerSetting.Boomer.Corrupted_Vomit_Interval;
				if(timer < 1)
					timer = 1
				TankScope.CorruptedTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, true, VomitBomb, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "178 102 255", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Corrupted Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Boomer Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Boomer_Tank.Base_Health;
			healthmult = TankSettingsTable.Boomer_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Illusion") != null)
		{
			if(RandomInt(1, 99) > TankSettingsTable.Illusion_Tank.Variant_Chance || DeluTankLimit > 0)
			{
				Fire = TankSettingsTable.Illusion_Tank.Fire_Immune;
				TankScope.IsIllusioning <- KirinSTToggle_ScopeValue(TankScope, "IsIllusioning", false);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "51 153 255", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Illusion Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else 
			{
				if(DeluTankLimit < 1)
				{
					local timer = TankPowerSetting.Illusion.Delusion_Skill_Interval;
					if(timer < 5)
						timer = 5;
					DeluTankLimit++;
					TankScope.DelusionTank <- true;
					TankScope.Delusioning <- false;
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "51 153 255", 0, null, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CreateDelusion, {tank = ent, colorid = "51 153 255"});
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, DelusionGhostProp, {tank = ent, colorid = "51 153 255"});
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(8, false, StartIllusionDoppel, {tank = ent, colorid = "51 153 255"});
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, true, StartIllusionDoppel, {tank = ent, colorid = "51 153 255"})
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Delusion Tank]" + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Illusion Variant");
					if(Notice > 2)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Illusion_Tank.Base_Health;
			healthmult = TankSettingsTable.Illusion_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Lightning") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Lightning_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Lightning_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Lightning_Tank.Fire_Immune;
				local timer = TankPowerSetting.Lightning.Zap_Interval;
				if(timer <= 0)
					timer = 0.1;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 204 204", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, LightningParent, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, true, Electrocute, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Lightning Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Lightning_Tank.Variant_Fire_Immune;
				local timerA = TankPowerSetting.Lightning.Electric_Mine_Interval;
				local timerB = TankPowerSetting.Lightning.Zap_Interval;
				if(timerA <= 0)
					timerA = 0.1;
				if(timerB <= 0)
					timerB = 0.1;
				TankScope.ThunderTank <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 204 204", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.2, false, ThunderZap, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ElectricMineField, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, Electrocute, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, LightningParent, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Thunderstorm Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Lightning Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Lightning_Tank.Base_Health;
			healthmult = TankSettingsTable.Lightning_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Death") != null)
		{
			local MoveSpeed = TankPowerSetting.Death.Death_Move_Speed;
			if(MoveSpeed < 0.3)
				MoveSpeed = 0.3;
			if(OVL_CHANCE < TankSettingsTable.Death_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Death_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Death_Tank.Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "128 128 128", 0, null, ent);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue",MoveSpeed);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Death Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Death_Tank.Variant_Fire_Immune;
				local Smoke = 
				{
					classname = "info_particle_system",
					targetname = "storm_eff" + UniqueString(),
					origin = Vector(0, 0, 0),
					angles = Vector(0,0,0),
					effect_name = "smoke_window",
					start_active = "1"
				}
				for(local i = 0; i < 2; i++)
				{
					local smk = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Smoke);
					smk.SetOrigin(ent.GetOrigin() + Vector(0,10,-10));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, ent, smk);
				}
				TankScope.VoidTank <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "128 128 128", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Void Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Death Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
			}
			ExtraHealth = TankSettingsTable.Death_Tank.Base_Health;
			healthmult = TankSettingsTable.Death_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Fire") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Fire_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Fire_Tank.Variant_Chance || HellfireLimit > 0)
			{
				local timerA = TankPowerSetting.Fire.Fire_Tank_Burning_Ground_Interval;
				local timerB = TankPowerSetting.Fire.Flame_Cloack_Interval
				if(timerA <= 5)
					timerA = 5;
				if(timerB <= 0)
					timerB = 0.1;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 102 102", 0, null, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0.2, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, FireGround, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, FlameCloack, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Fire Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			}
			else
			{
				HellfireLimit++;
				TankScope.HellfireTank <- true;
				local timerA = TankPowerSetting.Fire.Hellfire_Flame_Pillar_Interval;
				local timerB = TankPowerSetting.Fire.Flame_Cloack_Interval;
				if(timerA <= 0)
					timerA = 0.1;
				if(timerB <= 0.3)
					timerB = 0.3;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 102 102", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, HellfirePillar, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer((timerB - 0.2), true, FlameCloack, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, FlameParticleEffect, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Hellfire Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Fire Variant");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			}
			ExtraHealth = TankSettingsTable.Fire_Tank.Base_Health;
			healthmult = TankSettingsTable.Fire_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Spawner") != null)
		{
			local MaxMinions = 0;
			local timerA = 0;
			if(OVL_CHANCE < TankSettingsTable.Spawner_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Spawner_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Spawner_Tank.Fire_Immune;
				MaxMinions = TankPowerSetting.Spawner.Spawner_Max_Minions;
				timerA = TankPowerSetting.Spawner.Spawner_Spawn_Minions_Interval;
				if(timerA < 1)
					timerA = 1;
				if(MaxMinions <= 0)
					MaxMinions = 1;
				if("MaxSpecials" in DScript)
					DScript.MaxSpecials = MaxMinions;
				else if(!("MaxSpecials" in DScript))
					DScript.MaxSpecials <- MaxMinions;
					
				if("DominatorLimit" in DScript)
					DScript.DominatorLimit = 4;
				else if(!("DominatorLimit" in DScript))
					DScript.DominatorLimit <- 4;
				foreach(_inf in Objects.OfClassnameWithin("infected", ent.GetOrigin(), 4000.0))
				{
					_inf.BotAttack(Utils.GetRandValueFromArray(Players.Survivors()));
				}
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "96 96 96", 0, null, ent);
				DirectorScript.GetDirectorOptions().MaxSpecials = MaxMinions;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, SpawnMinions, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(14, true, CommandInfected, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Spawner Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Spawner_Tank.Variant_Fire_Immune;
				MaxMinions = TankPowerSetting.Spawner.General_Max_Minions;
				timerA = TankPowerSetting.Spawner.General_Spawn_Minions_Interval;
				if(MaxMinions < 1)
					MaxMinions = 1;
				if(timerA < 1)
					timerA = 1;
				if("MaxSpecials" in DScript)
					DScript.MaxSpecials = MaxMinions;
				else if(!("MaxSpecials" in DScript))
					DScript.MaxSpecials <- MaxMinions;
					
				if("DominatorLimit" in DScript)
					DScript.DominatorLimit = 4;
				else if(!("DominatorLimit" in DScript))
					DScript.DominatorLimit <- 4;
				TankScope.GeneralTank <- true;
				foreach(_inf in Objects.OfClassnameWithin("infected", ent.GetOrigin(), 4000.0))
				{
					_inf.BotAttack(Utils.GetRandValueFromArray(Players.Survivors()));
				}
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "96 96 96", 0, null, ent);
				DirectorScript.GetDirectorOptions().MaxSpecials = MaxMinions;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, SpawnMinions, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(11, true, CommandInfected, ent);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(255,255,255));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 99999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[General Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Spawner Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Spawner_Tank.Base_Health;
			healthmult = TankSettingsTable.Spawner_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Injury") != null)
		{
			local timerA = TankPowerSetting.Injury.Black_Fog_Interval;
			if(timerA <= 0)
				timerA = 0.1;
			if(RandomInt(1, 99) > TankSettingsTable.Injury_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Injury_Tank.Fire_Immune;
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(255,51,255));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 99999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, FogEffect, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, CreateInfectFog, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 51 255", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Injury Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Injury_Tank.Variant_Fire_Immune;
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(255,51,255));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 99999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
				TankScope.InfectTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, FogEffect, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, CreateInfectFog, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, InfectiousArea, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 51 255", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Infectious Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Injury Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Injury_Tank.Base_Health;
			healthmult = TankSettingsTable.Injury_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Explosive") != null)
		{
			if(EXTankLimit < 1)
			{
				local timerA = TankPowerSetting.Explosive.Explosion_Interval;
				if(timerA < 5)
					timerA = 5;
				if(OVL_CHANCE < TankSettingsTable.Explosive_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
				{
					OverLordTank(ent, TankID);
					return;
				}
				else if(RandomInt(1, 99) > TankSettingsTable.Explosive_Tank.Variant_Chance)
				{
					Fire = TankSettingsTable.Explosive_Tank.Fire_Immune;
					EXTankLimit++;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, MeguminExplosion, ent);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 51", 0, null, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Explosive Tank] " + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Common");
					if(Notice > 2)
					{
						if(!Fire)
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
						else
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
					}
				}
				else
				{
					local timerB = TankPowerSetting.Explosive.Nuke_Explosion_Interval;
					if(timerB < 5)
						timerB = 5;
					Fire = TankSettingsTable.Explosive_Tank.Variant_Fire_Immune;
					EXTankLimit++;
					TankScope.NukeTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer((timerA - 1), true, MeguminExplosion, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, MeguminExplosions, ent);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 51", 0, null, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Nuke Tank]" + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Explosive Variant");
					if(Notice > 2)
					{
						if(!Fire)
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
						else
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
					}
				}
				ExtraHealth = TankSettingsTable.Explosive_Tank.Base_Health;
				healthmult = TankSettingsTable.Explosive_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				ent.SetMaxHealth(ExtraHealth);
				ent.SetHealth(ExtraHealth);
				return;
			}
			else
				TankID = 999;
			
		}
		if(TankID.find("Earthquake") != null)
		{
			if(EQTankLimit < 1)
			{
				local timerA = TankPowerSetting.Earthquake.Earthquake_Interval;
				if(timerA < 5)
					timerA = 5;
				if(RandomInt(1, 99) > TankSettingsTable.Earthquake_Tank.Variant_Chance)
				{
					Fire = TankSettingsTable.Earthquake_Tank.Fire_Immune;
					EQTankLimit++;
					TankScope.EQRing <- 0;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, EarthquakeEffectInner, ent);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 153 51", 0.1, null, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Earthquake Tank] " + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Common");
					if(Notice > 2)
					{
						if(!Fire)
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
						else
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
					}
				}
				else
				{
					Fire = TankSettingsTable.Earthquake_Tank.Variant_Fire_Immune;
					local timerB = TankPowerSetting.Earthquake.Rupture_Seismic_Wave_Interval;
					if(timerB < 5)
						timerB = 5;
					EQTankLimit++;
					TankScope.EQRing <- 0;
					TankScope.RuptureTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, EarthquakeEffectInner, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, DisruptionWorld, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, RuptureEffect, ent);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 153 51", 0.1, null, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Rupture Tank]" + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Earthquake Variant");
					if(Notice > 2)
					{
						if(!Fire)
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
						else
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
					}
				}
				ExtraHealth = TankSettingsTable.Earthquake_Tank.Base_Health;
				healthmult = TankSettingsTable.Earthquake_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				ent.SetMaxHealth(ExtraHealth);
				ent.SetHealth(ExtraHealth);
				return;
			}
			else
				TankID = 999;
		}
		if(TankID.find("Bloodlust") != null)
		{
			local timerA = null;
			local timerB = null;
			if(RandomInt(1, 99) > TankSettingsTable.Bloodlust_Tank.Variant_Chance)
			{
				timerA = TankPowerSetting.Bloodlust.Bloodlust_Health_Regen_Cooldown;
				if(timerA < 1)
					timerA = 1;
				Fire = TankSettingsTable.Bloodlust_Tank.Fire_Immune;
				TankScope.bl_atkboost <- 0;
				TankScope.bl_speed <- 1.0;
				TankScope.bl_hpthereshore <- 0.8;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "198 0 0", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, StartRegenHP, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Bloodlust Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				timerA = TankPowerSetting.Bloodlust.Bloodhunger_Health_Regen_Interval;
				timerB = TankPowerSetting.Bloodlust.Bloodhunger_Drain_Health_Interval;
				if(timerA < 0.1)
					timerA = 0.1;
				if(timerB < 0.1)
					timerB = 0.1;
				Fire = TankSettingsTable.Bloodlust_Tank.Variant_Fire_Immune;
				TankScope.HungerTank <- true;
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.2);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "198 0 0", 0, null, ent);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(198, 0, 0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 8000);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_bFlashing", 3);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, HungerRegenHP, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, DrainHealth, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Bloodhunger Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Bloodlust Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Bloodlust_Tank.Base_Health;
			healthmult = TankSettingsTable.Bloodlust_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Alchemist") != null)
		{
			if(RandomInt(1, 99) > TankSettingsTable.Alchemist_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Alchemist_Tank.Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 255 102", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, AlchemistEffect, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Alchemist Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Alchemist_Tank.Variant_Fire_Immune;
				local timerA = TankPowerSetting.Alchemist.Elementalist_Skill_Interval;
				if(timerA < 5)
					timerA = 5;
				TankScope.ElementTank <- true;
				ElementSkills(ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ElementSkills, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 255 102", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Elementalist Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Alchemist Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Alchemist_Tank.Base_Health;
			healthmult = TankSettingsTable.Alchemist_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Meteor") != null)
		{
			local timerA = null;
			local timerB = null;
			if(OVL_CHANCE < TankSettingsTable.Meteor_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Meteor_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Meteor_Tank.Fire_Immune;
				timerA = TankPowerSetting.Meteor.Meteor_Interval;
				if(timerA < 0.1)
					timerA = 0.1;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 0 127", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, StartMeteor, ent);
				TankScope.MeteorCount <- 0;
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Meteor Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Meteor_Tank.Variant_Fire_Immune;
				timerA = TankPowerSetting.Meteor.Meteor_Interval;
				timerB = TankPowerSetting.Meteor.Doomsday_Meteor_Rain_Interval;
				if((timerA - 1) < 0.1)
					timerA = 0.1;
				if(timerB < 0.1)
					timerB = 0.1;
				TankScope.DoomsdayTank <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 0 127", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, StartMeteor, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, MeteorStorm, ent);
				TankScope.MeteorCount <- 0;
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Doomsday Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Meteor Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Meteor_Tank.Base_Health;
			healthmult = TankSettingsTable.Meteor_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Reflector") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Reflector_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Reflector_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Reflector_Tank.Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, ReflectShield, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "190 190 190", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Reflector Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{	
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				TankScope.DisarmTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, DisarmShield, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "190 190 190", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Disarm Tank]" + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Reflector Variant");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			}
			ExtraHealth = TankSettingsTable.Reflector_Tank.Base_Health;
			healthmult = TankSettingsTable.Reflector_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Immortal") != null)
		{
			if(OVL_CHANCE < TankSettingsTable.Immortal_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Immortal_Tank.Variant_Chance)
			{
				local BaseTime = TankPowerSetting.Immortal.Immortal_Base_Timer;
				local dmult = TankPowerSetting.Immortal.Immortal_Timer_Difficulty_Multiply;
				local diff = 0;
				local sDiff = GetDifficultyString().tolower();
				if(sDiff == "easy")
					diff = 0;
				else if(sDiff == "normal")
					diff += dmult * 1;
				else if(sDiff == "hard")
					diff += dmult * 2;
				else
					diff += dmult * 3;
				
				TankScope.ImmTimer <- BaseTime + (BaseTime * diff);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, true, Immortality, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 0 0", 0, null, ent);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(102, 0,0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 8000)
				if(Notice > 0)
				{
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Immortal Tank]" + "\x04" + "has been spawned");
					ClientPrint(null, 5, "Immortal Time: " + "\x03" + (BaseTime + (BaseTime * diff)));
				}
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)	
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			}
			else
			{
				local SamsaraLight = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",
				{	_light = "204 204 0"
					spotlight_radius = 300
					distance = 300
					brightness = 1
					style = 6
				});
				local lives = TankPowerSetting.Immortal.Samsara_Lives;
				if(lives < 1)
					lives = 1;
				Fire = TankSettingsTable.Immortal_Tank.Variant_Fire_Immune;
				TankScope.SamsaraTank <- true;
				TankScope.TankLives <- lives;
				TankScope.DamageMulti <- 1;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, true, Nirvana, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 0 0", 0, null, ent);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(204, 204,0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 8000)
				if(Notice > 0)
				{
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Samsara Tank]" + "\x04" + "has been spawned");
					ClientPrint(null, 5, "Lives: " + "\x03" + lives);
				}
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Immortal Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
				SamsaraLight.SetOrigin(ent.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, ent, SamsaraLight);
			}
			ExtraHealth = TankSettingsTable.Immortal_Tank.Base_Health;
			healthmult = TankSettingsTable.Immortal_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Acid") != null)
		{
			local timerA = TankPowerSetting.Acid.Acid_Droplet_Interval;
			if(timerA < 0.1)
				timerA = 0.1;
			if(RandomInt(1, 99) > TankSettingsTable.Acid_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Acid_Tank.Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, BurningAcid, ent);
				TankScope.AcidTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, AcidPath, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 153 0", 0, null, ent);
				if(Notice)
				{
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Acid Tank] " + "\x04" + "has been spawned");
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Acid_Tank.Variant_Fire_Immune;
				TankScope.NoxiousTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, BurningAcid, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, AcidPath, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, AcidArea, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 153 0", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Corrosive Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Acid Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Acid_Tank.Base_Health;
			healthmult = TankSettingsTable.Acid_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Freezing") != null)
		{		
			if(OVL_CHANCE < TankSettingsTable.Freezing_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Freezing_Tank.Variant_Chance || HydroLimit > 0)
			{
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, false, FreezingTankSet, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.6, false, FreezingAura, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Freezing Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			}
			else
			{
				if(HydroLimit < 1)
				{
					local timerA = TankPowerSetting.Freezing.Hydro_Circular_Bomb_Interval;
					if(timerA < 5)
						timerA = 5;
					HydroLimit++;
					TankScope.HydroTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, HydroBomb, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, false, FreezingTankSet, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.6, false, FreezingAura, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, HydroImapct, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Hydrofrost Tank] " + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Freezing Variant");
					if(Notice > 2)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Freezing_Tank.Base_Health;
			healthmult = TankSettingsTable.Freezing_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Necromancer") != null)
		{		
			if(OVL_CHANCE < TankSettingsTable.Necromancer_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Necromancer_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Necromancer_Tank.Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, NecromancerAura, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, NecroSmoke, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 204 0", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Necromancer Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Necromancer_Tank.Variant_Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, NecroSmoke, ent);
				TankScope.ShamanTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.25, true, ShamanBuff, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CallUndead, ent)
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 204 0", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Shaman Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Necromancer Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Necromancer_Tank.Base_Health;
			healthmult = TankSettingsTable.Necromancer_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Mech") != null)
		{	
			local timerA = TankPowerSetting.Mech.Air_Strike_Interval;
			if(timerA < 5)
				timerA = 5;
			local timerB = null;
			local timerC = null;
			if(OVL_CHANCE < TankSettingsTable.Mech_Tank.Overlord_Chance && OverlordLimit < ovllim && AuthoTankLimit < hiddenlim)
			{
				OverLordTank(ent, TankID);
				return;
			}
			else if(RandomInt(1, 99) > TankSettingsTable.Mech_Tank.Variant_Chance || LegionTankLimit > 0)
			{
				Fire = TankSettingsTable.Mech_Tank.Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, LegionLaserShort, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(13.5, true, LegionLaserBeam, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, LegionAirStrike, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "139 136 136", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Mech Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				if(LegionTankLimit < 1)
				{
					timerB = TankPowerSetting.Mech.Legion_Laser_Tower_Interval;
					timerC = TankPowerSetting.Mech.Legion_Flak_Tower_Interval;
					if(timerB < 5)
						timerB = 5;
					if(timerC < 5)
						timerC = 5;
					LegionTankLimit++;
					TankScope.LegionTank <- true;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, LegionLaserShort, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, LegionLaserBeam, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerC, true, LegionFlaskSentry, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, LegionAirStrike, ent);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_nextActivationTimer.m_duration", 10);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_nextActivationTimer.m_timestamp ", 15);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "139 136 136", 0, null, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Legion Tank] " + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Mech Variant");
					if(Notice > 2)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Mech_Tank.Base_Health;
			healthmult = TankSettingsTable.Mech_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Trickster") != null)
		{		
			if(RandomInt(1, 99) > TankSettingsTable.Trickster_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Trickster_Tank.Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, JesterRoulette, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "153 0 153", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Trickster Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Trickster_Tank.Variant_Fire_Immune;
				TankScope.JesterTank <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, JesterRoulette, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "153 0 153", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Jester Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Trickster Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Trickster_Tank.Base_Health;
			healthmult = TankSettingsTable.Trickster_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Admin") != null)
		{		
			if(RandomInt(1, 99) > TankSettingsTable.Admin_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Admin_Tank.Fire_Immune;
				TankScope.AdminTank <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 178 255", 0, null, ent);		
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CuteCommands, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Admin Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Admin_Tank.Variant_Fire_Immune;
				TankScope.Abusive <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 178 255", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, AdminCommands, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Abusive Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Admin Variant");
				if(Notice > 2)
				{	
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Admin_Tank.Base_Health;
			healthmult = TankSettingsTable.Admin_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Phantom") != null)
		{		
			if(RandomInt(1, 99) > TankSettingsTable.Phantom_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Phantom_Tank.Fire_Immune;
				TankScope.phantom <- true;
				ent.__KeyValueFromInt("rendermode", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.25);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "80", 0.1, null, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "99 99 99", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Phantom Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				TankScope.wraithtank <- true;
				ent.__KeyValueFromInt("rendermode", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.2);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "30", 0.1, null, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "99 99 99", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Wraith Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Phantom Variant");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			}
			ExtraHealth = TankSettingsTable.Phantom_Tank.Base_Health;
			healthmult = TankSettingsTable.Phantom_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Enrage") != null)
		{
			if(RandomInt(1, 99) > TankSettingsTable.Enrage_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Enrage_Tank.Fire_Immune;
				TankScope.er_atkboost <- 0;
				TankScope.er_speed <- 1.0;
				TankScope.er_hptheshold <- 0.8;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.15, true, EnrageMeter, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "153 76 0", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Enrage Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common")
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Enrage_Tank.Variant_Fire_Immune;
				TankScope.Berserk <- true;
				TankScope.er_atkboost <- 0.0;
				TankScope.er_speed <- 1.3;
				TankScope.er_hptheshold <- 0.9;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.15, true, EnrageMeter, ent);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "153 76 0", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Berserker Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Enrage Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Enrage_Tank.Base_Health;
			healthmult = TankSettingsTable.Enrage_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Wind") != null)
		{
			local timerA = null;
			if(RandomInt(1, 99) > TankSettingsTable.Wind_Tank.Variant_Chance)
			{
				timerA = TankPowerSetting.Wind.Wind_Tank_Current_Interval;
				if(timerA < 1)
					timerA = 1;
				Fire = TankSettingsTable.Wind_Tank.Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SetUpWindTank, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ReleaseWindyPowaaaaa, ent);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 128", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Wind Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				timerA = TankPowerSetting.Wind.Tempest_Wind_Current_Interval;
				if(timerA < 3)
					timerA = 3;
				Fire = TankSettingsTable.Wind_Tank.Variant_Fire_Immune;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SetUpWindTank, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SetUpStormTank, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ReleaseWindyPowaaaaa, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, StormCurrentPowa, ent);
				TankScope.TempestTank <- true;
				TankScope.ChainWindy <- 0;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 128", 0, null, ent);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(102,204,204));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 99999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ent, "m_flLaggedMovementValue", 1.15);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Tempest Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Wind Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Wind_Tank.Base_Health;
			healthmult = TankSettingsTable.Wind_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Steelweaver") != null)
		{
			local timerA = null;
			if(RandomInt(1, 99) > TankSettingsTable.Steelweaver_Tank.Variant_Chance)
			{
				timerA = TankPowerSetting.Steelweaver.Weaver_Skill_Interval;
				if(timerA < 5)
					timerA = 5;
				Fire = TankSettingsTable.Steelweaver_Tank.Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "104 97 97", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, SwordGuardian, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, RealityMarble, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Steelweaver Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				timerA = TankPowerSetting.Steelweaver.Forge_Flying_Weapons_Interval;
				if(timerA < 0)
					timerA = 0.1;
				Fire = TankSettingsTable.Steelweaver_Tank.Variant_Fire_Immune;
				TankScope.stforge <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "104 97 97", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, SwordGuardian, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, GateOfBabylon, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Steelforge Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Steelweaver Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Steelweaver_Tank.Base_Health;
			healthmult = TankSettingsTable.Steelweaver_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Thief") != null)
		{
			if(RandomInt(1, 99) > TankSettingsTable.Thief_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Thief_Tank.Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "250 250 50", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Thief Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Thief_Tank.Variant_Fire_Immune;
				TankScope.Purloiner <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "250 250 50", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Purloiner Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Theif Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Thief_Tank.Base_Health;
			healthmult = TankSettingsTable.Thief_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Binder") != null)
		{
			if(BinderLimit <= 0)
			{
				if(RandomInt(1, 99) > TankSettingsTable.Binder_Tank.Variant_Chance)
				{
					Fire = TankSettingsTable.Binder_Tank.Fire_Immune;
					BinderLimit++;
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 249 0", 0, null, ent);
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.2, true, GetBinder, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Binder Tank] " + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Common");
					if(Notice > 2)
					{
						if(!Fire)
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
						else
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
					}
				}
				else
				{
					Fire = TankSettingsTable.Binder_Tank.Variant_Fire_Immune;
					BinderLimit++;
					TankScope.Linker <- 0;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.2, true, GetLinker, ent);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 249 0", 0, null, ent);
					if(Notice > 0)
						ClientPrint(null, 5, "Caution: " + "\x03" + "[Linker Tank] " + "\x04" + "has been spawned");
					if(Notice > 1)
						ClientPrint(null, 5, "Class: " + "\x03" + "Binder Variant");
					if(Notice > 2)
					{
						if(!Fire)
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
						else
							ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
					}
				}
				ExtraHealth = TankSettingsTable.Binder_Tank.Base_Health;
				healthmult = TankSettingsTable.Binder_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				ent.SetMaxHealth(ExtraHealth);
				ent.SetHealth(ExtraHealth);
				return;
			}
			else
				TankID = 999;
		}
		if(TankID.find("Poison") != null)
		{
			if(RandomInt(1, 99) > TankSettingsTable.Poison_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Poison_Tank.Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "76 0 153", 0, null, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Poison Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Poison_Tank.Variant_Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "76 0 153", 0, null, ent);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(51,0,102));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 2);
				TankScope.VenomTank <- true;
				VenomTankSetup(ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Venom Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Poison Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Poison_Tank.Base_Health;
			healthmult = TankSettingsTable.Poison_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
		if(TankID.find("Police") != null)
		{
			if(RandomInt(1, 99) > TankSettingsTable.Police_Tank.Variant_Chance)
			{
				Fire = TankSettingsTable.Police_Tank.Fire_Immune;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "251 251 251", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, PoliceSetting, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Police Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else
			{
				Fire = TankSettingsTable.Police_Tank.Variant_Fire_Immune;
				TankScope.SwatTank <- true;
				TankScope.hpthreshold <- 0.75;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "251 251 251", 0, null, ent);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, PoliceSetting, ent);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[SWAT Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Police Variant");
				if(Notice > 2)
				{
					if(!Fire)
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
					else
						ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			ExtraHealth = TankSettingsTable.Police_Tank.Base_Health;
			healthmult = TankSettingsTable.Police_Tank.Health_Multiply;
			if(ExtraHealth <= 4000 && healthmult <= 0)
				return;
			ExtraHealth += ExtraHealth * healthmult;
			ent.SetMaxHealth(ExtraHealth);
			ent.SetHealth(ExtraHealth);
			return;
		}
	}
	else
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, RandomTankSkill, ent);
}
::OverLordTank <- function(entity, id)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;
	KirinSTToggle_TrackTank(entity);

	if(entity == null || !entity.IsValid())
		return;
	
	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	local ovllim = TankSettingOption.Overlord_Tank_Limit;
	local hiddenlim = TankSettingOption.Hidden_Tank_Limit;
	local ExtraHealth = 0;
	local healthmult = 0.0;
	if(ovllim < 1)
		ovllim = 1;
	if(hiddenlim < 1)
		hiddenlim = 1;
	if(OverlordLimit < ovllim && AuthoTankLimit < hiddenlim && TankSettingOption.Disable_All_Powers < 1)
	{
		// A Kirin menu spawn already supplies a verified live Tank handle.  The
		// Director flag can lag behind that handle for a few frames; accepting the
		// explicit manual latch avoids recursion and guarantees the selected
		// Overlord branch is initialized.
		if(Director.IsTankInPlay() || ("KirinManualSuperTankApply" in getroottable() && KirinManualSuperTankApply))
		{
			local TankID = id.tolower();
			if(TankID == null)
				TankID = "999";
			
			local Notice = TankSettingOption.Tank_Spawn_Notify;
			local ExtraHealth = 0;
			local healthmult = 0;
			local timerA = null;
			local timerB = null;
			local timerC = null;
			local timerD = null;
			if(TankID.find("fire") != null)
			{
				timerA = TankPowerSetting.Fire.Overlord_Fire_Rains_Interval;
				timerB = TankPowerSetting.Fire.Overlord_Flame_Cloack_Interval;
				if(timerA < 1)
					timerA = 1;
				if(timerB < 0.1)
					timerB = 0.1;
				OverlordLimit++;
				TankScope.Hellflame <- true;
				TankScope.ovlclass <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, FireRains, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, FlameSpin, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerB, true, FlameCloack, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, HellFlameWave, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, OverlordParticles, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255,128,0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 102 102", 0, null, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Inferno Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Fire Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Fire_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Fire_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("lightning") != null)
			{
				timerA = TankPowerSetting.Lightning.Overlord_Electrocute_Interval;
				if(timerA < 1)
					timerA = 1;
				OverlordLimit++;
				TankScope.Lightning <- true;
				TankScope.ovlclass <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, LightningZap, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, ThunderStorm, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.0, false, ElectricFieldOverlord, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(0,0,204));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 204 204", 0, null, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Thunderwrath Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Lightning Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Lightning_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Lightning_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("swift") != null)
			{
				timerA = TankPowerSetting.Swift.Overlord_Teleport_Interval;
				if(timerA < 3)
					timerA = 3;
				OverlordLimit++;
				TankScope.flashtank <- true; 
				TankScope.ovlclass <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(7, true, TeleportToSomeone, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ShiftToward, entity);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.35);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(102,102,255));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 2);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 102 255", 0, null, entity)
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Voidwalker Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Swift Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_customAbility", 0);
				ExtraHealth = TankSettingsTable.Swift_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Swift_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("death") != null)
			{
				OverlordLimit++;
				TankScope.deathlord <- true; 
				TankScope.ovlclass <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DeathCurse, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DeathHole, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255,255,255));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "100 100 100", 0, null, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Soulrender Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Death Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_customAbility", 0);
				ExtraHealth = TankSettingsTable.Death_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Death_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("boomer") != null)
			{
				timerA = TankPowerSetting.Boomer.Overlord_Vomit_Interval;
				if(timerA < 5)
					timerA = 5;
				OverlordLimit++;
				TankScope.boomlord <- true; 
				TankScope.ovlclass <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, VomitOverlord, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, VomitOverlord, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(18, true, SpawnBoomerOverlord, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, SpawnBoomerOverlord, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(178,102,255));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "178 102 255", 0, null, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Cataclysm Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Boomer Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Boomer_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Boomer_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("shield") != null)
			{
				local SpawnTable = 
				{
					model = "models/props_unique/airport/atlas_break_ball.mdl",
					targetname = "tank_ovl_shield" + UniqueString(),
					solid = 61,
					rendermode = 3,
					origin = Vector(0, 0, 0),
					angles = "0 0 0"
				}
				local sp = TankPowerSetting.Shield.Overlord_Shield_Point;
				if(sp < 10)
					sp = 10;
				OverlordLimit++;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 178 102", 0, null, entity);
				TankScope.ovlclass <- true;
				TankScope.shieldlord <- true;
				TankScope.ShieldOvl <- sp;
				local shield = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("prop_dynamic", SpawnTable);
				shield.SetOrigin(entity.GetOrigin() + Vector(0, 0, -120));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, shield);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, shield);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "150", 0, null, shield);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, shield);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255, 178 ,102));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, LetMeProtectYou, {tank = entity, prop = shield});
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "Aegisbreaker Tank " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Shield Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Shield_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Shield_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("black_hole") != null)
			{
				OverlordLimit++;
				TankScope.ovlclass <- true;
				TankScope.blacklord <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DeathBlackHole, entity);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, entity);
				entity.__KeyValueFromInt("rendermode", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "230", 0, null, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255,255,255));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Eventhorizon Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Black Hole Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Black_Hole_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Black_Hole_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("explosive") != null)
			{
				OverlordLimit++;
				TankScope.ovlclass <- true;
				TankScope.Exsive <- true;
				if(SelfBomb == null)
					SelfBomb <- /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_explosion", exploder);
				timerA = TankPowerSetting.Explosive.Overlord_Moving_Explosion_Interval;
				if(timerA < 5)
					timerA = 5;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, ExplosivePath, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, ExplosivePath, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255,255,51));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 51", 0, null, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Annihilator Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Explosive Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Explosive_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Explosive_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("necromancer") != null)
			{
				OverlordLimit++;
				TankScope.ovlclass <- true;
				TankScope.NecOvl <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, true, NecroOvlAura, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CallUndead, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(102,204,0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 204 0", 0, null, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Gravecaller Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Necromancer Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Necromancer_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Necromancer_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("meteor") != null)
			{
				timerA = TankPowerSetting.Meteor.Overlord_Meteor_Rain_Interval;
				if(timerA < 0.1)
					timerA = 0.1;
				OverlordLimit++;
				TankScope.ovlclass <- true;
				TankScope.MeteorLord <- true;
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255,0,127));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 0 127", 0, null, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, MeteorStormOverlord, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(20, true, StartMeteor, entity);
				TankScope.MeteorCount <- 0;
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Armageddon Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Meteor Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Meteor_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Meteor_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
				
			}
			if(TankID.find("immortal") != null)
			{
				OverlordLimit++;
				local BaseTime = TankPowerSetting.Immortal.Overlord_Base_Timer;
				local dmult = TankPowerSetting.Immortal.Immortal_Timer_Difficulty_Multiply;
				local diff = 0;
				local sDiff = GetDifficultyString().tolower();
				if(sDiff == "easy")
					diff = 0;
				else if(sDiff == "normal")
					diff += dmult * 1;
				else if(sDiff == "hard")
					diff += dmult * 2;
				else
					diff += dmult * 3;
				
				TankScope.ImmTimer <- BaseTime + (BaseTime * diff);
				TankScope.ovlclass <- true;
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, true, Immortality, entity);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 0 0", 0, null, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(182, 0,0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000)
				if(Notice > 0)
				{
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Eternaldread Tank] " + "\x04" + "has been spawned");
					ClientPrint(null, 5, "Timer: " + (BaseTime + (BaseTime * diff)));
				}
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Immortal Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");	
				return;
			}
			if(TankID.find("freezing") != null)
			{
				OverlordLimit++;
				TankScope.ovlclass <- true;
				TankScope.Freezelord <- true;
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(102, 255, 255));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 255 255", 0, null, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, FreezingAuraOvl, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_customAbility", 0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.25);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Frostreaper Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Freezing Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Freezing_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Freezing_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("spawner") != null)
			{
				timerA = TankPowerSetting.Spawner.Overlord_Spawn_Minions_Interval;
				if(timerA < 5)
					timerA = 5;
				OverlordLimit++;
				TankScope.ovlclass <- true;
				TankScope.SpawnOvl <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "96 96 96", 0, null, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(190, 190, 190));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_bFlashing", 3);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, true, SpawnOvlMinion, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.0, true, SpawnOvlDirector, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(11, true, CommandInfected, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Broodlord Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Spawner Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Spawner_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Spawner_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("mech") != null)
			{
				OverlordLimit++;
				LegionTankLimit++;
				TankScope.ovlclass <- true;
				TankScope.MechOvl <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "139 136 136", 0, null, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(180, 180, 180));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, CreateIonCannon, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, BeamIon, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, LaserDefense, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Aetherion Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Mech Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Mech_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Mech_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID.find("reflector") != null)
			{
				OverlordLimit++;
				TankScope.ovlclass <- true;
				TankScope.ReflectOvl <- true;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "190 190 190", 0, null, entity);
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, ReflecShieldOvl, entity);
				if(Notice > 0)
					ClientPrint(null, 5, "Caution: " + "\x03" + "[Mirrorbane Tank] " + "\x04" + "has been spawned");
				if(Notice > 1)
					ClientPrint(null, 5, "Class: " + "\x03" + "Reflector Overlord");
				if(Notice > 2)
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				ExtraHealth = TankSettingsTable.Reflector_Tank.Overlord_Base_Health;
				healthmult = TankSettingsTable.Reflector_Tank.Health_Multiply;
				if(ExtraHealth <= 4000 && healthmult <= 0)
					return;
				ExtraHealth += ExtraHealth * healthmult;
				entity.SetMaxHealth(ExtraHealth);
				entity.SetHealth(ExtraHealth);
				return;
			}
			if(TankID == "999")
			{
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, RandomTankSkill, entity);
				return;
			}
		}
		else if(OverlordLimit < ovllim)
			OverLordTank(entity, TankID);
	}
	else
	{
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, RandomTankSkill, entity);
		return;
	}
}
::SpecialTank <- function(ent, forcedType = 0)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;
	KirinSTToggle_TrackTank(ent);

	if(TankSettingOption.Disable_All_Powers > 0)
		return;
		
	if(Director.IsTankInPlay() || ("KirinManualSuperTankApply" in getroottable() && KirinManualSuperTankApply))
	{
		ent.ValidateScriptScope();
		local TankScope = ent.GetScriptScope();
		local Notice = TankSettingOption.Tank_Spawn_Notify;
		local health = TankSettingOption.Hidden_Tank_Health;
		local mult = TankSettingOption.Hidden_Tank_Health_Multiply;
		if(mult > 0)
			health += health * mult;
		if(health > 4000)
		{
			ent.SetHealth(health);
			ent.SetMaxHealth(health);
		}
		local TankID = 1;
		if(forcedType >= 1 && forcedType <= 3)
			TankID = forcedType;
		else
		{
			if(RandomInt(0, 99) < TankSettingOption.Hidden_Tank_Variant_Chance)
				TankID = 2;
			
			if(RandomInt(0, 99) == 50)
				TankID = 3;
		}
		
		if(TankID == 1)
		{
			AuthoTankLimit++;
			TankScope.dheadtank <- true;
			TankScope.autholive <- 1;
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, AbsoluteAuthority, ent);
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, AuthorityEffect, ent);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "ClientPrint(null, 5, \"\x03" + "Authority Tank" + "\x01" + ": I will hunt you all!!\")", 3.5, null, ent);
			if(Notice > 0)
				ClientPrint(null, 5, "Caution: " + "\x03" + "[Authority Tank] " + "\x04" + "has been spawned");
			if(Notice > 1)
				ClientPrint(null, 5, "Class: " + "\x03" + "Hidden");
			if(Notice > 2)
				ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
			return;	
		}
		if(TankID == 2)
		{
			OverlordLimit++;
			AuthoTankLimit++;
			if(ArcanaTable.len() <= 0)
				ArcanaTable = ["Priestress", "Magician", "Emperor", "Hermit", "Strength", "Tower", "Death"];
			TankScope.ovlclass <- true;
			TankScope.ArcanaTank <- "TheFool";
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.2, true, ArcanaSwitch, ent);
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, ArcanaPropSetUp, ent);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_customAbility", 0);
			if(Notice > 0)
				ClientPrint(null, 5, "Caution: " + "\x03" + "[Arcana Tank] " + "\x04" + "has been spawned");
			if(Notice > 1)
				ClientPrint(null, 5, "Class: " + "\x03" + "Hidden Variant");
			if(Notice > 2)
				ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "ClientPrint(null, 5, \"\x03" + "Arcana Tank" + "\x01" + ": Come to me, All of you\")", 3.5, null, ent);
			return;
		}
		if(TankID == 3)
		{
			OverlordLimit++;
			AuthoTankLimit++;
			TankScope.ovlclass <- true;
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(102, 178, 255));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 178 255", 0, null, ent);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 8000);
			TankScope.EvericeTank <- true;
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, EvericeSettings, ent);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "ClientPrint(null, 5, \"\x03" + "Everice Tank" + "\x01" + ": !RunScriptCode FreezingAuraOverlord(self)\")", 0.5, null, ent);
			if(Notice > 0)
				ClientPrint(null, 5, "Caution: " + "\x03" + "[Everice Tank] " + "\x04" + "has been spawned");
			if(Notice > 1)
				ClientPrint(null, 5, "Class: " + "\x03" + "Rare Hidden");
			if(Notice > 2)
				ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			return;
		}
	}
	else
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, SpecialTank, ent);
}
::RandomCustomTankSkill <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;
	KirinSTToggle_TrackTank(ent);

	if(ent == null || !ent.IsValid())
		return;
	if(CustomTankTable.len() <= 0)
	{
		ClientPrint(null, 5, "Super Tanks: There is no Tank data in Custom Tank table. Vanilla Tank will be spawned instead. Make sure there is data inside custom_tank.txt file");
		return;
	}
	local map_name = Director.GetMapName().tolower();
	if(map_name == "c1m1_hotel" && !("KirinManualSuperTankApply" in getroottable() && KirinManualSuperTankApply))
		return;
	if(TankSettingOption.Disable_All_Powers > 0)
		return;
	if(ent.GetZombieType() == 8 && (Director.IsTankInPlay() || ("KirinManualSuperTankApply" in getroottable() && KirinManualSuperTankApply)))
	{	
		local TankID = GetTankSpawnName("cust");
		local OVL_CHANCE = RandomInt(0, 99);
		local Notice = TankSettingOption.Tank_Spawn_Notify;
		local DScript = DirectorScript.GetDirectorOptions();
		local ovllim = TankSettingOption.Overlord_Tank_Limit;
		
		if(TankID == null)
		{
			for(local i = 0; i < 100; ++i)
			{
				if(TankID != null)
					break;
				TankID = GetTankSpawnName("cust");
			}
		}
		if(TankID == null)
			return;
		
		ent.ValidateScriptScope();
		local TankScope = ent.GetScriptScope();
		local name = null;
		local type = null;
		local health = null;
		local glow = null;
		local skinC = null;
		local Fire = false;
		local vFire = false;
		local alpha = 255;
		foreach(idx, val in CustomTankTable[TankID])
		{
			if(idx == "Tank_Name")
				name = Utils.StringReplace(CustomTankTable[TankID][idx], "_", " ");
			else if(idx == "Tank_Class")
			{
				val = val.tolower();
				if(val.find("common") != null)
					type = "common";
				if(val.find("variant") != null)
					type = "variant";
				if(val.find("overlord") != null)
					type = "overlord";
			}
			else if(idx == "Base_Health")
				health = CustomTankTable[TankID][idx];
			else if(idx == "Fire_Immune")
				Fire = CustomTankTable[TankID][idx];
			else if(idx == "Variant_Fire_Immune")
				vFire = CustomTankTable[TankID][idx];	
			else if(idx == "Glow_Color")
				glow = CustomTankTable[TankID][idx];
			else if(idx == "Skin_Color")
				skinC = SplitColor(CustomTankTable[TankID][idx]);
			else if(idx == "Skin_Alpha")
				alpha = CustomTankTable[TankID][idx];
		}
		if(type == null)
			type = "common";
		if(type == "overlord" && OverlordLimit >= TankSettingOption.Overlord_Tank_Limit)
		{
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, RandomCustomTankSkill, ent);
			return;
		}
		TankScope.TankClassString <- TankID;
		if(health != null && health > 4000)
		{
			ent.SetHealth(health);
			ent.SetMaxHealth(health);
		}
		if(skinC != null)
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", skinC, 0, null, ent);
		if(glow != null)
			g_ModeScript.SetGlowColorInterger(glow, ent);
		if(name == null)
			name = "Unknown Tank";
		if(alpha > 255)
			alpha = 255;
		else if(alpha < 0)
			alpha = 0;
		TankScope.IsFireImmune <- false;
		TankScope.CustomType <- type;
		if(alpha != null && alpha < 255)
		{
			ent.__KeyValueFromInt("rendermode", 3);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", alpha.tostring(), 0, null, ent);
		}
		GetCustomTankAbilities(TankID, ent, type);
		if(name.tolower().find("tank") == null)
			name += " Tank";
		TankScope.CustName <- name;
		if(Notice > 0)
			ClientPrint(null, 5, "Caution: " + "\x03" + "[" + TankScope.CustName + "] " + "\x04" + "has been spawned");
		if(Notice > 1)
		{
			if(!CustomTankTable[TankID]["Powers"])
			{
				ClientPrint(null, 5, "Ability: " + "\x03" + "-");
				return;
			}
			local ab_name = Utils.StringReplace(CustomTankTable[TankID]["Powers"], ",",", ");
			local StringIdx = ["Common", "common", "Variant", "variant", "Overlord", "overlord"];
			foreach(idx in StringIdx)
			{
				if(ab_name.find(idx) != null)
					ab_name = Utils.StringReplace(ab_name, idx, "[" + idx + "]");
			}
			ab_name = Utils.StringReplace(ab_name, "_", " ");
			ClientPrint(null, 5, "Ability: " + "\x03" + ab_name);
		}
		if(Notice > 2)
		{
			if(type == "common")
			{
				ClientPrint(null, 5, "Class: " + "\x03" + "Common");
				if(!Fire && !("Fire" in TankScope.HasAbilities))
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
				else
				{
					TankScope.IsFireImmune = true;
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else if(type == "variant")
			{
				ClientPrint(null, 5, "Class: " + "\x03" + "Variant");
				if(!vFire && !("Fire" in TankScope.HasAbilities) && !("freezing" in TankScope.HasAbilities))
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
				else
				{
					TankScope.IsFireImmune = true;
					ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
				}
			}
			else if(type == "overlord")
			{
				TankScope.IsFireImmune = true;
				ClientPrint(null, 5, "Class: " + "\x03" + "Overlord");
				ClientPrint(null, 5, "Fire Status: " + "\x03" + "Immune to Fire");
			}
			else
				ClientPrint(null, 5, "Fire Status: " + "\x03" + "Vulnerable to Fire");
		}
	}
	else if(!Director.IsTankInPlay() && ent.IsValid() && !IsTankDying(ent))
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, false, RandomCustomTankSkill, ent);
}
