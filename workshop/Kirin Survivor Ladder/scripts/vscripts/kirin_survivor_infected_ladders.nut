// Makes every func_simpleladder usable by both teams.
// Do not delete map triggers or player/physics clips from player_spawn.
// The claw-style climb_versus brush material is compiled separately from
// func_simpleladder entities and is not changed by this runtime pass.

if (!("KirinSurvivorLadders" in getroottable()))
{
    ::KirinSurvivorLadders <-
    {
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
                    // Ladder key: 0 = any team, 1 = survivors, 2 = infected.
                    // Keep entity ladders available to both teams.
                    ladder.__KeyValueFromInt("team", 0);

                    if (NetProps.HasProp(ladder, "m_iTeamNum"))
                        NetProps.SetPropInt(ladder, "m_iTeamNum", 0);

                    changed++;
                }
                catch (err)
                {
                    failed++;
                    printl("[Kirin Ladders] Ladder #" + ladder.GetEntityIndex() +
                        " failed to unlock: " + err);
                }
            }

            printl("[Kirin Ladders] Enabled " + changed +
                " func_simpleladder entities for all teams; failed=" + failed);
        },

        function Apply()
        {
            this.ApplyLadders();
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
            // Record which team caused the spawn callback. This callback must
            // only refresh ladder team access; never remove map entities here.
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

            printl("[Kirin Ladders] player_spawn: team=" + team + ", isbot=" + isBot +
                "; refreshing ladder permissions only.");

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
