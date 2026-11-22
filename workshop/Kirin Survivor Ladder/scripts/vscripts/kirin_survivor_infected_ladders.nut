// Kirin Survivor Ladder.
// Restored from the original Proses Pindah script structure, with a safe
// update: gameplay triggers are preserved and inspected, never killed.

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
