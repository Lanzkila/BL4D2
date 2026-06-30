//-----------------------------------------------------------//
//                                                           //
//             Borderlands Loot Beams By ReneTM              //
//                                                           //
//-----------------------------------------------------------//




EffectData <- []

if(!IsModelPrecached("sprites/glow_test02.vmt")){
	PrecacheModel("sprites/glow_test02.vmt")
}




// Creates a beam
// ----------------------------------------------------------------------------------------------------------------------------

function CreateBeam(item){
	local pos = item.GetOrigin()

	local color = GetColorForItemClass(item)
	local target = SpawnEntityFromTable( "info_target", { origin = (pos + Vector(0,0,64)) } )
	local beam = SpawnEntityFromTable("beam", { NoiseAmplitude = 0, origin = pos, rendercolor = color })
	
	// NetProps.SetPropInt(beam, "m_nHaloIndex", 645)		// Crashes the game
	NetProps.SetPropEntity(beam, "m_hEndEntity", target)
	NetProps.SetPropVector(beam, "m_vecEndPos", target.GetOrigin())
	// Floats
	NetProps.SetPropFloat(beam, "m_fWidth", 2.0)
	NetProps.SetPropFloat(beam, "m_fEndWidth", 7.0)
	NetProps.SetPropFloat(beam, "m_fFadeLength", 64.0)
	NetProps.SetPropFloat(beam, "m_fHaloScale", 2.0)
	NetProps.SetPropFloat(beam, "m_fAmplitude", 0.0)
	NetProps.SetPropFloat(beam, "m_fStartFrame", 0.0)
	NetProps.SetPropFloat(beam, "m_fSpeed", 0.0)
	NetProps.SetPropFloat(beam, "m_flFrameRate", 0.0)
	NetProps.SetPropFloat(beam, "m_flFrame", 0.0)
	NetProps.SetPropFloat(beam, "m_flFireTime", 0.0)
	// Integers
	NetProps.SetPropInt(beam, "m_nBeamType", 0)
	NetProps.SetPropInt(beam, "m_nBeamFlags", 640)
	NetProps.SetPropInt(beam, "m_nAttachIndex", 0)
	NetProps.SetPropInt(beam, "m_nNumBeamEnts", 0)
	NetProps.SetPropVector(beam, "m_Collision.m_vecMins", Vector(0,0,0))
	NetProps.SetPropVector(beam, "m_Collision.m_vecMaxs", Vector(0,0,64))
	NetProps.SetPropInt(beam, "m_fEffects", 8)
	
	beam.SetModel("sprites/glow_test02.vmt")
	DoEntFire("!self", "width", "2", 0.1, beam, beam)

	local sprite = GetSprite(color)
	
	local beamscope = GetValidatedScriptScope(beam)
	beamscope["target"] <- target
	
	EffectData.append( { item = item, beam = beam, sprite = sprite } )

	local itemscope = GetValidatedScriptScope(item)

	itemscope["target"] <- target
	itemscope["beam"] <- beam
	itemscope["sprite"] <- sprite
}




function GetSprite(color){
	return SpawnEntityFromTable("env_sprite",{
		disablereceiveshadows = 0
		disableX360 = 0
		fademaxdist = 0
		fademindist = -1
		spawnflags = 1
		fadescale = 0
		scale = 0.6
		framerate = 10
		rendermode = 9
		GlowProxySize = 2.0
		renderfx = 0
		HDRColorScale = 0.7
		rendercolor = color
		maxcpulevel = 0
		renderamt = 170
		maxgpulevel = 0
		model = "sprites/light_glow03_nofog.vmt"
		mincpulevel = 0
		mingpulevel = 0
	})
}




// Spawn beams for items once
// ----------------------------------------------------------------------------------------------------------------------------

function ValidateBeams(){
	local ent = null
	foreach(name in WeaponSpawnNames){
		while(ent = Entities.FindByClassname(ent, name)){
			if(!WeaponGotAnOwner(ent)){
				if(ItemOwnsBeam(ent)){
					if(!IsSurvivorInRange(ent)){
						RemoveBeam(ent)
					}	
				}else{
					if(IsSurvivorInRange(ent)){
						CreateBeam(ent)
					}
				}
			}
		}
	}

	foreach(name in WeaponEntityNames){
		while(ent = Entities.FindByClassname(ent, name)){
			if(!WeaponGotAnOwner(ent)){
				if(ItemOwnsBeam(ent)){
					if(!IsSurvivorInRange(ent)){
						RemoveBeam(ent)
					}
				}else{
					if(IsSurvivorInRange(ent)){
						CreateBeam(ent)
					}
				}
			}
		}
	}

	foreach(ent in CarryableGenerator()){
		if(!WeaponGotAnOwner(ent)){
			if(ItemOwnsBeam(ent)){
				if(!IsSurvivorInRange(ent)){
					RemoveBeam(ent)
				}
			}else{
				if(IsSurvivorInRange(ent)){
					CreateBeam(ent)
				}
			}
		}
	}
}




// Will check for new items 
// ----------------------------------------------------------------------------------------------------------------------------

validationStamp <- Time()

function ValidationTimer(){
	if(Time() > validationStamp + 8){
		ValidateBeams()
		validationStamp = Time()
	}
}




// Event handling
// ----------------------------------------------------------------------------------------------------------------------------

function OnGameEvent_weapon_drop(params){
	local ent = GetPlayerFromUserID(params["userid"])
	if("propid" in params){
		local item = EntIndexToHScript(params.propid)
		if(!ItemOwnsBeam(item)){
			CreateBeam(item)
		}
	}
}




function OnGameEvent_player_left_start_area(params){
	ValidateBeams()
}




// When theres already a beam in the items scope we dont want to create one
// ----------------------------------------------------------------------------------------------------------------------------

function ItemOwnsBeam(ent){
	local itemscope = GetValidatedScriptScope(ent)
	if("beam" in itemscope){
		return true
	}
	return false
}




// Iterate over all inventories and kill beams
// ----------------------------------------------------------------------------------------------------------------------------

function InventoryListener(){
	foreach(ent in SurvivorGenerator()){
		local invTable = {}
		GetInvTable(ent, invTable)
		foreach(slot, weapon in invTable){
			local itemscope = GetValidatedScriptScope(weapon)
			if("beam" in itemscope){
				if(itemscope.beam.IsValid()){
					itemscope.beam.Kill()
					itemscope.rawdelete("beam")
				}
			}
			if("target" in itemscope){
				if(itemscope.target.IsValid()){
					itemscope.target.Kill()
					itemscope.rawdelete("target")
				}
			}
			if("sprite" in itemscope){
				if(itemscope.sprite.IsValid()){
					itemscope.sprite.Kill()
					itemscope.rawdelete("sprite")
				}
			}
		}
	}
}




// Ensures the parenting and checks for dead instances
// ----------------------------------------------------------------------------------------------------------------------------

function BeamListener(){
	foreach(table in EffectData){

		local item = table.item
		local sprite = table.sprite
		local beam = table.beam
		
		// "Parenting"
		if(beam.IsValid() && item.IsValid() && sprite.IsValid()){
			SetBeamPos(beam, item.GetOrigin())
			sprite.SetOrigin(item.GetOrigin() + Vector(0,0,4))
		}
		
		// When item does not exist anymore or when the item count of the spawn is 0 remove the beam
		if(!item.IsValid() || GetItemCount(item) == 0){
			if(beam.IsValid() && sprite.IsValid()){
				EffectData.remove(EffectData.find(table))
				GetValidatedScriptScope(beam)["target"].Kill()
				beam.Kill()
				sprite.Kill()
			}
		}
	}
	
	foreach(ent in CarryableGenerator()){
		if(!WeaponGotAnOwner(ent)){
			if(!ItemOwnsBeam(ent)){
				if(IsSurvivorInRange(ent)){
					CreateBeam(ent)
				}
			}
		}

		if(ItemOwnsBeam(ent)){
			if(!WeaponGotAnOwner(ent) && !IsSurvivorInRange(ent)){
				RemoveBeam(ent)
			}
		}
	}
}




// On tick execution of functions
// ----------------------------------------------------------------------------------------------------------------------------

function Think(){
	BeamListener()
	InventoryListener()
	ValidationTimer()
}




ValidateBeams()
createThinkTimer()




__CollectEventCallbacks(this, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener)






