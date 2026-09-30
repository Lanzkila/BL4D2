// ============================================================================
// CrazySI Effects Adapter
// Version 2.0 / CrazyBoomer 3.0.0
// FULL VSLib owns entity/glow/particle operations.
// Particle names below are stock L4D2 effects already used by SuperTank.
// IMPORTANT: no ring beam / beam circle effect is created here.
// ============================================================================

if (!("VSLib" in getroottable()) || !("CrazySIUtils" in getroottable()))
    throw "CrazySI Effects requires FULL VSLib";

if ("CrazySIFX" in getroottable()) delete ::CrazySIFX;

::CrazySIFX <-
{
    VERSION = "2.0",

    // Verified stock names harvested from the working SuperTank VPK.
    Stock =
    {
        bile = "vomit_jar_c",
        boomer = "boomer_explode",
        acid = "spitter_areaofdenial",
        fireSmall = "fire_small_01",
        fireMedium = "fire_medium_01",
        inferno = "inferno_grow",
        electric = "electrical_arc_01_system",
        electricParent = "electrical_arc_01_parent",
        lightning1 = "storm_lightning_01",
        lightning2 = "storm_lightning_02",
        storm = "storm_cloud_parent",
        smoke = "smoker_smokecloud_cheap",
        steam = "steam_manhole",
        groundPound = "tank_ground_pound",
        rockImpact = "tank_rock_throw_impact",
        chargerImpact = "charger_wall_impact_b",
        gasWave = "gas_explosion_ground_wave",
        gasFireball = "gas_explosion_fireball",
        hugeExplosion = "explosion_huge_d",
        pipeWater = "weapon_pipebomb_water_splash",
        grenadeWater = "weapon_grenadelauncher_water_splash",
        sparks = "sparks_generic_random"
    }
};

::CrazySIFX.ApplyGlow <- function(player, def, cfg)
{
    if (player == null || def == null || cfg == null || !cfg.Glow_Enable) return false;
    try
    {
        local c = def.color;
        player.SetGlowColor(c[0], c[1], c[2], (c.len() > 3) ? c[3] : 255);
        player.SetNetPropInt("m_Glow.m_iGlowType", cfg.GetGlowType(def.tier));
        player.SetNetPropInt("m_Glow.m_nGlowRange", cfg.GetGlowRange(def.tier));
        player.SetNetPropInt("m_Glow.m_bFlashing", cfg.GetGlowFlashing(def.tier) ? 1 : 0);
        return true;
    }
    catch (e)
    {
        printl("[CrazySI FX] VSLib glow failed: " + e);
        return false;
    }
};

::CrazySIFX.ClearGlow <- function(player)
{
    if (player == null) return false;
    try
    {
        player.SetGlowColor(0, 0, 0, 0);
        player.SetNetPropInt("m_Glow.m_iGlowType", 0);
        player.SetNetPropInt("m_Glow.m_nGlowRange", 0);
        player.SetNetPropInt("m_Glow.m_bFlashing", 0);
        return true;
    }
    catch (e) { return false; }
};

::CrazySIFX.PickEffect <- function(def, reason)
{
    if (def == null) return ::CrazySIFX.Stock.bile;
    local kind = "none";
    if (reason == "vomit") kind = def.vomit;
    else if (reason == "aura") kind = def.aura;
    else if (reason == "death") kind = def.death;
    else kind = def.aura;

    switch (kind)
    {
        case "slow":
        case "frost":
        case "timestop": return ::CrazySIFX.Stock.steam;
        case "acid":       return ::CrazySIFX.Stock.acid;
        case "poison":
        case "toxic":
        case "parasite":
        case "necro":      return (reason == "aura" && def.vomit == "burn") ? ::CrazySIFX.Stock.fireSmall : ::CrazySIFX.Stock.acid;

        case "burn":       return ::CrazySIFX.Stock.fireSmall;
        case "fire":       return ::CrazySIFX.Stock.inferno;

        case "shock":
        case "chainshock": return ::CrazySIFX.Stock.electric;
        case "pulse":
        case "reactor":    return ::CrazySIFX.Stock.lightning1;

        case "pull":
        case "gravity":
        case "singularity":return ::CrazySIFX.Stock.storm;
        case "void":
        case "corrupt":
        case "warp":
        case "phase":      return ::CrazySIFX.Stock.smoke;

        case "meteor":
        case "quake":      return ::CrazySIFX.Stock.groundPound;

        case "blast":      return ::CrazySIFX.Stock.chargerImpact;
        case "mega":       return ::CrazySIFX.Stock.hugeExplosion;
        case "countdown":  return ::CrazySIFX.Stock.gasWave;

        case "panic":
        case "echo":
        case "beacon":
        case "chaos":
        case "combo":      return ::CrazySIFX.Stock.sparks;
    }

    if (reason == "death") return ::CrazySIFX.Stock.boomer;
    return ::CrazySIFX.Stock.bile;
};

::CrazySIFX.SpawnAt <- function(origin, effectName, life = 1.2)
{
    if (origin == null || effectName == null || effectName == "") return null;
    try
    {
        local fx = ::VSLib.Utils.CreateEntity(
            "info_particle_system",
            origin,
            QAngle(0,0,0),
            {
                targetname = "crazy_si_fx_" + UniqueString(),
                effect_name = effectName,
                start_active = true
            }
        );
        if (fx == null) return null;
        fx.Input("Start");
        fx.KillDelayed(life.tofloat());
        return fx;
    }
    catch (e)
    {
        printl("[CrazySI FX] VSLib particle spawn failed (" + effectName + "): " + e);
        return null;
    }
};

::CrazySIFX.Attach <- function(player, effectName, life = 1.2)
{
    if (player == null || effectName == null || effectName == "") return null;
    try { return player.AttachParticle(effectName, life.tofloat()); }
    catch (e)
    {
        printl("[CrazySI FX] VSLib AttachParticle failed (" + effectName + "): " + e);
        return null;
    }
};

::CrazySIFX.Emit <- function(player, def, reason, origin, state, cfg)
{
    if (cfg == null || !cfg.Particle_Enable || def == null) return;
    local level = cfg.GetFXLevel(def.tier);
    if (level <= 0) return;

    local now = Time();
    if (state != null)
    {
        if (!("lastFx" in state)) state.lastFx <- 0.0;
        if (reason != "death" && (now - state.lastFx) < cfg.FX_Cooldown) return;
        state.lastFx = now;
    }

    if (origin == null && player != null)
    {
        try { origin = player.GetLocation() + Vector(0,0,30); } catch (e) { origin = null; }
    }
    if (origin == null) return;

    local primary = ::CrazySIFX.PickEffect(def, reason);
    local life = (reason == "death") ? 1.65 : 1.05;

    // Aura stays attached to the infected; bile/death bursts stay at the event point.
    if (reason == "aura" && player != null)
        ::CrazySIFX.Attach(player, primary, life);
    else
        ::CrazySIFX.SpawnAt(origin, primary, life);

    if (level >= 2)
    {
        local extra = ::CrazySIFX.Stock.sparks;
        if (def.tier == "SSR") extra = ::CrazySIFX.Stock.electricParent;
        else if (def.tier == "SSS") extra = ::CrazySIFX.Stock.lightning2;
        else if (def.tier == "Overload") extra = ::CrazySIFX.Stock.lightning1;
        else if (def.tier == "Hidden") extra = ::CrazySIFX.Stock.storm;

        if (reason == "aura" && player != null)
            ::CrazySIFX.Attach(player, extra, 0.75);
        else
            ::CrazySIFX.SpawnAt(origin + Vector(0,0,16), extra, 0.85);
    }

    if (level >= 3 && reason == "death")
        ::CrazySIFX.SpawnAt(origin, ::CrazySIFX.Stock.boomer, 1.2);
};

if ("CrazyBoomerFX" in getroottable()) delete ::CrazyBoomerFX;
::CrazyBoomerFX <-
{
    VERSION = "3.0.0",
    ApplyGlow = function(player, def) { return ::CrazySIFX.ApplyGlow(player, def, ::CrazyBoomerConfig); },
    ClearGlow = function(player) { return ::CrazySIFX.ClearGlow(player); },
    PickEffect = ::CrazySIFX.PickEffect,
    SpawnBurst = ::CrazySIFX.SpawnAt,
    Emit = function(player, def, reason, origin = null, state = null)
    {
        return ::CrazySIFX.Emit(player, def, reason, origin, state, ::CrazyBoomerConfig);
    }
};
