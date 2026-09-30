// ============================================================================
// CrazySI Effects Adapter
// Version 2.0 / CrazyBoomer 3.1.0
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
    Owned = {}, Created = 0, Failed = 0,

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
    if (reason == "vomit" || reason == "cast" || reason == "hurt") kind = def.vomit;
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

::CrazySIFX.Remove <- function(idx)
{
    if (!(idx in ::CrazySIFX.Owned)) return;
    local item = ::CrazySIFX.Owned[idx];
    try { if (item.fx.IsEntityValid()) item.fx.Kill(); } catch (e) {}
    foreach (target in item.targets) try { if (target.IsEntityValid()) target.Kill(); } catch (e) {}
    delete ::CrazySIFX.Owned[idx];
};
::CrazySIFX.Prune <- function()
{
    foreach (idx, item in clone ::CrazySIFX.Owned)
        if (Time() >= item.until || !item.fx.IsEntityValid()) ::CrazySIFX.Remove(idx);
};
::CrazySIFX.ClearOwner <- function(player)
{
    if (player == null) return;
    local raw = player.GetBaseEntity();
    foreach (idx, item in clone ::CrazySIFX.Owned)
        if (item.owner == raw) ::CrazySIFX.Remove(idx);
};
::CrazySIFX.ClearAll <- function()
{
    foreach (idx, item in clone ::CrazySIFX.Owned) ::CrazySIFX.Remove(idx);
};

::CrazySIFX.SpawnAt <- function(origin, effectName, life = 1.2, owner = null)
{
    if (origin == null || effectName == null || effectName == "") return null;
    local targets = [];
    local fx = null;
    try
    {
        local kvs = { effect_name = effectName, start_active = 0 };
        local pos = origin;
        local bolt = effectName == ::CrazySIFX.Stock.lightning1 || effectName == ::CrazySIFX.Stock.lightning2;
        if (bolt || effectName == ::CrazySIFX.Stock.electric)
        {
            // Lightning's endpoint is a separate entity, as in SuperTank.
            // An unbound storm_lightning particle can have no visible segment.
            local name = "crazy_si_cp_" + UniqueString();
            local endpos = bolt ? origin : origin+Vector(65,0,20);
            local target = ::VSLib.Utils.SpawnEntity("info_particle_target",name,endpos,QAngle(0,0,0),{ spawnflags = 0 });
            if (target == null) throw "particle control point unavailable";
            targets.append(target);
            kvs.cpoint1 <- name;
            if (bolt) pos = origin+Vector(0,0,240);
        }
        // Use FULL VSLib's native spawn path. This also works if another addon
        // does not expose the scripted-mode CreateSingleSimpleEntity helper.
        fx = ::VSLib.Utils.SpawnEntity("info_particle_system","crazy_si_fx_"+UniqueString(),pos,QAngle(0,0,0),kvs);
        if (fx == null) throw "info_particle_system unavailable";
        if (owner != null)
        {
            owner.AttachOther(fx,false);
            foreach (target in targets) owner.AttachOther(target,false);
        }
        // Parent/control-point entities settle before the Start input fires.
        fx.Input("Start","",0.05);
        fx.KillDelayed(life.tofloat());
        foreach (target in targets) target.KillDelayed(life.tofloat());
        ::CrazySIFX.Owned[fx.GetIndex()] <- { fx=fx, targets=targets, owner=owner==null?null:owner.GetBaseEntity(), until=Time()+life };
        ::CrazySIFX.Created++;
        return fx;
    }
    catch (e)
    {
        if (fx != null) try { fx.Kill(); } catch (ignore) {}
        foreach (target in targets) try { target.Kill(); } catch (ignore) {}
        ::CrazySIFX.Failed++;
        ::CrazySI.Error("particle " + effectName + ": " + e);
        return null;
    }
};

::CrazySIFX.Attach <- function(player, effectName, life = 1.2)
{
    if (player == null || effectName == null || effectName == "") return null;
    try { return ::CrazySIFX.SpawnAt(player.GetLocation()+Vector(0,0,24),effectName,life,player); }
    catch (e)
    {
        ::CrazySI.Error("attached particle " + effectName + ": " + e);
        return null;
    }
};

::CrazySIFX.Emit <- function(player, def, reason, origin, state, cfg, target = null)
{
    if (cfg == null || !cfg.Particle_Enable || def == null) return;
    local level = cfg.GetFXLevel(def.tier);
    if (level <= 0) return;

    local now = Time();
    local key = reason;
    if (target != null) key += ":"+target.GetIndex();
    if (state != null)
    {
        if (!("fxTimes" in state)) state.fxTimes <- {};
        if (reason != "death" && key in state.fxTimes && now-state.fxTimes[key] < cfg.FX_Cooldown) return false;
    }

    if (origin == null && player != null)
    {
        try { origin = player.GetLocation() + Vector(0,0,30); } catch (e) { origin = null; }
    }
    if (origin == null) return;

    local primary = ::CrazySIFX.PickEffect(def, reason);
    local life = (reason == "death") ? 1.65 : 1.05;

    // Aura stays attached to the infected; bile/death bursts stay at the event point.
    local created = null;
    if ((reason == "aura" || reason == "hurt" || reason == "cast" || reason == "spawn") && player != null)
        created = ::CrazySIFX.Attach(player, primary, life);
    else created = ::CrazySIFX.SpawnAt(origin, primary, life);
    if (created == null) return false;
    if (state != null) { state.fxTimes[key] <- now; state.lastFx = now; }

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
    return true;
};

if ("CrazyBoomerFX" in getroottable()) delete ::CrazyBoomerFX;
::CrazyBoomerFX <-
{
    VERSION = "3.1.0",
    ApplyGlow = function(player, def) { return ::CrazySIFX.ApplyGlow(player, def, ::CrazyBoomerConfig); },
    ClearGlow = function(player) { return ::CrazySIFX.ClearGlow(player); },
    PickEffect = ::CrazySIFX.PickEffect,
    SpawnBurst = ::CrazySIFX.SpawnAt,
    Emit = function(player, def, reason, origin = null, state = null, target = null)
    {
        return ::CrazySIFX.Emit(player, def, reason, origin, state, ::CrazyBoomerConfig, target);
    }
};
