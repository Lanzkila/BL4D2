if ("at_earthquake" in getroottable())
	getroottable().rawdelete("at_earthquake");

::at_earthquake <-
{
	ConfigPath = "kirin crash/ability_tank/earthquake.txt"
	SettingDefs =
	[
		{ key = "spawn_weight", value = 100, decimal = 0 },
		{ key = "tank_health_value", value = 6000, decimal = 0 },
		{ key = "tank_damage_multiply", value = 1.0, decimal = 1 },
		{ key = "tank_damage_multiply_expert", value = 1.0, decimal = 1 }
	]
	Settings = {}
	
	EarthShake =
	{
		classname = "env_shake",
		amplitude = 10,
		duration = 4,
		frequency = 45,
		radius = 9000.0,
		targetname = "at_eq_shake",
		origin = Vector(0,0,0),
		angles = QAngle(0,0,0)
	}

	function Precache()
	{
		PrecacheSound("player/tank/voice/yell/hulk_yell_1.wav");
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "tank_ground_pound" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "concrete_debris" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "pillardust" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "screen_adrenaline" });
		PrecacheEntityFromTable({ classname = "info_particle_system", effect_name = "tank_rock_throw_impact" });
		PrecacheEntityFromTable(::at_earthquake.EarthShake);
	}

	function OnGameEvent_round_start(event)
	{
		::at_earthquake.LoadSettings();
	}

	function OnGameEvent_mission_lost(event)
	{
		::at_earthquake.ResetAllSurvivors();
	}



	function OnAbilityTankSpawn(tank)
	{
		::at_earthquake.LoadSettings();

		if (tank == null || !tank.IsValid() || tank.GetZombieType() != 8)
			return;

		::at_earthquake.MakeEarthquakeTank(tank);
	}

	function OnGameEvent_player_death(event)
	{
		if (!("userid" in event))
			return;

		local dead = GetPlayerFromUserID(event.userid);
		if (dead == null || !dead.IsValid() || dead.GetZombieType() != 8)
			return;

		dead.ValidateScriptScope();
		local scope = dead.GetScriptScope();
		if (!("EarthquakeTank" in scope))
			return;

		::at_earthquake.ResetAllSurvivors();
	}

	function MakeEarthquakeTank(tank)
	{
		tank.ValidateScriptScope();
		local scope = tank.GetScriptScope();
		scope.EarthquakeTank <- true;
		scope.EarthquakeRending <- false;
		scope.AbilityTankName <- "Earthquake";

		tank.SetHealth(::at_earthquake.Settings.tank_health_value.tointeger());
		tank.SetMaxHealth(::at_earthquake.Settings.tank_health_value.tointeger());
		NetProps.SetPropFloat(tank, "m_flLaggedMovementValue", 1.0);
		DoEntFire("!self", "Color", "255 153 51", 0, null, tank);

		Timers.AddTimer(8, false, ::at_earthquake.Ready, tank);
		ClientPrint(null, 5, "\x04" + "[Ability Tank] " + "\x03" + "Earthquake Tank " + "\x01" + "has been spawned");
	}

	function Ready(tank)
	{
		if (!::at_earthquake.IsValidTank(tank))
			return false;

		if (::at_earthquake.GetNearSurvivorVisible(tank) != null && tank.GetSequence() == 9)
		{
			local scope = tank.GetScriptScope();
			scope.EarthquakeRending <- true;
			scope.EarthquakeCount <- 0;
			NetProps.SetPropInt(tank, "m_afButtonForced", NetProps.GetPropInt(tank, "m_afButtonForced") | 4);
			NetProps.SetPropFloat(tank, "m_flLaggedMovementValue", 1.8);
			NetProps.SetPropEntity(tank, "m_customAbility", null);

			local dummyEnt = SpawnEntityFromTable("info_target", { origin = tank.GetOrigin() });
			EmitAmbientSoundOn("HulkZombie.Yell", 1.0, 320, 30, dummyEnt);
			DoEntFire("!self", "Kill", "", 0.1, null, dummyEnt);

			Timers.AddTimer(0.85, true, ::at_earthquake.Start, tank);
			Timers.AddTimer(0.3, true, ::at_earthquake.TankDuckCheck, tank);
		}
		else
		{
			Timers.AddTimer(1, false, ::at_earthquake.Ready, tank);
		}
	}

	function TankDuckCheck(tank)
	{
		if (!::at_earthquake.IsValidTank(tank))
			return false;

		local scope = tank.GetScriptScope();
		if (!("EarthquakeRending" in scope) || !scope.EarthquakeRending)
			return false;

		if (!::at_earthquake.IsDucking(tank))
			NetProps.SetPropInt(tank, "m_afButtonForced", NetProps.GetPropInt(tank, "m_afButtonForced") | 4);
	}

	function Start(tank)
	{
		if (!::at_earthquake.IsValidTank(tank))
			return false;

		local scope = tank.GetScriptScope();
		local stopCount = RandomInt(4, 8);
		if (scope.EarthquakeCount > stopCount)
		{
			::at_earthquake.ResetAllSurvivors();
			scope.EarthquakeRending <- false;
			Timers.AddTimer(6 + stopCount, false, ::at_earthquake.Ready, tank);
			NetProps.SetPropFloat(tank, "m_flLaggedMovementValue", 1.0);
			DoEntFire("!self", "RunScriptCode", @"NetProps.SetPropInt(self, ""m_afButtonForced"", NetProps.GetPropInt(self, ""m_afButtonForced"") & ~4)", 0.00, null, tank);
			::at_earthquake.AbilitySet(tank);
			return false;
		}

		local particles = ["tank_ground_pound", "concrete_debris", "pillardust"];
		for (local i = 0; i < 3; ++i)
		{
			local effect = g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "info_particle_system", effect_name = particles[i], targetname = "at_eq_effect", origin = tank.EyePosition() + Vector(0,0,5), start_active = 1 });
			DoEntFire("!self", "SetParent", "!activator", 0, tank, effect);
			DoEntFire("!self", "Kill", "", 2.0, null, effect);
		}

		scope.EarthquakeCount += 1;
		::at_earthquake.HitNearbyEntities(tank);

		for (local i = 0; i < 2; i++)
			::at_earthquake.DoEarthShake(tank.GetOrigin(), 1200.0, 1, 14);

		EmitSoundOn("HulkZombie.PunchIncap", tank);
	}

	function HitNearbyEntities(tank)
	{
		foreach (entity in Objects.AroundRadius(tank.GetOrigin(), 1200.0))
		{
			if (!entity.IsEntityValid())
				continue;

			local classname = entity.GetClassname();
			if (classname != "infected" && classname != "player")
				continue;

			local baseEntity = entity.GetBaseEntity();
			if (baseEntity == tank)
				continue;

			if (classname == "player")
				::at_earthquake.HitPlayer(tank, entity, baseEntity);
			else
				baseEntity.TakeDamage(1, (1 << 29), null);
		}
	}

	function HitPlayer(tank, player, basePlayer)
	{
		if (player.GetPlayerType() == 9 && player.IsIncapacitated())
			return;

		if (player.GetPlayerType() == 9)
		{
			NetProps.SetPropInt(basePlayer, "m_afButtonDisabled", NetProps.GetPropInt(basePlayer, "m_afButtonDisabled") | 2);
			local dist = (basePlayer.GetOrigin() - tank.GetOrigin()).Length();

			if (!player.IsDucking() || (basePlayer.GetButtonMask() & (1 << 2)) <= 0)
			{
				basePlayer.Stagger(tank.GetOrigin());
				basePlayer.TakeDamage(4, 4, tank);

				local effect = g_ModeScript.CreateSingleSimpleEntityFromTable({ classname = "info_particle_system", effect_name = "tank_ground_pound", targetname = "at_eq_effect", origin = basePlayer.EyePosition() + Vector(0,0,50), start_active = 1 });
				DoEntFire("!self", "Kill", "", 1.0, null, effect);

				if (!IsPlayerABot(basePlayer))
				{
					local blood = SpawnEntityFromTable("info_particle_system",
					{
						effect_name = "screen_adrenaline",
						start_active = "1",
						render_in_front = 1,
						origin = basePlayer.EyePosition()
					});
					DoEntFire("!self", "Kill", "", 2, null, blood);
				}
				else
				{
					NetProps.SetPropInt(basePlayer, "m_afButtonForced", NetProps.GetPropInt(basePlayer, "m_afButtonForced") | 4);
				}
			}
			else if (dist < 800)
			{
				basePlayer.TakeDamage(1, 4, tank);
			}
		}
		else
		{
			basePlayer.Stagger(tank.GetOrigin());
			basePlayer.TakeDamage(20, 4, tank);
		}
	}

	function OnTakeDamage(damageTable)
	{
		if (!("Victim" in damageTable) || !("Attacker" in damageTable))
			return;

		local victim = damageTable.Victim;
		local attacker = damageTable.Attacker;
		if (victim == null || attacker == null || !victim.IsValid() || !attacker.IsValid())
			return;

		local dmgType = ("DamageType" in damageTable) ? damageTable.DamageType : 0;
		if (attacker.GetClassname() == "player" && attacker.GetZombieType() == 8)
		{
			local attackerScope = attacker.GetScriptScope();
			if (("EarthquakeTank" in attackerScope) && (dmgType == 128 || dmgType == 129) && victim.GetClassname() == "player" && victim.GetZombieType() == 9)
			{
				local multiplier = (Convars.GetStr("z_difficulty").tolower() == "impossible") ? ::at_earthquake.Settings.tank_damage_multiply_expert : ::at_earthquake.Settings.tank_damage_multiply;
				damageTable.DamageDone = ceil(damageTable.DamageDone * multiplier);
			}
		}

		if (victim.GetClassname() == "player" && victim.GetZombieType() == 8)
		{
			local victimScope = victim.GetScriptScope();
			if (("EarthquakeTank" in victimScope) && ("EarthquakeRending" in victimScope) && victimScope.EarthquakeRending && NetProps.GetPropInt(victim, "movetype") != 9 && !::at_earthquake.IsBurnDamage(dmgType))
				NetProps.SetPropFloat(victim, "m_flVelocityModifier", 0.8);
		}
	}

	function ResetAllSurvivors()
	{
		for (local surv; surv = Entities.FindByClassname(surv, "player");)
		{
			if (surv != null && surv.IsValid() && surv.GetZombieType() == 9)
				Timers.AddTimer(0.1, false, ::at_earthquake.SurvivorReset, surv);
		}
	}

	function SurvivorReset(surv)
	{
		if (surv == null || !surv.IsValid())
			return;

		DoEntFire("!self", "RunScriptCode", @"NetProps.SetPropInt(self, ""m_afButtonDisabled"", NetProps.GetPropInt(self, ""m_afButtonDisabled"") & ~2)", 0.00, null, surv);
		if (IsPlayerABot(surv))
			DoEntFire("!self", "RunScriptCode", @"NetProps.SetPropInt(self, ""m_afButtonForced"", NetProps.GetPropInt(self, ""m_afButtonForced"") & ~4)", 0.00, null, surv);
	}

	function IsValidTank(tank)
	{
		return tank != null && tank.IsValid() && tank.GetZombieType() == 8 && !::at_earthquake.IsTankDying(tank);
	}

	function IsTankDying(tank)
	{
		local anim = NetProps.GetPropInt(tank, "m_nSequence");
		return anim == 73 || anim == 74 || tank.IsDead() || tank.IsDying() || tank.IsIncapacitated();
	}

	function GetNearSurvivorVisible(self, incapContain = true, traceMask = 1174421507)
	{
		local newTarget = null;
		local client = null;
		local minDist = 100000;
		while (client = Entities.FindByClassname(client, "player"))
		{
			if (self == client || !client.IsValid() || client.IsDead() || client.IsDying() || NetProps.GetPropInt(client, "m_iTeamNum") != 2)
				continue;

			if (!incapContain && (client.IsIncapacitated() || client.IsHangingFromLedge()))
				continue;

			if (::at_earthquake.CanSee(self, client, traceMask))
			{
				local dist = (client.GetOrigin() - self.GetOrigin()).Length();
				if (dist < minDist)
				{
					minDist = dist;
					newTarget = client;
				}
			}
		}
		return newTarget;
	}

	function CanSee(ent, target, traceMask = 33636363)
	{
		local trace =
		{
			start = ent.EyePosition(),
			end = target.EyePosition(),
			ignore = ent,
			mask = traceMask
		};
		TraceLine(trace);
		return trace.hit == false || trace.enthit == target;
	}

	function IsDucking(player)
	{
		local flag = NetProps.GetPropInt(player, "m_fFlags");
		return flag == (flag | 3);
	}

	function AbilitySet(entity)
	{
		if (NetProps.GetPropEntity(entity, "m_customAbility") == null)
		{
			local ability = SpawnEntityFromTable("ability_throw", {});
			NetProps.SetPropEntity(entity, "m_customAbility", ability);
			NetProps.SetPropEntity(ability, "m_hOwnerEntity", entity);
			NetProps.SetPropEntity(ability, "m_owner", entity);
		}
	}

	function DoEarthShake(origin, radius, duration, amplitude = 10)
	{
		local shakeTemplate = clone ::at_earthquake.EarthShake;
		shakeTemplate.targetname = "at_eq_shake" + UniqueString();
		shakeTemplate.radius = radius;
		shakeTemplate.amplitude = amplitude;
		shakeTemplate.duration = duration;
		local shake = g_ModeScript.CreateSingleSimpleEntityFromTable(shakeTemplate);
		shake.SetOrigin(origin);
		DoEntFire("!self", "StartShake", "", 0, null, shake);
		DoEntFire("!self", "Kill", "", duration, null, shake);
	}

	function IsBurnDamage(dmgType)
	{
		return dmgType == 8 || dmgType == 72 || dmgType == 2056 || dmgType == 2120 || dmgType == 268435464 || dmgType == 1073741832;
	}
	
	
	function ResetSettingsToDefault()
	{
		::at_earthquake.Settings.clear();
		foreach (def in ::at_earthquake.SettingDefs)
			::at_earthquake.Settings[def.key] <- def.value;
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

		local keys = ::at_earthquake.ParseSettingKeys(contents);
		if (keys.len() != ::at_earthquake.SettingDefs.len())
			return false;

		for (local i = 0; i < ::at_earthquake.SettingDefs.len(); i++)
		{
			if (keys[i] != ::at_earthquake.SettingDefs[i].key)
				return false;
		}
		return true;
	}

	function HasSettingKey(key)
	{
		foreach (def in ::at_earthquake.SettingDefs)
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
		foreach (def in ::at_earthquake.SettingDefs)
		{
			if (text != "")
				text += "\n";
			text += def.key + " = " + ::at_earthquake.FormatSettingValue(def, ::at_earthquake.Settings[def.key]);
		}
		return text;
	}

	function NormalizeSettingsText(contents)
	{
		if (contents == null)
			return "";

		local parsed = ::at_earthquake.ParseSettingsText(contents);
		local text = "";
		foreach (def in ::at_earthquake.SettingDefs)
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
		::at_earthquake.ResetSettingsToDefault();
		local contents = FileToString(::at_earthquake.ConfigPath);

		if (contents != null && ::at_earthquake.SettingsFileMatches(contents))
		{
			local parsed = ::at_earthquake.ParseSettingsText(contents);
			foreach (key, value in parsed)
			{
				if (::at_earthquake.HasSettingKey(key))
					::at_earthquake.Settings[key] = value.tofloat();
			}
		}

		if (::at_earthquake.Settings.spawn_weight < 0)
			::at_earthquake.Settings.spawn_weight = 0;
		if (::at_earthquake.Settings.spawn_weight > 100)
			::at_earthquake.Settings.spawn_weight = 100;
		if (::at_earthquake.Settings.tank_health_value < 1)
			::at_earthquake.Settings.tank_health_value = 1;
		if (::at_earthquake.Settings.tank_damage_multiply < 0.0)
			::at_earthquake.Settings.tank_damage_multiply = 0.0;
		if (::at_earthquake.Settings.tank_damage_multiply_expert < 0.0)
			::at_earthquake.Settings.tank_damage_multiply_expert = 0.0;

		local newContents = ::at_earthquake.BuildSettingsText();
		if (contents == null || !::at_earthquake.SettingsFileMatches(contents) || strip(::at_earthquake.NormalizeSettingsText(contents)) != strip(newContents))
			::at_earthquake.WriteSettingsFile();
	}

	function WriteSettingsFile()
	{
		StringToFile(::at_earthquake.ConfigPath, ::at_earthquake.BuildSettingsText());
	}

	function RegisterHooks()
	{
		EasyLogic.OnPrecache.at_earthquake <- function()
		{
			::at_earthquake.Precache();
		}
	}
}


if ("ability_tank_core" in getroottable())
{
	::ability_tank_core.RegisterAbility("Earthquake", ::at_earthquake);
}
else
{
	printl("[Ability Tank] Earthquake was loaded without ability_tank_core.");
}
