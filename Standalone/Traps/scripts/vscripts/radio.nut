// ============================================================================
//  OXYGEN TANK → RADIO REPLACER (Module / Include Ready)
//  - Replaces oxygen tanks with radios
//  - Radio is carryable/placeable, attracts infected, uses configurable duration/uses
//  - Prevents carrying radio with landmines or incendiary bombs
//  - Uses EmitAmbientSoundOn and StopAmbientSoundOn
//  ============================================================================

if (!("OxygenToRadioSystem" in getroottable()))
{
    ::OxygenToRadioSystem <- {

        Config = {
            replace_chance = 50,
            radio_uses = 1,
            radio_duration_min = 30,
            radio_duration_max = 30,
            radio_glow_range = 150,
            radio_sounds = [
                "music/flu/jukebox/all_i_want_for_xmas.wav",
                "music/flu/jukebox/badman.wav",
                "music/flu/jukebox/midnightride.wav",
                "music/flu/jukebox/portal_still_alive.wav",
                "music/flu/jukebox/re_your_brains.wav"
            ]
        },

        ModelRadio = "models/props/cs_office/radio.mdl",
        ModelOxygen = "models/props_equipment/oxygentank01.mdl",

        processedTanks = {},
        radioList = {},
        carriedRadios = {},
        _initialized = false,

        // ---- Save/Load settings ----
        function SaveSettings() {
            local path = "oxygen_to_radio/settings.cfg";
            local content = "";
            content += "// Oxygen Tank → Radio Replacer Settings\n";
            content += "replace_chance = " + this.Config.replace_chance + "\n";
            content += "radio_uses = " + this.Config.radio_uses + "\n";
            content += "radio_duration_min = " + this.Config.radio_duration_min + "\n";
            content += "radio_duration_max = " + this.Config.radio_duration_max + "\n";
            content += "radio_glow_range = " + this.Config.radio_glow_range + "\n";
            StringToFile(path, content);
            printl("[OxygenToRadio] Settings saved to " + path);
        },

        function LoadSettings() {
            local path = "oxygen_to_radio/settings.cfg";
            local file = FileToString(path);
            if (file == null) {
                printl("[OxygenToRadio] No settings file, creating defaults...");
                this.SaveSettings();
                return;
            }
            foreach (line in split(file, "\n")) {
                line = strip(line);
                if (line == "" || line.find("//") == 0) continue;
                local idx = line.find("=");
                if (idx == null) continue;
                local key = strip(line.slice(0, idx));
                local val = strip(line.slice(idx + 1));
                if (key in this.Config) {
                    this.Config[key] = val.tointeger();
                }
            }
            printl("[OxygenToRadio] Settings loaded from " + path);
        },

        // ---- Precache ----
        function Precache() {
            if (!IsModelPrecached(this.ModelRadio)) PrecacheModel(this.ModelRadio);
            if (!IsSoundPrecached("buttons/blip1.wav")) PrecacheSound("buttons/blip1.wav");
            if (!IsSoundPrecached("ui/beep07.wav")) PrecacheSound("ui/beep07.wav");
            if (!IsSoundPrecached("player/suit_denydevice.wav")) PrecacheSound("player/suit_denydevice.wav");
            foreach (snd in this.Config.radio_sounds) {
                if (!IsSoundPrecached(snd)) {
                    PrecacheSound(snd);
                    printl("[OxygenToRadio] PrecacheSound: " + snd);
                }
            }
            PrecacheEntityFromTable({ classname = "scripted_item_drop" });
        },

        // ---- Stop sound on radio ----
        function StopRadioSound(radio, soundName) {
            if (!radio || !radio.IsValid()) return;
            if (soundName != null && soundName != "") {
                StopAmbientSoundOn(soundName, radio);
                printl("[OxygenToRadio] Stopped sound: " + soundName);
            }
        },

        // ---- Snap to ground ----
        function SnapToGroundViaTrace(ent, currentPos, heightOffset = 8.0) {
            local areasTable = {};
            NavMesh.GetNavAreasInRadius(currentPos, 32.0, areasTable);

            if (areasTable.len() > 0) {
                foreach (id, area in areasTable) {
                    if (area && area.IsValid()) {
                        local groundZ = area.GetZ(currentPos);
                        ent.SetOrigin(Vector(currentPos.x, currentPos.y, groundZ + heightOffset));
                        NetProps.SetPropInt(ent, "m_CollisionGroup", 0);
                        return true;
                    }
                }
            }

            local traceTable = {
                start = currentPos,
                end = currentPos - Vector(0, 0, 4096.0),
                mask = TRACE_MASK_PLAYER_SOLID,
                ignore = ent
            };

            if (TraceLine(traceTable) && ("hit" in traceTable) && traceTable.hit && ("pos" in traceTable)) {
                ent.SetOrigin(traceTable.pos + Vector(0, 0, heightOffset));
                NetProps.SetPropInt(ent, "m_CollisionGroup", 0);
                ent.SetVelocity(Vector(0,0,0));
                return true;
            }
            return false;
        },

        // ---- Check if player is carrying any custom item ----
        function IsSurvivorCarryingAnyCustomItem(player) {
            local ent = null;
            while (ent = Entities.FindByClassname(ent, "prop_physics")) {
                if (!ent.IsValid()) continue;
                ent.ValidateScriptScope();
                local scope = ent.GetScriptScope();
                if (scope && "CarriedBy" in scope && scope.CarriedBy == player) {
                    return true;
                }
            }
            ent = null;
            while (ent = Entities.FindByClassname(ent, "scripted_item_drop")) {
                if (!ent.IsValid()) continue;
                ent.ValidateScriptScope();
                local scope = ent.GetScriptScope();
                if (scope && "CarriedBy" in scope && scope.CarriedBy == player) {
                    return true;
                }
            }
            return false;
        },

        // ---- Spawn a radio ----
        function SpawnRadio(pos, angles = null) {
            if (!angles) angles = Vector(0, 0, 0);
            if (this.Config.replace_chance == 0) return null;

            local radio = SpawnEntityFromTable("scripted_item_drop", {
                origin = pos,
                model = this.ModelRadio,
                angles = angles
            });
            if (!radio || !radio.IsValid()) return null;

            radio.SetModel(this.ModelRadio);
            NetProps.SetPropInt(radio, "m_Glow.m_iGlowType", 3);
            NetProps.SetPropInt(radio, "m_Glow.m_nGlowRange", this.Config.radio_glow_range);
            NetProps.SetPropInt(radio, "m_Glow.m_glowColorOverride", 0 + (200 << 8) + (255 << 16));
            NetProps.SetPropInt(radio, "m_Glow.m_bFlashing", 0);

            radio.ValidateScriptScope();
            local scope = radio.GetScriptScope();
            scope.CarriedBy <- null;
            scope.Cooldown <- 0;
            scope.RotCooldown <- 0;
            scope.MsgCooldown <- 0;
            scope.HasBeenPlaced <- false;
            scope.NextSoundTime <- 0;
            scope.CurrentPlayingSound <- null;
            scope.LifeEndTime <- 0;
            scope.HasFlashedOnActivation <- false;
            scope.UsesLeft <- this.Config.radio_uses;
            scope.RotYaw <- 0.0;
            scope.DurationMin <- this.Config.radio_duration_min;
            scope.DurationMax <- this.Config.radio_duration_max;
            scope.parent <- this;

            scope.Pensar <- function() {
                return parent.ManageRadioThink(self);
            };
            AddThinkToEnt(radio, "Pensar");

            this.radioList[radio.GetEntityIndex()] <- radio;
            printl("[OxygenToRadio] Radio spawned at " + pos);
            return radio;
        },

        // ---- Radio think ----
        function ManageRadioThink(radio) {
            if (!radio || !radio.IsValid()) return -1.0;

            local scope = radio.GetScriptScope();
            if (!scope || !("CarriedBy" in scope)) return -1.0;

            // ---- NOT CARRIED ----
            if (scope.CarriedBy == null) {
                if (scope.HasBeenPlaced) {
                    if (!scope.HasFlashedOnActivation) {
                        NetProps.SetPropInt(radio, "m_Glow.m_bFlashing", 1);
                        scope.HasFlashedOnActivation = true;
                        ClientPrint(null, DirectorScript.HUD_PRINTTALK, "\x04[Radio] \x05 A radio has been placed! (Uses left: " + scope.UsesLeft + ")");
                    }

                    // Timer for each use
                    if (scope.LifeEndTime == 0) {
                        local duration = RandomInt(scope.DurationMin, scope.DurationMax);
                        scope.LifeEndTime = Time() + duration;
                        printl("[OxygenToRadio] Radio use started, duration: " + duration);
                    } else if (Time() >= scope.LifeEndTime) {
                        // Use expired – consume a use and STOP SOUND
                        if (scope.CurrentPlayingSound != null) {
                            this.StopRadioSound(radio, scope.CurrentPlayingSound);
                            scope.CurrentPlayingSound = null;
                        }

                        if (scope.UsesLeft > 0) {
                            scope.UsesLeft -= 1;
                        }

                        if (scope.UsesLeft <= 0) {
                            ClientPrint(null, DirectorScript.HUD_PRINTTALK, "\x04[Radio] \x05 The radio has run out of uses.");
                            this.StopRadioSound(radio, scope.CurrentPlayingSound);
                            radio.Kill();
                            local idx = radio.GetEntityIndex();
                            if (idx in this.radioList) delete this.radioList[idx];
                            return -1.0;
                        } else {
                            ClientPrint(null, DirectorScript.HUD_PRINTTALK, "\x04[Radio] \x05 The radio went quiet. Uses remaining: " + scope.UsesLeft);
                            scope.LifeEndTime = 0;
                            scope.HasFlashedOnActivation = false;
                            NetProps.SetPropInt(radio, "m_Glow.m_bFlashing", 0);
                            scope.HasBeenPlaced = false;
                            scope.HasFlashedOnActivation = false;
                            scope.LifeEndTime = 0;
                            NetProps.SetPropInt(radio, "m_Glow.m_bFlashing", 1);
                        }
                    }
                }

                // ---- Audio and zombie attraction ----
                if (scope.HasBeenPlaced && scope.LifeEndTime > 0) {
                    if (Time() >= scope.NextSoundTime) {
                        if (scope.CurrentPlayingSound != null) {
                            this.StopRadioSound(radio, scope.CurrentPlayingSound);
                            scope.CurrentPlayingSound = null;
                        }

                        local soundList = this.Config.radio_sounds;
                        if (soundList.len() > 0) {
                            local randomIndex = RandomInt(0, soundList.len() - 1);
                            local randomSound = soundList[randomIndex];
                            printl("[OxygenToRadio] Selecting sound: " + randomSound + " (index " + randomIndex + ")");
                            if (!IsSoundPrecached(randomSound)) {
                                PrecacheSound(randomSound);
                            }
                            EmitAmbientSoundOn(randomSound, 0.54, 81, 100, radio);
                            printl("[OxygenToRadio] Emitted sound: " + randomSound);
                            scope.CurrentPlayingSound = randomSound;
                            local soundDuration = GetSoundDuration(randomSound, this.ModelRadio);
                            if (soundDuration <= 0.0) soundDuration = 3.0;
                            scope.NextSoundTime = Time() + soundDuration;
                            printl("[OxygenToRadio] Sound duration: " + soundDuration + ", next sound at: " + scope.NextSoundTime);
                        } else {
                            scope.NextSoundTime = Time() + 3.0;
                        }
                    }

                    if (scope.CurrentPlayingSound != null) {
                        if (!("NextAIBotTime" in scope)) scope.NextAIBotTime <- 0.0;
                        if (Time() >= scope.NextAIBotTime) {
                            local radioPos = radio.GetOrigin();
                            local infected = null;
                            while (infected = Entities.FindByClassnameWithin(infected, "infected", radioPos, 750.0)) {
                                if (infected && infected.IsValid() && NetProps.GetPropInt(infected, "m_lifeState") == 0) {
                                    CommandABot({
                                        bot = infected,
                                        cmd = DirectorScript.BOT_CMD_ATTACK,
                                        target = radio
                                    });
                                }
                            }
                            scope.NextAIBotTime = Time() + 1.0;
                        }
                    } else {
                        scope.NextAIBotTime = 0.0;
                    }
                }

                // ---- Pickup logic ----
                if (Time() >= scope.Cooldown) {
                    local player = null;
                    while (player = Entities.FindByClassnameWithin(player, "player", radio.GetOrigin(), 90.0)) {
                        if (!player.IsSurvivor() || NetProps.GetPropInt(player, "m_lifeState") != 0) continue;
                        local toRadio = radio.GetOrigin() - player.EyePosition();
                        local dist3D = toRadio.Length();
                        local diffZ = fabs(radio.GetOrigin().z - player.GetOrigin().z);

                        if (dist3D <= 85.0 && diffZ <= 80.0 && (player.GetButtonMask() & 32) != 0) {
                            if (this.IsSurvivorCarryingAnyCustomItem(player)) {
                                if (Time() >= scope.MsgCooldown) {
                                    ClientPrint(player, DirectorScript.HUD_PRINTTALK, "\x04[Radio] \x05 You are already carrying an item!");
                                    scope.MsgCooldown = Time() + 1.5;
                                }
                                EmitAmbientSoundOn("player/suit_denydevice.wav", 1.0, 90, 100, player);
                                scope.Cooldown = Time() + 1.0;
                                break;
                            }

                            ClientPrint(player, DirectorScript.HUD_PRINTTALK, "\x04[Radio] \x05 You picked up the radio. (Uses left: " + scope.UsesLeft + ")");

                            if (scope.CurrentPlayingSound != null) {
                                this.StopRadioSound(radio, scope.CurrentPlayingSound);
                                scope.CurrentPlayingSound = null;
                            }

                            scope.LifeEndTime = 0;
                            scope.HasFlashedOnActivation = false;
                            NetProps.SetPropInt(radio, "m_Glow.m_bFlashing", 0);

                            EmitAmbientSoundOn("buttons/blip1.wav", 1.0, 90, 160, player);
                            scope.CarriedBy = player;
                            this.carriedRadios[player] <- radio;
                            scope.RotYaw = player.EyeAngles().Yaw();
                            NetProps.SetPropInt(radio, "m_CollisionGroup", 1);
                            scope.Cooldown = Time() + 0.5;
                            break;
                        }
                    }
                }
            }

            // ---- CARRIED ----
            else {
                local carrier = scope.CarriedBy;
                if (!carrier.IsValid() || NetProps.GetPropInt(carrier, "m_lifeState") != 0) {
                    if (!this.SnapToGroundViaTrace(radio, radio.GetOrigin())) {
                        radio.SetOrigin(radio.GetOrigin() - Vector(0, 0, 35.0));
                        NetProps.SetPropInt(radio, "m_CollisionGroup", 0);
                    }
                    scope.CarriedBy = null;
                    if (carrier in this.carriedRadios) delete this.carriedRadios[carrier];
                    scope.HasBeenPlaced = true;
                    scope.NextSoundTime = Time();
                    scope.LifeEndTime = 0;
                    scope.Cooldown = Time() + 0.5;
                } else {
                    // Rotation
                    if ((carrier.GetButtonMask() & 8192) != 0 && Time() >= scope.RotCooldown) {
                        scope.RotYaw = (scope.RotYaw + 45.0) % 360.0;
                        radio.SetAngles(QAngle(0.0, scope.RotYaw, 0.0));
                        scope.RotCooldown = Time() + 0.2;
                    }

                    // Follow carrier
                    local forwardVector = carrier.EyeAngles().Forward() * 45.0;
                    radio.SetOrigin(carrier.GetOrigin() + forwardVector + Vector(0, 0, 35));

                    // Place
                    if (Time() >= scope.Cooldown && (carrier.GetButtonMask() & 32) != 0) {
                        if (this.SnapToGroundViaTrace(radio, radio.GetOrigin())) {
                            EmitAmbientSoundOn("ui/beep07.wav", 1.0, 90, 100, carrier);
                            scope.RotYaw = carrier.EyeAngles().Yaw();
                            radio.SetAngles(QAngle(0.0, scope.RotYaw, 0.0));
                            scope.CarriedBy = null;
                            if (carrier in this.carriedRadios) delete this.carriedRadios[carrier];
                            scope.HasBeenPlaced = true;
                            scope.NextSoundTime = Time();
                            scope.LifeEndTime = 0;
                            scope.Cooldown = Time() + 0.5;
                            NetProps.SetPropInt(radio, "m_CollisionGroup", 0);
                        } else {
                            scope.Cooldown = Time() + 0.5;
                        }
                    }
                }
            }

            return 0.05;
        },

        // ---- Round start: replace oxygen tanks ----
        function OnGameEvent_round_start(params) {
            printl("[OxygenToRadio] Round start – initialising.");
            this.LoadSettings();
            this.Precache();
            this.processedTanks.clear();
            this.radioList.clear();
            this.carriedRadios.clear();

            EntFire("worldspawn", "RunScriptCode", "OxygenToRadioSystem.DoReplacement()", 0.5, null);
        },

        function DoReplacement() {
            local chance = this.Config.replace_chance;
            local tankModel = this.ModelOxygen;

            local tanks = [];
            local ent = null;
            while ((ent = Entities.FindByModel(ent, tankModel)) != null) {
                tanks.push({
                    ent = ent,
                    pos = ent.GetOrigin(),
                    angles = ent.GetAngles()
                });
            }

            local total = tanks.len();
            local replaced = 0;

            foreach (t in tanks) {
                if (RandomInt(1, 100) <= chance) {
                    if (t.ent && t.ent.IsValid()) {
                        local pos = t.ent.GetOrigin();
                        local angles = t.ent.GetAngles();
                        t.ent.Kill();
                        replaced++;
                        this.SpawnRadio(pos, angles);
                    }
                }
            }

            printl("[OxygenToRadio] Found " + total + " oxygen tanks.");
            printl("[OxygenToRadio] Replaced " + replaced + " with radios (chance = " + chance + "%).");
            printl("[OxygenToRadio] " + (total - replaced) + " oxygen tanks left untouched.");
        },

        // ---- Auto Initialization method ----
        function Init() {
            if (this._initialized) return;
            this._initialized = true;

            this.LoadSettings();
            __CollectEventCallbacks(this, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
            printl("[OxygenToRadio] Module successfully initialized.");
        }
    };

    // Auto-exec initialization on include
    ::OxygenToRadioSystem.Init();
}
