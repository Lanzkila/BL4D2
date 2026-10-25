/*
*									WARNING This script is CLASSIFIED
*			Only authorized personel with security clearance Lv5 or above can access to this mod
*							Access by unauthorized personel is strictly PROHIBITED
*							  Perpetrator will be tracked, located and detained
*		- Approved by O5 Council
*		- Everice, Authorized personel
*
*      Author profile: https://steamcommunity.com/id/everember
*/
/**
*						Tank color ID
*	Shield Tank/Fortress 			= 		10046721
*	Swift/Shift Tank				= 		39322
*	Singularity/Black Hole Tank		= 		12566464
*	Corrupted/Boomer Tank 			= 		39246
*	Delusion/Illusion Tank 			= 		26317
*	Thunderwrath/Lightning Tank 	= 		3355648
*	Void/Death Tank 				= 		8355712
*	Fire/Hellfire Tank 				= 		10066177
*	General/Spawner Tank 			= 		10461088
*	Infectious/Injury Tank			=		52225
*	Nuke/Explosive Tank				=		13369345
*	Rupture/Earthquake Tank			=		13395457
*	Bloodhunger/Bloodlust Tank		=		16777018
*	Elementalist/Alchemist Tank		=		10027162
*	Doomsday/Meteor Tank			=		8453889
*	Disarm/Reflector Tank			=		4276546
*	Samsara/Immortal Tank			=		16777114
*	Noxious/Acid Tank				=		16738048
*	Hydrofrost/Freezing Tank		=		154
*	Shaman/Necromancer Tank			= 		16724890
*	Legion/Mech Tank				=		7829365
*	Jester/Trickster Tank			=		6750055
*	Admin Tank/Abusive				=		19866
*	Enrage/Berserker Tank 			=		16757607
*	Tempest/Wind Tank				=		8388608
*	Steelforge/Steelweaver Tank		=		10395288
*	Purloiner/Thief Tank			=		13436166
*	Binder/Linker	Tank			=		16713472
*	Venomous/Poison Tank			=		6750132
*	Swat/Police Tank				=		263173
**/
Msg("Super Tanks v7.1 by Everice loaded [Kirin Human Tank State Fix v1]\n");
// Kirin: initialize the independent system toggle before the core/includes.
IncludeScript("kirin_supertank_toggle", getroottable());
Convars.SetValue("sv_consistency", "0"); //fix consistency error
IncludeScript("spvslib"); //<- delete this
//--------------------------------------------------------------------------------------------------------------------
::debugmode <- false;
::OverlordLimit <- 0;
::SuperTankScript <- true;
Utils.PrecacheModel("models/props/cs_militia/militiarock01.mdl");
Utils.PrecacheModel("models/infected/hulk.mdl");
Utils.PrecacheModel("models/props_unique/airport/atlas_break_ball.mdl");
Utils.PrecacheModel("models/props_urban/roof_tower001.mdl");
Utils.PrecacheModel("models/missiles/f18_agm65maverick.mdl");
Utils.PrecacheModel("models/props_debris/concrete_chunk01a.mdl");
PrecacheEntityFromTable({ classname = "env_laser", texture = "sprites/laserbeam.spr" });
PrecacheEntityFromTable({ classname = "env_beam", texture = "sprites/laserbeam.spr" });
PrecacheEntityFromTable({ classname = "env_explosion", fireballsprite = "sprites/zerogxplode.spr" });
PrecacheEntityFromTable({ classname = "env_sprite", model = "sprites/light_glow03_nofog.vmt" });
/*
function Update()
{
	
}
*/
::TankItems <-
[
	{ent = "weapon_first_aid_kit" 			prob = 2,		ammo = null,					melee_type = null	},
	{ent = "weapon_defibrillator" 			prob = 1,		ammo = null,					melee_type = null	},
]
::TankItemsNodefib <-
[
	{ent = "weapon_first_aid_kit" 			prob = 2,		ammo = null,					melee_type = null	},
]
::TankItemsMinor <-
[
	{ent = "weapon_pain_pills" 			prob = 2,		ammo = null,					melee_type = null	},
	{ent = "weapon_adrenaline" 			prob = 2,		ammo = null,					melee_type = null	},
	{ent = "weapon_defibrillator" 			prob = 1,		ammo = null,					melee_type = null	},
]

/************************************************************************************************************/
/*                                          Fire/HellFire Tank                                              */
/************************************************************************************************************/
::HellfireLimit <- 0;
::FlameCloack <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local FlameDMG = TankPowerSetting.Fire.Flame_Cloack_Damage;
	if(FlameDMG < 1)
		FlameDMG = 1;
	if(!IsTankDying(entity))
	{
		local TankScope = entity.GetScriptScope();
		foreach(object in Objects.AroundRadius(entity.GetOrigin(), 280.0))
		{
			if(object.IsEntityValid())
			{
				if(object.GetClassname() == "infected" && !object.IsOnFire())
					object.Hurt(1, 8);
				if(object.GetClassname() == "player" && object.GetPlayerType() != 8 && TankSettingOption.Godmode == 0)
					object.Hurt(FlameDMG, 8);
			}
		}
		if(!("HellfireTank" in TankScope) && !("Hellflame" in TankScope))
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0, null, entity);
	}
}
::FlameParticleEffect <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local pos, flame_ft_a, a_flame_ft, flame_rh, flame_lh, flame_h, flame_head;
	pos = entity.GetOrigin();
	local f_a = clone FlameParticle;
	f_a.start_active = "0";
	flame_ft_a = clone FlameParticle;
	flame_h = clone FlameParticle;
	flame_ft_a["effect_name"] = "fire_small_03";
	flame_h["effect_name"] = "fire_small_01";
	flame_ft_a.start_active = "0";
	flame_h.start_active = "0";
	flame_rh = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(f_a);
	flame_lh = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(f_a);
	a_flame_ft = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(flame_ft_a);
	flame_head = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(flame_h);
	a_flame_ft.SetOrigin(pos);
	flame_rh.SetOrigin(pos);
	flame_lh.SetOrigin(pos);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, entity, a_flame_ft);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, entity, flame_lh);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, entity, flame_rh);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, entity, flame_head);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "rhand", 0.05, null, flame_rh);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "lhand", 0.05, null, flame_lh);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "mouth", 0.05, null, flame_head);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetLocalAngles(QAngle(0,0,-90)),self.SetLocalOrigin(Vector(0,7.5,-0.24))", 0, null, flame_head);
	local par = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_script", {});
	par.ValidateScriptScope();
	par.GetScriptScope().RefireParticles <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!IsTankDying(entity))
		{
			entity.Extinguish();
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, a_flame_ft);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, flame_rh);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, flame_lh);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, flame_head);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.9, null, a_flame_ft);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.9, null, flame_rh);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.9, null, flame_lh);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.9, null, flame_head);
			return 1;
		}
		else
		{
			a_flame_ft.Kill();
			flame_rh.Kill();
			flame_lh.Kill();
			flame_head.Kill();
			self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(par, "RefireParticles");
}
::FireGround <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
		DropFire(entity.GetOrigin() + Vector(0, 0, -1));
}
::HellfirePillar <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity))
	{
		local pillar_hurt =
		{
			targetname = "hellhurt_pillar" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			damage = 2,
			DamageDelay = 0.5,
			DamageType = 8,
			DamageRadius = 120.0
		}
		local fireprop =
		{
			targetname = "hellpillar_eff_m" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			effect_name = "inferno_grow_bigbbox",
			start_active = "1"
		}
		local num = 10;
		local start_dis = 300;
		local end_dis = 600;
		pillar_hurt.DamageDelay = 0.3;
		local vecOrigin, vecDirection, dist, dir;
		local vecStartOrigin = entity.GetOrigin();
		local d_dist = (end_dis - start_dis) / num;
		local ang_del = 2 * PI / num; 
		local ang_rotate = 0;
		for(dist = start_dis; dist < end_dis; dist += d_dist)
		{
			for(dir = 0; dir < 2 * PI; dir += ang_del)
			{
				vecDirection = Vector(cos(dir + ang_rotate), sin(dir + ang_rotate), 0);
				if ((vecStartOrigin + vecDirection).LengthSqr() >= dist * dist - 10)
				{	
					vecOrigin = vecStartOrigin + vecDirection * dist;
					local flame = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", fireprop);
					flame.SetOrigin(SetPositionToGround(vecOrigin, flame));
					local p_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", pillar_hurt);
					p_hurt.SetOrigin(flame.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOff", "", 6.9, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7, null, flame);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7, null, p_hurt);
				}
			}
			ang_rotate += 0.0872664;
		}
		local loc = entity.GetOrigin();
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, HellFlamePillar, {location = loc, ent = entity});
	}
}
::HellFlamePillar <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local tank = table.ent;
	local loc = table.location;
	if(tank == null || !tank.IsValid() || IsTankDying(tank))
		return;
	
	local rot = 
	{
		fanfriction = 100,
		maxspeed = 1000,
		solid = 61,
		targetname = "hellfire_rot" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		rendermode = 0,
		spawnflags = 1,
	}
	local prop =
	{
		targetname = "firepillar_eff" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "fire_large_01",
		start_active = "1"
	}
	local HurtTemplate =
	{
		targetname = "fire_pillar_hurt" + UniqueString(),
		origin = "9999 9999 9999",
		angles = "9999 9999 9999",
		damage = 2,
		DamageType = 8,
		DamageRadius = 200,
		DamageDelay = 0.2
	}
	local Vec = [0, 120, 240];
	local rotate = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("func_rotating", rot);
	rotate.SetOrigin(loc + Vector(0,0,1200));
	rotate.SetHealth(200000);
	rotate.ValidateScriptScope();
	local rscope = rotate.GetScriptScope();
	rscope.vec_z <- 0;
	rscope.RisingPillar <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(rscope.vec_z < 600)
		{
			for(local j = 0; j < 3; ++j)
			{
				local flame = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", prop);
				flame.SetOrigin((tank.GetOrigin() + Vector(0,0,rscope.vec_z)) + VectorFromQAngle(tank.GetAngles() + QAngle(0,Utils.GetRandValueFromArray(Vec,true),0), 150.0));
				local fhurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", HurtTemplate);
				fhurt.SetOrigin(flame.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, flame, fhurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.04, rotate, flame);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, fhurt);
			}
			rscope.vec_z += 150;
		}
		else 
			delete rscope.RisingPillar;
		return 0.03;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(rotate, "RisingPillar");
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7, null, rotate);
}
//-----------------------------------------------------Overlord----------------------------------------------------
::OverlordParticles <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local OvlParticle =
	{
		classname = "info_particle_system",
		targetname = "ovl_particles" + UniqueString(),
		origin = Vector(9999, 9999, 9999),
		angles = Vector(0,0,0),
		effect_name = "fire_medium_01",
		start_active = "1"
	}
	if(!IsTankDying(entity))
	{
		local particle_dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_relay", {});
		particle_dummy.ValidateScriptScope();
		local particle_a = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(OvlParticle);
		local particle_b = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(OvlParticle);
		particle_a.SetOrigin(entity.GetOrigin());
		particle_b.SetOrigin(entity.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, particle_a);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "rhand", 0.01, null, particle_a);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, particle_b);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "lhand", 0.01, null, particle_b);
		local clone_particle = clone OvlParticle;
		clone_particle.effect_name = "inferno_grow";
		local particle_c = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_particle);
		particle_c.SetOrigin(entity.GetOrigin() + Vector(0,0,4));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, particle_c);
		particle_dummy.GetScriptScope().AliveThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!IsTankDying(entity) && entity.IsValid())
				return 1;
			else
			{
				if(particle_a.IsValid())
					particle_a.Kill();
				if(particle_b.IsValid())
					particle_b.Kill();
				if(particle_c.IsValid())
					particle_c.Kill();
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(particle_dummy, "AliveThink");
	}
}
::HellFlameWave <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	if(!IsTankDying(entity))
	{
		local flame_wave =
		{
			classname = "info_particle_system",
			targetname = "ovl_flame_wave" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "fire_medium_01",
			start_active = "1"
		}
		local flamewave_hurt =
		{
			classname = "point_hurt",
			targetname = "ovl_flamew_hurt" + UniqueString(),
			origin = Vector(0,0,0),
			angles = QAngle(0,0,0),
			damage = 2,
			DamageDelay = 0.2,
			DamageType = 8,
			DamageRadius = 100.0
		}
		local pos = entity.GetOrigin();
		local rot_wave = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(func_rot);
		rot_wave.SetOrigin(pos + Vector(0,0,1200));
		local rot_prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(RoProp);
		rot_prop.SetOrigin(pos + Vector(0,0,10));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.01, rot_wave, rot_prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, rot_prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, rot_prop);
		local dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_relay", {});
		dummy.ValidateScriptScope();
		local ent_ang = entity.GetAngles();
		local _ang = 0;
		local scope = dummy.GetScriptScope();
		scope.range <- 220.0;
		scope.WaveThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!IsTankDying(entity) && scope.range < 1000)
			{
				for(local i = 0; i < 18; i++)
				{
					local flamewave = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(flame_wave);
					flamewave.SetOrigin(pos + VectorFromQAngle(ent_ang + QAngle(0,_ang,0), scope.range));
					local fw_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(flamewave_hurt);
					fw_hurt.SetOrigin(flamewave.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, fw_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3, null, flamewave);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, flamewave, fw_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.02, rot_prop, flamewave);
					_ang += 20;
				}
				scope.range += 220.0;
				return 2.5;
			}
			else if(!IsTankDying(entity) && scope.range >= 1000)
			{
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(18.0, false, HellFlameWave, entity);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3, null, rot_wave);
				if(self.IsValid())
					self.Kill();
				return 1;
			}
			else
			{
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "WaveThink");
	}
}
::FireRains <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(("Hellflame" in TankScope) && !IsTankDying(entity))
	{
		local dmg = TankPowerSetting.Fire.Overlord_Fire_Rains_Damage;
		local dmg_delay = TankPowerSetting.Fire.Overlord_Fire_Rains_Damage_Interval;
		if(dmg < 2)
			dmg = 2;
		if(dmg_delay < 0.1)
			dmg_delay = 0.1;
		local fire_rain_hurt =
		{
			classname = "point_hurt",
			targetname = "ovl_rain_hurt" + UniqueString(),
			origin = Vector(0,0,0),
			angles = QAngle(0,0,0),
			damage = dmg,
			DamageDelay = dmg_delay,
			DamageType = 8,
			DamageRadius = 110.0
		}
		
		local pos = entity.GetOrigin() + Vector(RandomInt(-400, 400), RandomInt(-400, 400), 64);
		local FireRain = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(fire_ball);
		local FireRain_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(fire_rain_hurt);
		FireRain.SetOrigin(pos + Vector(0,0,1200));
		FireRain_hurt.SetOrigin(FireRain.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, FireRain, FireRain_hurt);
		MoveEntityForward(FireRain, SetPositionToGround(pos, FireRain), 0.65);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, FireRain_hurt);
	}
}
::FlameSpin <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local TankScope = entity.GetScriptScope();
	if(("Hellflame" in TankScope) && !IsTankDying(entity))
	{
		local dmg = TankPowerSetting.Fire.Overlord_Flame_Spin_Damage;
		local dmg_delay = TankPowerSetting.Fire.Overlord_Flame_Spin_Damage_Interval;
		if(dmg < 2)
			dmg = 2;
		if(dmg_delay < 0.1)
			dmg_delay = 0.1;
		local fire_ball_hurt =
		{
			classname = "point_hurt",
			targetname = "ovl_ball_hurt" + UniqueString(),
			origin = Vector(0,0,0),
			angles = QAngle(0,0,0),
			damage = dmg,
			DamageDelay = dmg_delay,
			DamageType = 8,
			DamageRadius = 120.0
		}
		local _prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(RoProp);
		_prop.SetOrigin(entity.GetOrigin() + Vector(0,0,24));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, _prop);
		local rotator = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(func_rot);
		rotator.SetOrigin(entity.GetOrigin() + Vector(0,0,1000));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, rotator, _prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, entity, rotator);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, _prop);
		local _ang = 45;
		for(local i = 0; i < 4; i++)
		{
			local fireball_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(fire_ball_hurt);
			local fireball = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(fire_ball);
			fireball.SetOrigin(_prop.GetOrigin() + VectorFromQAngle(_prop.GetAngles() + QAngle(0,_ang,0), 400.0));
			fireball_hurt.SetOrigin(fireball.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.06, fireball, fireball_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, _prop, fireball);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, fireball_hurt);
			_ang += 90;
		}
		rotator.ValidateScriptScope();
		rotator.GetScriptScope().RotateThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!IsTankDying(entity))
				return 1;
			else if(IsTankDying(entity))
			{
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(rotator, "RotateThink");
	}
}
//-----------------------------------------------------------------------------------------------------
::HellFireRockTable <- {};
::HellfireRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in HellFireRockFinder(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in HellFireRockTable))
				HellFireRockTable[rock] <- rock.GetOrigin();
			else 
				HellFireRockTable[rock] = rock.GetOrigin();
		}
	}
	if(HellFireRockTable.len() > 0)
	{
		foreach(_rock, loc in HellFireRockTable)
		{
			if(!_rock.IsValid())
			{
				HellfireSpot(loc);
				delete HellFireRockTable[_rock];
				return false;
			}
		}
	}
}
::HellFireRockFinder <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && (("HellfireTank" in tank.GetScriptScope()) || ("Hellflame" in tank.GetScriptScope())))
			table.append(ent);
	}
	return table;
}
::HellfireSpot <- function(location)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local dmg = TankPowerSetting.Fire.Rock_Fire_Damage;
	local dmg_delay = TankPowerSetting.Fire.Rock_Fire_Damage_Inerval;
	local duration = TankPowerSetting.Fire.Rock_Fire_Duration;
	if(dmg < 2)
		dmg = 2;
	if(dmg_delay < 0.1)
		dmg_delay = 0.1;
	if(duration < 1)
		duration = 1;
	local flamespot_hurt =
	{
		targetname = "hellhurt_spot" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		damage = dmg,
		DamageDelay = dmg_delay,
		DamageType = 8,
		DamageRadius = 120.0
	}
	local xrock = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(fire_ball);
	xrock.SetOrigin(SetPositionToGround(location, xrock));
	local p_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", flamespot_hurt);
	p_hurt.SetOrigin(xrock.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", duration, null, xrock);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, p_hurt);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", duration, null, p_hurt);
}
::FlameParticle <-
{
	classname = "info_particle_system",
	targetname = "hellfire_par" + UniqueString(),
	origin = Vector(9999, 9999, 9999),
	angles = Vector(0,0,0),
	effect_name = "aircraft_destroy_fastFireTrail",
	start_active = "1"
}
::func_rot <-
{
	classname = "func_rotating",
	fanfriction = 100,
	maxspeed = 100,
	solid = 61,
	targetname = "ovl_func_rot" + UniqueString(),
	origin = Vector(9999,9999,9999),
	angles = Vector(0,0,0),
	rendermode = 0,
	spawnflags = 1,
}
::RoProp <-
{
	classname = "prop_dynamic",
	targetname = "rot_propB" + UniqueString(),
	solid = 61,
	rendermode = 3,
	model = "models/props_debris/concrete_chunk01a.mdl",
	origin = Vector(9999, 9999, 9999),
	angles = Vector(0, 0, 0),
}
::fire_ball <-
{
	classname = "info_particle_system",
	targetname = "ovl_fire_ball" + UniqueString(),
	origin = Vector(9999,9999,9999),
	angles = Vector(0,0,0),
	effect_name = "fire_large_01",
	start_active = "1"
}
/*************************************************************************************************************************/
/*                                          Thunderwrath/Lightning Tank                                                  */
/*************************************************************************************************************************/
::LightningParent <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	if(!IsTankDying(entity))
	{
		local pos = entity.GetOrigin();
		local particle = clone LightningStrikeEffect;
		particle.start_active = "0";
		local clouds = clone StormyEffect;
		clouds.start_active = "0";
		local lightning_pa = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle);
		local light_eff = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clouds);
		if(!("ThunderTank" in entity.GetScriptScope()))
			light_eff.Kill();
		else
		{
			light_eff.SetOrigin(entity.GetOrigin() + Vector(0,0,1600));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, light_eff);
		}
		lightning_pa.SetOrigin(pos);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, lightning_pa);
		lightning_pa.ValidateScriptScope();
		lightning_pa.GetScriptScope().RefireEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(entity != null && entity.IsValid() && !IsTankDying(entity))
			{
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, self);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.3, null, self);
				if("ThunderTank" in entity.GetScriptScope())
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, light_eff);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.3, null, light_eff);
				}
				return 0.5;
			}
			else
			{
				if(light_eff != null && light_eff.IsValid())
					light_eff.Kill();
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(lightning_pa, "RefireEffect");
	}
}
::ThunderZap <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	if(!IsTankDying(entity))
	{
		local effname = ["storm_lightning_01", "storm_lightning_02"];
		local dmg = TankPowerSetting.Lightning.Lightning_Strike_Damage;
		if(dmg < 2)
			dmg = 2;
		local elecprop_a =
		{
			targetname = "elef_a" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			effect_name = "impact_electronic_cheap",
			start_active = "0"
		}
		local elt_hurt =
		{
			classname = "point_hurt",
			targetname = "elt_hurt_a" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			damage = dmg,
			DamageType = 8,
			DamageRadius = 130.0
		}
		local phurt = clone elt_hurt;
		phurt.damage = 2;
		phurt.DamageRadius = 64;
		for(local i = 0; i < 3; i++)
		{
			local lightning_pa = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", elecprop_a);
			local el_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", phurt);
			lightning_pa.ValidateScriptScope();
			lightning_pa.GetScriptScope().RefireEffect <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(entity.IsValid() && !IsTankDying(entity))
				{
					lightning_pa.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-110, 110), RandomInt(-110, 110), RandomInt(14, 60)));
					el_hurt.SetOrigin(lightning_pa.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, el_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, self);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, self);
					return 0.3;
				}
				else
				{
					el_hurt.Kill();
					if(self.IsValid())
						self.Kill();
					return 1;
				}
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(lightning_pa, "RefireEffect");
		}
		local StringTarget = "tdh_lgnt" + UniqueString();
		local _thunder = clone elecprop_a;
		_thunder.effect_name = effname[RandomInt(0, 1)];
		_thunder.cpoint1 <- StringTarget;
		local t_target = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", { targetname = StringTarget, spawnflags = 0});
		local thdn_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt" elt_hurt);
		local target = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", elecprop_a);
		local lightning = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", _thunder);
		t_target.ValidateScriptScope();
		t_target.GetScriptScope().RefireEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(entity.IsValid() && !IsTankDying(entity))
			{
				local pos = SetPositionToGround(entity.GetOrigin() + Vector(RandomInt(-450, 450), RandomInt(-450, 450), 0), entity);
				t_target.SetOrigin(pos);
				target.SetOrigin(pos);
				thdn_hurt.SetOrigin(target.GetOrigin());
				lightning.SetOrigin(pos + Vector(0,0, 1600));
				EmitSoundOn("ambient/weather/thunderstorm/lightning_strike_2.wav", t_target);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, thdn_hurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, lightning);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, lightning);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, target);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, target);
			}
			else
			{
				target.Kill(); 
				thdn_hurt.Kill();
				lightning.Kill();
				if(self.IsValid())
					self.Kill();
				return 1;
			}
			return 0.25
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(t_target, "RefireEffect");
	}
}
::ElectricMineField <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return false;

	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("ThunderTank" in TankScope))
	{
		if(!("ElectricTimer" in TankScope))
			TankScope.ElectricTimer <- 0;

		if(("ElectricTimer" in TankScope) && TankScope.ElectricTimer > 0)
			TankScope.ElectricTimer <- 0;

		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, true, ElectricMine, entity);
	}
	else
		return false
}
::ElectricMine <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("ThunderTank" in TankScope) && TankScope.ElectricTimer < 2.2)
	{
		local loc = entity.GetOrigin() + Vector(RandomInt(-500, 500), RandomInt(-500, 500), RandomInt(24, 180));
		local elecprop =
		{
			classname = "info_particle_system",
			targetname = "elef" + UniqueString(),
			origin = Vector(9999,9999,9999),
			angles = Vector(0,0,0),
			effect_name = "electrical_arc_01_system",
			start_active = "1"
		}
		local elecprop_a =
		{
			classname = "info_particle_system",
			targetname = "elef_a" + UniqueString(),
			origin = Vector(9999,9999,9999),
			angles = Vector(0,0,0),
			effect_name = "sparks_generic_random",
			start_active = "1"
		}
		local dmg = TankPowerSetting.Lightning.Electric_Mine_Damage;
		if(dmg < 2)
			dmg = 2;
		local elt_hurt =
		{
			classname = "point_hurt",
			targetname = "elt_hurt_p" + UniqueString(),
			origin = Vector(9999,9999,9999),
			angles = QAngle(0,0,0),
			damage = dmg,
			DamageType = 8,
			DamageRadius = 120.0
		}
		for(local i = 0; i < 3; i++)
		{
			local el_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(elt_hurt);
			local elect = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(elecprop);
			local elect_a = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(elecprop_a);
			elect.SetOrigin(loc);
			elect_a.SetOrigin(loc);
			elect.SetAngles(QAngle(RandomInt(-180, 180), RandomInt(-180, 180), RandomInt(-180, 180)));
			elect_a.SetAngles(QAngle(RandomInt(-180, 180), RandomInt(-180, 180), RandomInt(-180, 180)));
			el_hurt.SetOrigin(elect.GetOrigin());
			EmitSoundOn("ambient.electrical_zap_1", elect);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, el_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, elect);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, elect_a);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, el_hurt);
		}
		TankScope.ElectricTimer += 0.2;
	}
	else
		return false;
}
::Electrocute <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		foreach(object in Players.All())
		{
			if(object && (object.GetLocation() - entity.GetOrigin()).Length() < 248 && object.GetPlayerType() != 8)
			{
				local lightning_strike = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(LightningStrikeEffect);
				lightning_strike.SetOrigin(object.GetLocation());
				EmitSoundOn("ambient.electrical_zap_9", lightning_strike);
				if((object.GetLocation() - lightning_strike.GetOrigin()).Length() < 248)
				{
					object.Hurt(RandomInt(2, 4), 8);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.8, null, lightning_strike);
				}
			}
		}
	}
}
//------------------------------------------------Overlord----------------------------------------------------
::ElectricFieldOverlord <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	local vic_target = Players.AnyAliveSurvivor();
	if(vic_target == null)
		vic_target =  Utils.GetEntityOrPlayer(entity);
	local loc = vic_target.GetLocation();
	local Radius = 1000;
	local Interval = 0.15;
	local Duration = 15;
	local dmg = TankPowerSetting.Lightning.Overlord_Thunderstorm_Damage;
	if(dmg < 2)
		dmg = 2;
	local lighttable = ["storm_lightning_01", "storm_lightning_02"];
	local SoundTable = 
	[
		"ambient/weather/thunderstorm/lightning_strike_3.wav", 
		"ambient/weather/thunderstorm/lightning_strike_2.wav", 
		"ambient/weather/thunderstorm/lightning_strike_4.wav",
		"ambient/ambience/rainscapes/Thunder_close04.wav", 
		"ambient/weather/thunderstorm/thunder_far_away_1.wav",
		"ambient/weather/thunderstorm/thunder_3.wav",
	];
	local lgtn = clone EffectTemplate;
	lgtn.targetname = "thund_stm" + UniqueString();
	lgtn.start_active = "0";
	lgtn.effect_name = "storm_lightning_01";
	local phurt = clone HurtTemplate;
	phurt.targetname = "ligtning_hurt" + UniqueString();
	phurt.DamageRadius = 150;
	phurt.DamageType = 8;
	phurt.damage = dmg;
	local sprk = clone EffectTemplate;
	sprk.start_active = "0";
	sprk.effect_name = "electrical_arc_01_system";
	sprk.targetname = "sprk_effect" + UniqueString();
	local StringTarget = "tdh_lgnt" + UniqueString();
	lgtn.cpoint1 = StringTarget;
	local target = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_target", {targetname = StringTarget, spawnflags = 0});
	local Hrt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", phurt);
	local Spark = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", sprk);
	local Light = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system",lgtn);
	local Dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_script", {});
	Dummy.ValidateScriptScope();
	local DScope = Dummy.GetScriptScope();
	Dummy.GetScriptScope().LightningStorm <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!self.IsValid())
			return 1;
		
		if(self.IsValid())
		{
			local orig = loc + Vector(RandomInt(-Radius, Radius),RandomInt(-Radius, Radius), 0);
			target.SetOrigin(g_ModeScript.SetPositionToGround(orig, target));
			NetProps.SetPropString(Light, "m_iszEffectName", lighttable[RandomInt(0, 1)]);
			Hrt.SetOrigin(target.GetOrigin());
			Light.SetOrigin(target.GetOrigin() + Vector(0,0,1600));
			Spark.SetOrigin(target.GetOrigin());
			EmitSoundOn(SoundTable[RandomInt(0, 5)], Spark);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, Hrt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, Light);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.13, null, Light);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, Spark);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.13, null, Spark);
			return Interval;
		}
	}
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", Duration, null, Dummy);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", Duration, null, Hrt);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", Duration, null, Light);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", Duration, null, Spark);
	/* AddThinkToEnt */ KirinSTToggle_AddThink(Dummy, "LightningStorm");
	local timer = TankPowerSetting.Lightning.Overlord_Thunderstorm_Interval;
	if(timer < 7)
		timer = 7;
	if(!("ArcanaTank" in entity.GetScriptScope()))
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, ElectricFieldOverlord, entity);
}
::ThunderStorm <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local effname = ["storm_lightning_01", "storm_lightning_02"];
	local timer = TankPowerSetting.Lightning.Overlord_Lightning_Strike_Interval;
	if(timer < 0.1)
		timer = 0.1;
	local dmg = TankPowerSetting.Lightning.Overlord_Lightning_Strike_Damage;
	if(dmg < 2)
		dmg = 2;
	local _thunder =
	{
		classname = "info_particle_system",
		targetname = "",
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = effname[RandomInt(0, 1)],
		start_active = "0",
		cpoint1 = ""
	}
	local thnd_hurt =
	{
		targetname = "ovl_thnd_hurt" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		damage = dmg,
		DamageType = 8,
		DamageRadius = 110.0
	}
	local StringTarget = "String_" + UniqueString();
	local TankScope = entity.GetScriptScope();
	_thunder.targetname = "ovl_thndr_target" + UniqueString();
	_thunder.cpoint1 = StringTarget;
	local thnd_tar = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_target", { targetname = StringTarget, spawnflags = 0});
	local thnd_strike = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", _thunder);
	local phurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", thnd_hurt);
	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().RefireEffect <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!IsTankDying(entity) && ("Lightning" in TankScope))
		{
			local pos = entity.GetOrigin() + Vector(RandomInt(-300, 300), RandomInt(-300, 300), 0);
			NetProps.SetPropString(thnd_strike, "m_iszEffectName", effname[RandomInt(0, 1)]);
			thnd_tar.SetOrigin(SetPositionToGround(pos, thnd_tar));
			thnd_strike.SetOrigin(pos + Vector(0,0,1600));
			phurt.SetOrigin(thnd_tar.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, phurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, thnd_strike);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.15, null, thnd_strike);
			return timer;
		}
		else
		{
			thnd_tar.Kill();
			thnd_strike.Kill();
			phurt.Kill();
			self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "RefireEffect");
}
::LightningZap <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local elecprop =
	{
		classname = "info_particle_system",
		targetname = "elef" + UniqueString(),
		origin = Vector(9999,9999,9999),
		angles = Vector(0,0,0),
		effect_name = "electrical_arc_01_system",
		start_active = "1",
		cpoint1 = ""
	}
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("Lightning" in TankScope))
	{
		local dmg = TankPowerSetting.Lightning.Overlord_Electrocute_Damage;
		if(dmg < 1)
			dmg = 1;
		foreach(target in GetNearbySurvivors(entity, 500.0))
		{
			if(target != null && target.IsValid())
			{
				local StringTarget = "ovl_chainlght" + UniqueString();
				local dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", { targetname = StringTarget, spawnflags = 0});
				dummy.SetOrigin(target.GetOrigin() + Vector(0,0,45));
				elecprop.cpoint1 = StringTarget;
				local chainlght = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(elecprop);
				chainlght.SetOrigin(dummy.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1, null, chainlght);
				target.TakeDamage(dmg, 8, null);
				dummy.Kill();
				EmitSoundOn("ambient.electrical_zap_1", target);
			}
		}
	}
}
::ElectroField <- function(location)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local elecprop =
	{
		targetname = "ovl_elspot_prop" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "electrical_arc_01_system",
		start_active = "0"
	}
	local elt_hurt =
	{
		classname = "point_hurt",
		targetname = "ovl_elspot_hurt" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		damage = 4,
		DamageType = 8,
		DamageRadius = 130.0
	}
	local el_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", elt_hurt);
	local elect = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", elecprop);
	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_relay", {});
	dummy.SetOrigin(location);
	dummy.ValidateScriptScope();
	local scope = dummy.GetScriptScope();
	scope.maxzap <- 14;
	scope.eleThink <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(self.IsValid() && scope.maxzap > 0)
		{
			elect.SetOrigin(location + Vector(RandomInt(-250, 250), RandomInt(-250,250), RandomInt(4, 100)));
			el_hurt.SetOrigin(elect.GetOrigin());
			EmitSoundOn("ambient.electrical_zap_3", elect);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, el_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, elect);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.15, null, elect);
			scope.maxzap -= 1;
			return 0.2;
		}
		else
		{
			el_hurt.Kill();
			elect.Kill();
			if(self.IsValid())
				self.Kill();
			return 1
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "eleThink");
}
::LightningRockTable <- {};
::LightningRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindElectroRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in LightningRockTable))
				LightningRockTable[rock] <- rock.GetOrigin();
			else 
				LightningRockTable[rock] = rock.GetOrigin();
		}
	}
	if(LightningRockTable != null)
	{
		foreach(_rock, loc in LightningRockTable)
		{
			if(!_rock.IsValid())
			{
				ElectroField(loc);
				delete LightningRockTable[_rock];
				return false;
			}
		}
	}
}
::FindElectroRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("Lightning" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
::StormyEffect <-
{
	classname = "info_particle_system",
	targetname = "storm_eff" + UniqueString(),
	origin = Vector(9999,9999,9999),
	angles = Vector(0,0,0),
	effect_name = "storm_cloud_parent",
	start_active = "1"
}
::LightningStrikeEffect <-
{
	classname = "info_particle_system",
	targetname = "ligthning_particle" + UniqueString(),
	origin = Vector(9999,9999,9999),
	angles = Vector(0,0,0),
	effect_name = "electrical_arc_01_parent",
	start_active = "1"
}
/************************************************************************************************************/
/*                                          Delusion/Illusion Tank                                          */
/************************************************************************************************************/
::DeluTankLimit <- 0;
::ResetEffects <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return false;

	local TankScope = entity.GetScriptScope();
	/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.0);
	if("IsIllusioning" in TankScope && TankScope.IsIllusioning)
		TankScope.IsIllusioning <- KirinSTToggle_ScopeValue(TankScope, "IsIllusioning", false);
}
::GhostEffect <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = table.tank;
	local color = table.colorid;
	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(("IsIllusioning" in TankScope) && TankScope.IsIllusioning)
	{
		local GhostProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(GhostTankProp);
		local pos = entity.GetOrigin();
		local Anim = NetProps.GetPropInt(entity, "m_nSequence");
		GhostProp.SetOrigin(pos);
		GhostProp.SetAngles(entity.GetAngles());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, GhostProp, GhostProp);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(GhostProp, "m_nSequence", Anim);
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(GhostProp, "m_flPlaybackRate", 2.3);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "180", 0, null, GhostProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", color, 0, null, GhostProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, GhostProp);
	}
	else
		return false;
}
::GhostTankProp <-
{
	classname = "prop_dynamic"
	targetname = "tank_ghost" + UniqueString()
	rendermode = 3
	solid = 61
	model = "models/infected/hulk.mdl"
	origin = Vector(9999,9999,9999),
	angles = Vector(0, 0, 0)
}
::CreateDelusion <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!("tank" in table))
		return;
	local entity = table.tank;
	local color = table.colorid;
	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	local string_name = "delu_" + UniqueString();
	local _eff =
	{
		classname = "info_particle_system",
		targetname = "eleprop_" + UniqueString(),
		origin = Vector(9999, 9999, 9999),
		angles = Vector(0,0,0),
		effect_name = "storm_lightning_02",
		start_active = "1"
		cpoint1 = string_name
	}
	local TankScope = entity.GetScriptScope();
	local AnimID = [3,4,9,53,54,57,55];
	if(("DelusionTank" in TankScope) && !IsTankDying(entity))
	{
		if(entity.IsOnFire())
			entity.Extinguish();

		local target = Utils.GetRandValueFromArray(Players.AliveSurvivors())
		local base_target = target.GetBaseEntity();
		local prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(GhostTankProp);
		prop.SetOrigin(base_target.TryGetPathableLocationWithin(300.0));
		prop.SetAngles(QAngleFromVector(target.GetLocation(), 0));
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(prop, "m_flPlaybackRate", 1.0);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(prop, "m_nSequence", Utils.GetRandValueFromArray(AnimID));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "225", 0, null, prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", color, 0, null, prop);
		local t_target = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", { targetname = string_name, spawnflags = 0});
		t_target.SetOrigin(prop.GetOrigin());
		local thunder = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_eff);
		thunder.SetOrigin(prop.GetOrigin() + Vector(0,0,1600));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, thunder);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, t_target);
		MoveEntityForward(prop, target.GetLocation(), 0.21);
		if((prop.GetOrigin() - target.GetLocation()).Length() > 140)
		{
			if(!TankScope.Delusioning)
			{
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.2, false, StopDelusionGhost, entity);
				TankScope.Delusioning = true;
			}
			prop.ValidateScriptScope();
			local _scope = prop.GetScriptScope();
			_scope.IllusionThink <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(prop.IsValid())
				{
					local illusion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(GhostTankProp);
					illusion.__KeyValueFromString("targetname", "sub_illu_" + UniqueString());
					illusion.SetOrigin(prop.GetOrigin());
					illusion.SetAngles(prop.GetAngles());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, illusion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "225", 0, null, illusion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", color, 0, null, illusion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, illusion);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(illusion, "m_nSequence", 1)
					return 0.1;
				}
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(prop, "IllusionThink");
		}
	}
	/* Timers.AddTimer */ KirinSTToggle_AddTimer(4, false, CreateDelusion, entity);
}
::StartIllusionDoppel <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = table.tank;
	local color = table.colorid;
	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		if(DeluTankLimit > 0)
			DeluTankLimit = 0;
		return false;
	}

	local TankScope = entity.GetScriptScope();
	if(!("illuTimes" in TankScope))
		TankScope.illuTimes <- 0;

	if(!TankScope.Delusioning)
	{
		TankScope.Delusioning = true;
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(2.5, false, StopDelusionGhost, entity);
	}
	/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, true, DelusionDoppel, table);
}
::DelusionDoppel <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = table.tank;
	local color = table.colorid;
	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(("DelusionTank" in TankScope) && !IsTankDying(entity) && TankScope.illuTimes < 4)
	{
		local AnimID = [3,4,9,53,54,57,55];
		local string_name = "delu_b" + UniqueString();
		local _eff =
		{
			classname = "info_particle_system",
			targetname = "eleprop_" + UniqueString(),
			origin = Vector(9999, 9999, 9999),
			angles = Vector(0,0,0),
			effect_name = "storm_lightning_02",
			start_active = "1"
			cpoint1 = string_name
		}
		local dummy = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(GhostTankProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, dummy);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "225", 0, null, dummy);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", color, 0, null, dummy);
		dummy.SetOrigin(entity.GetOrigin());
		dummy.SetAngles(entity.GetAngles());
		local t_target = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", { targetname = string_name, spawnflags = 0});
		local thunder = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_eff);
		t_target.SetOrigin(dummy.GetOrigin());
		thunder.SetOrigin(dummy.GetOrigin() + Vector(0,0,1600));
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(dummy, "m_flPlaybackRate", 1.0);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(dummy, "m_nSequence", Utils.GetRandValueFromArray(AnimID));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, t_target);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, thunder);
		dummy.ValidateScriptScope();
		dummy.GetScriptScope().illusionsThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(dummy.IsValid())
			{
				local illu = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(GhostTankProp);

				illu.SetOrigin(dummy.GetOrigin());
				illu.SetAngles(dummy.GetAngles());
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(illu, "m_nSequence", Utils.GetRandValueFromArray(AnimID));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, illu);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "225", 0, null, illu);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", color, 0, null, illu);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, illu);
				return 0.2;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "illusionsThink");
		local VSLibs_target = Players.RandomAliveSurvivor();
		local target = VSLibs_target.GetBaseEntity();
		local pos = target.TryGetPathableLocationWithin(200.0);
		if((pos - entity.GetOrigin()).Length() > 1000)
		{
			pos = VectorFromQAngle(entity.GetAngles() + QAngle(0,RandomInt(0, 360), 0), 1000.0);
			MoveEntityForward(dummy, pos, 0.34);
		}
		else
			MoveEntityForward(dummy, pos, 0.34);

		TankScope.illuTimes += 1;
	}
	else
	{
		if(("illuTimes" in TankScope) && TankScope.illuTimes >= 4)
			TankScope.illuTimes = 0;

		return false;
	}
}
::DelusionGhostProp <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = table.tank;
	local color = table.colorid;
	local dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_relay", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().DelusionThink <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(entity.IsValid() && !IsTankDying(entity))
		{
			entity.ValidateScriptScope();
			local TankScope = entity.GetScriptScope();
			if(TankScope.Delusioning)
			{
				entity.__KeyValueFromInt("renderfx", 6);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 3.8);
				local Anim = NetProps.GetPropInt(entity, "m_nSequence");
				local Ghost = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(GhostTankProp);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Ghost, "m_nSequence", Anim);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, Ghost);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "140", 0, null, Ghost);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", color, 0, null, Ghost);
				Ghost.SetOrigin(entity.GetOrigin());
				Ghost.SetAngles(entity.GetAngles());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.7, null, Ghost);
				return 0.18;
			}
			else if(!TankScope.Delusioning)
			{
				entity.__KeyValueFromInt("renderfx", 0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.0);
				return 1;
			}
		}
		else if(!entity.IsValid() || IsTankDying(entity))
		{
			if(self.IsValid())
				self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "DelusionThink");
}
::StopDelusionGhost <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;

	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	if(TankScope.Delusioning)
		TankScope.Delusioning = false;
}
/************************************************************************************************************/
/*                                          Singularity/Black Hole Tank                                     */
/************************************************************************************************************/
::ActivateBlackHole <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		local range = TankPowerSetting.Black_Hole.Black_Hole_AoE;
		if(range < 200)
			range = 200;
		local pos = entity.GetOrigin();
		local Black_hole_prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(blackhole_prop);
		Black_hole_prop.SetOrigin(pos);
		Black_hole_prop.ValidateScriptScope();
		local BlackHoleScope = Black_hole_prop.GetScriptScope();
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, Black_hole_prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "255", 0, null, Black_hole_prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, Black_hole_prop, Black_hole_prop);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Black_hole_prop, "m_Glow.m_bFlashing", 2);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Black_hole_prop, "m_Glow.m_iGlowType", 3);
		BlackHoleScope.EventHorizon <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(self.IsValid() && !IsTankDying(entity))
			{
				foreach(object in Objects.AroundRadius(self.GetOrigin(), range))
				{
					if(object && object.GetClassname() == "player" && GetDistanceToGround(object.GetLocation(), object.GetBaseEntity()) <= 15.0)
						object.SetVelocity(object.GetVelocity() + (object.GetLocation() - self.GetOrigin()) * -0.25);
				}
				if(GetFriction(entity) < 2)
				{
					entity.__KeyValueFromString("friction", "2.3");
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetFriction(1)", 4.1, null, entity);
				}
				return 0.03;
			}
			else
			{
				if(self.IsValid())
					self.Kill();
				if(entity.IsValid() && GetFriction(entity) > 1)
					entity.__KeyValueFromString("friction", "1");
				return 1;
			}
		}
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 4.0, null, Black_hole_prop);
		/* AddThinkToEnt */ KirinSTToggle_AddThink(Black_hole_prop, "EventHorizon");
	}
}
::SingularityEventHorizon <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;

	entity.ValidateScriptScope();
	local Radius = TankPowerSetting.Black_Hole.Singularity_AoE;
	if(Radius < 150)
		Radius = 150;
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("SingularityTank" in TankScope))
	{
		foreach(object in Objects.AroundRadius(entity.GetOrigin(), Radius))
		{
			if(object && object.GetClassname() == "player" && GetDistanceToGround(object.GetLocation(), object.GetBaseEntity()) <= 15.0)
				object.SetVelocity(object.GetVelocity() + (object.GetLocation() - entity.GetOrigin()) * -0.30);
		}
	}
	else
	{
		local ent = null;
		while(ent = Entities.FindByClassname(ent, "prop_dynamic"))
		{
			if(ent != null && ent.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && ent.GetMoveParent() == entity)
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, ent);
		}
		return false;
	}
}
//------------------------------------------------------Overlord-----------------------------------------------------------
::DeathBlackHole <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local blackprop =
	{
		targetname = "ovl_blacklord" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = "0 0 0",
		rendermode = 3,
		glowstate = 3
		glowcolor = Vector(255,255,255),
		glowrange = 0
		model = "models/props_unique/airport/atlas_break_ball.mdl"
	}
	local dmg = TankPowerSetting.Black_Hole.Overlord_Black_Hole_Damage;
	local dmg_delay = TankPowerSetting.Black_Hole.Overlord_Black_Hole_Damage_Interval;
	if(dmg < 2)
		dmg = 2;
	if(dmg_delay < 0.1)
		dmg_delay = 0.1;
	local blackhurt =
	{
		targetname = "black_hurt" + UniqueString(),
		damage = dmg,
		DamageDelay = dmg_delay,
		DamageType = 4,
		DamageRadius = 300.0
	}
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("blacklord" in TankScope))
	{
		local range = TankPowerSetting.Black_Hole.Overlord_Black_Hole_AoE;
		if(range < 150)
			range = 150;
		local props = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("prop_dynamic", blackprop);
		local hurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", blackhurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, props);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(props, "m_Glow.m_bFlashing", 3);
		props.SetOrigin(entity.GetOrigin());
		hurt.SetOrigin(props.GetOrigin());
		NetProps.SetPropEntity(hurt, "m_hOwnerEntity", entity);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, props, hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, props);
		
		props.ValidateScriptScope();
		props.GetScriptScope().blthink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(entity.IsValid() && !IsTankDying(entity))
			{
				foreach(victim in Players.AliveSurvivors())
				{
					if(victim.IsEntityValid() && (victim.GetLocation() - entity.GetOrigin()).Length() < range)
					{
						if(GetDistanceToGround(victim.GetOrigin(), victim) < 15.0)
							victim.SetVelocity(victim.GetVelocity() + (victim.GetLocation() - entity.GetOrigin()) * -0.30);

						if(rand() % 500 < 4 && (victim.GetLocation() - entity.GetOrigin()).Length() < 200)
						{
							local direction = victim.GetLocation() - entity.GetOrigin() + Vector(0, 0, 60);
							local impulse = direction.Scale(800 / direction.Length());
							victim.Push(impulse);
						}
					}
				}
				return 0.03;
			}
			else
			{
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(props, "blthink");
	}
}
::CreateBlackHole <- function(loc)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local blackprop =
	{
		targetname = "ovl_blacklord_throw" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = "0 0 0",
		rendermode = 3,
		glowstate = 3
		glowcolor = Vector(255,255,255),
		glowrange = 0
		model = "models/props_unique/airport/atlas_break_ball.mdl"
	}
	local black_par_a =
	{
		targetname = "blackhole_lord_par" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "gas_explosion_ground_wave",
		start_active = "0"
	}
	local BlackHole = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("prop_dynamic", blackprop);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, BlackHole);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, BlackHole);
	BlackHole.SetOrigin(loc);
	BlackHole.ValidateScriptScope();
	BlackHole.GetScriptScope().PullInterval <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(self.IsValid())
		{
			local ent = null;
			while(ent = Entities.FindByClassname(ent, "player"))
			{
				if(ent.IsValid() && ent.GetZombieType() != 8 && !ent.IsDead() && (ent.GetOrigin() - self.GetOrigin()).Length() < 600 && GetDistanceToGround(ent.GetOrigin(), ent) < 15.0)
					ent.SetVelocity(ent.GetVelocity() + (ent.GetOrigin() - self.GetOrigin()) * -0.30);
			}
			
			return 0.03;
		}
		else
			return 1;
	}
	local s_wave = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", black_par_a);
	s_wave.SetOrigin(loc);
	s_wave.ValidateScriptScope();
	s_wave.GetScriptScope().RefireEffect <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(self.IsValid())
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, s_wave);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.5, null, s_wave);
			return 0.5;
		}
		else
			return 1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(BlackHole, "PullInterval");
	/* AddThinkToEnt */ KirinSTToggle_AddThink(s_wave, "RefireEffect");
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, BlackHole);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, s_wave);
}
::BlackRockTable <- {}
::BlackRockEntity <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindBlackRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in BlackRockTable))
				BlackRockTable[rock] <- rock.GetOrigin();
			else 
				BlackRockTable[rock] = rock.GetOrigin();
		}
	}
	if(BlackRockTable != null)
	{
		foreach(_rock, loc in BlackRockTable)
		{
			if(!_rock.IsValid())
			{
				if(("blacklord" in tank.GetScriptScope()))
				{
					CreateBlackHole(loc);
					delete BlackRockTable[_rock];
					return false;
				}
			}
		}
	}
}
::FindBlackRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		if(NetProps.GetPropEntity(ent, "m_hOwnerEntity") == tank)
			table.append(ent);
	}
	return table;
}
::blackhole_prop <-
{
	classname = "prop_dynamic"
	targetname = "black_hole" + UniqueString()
	solid = 61
	rendermode = 3
	glowstate = 3
	glowrange = 0
	glowcolor = Vector(255, 255, 255)
	model = "models/props_unique/airport/atlas_break_ball.mdl"
	origin = Vector(0, 0, 0)
	angles = Vector(0, 0, 0)
}
/**********************************************************************************************************************/
/*                                           Corrupted/Vomit Tank                                                     */
/**********************************************************************************************************************/
::VomitBomb <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	local VomitExplode =
	{
		targetname = "vomit_bomb" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "boomer_explode",
		start_active = "0"
	}
	if(!IsTankDying(entity) && ("CorruptedTank" in TankScope))
	{
		local pos = (entity.GetOrigin() + VectorFromQAngle(entity.GetAngles(), 1800.0));
		local biobomb = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", VomitExplode);
		biobomb.SetOrigin(entity.GetOrigin() + VectorFromQAngle(entity.GetAngles(), 64.0));
		MoveEntityForward(biobomb, pos, 0.88);
		biobomb.ValidateScriptScope();
		biobomb.GetScriptScope().RefireEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(self.IsValid())
			{
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, self);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.8, null, self);
				foreach(object in Players.All())
				{
					if(object.GetPlayerType() != 8 && object.IsEntityValid() && !object.IsDead() && (object.GetLocation() - self.GetOrigin()).LengthSqr() < 250 * 250)
						object.Vomit();
				}
				EmitSoundOn("BoomerZombie.Detonate", biobomb);
				return 0.5
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(biobomb, "RefireEffect");
	}
}
::VomitRockTable <- {};
::VomitRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindVomitRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in VomitRockTable))
				VomitRockTable[rock] <- rock.GetOrigin();
			else 
				VomitRockTable[rock] = rock.GetOrigin();
		}
	}
	if(VomitRockTable != null)
	{
		foreach(_rock, loc in VomitRockTable)
		{
			if(!_rock.IsValid())
			{
				DheadVomitBomb(loc);
				delete VomitRockTable[_rock];
				return false;
			}
		}
	}
}
//--------------------------------------------------------Overlord-----------------------------------------------------------
::VomitOverlord <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("boomlord" in TankScope))
	{
		local ovlprop =
		{
			classname = "prop_dynamic"
			targetname = "ovl_boomlord_prop" + UniqueString()
			solid = 61
			rendermode = 3
			model = "models/props_debris/concrete_chunk01a.mdl"
			origin = Vector(0, 0, 0)
			angles = Vector(0, 0, 0)
			renderamt = "0"
		}
		local VomitExplode =
		{
			classname = "info_particle_system",
			targetname = "ovl_boom_bomb" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "boomer_explode",
			start_active = "0"
		}
		local pos = entity.GetOrigin() + Vector(0,0,10);
		local angtable = [0, 45];
		local _ang = angtable[RandomInt(0, 1)];
		for(local i = 0; i < 4; i++)
		{
			local ovlboom = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ovlprop);
			ovlboom.SetOrigin(pos + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 1600.0));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, ovlboom);
			_ang += 90;
			local bomb = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(VomitExplode);
			bomb.SetOrigin(ovlboom.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, ovlboom, bomb);
			ovlboom.ValidateScriptScope();
			ovlboom.GetScriptScope();
			ovlboom.GetScriptScope().IntervalThink <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(self.IsValid())
				{
					EmitSoundOn("BoomerZombie.Detonate", bomb);
					foreach(victim in Players.All())
					{
						if(victim.IsEntityValid() && victim.GetPlayerType() != 8 && victim.GetPlayerType() != 2 && (victim.GetLocation() - self.GetOrigin()).Length() < 250)
							victim.Vomit();
					}
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, bomb);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.4, null, bomb);
					return 0.5;
				}
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(ovlboom, "IntervalThink");
			MoveEntityForward(ovlboom, pos, 1.4);
		}
	}
	else
		return false;
}
::SpawnBoomerOverlord <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;

	local TankScope = entity.GetScriptScope();
	local boomspawner =
	{
		classname = "info_zombie_spawn"
		population = "boomer"
		offer_tank = 0
		targetname = "ovl_boom_spawner" + UniqueString()
	}
	if(!IsTankDying(entity) && ("boomlord" in TankScope))
	{
		local position = entity.GetOrigin();
		local bspawner = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(boomspawner);
		bspawner.ConnectOutput("OnSpawnBoomer", "SetBoomerMinion");
		bspawner.SetOrigin(position);
		bspawner.ValidateScriptScope();
		bspawner.GetScriptScope().SetBoomerMinion <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			foreach(boomer in Objects.OfClassnameWithin("player", bspawner.GetOrigin(), 140.0))
			{
				if(boomer.IsEntityValid() && boomer.GetPlayerType() == 2)
				{
					local base_boom = boomer.GetBaseEntity();
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_boom, "m_Glow.m_glowColorOverride", RGBtoINT(178,102,255));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_boom, "m_Glow.m_nGlowRange", 9999);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_boom, "m_Glow.m_iGlowType", 3);
					boomer.SetMaxHealth(TankPowerSetting.Boomer.Overlord_Boomer_Minion_Health.tointeger());
					boomer.SetHealth(TankPowerSetting.Boomer.Overlord_Boomer_Minion_Health.tointeger());
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_boom, "m_flLaggedMovementValue", 1.45);
				}
			}
		}
		for(local i = 0; i < 2; i++)
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SpawnZombie", "", 0, null, bspawner);
		
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, bspawner);
	}
}
::FindVomitRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank)
			table.append(ent);
	}
	return table;
}
/******************************************************************************************************************/
/*                                           Swift/Shift Tank                                                     */
/******************************************************************************************************************/
::SwiftImpact <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;
	local SwiftProp =
	{
		targetname = "hyperdrive_par" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "charger_wall_impact_b",
		start_active = "0"
	}
	local TankScope = entity.GetScriptScope();
	local ImpactProp = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", SwiftProp);
	ImpactProp.SetOrigin(entity.GetOrigin() + Vector(0,0,24));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, entity, ImpactProp);
	ImpactProp.ValidateScriptScope();
	ImpactProp.GetScriptScope().StartEffect <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!IsTankDying(entity))
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, ImpactProp);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.4, null, ImpactProp);
		}
		else
		{
			self.Kill();
			return 1;
		}
		return 0.5;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(ImpactProp, "StartEffect");
}
::Hyperdrive <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && !("SwiftTank" in TankScope))
	{
		local pos = entity.GetOrigin();
		local lightning_par = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(LightningEffect);
		lightning_par.SetOrigin(pos);
		EmitSoundOn("ambient.electrical_zap_1", lightning_par);
		entity.SetOrigin(Players.RandomAliveSurvivor().GetLocation() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, lightning_par);
	}
}
//--------------------------------------------------Overlord-----------------------------------------------------------
::ShiftToward <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(("ArcanaTank" in TankScope) && TankScope.ArcanaTank != "Hermit")
		return false;

	local effname = ["storm_lightning_01", "storm_lightning_02"];
	local _thunder =
	{
		targetname = "ovl_shift_teleport" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = effname[RandomInt(0, 1)],
		start_active = "0",
		cpoint1 = ""
	}
	if(!IsTankDying(entity) && GetDistanceToGround(entity.GetOrigin(), entity) <= 15.0)
	{
		local target = Players.RandomAliveSurvivor();
		if(target == null)
			return false;
		local target_pos = target.GetLocation();
		if((entity.GetOrigin() - target_pos).Length() > 300)
		{
			local dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {targetname = "ovl_shif_tow" + UniqueString()});
			NetProps.SetPropEntity(dummy, "m_hOwnerEntity", entity);
			local StringName = "ovl_shift_tele_tw" + UniqueString();
			_thunder.cpoint1 = StringName;
			local part_a = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", {targetname = StringName, spawnflags = 0});
			local part_b = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", _thunder);
			dummy.SetOrigin(entity.GetOrigin() + Vector(0,0,10));
			part_a.SetOrigin(dummy.GetOrigin());
			part_b.SetOrigin(part_a.GetOrigin() + Vector(0,0,1200));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, dummy, part_a);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, dummy, part_b);
			dummy.ValidateScriptScope();
			dummy.GetScriptScope().PartThink <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(self.IsValid())
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, part_b);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.1, null, part_b);
					return 0.15;
				}
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "PartThink");
			MoveEntityForward(dummy, target_pos, 0.14);
		}
		else
			TeleportToSomeone(entity);
	}
}
::TeleportToSomeone <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(("ArcanaTank" in TankScope) && TankScope.ArcanaTank != "Hermit")
		return false;

	local effname = ["storm_lightning_01", "storm_lightning_02"];
	local _thunder =
	{
		classname = "info_particle_system",
		targetname = "ovl_shift_teleport" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = effname[RandomInt(0, 1)],
		start_active = "1",
		cpoint1 = ""
	}
	local Chance = TankPowerSetting.Swift.Overlord_Attack_Teleport_Chance;
	if(!IsTankDying(entity) && !IsTankUsingThrow(entity) && GetDistanceToGround(entity.GetOrigin(), entity) <= 15.0)
	{
		local StringTarget = "ovl_shift_tele" + UniqueString();
		local dummy_target = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", { targetname = StringTarget, spawnflags = 0});
		dummy_target.SetOrigin(entity.GetOrigin());
		_thunder.cpoint1 = StringTarget;
		local prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_thunder);
		prop.SetOrigin(dummy_target.GetOrigin() + Vector(0,0,1200));
		EmitSoundOn("ambient/weather/thunderstorm/lightning_strike_2.wav", dummy_target);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, prop);
		local target = Players.RandomAliveSurvivor();
		if(target == null)
			return false;
		local base_target = target.GetBaseEntity();
		entity.SetOrigin(target.GetLocation() + Vector(RandomInt(-80,80), RandomInt(-80,80), 0));
		EmitSoundOn("ambient/weather/thunderstorm/lightning_strike_3.wav", dummy_target);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, dummy_target);
		CreateSparkCircle(entity, 15, 24, 180.0);
		if(RandomInt(0, 100) > Chance)
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.8, false, TeleportToSomeone, entity);
	}
}
::LastTime <- array(33, 0.0);
if(!Entities.FindByName(null, "stuck_think"))
{
	local _timer = SpawnEntityFromTable("logic_script", {targetname = "stuck_think"});
	_timer.ValidateScriptScope();
	_timer.GetScriptScope()["UnStuck_Think"] <- function()
	{
		local _entity, _radius, last_vec, idx;
		while(_entity = Entities.FindByClassname(_entity, "player"))
		{
			if(_entity.GetZombieType() == 8 && !IsTankDying(_entity) && !_entity.IsDead() && (("flashtank" in _entity.GetScriptScope()) || ("ShiftTank" in _entity.GetScriptScope() || ("ArcanaTank" in _entity.GetScriptScope() && _entity.GetScriptScope().ArcanaTank == "Hermit"))))
			{
				if(NetProps.GetPropInt(_entity, "m_StuckLast") > 0 && LastTime[_entity.GetEntityIndex()] + 1.0 < Time())
				{
					local new_vec = Players.RandomAliveSurvivor().GetLocation() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0);
					local lightning_par = g_ModeScript.CreateSingleSimpleEntityFromTable(LightningEffect);
					lightning_par.SetOrigin(_entity.GetOrigin());
					EmitSoundOn("ambient.electrical_zap_1", lightning_par);
					DoEntFire("!self", "Kill", "", 1.5, null, lightning_par);
					LastTime[_entity.GetEntityIndex()] = Time();
					_entity.SetOrigin(new_vec + Vector(0, 0, 5));
				}
			}
		}
		DoEntFire("!self", "CallScriptFunction", "UnStuck_Think", 1.5, self, self);
	}
	DoEntFire("!self", "CallScriptFunction", "UnStuck_Think", 1.5, _timer, _timer);
}
::LightningEffect <-
{
	classname = "info_particle_system",
	targetname = "hyperdrive_par" + UniqueString(),
	origin = Vector(0, 0, 0),
	angles = Vector(0,0,0),
	effect_name = "electrical_arc_01_system",
	start_active = "1"
}
/************************************************************************************************************/
/*                                           Shield Tank                                                    */
/************************************************************************************************************/
::LetMeProtectYou <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = table.tank;
	local shield = null;

	if(table.prop.IsValid())
		shield = table.prop;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("shieldlord" in TankScope))
	{
		foreach(special in Players.Infected())
		{
			if(special.IsEntityValid() && special.GetPlayerType() != 8 && special.IsAlive() && (special.GetLocation() - entity.GetOrigin()).Length() <= 1300)
			{
				local _special = special.GetBaseEntity();
				local EntScope = special.GetScriptScope();
				if(!("ovlprotect" in EntScope) && !("IsChamp" in EntScope))
					EntScope.ovlprotect <- true;

				if(("ovlprotect" in EntScope))
				{
					if(GetGlowColor(_special) != 6730495)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_glowColorOverride", RGBtoINT(255, 178, 102));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_nGlowRange", 8000);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_iGlowType", 2);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_bFlashing", 2);
					}
				}
			}
			else if(special.IsEntityValid() && special.GetPlayerType() != 8 && special.IsAlive() && (special.GetLocation() - entity.GetOrigin()).Length() > 1300)
			{
				local _special = special.GetBaseEntity();

				if(("ovlprotect" in special.GetScriptScope()))
					delete special.GetScriptScope().ovlprotect;

				if(GetGlowColor(_special) == 6730495)
				{
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_iGlowType", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_bFlashing", 0);
				}
			}
		}
	}
	if(!IsTankDying(entity) && ("shieldlord" in TankScope) && TankScope.ShieldOvl <= 0 && shield != null && shield.IsValid())
	{
		shield.Kill();
		EmitSoundOn("Glass.Break", entity);
	}
}
//----------------------------------------------Overlord-----------------------------------------------------
::ActivateShield <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local TankScope = entity.GetScriptScope();
	local shield_point = TankPowerSetting.Shield.Shield_Point;
	if(shield_point < 5)
		shield_point = 5;
	if(!IsTankDying(entity) && !("IsFortress" in TankScope))
	{
		entity.ValidateScriptScope();
		local TankShield = entity.GetScriptScope();
		TankShield.Shield <- shield_point;
		TankShield.shielddown <- false;
		entity.Extinguish();
		local pos = entity.GetOrigin();
		local ShieldProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Shield_prop);
		ShieldProp.SetOrigin(pos + Vector(0, 0, -120));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "150", 0, null, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, ShieldProp, ShieldProp);
	}
	if(!IsTankDying(entity) && ("IsFortress" in TankScope))
	{
		local pos = entity.GetOrigin();
		local ShieldProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Shield_prop);
		ShieldProp.SetOrigin(pos + Vector(0, 0, -120));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "150", 0, null, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, ShieldProp, ShieldProp);
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, true, RemoveFortressShield, entity);
	}
}
::DeactivateShield <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("Shield" in TankScope) && TankScope.Shield <= 0)
	{
		local shield_ent = null;
		while(shield_ent = Entities.FindByClassname(shield_ent, "prop_dynamic"))
		{
			if(shield_ent && shield_ent.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && shield_ent.GetMoveParent() == entity)
				shield_ent.Kill();
				EmitSoundOn("Glass.Break", entity);
		}
		if("shielddown" in TankScope && !TankScope.shielddown)
			TankScope.shielddown <- true;
		local cooldown = TankPowerSetting.Shield.Shield_Cooldown;
		if(cooldown < 1)
			cooldown = 1;
		if(!IsTankDying(entity))
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(cooldown, false, ActivateShield, entity);
	}
}
::RemoveFortressShield <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return false;

	local TankScope = entity.GetScriptScope();
	if(("IsFortress" in TankScope) && IsTankDying(entity))
	{
		local shield_ent = null;
		while(shield_ent = Entities.FindByClassname(shield_ent, "prop_dynamic"))
		{
			if(shield_ent && shield_ent.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && shield_ent.GetMoveParent() == entity)
				shield_ent.Kill();
		}
		return false;
	}
}
::Shield_prop <-
{
	classname = "prop_dynamic"
	targetname = "tank_shield" + UniqueString()
	solid = 61
	rendermode = 3
	glowstate = 3
	glowrange = 0
	glowcolor = Vector(32, 32, 32)
	model = "models/props_unique/airport/atlas_break_ball.mdl"
	origin = Vector(0, 0, 0)
	angles = Vector(0, 0, 0)
}
/********************************************************************************************************************/
/*                                           General/Spawner Tank                                                   */
/********************************************************************************************************************/
::CommandInfected <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		foreach(_inf in Objects.OfClassnameWithin("infected", entity.GetOrigin(), 1300.0))
		{
			local target = Utils.GetRandValueFromArray(Players.Survivors());
			if(_inf && target != null)
				_inf.BotAttack(target);
		}
	}
}
::SpawnMinions <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;

	if(!IsTankDying(entity))
	{
		local TankScope = entity.GetScriptScope();
		local RandomSI = [1, 2 , 3, 4, 5, 6];
		for(local i = 0; i < 8; i++)
		{
			local sm_cloud = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(SmokeParticle);
			sm_cloud.SetOrigin(entity.GetOrigin() +  Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 9, null, sm_cloud);
		}
		if(!("GeneralTank" in TankScope))
		{
			for(local j = 0; j < RandomInt(1, 2); j++)
			{
				ZSpawn({ type = RandomSI[RandomInt(0, RandomSI.len() - 1)], pos = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0)})
			}
		}
		if(("GeneralTank" in TankScope))
		{
			for(local j = 0; j < 6; j++)
			{
				ZSpawn({ type = RandomSI[RandomInt(0, RandomSI.len() - 1)], pos = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0)})
			}
		}
		foreach(_si in Players.Infected())
		{
			if(_si.GetPlayerType() != 8 && (_si.GetLocation() - entity.GetOrigin()).Length() > 400)
				_si.SetLocation(entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0));
		}
	}
	else
	{
		DirectorScript.GetDirectorOptions().MaxSpecials = 2;
		DirectorScript.GetDirectorOptions().DominatorLimit = 2;
		return false;
	}
}
//-----------------------------------------------Overlord----------------------------------------------------
::MinionLimit <- {};
::SpawnOvlMinion <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;
	
	local effect =
	{
		targetname = "smoke_par" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0"
		effect_name = "smoker_smokecloud_cheap",
		start_active = "1"
	}
	ZSpawn({type = 10, pos = entity.GetOrigin()});
	local VLibEnt = Utils.GetEntityOrPlayer(entity);
	local loc = null;
	local MaxSI = DirectorScript.GetDirectorOptions().MaxSpecials;
	if(MaxSI < 6)
		MaxSI = 6;
	local MinionSpawn = RandomInt(6, MaxSI);
	local CMin = MinionLimit.len();
	if(CMin < MinionSpawn)
	{
		local MaxSpawn = MinionSpawn - CMin;
		for(local spawned = 0; spawned < MaxSpawn; ++spawned)
		{
			local clouds = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", effect);
			loc = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80),0);
			clouds.SetOrigin(loc);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.0, null, clouds);
			ZSpawn({ type = RandomInt(1, 6), pos = loc});
		}
	}
	foreach(special in Players.Infected())
	{
		loc = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80),0);
		if(!special.IsEntityValid() || special.IsDead() || special.GetPlayerType() == 8)
			continue;
			
		if((special.GetLocation() - VLibEnt.GetLocation()).Length() > 400)
			special.SetLocation(loc);
		special.GetBaseEntity().ValidateScriptScope();
		if((special.GetLocation() - VLibEnt.GetLocation()).Length() <= 400 && !("SpwOvlMinion" in special.GetScriptScope()))
		{
			special.GetScriptScope().SpwOvlMinion <- KirinSTToggle_ScopeValue(special.GetScriptScope(), "SpwOvlMinion", true);
			local bsi = special.GetBaseEntity();
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsi, "m_Glow.m_glowColorOverride", RGBtoINT(190, 190, 190));
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsi, "m_Glow.m_iGlowType", 2);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsi, "m_Glow.m_bFlashing", 2);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsi, "m_Glow.m_nGlowRange", 8000);
			if(!(bsi.GetEntityIndex() in MinionLimit))
				MinionLimit[bsi.GetEntityIndex()] <- bsi;
		}
	}
	local riot_spawner = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("commentary_zombie_spawner", { targetname = "riot_spwn_ovl", origin = Vector(9999, 9999, 9999) });
	for(local i = 0; i < RandomInt(8, 11); ++i)
	{
		loc = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80),0);
		riot_spawner.SetOrigin(loc);
		/* EntFire */ KirinSTToggle_EntFire("riot_spwn_ovl", "SpawnZombie", "common_male_riot");
	}
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.5, null, riot_spawner);
}
::SpawnOvlDirector <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local DirecScript = DirectorScript.GetDirectorOptions();
	if(!entity.IsValid() || IsTankDying(entity))
	{
		DirecScript.cm_AggressiveSpecials = false;
		DirecScript.BoomerLimit = 1;
		DirecScript.ChargerLimit = 1;
		DirecScript.HunterLimit = 1;
		DirecScript.JockeyLimit = 1;
		DirecScript.SmokerLimit = 1;
		DirecScript.SpitterLimit = 1;
		DirecScript.MaxSpecials = 2;
		DirecScript.DominatorLimit = 2;
		MinionLimit.clear();
		return false;
	}
	else
	{
		if("cm_AggressiveSpecials" in DirecScript)
			DirecScript.cm_AggressiveSpecials = true;
		else if(!("cm_AggressiveSpecials" in DirecScript))
			DirecScript.cm_AggressiveSpecials <- true;
		
		if("BoomerLimit" in DirecScript)
			DirecScript.BoomerLimit = 3;
		else if(!("BoomerLimit" in DirecScript))
			DirecScript.BoomerLimit <- 3;
			
		if("ChargerLimit" in DirecScript)
			DirecScript.ChargerLimit = 3;
		else if(!("ChargerLimit" in DirecScript))
			DirecScript.ChargerLimit <- 3;
		
		if("HunterLimit" in DirecScript)
			DirecScript.HunterLimit = 3;
		else if(!("HunterLimit" in DirecScript))
			DirecScript.HunterLimit <- 3;
		
		if("JockeyLimit" in DirecScript)
			DirecScript.JockeyLimit = 3;
		else if(!("JockeyLimit" in DirecScript))
			DirecScript.JockeyLimit <- 3;
		
		if("SmokerLimit" in DirecScript)
			DirecScript.SmokerLimit = 3;
		else if(!("SmokerLimit" in DirecScript))
			DirecScript.SmokerLimit <- 3;
		
		if("SpitterLimit" in DirecScript)
			DirecScript.SpitterLimit = 3;
		else if(!("SpitterLimit" in DirecScript))
			DirecScript.SpitterLimit <- 3;
		
		if("MaxSpecials" in DirecScript)
			DirecScript.MaxSpecials = 12;
		else if(!("MaxSpecials" in DirecScript))
			DirecScript.MaxSpecials <- 12;
		
		if("DominatorLimit" in DirecScript)
			DirecScript.DominatorLimit = 3;
		else if(!("DominatorLimit" in DirecScript))
			DirecScript.DominatorLimit <- 3;
	}
}
::SmokeParticle <-
{
	classname = "info_particle_system",
	targetname = "smoke_par" + UniqueString(),
	origin = Vector(0,0,0),
	angles = Vector(0,0,0),
	effect_name = "smoker_smokecloud_cheap",
	start_active = "1"
}
/************************************************************************************************************/
/*                                           Injury Tank                                                    */
/************************************************************************************************************/
::FogEffect <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	
	if(!IsTankDying(entity))
	{
		local InfectiousFog =
		{
			classname = "info_particle_system",
			targetname = "infect_fog" + UniqueString(),
			origin = Vector(9999, 9999, 9999),
			angles = Vector(0,0,0),
			effect_name = "aircraft_destroy_engineSmoke1",
			start_active = "1"
		}
		local pos = entity.GetOrigin();
		local inf_fog = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(InfectiousFog);
		inf_fog.SetAngles(QAngle(RandomInt(-180,180),RandomInt(-180,180),0));
		inf_fog.SetOrigin(pos);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, entity, inf_fog);
		local end_dis = 400;
		local start_dis = 200 ;
		local vecOrigin, vecDirection, dist, dir;
		local vecStartOrigin = entity.GetOrigin();
		local d_dist = (end_dis - start_dis) / 6;
		local ang_del = 2 * PI / 5;
		local ang_rotate = 0;
		for(dist = start_dis; dist < end_dis; dist += d_dist)
		{
			for(dir = 0; dir < 2 * PI; dir += ang_del)
			{
				vecDirection = Vector(cos(dir + ang_rotate), sin(dir + ang_rotate), 0);
				if ((vecStartOrigin + vecDirection).LengthSqr() >= dist * dist - 10)
				{
					vecOrigin = vecStartOrigin + vecDirection * dist;
					local _fog = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(InfectiousFog);
					_fog.SetOrigin(vecOrigin);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, entity, _fog);
				}
			}
			ang_rotate += 0.0872664;
		}
	}
}
::CreateInfectFog <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local range = 300;
	local fdmg = TankPowerSetting.Injury.Black_Fog_Damage;
	if(fdmg < 1)
		fdmg = 1;
	if(!IsTankDying(entity))
	{
		foreach(surv in Players.Survivors())
		{
			if((surv.GetLocation() - entity.GetOrigin()).Length() < 400)
			{
				local ent = surv.GetBaseEntity();
				local health = ent.GetHealth();
				local temp_health = ent.GetHealthBuffer();
				if(health > fdmg)
				{
					ent.SetHealth(health - fdmg);
					if(temp_health < ent.GetMaxHealth())
						ent.SetHealthBuffer(temp_health + fdmg);
				}
				else if(health < fdmg && health > 0)
				{
					ent.SetHealth(1);
					ent.SetHealthBuffer(temp_health + health);
				}
			}
		}
	}
}
::InfectiousArea <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity = null || !entity.IsValid())
		return;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("InfectTank" in TankScope))
	{
		local dmg = TankPowerSetting.Injury.Red_Fog_Damage;
		local dmg_delay = TankPowerSetting.Injury.Red_Fog_Damage_Interval;
		local cooldown = TankPowerSetting.Injury.Red_Fog_Interval;
		if(cooldown <= 5)
			cooldown = 5;
		if(dmg < 1)
			dmg = 1;
		if(dmg_delay < 0.1)
			dmg_delay = 0.1;
		local fire =
		{
			targetname = "storm_eff" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			effect_name = "aircraft_destroy_fb_smoke1",
			start_active = "1"
		}
		local InfFogHurt =
		{
			targetname = "inf_hurt" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			damage = dmg,
			DamageDelay = dmg_delay,
			DamageType = 265216,
			DamageRadius = 300.0
		}
		local inf_phurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", InfFogHurt);
		local fire_p = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", fire);
		fire_p.SetAngles(QAngle(RandomInt(-360,360),RandomInt(-360,360), RandomInt(-360,360)));
		fire_p.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-120,120), RandomInt(-120,120), 0));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.5, null, fire_p);
		inf_phurt.SetOrigin(fire_p.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, inf_phurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOff", "", 10.4, null, inf_phurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.5, null, inf_phurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.5, null, inf_phurt);
		local chance = TankPowerSetting.Injury.Red_Fog_Infected_Health_Chance.tointeger();
		inf_phurt.ValidateScriptScope();
		inf_phurt.GetScriptScope().InfectChance <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(self.IsValid())
			{
				foreach(object in Objects.AroundRadius(inf_phurt.GetOrigin(), 400.0))
				{
					if(!object.IsEntityValid())
						continue;
					
					if(object.GetClassname() == "player" && object.GetPlayerType() == 9 && RandomInt(0, 99) < chance)
					{
						local chealth = object.GetRawHealth();
						local bhealth = object.GetHealthBuffer();
						if(chealth > 1)
						{
							object.DecreaseHealth(chealth);
							if(bhealth + chealth < object.GetMaxHealth())
								object.SetHealthBuffer(chealth);
							else
								object.SetHealthBuffer(object.GetMaxHealth());
						}
					}
				}
				return dmg_delay;
			}
			else
				return 1;
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(inf_phurt, "InfectChance");
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(cooldown, false, InfectiousArea, entity);
	}
}
/*****************************************************************************************************************/
/*                                           Nuke/Explosive Tank                                                 */
/*****************************************************************************************************************/
::EXTankLimit <- 0;
::ExplodeEffect <-
{
	classname = "info_particle_system",
	targetname = "explode_eff" + UniqueString(),
	origin = Vector(0, 0, 0),
	angles = Vector(0,0,0),
	effect_name = "weapon_grenade_explosion",
	start_active = "1"
}
::explosionHurt <-
{
	classname = "point_hurt",
	targetname = "hurt_you" + UniqueString(),
	origin = Vector(0,0,0),
	angles = QAngle(0,0,0),
	damage = 2,
	DamageType = 64,
	DamageRadius = 150.0
}
::MeguminExplosion <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		if(EXTankLimit > 0)
			EXTankLimit = 0;
		return false;
	}
	local dmg = TankPowerSetting.Explosive.Explosion_Damage;
	if(dmg < 1)
		dmg = 1;
	local hurt =
	{
		classname = "point_hurt",
		targetname = "hurt_you" + UniqueString(),
		origin = Vector(0,0,0),
		angles = QAngle(0,0,0),
		damage = dmg,
		DamageType = 64,
		DamageRadius = 150.0
	}
	if(!IsTankDying(entity))
	{
		local end_dis = 500;
		local start_dis = 100;
		local vecOrigin, vecDirection, dist, dir;
		local vecStartOrigin = entity.GetOrigin();
		local d_dist = (end_dis - start_dis) / 8;
		local ang_del = 2 * PI / 8;
		local ang_rotate = 0;
		for(dist = start_dis; dist < end_dis; dist += d_dist)
		{
			for(dir = 0; dir < 2 * PI; dir += ang_del)
			{
				vecDirection = Vector(cos(dir + ang_rotate), sin(dir + ang_rotate), 0);
				if ((vecStartOrigin + vecDirection).LengthSqr() >= dist * dist - 10)
				{
					vecOrigin = vecStartOrigin + vecDirection * dist;
					local explosion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ExplodeEffect);
					explosion.SetOrigin(SetPositionToGround(vecOrigin, explosion));
					local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(hurt);
					p_hurt.SetOrigin(explosion.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, explosion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, p_hurt);
				}
			}
			ang_rotate += 0.0872665;
		}
		EmitSoundOn("BaseGrenade.Explode", entity);
	}
}
::MeguminExplosions <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		if(EXTankLimit > 0)
			EXTankLimit = 0;
		return false;
	}
	local TankScope = entity.GetScriptScope();
	local dmg = TankPowerSetting.Explosive.Nuke_Explosion_Damage;
	local aoe = TankPowerSetting.Explosive.Nuke_Explosion_AoE;
	if(dmg < 1)
		dmg = 1;
	if(aoe < 200)
		aoe = 200;
	if(!IsTankDying(entity) && (("NukeTank" in TankScope) || ("dheadtank" in TankScope)))
	{
		local shockwave =
		{
			classname = "info_particle_system",
			targetname = "explode_eff" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "explosion_huge_d",
			start_active = "1"
		}
		local NukeEff = clone ExplodeEffect;
		NukeEff["effect_name"] = "explosion_huge";
		local _hurt = clone explosionHurt;
		_hurt.damage = dmg;
		_hurt.DamageRadius = aoe;
		local explosion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(NukeEff);
		local shock_wave = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(shockwave);
		local _ang = 45;
		for(local i = 0; i < 3; i++)
		{
			local nuke_ex = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(NukeEff);
			local nuke_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_hurt);
			local pos = entity.GetOrigin() + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 280.0);
			nuke_ex.SetOrigin(SetPositionToGround(pos, nuke_ex));
			nuke_hurt.SetOrigin(nuke_ex.GetOrigin());
			_ang += 90;
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, nuke_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.3, null, explosion);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, nuke_hurt);
			foreach(object in GetNearbySurvivors(nuke_ex, aoe))
			{
				if(object != null && object.IsValid())
				{
					local direction = object.GetOrigin() - nuke_ex.GetOrigin() + Vector(0, 0, 60);
					local impulse = direction.Scale(750 / direction.Length());
					object.ApplyAbsVelocityImpulse(impulse);
				}
			}
		}
		explosion.SetOrigin(SetPositionToGround(entity.GetOrigin(), explosion));
		shock_wave.SetOrigin(explosion.GetOrigin());
		local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_hurt);
		p_hurt.SetOrigin(explosion.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.3, null, explosion);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, shock_wave);
		EmitSoundOn("explode_1", entity);
	}
}
::NukeTankRockTable <- {};
::ExplosiveRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!tank.IsValid())
		return false;

	foreach(rock in FindExplosiveRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in NukeTankRockTable))
				NukeTankRockTable[rock] <- rock.GetOrigin();
			else 
				NukeTankRockTable[rock] = rock.GetOrigin();
		}
	}
	if(NukeTankRockTable != null)
	{
		foreach(_rock, loc in NukeTankRockTable)
		{
			if(!_rock.IsValid())
			{
				if(("NukeTank" in tank.GetScriptScope()))
					ExplosiveDetonate(loc);
				else if(("Exsive" in tank.GetScriptScope()))
					ExplosiveDetonateOvl(loc);

				delete NukeTankRockTable[_rock];
				return false;
			}
		}
	}
}
::FindExplosiveRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank)
			table.append(ent);
	}
	return table;
}
::ExplosiveDetonate <- function(location)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local cloneprop =
	{
		classname = "info_particle_system",
		targetname = "vomit_dhead" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "missile_hit1",
		start_active = "1"
	}
	local _hurt = clone explosionHurt;
	_hurt["damage"] = TankPowerSetting.Explosive.Nuke_Rock_Explosion_Damage;
	_hurt["DamageRadius"] = TankPowerSetting.Explosive.Nuke_Rock_Explosion_AoE;
	local xrock = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(cloneprop);
	xrock.SetOrigin(location);
	local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_hurt);
	p_hurt.SetOrigin(xrock.GetOrigin());
	EmitSoundOn("BaseGrenade.Explode", xrock);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, xrock);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
}
::ExplosiveDetonateOvl <- function(location)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local cloneprop =
	{
		targetname = "ovl_exsive_deto" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = "0 0 0",
		effect_name = "explosion_huge",
		start_active = "1"
	}
	local explosionHurt =
	{
		targetname = "hurt_you" + UniqueString(),
		origin = Vector(0,0,0),
		angles = "0 0 0",
		damage = TankPowerSetting.Explosive.Overlord_Rock_Explosion_Damage,
		DamageType = 64,
		DamageRadius = 600.0
	}
	local xrock = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", cloneprop);
	xrock.SetOrigin(location);
	local p_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", explosionHurt);
	p_hurt.SetOrigin(xrock.GetOrigin());
	EmitSoundOn("BaseGrenade.Explode", xrock);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3.5, null, xrock);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
}
//-----------------------------------------------------------Overlord---------------------------------------------
::SelfBomb <- null;
::ExplodeDetonator <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid() || IsTankDying(entity))
	{
		if(SelfBomb != null && SelfBomb.IsValid())
			SelfBomb.Kill();

		return;
	}
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("Exsive" in TankScope))
	{
		if(SelfBomb == null)
			SelfBomb <- /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_explosion", exploder);
		else
		{
			SelfBomb.SetOrigin(entity.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Explode", "", 0, null, SelfBomb);
		}
	}
}
::exploder <-
{
	targetname = "exsive_ovl_detonator" + UniqueString(),
	fireballsprite = "sprites/zerogxplode.spr"
	iRadiusOverride = 220
	ignoredClass = 0
	iMagnitude = TankPowerSetting.Explosive.Overlord_Explosion_Damage
	rendermode = 5
	spawnflags = 2 | 64 
	origin = "0 0 0"
}
::ExplosivePath <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local Vec = -100;
	local pos = (entity.GetOrigin() + VectorFromQAngle(entity.GetAngles(), 1800.0));
	local dmg = TankPowerSetting.Explosive.Overlord_Moving_Explosion_Damage;
	if(dmg < 1)
		dmg = 1;
	local PathDeto = clone exploder;
	PathDeto.iRadiusOverride = 250;
	PathDeto.iMagnitude = dmg;
	if(!IsTankDying(entity))
	{
		for(local i = 0; i < 3; i++)
		{
			local ex_ball = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_explosion", PathDeto);
			ex_ball.SetOrigin((entity.GetOrigin() + Vector(0, 0, 14)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,Vec,0), 200.0));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, ex_ball);
			ex_ball.ValidateScriptScope();
			Vec += 100;
			ex_ball.GetScriptScope().ExplodeInt <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(self.IsValid())
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Explode", "", 0, null, self);
					return 0.5;
				}
				else
					return 1;
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(ex_ball, "ExplodeInt");
			MoveEntityForward(ex_ball, pos, 2.0);
		}
	}
	else
		return false;
}
/************************************************************************************************************/
/*                                           Earthquake Tank                                                */
/************************************************************************************************************/
::EQRing <- 0;
::EQTankLimit <- 0;
::EQEffect <-
{
	classname = "info_particle_system",
	targetname = "quake_eff" + UniqueString(),
	origin = Vector(0, 0, 0),
	angles = Vector(0,0,0),
	effect_name = "tank_rock_throw_impact",
	start_active = "1"
}
::quakehurt <-
{
	classname = "point_hurt",
	targetname = "hurt_you" + UniqueString(),
	origin = Vector(0,0,0),
	angles = QAngle(0,0,0),
	damage = 2,
	DamageType = 33554432,
	DamageRadius = 120.0
}
::EarthShake <-
{
	classname = "env_shake",
	amplitude = 10,
	duration = 4,
	frequency = 45,
	radius = 9000.0,
	targetname = "shaketheearth" + UniqueString(),
	origin = Vector(0,0,0),
	angles = QAngle(0, 0, 0)
}
::RuptureEffect <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
	{
		if(EQTankLimit > 0)
			EQTankLimit = 0;
		return;
	}
	local clone_eff = clone EQEffect;
	clone_eff["effect_name"] = "tank_ground_pound";
	clone_eff.start_active = "0";
	local TankScope = entity.GetScriptScope();
	local effect = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_eff);
	effect.SetOrigin(entity.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, effect);
	effect.ValidateScriptScope();
	effect.GetScriptScope().RefireEffect <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!IsTankDying(entity))
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, effect);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, effect);
			return 0.3;
		}
		else
		{
			if(self.IsValid())
				self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(effect, "RefireEffect");
}
::DisruptionWorld <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		if(EQTankLimit > 0)
			EQTankLimit = 0;
		return false;
	}

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("RuptureTank" in TankScope))
	{
		local Vec = -100;
		local clone_eff = clone EffectTemplate;
		clone_eff["effect_name"] = "tank_ground_pound";
		clone_eff.start_active = "0";
		clone_eff.targetname = "phase01_";
		delete clone_eff.cpoint1;
		local phurt = clone HurtTemplate;
		phurt.damage = 4;
		phurt.DamageType = 33554432;
		phurt.DamageRadius = 130;
		phurt.DamageDelay <- 0.7;
		for(local i = 0; i < 4; i++)
		{
			local par = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", clone_eff);
			local hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", phurt);
			par.SetOrigin((entity.GetOrigin() + Vector(0, 0, 5)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,Vec,0), 200.0));
			hurt.SetOrigin(par.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, par, hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, hurt);
			Vec += 75;
			par.ValidateScriptScope();
			par.GetScriptScope().RefireEffect <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(self.IsValid())
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, par);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.5, null, par);
					EmitSoundOn("HulkZombie.ThrownProjectileHit", entity);
					local ent = null;
					while(ent = Entities.FindByClassnameWithin(ent, "player", self.GetOrigin(), 130.0))
					{
						if(!ent.IsValid() || !ent.IsSurvivor())
							continue;
						
						if(ent.IsSurvivor() && !ent.IsIncapacitated())
							ent.Stagger(self.GetOrigin());
					}
					return 0.7;
				}
			}
			local pos = (entity.GetOrigin() + VectorFromQAngle(entity.GetAngles() + QAngle(0,RandomInt(-90, 90),0), 1500.0));
			MoveEntityForward(par, pos, 1);
			/* AddThinkToEnt */ KirinSTToggle_AddThink(par, "RefireEffect");
		}
	}
}
::EarthquakeEffectInner <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
	{
		if(EQTankLimit > 0)
			EQTankLimit = 0;
		return false;
	}

	if(!IsTankDying(entity))
	{
		local dmg = TankPowerSetting.Earthquake.Earthquake_Damage;
		if(dmg < 1)
			dmg = 1;
		local eqhurt = clone quakehurt;
		eqhurt.damage = dmg;
		eqhurt.targetname = "eq_hurt" + UniqueString();
		local TankScope = entity.GetScriptScope();
		local end_dis = 200;
		local start_dis = 60;
		local vecOrigin, vecDirection, dist, dir;
		local vecStartOrigin = entity.GetOrigin();
		local d_dist = (end_dis - start_dis) / 5;
		local ang_del = 2 * PI / 5;
		local ang_rotate = 0;
		local eq_shake = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(EarthShake);
		eq_shake.SetOrigin(entity.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "StartShake", "", 0, null, eq_shake);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 4, null, eq_shake);
		for(dist = start_dis; dist < end_dis; dist += d_dist)
		{
			for(dir = 0; dir < 2 * PI; dir += ang_del)
			{
				vecDirection = Vector(cos(dir + ang_rotate), sin(dir + ang_rotate), 0);
				if ((vecStartOrigin + vecDirection).LengthSqr() >= dist * dist - 10)
				{
					vecOrigin = vecStartOrigin + vecDirection * dist;
					local explosion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(EQEffect);
					explosion.SetOrigin(SetPositionToGround(vecOrigin, explosion));
					local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(eqhurt);
					p_hurt.SetOrigin(explosion.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, explosion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, p_hurt);
				}
			}
			ang_rotate += 0.0872664;
		}
		if(("RuptureTank" in TankScope))
		{
			local ent = null;
			while(ent = Entities.FindByName(ent, "eq_hurt_*"))
			{
				local surv = null;
				while(entity = Entities.FindByClassnameWithin(surv, "player", ent.GetOrigin(), 130))
				{
					if(!surv.IsValid() || !surv.IsSurvivor())
						continue;
					if(surv.IsIncapacitated())
						continue;
					surv.Stagger(ent.GetOrigin());
				}
			}
		}
		if("EQRing" in TankScope && TankScope.EQRing > 0)
			TankScope.EQRing <- 0;

		EmitSoundOn("HulkZombie.ThrownProjectileHit", entity);
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.6, true, EarthquakeOutter, entity);
	}
	else
		return false;
}
::EarthquakeOutter<- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;

	local dmg = TankPowerSetting.Earthquake.Earthquake_Damage;
	if(dmg < 1)
		dmg = 1;
	local eqhurt = clone quakehurt;
	eqhurt.damage = dmg;
	eqhurt.targetname = "eq_outer_hurt_" + UniqueString();
	local TankScope = entity.GetScriptScope();
	if(TankScope != null && "EQRing" in TankScope && TankScope.EQRing <= 400)
	{
		local end_dis = 400 + TankScope.EQRing;
		local start_dis = 200 + TankScope.EQRing;
		local vecOrigin, vecDirection, dist, dir;
		local vecStartOrigin = entity.GetOrigin();
		local d_dist = (end_dis - start_dis) / 5;
		local ang_del = 2 * PI / 5;
		local ang_rotate = 0;
		for(dist = start_dis; dist < end_dis; dist += d_dist)
		{
			for(dir = 0; dir < 2 * PI; dir += ang_del)
			{
				vecDirection = Vector(cos(dir + ang_rotate), sin(dir + ang_rotate), 0);
				if ((vecStartOrigin + vecDirection).LengthSqr() >= dist * dist - 10)
				{
					vecOrigin = vecStartOrigin + vecDirection * dist;
					local explosion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(EQEffect);
					explosion.SetOrigin(SetPositionToGround(vecOrigin, explosion));
					local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(eqhurt);
					p_hurt.SetOrigin(explosion.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, explosion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, p_hurt);
				}
			}
			ang_rotate += 0.0872664;
		}
		if(("RuptureTank" in TankScope))
		{
			local ent = null;
			while(ent = Entities.FindByName(ent, "eq_outer_hurt_*"))
			{
				local surv = null;
				while(entity = Entities.FindByClassnameWithin(surv, "player", ent.GetOrigin(), 130))
				{
					if(!surv.IsValid() || !surv.IsSurvivor())
						continue;
					if(surv.IsIncapacitated())
						continue;
					surv.Stagger(ent.GetOrigin());
				}
			}
		}
		EmitSoundOn("HulkZombie.ThrownProjectileHit", entity);
		TankScope.EQRing += 200;
	}
	else
		return false;
}
/************************************************************************************************************/
/*                                             Bloodlust/Hunger Tank                                        */
/************************************************************************************************************/
::bl_atkboost <- 0;
::bl_hpthereshore <- 0.8;
::bl_speed <- 1.0;
::blood_regen_timer <- 0;
::StartRegenHP <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		entity.ValidateScriptScope();
		local TankScope = entity.GetScriptScope();
		if(!("blood_regen_timer" in TankScope))
			TankScope.blood_regen_timer <- 0;
		local timer = TankPowerSetting.Bloodlust.Bloodlust_Health_Regen_Interval;
		if(timer < 0.1)
			timer = 0.1;
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, true, RegenHP, entity);
		if(!("HasAbilities" in entity.GetScriptScope()))
		{
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255, 0, 0));
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
		}
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_bFlashing", 3);
	}
}
::RegenHP <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("blood_regen_timer" in TankScope) && TankScope.blood_regen_timer < TankPowerSetting.Bloodlust.Bloodlust_Regen_Time)
	{
		TankScope.blood_regen_timer++;
		local amount = TankPowerSetting.Bloodlust.Bloodlust_Recovery_Max_Health_Percentage.tointeger() * 0.01;
		if(amount <= 0)
			amount = 0.01;
		if((entity.GetHealth() + (entity.GetMaxHealth() * amount)) < entity.GetMaxHealth())
			entity.SetHealth(entity.GetHealth() + (entity.GetMaxHealth() * amount));
		if("bl_atkboost" in TankScope && "bl_speed" in TankScope && "bl_hpthereshore" in TankScope)
		{
			if(entity.GetHealth() > entity.GetMaxHealth() * (TankScope.bl_hpthereshore + 0.2))
			{
				if(TankScope.bl_hpthereshore < 0.8)
					TankScope.bl_hpthereshore += 0.2;
				if(TankScope.bl_atkboost > 0)
					TankScope.bl_atkboost -= 0.05;
				if(TankScope.bl_speed > 1)
					TankScope.bl_speed -= 0.15;
			}
		}
		else
			entity.SetHealth(entity.GetMaxHealth());
	}
	else
	{
		TankScope.blood_regen_timer <- 0;
		if(!("HasAbilities" in entity.GetScriptScope()))
		{
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", 0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 0);
		}
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_bFlashing", 0);
		return false;
	}
}
::HungerRegenHP <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	local amount = TankPowerSetting.Bloodlust.Bloodhunger_Recovery_Max_Health_Percentage.tointeger() * 0.01;
	if(amount < 0.01)
		amount = 0.01;
	if(!IsTankDying(entity) && ("HungerTank" in TankScope))
	{
		if(entity.GetHealth() < entity.GetMaxHealth())
		{
			local healval = entity.GetMaxHealth() * amount;
			if(healval < entity.GetMaxHealth() && healval < 250)
				entity.SetHealth(entity.GetHealth() + healval);
			else if(healval < entity.GetMaxHealth() && healval >= 250)
				entity.SetHealth(entity.GetHealth() + 250);
			else
				entity.SetHealth(entity.GetMaxHealth());
		}
		else
			entity.SetHealth(entity.GetMaxHealth());
	}
}
::DrainHealth <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
	{
		foreach(object in Players.All())
		{
			if(object.IsEntityValid() && object.GetPlayerType() != 8)
			{
				local obj = object.GetBaseEntity();
				if(GetGlowColor(obj) == 198)
				{
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_bFlashing", 0);
				}
			}
		}
		return false;
	}
	local TankScope = entity.GetScriptScope();
	local steal = TankPowerSetting.Bloodlust.Bloodhunger_Max_Health_Drain_Amount.tointeger() * 0.01;
	if(steal < 0.01)
		steal = 0.01;
	local aoe = TankPowerSetting.Bloodlust.Bloodhunger_Health_Drain_AoE;
	if(aoe < 150)
		aoe = 150;
	if(!IsTankDying(entity) && ("HungerTank" in TankScope))
	{
		foreach(object in Players.All())
		{
			local obj = object.GetBaseEntity();
			if(object.IsEntityValid() && (object.GetLocation() - entity.GetOrigin()).Length() < aoe && object.GetPlayerType() != 8)
			{
				if(obj.GetHealth() > (obj.GetMaxHealth() * steal) && !object.IsIncapacitated() && !object.IsDead())
				{
					if(obj.GetHealth() > (obj.GetMaxHealth() * steal))
						obj.SetHealth(obj.GetHealth() - (obj.GetMaxHealth() * steal));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(198,0,0));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_bFlashing", 3);
					if(entity.GetHealth() < entity.GetMaxHealth())
					{
						local healval = entity.GetMaxHealth() * 0.004;
						if(healval < entity.GetMaxHealth() && healval < 60)
							entity.SetHealth(entity.GetHealth() + healval);
						else if(healval < entity.GetMaxHealth() && healval >= 60)
							entity.SetHealth(entity.GetHealth() + 60);
						else
							entity.SetHealth(entity.GetMaxHealth());
					}
					else
						entity.SetHealth(entity.GetMaxHealth());
				}
				if(object.IsIncapacitated() || object.GetHealth() <= (object.GetMaxHealth() * steal))
				{
					if(GetGlowColor(obj) > 0)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_bFlashing", 0);
					}
				}
			}
			else
			{
				if(object.IsEntityValid() && (object.GetLocation() - entity.GetOrigin()).Length() > aoe && object.GetPlayerType() != 8)
				{
					if(GetGlowColor(obj) > 0)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_bFlashing", 0);
					}
				}

			}
		}
	}
	else
	{
		foreach(object in Players.All())
		{
			if(object.IsEntityValid() && object.GetPlayerType() != 8)
			{
				local obj = object.GetBaseEntity();
				if(GetGlowColor(obj) > 0)
				{
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_bFlashing", 0);
				}
			}
		}
		return false;
	}
}
::BloodyEff <-
{
	classname = "info_particle_system",
	targetname = "blood_e" + UniqueString(),
	origin = Vector(0, 0, 0),
	angles = Vector(0,0,0),
	effect_name = "blood_impact_arterial_spray_5",
	start_active = "1"
}
/************************************************************************************************************/
/*                                          Alchemist/Elementalist Tank                                                     */
/************************************************************************************************************/
::AlchemistEffect <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local light = clone EffectTemplate;
	light.targetname = "ach_light" + UniqueString();
	light.effect_name = "electrical_arc_01_system";
	light.start_active = "0"
	local fire = clone EffectTemplate;
	fire.targetname = "ach_fire" + UniqueString();
	fire.effect_name = "fire_medium_01";
	local light_rhand = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", light);
	local flame_lh = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", fire);
	flame_lh.SetOrigin(entity.GetOrigin());
	light_rhand.SetOrigin(entity.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, flame_lh);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "lhand", 0.05, null, flame_lh);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, light_rhand);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "lhand", 0.05, null, light_rhand);
	light_rhand.ValidateScriptScope();
	light_rhand.GetScriptScope().RefireEffect <-function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(entity.IsValid() && !IsTankDying(entity))
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, light_rhand);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, light_rhand);
			return 0.3;
		}
		else
		{
			flame_lh.Kill();
			self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(light_rhand, "RefireEffect");
	entity.ValidateScriptScope();
	entity.GetScriptScope().RemoveFire <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(self.IsValid() && !(IsTankDying(entity)))
		{
			foreach(object in Objects.OfClassnameWithin("inferno", entity.GetOrigin(), 350))
			{
				if(object.IsEntityValid())
					object.KillEntity();
				local flame = clone EffectTemplate;
				flame.targetname = "Alch_FireBall" + UniqueString();
				flame.effect_name = "fire_large_01";
				local _hurt = clone HurtTemplate;
				_hurt.damage = 4;
				_hurt.DamageType = 8;
				_hurt.DamageDelay <- 0.4;
				_hurt.DamageRadius = 130;
				local fireball = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", flame);
				local phurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", _hurt);
				fireball.SetOrigin((entity.GetOrigin() + Vector(0,0,24)) + VectorFromQAngle(entity.GetAngles(), 100.0));
				phurt.SetOrigin(fireball.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, fireball, phurt);
				local endpos = (entity.GetOrigin() + VectorFromQAngle(entity.GetAngles(), 1500.0));
				MoveEntityForward(fireball, endpos, 1.1);
			}
			return 1;
		}
		else
			delete entity.GetScriptScope().RemoveFire;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(entity, "RemoveFire")
}
::ElementReaction <- function(victim)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local par = clone EffectTemplate;
	par.targetname = "Alch_eff" + UniqueString();
	local hurt = clone HurtTemplate;
	hurt.targetname = "Alch_eff_hurt" + UniqueString();
	local ele = ["FireEle", "LightningEle"];
	local rand_ele = ele[RandomInt(0, 1)];
	victim.ValidateScriptScope();
	local vscope = victim.GetScriptScope();
	local ex_dmg = TankPowerSetting.Alchemist.Alchemist_Explosion_Damage;
	local ex_stack = TankPowerSetting.Alchemist.Alchemist_Explosion_Damage_Per_Stack;
	if(ex_dmg < 2)
		ex_dmg = 2;
	if(ex_stack < 1)
		ex_stack = 1;
	if(rand_ele == "FireEle")
	{
		if(("LightningEle" in vscope))
		{
			local stack = 0;
			if("FireEle" in vscope)
				stack = vscope.FireEle;
			par.effect_name = "gas_explosion_fireball";
			local exp = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", par);
			hurt.damage = ex_dmg + stack;
			hurt.DamageRadius = 180 + stack;
			hurt.DamageType = 64;
			local phurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", hurt);
			exp.SetOrigin(victim.GetOrigin());
			phurt.SetOrigin(victim.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, phurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, phurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, exp);
			if("FireEle" in vscope && vscope.FireEle > 0)
			{
				if(vscope.FireEle - 4 > 0)
					vscope.FireEle -= 4;
				else
					delete vscope.FireEle;
			}
			return
		}
		if(!("FireEle" in vscope))
			vscope.FireEle <- ex_stack;
		else 
			vscope.FireEle += ex_stack;
	}
	else if(rand_ele == "LightningEle")
	{
		if(("FireEle" in vscope))
		{
			local stack = 0;
			if("LightningEle" in vscope)
				stack = vscope.LightningEle;
			par.effect_name = "gas_explosion_fireball";
			local exp = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", par);
			hurt.damage = ex_dmg + stack;
			hurt.DamageRadius = 180 + stack;
			hurt.origin = victim.GetOrigin();
			local phurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", hurt);
			exp.SetOrigin(victim.GetOrigin());
			phurt.SetOrigin(victim.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, phurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, phurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, exp);
			if("LightningEle" in vscope && vscope.LightningEle > 0)
			{
				if(vscope.LightningEle - 4 > 0)
					vscope.LightningEle -= 4;
				else
					delete vscope.LightningEle;
			}
			return;
		}
		if(!("LightningEle" in vscope))
			vscope.LightningEle <- ex_stack;
		else 
			vscope.LightningEle += ex_stack;
	}
}
::ElementSkills <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;
	
	local TankScope = entity.GetScriptScope();
	local FireDmg = TankPowerSetting.Alchemist.Elementalist_Fire_Damage;
	local Fire_Delay = TankPowerSetting.Alchemist.Elementalist_Fire_Damage_Interval;
	local ShockDmg = TankPowerSetting.Alchemist.Elementalist_Lightning_Damage;
	local WindDmg = TankPowerSetting.Alchemist.Elementalist_Wind_Damage;
	local Wind_Delay = TankPowerSetting.Alchemist.Elementalist_Wind_Damage_Interval;
	if(ShockDmg < 2)
		ShockDmg = 2;
	if(FireDmg < 2)
		FireDmg = 2;
	if(Fire_Delay < 0.1)
		Fire_Delay = 0.1;
	if(WindDmg < 2)
		WindDmg = 2;
	if(Wind_Delay < 0.1)
		Wind_Delay = 0.1;
	if(("ElementTank" in TankScope) && !IsTankDying(entity))
	{
		local RanNum = RandomInt(0, 2);
		local _ang = 0;
		local eff = clone EffectTemplate;
		eff.targetname = "ele_skill" + UniqueString();
		local hurt = clone HurtTemplate;
		if(RanNum == 0)
		{
			hurt.DamageType = 8;
			eff.effect_name = "fire_large_01";
			eff.start_active = "1";
			delete eff.cpoint1;
			hurt.DamageDelay <- Fire_Delay;
			hurt.damage = FireDmg;
			hurt.DamageRadius = 120;
			for(local i = 0; i < 24; i++)
			{
				local fire = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", eff);
				fire.SetOrigin((entity.GetOrigin() + Vector(0,0,35)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 200.0));
				local pos = ((entity.GetOrigin() + Vector(0,0,35)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 1600.0));
				local p_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", hurt);
				p_hurt.SetOrigin(fire.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, fire, p_hurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0.01, null, p_hurt);
				fire.ValidateScriptScope();
				fire.GetScriptScope().BurnThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					if(!self.IsValid())
						return 1;
					local ent = null;
					while(ent = Entities.FindByClassnameWithin(ent, "player", self.GetOrigin(), 120))
					{
						if(!ent.IsValid() || !ent.IsSurvivor() || ent.IsIncapacitated())
							continue;
						if(!("Ele_Burn" in ent.GetScriptScope()))
						{
							ent.ValidateScriptScope();
							ent.GetScriptScope().Ele_Burn <- KirinSTToggle_ScopeValue(ent.GetScriptScope(), "Ele_Burn", 1);
							continue;
						}
						else
						{
							ent.GetScriptScope().Ele_Burn += 1;
							if(ent.GetScriptScope().Ele_Burn >= 15)
							{
								ent.GetScriptScope().Ele_Burn = 15;
								ElementalistReaction(ent, "burn");
								continue;
							}
						}
						if(("Ele_Shock" in ent.GetScriptScope()))
						{
							ElementalistReaction(ent, "exp");
							continue;
						}
					}
					return Fire_Delay;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(fire, "BurnThink");
				MoveEntityForward(fire, pos, 1.15);
				_ang += 15;
			}
		}
		if(RanNum == 1)
		{
			hurt.DamageType = 8;
			eff.effect_name = "electrical_arc_01_system";
			delete eff.cpoint1;
			eff.start_active = "0"
			hurt.damage = ShockDmg;
			hurt.DamageRadius = 100;
			for(local i = 0; i < 24; i++)
			{
				local light = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", eff);
				light.SetOrigin((entity.GetOrigin() + Vector(0,0,35)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 200.0));
				local pos = ((entity.GetOrigin() + Vector(0,0,35)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 1600.0));
				local p_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", hurt);
				p_hurt.SetOrigin(light.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, light, p_hurt);
				light.ValidateScriptScope();
				light.GetScriptScope().ShockThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					if(!self.IsValid())
						return 1;
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, self);
					local ent = null;
					while(ent = Entities.FindByClassnameWithin(ent, "player", self.GetOrigin(), 100))
					{
						if(!ent.IsValid() || !ent.IsSurvivor() || ent.IsIncapacitated())
							continue;
						if(!("Ele_Shock" in ent.GetScriptScope()))
						{
							ent.ValidateScriptScope();
							ent.GetScriptScope().Ele_Shock <- KirinSTToggle_ScopeValue(ent.GetScriptScope(), "Ele_Shock", 1);
							continue;
						}
						else
						{
							ent.GetScriptScope().Ele_Shock += 1;
							if(ent.GetScriptScope().Ele_Shock >= 15)
							{
								ent.GetScriptScope().Ele_Shock = 15;
								ElementalistReaction(ent, "shocked");
								continue;
							}
						}
						if(("Ele_Burn" in ent.GetScriptScope()))
						{
							ElementalistReaction(ent, "exp");
							continue;
						}
					}
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.15, null, self);
					return 0.2;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(light, "ShockThink");
				MoveEntityForward(light, pos, 1.15);
				_ang += 15;
			}
		}
		if(RanNum == 2)
		{
			eff.effect_name = "charger_wall_impact";
			eff.start_active = "0";
			delete eff.cpoint1;
			hurt.DamageType = 64;
			hurt.DamageDelay <- Wind_Delay;
			hurt.DamageRadius = 200.0
			hurt.damage = WindDmg;
			for(local i = 0; i < 12; i++)
			{
				local Wind = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", eff);
				local phurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", hurt);
				Wind.SetOrigin((entity.GetOrigin() + Vector(0,0,35)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 200.0));
				phurt.SetOrigin(Wind.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, Wind, phurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, phurt);
				local pos = ((entity.GetOrigin() + Vector(0,0,35)) + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 1600.0));
				Wind.ValidateScriptScope();
				local Scope = Wind.GetScriptScope();
				Scope.WildWindThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, self);
					local ent = null;
					while(ent = Entities.FindByClassnameWithin(ent, "player", self.GetOrigin(), 200.0))
					{
						if(!ent.IsValid() || ent.GetZombieType() == 8)
							continue;
						
						local direction = ent.GetOrigin() - self.GetOrigin() + Vector(0, 0, 30);
						local impulse = direction.Scale(700 / direction.Length());
						ent.ApplyAbsVelocityImpulse(impulse);
						if(!ent.IsSurvivor())
							continue;
						
						local bscope = ent.GetScriptScope();
						if(("Ele_Burn" in bscope))
						{
							if(bscope.Ele_Burn + 2 < 15)
								bscope.Ele_Burn += 2;
							else 
							{
								bscope.Ele_Burn = 15;
								ElementalistReaction(ent, "burn");
							}
						}
						if(("Ele_Shock" in bscope))
						{
							if(bscope.Ele_Shock + 2 < 15)
								bscope.Ele_Shock += 2;
							else 
							{
								bscope.Ele_Shock = 15;
								ElementalistReaction(ent, "shocked");
							}
						}
					}
					EmitSoundOn("HulkZombie.ThrownProjectileHit", self);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, self);
					return 0.3;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(Wind, "WildWindThink");
				MoveEntityForward(Wind, pos, 1.0);
				_ang += 30;
			}
		}	
	}
}
::ElementalistReaction <- function(victim, reaction = "")
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(victim == null || !victim.IsValid() || reaction == "")
		return;
	local vscope = victim.GetScriptScope(); 
	local eff = clone EffectTemplate;
	delete eff.cpoint1;
	if(reaction == "burn")
	{
		if(("Ele_Burn" in vscope) && vscope.Ele_Burn > 14)
		{
			delete vscope.Ele_Burn;
			eff.effect_name = "fire_large_01";
			eff.targetname = "ele_burn_reaction" + UniqueString();
			local FireBurn = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", eff);
			FireBurn.SetOrigin(victim.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, victim, FireBurn);
			FireBurn.ValidateScriptScope();
			FireBurn.GetScriptScope().BurnThinkInterval <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(!self.IsValid())
					return 1;
				if(!victim.IsDead() || !victim.IsValid())
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.1, null, self);
					return 1;
				}
				victim.TakeDamage(1, 8, null);
				return 1;
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(FireBurn, "BurnThinkInterval");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 15, null, FireBurn);
		}
		return;
	}
	if(reaction == "shocked")
	{
		if(("Ele_Shock" in vscope) && vscope.Ele_Shock > 14)
		{
			delete vscope.Ele_Shock;
			eff.effect_name = "sparks_generic_random";
			eff.targetname = "ele_shock_reaction" + UniqueString();
			eff.start_active = "0";
			local ShockedSpark = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", eff);
			ShockedSpark.ValidateScriptScope();
			ShockedSpark.GetScriptScope().ShockThinkInterval <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(!self.IsValid())
					return 1;
				if(!victim.IsDead() || !victim.IsValid())
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.1, null, self);
					return 1;
				}
				local pos = victim.GetOrigin() + Vector(RandomInt(-60, 60), RandomInt(-60, 60), RandomInt(0, 90));
				self.SetOrigin(pos);
				self.SetAngles(QAngle(RandomInt(-90, 90), RandomInt(-90, 90), RandomInt(-90, 90)));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, self);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.1, null, self);
				if(RandomInt(0, 99) > 90)
				{
					local arr = ["stop", "slow", "drop"];
					local ranidx = arr[RandomInt(0, 2)];
					if(ranidx == "slow")
					{
						if(GetFriction(victim) > 1)
							return 0.2;
						victim.__KeyValueFromString("friction", "5");
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetFriction(1)", 1, null, victim);
					}
					else if(ranidx == "stop")
					{
						if(NetProps.GetPropFloat(victim, "m_flLaggedMovementValue") <= 0)
							return 0.2;
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(victim, "m_flLaggedMovementValue", 0);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1.0)", 1, null, victim);
					}
					else
					{
						local pweapon = GetPrimaryWeaponName(victim);
						if(pweapon != null)
							victim.DropItem(pweapon);
					}
				}
				return 0.2;
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(ShockedSpark, "ShockThinkInterval");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 15, null, ShockedSpark);
		}
		return;
	}
	if(reaction = "exp")
	{
		local dmg = TankPowerSetting.Alchemist.Elementalist_Explosion_Damage;
		local stack = TankPowerSetting.Alchemist.Elementalist_Explosion_Damage_Per_Stack;
		if(dmg < 2)
			dmg = 2;
		if(stack < 1)
			stack = 1;
		if(("Ele_Burn" in victim.GetScriptScope()))
		{
			dmg += (victim.GetScriptScope().Ele_Burn * stack);
			if(victim.GetScriptScope().Ele_Burn - 5 >= 0)
				victim.GetScriptScope().Ele_Burn -= 5;
			else
				delete victim.GetScriptScope().Ele_Burn;
		}
		if(("Ele_Shock" in victim.GetScriptScope()))
		{
			dmg += (victim.GetScriptScope().Ele_Shock * stack);
			if(victim.GetScriptScope().Ele_Shock - 5 >= 0)
				victim.GetScriptScope().Ele_Shock -= 5;
			else
				delete victim.GetScriptScope().Ele_Shock;
		}
		eff.effect_name = "weapon_grenade_explosion";
		eff.targetname = "ele_explosion_reaction" + UniqueString();
		local Explosion = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", eff);
		Explosion.SetOrigin(victim.GetOrigin() + Vector(0,0,34));
		local hurt = clone HurtTemplate;
		hurt.damage = dmg;
		hurt.DamageType = 64;
		hurt.DamageRadius = 200;
		local phurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", hurt);
		phurt.SetOrigin(Explosion.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, phurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, phurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, Explosion);
	}
}
::PraiseTheSUN <- function(loc)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local Radius = 1000
	local dmg_inte = 4
	local vac_inte = 1
	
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
	local vac_timer = ceil(Radius / 60);
	local MoveSpeed = Radius / 800;
	
	local ldy = clone LightDynamic;
	ldy._light = "255 128 0";
	ldy.spotlight_radius = Radius
	ldy.distance = Radius;
	ldy.brightness = 4;
	ldy.style = 0;
	local par_a = clone EffectTemplate;
	par_a.effect_name = "gas_explosion_ground_wave";
	delete par_a.cpoint1;
	local groud_prop = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", par_a)
	local launcher = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_relay", {});
	local lighting = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic", ldy);
	launcher.SetOrigin(SetPositionToGround(loc, launcher));
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	LScope.PhaseA <- false;
	LScope.NukeThink <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!self.IsValid())
			return 1;
		
		if(!LScope.PhaseA)
		{
			local bhlight = clone GlowSprite;
			bhlight.scale = 15.5;
			bhlight.rendermode = 9
			bhlight.GlowProxySize = 22.5;
			bhlight.HDRColorScale = 0.9;
			bhlight.renderamt = 240;
			local blight = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("env_sprite", bhlight);
			blight.SetOrigin(self.GetOrigin() + Vector(0,0,130));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", vac_timer, null, blight);
			lighting.SetOrigin(self.GetOrigin() + Vector(0,0,4));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, blight, lighting);
			local hurt = clone HurtTemplate;
			hurt.damage = dmg_inte;
			hurt.DamageType = 8;
			hurt.DamageDelay <- vac_inte;
			hurt.DamageRadius = Radius;
			local bhurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", hurt)
			bhurt.SetOrigin(blight.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, blight, bhurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", vac_inte, null, bhurt);
			local ang = 0;
			local rot = clone rotator;
			rot.fanfriction = Radius / 20;
			rot.targetname = "vac_ring_spinner" + UniqueString();
			local spinner = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("func_rotating", rot);
			spinner.SetOrigin(self.GetOrigin() + Vector(0,0,1000));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, blight, spinner);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, spinner);
			groud_prop.SetOrigin(self.GetOrigin() + Vector(0,0,24));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, spinner, groud_prop);
			groud_prop.ValidateScriptScope();
			groud_prop.GetScriptScope().GroundEffect <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(!groud_prop.IsValid())
					return 1;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, groud_prop);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.5, null, groud_prop);
				return 0.7;
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(groud_prop, "GroundEffect");
			local fhurt = clone HurtTemplate;
			fhurt.damage = dmg_inte * 0.5;
			fhurt.DamageType = 8;
			fhurt.DamageDelay <- 0.2;
			fhurt.DamageRadius = 120.0;
			for(local i = 0; i < 15; ++i)
			{
				local fire = clone EffectTemplate;
				fire.targetname = "praise_the_sun" + UniqueString();
				fire.effect_name = "fire_large_01";
				delete fire.cpoint1;
				local fball = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", fire)
				fball.SetOrigin((self.GetOrigin() + Vector(0,0,55)) + VectorFromQAngle(self.GetAngles() + QAngle(0,ang,0), 64.0));
				local pos = ((self.GetOrigin() + Vector(0,0,55)) + VectorFromQAngle(self.GetAngles() + QAngle(0,ang,0), Radius));
				MoveEntityForward(fball, pos, MoveSpeed);
				ang += 24;
				fball.ValidateScriptScope();
				fball.GetScriptScope().ReachOuter <- false;
				fball.GetScriptScope().RingThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					if(!fball.IsValid())
						return 1;
					
					if(fball.GetScriptScope().ReachOuter)
					{
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, spinner, fball);
						delete fball.GetScriptScope().RingThink;
						return 1;
					}
					return 0.1;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(fball, "RingThink");
				local fbhurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", fhurt)
				fbhurt.SetOrigin(fball.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, fball, fbhurt);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, fbhurt);
			}
			LScope.PhaseA = true;
			return vac_timer;
		}
		if(LScope.PhaseA)
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", vac_timer, null, self);
			return 1;
		}
		return 1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(launcher, "NukeThink");
}
/************************************************************************************************************/
/*                                          Meteor Tank                                                     */
/************************************************************************************************************/
::StartMeteor <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;
	
	if(entity.IsValid() && !IsTankDying(entity))
	{
		local Mets = TankPowerSetting.Meteor.Meteor_Count.tointeger();
		if(Mets < 1)
			Mets = 1;
		else if(Mets > 50)
			Mets = 50;
		local TankScope = entity.GetScriptScope();
		if(TankScope != null && ("MeteorCount" in TankScope) && TankScope.MeteorCount >= Mets)
			TankScope.MeteorCount = 0;

		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, true, MeteorRain, entity);
	}
}
::MeteorRain <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		local TankScope = entity.GetScriptScope();
		local Mets = TankPowerSetting.Meteor.Meteor_Count.tointeger();
		if(Mets < 1)
			Mets = 1;
		else if(Mets > 50)
			Mets = 50;
		if(TankScope != null && ("MeteorCount" in TankScope) && TankScope.MeteorCount < Mets)
		{
			local target = Utils.GetRandValueFromArray(GetNearbySurvivors(entity, 1600));
			local vec = [40, 50, 60,70,80,90,100,-100,-90,-80,-70,-60,-50,-40];
			if(target != null && !target.IsDead())
			{
				TankScope.MeteorCount += 1;
				local _meteor = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(MeteorPorp);
				_meteor.SetOrigin(entity.GetOrigin() + Vector(vec[RandomInt(0, vec.len() - 1)],vec[RandomInt(0, vec.len() - 1)], 1800));
				_meteor.SetAngles(QAngle(90,0,0));
				local mt_particle = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(FlameParticle);
				mt_particle.SetOrigin(_meteor.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, _meteor, mt_particle);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, _meteor);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0, null, _meteor);
				MoveEntityForward(_meteor, target.GetOrigin() + Vector(vec[RandomInt(0, vec.len() - 1)],vec[RandomInt(0, vec.len() - 1)], 0), 0.7);
			}
			else
				return false;
		}
		else
			return false;
	}
}
::MeteorStorm <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("DoomsdayTank" in TankScope))
	{
		local location = entity.GetOrigin() + Vector(RandomInt(-800, 800), RandomInt(-800, 800), 0);
		local _meteor = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(MeteorPorp);
		_meteor.SetOrigin(location + Vector(0,0, 1800));
		_meteor.SetAngles(QAngle(90,0,0));
		local mt_particle = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(FlameParticle);
		mt_particle.SetOrigin(_meteor.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, _meteor, mt_particle);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, _meteor);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0, null, _meteor);
		MoveEntityForward(_meteor, SetPositionToGround(location, _meteor), 0.6);
	}
}
::BigMeteorRock <-
{
	targetname = "bmet_rock" + UniqueString()
	solid = 61
	rendermode = 3
	model = "models/props/cs_militia/militiarock01.mdl"
	origin = "9999 9999 9999"
	angles = "0 0 0"
}
::MeteorStormOverlord <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("MeteorLord" in TankScope))
	{
		local location = entity.GetOrigin() + Vector(RandomInt(-600, 600), RandomInt(-600, 600), 0);
		local _meteor = null;
		if(RandomInt(0, 100) > 7)
			_meteor = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(MeteorPorp);
		else
		{
			_meteor = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic",BigMeteorRock)
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, BigMeteorEffect, _meteor);
		}
		if(_meteor != null)
		{
			_meteor.SetOrigin(location + Vector(0,0, 1800));
			_meteor.SetAngles(QAngle(90,0,0));
			local mt_particle = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(FlameParticle);
			mt_particle.SetOrigin(_meteor.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, _meteor, mt_particle);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, _meteor);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0, null, _meteor);
			if(_meteor.GetModelName() == "models/props/cs_militia/militiarock01.mdl")
				MoveEntityForward(_meteor, SetPositionToGround(location, _meteor), 2.0);
			else
				MoveEntityForward(_meteor, SetPositionToGround(location, _meteor), 0.6);
		}
	}
}
::DoomsRockTable <- {};
::DoomsdayRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindDoomsRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in DoomsRockTable))
				DoomsRockTable[rock] <- rock.GetOrigin();
			else 
				DoomsRockTable[rock] = rock.GetOrigin();
		}
	}
	if(DoomsRockTable != null)
	{
		foreach(_rock, loc in DoomsRockTable)
		{
			if(!_rock.IsValid())
			{
				SpawnBigMeteor(loc);
				delete DoomsRockTable[_rock];
				return false;
			}
		}
	}
}
::FindDoomsRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("DoomsdayTank" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
::MetOverlordTable <- {};
::MeteorLordRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindMetOverlordRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in MetOverlordTable))
				MetOverlordTable[rock] <- rock.GetOrigin();
			else 
				MetOverlordTable[rock] = rock.GetOrigin();
		}
	}
	if(MetOverlordTable != null)
	{
		foreach(_rock, loc in MetOverlordTable)
		{
			if(!_rock.IsValid())
			{
				SpawnMeteorsRain(loc);
				delete MetOverlordTable[_rock];
				return false;
			}
		}
	}
}
::FindMetOverlordRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("MeteorLord" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
::SpawnMeteorsRain <- function(loc)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local MetPoint = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_relay", {});
	MetPoint.SetOrigin(loc);
	MetPoint.ValidateScriptScope();
	MetPoint.GetScriptScope().MetCount <- 7;
	MetPoint.GetScriptScope().MetRaining <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(self.IsValid() && self.GetScriptScope().MetCount >= 0)
		{
			self.GetScriptScope().MetCount -= 1;
			local _meteor = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(MeteorPorp);
			_meteor.SetOrigin(loc + Vector(RandomInt(-200, 200), RandomInt(-200, 200), 1800));
			_meteor.SetAngles(QAngle(90,0,0));
			local mt_particle = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(FlameParticle);
			mt_particle.SetOrigin(_meteor.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, _meteor, mt_particle);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, _meteor);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Ignite", "", 0, null, _meteor);
			MoveEntityForward(_meteor, SetPositionToGround(loc + Vector(RandomInt(-200, 200), RandomInt(-200, 200), 0), _meteor), 0.6);
			return 0.2;
		}
		else
		{
			self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(MetPoint, "MetRaining");
}
::MeteorPorp <-
{
	classname = "prop_dynamic",
	targetname = "meteor_rock" + UniqueString(),
	solid = 61,
	rendermode = 3,
	model = "models/props_debris/concrete_chunk01a.mdl",
	origin = Vector(0, 0, 0),
	angles = Vector(0, 0, 0),
}
::FlameParticle <-
{
	classname = "info_particle_system",
	targetname = "meteor_par" + UniqueString(),
	origin = Vector(0, 0, 0),
	angles = Vector(0,0,0),
	effect_name = "fire_window_hotel2",
	start_active = "1"
}
/************************************************************************************************************/
/*                                          Reflector Tank                                                  */
/************************************************************************************************************/
::ReflectShield <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;

	if(!IsTankDying(entity))
	{
		entity.ValidateScriptScope();
		local TankShield = entity.GetScriptScope();
		TankShield.Reflecting <- true;
		entity.Extinguish();
		local pos = entity.GetOrigin();
		local ShieldProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Shield_prop);
		ShieldProp.SetOrigin(pos + Vector(0, 0, -120));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, ShieldProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "150", 0, null, ShieldProp);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_glowColorOverride", RGBtoINT(255, 255, 255));
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_nGlowRange", 8000);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_iGlowType", 3);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_bFlashing", 3);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, ShieldProp, ShieldProp);
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(5, false, StopReflect, {ent = entity, shield = ShieldProp});
	}
}
::StopReflect <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = table.ent;
	local _shield = table.shield;
	if(!entity.IsValid())
		return;

	local TankScope = entity.GetScriptScope();
	local timerA = TankPowerSetting.Reflector.Reflector_Shield_Interval;
	if(timerA < 6)
		timerA = 6;
	if(!IsTankDying(entity) && TankScope != null && ("Reflecting" in TankScope) && TankScope.Reflecting)
	{
		if( _shield.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && _shield.GetMoveParent() == entity)
			_shield.Kill();

		TankScope.Reflecting <- false;
		if(!IsTankDying(entity))
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(timerA, false, ReflectShield, entity);
	}
}
::DisarmShield <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;

	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	if(("DisarmTank" in TankScope) && !IsTankDying(entity))
	{
		local Shield = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Shield_prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, Shield);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, Shield);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "60", 0, null, Shield);
		Shield.SetOrigin(entity.GetOrigin() + Vector(0,0,-120));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, Shield);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Shield, "m_Glow.m_glowColorOverride", RGBtoINT(255,255,255));
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Shield, "m_Glow.m_bFlashing", 3);
		entity.SetFriction(1.3);
		local dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {});
		dummy.ValidateScriptScope();
		dummy.GetScriptScope().DisarmThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(entity.IsValid() && !IsTankDying(entity))
			{
				return 1.5;
			}
			else if(!entity.IsValid() || IsTankDying(entity))
			{
				if(Shield.IsValid())
					Shield.Kill();
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "DisarmThink");
	}
}
//-------------------------------------------------------Overlord-----------------------------------------------------
::ReflecShieldOvl <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid() || IsTankDying(entity))
		return;
	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	TankScope.ShieldPoint <- 100;
	TankScope.HasShield <- true;
	local function RebuildShield(tank)
	{
		local prop = clone PDynamicProp;
		prop.model = "models/props_unique/airport/atlas_break_ball.mdl";
		prop.targetname = "reflect_ovl_shield" + UniqueString();
		local shield = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, tank, shield);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "160", 0, null, shield);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, shield);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, shield);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(shield, "m_Glow.m_glowColorOverride", RGBtoINT(190, 190, 190));
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(shield, "m_Glow.m_bFlashing", 3);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(shield, "m_Glow.m_iGlowType", 3);
		shield.SetOrigin(tank.GetOrigin() - Vector(0,0,120));
		if(tank.GetScriptScope().ShieldPoint <= 0)
			tank.GetScriptScope().ShieldPoint = 100;
		if(!tank.GetScriptScope().HasShield)
			tank.GetScriptScope().HasShield = true;
	}
	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	dummy.ValidateScriptScope();
	RebuildShield(entity);
	dummy.GetScriptScope().SwitchShield <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!entity.IsValid() || IsTankDying(entity))
		{
			self.Kill();
			local ent = null;
			while(ent = Entities.FindByClassname(ent, "prop_dynamic"))
			{
				if(ent == null)
					break;
				if(!ent.IsValid())
					continue;
				if(ent.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && ent.GetMoveParent() == entity)
					ent.Kill();
			}
			return;
		}
		if(TankScope.ShieldPoint <= 0 && TankScope.HasShield)
		{
			TankScope.HasShield = false;
			local ent = null;
			while(ent = Entities.FindByClassname(ent, "prop_dynamic"))
			{
				if(ent == null)
					break;
				if(!ent.IsValid())
					continue;
				if(ent.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && ent.GetMoveParent() == entity)
					ent.Kill();
			}
			EmitSoundOn("Glass.Break", entity);
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(10, false, RebuildShield, entity);
		}
		return 0.5;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "SwitchShield");
}
/************************************************************************************************************/
/*                                          Immortal Tank                                                   */
/************************************************************************************************************/
::Immortality <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity.IsValid() && !IsTankDying(entity))
	{
		local TankScope = entity.GetScriptScope();
		if(TankScope != null && ("ImmTimer" in TankScope) && TankScope.ImmTimer > 0)
		{
			if(!("ovlclass" in TankScope))
			{
				if(TankScope.ImmTimer > 120)
					TankScope.ImmTimer = 120;
			}
			if(("ovlclass" in TankScope))
			{
				if(TankScope.ImmTimer > 80)
					TankScope.ImmTimer = 80;
			}
			TankScope.ImmTimer -= 1;
		}
		else
		{
			entity.TakeDamage(entity.GetHealth(), 4, null);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", 0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 0)
			return false;
		}
	}
	else
		return false;
}
::Nirvana <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;

	local SwiftProp =
	{
		classname = "info_particle_system",
		targetname = "samsara_par" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "charger_wall_impact_b",
		start_active = "1"
	}
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("SamsaraTank" in TankScope))
	{
		if(TankScope != null && ("TankLives" in TankScope) && TankScope.TankLives > 0)
		{
			if(entity.GetHealth() < (entity.GetMaxHealth() * 0.15) && TankScope.SamsaraTank)
			{
				TankScope.SamsaraTank = false;
				if(!("HasAbilities" in TankScope))
				{
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride",0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 0);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_glowColorOverride\", RGBtoINT(204,204,0))", 2.95, null, entity);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_iGlowType\",3)", 2.95, null, entity);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_nGlowRange\",8000)", 2.95, null, entity);
				}
				entity.SetFriction(5);
				entity.Extinguish();
				local pos = entity.GetOrigin();
				local ShieldProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Shield_prop);
				ShieldProp.SetOrigin(pos + Vector(0, 0, -120));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, ShieldProp);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, ShieldProp);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, ShieldProp);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_glowColorOverride", RGBtoINT(255, 178, 102));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_nGlowRange", 8000);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, ShieldProp, ShieldProp);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3, null, ShieldProp);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetHealth(self.GetMaxHealth())", 2.95, null, entity);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetFriction(1)", 0.1, null, entity);
				if(TankScope.DamageMulti < 2.0)
					TankScope.DamageMulti += 0.10;
				TankScope.TankLives -= 1;
				printl(TankScope.TankLives);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.GetScriptScope().SamsaraTank = true", 3, null, entity);
				EmitSoundOn("Glass.Break", entity);
			}
		}
	}
	else
		return false;
}
//-------------------------------------------------------Overlord----------------------------------------------------
::IncreaseImmortalTimer <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid() || IsTankDying(entity))
		return;

	local TankScope = entity.GetScriptScope();
	if(("ImmTimer" in TankScope) && TankScope.ImmTimer < 80)
		TankScope.ImmTimer += 1;
}
/************************************************************************************************************/
/*                                          Noxious/Acid Tank                                               */
/************************************************************************************************************/
::TankRockTable <- {};
::BurningAcid <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;
	local timer = TankPowerSetting.Acid.Acid_Interval;
	if(timer < 5)
		timer = 5;
	if(!IsTankDying(entity))
	{
		if(RandomInt(0, 100) > 70)
		{
			DropSpit(entity.GetOrigin());
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, BurningAcid, entity);
		}
		else
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, BurningAcid, entity);
	}
}
::AcidPath <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		local dmg = TankPowerSetting.Acid.Acid_Droplet_Damage;
		local interval = TankPowerSetting.Acid.Acid_Droplet_Damage_Interval;
		if(dmg < 2)
			dmg = 2;
		if(interval < 0.1)
			interval = 0.1;
		local acid_trail = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(AcidParticle);
		acid_trail.SetOrigin(entity.GetOrigin());
		local phurt = clone AcidPathDamage;
		phurt.damage = dmg;
		phurt.DamageDelay <- interval;
		local acid_dmg = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(phurt);
		acid_dmg.SetOrigin(acid_trail.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, acid_dmg);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5, null, acid_trail);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5, null, acid_dmg);
	}
}
::AcidArea <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local dmg = TankPowerSetting.Acid.Corrosive_Acid_Nova_Damage;
	local delay = TankPowerSetting.Acid.Corrosive_Acid_Nova_Damage_Interval;
	local timer = TankPowerSetting.Acid.Corrosive_Acid_Nova_Interval;
	if(dmg < 1)
		dmg = 1;
	if(delay < 0.1)
		delay = 0.1;
	if(timer < 5)
		timer = 5;
	local phurt =
	{
		classname = "point_hurt",
		targetname = "poison_hurt_" + UniqueString(),
		origin = Vector(0,0,0),
		angles = QAngle(0,0,0),
		damage = dmg,
		DamageType = 265216,
		DamageRadius = 100.0
		DamageDelay = delay,
	}
	local TankScope = entity.GetScriptScope();
	local pos = entity.GetOrigin() + Vector(0,0,54);
	if(("NoxiousTank" in TankScope) && !IsTankDying(entity))
	{
		local _ang = 0;
		for(local i = 0; i < 8; i++)
		{
			local acid = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(AcidParticle);
			acid.SetOrigin(SetPositionToGround(pos + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 300), acid));
			local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(phurt);
			NetProps.SetPropEntity(p_hurt, "m_hOwnerEntity", entity);
			p_hurt.SetOrigin(acid.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, acid, p_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0.01, null, p_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 13, null, acid);
			_ang += 45;
		}
		for(local j = 0; j < 13; j++)
		{
			local acid = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(AcidParticle);
			acid.SetOrigin(SetPositionToGround(pos + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 900), acid));
			local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(phurt);
			NetProps.SetPropEntity(p_hurt, "m_hOwnerEntity", entity);
			p_hurt.SetOrigin(acid.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, acid, p_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0.01, null, p_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 13, null, acid);
			_ang += 24;
		}
	}
	/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, AcidArea, entity);
}
::AcidParticle <-
{
	classname = "info_particle_system",
	targetname = "acd_par" + UniqueString(),
	origin = Vector(9999,9999,9999),
	angles = Vector(0,0,0),
	effect_name = "spitter_areaofdenial",
	start_active = "1"
}
::AcidPathDamage <-
{
	classname = "point_hurt",
	targetname = "acid_hurt" + UniqueString(),
	origin = Vector(0,0,0),
	angles = QAngle(0,0,0),
	damage = 2,
	DamageType = 265216,
	DamageRadius = 100.0
}
::RockEntity <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindTankRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in TankRockTable))
				TankRockTable[rock] <- rock.GetOrigin();
			else 
				TankRockTable[rock] = rock.GetOrigin();
		}
	}
	if(TankRockTable != null)
	{
		foreach(_rock, loc in TankRockTable)
		{
			if(!_rock.IsValid())
			{
				DropSpit(loc);
				delete TankRockTable[_rock];
				return false;
			}
		}
	}
}
::FindTankRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank)
			table.append(ent);
	}
	return table;
}
/************************************************************************************************************/
/*                                          Hydrofrost/Freezing Tank                                        */
/************************************************************************************************************/
::HydroLimit <- 0;
::FreezingTankSet <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;

	local aura_prop =
	{
		classname = "prop_dynamic"
		targetname = "frz_shd" + UniqueString()
		solid = 61
		rendermode = 3
		model = "models/props_unique/airport/atlas_break_ball.mdl"
		origin = Vector(0, 0, 0)
		angles = Vector(0, 0, 0)
	}
	local stream_par =
	{
		classname = "info_particle_system",
		targetname = "frz_eff" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "steam_manhole",
		start_active = "1"
	}
	local freezingmark = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",
	{	_light = "102 255 255"
		spotlight_radius = 600
		distance = 600
		brightness = 1
		style = 6
	});
	local TankScope = entity.GetScriptScope();
	freezingmark.SetOrigin(entity.GetOrigin());
	local icyshield = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(aura_prop);
	local stream = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(stream_par);
	stream.SetOrigin(entity.GetOrigin() + Vector(0,0,56));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, freezingmark);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, stream);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, icyshield);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, icyshield);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, icyshield);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, icyshield, icyshield);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(icyshield, "m_Glow.m_glowColorOverride", RGBtoINT(102, 255, 255));
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(icyshield, "m_Glow.m_nGlowRange", 99999);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(icyshield, "m_Glow.m_iGlowType", 3);
	if(!("HasAbilities" in TankScope))
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "102 255 255", 0, null, entity);
	
	/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 0.1);
	icyshield.SetOrigin(entity.GetOrigin() + Vector(0, 0, -120));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1.0)", 0.5, null, entity);
	
	if(!("HydroTank" in TankScope))
	{
		for(local i = 0; i < 22; i++)
		{
			local i_cystream = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(stream_par);
			i_cystream.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-140, 140), RandomInt(-140, 140), RandomInt(0, 34)));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, i_cystream);
		}
	}
	if(("HydroTank" in TankScope))
	{
		for(local i = 0; i < 14; i++)
		{
			local i_cystream = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(stream_par);
			i_cystream.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-140, 140), RandomInt(-140, 140), RandomInt(0, 34)));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, i_cystream);
		}
	}
}
::FreezingAura <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
	{
		foreach(obj in Players.Survivors())
		{
			local base_entity = obj.GetBaseEntity();
			if(GetGlowColor(base_entity) > 0)
			{
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 0);
			}
			if(NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") < 1.0)
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", 1.0);
			if(obj.GetFriction() > 1)
				obj.SetFriction(1);
			if(GetEntityColor(base_entity) == 3355648)
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, base_entity);
		}
		return false;
	}
	if(!IsTankDying(entity))
	{
		local IcyWave =
		{
			classname = "info_particle_system",
			targetname = "dheadicy_stream" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "explosion_huge_d",
			start_active = "1"
		}
		local IcyStream =
		{
			classname = "info_particle_system",
			targetname = "dheadicy_stream" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "steam_manhole",
			start_active = "1"
		}
		local TankScope = entity.GetScriptScope();
		local clone_stream = clone IcyStream;
		clone_stream["effect_name"] = "steam_manhole_b";
		local wave = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(IcyWave);
		wave.SetOrigin(entity.GetOrigin() + Vector(0,0,24));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.0, null, wave);
		foreach(obj in Players.AliveSurvivors())
		{
			if(obj.IsEntityValid())
			{
				local base_entity = obj.GetBaseEntity();
				if((obj.GetLocation() - entity.GetOrigin()).Length() < 600)
				{
					local stream = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(IcyStream);
					local stream_b = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_stream);
					local movespeed = ((obj.GetLocation() - entity.GetOrigin()).Length() * 0.001) + 0.39;
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", movespeed);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 204 204", 0, null, base_entity);
					stream.SetOrigin(base_entity.GetOrigin() + Vector(0,0, 50));
					stream_b.SetOrigin(base_entity.GetOrigin() + Vector(0,0, 50));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.0, null, stream);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.0, null, stream_b);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", RGBtoINT(0, 204, 204));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 3);
				}
				if((obj.GetLocation() - entity.GetOrigin()).Length() > 600)
				{
					if(GetGlowColor(base_entity) > 0)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 0);
					}
					if(GetEntityColor(base_entity) == 3355648)
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, base_entity);
					
					if(NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") + 0.1 < 1.0)
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") + 0.1);
					else
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", 1.0);
				}
			}
		}
		if(("HydroTank" in TankScope))
		{
			if(entity.IsOnFire())
				entity.Extinguish();

			foreach(object in Objects.OfClassnameWithin("inferno", entity.GetOrigin(), 250))
			{
				if(object.IsEntityValid())
					object.KillEntity();
			}
		}
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.6, false, FreezingAura, entity);
	}
	else
	{
		foreach(obj in Players.Survivors())
		{
			local base_entity = obj.GetBaseEntity();
			if(GetGlowColor(base_entity) > 0)
			{
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 0);
			}
			if(NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") < 1.0)
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", 1.0);
			
			if(obj.GetFriction() > 1)
				obj.SetFriction(1);
			
			if(GetEntityColor(base_entity) == 3355648)
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, base_entity);
		}
		local shield_ent = null;
		while(shield_ent = Entities.FindByClassname(shield_ent, "prop_dynamic"))
		{
			if(shield_ent && shield_ent.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && shield_ent.GetMoveParent() == entity)
				shield_ent.Kill();
		}
	}
}
::HydroImapct <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		if(HydroLimit > 0)
			HydroLimit = 0;
		return false;
	}
	local dmg = TankPowerSetting.Freezing.Hydro_Circular_Bomb_Damage;
	if(dmg < 2)
		dmg = 2;
	local water_eff =
	{
		classname = "info_particle_system",
		targetname = "explode_eff" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "weapon_pipebomb_water_splash",
		start_active = "1"
	}
	local phurt =
	{
		classname = "point_hurt",
		targetname = "hurt_you" + UniqueString(),
		origin = Vector(0,0,0),
		angles = QAngle(0,0,0),
		damage = dmg,
		DamageType = 64,
		DamageRadius = 110.0
	}
	if(!IsTankDying(entity))
	{
		local end_dis = 700;
		local start_dis = 400;
		local vecOrigin, vecDirection, dist, dir;
		local vecStartOrigin = entity.GetOrigin();
		local d_dist = (end_dis - start_dis) / 8;
		local ang_del = 2 * PI / 8;
		local ang_rotate = 0;
		for(dist = start_dis; dist < end_dis; dist += d_dist)
		{
			for(dir = 0; dir < 2 * PI; dir += ang_del)
			{
				vecDirection = Vector(cos(dir + ang_rotate), sin(dir + ang_rotate), 0);
				if ((vecStartOrigin + vecDirection).LengthSqr() >= dist * dist - 10)
				{
					vecOrigin = vecStartOrigin + vecDirection * dist;
					local explosion = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(water_eff);
					explosion.SetOrigin(SetPositionToGround(vecOrigin, explosion));
					local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(phurt);
					p_hurt.SetOrigin(explosion.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.5, null, explosion);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
					foreach(object in Objects.OfClassnameWithin("inferno", explosion.GetOrigin(), 200))
					{
						if(object.IsEntityValid())
							object.KillEntity();
					}
				}
			}
			ang_rotate += 0.0872665;
		}
		EmitSoundOn("ambient/water/water_splash3.wav", entity);
	}
}
::HydroBomb <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;

	local _prop =
	{
		targetname = "ball_prop" + UniqueString()
		solid = 61
		rendermode = 3
		disableshadows = true
		disablereceiveshadows = true
		model = "models/props_unique/airport/atlas_break_ball.mdl"
		origin = "0 0 0"
		angles = "0 0 0"
	}
	local hydrop =
	{
		targetname = "hydrop_" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "weapon_grenadelauncher_water_splash",
		start_active = "0"
	}
	local timer = TankPowerSetting.Freezing.Hydro_Push_Interval;
	if(timer < 5)
		timer = 5;
	local TankScope = entity.GetScriptScope();
	if((("HydroTank" in TankScope) || ("dheadtank" in TankScope)) && !IsTankDying(entity))
	{
		entity.Extinguish();
		local _ang = 0;
		for(local i = 0; i < 6; i++)
		{
			local hybom = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", hydrop);
			local Hydbomb = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", _prop);
			Hydbomb.SetOrigin(entity.GetOrigin() + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 64.0));
			local pos = entity.GetOrigin() + VectorFromQAngle(entity.GetAngles() + QAngle(0,_ang,0), 1200.0);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, Hydbomb);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, Hydbomb);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, Hydbomb, Hydbomb);
			MoveEntityForward(Hydbomb, pos, 1.25);
			Hydbomb.ValidateScriptScope();
			Hydbomb.GetScriptScope().SplashInterval <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(self.IsValid())
				{
					hybom.SetOrigin(SetPositionToGround(self.GetOrigin(), self));
					EmitSoundOn("ambient/water/water_splash1.wav", self);
					foreach(object in Players.All())
					{
						if(object.GetPlayerType() != 8 && object.IsEntityValid() && (object.GetLocation() - hybom.GetOrigin()).Length() < 200)
						{
							local obj = object.GetBaseEntity();
							local direction = object.GetLocation() - self.GetOrigin() + Vector(0, 0, 200);
							local impulse = direction.Scale(350 / direction.Length());
							object.Push(impulse);
						}
					}
					foreach(object in Objects.OfClassnameWithin("inferno", self.GetOrigin(), 200))
					{
						if(object.IsEntityValid())
							object.KillEntity();
					}
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0.03, null, hybom);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.5, null, hybom);
					return 0.75;
				}
				else
					return 1;
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(Hydbomb, "SplashInterval");
			_ang += 60;
		}
	}
	if(!("dheadtank" in TankScope))
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, HydroBomb, entity);
}
::HydroRockTable <- {};
::hydroRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in HydroRockFinder(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in HydroRockTable))
				HydroRockTable[rock] <- rock.GetOrigin();
			else 
				HydroRockTable[rock] = rock.GetOrigin();
		}
	}
	if(HydroRockTable != null)
	{
		foreach(_rock, loc in HydroRockTable)
		{
			if(!_rock.IsValid())
			{
				FreezingSpot(loc, tank);
				delete HydroRockTable[_rock];
				return false;
			}
		}
	}
}
//----------------------------------------------------------------Overlord-----------------------------------------------------
::FreezingAuraOvl <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(ent == null || !ent.IsValid() || IsTankDying(ent))
		return false;

	local stream = ["steam_manhole", "steam_manhole_b"];
	local water_eff =
	{
		targetname = "explode_eff" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "weapon_pipebomb_water_splash",
		start_active = "1"
	}
	local IcyStream =
	{
		targetname = "dheadicy_stream" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "steam_manhole",
		start_active = "1"
	}
	local phurt =
	{
		targetname = "hurt_you" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		damage = TankPowerSetting.Freezing.Overlord_Hydro_Mine_Damage,
		DamageType = 64,
		DamageRadius = 120.0
	}
	for(local i = 0; i < 15; ++i)
	{
		IcyStream.effect_name = stream[RandomInt(0, 1)];
		local streamy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", IcyStream);
		streamy.SetAngles(QAngle(0, RandomInt(-359,360), RandomInt(-359, 360)));
		streamy.SetOrigin(ent.GetOrigin() + Vector(RandomInt(-140, 140), RandomInt(-140, 140), RandomInt(0, 34)));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, ent, streamy);
	}
	local range = TankPowerSetting.Freezing.Overlord_Freezing_Range;
	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().Freezingfunc <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!self.IsValid())
			return 1;

		if(ent.IsValid() && !IsTankDying(ent))
		{
			if(ent.IsOnFire())
				ent.Extinguish();

			foreach(entity in Players.All())
			{
				if(entity.IsEntityValid() && (entity.GetLocation() - ent.GetOrigin()).Length() < range && entity.GetBaseEntity() != ent)
				{
					if(entity.GetFriction() == 1.0)
						entity.SetFriction(30.0);

					if(GetGlowColor(entity.GetBaseEntity()) == 0 && GetGlowColor(entity.GetBaseEntity()) != 16757350)
					{
						local base_ent = entity.GetBaseEntity();
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_glowColorOverride", RGBtoINT(102,178,255));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_nGlowRange", 8000);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_iGlowType", 3);
					}
				}
				else if(entity.IsEntityValid() && (entity.GetLocation() - ent.GetOrigin()).Length() > range && entity.GetBaseEntity() != ent)
				{
					if(entity.GetFriction() > 1.0)
						entity.SetFriction(1.0);

					local base_ent = entity.GetBaseEntity();
					if(GetGlowColor(base_ent) > 0)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_nGlowRange", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_iGlowType", 0);
					}
				}
			}
			foreach(object in Objects.OfClassnameWithin("inferno", ent.GetOrigin(), 200))
			{
				if(object.IsEntityValid())
					object.KillEntity();
			}
		}
		else
		{
			foreach(entity in Players.All())
			{
				if(entity.IsEntityValid() && entity.GetBaseEntity() != ent)
				{
					local base_ent = entity.GetBaseEntity();
					if(entity.GetFriction() > 1.0)
						entity.SetFriction(1.0);
					if(GetGlowColor(base_ent) > 0)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_nGlowRange", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_ent, "m_Glow.m_iGlowType", 0);
					}
				}
			}
			self.Kill();
		}
		return 0.1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "Freezingfunc");
	local hydro = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	hydro.ValidateScriptScope();
	local scope = hydro.GetScriptScope();
	scope.range <- 0;
	local ang_del = 2 * PI / 8;
	local ang_rotate = 0;
	scope.HydroWall <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(ent.IsValid() && !IsTankDying(ent))
		{
			local end_dis = 400 + scope.range;
			local start_dis = 300 + scope.range;
			local vecOrigin, vecDirection, dist, dir;
			local vecStartOrigin = ent.GetOrigin();
			local d_dist = (end_dis - start_dis) / 8;
			if(scope.range < 1400)
			{
				for(dist = start_dis; dist < end_dis; dist += d_dist)
				{
					for(dir = 0; dir < 2 * PI; dir += ang_del)
					{
						vecDirection = Vector(cos(dir + ang_rotate), sin(dir + ang_rotate), 0);
						if ((vecStartOrigin + vecDirection).LengthSqr() >= dist * dist - 10)
						{
							vecOrigin = vecStartOrigin + vecDirection * dist;
							local water = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", water_eff);
							water.SetOrigin(SetPositionToGround(vecOrigin, water));
							local p_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", phurt);
							p_hurt.SetOrigin(water.GetOrigin());
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, water);
							p_hurt.Kill()
							foreach(object in Objects.OfClassnameWithin("inferno", water.GetOrigin(), 200))
							{
								if(object.IsEntityValid())
									object.KillEntity();
							}
						}
					}
					ang_rotate += 0.0872665;
				}
				scope.range += 250;
				EmitSoundOn("ambient/water/water_splash3.wav", ent);
				return 1.3;
			}
			else if(scope.range >= 1400)
			{
				self.Kill();
				return 1;
			}
		}
		else if(!ent.IsValid() || IsTankDying(ent))
		{
			self.Kill();
			return 1;
		}
		return 1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(hydro, "HydroWall");
}
::HydroRockFinder <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("HydroTank" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
::FreezingSpot <- function(location, entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local cloneprop =
	{
		classname = "info_particle_system",
		targetname = "freezing_spot" + UniqueString(),
		origin = Vector(9999,9999,9999),
		angles = Vector(0,0,0),
		effect_name = "steam_manhole",
		start_active = "1"
	}
	for(local i = 0; i < 10; i++)
	{
		local xrock = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(cloneprop);
		xrock.SetOrigin(SetPositionToGround(location + Vector(RandomInt(-180, 180), RandomInt(-180, 180), RandomInt(0, 40)), xrock));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7.1, null, xrock);
	}
	local freezingmark = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",
	{	_light = "102 255 255"
		spotlight_radius = 300
		distance = 300
		brightness = 1
		style = 6
	});
	local fr_timer = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_relay", {});
	freezingmark.SetOrigin(SetPositionToGround(location, freezingmark))
	fr_timer.SetOrigin(SetPositionToGround(location, fr_timer));
	fr_timer.ValidateScriptScope();
	local scope = fr_timer.GetScriptScope()
	scope.timer <- 7.0;
	scope.thinkfunc <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(scope.timer > 0)
		{
			foreach(player in Players.AliveSurvivors())
			{
				local bplayer = player.GetBaseEntity();
				if((player.GetLocation() - fr_timer.GetOrigin()).Length() <= 200 && entity.IsValid() && (player.GetLocation() - entity.GetOrigin()).Length() > 600)
				{
					if(player.IsEntityValid() && !player.IsIncapacitated())
					{
						if(GetEntityColor(bplayer) != 3289856)
						{
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 205 205", 0, null, bplayer);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "DoEntFire(\"!self\",\"Color\",\"255 255 255\", 0, null, self)", 7.1, null, bplayer);
						}
						if(NetProps.GetPropFloat(bplayer, "m_flLaggedMovementValue") >= 1.0)
						{
							/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(bplayer, "m_flLaggedMovementValue", 0.6);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1.0)", 7.1, null, bplayer);
						}
						if(GetGlowColor(bplayer) != 13487360)
						{
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bplayer, "m_Glow.m_glowColorOverride", RGBtoINT(0, 205, 205));
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bplayer, "m_Glow.m_iGlowType", 3);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_glowColorOverride\", 0)", 7.1, null, bplayer);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_iGlowType\", 3)", 7.1, null, bplayer);
						}
					}
				}
			}
			scope.timer -= 0.1
			return 0.1;
		}
		else
		{
			foreach(player in Players.Survivors())
			{
				local basePlayer = player.GetBaseEntity();
				if(GetGlowColor(basePlayer) == 13487360)
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, bplayer);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(basePlayer, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(basePlayer, "m_Glow.m_iGlowType", 0);
					if(NetProps.GetPropFloat(bplayer, "m_flLaggedMovementValue") < 1.0)
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(bplayer, "m_flLaggedMovementValue", 1.0);
				}
			}
			if(self.IsValid())
				self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(fr_timer, "thinkfunc");
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7.1, null, fr_timer);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7.1, null, freezingmark);
}
/************************************************************************************************************/
/*                                           Authority Tank                                                 */
/************************************************************************************************************/
::DheadeTankRockTable <- {};
::AuthoTankLimit <- 0;
::DheadRockThrow <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in DheadFindTankRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in DheadeTankRockTable))
				DheadeTankRockTable[rock] <- rock.GetOrigin();
			else 
				DheadeTankRockTable[rock] = rock.GetOrigin();
		}
	}
	if(DheadeTankRockTable != null)
	{
		foreach(_rock, loc in DheadeTankRockTable)
		{
			if(!_rock.IsValid())
			{
				local RanNum = RandomInt(0, 3);
				if(RanNum == 0)
				{
					DropSpit(loc);
					delete DheadeTankRockTable[_rock];
					return false;
				}
				if(RanNum == 1)
				{
					SpawnBigMeteor(loc);
					delete DheadeTankRockTable[_rock];
					return false;
				}
				if(RanNum == 2)
				{
					DheadVomitBomb(loc);
					delete DheadeTankRockTable[_rock];
					return false;
				}
				if(RanNum == 3)
				{
					ExplosiveDetonate(loc);
					delete DheadeTankRockTable[_rock];
					return false;
				}
			}
		}
	}
}
::DheadFindTankRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("dheadtank" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
::AuthorityEffect <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(tank == null || !tank.IsValid() || IsTankDying(tank))
	{
		if(AuthoTankLimit > 0)
			AuthoTankLimit = 0;
		return;
	}
	local TankScope = tank.GetScriptScope();
	if(("dheadtank" in TankScope) && !IsTankDying(tank))
	{
		local part_a =
		{
			targetname = "ath_wave" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			effect_name = "gas_explosion_ground_wave",
			start_active = "0"
		}
		local StringTarget = "cpoori_" + UniqueString();
		local phurt =
		{
			targetname = "hurt_you_" + UniqueString(),
			origin = "0 0 0",
			angles = "0 0 0",
			damage = 6,
			DamageType = 8,
			DamageRadius = 130.0
		}
		local ltarget = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_target", { targetname = StringTarget, spawnflags = 0});
		local light = clone part_a;
		light.effect_name = "storm_lightning_01";
		light.cpoint1 <- StringTarget;
		local thunder = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", light);
		local p_hurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", phurt);
		local wave_range = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", part_a);
		wave_range.SetOrigin(tank.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, tank, wave_range);
		wave_range.ValidateScriptScope();
		wave_range.GetScriptScope().RefireEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(tank.IsValid() && !IsTankDying(tank))
			{
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, self);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.5, null, self);
				foreach(player in Players.AliveSurvivors())
				{
					if(player.IsEntityValid() && !IsTankDying(tank) && (player.GetLocation() - tank.GetOrigin()).Length() < 120 && RandomInt(0, 100) > 90 )
					{
						local direction = player.GetLocation() - tank.GetOrigin() + Vector(0, 0, 90);
						local impulse = direction.Scale(700 / direction.Length());
						player.Push(impulse);
					}
				}
				if(RandomInt(0, 100) > 50)
				{
					local pos = tank.GetOrigin();
					ltarget.SetOrigin(pos + Vector(RandomInt(-300, 300),RandomInt(-300, 300),0));
					thunder.SetOrigin(ltarget.GetOrigin() + Vector(0,0,1600));
					EmitSoundOn("ambient/weather/thunderstorm/lightning_strike_3.wav", tank);	
					p_hurt.SetOrigin(ltarget.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, thunder);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.5, null, thunder);
				}
				if(RandomInt(0, 100) > 97)
				{
					for(local i = 0; i < RandomInt(1,3); i++)
						ZSpawn({ type = RandomInt(1, 6), pos = tank.GetOrigin() + Vector(RandomInt(-100, 100), RandomInt(-100, 100), 0)});

					local target = Utils.GetRandValueFromArray(GetNearbySurvivors(tank, 1600));
					if(target != null && target.IsValid())
						OrbitalStrike(target.GetOrigin());
				}
				return 0.6;
			}
			else
			{
				ltarget.Kill();
				p_hurt.Kill();
				thunder.Kill();
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(wave_range, "RefireEffect");
		
	}
}
::AbsoluteAuthority <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!tank.IsValid())
		return;

	tank.ValidateScriptScope();
	local TankScope = tank.GetScriptScope();
	local chance = 2;
	if(!IsTankDying(tank) && ("dheadtank" in TankScope))
	{
		if(chance > 0) //lazy to remove.
		{
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(12, false, AbsoluteAuthority, tank);
			local RandomSkill = RandomInt(0, 6);
			if(RandomSkill != -1) //changed from switch to if() and too lazy to remove this so i put condition like that
			{
				if(RandomSkill == 0)
				{
					DearheadIllusion(tank);
				}
				if(RandomSkill == 1)
				{
					if(("DheadIcyTimer" in TankScope) && TankScope.DheadIcyTimer > 0)
						TankScope.DheadIcyTimer <- 0;
					local aura_prop =
					{
						classname = "prop_dynamic"
						targetname = "dhead_shield_ice" + UniqueString()
						solid = 61
						rendermode = 3
						model = "models/props_unique/airport/atlas_break_ball.mdl"
						origin = Vector(0, 0, 0)
						angles = Vector(0, 0, 0)
					}
					local stream_par =
					{
						classname = "info_particle_system",
						targetname = "frz_eff" + UniqueString(),
						origin = Vector(0, 0, 0),
						angles = Vector(0,0,0),
						effect_name = "steam_manhole",
						start_active = "1"
					}
					local icyshield = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(aura_prop);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, icyshield);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, icyshield);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, tank, icyshield);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, icyshield, icyshield);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(icyshield, "m_Glow.m_glowColorOverride", RGBtoINT(0, 204, 204));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(icyshield, "m_Glow.m_nGlowRange", 99999);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(icyshield, "m_Glow.m_iGlowType", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(icyshield, "m_Glow.m_bFlashing", 3);
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(tank, "m_flLaggedMovementValue", 0.1);
					icyshield.SetOrigin(tank.GetOrigin() + Vector(0, 0, -120));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1.0)", 0.5, null, tank);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 8.2, null, icyshield);
					for(local i = 0; i < 22; i++)
					{
						local i_cystream = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(stream_par);
						i_cystream.SetOrigin(tank.GetOrigin() + Vector(RandomInt(-140, 140), RandomInt(-140, 140), 0));
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, tank, i_cystream);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 8.2, null, i_cystream);
					}
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, false, DheadIcyAura, tank);
				}
				if(RandomSkill == 2)
				{
					MeguminExplosions(tank);
				}
				if(RandomSkill == 3)
				{
					if(("DheadElectricFieldTimer" in TankScope) && TankScope.DheadElectricFieldTimer > 0)
						TankScope.DheadElectricFieldTimer <- 0;
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.1, true, ElectricField, tank);
				}
				if(RandomSkill == 4)
				{
					HellfirePillar(tank);
				}
				if(RandomSkill == 5)
				{
					DheadBlackHole(tank);
				}
				if(RandomSkill == 6)
				{
					HydroBomb(tank);
				}
			}
		}
		else
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(12, false, AbsoluteAuthority, tank);
	}
}
::AuthoNirvana <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("dheadtank" in TankScope))
	{
		if(("autholive" in TankScope) && TankScope.autholive > 0)
		{
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(204,204,0));
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType",3);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange",8000);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_glowColorOverride\", 0)", 7, null, entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_iGlowType\",0)", 7, null, entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_nGlowRange\",0)", 7, null, entity);
			entity.SetFriction(5);
			entity.Extinguish();
			local pos = entity.GetOrigin();
			local ShieldProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Shield_prop);
			ShieldProp.SetOrigin(pos + Vector(0, 0, -120));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, ShieldProp);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, ShieldProp);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, ShieldProp);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_glowColorOverride", RGBtoINT(255, 178, 102));
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_nGlowRange", 8000);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ShieldProp, "m_Glow.m_iGlowType", 3);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, ShieldProp, ShieldProp);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 7, null, ShieldProp);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetHealth(self.GetMaxHealth())", 6.9, null, entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetFriction(1)", 0.1, null, entity);
			TankScope.autholive -= 1;
			EmitSoundOn("Glass.Break", entity);
		}
	}
}
::DheadBlackHole <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!tank.IsValid())
		return false;

	local blackhole_prop =
	{
		classname = "prop_dynamic"
		targetname = "dheadblack_hole" + UniqueString()
		solid = 61
		rendermode = 3
		glowstate = 3
		glowrange = 0
		glowcolor = Vector(255, 255, 255)
		model = "models/props_unique/airport/atlas_break_ball.mdl"
		origin = Vector(0, 0, 0)
		angles = Vector(0, 0, 0)
	}
	local TankScope = tank.GetScriptScope();
	if(!IsTankDying(tank) && ("dheadtank" in TankScope))
	{
		local Black_hole_prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(blackhole_prop);
		Black_hole_prop.SetOrigin(tank.GetOrigin());
		Black_hole_prop.ValidateScriptScope();
		local BlackHoleScope = Black_hole_prop.GetScriptScope();
		BlackHoleScope.Isblack_hole <- true;
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, Black_hole_prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "255", 0, null, Black_hole_prop);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, Black_hole_prop, Black_hole_prop);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Black_hole_prop, "m_Glow.m_bFlashing", 2);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(Black_hole_prop, "m_Glow.m_iGlowType", 3);
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(3.5, false, DheadDeactivateBlackHole, {tank = tank, prop = Black_hole_prop});
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, true, DheadEventHorizon, Black_hole_prop);
		tank.SetFriction(2);
	}
}
::DheadDeactivateBlackHole <- function(params)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = params.tank;
	local bh = params.prop;
	if(!IsTankDying(entity))
		entity.SetFriction(1);

	local BlackHoleScope = bh.GetScriptScope();
	if(bh != null && BlackHoleScope != null && "Isblack_hole" in BlackHoleScope && BlackHoleScope.Isblack_hole)
		BlackHoleScope.Isblack_hole <- false;

	if(bh.GetModelName() == "models/props_unique/airport/atlas_break_ball.mdl" && bh.GetMoveParent() == null && !BlackHoleScope.Isblack_hole)
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, bh);
}
::DheadEventHorizon <- function(prop)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local BlackHoleScope = prop.GetScriptScope();
	if(prop != null && BlackHoleScope != null && "Isblack_hole" in BlackHoleScope && BlackHoleScope.Isblack_hole)
	{
		foreach(object in Objects.AroundRadius(prop.GetOrigin(), 1300.0))
		{
			if(object && object.GetClassname() == "player" && GetDistanceToGround(object.GetLocation(), object.GetBaseEntity()) <= 15.0)
				object.SetVelocity(object.GetVelocity() + (object.GetLocation() - prop.GetOrigin()) * -0.30);
		}
	}
	else
		return false;
}
::DheadIcyAura <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!tank.IsValid())
		return false;

	tank.ValidateScriptScope();
	local TankScope = tank.GetScriptScope();
	if(!("DheadIcyTimer" in TankScope))
		TankScope.DheadIcyTimer <- 0;

	if(("dheadtank" in TankScope) && !IsTankDying(tank) && TankScope.DheadIcyTimer < 8)
	{
		TankScope.DheadIcyTimer += 0.5;
		local IcyWave =
		{
			classname = "info_particle_system",
			targetname = "dheadicy_stream" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "explosion_huge_d",
			start_active = "1"
		}
		local IcyStream =
		{
			classname = "info_particle_system",
			targetname = "dheadicy_stream" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "steam_manhole",
			start_active = "1"
		}
		local clone_stream = clone IcyStream;
		clone_stream["effect_name"] = "steam_manhole_b";
		local wave = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(IcyWave);
		wave.SetOrigin(tank.GetOrigin() + Vector(0,0,24));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.0, null, wave);
		foreach(obj in Players.AliveSurvivors())
		{
			if(obj.IsEntityValid())
			{
				local base_entity = obj.GetBaseEntity();
				if((obj.GetLocation() - tank.GetOrigin()).Length() < 600 && !obj.IsDead())
				{
					local stream = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(IcyStream);
					local stream_b = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_stream);
					local movespeed = ((obj.GetLocation() - tank.GetOrigin()).Length() * 0.001) + 0.39;
					/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", movespeed);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 204 204", 0, null, base_entity);
					stream.SetOrigin(base_entity.GetOrigin() + Vector(0,0, 50));
					stream_b.SetOrigin(base_entity.GetOrigin() + Vector(0,0, 50));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.0, null, stream);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.0, null, stream_b);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", RGBtoINT(0, 204, 204));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 3);
				}
				if((obj.GetLocation() - tank.GetOrigin()).Length() > 600)
				{
					if(GetGlowColor(base_entity) == 13421568)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 0);
					}
					if(GetEntityColor(base_entity) == 3355648)
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, base_entity);

					if(NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") + 0.1 < 1.0)
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") + 0.1);
					else
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", 1.0);
				}
			}
		}
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DheadIcyAura, tank);
	}
	else
	{
		foreach(obj in Players.Survivors())
		{
			local base_entity = obj.GetBaseEntity();
			if(GetGlowColor(base_entity) == 13421568)
			{
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_entity, "m_Glow.m_iGlowType", 0);
			}
			if(GetEntityColor(base_entity) == 3355648)
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, base_entity);

			if(NetProps.GetPropFloat(base_entity, "m_flLaggedMovementValue") < 1.0)
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(base_entity, "m_flLaggedMovementValue", 1.0);
		}
	}
}
::ElectricField <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(tank == null || !tank.IsValid() || IsTankDying(tank))
		return false;

	tank.ValidateScriptScope();
	local TankScope = tank.GetScriptScope();
	if(!("DheadElectricFieldTimer" in TankScope))
		TankScope.DheadElectricFieldTimer <- 0;

	if(("dheadtank" in TankScope) && !IsTankDying(tank) && TankScope.DheadElectricFieldTimer < 1.7)
	{
		local loc = tank.GetOrigin() + Vector(RandomInt(-500, 500), RandomInt(-500, 500), RandomInt(24, 180));
		local elecprop =
		{
			classname = "info_particle_system",
			targetname = "elef" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "electrical_arc_01_system",
			start_active = "1"
		}
		local elecprop_a =
		{
			classname = "info_particle_system",
			targetname = "elef_a" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "sparks_generic_random",
			start_active = "1"
		}
		local elchurt = clone DheadPointHurt;
		elchurt["damage"] = 3;
		elchurt["DamageType"] = 8;
		for(local i = 0; i < 3; i++)
		{
			local el_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(elchurt);
			local elect = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(elecprop);
			local elect_a = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(elecprop_a);
			elect.SetOrigin(loc);
			elect_a.SetOrigin(loc);
			elect.SetAngles(QAngle(RandomInt(-180, 180), RandomInt(-180, 180), RandomInt(-180, 180)));
			elect_a.SetAngles(QAngle(RandomInt(-180, 180), RandomInt(-180, 180), RandomInt(-180, 180)));
			el_hurt.SetOrigin(elect.GetOrigin());
			EmitSoundOn("ambient.electrical_zap_1", elect);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, el_hurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, elect);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, elect_a);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.4, null, el_hurt);
		}
		TankScope.DheadElectricFieldTimer += 0.1;

	}
	else
		return false;
}
::BigMeteorEffect <- function(bmeteor)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(bmeteor == null || !bmeteor.IsValid())
		return;
	
	local fire = clone EffectTemplate;
	fire.effect_name = "gas_explosion_ground_fire_glow";
	fire.start_active = "0";
	fire.targetname = "bmet_fire_" + UniqueString();
	local met_fire_tail = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", fire);
	met_fire_tail.SetOrigin(bmeteor.GetOrigin() + Vector(60,0,-80));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, bmeteor, met_fire_tail);
	bmeteor.ValidateScriptScope();
	bmeteor.GetScriptScope().RefireEffect <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(self.IsValid())
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, met_fire_tail);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, met_fire_tail);
			return 0.3;
		}
	}
}
::SpawnBigMeteor <- function(location)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local BigMeteorRock =
	{
		classname = "prop_dynamic"
		targetname = "bmet_rock" + UniqueString()
		solid = 61
		rendermode = 3
		model = "models/props/cs_militia/militiarock01.mdl"
		origin = Vector(0, 0, 0)
		angles = Vector(0, 0, 0)
	}
	local Meteor = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(BigMeteorRock);
	local dist = GetDistanceToGround(location, Meteor);
	Meteor.SetOrigin(location + Vector(0,0, 1800));
	Meteor.SetAngles(QAngle(65,0,0));
	local fire =
	{
		classname = "info_particle_system",
		targetname = "bmet_fire" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "gas_explosion_ground_fire_smoke",
		start_active = "1"
	}
	local fire_b =
	{
		classname = "info_particle_system",
		targetname = "bmet_fire_b" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "fire_large_01",
		start_active = "1"
	}
	local met_fire_tail = g_ModeScript.g_ModeScript.CreateSingleSimpleEntityFromTable(fire);
	local met_fire_tail_b = g_ModeScript.g_ModeScript.CreateSingleSimpleEntityFromTable(fire_b);
	met_fire_tail.SetOrigin(Meteor.GetOrigin() + Vector(100,0,-20));
	met_fire_tail_b.SetOrigin(Meteor.GetOrigin() + Vector(70,0,-110));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, Meteor, met_fire_tail);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, Meteor, met_fire_tail_b);
	/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, BigMeteorEffect, Meteor);
	if(dist < 120.0)
	{
		MoveEntityForward(Meteor, location, 2.0);
	}
	else
	{
		location = SetPositionToGround(location, Meteor);
		MoveEntityForward(Meteor, location, 2.0);
	}
	//DoEntFire("!self", "Kill", "", 7.5, null, Meteor);
}
::DearheadIllusion <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!tank.IsValid())
		return false;

	tank.ValidateScriptScope();
	local TankScope = tank.GetScriptScope();
	if(("dheadtank" in TankScope) && !IsTankDying(tank) && ("dheadtank" in TankScope))
	{
		if(!("DeerheadIllusion" in TankScope) || !TankScope.DeerheadIllusion)
			TankScope.DeerheadIllusion <- true;

		if(("DeerheadIllusion" in TankScope) && TankScope.DeerheadIllusion)
		{
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.02, true, DeerheadGhostProp, tank);
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.2, false, StopDheadIllusion, tank);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(tank, "m_flLaggedMovementValue", 3.8);
			//tank.__KeyValueFromInt("renderfx", 6);
		}
		local illueffect =
		{
			classname = "info_particle_system",
			targetname = "illeff" + UniqueString(),
			origin = Vector(0, 0, 0),
			angles = Vector(0,0,0),
			effect_name = "charger_wall_impact_b",
			start_active = "1"
		}
		local effect_b = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(illueffect);
		local effect = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(DheadEffect);
		effect.SetOrigin(tank.GetOrigin());
		effect_b.SetOrigin(tank.GetOrigin() + Vector(0,0,24));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, effect);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, effect_b);
	}
}
::DeerheadGhostProp <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!tank.IsValid())
		return false;

	local TankScope = tank.GetScriptScope();
	if(("dheadtank" in TankScope) && ("DeerheadIllusion" in TankScope) && TankScope.DeerheadIllusion && !IsTankDying(tank))
	{
		local GhostProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(DheadTankGhost);
		local pos = tank.GetOrigin();
		local Anim = NetProps.GetPropInt(tank, "m_nSequence");
		GhostProp.SetOrigin(pos);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, GhostProp, GhostProp);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(GhostProp, "m_nSequence", Anim);
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(GhostProp, "m_flPlaybackRate", 2.3);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "120", 0, null, GhostProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.45, null, GhostProp);
	}
	else
	{
		//tank.__KeyValueFromInt("renderfx", 0);
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(tank, "m_flLaggedMovementValue", 1.0);
		return false;
	}
}
::StopDheadIllusion <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local TankScope = tank.GetScriptScope();
	if(("DeerheadIllusion" in TankScope) && TankScope.DeerheadIllusion)
		TankScope.DeerheadIllusion <- false;
}
::DheadVomitBomb <- function(location)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local cloneprop =
	{
		classname = "info_particle_system",
		targetname = "vomit_dhead" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "boomer_explode",
		start_active = "1"
	}
	local vomit_bomb = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(cloneprop);
	vomit_bomb.SetOrigin(location);
	EmitSoundOn("BoomerZombie.Detonate", vomit_bomb);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.5, null, vomit_bomb);
	foreach(object in Players.All())
	{
		if(object.IsEntityValid() && !object.IsDead() && object.GetPlayerType() != 8 && (object.GetLocation() - location).Length() < 200)
			object.Vomit();
	}
}
::DheadEffect <-
{
	classname = "info_particle_system",
	targetname = "illu_eff_a" + UniqueString(),
	origin = Vector(0, 0, 0),
	angles = Vector(0,0,0),
	effect_name = "charger_wall_impact",
	start_active = "1"
}
::DheadTankGhost <-
{
	classname = "prop_dynamic"
	targetname = "dheadtank_ghost" + UniqueString()
	rendermode = 3
	solid = 61
	model = "models/infected/hulk.mdl"
	origin = Vector(0, 0, 0)
	angles = Vector(0, 0, 0)
}
::DheadPointHurt <-
{
	classname = "point_hurt",
	targetname = "dheadhurt_you" + UniqueString(),
	origin = Vector(0,0,0),
	angles = QAngle(0,0,0),
	damage = 2,
	DamageType = 64,
	DamageRadius = 120.0
}
/*************************************************************************************************************************/
/*														Necromancer/Shaman Tank											 */
/*************************************************************************************************************************/
::CallUndead <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!ent.IsValid() || IsTankDying(ent))
		return;

	ZSpawn({type = 10, pos = ent.GetOrigin()});
	/* Timers.AddTimer */ KirinSTToggle_AddTimer(RandomInt(45, 60), false, CallUndead, ent);
}
::ConvertInfected <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local SmokeParticle =
	{
		classname = "info_particle_system",
		targetname = "smoke_par" + UniqueString(),
		origin = Vector(0,0,0),
		angles = Vector(0,0,0),
		effect_name = "smoker_smokecloud_cheap",
		start_active = "1"
	}
	local witchspawner =
	{
		classname = "info_zombie_spawn"
		population = "witch"
		offer_tank = 0
		targetname = "necro_witch_spawner" + UniqueString()
	}
	local smoke = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(SmokeParticle);
	local position = ent.GetOrigin();
	smoke.SetOrigin(position);
	local wspawner = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(witchspawner);
	wspawner.ConnectOutput("OnSpawnWitch", "SetNecroWitch");
	wspawner.SetOrigin(position);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SpawnZombie", "", 0, null, wspawner);
	wspawner.ValidateScriptScope();
	local witch_hp = TankPowerSetting.Necromancer.Necro_Witch_Health_Reduction;
	if(witch_hp > 0.9)
		witch_hp = 0.9;
	else if(witch_hp < 0)
		witch_hp = 0.01;
	wspawner.GetScriptScope().SetNecroWitch <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		foreach(witch in Objects.OfClassnameWithin("witch", wspawner.GetOrigin(), 180.0))
		{
			local base_witch = witch.GetBaseEntity();
			if(witch.IsEntityValid() && !("NecroWitch" in base_witch.GetScriptScope()))
			{
				base_witch.ValidateScriptScope();
				base_witch.GetScriptScope().NecroWitch <- KirinSTToggle_ScopeValue(base_witch.GetScriptScope(), "NecroWitch", true);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_witch, "m_Glow.m_glowColorOverride", RGBtoINT(102,204,0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_witch, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_witch, "m_Glow.m_iGlowType", 2);
				witch.DecreaseHealth(witch.GetMaxHealth() * witch_hp);
			}
		}
	}
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, wspawner);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, smoke);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", 0);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 0);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 0);
	ent.Kill();
}
::NecroSmoke <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;

	if(!IsTankDying(entity))
	{
		local SmokeParticle =
		{
			classname = "info_particle_system",
			targetname = "necro_par" + UniqueString(),
			origin = Vector(0,0,0),
			angles = Vector(0,0,0),
			effect_name = "vomit_jar_c",
			start_active = "1"
		}
		local smoke = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(SmokeParticle);
		smoke.SetOrigin(entity.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, smoke);
		smoke.ValidateScriptScope();
		smoke.GetScriptScope().RefireEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!self.IsValid())
				return 1;
			if(IsTankDying(entity))
			{
				self.Kill();
				return 1;
			}
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, smoke);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 17, null, smoke );
			return 18;
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(smoke, "RefireEffect");
	}
}
::NecromancerAura <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;
	
	local aura_range = TankPowerSetting.Necromancer.Necromancer_Effect_Range;
	if(aura_range < 200.0)
		aura_range = 200.0;
	if(!IsTankDying(entity))
	{
		foreach(object in Objects.AroundRadius(entity.GetOrigin(), aura_range))
		{
			if(object.IsEntityValid())
			{
			if(object.GetClassname() == "infected")
			{
				local obj = object.GetBaseEntity();
				obj.ValidateScriptScope();
				local EntScope = obj.GetScriptScope();
					if(!("NecroCommon" in EntScope) && !("NecroOvlCommon" in EntScope) && !("SpawnSpecial" in EntScope))
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(102,204,0));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.ValidateScriptScope();
						obj.GetScriptScope().NecroCommon <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "NecroCommon", true);
					}
					if(("NecroCommon" in obj.GetScriptScope() && (obj.GetOrigin() - entity.GetOrigin()).Length() > aura_range))
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
						delete obj.GetScriptScope().NecroCommon;
					}
				}
				if(object.GetClassname() == "player" && object.GetPlayerType() != 8 && object.GetPlayerType() != 9)
				{
					local obj = object.GetBaseEntity();
					if(GetGlowColor(obj) <= 1)
					{
						local obj = object.GetBaseEntity();
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(102,204,0));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 3);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_flLaggedMovementValue", 2.2);
						object.IncreaseHealth(object.GetMaxHealth() * 0.5);
					}
				}
			}
		}
		foreach(special in Players.Infected())
		{
			if(special.IsEntityValid() && special.GetPlayerType() != 8)
			{
				if((special.GetLocation() - entity.GetOrigin()).Length() > aura_range)
				{
					local obj = special.GetBaseEntity();
					if(GetGlowColor(obj) == 52326)
					{
						if(NetProps.GetPropFloat(obj, "m_flLaggedMovementValue") > 1)
							/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(obj, "m_flLaggedMovementValue", 1.0);

						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
					}
				}
			}
		}
	}
	else if(IsTankDying(entity))
	{
		foreach(object in Objects.AroundRadius(entity.GetOrigin(), 9999.0))
		{
			if(object.IsEntityValid())
			{
				if(object.GetClassname() == "infected")
				{
					local obj = object.GetBaseEntity();
					if(("NecroCommon" in obj.GetScriptScope()))
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
						delete obj.GetScriptScope().NecroCommon;
					}
				}
				if(object.GetClassname() == "player" && object.GetPlayerType() != 8 && object.GetPlayerType() != 9)
				{
					local obj = object.GetBaseEntity();
					if(GetGlowColor(obj) == 52326)
					{
						if(NetProps.GetPropFloat(obj, "m_flLaggedMovementValue") > 1)
							/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(obj, "m_flLaggedMovementValue", 1.0);

						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 0);
						if(object.GetHealth() > object.GetMaxHealth())
							object.SetHealth(object.GetMaxHealth());

					}
				}
			}
		}
		return false;
	}
	else
		return false;
}
::ActivateShamanCurse <- function(entity, curse = null)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(curse == null || !entity.IsValid())
		return;

	local particle_prop =
	{
		classname = "info_particle_system",
		targetname = "prop_shaman" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "",
		start_active = "1"
	}
	local point_h =
	{
		classname = "point_hurt",
		targetname = "sha_hurt" + UniqueString(),
		origin = Vector(0,0,0),
		angles = QAngle(0,0,0),
		damage = 0,
		DamageType = 0,
		DamageDelay = 0.0,
		DamageRadius = 0.0
	}
	if(curse == "bomb")
	{
		particle_prop.effect_name = "gas_explosion_fireballsmoke";
		local clone_b = clone particle_prop;
		clone_b.effect_name = "gas_explosion_fireball";
		local mt_explode_a = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
		local mt_explode_b = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_b);
		point_h.damage = 6;
		point_h.DamageRadius = 240.0;
		point_h.DamageType = 64;
		local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(point_h);
		p_hurt.SetOrigin(mt_explode_a.GetOrigin());
		mt_explode_a.SetOrigin(entity.GetOrigin());
		mt_explode_b.SetOrigin(entity.GetOrigin());
		EmitSoundOn("BaseGrenade.Explode", mt_explode_a);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, mt_explode_a);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, mt_explode_b);
	}
	if(curse == "fire")
	{
		particle_prop.effect_name = "fire_large_01";
		point_h.damage = 4;
		point_h.DamageRadius = 120.0;
		point_h.DamageType = 8;
		point_h.DamageDelay = 0.5;
		local sha_par = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
		local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(point_h);
		sha_par.SetOrigin(entity.GetOrigin());
		p_hurt.SetOrigin(sha_par.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, sha_par);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOff", "", 5.5, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.6, null, p_hurt);
	}
	if(curse == "acid")
	{
		particle_prop.effect_name = "spitter_areaofdenial";
		point_h.damage = 2;
		point_h.DamageRadius = 120.0;
		point_h.DamageType = 265216;
		point_h.DamageDelay = 0.3;
		local sha_par = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
		sha_par.SetOrigin(entity.GetOrigin());
		local p_hurt = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(point_h);
		p_hurt.SetOrigin(sha_par.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 4.5, null, sha_par);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOff", "", 4.5, null, p_hurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 4.6, null, p_hurt);
	}
	if(curse == "gas")
	{
		particle_prop.effect_name = "aircraft_destroy_engineSmoke1";
		local sha_par = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
		sha_par.SetOrigin(entity.GetOrigin());
		sha_par.ValidateScriptScope();
		local scope = sha_par.GetScriptScope();
		scope.PoisonGasThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(self.IsValid())
			{
				foreach(ents in Players.AliveSurvivors())
				{
					if((ents.GetLocation() - self.GetOrigin()).Length() < 130)
					{
						ents.DecreaseHealth(1);
						if(ents.GetHealthBuffer() < 100 && !ents.IsIncapacitated() && (ents.GetHealth() + ents.GetHealthBuffer()) <= ents.GetMaxHealth())
							ents.SetHealthBuffer(ents.GetHealthBuffer() + 1);
					}
				}
				return 0.5;
			}
			else
				return 1;
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(sha_par, "PoisonGasThink");
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 6.5, null, sha_par);
	}
	if(curse == "mutate")
	{
		particle_prop.effect_name = "smoker_smokecloud_cheap";
		local sha_par = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(particle_prop);
		sha_par.SetOrigin(entity.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, sha_par);
		ZSpawn({ type = RandomInt(1, 6), pos = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0)});
		entity.Kill();
	}
}
::ShamanBuff <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("ShamanTank" in TankScope))
	{
		foreach(object in Objects.AroundRadius(entity.GetOrigin(), 1000.0))
		{
			if(object.IsEntityValid())
			{
				local obj = object.GetBaseEntity();
				obj.ValidateScriptScope();
				if(object.GetClassname() == "infected" && !("ShamanBuff" in obj.GetScriptScope()))
				{
					local RanBuff = RandomInt(0, 4);
					if(RanBuff == 0)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(255,51,51));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.GetScriptScope().ShamanBuff <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "ShamanBuff", true);
						obj.GetScriptScope().BuffBomb <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "BuffBomb", true);
					}
					if(RanBuff == 1)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(204,102,0));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.GetScriptScope().ShamanBuff <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "ShamanBuff", true);
						obj.GetScriptScope().BuffFire <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "BuffFire", true);
					}
					if(RanBuff == 2)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(127,0,255));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.GetScriptScope().ShamanBuff <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "ShamanBuff", true);
						obj.GetScriptScope().BuffGas <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "BuffGas", true);
					}
					if(RanBuff == 3)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(51,51,255));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.GetScriptScope().ShamanBuff <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "ShamanBuff", true);
						obj.GetScriptScope().BuffMut <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "BuffMut", true);
					}
					if(RanBuff == 4)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(0,255,0));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.GetScriptScope().ShamanBuff <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "ShamanBuff", true);
						obj.GetScriptScope().BuffAcid <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "BuffAcid", true);
					}
				}
			}
		}
	}
	else
		return false;
}
//-----------------------------------------------------------Overlord----------------------------------------------------
::NecroOvlDeathCurse <- function(loc)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local particle_tem =
	{
		targetname = "ovl_fire_ball" + UniqueString(),
		origin = "9999 9999 9999",
		angles = "0 0 0",
		effect_name = "",
		start_active = "1"
	}
	local PointHurt_tem =
	{
		targetname = "hellhurt_spot" + UniqueString(),
		origin = "9999 9999 9999",
		damage = 2,
		DamageDelay = 0.3,
		DamageType = 8,
		DamageRadius = 120.0
	}
	local Rand = RandomInt(0, 2);
	if(Rand == 0)
	{
		particle_tem.effect_name = "fire_large_01";
		local particle = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", particle_tem);
		particle.SetOrigin(loc);
		local phurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", PointHurt_tem);
		phurt.SetOrigin(particle.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "",0,null,phurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "",6,null,particle);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "",6,null,phurt);
	}
	if(Rand == 1)
	{
		particle_tem.effect_name = "gas_explosion_fireball";
		local particle = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", particle_tem);
		particle.SetOrigin(loc);
		PointHurt_tem.damage = RandomInt(8, 14);
		PointHurt_tem.DamageType = 64;
		PointHurt_tem.DamageRadius = 250.0;
		local phurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", PointHurt_tem);
		phurt.SetOrigin(particle.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "",0,null,phurt);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "",0.5,null,particle);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "",0.1,null,phurt);
	}
	if(Rand == 2)
		DropSpit(loc);
}
::ConvertInfectedOvl <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local SmokeParticle =
	{
		targetname = "smoke_par" + UniqueString(),
		origin = "9999 9999 9999",
		angles = "0 0 0",
		effect_name = "smoker_smokecloud_cheap",
		start_active = "1"
	}
	local Spawner =
	{
		population = "witch"
		offer_tank = 0
		targetname = "necro_witch_spawner" + UniqueString()
	}
	local smoke = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", SmokeParticle);
	local position = ent.GetOrigin();
	smoke.SetOrigin(position);
	if(("SpawnSpecial" in ent.GetScriptScope()))
	{
		ZSpawn({ type = RandomInt(1, 6), pos = ent.GetOrigin()});
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, smoke);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", 0);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 0);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 0);
		ent.Kill();
		return;
	}
	local wspawner = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_zombie_spawn", Spawner);
	wspawner.ConnectOutput("OnSpawnWitch", "SetNecroWitch");
	wspawner.SetOrigin(position);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SpawnZombie", "", 0, null, wspawner);
	wspawner.ValidateScriptScope();
	wspawner.GetScriptScope().SetNecroWitch <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		foreach(witch in Objects.OfClassnameWithin("witch", wspawner.GetOrigin(), 180.0))
		{
			local base_witch = witch.GetBaseEntity();
			if(witch.IsEntityValid() && !("NecroWitch" in base_witch.GetScriptScope()))
			{
				base_witch.ValidateScriptScope();
				base_witch.GetScriptScope().NecroWitchOvl <- KirinSTToggle_ScopeValue(base_witch.GetScriptScope(), "NecroWitchOvl", true);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_witch, "m_Glow.m_glowColorOverride", RGBtoINT(255,0,0));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_witch, "m_Glow.m_nGlowRange", 9999);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(base_witch, "m_Glow.m_iGlowType", 2);
				if(Convars.GetStr("z_difficulty").tolower() == "impossible")
					witch.DecreaseHealth(witch.GetMaxHealth() * 0.3);
			}
		}
	}
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, wspawner);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, smoke);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", 0);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 0);
	/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 0);
	ent.Kill();
}
::NecroOvlAura <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		foreach(object in Objects.AroundRadius(entity.GetOrigin(), 4000.0))
		{
			if(object.IsEntityValid())
			{
				if(object.GetClassname() == "infected")
				{
					local obj = object.GetBaseEntity();
					local EntScope = obj.GetScriptScope();
					if(!("NecroCommon" in EntScope) && !("NecroOvlCommon" in EntScope) && !("SpawnSpecial" in EntScope) && RandomInt(0, 100) >= 20)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(255,0,0));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.ValidateScriptScope();
						obj.GetScriptScope().NecroOvlCommon <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "NecroOvlCommon", true);
					}
					else if(!("NecroCommon" in EntScope) && !("NecroOvlCommon" in EntScope) && !("SpawnSpecial" in EntScope))
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(255,200,0));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						obj.ValidateScriptScope();
						obj.GetScriptScope().SpawnSpecial <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "SpawnSpecial", true);
					}
				}
				if(object.GetClassname() == "player" && object.GetPlayerType() != 8 && object.GetPlayerType() != 9)
				{
					local obj = object.GetBaseEntity();
					if(GetGlowColor(obj) <= 1)
					{
						local obj = object.GetBaseEntity();
						obj.ValidateScriptScope();
						obj.GetScriptScope().NecOvlCurse <- KirinSTToggle_ScopeValue(obj.GetScriptScope(), "NecOvlCurse", true);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_glowColorOverride", RGBtoINT(198,0,0));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_nGlowRange", 9999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_iGlowType", 2);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_Glow.m_bFlashing", 2);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(obj, "m_flLaggedMovementValue", 2.8);
						object.IncreaseHealth(object.GetMaxHealth() * 1.0);
					}
				}
			}
		}
	}
}
/*************************************************************************************************************************/
/*														Legion/Mech Tank												 */
/*************************************************************************************************************************/
::LegionTankLimit <- 0;
::LegionLaserShort <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;

	if(!IsTankDying(entity))
	{
		local _prop =
		{
			classname = "prop_dynamic"
			targetname = "ball_prop" + UniqueString()
			solid = 61
			rendermode = 3
			glowstate = 3
			glowrange = 0
			glowcolor = Vector(180,0,0)
			model = "models/props_unique/airport/atlas_break_ball.mdl"
			origin = Vector(0, 0, 0)
			angles = Vector(0, 0, 0)
			disableshadow = 1
		}
		local dmg = TankPowerSetting.Mech.Red_Laser_Damage.tointeger();
		local dmg_delay = TankPowerSetting.Mech.Red_Laser_Interval;
		if(dmg < 1)
			dmg = 1;
		if(dmg_delay < 0.1)
			dmg_delay = 0.1;
		local ls_shortball = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_prop);
		ls_shortball.SetOrigin(entity.GetOrigin() + Vector(0,0,75));
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(ls_shortball, "m_flModelScale", 0.2);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, ls_shortball);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, ls_shortball);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, ls_shortball);
		local Laser = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_relay", {targetname = "laser_shooter_short"});
		Laser.SetOrigin(entity.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, Laser);
		local range = 300.0;
		Laser.ValidateScriptScope();
		Laser.GetScriptScope().LaserThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(entity.IsValid() && !IsTankDying(entity))
			{
				local target_class = { player = 0, infected = 0, witch = 0 };
				local target = Utils.GetRandValueFromArray(Objects.AroundRadius(entity.GetOrigin(), range));
				if(entity.IsOnFire() && ("LegionTank" in entity.GetScriptScope()))
					entity.Extinguish();

				if(target.IsEntityValid() && target.GetClassname() in target_class && (target.GetLocation() - entity.GetOrigin()).Length() < range)
				{
					if(target.GetClassname() == "player" && target.GetPlayerType() != 8)
					{
						DebugDrawLine_vCol(entity.GetOrigin() + Vector(0,0,110), target.GetLocation() + Vector(0,0,55), Vector(255,0,0), true, 0.5);
						target.Hurt(dmg, 8);
					}
					else if(target.GetClassname() != "player")
					{
						DebugDrawLine_vCol(entity.GetOrigin() + Vector(0,0,110), target.GetLocation() + Vector(0,0,55), Vector(255,0,0), true, 0.5);
						target.Hurt(10, 8);
					}
					return dmg_delay;
				}
			}
			else if(!entity.IsValid() || IsTankDying(entity))
			{
				if(ls_shortball.IsValid())
					ls_shortball.Kill();
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(Laser, "LaserThink");
	}
}
::LegionLaserBeam <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity))
	{
		local _prop =
		{
			classname = "prop_dynamic"
			targetname = "missile_prop" + UniqueString()
			solid = 0
			rendermode = 3
			glowstate = 3
			glowcolor = Vector(255,255,255)
			glowrange = 0
			model = "models/props_urban/roof_tower001.mdl"
			origin = Vector(0, 0, 0)
			angles = Vector(0, 0, 0)
			disableshadow = 1
		}
		local laserbeam =
		{
			classname = "env_laser"
			targetname = "beam" + UniqueString()
			origin = Vector(0,0,0)
			rendercolor = "255 0 0"
			texture = "sprites/laserbeam.spr"
			renderamt = "150"
			TextureScroll = 100
			damage = 1
			width = 0.5
			LaserTarget = ""
			spawnflags = 48
		}
		local target = Utils.GetRandValueFromArray(GetNearbySurvivors(entity, 800));
		if(target != null && target.IsValid())
		{
			local SentryProp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_prop);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SentryProp, "m_flModelScale", 0.3);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, SentryProp);
			SentryProp.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80,80), 0));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, SentryProp);
			local stringname = "laser_target" + UniqueString();
			local endtarget = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {targetname = stringname});
			endtarget.SetOrigin(target.GetOrigin() + Vector(0,0,54));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, target, endtarget);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, endtarget);
			laserbeam.LaserTarget = endtarget.GetName();
			local beam = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(laserbeam);
			beam.SetOrigin(SentryProp.GetOrigin() + Vector(-7,0,80));
			NetProps.SetPropEntity(beam, "m_hOwnerEntity", entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, beam);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.2, null, beam);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.2, null, endtarget);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 2.2, null, SentryProp);
		}
	}
}
::LegionAirStrike <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(entity.IsValid() && !IsTankDying(entity))
	{
		local TankScope = entity.GetScriptScope();
		local target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
		local air_point = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target" {});
		air_point.SetOrigin(target.GetLocation());
		air_point.ValidateScriptScope();
		local air_scope = air_point.GetScriptScope();
		air_scope.Missiles <- RandomInt(3,5);
		if(("LegionTank" in TankScope))
			air_scope.Missiles = RandomInt(8, 11);
		air_scope.AirStrikeThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(air_scope.Missiles > 0)
			{
				local AirMark = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",
				{
					_light = "180 0 0"
					spotlight_radius = 300
					distance = 500
					brightness = 2
					style = 11
				});
				AirMark.SetOrigin(SetPositionToGround(air_point.GetOrigin() + Vector(RandomInt(-200, 200), RandomInt(-200, 200), 24), AirMark));
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(5, false, CallMissile, AirMark);
				air_scope.Missiles -= 1;
				return 0.25;
			}
			else if(air_scope.Missiles <= 0)
			{
				EmitSoundOn("animation/jets/jet_by_05_lr.wav", entity)
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(air_point, "AirStrikeThink");
	}
}
::CallMissile <- function(mark)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!mark.IsValid())
		return;

	local _prop =
	{
		classname = "prop_dynamic"
		targetname = "missile_prop" + UniqueString()
		solid = 61
		rendermode = 3
		model = "models/missiles/f18_agm65maverick.mdl"
		origin = Vector(0, 0, 0)
		angles = QAngle(0, 0, 0)
	}
	local missile = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_prop);
	missile.SetOrigin(mark.GetOrigin() + Vector(0, RandomInt(-180, 180), 1800));
	missile.SetAngles(missile.GetAngles() + QAngleFromVector(mark.GetOrigin(), 45));
	MoveEntityForward(missile, mark.GetOrigin() + Vector(0,0,24), 0.55);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1, null, mark);
}
::LegionFlaskSentry <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		if(LegionTankLimit > 0)
			LegionTankLimit = 0;
		return false;
	}
	if(("LegionTank" in entity.GetScriptScope()) && !IsTankDying(entity))
	{
		local _prop =
		{
			targetname = "flak_tower" + UniqueString()
			solid = 0
			rendermode = 3
			glowstate = 3
			glowcolor = Vector(201,139,78)
			glowrange = 0
			model = "models/props_urban/roof_tower001.mdl"
			origin = "0 0 0"
			angles = "0 0 0"
			disableshadow = 1
		}
		local SentryProp = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic",_prop);
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SentryProp, "m_flModelScale", 0.3);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, SentryProp);
		SentryProp.SetOrigin(entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80,80), 0));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, SentryProp);
		SentryProp.ValidateScriptScope();
		local flakscope = SentryProp.GetScriptScope();
		flakscope.RefireThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			local target = Utils.GetRandValueFromArray(GetNearbySurvivors(SentryProp, 800));
			if(self.IsValid() && target != null && target.IsValid())
			{
				local stringname = "flak_target" + UniqueString();
				local endtarget = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {targetname = stringname});
				endtarget.SetOrigin(SentryProp.GetOrigin() + Vector(-7,8,80));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, endtarget);
				local pos = TraceFlakSentry(endtarget, target);
				MoveEntityForward(endtarget, pos, 0.1);
				EmitSoundOn("50cal.Fire", SentryProp);
				return 0.7;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(SentryProp, "RefireThink");
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 12, null, SentryProp);
	}
}
::LegionRockTable <- {};
::LegionRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindLegionRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in LegionRockTable))
				LegionRockTable[rock] <- rock.GetOrigin();
			else 
				LegionRockTable[rock] = rock.GetOrigin();
		}
	}
	if(LegionRockTable != null)
	{
		foreach(_rock, loc in LegionRockTable)
		{
			if(!_rock.IsValid())
			{
				OrbitalStrike(loc);
				delete LegionRockTable[_rock];
				return false;
			}
		}
	}
}
::FindLegionRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("LegionTank" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
::OrbitalStrike <- function(location)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	::BeamPos <- [0, 30, 60, 90, 120, 150, 180, 210, 240, 270, 300, 330];
	local _spr =
	{
		targetname = "Ion_sprite" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1,
		scale = 0.55,
		framerate = 10,
		rendermode = 9,
		GlowProxySize = 0.9,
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
	local pos = location;
	local launcher = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_script", {});
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, launcher);
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	launcher.SetOrigin(g_ModeScript.SetPositionToGround(location, launcher));
	LScope.PhaseB <- 0;
	local ionground = clone EffectTemplate;
	ionground.targetname = "ion_ground_rumble" + UniqueString();
	ionground.effect_name = "tank_ground_pound";
	delete ionground.cpoint1;
	launcher.GetScriptScope().IonCannonLauncher <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(LScope.PhaseB < BeamPos.len())
		{
			local sprite = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("env_sprite",_spr)
			sprite.SetOrigin(pos + Vector(RandomInt(-400, 400),RandomInt(-400, 400), RandomInt(0, 250)));
			g_ModeScript.MoveEntityForward(sprite, sprite.GetOrigin() + Vector(0,0,RandomInt(300, 600)), 1.6);
			local Index = BeamPos[LScope.PhaseB];
			local CenterPos = self.GetOrigin() + g_ModeScript.VectorFromQAngle(self.GetAngles() + QAngle(0, Index, 0), RandomFloat(250.0, 350.0));
			local b_dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {targetname = "Ion_Child_Target" + UniqueString()});
			b_dummy.SetOrigin(CenterPos + Vector(0,0,1300));
			
			local IonParticle = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("beam", bm);
			IonParticle.SetOrigin(CenterPos + Vector(0,0,-20));
			NetProps.SetPropEntity(IonParticle, "m_hEndEntity", b_dummy)
			NetProps.SetPropVector(IonParticle, "m_vecEndPos", b_dummy.GetOrigin());
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fWidth", 2.0)
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fEndWidth", 2.0)
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fAmplitude", 0.0)
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fHaloScale", 2.0)
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(IonParticle, "m_nBeamFlags", 640)
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(IonParticle, "m_fEffects", 9)
			IonParticle.SetModel("sprites/glow_test02.vmt");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "2", 0.1, null, IonParticle);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, IonParticle, b_dummy);
			g_ModeScript.MoveEntityForward(IonParticle, self.GetOrigin() + Vector(0,0,-20), 1.0);
			local ionspr = clone _spr;
			ionspr.scale = 0.25;
			ionspr.GlowProxySize = 1.5;
			ionspr.renderamt = 240;
			ionspr.HDRColorScale = 1.0;
			local IonChildSpr = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("env_sprite", ionspr);
			IonChildSpr.SetOrigin(IonParticle.GetOrigin() + Vector(0,0,23));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, IonParticle, IonChildSpr);
			local iground = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", ionground);
			iground.SetOrigin(IonChildSpr.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, IonChildSpr, iground);
			if(!("IonGroundThink" in IonChildSpr.GetScriptScope()))
			{
				IonChildSpr.ValidateScriptScope();
				IonChildSpr.GetScriptScope().IonGroundThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, iground);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.3, null, iground);
					return 0.35
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(IonChildSpr, "IonGroundThink");
			}
			IonParticle.ValidateScriptScope();
			if(!("MoveThink" in IonParticle.GetScriptScope()))
			{
				IonParticle.GetScriptScope().MoveThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					if(!IonParticle.IsValid())
						return 1;
					NetProps.SetPropVector(IonParticle, "m_vecEndPos", b_dummy.GetOrigin());
					return  0.03;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(IonParticle, "MoveThink");
			}
			LScope.PhaseB++;
			if(LScope.PhaseB == 6 && !("PhaseC" in LScope))
				LScope.PhaseC <- true;
			return 0.2;
		}
		if(("PhaseC" in LScope) && LScope.PhaseC)
		{
			delete LScope.PhaseC;
			local IonMark = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",
			{	
				_light = "0 100 255",
				spotlight_radius = 400,
				distance = 400,
				brightness = 1, 
				style = 6
			});
			local m_dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {targetname = "Ion_Child_Target"});
			m_dummy.SetOrigin(launcher.GetOrigin() + Vector(0,0,1300));
			bm.targetname = "Ion_Main_beam";
			
			local MainIon = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("beam", bm);
			MainIon.SetOrigin(m_dummy.GetOrigin());
			IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
			NetProps.SetPropEntity(MainIon, "m_hEndEntity", launcher);
			NetProps.SetPropVector(MainIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fWidth", 255.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fAmplitude", 0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fEndWidth", 255.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fHaloScale", 2.0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(MainIon, "m_nBeamFlags", 640);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(MainIon, "m_fEffects", 9);
			MainIon.SetModel("sprites/glow09.vmt");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "255", 0.1, null, MainIon);
			MainIon.ValidateScriptScope();
			for(local i = 0; i < 2; ++i)
			{
				local SubIon = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("beam", bm);
				SubIon.SetOrigin(m_dummy.GetOrigin());
				IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
				NetProps.SetPropEntity(SubIon, "m_hEndEntity", launcher);
				NetProps.SetPropVector(SubIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fWidth", 255.0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fAmplitude", 0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fEndWidth", 255.0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fHaloScale", 2.0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(SubIon, "m_nBeamFlags", 640);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(SubIon, "m_fEffects", 9);
				SubIon.SetModel("sprites/glow09.vmt");
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "255", 0.1, null, SubIon);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3.1, null, SubIon);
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
				local main_light = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("env_sprite", milight);
				main_light.SetOrigin(m_dummy.GetOrigin());
				local bot_light = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("env_sprite", misprite);
				bot_light.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, main_light);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, bot_light);
				MainIon.GetScriptScope().Explosion <- 8;
				MainIon.GetScriptScope().Launched <- false;
				MainIon.GetScriptScope().ExplodeThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					local ion_ground = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", ionground);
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
						local IonShake = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("env_shake", shake);
						MainIon.GetScriptScope().Launched = true;
						local hurt = clone HurtTemplate;
						hurt.DamageRadius = 400;
						hurt.DamageType = 64;
						hurt.damage = 30;
						local Explosion = clone EffectTemplate;
						Explosion.effect_name = "explosion_huge_d";
						local explode = clone EffectTemplate;
						explode.effect_name = "explosion_huge";
						local phurt = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("point_hurt", hurt);
						for(local i = 0; i < 2; ++i)
						{
							local exp1 = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", Explosion);
							local exp2 = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", explode);
							exp1.SetOrigin(launcher.GetOrigin() + Vector(0,0,3));
							exp2.SetOrigin(launcher.GetOrigin() + Vector(0,0,3));
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, exp1);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, exp2);
						}
						phurt.SetOrigin(launcher.GetOrigin());
						EmitSoundOn("explode_1", launcher);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "StartShake", "", 0, null, IonShake);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3, null, IonShake);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, phurt);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, phurt);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, MainIon);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, IonMark);
						return 1;
					}
					MainIon.GetScriptScope().Explosion++;
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.35, null, ion_ground);
					return 0.5;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(MainIon, "ExplodeThink");
			}
			if(self.IsValid())
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, self);
			return 1;
		}
		return 0.1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(launcher, "IonCannonLauncher");
}
//-------------------------------------------------------Overlord----------------------------------------------------------
::LaserDefense <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;
	
	local bm = 
	{
		targetname = "laser_beam" + UniqueString(),
		NoiseAmplitude = 0,
		origin = "9999 9999 9999",
		rendercolor = "255 50 50",
	}
	local envexplode = clone EffectTemplate;
	envexplode.targetname = "laser_def" + UniqueString();
	envexplode.effect_name = "gas_explosion_fireball";
	delete envexplode.cpoint1;
	local dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("logic_script", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().FireLaser <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!entity.IsValid() || IsTankDying(entity))
			self.Kill();
		if(!self.IsValid())
			return 1;
		if(entity.IsOnFire())
			entity.Extinguish();
		
		local targets = {infected = 0, witch = 0, player = 0};
		local dmg = TankPowerSetting.Mech.Overlord_Orbital_Laser_Damage;
		if(dmg < 2)
			dmg = 2;
		foreach(Obj in Objects.AroundRadius(entity.GetOrigin(), 200.0))
		{
			if(!Obj.IsEntityValid() || !(Obj.GetClassname() in targets))
				continue;
			if(Obj.GetClassname() == "player" && Obj.GetPlayerType() == 8)
				continue;
			
			local b_dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_target", {targetname = "laser_def_vec" + UniqueString()});
			b_dummy.SetOrigin(Obj.GetLocation() + Vector(0,0,1500));
			local laserbeam = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam", bm);
			laserbeam.SetOrigin(Obj.GetLocation());
			NetProps.SetPropEntity(laserbeam, "m_hEndEntity", b_dummy);
			NetProps.SetPropVector(laserbeam, "m_vecEndPos", b_dummy.GetOrigin());
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(laserbeam, "m_fWidth", 2.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(laserbeam, "m_fEndWidth", 2.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(laserbeam, "m_fAmplitude", 0.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(laserbeam, "m_fHaloScale", 2.0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(laserbeam, "m_nBeamFlags", 640);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(laserbeam, "m_fEffects", 9);
			laserbeam.SetModel("sprites/glow_test02.vmt");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "2", 0.1, null, laserbeam);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, laserbeam);
			local explosion = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", envexplode);
			explosion.SetOrigin(laserbeam.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, explosion);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, b_dummy);
			local hurt = clone HurtTemplate;
			if(Obj.GetClassname() != "player")
			{
				hurt.damage = 250;
				hurt.DamageRadius = 64;
				hurt.DamageType = 64;
				if(Obj.GetClassname() == "infected")
				{
					hurt.damage = 2;
					hurt.DamageRadius = 64;
					hurt.DamageType = 72;
				}
				local flame = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", hurt);
				flame.SetOrigin(Obj.GetLocation());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0.1, null, flame);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, flame);
			}
			else if(Obj.GetClassname() == "player")
			{
				hurt.damage = dmg;
				hurt.DamageRadius = 160;
				hurt.DamageType = 64;
				local bomb = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", hurt);
				bomb.SetOrigin(Obj.GetLocation());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0.1, null, bomb);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, bomb);
			}
			/* EntFire */ KirinSTToggle_EntFire("worldspawn", "RunScriptCode", "EmitAmbientSoundOn(\"ambient/explosions/explode_\" + RandomInt(1,3).tostring() + \".wav\", 1.0, 120, RandomInt(100,105), Entities.First())", 0.3, null);
			break;
		}
		local timer = TankPowerSetting.Mech.Overlord_Orbital_Laser_Interval;
		if(timer < 0.1)
			timer = 0.1;
		return timer
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "FireLaser")
}
::PoisonMissles <- function(loc)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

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
	local launcher = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_relay", {});
	launcher.SetOrigin(g_ModeScript.SetPositionToGround(loc, launcher));
	
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	LScope.PhaseA <- RandomInt(5, 7);
	LScope.ScudLauncherThink <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!self.IsValid())
			return 1;

		if(LScope.PhaseA > 0)
		{
			local pos = self.GetOrigin() + Vector(RandomInt(-600, 600),RandomInt(-600, 600), 0);
			local mprop = clone PDynamicProp;
			mprop.targetname = "scd_missile"+ UniqueString();
			mprop.model = "models/missiles/f18_agm65maverick.mdl";
			mprop.angles = "90 0 0";
			mprop.renderamt = 255;
			local missile = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", mprop);
			missile.SetOrigin(pos + Vector(0,0,1300));
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(missile, "m_flModelScale", 1.4);
			local tail = clone EffectTemplate;
			tail.effect_name = "fire_large_01";
			delete tail.cpoint1;
			local mtail = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", tail);
			mtail.SetOrigin(missile.GetOrigin() + Vector(0,-3,2));
			local mlight = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", _spr);
			mlight.SetOrigin(mtail.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, missile, mtail);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, missile, mlight);
			g_ModeScript.MoveEntityForward(missile, pos, 0.3);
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
	/* AddThinkToEnt */ KirinSTToggle_AddThink(launcher, "ScudLauncherThink");
}
::CreateIonCannon <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	
	::BeamPos <- [0, 30, 60, 90, 120, 150, 180, 210, 240, 270, 300, 330];
	local _spr =
	{
		targetname = "Ion_sprite" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1,
		scale = 0.55,
		framerate = 10,
		rendermode = 9,
		GlowProxySize = 0.9,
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
	local Target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
	if(Target == null)
		Target = ::VSLib.Player(entity);
	local pos = Target.GetLocation();
	local lncprop = clone PDynamicProp;
	local launcher = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", lncprop);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, launcher);
	launcher.SetHealth(99999);
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	launcher.SetOrigin(g_ModeScript.SetPositionToGround(pos, launcher));
	LScope.PhaseA <- 10.0;
	LScope.PhaseB <- 0;
	local ionground = clone EffectTemplate;
	ionground.targetname = "ion_ground_rumble" + UniqueString();
	ionground.effect_name = "tank_ground_pound";
	delete ionground.cpoint1;
	ionground.start_active = "0"
	launcher.GetScriptScope().IonCannonLauncher <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(LScope.PhaseA > 0)
		{
			local sprite = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite",_spr)
			sprite.SetOrigin(pos + Vector(RandomInt(-400, 400),RandomInt(-400, 400), RandomInt(0, 250)));
			g_ModeScript.MoveEntityForward(sprite, sprite.GetOrigin() + Vector(0,0,RandomInt(300, 600)), 1.8);
			LScope.PhaseA -= 0.5
			return 0.5;
		}
		if(LScope.PhaseA <= 0 && LScope.PhaseB < BeamPos.len())
		{
			local sprite = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite",_spr)
			sprite.SetOrigin(pos + Vector(RandomInt(-400, 400),RandomInt(-400, 400), RandomInt(0, 250)));
			g_ModeScript.MoveEntityForward(sprite, sprite.GetOrigin() + Vector(0,0,RandomInt(300, 600)), 1.8);
			local Index = BeamPos[LScope.PhaseB];
			local CenterPos = self.GetOrigin() + g_ModeScript.VectorFromQAngle(self.GetAngles() + QAngle(0, Index, 0), RandomFloat(250.0, 350.0));
			local b_dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_target", {targetname = "Ion_Child_Target" + UniqueString()});
			b_dummy.SetOrigin(CenterPos + Vector(0,0,1300));
			
			local IonParticle = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam", bm);
			IonParticle.SetOrigin(CenterPos + Vector(0,0,-20));
			NetProps.SetPropEntity(IonParticle, "m_hEndEntity", b_dummy);
			NetProps.SetPropVector(IonParticle, "m_vecEndPos", b_dummy.GetOrigin());
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fWidth", 2.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fEndWidth", 2.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fAmplitude", 0.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(IonParticle, "m_fHaloScale", 2.0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(IonParticle, "m_nBeamFlags", 640);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(IonParticle, "m_fEffects", 9);
			IonParticle.SetModel("sprites/glow_test02.vmt");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "2", 0.1, null, IonParticle);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, IonParticle, b_dummy);
			g_ModeScript.MoveEntityForward(IonParticle, self.GetOrigin() + Vector(0,0,-20), 1.3);
			local ionspr = clone _spr;
			ionspr.scale = 0.25;
			ionspr.GlowProxySize = 1.5;
			ionspr.renderamt = 240;
			ionspr.HDRColorScale = 1.0;
			local IonChildSpr = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", ionspr);
			IonChildSpr.SetOrigin(IonParticle.GetOrigin() + Vector(0,0,23));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, IonParticle, IonChildSpr);
			if(!("IonGroundThink" in IonChildSpr.GetScriptScope()))
			{
				IonChildSpr.ValidateScriptScope();
				local iground = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", ionground);
				iground.SetOrigin(IonChildSpr.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, IonParticle, iground);
				IonChildSpr.GetScriptScope().IonGroundThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.
	
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, iground);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.3, null, iground);
					return 0.35
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(IonChildSpr, "IonGroundThink");
			}
			IonParticle.ValidateScriptScope();
			if(!("MoveThink" in IonParticle.GetScriptScope()))
			{
				IonParticle.GetScriptScope().MoveThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					if(!IonParticle.IsValid())
						return 1;
					NetProps.SetPropVector(IonParticle, "m_vecEndPos", b_dummy.GetOrigin());
					return  0.03;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(IonParticle, "MoveThink");
			}
			LScope.PhaseB++;
			if(LScope.PhaseB >= 6 && !("PhaseC" in LScope))
				LScope.PhaseC <- true;
			return 0.3;
		}
		if(("PhaseC" in LScope) && LScope.PhaseC)
		{
			delete LScope.PhaseC;
			local IonMark = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("light_dynamic",
			{	
				_light = "0 100 255",
				spotlight_radius = 1200,
				distance = 1200,
				brightness = 1, 
				style = 6
			});
			local m_dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_target", {targetname = "Ion_Child_Target"});
			m_dummy.SetOrigin(launcher.GetOrigin() + Vector(0,0,1300));
			bm.targetname = "Ion_Main_beam";
			
			local MainIon = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam", bm);
			MainIon.SetOrigin(m_dummy.GetOrigin());
			IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
			NetProps.SetPropEntity(MainIon, "m_hEndEntity", launcher);
			NetProps.SetPropVector(MainIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fWidth", 255.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fAmplitude", 0.1);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fEndWidth", 255.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fHaloScale", 2.0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(MainIon, "m_nBeamFlags", 640);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(MainIon, "m_fEffects", 9);
			MainIon.SetModel("sprites/glow09.vmt");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "255", 0.1, null, MainIon);
			MainIon.ValidateScriptScope();
			for(local i = 0; i < 2; ++i)
			{
				local SubIon = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam", bm);
				SubIon.SetOrigin(m_dummy.GetOrigin());
				IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
				NetProps.SetPropEntity(SubIon, "m_hEndEntity", launcher);
				NetProps.SetPropVector(SubIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fWidth", 255.0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fAmplitude", 0.1);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fEndWidth", 255.0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fHaloScale", 2.0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(SubIon, "m_nBeamFlags", 640);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(SubIon, "m_fEffects", 9);
				SubIon.SetModel("sprites/glow09.vmt");
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "255", 0.1, null, SubIon);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 4.1, null, SubIon);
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
				local main_light = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", milight);
				main_light.SetOrigin(m_dummy.GetOrigin());
				local bot_light = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", misprite);
				bot_light.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, main_light);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, bot_light);
				MainIon.GetScriptScope().Explosion <- 6;
				MainIon.GetScriptScope().Launched <- false;
				MainIon.GetScriptScope().ExplodeThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					local ion_ground = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", ionground);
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
						local dmg = TankPowerSetting.Mech.Overlord_Orbital_Cannon_Damage;
						local aoe = TankPowerSetting.Mech.Overlord_Orbital_Cannon_AoE;
						if(dmg < 2)
							dmg = 2;
						if(aoe < 150)
							aoe = 150;
						local IonShake = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_shake", shake);
						MainIon.GetScriptScope().Launched = true;
						local hurt = clone HurtTemplate;
						hurt.DamageRadius = aoe;
						hurt.DamageType = 64;
						hurt.damage = dmg;
						local eplos = clone EffectTemplate;
						eplos.effect_name = "explosion_huge_d";
						delete eplos.cpoint1;
						local explode = clone EffectTemplate;
						explode.effect_name = "explosion_huge";
						delete explode.cpoint1;
						local phurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", hurt);
						for(local i = 0; i < 2; ++i)
						{
							local exp1 = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", eplos);
							local exp2 = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", explode);
							exp1.SetOrigin(launcher.GetOrigin() + Vector(0,0,3));
							exp2.SetOrigin(launcher.GetOrigin() + Vector(0,0,3));
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, exp1);
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, exp2);
						}
						phurt.SetOrigin(launcher.GetOrigin());
						EmitSoundOn("explode_1", launcher);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "StartShake", "", 0, null, IonShake);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 3, null, IonShake);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Hurt", "", 0, null, phurt);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, phurt);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, MainIon);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, IonMark);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.1, null, m_dummy);
						return 1;
					}
					MainIon.GetScriptScope().Explosion++;
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.35, null, ion_ground);
					return 0.5;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(MainIon, "ExplodeThink");
			}
			if(self.IsValid())
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 5.5, null, self);
			return 1;
		}
		return 0.1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(launcher, "IonCannonLauncher");
	local timer = TankPowerSetting.Mech.Overlord_Orbital_Cannon_Interval;
	if(timer < 5)
		timer = 5;
	/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, CreateIonCannon, entity);
}
::BeamIon <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	
	::LaserPos <- [0, 60, 120, 180, 240, 300];
	local bm = 
	{
		targetname = "Beam_Ion_child" + UniqueString(),
		NoiseAmplitude = 0,
		origin = "9999 9999 9999",
		rendercolor = "140 140 255",
	}
	local Target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
	if(Target == null)
		Target = ::VSLib.Player(entity);
	local pos = Target.GetLocation();
	local launcher = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {angles = "0 0 0"});
	launcher.ValidateScriptScope();
	local LScope = launcher.GetScriptScope();
	launcher.SetOrigin(pos);
	LScope.PhaseA <- 0;
	local ionground = clone EffectTemplate;
	ionground.targetname = "beam_ion_fire" + UniqueString();
	ionground.effect_name = "fire_small_01";
	delete ionground.cpoint1;
	launcher.GetScriptScope().BeamIonCannon <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(LScope.PhaseA < LaserPos.len())
		{
			local Index = LaserPos[LScope.PhaseA];
			local CenterPos = launcher.GetOrigin() + g_ModeScript.VectorFromQAngle(launcher.GetAngles() + QAngle(0, Index, 0), 250.0);
			local b_dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_target", {targetname = "beam_ion_target" + UniqueString()});
			b_dummy.SetOrigin(CenterPos + Vector(0,0,1300));
			
			local beamlaser = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam", bm);
			beamlaser.SetOrigin(CenterPos);
			NetProps.SetPropEntity(beamlaser, "m_hEndEntity", b_dummy);
			NetProps.SetPropVector(beamlaser, "m_vecEndPos", b_dummy.GetOrigin());
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(beamlaser, "m_fWidth", 2.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(beamlaser, "m_fEndWidth", 2.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(beamlaser, "m_fAmplitude", 0.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(beamlaser, "m_fHaloScale", 2.0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(beamlaser, "m_nBeamFlags", 640);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(beamlaser, "m_fEffects", 9);
			beamlaser.SetModel("sprites/glow_test02.vmt");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "2", 0.1, null, beamlaser);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, beamlaser, b_dummy);
			local ionspr = clone GlowSprite;
			ionspr.scale = 1.5;
			ionspr.GlowProxySize = 22.5;
			ionspr.renderamt = 255;
			ionspr.HDRColorScale = 1.0;
			ionspr.rendermode = 9;
			ionspr.rendercolor = "140 140 255";
			local IonChildSpr = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", ionspr);
			IonChildSpr.SetOrigin(beamlaser.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, beamlaser, IonChildSpr);
			local iground = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", ionground);
			iground.SetOrigin(beamlaser.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, beamlaser, iground);
			local dmg = TankPowerSetting.Mech.Overlord_Orbital_Heatwave_Damage;
			if(dmg < 2)
				dmg = 2;
			local hurt = clone HurtTemplate;
			hurt.DamageRadius = 80;
			hurt.DamageType = 72;
			hurt.damage = dmg;
			hurt.DamageDelay <- 0.2;
			local phurt = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("point_hurt", hurt);
			phurt.SetOrigin(beamlaser.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, beamlaser, phurt);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "TurnOn", "", 0, null, phurt);
			g_ModeScript.MoveEntityForward(beamlaser, launcher.GetOrigin() + g_ModeScript.VectorFromQAngle(launcher.GetAngles() + QAngle(0, Index, 0), 30.0), 1.2);
			LScope.PhaseA++;
			if(!("MoveThink" in beamlaser.GetScriptScope()))
			{
				beamlaser.ValidateScriptScope();
				beamlaser.GetScriptScope().MoveThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					if(!launcher.IsValid())
						beamlaser.Kill();
					if(!beamlaser.IsValid())
						return 1;
					NetProps.SetPropVector(beamlaser, "m_vecEndPos", b_dummy.GetOrigin());
					return  0.03;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(beamlaser, "MoveThink");
			}
			
			if(LScope.PhaseA >= 6 && !("PhaseC" in LScope))
				LScope.PhaseC <- true;
			return 0.1;
		}
		if(("PhaseC" in LScope) && LScope.PhaseC)
		{
			LScope.PhaseC = false;
			local IonMark = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("light_dynamic",
			{	
				_light = "144 144 255",
				spotlight_radius = 700,
				distance = 700,
				brightness = 3, 
				style = 6
			});
			local m_dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_target", {targetname = "Ion_Child_Target"});
			m_dummy.SetOrigin(launcher.GetOrigin() + Vector(0,0,1300));
			bm.targetname = "Ion_Main_beam";
			
			local MainIon = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam", bm);
			MainIon.SetOrigin(m_dummy.GetOrigin());
			IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
			NetProps.SetPropEntity(MainIon, "m_hEndEntity", launcher);
			NetProps.SetPropVector(MainIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fWidth", 255.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fAmplitude", 0.1);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fEndWidth", 255.0);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(MainIon, "m_fHaloScale", 2.0);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(MainIon, "m_nBeamFlags", 640);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(MainIon, "m_fEffects", 9);
			MainIon.SetModel("sprites/glow09.vmt");
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "255", 0.1, null, MainIon);
			MainIon.ValidateScriptScope();
			for(local i = 0; i < 2; ++i)
			{
				local SubIon = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam", bm);
				SubIon.SetOrigin(m_dummy.GetOrigin());
				IonMark.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
				NetProps.SetPropEntity(SubIon, "m_hEndEntity", launcher);
				NetProps.SetPropVector(SubIon, "m_vecEndPos", launcher.GetOrigin() - Vector(0,0,900));
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fWidth", 255.0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fAmplitude", 0.1);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fEndWidth", 255.0);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(SubIon, "m_fHaloScale", 2.0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(SubIon, "m_nBeamFlags", 640);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(SubIon, "m_fEffects", 9);
				SubIon.SetModel("sprites/glow09.vmt");
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "255", 0.1, null, SubIon);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.2, null, SubIon);
			}
			local milight = clone GlowSprite
			milight.targetname = "main_ion_spr" + UniqueString();
			milight.scale = 4.9;
			milight.GlowProxySize = 22.25;
			milight.HDRColorScale = 0.95;
			milight.renderamt = 240;
			milight.rendermode = 3;
			milight.rendercolor = "140 140 255";
			local misprite = clone GlowSprite;
			misprite.targetname = "main_ion_spr_btm" + UniqueString();
			misprite.scale = 4.9;
			misprite.GlowProxySize = 30.3;
			misprite.HDRColorScale = 0.9;
			misprite.renderamt = 255;
			local main_light = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", milight);
			main_light.SetOrigin(m_dummy.GetOrigin());
			local bot_light = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", misprite);
			bot_light.SetOrigin(launcher.GetOrigin() + Vector(0,0,4));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, main_light);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.1, MainIon, bot_light);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.2, null, MainIon);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.2, null, IonMark);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.2, null, m_dummy);
			if(self.IsValid())
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 10.2, null, self);
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(launcher, "BeamIonCannon");
	local timer = TankPowerSetting.Mech.Overlord_Orbital_Heatwave_Interval;
	if(timer < 5)
		timer = 5;
	/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, BeamIon, entity);
}
::MechOvlRockTable <- {};
::MechOvlRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in MechRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in MechOvlRockTable))
				MechOvlRockTable[rock] <- rock.GetOrigin();
			else 
				MechOvlRockTable[rock] = rock.GetOrigin();
		}
	}
	if(MechOvlRockTable != null)
	{
		foreach(_rock, loc in MechOvlRockTable)
		{
			if(!_rock.IsValid())
			{
				PoisonMissles(loc);
				delete MechOvlRockTable[_rock];
				return false;
			}
		}
	}
}
::MechRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("MechOvl" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
/*************************************************************************************************************************/
/*														Jester/Trickster Tank											*/
/*************************************************************************************************************************/
::JesterRoulette <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity))
	{
		local RanNum = RandomInt(0,2);
		if(!("JesterTank" in TankScope))
		{
			if(RanNum == 0)
			{
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.38);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1.0)", 4.5, null, entity);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(0, 153, 153));
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_glowColorOverride\", 0)", 4.5, null, entity);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_nGlowRange\", 0)", 4.5, null, entity);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_iGlowType\", 0)", 4.5, null, entity);
			}
			if(RanNum == 1)
			{
				if(entity.GetHealth() < entity.GetMaxHealth())
				{
					local healval = entity.GetMaxHealth() * RandomFloat(0.003, 0.25);
					if(entity.GetHealth() + healval < entity.GetMaxHealth())
						entity.SetHealth(entity.GetHealth() + healval);
					else
						entity.SetHealth(entity.GetMaxHealth());

					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(0, 255, 128));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_bFlashing", 2);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_glowColorOverride\", 0)", 1.5, null, entity);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_nGlowRange\", 0)", 1.5, null, entity);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_iGlowType\", 0)", 1.5, null, entity);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_Glow.m_bFlashing\", 0)", 1.5, null, entity);
				}
			}
		}
		if(("JesterTank" in TankScope))
		{
			local _prop =
			{
				classname = "prop_dynamic"
				targetname = "death_prop" + UniqueString()
				rendermode = 3
				solid = 61
				model = "models/infected/hulk.mdl"
				origin = Vector(9999,9999,9999),
				angles = Vector(0, 0, 0)
			}
			local SmokeParticle =
			{
				classname = "info_particle_system",
				targetname = "smoke_par" + UniqueString(),
				origin = Vector(0,0,0),
				angles = Vector(0,0,0),
				effect_name = "smoker_smokecloud_cheap",
				start_active = "1"
			}
			local Ranval = RandomInt(0, 2);
			if(Ranval == 0 && !IsTankUsingThrow(entity))
			{
				local _prop = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {});
				local target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
				_prop.SetOrigin(target.GetLocation() + Vector(0,0,-3));
				local direction = _prop.GetOrigin() - target.GetLocation() + Vector(0, 0, 160);
				//entity.SetOrigin(entity.GetOrigin() + Vector(0,0,6));
				local impulse = direction.Scale(600 / direction.Length());
				entity.ApplyAbsVelocityImpulse(impulse);
				_prop.ValidateScriptScope();
				_prop.GetScriptScope().JesterJumpThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					local jesVelo = entity.GetVelocity();
					if(jesVelo.z > 0.0)
					{
						return 0.1;
					}
					else if(jesVelo.z <= 0.0 && GetDistanceToGround(entity.GetOrigin(), entity) <= 15.0)
					{
						local ImpactPar =
						{
							classname = "info_particle_system",
							targetname = "jester_imp" + UniqueString(),
							origin = Vector(0, 0, 0),
							angles = Vector(0,0,0),
							effect_name = "charger_wall_impact",
							start_active = "1"
						}
						local part_a =
						{
							classname = "info_particle_system",
							targetname = "ath_wave" + UniqueString(),
							origin = Vector(0, 0, 0),
							angles = Vector(0,0,0),
							effect_name = "gas_explosion_ground_wave",
							start_active = "1"
						}
						local wave_range = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(part_a);
						wave_range.SetOrigin(entity.GetOrigin());
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.7, null, wave_range);
						local jimp = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ImpactPar);
						jimp.SetOrigin(entity.GetOrigin() + Vector(0,0,24));
						/* DoEntFire */ KirinSTToggle_DoEntFire("self", "Kill", "", 0.3, null, jimp);
						foreach(ventity in Players.AliveSurvivors())
						{
							if(ventity.IsEntityValid() && (ventity.GetLocation() - entity.GetOrigin()).Length() < 460)
							{
								foreach(item in ventity.GetHeldItems())
								{
									if(RandomInt(0, 100) > 49 && !(item.GetClassname().find("pistol") != null || item.GetClassname().find("melee") != null))
										ventity.Drop(item.GetClassname());
								}
							}
						}
						self.Kill();
						return 1;
					}
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(_prop, "JesterJumpThink");
			}
			if(Ranval == 1)
			{
				::JesterTankItems <-
				[
					{ent = "weapon_first_aid_kit" 			prob = 2,		ammo = null,					melee_type = null	},
					{ent = "weapon_defibrillator" 			prob = 1,		ammo = null,					melee_type = null	},
				]
				local dead_prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(_prop);
				/* DoEntFire */ KirinSTToggle_DoEntFire("self", "DisableCollision", "", 0, null, dead_prop);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "153 0 153", 0, null, dead_prop);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "180", 0, null, dead_prop);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 0.1);
				entity.__KeyValueFromInt("renderfx", 6);
				dead_prop.SetOrigin(entity.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "255", 0, null, dead_prop);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetOrigin(Vector(0,0,0))", 0.3, null, entity);
				/* DoEntFire */ KirinSTToggle_DoEntFire("self", "DisableCollision", "", 0, null, entity);
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(dead_prop, "m_flPlaybackRate", 1.0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(dead_prop, "m_nSequence", RandomInt(73, 74));
				for(local i = 0; i < RandomInt(3, 5); i++)
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "SpawnSingleRandomItem(JesterTankItems, self.GetOrigin() + Vector(0,0,24))", 1.8, null, dead_prop);

				local pos = dead_prop.GetOrigin();
				if(entity.IsOnFire())
					entity.Extinguish();

				dead_prop.ValidateScriptScope();
				dead_prop.GetScriptScope().Timer <- 8.5;
				dead_prop.GetScriptScope().JesterTrapThink <- function()
				{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

					if(!IsTankDying(entity) && entity.IsValid())
					{
						foreach(object in Players.AliveSurvivors())
						{
							if(object.IsEntityValid() && (object.GetLocation() - pos).Length() < 120)
							{
								for(local i = 0; i < 3; i++)
								{
									local smoke = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(SmokeParticle);
									smoke.SetOrigin(pos + Vector(RandomInt(-40, 40), RandomInt(-40,40), 0));
									/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, smoke);
								}
								entity.SetOrigin(pos);
								entity.__KeyValueFromInt("renderfx", 0);
								/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.0);
								foreach(item in Objects.AroundRadius(pos, 200.0))
								{
									if(item.GetClassname() == "weapon_first_aid_kit" || item.GetClassname() == "weapon_defibrillator")
										item.KillEntity();
								}
								EmitSoundOn("Strongman.ImpactAdrenaline", self);
								/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, true, WarpJesterIfBugged, {ent = entity, loc = pos});
								self.Kill();
								return 1;
							}
						}
					}
					else if(IsTankDying(entity))
					{
						foreach(item in Objects.AroundRadius(pos, 200.0))
						{
							if(item.GetClassname() == "weapon_first_aid_kit" || item.GetClassname() == "weapon_defibrillator")
								item.KillEntity();
						}
						entity.GetOrigin(pos);
						entity.__KeyValueFromInt("renderfx", 0);
						self.Kill();
						return 1;
					}
					if(dead_prop.GetScriptScope().Timer <= 0)
					{
						if(!entity.IsValid())
						{
							self.Kill();
							return;
						}
						for(local i = 0; i < 3; i++)
						{
							local smoke = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(SmokeParticle);
							smoke.SetOrigin(pos + Vector(RandomInt(-40, 40), RandomInt(-40,40), 0));
							/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, smoke);
						}
						entity.SetOrigin(pos);
						entity.__KeyValueFromInt("renderfx", 0);
						foreach(item in Objects.AroundRadius(pos, 200.0))
						{
							if(item.GetClassname() == "weapon_first_aid_kit" || item.GetClassname() == "weapon_defibrillator")
								item.KillEntity();
						}
						EmitSoundOn("Strongman.ImpactAdrenaline", self);
						/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, true, WarpJesterIfBugged, {ent = entity, loc = pos});
						/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.45);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1)", 2.5, null, entity);
						self.Kill();
						return 1;
					}
					dead_prop.GetScriptScope().Timer -= 0.5;
					return 0.3;
				}
				/* AddThinkToEnt */ KirinSTToggle_AddThink(dead_prop, "JesterTrapThink");
			}
			if(Ranval == 2)
			{
				local clown_spawner = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("commentary_zombie_spawner", { targetname = "clown_spnw", origin = Vector(9999, 9999, 9999) });
				for(local i = 0; i < 4; i++)
				{
					local pos = entity.GetOrigin() + Vector(RandomInt(-120, 120), RandomInt(-120, 120), 0);
					clown_spawner.SetOrigin(pos);
					local smoke = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(SmokeParticle);
					smoke.SetOrigin(clown_spawner.GetOrigin());
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.5, null, smoke);
					/* EntFire */ KirinSTToggle_EntFire("clown_spnw", "SpawnZombie", "common_male_clown");
				}
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.5, null, clown_spawner);
			}
		}
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(10, false, JesterRoulette, entity);	
	}
}
::WarpJesterIfBugged <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if((table.ent.GetOrigin() - table.loc).Length() > 120.0)
		table.ent.SetOrigin(table.loc);

	return false
}
/*************************************************************************************************************************/
/*														Admin Tank														 */
/*************************************************************************************************************************/
::CuteCommands <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity))
	{
		local RanComm = RandomInt(0, 9);
		local TankName = "Admin Tank";
		if(RanComm == 0)
		{
			foreach(player in Players.AliveSurvivors())
			{
				if(player.IsEntityValid())
				{
					player.SetFriction(10);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetFriction(1)", 5.0, null, player.GetBaseEntity());
				}
			}
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !MoveSpeed all -99 5s");
		}
		if(RanComm == 1)
		{
			local amount = RandomInt(10, 30);
			local target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
			if(target.IsEntityValid())
			{
				local max_ammo = target.GetMaxPrimaryAmmo();
				local c_ammo = target.GetPrimaryAmmo();
				local ammo = (max_ammo * amount)/100;
				if(c_ammo - ammo > 0)
					target.SetPrimaryAmmo(c_ammo - ammo);
				else
					target.SetPrimaryAmmo(0);
			}
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !RemoveAmmo " + target.GetName() +" "+ amount+ "%");
		}
		if(RanComm == 2)
		{
			local target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
			local weapon = GetPrimaryWeaponName(target.GetBaseEntity());
			if(target.IsEntityValid() && weapon != null)
				target.Drop(weapon);

			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !DropWeapon " + target.GetName() + " Primary");
		}
		if(RanComm == 3)
		{
			local target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
			if(target.IsEntityValid())
				target.DecreaseHealth(5);

			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SetHealth " + target.GetName() + " -5");
		}
		if(RanComm == 4)
		{
			for(local j = 0; j < 3; j++)
			{
				ZSpawn({ type = RandomInt(1, 6), pos = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0)})
			}
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SpawnSI RandType 2 NearSelf");
		}
		if(RanComm == 5)
		{
			ZSpawn({ type = 10, pos = entity.GetOrigin()});
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !Director ForceMob");
		}
		if(RanComm == 6)
		{
			local riot_spawner = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("commentary_zombie_spawner", { targetname = "riot_spwn", origin = Vector(9999, 9999, 9999) });
			for(local i = 0; i < 4; i++)
			{
				local pos = entity.GetOrigin() + Vector(RandomInt(-64, 64), RandomInt(-64, 64), 0);
				riot_spawner.SetOrigin(pos);
				/* EntFire */ KirinSTToggle_EntFire("riot_spwn", "SpawnZombie", "common_male_riot");
			}
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.5, null, riot_spawner);
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SpawnRiot 4 NearSelf");
		}
		if(RanComm == 7)
		{
			local amount = ceil(entity.GetMaxHealth() * RandomFloat(0.05, 0.1));
			if(entity.GetHealth() + amount <= entity.GetMaxHealth())
				entity.SetHealth(entity.GetHealth() + amount);

			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SetHealth Self +" + amount);
		}
		if(RanComm == 8)
		{
			local timer = 4.5;
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 2.5);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1.0)", timer, null, entity);
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !MoveSpeed Self +250.0 " + timer+"s");
		}
		if(RanComm == 9)
		{
			local witchspawner =
			{
				classname = "info_zombie_spawn"
				population = "witch"
				offer_tank = 0
				targetname = "admin_tank_witch" + UniqueString()
			}
			local vic = Utils.GetRandValueFromArray(Players.AliveSurvivors());
			local wspawner = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(witchspawner);
			wspawner.SetOrigin(entity.GetOrigin());
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SpawnZombie", "", 0, null, wspawner);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "StartleZombie", "!activator", 0.1, vic.GetBaseEntity(), wspawner);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, wspawner);
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SpawnWitch NearSelf true");
		}
		local timer = TankPowerSetting.Admin.Admin_Command_Interval;
		if(timer < 1)
			timer = 1;
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, CuteCommands, entity);
	}
}
::AdminCommands <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local TankScope = entity.GetScriptScope();
	local RanComm = RandomInt(0, 10);
	local TankName = "Abusive Tank";
	if(("Abusive" in TankScope) && !IsTankDying(entity))
	{
		if(RanComm == 0)
		{
			local time = RandomInt(5, 9);
			foreach(player in Players.AliveSurvivors())
			{
				if(player.IsEntityValid())
				{
					player.SetFriction(10);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "self.SetFriction(1)", time, null, player.GetBaseEntity());
				}
			}
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !MoveSpeed all -99 " + time+"s");
		}
		if(RanComm == 1)
		{
			local amount = RandomInt(10, 30);
			foreach(player in Players.AliveSurvivors())
			{
				if(player.IsEntityValid())
				{
					local max_ammo = player.GetMaxPrimaryAmmo();
					local c_ammo = player.GetPrimaryAmmo();
					local ammo = (max_ammo * amount)/100;
					if(c_ammo - ammo > 0)
						player.SetPrimaryAmmo(c_ammo - ammo);
					else
						player.SetPrimaryAmmo(0);
				}
			}
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !RemoveAmmo all " + amount + "%");
		}
		if(RanComm == 2)
		{
			local ventity = Utils.GetRandValueFromArray(Players.AliveSurvivors());
			if(ventity.IsEntityValid())
			{
				foreach(item in ventity.GetHeldItems())
				{
					if(!(item.GetClassname().find("pistol") != null || item.GetClassname().find("melee") != null))
						ventity.Drop(item.GetClassname());
				}
			}
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !DropItems " + ventity.GetName() + " !slot(1)");
		}
		if(RanComm == 3)
		{
			local amount = RandomInt(5, 10);
			foreach(player in Players.AliveSurvivors())
			{
				if(player.IsEntityValid())
				{
					if(player.GetHealth() > amount)
						player.DecreaseHealth(amount);
					else
						player.SetHealth(1);
				}
			}
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SetHealth All -" + amount);
		}
		if(RanComm == 4)
		{
			local target = Utils.GetRandValueFromArray(Players.AliveSurvivors());
			if(target.IsEntityValid())
			{
				for(local j = 0; j < 3; j++)
				{
					ZSpawn({ type = RandomInt(1, 6), pos = target.GetLocation() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0)})
				}
				ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SpawnSI RandType 2 Near " + target.GetName());
			}
		}
		if(RanComm == 5)
		{
			ZSpawn({ type = 10, pos = entity.GetOrigin()});
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !Director ForceMob");
		}
		if(RanComm == 6)
		{
			local riot_spawner = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("commentary_zombie_spawner", { targetname = "riot_spwn", origin = Vector(9999, 9999, 9999) });
			local amount = RandomInt(4, 8);
			for(local i = 0; i < amount; i++)
			{
				local pos = entity.GetOrigin() + Vector(RandomInt(-64, 64), RandomInt(-64, 64), 0);
				riot_spawner.SetOrigin(pos);
				/* EntFire */ KirinSTToggle_EntFire("riot_spwn", "SpawnZombie", "common_male_riot");
			}
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.5, null, riot_spawner);
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SpawnRiot" + amount + " NearSelf");
		}
		if(RanComm == 7)
		{
			local amount = ceil(entity.GetMaxHealth() * RandomFloat(0.1, 0.25));
			if(entity.GetHealth() + amount <= entity.GetMaxHealth())
				entity.SetHealth(entity.GetHealth() + amount);

			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SetHealth Self +" + amount);
		}
		if(RanComm == 8)
		{
			local timer = 4.5;
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 2.5);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "NetProps.SetPropFloat(self, \"m_flLaggedMovementValue\", 1.0)", timer, null, entity);
			ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !MoveSpeed Self +250.0 " + timer+"s");
		}
		if(RanComm == 9)
		{
			local witchspawner =
			{
				classname = "info_zombie_spawn"
				population = "witch"
				offer_tank = 0
				targetname = "admin_tank_witch" + UniqueString()
			}
			local vic = Utils.GetRandValueFromArray(Players.AliveSurvivors());
			local wspawner = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(witchspawner);
			wspawner.SetOrigin(entity.GetOrigin());
			if(RandomInt(0, 10) >= 7)
			{
				for(local i = 0; i < 2; i++)
				{
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SpawnZombie", "", 0, null, wspawner);
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "StartleZombie", "!activator", 0.1, vic.GetBaseEntity(), wspawner);
				}
				ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SpawnWitch 2 NearSelf true");
			}
			else
			{
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SpawnZombie", "", 0, null, wspawner);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "StartleZombie", "!activator", 0.1, vic.GetBaseEntity(), wspawner);
				ClientPrint(null, 5, "\x03" + TankName + "\x01" + ": !SpawnWitch NearSelf true");
			}
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.3, null, wspawner);
		}
		local timer = TankPowerSetting.Admin.Abusive_Command_Interval;
		if(timer < 1)
			timer = 1;
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(timer, false, AdminCommands, entity);
	}
}
/*************************************************************************************************************************/
/*														Death Overlord Tank												 */
/*************************************************************************************************************************/
::DeathCurse <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;

	local TankScope = entity.GetScriptScope()
	if(!IsTankDying(entity))
	{
		local part =
		{
			classname = "info_particle_system",
			targetname = "infect_fog" + UniqueString(),
			origin = Vector(9999, 9999, 9999),
			angles = Vector(0,0,0),
			effect_name = "smoke_window",
			start_active = "1"
		}
		local ball_prop =
		{
			classname = "prop_dynamic"
			targetname = "ovl_death_prop" + UniqueString()
			solid = 61
			rendermode = 3
			glowstate = 3
			glowrange = 0
			glowcolor = Vector(255, 255, 255)
			model = "models/props_unique/airport/atlas_break_ball.mdl"
			origin = Vector(0, 0, 0)
			angles = Vector(0, 0, 0)
		}
		local clone_func_rot = clone func_rot;
		clone_func_rot.maxspeed = 60;
		local pos = entity.GetOrigin() + Vector(0,0,10);
		local dist = 330.0;
		local rotator = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_func_rot);
		rotator.SetOrigin(entity.GetOrigin() + Vector(0,0,1600));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.01, entity, rotator);
		for(local i = 0; i < 2; i++)
		{
			local prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ball_prop);
			prop.SetOrigin((entity.GetOrigin() + Vector(0, 0, -120)) + VectorFromQAngle(entity.GetAngles(), dist));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, prop);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, prop);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "200", 0, null, prop);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, prop);
			dist = -330.0;
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.02, rotator, prop);
			prop.ValidateScriptScope();
			prop.GetScriptScope();
			prop.GetScriptScope().IntervalThink <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(entity.IsValid() && !IsTankDying(entity))
				{
					foreach(victim in Players.AliveSurvivors())
					{
						if(victim.IsEntityValid() && (victim.GetLocation() - (prop.GetOrigin() + Vector(0,-12,125))).Length() > 100)
							continue;
						
						if(!victim.IsLastStrike())
						{
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(victim.GetBaseEntity(), "m_isGoingToDie", 1);
							victim.SetLastStrike();
							victim.SwitchHealth("temp");
						}
						else if(victim.IsLastStrike() && victim.GetRawHealth() > 1)
						{
							victim.SetHealthBuffer(victim.GetHealth());
							victim.SetRawHealth(1);
						}
					}
					foreach(si in Players.Infected())
					{
						if(si.IsEntityValid() && (si.GetLocation() - (prop.GetOrigin() + Vector(0,-12,125))).Length() > 100)
							continue;
						si.Hurt(si.GetHealth(), 64);
					}
					return 0.05;
				}
				else
				{
					if(self.IsValid())
						self.Kill();
					if(rotator.IsValid())
						rotator.Kill();
					return 1;
				}
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(prop, "IntervalThink");
		}
		foreach(props in Objects.AroundRadius(entity.GetOrigin(), 600.0))
		{
			if(props.GetClassname() == "prop_dynamic" && props.GetName().find("ovl_death_prop") != null)
			{
				for(local j = 0; j < 6; j++)
				{
					local fog = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(part);
					fog.SetOrigin((props.GetLocation() + Vector(0,0,120)) + Vector(RandomInt(-20, 20), RandomInt(-20, 20), RandomInt(0, 24)));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, props.GetBaseEntity(), fog);
				}
			}
		}
	}
}
::DeathHole <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;

	local Smoke =
	{
		classname = "info_particle_system",
		targetname = "ovl_death_cloud" + UniqueString(),
		origin = Vector(0, 0, 0),
		angles = Vector(0,0,0),
		effect_name = "smoke_window",
		start_active = "1"
	}
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("deathlord" in TankScope))
	{
		for(local i = 0; i < 3; i++)
		{
			local smk = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(Smoke);
			smk.SetOrigin(entity.GetOrigin() + Vector(0,10,-10));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, smk);
		}
		local props = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {});
		props.ValidateScriptScope();
		props.GetScriptScope().dholethink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(entity.IsValid() && !IsTankDying(entity))
			{
				foreach(victim in Players.AliveSurvivors())
				{
					if(victim.IsEntityValid())
					{
						if((victim.GetLocation() - entity.GetOrigin()).Length() < 340)
							victim.SetVelocity(victim.GetVelocity() + (victim.GetLocation() - entity.GetOrigin()) * -0.09);
					}
				}
				return 0.03;
			}
			else
			{
				if(self.IsValid())
					self.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(props, "dholethink");
	}
}
/*************************************************************************************************************************/
/*														Phantom Tank													 */
/*************************************************************************************************************************/
::PhantomBleeding <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid())
		return;

	entity.ValidateScriptScope();
	local bleed_inte = TankPowerSetting.Phantom.Phantom_Tank_Bleed_Interval;
	if(bleed_inte < 0.1)
		bleed_inte = 0.1;
	else if(bleed_inte > 15.0)
		bleed_inte = 15.0;
	local scope = entity.GetScriptScope();
	scope.BleedEffect <- KirinSTToggle_ScopeValue(scope, "BleedEffect", true);
	scope.BleedInterval <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!entity.IsDead() && entity.IsValid() && !entity.IsIncapacitated())
		{
			if(entity.GetHealth() - 1 > 1 || entity.GetHealthBuffer() - 1 > 0)
			{
				if(entity.GetHealthBuffer() > 0)
					entity.SetHealthBuffer(entity.GetHealthBuffer() - 1);
				else
					entity.SetHealth(entity.GetHealth() - 1);
			}
			else
				entity.SetHealth(1);

			return bleed_inte;
		}
		else
		{
			delete scope.BleedEffect;
			delete scope.BleedInterval;
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(entity, "BleedInterval");
}
/*************************************************************************************************************************/
/*														Enrage Tank														 */
/*************************************************************************************************************************/
::EnrageMeter <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid()|| IsTankDying(entity))
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity))
	{
		if(!("Berserk" in TankScope) && entity.GetHealth() <= entity.GetMaxHealth() * TankScope.er_hptheshold && TankScope.er_hptheshold > 0.2)
		 {
			local atk = TankPowerSetting.Enrage.Enrage_Speed_Boost;
			local spd = TankPowerSetting.Enrage.Enrage_Speed_Boost;
			if(atk < 0)
				atk = 0.01;
			if(spd < 0)
				spd = 0.01;
			TankScope.er_hptheshold -= 0.2;
			TankScope.er_atkboost += atk;
			TankScope.er_speed += spd;
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", TankScope.er_speed);
		}
		if(("Berserk" in TankScope))
		{
			local atk = TankPowerSetting.Enrage.Berserker_Attack_Boost;
			local spd = TankPowerSetting.Enrage.Berserker_Speed_Reduction;
			if(spd < 0)
				spd = 0.01;
			if(atk < 0)
				atk = 0.01;
			if(entity.GetHealth() <= entity.GetMaxHealth() * TankScope.er_hptheshold && TankScope.er_hptheshold > 0.1)
			{
				TankScope.er_hptheshold -= 0.15;
				TankScope.er_speed -= spd;
				/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", TankScope.er_speed);
			}
			if(TankScope.er_atkboost < 1.0)
				TankScope.er_atkboost += atk;
		}
	}
}
/*************************************************************************************************************************/
/*														Tempest/Wind Tank												 */
/*************************************************************************************************************************/
::SetUpWindTank <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local prop =
	{
		targetname = "Ball_prop_wind" + UniqueString(),
		solid = 61,
		rendermode = 3,
		model = "models/props_debris/concrete_chunk01a.mdl",
		origin = Vector(9999, 9999, 9999),
		angles = "0 0 0",
		health = 99999
	}
	local rotator =
	{
		fanfriction = 100,
		maxspeed = 160,
		solid = 61,
		targetname = "ovl_func_rot" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		rendermode = 0,
		spawnflags = 1,
	}
	local SwiftProp =
	{
		targetname = "hyperdrive_par" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "charger_wall_impact_b",
		start_active = "1"
	}
	local Rotate = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("func_rotating", rotator);
	Rotate.SetOrigin(entity.GetOrigin() + Vector(0,0,1800));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, Rotate);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, Rotate);
	local dist = 220.0;
	for(local i = 0; i < 2; i++)
	{
		local WindyBall = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", prop);
		WindyBall.SetOrigin((entity.GetOrigin() + Vector(0, 0, 54)) + VectorFromQAngle(entity.GetAngles(), dist))
		dist = -220.0;
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, WindyBall);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "0", 0, null, WindyBall);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, Rotate, WindyBall);
		WindyBall.ValidateScriptScope();
		WindyBall.GetScriptScope().BallEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!IsTankDying(entity))
			{
				local WindyEffect = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", SwiftProp);
				WindyEffect.SetOrigin(self.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, WindyEffect);
				self.SetHealth(self.GetMaxHealth());
				foreach(object in GetNearbySurvivors(self, 180.0))
				{
					if(object != null && object.IsValid() && GetDistanceToGround(object.GetOrigin(), object) <= 15.0 && rand() % 99 >= 60)
					{
						local direction = object.GetOrigin() - self.GetOrigin() + Vector(0, 0, 80);
						local impulse = direction.Scale(550 / direction.Length());
						object.ApplyAbsVelocityImpulse(impulse);
					}
				}
				foreach(object in Objects.OfClassnameWithin("inferno", self.GetOrigin(), 250))
				{
					local pos = VectorFromQAngle(entity.GetAngles() + QAngle(0,RandomInt(0, 360), 0), RandomFloat(380.0, 550.0));
					if(object.IsEntityValid())
						object.SetLocation(entity.GetOrigin() + pos);
				}
				return 0.25;
			}
			else
			{
				if(self.IsValid())
					self.Kill();
				if(Rotate.IsValid())
					Rotate.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(WindyBall, "BallEffect");
	}
}
::ReleaseWindyPowaaaaa <- function(lol)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(lol == null || !lol.IsValid() || IsTankDying(lol))
		return false;

	local prop =
	{
		targetname = "Ball_prop_windy" + UniqueString(),
		solid = 61,
		rendermode = 3,
		model = "models/props_debris/concrete_chunk01a.mdl",
		origin = Vector(9999, 9999, 9999),
		angles = "0 0 0",
		health = 99999
	}
	local SwiftProp =
	{
		targetname = "wind_eff" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "charger_wall_impact",
		start_active = "0"
	}
	local TankScope = lol.GetScriptScope();
	if(!IsTankDying(lol))
	{
		local pos = (lol.GetOrigin() + Vector(0,0,34)) + VectorFromQAngle(lol.GetAngles(), 200.0);
		local windy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", SwiftProp);
		windy.SetOrigin(pos);
		windy.ValidateScriptScope();
		windy.GetScriptScope().WindyInterval <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(self.IsValid())
			{
				local dmg = TankPowerSetting.Wind.Tempest_Wind_Current_Damage;
				if(dmg < 1)
					dmg = 1;
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Start", "", 0, null, windy);
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Stop", "", 0.2, null, windy);
				foreach(object in GetNearbySurvivors(self, 220.0))
				{
					if(object != null && object.IsValid() && GetDistanceToGround(object.GetOrigin(), object) <= 15.0)
					{
						local direction = object.GetOrigin() - self.GetOrigin() + Vector(0, 0, 80);
						local impulse = direction.Scale(550 / direction.Length());
						object.ApplyAbsVelocityImpulse(impulse);
						if(("TempestTank" in TankScope))
							object.TakeDamage(dmg, 4, lol);
					}
				}
				foreach(object in Objects.OfClassnameWithin("inferno", self.GetOrigin(), 250))
				{
					local pos = VectorFromQAngle(lol.GetAngles() + QAngle(0,RandomInt(0, 360), 0), RandomFloat(380.0, 550.0));
					if(object.IsEntityValid())
						object.SetLocation(lol.GetOrigin() + pos);
				}
				EmitSoundOn("HulkZombie.ThrownProjectileHit", self);
				return 0.3;
			}
			else
				return 1;
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(windy, "WindyInterval");
		MoveEntityForward(windy, lol.GetOrigin() + VectorFromQAngle(lol.GetAngles(), 2000.0), 1.8);
		if(!IsTankDying(lol) && ("TempestTank" in TankScope))
		{
			local chains = TankPowerSetting.Wind.Tempest_Wind_Current_Chain.tointeger();
			if(chains < 0)
				chains = 0;
			if(("ChainWindy" in TankScope) && TankScope.ChainWindy < chains)
			{
				/* Timers.AddTimer */ KirinSTToggle_AddTimer(RandomFloat(0.5, 1.5), false, ReleaseWindyPowaaaaa, lol);
				TankScope.ChainWindy += 1;
			}
			else if(TankScope.ChainWindy >= TankPowerSetting.Wind.Tempest_Wind_Current_Chain.tointeger())
				TankScope.ChainWindy = 0;
		}
	}
}
::StormCurrentPowa <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	if(!IsTankDying(entity) && ("TempestTank" in entity.GetScriptScope()))
	{
		foreach(object in GetNearbySurvivors(entity, 240.0))
		{
			if(object != null && object.IsValid() && RandomInt(0, 100) > 85)
			{
				local direction = object.GetOrigin() - entity.GetOrigin() + Vector(0, 0, 80);
				local impulse = direction.Scale(450 / direction.Length());
				object.ApplyAbsVelocityImpulse(impulse);
			}
		}
	}
}
::SetUpStormTank <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid() || IsTankDying(entity))
		return;

	local prop =
	{
		targetname = "Ball_prop_wind" + UniqueString(),
		solid = 61,
		rendermode = 3,
		model = "models/props_debris/concrete_chunk01a.mdl",
		origin = Vector(9999, 9999, 9999),
		angles = "0 0 0",
		health = 99999
	}
	local rotator =
	{
		fanfriction = 100,
		maxspeed = 160,
		solid = 61,
		targetname = "ovl_func_rot" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		rendermode = 0,
		spawnflags = 1 | 2,
	}
	local SwiftProp =
	{
		targetname = "hyperdrive_par" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		effect_name = "charger_wall_impact_b",
		start_active = "1"
	}
	local Light =
	{
		_light = "0 0 179"
		spotlight_radius = 240
		distance = 240
		brightness = 1
		style = 6
	}
	local LightMark = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("light_dynamic",Light);
	LightMark.SetOrigin(entity.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, LightMark);
	local Rotate_Inverse = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("func_rotating", rotator);
	Rotate_Inverse.SetOrigin(entity.GetOrigin() + Vector(0,0,1400));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, Rotate_Inverse);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, Rotate_Inverse);
	local dist = 420.0;
	for(local i = 0; i < 2; i++)
	{
		local WindyBall = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", prop);
		WindyBall.SetOrigin((entity.GetOrigin() + Vector(0, 0, 54)) + VectorFromQAngle(entity.GetAngles(), dist))
		dist = -420.0;
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, WindyBall);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "0", 0, null, WindyBall);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, Rotate_Inverse, WindyBall);
		WindyBall.ValidateScriptScope();
		WindyBall.GetScriptScope().BallEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!IsTankDying(entity))
			{
				local WindyEffect = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("info_particle_system", SwiftProp);
				WindyEffect.SetOrigin(self.GetOrigin());
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 0.2, null, WindyEffect);
				self.SetHealth(self.GetMaxHealth());
				foreach(object in GetNearbySurvivors(self, 180.0))
				{
					if(object != null && object.IsValid() && GetDistanceToGround(object.GetOrigin(), object) <= 15.0 && rand() % 99 >= 60)
					{
						local direction = object.GetOrigin() - self.GetOrigin() + Vector(0, 0, 80);
						local impulse = direction.Scale(550 / direction.Length());
						object.ApplyAbsVelocityImpulse(impulse);
					}
				}
				foreach(object in Objects.OfClassnameWithin("inferno", self.GetOrigin(), 250))
				{
					local pos = VectorFromQAngle(entity.GetAngles() + QAngle(0,RandomInt(0, 360), 0), RandomFloat(480.0, 550.0));
					if(object.IsEntityValid())
						object.SetLocation(entity.GetOrigin() + pos);
				}
				return 0.25;
			}
			else
			{
				if(self.IsValid())
					self.Kill();
				if(Rotate_Inverse.IsValid())
					Rotate_Inverse.Kill();
				if(LightMark.IsValid())
					LightMark.Kill();
				return 1;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(WindyBall, "BallEffect");
	}
}
/*************************************************************************************************************************/
/*														Everice Tank													 */
/*************************************************************************************************************************/
::EvericeSettings <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;

	local EvericeItems =
	[
		{ent = "weapon_first_aid_kit" 			prob = 70,		ammo = null,					melee_type = null	},
		{ent = "weapon_pipe_bomb" 			prob = 40,		ammo = null,					melee_type = null	},
		{ent = "weapon_molotov" 			prob = 60,		ammo = null,					melee_type = null	},
		{ent = "weapon_vomitjar" 			prob = 40,		ammo = null,					melee_type = null	},
		{ent = "weapon_pain_pills" 			prob = 80,		ammo = null,					melee_type = null	},
		{ent = "weapon_adrenaline" 			prob = 80,		ammo = null,					melee_type = null	},
	]
	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	local range = 2000;
	if(!IsTankDying(entity) && ("EvericeTank" in TankScope))
	{
		TankScope.EverThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(self.IsValid() && !IsTankDying(self))
			{
				if(self.IsOnFire())
					self.Extinguish();

				foreach(ents in Players.All())
				{
					if(ents.IsEntityValid() && (ents.GetLocation() - entity.GetOrigin()).Length() < range && (ents.GetBaseEntity() != self))
					{
						if(ents.GetFriction() == 1.0)
							ents.SetFriction(5.0);

						if(GetGlowColor(ents.GetBaseEntity()) == 0 && GetGlowColor(ents.GetBaseEntity()) != 16757350)
						{
							local ent = ents.GetBaseEntity();
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", RGBtoINT(102,178,255));
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 8000);
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 3);
						}
					}
					else if(ents.IsEntityValid() && (ents.GetLocation() - entity.GetOrigin()).Length() > range && (ents.GetBaseEntity() != self))
					{
						if(ents.GetFriction() >= 1.0)
							ents.SetFriction(1.0);

						if(GetGlowColor(ents.GetBaseEntity()) == 16757350)
						{
							local ent = ents.GetBaseEntity();
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", 0);
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 0);
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 0);
						}
					}
				}
				return 0.5;
			}
			else if(IsTankDying(self) || !entity.IsValid())
			{
				foreach(players in Players.AliveSurvivors())
				{
					players.GetBaseEntity().SetHealthBuffer(0);
					players.SetHealth(players.GetMaxHealth());
					players.SetPrimaryAmmo(players.GetMaxPrimaryAmmo());
					if(players.IsIncapacitated())
						players.Revive();
				}
				foreach(ents in Players.All())
				{
					if(ents.IsEntityValid())
					{
						if(ents.GetFriction() != 1.0)
							ents.SetFriction(1.0);

						if(GetGlowColor(ents.GetBaseEntity()) == 16757350)
						{
							local ent = ents.GetBaseEntity();
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_glowColorOverride", 0);
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_nGlowRange", 0);
							/* NetProps.SetPropInt */ KirinSTToggle_SetInt(ent, "m_Glow.m_iGlowType", 0);
						}		
					}
				}
				SpawnSingleRandomItem(EvericeItems, self.GetOrigin() + Vector(0, 0, 24));
				return 0.3;
			}
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(entity, "EverThink");
	}
}
/*************************************************************************************************************************/
/*														Steelweaver/forge Tank											 */
/*************************************************************************************************************************/
::RealityMarble <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(ent == null || !ent.IsValid() || IsTankDying(ent))
		return false;

	local modelTable = ["models/weapons/melee/w_machete.mdl", "models/weapons/melee/w_katana.mdl"]
	local SwordProp =
	{
		targetname = "reality_marble_sword" + UniqueString(),
		solid = 61,
		rendermode = 3,
		model = "",
		origin = "9999 9999 9999",
		angles = "180 0 0",
		spawnflags = 256,
		glowrange = 0,
		glowstate = 2,
		glowcolor = "180 180 180"
	}
	for(local i = 0; i < RandomInt(18, 24); i++)
	{
		if(!ent.IsValid() || IsTankDying(ent))
			return;

		SwordProp.model = modelTable[RandomInt(0, 1)];
		local sword = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", SwordProp);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, sword);
		local pos = SetPositionToGround(ent.GetOrigin(), sword);
		sword.SetAngles(QAngle(180, RandomInt(0, 359), 0));
		if(sword.GetModelName() == "models/weapons/melee/w_machete.mdl")
		{
			sword.SetOrigin(pos + Vector(RandomInt(-200, 200),RandomInt(-200, 200), 32));
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(sword, "m_flModelScale", RandomFloat(1.65, 2.0));
		}
		else
		{
			sword.SetOrigin(pos + Vector(RandomInt(-200, 200),RandomInt(-200, 200), 32));
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(sword, "m_flModelScale", RandomFloat(1.45, 1.75));
		}
		NetProps.SetPropEntity(sword, "m_hOwnerEntity", ent);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "g_ModeScript.MoveEntityForward(self, self.GetOrigin() + Vector(0,0,RandomInt(22, 120)), 1.2)", RandomFloat(3.0, 7.0), null, sword);
	}
}
::SwordGuardian <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;

	local SwordProp =
	{
		targetname = "sword_guard" + UniqueString(),
		solid = 61,
		rendermode = 3,
		model = "models/weapons/melee/w_katana.mdl",
		origin = "9999 9999 9999",
		angles = "90 0 0",
		spawnflags = 256,
		glowrange = 0,
		glowstate = 2,
		glowcolor = "180 180 180"
	}
	local rotator =
	{
		fanfriction = 100,
		maxspeed = 900,
		solid = 61,
		targetname = "ovl_func_rot" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		rendermode = 0,
		spawnflags = 1,
	}
	local Rotate = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("func_rotating", rotator);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, Rotate);
	Rotate.SetOrigin(entity.GetOrigin() + Vector(0,0,1800));
	Rotate.SetHealth(90000);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, entity, Rotate);
	local ang = 0;
	local ang_dir = [300, 60, 180];
	local pos = entity.GetOrigin() + Vector(0,0,40);
	local dmg = TankPowerSetting.Steelweaver.Spin_Swords_Damage;
	if(dmg < 1)
		dmg = 1;
	for(local i = 0; i < 3; ++i)
	{
		local sword = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", SwordProp);
		sword.SetOrigin(pos + VectorFromQAngle(entity.GetAngles() + QAngle(0,ang,0), 100.0));
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(sword, "m_flModelScale", 1.45);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, sword);
		local prop_ang = sword.GetAngles();
		prop_ang.y = ang_dir[0];
		ang_dir.remove(0);
		sword.SetAngles(prop_ang);
		ang += 120;
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.07, Rotate, sword);
		sword.ValidateScriptScope();
		sword.GetScriptScope().DamageInterval <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!entity.IsValid() || IsTankDying(entity))
			{
				Rotate.Kill();
				return 1;
			}
			foreach(object in Objects.AroundRadius(self.GetOrigin(), 54.0))
			{
				if(object.GetClassname() == "infected" || object.GetClassname() == "witch")
					object.Hurt(50, 64);
				if(object.GetClassname() == "player" && object.GetBaseEntity() != entity)
					object.Hurt(dmg, 2);
			}
			return 0.3;
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(sword, "DamageInterval");
	}
}
::SwordRain <- function(loc)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local modelTable = ["models/weapons/melee/w_machete.mdl", "models/weapons/melee/w_katana.mdl"]
	local SwordProp =
	{
		targetname = "sword_rain_prop" + UniqueString(),
		solid = 61,
		rendermode = 3,
		model = "",
		origin = "9999 9999 9999",
		angles = "180 0 0",
		spawnflags = 256,
		glowrange = 0,
		glowstate = 2,
		glowcolor = "180 180 180"
	}
	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().Number <- RandomInt(13, 18);
	dummy.GetScriptScope().SummonSwords <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!self.IsValid())
			return 1;

		if(self.GetScriptScope().Number > 0)
		{
			SwordProp.model = modelTable[RandomInt(0, 1)];
			local sword = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("prop_dynamic", SwordProp);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(sword, "m_flModelScale", RandomFloat(1.45, 1.75));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, sword);
			local pos = SetPositionToGround(loc, sword) + Vector(RandomInt(-150, 150),RandomInt(-150, 150), 0);
			sword.SetOrigin(pos + Vector(0,0,1200));
			local target_loc = pos + Vector(0,0,35);
			MoveEntityForward(sword, target_loc, 0.4);
			self.GetScriptScope().Number -= 1;
			return RandomFloat(0.1, 0.3);
		}
		else
			self.Kill();
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "SummonSwords");
}
::GateOfBabylon <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(ent == null || !ent.IsValid() || IsTankDying(ent))
		return false;

	local modelTable = ["models/weapons/melee/w_machete.mdl", "models/weapons/melee/w_katana.mdl"]
	local SwordProp =
	{
		targetname = "sword_bullet_prop" + UniqueString(),
		solid = 61,
		rendermode = 3,
		model = "",
		origin = "9999 9999 9999",
		angles = "0 0 0",
		spawnflags = 256,
		glowrange = 0,
		glowstate = 2,
		glowcolor = "180 180 180"
	}
	SwordProp.model = modelTable[RandomInt(0, 1)];
	local sword = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("prop_dynamic", SwordProp);
	/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(sword, "m_flModelScale", RandomFloat(1.45, 1.75));
	local ang = ent.GetAngles();
	ang.x = 90;
	sword.SetAngles(ang);
	local pos = ent.GetOrigin() + Vector(RandomInt(-200,200),0,RandomInt(15, 150));
	sword.SetOrigin(pos + VectorFromQAngle(ent.GetAngles() + QAngle(0,-200,0)));
	MoveEntityForward(sword, sword.GetOrigin() + VectorFromQAngle(ent.GetAngles(), 2500.0), 0.8);
	local dmg = TankPowerSetting.Steelweaver.Forge_Flying_Weapons_Damage;
	local dmg_inte = TankPowerSetting.Steelweaver.Forge_Flying_Weapons_Interval;
	if(dmg_inte < 0.1)
		dmg_inte = 1;
	if(dmg < 1)
		dmg = 1;
	sword.ValidateScriptScope();
	sword.GetScriptScope().DamageInterval <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!self.IsValid())
			return 1;

		foreach(entity in Objects.AroundRadius(self.GetOrigin(), 54.0))
		{
			if(entity.GetClassname() == "infected" || entity.GetClassname() == "witch")
				entity.Hurt(100, 64);
			if(entity.GetClassname() == "player" && entity.GetBaseEntity() != ent)
				entity.Hurt(dmg, 2);
		}
		return dmg_inte;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(sword, "DamageInterval");
}
::SteelRockTable <- {};
::SteelTankRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	foreach(rock in FindSteelRock(tank))
	{
		if(rock.IsValid())
		{
			if(!(rock in SteelRockTable))
				SteelRockTable[rock] <- rock.GetOrigin();
			else 
				SteelRockTable[rock] = rock.GetOrigin();
		}
	}
	if(SteelRockTable != null)
	{
		foreach(_rock, loc in SteelRockTable)
		{
			if(!_rock.IsValid())
			{
				SwordRain(loc);
				delete SteelRockTable[_rock];
				return false;
			}
		}
	}
}
::FindSteelRock <- function(tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local ent = null;
	local table = [];
	while(ent = Entities.FindByClassname(ent, "tank_rock"))
	{
		local owner = NetProps.GetPropEntity(ent, "m_hOwnerEntity");
		if(owner == tank && ("stforge" in tank.GetScriptScope()))
			table.append(ent);
	}
	return table;
}
/*************************************************************************************************************************/
/*													Binder/Linker Tank													 */
/*************************************************************************************************************************/
::BinderLimit <- 0;
::BinderVictim <- {};
::LinkerVictim <- {};
::GetLinker <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		foreach(surv in Players.Survivors())
		{
			local survivor = surv.GetBaseEntity();
			if(survivor.IsValid())
			{
				if(("LinkVic" in survivor.GetScriptScope()))
					delete survivor.GetScriptScope().LinkVic;

				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(survivor, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(survivor, "m_Glow.m_nGlowRange", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(survivor, "m_Glow.m_iGlowType", 0);
			}
		}
		LinkerVictim.clear();
		if(("HasAbilities" in entity.GetScriptScope()) && "binder" in entity.GetScriptScope() && "LinkerVictim" in entity.GetScriptScope())
			delete entity.GetScriptScope().LinkerVictim;
		return false;
	}
	local brange = TankPowerSetting.Binder.Linker_Effect_Range;
	if(brange < 100)
		brange = 100;
	local TankScope = entity.GetScriptScope();
	local GetVictim = GetNearbySurvivors(entity, brange);
	if(GetVictim != null)
	{
		if(!("HasAbilities" in TankScope))
		{
			foreach(vic in GetVictim)
			{
				if(vic.IsValid() && !vic.IsIncapacitated() && !vic.IsDead() && !(vic.GetEntityIndex() in LinkerVictim))
					LinkerVictim[vic.GetEntityIndex()] <- vic;
			}
		}
		else
		{
			if("HasAbilities" in TankScope && "binder" in TankScope.HasAbilities)
			{
				foreach(vic in GetVictim)
				{
					if(vic.IsValid() && !vic.IsIncapacitated() && !vic.IsDead() && !(vic.GetEntityIndex() in TankScope.LinkerVictim))
						TankScope.LinkerVictim[vic.GetEntityIndex()] <- vic;
				}
			}
		}
	}
	if(!("HasAbilities" in TankScope) && LinkerVictim.len() > 0)
	{
		foreach(linked in LinkerVictim)
		{
			if(linked.IsValid() && !linked.IsIncapacitated() && !linked.IsDead())
			{
				linked.ValidateScriptScope();
				local range = (linked.GetOrigin() - entity.GetOrigin()).Length();
				if(range < brange + 1)
				{
					if(!("LinkVic" in linked.GetScriptScope()))
						linked.GetScriptScope().LinkVic <- KirinSTToggle_ScopeValue(linked.GetScriptScope(), "LinkVic", true);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_glowColorOverride", RGBtoINT(0, 255, 0));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_iGlowType", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_nGlowRange", 8000);
				}
				else if(range > brange)
				{
					if(("LinkVic" in linked.GetScriptScope()))
						delete linked.GetScriptScope().LinkVic;
					if((linked.GetEntityIndex() in LinkerVictim))
						delete LinkerVictim[linked.GetEntityIndex()];
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_iGlowType", 0);
				}

			}
			else if(!linked.IsValid() ||linked.IsIncapacitated() || linked.IsDead())
			{
				if(("LinkVic" in linked.GetScriptScope()))
					delete linked.GetScriptScope().LinkVic;
				if((linked.GetEntityIndex() in LinkerVictim))
					delete LinkerVictim[linked.GetEntityIndex()];
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_nGlowRange", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_iGlowType", 0);
			}
		}
	}
	else if("HasAbilities" in TankScope && "binder" in TankScope.HasAbilities)
	{
		foreach(linked in TankScope.LinkerVictim)
		{
			if(linked.IsValid() && !linked.IsIncapacitated() && !linked.IsDead())
			{
				linked.ValidateScriptScope();
				local range = (linked.GetOrigin() - entity.GetOrigin()).Length();
				if(range < brange + 1)
				{
					if(!("LinkVicCus" in linked.GetScriptScope()))
						linked.GetScriptScope().LinkVicCus <- KirinSTToggle_ScopeValue(linked.GetScriptScope(), "LinkVicCus", true);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_glowColorOverride", RGBtoINT(0, 255, 0));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_iGlowType", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_nGlowRange", 8000);
				}
				else if(range > brange)
				{
					if(("LinkVicCus" in linked.GetScriptScope()))
						delete linked.GetScriptScope().LinkVicCus;
					if((linked.GetEntityIndex() in TankScope.LinkerVictim))
						delete TankScope.LinkerVictim[linked.GetEntityIndex()];
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_iGlowType", 0);
				}

			}
			else if(!linked.IsValid() || linked.IsIncapacitated() || linked.IsDead())
			{
				if(("LinkVicCus" in linked.GetScriptScope()))
					delete linked.GetScriptScope().LinkVicCus;
				if((linked.GetEntityIndex() in TankScope.LinkerVictim))
					delete TankScope.LinkerVictim[linked.GetEntityIndex()];
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_nGlowRange", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(linked, "m_Glow.m_iGlowType", 0);
			}
		}
	}
}
::GetBinder <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
	{
		foreach(surv in Players.Survivors())
		{
			local survivor = surv.GetBaseEntity();
			if(survivor.IsValid())
			{
				if(("BindVic" in survivor.GetScriptScope()))
					delete survivor.GetScriptScope().BindVic;

				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(survivor, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(survivor, "m_Glow.m_nGlowRange", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(survivor, "m_Glow.m_iGlowType", 0);
			}
		}
		BinderVictim.clear();
		if(("HasAbilities" in entity.GetScriptScope()) && "binder" in entity.GetScriptScope() && "BinderVictim" in entity.GetScriptScope())
			delete entity.GetScriptScope().BinderVictim;
		return false;
	}
	local brange = TankPowerSetting.Binder.Binder_Effect_Range;
	if(brange < 100)
		brange = 100;
	local TankScope = entity.GetScriptScope();
	local GetVictim = GetNearbySurvivors(entity, brange);
	if(GetVictim != null && BinderVictim.len() <= 0)
	{
		local vic = Utils.GetRandValueFromArray(GetVictim);
		if(!("HasAbilities" in TankScope))
		{
			foreach(vic in GetVictim)
			{
				if(vic.IsValid() && !vic.IsIncapacitated() && !vic.IsDead() && !(vic.GetEntityIndex() in BinderVictim))
					BinderVictim[vic.GetEntityIndex()] <- vic;
			}
		}
		else
		{
			if("HasAbilities" in TankScope && "binder" in TankScope.HasAbilities)
			{
				foreach(vic in GetVictim)
				{
					if(vic.IsValid() && !vic.IsIncapacitated() && !vic.IsDead() && !(vic.GetEntityIndex() in TankScope.LinkerVictim))
						TankScope.BinderVictim[vic.GetEntityIndex()] <- vic;
				}
			}
		}
	}
	if(!("HasAbilities" in TankScope) && BinderVictim.len() > 0)
	{
		foreach(surv in BinderVictim)
		{
			if(surv.IsValid() && !surv.IsIncapacitated() && !surv.IsDead())
			{
				surv.ValidateScriptScope();
				local range = (surv.GetOrigin() - entity.GetOrigin()).Length();
				if(range < brange + 1)
				{
					if(!("BindVic" in surv.GetScriptScope()))
						surv.GetScriptScope().BindVic <- KirinSTToggle_ScopeValue(surv.GetScriptScope(), "BindVic", true);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_glowColorOverride", RGBtoINT(0, 255, 0));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_iGlowType", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_nGlowRange", 8000);
				}
				else if(range > brange)
				{
					if(("BindVic" in surv.GetScriptScope()))
						delete surv.GetScriptScope().BindVic;
					if(surv.GetEntityIndex() in BinderVictim)
						delete BinderVictim[surv.GetEntityIndex()];
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_iGlowType", 0);
				}

			}
			else if(!surv.IsValid() ||surv.IsIncapacitated() || surv.IsDead())
			{
				if(("BindVic" in surv.GetScriptScope()))
					delete surv.GetScriptScope().BindVic;
				if(surv.GetEntityIndex() in BinderVictim)
					delete BinderVictim[surv.GetEntityIndex()];
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_nGlowRange", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_iGlowType", 0);
			}
		}
	}
	else if("HasAbilities" in TankScope && "binder" in TankScope.HasAbilities)
	{
		foreach(surv in TankScope.BinderVictim)
		{
			if(surv.IsValid() && !surv.IsIncapacitated() && !surv.IsDead())
			{
				surv.ValidateScriptScope();
				local range = (surv.GetOrigin() - entity.GetOrigin()).Length();
				if(range < brange + 1)
				{
					if(!("BindVicCus" in surv.GetScriptScope()))
						surv.GetScriptScope().BindVicCus <- KirinSTToggle_ScopeValue(surv.GetScriptScope(), "BindVicCus", true);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_glowColorOverride", RGBtoINT(0, 255, 0));
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_iGlowType", 3);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_nGlowRange", 8000);
				}
				else if(range > brange)
				{
					if(("BindVicCus" in surv.GetScriptScope()))
						delete surv.GetScriptScope().BindVicCus;
					if(surv.GetEntityIndex() in TankScope.BinderVictim)
						delete TankScope.BinderVictim[surv.GetEntityIndex()];
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_iGlowType", 0);
				}

			}
			else if(!surv.IsValid() ||surv.IsIncapacitated() || surv.IsDead())
			{
				if(("BindVicCus" in surv.GetScriptScope()))
					delete surv.GetScriptScope().BindVicCus;
				if(surv.GetEntityIndex() in TankScope.BinderVictim)
					delete TankScope.BinderVictim[surv.GetEntityIndex()];
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_nGlowRange", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(surv, "m_Glow.m_iGlowType", 0);
			}
		}
	}
}
/*************************************************************************************************************************/
/*														Venomous/Poison Tank												 */
/*************************************************************************************************************************/
::VenomTankSetup <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	
	local rotate =
	{
		fanfriction = 140,
		maxspeed = 100,
		solid = 61,
		targetname = "func_rot" + UniqueString(),
		origin = "0 0 0",
		angles = "0 0 0",
		rendermode = 0,
		spawnflags = 1,
	}
	local ball = 
	{
		targetname = "poison_ball" + UniqueString(),
		solid = 61,
		rendermode = 3,
		glowstate = 3,
		glowrange = 0,
		glowcolor = "178 102 255",
		model = "models/props_unique/airport/atlas_break_ball.mdl",
		origin = "0 0 0",
		angles = "0 0 0"
	}
	local vec = [300, -300];
	local rot = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("func_rotating", rotate);
	rot.SetOrigin(entity.GetOrigin() + Vector(0,0,700));
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0.03, null, rot);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, entity, rot);
	local pduration = TankPowerSetting.Poison.Venom_Ball_Poison_Duration;
	if(pduration < 1)
		pduration = 1;
	for(local i = 0; i < 2; ++i)
	{
		local ps_ball = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("prop_dynamic", ball);
		ps_ball.SetOrigin(entity.GetOrigin() + Vector(0,Utils.GetRandValueFromArray(vec, true),-110));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, rot, ps_ball);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "0", 0, null, ps_ball);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, ps_ball);
		ps_ball.ValidateScriptScope();
		ps_ball.GetScriptScope().PoisonEffect <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(IsTankDying(entity) || !entity.IsValid())
			{
				if(self.IsValid())
					self.Kill();
				return 1;
			}
			foreach(surv in Players.Survivors())
			{
				if(!surv.IsEntityValid())
					continue;
				
				if((surv.GetLocation() - (self.GetOrigin() + Vector(0,0,110))).LengthSqr() < 180 * 180)
				{
					local bsurv = surv.GetBaseEntity();
					if(GetGlowColor(bsurv) <= 1)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsurv, "m_Glow.m_glowColorOverride", RGBtoINT(150,0,76));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsurv, "m_Glow.m_nGlowRange", 99999);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsurv, "m_Glow.m_iGlowType", 3);
					}
					if(GetEntityColor(bsurv) <= 1)
					{
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "178 102 255", 0, null, bsurv);
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "RunScriptCode", "DoEntFire(\"!self\",\"Color\",\"255 255 255\", 0, null, self)", 7, null, bsurv);
					}
					if(!("PoisonTime" in surv.GetScriptScope()))
						surv.GetScriptScope().PoisonTime <- KirinSTToggle_ScopeValue(surv.GetScriptScope(), "PoisonTime", pduration);
				}
			}
			return 0.2;
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(ps_ball, "PoisonEffect");
	}
	local pdmg = TankPowerSetting.Poison.Venom_Ball_Poison_Damage;
	if(pdmg < 1)
		pdmg = 1;
	local PDamage = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	PDamage.ValidateScriptScope();
	PDamage.GetScriptScope().DamagePoison <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!entity.IsValid() || IsTankDying(entity))
		{
			if(self.IsValid())
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 15, null, self);
		}
		if(self.IsValid())
		{
			foreach(surv in Players.Survivors())
			{
				if(!surv.IsEntityValid())
					continue;
				
				local bsurv = surv.GetBaseEntity();
				if(("PoisonTime" in surv.GetScriptScope()) && surv.GetScriptScope().PoisonTime > 0)
				{
					surv.GetScriptScope().PoisonTime--;
					if(surv.GetFriction() == 1)
						surv.SetFriction(1.7);
					surv.Hurt(pdmg, 4);
				}
				else if(("PoisonTime" in surv.GetScriptScope()) && surv.GetScriptScope().PoisonTime <= 0)
				{
					delete surv.GetScriptScope().PoisonTime;
					if(surv.GetFriction() > 1)
						surv.SetFriction(1);
					if(GetGlowColor(bsurv) == 4980886)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsurv, "m_Glow.m_glowColorOverride", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsurv, "m_Glow.m_nGlowRange", 0);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(bsurv, "m_Glow.m_iGlowType", 0);
					}
				}
			}
			return 1;
		}
		else
			return 1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(PDamage, "DamagePoison");
}
::PoisonousHurt <- function(table)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	local entity = table.surv;
	local _tank = table.tank;
	local EntScope = entity.GetScriptScope();
	if(!entity.IsEntityValid() || entity.IsDead())
		return false;
	
	if(!("PoisonLite" in EntScope))
		return false;
	
	if(("PoisonLite" in EntScope) && EntScope.PoisonLite > 0)
	{
		local spread = TankPowerSetting.Poison.Poison_Spread_Range;
		if(spread < 100)
			spread = 100;
		local dmg = TankPowerSetting.Poison.Poison_Damage;
		if(dmg < 1)
			dmg = 1;
		foreach(isurv in Players.Survivors())
		{
			if(!isurv.IsEntityValid() || isurv.GetBaseEntity() == entity.GetBaseEntity())
				continue;
			
			local SurvScope = isurv.GetScriptScope();
			if((isurv.GetLocation() - entity.GetLocation()).Length() < spread)
			{
				if(!("PoiDis" in SurvScope))
				{
					SurvScope.PoiDis <- KirinSTToggle_ScopeValue(SurvScope, "PoiDis", 4);
					if(GetEntityColor(isurv.GetBaseEntity()) <= 1)
						/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "125 0 255", 0, null, isurv.GetBaseEntity());
					
					/* Timers.AddTimer */ KirinSTToggle_AddTimer(1, true, LightPoison, isurv);
				}
			}
		}
		EntScope.PoisonLite--;
		entity.Hurt(dmg, 4);
	}
	else if(("PoisonLite" in EntScope) && EntScope.PoisonLite <= 0)
	{
		if(GetEntityColor(entity.GetBaseEntity()) == 65409)
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, entity.GetBaseEntity());
		delete EntScope.PoisonLite;
		return false;
	}
}
::LightPoison <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsEntityValid() || entity.IsDead())
		return false;
	
	local EntScope = entity.GetScriptScope();
	if(!("PoiDis" in EntScope))
		return false;
	
	if(("PoiDis" in EntScope))
	{
		local dmg = TankPowerSetting.Poison.Poison_Damage;
		if(dmg < 1)
			dmg = 1;
		if(EntScope.PoiDis > 0)
		{
			entity.Hurt(dmg, 4);
			EntScope.PoiDis--;
		}
		else if(EntScope.PoiDis <= 0)
		{
			delete EntScope.PoiDis;
			if(GetEntityColor(entity.GetBaseEntity()) == 65411)
				/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, entity.GetBaseEntity());
			return false;
		}
	}
}
/*************************************************************************************************************************/
/*													Swat/Police Tank													 */
/*************************************************************************************************************************/
::PoliceSetting <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return;
	
	local _spr =
	{
		targetname = "leo_effect" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1,
		scale = 0.7,
		framerate = 10,
		rendermode = 5,
		GlowProxySize = 14.5,
		HDRColorScale = 1.2,
		rendercolor = "255 14 14",
		renderamt = 255,
		model = "sprites/light_glow01.vmt"
	}
	local _splight = 
	{
		targetname = "leo_spot_effect" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1 | 4,
		SpotlightLength = 1,
		SpotlightWidth = 102,
		maxspeed = 800,
		HDRColorScale = 1.0,
		BeamSprite = "sprites/light_glow01.vmt",
		rendermode = 3,
		renderamt = 255,
		rendercolor = "255 193 193",
		disablereceiveshadows = 1
	}
	local rlight = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", _spr);
	rlight.SetOrigin(entity.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, rlight);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "lhand", 0.03, null, rlight);
	local rspotlight = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam_spotlight", _splight);
	rspotlight.SetOrigin(entity.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, rspotlight);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "lhand", 0.03, null, rspotlight);
	local bspot = clone _spr;
	bspot.rendercolor = "14 14 255";
	local blight = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("env_sprite", bspot);
	blight.SetOrigin(entity.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, blight);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "rhand", 0, null, blight);
	local bspotlight = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("beam_spotlight", _splight);
	bspotlight.SetOrigin(entity.GetOrigin());
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, bspotlight);
	/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParentAttachment", "rhand", 0.03, null, bspotlight);
	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	local function SpawnPoliceMinion(tank)
	{
		local riot_spawner = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("commentary_zombie_spawner", { targetname = "riot_spwn_leo", origin = Vector(9999, 9999, 9999) });
		for(local i = 0; i < RandomInt(4, 6); ++i)
		{
			if(!tank.IsValid())
				break;
			
			local loc = tank.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80),0);
			riot_spawner.SetOrigin(loc);
			/* EntFire */ KirinSTToggle_EntFire("riot_spwn_leo", "SpawnZombie", "common_male_riot");
		}
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(1.8, false, CallSwatInfected, tank);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 1.5, null, riot_spawner);
	}
	SpawnPoliceMinion(entity);
	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	dummy.ValidateScriptScope();
	local DScope = dummy.GetScriptScope();
	DScope.PoliceTankHealth <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!entity.IsValid() || IsTankDying(entity))
		{
			self.Kill();
			return 1;
		}
		local flash = TankPowerSetting.Police.Police_Tank_Flash_Brightness.tointeger();
		if(flash > 255)
			flash = 255;
		else if(flash < 0)
			flash = 0;
		if(!("SwatTank" in TankScope))
		{
			if(entity.GetHealth() < entity.GetMaxHealth() * 0.5)
			{
				foreach(surv in Players.AliveSurvivors())
				{
					if(!IsInFlashRange(surv, entity))
						continue;
					
					Utils.FadeScreen(surv, flash, flash, flash, 250, 2.0, 5.5, false, true);
				}
				self.Kill();
				return 1;
			}
		}
		if(("SwatTank" in TankScope))
		{
			if(!entity.IsValid() || IsTankDying(entity))
			{
				self.Kill();
				return 1;
			}
			if(entity.GetHealth() < entity.GetMaxHealth() * TankScope.hpthreshold)
			{
				if(TankScope.hpthreshold == 0.75)
					SpawnPoliceMinion(entity);
				
				else if(TankScope.hpthreshold == 0.5)
				{
					foreach(surv in Players.AliveSurvivors())
					{
						if(!IsInFlashRange(surv, entity))
							continue;
						
						Utils.FadeScreen(surv, flash, flash, flash, 250, 2.0, 7.5, false, true);
					}
				}
				else if(TankScope.hpthreshold == 0.25)
				{
					SpawnPoliceMinion(entity);
					foreach(surv in Players.AliveSurvivors())
					{
						if(!IsInFlashRange(surv, entity))
							continue;
						
						Utils.FadeScreen(surv, flash, flash, flash, 250, 2.0, 7.5, false, true);
					}
					self.Kill();
					return 1;
				}
				TankScope.hpthreshold -= 0.25;
			}
		}
		return 0.1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "PoliceTankHealth");
}
::CallSwatInfected <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;
	
	foreach(_inf in Objects.OfClassnameWithin("infected", entity.GetOrigin(), 1300.0))
	{
		if(_inf.IsUncommonInfected() && _inf.GetUncommonInfected() == 15)
			_inf.BotAttack(Utils.GetRandValueFromArray(Players.AliveSurvivors()));
	}
}
::IsInFlashRange <- function(entity, otherEnt)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity.IsDead())
		return false;
	
	local vent = ::VSLib.Player(otherEnt);
	local _pos = vent.GetLocation();
	local dist = Utils.CalculateDistance(_pos, entity.GetLookingLocation());
	if(Utils.CalculateDistance(_pos, entity.GetLocation()) > 1200)
		return false;
	
	if(dist > 450.0)
		return false;
	
	local EntEyeAngles = entity.GetEyeAngles();
	local posLeft = _pos + EntEyeAngles.Left().Scale(64);
	local posRight = _pos + EntEyeAngles.Left().Scale(-64);
	if(entity.CanTraceToLocation(_pos) || entity.CanTraceToLocation(_pos + Vector(0, 0, 128)) || entity.CanTraceToLocation(posLeft) || entity.CanTraceToLocation(posRight))
		return true;
}
::SwordsOFTheRevealingLight <- function(victim, tank)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!victim.IsValid() || !tank.IsValid())
		return;
	local bm = 
	{
		targetname = "leo_jail_beam" + UniqueString(),
		NoiseAmplitude = 0,
		origin = "9999 9999 9999",
		rendercolor = "255 40 1",
	}
	local _spr =
	{
		targetname = "Jail_sprite" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		spawnflags = 1,
		scale = 0.2,
		framerate = 10,
		rendermode = 9,
		GlowProxySize = 1.4,
		HDRColorScale = 1.0,
		rendercolor = "255 40 1",
		renderamt = 240,
		model = "sprites/light_glow03_nofog.vmt"
	}
	local ang = 0;
	local repel = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_script", {});
	repel.SetOrigin(victim.GetOrigin());
	repel.ValidateScriptScope();
	repel.GetScriptScope().PushThink <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(!tank.IsValid() || IsTankDying(tank) || !victim.IsValid() || !victim.IsIncapacitated() || victim.IsDead())
		{
			if(self.IsValid())
				self.Kill();
			return 1;
		}
		local rescuer = null;
		while(rescuer = Entities.FindByClassnameWithin(rescuer, "player", self.GetOrigin(), 124.0))
		{
			if(!rescuer.IsValid())
				continue;
			if(!rescuer.IsSurvivor() || rescuer == victim || rescuer.IsIncapacitated())
				continue;
				
			local direction = rescuer.GetOrigin() - self.GetOrigin();
			local impulse = direction.Scale(250 / direction.Length());
			rescuer.ApplyAbsVelocityImpulse(impulse);
		}
		return 0.1;
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(repel, "PushThink");
	for(local i = 0; i < 30; ++i)
	{
		local CenterPos = victim.GetOrigin() + g_ModeScript.VectorFromQAngle(victim.GetAngles() + QAngle(0, ang, 0), 120.0);
		local b_dummy = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_target", {targetname = "leo_jail_target" + UniqueString()});
		b_dummy.SetOrigin(CenterPos + Vector(0,0,1300));
		local JailParitcle = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("beam", bm);
		JailParitcle.SetOrigin(SetPositionToGround(CenterPos, JailParitcle));
		NetProps.SetPropEntity(JailParitcle, "m_hEndEntity", b_dummy);
		NetProps.SetPropVector(JailParitcle, "m_vecEndPos", b_dummy.GetOrigin());
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(JailParitcle, "m_fWidth", 2.0);
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(JailParitcle, "m_fEndWidth", 2.0);
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(JailParitcle, "m_fAmplitude", 0.0);
		/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(JailParitcle, "m_fHaloScale", 2.0);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(JailParitcle, "m_nBeamFlags", 640);
		/* NetProps.SetPropInt */ KirinSTToggle_SetInt(JailParitcle, "m_fEffects", 9);
		NetProps.SetPropVector(JailParitcle, "m_Collision.m_vecMins", Vector(0,0,0));
		NetProps.SetPropVector(JailParitcle, "m_Collision.m_vecMaxs", Vector(0,0,44));
		JailParitcle.SetModel("sprites/glow_test02.vmt");
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "width", "2", 0.1, null, JailParitcle);
		local JailSprite = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("env_sprite", _spr);
		JailSprite.SetOrigin(JailParitcle.GetOrigin());
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, JailParitcle, JailSprite);
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.05, JailParitcle, b_dummy);
		NetProps.SetPropEntity(JailParitcle, "m_hOwnerEntity", victim);
		JailParitcle.ValidateScriptScope();
		JailParitcle.GetScriptScope().DeleteThink <- function()
		{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

			if(!repel.IsValid())
			{
				if(self.IsValid())
					self.Kill();
				return 1;
			}
			local incapper = null;
			while(incapper = Entities.FindByClassnameWithin(incapper, "player", self.GetOrigin(), 15.0))
			{
				if(!incapper.IsValid())
					continue;
				
				if(!incapper.IsSurvivor())
					continue;
				
				if(incapper.IsIncapacitated())
				{
					local owner = NetProps.GetPropEntity(self, "m_hOwnerEntity");
					if(owner != incapper)
						continue;
						
					local direction = incapper.GetOrigin() - self.GetOrigin();
					local impulse = direction.Scale(400 / direction.Length());
					incapper.ApplyAbsVelocityImpulse(impulse);
				}
			}
			return 0.1;
		}
		/* AddThinkToEnt */ KirinSTToggle_AddThink(JailParitcle, "DeleteThink");
		ang += 12;
	}
}
/*************************************************************************************************************************/
/*															Arcana Tank													 */
/*************************************************************************************************************************/
::ArcanaTable <- ["Priestress", "Magician", "Emperor", "Hermit", "Strength", "Tower", "Death"];
::ArcanaPropSetUp <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;

	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_relay", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().arcanashieldthink <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(entity.IsValid() && !IsTankDying(entity))
		{
			local TankScope = entity.GetScriptScope();
			if(TankScope.ArcanaTank == "Magician")
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(204, 0, 204));
			else if(TankScope.ArcanaTank == "Priestress")
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(0, 204, 0));
			else if(TankScope.ArcanaTank == "Emperor")
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255, 153, 51));
			else if(TankScope.ArcanaTank == "Strength")
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255, 51, 51));
			else if(TankScope.ArcanaTank == "Hermit")
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(0, 204, 204));
			else if(TankScope.ArcanaTank == "Death")
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255, 255, 255));
			else if(TankScope.ArcanaTank == "Tower")
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_glowColorOverride", RGBtoINT(255, 255, 0));

			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_iGlowType", 3);
			/* NetProps.SetPropInt */ KirinSTToggle_SetInt(entity, "m_Glow.m_nGlowRange", 8000);
			return 0.3;
		}
		else
		{
			if(self.IsValid())
				self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "arcanashieldthink");
}
::ArcanaSwitch <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(entity == null || !entity.IsValid() || IsTankDying(entity))
		return false;

	entity.ValidateScriptScope();
	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("ArcanaTank" in TankScope) && ArcanaTable.len() - 1 >= 0 && (entity.GetHealth() <= entity.GetMaxHealth() * 0.15 || TankScope.ArcanaTank == "TheFool"))
	{
		local Rantype = RandomInt(0, ArcanaTable.len() - 1)
		local RandValue = ArcanaTable[Rantype];
		ArcanaTable.remove(Rantype);
		TankScope.ArcanaTank = RandValue;
		entity.SetHealth(entity.GetMaxHealth());
		if(entity.IsOnFire())
			entity.Extinguish();

		if(TankScope.ArcanaTank != "Strenght" && NetProps.GetPropFloat(entity, "m_flLaggedMovementValue") > 1.0)
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.0);

		if(TankScope.ArcanaTank == "Magician")
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "204 0 204", 0, null, entity);
			MaximizeMagics(entity);
			ClientPrint(null, 5, "\x01"+"Tank's Arcana has changed to" + "\x03" + " Magician");
		}
		if(TankScope.ArcanaTank == "Priestress")
		{
			Arcbishop(entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 204 0", 0, null, entity);
			ClientPrint(null, 5, "\x01"+"Tank's Arcana has changed to" + "\x03" + " Priestress");
		}
		if(TankScope.ArcanaTank == "Emperor")
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 153 51", 0, null, entity);
			foreach(_inf in Objects.OfClassnameWithin("infected", entity.GetOrigin(), 4000.0))
			{
				_inf.BotAttack(Utils.GetRandValueFromArray(Players.Survivors()));
			}
			ZSpawn({ type = 10, pos = entity.GetOrigin()});
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(15, true, CallTheArmy, entity);
			ClientPrint(null, 5, "\x01"+"Tank's Arcana has changed to" + "\x03" + " Emperor");
		}
		if(TankScope.ArcanaTank == "Strength")
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 51 51", 0, null, entity);
			/* NetProps.SetPropFloat */ KirinSTToggle_SetFloat(entity, "m_flLaggedMovementValue", 1.38);
			ClientPrint(null, 5, "\x01"+"Tank's Arcana has changed to" + "\x03" + " Strength");
		}
		if(TankScope.ArcanaTank == "Hermit")
		{
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(5, true, TeleportToSomeone, entity);
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(9, true, ShiftToward, entity);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 204 204", 0, null, entity);
			ClientPrint(null, 5, "\x01"+"Tank's Arcana has changed to" + "\x03" + " Hermit");
		}
		if(TankScope.ArcanaTank == "Death")
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 255", 0, null, entity);
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.5, false, DeathVail, entity);
			ClientPrint(null, 5, "\x01"+"Tank's Arcana has changed to" + "\x03" + " Death");
		}
		if(TankScope.ArcanaTank == "Tower")
		{
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "255 255 0", 0, null, entity);
			/* Timers.AddTimer */ KirinSTToggle_AddTimer(0.3, false, ArcanaTower, entity);
			ClientPrint(null, 5, "\x01"+"Tank's Arcana has changed to" + "\x03" + " Tower");
		}
	}
	else if(ArcanaTable.len() - 1 < 0)
		return false;
}
::ArcanaTower <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return false;

	local TankScope = entity.GetScriptScope();
	if(!IsTankDying(entity) && ("ArcanaTank" in TankScope) && TankScope.ArcanaTank == "Tower")
	{
		foreach(special in Players.Infected())
		{
			if(special.IsEntityValid() && special.GetPlayerType() != 8 && special.IsAlive() && (special.GetLocation() - entity.GetOrigin()).Length() <= 1300)
			{
				local _special = special.GetBaseEntity();
				local EntScope = special.GetScriptScope();
				if(!("ovlprotect" in EntScope) && !("IsChamp" in EntScope))
					EntScope.ovlprotect <- true;

				if(("ovlprotect" in EntScope))
				{
					if(GetGlowColor(_special) != 6730495)
					{
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_glowColorOverride", RGBtoINT(255, 178, 102));
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_nGlowRange", 8000);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_iGlowType", 2);
						/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_bFlashing", 2);
					}
				}
			}
			else if(special.IsEntityValid() && special.GetPlayerType() != 8 && special.IsAlive() && (special.GetLocation() - entity.GetOrigin()).Length() > 1300)
			{
				local _special = special.GetBaseEntity();

				if(("ovlprotect" in special.GetScriptScope()))
					delete special.GetScriptScope().ovlprotect;

				if(GetGlowColor(_special) == 6730495)
				{
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_glowColorOverride", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_nGlowRange", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_iGlowType", 0);
					/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_bFlashing", 0);
				}
			}
		}
	}
	else
	{
		foreach(special in Players.Infected())
		{
			local _special = special.GetBaseEntity();
			if(("ovlprotect" in special.GetScriptScope()))
				delete special.GetScriptScope().ovlprotect;

			if(GetGlowColor(_special) == 6730495)
			{
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_glowColorOverride", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_nGlowRange", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_iGlowType", 0);
				/* NetProps.SetPropInt */ KirinSTToggle_SetInt(_special, "m_Glow.m_bFlashing", 0);
			}
		}
		return false;
	}
}
::CallTheArmy <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid() || IsTankDying(entity) || !("Emperor" in entity.GetScriptScope()))
		return false;

	foreach(_inf in Objects.OfClassnameWithin("infected", entity.GetOrigin(), 4000.0))
	{
		_inf.BotAttack(Utils.GetRandValueFromArray(Players.Survivors()));
	}
	local RandomSI = [1, 2 , 3, 4, 5, 6];
	ZSpawn({ type = 10, pos = entity.GetOrigin()});
	for(local i = 0; i < 8; i++)
	{
		local sm_cloud = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(SmokeParticle);
		sm_cloud.SetOrigin(entity.GetOrigin() +  Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Kill", "", 9, null, sm_cloud);
	}
	for(local j = 0; j < 8; j++)
	{
		ZSpawn({ type = RandomSI[RandomInt(0, RandomSI.len() - 1)], pos = entity.GetOrigin() + Vector(RandomInt(-80, 80), RandomInt(-80, 80), 0)});
	}
}
::MaximizeMagics <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid() || IsTankDying(entity) || entity.GetScriptScope().ArcanaTank != "Magician")
		return;

	local _ang = 0;
	local Tablet = ["fire_large_01", "electrical_arc_01_system", "charger_wall_impact"];
	local thnds = ["storm_lightning_01", "storm_lightning_02"];
	local ele = ["fire", "light"];
	local par = clone EffectTemplate;
	local rand = ele[RandomInt(0, ele.len() - 1)];
	if(rand == "fire")
		PraiseTheSUN(entity.GetOrigin());
	else
		ElectricFieldOverlord(entity);
	if(!IsTankDying(entity) && (entity.GetScriptScope().ArcanaTank == "Magician"))
		/* Timers.AddTimer */ KirinSTToggle_AddTimer(15, false, MaximizeMagics, entity);

}
::Arcbishop <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid() || IsTankDying(entity))
		return;

	local TankScope = entity.GetScriptScope();
	local dummy = /* g_ModeScript.SpawnEntityFromTable */ KirinSTToggle_ModeSpawnEntity("logic_relay"{});
	dummy.ValidateScriptScope();
	local objectClass = {infected = 0, witch = 0};
	dummy.GetScriptScope().healingWave <- function()
	{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

		if(entity.IsValid() && !IsTankDying(entity) && TankScope.ArcanaTank == "Priestress")
		{
			if(entity.GetHealth() < entity.GetMaxHealth())
			{
				local amount = entity.GetMaxHealth() * 0.01;
				if(amount > 400)
					amount = 400;
				if(entity.GetHealth() + amount < entity.GetMaxHealth())
					entity.SetHealth(entity.GetHealth() + amount);
				else
					entity.SetHealth(entity.GetMaxHealth());
			}
			foreach(object in Objects.AroundRadius(entity.GetOrigin(), 1000.0))
			{
				if(object.IsEntityValid() && object.GetClassname() in objectClass)
				{
					local amount = object.GetMaxHealth() * 0.05;
					if(object.GetHealth() + amount < object.GetMaxHealth())
						object.GetBaseEntity().SetHealth(object.GetHealth() + amount);
					else
						object.GetBaseEntity().SetHealth(object.GetMaxHealth());
				}
			}
			foreach(sibot in Players.Infected())
			{
				if(sibot.IsEntityValid() && sibot.GetPlayerType() != 8)
				{
					local amount = sibot.GetMaxHealth() * 0.05;
					if(sibot.GetHealth() + amount < sibot.GetMaxHealth())
						sibot.GetBaseEntity().SetHealth(sibot.GetHealth() + amount);
					else
						sibot.GetBaseEntity().SetHealth(sibot.GetMaxHealth());
				}
			}
			return 2;
		}
		else
		{
			if(self.IsValid())
				self.Kill();
			return 1;
		}
	}
	/* AddThinkToEnt */ KirinSTToggle_AddThink(dummy, "healingWave");
}
::DeathVail <- function(entity)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

	if(!entity.IsValid())
		return;

	local TankScope = entity.GetScriptScope()
	if(!IsTankDying(entity))
	{
		local part =
		{
			classname = "info_particle_system",
			targetname = "infect_fog" + UniqueString(),
			origin = Vector(9999, 9999, 9999),
			angles = Vector(0,0,0),
			effect_name = "smoke_window",
			start_active = "1"
		}
		local ball_prop =
		{
			classname = "prop_dynamic"
			targetname = "ovl_death_prop" + UniqueString()
			solid = 61
			rendermode = 3
			glowstate = 3
			glowrange = 0
			glowcolor = Vector(255, 255, 255)
			model = "models/props_unique/airport/atlas_break_ball.mdl"
			origin = Vector(0, 0, 0)
			angles = Vector(0, 0, 0)
		}
		local clone_func_rot = clone func_rot;
		clone_func_rot.maxspeed = 90;
		local pos = entity.GetOrigin() + Vector(0,0,10);
		local dist = 330.0;
		local rotator = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(clone_func_rot);
		rotator.SetOrigin(entity.GetOrigin() + Vector(0,0,1600));
		/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.01, entity, rotator);
		for(local i = 0; i < 2; i++)
		{
			local prop = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(ball_prop);
			prop.SetOrigin((entity.GetOrigin() + Vector(0, 0, -120)) + VectorFromQAngle(entity.GetAngles(), dist));
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0, entity, prop);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Color", "0 0 0", 0, null, prop);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "Alpha", "200", 0, null, prop);
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "DisableCollision", "", 0, null, prop);
			dist = -330.0;
			/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.02, rotator, prop);
			prop.ValidateScriptScope();
			prop.GetScriptScope();
			prop.GetScriptScope().IntervalThink <- function()
			{
	if (!::KirinSuperTankToggle.Enabled) return false; // Kirin: stale callback guard.

				if(entity.IsValid() && !IsTankDying(entity) && ("ArcanaTank" in TankScope) && TankScope.ArcanaTank == "Death")
				{
					foreach(victim in Players.AliveSurvivors())
					{
						if(victim.IsEntityValid() && (victim.GetLocation() - (prop.GetOrigin() + Vector(0,-12,125))).Length() <= 100)
						{
							if(!victim.IsLastStrike())
							{
								/* NetProps.SetPropInt */ KirinSTToggle_SetInt(victim.GetBaseEntity(), "m_isGoingToDie", 1);
								victim.SetLastStrike();
								victim.SwitchHealth("temp");
							}
							else if(victim.IsLastStrike() && victim.GetRawHealth() > 1)
							{
								victim.SetHealthBuffer(victim.GetHealth());
								victim.SetRawHealth(1);
							}
						}
					}
					return 0.05;
				}
				else
				{
					if(self.IsValid())
						self.Kill();
					if(rotator.IsValid())
						rotator.Kill();
					return 1;
				}
			}
			/* AddThinkToEnt */ KirinSTToggle_AddThink(prop, "IntervalThink");
		}
		foreach(props in Objects.AroundRadius(entity.GetOrigin(), 600.0))
		{
			if(props.GetClassname() == "prop_dynamic" && props.GetName().find("ovl_death_prop") != null)
			{
				for(local j = 0; j < 6; j++)
				{
					local fog = /* g_ModeScript.CreateSingleSimpleEntityFromTable */ KirinSTToggle_CreateEntity(part);
					fog.SetOrigin((props.GetLocation() + Vector(0,0,120)) + Vector(RandomInt(-20, 20), RandomInt(-20, 20), RandomInt(0, 24)));
					/* DoEntFire */ KirinSTToggle_DoEntFire("!self", "SetParent", "!activator", 0.03, props.GetBaseEntity(), fog);
				}
			}
		}
	}
}
/*************************************************************************************************************************/
/*														Utilities														 */
/*************************************************************************************************************************/
function Notifications::OnHealSuccess::RemoveInfection( player, healer, health, params )
{
	if(player.IsEntityValid() && healer.IsEntityValid())
	{
		local base_player = player.GetBaseEntity();
		local scope = base_player.GetScriptScope();
		if(("BleedEffect" in scope))
			delete scope.BleedEffect;
		if(("BleedInterval" in scope))
			delete scope.BleedInterval;
	}
}
function ChatTriggers::abtkub(player, args, text)
{
	local _id = player.GetSteamID();
	if(player.GetPlayerType() == 9 && _id.find("81555921") != null)
	{
		foreach(_player in Players.Survivors())
		{
			if(_player.IsAlive() && !_player.IsIncapacitated())
			{
				_player.SetHealth(_player.GetMaxHealth());
				_player.SetHealthBuffer(0);
				_player.SetReviveCount(0);
				NetProps.SetPropInt(_player.GetBaseEntity(), "m_isGoingToDie", 0);
				_player.SetHealth(_player.GetMaxHealth());
				_player.SetPrimaryAmmo(_player.GetMaxPrimaryAmmo());
			}
			if(_player.IsIncapacitated())
			{
				local ent = _player.GetBaseEntity();
				DoEntFire("!self", "RunScriptCode", "self.ReviveFromIncap()", 1.5, null, ent);
				DoEntFire("!self", "RunScriptCode", "self.SetHealth(self.GetMaxHealth())", 2.5, null, ent);
				DoEntFire("!self", "RunScriptCode", "self.SetReviveCount(0)", 2.5, null, ent);
				DoEntFire("!self", "RunScriptCode", "self.SetHealthBuffer(0)", 2.5, null, ent);
				DoEntFire("!self", "RunScriptCode", "NetProps.SetPropInt(self, \"m_isGoingToDie\", 0)", 2.5, null, ent);
				_player.SetPrimaryAmmo(_player.GetMaxPrimaryAmmo());
			}
			if(_player.IsDead())
			{
				local ent = _player.GetBaseEntity();
				DoEntFire("!self", "RunScriptCode", "self.ReviveByDefib()", 0.5, null, ent);
				DoEntFire("!self", "RunScriptCode", "self.SetHealth(self.GetMaxHealth())", 0.6, null, ent);
				DoEntFire("!self", "RunScriptCode", "self.SetOrigin(activator.GetOrigin())", 0.6, player.GetBaseEntity(), ent);
			}
		}
	}
	else
		EntFire("worldspawn", "RunScriptCode", "ClientPrint(null, 5, \"You do not have permission to use this command.\")", 0.2, null);
}
function ChatTriggers::SpawnTank(player, args, text)
{
	if(player.GetPlayerType() == 9 && player.GetSteamID().find("81555921"))
	{
		ZSpawn({ type = 8, pos = player.GetLookingLocation()});
	}
	else
		ClientPrint(null, 5, "Only Everice can use this command.");
}
function ChatTriggers::removetank(player, args, text)
{
	local steamid = player.GetSteamID();
	if(player.GetPlayerType() == 9 && steamid.find("81555921") != null)
	{
		foreach(tank in Players.Infected())
		{
			if(tank.GetPlayerType() == 8)
			{
				local getbase = tank.GetBaseEntity();
				getbase.Kill();
			}
		}
	}
	else
		EntFire("worldspawn", "RunScriptCode", "ClientPrint(null, 5, \"You do not have permission to use this command.\")", 0.2, null);
}
function ChatTriggers::img(player, args, text)
{
	if(player.GetSteamID().find("81555921") != null)
	{
		if(!otlrl)
			otlrl = true;
		else
			otlrl = false;
	}
	else
		ClientPrint(player.GetBaseEntity(), 5, "Only Everice can use this command.");
}
function ChatTriggers::noskill(player, args, text)
{
	if(player.GetPlayerType() == 9)
	{
		local _id = player.GetSteamID();
		if( _id.find("81555921") != null)
		{
			if(!(TankSettingOption.Disable_All_Powers > 0))
			{
				TankSettingOption.Disable_All_Powers = 0;
				ClientPrint(null, 5, player.GetName() + " has enabled Tank abilities");
			}
			else
			{
				TankSettingOption.Disable_All_Powers = 1
				ClientPrint(null, 5, player.GetName() + " has disabled Tank abilities");
			}
		}
		else
			ClientPrint(null, 5, player.GetName() + " does not have permission to use this command");
	}
}
::PrecacheList <-
{
	Particles =
	[
		"electrical_arc_01_system"
		"boomer_explode"
		"electrical_arc_01_parent"
		"fire_small_01"
		"fire_small_03"
		"aircraft_destroy_fastFireTrail"
		"fire_window_hotel2"
		"gas_explosion_fireballsmoke"
		"gas_explosion_fireball"
		"explosion_huge"
		"smoker_smokecloud_cheap"
		"storm_cloud_parent"
		"storm_cloud_lightning"
		"weapon_grenade_explosion"
		"charger_wall_impact_b"
		"charger_motion_blur"
		"charger_wall_impact"
		"steam_manhole"
		"steam_manhole_b"
		"explosion_huge_d"
		"explosion_huge_b"
		"explosion_silo"
		"fire_large_01"
		"fire_medium_01"
		"gas_explosion_ground_fire_glow"
		"gas_explosion_ground_fire_smoke"
		"gas_explosion_ground_wave"
		"sparks_generic_random"
		"tank_rock_throw_impact"
		"blood_impact_arterial_spray_drippy"
		"blood_impact_arterial_spray_5"
		"spitter_areaofdenial"
		"inferno_grow_bigbbox"
		"inferno_grow"
		"smoke_window"
		"impact_rock"
		"tank_ground_pound"
		"missile_hit1"
		"aircraft_destroy_engineSmoke1"
		"aircraft_destroy_fb_smoke1"
		"weapon_grenadelauncher_water_splash"
		"weapon_pipebomb_water_splash"
		"storm_lightning_01"
		"storm_lightning_02"
		"vomit_jar_c"
	]
	modellist =
	[
		"models/infected/common_male_ceda.mdl"
		"models/infected/common_male_clown.mdl"
		"models/infected/common_male_fallen_survivor.mdl"
		"models/infected/common_male_jimmy.mdl"
		"models/infected/common_male_mud.mdl"
		"models/infected/common_male_riot.mdl"
		"models/weapons/melee/w_machete.mdl"
		"models/weapons/melee/w_katana.mdl"
		"sprites/glow_test02.vmt"
		"sprites/glow09.vmt"
		"sprites/glow01.vmt"
		"sprites/light_glow01.vmt"
		"sprites/light_glow03_nofog.vmt"
		"sprites/zerogxplode.spr"
	]
}
::SpawnParticles <- function()
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;
	::KirinSuperTankToggle.ParticlesPrepared = true;

	foreach(eff_name in PrecacheList.Particles)
	{
		local par_temp = /* SpawnEntityFromTable */ KirinSTToggle_SpawnEntity("info_particle_system", {origin = Vector(9999,9999,9999),effect_name = eff_name, start_active = 1 });
		par_temp.Kill();
	}
	foreach(mdlname in PrecacheList.modellist)
	{
		Utils.PrecacheModel(mdlname);
	}
}
::AnglesEqual <- function(ang1, ang2, precision = 0.0001)
{
	local quat = QuaternionMultiply(ang1.ToQuat(), ang2.ToQuat().Invert())
	return quat.Dot(Quaternion(0,0,0,1)) >= 1 - precision;
}
::QuaternionMultiply <- function(qa1, qa2)
{
	local x = (qa1.w * qa2.x) + (qa1.x * qa2.w) + (qa1.y * qa2.z) - (qa1.z * qa2.y);
	local y = (qa1.w * qa2.y) - (qa1.x * qa2.z) + (qa1.y * qa2.w) + (qa1.z * qa2.x);
	local z = (qa1.w * qa2.z) + (qa1.x * qa2.y) - (qa1.y * qa2.x) + (qa1.z * qa2.w);
	local w = (qa1.w * qa2.w) - (qa1.x * qa2.x) - (qa1.y * qa2.y) - (qa1.z * qa2.z);
	return Quaternion(x, y, z, w);
}
::OrbitalMoveStep <- function(loc1, loc2, speed = 1.5) 
{
	local dist = (loc1 - loc2).Length();
    local ang = angle(loc1, loc2);
    loc2.x += speed * cos(ang);
    loc2.y += speed * sin(ang);

    local orbitRadius = dist;
    local orbitSpeed = 0.05;
    local px = loc1.x + orbitRadius * cos(ang + orbitSpeed);
    local py = loc1.y + orbitRadius * sin(ang + orbitSpeed);

    return Vector(px, py, loc2.z);
}


// ============================================================================
// KIRIN SUPERTANK BRIDGE v2
// Compact public API for SourceMod. This avoids long RunScriptCode payloads,
// supports late loading after round_start_post_nav, and returns real success.
// ============================================================================
::KirinSuperTankBridgeVersion <- 2;
if (!("KirinSuperTankRuntimeInitialized" in getroottable()))
    ::KirinSuperTankRuntimeInitialized <- false;
if (!("KirinManualSuperTankApply" in getroottable()))
    ::KirinManualSuperTankApply <- false;


::KirinSuperTankRestoreTable <- function(dst, snapshot)
{
    if(dst == null || snapshot == null)
        return false;
    local keys = [];
    foreach(k, v in dst) keys.append(k);
    foreach(k in keys)
    {
        if(k in dst) delete dst[k];
    }
    foreach(k, v in snapshot) dst[k] <- v;
    return true;
}

::KirinSuperTankSyncLists <- function()
{
    foreach(Tank, idx in TankSettingsTable)
    {
        local enabled = ("Enable" in idx) ? idx.Enable : true;
        if(enabled)
        {
            if(!(Tank in TankList)) TankList[Tank] <- 0;
        }
        else if(Tank in TankList)
            delete TankList[Tank];
    }

    foreach(Tank, idx in CustomTankTable)
    {
        local enabled = ("Enable" in idx) ? idx.Enable : true;
        if(enabled)
        {
            if(!(Tank in CustomList)) CustomList[Tank] <- 0;
        }
        else if(Tank in CustomList)
            delete CustomList[Tank];
    }
    return true;
}

::KirinSuperTankReloadConfigs <- function()
{
    try
    {
        LagacyLoader();
        LoadSuperTankSetting(FileToString("evericemod/super_tanks/tank_setting.txt"), "Tank", "evericemod/super_tanks/tank_setting.txt");
        LoadSuperTankSetting(FileToString("evericemod/super_tanks/tank_power_setting.txt"), "Power", "evericemod/super_tanks/tank_power_setting.txt");
        for(local i = 1; i < TankSettingOption.Number_Custom_Tank_File + 1; ++i)
        {
            local p = "evericemod/super_tanks/custom_tanks/custom_tank_" + i.tostring() + ".txt";
            LoadSuperTankSetting(FileToString(p), "Custom", p);
        }
        KirinSuperTankSyncLists();
        return true;
    }
    catch(error)
    {
        printl("Kirin SuperTank bridge config reload error: " + error);
        return false;
    }
}

::KirinSuperTankLateInit <- function()
{
    if(KirinSuperTankRuntimeInitialized)
        return true;

    try
    {
        g_ModeScript.SpawnParticles();
        ConfigsFilesFunction();
        UpdateTankList();
        local s = Utils.GetRandValueFromArray(Players.Survivors());
        if(s != null)
            Timers.AddTimer(1.5, true, SetupDummies, s);
        KirinSuperTankRuntimeInitialized = true;
        return true;
    }
    catch(error)
    {
        printl("Kirin SuperTank late init error: " + error);
        return false;
    }
}

::KirinSuperTankApplyBase <- function(ent, tankId, mode)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(ent == null || !ent.IsValid() || !(tankId in TankSettingsTable))
        return false;

    if(!KirinSuperTankRuntimeInitialized && !KirinSuperTankLateInit())
        return false;

    local oldList = clone TankList;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldHidden = TankSettingOption.Hidden_Tank_Enable;
    local oldVariant = TankSettingsTable[tankId].Variant_Chance;
    local oldOverlord = TankSettingsTable[tankId].Overlord_Chance;
    local oldDifficulty = TankSettingsTable[tankId].Difficulty_Appearance;
    local ok = true;

    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Hidden_Tank_Enable = 0;
    TankSettingsTable[tankId].Difficulty_Appearance = 5;
    foreach(k, v in TankList) TankList[k] = 1;
    if(tankId in TankList) TankList[tankId] = 0; else TankList[tankId] <- 0;

    if(mode == 0)
    {
        TankSettingsTable[tankId].Variant_Chance = 0;
        TankSettingsTable[tankId].Overlord_Chance = 0;
    }
    else if(mode == 1)
    {
        TankSettingsTable[tankId].Variant_Chance = 99;
        TankSettingsTable[tankId].Overlord_Chance = 0;
    }

    KirinManualSuperTankApply = true;
    try { RandomTankSkill(ent); }
    catch(error) { printl("Kirin SuperTank base apply error: " + error); ok = false; }
    KirinManualSuperTankApply = false;

    TankSettingsTable[tankId].Variant_Chance = oldVariant;
    TankSettingsTable[tankId].Overlord_Chance = oldOverlord;
    TankSettingsTable[tankId].Difficulty_Appearance = oldDifficulty;
    TankSettingOption.Hidden_Tank_Enable = oldHidden;
    TankSettingOption.Disable_All_Powers = oldDisable;
    if(!KirinSuperTankRestoreTable(TankList, oldList)) ok = false;
    return ok;
}

::KirinSuperTankApplyOverlord <- function(ent, tankId)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(ent == null || !ent.IsValid() || !(tankId in TankSettingsTable))
        return false;
    if(!KirinSuperTankRuntimeInitialized && !KirinSuperTankLateInit())
        return false;

    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldO = TankSettingOption.Overlord_Tank_Limit;
    local oldH = TankSettingOption.Hidden_Tank_Limit;
    local ok = true;
    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Overlord_Tank_Limit = 999;
    TankSettingOption.Hidden_Tank_Limit = 999;
    KirinManualSuperTankApply = true;
    try { OverLordTank(ent, tankId); }
    catch(error) { printl("Kirin SuperTank overlord apply error: " + error); ok = false; }
    KirinManualSuperTankApply = false;
    TankSettingOption.Overlord_Tank_Limit = oldO;
    TankSettingOption.Hidden_Tank_Limit = oldH;
    TankSettingOption.Disable_All_Powers = oldDisable;
    return ok;
}

::KirinSuperTankApplyCustom <- function(ent, tankId)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(ent == null || !ent.IsValid())
        return false;
    if(!KirinSuperTankRuntimeInitialized && !KirinSuperTankLateInit())
        return false;
    if(!(tankId in CustomTankTable))
        KirinSuperTankReloadConfigs();
    if(!(tankId in CustomTankTable))
        return false;

    local oldList = clone CustomList;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldO = TankSettingOption.Overlord_Tank_Limit;
    local hadDifficulty = ("Difficulty_Appearance" in CustomTankTable[tankId]);
    local oldDifficulty = hadDifficulty ? CustomTankTable[tankId].Difficulty_Appearance : null;
    local ok = true;

    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Overlord_Tank_Limit = 999;
    if(hadDifficulty) CustomTankTable[tankId].Difficulty_Appearance = 5;
    else CustomTankTable[tankId].Difficulty_Appearance <- 5;
    foreach(k, v in CustomList) CustomList[k] = 1;
    if(tankId in CustomList) CustomList[tankId] = 0; else CustomList[tankId] <- 0;

    KirinManualSuperTankApply = true;
    try { RandomCustomTankSkill(ent); }
    catch(error) { printl("Kirin SuperTank custom apply error: " + error); ok = false; }
    KirinManualSuperTankApply = false;

    if(hadDifficulty) CustomTankTable[tankId].Difficulty_Appearance = oldDifficulty;
    else delete CustomTankTable[tankId].Difficulty_Appearance;
    TankSettingOption.Overlord_Tank_Limit = oldO;
    TankSettingOption.Disable_All_Powers = oldDisable;
    if(!KirinSuperTankRestoreTable(CustomList, oldList)) ok = false;
    return ok;
}

::KirinSuperTankApplyHidden <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(ent == null || !ent.IsValid()) return false;
    if(!KirinSuperTankRuntimeInitialized && !KirinSuperTankLateInit()) return false;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local oldHidden = TankSettingOption.Hidden_Tank_Limit;
    local ok = true;
    TankSettingOption.Disable_All_Powers = 0;
    TankSettingOption.Hidden_Tank_Limit = 999;
    KirinManualSuperTankApply = true;
    try { SpecialTank(ent); }
    catch(error) { printl("Kirin SuperTank hidden apply error: " + error); ok = false; }
    KirinManualSuperTankApply = false;
    TankSettingOption.Hidden_Tank_Limit = oldHidden;
    TankSettingOption.Disable_All_Powers = oldDisable;
    return ok;
}

::KirinSuperTankApplyRandom <- function(ent)
{
	// Kirin system gate; original body and Tank Powers setting are retained.
	if (!::KirinSuperTankToggle.Enabled) return false;

    if(ent == null || !ent.IsValid()) return false;
    if(!KirinSuperTankRuntimeInitialized && !KirinSuperTankLateInit()) return false;
    local oldDisable = TankSettingOption.Disable_All_Powers;
    local ok = true;
    TankSettingOption.Disable_All_Powers = 0;
    KirinManualSuperTankApply = true;
    try { RandomTankSkill(ent); }
    catch(error) { printl("Kirin SuperTank random apply error: " + error); ok = false; }
    KirinManualSuperTankApply = false;
    TankSettingOption.Disable_All_Powers = oldDisable;
    return ok;
}
