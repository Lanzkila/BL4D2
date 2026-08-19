if (!IncludeScript("left4lib_users"))
	error("[INFECTION][ERROR] Failed to include 'left4lib_users', please make sure the 'Left 4 Lib' addon is installed and enabled!\n");
if (!IncludeScript("left4lib_concepts"))
	error("[INFECTION][ERROR] Failed to include 'left4lib_concepts', please make sure the 'Left 4 Lib' addon is installed and enabled!\n");
if (!IncludeScript("left4lib_simplehud"))
	error("[INFECTION][ERROR] Failed to include 'left4lib_simplehud', please make sure the 'Left 4 Lib' addon is installed and enabled!\n");
if (!IncludeScript("left4lib_timers"))
	error("[INFECTION][ERROR] Failed to include 'left4lib_timers', please make sure the 'Left 4 Lib' addon is installed and enabled!\n");
if (!IncludeScript("left4lib_utils"))
	error("[INFECTION][ERROR] Failed to include 'left4lib_utils', please make sure the 'Left 4 Lib' addon is installed and enabled!\n");

local is_game_lost = false;
local is_transition = false;
local left_safe_room = false;
local is_infected = {};

local SAVE_LOCATION = "infection_savedata";
local savedata = { // data that stays across map loads
	character_map = {},
	saferoom_state = {}
}

::Infection <- {};

// some functions here are adapted from Left 4 Fun. thank you SO much for existing
function GetUserFromCharacterName(characterName)
{
	foreach(userid, charname in savedata.character_map)
	{
		if (charname == characterName)
			return GetPlayerFromUserID(userid);
	}
}

::Infection.SwitchTeam <- function(args) // team 2 is survivor, team 3 is infected
{
	local player = args.player
	local team = args.team
	local characterName = null

	if ("characterName" in args)
		characterName = args.characterName

	if (team == 2)
	{
		if (characterName != null)
		{
			local existingCharacter = Left4Utils.GetPlayerFromName(characterName);

			if (existingCharacter && !IsPlayerABot(existingCharacter))
			{
				printl("[Infection] Attempted to spawn as character taken by someone else");
				characterName = null;
			}
		}

		if (characterName == null)
		{
			local aliveBots = Left4Utils.GetAliveSurvivorBots();

			if (aliveBots.len() <= 0)
			{
				printl("[Infection] Survivor team has no free bots available");
				return;
			}
		}
	} else if (team == 3) {
		if (is_game_lost || is_transition)
		{
			printl("[Infection] Cancelling infect due to game lost or saferoom transition");
			return;
		}
	}

	Convars.SetValue("vs_max_team_switches", 99);

	if (characterName)
	{
		printl("[Infection] Switching player " + player.GetPlayerName() + " to team " + team + " as " + characterName);
		Left4Utils.ClientCommand(player, "jointeam " + team + " " + characterName);
	}
	else
	{
		printl("[Infection] Switching player " + player.GetPlayerName() + " to team " + team);
		Left4Utils.ClientCommand(player, "jointeam " + team);
	}
}

::Infection.AttemptSwapTeam <- function(args)
{
	local userid = args.userid;
	local player = GetPlayerFromUserID(userid);

	printl("[Infection] Attempt swap team for " + userid);

	if (player == null)
		return;
	
	if (userid in is_infected)
	{
		if (player.GetZombieType() >= 1 && player.GetZombieType() <= 8) // only possible zombies
			return;
		
		::Infection.SwitchTeam({player = player, team = 3});
		Left4Timers.AddTimer("Queue_" + userid, 1, ::Infection.AttemptSwapTeam, args, false);		
	} else {
		if (player.IsSurvivor())
			return;

		local characterName = null;

		if (userid in savedata.character_map)
			characterName = savedata.character_map[userid];

		::Infection.SwitchTeam({player = player, team = 2, characterName = characterName});
		Left4Timers.AddTimer("Queue_" + userid, 1, ::Infection.AttemptSwapTeam, args, false);

		printl("[Infection] Survivor swap " + player.GetPlayerName() + "-" + userid + " to " + characterName);
	}
}

function SwitchRevivedPlayerBackToSurvivor(userid)
{
	local survivor = GetPlayerFromUserID(userid);

	if (survivor && IsPlayerABot(survivor))
	{
		local characterName = Left4Utils.GetCharacterName(survivor);
		local realPlayer = GetUserFromCharacterName(characterName);

		if (!realPlayer)
			return;
		
		local playerID = realPlayer.GetPlayerUserId();

		Left4Timers.RemoveTimer("Infect_" + playerID);
		::Infection.SwitchTeam({player = realPlayer, team = 2, characterName = characterName});
	}
}

function SavePlayerCharacter(args)
{
	local userid = args.plr;
	local player = GetPlayerFromUserID(userid);

	if (!player)
		return;

	savedata.character_map[userid] <- Left4Utils.GetCharacterName(player);
	printl("[Infection] Save character " + Left4Utils.GetCharacterName(player) + " onto player " + player.GetPlayerName() + "-" + userid);
}

// setting most values back to normal, since the game thinks its Versus in a few ways
function SetDifficultyCvars(args) {
	const versus_mod = 1.5; // for some reason, Versus inexplicably multiplies z_tank_health by 1.5x

	local difficulty = Convars.GetStr("z_difficulty").tolower();
	local tankHealth = 4000;

	// set based on diff
	if (difficulty == "easy") {
		Convars.SetValue("vs_tank_damage", 12);
		tankHealth = 3000;
	} else if (difficulty == "normal") {
		Convars.SetValue("vs_tank_damage", 24);
	} else if (difficulty == "hard") {
		Convars.SetValue("vs_tank_damage", 33);
		tankHealth = 8000;
	} else if (difficulty == "impossible") {
		Convars.SetValue("vs_tank_damage", 150);
		tankHealth = 8000;
	}

	// scale hp if 5+ survivors
	local survivors = Left4Utils.GetAllSurvivors();
	local extraSurvivors = survivors.len() - 4;

	if (extraSurvivors > 0)
		tankHealth += 1000 * extraSurvivors;

	// set convar with versus value adjusted (Director.GetGameMode())
	tankHealth /= versus_mod;
	Convars.SetValue("z_tank_health", tankHealth);

	printl("[Infection] Update difficulty convars to " + difficulty + ": " + tankHealth + " Tank HP (" + extraSurvivors + ")");
}

function SwapOnRoundStart(args) // switch everyone to their proper characters
{
	foreach(player in ::Left4Utils.GetHumanPlayers()) 
	{
		::Infection.AttemptSwapTeam({userid = player.GetPlayerUserId()});
	}
}

function LoadPlayerSave(args)
{
	local player = GetPlayerFromUserID(args.userid);

	if (player && !left_safe_room)
	{
		local index = args.userid.tostring();

		if (!(index in savedata.saferoom_state))
		{
			printl("[Infection] Player " + player.GetPlayerName() + " does not have a save state");
			return;
		}

		printl("[Infection] Player " + player.GetPlayerName() + " save state load");
		local saveState = savedata.saferoom_state[index];

		// remove current items
		local current_inventory = {};
		GetInvTable(player, current_inventory);

		foreach(slot, item in current_inventory)
		{
			player.DropItem(item.GetClassname());
			item.Kill();
		}

		// load from the saferoom inventory
		foreach(slot, itemClassName in saveState.inventory) 
		{
			player.GiveItem(itemClassName);
			printl("\n[Infection Load] Give slot " + slot + " == " + itemClassName);
		}

		// set hp
		player.SetHealthBuffer(saveState.tempHealth);
		player.SetHealth(saveState.health);
	}
}

// events
function OnGameEvent_round_start_post_nav(event) 
{
	printl("[Infection] Round start!");

	is_game_lost = false;
	left_safe_room = false;
	is_transition = false;
	is_infected = {};

	local loadedData = {};
	RestoreTable(SAVE_LOCATION, loadedData);

	if (loadedData != null && ("character_map" in loadedData))
	{
		savedata.saferoom_state = loadedData.saferoom_state;

		foreach(struserid, characterName in loadedData.character_map)
		{
			local userid = struserid.tointeger();
			savedata.character_map[userid] <- characterName;
		}
	}
	
	// config
	Convars.SetValue("rescue_min_dead_time", 90);
	Convars.SetValue("rescue_distance", 5000);
	Convars.SetValue("z_spawn_safety_range", 300);
	Convars.SetValue("versus_special_respawn_interval", 45);

	// constants
	Convars.SetValue("survivor_limit", 18);
	Convars.SetValue("z_max_player_zombies", 18);
	Convars.SetValue("mp_autoteambalance", 0);
	Convars.SetValue("vs_max_team_switches", 99);
	Convars.SetValue("versus_force_start_time", 300);

	// functions
	Left4Timers.AddTimer(null, 0.5, SwapOnRoundStart, {}, false);
	SetDifficultyCvars({});
	Left4Timers.AddTimer(null, 15, SetDifficultyCvars, {}, false);
	Left4Timers.AddTimer(null, 45, SetDifficultyCvars, {}, false);
}

function OnGameEvent_player_left_safe_area(event)
{
	if (left_safe_room)
		return;
	
	left_safe_room = true;
	printl("[Infection] Left saferoom");
	Left4Timers.AddTimer(null, 3, SetDifficultyCvars, {}, false);
}

function OnGameEvent_difficulty_changed(event)
{
	SetDifficultyCvars({});
}

function OnGameEvent_player_team(event) // save current character being played
{
	local player = GetPlayerFromUserID(event.userid);

	if (player && !IsPlayerABot(player))
	{
		Left4Timers.RemoveTimer("Infect_" + event.userid);

		if (event.team == 2) // survivor
		{
			if (event.userid in is_infected)
				delete is_infected[event.userid];

			Left4Timers.AddTimer("LoadSave_" + event.userid, 0.3, LoadPlayerSave, { userid = event.userid }, false);
			Left4Timers.AddTimer("SaveChar_" + event.userid, 0.5, SavePlayerCharacter, { plr = event.userid }, false);
		} else {
			Left4Timers.AddTimer("PlayerTeamSwap_" + event.userid, 0.5, ::Infection.AttemptSwapTeam, { userid = event.userid }, false);
		}
	}
}

function OnGameEvent_player_disconnect(event) // remove disconnected players from the char tracking
{
	if (!("userid" in event) || !(event.userid in savedata.character_map))
		return null;

	printl("[Infection] Delete " + event.userid + " from character map");
	delete savedata.character_map[event.userid]; 
}

function OnGameEvent_player_death(event) // "infect" the dead survivor
{
	if (!("userid" in event))
		return null;
	
    local player = GetPlayerFromUserID(event.userid);

    if (player && player.IsSurvivor() && !IsPlayerABot(player))
	{
		is_infected[event.userid] <- true;
		Left4Timers.AddTimer("Infect_" + event.userid, 3, ::Infection.SwitchTeam, { player = player, team = 3 }, false);
	}
}

function OnGameEvent_defibrillator_used(event) // switch player back
{
	if (!("subject" in event))
		return null;
	
	SwitchRevivedPlayerBackToSurvivor(event.subject);
}

function OnGameEvent_survivor_rescued(event) // switch player back
{
	if (!("victim" in event))
		return null;
	
	SwitchRevivedPlayerBackToSurvivor(event.victim);
}

function OnGameEvent_mission_lost(event)
{
	is_game_lost = true;
	SaveTable(SAVE_LOCATION, savedata);
}

function OnGameEvent_map_transition(event) // save all players state
{
	printl("[Infection] Saving survivor inventories..");
	is_transition = true;

	foreach (entity in ::Left4Utils.GetAllSurvivors())
	{
		if (entity.IsDead() || entity.IsDying())
			continue;

		local userid = entity.GetPlayerUserId();

		local inventory = {};
		GetInvTable(entity, inventory);

		local saveState = {
			inventory = {}
		};

		foreach(slot, item in inventory)
		{
			local className = item.GetClassname();

			if (className == "weapon_melee")
				className = NetProps.GetPropString(item, "m_strMapSetScriptName");

			saveState.inventory[slot] <- className;
			printl("\n[Infection Save] Slot " + slot + " == " + className);
		}

		if (entity.IsIncapacitated())
		{
			saveState.health <- 0;
			saveState.tempHealth <- 30;
		} else
		{
			saveState.health <- entity.GetHealth();
			saveState.tempHealth <- entity.GetHealthBuffer();
		}

		savedata.saferoom_state[userid] <- saveState;
		printl("[Infection] Saved state of " + entity.GetPlayerName());
	}

	SaveTable(SAVE_LOCATION, savedata);
	printl("[Infection] Finished saving inventories..");
}

function OnGameEvent_survival_round_start(event)
{
	Left4Timers.AddTimer("InfectionDifficulty", 1, SetDifficultyCvars, {}, false);
}

function OnGameEvent_finale_vehicle_leaving(event)
{
	// on vehicle leaving, set everyone to survivor
	is_infected = {};
	SwapOnRoundStart({});
}