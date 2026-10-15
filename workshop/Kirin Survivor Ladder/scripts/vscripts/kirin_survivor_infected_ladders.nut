// Kirin Survivor Ladder: Co-op + custom No Invisible Walls mutation.
// LMP map clip patches remain in maps/. Only mutate existing map entities here.
// This file is loaded via director_base_addon.nut in regular campaigns.
// EMS handles adjustable HP, attack permissions and addon settings.
// Ladder climbing is deliberately independent from optional wall EMS.
// A config error must NEVER block func_simpleladder initialization.
if (!("KirinWallEMS" in getroottable()))
{
    try { IncludeScript("ems/kirin_survivor_ladder/wall_ems", getroottable()); }
    catch (err) { printl("[Kirin Ladder] EMS failed (ladders remain enabled): " + err); }
}
printl("[Kirin Ladder] Script loaded; preparing survivor ladders.");
if (!("KirinSurvivorLadders" in getroottable()))
{
    ::KirinSurvivorLadders <-
    {
        function Mode()
        {
            return Convars.GetStr("mp_gamemode");
        },

        function IsExplorationMode()
        {
            local mode = this.Mode();
            return mode == "coop" || mode == "realism" || mode == "kirin_nowalls";
        },

        function IsNoWallsMutation()
        {
            return this.Mode() == "kirin_nowalls";
        },

        LaserMarkers = {},

        function LaserSetting(name, fallback)
        {
            if (!("KirinWallEMS" in getroottable()))
                return fallback;

            try { return ::KirinWallEMS.Value(name); }
            catch (err) { return fallback; }
        },

        function LadderLaserPosition(ladder)
        {
            // func_simpleladder origins in many official maps are (0,0,0).
            // Do NOT use GetCenter()/GetOrigin() unless no netprop is available.
            // The unqualified netprop is the real world-space ladder marker.
            local pos = null;
            try { pos = NetProps.GetPropVector(ladder, "m_vecSpecifiedSurroundingMaxs"); }
            catch (err) { pos = null; }

            if (pos == null || (pos.x == 0 && pos.y == 0 && pos.z == 0))
            {
                try { pos = NetProps.GetPropVector(ladder, "m_vecMins"); }
                catch (err) { pos = null; }
            }

            if (pos == null || (pos.x == 0 && pos.y == 0 && pos.z == 0))
                return null; // Never draw misleading laser at map origin.

            // Push the line slightly away from the wall so the player sees it.
            try
            {
                local normal = NetProps.GetPropVector(ladder, "m_climbableNormal");
                local gap = this.LaserSetting("ksl_laser_offset", 8);
                pos = pos + Vector(normal.x * gap, normal.y * gap, 0);
            }
            catch (err) {}
            return pos;
        },

        function LadderLaserRange(ladder, center)
        {
            local height = this.LaserSetting("ksl_laser_height", 160);
            local low = center.z - height * 0.5;
            local high = center.z + height * 0.5;

            // On some BSPs the min/max netprops give proper world-space
            // ladder bounds. Prefer their height when it is plausible.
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

            if (this.LaserSetting("ksl_ladder_show", 1) == 0)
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
                printl("[Kirin Ladder] No usable location for laser #" + key);
                return;
            }

            local span = this.LadderLaserRange(ladder, pos);
            local bottom = Vector(pos.x, pos.y, span[0]);
            local top = Vector(pos.x, pos.y, span[1]);
            local prefix = "kirin_laser_" + key + "_";
            local startName = prefix + "bottom";
            local endName = prefix + "top";

            // Both endpoints must exist before env_beam is spawned.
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
                printl("[Kirin Ladder] Could not create laser endpoints #" + key);
                return;
            }

            local beam = SpawnEntityFromTable("env_beam",
            {
                targetname = prefix + "beam",
                origin = bottom,
                LightningStart = startName,
                LightningEnd = endName,
                texture = "sprites/laserbeam.vmt",
                rendercolor = this.LaserSetting("ksl_laser_red", 0).tostring() +
                    " " + this.LaserSetting("ksl_laser_green", 255) +
                    " " + this.LaserSetting("ksl_laser_blue", 255),
                renderamt = 230,
                renderfx = 0,
                BoltWidth = this.LaserSetting("ksl_laser_width", 8),
                TextureScroll = 5,
                NoiseAmplitude = 0,
                life = 0,
                damage = 0,
                spawnflags = 1
            });

            if (beam != null && beam.IsValid())
            {
                this.LaserMarkers[key] <- beam;
                printl("[Kirin Ladder] Laser #" + key + " at " + pos +
                    " z=" + span[0] + ".." + span[1]);
            }
            else
            {
                printl("[Kirin Ladder] Could not spawn laser beam #" + key);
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
                    // 0 = both, 1 = survivors, 2 = infected.
                    ladder.__KeyValueFromInt("team", 0);
                    // Set the server's networked team state when exposed.
                    if (NetProps.HasProp(ladder, "m_iTeamNum"))
                        NetProps.SetPropInt(ladder, "m_iTeamNum", 0);
                    changed++;
                }
                catch (err)
                {
                    failed++;
                    printl("[Kirin Ladder] Ladder #" + ladder.GetEntityIndex() +
                        " failed to unlock: " + err);
                }

                // A missing sprite/material cannot undo successful ladder access.
                try { this.ShowMarker(ladder); }
                catch (err) { printl("[Kirin Ladder] Laser marker error: " + err); }
            }

            printl("[Kirin Ladder] Enabled " + changed + " ladders for BOTH teams; failed=" + failed);
        },

        function RemoveRuntimeBlockers()
        {
            if (!this.IsExplorationMode())
                return;

            if (("KirinWallEMS" in getroottable()) &&
                ::KirinWallEMS.Value("ksl_remove_blockers") == 0)
                return;

            // Limit the global blocker changes to exploration modes; don't
            // silently break Versus, Scavenge, or unrelated mutations.
            foreach (classname in ["env_player_blocker", "env_physics_blocker"])
            {
                EntFire(classname, "Kill", "", 0.0);
                EntFire(classname, "Kill", "", 5.0);
            }

            printl("[Kirin Ladders] Exploration blockers removed.");
        },

        function ApplyBreakableWalls(force = false)
        {
            if (!("KirinWallEMS" in getroottable()))
                return;
            try { ::KirinWallEMS.Apply(this.Mode(), force); }
            catch (err) { printl("[Kirin Ladder] Wall EMS error: " + err); }
        },

        function RemoveNoWallsExtras()
        {
            // Full original mutation effect is intentionally NOT applied to
            // regular Co-op: trigger_hurt/push are often needed by map events.
            if (!this.IsNoWallsMutation())
                return;

            if (("KirinWallEMS" in getroottable()) &&
                ::KirinWallEMS.Value("ksl_nowalls_remove_triggers") == 0)
                return;

            foreach (classname in
            [
                "trigger_hurt",
                "trigger_push",
                "script_trigger_hurt",
                "script_trigger_push"
            ])
            {
                EntFire(classname, "Kill", "", 0.0);
                EntFire(classname, "Kill", "", 5.0);
            }

            printl("[Kirin Ladders] No Walls mutation: hurt/push triggers removed.");
        },

        function Apply(force = false)
        {
            // Prioritise the actual ladder unlock before other optional features.
            try { this.ApplyLadders(); }
            catch (err) { printl("[Kirin Ladder] Ladder pass error: " + err); }

            if ("KirinWallEMS" in getroottable())
            {
                try { ::KirinWallEMS.Load(force); }
                catch (err) { printl("[Kirin Ladder] EMS config error: " + err); }
            }
            try { this.RemoveRuntimeBlockers(); }
            catch (err) { printl("[Kirin Ladder] Blocker cleanup error: " + err); }
            this.ApplyBreakableWalls(force);
            try { this.RemoveNoWallsExtras(); }
            catch (err) { printl("[Kirin Ladder] Mutation cleanup error: " + err); }
        }
    };
}

if (!("KirinSurvivorLadderEvents" in getroottable()))
{
    ::KirinSurvivorLadderEvents <-
    {
        OnGameEvent_round_start = function(params)
        {
            ::KirinSurvivorLadders.Apply(true);
        },

        OnGameEvent_player_spawn = function(params)
        {
            ::KirinSurvivorLadders.ApplyLadders();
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
