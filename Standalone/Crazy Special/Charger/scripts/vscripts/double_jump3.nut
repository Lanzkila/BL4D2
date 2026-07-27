//Respire's Double Jump (Modified by Corøna)
if (!Entities.FindByName(null, "doublejump_timer")) {
    SpawnEntityFromTable("logic_timer", {
        targetname = "doublejump_timer",
        RefireTime = 0.05,
        OnTimer = "!self,RunScriptCode,RespireDoubleJump.Think()"
    });
}

if (!Entities.FindByName(null, "doublejump_cleanup_timer")) {
    SpawnEntityFromTable("logic_timer", {
        targetname = "doublejump_cleanup_timer",
        RefireTime = 30.0,
        OnTimer = "!self,RunScriptCode,RespireDoubleJump.PeriodicCleanup()"
    });
}

::RespireDoubleJump <- {
    Config = {
        SOUND = {
            JUMP = "player/jumplanding_zombie.wav"
        },

        JUMP_SETTINGS = {
            BASE_FORCE = 270,
            MIN_FORCE = 200,
            MAX_FORCE = 350,
            HEALTH_SCALING = false,
            MAX_JUMPS = 1,
            SPEED_MULTIPLIER = 0.70 // 70% of normal speed (30% reduction)
        },

        TIMING = {
            THINK_INTERVAL = 0.05,
            CLEANUP_INTERVAL = 30.0,
            JUMP_DELAY = 0.05,
            OFFER_DELAY = 10.0, // 10 second delay after first movement
            MAX_OFFER_DURATION = 120.0 // 120 second maximum offer duration
        },

        REQUIREMENTS = {
            MIN_HEALTH = 20,
            ALLOW_WHILE_CROUCHED = false
        },

        DEBUG = {
            ENABLED = false
        },

        CONSTANTS = {
            IN_JUMP = 2,
            INVALID_GROUND_ENTITY = -1,
            ZOMBIE_CLASS_SMOKER = 1,
            ZOMBIE_CLASS_BOOMER = 2,
            ZOMBIE_CLASS_HUNTER = 3,
            ZOMBIE_CLASS_SPITTER = 4,
            ZOMBIE_CLASS_JOCKEY = 5,
            ZOMBIE_CLASS_CHARGER = 6,
            ZOMBIE_CLASS_TANK = 8
        }
    },

    PLAYER_STATE = {},
    AIRBORNE_PLAYERS = {},
    DOUBLE_JUMP_OFFER_ACTIVE = false,
    DOUBLE_JUMP_ACCEPTED = {},
    SAFE_ROOM_DOOR_OPENED = false,
    CURRENT_SURVIVOR_TEAM = null,
    FIRST_MOVEMENT_DETECTED = false,
    SAFE_AREA_EXITED = false,
    OFFER_DELAY_TIMER_ACTIVE = false,
    OFFER_START_TIME = 0,
    OFFER_TIMER_ENTITY = null,

    function Log(message, level = "DEBUG") {
        if (this.Config.DEBUG.ENABLED || level != "DEBUG") {
            printl("[Double Jump " + level + "] " + message);
        }
    },

    function OnGameEvent_player_jump(params) {
        this.HandlePlayerJump(params.userid);
    },

    function OnGameEvent_player_falldamage(params) {
        this.HandlePlayerLand(params.userid);
    },

    function OnGameEvent_player_spawn(params) {
        local player = GetPlayerFromUserID(params.userid);
        if (player && player.IsSurvivor()) {
            this.InitPlayerState(params.userid);
            
            if (this.DOUBLE_JUMP_OFFER_ACTIVE && !this.SAFE_AREA_EXITED) {
                this.ShowDoubleJumpOffer(player);
            }
        }
    },

    function OnGameEvent_player_death(params) {
        if ("userid" in params) {
            local userID = params.userid;
            local player = GetPlayerFromUserID(userID);

            if (player && player.IsSurvivor()) {
                this.CleanupPlayerState(userID);
                this.Log("Cleaned up state for dead survivor: " + userID);
            }
        }
    },

    function OnGameEvent_round_start(params) {
        this.DOUBLE_JUMP_ACCEPTED.clear();
        this.DOUBLE_JUMP_OFFER_ACTIVE = false;
        this.SAFE_ROOM_DOOR_OPENED = false;
        this.FIRST_MOVEMENT_DETECTED = false;
        this.SAFE_AREA_EXITED = false; // Reset safe area flag
        this.OFFER_DELAY_TIMER_ACTIVE = false;
        this.CURRENT_SURVIVOR_TEAM = null;
        this.OFFER_START_TIME = 0;
        
        // Clean up any existing offer timer
        if (this.OFFER_TIMER_ENTITY && this.OFFER_TIMER_ENTITY.IsValid()) {
            this.OFFER_TIMER_ENTITY.Kill();
        }
        this.OFFER_TIMER_ENTITY = null;
        
        this.Log("Round started - waiting for first survivor movement");
    },

    function OnGameEvent_door_open(params) {
        if (!this.SAFE_ROOM_DOOR_OPENED) {
            this.SAFE_ROOM_DOOR_OPENED = true;
            this.Log("Safe room door opened");
        }
    },

    function OnGameEvent_player_left_safe_area(params) {
        if (!this.SAFE_AREA_EXITED && this.DOUBLE_JUMP_OFFER_ACTIVE) {
            this.SAFE_AREA_EXITED = true;
            this.EndDoubleJumpOffer();
            this.Log("Survivor left safe area - double jump offer ended");
        }
    },

    function OnGameEvent_player_team(params) {
        local userID = params.userid;
        local oldTeam = params.oldteam;
        local newTeam = params.team;
        
        if (oldTeam == 2) {
            this.CleanupPlayerState(userID);
            if (userID in this.DOUBLE_JUMP_ACCEPTED) {
                delete this.DOUBLE_JUMP_ACCEPTED[userID];
            }
        }
        
        if (newTeam == 2) {
            local player = GetPlayerFromUserID(userID);
            if (player && player.IsValid()) {
                this.CURRENT_SURVIVOR_TEAM = NetProps.GetPropInt(player, "m_iTeamNum");
            }
        }
    },

    function OnGameEvent_player_say(params) {
        if (!this.DOUBLE_JUMP_OFFER_ACTIVE) return;
        
        local userID = params.userid;
        local text = params.text.tolower();
        local player = GetPlayerFromUserID(userID);
        
        if (!player || !player.IsSurvivor()) return;
        
        if (text == "!y" || text == "!yes") {
            this.HandleDoubleJumpAcceptance(userID, player);
        }
        else if (text == "!n" || text == "!no") {
            this.HandleDoubleJumpCancellation(userID, player);
        }
    },

    function ShowDoubleJumpOffer(player) {
        EntFire("worldspawn", "RunScriptCode", 
            "RespireDoubleJump.ShowDoubleJumpOfferDelayed(" + player.GetEntityIndex() + ")", 
            0.5);
    },

    function ShowDoubleJumpOfferDelayed(entityIndex) {
        local player = PlayerInstanceFromIndex(entityIndex);
        if (player && player.IsSurvivor() && this.DOUBLE_JUMP_OFFER_ACTIVE && !this.SAFE_AREA_EXITED) {
            local timeRemaining = this.Config.TIMING.MAX_OFFER_DURATION - (Time() - this.OFFER_START_TIME);
            timeRemaining = (timeRemaining > 0) ? timeRemaining : 0;
            timeRemaining = timeRemaining.tointeger();
            g_rr.rr_PlaySoundFile(player, 0, "ui/gift_drop.wav", 0, 0, 1, 0);
            this.SayToPlayer(player, "\x05[Wizard Charger] "+"\x01"+"Do you want to activate double jump? Type "+"\x04"+"!y"+"\x01"+" to accept or "+"\x04"+"!n"+"\x01"+" to decline.");
            this.SayToPlayer(player, "\x04"+"Conditions: Max health set to 80, speed reduced 30%, must be above 20 HP to jump.");
            this.SayToPlayer(player, "\x01"+"This offer will expire in " + timeRemaining + " seconds or when a survivor leaves the safe area!");
        }
    },

    function StartDoubleJumpOffer() {
        if (this.SAFE_AREA_EXITED) {
            this.Log("Safe area already exited - cancelling offer start");
            return;
        }
        
        this.DOUBLE_JUMP_OFFER_ACTIVE = true;
        this.OFFER_START_TIME = Time();
        
        // Create timer for maximum offer duration
        this.OFFER_TIMER_ENTITY = SpawnEntityFromTable("logic_timer", {
            targetname = "doublejump_offer_timer",
            RefireTime = this.Config.TIMING.MAX_OFFER_DURATION,
            OnTimer = "!self,RunScriptCode,RespireDoubleJump.HandleOfferTimeout()",
            StartDisabled = 0
        });
        PlaySoundForAll("ui/gift_drop.wav");
        this.AnnounceToSurvivors("\x05[Wizard Charger] "+"\x01"+"Do you want to activate double jump? Type "+"\x04"+"!y"+"\x01"+" to accept or "+"\x04"+"!n"+"\x01"+" to decline.");
        this.AnnounceToSurvivors("\x04"+"Conditions: Max health set to 80, speed reduced 30%, must be above 20 HP to jump.");
        this.AnnounceToSurvivors("\x01"+"This offer will expire in " + this.Config.TIMING.MAX_OFFER_DURATION + " seconds or when a survivor leaves the safe area!");
        
        this.Log("Double jump offer started - will expire in " + this.Config.TIMING.MAX_OFFER_DURATION + " seconds");
    },
    
    function HandleOfferTimeout() {
        if (this.DOUBLE_JUMP_OFFER_ACTIVE && !this.SAFE_AREA_EXITED) {
            this.SAFE_AREA_EXITED = true;
            this.EndDoubleJumpOffer();
            this.AnnounceToSurvivors("\x04[Wizard Charger] " + "\x01"+"Offer expired after " + this.Config.TIMING.MAX_OFFER_DURATION + " seconds.");
            this.Log("Double jump offer expired due to time limit");
        }
        
        // Clean up timer entity
        if (this.OFFER_TIMER_ENTITY && this.OFFER_TIMER_ENTITY.IsValid()) {
            this.OFFER_TIMER_ENTITY.Kill();
            this.OFFER_TIMER_ENTITY = null;
        }
    },

    function EndDoubleJumpOffer() {
        if (!this.DOUBLE_JUMP_OFFER_ACTIVE) return;
        
        this.DOUBLE_JUMP_OFFER_ACTIVE = false;
        
        // Clean up offer timer
        if (this.OFFER_TIMER_ENTITY && this.OFFER_TIMER_ENTITY.IsValid()) {
            this.OFFER_TIMER_ENTITY.Kill();
            this.OFFER_TIMER_ENTITY = null;
        }
        
        this.AnnounceToSurvivors("\x04[Wizard Charger] " + "\x01"+"Offer has ended.");
        
        if (this.DOUBLE_JUMP_ACCEPTED.len() == 0) {
            this.AnnounceToSurvivors("\x04[Wizard Charger] "+"\x01"+"No one accepted the double jump offer.");
        } else {
            local names = "";
            local first = true;
            foreach (userID, _ in this.DOUBLE_JUMP_ACCEPTED) {
                local player = GetPlayerFromUserID(userID);
                if (player) {
                    if (!first) {
                        names += ", ";
                    }
                    names += player.GetPlayerName();
                    first = false;
                }
            }
            this.AnnounceToSurvivors("\x04[Wizard Charger]" +"\x01"+" The following players accepted: " + "\x03" + names);
        }
    },

    function HandleDoubleJumpAcceptance(userID, player) {
        if (userID in this.DOUBLE_JUMP_ACCEPTED) {
            this.SayToPlayer(player, "\x04[Wizard Charger] " + "\x01You have already accepted the offer.");
            return;
        }
        
        // Apply max health reduction
        player.SetMaxHealth(80);
        if (player.GetHealth() > 80) {
            player.SetHealth(80);
        }

        // Apply speed reduction
        NetProps.SetPropFloat(player, "m_flLaggedMovementValue", this.Config.JUMP_SETTINGS.SPEED_MULTIPLIER);
        
        this.DOUBLE_JUMP_ACCEPTED[userID] <- true;
        
        this.AnnounceToSurvivors("\x04[Wizard Charger] " + "\x03" + player.GetPlayerName() + "\x01" + " has accepted the double jump offer!");
        
        this.Log("Player accepted double jump offer: " + player.GetPlayerName());
    },

    function HandleDoubleJumpCancellation(userID, player) {
        if (!(userID in this.DOUBLE_JUMP_ACCEPTED)) {
            this.SayToPlayer(player, "\x04[Wizard Charger] " + "\x01You haven't accepted the offer yet.");
            return;
        }
        
        // Restore normal movement speed
        NetProps.SetPropFloat(player, "m_flLaggedMovementValue", 1.0);
        
        // Restore normal max health
        player.SetMaxHealth(100);
        player.SetHealth(player.GetHealth() + (100 - player.GetHealth()));

        delete this.DOUBLE_JUMP_ACCEPTED[userID];
        
        this.AnnounceToSurvivors("\x04[Wizard Charger] " + "\x03" + player.GetPlayerName() + "\x01" + " has cancelled the double jump offer.");
        
        this.Log("Player cancelled double jump offer: " + player.GetPlayerName());
    },

    function AnnounceToSurvivors(message) {
        local player = null;
	    while(player = Entities.FindByClassname(player, "player"))
	    {
		// Only print to human controlled survivors and special infected
		    if(!IsPlayerABot(player) && player.IsSurvivor())
		    {
			// Print a personalized chat message for the player
		    	ClientPrint(player, DirectorScript.HUD_PRINTTALK, message)
		    }
	    }
    },

    function SayToPlayer(player, message) {
        ClientPrint(player, 3, message);
    },

    function InitPlayerState(userID) {
        this.PLAYER_STATE[userID] <- {
            canDoubleJump = true,
            hasDoubleJumped = false,
            initialJumpTime = Time(),
            lastJumpButtonState = false,
            currentJumpButtonState = false,
            loggedGroundStatus = false,
            lastActivityTime = Time(),
            jumpCount = 0
        };
        this.Log("UserID's State Initialized: " + userID);
    },

    function CleanupPlayerState(userID) {
        if (userID in this.PLAYER_STATE) {
            delete this.PLAYER_STATE[userID];
        }
        if (userID in this.AIRBORNE_PLAYERS) {
            delete this.AIRBORNE_PLAYERS[userID];
        }
        this.Log("Player state cleaned up: " + userID);
    },

    function ResetPlayerState(userID) {
        local player = GetPlayerFromUserID(userID);
        if (this.IsValidPlayer(player)) {
            this.PLAYER_STATE[userID] = {
                canDoubleJump = true,
                hasDoubleJumped = false,
                initialJumpTime = 0,
                lastJumpButtonState = false,
                currentJumpButtonState = false,
                loggedGroundStatus = true,
                lastActivityTime = Time(),
                jumpCount = 0
            };
            this.Log("Reset state for inactive player: " + userID);
        } else {
            this.CleanupPlayerState(userID);
        }
    },

    function HandlePlayerJump(userID) {
        local player = GetPlayerFromUserID(userID);
        if (!player || !player.IsSurvivor()) {
            return;
        }

        if (!(userID in this.PLAYER_STATE)) {
            this.InitPlayerState(userID);
        }

        local state = this.PLAYER_STATE[userID];
        state.initialJumpTime = Time();
        
        // Check if player has accepted and meets the health requirement
        state.canDoubleJump = (userID in this.DOUBLE_JUMP_ACCEPTED) && (player.GetHealth() > this.Config.REQUIREMENTS.MIN_HEALTH);
        
        state.hasDoubleJumped = false;
        state.loggedGroundStatus = false;
        state.lastActivityTime = Time();
        this.AIRBORNE_PLAYERS[userID] <- true;
    },

    function HandlePlayerLand(userID) {
        local player = GetPlayerFromUserID(userID);
        if (!this.IsValidPlayer(player)) {
            this.CleanupPlayerState(userID);
            return;
        }

        if (userID in this.AIRBORNE_PLAYERS) {
            delete this.AIRBORNE_PLAYERS[userID];
            if (userID in this.PLAYER_STATE) {
                this.PLAYER_STATE[userID].lastActivityTime = Time();
                this.PLAYER_STATE[userID].canDoubleJump = (userID in this.DOUBLE_JUMP_ACCEPTED);
                this.PLAYER_STATE[userID].hasDoubleJumped = false;
            }
        }
    },

    function HandleDoubleJump(player) {
        try {
            if (!this.IsValidPlayer(player)) return;

            local velocity = player.GetVelocity();
            local currentHealth = player.GetHealth();
            local adjustedForce = this.Config.JUMP_SETTINGS.BASE_FORCE;

            if (this.Config.JUMP_SETTINGS.HEALTH_SCALING) {
                local healthPercentage = currentHealth / player.GetMaxHealth();
                local forceRange = this.Config.JUMP_SETTINGS.MAX_FORCE - this.Config.JUMP_SETTINGS.MIN_FORCE;
                adjustedForce = this.Config.JUMP_SETTINGS.MIN_FORCE + (forceRange * healthPercentage);

                if (adjustedForce < this.Config.JUMP_SETTINGS.MIN_FORCE) {
                    adjustedForce = this.Config.JUMP_SETTINGS.MIN_FORCE;
                }
                if (adjustedForce > this.Config.JUMP_SETTINGS.MAX_FORCE) {
                    adjustedForce = this.Config.JUMP_SETTINGS.MAX_FORCE;
                }
            }

            velocity.z = adjustedForce;
            player.SetVelocity(velocity);

            NetProps.SetPropFloat(player, "localdata.m_Local.m_flFallVelocity", 0.0);

            g_rr.rr_PlaySoundFile(player, 0, this.Config.SOUND.JUMP, 0, 0, 1, 0);

        } catch (error) {
            this.Log("Error in HandleDoubleJump: " + error, "ERROR");
        }
    },

    function IsPlayerMidair(player) {
        return NetProps.GetPropInt(player, "m_hGroundEntity") == this.Config.CONSTANTS.INVALID_GROUND_ENTITY;
    },

    function Think() {
        local currentTime = Time();
        local playersToRemove = [];
        local playersToUpdate = {};

        if (!this.FIRST_MOVEMENT_DETECTED && !this.OFFER_DELAY_TIMER_ACTIVE && !this.SAFE_AREA_EXITED) {
            for (local i = 1; i <= 4; i++) {
                local player = PlayerInstanceFromIndex(i);
                if (player && player.IsSurvivor() && this.IsValidPlayer(player)) {
                    local velocity = player.GetVelocity();
                    if (velocity.Length() > 0) {
                        this.FIRST_MOVEMENT_DETECTED = true;
                        this.OFFER_DELAY_TIMER_ACTIVE = true;
                        
                        EntFire("worldspawn", "RunScriptCode", "RespireDoubleJump.StartDoubleJumpOffer()", this.Config.TIMING.OFFER_DELAY);
                        this.Log("First movement detected - starting " + this.Config.TIMING.OFFER_DELAY + " second delay before offer");
                        break;
                    }
                }
            }
        }

        foreach (userID, _ in this.AIRBORNE_PLAYERS) {
            if (!(userID in this.PLAYER_STATE)) {
                this.InitPlayerState(userID);
                continue;
            }

            local player = GetPlayerFromUserID(userID);
            if (!this.IsValidPlayer(player)) {
                playersToRemove.append(userID);
                continue;
            }

            playersToUpdate[userID] <- {
                player = player,
                state = this.PLAYER_STATE[userID],
                buttons = player.GetButtonMask(),
                onGround = !this.IsPlayerMidair(player)
            };
        }

        foreach (userID, data in playersToUpdate) {
            local state = data.state;

            if (!("jumpCount" in state)) {
                state.jumpCount <- 0;
            }

            state.currentJumpButtonState = (data.buttons & this.Config.CONSTANTS.IN_JUMP) != 0;

            if (data.onGround) {
                if (!state.loggedGroundStatus) {
                    // Reset double jump state and re-check health requirement
                    state.canDoubleJump = (userID in this.DOUBLE_JUMP_ACCEPTED) && (data.player.GetHealth() > this.Config.REQUIREMENTS.MIN_HEALTH);
                    state.hasDoubleJumped = false;
                    state.jumpCount = 0;
                    this.Log("Player is on ground, double jump resets: " + userID);
                    state.loggedGroundStatus = true;
                }
                playersToRemove.append(userID);
            } else {
                state.loggedGroundStatus = false;
                if (this.CheckDoubleJumpConditions(state, currentTime, userID, data.player)) {
                    this.HandleDoubleJump(data.player);
                    state.hasDoubleJumped = true;
                    state.jumpCount++;
                    this.Log("Player has double jumped: " + userID + " (Jump count: " + state.jumpCount + ")");
                }
            }

            state.lastJumpButtonState = state.currentJumpButtonState;
            state.lastActivityTime = currentTime;
        }

        foreach (userID in playersToRemove) {
            delete this.AIRBORNE_PLAYERS[userID];
        }
    },

    function CheckDoubleJumpConditions(state, currentTime, userID, player) {
        if (currentTime - state.initialJumpTime <= this.Config.TIMING.JUMP_DELAY) return false;
        return state.canDoubleJump &&
               !state.hasDoubleJumped &&
               state.currentJumpButtonState &&
               !state.lastJumpButtonState &&
               (userID in this.DOUBLE_JUMP_ACCEPTED) &&
               (player.GetHealth() > this.Config.REQUIREMENTS.MIN_HEALTH);
    },

    function IsValidPlayer(player) {
        return player &&
               player.IsValid() &&
               player.IsSurvivor() &&
               player.GetHealth() > 0 &&
               !player.IsDead() &&
               !player.IsDying() &&
               !player.IsIncapacitated();
    },

    function PeriodicCleanup() {
        local currentTime = Time();
        local playersToReset = [];

        foreach (userID, state in this.PLAYER_STATE) {
            local player = GetPlayerFromUserID(userID);
            if (!this.IsValidPlayer(player)) {
                this.CleanupPlayerState(userID);
                this.Log("Removed state for invalid player: " + userID);
            } else if (currentTime - state.lastActivityTime > this.Config.TIMING.CLEANUP_INTERVAL) {
                if (!(userID in this.AIRBORNE_PLAYERS)) {
                    playersToReset.append(userID);
                }
            }
        }

        foreach (userID in playersToReset) {
            this.ResetPlayerState(userID);
        }

        this.Log("Periodic cleanup completed. Reset " + playersToReset.len() + " inactive players.");
    },

    function DashingConnection(userID) {
        if (!(userID in this.PLAYER_STATE)) {
            this.InitPlayerState(userID);
        }

        local state = this.PLAYER_STATE[userID];
        state.initialJumpTime = Time();
        state.lastActivityTime = Time();
        this.AIRBORNE_PLAYERS[userID] <- true;
        this.Log("Player dashed, updated activity time: " + userID);
    },
}

function PlaySoundForAll(soundName)
{
	local soundVariants = {
		"UI.BeepClear": ["ui/beepclear.wav", "ui/beepclear01.wav", "ui/beepclear02.wav"],
		"UI.BeepWarn": ["ui/beep22.wav", "ui/critical_event_1.wav"],
		"UI.GunDrop": ["ui/gift_pickup.wav"],
		"UI.Arithmetic.Final": ["ui/arithmetic_final.wav", "ui/fireworks_explosion_03.wav"]
	};
	local player = null;
	while (player = Entities.FindByClassname(player, "player"))
	{
		if (player && player.IsValid())
		{
			local soundsToTry = [soundName];
			if (soundName in soundVariants)
			{
				soundsToTry = soundVariants[soundName];
			}

			foreach (sound in soundsToTry)
			{
				try
				{
					EmitSoundOn(sound, player);
					break;
				}
				catch (error)
				{
				}
			}
		}
	}
}

function UpdateConfig(newSettings) {
    foreach (category, values in newSettings) {
        if (category in RespireDoubleJump.Config) {
            foreach (key, value in values) {
                if (key in RespireDoubleJump.Config[category]) {
                    RespireDoubleJump.Config[category][key] = value;
                }
            }
        }
    }
}

::RespireDoubleJump.Performance <- {
    thinkTime = 0,
    lastThinkDuration = 0,
    totalThinkCalls = 0,

    function TrackThinkPerformance() {
        local startTime = Time();
        if (this.thinkTime > 0) {
            this.lastThinkDuration = startTime - this.thinkTime;
            this.totalThinkCalls++;
        }
        this.thinkTime = startTime;
    }
}

RespireDoubleJump.Init <- function () {
    PrecacheSound(this.Config.SOUND.JUMP);
    __CollectEventCallbacks(this, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
    this.Log("Respire's Double Jump v2 Loaded (Modified by Corøna)", "INFO");
}

RespireDoubleJump.Init();