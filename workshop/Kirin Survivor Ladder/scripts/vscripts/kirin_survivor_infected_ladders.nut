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

        function ShowMarker(ladder)
        {
            // Campaign BSPs do not always render infected-only climb brushes.
            // Add one small visible cyan marker per ladder as the Co-op fallback.
            if (!this.IsExplorationMode())
                return;

            if (("KirinWallEMS" in getroottable()) &&
                ::KirinWallEMS.Value("ksl_ladder_show") == 0)
                return;

            if (ladder.GetContext("kirin_ladder_marker") != null)
                return;

            // Mark first so repeated player_spawn events never duplicate sprites.
            ladder.SetContext("kirin_ladder_marker", "1", -1);

            try
            {
                local pos = ladder.GetCenter();
                local marker = SpawnEntityFromTable("env_sprite",
                {
                    targetname = "kirin_ladder_visual_" + ladder.GetEntityIndex(),
                    origin = pos,
                    model = "sprites/glow01.vmt",
                    rendermode = "5",
                    rendercolor = "0 200 255",
                    renderamt = "135",
                    scale = "0.16",
                    spawnflags = "1"
                });

                if (marker == null)
                    printl("[Kirin Ladders] Marker spawn failed for ladder " + ladder.GetEntityIndex());
            }
            catch (err)
            {
                printl("[Kirin Ladders] Marker error: " + err);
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
                catch (err) { printl("[Kirin Ladder] Visual marker error: " + err); }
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
