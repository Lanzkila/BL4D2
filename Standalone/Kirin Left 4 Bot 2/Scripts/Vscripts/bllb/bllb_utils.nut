//-----------------------------------------------------------//
//                                                           //
//             Borderlands Loot Beams By ReneTM              //
//                                                           //
//-----------------------------------------------------------//




// Validates scriptscope of the passed entity and returns the scope
// ----------------------------------------------------------------------------------------------------------------------------

function GetValidatedScriptScope(ent){
	ent.ValidateScriptScope()
	return ent.GetScriptScope()
}




// Generates instances of survivors
// ----------------------------------------------------------------------------------------------------------------------------

function SurvivorGenerator(){
	local ent = null
	while(ent = Entities.FindByClassname(ent, "player")){
		if(ent.GetZombieType() == 9){
			yield ent
		}
	}
}



// Sets the position of the beam itself and its target
// ----------------------------------------------------------------------------------------------------------------------------

function SetBeamPos(beam,pos){
	local scope = GetValidatedScriptScope(beam)
	beam.SetOrigin(pos)
	NetProps.SetPropVector(beam, "m_vecEndPos", pos + Vector(0,0,64))
	scope["target"].SetOrigin(pos + Vector(0,0,64))
}




// Creates a logic_timer which calls our think function
// ----------------------------------------------------------------------------------------------------------------------------

function createThinkTimer(){
	local timer = null
	while (timer = Entities.FindByName(null, "thinkTimer")){
		timer.Kill()
	}
	timer = SpawnEntityFromTable("logic_timer", { targetname = "thinkTimer", RefireTime = 0.01 })
	timer.ValidateScriptScope()
	timer.GetScriptScope()["scope"] <- this

	timer.GetScriptScope()["func"] <- function (){
		scope.Think()
	}
	timer.ConnectOutput("OnTimer", "func")
	EntFire("!self", "Enable", null, 0, timer)
}




// Checks if a weapon got a current owner
// ----------------------------------------------------------------------------------------------------------------------------

function WeaponGotAnOwner(ent){
	if(NetProps.GetPropEntity(ent, "m_hOwner") == null){
		return false
	}
	return true
}




// Returns item count
// ----------------------------------------------------------------------------------------------------------------------------

function GetItemCount(ent){
	return NetProps.GetPropInt(ent, "m_itemCount")
}




// Generator for dropped (propane, gascans, oxygene and fireworks)
// ----------------------------------------------------------------------------------------------------------------------------

function CarryableGenerator(){
	local ent = null
	foreach(modelname in models){
		while(ent = Entities.FindByModel(ent, modelname)){
			if(ent.GetClassname() == "prop_physics"){
				yield ent
			}
		}
	}
}




// Variety of pre defined colors in vector form
// ----------------------------------------------------------------------------------------------------------------------------

BeamColors <-
{
	red = Vector(255,0,0)
	green = Vector(0,255,0)
	blue = Vector(0,0,255)
	magenta = Vector(255,0,255)
	cyan = Vector(0,255,255)
	white = Vector(255,255,255)
	
	blue_light = Vector(0,140,255)
	yellow = Vector(255,220,0)
	purple = Vector(180,0,255)
	orange = Vector(255,100,0)
}




// Returns a color for the given item
// ----------------------------------------------------------------------------------------------------------------------------

function GetColorForItemClass(ent){
	switch(ent.GetClassname())
	{
		case "weapon_adrenaline" : return BeamColors.green; break
		case "weapon_adrenaline_spawn" : return BeamColors.green; break
		
		case "weapon_first_aid_kit" : return BeamColors.green; break
		case "weapon_first_aid_kit_spawn" : return BeamColors.green; break
		
		case "weapon_pain_pills" : return BeamColors.green; break
		case "weapon_pain_pills_spawn" : return BeamColors.green; break
		
		case "weapon_defibrillator" : return BeamColors.green; break
		case "weapon_defibrillator_spawn" : return BeamColors.green; break
		
		// Throwables
		case "weapon_molotov" : return BeamColors.orange; break
		case "weapon_molotov_spawn" : return BeamColors.orange; break
		
		case "weapon_pipe_bomb" : return BeamColors.orange; break
		case "weapon_pipe_bomb_spawn" : return BeamColors.orange; break
		
		case "weapon_vomitjar" : return BeamColors.orange; break
		case "weapon_vomitjar_spawn" : return BeamColors.orange; break
		
		// Carryables ( on ground they are just prop_physics) ( Propane, gascan, oxygene, fireworkscrate )
		case "prop_physics" : return BeamColors.blue; break
		
		// Gascan (dropped from survivor is a weapon_gascan)
		case "weapon_gascan" : return BeamColors.blue; break
		
		// Droped by a survivor (by getting a second one)
		case "weapon_propanetank" : return BeamColors.blue; break
		
		// Carryables ( on ground as a weapon entity )
		case "weapon_cola_bottles" : return BeamColors.yellow; break
		case "weapon_gnome" : return BeamColors.yellow; break

		case "weapon_pistol_magnum" : return BeamColors.magenta; break
		case "weapon_pistol_magnum_spawn" : return BeamColors.magenta; break
		
		case "weapon_pistol" : return BeamColors.magenta; break
		case "weapon_pistol_spawn" : return BeamColors.magenta; break
		
		case "weapon_autoshotgun" : return BeamColors.magenta; break
		case "weapon_autoshotgun_spawn" : return BeamColors.magenta; break
		
		case "weapon_pumpshotgun" : return BeamColors.magenta; break
		case "weapon_pumpshotgun_spawn" : return BeamColors.magenta; break
		
		case "weapon_shotgun_chrome" : return BeamColors.magenta; break
		case "weapon_shotgun_chrome_spawn" : return BeamColors.magenta; break
		
		case "weapon_shotgun_spas" : return BeamColors.magenta; break
		case "weapon_shotgun_spas_spawn" : return BeamColors.magenta; break
		
		case "weapon_rifle_ak47" : return BeamColors.magenta; break
		case "weapon_rifle_ak47_spawn" : return BeamColors.magenta; break
		
		case "weapon_rifle_desert" : return BeamColors.magenta; break
		case "weapon_rifle_desert_spawn" : return BeamColors.magenta; break
		
		case "weapon_rifle_m60" : return BeamColors.magenta; break
		case "weapon_rifle_m60_spawn" : return BeamColors.magenta; break
		
		case "weapon_rifle_sg552" : return BeamColors.magenta; break
		case "weapon_rifle_sg552_spawn" : return; break
		
		case "weapon_rifle" : return BeamColors.magenta; break
		case "weapon_rifle_spawn" : return BeamColors.magenta; break
		
		case "weapon_smg_mp5" : return BeamColors.magenta; break
		case "weapon_smg_mp5_spawn" : return BeamColors.magenta; break
		
		case "weapon_smg_silenced" : return BeamColors.magenta; break
		case "weapon_smg_silenced_spawn" : return BeamColors.magenta; break
		
		case "weapon_smg" : return BeamColors.magenta; break
		case "weapon_smg_spawn" : return BeamColors.magenta; break
		
		case "weapon_sniper_awp" : return BeamColors.magenta; break
		case "weapon_sniper_awp_spawn" : return BeamColors.magenta; break
		
		case "weapon_sniper_military" : return BeamColors.magenta; break
		case "weapon_sniper_military_spawn" : return BeamColors.magenta; break
		
		case "weapon_sniper_scout" : return BeamColors.magenta; break
		case "weapon_sniper_scout_spawn" : return BeamColors.magenta; break
		
		case "weapon_hunting_rifle" : return BeamColors.magenta; break
		case "weapon_hunting_rifle_spawn" : return BeamColors.magenta; break
		
		case "weapon_upgradepack_explosive" : return BeamColors.cyan; break
		case "weapon_upgradepack_explosive_spawn" : return BeamColors.cyan; break
		
		case "weapon_upgradepack_incendiary" : return BeamColors.cyan; break
		case "weapon_upgradepack_incendiary_spawn" : return BeamColors.cyan; break

		case "upgrade_laser_sight" : return BeamColors.cyan; break
		
		case "weapon_chainsaw" : return BeamColors.red; break
		case "weapon_chainsaw_spawn" : return BeamColors.red; break
		
		case "weapon_grenade_launcher" : return BeamColors.magenta; break
		case "weapon_grenade_launcher_spawn" : return BeamColors.magenta; break
		
		case "weapon_melee" : return BeamColors.red; break
		case "weapon_melee_spawn" : return BeamColors.red; break

		case "weapon_ammo" : return BeamColors.magenta; break
		case "weapon_ammo_spawn" : return BeamColors.magenta; break
		
		case "weapon_spawn" : return BeamColors.magenta; break
		
		default: return Vector(255,255,255)
	}
}

function GetDistance(ent1, ent2){
	return (ent1.GetOrigin() - ent2.GetOrigin()).length()
}

function IsSurvivorInRange(ent){
	local player = Entities.FindByClassnameWithin(null, "player", ent.GetOrigin(), 4096.0)
	if(IsEntityValid(player) && player.IsSurvivor() && !player.IsDead() && !player.IsDying()){
		return true
	}
	return false
}

function RemoveBeam(ent){
	if(IsEntityValid(ent)){
		local scope = GetValidatedScriptScope(ent)
		if(IsEntityValid(scope["target"])){
			scope["target"].Kill()
		}
		if(IsEntityValid(scope["beam"])){
			scope["beam"].Kill()
		}
		if(IsEntityValid(scope["sprite"])){
			scope["sprite"].Kill()
		}
		
		scope.rawdelete("target")
		scope.rawdelete("beam")
		scope.rawdelete("sprite")
	}
}


function IsEntityValid(ent){
	if(ent == null){
		return false
	}
	return ent.IsValid()
}




