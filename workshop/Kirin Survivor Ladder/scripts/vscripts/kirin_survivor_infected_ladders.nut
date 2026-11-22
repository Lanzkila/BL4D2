// Makes every func_simpleladder usable by both teams and removes the
// infected-only clip entities that can physically block human Infected.
// Map brush/clip patches are handled by the included LMPs.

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
                    // Keep it open to both survivor bots and human Infected.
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
                " ladders for all teams; failed=" + failed);
        },

        function RemoveInfectedClips()
        {
            // These invisible brush entities block human Infected movement.
            // Survivor bots can still follow their nav route, which is why
            // they may reach a ladder that a human Infected cannot.
            local classes =
            [
                "func_playerinfected_clip",
                "func_playerghostinfected_clip"
            ];
            local removed = 0;
            local failed = 0;

            foreach (classname in classes)
            {
                local clip = null;

                while ((clip = Entities.FindByClassname(clip, classname)) != null)
                {
                    if (!clip.IsValid())
                        continue;

                    try
                    {
                        DoEntFire("!self", "Kill", "", 0.0, null, clip);
                        removed++;
                    }
                    catch (err)
                    {
                        failed++;
                        printl("[Kirin Ladders] Could not remove " + classname +
                            ": " + err);
                    }
                }
            }

            printl("[Kirin Ladders] Removed " + removed +
                " infected-only clip blockers; failed=" + failed);
        },

        function Apply()
        {
            this.ApplyLadders();
            this.RemoveInfectedClips();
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
            // Re-apply for ladders and clips when players enter/re-enter.
            ::KirinSurvivorLadders.Apply();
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
