	  //                    ________________________________                      //
	  //====================                                ======================//
	  //====================  || CRAZY CHARGERS BY CORØNA ||======================//
	  //====================________________________________======================//
	  //                                                                          //
	  //         /$$$$$$   /$$$$$$  /$$$$$$$   /$$$$$$  /$$   /$$  /$$$$$$        //
	  //        /$$__  $$ /$$__  $$| $$__  $$ /$$__  $$| $$$ | $$ /$$__  $$       //
	  //       | $$  \__/| $$  \ $$| $$  \ $$| $$$$\ $$| $$$$| $$| $$  \ $$       //
	  //       | $$      | $$  | $$| $$$$$$$/| $$  $$$$| $$ $$ $$| $$$$$$$$       //
	  //       | $$      | $$  | $$| $$__  $$| $$  | $$| $$  $$$$| $$__  $$       //
	  //       | $$    $$| $$  | $$| $$  \ $$| $$  | $$| $$\  $$$| $$  | $$       //
	  //       |  $$$$$$/|  $$$$$$/| $$  | $$|  $$$$$$/| $$ \  $$| $$  | $$       //
	  //        \______/  \______/ |__/  |__/ \______/ |__/  \__/|__/  |__/       //
	  //                    ________________________________                      //
	  //                    								                      //
//****************************************************************************************
//																						//
//										  ccmut.nut										//
//									   INSANE Version								   	//
//																						//
//****************************************************************************************

// Auto Bhop baby ;)
// ----------------------------------------------------------------------------------------------------------------------------
IncludeScript("auto_bunnyhop", getroottable());

// Set charger base attributes in relation to the current difficulty
// ----------------------------------------------------------------------------------------------------------------------------
function ChargerDifficultyStats( difficulty )
{ 
	local health = 0;
	local speed = 0;
	local force = 0;
	local dmg = 0;
	local chcooldown = 12;
	local limit = 1; 
	local delay = 10; 
	switch(difficulty){
		case "easy" :
			chcooldown = 20;
			speed = 1000;
			force = 900;
			dmg = 10;
			limit = 8;
			delay = 30;
			health = 40;	break
		case "normal" :
			force = 1000;
			dmg = 15;
			limit = 20;
			delay = 25;
			speed = 2000;
			health = 40;	break
		case "hard" :
			chcooldown = 8;
			force = 1200;
			dmg = 20;
			limit = 30;
			delay = 20;
			speed = 3000;
			health = 60;	break
		case "impossible" :
			chcooldown = 5;
			force = 2000;
			dmg = 30;
			limit = 60;
			delay = 12;
			speed = 4000;
			health = 80;	break
	}
	local dmgch = dmg*0.5
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_health", health);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_speed", speed);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_start_speed", speed);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_pound_dmg", dmg);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_damage", dmgch);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_interval", chcooldown);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_limit", limit);
	// KIRIN NO-CVAR: Convars.SetValue("z_director_special_spawn_delay", delay);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_respawn_interval", delay);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_battlefield_respawn_interval", delay);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_force", force);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_min_force", force);
	
	if ( SessionState.MapName == "c1m1_hotel" )
	{
		// KIRIN NO-CVAR: Convars.SetValue("z_charger_limit", limit/2);
	}
}

// Some Cvars and check game difficulty
// ----------------------------------------------------------------------------------------------------------------------------

function OnGameEvent_round_start_post_nav( params )
{
	ChargerDifficultyStats( Convars.GetStr( "z_difficulty" ).tolower() );
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_allow_shove", 1);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_max_prop_force", 10)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_duration", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_coop_max_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_coop_min_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", 0.4)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_interval", 0.2)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_stun_duration", 0.1)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_impact_radius", 10);
	// KIRIN NO-CVAR: Convars.SetValue("sv_airaccelerate", 9999999)  //Infinite Strafe ❤ (If you want to remove/edit this, you must edit the mutation file in modes\ccmut.txt)
}

function OnGameEvent_difficulty_changed( params )
{
	ChargerDifficultyStats( params["strDifficulty"].tolower() );
}


MutationOptions <-
{
	CommonLimit = 0 // Maximum number of common zombies alive in the world at the same time
	MegaMobSize = 0 // Total number of common zombies in a mob. (never more than CommonLimit at one time)
	cm_ShouldHurry = 1
	RelaxMinInterval = 0.20
	RelaxMaxInterval = 0.30
	cm_SpecialRespawnInterval = 0.05
	SpecialInitialSpawnDelayMin = 0.05
	SpecialInitialSpawnDelayMax = 0.10
	MaxSpecials  = 60
	TankLimit    = 1
	WitchLimit   = 0
	BoomerLimit  = 0
	HunterLimit  = 0
	JockeyLimit  = 0
	SpitterLimit = 0
	SmokerLimit  = 0
	cm_CommonLimit = 0
	SurvivorMaxIncapacitatedCount = 5
}

DirectorOptions <-
{
	ActiveChallenge = 1

	PreferredSpecialDirection = SPAWN_BEHIND_SURVIVORS
	BehindSurvivorsSpawnDistance = 200
	
	weaponsToConvert =
	{
		weapon_hunting_rifle = "weapon_autoshotgun_spawn"
		weapon_rifle_desert = "weapon_shotgun_spas_spawn"
		weapon_sniper_military = "weapon_autoshotgun_spawn"		
		weapon_sniper_scout = "weapon_shotgun_spas_spawn"
		weapon_sniper_awp = "weapon_rifle_m60_spawn"	
		weapon_vomitjar =	"weapon_molotov_spawn"
		weapon_pain_pills = "weapon_adrenaline_spawn"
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

GetParam <- function (paramName, params)
	{
		if (!params || !paramName || !(paramName in params))
			return null;
		return params[paramName];
	}

GetParamPlayer <- function (paramName, params)
	{
		local userid = GetParam(paramName, params);
		if (userid == null)
			return null;
		
		return g_MapScript.GetPlayerFromUserID(userid);
	}

// When charger starts charging
// ----------------------------------------------------------------------------------------------------------------------------
OnGameEvent_charger_charge_start <- function (params)
{
	local player = GetParamPlayer("userid", params);
	local flags = NetProps.GetPropInt(player, "m_fFlags");
	NetProps.SetPropInt(player, "m_fFlags", flags & ~(1 << 5));				 // Unlock player's view while charging [🖤 Thanks to ᴿᴱᴻᴱ™]
	local wep = NetProps.GetPropEntity(player, "m_hActiveWeapon");
	if(wep != null)
		NetProps.SetPropFloat(wep, "m_flNextSecondaryAttack", Time() + 999.9);
//Will disable charger's resistance while charging
  local charg = GetPlayerFromUserID(params.userid)
  if(IsPlayerABot(charg))
  {
  charg.SetHealth(charg.GetHealth() / 3)
  }
}

// When charger stops charging
// ----------------------------------------------------------------------------------------------------------------------------
OnGameEvent_charger_charge_end <- function (params)
{
	local player = GetParamPlayer("userid", params);
	
	local wep = NetProps.GetPropEntity(player, "m_hActiveWeapon");
	if(wep != null)
		NetProps.SetPropFloat(wep, "m_flNextSecondaryAttack", Time() + 1.0);
		
  local charg = GetPlayerFromUserID(params.userid)
  if(IsPlayerABot(charg))
  {
  if(charg.GetHealth() != 0)
  {
  charg.SetHealth(charg.GetHealth() * 3)
  }
  }
}