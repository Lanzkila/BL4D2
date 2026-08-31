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
//									   ccmutch.nut										//
//							    Chaotic Chargers Version					  		    //
//																						//
//****************************************************************************************

IncludeScript("shovsurv", getroottable()); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=3304692950
IncludeScript("double_jump3", getroottable()); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=3279522316
IncludeScript("fallrework", getroottable()); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=3581069764
IncludeScript("survivor_hp_regen_hextomax"); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=2927609624

// Global variables for charger stats
g_health <- 380;
g_speed <- 1000;
g_force <- 2200;
g_dmg <- 15;
g_chcooldown <- 15;
g_limit <- 4;
g_delay <- 10;

// Set charger base attributes in relation to the current difficulty
// ----------------------------------------------------------------------------------------------------------------------------
function ChargerDifficultyStats( difficulty )
{
	switch(difficulty)
	{
		case "easy":
			g_health = 300;
			g_speed = 800;
			g_force = 1800;
			g_dmg = 10;
			g_chcooldown = 30;
            g_delay = 10;
			g_limit = 5;
			break;
		case "normal":
			g_health = 320;
			g_speed = 1000;
			g_force = 2200;
			g_dmg = 15;
			g_chcooldown = 25;
            g_delay = 8;
			g_limit = 7;
			break;
		case "hard":
			g_health = 360;
			g_speed = 1100;
			g_force = 2500;
			g_dmg = 20;
			g_chcooldown = 20;
            g_delay = 6;
			g_limit = 10;
			break;
		case "impossible":
			g_health = 400;
			g_speed = 1200;
			g_force = 2800;
			g_dmg = 25;
			g_chcooldown = 10;
            g_delay = 4;
			g_limit = 12;
			break;
	}

	// KIRIN NO-CVAR: Convars.SetValue("z_charger_max_prop_force", 9999);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_duration", 8);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_limit", g_limit);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_health", g_health);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_speed", g_speed);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_start_speed", 10);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_pound_dmg", g_dmg);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_allow_shove", 1);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_interval", g_chcooldown);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_force", g_force);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_min_force", 400);
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", 0.4);
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_interval", 0.2);
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_stun_duration", 0.1);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_impact_radius", 80);
	// KIRIN NO-CVAR: Convars.SetValue("z_director_special_spawn_delay", g_delay);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_respawn_interval", g_delay);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_battlefield_respawn_interval", g_delay);
}

function OnGameEvent_round_start_post_nav( params )
{
	ChargerDifficultyStats( Convars.GetStr( "z_difficulty" ).tolower() );
}

function OnGameEvent_difficulty_changed( params )
{
	ChargerDifficultyStats( params["strDifficulty"].tolower() );
}

MutationOptions <-
{
	CommonLimit = 0
	MegaMobSize = 0
	WanderingZombieDensityModifier = 0
	MaxSpecials  = 5
	TankLimit    = 1
	WitchLimit   = 0
	BoomerLimit  = 0
	HunterLimit  = 0
	JockeyLimit  = 0
	SpitterLimit = 0
	SmokerLimit  = 0
	cm_CommonLimit = 0
	SurvivorMaxIncapacitatedCount = 3
}

DirectorOptions <-
{
	ActiveChallenge = 1

	PreferredSpecialDirection = SPAWN_BEHIND_SURVIVORS
	BehindSurvivorsSpawnDistance = 2000

	function ConvertZombieClass( iClass )
	{
		return 6; // Force all specials to be Chargers
	}
	
	weaponsToConvert =
	{
		ammo = "upgrade_laser_sight"
		weapon_defibrillator = "weapon_first_aid_kit_spawn"
        weapon_vomitjar = "weapon_adrenaline_spawn"
        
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

// Global tables for tracking
g_CarriedVictims <- {}
g_CarryingChargers <- {}
// New table to track charger push cooldowns
g_ChargerPushCooldown <- {}

// Timer function for fire trail
function CreateFireTimer(charger, delay)
{
    local logic = SpawnEntityFromTable("logic_script", {targetname = "fire_timer_" + charger.GetEntityIndex()});
    logic.ValidateScriptScope();
    local scope = logic.GetScriptScope();
    
    scope.charger <- charger;
    scope.delay <- delay;
    
    scope.FireTrailThink <- function()
    {
        if (charger.IsValid() && NetProps.GetPropEntity(charger, "m_carryVictim") != null)
        {
            local chargerPos = charger.GetOrigin();
            local chargerAngles = charger.EyeAngles();
            local forward = chargerAngles.Forward();
            
            // Calculate position behind charger
            local behindPos = chargerPos - forward * 70;
            
            // Trace down to find ground position
            local traceTable =
            {
                start = behindPos,
                end = behindPos - Vector(0,0,100),
                ignore = charger
            }
            TraceLine(traceTable);

            if (traceTable.hit && traceTable.pos != Vector(0,0,0))
            {
                // Create fire using SpawnEntityFromTable
                local fire = SpawnEntityFromTable("env_fire", {
                    health = 1,
                    firesize = 50,
                    fireattack = 5,
                    firetype = 0,
                    spawnflags = 8 | 16, // No smoke, no glow
                    origin = traceTable.pos
                });
                
                if (fire != null)
                {
                    DoEntFire("!self", "StartFire", "", 0.0, fire, fire);
                    DoEntFire("!self", "Kill", "", 3.0, fire, fire);
                }
            }
            
            // Continue the timer
            DoEntFire("!self", "RunScriptCode", "FireTrailThink()", delay, null, logic);
        }
        else
        {
            // Clean up if charger is no longer valid or not carrying
            logic.Kill();
        }
    }
    
    // Start the timer
    DoEntFire("!self", "RunScriptCode", "FireTrailThink()", delay, null, logic);
    return logic;
}

// When charger starts charging
// ----------------------------------------------------------------------------------------------------------------------------
OnGameEvent_charger_charge_start <- function (params)
{
	local player = GetParamPlayer("userid", params);
	local flags = NetProps.GetPropInt(player, "m_fFlags");
	NetProps.SetPropInt(player, "m_fFlags", flags & ~(1)); // Unlock player's view while charging [🖤 Thanks to ᴿᴱᴻᴱ™]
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

// When charger grabs a survivor
function OnGameEvent_charger_carry_start(params)
{
    // Apply continuous damage while carrying
    if("victim" in params && "userid" in params)
    {
        if(params.victim && params.userid)
        {
            local victim = GetPlayerFromUserID(params.victim)
            local charger = GetPlayerFromUserID(params.userid)
            
            // Apply initial damage
            victim.TakeDamage(g_dmg / 3, 0, charger)
            
            // Start damage timer for carried victim
            if(!(victim.GetEntityIndex() in g_CarriedVictims))
            {
                local logic = SpawnEntityFromTable("logic_script", {targetname = "carry_damage_timer_" + victim.GetEntityIndex()})
                logic.ValidateScriptScope()
                local scope = logic.GetScriptScope()
                scope.victim <- victim
                scope.charger <- charger
                scope.damageFunction <- function()
                {
                    if (victim.IsValid() && charger.IsValid() && 
                        NetProps.GetPropEntity(charger, "m_carryVictim") == victim)
                    {
                        victim.TakeDamage(5, 0, charger)
                        DoEntFire("!self", "RunScriptCode", "damageFunction()", 1.0, null, logic)
                    }
                    else
                    {
                        logic.Kill()
                    }
                }
                DoEntFire("!self", "RunScriptCode", "damageFunction()", 1.0, null, logic)
                g_CarriedVictims[victim.GetEntityIndex()] <- logic
            }
        }
    }

    // Start fire trail
    local charger = GetPlayerFromUserID(params.userid);
    if (charger && charger.IsValid())
    {
        local timer = CreateFireTimer(charger, 0.05);
        g_CarryingChargers[params.userid] <- timer;
    }
}

// When charger starts pummeling
function OnGameEvent_charger_pummel_start(params)
{
    StopCarryDamage(params.userid)
}

// When charger is killed
function OnGameEvent_charger_killed(params)
{
    StopCarryDamage(params.userid)

    // Fire trail cleanup
    local userid = params.userid;
    if (userid in g_CarryingChargers)
    {
        local timer = g_CarryingChargers[userid];
        if (timer != null && timer.IsValid())
        {
            timer.Kill();
        }
        delete g_CarryingChargers[userid];
    }
    
    // Clean up push cooldown
	local charger = GetPlayerFromUserID(params.userid);
	if (charger && charger.IsValid())
	{
		local chargerID = charger.GetEntityIndex();
		if (chargerID in g_ChargerPushCooldown)
		{
			delete g_ChargerPushCooldown[chargerID];
		}
	}
}

// When charger releases victim
function OnGameEvent_charger_carry_end(params)
{
    StopCarryDamage(params.userid)

    // Fire trail cleanup
    local userid = params.userid;
    if (userid in g_CarryingChargers)
    {
        local timer = g_CarryingChargers[userid];
        if (timer != null && timer.IsValid())
        {
            timer.Kill();
        }
        delete g_CarryingChargers[userid];
    }
}

// Cleanup function for carry damage
function StopCarryDamage(chargerUserID)
{
    local charger = GetPlayerFromUserID(chargerUserID)
    if(charger && charger.IsValid())
    {
        local victim = NetProps.GetPropEntity(charger, "m_carryVictim")
        if(victim && victim.GetEntityIndex() in g_CarriedVictims)
        {
            local logic = g_CarriedVictims[victim.GetEntityIndex()]
            if(logic.IsValid())
            {
                logic.Kill()
            }
            delete g_CarriedVictims[victim.GetEntityIndex()]
        }
    }
}

// Cleanup on round end
function OnGameEvent_round_end(params)
{
    // Damage timer cleanup
    foreach(idx, logic in g_CarriedVictims)
    {
        if(logic.IsValid())
        {
            logic.Kill()
        }
    }
    g_CarriedVictims.clear()

    // Fire trail cleanup
    foreach(userid, timer in g_CarryingChargers)
    {
        if (timer != null && timer.IsValid())
        {
            timer.Kill();
        }
    }
    g_CarryingChargers.clear();
    
    // Clean up push cooldowns
    g_ChargerPushCooldown.clear();
}

function OnGameEvent_player_shoved(params)
{
    local charger = GetPlayerFromUserID(params.userid)
    local player = GetPlayerFromUserID(params.attacker)
    if(charger && charger.IsValid() && charger.GetZombieType() == 6)
    {
        charger.Stagger(charger.GetOrigin())
    }
}

// Function for charger secondary attack push
// ----------------------------------------------------------------------------------------------------------------------------
OnGameEvent_player_hurt <- function (params)
{
    local victim = GetParamPlayer("userid", params);
    local attacker = GetParamPlayer("attacker", params);
    
    if (attacker && victim && attacker.IsValid() && victim.IsValid() && attacker.GetZombieType() == 6) // Is a Charger
    {
        // Prevent push while carrying a survivor
        if (NetProps.GetPropEntity(attacker, "m_carryVictim") != null)
            return;
            
        // Prevent rapid repeat pushes with cooldown
        local chargerID = attacker.GetEntityIndex();
        if (chargerID in g_ChargerPushCooldown && g_ChargerPushCooldown[chargerID] > Time())
            return;
            
        local weapon = NetProps.GetPropEntity(attacker, "m_hActiveWeapon");
        
        // Reduce damage for incapacitated survivors
        if (victim.IsIncapacitated())
        {
            local damage = GetParam("dmg_health", params).tointeger();
            local reducedDamage = damage / 3;
            
            // Heal back the difference to simulate reduced damage
            if (damage > reducedDamage)
            {
                victim.SetHealth(victim.GetHealth() + (damage - reducedDamage));
            }
        }
        
        // Secondary attack push mechanic
        if (weapon && weapon.IsValid() && NetProps.GetPropFloat(weapon, "m_flNextSecondaryAttack") > Time())
        {
            // Set cooldown to prevent rapid repeat pushes
            g_ChargerPushCooldown[chargerID] <- Time() + 1.0;
            
            local eyeAngles = attacker.EyeAngles();
            local forward = eyeAngles.Forward();
            
            // Calculate push force based on victim state
            local horizontalForce = 400.0 + (g_force * 0.1);
            local verticalForce = 300.0 + (g_force * 0.1);
            
            if (victim.IsIncapacitated())
            {
                horizontalForce = 300.0 + (g_force * 0.1);
                verticalForce = 350.0 + (g_force * 0.1);
            }
            
            local pushVector = Vector(forward.x * horizontalForce, forward.y * horizontalForce, verticalForce);
            
            // Apply velocity impulse
            local currentVel = victim.GetVelocity();
            local newVel = currentVel + pushVector;
            
            // Clamp vertical velocity to prevent engine errors
            local maxFallVelocity = 2000.0;
            local minFallVelocity = -2000.0;
            
            if (newVel.z > maxFallVelocity)
                newVel.z = maxFallVelocity;
            else if (newVel.z < minFallVelocity)
                newVel.z = minFallVelocity;
            
            victim.SetVelocity(newVel);
        }
    }
}

__CollectEventCallbacks(null, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);