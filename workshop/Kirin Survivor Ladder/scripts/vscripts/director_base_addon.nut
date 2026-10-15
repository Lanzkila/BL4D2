// Shared Kirin/Lux addon bootstrap. Both VPKs carry this IDENTICAL loader.
// Source mounts one director_base_addon.nut when the two VPKs are installed.
// Try each independent script; a missing addon must not disable the other.
if (!("KirinSurvivorLadders" in getroottable()))
{
    try { IncludeScript("kirin_survivor_infected_ladders", getroottable()); }
    catch (err) { printl("[Kirin/Lux] Ladder script unavailable: " + err); }
}
if (!("survivorlegs" in getroottable()))
{
    try { IncludeScript("vscript_survivor_legs", getroottable()); }
    catch (err) { printl("[Kirin/Lux] Legs script unavailable: " + err); }
}
