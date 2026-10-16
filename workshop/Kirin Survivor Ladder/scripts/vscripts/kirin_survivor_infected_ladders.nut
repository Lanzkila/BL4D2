// Makes every func_simpleladder usable by both teams and removes runtime
// player/physics blockers. Map clip brushes are handled by the included LMPs.

if (!("KirinSurvivorLadders" in getroottable()))
{
    ::KirinSurvivorLadders <-
    {
        function ApplyLadders()
        {
            local ladder = null;
            local changed = 0;

            while ((ladder = Entities.FindByClassname(ladder, "func_simpleladder")) != null)
            {
                if (!ladder.IsValid())
                    continue;

                ladder.__KeyValueFromInt("team", 0);

                if (NetProps.HasProp(ladder, "m_iTeamNum"))
                    NetProps.SetPropInt(ladder, "m_iTeamNum", 0);

                changed++;
            }

            printl("[Kirin Ladders] " + changed + " ladders enabled for all teams.");
        },

        function RemoveRuntimeBlockers()
        {
            local blockers =
            [
                "env_p*",
                "trigger_hur*",
                "trigger_pus*",
                "script_trigger_hurt",
                "script_trigger_push"
            ];

            foreach (classname in blockers)
            {
                // Run now and again after TLS/mode scripts finish creating entities.
                EntFire(classname, "Kill", "", 0.0);
                EntFire(classname, "Kill", "", 5.0);
            }

            printl("[Kirin Ladders] Runtime blockers, hurt and push triggers removed.");
        },

        function Apply()
        {
            this.ApplyLadders();
            this.RemoveRuntimeBlockers();
        }
    };
}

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

function OnGameplayStart()
{
    ::KirinSurvivorLadders.Apply();
}

::KirinSurvivorLadders.Apply();
