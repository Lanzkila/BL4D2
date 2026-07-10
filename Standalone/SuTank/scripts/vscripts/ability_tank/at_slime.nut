if ("at_slime" in getroottable())
	getroottable().rawdelete("at_slime");

::at_slime <-
{
	ConfigPath = "kirin crash/ability_tank/slime.txt"
	SlimeColor = 9240652
	RegularTankColor = 1
	IsSplitting = false
	
	SettingDefs =
	[
		{ key = "spawn_weight", value = 100, decimal = 0 },
		{ key = "tank_health_value", value = 2000, decimal = 0 },
		{ key = "tank_damage_multiply", value = 1.0, decimal = 1 },
		{ key = "tank_damage_multiply_expert", value = 1.0, decimal = 1 }
		{ key = "slime_spilit_max", value = 2, decimal = 0 }
	]
	Settings = {}
	
	NecroSmokeParticle =
	{
		classname = "info_particle_system",
		targetname = "at_slime_smoke",
		origin = Vector(0,0,0),
		angles = Vector(0,0,0),
		effect_name = "vomit_jar_c",
		start_active = "1"
	}

	function Precache()
	{
		PrecacheSound("Tank.Water.WalkLeft");
		PrecacheSound("Tank.Water.WalkRight");
		PrecacheEntityFromTable(::at_slime.NecroSmokeParticle);
	}

	function OnGameEvent_round_start(event)
	{
		::at_slime.IsSplitting = false;
		::at_slime.LoadSettings();
	}

	function OnGameEvent_mission_lost(event)
	{
		::at_slime.IsSplitting = false;
		if ("ability_tank_core" in getroottable())
			::ability_tank_core.SuppressTankSpawn = false;
	}

	function OnGameEvent_round_end(event)
	{
		::at_slime.IsSplitting = false;
		if ("ability_tank_core" in getroottable())
			::ability_tank_core.SuppressTankSpawn = false;
	}



	function OnGameEvent_player_incapacitated(event)
	{
		if (!("userid" in event))
			return;

		local victim = GetPlayerFromUserID(event.userid);
		if (victim == null || !victim.IsValid() || victim.GetClassname() != "player" || victim.GetZombieType() != 8)
			return;

		if (!::at_slime.IsSlimeTank(victim))
			return;

		local scope = victim.GetScriptScope();
		if (!("SlimeSplitCount" in scope))
			scope.SlimeSplitCount <- 0;

		if (scope.SlimeSplitCount < ::at_slime.Settings.slime_spilit_max.tointeger())
			::at_slime.SplitSlime(victim);
	}

	function CanUseAbilityTank(tank)
	{
		return !::at_slime.IsSplitting;
	}

	function OnAbilityTankSpawn(tank)
	{
		if (::at_slime.IsSplitting)
			return;

		::at_slime.LoadSettings();

		if (tank == null || !tank.IsValid() || tank.GetZombieType() != 8)
			return;

		::at_slime.MakeSlimeTank(tank, ::at_slime.Settings.tank_health_value.tointeger(), true);
	}

	function OnGameEvent_player_death(event)
	{
		if (!("userid" in event))
			return;

		local victim = GetPlayerFromUserID(event.userid);
		if (victim == null || !victim.IsValid() || victim.GetZombieType() != 8)
			return;

		if (::at_slime.CountSlimeTanks() <= 0)
		{
			::at_slime.IsSplitting = false;
			if ("ability_tank_core" in getroottable())
				::ability_tank_core.SuppressTankSpawn = false;
		}
	}

	function MakeSlimeTank(tank, health, notice, splitCount = 0)
	{
		tank.ValidateScriptScope();
		local scope = tank.GetScriptScope();
		scope.SlimeTank <- true;
		scope.AbilityTankName <- "Slime";
		scope.SlimeSplitCount <- splitCount;

		tank.SetMaxHealth(health);
		tank.SetHealth(health);
		DoEntFire("!self", "Color", "180 255 114", 0, null, tank);

		if (notice)
			ClientPrint(null, 5, "\x04" + "[Ability Tank] " + "\x03" + "Slime Tank " + "\x01" + "has been spawned");
	}

	function SplitSlime(tank)
	{
		if (tank == null || !tank.IsValid())
			return;

		::at_slime.IsSplitting = true;
		if ("ability_tank_core" in getroottable())
			::ability_tank_core.SuppressTankSpawn = true;
		ZSpawn({ type = 8, pos = Vector(9999,9999,9999) });
		ZSpawn({ type = 8, pos = Vector(9999,9999,9999) });
		Timers.AddTimer(0.1, false, ::at_slime.NormalToSlimeTank, tank);
		::at_slime.EmitSoundOnAll("Tank.Water.WalkLeft");
		EmitSoundOn("Tank.Water.WalkRight", tank);

		local smokeData = clone ::at_slime.NecroSmokeParticle;
		smokeData.targetname = "at_slime_smoke" + UniqueString();
		local smoke = g_ModeScript.CreateSingleSimpleEntityFromTable(smokeData);
		smoke.SetOrigin(tank.GetOrigin());
		DoEntFire("!self", "Kill", "", 2, null, smoke);
	}

	function NormalToSlimeTank(tank)
	{
		if (tank == null || !tank.IsValid())
		{
			::at_slime.IsSplitting = false;
			if ("ability_tank_core" in getroottable())
				::ability_tank_core.SuppressTankSpawn = false;
			return false;
		}

		local health = floor(tank.GetMaxHealth() / 2.0);
		local convertedCount = 0;
		local ent = null;
		local velx = (RandomInt(0, 1) == 0) ? 200 : -200;
		local vely = (RandomInt(0, 1) == 0) ? 200 : -200;
		while (ent = Entities.FindByClassname(ent, "player"))
		{
			if (!ent.IsValid() || ent.GetZombieType() != 8 || ent.GetMaxHealth() == health || ::at_slime.GetEntityColor(ent) != ::at_slime.RegularTankColor || ent.GetAliveDuration() >= 0.3)
				continue;

			if (convertedCount > 0){
				velx *= -1;
				vely *= -1;
			}

			ent.SetContext("TankDummy", "True", -1);
			ent.SetOrigin(tank.GetOrigin());
			
			local splitAng = QAngle(0, atan2(vely, velx) * 180 / PI, 0);
			ent.SnapEyeAngles(splitAng);
			
			ent.SetVelocity(ent.GetVelocity() + Vector(velx, vely, 265));
			::at_slime.MakeSlimeTank(ent, health, false, tank.GetScriptScope().SlimeSplitCount + 1);
			convertedCount++;

			if (convertedCount >= 2)
				break;
		}

		::at_slime.IsSplitting = false;
		if ("ability_tank_core" in getroottable())
			::ability_tank_core.SuppressTankSpawn = false;
	}

	function OnTakeDamage(damageTable)
	{
		if (!("Victim" in damageTable) || !("Attacker" in damageTable))
			return;

		local victim = damageTable.Victim;
		local attacker = damageTable.Attacker;
		if (victim == null || attacker == null || !victim.IsValid() || !attacker.IsValid())
			return;

		if (attacker.GetClassname() != "player" || attacker.GetZombieType() != 8 || !::at_slime.IsSlimeTank(attacker))
			return;

		local dmgType = ("DamageType" in damageTable) ? damageTable.DamageType : 0;
		if ((dmgType == 128 || dmgType == 129) && victim.GetClassname() == "player" && victim.GetZombieType() == 9)
		{
			local multiplier = (Convars.GetStr("z_difficulty").tolower() == "impossible") ? ::at_slime.Settings.tank_damage_multiply_expert : ::at_slime.Settings.tank_damage_multiply;
			damageTable.DamageDone = ceil(damageTable.DamageDone * multiplier);
		}
	}

	function IsSlimeTank(tank)
	{
		if (tank == null || !tank.IsValid() || tank.GetZombieType() != 8)
			return false;

		if (::at_slime.GetEntityColor(tank) == ::at_slime.SlimeColor)
			return true;

		tank.ValidateScriptScope();
		local scope = tank.GetScriptScope();
		return "SlimeTank" in scope;
	}

	function CountSlimeTanks()
	{
		local count = 0;
		for (local tank; tank = Entities.FindByClassname(tank, "player");)
		{
			if (tank.IsValid() && tank.GetZombieType() == 8 && !tank.IsDead() && !tank.IsDying() && !tank.IsIncapacitated() && ::at_slime.IsSlimeTank(tank))
				count++;
		}
		return count;
	}

	function GetEntityColor(entity)
	{
		return abs(NetProps.GetPropInt(entity, "m_clrRender"));
	}

	function EmitSoundOnAll(soundname)
	{
		for (local playerEnt; playerEnt = Entities.FindByClassname(playerEnt, "player");)
		{
			if (playerEnt != null && playerEnt.IsValid())
				EmitSoundOnClient(soundname, playerEnt);
		}
	}

	function ResetSettingsToDefault()
	{
		::at_slime.Settings.clear();
		foreach (def in ::at_slime.SettingDefs)
			::at_slime.Settings[def.key] <- def.value;
	}

	function ParseSettingsText(contents)
	{
		local parsed = {};
		if (contents == null)
			return parsed;

		local lines = split(contents, "\r\n");
		foreach (line in lines)
		{
			line = strip(line);
			if (line == "")
				continue;
			if (line.len() >= 1 && line.slice(0, 1) == "#")
				continue;
			if (line.len() >= 2 && line.slice(0, 2) == "//")
				continue;

			local eqpos = line.find("=");
			if (eqpos == null)
				continue;

			local key = strip(line.slice(0, eqpos));
			local value = strip(line.slice(eqpos + 1));
			parsed[key] <- value;
		}
		return parsed;
	}

	function ParseSettingKeys(contents)
	{
		local keys = [];
		if (contents == null)
			return keys;

		local lines = split(contents, "\r\n");
		foreach (line in lines)
		{
			line = strip(line);
			if (line == "")
				continue;
			if (line.len() >= 1 && line.slice(0, 1) == "#")
				continue;
			if (line.len() >= 2 && line.slice(0, 2) == "//")
				continue;

			local eqpos = line.find("=");
			if (eqpos == null)
				continue;

			keys.append(strip(line.slice(0, eqpos)));
		}
		return keys;
	}

	function SettingsFileMatches(contents)
	{
		if (contents == null)
			return false;

		local keys = ::at_slime.ParseSettingKeys(contents);
		if (keys.len() != ::at_slime.SettingDefs.len())
			return false;

		for (local i = 0; i < ::at_slime.SettingDefs.len(); i++)
		{
			if (keys[i] != ::at_slime.SettingDefs[i].key)
				return false;
		}
		return true;
	}

	function HasSettingKey(key)
	{
		foreach (def in ::at_slime.SettingDefs)
		{
			if (def.key == key)
				return true;
		}
		return false;
	}

	function FormatSettingValue(def, value)
	{
		if (def.decimal == 0)
			return value.tointeger().tostring();
		if (def.decimal == 1)
			return format("%.1f", value.tofloat());
		return value.tostring();
	}

	function BuildSettingsText()
	{
		local text = "";
		foreach (def in ::at_slime.SettingDefs)
		{
			if (text != "")
				text += "\n";
			text += def.key + " = " + ::at_slime.FormatSettingValue(def, ::at_slime.Settings[def.key]);
		}
		return text;
	}

	function NormalizeSettingsText(contents)
	{
		if (contents == null)
			return "";

		local parsed = ::at_slime.ParseSettingsText(contents);
		local text = "";
		foreach (def in ::at_slime.SettingDefs)
		{
			if (!(def.key in parsed))
				continue;
			if (text != "")
				text += "\n";
			text += def.key + " = " + parsed[def.key];
		}
		return text;
	}

	function LoadSettings()
	{
		::at_slime.ResetSettingsToDefault();
		local contents = FileToString(::at_slime.ConfigPath);

		if (contents != null && ::at_slime.SettingsFileMatches(contents))
		{
			local parsed = ::at_slime.ParseSettingsText(contents);
			foreach (key, value in parsed)
			{
				if (::at_slime.HasSettingKey(key))
					::at_slime.Settings[key] = value.tofloat();
			}
		}

		if (::at_slime.Settings.spawn_weight < 0)
			::at_slime.Settings.spawn_weight = 0;
		if (::at_slime.Settings.spawn_weight > 100)
			::at_slime.Settings.spawn_weight = 100;
		if (::at_slime.Settings.tank_health_value < 1)
			::at_slime.Settings.tank_health_value = 1;
		if (::at_slime.Settings.tank_damage_multiply < 0.0)
			::at_slime.Settings.tank_damage_multiply = 0.0;
		if (::at_slime.Settings.tank_damage_multiply_expert < 0.0)
			::at_slime.Settings.tank_damage_multiply_expert = 0.0;
		if (::at_slime.Settings.slime_spilit_max < 0)
			::at_slime.Settings.slime_spilit_max = 0;

		local newContents = ::at_slime.BuildSettingsText();
		if (contents == null || !::at_slime.SettingsFileMatches(contents) || strip(::at_slime.NormalizeSettingsText(contents)) != strip(newContents))
			::at_slime.WriteSettingsFile();
	}

	function WriteSettingsFile()
	{
		StringToFile(::at_slime.ConfigPath, ::at_slime.BuildSettingsText());
	}

	function RegisterHooks()
	{
		EasyLogic.OnPrecache.at_slime <- function()
		{
			::at_slime.Precache();
		}
	}
}


if ("ability_tank_core" in getroottable())
{
	::ability_tank_core.RegisterAbility("Slime", ::at_slime);
}
else
{
	printl("[Ability Tank] Slime was loaded without ability_tank_core.");
}
