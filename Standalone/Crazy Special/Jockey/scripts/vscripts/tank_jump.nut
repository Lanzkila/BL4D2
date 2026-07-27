if (!Entities.FindByName(null, "tank_doublejump_timer")) {
    SpawnEntityFromTable("logic_timer", {
        targetname = "tank_doublejump_timer",
        RefireTime = 0.05,
        OnTimer = "!self,RunScriptCode,TankDoubleJump.Think()"
    });
}

if (!Entities.FindByName(null, "tank_doublejump_cleanup_timer")) {
    SpawnEntityFromTable("logic_timer", {
        targetname = "tank_doublejump_cleanup_timer",
        RefireTime = 30.0,
        OnTimer = "!self,RunScriptCode,TankDoubleJump.PeriodicCleanup()"
    });
}

::TankDoubleJump <- {
    Config = {
        SOUND = {
            JUMP = "player/jumplanding_zombie.wav"
        },

        JUMP_SETTINGS = {
            BASE_FORCE = 370,
            MIN_FORCE = 300,
            MAX_FORCE = 450,
            HEALTH_SCALING = false,
            MAX_JUMPS = 1
        },

        TIMING = {
            THINK_INTERVAL = 0.05,
            CLEANUP_INTERVAL = 30.0,
            JUMP_DELAY = 0.05
        },

        REQUIREMENTS = {
            MIN_HEALTH = 15,
            ALLOW_WHILE_CROUCHED = false
        },

        DEBUG = {
            ENABLED = false
        },

        CONSTANTS = {
            IN_JUMP = 2,
            INVALID_GROUND_ENTITY = -1
        }
    },

    PLAYER_STATE = {},
    AIRBORNE_PLAYERS = {},

    function Log(message, level = "DEBUG") {
        if (this.Config.DEBUG.ENABLED || level != "DEBUG") {
            //printl("[Tank Double Jump " + level + "] " + message);
        }
    },

    function OnGameEvent_player_jump(params) {
        this.HandleTankJump(params.userid);
    },

    function OnGameEvent_player_falldamage(params) {
        this.HandleTankLand(params.userid);
    },

    function OnGameEvent_tank_spawn(params) {
        local player = GetPlayerFromUserID(params.userid);
        if (player && this.IsTank(player)) {
            this.InitTankState(params.userid);
            ClientPrint(player, 3, "\x05[TIP]" +" \x01You can" + "\x03 double jump" + "\x01" + " by pressing SPACE on air!");
            EmitSoundOn("UI.BeepClear",player);
        }
    },

    function OnGameEvent_player_death(params) {
        if ("userid" in params) {
            local userID = params.userid;
            local player = GetPlayerFromUserID(userID);

            if (player && this.IsTank(player)) {
                this.CleanupTankState(userID);
            }
        }
    },

    function IsTank(player) {
        return player && player.IsValid() && player.GetZombieType() == 8;
    },

    function InitTankState(userID) {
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
    },

    function CleanupTankState(userID) {
        if (userID in this.PLAYER_STATE) {
            delete this.PLAYER_STATE[userID];
        }
        if (userID in this.AIRBORNE_PLAYERS) {
            delete this.AIRBORNE_PLAYERS[userID];
        }
    },

    function ResetTankState(userID) {
        local player = GetPlayerFromUserID(userID);
        if (this.IsValidTank(player)) {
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
        } else {
            this.CleanupTankState(userID);
        }
    },

    function HandleTankJump(userID) {
        local player = GetPlayerFromUserID(userID);
        if (!player || !this.IsTank(player)) {
            return;
        }

        if (!(userID in this.PLAYER_STATE)) {
            this.InitTankState(userID);
        }

        local state = this.PLAYER_STATE[userID];
        state.initialJumpTime = Time();
        state.canDoubleJump = player.GetHealth() > this.Config.REQUIREMENTS.MIN_HEALTH;
        state.hasDoubleJumped = false;
        state.loggedGroundStatus = false;
        state.lastActivityTime = Time();
        this.AIRBORNE_PLAYERS[userID] <- true;
    },

    function HandleTankLand(userID) {
        local player = GetPlayerFromUserID(userID);
        if (!this.IsValidTank(player)) {
            this.CleanupTankState(userID);
            return;
        }

        if (userID in this.AIRBORNE_PLAYERS) {
            delete this.AIRBORNE_PLAYERS[userID];
            if (userID in this.PLAYER_STATE) {
                this.PLAYER_STATE[userID].lastActivityTime = Time();
                this.PLAYER_STATE[userID].canDoubleJump = true;
                this.PLAYER_STATE[userID].hasDoubleJumped = false;
            }
        }
    },

    function HandleTankDoubleJump(player) {
        try {
            if (!this.IsValidTank(player)) return;

            local velocity = player.GetVelocity();
            local currentHealth = player.GetHealth();
            local adjustedForce = this.Config.JUMP_SETTINGS.BASE_FORCE;

            if (this.Config.JUMP_SETTINGS.HEALTH_SCALING) {
                local healthPercentage = currentHealth / player.GetMaxHealth();
                local forceRange = this.Config.JUMP_SETTINGS.MAX_FORCE - this.Config.JUMP_SETTINGS.MIN_FORCE;
                adjustedForce = this.Config.JUMP_SETTINGS.MIN_FORCE + (forceRange * healthPercentage);

                adjustedForce = max(this.Config.JUMP_SETTINGS.MIN_FORCE,
                                  min(this.Config.JUMP_SETTINGS.MAX_FORCE, adjustedForce));

            }

            velocity.z = adjustedForce;
            player.SetVelocity(velocity);

            NetProps.SetPropFloat(player, "localdata.m_Local.m_flFallVelocity", 0.0);

            if (!EmitSoundOn(this.Config.SOUND.JUMP, player)) {
            }

        } catch (error) {
        }
    },

    function IsTankMidair(player) {
        return NetProps.GetPropInt(player, "m_hGroundEntity") == this.Config.CONSTANTS.INVALID_GROUND_ENTITY;
    },

    function Think() {
        local currentTime = Time();
        local playersToRemove = [];
        local playersToUpdate = {};

        foreach (userID, _ in this.AIRBORNE_PLAYERS) {
            if (!(userID in this.PLAYER_STATE)) {
                this.InitTankState(userID);
                continue;
            }

            local player = GetPlayerFromUserID(userID);
            if (!this.IsValidTank(player)) {
                playersToRemove.append(userID);
                continue;
            }

            playersToUpdate[userID] <- {
                player = player,
                state = this.PLAYER_STATE[userID],
                buttons = player.GetButtonMask(),
                onGround = !this.IsTankMidair(player)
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
                    state.canDoubleJump = data.player.GetHealth() > this.Config.REQUIREMENTS.MIN_HEALTH;
                    state.hasDoubleJumped = false;
                    state.jumpCount = 0;
                    state.loggedGroundStatus = true;
                }
                playersToRemove.append(userID);
            } else {
                state.loggedGroundStatus = false;
                if (this.CheckTankDoubleJumpConditions(state, currentTime)) {
                    this.HandleTankDoubleJump(data.player);
                    state.hasDoubleJumped = true;
                    state.jumpCount++;
                }
            }

            state.lastJumpButtonState = state.currentJumpButtonState;
            state.lastActivityTime = currentTime;
        }

        foreach (userID in playersToRemove) {
            delete this.AIRBORNE_PLAYERS[userID];
        }
    },

    function CheckTankDoubleJumpConditions(state, currentTime) {
        if (currentTime - state.initialJumpTime <= this.Config.TIMING.JUMP_DELAY) return false;
        return state.canDoubleJump &&
               !state.hasDoubleJumped &&
               state.currentJumpButtonState &&
               !state.lastJumpButtonState;
    },

    function IsValidTank(player) {
        return player &&
               player.IsValid() &&
               this.IsTank(player) &&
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
            if (!this.IsValidTank(player)) {
                this.CleanupTankState(userID);
            } else if (currentTime - state.lastActivityTime > this.Config.TIMING.CLEANUP_INTERVAL) {
                if (!(userID in this.AIRBORNE_PLAYERS)) {
                    playersToReset.append(userID);
                }
            }
        }

        foreach (userID in playersToReset) {
            this.ResetTankState(userID);
        }

    },

    function DashingConnection(userID) {
        if (!(userID in this.PLAYER_STATE)) {
            this.InitTankState(userID);
        }

        local state = this.PLAYER_STATE[userID];
        state.initialJumpTime = Time();
        state.lastActivityTime = Time();
        this.AIRBORNE_PLAYERS[userID] <- true;
    },
}

function UpdateTankDoubleJumpConfig(newSettings) {
    foreach (category, values in newSettings) {
        if (category in TankDoubleJump.Config) {
            foreach (key, value in values) {
                if (key in TankDoubleJump.Config[category]) {
                    TankDoubleJump.Config[category][key] = value;
                }
            }
        }
    }
}

::TankDoubleJump.Performance <- {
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

TankDoubleJump.Init <- function () {
    PrecacheSound(this.Config.SOUND.JUMP);
    __CollectEventCallbacks(this, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
    this.Log("Tank Double Jump Loaded", "INFO");
}

TankDoubleJump.Init();