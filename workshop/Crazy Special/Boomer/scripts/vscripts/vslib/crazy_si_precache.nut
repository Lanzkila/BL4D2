// ============================================================================
// CrazySI Stock FX Registry
// Version 2.0 / CrazyBoomer 3.1.0
// Uses only stock L4D2 particle names observed in the working SuperTank VPK.
// VSLib is responsible for entity creation. No ring/beam effect is included.
// ============================================================================

if (!("VSLib" in getroottable())) throw "CrazySI FX registry requires FULL VSLib";
if ("CrazySIPrecache" in getroottable()) delete ::CrazySIPrecache;

::CrazySIPrecache <-
{
    VERSION = "2.0",
    Ready = false,
    Completed = {},
    LastAttempt = -999.0,
    Particles =
    [
        "vomit_jar_c",
        "boomer_explode",
        "spitter_areaofdenial",
        "fire_small_01",
        "fire_medium_01",
        "inferno_grow",
        "electrical_arc_01_parent",
        "electrical_arc_01_system",
        "storm_lightning_01",
        "storm_lightning_02",
        "storm_cloud_parent",
        "smoker_smokecloud_cheap",
        "steam_manhole",
        "tank_ground_pound",
        "tank_rock_throw_impact",
        "charger_wall_impact_b",
        "gas_explosion_ground_wave",
        "gas_explosion_fireball",
        "explosion_huge_d",
        "sparks_generic_random"
    ]
};

::CrazySIPrecache.Has <- function(name)
{
    foreach (fx in ::CrazySIPrecache.Particles)
        if (fx == name) return true;
    return false;
};

printl("[CrazySI] stock L4D2 FX registry ready: " + ::CrazySIPrecache.Particles.len());

// Working SuperTank pattern: create each stock particle off-map and destroy it.
// A registry alone does not put the particle into the engine's precache table.
::CrazySIPrecache.Run <- function()
{
    if (::CrazySIPrecache.Ready) return true;
    if (Time() - ::CrazySIPrecache.LastAttempt < 2.0) return false;
    ::CrazySIPrecache.LastAttempt = Time();
    foreach (name in ::CrazySIPrecache.Particles)
    {
        if (name in ::CrazySIPrecache.Completed) continue;
        try
        {
            local ent = SpawnEntityFromTable("info_particle_system", { origin = Vector(9999,9999,9999), effect_name = name, start_active = 1 });
            if (ent == null) continue;
            ent.Kill();
            ::CrazySIPrecache.Completed[name] <- true;
        }
        catch (e) { ::CrazySI.Error("precache " + name + ": " + e); }
    }
    ::CrazySIPrecache.Ready = (::CrazySIPrecache.Completed.len() == ::CrazySIPrecache.Particles.len());
    return ::CrazySIPrecache.Ready;
};
