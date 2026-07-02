//-----------------------------------------------------
Msg("Activating solo Mutation 1\n");

MutationOptions <-
{
	cm_NoSurvivorBots = 1
	cm_AutoReviveFromSpecialIncap = true
	cm_CommonLimit = 7
	cm_DominatorLimit = 1
	cm_MaxSpecials = 1
	cm_SpecialRespawnInterval = 50
	
	MobSpawnSize = 5
	MegaMobSize = 7
	MobSpawnMaxTime = 300
	MobSpawnMinTime = 200
	
	ZombieTankHealth = 2000
	
	
	weaponsToConvert =
	{
		//weapon_pipe_bomb =	"weapon_molotov_spawn"
		//weapon_vomitjar =	"weapon_molotov_spawn"
		weapon_defibrillator =	"weapon_first_aid_kit_spawn"
		//weapon_pistol = "weapon_pistol_magnum_spawn"
	}

	function ConvertWeaponSpawn( classname )
	{
		if ( classname in weaponsToConvert )
		{
			return weaponsToConvert[classname];
		}
		return 0;
	}

	DefaultItems =
	[
		//"weapon_pistol_magnum",
		"weapon_pistol",
		"weapon_pistol",
		"weapon_pain_pills",
	]

	function GetDefaultItem( idx )
	{
		if ( idx < DefaultItems.len() )
		{
			return DefaultItems[idx];
		}
		return 0;
	}
}
