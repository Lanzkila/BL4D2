// Kirin Survivor Ladder: Co-op + custom No Invisible Walls mutation.
// LMP map clip patches remain in maps/. Only mutate existing map entities here.
// This file is loaded via director_base_addon.nut in regular campaigns.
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
            local count = 0;

            while ((ladder = Entities.FindByClassname(ladder, "func_simpleladder")) != null)
            {
                if (!ladder.IsValid())
                    continue;

                // func_simpleladder team key: 0 = both teams, 1 = survivors, 2 = infected.
                ladder.__KeyValueFromInt("team", 0);

                if (NetProps.HasProp(ladder, "m_iTeamNum"))
                    NetProps.SetPropInt(ladder, "m_iTeamNum", 0);

                this.ShowMarker(ladder);
                count++;
            }

            printl("[Kirin Ladders] Enabled " + count + " ladders for survivors + infected.");
        },

        function RemoveRuntimeBlockers()
        {
            if (!this.IsExplorationMode())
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

        function ApplyBreakableWalls()
        {
            if (!this.IsNoWallsMutation())
                return;

            // 0 = Everyone, 1 = All Infected, 2 = Tanks only.
            // KeyValue updates existing func_breakable rather than destroying
            // brush entities, which would break OnBreak map logic.
            local wall = null;
            local count = 0;
            while ((wall = Entities.FindByClassname(wall, "func_breakable")) != null)
            {
                if (wall.IsValid() && wall.__KeyValueFromInt("BreakableType", 0))
                    count++;
            }

            printl("[Kirin Ladders] No Walls mutation: " + count + " breakable walls enabled for everyone.");
        },

        function RemoveNoWallsExtras()
        {
            // Full original mutation effect is intentionally NOT applied to
            // regular Co-op: trigger_hurt/push are often needed by map events.
            if (!this.IsNoWallsMutation())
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

        function Apply()
        {
            this.ApplyLadders();
            this.RemoveRuntimeBlockers();
            this.ApplyBreakableWalls();
            this.RemoveNoWallsExtras();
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
