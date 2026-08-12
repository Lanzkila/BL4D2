// ============================================================================
//  propane_to_landmine.nut (visual explosion + manual damage)
//  - Replaces propane tanks with landmines on round start.
//  - Carryable (E), placeable (E), rotatable (R).
// ============================================================================

printl("[PropaneToLandmine] Loading external script...");

// ---- Global carried mines ----
if (!("PropaneToLandmine_CarriedMines" in getroottable())) {
    ::PropaneToLandmine_CarriedMines <- {};
}

// ---- Settings ----
if (!("PropaneToLandmineSettings" in getroottable())) {
    ::PropaneToLandmineSettings <- {
        replace_chance = 50,
        mine_damage = 1000,          // enough to kill commons
        mine_radius = 400
    };
}

// ---- Settings Loader ----
::PropaneToLandmineLoader <- {
    function SaveSettings() {
        local path = "landmine_item/settings.cfg";
        local content = "";
        content += "// Propane -> Landmine Replacer configuration\n";
        content += "// Edit the numbers after '=' to change values.\n\n";
        content += "replace_chance = " + ::PropaneToLandmineSettings.replace_chance + "\n";
        content += "mine_damage    = " + ::PropaneToLandmineSettings.mine_damage + "\n";
        content += "mine_radius    = " + ::PropaneToLandmineSettings.mine_radius + "\n";
        StringToFile(path, content);
        printl("[PropaneToLandmine] Settings saved to " + path);
    }

    function LoadSettings() {
        local path = "landmine_item/settings.cfg";
        local file = FileToString(path);
        if (file == null) {
            printl("[PropaneToLandmine] No settings file, creating defaults...");
            SaveSettings();
            return;
        }

        foreach (line in split(file, "\n")) {
            line = strip(line);
            if (line == "" || line.find("//") == 0) continue;

            local idx = line.find("=");
            if (idx == null) continue;

            local key = strip(line.slice(0, idx));
            local val = strip(line.slice(idx + 1));

            if (key == "replace_chance")
                ::PropaneToLandmineSettings.replace_chance = val.tointeger();
            else if (key == "mine_damage")
                ::PropaneToLandmineSettings.mine_damage = val.tointeger();
            else if (key == "mine_radius")
                ::PropaneToLandmineSettings.mine_radius = val.tointeger();
        }
        printl("[PropaneToLandmine] Settings loaded from " + path);
    }
};

// ---- Global explosion function ----
::PropaneToLandmine_ExplodeMine <- function(mine) {
    if (!mine || !mine.IsValid()) return;
    local origin = mine.GetOrigin();
    local scope = mine.GetScriptScope();
    local attacker = (scope && "Placer" in scope && scope.Placer && scope.Placer.IsValid()) ? scope.Placer : null;

    local damage = ::PropaneToLandmineSettings.mine_damage;
    local radius = ::PropaneToLandmineSettings.mine_radius;

    printl("[PropaneToLandmine] MINE DETONATED at " + origin + " (damage " + damage + ", radius " + radius + ")");

    // Remove from carried list
    local playerToRemove = null;
    foreach (p, m in ::PropaneToLandmine_CarriedMines) {
        if (m == mine) {
            playerToRemove = p;
            break;
        }
    }
    if (playerToRemove != null) {
        delete ::PropaneToLandmine_CarriedMines[playerToRemove];
    }

    mine.Kill();

    // ---- 1. Spawn visual explosion ----
    local explosion = SpawnEntityFromTable("env_explosion", {
        iMagnitude = 1,
        iRadiusOverride = radius,
        spawnflags = 2,          // no world damage
        origin = origin + Vector(0, 0, 40)
    });
    if (explosion && explosion.IsValid()) {
        DoEntFire("!self", "Explode", "", 0, attacker, explosion);
    }

    // ---- 2. Sound ----
    EmitAmbientSoundOn("weapons/hegrenade/explode3.wav", 1.0, 100, 100, mine);

    // ---- 3. Particles ----
    SpawnEntityFromTable("info_particle_system", {
        origin = origin,
        effect_name = "weapon_grenadelauncher_dirt",
        start_active = 1
    });

    // ---- 4. Apply damage to infected ----
    local ent = null;
    while (ent = Entities.FindByClassnameWithin(ent, "infected", origin, radius)) {
        if (ent && ent.IsValid() && NetProps.GetPropInt(ent, "m_lifeState") == 0) {
            ent.TakeDamage(damage, 4, attacker);
        }
    }

    ent = null;
    while (ent = Entities.FindByClassnameWithin(ent, "player", origin, radius)) {
        if (ent && ent.IsValid() && NetProps.GetPropInt(ent, "m_lifeState") == 0) {
            if (ent.GetZombieType() != 9) {
                ent.TakeDamage(damage, 4, attacker);
            }
        }
    }

    ent = null;
    while (ent = Entities.FindByClassnameWithin(ent, "witch", origin, radius)) {
        if (ent && ent.IsValid()) {
            ent.TakeDamage(damage, 4, attacker);
        }
    }

    ent = null;
    while (ent = Entities.FindByClassnameWithin(ent, "tank", origin, radius)) {
        if (ent && ent.IsValid()) {
            ent.TakeDamage(damage, 4, attacker);
        }
    }

    // ---- 5. Stagger survivors ----
    ent = null;
    while (ent = Entities.FindByClassnameWithin(ent, "player", origin, radius)) {
        if (ent && ent.IsValid() && ent.IsSurvivor() && NetProps.GetPropInt(ent, "m_lifeState") == 0) {
            ent.Stagger(origin);
        }
    }
};

// ---- Utility: Snap to ground ----
::PropaneToLandmine_SnapToGroundViaTrace <- function(ent, currentPos, heightOffset = 8.0) {
    local areasTable = {};
    NavMesh.GetNavAreasInRadius(currentPos, 32.0, areasTable);

    if (areasTable.len() > 0) {
        foreach (id, area in areasTable) {
            if (area && area.IsValid()) {
                local groundZ = area.GetZ(currentPos);
                ent.SetOrigin(Vector(currentPos.x, currentPos.y, groundZ + heightOffset));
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
        ent.SetVelocity(Vector(0,0,0));
        return true;
    }
    return false;
};

// ---- Landmine System ----
::PropaneToLandmineSystem <- {
    mineCounter = 0,

    function Precache() {
        if (!IsModelPrecached("models/props_buildables/mine_02.mdl")) PrecacheModel("models/props_buildables/mine_02.mdl");
        if (!IsSoundPrecached("weapons/hegrenade/explode3.wav")) PrecacheSound("weapons/hegrenade/explode3.wav");
        if (!IsModelPrecached("sprites/zerogxplode.spr")) PrecacheModel("sprites/zerogxplode.spr");
        if (!IsSoundPrecached("buttons/blip1.wav")) PrecacheSound("buttons/blip1.wav");
        if (!IsSoundPrecached("ui/beep07.wav")) PrecacheSound("ui/beep07.wav");
        if (!IsSoundPrecached("player/suit_denydevice.wav")) PrecacheSound("player/suit_denydevice.wav");
    },

    function SpawnMine(pos, angles = null) {
        if (!angles) angles = Vector(0, 0, 0);
        local id = ++mineCounter;

        local mine = SpawnEntityFromTable("prop_dynamic_override", {
            model = "models/props_buildables/mine_02.mdl",
            origin = pos,
            solid = 6,
            spawnflags = 0,
            targetname = "mine_" + id
        });
        if (!mine || !mine.IsValid()) return null;

        mine.SetAngles(angles);

        // Glow
        NetProps.SetPropInt(mine, "m_Glow.m_iGlowType", 3);
        NetProps.SetPropInt(mine, "m_Glow.m_nGlowRange", 150);
        NetProps.SetPropInt(mine, "m_Glow.m_glowColorOverride", 255 + (0 << 8) + (0 << 16));
        NetProps.SetPropInt(mine, "m_Glow.m_bFlashing", 0);

        // Damageable
        mine.SetHealth(50);
        NetProps.SetPropInt(mine, "m_takedamage", 2);

        // Script scope
        mine.ValidateScriptScope();
        local scope = mine.GetScriptScope();
        scope.CarriedBy <- null;
        scope.Placer <- null;
        scope.DetectionCooldown <- 0;
        scope.PickupCooldown <- 0;
        scope.RotCooldown <- 0;
        scope.MsgCooldown <- 0;
        scope.HasBeenPlaced <- false;
        scope.HasFlashedOnActivation <- false;
        scope.RotYaw <- 0.0;
        scope.parent <- this;
        scope.mine <- mine;
        scope.detectionRadius <- 60;

        scope.Think <- function() {
            return parent.ManageMineThink(self);
        };
        AddThinkToEnt(mine, "Think");

        return mine;
    },

    function ManageMineThink(mine) {
        if (!mine || !mine.IsValid()) return -1.0;

        local scope = mine.GetScriptScope();
        if (!scope || !("CarriedBy" in scope)) return -1.0;

        if (mine.GetHealth() <= 0) {
            ::PropaneToLandmine_ExplodeMine(mine);
            return -1.0;
        }

        // ---- NOT CARRIED ----
        if (scope.CarriedBy == null) {
            if (scope.HasBeenPlaced && !scope.HasFlashedOnActivation) {
                NetProps.SetPropInt(mine, "m_Glow.m_bFlashing", 0);
                scope.HasFlashedOnActivation = true;
                ClientPrint(null, DirectorScript.HUD_PRINTTALK, "\x04[Mine] \x05 A landmine has been armed!");
                scope.DetectionCooldown = Time() + 0.5;
                scope.PickupCooldown = Time() + 0.5;
            }

            // PICKUP
            if (Time() >= scope.PickupCooldown) {
                local player = null;
                while (player = Entities.FindByClassnameWithin(player, "player", mine.GetOrigin(), 120.0)) {
                    if (!player || !player.IsValid() || !player.IsSurvivor() || NetProps.GetPropInt(player, "m_lifeState") != 0)
                        continue;

                    local toMine = mine.GetOrigin() - player.EyePosition();
                    local dist3D = toMine.Length();
                    local diffZ = fabs(mine.GetOrigin().z - player.GetOrigin().z);

                    if (dist3D <= 100.0 && diffZ <= 100.0 && (player.GetButtonMask() & 32) != 0) {
                        if (player in ::PropaneToLandmine_CarriedMines) {
                            if (Time() >= scope.MsgCooldown) {
                                ClientPrint(player, DirectorScript.HUD_PRINTTALK, "\x04[Mine] \x05 You are already carrying a mine!");
                                scope.MsgCooldown = Time() + 1.5;
                            }
                            EmitAmbientSoundOn("player/suit_denydevice.wav", 1.0, 90, 100, player);
                            scope.PickupCooldown = Time() + 1.0;
                            break;
                        }

                        ClientPrint(player, DirectorScript.HUD_PRINTTALK, "\x04[Mine] \x05 You picked up a landmine.");
                        EmitAmbientSoundOn("buttons/blip1.wav", 1.0, 90, 160, player);

                        scope.CarriedBy = player;
                        ::PropaneToLandmine_CarriedMines[player] <- mine;
                        scope.RotYaw = player.EyeAngles().Yaw();
                        scope.HasBeenPlaced = false;
                        scope.HasFlashedOnActivation = false;
                        NetProps.SetPropInt(mine, "m_Glow.m_bFlashing", 0);
                        NetProps.SetPropInt(mine, "m_CollisionGroup", 1);
                        scope.PickupCooldown = Time() + 0.5;
                        break;
                    }
                }
            }

            // DETECTION
            if (scope.HasBeenPlaced && Time() >= scope.DetectionCooldown) {
                local origin = mine.GetOrigin();
                local rad = scope.detectionRadius;
                local infectedFound = false;

                local ent = null;
                while (ent = Entities.FindByClassnameWithin(ent, "infected", origin, rad)) {
                    if (ent && ent.IsValid() && NetProps.GetPropInt(ent, "m_lifeState") == 0) {
                        infectedFound = true; break;
                    }
                }
                if (!infectedFound) {
                    ent = null;
                    while (ent = Entities.FindByClassnameWithin(ent, "player", origin, rad)) {
                        if (ent && ent.IsValid() && NetProps.GetPropInt(ent, "m_lifeState") == 0) {
                            if (ent.GetZombieType() != 9) { infectedFound = true; break; }
                        }
                    }
                }
                if (!infectedFound) {
                    ent = null;
                    while (ent = Entities.FindByClassnameWithin(ent, "witch", origin, rad)) {
                        if (ent && ent.IsValid()) { infectedFound = true; break; }
                    }
                }
                if (!infectedFound) {
                    ent = null;
                    while (ent = Entities.FindByClassnameWithin(ent, "tank", origin, rad)) {
                        if (ent && ent.IsValid()) { infectedFound = true; break; }
                    }
                }

                if (infectedFound) {
                    ::PropaneToLandmine_ExplodeMine(mine);
                    return -1.0;
                }

                scope.DetectionCooldown = Time() + 0.05;
            }
        }

        // ---- CARRIED ----
        else {
            local carrier = scope.CarriedBy;

            if (!carrier.IsValid() || NetProps.GetPropInt(carrier, "m_lifeState") != 0) {
                ::PropaneToLandmine_SnapToGroundViaTrace(mine, mine.GetOrigin(), 8.0);
                scope.CarriedBy = null;
                if (carrier in ::PropaneToLandmine_CarriedMines)
                    delete ::PropaneToLandmine_CarriedMines[carrier];
                scope.HasBeenPlaced = true;
                scope.DetectionCooldown = Time() + 0.5;
                scope.PickupCooldown = Time() + 0.5;
                return 0.05;
            }

            // Rotation
            if ((carrier.GetButtonMask() & 8192) != 0 && Time() >= scope.RotCooldown) {
                scope.RotYaw = (scope.RotYaw + 45.0) % 360.0;
                mine.SetAngles(QAngle(0.0, scope.RotYaw, 0.0));
                scope.RotCooldown = Time() + 0.2;
            }

            // Follow
            local forwardVector = carrier.EyeAngles().Forward() * 45.0;
            mine.SetOrigin(carrier.GetOrigin() + forwardVector + Vector(0, 0, 35));

            // Place
            if ((carrier.GetButtonMask() & 32) != 0 && Time() >= scope.PickupCooldown) {
                if (::PropaneToLandmine_SnapToGroundViaTrace(mine, mine.GetOrigin(), 8.0)) {
                    EmitAmbientSoundOn("ui/beep07.wav", 1.0, 90, 100, carrier);
                    scope.RotYaw = carrier.EyeAngles().Yaw();
                    mine.SetAngles(QAngle(0.0, scope.RotYaw, 0.0));
                    scope.Placer = carrier;
                    scope.CarriedBy = null;
                    if (carrier in ::PropaneToLandmine_CarriedMines)
                        delete ::PropaneToLandmine_CarriedMines[carrier];
                    scope.HasBeenPlaced = true;
                    scope.HasFlashedOnActivation = false;
                    scope.DetectionCooldown = Time() + 0.5;
                    scope.PickupCooldown = Time() + 0.5;
                    NetProps.SetPropInt(mine, "m_CollisionGroup", 0);
                } else {
                    scope.PickupCooldown = Time() + 0.5;
                }
            }
        }

        return 0.05;
    },

    function OnRoundStart() {
        if (this._done) return;
        this._done = true;

        ::PropaneToLandmine_CarriedMines = {};

        local chance = ::PropaneToLandmineSettings.replace_chance;
        local propaneModel = "models/props_junk/propanecanister001a.mdl";

        local tanks = [];
        local ent = null;
        while ((ent = Entities.FindByModel(ent, propaneModel)) != null) {
            tanks.push({
                ent = ent,
                pos = ent.GetOrigin(),
                angles = ent.GetAngles()
            });
        }

        local total = tanks.len();
        local replaced = 0;
        local spawned = 0;

        foreach (t in tanks) {
            if (RandomInt(1, 100) <= chance) {
                if (t.ent && t.ent.IsValid()) {
                    local pos = t.ent.GetOrigin();
                    local angles = t.ent.GetAngles();
                    t.ent.Kill();
                    replaced++;

                    if (this.SpawnMine(pos, angles) != null)
                        spawned++;
                }
            }
        }

        printl("[PropaneToLandmine] Found " + total + " propane tank(s). Replaced " + replaced + ", spawned " + spawned + " landmine(s).");
    }
};

// ---- Event handlers registration ----
::PropaneToLandmine_EventHandlers <- {
    function OnGameEvent_round_start(params) {
        ::PropaneToLandmineSystem._done <- false;
        EntFire("worldspawn", "RunScriptCode", "::PropaneToLandmineSystem.OnRoundStart();", 0.2);
    },

    function OnGameEvent_player_death(params) {
        if ("userid" in params) {
            local player = GetPlayerFromUserID(params.userid);
            if (player && player.IsSurvivor()) {
                if (player in ::PropaneToLandmine_CarriedMines) {
                    local mine = ::PropaneToLandmine_CarriedMines[player];
                    if (mine && mine.IsValid()) {
                        ::PropaneToLandmine_SnapToGroundViaTrace(mine, mine.GetOrigin(), 8.0);
                        local scope = mine.GetScriptScope();
                        if (scope) {
                            scope.CarriedBy = null;
                            scope.HasBeenPlaced = true;
                            scope.HasFlashedOnActivation = false;
                        }
                    }
                    delete ::PropaneToLandmine_CarriedMines[player];
                }
            }
        }
    }
};

// Automatic Inisialisasi Apabila Di-include
::PropaneToLandmineLoader.LoadSettings();
::PropaneToLandmineSystem.Precache();
__CollectEventCallbacks(::PropaneToLandmine_EventHandlers, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);

printl("[PropaneToLandmine] Script successfully loaded & event listeners registered.");
