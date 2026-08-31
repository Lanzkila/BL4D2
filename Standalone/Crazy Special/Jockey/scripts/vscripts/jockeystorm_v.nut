printl("MUTATION CREDITS: This storm mode mutation was created by ChamoChimi; I (Corøna) just included my jockey scripts.");
printl("Go check his work on: https://steamcommunity.com/sharedfiles/filedetails/?id=3038247005");

IncludeScript("crazyjockeys_v", getroottable());
IncludeScript("double_jump2", getroottable());
IncludeScript("rulescript_base", this)
IncludeScript("response_testbed", null)

HasSpawnedRain <- 0

DirectorOptions <-
{
    ZombieSpawnInFog = true
	ShouldAllowSpecialsWithTank = true

	ActiveChallenge = 1

	BileMobSize = 30

	function ConvertZombieClass( iClass )
	{
		// Force all special infected to spawn as Jockeys
		return 5; // 5 = ZOMBIE_CLASS_JOCKEY
	}

 	DefaultItems =
 	[
 		"pitchfork",
        "weapon_pistol_magnum"
        "weapon_pain_pills"
 	]

 	function GetDefaultItem( idx )
 	{
 		if ( idx < DefaultItems.len() )
 		{
 			return DefaultItems[idx];
 		}
 		return 0;
 	}	

	weaponsToConvert =
	{
		ammo = "upgrade_laser_sight"
	}

	function ConvertWeaponSpawn( classname )
	{
		if ( classname in weaponsToConvert )
		{
			return weaponsToConvert[classname];
		}
		return 0;
	}
}

MutationOptions <-
{
	CommonLimit = 35 // Maximum number of common zombies alive in the world at the same time
	MegaMobSize = 25 // Total number of common zombies in a mob. (never more than CommonLimit at one time)
	SpecialInitialSpawnDelayMin = 0.1
	SpecialInitialSpawnDelayMax = 0.30
	MaxSpecials = 20
	TankLimit = 5
	WitchLimit = -1,
	BoomerLimit = 0,
	HunterLimit = 0,
	ChargerLimit = 0,
	JockeyLimit  = 15
	SpitterLimit = 0
	SmokerLimit  = 0
	SurvivorMaxIncapacitatedCount = 5
}


Settings <-
{
	low_particles = 0
	remove_fire = 0
	speak_lines = 1
	change_witch = 1
}


StormDifficultyStats <- {

    StormFrequencyMin = 45,

    StormFrequencyMax = 75,

    StormDurationMin = 15,

    StormDurationMax = 45,

    StormHordeInterval = 20

}

// --- Storm Convar System ---
OriginalConvars <- {}
IsStormConvarsSet <- false

function SetStormConvars() {
    if (IsStormConvarsSet) return
    
    // Store original values
    OriginalConvars["z_common_limit"] <- Convars.GetStr("z_common_limit").tointeger()
    OriginalConvars["z_mob_spawn_finale_size"] <- Convars.GetStr("z_mob_spawn_finale_size").tointeger()
    OriginalConvars["z_mob_spawn_max_size"] <- Convars.GetStr("z_mob_spawn_max_size").tointeger()
    OriginalConvars["z_mob_spawn_min_size"] <- Convars.GetStr("z_mob_spawn_min_size").tointeger()
    OriginalConvars["z_mega_mob_size"] <- Convars.GetStr("z_mega_mob_size").tointeger()
    OriginalConvars["z_wandering_density"] <- Convars.GetStr("z_wandering_density").tofloat()
    OriginalConvars["z_background_limit"] <- Convars.GetStr("z_background_limit").tointeger()
    OriginalConvars["z_safe_spawn_range"] <- Convars.GetStr("z_background_limit").tointeger()
    
    // Set storm values
    // KIRIN NO-CVAR: Convars.SetValue("z_common_limit", 160)
    // KIRIN NO-CVAR: Convars.SetValue("z_mob_spawn_finale_size", 150)
    // KIRIN NO-CVAR: Convars.SetValue("z_mob_spawn_max_size", 100)
    // KIRIN NO-CVAR: Convars.SetValue("z_mob_spawn_min_size", 1)
    // KIRIN NO-CVAR: Convars.SetValue("z_mega_mob_size", 200)
    // KIRIN NO-CVAR: Convars.SetValue("z_wandering_density", 0.15)
    // KIRIN NO-CVAR: Convars.SetValue("z_background_limit", 400)
    // KIRIN NO-CVAR: Convars.SetValue("z_safe_spawn_range", 250)
    
    ClientPrint(null, 3, "\x05" + "The storm has grown so dense that you can almost feel the Jockeys’ aura...")
    PlaySoundForAll("ui/critical_event_1.wav")

    // Set interval convars for all difficulty levels
    local difficulties = ["easy", "normal", "hard", "expert"]
    foreach (diff in difficulties) {
        // KIRIN NO-CVAR: Convars.SetValue("z_mob_spawn_max_interval_" + diff, 1)
        // KIRIN NO-CVAR: Convars.SetValue("z_mob_spawn_min_interval_" + diff, 1)
    }
    
    // Set mega mob intervals
    // KIRIN NO-CVAR: Convars.SetValue("z_mega_mob_spawn_max_interval", 1)
    // KIRIN NO-CVAR: Convars.SetValue("z_mega_mob_spawn_min_interval", 1)
    
    IsStormConvarsSet = true
    printl("Storm convars activated")
}

function RestoreConvars() {
    if (!IsStormConvarsSet) return
    
    // Restore original values
    foreach (convar, value in OriginalConvars) {
        if (typeof value == "integer") {
            // KIRIN NO-CVAR: Convars.SetValue(convar, value)
        } else if (typeof value == "float") {
            // KIRIN NO-CVAR: Convars.SetValue(convar, value)
        }
    }
    
    IsStormConvarsSet = false
    printl("Original convars restored")
}

function PlaySoundForAll(soundPath)
{
	local player = null;
	while (player = Entities.FindByClassname(player, "player"))
	{
		if (player && player.IsValid())
		{
			try
			{
				EmitSoundOn(soundPath, player);
			}
			catch (error)
			{
				printl("Error playing sound on player: " + error);
			}
		}
	}
}

// Define SpawnStormHorde function before it's used
function SpawnStormHorde() {
    if (!IsStormConvarsSet) {
        g_ModeScript.SetStormConvars()
    }
    
    // Force a mob spawn
    EntFire("director", "ForcePanicEvent")
}

function OnGameEvent_round_start_post_nav( params )
{
	JockeyDifficultyStats( Convars.GetStr( "z_difficulty" ).tolower() );
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_coop_max_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_coop_min_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", 0.4)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_interval", 0.2)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_stun_duration", 0.1)
	// KIRIN NO-CVAR: Convars.SetValue("z_safe_spawn_range", 300)
	
}

function OnGameEvent_difficulty_changed( params )
{
	JockeyDifficultyStats( params["strDifficulty"].tolower() );
}

function JockeyDifficultyStats( difficulty )
{ 
	local limit = 1; 
	local delay = 10; 
	local frecmin = 45;
	local frecmax = 75;
	local durmin = 15;
	local durmax = 45;
	local hordeint = 20;
	switch(difficulty){
		case "easy" :
			frecmin = 100;
			frecmax = 160;
			durmin = 30;
			durmax = 50;
			hordeint = 18;
			limit = 7;
			delay = 20;	break
		case "normal" :
			frecmin = 100;
			frecmax = 160;
			durmin = 30;
			durmax = 65;
			hordeint = 15;
			limit = 8;
			delay = 18;	break
		case "hard" :
			frecmin = 95;
			frecmax = 140;
			durmin = 40;
			durmax = 70;
			hordeint = 12;
			limit = 10;
			delay = 15;	break
		case "impossible" :
			frecmin = 90;
			frecmax = 140;
			durmin = 50;
			durmax = 85;
			hordeint = 10;
			limit = 13;
			delay = 10;	break
	}
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_limit", limit);
	// KIRIN NO-CVAR: Convars.SetValue("z_director_special_spawn_delay", delay);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_respawn_interval", delay);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_battlefield_respawn_interval", delay);
	StormDifficultyStats.StormFrequencyMin = frecmin;
	StormDifficultyStats.StormFrequencyMax = frecmax;
	StormDifficultyStats.StormDurationMin = durmin;
	StormDifficultyStats.StormDurationMax = durmax;
	StormDifficultyStats.StormHordeInterval = hordeint;
	
	if ( SessionState.MapName == "c1m1_hotel" )
	{
		// KIRIN NO-CVAR: Convars.SetValue("z_jockey_limit", limit/2);
	}
}

function StoreSettings()

{

local sData = "{";



foreach (key, val in Settings)

{

switch (typeof val)

{

case "string":

sData = format("%s\n\t%s = \"%s\"", sData, key, val);

break;


case "float":

sData = format("%s\n\t%s = %f", sData, key, val);

break;


case "integer":

case "bool":

sData = sData + "\n\t" + key + " = " + val;

break;

}

}



sData = sData + "\n}";

StringToFile("unirain/settings.nut", sData);

}



function SetSettings()

{

local tData;

if (tData = FileToString("unirain/settings.nut"))

{

try

      {

tData = compilestring("return " + tData)();



foreach (key, val in Settings)

{

if (tData.rawin(key))

{

Settings[key] = tData[key];

}

}

}

catch (exception)

      {

print("come on now " + exception + "\n");

        printl("stuff aint workin")

}

}

}

SetSettings()

StoreSettings()



worldspawn <- Entities.FindByClassname (null, "worldspawn");

    worldspawn.__KeyValueFromString("skyname", "sky_l4d_c4m4_hdr")

if(Settings.change_witch == 1)

{

    worldspawn.__KeyValueFromString("timeofday", "0")

}



function OnGameplayStart()

{

    RegFog()

    for (local sun; sun = Entities.FindByClassname(sun, "env_sun"); )

    {

        sun.Kill()

    }

    for (local wind; wind = Entities.FindByClassname(wind, "env_wind"); )

    {

        wind.Kill()

    }

    for (local fog; fog = Entities.FindByClassname(fog, "env_fog_controller"); )

    {

        NetProps.SetPropString(fog, "m_fog.colorPrimary", "20 25 25")

    }

    for (local fire; fire = Entities.FindByClassname(fire, "env_fire"); )

    {

if(Settings.remove_fire == 1)

{

        fire.Kill()

}

    }

    for (local colour; colour = Entities.FindByClassname(colour, "color_correction"); )

    {

        if(colour.GetName() != "colorcorrection_checkpoint")

        {

        NetProps.SetPropString(colour, "m_netlookupFilename", "materials/correction/cc_c4_return.raw")

        }

    }

    for (local rain; rain = Entities.FindByClassname(rain, "func_precipitation"); )

    {

        NetProps.SetPropInt(rain, "m_nPrecipType", 6)

    }



if(Director.GetMapName() != "c4m3_sugarmill_b" && Director.GetMapName() != "c4m4_milltown_b" && Director.GetMapName() != "c4m5_milltown_escape" && Director.GetMapName() != "c6m1_riverbank")

{

StartSpawningShit()

EntFire("sound_mainrain", "Stopsound", "", 0, null)

EntFire("sound_mainrain", "ToggleSound", "", 0, null)

}

}



function StormFog()

{

   // KIRIN NO-CVAR: Convars.SetValue( "fog_override", "1");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_start", "-512");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_end", "768");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_color", "20 25 25");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_colorskybox", "20 25 25");

   EntFire("chch_rain", "alpha", "400", 0, null)

}



function RegFog()

{

   // KIRIN NO-CVAR: Convars.SetValue( "fog_override", "1");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_start", "0");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_end", "1200");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_color", "20 25 25");

   // KIRIN NO-CVAR: Convars.SetValue( "fog_colorskybox", "20 25 25");

   EntFire("chch_rain", "alpha", "100", 0, null)

}



function StartSpawningShit()

{

printl("spawning storm stuff")

local blendout = SpawnEntityFromTable("logic_relay", { targetname = "relay_mix_blendout_coop", spawnflags = 0 } )

blendout.ValidateScriptScope()

EntityOutputs.AddOutput(blendout, "OnTrigger", "rainLayer_coop", "Level", ".2", 0.0, -1)

EntityOutputs.AddOutput(blendout, "OnTrigger", "rainLayer_coop", "Level", ".4", 1.0, -1)

EntityOutputs.AddOutput(blendout, "OnTrigger", "rainLayer_coop", "Level", ".6", 2.0, -1)

EntityOutputs.AddOutput(blendout, "OnTrigger", "rainLayer_coop", "Level", ".8", 3.0, -1)

EntityOutputs.AddOutput(blendout, "OnTrigger", "rainLayer_coop", "Level", "1", 4.0, -1)

local blendin = SpawnEntityFromTable("logic_relay", { targetname = "relay_mix_blendin_coop", spawnflags = 0 } )

blendin.ValidateScriptScope()

EntityOutputs.AddOutput(blendin, "OnTrigger", "rainLayer_coop", "Level", ".2", 3.0, -1)

EntityOutputs.AddOutput(blendin, "OnTrigger", "rainLayer_coop", "Level", ".4", 2.0, -1)

EntityOutputs.AddOutput(blendin, "OnTrigger", "rainLayer_coop", "Level", ".6", 1.0, -1)

EntityOutputs.AddOutput(blendin, "OnTrigger", "rainLayer_coop", "Level", ".8", 0.0, -1)

EntityOutputs.AddOutput(blendin, "OnTrigger", "rainLayer_coop", "Level", "0", 4.0, -1)

local blendoutvoip = SpawnEntityFromTable("logic_relay", { targetname = "relay_mix_blendout_voip", spawnflags = 0 } )

blendoutvoip.ValidateScriptScope()

EntityOutputs.AddOutput(blendoutvoip, "OnTrigger", "rainLayer_voip", "Level", ".8", 0.0, -1)

EntityOutputs.AddOutput(blendoutvoip, "OnTrigger", "rainLayer_voip", "Level", ".6", 1.0, -1)

EntityOutputs.AddOutput(blendoutvoip, "OnTrigger", "rainLayer_voip", "Level", ".4", 2.0, -1)

EntityOutputs.AddOutput(blendoutvoip, "OnTrigger", "rainLayer_voip", "Level", ".2", 3.0, -1)

EntityOutputs.AddOutput(blendoutvoip, "OnTrigger", "rainLayer_voip", "Level", "0", 4.0, -1)

local blendinvoip = SpawnEntityFromTable("logic_relay", { targetname = "relay_mix_blendin_voip", spawnflags = 0 } )

blendinvoip.ValidateScriptScope()

EntityOutputs.AddOutput(blendinvoip, "OnTrigger", "rainLayer_voip", "Level", ".2", 0.0, -1)

EntityOutputs.AddOutput(blendinvoip, "OnTrigger", "rainLayer_voip", "Level", ".4", 1.0, -1)

EntityOutputs.AddOutput(blendinvoip, "OnTrigger", "rainLayer_voip", "Level", ".6", 2.0, -1)

EntityOutputs.AddOutput(blendinvoip, "OnTrigger", "rainLayer_voip", "Level", ".8", 3.0, -1)

EntityOutputs.AddOutput(blendinvoip, "OnTrigger", "rainLayer_voip", "Level", "1", 4.0, -1)



local mixlayer1 = SpawnEntityFromTable("sound_mix_layer", { targetname = "rainLayer_voip", MixLayerName = "voipLayer", Level = 0 } )

mixlayer1.ValidateScriptScope()

local mixlayer2 = SpawnEntityFromTable("sound_mix_layer", { targetname = "rainLayer_coop", MixLayerName = "stormLayer", Level = 1 } )

mixlayer2.ValidateScriptScope()



local windself = SpawnEntityFromTable("env_wind", { targetname = "wind_storm", windradius = -1, maxgust = 200, maxgustdelay = 30, maxwind = 150, mingustdelay = 15, minwind = 75, mingust = 100, gustduration = 5, gustdirchange = 20 } )

windself.ValidateScriptScope()



local correct = SpawnEntityFromTable("color_correction", { targetname = "color_correction_main", filename = "materials/correction/cc_c4_return.raw", spawnflags = 1, maxfalloff = -1, fadeInDuration = 2, fadeOutDuration = 2, maxweight = 10, StartDisabled = 0 } )

correct.ValidateScriptScope()



local amb1 = SpawnEntityFromTable("ambient_generic", { targetname = "sound_drip", spawnflags = 49, message = "vehicles/helicopter/helicopterwind_loop.wav", radius = 10000, pitch = "100", pitchstart = "100", health = 10   } )

amb1.ValidateScriptScope()

local amb2 = SpawnEntityFromTable("ambient_generic", { targetname = "sound_drip", spawnflags = 49, message = "ambient/wind/windgust_strong.wav", radius = 10000, pitch = "100", pitchstart = "100", health = 10   } )

amb2.ValidateScriptScope()

local amb3 = SpawnEntityFromTable("ambient_generic", { targetname = "sound_thunder", spawnflags = 49, message = "Weather.thunder_close_all_4", radius = 10000, pitch = "100", pitchstart = "100", health = 10   } )

amb3.ValidateScriptScope()

local amb4 = SpawnEntityFromTable("ambient_generic", { targetname = "sound_mainrain", spawnflags = 17, message = "ambient/ambience/rainscapes/crucial_waterrain_light_loop.wav", radius = 10000, pitch = "100", pitchstart = "100", health = 10  } )

amb4.ValidateScriptScope()



// --- Storm Horde Entities ---

local horde_timer = SpawnEntityFromTable("logic_timer", {

    targetname = "timer_storm_horde",

    spawnflags = 0,

    StartDisabled = 1,

    UseRandomTime = 0,

    RefireTime = StormDifficultyStats.StormHordeInterval

})

horde_timer.ValidateScriptScope()



local horde_spawner = SpawnEntityFromTable("logic_relay", {

    targetname = "relay_storm_horde_spawn",

    spawnflags = 2

})

horde_spawner.ValidateScriptScope()



// Link timer to spawner, spawner to VScript function - FIXED SCOPE
EntityOutputs.AddOutput(horde_timer, "OnTimer", "relay_storm_horde_spawn", "Trigger", "", 0.0, -1)
EntityOutputs.AddOutput(horde_spawner, "OnTrigger", "!self", "RunScriptCode", "g_ModeScript.SpawnStormHorde()", 0.0, -1)



local start = SpawnEntityFromTable("logic_relay", { targetname = "relay_storm_start", spawnflags = 2 } )

start.ValidateScriptScope()

EntityOutputs.AddOutput(start, "OnTrigger", "sound_thunder", "PlaySound", "", 0.0, -1)

EntityOutputs.AddOutput(start, "OnTrigger", "relay_storm_blendin", "Trigger", "", 0.0, -1)

EntityOutputs.AddOutput(start, "OnTrigger", "!self", "Disable", "", 0.0, -1)

EntityOutputs.AddOutput(start, "OnTrigger", "relay_tonemap_flash", "Trigger", "", 0.3, -1)

EntityOutputs.AddOutput(start, "OnTrigger", "sound_thunder", "PlaySound", "", 2.7, -1)

if(Settings.speak_lines == 1)

{

EntityOutputs.AddOutput(start, "OnTrigger", "orator", "Speakresponseconcept", "c4_storm_start", 0.5, -1)

}

EntityOutputs.AddOutput(start, "OnTrigger", "ldq_stormtime", "HowAngry", "", 3.0, -1)

local flash = SpawnEntityFromTable("logic_relay", { targetname = "relay_tonemap_flash", spawnflags = 2 } )

flash.ValidateScriptScope()

EntityOutputs.AddOutput(flash, "OnTrigger", "tonemap_global", "SetTonemapRate", "1000", 0.0, -1)

EntityOutputs.AddOutput(flash, "OnTrigger", "tonemap_global", "SetAutoExposureMin", "50", 0.01, -1)

EntityOutputs.AddOutput(flash, "OnTrigger", "tonemap_global", "SetAutoExposureMax", "50", 0.01, -1)

EntityOutputs.AddOutput(flash, "OnTrigger", "tonemap_global", "SetAutoExposureMin", "1", 0.03, -1)

EntityOutputs.AddOutput(flash, "OnTrigger", "tonemap_global", "SetAutoExposureMax", "5", 0.03, -1)

EntityOutputs.AddOutput(flash, "OnTrigger", "tonemap_global", "SetTonemapRate", "0.25", 1.7, -1)

local blendin1 = SpawnEntityFromTable("logic_relay", { targetname = "relay_storm_blendin", spawnflags = 2 } )

blendin1.ValidateScriptScope()

EntityOutputs.AddOutput(blendin1, "OnTrigger", "timer_storm_blendin", "Enable", "", 0.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "sound_drip", "Playsound", "", 0.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "sound_drip", "Volume", "10", 0.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "relay_localcontrast_fadein", "Trigger", "", 0.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "relay_mix_blendin*", "Trigger", "", 0.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "!self", "RunScriptCode", "::CrazyJokVIS.isStormActive = true", 0.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "relay_tonemap_flash", "Trigger", "", 3.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "sound_thunder", "Playsound", "", 3.0, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "relay_storm_horde_spawn", "Trigger", "", 0.2, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "timer_storm_horde", "Enable", "", 0.2, -1)

EntityOutputs.AddOutput(blendin1, "OnTrigger", "!self", "RunScriptCode", "g_ModeScript.SetStormConvars()", 0.0, -1)

local blendout1 = SpawnEntityFromTable("logic_relay", { targetname = "relay_storm_blendout", spawnflags = 2 } )

blendout1.ValidateScriptScope()

EntityOutputs.AddOutput(blendout1, "OnTrigger", "timer_storm_blendout", "Enable", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "sound_drip", "Stopsound", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "sound_drip", "Volume", "0", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "relay_storm_start", "Enable", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "relay_localcontrast_fadeout", "Trigger", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "relay_tonemap_flash", "Trigger", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "relay_mix_blendout*", "Trigger", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "sound_thunder", "Playsound", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "!self", "RunScriptCode", "::CrazyJokVIS.isStormActive = false", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "timer_storm_horde", "Disable", "", 0.0, -1)

EntityOutputs.AddOutput(blendout1, "OnTrigger", "!self", "RunScriptCode", "g_ModeScript.RestoreConvars()", 0.0, -1)



local scope = blendin1.GetScriptScope()

local scope2 = blendout1.GetScriptScope()

scope.StormFog <- StormFog

scope2.RegFog <- RegFog



blendin1.ConnectOutput("OnTrigger", "StormFog")

blendout1.ConnectOutput("OnTrigger", "RegFog")



local timer = SpawnEntityFromTable("logic_timer", { targetname = "timer_storm_lightning_strike", spawnflags = 0, LowerRandomBound = 1, StartDisabled = 1, UpperRandomBound = 4, UseRandomTime = 1 } )

timer.ValidateScriptScope()

EntityOutputs.AddOutput(timer, "OnTimer", "sound_thunder", "Playsound", "", 0.0, -1)

EntityOutputs.AddOutput(timer, "OnTimer", "relay_tonemap_flash", "Trigger", "", 0.3, -1)

local timer2 = SpawnEntityFromTable("logic_timer", { targetname = "timer_stormtime", spawnflags = 0, StartDisabled = 1, UseRandomTime = 0 } )

timer2.ValidateScriptScope()

EntityOutputs.AddOutput(timer2, "OnTimer", "relay_storm_blendout", "Trigger", "", 0.0, -1)

EntityOutputs.AddOutput(timer2, "OnTimer", "timer_stormtime", "Disable", "", 0.01, -1)



local ent = null;

if (ent = Entities.FindByName(ent, "orator"))

{

}

else

{

printl("creating orator")

local orator = SpawnEntityFromTable("func_orator", { targetname = "orator", spawnflags = 1, maxThenAnyDispatchDist = 0 } )

orator.ValidateScriptScope()

}



// --- Storm Frequency Timer ---

local storm_frequency_timer = SpawnEntityFromTable("logic_timer", {

    targetname = "timer_storm_frequency",

    spawnflags = 0,

    StartDisabled = 0,

    UseRandomTime = 1,

    LowerRandomBound = StormDifficultyStats.StormFrequencyMin,

    UpperRandomBound = StormDifficultyStats.StormFrequencyMax

})

storm_frequency_timer.ValidateScriptScope()

EntityOutputs.AddOutput(storm_frequency_timer, "OnTimer", "relay_storm_start", "Trigger", "", 0.0, -1)



// This query now *only* controls duration, values set from stats

local query2 = SpawnEntityFromTable("logic_director_query", { 

    targetname = "ldq_stormtime", 

    distribution = 0, 

    maxAngerRange = StormDifficultyStats.StormDurationMax,

    minAngerRange = StormDifficultyStats.StormDurationMin, 

    noise = 1 

} )

query2.ValidateScriptScope()

EntityOutputs.AddOutput(query2, "OutAnger", "timer_stormtime", "RefireTime", "", 0.0, -1)

EntityOutputs.AddOutput(query2, "OutAnger", "timer_stormtime", "ResetTimer", "", 0.01, -1)

EntityOutputs.AddOutput(query2, "OutAnger", "timer_stormtime", "Enable", "", 0.02, -1)



SpawnRain()

SpawnRain()

SpawnRain()

SpawnRain()

SpawnRain()

SpawnRain()

g_ModeScript.HasSpawnedRain <- 1

}



function OnGameEvent_player_transitioned( params )

{

EntFire("sound_mainrain", "Stopsound", "", 0, null)

EntFire("sound_mainrain", "ToggleSound", "", 0, null)



if(g_ModeScript.HasSpawnedRain != 1)

{

SpawnRain()

SpawnRain()

SpawnRain()

if(Settings.low_particles == 0)

{

SpawnRain()

SpawnRain()

SpawnRain()

}

g_ModeScript.HasSpawnedRain <- 1

}



}



function OnGameEvent_player_spawn( params )

{

SetSettings()

StoreSettings()

local player = GetPlayerFromUserID(params.userid)

if(player.IsSurvivor() && Director.GetMapName() != "c4m3_sugarmill_b" && Director.GetMapName() != "c4m4_milltown_b" && Director.GetMapName() != "c4m5_milltown_escape" && Director.GetMapName() != "c6m1_riverbank")

{

if(Settings.low_particles == 0)

{

local rain3 = SpawnEntityFromTable("info_particle_system", { effect_name = "Rain_01_fog", start_active = 1 } )

rain3.ValidateScriptScope()

NetProps.SetPropEntity(rain3, "moveparent", player)

rain3.SetOrigin(rain3.GetOrigin() + Vector(0, 0, 952))

}

}

}



function SpawnRain()

{

local tblKeyvalues =

{

targetname  =   "ChCh_Rain",

preciptype = 0,

rendercolor = "31 34 52",

renderamt = 0,

minSpeed = 25,

maxSpeed = 35,

origin = Vector(0, 0, 0),

};



local trigger = SpawnEntityFromTable( "func_precipitation", tblKeyvalues );

trigger.ValidateScriptScope()



DoEntFire( "!self", "AddOutput", "mins -30000 -30000 -30000", 0, null, trigger );

DoEntFire( "!self", "AddOutput", "maxs 30000 30000 30000", 0, null, trigger );

DoEntFire( "!self", "AddOutput", "solid 0", 0, null, trigger );

DoEntFire( "!self", "Alpha", "100", 0, null, trigger );



printl(trigger)

}



local newrules =

[

{

name = "ChCh_StormComin1Namvet", 

criteria = 

[

[ "concept", "_C4_BigStormHits01" ],

[ "who", "Namvet" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/NamVet/C6DLC3PRESTARTLASTGEN01.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  }  //Get ready, let's do this.

            {   scenename = "scenes/NamVet/Swears03.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  }  //

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}



{

name = "ChCh_StormComin1Teengirl", 

criteria = 

[

[ "concept", "_C4_BigStormHits01" ],

[ "who", "Teengirl" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/TeenGirl/Incoming18.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  } //Ohhh crap, get ready!

            {   scenename = "scenes/TeenGirl/Incoming23.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  } //Get ready!

            {   scenename = "scenes/TeenGirl/MiniFinaleGetReady01.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  } //Get ready!

            {   scenename = "scenes/TeenGirl/MiniFinaleGetReady02.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  } //Uh oh. Get ready!

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}



{

name = "ChCh_StormComin1Manager", 

criteria = 

[

[ "concept", "_C4_BigStormHits01" ],

[ "who", "Manager" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/Manager/C6DLC3OPENINGDOOR04.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  }  //Get ready, I don't have a good feeling about this.

            {   scenename = "scenes/Manager/C6DLC3OPENINGDOOR05.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  }  //Stay positive guys, we can handle this.

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}



{

name = "ChCh_StormComin1Biker", 

criteria = 

[

[ "concept", "_C4_BigStormHits01" ],

[ "who", "Biker" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/Biker/Incoming05.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  }  //Get ready ladies!

            {   scenename = "scenes/Biker/Incoming07.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  }  //This is gonna be good.

            {   scenename = "scenes/Biker/Incoming08.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  }  //Shit, Get ready!

            {   scenename = "scenes/Biker/MiniFinaleGetReady01.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  } //Get ready!

            {   scenename = "scenes/Biker/MiniFinaleGetReady02.vcd", followup = RThen( "any",  "ChCh_StormComin2", {additionalcontext="null"}, 0.04 )  } //Bring it on!

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}



{

name = "ChCh_StormComin2Namvet", 

criteria = 

[

[ "concept", "ChCh_StormComin2" ],

[ "who", "Namvet" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/NamVet/C6DLC3JUMPINGOFFBRIDGE05.vcd",   }  //Remember: Stay together! No matter what!

            {   scenename = "scenes/NamVet/C6DLC3JUMPINGOFFBRIDGE14.vcd",   }  //No matter what happens: stay together.

            {   scenename = "scenes/NamVet/StayTogether02.vcd",   }  //Come on - we got to stay together.

            {   scenename = "scenes/NamVet/StayTogether03.vcd",   }  //Keep together, people.

            {   scenename = "scenes/NamVet/StayTogether07.vcd",   }  //Stay close.

            {   scenename = "scenes/NamVet/StayTogether08.vcd",   }  //Don't get split up.

            {   scenename = "scenes/NamVet/StayTogether11.vcd",   }  //We've got to stay together.

            {   scenename = "scenes/NamVet/Incoming01.vcd",   } //Here they come!

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}



{

name = "ChCh_StormComin2Teengirl", 

criteria = 

[

[ "concept", "ChCh_StormComin2" ],

[ "who", "Teengirl" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/TeenGirl/StayTogether05.vcd",   }  //Stick together!

            {   scenename = "scenes/TeenGirl/StayTogether08.vcd",   }  //Stay together!

            {   scenename = "scenes/TeenGirl/StayTogether11.vcd",   }  //We need to stick together

            {   scenename = "scenes/TeenGirl/Incoming04.vcd",   }  //They're coming!

            {   scenename = "scenes/TeenGirl/Incoming05.vcd",   }  //Here they come!

            {   scenename = "scenes/TeenGirl/Incoming18.vcd",   }  //Ohhh crap, get ready!

            {   scenename = "scenes/TeenGirl/Incoming21.vcd",   }  //Here they come, boys!

            {   scenename = "scenes/TeenGirl/Incoming24.vcd",   }  //Get ready, here they come!

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}



{

name = "ChCh_StormComin2Manager", 

criteria = 

[

[ "concept", "ChCh_StormComin2" ],

[ "who", "Manager" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/Manager/StayTogether03.vcd",   }  //Keep together!

            {   scenename = "scenes/Manager/StayTogether05.vcd",   }  //We've got to stick together.

            {   scenename = "scenes/Manager/StayTogether06.vcd",   }  //Nobody run off.

            {   scenename = "scenes/Manager/Incoming01.vcd",   }  //Here they come!

            {   scenename = "scenes/Manager/Incoming02.vcd",   }  //They're comin'!

            {   scenename = "scenes/Manager/Incoming04.vcd",   } //Oh shit, here they come!

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}



{

name = "ChCh_StormComin2Biker", 

criteria = 

[

[ "concept", "ChCh_StormComin2" ],

[ "who", "Biker" ],

[ "Coughing", 0 ],

            [ "Incapacitated", 0 ],

],

responses = 

[

            {   scenename = "scenes/Biker/StayTogether02.vcd",   }  //We gotta stay together.

            {   scenename = "scenes/Biker/StayTogether06.vcd",   }  //Don't nobody wander off.

            {   scenename = "scenes/Biker/StayTogether07.vcd",   }  //Stay close.

            {   scenename = "scenes/Biker/StayTogether08.vcd",   }  //Don't get split up!

            {   scenename = "scenes/Biker/StayTogether11.vcd",   }  //Don't stray!

            {   scenename = "scenes/Biker/StayTogether12.vcd",   }  //Keep together!

            {   scenename = "scenes/Biker/Incoming01.vcd",   }  //Here they come!

            {   scenename = "scenes/Biker/Incoming02.vcd",   }  //Holy shit, here they come!

            {   scenename = "scenes/Biker/Incoming03.vcd",   }  //They're coming!

            {   scenename = "scenes/Biker/Incoming07.vcd",   }  //This is gonna be good.

],

group_params = g_rr.RGroupParams({ permitrepeats = true, sequential = false, norepeat = false, /*matchonce = false*/ })

}

]

g_rr.rr_ProcessRules( newrules );