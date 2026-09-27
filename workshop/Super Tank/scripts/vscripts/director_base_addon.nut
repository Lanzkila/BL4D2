// Kirin SuperTank bootstrap - ALL GAME MODES
// If this VPK is enabled, Everice SuperTank is allowed to initialize regardless
// of mp_gamemode. This includes official modes, Mutation, custom Mutation,
// community modes and custom game-mode names.
//
// Use the same single bootstrap/status contract as Kirin Menu's explicit
// Check Integration action. Re-running it is safe and never duplicates setup.
IncludeScript("kirin_supertank_bootstrap", getroottable());
