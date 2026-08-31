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
//									   ccmutvs2.nut										//
//							   Only Chargers Versus Version					  		    //
//																						//
//****************************************************************************************


// Some Cvars
// ----------------------------------------------------------------------------------------------------------------------------

function OnGameEvent_round_start_post_nav( params )
{
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_max_prop_force", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_duration", 100)
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_limit", 4)
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_health", 300);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_speed", 700);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_start_speed", 600);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_pound_dmg", 15);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_allow_shove", 1);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_interval", 10);
	// KIRIN NO-CVAR: Convars.SetValue("z_versus_charger_limit", 4);
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_vs_max_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_vs_min_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_force", 900)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_min_force", 900)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", 0.4)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_interval", 0.2)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_stun_duration", 0.1)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_impact_radius", 80);
}

MutationOptions <-
{
	CommonLimit = 0 // Maximum number of common zombies alive in the world at the same time
	MegaMobSize = 0 // Total number of common zombies in a mob. (never more than CommonLimit at one time)
	WanderingZombieDensityModifier = 0 // lets get rid of the wandering zombies
	MaxSpecials  = 5
	TankLimit    = 1
	WitchLimit   = 0
	BoomerLimit  = 0
	ChargerLimit = 5
	HunterLimit  = 0
	JockeyLimit  = 0
	SpitterLimit = 0
	SmokerLimit  = 0
	cm_CommonLimit = 0
}

DirectorOptions <-
{
	ActiveChallenge = 1

	PreferredSpecialDirection = SPAWN_BEHIND_SURVIVORS
	BehindSurvivorsSpawnDistance = 2000

	function ConvertZombieClass( iClass )
	{
		return 6;
	}

	weaponsToConvert =
	{
        weapon_vomitjar = "weapon_adrenaline_spawn"
        weapon_autoshotgun = "weapon_pumpshotgun_spawn"
        weapon_shotgun_spas = "weapon_shotgun_chrome_spawn"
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
}

// When charger stops charging
// ----------------------------------------------------------------------------------------------------------------------------
OnGameEvent_charger_charge_end <- function (params)
{
	local player = GetParamPlayer("userid", params);
	
	local wep = NetProps.GetPropEntity(player, "m_hActiveWeapon");
	if(wep != null)
		NetProps.SetPropFloat(wep, "m_flNextSecondaryAttack", Time() + 1.0);
}

