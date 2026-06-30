/*
*									WARNING This script is CLASSIFIED
*			Only authorized personel with security clearance lv3 or above can access to this mod
*							Access by unauthorized personel is strictly PROHIBITED
*							  Perpetrator will be tracked, located and detained
*		- Approved by O5 Council
*		- Everice, Authorized personel
*
*      Author profile: https://steamcommunity.com/id/everember
*/
Convars.SetValue("sv_consistency", 0);
printl("Lightning Strike in Hard Rain by Everice");
PrecacheEntityFromTable({classname = "env_sprite", model = "sprites/light_glow03_nofog.vmt"});
::LSHSettings <-
{
	mod_enable = 1,
	chapter_1 = 1,
	chapter_2 = 1,
	chapter_3 = 1,
	chapter_4 = 1,
	chapter_5 = 1
	z_lightning_damage = 20,
	z_lightning_aoe = 200,
	z_lightning_stumble = 1,
	z_lightning_frequency = 1.0,
}
::LigtningStrikeHardrain <- 
{
	OnGameEvent_round_start_post_nav = function(event)
	{
		g_ModeScript.PrecacheParticles();
		g_ModeScript.HardRainThunder();
	}
}
function HardRainThunder()
{
	local MapName = Director.GetMapName();
	local mname =
	{
		c4m1_milltown_a = 1,
		c4m2_sugarmill_a = 1
		c4m3_sugarmill_b = 1,
		c4m4_milltown_b = 1,
		c4m5_milltown_escape = 1
	}
	if(!(MapName in mname))
		return;
	
	local SoundTable = 
	[
		"ambient/weather/thunderstorm/lightning_strike_3.wav", 
		"ambient/weather/thunderstorm/lightning_strike_2.wav", 
		"ambient/weather/thunderstorm/lightning_strike_4.wav"
		"ambient/ambience/rainscapes/Thunder_close04.wav", 
		"ambient/weather/thunderstorm/thunder_far_away_1.wav",
		"ambient/weather/thunderstorm/thunder_3.wav",
	];
	local l_effect = ["storm_lightning_01", "storm_lightning_02"];
	local vec_far = [1200, 1100, 1000, 900, 800, 700, -700, -800, -900, -1000, -1100, -1200];
	local vec_near = [600, 500, 400, 300, 200, -200, -300, -400, -500, -600];
	local vec_close = [300, 250, 200, 150, 100, 0, -100, -150, -200, -250, -300];
	local far_near = ["Far", "Near", "Close"];
	local lightning_table =
	{
		targetname = "lightning_" + UniqueString(),
		origin = "9999 9999 9999",
		angles = "0 0 0",
		effect_name = "",
		start_active = 0,
		cpoint1 = ""
	}
	local hurt_table =
	{
		targetname = "lightning_hurt" + UniqueString(),
		origin = "9999 9999 9999",
		angles = "9999 9999 9999",
		damage = 20,
		DamageType = 72,
		DamageRadius = 200
	}
	local lightball =
	{
		targetname = "light_effect" + UniqueString(),
		disablereceiveshadows = 0,
		fademindist = -1,
		scale = 1.9,
		framerate = 10,
		rendermode = 9,
		GlowProxySize = 20.55,
		HDRColorScale = 0.9,
		rendercolor = "255 128 0",
		renderamt = 200,
		model = "sprites/light_glow03_nofog.vmt"
	}
	local sprk = clone lightning_table;
	sprk.effect_name = "sparks_generic_random";
	sprk.targetname = "sprk_effect" + UniqueString();
	delete sprk.cpoint1;
	local StringTarget = "tdh_lgnt" + UniqueString();
	lightning_table.cpoint1 = StringTarget;
	local target = SpawnEntityFromTable("info_particle_target", {targetname = StringTarget, spawnflags = 0});
	target.ValidateScriptScope();
	local tScope = target.GetScriptScope();
	local lighthurt = SpawnEntityFromTable("point_hurt", hurt_table);
	local sprite = SpawnEntityFromTable("env_sprite", lightball);
	lightning_table.effect_name = l_effect[RandomInt(0, 1)];
	local light_strike = SpawnEntityFromTable("info_particle_system", lightning_table);
	local Spark = SpawnEntityFromTable("info_particle_system", sprk);
	tScope.LightningStrike <- function()
	{
		if(LSHSettings.mod_enable < 1)
			return 1;
		if(MapName == "c4m1_milltown_a" && LSHSettings.chapter_1 < 1)
			return 1;
		else if(MapName == "c4m2_sugarmill_a" && LSHSettings.chapter_2 < 1)
			return 1;
		else if(MapName == "c4m3_sugarmill_b" && LSHSettings.chapter_3 < 1)
			return 1;
		else if(MapName == "c4m4_milltown_b" && LSHSettings.chapter_4 < 1)
			return 1;
		else if(MapName == "c4m5_milltown_escape" && LSHSettings.chapter_5 < 1)
			return 1;
		
		local lgt_dmg = LSHSettings.z_lightning_damage;
		local lgt_aoe = LSHSettings.z_lightning_aoe;
		if(lgt_dmg < 5)
			lgt_dmg = 5;
		if(lgt_aoe < 60)
			lgt_dmg = 60;
		local Refire = RandomInt(0, 100);
		local victim = g_ModeScript.GetRandomTarget();
		if(victim == null || !victim.IsValid() || victim.IsDead())
			return 0.5;
		
		local loc = victim.GetOrigin();
		loc.z = 1200;
		local strikepos = far_near[RandomInt(0, 2)];
		if(strikepos == "Near")
			loc = loc + Vector(vec_near[RandomInt(0, vec_near.len() - 1)], vec_near[RandomInt(0, vec_near.len() - 1)], 0);
		else if(strikepos == "Close")
			loc = loc + Vector(vec_close[RandomInt(0, vec_close.len() - 1)], vec_close[RandomInt(0, vec_close.len() - 1)], 0);
		else
			loc = loc + Vector(vec_far[RandomInt(0, vec_far.len() - 1)], vec_far[RandomInt(0, vec_far.len() - 1)], 0);
		
		lighthurt.__KeyValueFromInt("damage", lgt_dmg);
		lighthurt.__KeyValueFromInt("DamageRadius", lgt_aoe);
		target.SetOrigin(g_ModeScript.GetGroundPosition(loc, target));
		lighthurt.SetOrigin(target.GetOrigin());
		sprite.SetOrigin(target.GetOrigin());
		NetProps.SetPropString(light_strike, "m_iszEffectName", l_effect[RandomInt(0, 1)]);
		light_strike.SetOrigin(loc);
		Spark.SetOrigin(lighthurt.GetOrigin());
		DoEntFire("!self", "Start", "", 0, null, light_strike);
		DoEntFire("!self", "Start", "", 0, null, Spark);
		DoEntFire("!self", "ShowSprite", "", 0, null, sprite);
		DoEntFire("!self", "Hurt", "", 0.03, null, lighthurt);
		DoEntFire("!self", "Stop", "", 0.2, null, light_strike);
		DoEntFire("!self", "Stop", "", 0.2, null, Spark);
		DoEntFire("!self", "HideSprite", "", 0.25, null, sprite);
		if(LSHSettings.z_lightning_stumble > 0)
		{
			local ent = null;
			while(ent = Entities.FindByClassnameWithin(ent, "player", lighthurt.GetOrigin(), 120.0))
			{
				if(ent.IsValid() && !ent.IsDead() && !ent.IsIncapacitated())
				{
					if(ent.IsSurvivor())
					{
						ent.Stagger(lighthurt.GetOrigin());
						continue;
					}
					else if(!ent.IsSurvivor())
					{
						ent.Stagger(lighthurt.GetOrigin());
						ent.TakeDamage(ent.GetMaxHealth() * 0.15, 72, null);
					}
				}
			}
		}
		EmitSoundOn(SoundTable[RandomInt(0, 5)], target);
		local lgt_freq = (LSHSettings.z_lightning_frequency).tofloat();
		if(lgt_freq < 0.01)
			lgt_freq = 0.01;
		else if(lgt_freq > 1.0)
			lgt_freq = 1.0;
		if(Refire < 7)
		{
			local RanVal = RandomFloat(0.25, 0.35) * lgt_freq;
			if(MapName == "c4m1_milltown_a" || "c4m2_sugarmill_a")
				RanVal +=  RanVal * 1.0;
			if(RanVal < 0.1)
				RanVal = 0.1;
			return RanVal;
		}
		else if(Refire < 30)
		{
			local RanVal = RandomFloat(0.5, 0.7) * lgt_freq;
			if(MapName == "c4m1_milltown_a" || "c4m2_sugarmill_a")
				RanVal +=  RanVal * 1.0;
			if(RanVal < 0.1)
				RanVal = 0.1;
			return RanVal;
		}
		else if(Refire < 70)
		{
			local RanVal = RandomInt(0.8, 3) * lgt_freq;
			if(MapName == "c4m1_milltown_a" || "c4m2_sugarmill_a")
				RanVal +=  RanVal * 1.0;
			if(RanVal < 0.1)
				RanVal = 0.1;
			return RanVal;
		}
		else if(Refire < 91)
		{
			local RanVal = RandomInt(4, 8) * lgt_freq;
			if(MapName == "c4m1_milltown_a" || "c4m2_sugarmill_a")
				RanVal +=  RanVal * 1.0;
			if(RanVal < 0.1)
				RanVal = 0.1;
			return RanVal;
		}
		else
		{
			local RanVal = RandomInt(12, 20) * lgt_freq;
			if(MapName == "c4m1_milltown_a" || "c4m2_sugarmill_a")
				RanVal +=  RanVal * 1.0;
			if(RanVal < 0.1)
				RanVal = 0.1;
			return RanVal;
		}
	}
	AddThinkToEnt(target, "LightningStrike");
}
function GetRandomTarget()
{
	local ent = null;
	local Table = {};
	local i = -1;
	while(ent = Entities.FindByClassname(ent, "player"))
	{
		if(ent.IsValid() && ent.IsSurvivor() && !ent.IsDead())
			Table[++i] <- ent;
	}
	if(Table.len() > 0)
	{
		local arrlen = Table.len();
		if(arrlen <= 0)
			return null;
		
		local idx = RandomInt(0, arrlen - 1);
		local arrvalue = Table[idx];
		return arrvalue;
	}
	else
		return null;
}
function GetGroundPosition(location, entity)
{
	local function DoTraceLine(start_pos = Vector(), vecDir = Vector(), tr_type = 1, tr_dist = 100000, tr_mask = -1, tr_ignore = null)
	{
		local ent;
		local end_pos = start_pos + vecDir.Scale(tr_dist);
		local m_trace =	{ start = start_pos, end = end_pos, ignore = tr_ignore, mask = tr_mask }
		TraceLine(m_trace);
		if(tr_type == 1)
		{
			if(m_trace.hit)
			{
				if ((ent = m_trace.enthit).GetEntityIndex() != 0)
					return ent;
			}
		}
		if(tr_type == 2) 
			return m_trace.pos;
	
		return null;
	}
	return DoTraceLine(location, Vector(0, 0, -1), 2, 100000, 1174421507, entity);
}
function PrecacheParticles()
{
	local PrecacheList =
	[
		"storm_lightning_01",
		"storm_lightning_02",
		"sparks_generic_random",
	]
	foreach(eff_name in PrecacheList)
	{
		local par_temp = SpawnEntityFromTable("info_particle_system", {origin = Vector(9999,9999,9999),effect_name = eff_name, start_active = 1 });
		par_temp.Kill();
	}
	local dummy = g_ModeScript.SpawnEntityFromTable("logic_relay", {});
	dummy.ValidateScriptScope();
	dummy.GetScriptScope().IntervalTimer <- function()
	{
		local settingList = FileToString("kirin crash/hrlightning/modsetting.txt");
		if(settingList != null)
		{
			local function LoadSettingList()
			{
				local temp_list = FileToString("kirin crash/hrlightning/modsetting.txt");
				if(temp_list != null)
				{
					local settings = split(temp_list, "\r\n");
					foreach(setting in settings)
					{
						if(setting != "")
						{
							local compiledscript = compilestring("LSHSettings." + setting);
							compiledscript();
						}
					}
				}
			}
			LoadSettingList();
			local newSettingList = "";
			foreach(setting, value in LSHSettings )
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
				StringToFile("kirin crash/hrlightning/modsetting.txt", settingList);
			}
		}
		else
		{
			local sList = "";
			foreach(setting, value in LSHSettings)
			{
				local val = value;
				if ( typeof value  == "string" )
					val = "\"" + value + "\"";
				if(sList == null)
					sList = setting + " = " + val;
				else
					sList = sList + "\n" + setting + " = " + val;
			}
			local sArray = split(sList, "\n");
            sArray.sort();
			local sortedList = "";
			foreach(setting in sArray)
			{
				if(sortedList != "")
					sortedList += "\n";
				sortedList += setting;
			}
			StringToFile("kirin crash/hrlightning/modsetting.txt", sortedList);
		}
		return 1;
	}
	AddThinkToEnt(dummy, "IntervalTimer");
}
__CollectEventCallbacks(LigtningStrikeHardrain, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);