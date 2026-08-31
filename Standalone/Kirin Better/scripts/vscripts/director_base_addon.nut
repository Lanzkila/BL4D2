IncludeScript( "adrenaline" )
IncludeScript( "bilebomb" )
IncludeScript( "chainsaw" )
IncludeScript( "defib" )
IncludeScript( "devlosglm60fix" )
IncludeScript( "falldmg" )
IncludeScript( "flashlight" )
IncludeScript( "glauncher" )
IncludeScript( "incap" )
IncludeScript( "maxammo" )
IncludeScript( "medkit" )
IncludeScript( "molotov" )
IncludeScript( "pain pills" )
IncludeScript( "pipebomb" )
IncludeScript( "shoves" )
IncludeScript( "upgrades" )
IncludeScript( "cvar/barrel" )
IncludeScript( "cvar/smoker" )
IncludeScript( "cvar/boomer" )
IncludeScript( "cvar/hunter" )
IncludeScript( "cvar/charger" )
IncludeScript( "cvar/spitter" )
IncludeScript( "cvar/jockey" )
IncludeScript( "cvar/tank" )
IncludeScript( "cvar/witch" )
IncludeScript( "cvar/setting" )
IncludeScript( "cvar/common" )
IncludeScript( "cvar/limit" )
IncludeScript( "cvar/fallen" )
IncludeScript( "cvar/versus" )
IncludeScript( "cvar/survival" )
IncludeScript( "cvar/scavenge" )
IncludeScript( "cvar/minigun" )
IncludeScript( "cvar/turret" )
IncludeScript( "cvar/alarmcar" )
IncludeScript( "cvar/ghost" )
IncludeScript( "cvar/density" )
IncludeScript( "glow/itemg" )
IncludeScript( "glow/survivor" )
IncludeScript( "glow/special" )
IncludeScript( "glow/shealth" )
IncludeScript("restore_checkpoint/restore_checkpoint");
IncludeScript( "restarea" )

DirectorOptions.ZombieDiscardRange <- 6000000
DirectorOptions.ShouldIgnoreClearStateForSpawn <- 1
DirectorOptions.ShouldAllowMobsWithTank <- 1
DirectorOptions.ShouldAllowSpecialsWithTank <- 1

// Melee / random weapon logic moved to a standalone module.
IncludeScript( "kirin_weapon" )

// ChCh Gas Pour Trap moved to standalone module.
IncludeScript( "chch_gas_pour_trap" )
