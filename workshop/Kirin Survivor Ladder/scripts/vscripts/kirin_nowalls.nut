// Kirin - No Invisible Walls (custom mutation, based on Co-op).
// In addition to regular ladder/clip support, the mutation removes
// hurt/push triggers and prevents fall damage to survivors.
Msg("[Kirin Ladders] Activating Kirin - No Invisible Walls mutation.\n");

DirectorOptions <-
{
    ActiveChallenge = 1
};

// The director_base_addon.nut normally loads this script globally; also
// support hosts where the mode VScript is initialized first.
if (!("KirinSurvivorLadders" in getroottable()))
    IncludeScript("kirin_survivor_infected_ladders");

::KirinSurvivorLadders.Apply();

// DMG_FALL = (1 << 5). Damage is blocked only in this mutation.
// Other damage (infected, fire, guns, etc.) behaves as normal.
function AllowTakeDamage(damageTable)
{
    if (damageTable == null || damageTable.Victim == null)
        return true;

    if (!damageTable.Victim.IsPlayer())
        return true;

    if (NetProps.GetPropInt(damageTable.Victim, "m_iTeamNum") != 2)
        return true;

    if (::KirinWallEMS.Value("ksl_nowalls_block_fall_damage") == 1 &&
        (damageTable.DamageType & 32) != 0)
        return false;

    return true;
}
