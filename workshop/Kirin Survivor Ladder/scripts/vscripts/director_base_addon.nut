// Shared Kirin/Lux first-person addons bootstrap.
// Identical entrypoint in both standalone VPKs: Source may mount either
// copy first when both addons are enabled.
if (!("KirinSurvivorLadders" in getroottable()))
{
    try
    {
        IncludeScript("kirin_survivor_infected_ladders");
    }
    catch (err)
    {
        printl("[Kirin/Lux] Ladder script unavailable: " + err);
    }
}

if (!("survivorlegs" in getroottable()))
{
    try
    {
        IncludeScript( "vscript_survivor_legs", getroottable() );
    }
    catch (err)
    {
        printl("[Kirin/Lux] Survivor Legs script unavailable: " + err);
    }
}
