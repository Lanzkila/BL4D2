/*
*									WARNING This script is CLASSIFIED
*		Only authorized personel with security clearance lv3 or above can access to this mod
*							Access by unauthorized personel is strictly PROHIBITED
*							  Perpetrator will be tracked, located and detained
*		- Approved by O5 Council
*		- Everice, Authorized personel
*/
Msg("CnC Superweapons v1.1 By Everice\n");
IncludeScript("CnCUltilities");
::Cooldown <- 0;
::ModSettingTable <-
{
	Weapon_Cooldown = 90
	Lightning_storm_damage = 70
	Lightning_storm_damage_radius = 140
	Lightning_storm_duration = 20
	Lightning_storm_interval = 0.1
	Lightning_storm_radius = 950
	Ion_cannon_damage = 400
	Ion_cannon_damage_radius = 700
	Vacuum_imploder_radius = 1000
	Vacuum_imploder_damage = 80
	Vacuum_imploder_interval = 0.5
	Vacuum_imploder_damage_tick = 10
	Scud_storm_radius = 800
	Scud_storm_damage = 50
	Scud_storm_missiles = 14
	Scud_storm_missile_radius = 300
	Scud_storm_toxin_radius = 180
	Scud_storm_toxin_damage = 3
	Scud_storm_toxin_damage_interval = 1
	Scud_storm_toxin_lifetime = 12
	Cryoshot_damage = 1
	Cryoshot_damage_interval = 1
	Cryoshot_radius = 400
	Cryoshot_lifetime = 15
	Cryoshot_enable = 1
	Lightning_storm_enable = 1
	Ion_cannon_enable = 1
	Vacuum_imploder_enable = 1
	Scud_storm_enable = 1
	HostOnly = 1
}

if (!("KirinCnCRuntimeStarted" in getroottable()))
	::KirinCnCRuntimeStarted <- false;

PrecacheEntityFromTable({ classname = "env_beam", texture = "sprites/laserbeam.spr" });
PrecacheEntityFromTable({ classname = "env_sprite", model = "sprites/light_glow03_nofog.vmt" });
CnCEventTable <- 
{
	OnGameEvent_round_start_post_nav = function(event)
	{
		g_ModeScript.KirinCnCStartRuntime();
	}
	OnGameEvent_player_death = function(event)
	{
		if("userid" in event)
		{
			local entity = GetPlayerFromUserID(event.userid);
			NetProps.SetPropInt(entity, "m_Glow.m_glowColorOverride", 0);
			NetProps.SetPropInt(entity, "m_Glow.m_nGlowRange", 0);
			NetProps.SetPropInt(entity, "m_Glow.m_iGlowType", 0);
		}
	}
}
function Cryogeddon(loc)
{
	local Radius = ModSettingTable.Cryoshot_radius;
	local Damage = ModSettingTable.Cryoshot_damage;
	local Dmg_inte = ModSettingTable.Cryoshot_damage_interval;
	local Duration = ModSettingTable.Cryoshot_lifetime;
	if(Radius > 600)
		Radius = 600;
	if(Radius < 200)
		Radius = 200;
	if(Damage < 1)
		Damage = 1;
	if(Duration < 0)
		Duration = 5;
	if(Duration > 20)
		Duration = 20;
	if(Dmg_inte < 0)
		Dmg_inte = 0.1;
	if(Dmg_inte > Duration)
		Dmg_inte = Duration;
	
	local GroundSteam = ceil(Radius / 20);
	local beamlight = 
	{
		targetname = "CryoBeam" + UniqueString(),
		NoiseAmplitude = 0,
		origin = "9999 9999 9999",
		rendercolor = "0 204 204",
	}
	local vecSteam = 325;
	local spin = clone CnCFuncRot;
	spin.fanfriction = 40;
	local spinner = SpawnEntityFromTable("func_rotating", spin);
	local hurt = clone CnCHurtTemp;
	hurt.damage = Damage;
	hurt.DamageType = 4;
	hurt.DamageRadius = Radius;
	hurt.DamageDelay <- Dmg_inte;
	local CryoHurt = SpawnEntityFromTable("point_hurt", hurt);
	
	local beamtarget = "BeamTarget" + UniqueString();
	local beamstart = "BeamStartPoint" + UniqueString();
	local starter = SpawnEntityFromTable("logic_script", {targetname = beamstart});
	local launcher = SpawnEntityFromTable("logic_script", {targetname = beamtarget});
	launcher.SetOrigin(g_ModeScript.GetGroundPosition(loc, launcher));
	starter.SetOrigin(launcher.GetOrigin() + Vector(0,0,1300));
	spinner.SetOrigin(starter.GetOrigin());
	DoEntFire("!self", "DisableCollision", "", 0, null, spinner);
	DoEntFire("!self", "SetParent", "!activator", 0.1, launcher, spinner);
	CryoHurt.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
	DoEntFire("!self", "SetParent", "!activator", 0.1, launcher, CryoHurt); 
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	LScope.PhaseA <- 5;
	LScope.PhaseB <- 0;
	LScope.PhaseC <- false;
	LScope.PhaseD <- 0;
	LScope.CryoShotThink <- function()
	{
		if(LScope.PhaseA > 0)
		{
			if(LScope.PhaseA == 5)
			{
				for(local i = 0; i < 2; ++i)
				{
					local GhostBeam = SpawnEntityFromTable("beam", beamlight);
					GhostBeam.SetOrigin(starter.GetOrigin());
					NetProps.SetPropEntity(GhostBeam, "m_hEndEntity", launcher);
					NetProps.SetPropVector(GhostBeam, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
					NetProps.SetPropFloat(GhostBeam, "m_fWidth", 255.5);
					NetProps.SetPropFloat(GhostBeam, "m_fEndWidth", 255.5);
					NetProps.SetPropFloat(GhostBeam, "m_fAmplitude", 0);
					NetProps.SetPropFloat(GhostBeam, "m_fHaloScale", 255.5);
					NetProps.SetPropInt(GhostBeam, "m_nBeamFlags", 640);
					NetProps.SetPropInt(GhostBeam, "m_fEffects", 10);
					GhostBeam.SetModel("sprites/glow09.vmt");
					DoEntFire("!self", "width", "255.5", 0.1, null, GhostBeam);
					DoEntFire("!self", "Kill", "", Duration + 5.8, null, GhostBeam);
				}
				local hspr = clone CnCGlowSprite;
				hspr.targetname = "CryoBeamHeader" + UniqueString();
				hspr.scale = 1.5;
				hspr.GlowProxySize = 1.5;
				hspr.rendercolor = "0 224 224",
				hspr.renderamt = 200;
				local HeadSprite = SpawnEntityFromTable("env_sprite", hspr);
				DoEntFire("!self", "HideSprite", "", 0, null, HeadSprite);
				HeadSprite.SetOrigin(starter.GetOrigin());
				DoEntFire("!self", "ShowSprite", "", 5, null, HeadSprite);
				DoEntFire("!self", "SetParent", "!activator", 0.1, launcher, HeadSprite);
				
				local lspr = clone CnCGlowSprite;
				lspr.targetname = "CryoBeamEnd" + UniqueString();
				lspr.scale = 1.9;
				lspr.GlowProxySize = 1.8;
				lspr.rendercolor = "0 250 250",
				lspr.renderamt = 230;
				lspr.rendermode = 9;
				local EndSprite = SpawnEntityFromTable("env_sprite", lspr);
				DoEntFire("!self", "HideSprite", "", 0, null, EndSprite);
				EndSprite.SetOrigin(launcher.GetOrigin() + Vector(0,0,10));
				DoEntFire("!self", "ShowSprite", "", 5, null, EndSprite);
				DoEntFire("!self", "SetParent", "!activator", 0.1, launcher, EndSprite);
			}
			LScope.PhaseA--;
			if(LScope.PhaseA - 1 == 0)
			{
				LScope.PhaseB = 3;
				return 0.1;
			}
			return 1;
		}
		if(LScope.PhaseB > 0)
		{
			local table = ["steam_manhole", "steam_manhole_b"];
			local steam = clone CnCEffectTemp;
			delete steam.cpoint1;
			for(local i = 0; i < 10; ++i)
			{
				steam.effect_name = table[RandomInt(0, 1)];
				local CryoSteam = SpawnEntityFromTable("info_particle_system", steam);
				CryoSteam.SetOrigin(starter.GetOrigin() - Vector(RandomInt(-170,170), RandomInt(-170, 170),vecSteam));	
				DoEntFire("!self", "SetParent", "!activator", 0.1, spinner, CryoSteam);
				
			}
			vecSteam += 325;
			LScope.PhaseB--;
			if(LScope.PhaseB - 1 == 0 && !LScope.PhaseC)
			{
				for(local i = 0; i < GroundSteam; ++i)
				{
					steam.effect_name = table[RandomInt(0, 1)];
					local CryoSteam = SpawnEntityFromTable("info_particle_system", steam);
					CryoSteam.SetOrigin(launcher.GetOrigin() + Vector(RandomInt(-Radius,Radius), RandomInt(-Radius, Radius),4));	
					DoEntFire("!self", "SetParent", "!activator", 0.1, spinner, CryoSteam); 
					DoEntFire("!self", "TurnOn", "", 0, null, CryoHurt); 
				}
				LScope.PhaseC = true;
				return 0.1;
			}
			return 0.7;
		}
		if(LScope.PhaseC && LScope.PhaseD < Duration)
		{
			local ent = null;
			LScope.PhaseD += 0.1;
			while(ent = Entities.FindByClassname(ent, "player"))
			{
				if(!ent.IsValid())
					continue;
				
				if(ent.IsValid())
				{
					local speed = NetProps.GetPropFloat(ent, "m_flLaggedMovementValue");
					local GlowColor = g_ModeScript.GetEntGlowColor(ent);
					local EntColor = g_ModeScript.GetEntityColor(ent);
					local range = (ent.GetOrigin() - self.GetOrigin()).LengthSqr();
					if(range > Radius * Radius)
					{
						if(GlowColor != 1 && GlowColor == 16776960 )
						{
							NetProps.SetPropInt(ent, "m_Glow.m_glowColorOverride", 0);
							NetProps.SetPropInt(ent, "m_Glow.m_nGlowRange", 0);
							NetProps.SetPropInt(ent, "m_Glow.m_iGlowType", 0);
						}
						if(EntColor != 1 && EntColor == 2302976)
							DoEntFire("!self", "Color", "255 255 255", 0, null, ent);
						if(speed < 1)
							NetProps.SetPropFloat(ent, "m_flLaggedMovementValue", 1.0);
						continue;
					}
					if(range < Radius * Radius)
					{
						if(ent.GetZombieType() == 8)
						{
							if(g_ModeScript.TankDyingState(ent))
							{
								NetProps.SetPropInt(ent, "m_Glow.m_glowColorOverride", 0);
								NetProps.SetPropInt(ent, "m_Glow.m_nGlowRange", 0);
								NetProps.SetPropInt(ent, "m_Glow.m_iGlowType", 0);
								continue;
							}
							else
							{
								if(GlowColor <= 1 && GlowColor != 16776960 )
								{
									NetProps.SetPropInt(ent, "m_Glow.m_glowColorOverride", g_ModeScript.ColorRGB(0,255,255));
									NetProps.SetPropInt(ent, "m_Glow.m_nGlowRange", 9999);
									NetProps.SetPropInt(ent, "m_Glow.m_iGlowType", 2);
								}
								if(EntColor <= 1 && EntColor != 2302976)
									DoEntFire("!self", "Color", "0 220 220", 0, null, ent);
								if(speed >= 1)
									NetProps.SetPropFloat(ent, "m_flLaggedMovementValue", 0.4);;
								continue;
							}
						}
						else
						{
							if(ent.GetHealth() >= 1)
							{
								if(GlowColor <= 1 && GlowColor != 16776960 )
								{
									NetProps.SetPropInt(ent, "m_Glow.m_glowColorOverride", g_ModeScript.ColorRGB(0,255,255));
									NetProps.SetPropInt(ent, "m_Glow.m_nGlowRange", 9999);
									NetProps.SetPropInt(ent, "m_Glow.m_iGlowType", 2);
								}
								if(EntColor <= 1 && EntColor != 2302976)
									DoEntFire("!self", "Color", "0 220 220", 0, null, ent);
								if(speed >= 1)
									NetProps.SetPropFloat(ent, "m_flLaggedMovementValue", 0.4);
							}
						}
					}
				}
			}
			return 0.1;
		}
		if(LScope.PhaseD >= Duration)
		{
			local ent = null;
			while(ent = Entities.FindByClassname(ent, "player"))
			{
				if(!ent.IsValid())
					continue;
				
				if(ent.IsValid())
				{
					local speed = NetProps.GetPropInt(ent, "m_flLaggedMovementValue");
					local GlowColor = g_ModeScript.GetEntGlowColor(ent);
					local EntColor = g_ModeScript.GetEntityColor(ent);
					if(GlowColor != 1 && GlowColor == 16776960 )
					{
						NetProps.SetPropInt(ent, "m_Glow.m_glowColorOverride", 0);
						NetProps.SetPropInt(ent, "m_Glow.m_nGlowRange", 0);
						NetProps.SetPropInt(ent, "m_Glow.m_iGlowType", 0);
					}
					if(EntColor != 1 && EntColor == 2302976)
						DoEntFire("!self", "Color", "255 255 255", 0, null, ent);
					if(speed < 1)
						NetProps.SetPropFloat(ent, "m_flLaggedMovementValue", 1.0);
				}
			}
			if(self.IsValid())
				self.Kill();
			return 1;
		}
	}
	AddThinkToEnt(launcher, "CryoShotThink");
}
function ScudStormStrike(loc)
{
	local scd_radius = ModSettingTable.Scud_storm_radius;
	local scd_mis_num = ModSettingTable.Scud_storm_missiles;
	
	if(scd_radius < 300)
		scd_radius = 300;
	if(scd_radius > 1600)
		scd_radius = 1600;
	if(scd_mis_num < 1)
		scd_mis_num = 1;
	if(scd_mis_num > 18)
		scd_mis_num = 18;
	
	local _spr =
	{
		targetname = "vac_sprite" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1,
		scale = 1.5,
		framerate = 10,
		rendermode = 3,
		GlowProxySize = 3.5,
		HDRColorScale = 0.9,
		rendercolor = "255 128 0",
		renderamt = 190,
		model = "sprites/light_glow03_nofog.vmt"
	}
	local launcher = SpawnEntityFromTable("logic_relay", {});
	launcher.SetOrigin(g_ModeScript.GetGroundPosition(loc, launcher));
	local smoke = clone CnCEffectTemp;
	smoke.targetname = "scud_smoke" + UniqueString();
	smoke.effect_name = "aircraft_destroy_fb_smoke1";
	local smtail = SpawnEntityFromTable("info_particle_system", smoke);
	smtail.SetOrigin(launcher.GetOrigin());
	DoEntFire("!self", "Kill", "", 5, null, smoke);
	EmitSoundOn("Flaregun.Fire", launcher);
	
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	LScope.InitialPhase <- 7;
	LScope.PhaseA <- scd_mis_num;
	LScope.ScudLauncherThink <- function()
	{
		if(!self.IsValid())
			return 1;
		if(LScope.InitialPhase > 0)
		{
			LScope.InitialPhase--;
			return 1;
		}
		if(LScope.InitialPhase <= 0 && LScope.PhaseA > 0)
		{
			local pos = self.GetOrigin() + Vector(RandomInt(-scd_radius, scd_radius),RandomInt(-scd_radius, scd_radius),1300);
			local mprop = clone CnCDynamicProp;
			mprop.targetname = "scd_missile"+ UniqueString();
			mprop.model = "models/missiles/f18_agm65maverick.mdl";
			mprop.angles = "90 0 0";
			mprop.renderamt = 255;
			local missile = SpawnEntityFromTable("prop_dynamic", mprop);
			missile.SetOrigin(pos);
			NetProps.SetPropFloat(missile, "m_flModelScale", 1.4);
			local tail = clone CnCEffectTemp;
			tail.effect_name = "fire_large_01";
			delete tail.cpoint1;
			local mtail = SpawnEntityFromTable("info_particle_system", tail);
			mtail.SetOrigin(missile.GetOrigin() + Vector(0,-3,2));
			local mlight = SpawnEntityFromTable("env_sprite", _spr)
			mlight.SetOrigin(mtail.GetOrigin());
			DoEntFire("!self", "SetParent", "!activator", 0.03, missile, mtail);
			DoEntFire("!self", "SetParent", "!activator", 0.03, missile, mlight);
			g_ModeScript.MoveEntityByStep(missile, g_ModeScript.GetGroundPosition(pos, missile), 0.3);
			LScope.PhaseA--;
			return 0.5;
		}
		if(LScope.PhaseA <= 0)
		{
			if(self.IsValid())
				self.Kill();
			return 1;
		}
	}
	AddThinkToEnt(launcher, "ScudLauncherThink");
}
function VacuumImploderStrike(loc)
{
	local Radius = ModSettingTable.Vacuum_imploder_radius;
	local dmg_inte = ModSettingTable.Vacuum_imploder_damage_tick;
	local vac_inte = ModSettingTable.Vacuum_imploder_interval;
	
	if(Radius < 600)
		Radius = 600;
	if(Radius > 1500)
		Radius = 1500;
	if(dmg_inte < 2)
		dmg_inte = 2;
	if(vac_inte <= 0)
		vac_inte = 0.1;
	if(vac_inte > 2)
		vec_inte = 2;
	local vac_timer = ceil(Radius / 80);
	local MoveSpeed = Radius / 1000;
	local _spr =
	{
		targetname = "vac_sprite" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1,
		scale = 1.5,
		framerate = 10,
		rendermode = 3,
		GlowProxySize = 3.5,
		HDRColorScale = 0.9,
		rendercolor = "255 128 0",
		renderamt = 190,
		model = "sprites/light_glow03_nofog.vmt"
	}
	local launcher = SpawnEntityFromTable("logic_relay", {});
	launcher.SetOrigin(g_ModeScript.GetGroundPosition(loc, launcher));
	local smoke = clone CnCEffectTemp;
	smoke.targetname = "vac_smoke" + UniqueString();
	smoke.effect_name = "aircraft_destroy_fb_smoke1";
	local smtail = SpawnEntityFromTable("info_particle_system", smoke);
	smtail.SetOrigin(launcher.GetOrigin());
	DoEntFire("!self", "Kill", "", 5, null, smoke);
	EmitSoundOn("Flaregun.Fire", launcher);
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	LScope.NukeTime <- 8;
	LScope.PhaseA <- false;
	LScope.PhaseB <- false;
	LScope.NukeThink <- function()
	{
		if(!self.IsValid())
			return 1;
		
		if(LScope.NukeTime > 0)
		{
			LScope.NukeTime--;
			return 1;
		}
		if(LScope.NukeTime == 0)
		{
			if(LScope.NukeTime == 0)
			{
				LScope.NukeTime--;
				local pos = self.GetOrigin() + Vector(0,0,1300);
				local mprop = clone CnCDynamicProp;
				mprop.targetname = "vac_missile"+ UniqueString();
				mprop.model = "models/missiles/f18_agm65maverick.mdl";
				mprop.angles = "90 0 0";
				mprop.renderamt = 255;
				local missile = SpawnEntityFromTable("prop_dynamic", mprop);
				missile.SetOrigin(pos + Vector(0,0,70));
				NetProps.SetPropFloat(missile, "m_flModelScale", 1.85);
				local tail = clone CnCEffectTemp;
				tail.effect_name = "fire_large_01";
				delete tail.cpoint1;
				local mtail = SpawnEntityFromTable("info_particle_system", tail);
				mtail.SetOrigin(missile.GetOrigin() + Vector(0,-3,2));
				local mlight = SpawnEntityFromTable("env_sprite", _spr)
				mlight.SetOrigin(mtail.GetOrigin());
				DoEntFire("!self", "SetParent", "!activator", 0.03, missile, mtail);
				DoEntFire("!self", "SetParent", "!activator", 0.03, missile, mlight);
				g_ModeScript.MoveEntityByStep(missile, g_ModeScript.GetGroundPosition(pos, missile), 0.3);
				missile.ValidateScriptScope();
				missile.GetScriptScope().VACSwitch <- false;
				missile.GetScriptScope().VacuumThink <- function()
				{
					if(missile.GetScriptScope().VACSwitch)
						LScope.PhaseA = true;
					return 0.03
				}
				
				AddThinkToEnt(missile, "VacuumThink");
			}
			return 1;
		}
		if(LScope.PhaseA && !LScope.PhaseB)
		{
			local bprop = 
			{
				targetname = "vac_black_hole" + UniqueString()
				model = "models/props_unique/airport/atlas_break_ball.mdl"
				rendercolor = "255 255 255"
				renderamt = 255
				glowcolor = "255 153 51"
				glowrange = 4000
				glowstate = 2
			}
			local bhlight = clone _spr;
			bhlight.scale = 15.5;
			bhlight.rendermode = 9
			bhlight.GlowProxySize = 22.5;
			bhlight.HDRColorScale = 0.9;
			bhlight.renderamt = 240;
			local blight = SpawnEntityFromTable("env_sprite", bhlight)
			blight.SetOrigin(self.GetOrigin() + Vector(0,0,130));
			blight.ValidateScriptScope();
			blight.GetScriptScope().BlackHoleThink <- function()
			{
				if(!blight.IsValid())
					return 1;
				local victim = null;
				while(victim = Entities.FindByClassname(victim, "player"))
				{
					if(!victim.IsValid())
						continue;
					
					if((victim.GetOrigin() - launcher.GetOrigin()).LengthSqr() < Radius * Radius)
					{
						if(g_ModeScript.GetDistToGround(victim.GetOrigin(), victim) <= 15.0)
							victim.SetVelocity(victim.GetVelocity() + (victim.GetOrigin() - launcher.GetOrigin()) * -0.2);
					}
				}
				return 0.03;
			}
			AddThinkToEnt(blight, "BlackHoleThink");
			DoEntFire("!self", "Kill", "", vac_timer, null, blight);
			local hurt = clone CnCHurtTemp;
			hurt.damage = dmg_inte;
			hurt.DamageType = 72;
			hurt.DamageDelay <- vac_inte;
			hurt.DamageRadius = Radius;
			local bhurt = SpawnEntityFromTable("point_hurt", hurt)
			bhurt.SetOrigin(blight.GetOrigin());
			DoEntFire("!self", "SetParent", "!activator", 0.03, blight, bhurt);
			DoEntFire("!self", "TurnOn", "", vac_inte, null, bhurt);
			local ang = 0;
			local rot = clone CnCFuncRot;
			rot.fanfriction = Radius / 20;
			rot.targetname = "vac_ring_spinner" + UniqueString();
			local spinner = SpawnEntityFromTable("func_rotating", rot);
			spinner.SetOrigin(self.GetOrigin() + Vector(0,0,1000));
			DoEntFire("!self", "SetParent", "!activator", 0.03, blight, spinner);
			DoEntFire("!self", "DisableCollision", "", 0, null, spinner);
			local ro_prop = SpawnEntityFromTable("prop_dynamic", CnCDynamicProp)
			ro_prop.SetOrigin(self.GetOrigin() + Vector(0,0,55));
			DoEntFire("!self", "SetParent", "!activator", 0.1, spinner, ro_prop);
			DoEntFire("!self", "DisableCollision", "", 0, null, ro_prop);
			NetProps.SetPropInt(ro_prop, "m_takedamage", 0);
			ro_prop.ValidateScriptScope();
			ro_prop.GetScriptScope().GroundEffect <- function()
			{
				if(!ro_prop.IsValid())
					return 1;
				local ground = clone CnCEffectTemp;
				ground.targetname = "vac_ground" + UniqueString();
				ground.effect_name = "gas_explosion_ground_wave";
				delete ground.cpoint1;
				local wave = SpawnEntityFromTable("info_particle_system", ground);
				wave.SetOrigin(launcher.GetOrigin());
				DoEntFire("!self", "Kill", "", 0.2, null, wave);
				return 0.3;
			}
			AddThinkToEnt(ro_prop, "GroundEffect");
			local fhurt = clone CnCHurtTemp;
			fhurt.damage = dmg_inte / 2;
			fhurt.DamageType = 8;
			fhurt.DamageDelay <- 0.2;
			fhurt.DamageRadius = 110.0;
			for(local i = 0; i < 12; ++i)
			{
				local fire = clone CnCEffectTemp;
				fire.targetname = "vac_fire_ring" + UniqueString();
				fire.effect_name = "fire_large_01";
				delete fire.cpoint1;
				local fball = SpawnEntityFromTable("info_particle_system", fire)
				fball.SetOrigin((self.GetOrigin() + Vector(0,0,55)) + g_ModeScript.GetLocFromQAng(self.GetAngles() + QAngle(0,ang,0), 64.0));
				local pos = ((self.GetOrigin() + Vector(0,0,55)) + g_ModeScript.GetLocFromQAng(self.GetAngles() + QAngle(0,ang,0), Radius));
				g_ModeScript.MoveEntityByStep(fball, pos, MoveSpeed);
				ang += 30;
				fball.ValidateScriptScope();
				fball.GetScriptScope().ReachOuter <- false;
				fball.GetScriptScope().RingThink <- function()
				{
					if(!fball.IsValid())
						return 1;
					
					if(fball.GetScriptScope().ReachOuter)
					{
						DoEntFire("!self", "SetParent", "!activator", 0.1, ro_prop, fball);
						delete fball.GetScriptScope().RingThink;
						return 1;
					}
					return 0.1;
				}
				AddThinkToEnt(fball, "RingThink");
				local fbhurt = SpawnEntityFromTable("point_hurt", fhurt)
				fbhurt.SetOrigin(fball.GetOrigin());
				DoEntFire("!self", "SetParent", "!activator", 0.03, fball, fbhurt);
				DoEntFire("!self", "TurnOn", "", 0, null, fbhurt);
			}
			LScope.PhaseB = true;
			return vac_timer;
		}
		if(LScope.PhaseB)
		{
			DoEntFire("!self", "Kill", "", vac_timer, null, self);
			return 1;
		}
		return 1;
	}
	AddThinkToEnt(launcher, "NukeThink");
}
function CreateIonCannon(loc)
{
	::BeamPos <- [0, 30, 60, 90, 120, 150, 180, 210, 240, 270, 300, 330];
	local dmg_radius = ModSettingTable.Ion_cannon_damage_radius
	local ion_damage = ModSettingTable.Ion_cannon_damage
	
	if(dmg_radius < 200)
		dmg_radius = 200
	if(dmg_radius > 1500)
		dmg_radius = 1500
	if(ion_damage < 1)
		ion_damage = 1;

	local _spr =
	{
		targetname = "Ion_sprite" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1,
		scale = 1.55,
		framerate = 10,
		rendermode = 9,
		GlowProxySize = 3.55,
		HDRColorScale = 0.5,
		rendercolor = "0 100 255",
		renderamt = 200,
		model = "sprites/light_glow03_nofog.vmt"
	}
	local bm = 
	{
		targetname = "Ion_Child_beam" + UniqueString(),
		NoiseAmplitude = 0,
		origin = "9999 9999 9999",
		rendercolor = "0 100 255",
	}
	local pos = loc;
	local lncprop = clone CnCDynamicProp;
	local launcher = SpawnEntityFromTable("prop_dynamic", lncprop);
	DoEntFire("!self", "DisableCollision", "", 0, null, launcher);
	launcher.SetHealth(99999);
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	launcher.SetOrigin(g_ModeScript.GetGroundPosition(loc, launcher));
	LScope.PhaseA <- 10.0;
	LScope.PhaseB <- 0;
	local ionground = clone CnCEffectTemp;
	ionground.targetname = "ion_ground_rumble" + UniqueString();
	ionground.effect_name = "tank_ground_pound";
	delete ionground.cpoint1;
	launcher.GetScriptScope().IonCannonLauncher <- function()
	{
		if(LScope.PhaseA > 0)
		{
			local sprite = SpawnEntityFromTable("env_sprite",_spr)
			sprite.SetOrigin(pos + Vector(RandomInt(-400, 400),RandomInt(-400, 400), RandomInt(0, 250)));
			g_ModeScript.MoveEntityByStep(sprite, sprite.GetOrigin() + Vector(0,0,RandomInt(300, 600)), 1.8);
			PhaseA -= 0.5
			return 0.5;
		}
		if(LScope.PhaseA <= 0 && LScope.PhaseB < BeamPos.len())
		{
			local sprite = SpawnEntityFromTable("env_sprite",_spr)
			sprite.SetOrigin(pos + Vector(RandomInt(-400, 400),RandomInt(-400, 400), RandomInt(0, 250)));
			g_ModeScript.MoveEntityByStep(sprite, sprite.GetOrigin() + Vector(0,0,RandomInt(300, 600)), 1.8);
			local Index = BeamPos[LScope.PhaseB];
			local CenterPos = self.GetOrigin() + g_ModeScript.GetLocFromQAng(self.GetAngles() + QAngle(0, Index, 0), RandomFloat(250.0, 350.0));
			local b_dummy = SpawnEntityFromTable("info_target", {targetname = "Ion_Child_Target" + UniqueString()});
			b_dummy.SetOrigin(CenterPos + Vector(0,0,1300));
			
			local IonParticle = SpawnEntityFromTable("beam", bm);
			IonParticle.SetOrigin(CenterPos + Vector(0,0,-20));
			NetProps.SetPropEntity(IonParticle, "m_hEndEntity", b_dummy)
			NetProps.SetPropVector(IonParticle, "m_vecEndPos", b_dummy.GetOrigin());
			NetProps.SetPropFloat(IonParticle, "m_fWidth", 2.0)
			NetProps.SetPropFloat(IonParticle, "m_fEndWidth", 2.0)
			NetProps.SetPropFloat(IonParticle, "m_fAmplitude", 0.0)
			NetProps.SetPropFloat(IonParticle, "m_fHaloScale", 2.0)
			NetProps.SetPropInt(IonParticle, "m_nBeamFlags", 640)
			NetProps.SetPropInt(IonParticle, "m_fEffects", 9)
			IonParticle.SetModel("sprites/glow_test02.vmt");
			DoEntFire("!self", "width", "2", 0.1, null, IonParticle);
			DoEntFire("!self", "SetParent", "!activator", 0.05, IonParticle, b_dummy);
			g_ModeScript.MoveEntityByStep(IonParticle, self.GetOrigin() + Vector(0,0,-20), 1.3);
			local ionspr = clone _spr;
			ionspr.scale = 1.25;
			ionspr.GlowProxySize = 2.5;
			ionspr.renderamt = 240;
			ionspr.HDRColorScale = 1.0;
			local IonChildSpr = SpawnEntityFromTable("env_sprite", ionspr);
			IonChildSpr.SetOrigin(IonParticle.GetOrigin() + Vector(0,0,23));
			DoEntFire("!self", "SetParent", "!activator", 0.05, IonParticle, IonChildSpr);
			if(!("IonGroundThink" in IonChildSpr.GetScriptScope()))
			{
				IonChildSpr.ValidateScriptScope();
				IonChildSpr.GetScriptScope().IonGroundThink <- function()
				{
					local iground = SpawnEntityFromTable("info_particle_system", ionground);
					iground.SetOrigin(IonChildSpr.GetOrigin());
					DoEntFire("!self", "Kill", "", 0.35, null, iground);
					return 0.35
				}
				AddThinkToEnt(IonChildSpr, "IonGroundThink");
			}
			IonParticle.ValidateScriptScope();
			if(!("MoveThink" in IonParticle.GetScriptScope()))
			{
				IonParticle.GetScriptScope().MoveThink <- function()
				{
					if(!IonParticle.IsValid())
						return 1;
					NetProps.SetPropVector(IonParticle, "m_vecEndPos", b_dummy.GetOrigin());
					return  0.03;
				}
				AddThinkToEnt(IonParticle, "MoveThink");
			}
			LScope.PhaseB++;
			if(LScope.PhaseB == 6 && !("PhaseC" in LScope))
				LScope.PhaseC <- true;
			return 0.3;
		}
		if(("PhaseC" in LScope) && LScope.PhaseC)
		{
			delete LScope.PhaseC;
			local IonMark = SpawnEntityFromTable("light_dynamic",
			{	
				_light = "0 100 255",
				spotlight_radius = dmg_radius,
				distance = dmg_radius,
				brightness = 1, 
				style = 6
			});
			local m_dummy = SpawnEntityFromTable("info_target", {targetname = "Ion_Child_Target"});
			m_dummy.SetOrigin(launcher.GetOrigin() + Vector(0,0,1300));
			bm.targetname = "Ion_Main_beam";
			
			local MainIon = SpawnEntityFromTable("beam", bm);
			MainIon.SetOrigin(m_dummy.GetOrigin());
			IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
			NetProps.SetPropEntity(MainIon, "m_hEndEntity", launcher);
			NetProps.SetPropVector(MainIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
			NetProps.SetPropFloat(MainIon, "m_fWidth", 255.0);
			NetProps.SetPropFloat(MainIon, "m_fAmplitude", 0.1);
			NetProps.SetPropFloat(MainIon, "m_fEndWidth", 255.0);
			NetProps.SetPropFloat(MainIon, "m_fHaloScale", 2.0);
			NetProps.SetPropInt(MainIon, "m_nBeamFlags", 640);
			NetProps.SetPropInt(MainIon, "m_fEffects", 9);
			MainIon.SetModel("sprites/glow09.vmt");
			DoEntFire("!self", "width", "255", 0.1, null, MainIon);
			MainIon.ValidateScriptScope();
			for(local i = 0; i < 2; ++i)
			{
				local SubIon = SpawnEntityFromTable("beam", bm);
				SubIon.SetOrigin(m_dummy.GetOrigin());
				IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
				NetProps.SetPropEntity(SubIon, "m_hEndEntity", launcher);
				NetProps.SetPropVector(SubIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
				NetProps.SetPropFloat(SubIon, "m_fWidth", 255.0);
				NetProps.SetPropFloat(SubIon, "m_fAmplitude", 0.1);
				NetProps.SetPropFloat(SubIon, "m_fEndWidth", 255.0);
				NetProps.SetPropFloat(SubIon, "m_fHaloScale", 2.0);
				NetProps.SetPropInt(SubIon, "m_nBeamFlags", 640);
				NetProps.SetPropInt(SubIon, "m_fEffects", 9);
				SubIon.SetModel("sprites/glow09.vmt");
				DoEntFire("!self", "width", "255", 0.1, null, SubIon);
				DoEntFire("!self", "Kill", "", 4.1, null, SubIon);
			}
			local milight = clone _spr
			milight.targetname = "main_ion_spr" + UniqueString();
			milight.scale = 0.9;
			milight.GlowProxySize = 2.25;
			milight.HDRColorScale = 0.95;
			milight.renderamt = 240;
			milight.rendermode = 3;
			local misprite = clone _spr;
			misprite.targetname = "main_ion_spr_btm" + UniqueString();
			misprite.scale = 2.15;
			misprite.GlowProxySize = 2.3;
			misprite.HDRColorScale = 0.9;
			misprite.renderamt = 255;
			if(!("ExplodeThink" in MainIon.GetScriptScope()))
			{
				local main_light = SpawnEntityFromTable("env_sprite", milight);
				main_light.SetOrigin(m_dummy.GetOrigin());
				local bot_light = SpawnEntityFromTable("env_sprite", misprite);
				bot_light.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
				DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, main_light);
				DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, bot_light);
				MainIon.GetScriptScope().Explosion <- 6;
				MainIon.GetScriptScope().Launched <- false;
				MainIon.GetScriptScope().ExplodeThink <- function()
				{
					local ion_ground = SpawnEntityFromTable("info_particle_system", ionground);
					ion_ground.SetOrigin(launcher.GetOrigin() + Vector(0,0,3));
					if(MainIon.GetScriptScope().Explosion >= 14 && !MainIon.GetScriptScope().Launched)
					{
						local shake =
						{
							targetname = "Ion_shake" + UniqueString()
							Amplitude = 12,
							duration = 4.5,
							frequency = 30
							spawnflags = 1|4|8,
							origin = "0 0 0"
						}
						local IonShake = SpawnEntityFromTable("env_shake", shake);
						MainIon.GetScriptScope().Launched = true;
						local hurt = clone CnCHurtTemp;
						hurt.DamageRadius = dmg_radius;
						hurt.DamageType = 64;
						hurt.damage = ion_damage;
						local Explosion = clone CnCEffectTemp;
						Explosion.effect_name = "explosion_huge_d";
						local explode = clone CnCEffectTemp;
						explode.effect_name = "explosion_huge";
						local phurt = SpawnEntityFromTable("point_hurt", hurt);
						for(local i = 0; i < 2; ++i)
						{
							local exp1 = SpawnEntityFromTable("info_particle_system", Explosion);
							local exp2 = SpawnEntityFromTable("info_particle_system", explode);
							exp1.SetOrigin(launcher.GetOrigin() + Vector(0,0,3));
							exp2.SetOrigin(launcher.GetOrigin() + Vector(0,0,3));
							DoEntFire("!self", "Kill", "", 5.5, null, exp1);
							DoEntFire("!self", "Kill", "", 5.5, null, exp2);
						}
						phurt.SetOrigin(launcher.GetOrigin());
						EmitSoundOn("explode_1", launcher);
						DoEntFire("!self", "StartShake", "", 0, null, IonShake);
						DoEntFire("!self", "Kill", "", 3, null, IonShake);
						DoEntFire("!self", "Hurt", "", 0, null, phurt);
						DoEntFire("!self", "Kill", "", 0.2, null, phurt);
						DoEntFire("!self", "Kill", "", 0.1, null, MainIon);
						DoEntFire("!self", "Kill", "", 0.1, null, IonMark);
						DoEntFire("!self", "Kill", "", 0.1, null, m_dummy);
						return 1;
					}
					MainIon.GetScriptScope().Explosion++;
					DoEntFire("!self", "Kill", "", 0.35, null, ion_ground);
					return 0.5;
				}
				AddThinkToEnt(MainIon, "ExplodeThink");
			}
			if(self.IsValid())
				DoEntFire("!self", "Kill", "", 5.5, null, self);
			return 1;
		}
		return 0.1;
	}
	AddThinkToEnt(launcher, "IonCannonLauncher");
}
function CreateLightningStorm(loc)
{
	local Radius = g_ModeScript.ModSettingTable.Lightning_storm_radius;
	local Damage = g_ModeScript.ModSettingTable.Lightning_storm_damage;
	local DMG_Radius = g_ModeScript.ModSettingTable.Lightning_storm_damage_radius;
	local Interval = g_ModeScript.ModSettingTable.Lightning_storm_interval;
	local Duration = g_ModeScript.ModSettingTable.Lightning_storm_duration;
	if(Radius < 500)
		Radius = 500;
	if(Radius > 2000)
		Radius = 2000;
	if(Damage < 1)
		Damage = 1;
	if(DMG_Radius < 60)
		DMG_Radius = 60;
	if(DMG_Radius > 300)
		DMG_Radius = 300;
	if(Interval < 0)
		Interval = 0.03;
	if(Duration < 3)
		Duration = 3;
	if(Interval > Duration)
		Interval = Duration;
	
	local lighttable = ["storm_lightning_01", "storm_lightning_02"];
	local SoundTable = 
	[
		"ambient/weather/thunderstorm/lightning_strike_3.wav", 
		"ambient/weather/thunderstorm/lightning_strike_2.wav", 
		"ambient/weather/thunderstorm/lightning_strike_4.wav"
		"ambient/ambience/rainscapes/Thunder_close04.wav", 
		"ambient/weather/thunderstorm/thunder_far_away_1.wav",
		"ambient/weather/thunderstorm/thunder_3.wav",
	];
	
	local lgtn_cloud = clone CnCEffectTemp;
	lgtn_cloud.targetname = "thnd_clouds" + UniqueString();
	lgtn_cloud.effect_name = "storm_cloud_parent";
	local lgtn = clone CnCEffectTemp;
	lgtn.targetname = "thund_stm" + UniqueString();
	local phurt = clone CnCHurtTemp;
	phurt.targetname = "ligtning_hurt" + UniqueString();
	phurt.damage = Damage;
	phurt.DamageRadius = DMG_Radius;
	phurt.DamageType = 72;
	local sprk = clone CnCEffectTemp;
	sprk.effect_name = "electrical_arc_01_system";
	sprk.targetname = "sprk_effect" + UniqueString();
	
	local Dummy = SpawnEntityFromTable("logic_script", {});
	Dummy.ValidateScriptScope();
	local DScope = Dummy.GetScriptScope();
	DScope.PhaseA <- Radius / 10;
	local CloudsTime = ((Radius / 10) * 0.03) + (Duration - 5);
	Dummy.GetScriptScope().LightningStorm <- function()
	{
		if(!self.IsValid())
			return 1;
		
		if(DScope.PhaseA > 0)
		{
			DScope.PhaseA--;
			return 0.03;
		}
		if(self.IsValid())
		{
			local StringTarget = "tdh_lgnt" + UniqueString();
			lgtn.cpoint1 = StringTarget;
			local orig = loc + Vector(RandomInt(-Radius, Radius),RandomInt(-Radius, Radius), 1200);
			local target = g_ModeScript.SpawnEntityFromTable("info_particle_target", {targetname = StringTarget, spawnflags = 0});
			target.SetOrigin(g_ModeScript.GetGroundPosition(orig, target));
			local Hrt = g_ModeScript.SpawnEntityFromTable("point_hurt", phurt);
			Hrt.SetOrigin(target.GetOrigin());
			lgtn.effect_name = lighttable[RandomInt(0, 1)];
			local Light = g_ModeScript.SpawnEntityFromTable("info_particle_system",lgtn);
			Light.SetOrigin(target.GetOrigin() + Vector(0,0,1600));
			local Spark = g_ModeScript.SpawnEntityFromTable("info_particle_system", sprk);
			Spark.SetOrigin(target.GetOrigin());
			EmitSoundOn(SoundTable[RandomInt(0, 5)], Spark);
			DoEntFire("!self", "Hurt", "", 0, null, Hrt);
			DoEntFire("!self", "Kill", "", 0.1, null, Hrt);
			DoEntFire("!self", "Kill", "", 0.1, null, Light);
			DoEntFire("!self", "Kill", "", 0.2, null, Spark);
			DoEntFire("!self", "Kill", "", 0.1, null, target);
			return Interval;
		}
	}
	local Center = SpawnEntityFromTable("logic_relay", {});
	Center.SetOrigin(loc);
	Center.ValidateScriptScope();
	Center.GetScriptScope().EyeOFStorm <- function()
	{
		if(!self.IsValid())
			return 1;
		if(DScope.PhaseA <= 0)
		{
			local StringTarget = "tdh_lgnt" + UniqueString();
			lgtn.cpoint1 = StringTarget;
			local orig = loc + Vector(0,0,1200);
			local target = g_ModeScript.SpawnEntityFromTable("info_particle_target", {targetname = StringTarget, spawnflags = 0});
			target.SetOrigin(g_ModeScript.GetGroundPosition(orig, target));
			local Hrt = g_ModeScript.SpawnEntityFromTable("point_hurt", phurt);
			Hrt.SetOrigin(target.GetOrigin());
			lgtn.effect_name = lighttable[RandomInt(0, 1)];
			local Light = g_ModeScript.SpawnEntityFromTable("info_particle_system",lgtn);
			Light.SetOrigin(target.GetOrigin() + Vector(0,0,1600));
			local Spark = g_ModeScript.SpawnEntityFromTable("info_particle_system", sprk);
			Spark.SetOrigin(target.GetOrigin());
			DoEntFire("!self", "Hurt", "", 0, null, Hrt);
			DoEntFire("!self", "Kill", "", 0.2, null, Hrt);
			DoEntFire("!self", "Kill", "", 0.1, null, Light);
			DoEntFire("!self", "Kill", "", 0.2, null, Spark);
			DoEntFire("!self", "Kill", "", 0.1, null, target);
		}
		return 0.5;
	}
	DoEntFire("!self", "Kill", "", Duration, null, Dummy);
	DoEntFire("!self", "Kill", "", Duration, null, Center);
	AddThinkToEnt(Dummy, "LightningStorm");
	AddThinkToEnt(Center, "EyeOFStorm");
}
::sptable <- ["Ion", "lightning", "cryo", "vac", "scud"];
function StartFunctionThink()
{
	local function GetHostPlayer()
	{
		local mgr = null;
		if(mgr = Entities.FindByClassname(null, "terror_player_manager"))
		{
			local idx = 1;
			while(idx < NetProps.GetPropArraySize(mgr, "m_listenServerHost"))
			{
				if(NetProps.GetPropIntArray(mgr, "m_listenServerHost", idx))
					return PlayerInstanceFromIndex(idx);
				idx++;
			}
		}
		return null;
	}
	local CnCThk = SpawnEntityFromTable("logic_script", {targetname = "CnCTrigger"});
	CnCThk.ValidateScriptScope();
	CnCThk.GetScriptScope().CnCLauncherFunc <- function()
	{
		local cd = g_ModeScript.ModSettingTable.Weapon_Cooldown;
		if(cd < 20)
			cd = 20;
		if(Cooldown > 0)
			Cooldown--;
		local ent = null
		while(ent = Entities.FindByClassname(ent, "player"))
		{
			if(!ent.IsValid() || IsPlayerABot(ent) || ent.IsDead())
				continue;
			
			if(ModSettingTable.HostOnly > 0)
			{
				local sOwner = GetHostPlayer();
				if(sOwner != null && ent.GetEntityIndex() != sOwner.GetEntityIndex())
					continue;
			}
			if(ent.IsValid())
			{
				ent.ValidateScriptScope();
				local pScope = ent.GetScriptScope();
				if((ent.GetButtonMask() & 131072) > 0) //Shift
				{
					if(!("CnCHoldDown" in pScope))
						pScope.CnCHoldDown <- 0;
					else if(pScope.CnCHoldDown < 3)
						pScope.CnCHoldDown += 1;
					
					if(pScope.CnCHoldDown >= 3)
					{
						if(ModSettingTable.Lightning_storm_enable < 1 && ModSettingTable.Vacuum_imploder_enable < 1 && ModSettingTable.Ion_cannon_enable < 1 && ModSettingTable.Cryoshot_enable < 1 && ModSettingTable.Scud_storm_enable < 1)
						{
							ClientPrint(ent, 5, "Enable at least 1 super weapon first.");
							pScope.CnCHoldDown = 0;
							return;
						}							
						if(Cooldown > 0)
						{
							ClientPrint(ent, 5, "Super weapon launcher is in cooldown. try again after " + Cooldown + " Seconds.");
							pScope.CnCHoldDown = 0;
							return;
						}
						if(sptable.len() < 1)
							sptable = ["Ion", "lightning", "cryo", "vac", "scud"];
						
						g_ModeScript.ActivateSuperweapon(ent);
						
						if(Cooldown <= 0)
							Cooldown = cd;
						pScope.CnCHoldDown = 0;
					}
				}
				else if((ent.GetButtonMask() & 131072) <= 0 && ("CnCHoldDown" in pScope))
					delete pScope.CnCHoldDown;
			}
		}
		return 1;
	}
	AddThinkToEnt(CnCThk, "CnCLauncherFunc");	
}
function ActivateSuperweapon(activator)
{
	if(sptable.len() < 1)
		sptable = ["Ion", "lightning", "cryo", "vac", "scud"];
	local Idx = RandomInt(0, sptable.len() - 1);
	local val = sptable[Idx];
	sptable.remove(Idx);
	if(val == "Ion")
	{
		if(ModSettingTable.Ion_cannon_enable > 0)
		{
			CreateIonCannon(g_ModeScript.GetLookingLoc(activator));
			ClientPrint(activator, 5, "Launching Ion Cannon");
		}
		else
		{
			ActivateSuperweapon(activator);
			return;
		}
	}
	else if(val == "lightning")
	{
		if(ModSettingTable.Lightning_storm_enable > 0)
		{
			CreateLightningStorm(g_ModeScript.GetLookingLoc(activator));
			ClientPrint(activator, 5, "Launching Lightning Storm");
		}
		else
		{
			ActivateSuperweapon(activator);
			return;
		}
	}
	else if(val == "cryo")
	{
		if(ModSettingTable.Cryoshot_enable > 0)
		{
			Cryogeddon(g_ModeScript.GetLookingLoc(activator));
			ClientPrint(activator, 5, "Launching Cryogeddon");
		}
		else
		{
			ActivateSuperweapon(activator);
			return;
		}
	}
	else if(val == "scud")
	{
		if(ModSettingTable.Scud_storm_enable > 0)
		{
			ScudStormStrike(g_ModeScript.GetLookingLoc(activator));
			ClientPrint(activator, 5, "Launching Scud Storm");
		}
		else
		{
			ActivateSuperweapon(activator);
			return;
		}
	}
	else
	{
		if(ModSettingTable.Vacuum_imploder_enable > 0)
		{
			VacuumImploderStrike(g_ModeScript.GetLookingLoc(activator));
			ClientPrint(activator, 5, "Launching Vacuum Imploder");
		}
		else
		{
			ActivateSuperweapon(activator);
			return;
		}
	}
}
function LoadCnCSetting()
{
	printl("load");
	local dummy = g_ModeScript.SpawnEntityFromTable("logic_relay", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().IntervalTimer <- function()
	{
		local settingList = FileToString("CnCSuperWeapons/modsetting.txt");
		if(settingList != null)
		{
			local function LoadSettingList()
			{
				local temp_list = FileToString("CnCSuperWeapons/modsetting.txt");
				if(temp_list != null)
				{
					local settings = split(temp_list, "\r\n");
					foreach(setting in settings)
					{
						if(setting != "")
						{
							local compiledscript = compilestring("ModSettingTable." + setting);
							compiledscript();
						}
					}
				}
			}
			LoadSettingList();
			local newSettingList = "";
			foreach(setting, value in ModSettingTable )
			{
				if(settingList.find(setting) == null)
				{
					local val = value;
					if ( typeof value  == "string" )
						val = "\"" + value + "\"";
					newSettingList = newSettingList + "\n" + setting + " = " + val;
				}
			}
			if(newSettingList != "")
			{
				settingList = settingList + newSettingList;
				StringToFile("CnCSuperWeapons/modsetting.txt", settingList);
			}
		}
		else
		{
			foreach(setting, value in ModSettingTable)
			{
				local val = value;
				if ( typeof value  == "string" )
					val = "\"" + value + "\"";
				if(settingList == null)
					settingList = setting + " = " + val;
				else
					settingList = settingList + "\n" + setting + " = " + val;
			}
			StringToFile("CnCSuperWeapons/modsetting.txt", settingList);
		}
		return 3.5;
	}
	AddThinkToEnt(dummy, "IntervalTimer");
}
/*
::PipeTable <- {};
function CreateTimerDummy()
{
	local PipeDector = SpawnEntityFromTable("logic_relay", {})
	PipeDector.ValidateScriptScope();
	local PipeScope =  PipeDector.GetScriptScope();
	PipeDector.GetScriptScope().DetectInterval <- function()
	{
		if(("PCooldown" in PipeScope) && PipeScope.PCooldown > 0)
		{
			PipeScope.PCooldown--;
			return 1;
		}
		else if(("PCooldown" in PipeScope) && PipeScope.PCooldown <= 0)
		{
			delete PipeScope.PCooldown;
			return 0.5;
		}
		else if(!("PCooldown" in PipeScope))
		{
			foreach(pipebomb in g_ModeScript.TrackingPipeBomb())
			{
				if(pipebomb.IsValid())
				{
					PipeTable[pipebomb] <- pipebomb.GetOrigin();
				}
			}
			if(PipeTable != null)
			{
				foreach(pipe, loc in PipeTable)
				{
					if(pipe.IsValid())
					{
						DoEntFire("!self", "Kill", "", 5.5, null, pipe);
					}
					if(!pipe.IsValid())
					{
						//PipeScope.PCooldown <- g_ModeScript.ModSettingTable.Lightning_storm_cooldown;
						g_ModeScript.CreateLightningStorm(loc);
						if(pipe in PipeTable)
							delete PipeTable[pipe];
					}
					
				}
			}
			return 0.2;
		}
	}
	AddThinkToEnt(PipeDector, "DetectInterval");
	
	local ThinkDummy = SpawnEntityFromTable("logic_relay", {})
	ThinkDummy.ValidateScriptScope();
	ThinkDummy.GetScriptScope().WeatherControlDevice <- function()
	{
		
		return 1;
	}
	AddThinkToEnt(ThinkDummy, "DetectInterval");
}
function TrackingPipeBomb()
{
	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "pipe_bomb_projectile"))
	{
		if(NetProps.GetPropInt(ent, "m_nSimulationTick") != -1)
			table.append(ent);
	}
	return table;
}
*/

// One guarded entry point is shared by the normal EMS event and Kirin's
// unique bootstrap. This prevents duplicate cooldown thinkers when another
// addon also causes scriptedmode_addon.nut to run.
function KirinCnCStartRuntime()
{
	if (::KirinCnCRuntimeStarted)
		return true;

	CnCPrecahceFunc();
	StartFunctionThink();
	LoadCnCSetting();
	::KirinCnCRuntimeStarted = true;
	return true;
}

__CollectEventCallbacks(CnCEventTable, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);

// Stable trigger API used by Kirin Commands. Gameplay remains in the original
// CnC functions; this bridge only validates and dispatches an exact weapon.
IncludeScript("kirin_cnc_bridge");
