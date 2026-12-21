// ============================================================================
// KIRIN SUPERTANK AUTO SPAWN v2
// Automatic selector adapter. The original Everice selectors own readiness,
// delayed retries, Tank selection, abilities and notifications.
// Manual Kirin Menu calls pass through without being queued or modified.
// ============================================================================
if (!("KirinSTAutoSpawnVersion" in getroottable()) ||
    KirinSTAutoSpawnVersion < 2)
{
    // Preserve the original selectors if this module is refreshed in the same
    // VScript VM after an earlier dispatcher version was installed.
    local originalDefault = ("KirinSTAutoOriginalRandomTankSkill" in getroottable())
        ? KirinSTAutoOriginalRandomTankSkill
        : RandomTankSkill;
    local originalCustom = ("KirinSTAutoOriginalRandomCustomTankSkill" in getroottable())
        ? KirinSTAutoOriginalRandomCustomTankSkill
        : RandomCustomTankSkill;

    if ("KirinSTAutoSpawnVersion" in getroottable())
        ::KirinSTAutoSpawnVersion = 2;
    else
        ::KirinSTAutoSpawnVersion <- 2;

    if ("KirinSTAutoExecuting" in getroottable())
        ::KirinSTAutoExecuting = false;
    else
        ::KirinSTAutoExecuting <- false;

    if ("KirinSTAutoOriginalRandomTankSkill" in getroottable())
        ::KirinSTAutoOriginalRandomTankSkill = originalDefault;
    else
        ::KirinSTAutoOriginalRandomTankSkill <- originalDefault;

    if ("KirinSTAutoOriginalRandomCustomTankSkill" in getroottable())
        ::KirinSTAutoOriginalRandomCustomTankSkill = originalCustom;
    else
        ::KirinSTAutoOriginalRandomCustomTankSkill <- originalCustom;

    // Do not add a second readiness gate here. RandomTankSkill and
    // RandomCustomTankSkill already schedule their own retry when the Director
    // has not registered the new Tank yet. Blocking or marking that first call
    // applied prevents the original callback from ever reaching its selector.
    ::KirinSTAuto_Invoke <- function(entity, original, label)
    {
        if (KirinSTAutoExecuting)
            return original(entity);

        ::KirinSTAutoExecuting = true;
        local result = null;
        try
        {
            result = original(entity);
        }
        catch (error)
        {
            ::KirinSTAutoExecuting = false;
            printl("[SuperTank Auto] " + label + " selector error: " + error);
            return false;
        }
        ::KirinSTAutoExecuting = false;
        return result;
    };

    ::RandomTankSkill = function(entity)
    {
        if (KirinSTAutoExecuting ||
            (("KirinManualSuperTankApply" in getroottable()) &&
             KirinManualSuperTankApply))
            return KirinSTAutoOriginalRandomTankSkill(entity);

        return KirinSTAuto_Invoke(
            entity,
            KirinSTAutoOriginalRandomTankSkill,
            "standard"
        );
    };

    ::RandomCustomTankSkill = function(entity)
    {
        if (KirinSTAutoExecuting ||
            (("KirinManualSuperTankApply" in getroottable()) &&
             KirinManualSuperTankApply))
            return KirinSTAutoOriginalRandomCustomTankSkill(entity);

        return KirinSTAuto_Invoke(
            entity,
            KirinSTAutoOriginalRandomCustomTankSkill,
            "custom"
        );
    };
}
