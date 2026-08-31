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
//										ccharger.nut									//
//									   Normal Version								   	//
//																						//
//****************************************************************************************



// Set charger base attributes in relation to the current difficulty
// ----------------------------------------------------------------------------------------------------------------------------
function ChargerDifficultyStats( difficulty )
{ 
	local health = 0;
	local speed = 0;
	local force = 0;
	local dmg = 0;
	local ashove = 1;
	local chcooldown = 12;
	local chradius = 120; 
	switch(difficulty){
		case "easy" :
			chradius = 100;
			chcooldown = 18;
			force = 800;
			speed = 500;
			dmg = 5;
			health = 400;	break
		case "normal" :
			force = 900;
			dmg = 10;
			speed = 800;
			health = 600;	break
		case "hard" :
			chradius = 150;
			chcooldown = 8;
			force = 1000;
			dmg = 15;
			speed = 1000;
			health = 800;	break
		case "impossible" :
			chradius = 300;
			chcooldown = 5;
			ashove = 0;
			force = 1500;
			dmg = 20;
			speed = 2000;
			health = 1200;	break
	}
	
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_health", health);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_speed", speed);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_start_speed", speed);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_pound_dmg", dmg);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_allow_shove", ashove);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_interval", chcooldown);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_impact_radius", chradius);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_force", force);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_min_force", force);
	
}

// Some Cvars and check game difficulty
// ----------------------------------------------------------------------------------------------------------------------------

function OnGameEvent_round_start_post_nav( params )
{
	ChargerDifficultyStats( Convars.GetStr( "z_difficulty" ).tolower() );
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_max_prop_force", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_duration", 100)
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_limit", 6)
}

function OnGameEvent_difficulty_changed( params )
{
	ChargerDifficultyStats( params["strDifficulty"].tolower() );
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

