// ============================================================================
// KIRIN SUPERTANK AUTO SPAWN v1
// Isolates automatic standard/custom Tank initialization from the Kirin Menu manual bridge.
// Original selectors retain the Tank/ability rules; manual calls remain unchanged.
// ============================================================================
if (!("KirinSTAutoSpawnVersion" in getroottable()))
{
    ::KirinSTAutoSpawnVersion <- 1;
    ::KirinSTAutoSpawnSerial <- 0;
    ::KirinSTAutoExecuting <- false;

    ::KirinSTAuto_Cancel <- function(entity)
    {
        if (entity == null) return;

        local root = getroottable();
        if (!("KirinSuperTankToggle" in root)) return;

        local state = ::KirinSuperTankToggle;
        if (!("Tanks" in state) || !(entity in state.Tanks)) return;

        local tankState = state.Tanks[entity];
        foreach (key in ["KirinSTAutoToken", "KirinSTAutoPending", "KirinSTAutoApplied", "KirinSTAutoCustomRetryCount"])
        {
            if (key in tankState)
                delete tankState[key];
        }
    };

    ::KirinSTAuto_IsPending <- function(args)
    {
        if (args == null || typeof(args) != "table" ||
            !("entity" in args) || !("token" in args))
            return false;

        local entity = args.entity;
        if (entity == null) return false;

        local state = ::KirinSuperTankToggle;
        if (!("Tanks" in state) || !(entity in state.Tanks))
            return false;

        local tankState = state.Tanks[entity];
        return ("KirinSTAutoToken" in tankState) &&
               tankState.KirinSTAutoToken == args.token &&
               ("KirinSTAutoPending" in tankState) &&
               tankState.KirinSTAutoPending;
    };

    ::KirinSTAuto_Retry <- function(args)
    {
        args.attempt++;

        if (args.attempt >= 48)
        {
            KirinSTAuto_Cancel(args.entity);
            printl("[SuperTank Auto] Cancelled automatic Tank setup after 48 checks; runtime or Director state did not become ready.");
            return false;
        }

        local timerId = KirinSTToggle_AddTimer(0.25, false, KirinSTAuto_TryApply, args);
        if (timerId < 0)
        {
            KirinSTAuto_Cancel(args.entity);
            printl("[SuperTank Auto] Could not schedule the next automatic Tank check.");
        }

        return false;
    };

    ::KirinSTAuto_TryApply <- function(args)
    {
        if (!KirinSTAuto_IsPending(args))
            return false;

        local root = getroottable();
        local entity = args.entity;

        if (!("KirinSuperTankToggle" in root) || !::KirinSuperTankToggle.Enabled)
        {
            KirinSTAuto_Cancel(entity);
            return false;
        }

        if (entity == null || !entity.IsValid() ||
            entity.GetClassname() != "player" ||
            entity.GetZombieType() != 8)
        {
            KirinSTAuto_Cancel(entity);
            return false;
        }

        if (("KirinManualSuperTankApply" in root) && KirinManualSuperTankApply)
        {
            KirinSTAuto_Cancel(entity);
            return false;
        }

        if (TankSettingOption.Disable_All_Powers > 0 ||
            Director.GetMapName().tolower() == "c1m1_hotel")
        {
            KirinSTAuto_Cancel(entity);
            return false;
        }

        if (IsTankDying(entity))
        {
            KirinSTAuto_Cancel(entity);
            return false;
        }

        // Use the same readiness contract as the manual bridge. Retry the
        // initializer at a bounded interval instead of consuming an empty list.
        local runtimeReady = true;
        if (("KirinST3_RuntimeReady" in root) &&
            ("KirinST3_EnsureReady" in root))
        {
            try
            {
                runtimeReady = KirinST3_RuntimeReady();
                if (!runtimeReady && (args.attempt % 8 == 0))
                    runtimeReady = KirinST3_EnsureReady();

                if (!runtimeReady)
                    runtimeReady = KirinST3_RuntimeReady();
            }
            catch (error)
            {
                printl("[SuperTank Auto] Runtime readiness check failed: " + error);
                runtimeReady = false;
            }
        }

        if (!runtimeReady)
            return KirinSTAuto_Retry(args);

        // The player_spawn event can arrive before the Director reports the
        // newly spawned Tank as active. Wait for that state before invoking
        // the original random variant selector.
        local tankInPlay = false;
        try
        {
            tankInPlay = Director.IsTankInPlay();
        }
        catch (error)
        {
            printl("[SuperTank Auto] Director state check failed: " + error);
            return KirinSTAuto_Retry(args);
        }

        if (!tankInPlay)
            return KirinSTAuto_Retry(args);

        if (!KirinSTAuto_IsPending(args))
            return false;

        local state = ::KirinSuperTankToggle;
        local tankState = state.Tanks[entity];
        tankState.KirinSTAutoPending = false;
        tankState.KirinSTAutoApplied = false;

        // Call the original selector directly. The guard also protects against
        // any same-frame re-entry through the wrapped global functions.
        ::KirinSTAutoExecuting = true;
        try
        {
            if (args.kind == "custom")
            {
                KirinSTAutoOriginalRandomCustomTankSkill(entity);

                // RandomCustomTankSkill retries internally when an Overlord
                // custom entry is blocked by the configured Overlord limit.
                // That callback resolves to our wrapper, so only mark this
                // Tank applied after the original selector actually assigns
                // its custom class. Otherwise its bounded retry can re-enter.
                local customApplied = false;
                if (entity != null && entity.IsValid())
                {
                    entity.ValidateScriptScope();
                    local tankScope = entity.GetScriptScope();
                    customApplied = tankScope != null &&
                                    ("CustomType" in tankScope) &&
                                    ("TankClassString" in tankScope);
                }

                if (customApplied)
                {
                    tankState.KirinSTAutoApplied = true;
                    tankState.KirinSTAutoCustomRetryCount = 0;
                }
                else
                {
                    tankState.KirinSTAutoCustomRetryCount++;
                    if (tankState.KirinSTAutoCustomRetryCount >= 12)
                    {
                        tankState.KirinSTAutoApplied = true;
                        printl("[SuperTank Auto] Custom Tank selection stopped after 12 retries; no eligible custom entry was applied.");
                    }
                    else
                    {
                        tankState.KirinSTAutoApplied = false;
                    }
                }
            }
            else
            {
                KirinSTAutoOriginalRandomTankSkill(entity);
                tankState.KirinSTAutoApplied = true;
            }
        }
        catch (error)
        {
            tankState.KirinSTAutoApplied = true;
            printl("[SuperTank Auto] Original Tank selector failed: " + error);
        }
        ::KirinSTAutoExecuting = false;

        return false;
    };

    ::KirinSTAuto_Queue <- function(entity, kind, original)
    {
        if (!::KirinSuperTankToggle.Enabled ||
            entity == null || !entity.IsValid() ||
            entity.GetZombieType() != 8)
            return original(entity);

        // Preserve the original exceptions and intentional Tank Powers pause.
        if (TankSettingOption.Disable_All_Powers > 0 ||
            Director.GetMapName().tolower() == "c1m1_hotel")
            return original(entity);

        if (!("KirinSTToggle_AddTimer" in getroottable()) ||
            !("KirinSTToggle_TrackTank" in getroottable()))
            return original(entity);

        KirinSTToggle_TrackTank(entity);

        local state = ::KirinSuperTankToggle;
        if (!(entity in state.Tanks))
            return original(entity);

        local tankState = state.Tanks[entity];
        if (kind == "custom" && !("KirinSTAutoCustomRetryCount" in tankState))
            tankState.KirinSTAutoCustomRetryCount <- 0;

        if (("KirinSTAutoPending" in tankState) && tankState.KirinSTAutoPending)
            return true;
        if (("KirinSTAutoApplied" in tankState) && tankState.KirinSTAutoApplied)
            return true;

        ::KirinSTAutoSpawnSerial++;
        local token = ::KirinSTAutoSpawnSerial;

        tankState.KirinSTAutoToken <- token;
        tankState.KirinSTAutoPending <- true;
        tankState.KirinSTAutoApplied <- false;

        local args =
        {
            entity = entity,
            kind = kind,
            token = token,
            attempt = 0
        };

        local timerId = KirinSTToggle_AddTimer(0.1, false, KirinSTAuto_TryApply, args);
        if (timerId < 0)
        {
            KirinSTAuto_Cancel(entity);
            return original(entity);
        }

        return true;
    };

    // Manual bridge calls are detected before routing. They cancel any stale
    // auto request for that Tank, then invoke the exact original function.
    ::KirinSTAutoOriginalRandomTankSkill <- RandomTankSkill;
    ::KirinSTAutoOriginalRandomCustomTankSkill <- RandomCustomTankSkill;

    ::RandomTankSkill = function(entity)
    {
        if (::KirinSTAutoExecuting ||
            (("KirinManualSuperTankApply" in getroottable()) && KirinManualSuperTankApply))
        {
            KirinSTAuto_Cancel(entity);
            return KirinSTAutoOriginalRandomTankSkill(entity);
        }

        return KirinSTAuto_Queue(entity, "default", KirinSTAutoOriginalRandomTankSkill);
    };

    ::RandomCustomTankSkill = function(entity)
    {
        if (::KirinSTAutoExecuting ||
            (("KirinManualSuperTankApply" in getroottable()) && KirinManualSuperTankApply))
        {
            KirinSTAuto_Cancel(entity);
            return KirinSTAutoOriginalRandomCustomTankSkill(entity);
        }

        return KirinSTAuto_Queue(entity, "custom", KirinSTAutoOriginalRandomCustomTankSkill);
    };
}
