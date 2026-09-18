// Kirin SuperTank bootstrap - ALL GAME MODES
// If this VPK is enabled, Everice SuperTank is allowed to initialize regardless
// of mp_gamemode. This includes official modes, Mutation, custom Mutation,
// community modes and custom game-mode names.
//
// The guards below keep the bootstrap idempotent when another addon/map causes
// director_base_addon.nut to execute again during the same VScript VM.
if (!("SuperTankScript" in getroottable()))
    IncludeScript("spmainfile");

if (!("GameEventsRegister" in getroottable()))
    IncludeScript("spgameevents");
