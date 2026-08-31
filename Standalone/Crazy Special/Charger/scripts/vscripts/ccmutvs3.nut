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
//									   ccmutvs3.nut										//
//							    Chaotic Chargers Version					  		    //
//																						//
//****************************************************************************************

IncludeScript("shovsurv", getroottable()); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=3304692950
IncludeScript("double_jump3", getroottable()); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=3279522316
IncludeScript("fallrework", getroottable()); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=3581069764
IncludeScript("survivor_hp_regen_hextomax"); //Credits: https://steamcommunity.com/sharedfiles/filedetails/?id=2927609624

// Some Cvars
// ----------------------------------------------------------------------------------------------------------------------------

function OnGameEvent_round_start_post_nav( params )
{
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_max_prop_force", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_duration", 80)
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_limit", 4)
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_health", 380);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_speed", 1000);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_start_speed", 60);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_pound_dmg", 15);
	// KIRIN NO-CVAR: Convars.SetValue("z_charger_allow_shove", 1);
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_interval", 15);
	// KIRIN NO-CVAR: Convars.SetValue("z_versus_charger_limit", 4);
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_vs_max_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_vs_min_penalty", 9999)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_max_force", 2200)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_min_force", 400)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", 0.4)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_interval", 0.2)
	// KIRIN NO-CVAR: Convars.SetValue("z_gun_stun_duration", 0.1)
	// KIRIN NO-CVAR: Convars.SetValue("z_charge_impact_radius", 80);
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
	ChargerLimit = 5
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
		return 6;
	}
	
	weaponsToConvert =
	{

		ammo = "upgrade_laser_sight"
		weapon_defibrillator = "weapon_first_aid_kit_spawn"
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

g_CarriedVictims <- {}
g_CarryingChargers <- {}
g_ChargerPushCooldown <- {}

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
            
            local behindPos = chargerPos - forward * 70;
            
            local traceTable =
            {
                start = behindPos,
                end = behindPos - Vector(0,0,100),
                ignore = charger
            }
            TraceLine(traceTable);

            if (traceTable.hit && traceTable.pos != Vector(0,0,0))
            {
                local fire = SpawnEntityFromTable("env_fire", {
                    health = 1,
                    firesize = 50,
                    fireattack = 5,
                    firetype = 0,
                    spawnflags = 8 | 16, //no smoke no glow
                    origin = traceTable.pos
                });
                
                if (fire != null)
                {
                    DoEntFire("!self", "StartFire", "", 0.0, fire, fire);
                    DoEntFire("!self", "Kill", "", 3.0, fire, fire);
                }
            }
            
            DoEntFire("!self", "RunScriptCode", "FireTrailThink()", delay, null, logic);
        }
        else
        {
            //clean up if charger is no longer valid or not carrying
            logic.Kill();
        }
    }
    
    DoEntFire("!self", "RunScriptCode", "FireTrailThink()", delay, null, logic);
    return logic;
}

// When charger starts charging
// ----------------------------------------------------------------------------------------------------------------------------
OnGameEvent_charger_charge_start <- function (params)
{
	local player = GetParamPlayer("userid", params);
	local flags = NetProps.GetPropInt(player, "m_fFlags");
	NetProps.SetPropInt(player, "m_fFlags", flags & ~(1));				 // Unlock player's view while charging [🖤 Thanks to ᴿᴱᴻᴱ™]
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

function OnGameEvent_charger_carry_start(params)
{
    if("victim" in params && "userid" in params)
    {
        if(params.victim && params.userid)
        {
            local victim = GetPlayerFromUserID(params.victim)
            local charger = GetPlayerFromUserID(params.userid)
            
            victim.TakeDamage(10, 0, charger)
            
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
                        victim.TakeDamage(2, 0, charger)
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

    local charger = GetPlayerFromUserID(params.userid);
    if (charger && charger.IsValid())
    {
        local timer = CreateFireTimer(charger, 0.05);
        g_CarryingChargers[params.userid] <- timer;
    }
}

function OnGameEvent_charger_pummel_start(params)
{
    StopCarryDamage(params.userid)
}

function OnGameEvent_charger_killed(params)
{
    StopCarryDamage(params.userid)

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

function OnGameEvent_charger_carry_end(params)
{
    StopCarryDamage(params.userid)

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

function OnGameEvent_round_end(params)
{
    foreach(idx, logic in g_CarriedVictims)
    {
        if(logic.IsValid())
        {
            logic.Kill()
        }
    }
    g_CarriedVictims.clear()

    foreach(userid, timer in g_CarryingChargers)
    {
        if (timer != null && timer.IsValid())
        {
            timer.Kill();
        }
    }
    g_CarryingChargers.clear();
    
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

// Charger secondary attack push
// ----------------------------------------------------------------------------------------------------------------------------
OnGameEvent_player_hurt <- function (params)
{
    local victim = GetParamPlayer("userid", params);
    local attacker = GetParamPlayer("attacker", params);
    
    if (attacker && victim && attacker.IsValid() && victim.IsValid() && attacker.GetZombieType() == 6)
    {
        // PREVENT PUSH WHILE CARRYING A SURVIVOR
        if (NetProps.GetPropEntity(attacker, "m_carryVictim") != null)
            return;
            
        // PREVENT RAPID REPEAT PUSHES WITH COOLDOWN
        local chargerID = attacker.GetEntityIndex();
        if (chargerID in g_ChargerPushCooldown && g_ChargerPushCooldown[chargerID] > Time())
            return;
            
        local weapon = NetProps.GetPropEntity(attacker, "m_hActiveWeapon");
        
        // Reduce damage for incapacitated survivors (1/3 of normal damage)
        if (victim.IsIncapacitated())
        {
            local damage = GetParam("dmg_health", params).tointeger();
            local reducedDamage = damage / 3;
            
            if (damage > reducedDamage)
            {
                victim.SetHealth(victim.GetHealth() + (damage - reducedDamage));
            }
        }
        
        if (weapon && weapon.IsValid() && NetProps.GetPropFloat(weapon, "m_flNextSecondaryAttack") > Time())
        {
            // Set cooldown to prevent rapid repeat pushes (1 second cooldown)
            g_ChargerPushCooldown[chargerID] <- Time() + 1.0;
            
            local eyeAngles = attacker.EyeAngles();
            local forward = eyeAngles.Forward();
            
            local horizontalForce = 500.0;
            local verticalForce = 300.0;
            
            if (victim.IsIncapacitated())
            {
                horizontalForce = 400.0;
                verticalForce = 450.0;
            }
            
            local pushVector = Vector(forward.x * horizontalForce, forward.y * horizontalForce, verticalForce);
            
            local currentVel = victim.GetVelocity();
            local newVel = currentVel + pushVector;
            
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