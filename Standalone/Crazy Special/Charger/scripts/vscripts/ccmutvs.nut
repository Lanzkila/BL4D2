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
//									    ccmutvs.nut										//
//							       Normal Versus Version					  		    //
//																						//
//****************************************************************************************


// Some Cvars
// ----------------------------------------------------------------------------------------------------------------------------

function OnGameEvent_round_start_post_nav( params )
{
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_max_prop_force", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_duration", 100)
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_limit", 4)
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_health", 400);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_speed", 600);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_start_speed", 500);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_pound_dmg", 10);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_allow_shove", 1);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_interval", 15);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_impact_radius", 150);
	// KIRIN NO-CVAR: Convars.SetValue("z_versus_charger_limit", 1);
}

MutationOptions <-
{
	MaxSpecials  = 5
	ChargerLimit = 5
}

DirectorOptions <-
{
	ActiveChallenge = 1

	PreferredSpecialDirection = SPAWN_BEHIND_SURVIVORS
	BehindSurvivorsSpawnDistance = 2000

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

