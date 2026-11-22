// Kirin Survivor Ladder.
// Restored from the original Proses Pindah script structure, with a safe
// update: gameplay triggers are preserved and inspected, never killed.

if (!("KirinSurvivorLadders" in getroottable()))
{
    ::KirinSurvivorLadders <-
    {
        // Visible Coop marker restored from the earlier working ladder revision.
        // This is separate from ladder access and never changes gameplay triggers.
        LaserMarkers = {},

        function IsExplorationMode()
        {
            local mode = Convars.GetStr("mp_gamemode");
            return mode == "coop" || mode == "realism" || mode == "kirin_nowalls";
        },

        function LadderLaserPosition(ladder)
        {
            // Official func_simpleladder origins can be zero; use their world-space netprops.
            local pos = null;
            try { pos = NetProps.GetPropVector(ladder, "m_vecSpecifiedSurroundingMaxs"); }
            catch (err) { pos = null; }

            if (pos == null || (pos.x == 0 && pos.y == 0 && pos.z == 0))
            {
                try { pos = NetProps.GetPropVector(ladder, "m_vecMins"); }
                catch (err) { pos = null; }
            }

            if (pos == null || (pos.x == 0 && pos.y == 0 && pos.z == 0))
                return null;

            try
            {
                local normal = NetProps.GetPropVector(ladder, "m_climbableNormal");
                pos = pos + Vector(normal.x * 8, normal.y * 8, 0);
            }
            catch (err) {}

            return pos;
        },

        function LadderLaserRange(ladder, center)
        {
            local height = 160;
            local low = center.z - height * 0.5;
            local high = center.z + height * 0.5;

            try
            {
                local mins = NetProps.GetPropVector(ladder, "m_vecMins");
                local maxs = NetProps.GetPropVector(ladder, "m_vecMaxs");
                if (maxs.z - mins.z >= 48 && maxs.z - mins.z <= 2048 &&
                    center.z >= mins.z - 128 && center.z <= maxs.z + 128)
                {
                    low = mins.z;
                    high = maxs.z;
                }
            }
            catch (err) {}

            return [low, high];
        },

        function ShowMarker(ladder)
        {
            if (!this.IsExplorationMode())
                return;

            local key = ladder.GetEntityIndex().tostring();
            if (key in this.LaserMarkers)
            {
                local oldBeam = this.LaserMarkers[key];
                if (oldBeam != null && oldBeam.IsValid())
                    return;
                delete this.LaserMarkers[key];
            }

            local pos = this.LadderLaserPosition(ladder);
            if (pos == null)
            {
                printl("[Kirin Ladders] No usable location for claw marker #" + key);
                return;
            }

            local span = this.LadderLaserRange(ladder, pos);
            local bottom = Vector(pos.x, pos.y, span[0]);
            local top = Vector(pos.x, pos.y, span[1]);
            local prefix = "kirin_laser_" + key + "_";
            local startName = prefix + "bottom";
            local endName = prefix + "top";

            local startEnt = SpawnEntityFromTable("info_target",
            {
                targetname = startName,
                origin = bottom
            });
            local endEnt = SpawnEntityFromTable("info_target",
            {
                targetname = endName,
                origin = top
            });

            if (startEnt == null || endEnt == null)
            {
                printl("[Kirin Ladders] Could not create claw marker endpoints #" + key);
                return;
            }

            local beam = SpawnEntityFromTable("env_beam",
            {
                targetname = prefix + "beam",
                origin = bottom,
                LightningStart = startName,
                LightningEnd = endName,
                texture = "sprites/laserbeam.vmt",
                rendercolor = "0 255 255",
                renderamt = 230,
                renderfx = 0,
                BoltWidth = 8,
                TextureScroll = 5,
                NoiseAmplitude = 0,
                life = 0,
                damage = 0,
                spawnflags = 1
            });

            if (beam != null && beam.IsValid())
            {
                this.LaserMarkers[key] <- beam;
                printl("[Kirin Ladders] Claw marker restored for ladder #" + key);
            }
            else
            {
                printl("[Kirin Ladders] Could not spawn claw marker beam #" + key);
            }
        },

        function ApplyLadders()
        {
            local ladder = null;
            local changed = 0;
            local failed = 0;

            while ((ladder = Entities.FindByClassname(ladder, "func_simpleladder")) != null)
            {
                if (!ladder.IsValid())
                    continue;

                try
                {
                    // 0 = both teams. Do not make ladders survivor-only/infected-only.
                    ladder.__KeyValueFromInt("team", 0);

                    if (NetProps.HasProp(ladder, "m_iTeamNum"))
                        NetProps.SetPropInt(ladder, "m_iTeamNum", 0);

                    changed++;
                }
                catch (err)
                {
                    failed++;
                    printl("[Kirin Ladders] Ladder #" + ladder.GetEntityIndex() +
                        " failed to update: " + err);
                }

                // Visual marker is best-effort; a marker error must not affect climbing.
                try { this.ShowMarker(ladder); }
                catch (err) { printl("[Kirin Ladders] Claw marker error: " + err); }
            }

            printl("[Kirin Ladders] " + changed +
                " func_simpleladder entities enabled for both teams; failed=" + failed + ".");
        },

        function PreserveGameplayTriggers()
        {
            // These four map triggers are part of the original gameplay.
            // Do not Kill, Disable, or replace them: maps may rely on their
            // push/damage volumes for movement and scripted sequences.
            local classes =
            [
                "trigger_push",
                "trigger_hurt",
                "script_trigger_push",
                "script_trigger_hurt"
            ];

            foreach (classname in classes)
            {
                local ent = null;
                local count = 0;

                while ((ent = Entities.FindByClassname(ent, classname)) != null)
                {
                    if (ent.IsValid())
                        count++;
                }

                printl("[Kirin Ladders] Preserved " + count +
                    " existing " + classname + " trigger(s).");
            }
        },

        function RemoveRuntimeBlockers()
        {
            // Keep the original player/physics blocker cleanup separate from
            // gameplay triggers. Never use trigger_* wildcards here.
            local blockers =
            [
                "env_p*"
            ];

            foreach (classname in blockers)
            {
                // Run now and again after TLS/mode scripts finish creating entities.
                EntFire(classname, "Kill", "", 0.0);
                EntFire(classname, "Kill", "", 5.0);
            }

            printl("[Kirin Ladders] Runtime player/physics blockers processed; gameplay triggers untouched.");
        },

        function Apply()
        {
            this.ApplyLadders();
            this.PreserveGameplayTriggers();
            this.RemoveRuntimeBlockers();
        }
    };
}

if (!("KirinSurvivorLadderEvents" in getroottable()))
{
    ::KirinSurvivorLadderEvents <-
    {
        OnGameEvent_round_start = function(params)
        {
            ::KirinSurvivorLadders.Apply();
        },

        OnGameEvent_player_spawn = function(params)
        {
            // Diagnostic update only: record the spawning player's team/type.
            // The spawn callback refreshes ladder access, but never deletes triggers.
            local team = -1;
            local isBot = false;

            try
            {
                local player = GetPlayerFromUserID(params.userid);
                if (player != null && player.IsValid())
                    team = NetProps.GetPropInt(player, "m_iTeamNum");
            }
            catch (err)
            {
                printl("[Kirin Ladders] Could not read spawning player's team: " + err);
            }

            try { isBot = params.isbot; }
            catch (err) {}

            printl("[Kirin Ladders] player_spawn: team=" + team +
                ", isbot=" + isBot + ".");

            ::KirinSurvivorLadders.ApplyLadders();
            ::KirinSurvivorLadders.PreserveGameplayTriggers();
        }
    };

    __CollectEventCallbacks(
        ::KirinSurvivorLadderEvents,
        "OnGameEvent_",
        "GameEventCallbacks",
        RegisterScriptGameEventListener
    );
}

function OnGameplayStart()
{
    ::KirinSurvivorLadders.Apply();
}

::KirinSurvivorLadders.Apply();
