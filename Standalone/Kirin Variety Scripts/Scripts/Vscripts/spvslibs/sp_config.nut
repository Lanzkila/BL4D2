::SPFilePaths <-
[
	"kirin crash/Evericemod/Super_Tanks/tank_setting.txt",
	"kirin crash/Evericemod/Super_Tanks/tank_power_setting.txt",
	"Custom_Tanks",
]
::ConfigsFilesFunction <- function()
{
	LagacyLoader();
	foreach(path in SPFilePaths)
	{
		if(path.find("tank_setting") != null)
			LoadSuperTankSetting(FileToString(path), "Tank", path);
		else if(path.find("power_setting") != null)
			LoadSuperTankSetting(FileToString(path), "Power", path);
		else
		{
			for(local i = 1; i < TankSettingOption.Number_Custom_Tank_File + 1; ++i)
			{
				path = "kirin crash/Evericemod/Super_Tanks/Custom_Tanks/custom_tank_" + i.tostring() + ".txt";
				LoadSuperTankSetting(FileToString(path), "Custom", path);
			}
		}
	}
	EntFire("worldspawn", "RunScriptCode", "g_ModeScript.ConfigsFilesFunction()", 10, null);
}
function LoadSuperTankSetting(File, obj, Path) 
{
	local configStr = "";  
	local fileData = File;
	local TableTarget = null;
	if(obj == "Tank")
		TableTarget = TankSettingsTable;
	else if(obj == "Power")
		TableTarget = TankPowerSetting;
	else
		TableTarget = CustomTankTable;
		
	if(fileData == null)
	{
		SaveScriptTable(TableTarget, obj, configStr, Path);
		return;
	}
	local function ConvertTypeOF(letter)
	{
		
		if(letter == "true")
			return true;
		if(letter == "false")
			return false;
		try
		{
			local num = letter.tofloat();
			if(num.tostring() == letter)
				return num;
		}
		catch(error)
		{
			
		}
		return letter;
	}
	local configData = LoadConfig(fileData);
	foreach(Table, KeyIndex in configData) 
	{
		if(typeof(KeyIndex) == "table") 
		{
			if(!(Table in TableTarget))
			{
				TableTarget[Table] <- {};
				foreach(idx, subValue in KeyIndex)
					TableTarget[Table][idx] <- ConvertTypeOF(subValue);
			}
			else
			{
				foreach(idx, subValue in KeyIndex)
				{
					if(!(idx in TableTarget[Table]))
						TableTarget[Table][idx] <- ConvertTypeOF(subValue);
					else
						TableTarget[Table][idx] = ConvertTypeOF(subValue);
				}
			}
        }
    }
	if(TableTarget == CustomTankTable)
		return;
	
	foreach(Table, SubTable in TableTarget) 
	{
		if(!(Table in configData))
		{
			SaveScriptTable(TableTarget, obj, configStr, Path);
			continue;
		}
		foreach(Key, Value in SubTable)
		{
			if (!(Key in configData[Table]))
				SaveScriptTable(TableTarget, obj, configStr, Path);
		}
	}
}
function SaveScriptTable(Table, Type, Strings, Path)
{
	if(Type == "Tank")
	{
		Strings += "#This is where you can add more Tanks. You can freely switch every config position inside Tank setting table\n";
		Strings += "#Beware to not move the bracket '{}'. You can add your own comments by using # then follow by your comment texts.\n";
		Strings += "#DO NOT add comment the same line of tank setting. Below is what does each setting do.\n";
		Strings += "#-------------------------------------------------------------------------\n";
		Strings += "#Base_Damage = Tank Damage in  in %. eg Base_Damage = 40 means Tank will do 40% of original damage.\n";
		Strings += "#Base_Health = Tank Health. Leave to 4000 to use original game health.\n#Health_Multiply = Multiplies Tank Health with this value. eg. set to 1.0 means Tank will have 100% more health.\n";
		Strings += "#Enable = Enable or Disable this tank from spawning. Set to 'true' and 'false' only\n";
		Strings += "#Fire_Immune = Enable or Disable fire immunity on this entity. Set to 'true' and 'false' only.\n#Variant_Fire_Immune = Enable or Disable fire immunity on this Tank variant. Set to 'true' and 'false' only.\n#Overlord_Chance = Chance to spawn overlord class of this Tank.\n";
		Strings += "#Difficulty_Appearance = Allow this Tank to be spawned on specific difficulty.\n#	5 = All Difficulty\n#	4 = Expert\n#	3 = Advanced\n#	2 = Normal\n#	1 = Easy\n"
		Strings += "#Can put | sign to allow more than one difficulty eg 1|2|3 This will allow Tank to be spawned on Easy, Normal and Advanced.\n#Finale_Only: Allow this Tank to be spawned in finale chapter only. Set to 'true' or 'false' only.\n";
		Strings += "#-------------------------------------------------------------------------\n\n";
	}
	else if(Type == "Power")
	{
		Strings += "#This file is all settings about each Tank powers. You can set damage, skill interval and more.\n#Keep in mind that set skill interval too low could crash the game as it's too much spam.\n";
		Strings += "#-------------------------------------------------------------------------------------\n\n";
	}
	else
	{
		if(Path.find("custom_tank_1") != null)
		{
			Strings += "######################################	You can create your custom tank here	######################################\n######################################	Make sure the file size doesn't reach 12kb or the file will not load	######################################\n";
			Strings += "######################################	Use another custom tank file if the size reaches 12kb	######################################\n#Below is an example custom tank. Make sure to not miss any setting lines\n";
			Strings += "#Inwza007_Tank = {\n#	Tank_Name = Arbiter_Strenght:VI_Tank\n#	Enable = true\n#	Tank_Class = common\n#	Base_Health = 4000\n#	Base_Damage = 40\n#	Glow_Color = r255,g255,b255\n#	Skin_Color = r255,g255,b255\n";
			Strings += "#	Glow_Type = 3\n#	Glow_Flashing = false\n#	Fire_Immune = false\n#	Variant_Fire_Immune = false\n#	Powers = Fire,Acid\n#	Difficulty_Appearance = 5\n#	Finale_Only = false\n#}\n#\n#Visit mod description for more infomations about how to set up custom tank.\n"
			Strings += "#-------------------------------------------------------------------------------------\n\n";
		}
		else
		{
			Strings += "######################################	You can put your custom tank here	######################################\n######################################	Make sure the file size doesn't reach 12kb or the file will not load	######################################\n";
			Strings += "######################################	Use another custom tank file if the size reaches 12kb	######################################\n";
			Strings += "#Visit mod description for more infomations about how to set up custom tank.\n";
			Strings += "#-------------------------------------------------------------------------------------\n\n";
		}
	}
	local TableName = [];
	foreach(Table, idx in Table)
		TableName.append(Table);
	
	TableName.sort();
	
	foreach(SubTableName in TableName) 
	{
		if(!(SubTableName in Table))
			continue;
		
		local tableData = Table[SubTableName];
		Strings += SubTableName + " = {\n";

		local sortedKeys = [];
		foreach(key, val in tableData)
			sortedKeys.append(key.tostring());

		sortedKeys.sort();
		foreach(key in sortedKeys)
		{
			if(!key in tableData)
				continue;
				
			local value = tableData[key];
			if(value == null)
				continue;
				
			Strings += "    " + key.tostring() + " = " + value.tostring() + "\n";
		}
		Strings += "}\n";
	}
	StringToFile(Path, Strings);
}
function LoadConfig(Table)
{
	local dataTable = {};
	local currentTable = null;
	local lines = split(Table, "\n");
	foreach(line in lines) 
	{
		if(typeof(line) != "string")
			line.tostring();
		line = strip(line);
		if(line.len() == 0 || line.find("#") != null) 
			continue;

		if(line == "")
			continue;
		
		if(line.find(" = {") != null) 
		{
			local tableName = strip(line.slice(0, line.find(" = {")));
			currentTable = {};
			dataTable[tableName] <- currentTable;
		} 
		else if(currentTable && line == "}")
			currentTable = null;
		else if(currentTable) 
		{
			local parts = split(line, " = ");
			if(parts.len() == 2)
			{
				local key = strip(parts[0]);
				local value = strip(parts[1]);
				currentTable[key] <- value;
            }
        } 
		else 
		{
			local parts = split(line, " = ");
			if(parts.len() == 2) 
			{
				local key = strip(parts[0]);
				local value = strip(parts[1]);
				dataTable[key] <- value;
            }
        }
    }
	return dataTable;
}
::CustomTankTable <- {};
::TankSettingOption <-
{
	Tank_Health_Bar = 1
	Tank_Rewards_Type = 1
	Tank_Spawner = 0
	Tank_Spawn_Notify = 3
	Disable_All_Powers = 0
	Hidden_Tank_Chance = 1
	Hidden_Tank_Variant_Chance = 30
	Hidden_Tank_Enable = 1
	Hidden_Tank_Health = 4000
	Hidden_Tank_Health_Multiply = 0.0
	Godmode = 0
	Godmode_Bots = 0
	Overlord_Tank_Limit = 1
	Hidden_Tank_Limit = 1
	No_Hidden_Tank_After_Restart_Times = 1
	Spawn_Custom_Tanks_Only = false
	Spawn_Mod_Tanks_Only = true
	Spawn_Both_Tanks = false
	Number_Custom_Tank_File = 3
}
::TankSettingsTable <-
{
	Shield_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Swift_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Black_Hole_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Boomer_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Illusion_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Lightning_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Death_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Fire_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Spawner_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Injury_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Explosive_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Earthquake_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Bloodlust_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Meteor_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Reflector_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Immortal_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
	}
	Acid_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Freezing_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Necromancer_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Mech_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 10
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Trickster_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Admin_Tank = 
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Phantom_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Base_Damage = 40
		Overlord_Base_Health = 4000
	}
	Enrage_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Wind_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40	
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Steelweaver_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Thief_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Binder_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Poison_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Police_Tank = 
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
	Alchemist_Tank =
	{
		Enable = true
		Variant_Chance = 30
		Overlord_Chance = 0
		Base_Health = 4000
		Health_Multiply = 0
		Difficulty_Appearance = 5
		Fire_Immune = false
		Variant_Fire_Immune = false
		Base_Damage = 40
		Finale_Only = false
		Overlord_Base_Health = 4000
	}
}
::TankPowerSetting <-
{	
	Shield =
	{
		Shield_Point = 80
		Shield_Cooldown = 12
		Fortress_Damage_Reduction = 70
		Overlord_Shield_Point = 180
		Overlord_SI_Damage_Reduction = 70
	}
	Swift =
	{
		Move_Speed = 1.75
		Shift_Teleport_Interval = 10
		Overlord_Lightning_Damage = 2
		Overlord_Teleport_Interval = 11
		Overlord_Attack_Teleport_Chance = 40
	}
	Black_Hole =
	{
		Black_Hole_Interval = 15
		Black_Hole_AoE = 1300
		Singularity_AoE = 600
		Overlord_Black_Hole_AoE = 700
		Overlord_Black_Hole_Damage = 2
		Overlord_Black_Hole_Damage_Interval = 1.5
	}
	Boomer =
	{
		Boomer_Vomit_Explode_Chance = 10
		Corrupted_Vomit_Interval = 18
		Overlord_Vomit_Interval = 15
		Overlord_Boomer_Minion_Health = 1000
	}
	Illusion =
	{
		Illusion_Speed = 3.2
		Delusion_Skill_Interval = 20
	}
	Lightning =
	{
		Zap_Damage = 1
		Zap_Interval = 3
		Lightning_Strike_Damage = 1
		Lightning_Strike_Interval = 0.2
		Electric_Mine_Interval = 10
		Electric_Mine_Damage = 3
		Overlord_Electrocute_Interval = 3.5
		Overlord_Electrocute_Damage = 2
		Overlord_Lightning_Strike_Interval = 0.3
		Overlord_Lightning_Strike_Damage = 6
		Overlord_Thunderstorm_Interval = 20
		Overlord_Thunderstorm_Damage = 10
	}
	Death =
	{
		Death_Move_Speed = 0.8
	}
	Fire =
	{
		Fire_Tank_Burning_Ground_Interval = 12
		Flame_Cloack_Interval = 1.5
		Flame_Cloack_Damage = 1
		Rock_Fire_Damage = 2
		Rock_Fire_Damage_Inerval = 0.5
		Rock_Fire_Duration = 5.5
		Hellfire_Flame_Pillar_Interval = 13
		Overlord_Fire_Rains_Interval = 0.8
		Overlord_Fire_Rains_Damage = 3
		Overlord_Fire_Rains_Damage_Interval = 0.3
		Overlord_Flame_Cloack_Interval = 0.8
		Overlord_Flame_Spin_Damage = 3
		Overlord_Flame_Spin_Damage_Interval = 0.15
	}
	Spawner =
	{
		Spawner_Max_Minions = 5
		Spawner_Spawn_Minions_Interval = 15
		General_Max_Minions = 10
		General_Spawn_Minions_Interval = 15
		Overlord_Spawn_Minions_Interval = 13
	}
	Injury =
	{
		Black_Fog_Interval = 0.5
		Black_Fog_Damage = 1
		Red_Fog_Damage = 1
		Red_Fog_Interval = 15
		Red_Fog_Damage_Interval = 0.7
		Red_Fog_Infected_Health_Chance = 5
	}
	Explosive =
	{
		Explosion_Interval = 13
		Explosion_Damage = 2
		Nuke_Explosion_Interval = 18
		Nuke_Explosion_Damage = 12
		Nuke_Explosion_AoE = 600
		Nuke_Rock_Explosion_Damage = 20
		Nuke_Rock_Explosion_AoE = 350
		Overlord_Explosion_Damage = 3
		Overlord_Moving_Explosion_Interval = 10
		Overlord_Moving_Explosion_Damage = 4
		Overlord_Rock_Explosion_Damage = 35
	}
	Earthquake =
	{
		Earthquake_Interval = 13
		Earthquake_Damage = 2
		Rupture_Seismic_Wave_Interval = 8
	}
	Bloodlust =
	{
		Bloodlust_Health_Regen_Cooldown = 20
		Bloodlust_Regen_Time = 7
		Bloodlust_Recovery_Max_Health_Percentage = 2
		Bloodlust_Health_Regen_Interval = 1
		Bloodhunger_Health_Regen_Interval = 1.5
		Bloodhunger_Recovery_Max_Health_Percentage = 1
		Bloodhunger_Drain_Health_Interval = 2
		Bloodhunger_Max_Health_Drain_Amount = 1
		Bloodhunger_Health_Drain_AoE = 600
	}
	Meteor =
	{
		Meteor_Interval = 13
		Meteor_Count = 15
		Meteor_Damage = 4
		Huge_Meteor_Damage = 30
		Doomsday_Meteor_Rain_Interval = 0.25
		Overlord_Meteor_Rain_Interval = 0.25
	}
	Reflector =
	{
		Reflector_Shield_Interval = 12
		Reflector_Reflect_Damage = 1
		Overlord_Reflect_Damage = 2
	}
	Immortal =
	{
		Immortal_Base_Timer = 20
		Immortal_Timer_Difficulty_Multiply = 0.5
		Samsara_Lives = 4
		Overlord_Base_Timer = 25
		Base_Health = 4000
	}
	Acid =
	{
		Acid_Interval = 10
		Acid_Droplet_Interval = 1.2
		Acid_Droplet_Damage = 2
		Acid_Droplet_Damage_Interval = 0.5
		Corrosive_Acid_Nova_Interval = 20
		Corrosive_Acid_Nova_Damage = 4
		Corrosive_Acid_Nova_Damage_Interval = 0.3
	}
	Freezing =
	{
		Hydro_Push_Interval = 12
		Hydro_Circular_Bomb_Interval = 10
		Hydro_Circular_Bomb_Damage = 4
		Overlord_Freezing_Range = 800
		Overlord_Hydro_Mine_Damage = 6
	}
	Necromancer =
	{
		Necromancer_Effect_Range = 400.0
		Necro_Witch_Health_Reduction = 0.5
		Necro_Witch_damage = 0.3
	}
	Mech =
	{
		Red_Laser_Interval = 0.2
		Red_Laser_Damage = 1
		Air_Strike_Interval = 20
		Mech_Laser_Tower_Interval = 13.5
		Legion_Laser_Tower_Interval = 12.5
		Legion_Flak_Tower_Interval = 16.5
		Overlord_Orbital_Cannon_Interval = 18
		Overlord_Orbital_Cannon_Damage = 80
		Overlord_Orbital_Cannon_AoE = 1200
		Overlord_Orbital_Heatwave_Interval = 15
		Overlord_Orbital_Heatwave_Damage = 2
		Overlord_Orbital_Laser_Interval = 0.3
		Overlord_Orbital_Laser_Damage = 3
	}
	Admin =
	{
		Admin_Command_Interval = 15
		Abusive_Command_Interval = 12
	}
	Enrage =
	{
		Enrage_Speed_Boost = 0.15
		Enrage_Attack_Boost = 0.1
		Berserker_Speed_Reduction = 0.03
		Berserker_Attack_Boost = 0.0015
	}
	Wind = 
	{
		Wind_Tank_Current_Interval = 8
		Tempest_Wind_Current_Interval = 10
		Tempest_Wind_Current_Damage = 1
		Tempest_Wind_Current_Chain = 3
	}
	Steelweaver =
	{
		Weaver_Skill_Interval = 10
		Spin_Swords_Damage = 1
		Weaver_Flying_Weapons_Damage = 2
		Forge_Flying_Weapons_Interval = 0.3
		Forge_Flying_Weapons_Damage = 2
	}
	Binder =
	{
		Binder_Effect_Range = 350.0
		Binder_Transfer_Damage = 1
		Linker_Effect_Range = 350.0
	}
	Poison =
	{
		Poison_Damage = 1
		Poison_Damage_Interval = 1
		Poison_Spread_Range = 150
		Poison_Duration = 5
		Max_Poison_Duration = 15
		Venom_Ball_Poison_Duration = 10
		Venom_Ball_Poison_Damage = 2
		Venom_Tank_Poison_Duration = 6
		Venom_Tank_Poison_Damage = 1
		Venom_Tank_Poison_Interval = 0.3
	}
	Phantom =
	{
		Phantom_Tank_Bleed_Interval = 1.5
		Wraith_Tank_Visible_Time = 0.5
	}
	Alchemist =
	{
		Alchemist_Explosion_Damage = 10
		Alchemist_Explosion_Damage_Per_Stack = 5
		Elementalist_Skill_Interval = 15
		Elementalist_Explosion_Damage = 2
		Elementalist_Explosion_Damage_Per_Stack = 1.5
		Elementalist_Fire_Damage = 2
		Elementalist_Fire_Damage_Interval = 0.5
		Elementalist_Lightning_Damage = 2
		Elementalist_Wind_Damage = 2
		Elementalist_Wind_Damage_Interval = 0.5
		Overlord_Sun_Duration = 10
		Overlord_Sun_Damage = 2
		Overlord_Sun_Interval = 20
		Overlord_Sun_Damage_Interval = 0.5
		Overlord_Lightning_Ball_Damage = 2
		Overlord_Lightning_Ball_Interval = 10
		Overlord_Wind_Ball_Damage = 2
		Overlord_Wind_Ball_Interval = 15
		Overlord_Wind_Ball_Shooting_Interval = 2
	}
	Police =
	{
		Police_Tank_Flash_Brightness = 255
	}
}
function LagacyLoader()
{
	local settingList = FileToString("kirin crash/Evericemod/Super_Tanks/general_setting.txt");
    local Comment = "";
	if(settingList == null)
	{
		Comment = "#This is genral Super Tanks settings. the option with 'true' or 'false' can be set to 'true' or 'false' only.\n#-------------------------------------------------------------------------------------\n" +
		"#Tank_Health_Bar: Set to 1 to show Tank health bar when shooting at him. Set to 0 to hide the health bar.\n#Tank_Spawner: Set to 1 to enable Tank spawn around the saferoom if haven't encountered any Tank. Set to 0 to disable.\n"+
		"#Disable_All_Powers: Set to 0 to enable Tank powers. Set to 1 to disable every Tank powers.\n#Tank_Spawn_Notify: Set to 1 to Show notification when Tank spawned with special powers. Set to 0 to disable this feature.\n" +
		"#Godmode: Set to 1 to immune to all damage from most of damage sources. Set to 0 to disable this feature.\n#Godmode_Bots: Set to 1 for survivor bots to immune to damage. Set to 0 to disable\n" +
		"#Overlord_Tank_Limit: How many Overlord Class can be spawned at a time. Keep in mind that spawning too many Overlord Tanks at the same time could crash the game.\n" +
		"#Hidden_Tank_Limit: How many Hidden Class Tank can be spawned at a time. Keep in mind that this class Tank is the hardest class. also spawning too many could crash the game.\n" +
		"#Hidden_Tank_Enable: Set to 1 to enable Hidden Class Tank. Set to 0 to disable.\n#Hidden_Tank_Chance: Chance to spawn Hidden Tank Class.\n#Hidden_Tank_Variant_Chance: A Variant chance for Hidden Tank Class.\n" +
		"#No_Hidden_Tank_After_Restart_Times: Prevent Hidden Tank Class from spawning after this retries.\n#Hidden_Tank_Health: Leave it to 4000 to use default game health for Hidden Tank.\n#Hidden_Tank_Health_Multiply: Hidden Tank Health multiplies by this value.\n" +
		"#Tank_Rewards_Type: When Tank dies, Which health items set will be droped.\n	#0 = Disable\n	#1 = Med Kits/Defibs\n	#2 = Pills/Adrenaline/Defibs\n	#3 = Random Set\n" +
		"#-------------------------------------------------------------------------------------\n\n";
	}
	if(settingList != null)
	{
		local function LoadSettingList()
		{
			local temp_list = FileToString("kirin crash/Evericemod/Super_Tanks/general_setting.txt");
			if(temp_list != null)
			{
				local settings = split(temp_list, "\r\n");
				foreach(setting in settings)
				{
                    setting = strip(setting);
					if(setting == "" || setting.find("#") != null)
						continue;
					
					local compiledscript = compilestring("TankSettingOption." + setting);
					compiledscript();
				}
			}
		}
		LoadSettingList();
		local newSettingList = "";
		foreach(setting, value in TankSettingOption)
		{
			if(settingList.find(setting) == null)
			{
				local val = value;
				if (typeof value == "string")
				val = "\"" + value + "\"";
				newSettingList = newSettingList + "\n" + setting + " = " + val;
			}
		}
		if(newSettingList != "")
		{
			settingList = Comment + settingList + newSettingList;
			StringToFile("kirin crash/Evericemod/Super_Tanks/general_setting.txt", settingList);
		}
	}
	else
	{
		local sList = "";
		foreach(setting, value in TankSettingOption)
		{
			local val = value;
			if(typeof value == "string")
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
		StringToFile("kirin crash/Evericemod/Super_Tanks/general_setting.txt", Comment + sortedList);
    }
}