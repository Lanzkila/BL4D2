// ============================================================================
// Crazy Boomer - Main Controller
// Version 3.0.0
// Keeps only Boomer runtime state and the module registration contract.
// Types, abilities, logic and game events live in separate files.
// ============================================================================

if ("CrazyBoomer" in getroottable())
{
    try { if ("Shutdown" in ::CrazyBoomer) ::CrazyBoomer.Shutdown(); } catch (e) {}
    delete ::CrazyBoomer;
}

::CrazyBoomer <-
{
    VERSION = "3.0.0",
    ENABLED = true,
    ANNOUNCE_TYPE = true,
    FORCE_NEXT_TYPE = 0,
    PANIC_COOLDOWN = 10.0,
    LastPanic = -9999.0,
    NextDiscoveryScan = 0.0,
    RoundActive = true,
    RoundSerial = 1,
    DeathFields = [],
    RecentlyDead = {},
    Active = {},
    VictimEffects = {},
    Types = {},
    TypesReady = false,
    LogicReady = false,
    AbilitiesReady = false,
    EventsReady = false,
    Ready = false
};

::CrazyBoomer.IsModuleReady <- function()
{
    return ::CrazyBoomer.TypesReady && ::CrazyBoomer.LogicReady &&
           ::CrazyBoomer.AbilitiesReady && ::CrazyBoomer.EventsReady &&
           ("EliteReady" in ::CrazyBoomer) && ::CrazyBoomer.EliteReady;
};

::CrazyBoomer.Shutdown <- function()
{
    try
    {
        if ("CrazyBoomerFX" in getroottable())
        {
            foreach (idx, st in ::CrazyBoomer.Active)
            {
                local p = ::CrazySI.SafePlayer(idx);
                if (p != null) ::CrazyBoomerFX.ClearGlow(p);
            }
        }
    }
    catch (e) {}
    if ("ResetRound" in ::CrazyBoomer) ::CrazyBoomer.ResetRound(false);
    else { ::CrazyBoomer.Active.clear(); ::CrazyBoomer.VictimEffects.clear(); }
};
