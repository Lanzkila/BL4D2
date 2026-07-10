IncludeScript("VSLib.nut");

local isFirstLoaded = false;

if (!("ability_tank_core" in getroottable()))
{
	::ability_tank_core <- {}
}

local SetCoreSlot = function(key, value)
{
	if (key in ::ability_tank_core)
		::ability_tank_core[key] = value;
	else
		::ability_tank_core[key] <- value;
}

SetCoreSlot("Version", 20260705);
SetCoreSlot("ConfigPath", "kirin crash/ability_tank/_loader.txt");
SetCoreSlot("SettingDefs", [
	{ key = "round_total_ability_tank_limit", value = -1, decimal = 0 },
	{ key = "round_same_ability_tank_limit", value = 1, decimal = 0 },
	{ key = "ability_tank_spawn_chance", value = 100, decimal = 0 }
]);
SetCoreSlot("SettingComments", [
	"// Ability Tank Core Settings",
	"// round_total_ability_tank_limit: Total Ability Tank spawn limit per round. -1 = unlimited, 0 = disabled, 1-10 = limit.",
	"// round_same_ability_tank_limit: Spawn limit for the same Ability Tank per round. -1 = unlimited, 0 = disabled, 1-5 = limit.",
	"// ability_tank_spawn_chance: Overall chance for any Ability Tank to appear. 0-100."
]);
SetCoreSlot("Settings", {});
SetCoreSlot("Abilities", {});
SetCoreSlot("ActiveTank", null);
SetCoreSlot("ActiveTankName", "");
SetCoreSlot("SuppressTankSpawn", false);
SetCoreSlot("LastTankSpawnHandled", {});
SetCoreSlot("RoundTotalAbilityTankCount", 0);
SetCoreSlot("RoundAbilityTankCounts", {});
SetCoreSlot("Debug", false);

SetCoreSlot("DebugPrint", function(msg)
{
	printl("[AT Loader] " + msg);
	if (::ability_tank_core.Debug)
		ClientPrint(null, 3, "[AT Loader] " + msg);
});

SetCoreSlot("ResetSettingsToDefault", function()
{
	::ability_tank_core.Settings.clear();
	foreach (def in ::ability_tank_core.SettingDefs)
		::ability_tank_core.Settings[def.key] <- def.value;
});

SetCoreSlot("ParseSettingsText", function(contents)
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
});

SetCoreSlot("ParseSettingKeys", function(contents)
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
});

SetCoreSlot("SettingsFileMatches", function(contents)
{
	if (contents == null)
		return false;

	local keys = ::ability_tank_core.ParseSettingKeys(contents);
	if (keys.len() != ::ability_tank_core.SettingDefs.len())
		return false;

	for (local i = 0; i < ::ability_tank_core.SettingDefs.len(); i++)
	{
		if (keys[i] != ::ability_tank_core.SettingDefs[i].key)
			return false;
	}
	return true;
});

SetCoreSlot("HasSettingKey", function(key)
{
	foreach (def in ::ability_tank_core.SettingDefs)
	{
		if (def.key == key)
			return true;
	}
	return false;
});

SetCoreSlot("FormatSettingValue", function(def, value)
{
	if (def.decimal == 0)
		return value.tointeger().tostring();
	if (def.decimal == 1)
		return format("%.1f", value.tofloat());
	return value.tostring();
});

SetCoreSlot("BuildSettingsText", function()
{
	local text = "";
	foreach (comment in ::ability_tank_core.SettingComments)
	{
		if (text != "")
			text += "\n";
		text += comment;
	}

	foreach (def in ::ability_tank_core.SettingDefs)
	{
		text += "\n";
		text += def.key + " = " + ::ability_tank_core.FormatSettingValue(def, ::ability_tank_core.Settings[def.key]);
	}
	return text;
});

SetCoreSlot("NormalizeSettingsText", function(contents)
{
	if (contents == null)
		return "";

	local parsed = ::ability_tank_core.ParseSettingsText(contents);
	local text = "";
	foreach (def in ::ability_tank_core.SettingDefs)
	{
		if (!(def.key in parsed))
			continue;
		if (text != "")
			text += "\n";
		text += def.key + " = " + parsed[def.key];
	}
	return text;
});

SetCoreSlot("ClampSettings", function()
{
	if (::ability_tank_core.Settings.round_total_ability_tank_limit < -1)
		::ability_tank_core.Settings.round_total_ability_tank_limit = -1;
	if (::ability_tank_core.Settings.round_total_ability_tank_limit > 10)
		::ability_tank_core.Settings.round_total_ability_tank_limit = 10;

	if (::ability_tank_core.Settings.round_same_ability_tank_limit < -1)
		::ability_tank_core.Settings.round_same_ability_tank_limit = -1;
	if (::ability_tank_core.Settings.round_same_ability_tank_limit > 5)
		::ability_tank_core.Settings.round_same_ability_tank_limit = 5;

	if (::ability_tank_core.Settings.ability_tank_spawn_chance < 0)
		::ability_tank_core.Settings.ability_tank_spawn_chance = 0;
	if (::ability_tank_core.Settings.ability_tank_spawn_chance > 100)
		::ability_tank_core.Settings.ability_tank_spawn_chance = 100;
});

SetCoreSlot("LoadSettings", function()
{
	::ability_tank_core.ResetSettingsToDefault();
	local contents = FileToString(::ability_tank_core.ConfigPath);

	if (contents != null && ::ability_tank_core.SettingsFileMatches(contents))
	{
		local parsed = ::ability_tank_core.ParseSettingsText(contents);
		foreach (key, value in parsed)
		{
			if (::ability_tank_core.HasSettingKey(key))
				::ability_tank_core.Settings[key] = value.tofloat();
		}
	}

	::ability_tank_core.ClampSettings();

	local newContents = ::ability_tank_core.BuildSettingsText();
	if (contents == null || !::ability_tank_core.SettingsFileMatches(contents) || strip(::ability_tank_core.NormalizeSettingsText(contents)) != strip(::ability_tank_core.NormalizeSettingsText(newContents)))
		::ability_tank_core.WriteSettingsFile();
});

SetCoreSlot("WriteSettingsFile", function()
{
	StringToFile(::ability_tank_core.ConfigPath, ::ability_tank_core.BuildSettingsText());
});

SetCoreSlot("BeginRegister", function()
{
	::ability_tank_core.Abilities.clear();
});

SetCoreSlot("RegisterAbility", function(name, abilityTable)
{
	::ability_tank_core.Abilities[name] <- abilityTable;
});

SetCoreSlot("EndRegister", function()
{
	::ability_tank_core.LoadSettings();
	::ability_tank_core.RegisterEventBridge();
	::ability_tank_core.RegisterPrecacheBridge();
});

SetCoreSlot("TryIncludeScript", function(path)
{
	try
	{
		IncludeScript(path);
		return true;
	}
	catch (err)
	{
		return false;
	}
});

SetCoreSlot("LoadAbilitySlots", function(maxSlots = 32)
{
	for(local i = 1; i <= maxSlots; i++)
	{
		local num = (i < 10) ? "0" + i.tostring() : i.tostring();
		::ability_tank_core.TryIncludeScript("ability_tank/slots/slot" + num + ".nut");
	}
});

SetCoreSlot("RegisterEventBridge", function()
{
	local bridgeName = "__ability_tank_core_event_bridge_v20260705";

	if (!(bridgeName in getroottable()))
	{
		getroottable()[bridgeName] <- {
			function OnGameEvent_round_start(event)
			{
				if ("ability_tank_core" in getroottable())
					::ability_tank_core.OnRoundStart(event);
			}

			function OnGameEvent_mission_lost(event)
			{
				if ("ability_tank_core" in getroottable())
					::ability_tank_core.ForwardAbilityEvent("OnGameEvent_mission_lost", event);
			}

			function OnGameEvent_round_end(event)
			{
				if ("ability_tank_core" in getroottable())
					::ability_tank_core.ForwardAbilityEvent("OnGameEvent_round_end", event);
			}

			function OnGameEvent_tank_spawn(event)
			{
				if ("ability_tank_core" in getroottable())
					::ability_tank_core.OnTankSpawnEvent(event);
			}

			function OnGameEvent_player_spawn(event)
			{
				if ("ability_tank_core" in getroottable())
					::ability_tank_core.OnPlayerSpawnEvent(event);
			}

			function OnGameEvent_player_death(event)
			{
				if ("ability_tank_core" in getroottable())
					::ability_tank_core.OnPlayerDeath(event);
			}

			function OnGameEvent_player_incapacitated(event)
			{
				if ("ability_tank_core" in getroottable())
					::ability_tank_core.ForwardAbilityEvent("OnGameEvent_player_incapacitated", event);
			}
		}
	}

	__CollectEventCallbacks(getroottable()[bridgeName], "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
});

SetCoreSlot("RegisterPrecacheBridge", function()
{
	EasyLogic.OnPrecache.ability_tank_core <- function()
	{
		if ("ability_tank_core" in getroottable())
			::ability_tank_core.OnPrecache();
	}
});

SetCoreSlot("ForwardAbilityEvent", function(funcName, event)
{
	foreach(name, ability in ::ability_tank_core.Abilities)
	{
		if (funcName in ability)
			ability[funcName](event);
	}
});

SetCoreSlot("OnRoundStart", function(event)
{
	::ability_tank_core.ActiveTank = null;
	::ability_tank_core.ActiveTankName = "";
	::ability_tank_core.SuppressTankSpawn = false;
	::ability_tank_core.LastTankSpawnHandled.clear();
	::ability_tank_core.RoundTotalAbilityTankCount = 0;
	::ability_tank_core.RoundAbilityTankCounts.clear();
	::ability_tank_core.LoadSettings();
	::ability_tank_core.ForwardAbilityEvent("OnGameEvent_round_start", event);
});

SetCoreSlot("OnPrecache", function()
{
	foreach(name, ability in ::ability_tank_core.Abilities)
	{
		if ("Precache" in ability)
			ability.Precache();
	}
});

SetCoreSlot("OnTakeDamage", function(damageTable)
{
	foreach(name, ability in ::ability_tank_core.Abilities)
	{
		if ("OnTakeDamage" in ability)
			ability.OnTakeDamage(damageTable);
	}
});

SetCoreSlot("IsAliveTank", function(tank)
{
	return tank != null && tank.IsValid() && tank.GetClassname() == "player" && tank.GetZombieType() == 8 && !tank.IsDead() && !tank.IsDying() && !tank.IsIncapacitated();
});

SetCoreSlot("HasActiveAbilityTank", function()
{
	if (::ability_tank_core.IsAliveTank(::ability_tank_core.ActiveTank))
		return true;

	for(local tank; tank = Entities.FindByClassname(tank, "player");)
	{
		if (!::ability_tank_core.IsAliveTank(tank))
			continue;

		tank.ValidateScriptScope();
		local scope = tank.GetScriptScope();
		if ("AbilityTankName" in scope)
		{
			::ability_tank_core.ActiveTank = tank;
			::ability_tank_core.ActiveTankName = scope.AbilityTankName;
			return true;
		}
	}

	::ability_tank_core.ActiveTank = null;
	::ability_tank_core.ActiveTankName = "";
	return false;
});

SetCoreSlot("ClaimTank", function(tank, name)
{
	::ability_tank_core.ActiveTank = tank;
	::ability_tank_core.ActiveTankName = name;

	tank.ValidateScriptScope();
	local scope = tank.GetScriptScope();
	scope.AbilityTankName <- name;
});

SetCoreSlot("ReleaseTank", function(tank)
{
	if (::ability_tank_core.ActiveTank == tank)
	{
		::ability_tank_core.ActiveTank = null;
		::ability_tank_core.ActiveTankName = "";
	}
});

SetCoreSlot("IsTotalLimitReached", function()
{
	local limit = ::ability_tank_core.Settings.round_total_ability_tank_limit.tointeger();
	if (limit == -1)
		return false;
	if (limit == 0)
		return true;
	return ::ability_tank_core.RoundTotalAbilityTankCount >= limit;
});

SetCoreSlot("IsSameAbilityLimitReached", function(name)
{
	local limit = ::ability_tank_core.Settings.round_same_ability_tank_limit.tointeger();
	if (limit == -1)
		return false;
	if (limit == 0)
		return true;

	local count = (name in ::ability_tank_core.RoundAbilityTankCounts) ? ::ability_tank_core.RoundAbilityTankCounts[name] : 0;
	return count >= limit;
});

SetCoreSlot("AddSpawnCount", function(name)
{
	::ability_tank_core.RoundTotalAbilityTankCount++;
	if (!(name in ::ability_tank_core.RoundAbilityTankCounts))
		::ability_tank_core.RoundAbilityTankCounts[name] <- 0;
	::ability_tank_core.RoundAbilityTankCounts[name]++;
});

SetCoreSlot("GetAbilityWeight", function(ability)
{
	if (!("Settings" in ability))
		return 0;
	if (!("spawn_weight" in ability.Settings))
		return 0;
	local weight = ability.Settings.spawn_weight.tointeger();
	if (weight < 0)
		weight = 0;
	if (weight > 100)
		weight = 100;
	return weight;
});

SetCoreSlot("SelectWeightedCandidate", function(candidates, totalWeight)
{
	if (candidates.len() <= 0 || totalWeight <= 0)
		return null;

	local roll = RandomInt(1, totalWeight);
	local cursor = 0;
	foreach(candidate in candidates)
	{
		cursor += candidate.weight;
		if (roll <= cursor)
			return candidate;
	}
	return candidates[candidates.len() - 1];
});

SetCoreSlot("OnPlayerSpawnEvent", function(event)
{
	if (!("userid" in event))
		return;
	
	if(!isFirstLoaded){
		::ability_tank_core.DebugPrint("registered count: " + ::ability_tank_core.Abilities.len());
		foreach(name, ability in ::ability_tank_core.Abilities)
		{
			::ability_tank_core.DebugPrint("- " + name);
		}
		
		isFirstLoaded = true;
	}

	local tank = GetPlayerFromUserID(event.userid);
	if (!::ability_tank_core.IsAliveTank(tank))
		return;

	::ability_tank_core.HandleTank(tank);
});

SetCoreSlot("OnTankSpawnEvent", function(event)
{
	if (::ability_tank_core.SuppressTankSpawn || !("userid" in event))
		return;

	local tank = GetPlayerFromUserID(event.userid);
	if (!::ability_tank_core.IsAliveTank(tank))
		return;

	::ability_tank_core.HandleTank(tank);
});

SetCoreSlot("HandleTank", function(tank)
{
	if (::ability_tank_core.SuppressTankSpawn)
		return;

	local idx = tank.GetEntityIndex();
	local now = Time();
	if (idx in ::ability_tank_core.LastTankSpawnHandled && now - ::ability_tank_core.LastTankSpawnHandled[idx] < 1.0)
		return;

	::ability_tank_core.LastTankSpawnHandled[idx] <- now;
	::ability_tank_core.LoadSettings();

	if (::ability_tank_core.HasActiveAbilityTank())
		return;

	if (::ability_tank_core.IsTotalLimitReached())
		return;

	if (RandomInt(1, 100) > ::ability_tank_core.Settings.ability_tank_spawn_chance.tointeger())
		return;

	local candidates = [];
	local totalWeight = 0;
	foreach(name, ability in ::ability_tank_core.Abilities)
	{
		if (!("LoadSettings" in ability) || !("Settings" in ability) || !("OnAbilityTankSpawn" in ability))
			continue;

		if (::ability_tank_core.IsSameAbilityLimitReached(name))
			continue;

		if ("CanUseAbilityTank" in ability && !ability.CanUseAbilityTank(tank))
			continue;

		ability.LoadSettings();
		local weight = ::ability_tank_core.GetAbilityWeight(ability);
		if (weight <= 0)
			continue;

		candidates.append({ name = name, ability = ability, weight = weight });
		totalWeight += weight;
	}

	local selected = ::ability_tank_core.SelectWeightedCandidate(candidates, totalWeight);
	if (selected == null)
		return;

	::ability_tank_core.ClaimTank(tank, selected.name);
	::ability_tank_core.AddSpawnCount(selected.name);
	selected.ability.OnAbilityTankSpawn(tank);
});

SetCoreSlot("OnPlayerDeath", function(event)
{
	::ability_tank_core.ForwardAbilityEvent("OnGameEvent_player_death", event);

	if (!("userid" in event))
		return;

	local tank = GetPlayerFromUserID(event.userid);
	if (tank != null && tank.IsValid() && tank.GetClassname() == "player" && tank.GetZombieType() == 8)
		::ability_tank_core.ReleaseTank(tank);
});

function EasyLogic::OnTakeDamage::ability_tank_core(damageTable)
{
	if ("ability_tank_core" in getroottable())
		::ability_tank_core.OnTakeDamage(damageTable);
}
