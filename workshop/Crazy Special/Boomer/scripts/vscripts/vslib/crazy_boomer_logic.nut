// ============================================================================
// Crazy Boomer - Logic / Stats / State
// Version 3.1.0
// Human HP uses custom config. Bot HP uses embedded type HP x bot multiplier.
// On human<->bot control changes the correct side is recalculated.
// ============================================================================

if (!("CrazyBoomer" in getroottable())) throw "CrazyBoomer main not loaded";
if (!("CrazyBoomerConfig" in getroottable())) throw "CrazyBoomer config not loaded";

try
{
    ::CrazyBoomerConfig.Init(::CrazyBoomer.Types);
    ::CrazyBoomer.ENABLED = ::CrazyBoomerConfig.Enable;
    ::CrazyBoomer.ANNOUNCE_TYPE = ::CrazyBoomerConfig.Announce_Type;
}
catch (e) { printl("[Crazy Boomer] config init error: " + e); }

::CrazyBoomer.IsBoomer <- function(player)
{
    if (player == null) return false;
    try { return player.IsEntityValid() && player.IsAlive() && player.GetPlayerType() == Z_BOOMER && !player.IsGhost(); }
    catch (e) { return false; }
};

::CrazyBoomer.IsSurvivor <- function(player)
{
    if (player == null) return false;
    try { return player.IsEntityValid() && player.IsAlive() && player.GetPlayerType() == Z_SURVIVOR; }
    catch (e) { return false; }
};

::CrazyBoomer.Distance <- function(a, b)
{
    try { return ::VSLib.Utils.CalculateDistance(a, b); }
    catch (e)
    {
        local dx = a.x - b.x;
        local dy = a.y - b.y;
        local dz = a.z - b.z;
        return sqrt(dx*dx + dy*dy + dz*dz);
    }
};

::CrazyBoomer.SafeSetScale <- function(player, scale)
{
    try { player.SetNetPropFloat("m_flModelScale", scale.tofloat()); }
    catch (e) {}
};

::CrazyBoomer.SetVisual <- function(player, def, alphaOverride = -1)
{
    try
    {
        local c = def.color;
        local a = (alphaOverride >= 0) ? alphaOverride : c[3];
        player.SetRenderMode(1); // Source kRenderTransColor; no optional global enum required.
        player.SetColor(c[0], c[1], c[2], a);
        ::CrazyBoomer.SafeSetScale(player, def.scale);
        if ("CrazyBoomerFX" in getroottable()) ::CrazyBoomerFX.ApplyGlow(player, def);
    }
    catch (e) {}
};

::CrazyBoomer.SetMoveSpeed <- function(player, value)
{
    try { player.SetNetPropFloat("m_flLaggedMovementValue", value.tofloat()); }
    catch (e) {}
};

::CrazyBoomer.ApplyStats <- function(player, def, preserveHealthRatio = false)
{
    try
    {
        local oldRatio = 1.0;
        if (preserveHealthRatio)
        {
            local oldMax = ::CrazyBoomer.GetMaxHealthSafe(player);
            local oldHp = ::CrazyBoomer.GetHealthSafe(player);
            if (oldMax > 0) oldRatio = oldHp.tofloat() / oldMax.tofloat();
            if (oldRatio < 0.01) oldRatio = 0.01;
            if (oldRatio > 1.0) oldRatio = 1.0;
        }
        local finalHP = def.hp;
        try { finalHP = ::CrazyBoomerConfig.GetHealth(player, def); } catch (e) {}
        player.SetMaxHealth(finalHP);
        local newHP = preserveHealthRatio ? ((finalHP.tofloat() * oldRatio) + 0.5).tointeger() : finalHP;
        if (newHP < 1) newHP = 1;
        player.SetRawHealth(newHP);
        ::CrazyBoomer.SetMoveSpeed(player, def.speed);
        ::CrazyBoomer.SetVisual(player, def);
    }
    catch (e) { printl("[Crazy Boomer] stat apply error: " + e); }
};

::CrazyBoomer.GetHealthSafe <- function(player)
{
    try { return player.GetHealth(); } catch (e) { return 0; }
};

::CrazyBoomer.GetMaxHealthSafe <- function(player)
{
    try { return player.GetMaxHealth(); } catch (e) { return 100; }
};

::CrazyBoomer.Heal <- function(player, amount)
{
    if (!::CrazyBoomer.IsBoomer(player)) return;
    try
    {
        local hp = player.GetHealth();
        local maxhp = player.GetMaxHealth();
        local next = hp + amount.tointeger();
        if (next > maxhp) next = maxhp;
        if (next > hp) player.SetRawHealth(next);
    }
    catch (e) {}
};

::CrazyBoomer.Hop <- function(player, zPower, xyMult = 1.05)
{
    try
    {
        local vel = player.GetVelocity();
        if (vel == null) vel = Vector(0,0,0);
        player.SetVelocity(Vector(vel.x * xyMult, vel.y * xyMult, zPower.tofloat()));
    }
    catch (e) {}
};

::CrazyBoomer.TryPanic <- function()
{
    if ((Time() - ::CrazyBoomer.LastPanic) < ::CrazyBoomer.PANIC_COOLDOWN)
        return;
    ::CrazyBoomer.LastPanic = Time();
    try { Director.ForcePanicEvent(); }
    catch (e) { try { EntFire("info_director", "PanicEvent", "", 0.0); } catch (e2) {} }
};

::CrazyBoomer.Announce <- function(def)
{
    if (!::CrazyBoomer.ANNOUNCE_TYPE) return;
    local msg = "[Crazy Boomer] [" + def.tier + "] #" + def.id + " " + def.name + " - " + def.desc;
    try { ClientPrint(null, 3, msg); }
    catch (e) { printl(msg); }
};

// ------------------------------------------------------------------------
// Force / list helpers for testing
// ------------------------------------------------------------------------
::CrazyBoomer.ForceNextType <- function(id)
{
    id = id.tointeger();
    if (!(id in ::CrazyBoomer.Types))
    {
        printl("[Crazy Boomer] Invalid type. Valid range: 1-75.");
        return false;
    }
    ::CrazyBoomer.FORCE_NEXT_TYPE = id;
    printl("[Crazy Boomer] Next Boomer forced to #" + id + " " + ::CrazyBoomer.Types[id].name);
    return true;
};

::CrazyBoomer.ClearForcedType <- function()
{
    ::CrazyBoomer.FORCE_NEXT_TYPE = 0;
    printl("[Crazy Boomer] Forced type cleared.");
};

::CrazyBoomer.ListTypes <- function()
{
    printl("========== Crazy Boomer Ability Types ==========");
    for (local i = 1; i <= 75; i++)
    {
        local d = ::CrazyBoomer.Types[i];
        printl("#" + i + " [" + d.tier + "] " + d.name + " - " + d.desc);
    }
    printl("================================================");
};

// Weighted TCG-style director. Weights/active limits are editable in config.
::CrazyBoomer.GetActiveTierCounts <- function()
{
    local counts = {};
    foreach (idx, st in ::CrazyBoomer.Active)
    {
        if (st == null || !("def" in st) || st.def == null) continue;
        local tier = st.def.tier;
        if (!(tier in counts)) counts[tier] <- 0;
        counts[tier]++;
    }
    return counts;
};

::CrazyBoomer.RollType <- function()
{
    if (::CrazyBoomer.FORCE_NEXT_TYPE > 0)
    {
        local forced = ::CrazyBoomer.FORCE_NEXT_TYPE;
        ::CrazyBoomer.FORCE_NEXT_TYPE = 0;
        return forced;
    }

    local tiers = ["Common", "Rare", "SR", "SSR", "SSS", "Variant", "Overload", "Hidden"];
    local tier = null;
    if ("CrazySIDirector" in getroottable())
        tier = ::CrazySIDirector.RollTier(tiers, ::CrazyBoomerConfig.TierWeights, ::CrazyBoomer.GetActiveTierCounts(), ::CrazyBoomerConfig.TierLimits);
    if (tier == null) tier = "Common";

    switch (tier)
    {
        case "Common": return RandomInt(1, 15);
        case "Rare": return RandomInt(16, 30);
        case "SR": return RandomInt(31, 40);
        case "SSR": return RandomInt(41, 50);
        case "SSS": return RandomInt(51, 55);
        case "Variant": return RandomInt(56, 65);
        case "Overload": return RandomInt(66, 70);
        case "Hidden": return RandomInt(71, 75);
    }
    return RandomInt(1, 15);
};

::CrazyBoomer.RandomMirrorVomit <- function()
{
    local list = ["acid", "slow", "leech", "shock", "burn", "poison", "pull", "boost"];
    return list[RandomInt(0, list.len()-1)];
};

::CrazyBoomer.RandomMirrorAura <- function()
{
    local list = ["hop", "regen", "phase", "push", "pull", "toxic", "frost", "shock", "berserk"];
    return list[RandomInt(0, list.len()-1)];
};

::CrazyBoomer.MakeState <- function(player, typeId)
{
    local d = clone ::CrazyBoomer.Types[typeId];
    d.color = clone d.color;
    d.power *= ::CrazyBoomerConfig.GetTierPower(d.tier);
    local st =
    {
        typeId = typeId,
        def = d,
        entity = player.GetBaseEntity(),
        life = ::CrazySIEvents.GetLife(player),
        basePower = d.power,
        phase = 1, nextElite = Time() + 4.0,
        meteorPending = false, meteorDeadline = 0.0,
        meteorAirborne = false,
        originalSpeed = player.GetNetPropFloat("m_flLaggedMovementValue"),
        lastPos = player.GetLocation(),
        nextAction = Time() + RandomFloat(1.7, 3.0),
        boostUntil = 0.0,
        phaseUntil = 0.0,
        phaseOn = false,
        berserkOn = false,
        charge = 0,
        mirrorVomit = "none",
        mirrorAura = "none",
        lastFx = -999.0,
        fxTimes = {}, nextClaw = 0.0,
        detonating = false,
        nextVisualRefresh = Time() + 0.75,
        deathDone = false
    };
    if (d.vomit == "mirror") st.mirrorVomit = ::CrazyBoomer.RandomMirrorVomit();
    if (d.aura == "mirror") st.mirrorAura = ::CrazyBoomer.RandomMirrorAura();
    return st;
};

::CrazyBoomer.ApplyType <- function(player, typeId = 0)
{
    if (!::CrazyBoomer.ENABLED || !::CrazyBoomer.IsBoomer(player)) return;
    if (typeId <= 0 || !(typeId in ::CrazyBoomer.Types)) typeId = ::CrazyBoomer.RollType();

    local idx = player.GetIndex();
    if (idx in ::CrazyBoomer.Active) ::CrazyBoomer.ClearBoomer(idx);
    local st = ::CrazyBoomer.MakeState(player, typeId);
    ::CrazyBoomer.Active[idx] <- st;
    ::CrazyBoomer.ApplyStats(player, st.def);
    if ("CrazyBoomerFX" in getroottable()) ::CrazyBoomerFX.Emit(player, st.def, "spawn", null, st);
    ::CrazyBoomer.Announce(st.def);
    printl("[Crazy Boomer] idx=" + idx + " type=#" + typeId + " " + st.def.name + " tier=" + st.def.tier);
    return true;
};

::CrazyBoomer.ReloadConfig <- function()
{
    try
    {
        ::CrazyBoomerConfig.Init(::CrazyBoomer.Types);
        ::CrazyBoomer.ENABLED = ::CrazyBoomerConfig.Enable;
        ::CrazyBoomer.ANNOUNCE_TYPE = ::CrazyBoomerConfig.Announce_Type;
        if (!::CrazyBoomer.ENABLED) ::CrazyBoomer.ResetRound(::CrazyBoomer.RoundActive);
        if (!::CrazyBoomerConfig.Particle_Enable) ::CrazySIFX.ClearAll();
        if (!::CrazyBoomerConfig.Vomit_Puddle_Enable) ::CrazyBoomerVomit.Clear();
        foreach (idx, st in ::CrazyBoomer.Active)
        {
            if (!::CrazyBoomerConfig.Elite_Phases_Enable && st.phase > 1)
            {
                st.phase = 1; st.def.power = st.basePower;
                st.def.color = clone ::CrazyBoomer.Types[st.typeId].color;
                st.boostUntil = 0.0;
            }
            local p = null;
            try { p = ::CrazySIVSLib.Player(idx); } catch (e) {}
            if (::CrazyBoomer.IsBoomer(p) && "CrazyBoomerFX" in getroottable())
            {
                if (::CrazyBoomerConfig.Glow_Enable) ::CrazyBoomerFX.ApplyGlow(p, st.def);
                else ::CrazyBoomerFX.ClearGlow(p);
            }
        }
        printl("[Crazy Boomer] Config reloaded. New health values apply on next Boomer spawn.");
        return true;
    }
    catch (e) { printl("[Crazy Boomer] Config reload failed: " + e); }
    return false;
};

::CrazyBoomer.ConfigStatus <- function()
{
    printl("[Crazy Boomer] Config=" + (::CrazyBoomerConfig.Loaded ? "READY" : "NOT READY")
        + " | BotHP x" + ::CrazyBoomerConfig.Bot_Health_Multiply
        + " | HumanHP x" + ::CrazyBoomerConfig.Human_Health_Multiply
        + " | AbilityDMG x" + ::CrazyBoomerConfig.Ability_Damage_Multiply
        + " | BotTaken x" + ::CrazyBoomerConfig.Bot_Damage_Taken_Multiply
        + " | HumanTaken x" + ::CrazyBoomerConfig.Human_Damage_Taken_Multiply
        + " | Glow=" + ::CrazyBoomerConfig.Glow_Enable
        + " | Particle=" + ::CrazyBoomerConfig.Particle_Enable);
    local tiers = ["Common", "Rare", "SR", "SSR", "SSS", "Variant", "Overload", "Hidden"];
    foreach (tier in tiers)
        printl("  " + tier + ": weight=" + ::CrazyBoomerConfig.TierWeights[tier] + " limit=" + ::CrazyBoomerConfig.TierLimits[tier]);
};

::CrazyBoomer.DebugVisuals <- function()
{
    printl("========== Crazy Boomer Visual Debug ==========");
    if (::CrazyBoomer.Active.len() <= 0)
    {
        printl("[Crazy Boomer] No active Crazy Boomer.");
        return;
    }
    foreach (idx, st in ::CrazyBoomer.Active)
    {
        try
        {
            local p = ::CrazySIVSLib.Player(idx);
            local gt = p.GetNetPropInt("m_Glow.m_iGlowType");
            local gr = p.GetNetPropInt("m_Glow.m_nGlowRange");
            local gc = p.GetNetPropInt("m_Glow.m_glowColorOverride");
            printl("idx=" + idx + " type=#" + st.typeId + " " + st.def.name
                + " bot=" + ::CrazyBoomerConfig.IsBot(p)
                + " hp=" + p.GetHealth() + "/" + p.GetMaxHealth()
                + " glowType=" + gt + " glowRange=" + gr + " glowColor=" + gc);
        }
        catch (e) { printl("[Crazy Boomer] Visual debug failed for idx=" + idx + ": " + e); }
    }
    printl("===============================================");
};

::CrazyBoomer.Hurt <- function(victim, damage, damageType, attacker = null, radius = 64.0, origin = null)
{
    local mult = 1.0;
    try { mult = ::CrazyBoomerConfig.Ability_Damage_Multiply; } catch (e) {}
    if ("CrazySIDamage" in getroottable())
        return ::CrazySIDamage.Hurt(victim, damage, damageType, attacker, radius, mult, "", origin);
    if (victim == null) return false;
    try { victim.Hurt((damage.tofloat() * mult).tointeger(), damageType, "", attacker, radius.tofloat()); return true; } catch (e2) {}
    return false;
};

// ------------------------------------------------------------------------
// Movement force helpers
// ------------------------------------------------------------------------
::CrazyBoomer.ForceSurvivor <- function(survivor, origin, force, pull, lift)
{
    try
    {
        local pos = survivor.GetLocation();
        local dist = ::CrazyBoomer.Distance(pos, origin);
        if (dist < 1.0) dist = 1.0;
        local dx = pos.x - origin.x;
        local dy = pos.y - origin.y;
        local dz = pos.z - origin.z;
        local sign = pull ? -1.0 : 1.0;
        local vec = Vector((dx/dist) * force * sign, (dy/dist) * force * sign, lift);
        local old = survivor.GetVelocity();
        if (old == null) old = Vector(0,0,0);
        survivor.SetVelocity(old + vec);
    }
    catch (e) {}
};

::CrazyBoomer.RadialForce <- function(origin, radius, force, damage, pull, attacker = null, damageType = DMG_BLAST)
{
    if (origin == null) return;
    try
    {
        foreach (s in ::CrazySIVSLib.EasyLogic.Players.AliveSurvivors())
        {
            if (!::CrazyBoomer.IsSurvivor(s)) continue;
            local dist = ::CrazyBoomer.Distance(s.GetLocation(), origin);
            if (dist > radius) continue;
            if (!::CrazyBoomer.HasLineOfSight(origin,s)) continue;
            local fall = 1.0 - (dist / radius.tofloat());
            if (fall < 0.20) fall = 0.20;
            ::CrazyBoomer.ForceSurvivor(s, origin, force * fall, pull, pull ? 80.0 : 150.0);
            if (damage > 0)
            {
                local dmg = (damage * fall).tointeger();
                if (dmg < 1) dmg = 1;
                ::CrazyBoomer.Hurt(s, dmg, damageType, attacker, radius.tofloat());
            }
        }
    }
    catch (e) { printl("[Crazy Boomer] radial force error: " + e); }
};

// ------------------------------------------------------------------------
// Survivor timed effects
// ------------------------------------------------------------------------
::CrazyBoomer.GetVictimState <- function(victim)
{
    local idx = victim.GetIndex();
    if (!(idx in ::CrazyBoomer.VictimEffects))
    {
        local baseSpeed = 1.0;
        try { baseSpeed = victim.GetNetPropFloat("m_flLaggedMovementValue"); } catch (e) {}
        ::CrazyBoomer.VictimEffects[idx] <-
        {
            entity = victim.GetBaseEntity(),
            life = ::CrazySIEvents.GetLife(victim),
            lastAppliedSpeed = baseSpeed,
            baseSpeed = baseSpeed,
            slowUntil = 0.0,
            slowFactor = 1.0,
            dotUntil = 0.0,
            dotDamage = 0,
            dotType = DMG_POISON,
            nextDot = 0.0,
            attackerIdx = 0,
            parasiteStacks = 0,
            beaconUntil = 0.0,
            beaconRadius = 0.0,
            beaconDamage = 0,
            nextBeacon = 0.0
        };
    }
    return ::CrazyBoomer.VictimEffects[idx];
};

::CrazyBoomer.AddSlow <- function(victim, duration, factor)
{
    local e = ::CrazyBoomer.GetVictimState(victim);
    local until = Time() + duration;
    if (until > e.slowUntil) e.slowUntil = until;
    if (factor < e.slowFactor) e.slowFactor = factor;
};

::CrazyBoomer.AddDot <- function(victim, duration, damage, damageType, attackerIdx)
{
    local e = ::CrazyBoomer.GetVictimState(victim);
    local until = Time() + duration;
    if (until > e.dotUntil) e.dotUntil = until;
    if (damage > e.dotDamage) e.dotDamage = damage.tointeger();
    e.dotType = damageType;
    e.attackerIdx = attackerIdx;
    e.attackerLife <- ::CrazySIEvents.GetLife(::CrazySI.SafePlayer(attackerIdx));
    if (e.nextDot < Time()) e.nextDot = Time() + 0.5;
};

::CrazyBoomer.ApplyAreaEffect <- function(origin, radius, duration, damage, slowFactor, attackerIdx, damageType)
{
    try
    {
        foreach (s in ::CrazySIVSLib.EasyLogic.Players.AliveSurvivors())
        {
            if (!::CrazyBoomer.IsSurvivor(s)) continue;
            if (::CrazyBoomer.Distance(s.GetLocation(), origin) > radius) continue;
            if (!::CrazyBoomer.HasLineOfSight(origin,s)) continue;
            if (damage > 0) ::CrazyBoomer.AddDot(s, duration, damage, damageType, attackerIdx);
            if (slowFactor < 1.0) ::CrazyBoomer.AddSlow(s, duration, slowFactor);
        }
    }
    catch (e) {}
};

::CrazyBoomer.EchoHit <- function(params)
{
    if (!("victimIdx" in params)) return false;
    local v = null;
    try { v = ::CrazySIVSLib.Player(params.victimIdx); } catch (e) { v = null; }
    if (!::CrazyBoomer.IsSurvivor(v)) return false;
    if ("life" in params && ::CrazySIEvents.GetLife(v) != params.life) return false;
    if ("epoch" in params && ::CrazyBoomer.RoundSerial != params.epoch) return false;
    if ("entity" in params && v.GetBaseEntity() != params.entity) return false;
    local atk = null;
    try
    {
        atk = ::CrazySIVSLib.Player(params.attackerIdx);
        if (!::CrazyBoomer.IsBoomer(atk)) atk = null;
    }
    catch (e) { atk = null; }
    try
    {
        ::CrazyBoomer.Hurt(v, params.damage, params.damageType, atk, 64.0);
        if (params.slow > 0.0) ::CrazyBoomer.AddSlow(v, 1.5, params.slow);
    }
    catch (e) {}
    return false;
};

::CrazyBoomer.DoChainShock <- function(victim, boomer, power)
{
    local center = victim.GetLocation();
    local bidx = boomer.GetIndex();
    ::CrazyBoomer.Hurt(victim, (3.0*power).tointeger(), DMG_SHOCK, boomer, 64.0);
    ::CrazyBoomer.ForceSurvivor(victim, boomer.GetLocation(), 170.0 + 55.0*power, false, 160.0);
    try
    {
        foreach (s in ::CrazySIVSLib.EasyLogic.Players.AliveSurvivors())
        {
            if (!::CrazyBoomer.IsSurvivor(s) || s.GetIndex() == victim.GetIndex()) continue;
            local dist = ::CrazyBoomer.Distance(s.GetLocation(), center);
            if (dist > (230.0 + 20.0*power)) continue;
            ::CrazyBoomer.Hurt(s, (2.0*power).tointeger(), DMG_SHOCK, boomer, 64.0);
            ::CrazyBoomer.ForceSurvivor(s, center, 145.0 + 45.0*power, false, 120.0);
            ::CrazyBoomer.AddDot(s, 2.5, (1.0*power).tointeger(), DMG_SHOCK, bidx);
        }
    }
    catch (e) {}
};

::CrazyBoomer.RandomSurvivor <- function()
{
    local list = [];
    try
    {
        foreach (s in ::CrazySIVSLib.EasyLogic.Players.AliveSurvivors())
            if (::CrazyBoomer.IsSurvivor(s)) list.append(s);
    }
    catch (e) {}
    if (list.len() <= 0) return null;
    return list[RandomInt(0, list.len()-1)];
};

::CrazyBoomer.BlinkTowardSurvivor <- function(player,power)
{
    local target = ::CrazyBoomer.RandomSurvivor();
    if (target == null) return;
    try
    {
        local from = player.GetLocation();
        local delta = target.GetLocation() - from;
        delta.z = 0.0;
        local distance = delta.Length();
        if (distance < 170.0) return;
        delta = delta * ((distance > 300.0) ? (230.0/distance) : ((distance-130.0)/distance));
        local dest = from + delta;
        // A short bounded blink with body-clearance rays avoids placing a Boomer
        // on the far side of a wall, inside a survivor or over a missing floor.
        foreach (offset in [Vector(0,0,12),Vector(0,0,60),Vector(18,0,32),Vector(-18,0,32),Vector(0,18,32),Vector(0,-18,32)])
        {
            local ray = { start=from+offset, end=dest+offset, mask=33636363, ignore=player.GetBaseEntity() };
            TraceLine(ray);
            if ("hit" in ray && ray.hit) return;
        }
        local floor = { start=dest+Vector(0,0,20), end=dest-Vector(0,0,80), mask=16395, ignore=player.GetBaseEntity() };
        TraceLine(floor);
        if (!("hit" in floor) || !floor.hit) return;
        if ("pos" in floor) dest.z = floor.pos.z + 4.0;
        player.SetLocation(dest);
        ::CrazyBoomer.Hop(player,90.0+20.0*power,1.02);
    }
    catch (e) { ::CrazySI.Error("Boomer blink: " + e); }
};

// ------------------------------------------------------------------------
// Vomit abilities: triggered when a survivor actually becomes biled.
// ------------------------------------------------------------------------

::CrazyBoomer.Think <- function(params)
{
    ::CrazySIFX.Prune();
    ::CrazySIDamage.Prune();
    if (!::CrazyBoomer.RoundActive || !::CrazyBoomer.ENABLED) return true;
    local now = Time();
    if (now >= ::CrazyBoomer.NextDiscoveryScan)
    {
        ::CrazyBoomer.NextDiscoveryScan = now + 0.75;
        ::CrazyBoomer.Rescan();
    }
    // Iterate snapshots: an ability may synchronously fire a death callback.
    foreach (idx,st in clone ::CrazyBoomer.Active)
    {
        try
        {
            local player = ::CrazySI.SafePlayer(st.entity);
            if (!::CrazyBoomer.SameLife(player,st)) { ::CrazyBoomer.ClearBoomer(idx); continue; }
            if (!::CrazyBoomer.IsBoomer(player))
            {
                if (player.IsEntityValid() && player.GetPlayerType() == Z_BOOMER && !player.IsAlive() && !st.deathDone)
                    ::CrazyBoomerEventModule.OnDeath(player,null,{});
                else ::CrazyBoomer.ClearBoomer(idx);
                continue;
            }
            st.lastPos = player.GetLocation();
            st.healthRatio <- ::CrazyBoomer.GetHealthSafe(player).tofloat() / ::CrazyBoomer.GetMaxHealthSafe(player);
            ::CrazyBoomer.UpdateElite(player,st,now);
            ::CrazyBoomer.ProcessMeteor(player,st,now);
            if (now >= st.nextVisualRefresh)
            {
                if (::CrazyBoomerConfig.Glow_Enable) ::CrazyBoomerFX.ApplyGlow(player,st.def);
                else ::CrazyBoomerFX.ClearGlow(player);
                st.nextVisualRefresh = now + 1.0;
            }
            local speed = st.def.speed;
            if (st.boostUntil > now) speed += 0.30 + 0.07*st.def.power;
            if (st.berserkOn) speed += 0.35;
            if (st.phase > 1) speed += (st.phase == 3) ? 0.15 : 0.08;
            ::CrazyBoomer.SetMoveSpeed(player,speed);
            if (st.phaseOn && now >= st.phaseUntil) { st.phaseOn = false; ::CrazyBoomer.SetVisual(player,st.def); }
            if (now >= st.nextAction && st.def.aura != "none")
            {
                ::CrazyBoomer.DoAura(idx,st,player,now);
                if (st.phase > 1) st.nextAction = now + (st.nextAction-now)*::CrazyBoomerConfig.Elite_Cooldown_Multiply;
            }
        }
        catch (e) { st.nextAction = now + 1.0; ::CrazySI.Error("Boomer #"+st.typeId+": "+e); }
    }
    ::CrazyBoomerVomit.Think(now);
    ::CrazyBoomer.ProcessDeathFields(now);
    foreach (idx,ef in clone ::CrazyBoomer.VictimEffects)
    {
        local victim = ::CrazySI.SafePlayer(ef.entity);
        if (!::CrazyBoomer.IsSurvivor(victim) || !::CrazyBoomer.SameLife(victim,ef)) { ::CrazyBoomer.ClearVictim(idx); continue; }
        if (ef.slowUntil > now)
        {
            ef.lastAppliedSpeed = ef.baseSpeed * ef.slowFactor;
            ::CrazyBoomer.SetMoveSpeed(victim,ef.lastAppliedSpeed);
        }
        else
        {
            if (abs(victim.GetNetPropFloat("m_flLaggedMovementValue")-ef.lastAppliedSpeed) < 0.01)
                ::CrazyBoomer.SetMoveSpeed(victim,ef.baseSpeed);
            ef.lastAppliedSpeed = ef.baseSpeed;
            ef.slowFactor = 1.0;
        }
        if (ef.beaconUntil > now && now >= ef.nextBeacon)
        {
            foreach (other in ::VSLib.EasyLogic.Players.AliveSurvivors())
            {
                if (!::CrazyBoomer.IsSurvivor(other) || other.GetIndex() == idx) continue;
                if (::CrazyBoomer.Distance(other.GetLocation(),victim.GetLocation()) > ef.beaconRadius) continue;
                if (!::CrazyBoomer.HasLineOfSight(victim.GetLocation(),other)) continue;
                ::CrazyBoomer.Hurt(other,ef.beaconDamage,DMG_POISON,null);
                ::CrazyBoomer.AddSlow(other,1.2,0.90);
            }
            ef.nextBeacon = now + 1.0;
        }
        if (ef.dotUntil > now && now >= ef.nextDot)
        {
            local attacker = ::CrazySI.SafePlayer(ef.attackerIdx);
            if (!::CrazyBoomer.IsBoomer(attacker) || !("attackerLife" in ef) || ::CrazySIEvents.GetLife(attacker) != ef.attackerLife) attacker = null;
            ::CrazyBoomer.Hurt(victim,ef.dotDamage,ef.dotType,attacker);
            ef.nextDot = now + 1.0;
        }
        if (ef.slowUntil <= now && ef.dotUntil <= now && ef.beaconUntil <= now) ::CrazyBoomer.ClearVictim(idx);
    }
    foreach (idx,st in clone ::CrazyBoomer.RecentlyDead)
        if (now >= st.deadUntil) delete ::CrazyBoomer.RecentlyDead[idx];
    return true;
};

::CrazyBoomer.TransferControl <- function(fromPlayer, toPlayer)
{
    if (toPlayer == null || !::CrazyBoomer.IsBoomer(toPlayer)) return false;
    local fromIdx = -1;
    local toIdx = -1;
    try { toIdx = toPlayer.GetIndex(); } catch (e) { return false; }
    try { if (fromPlayer != null) fromIdx = fromPlayer.GetIndex(); } catch (e2) { fromIdx = -1; }

    local st = null;
    if (fromIdx > 0 && fromIdx in ::CrazyBoomer.Active)
    {
        if (fromIdx in ::CrazyBoomerVomit.Casts) delete ::CrazyBoomerVomit.Casts[fromIdx];
        st = ::CrazyBoomer.Active[fromIdx];
        delete ::CrazyBoomer.Active[fromIdx];
    }
    else if (toIdx in ::CrazyBoomer.Active) st = ::CrazyBoomer.Active[toIdx];

    if (st == null)
    {
        ::CrazyBoomer.ApplyType(toPlayer);
        return true;
    }

    st.entity = toPlayer.GetBaseEntity();
    st.life = ::CrazySIEvents.GetLife(toPlayer);
    ::CrazyBoomer.Active[toIdx] <- st;
    try { st.lastPos = toPlayer.GetLocation(); } catch (e3) {}
    local preserve = true;
    try { preserve = ::CrazyBoomerConfig.Preserve_Health_Ratio_On_Control_Change; } catch (e4) {}
    local sourceRatio = (preserve && "healthRatio" in st) ? st.healthRatio : -1.0;
    if (preserve && ::CrazyBoomer.IsBoomer(fromPlayer))
    {
        local sourceMax = ::CrazyBoomer.GetMaxHealthSafe(fromPlayer);
        local sourceHp = ::CrazyBoomer.GetHealthSafe(fromPlayer);
        if (sourceMax > 0)
        {
            sourceRatio = sourceHp.tofloat() / sourceMax.tofloat();
            if (sourceRatio < 0.01) sourceRatio = 0.01;
            if (sourceRatio > 1.0) sourceRatio = 1.0;
        }
    }
    ::CrazyBoomer.ApplyStats(toPlayer, st.def, false);
    if (sourceRatio > 0.0)
    {
        local newMax = ::CrazyBoomer.GetMaxHealthSafe(toPlayer);
        local newHp = ((newMax.tofloat() * sourceRatio) + 0.5).tointeger();
        if (newHp < 1) newHp = 1;
        try { toPlayer.SetRawHealth(newHp); } catch (e5) {}
    }
    printl("[Crazy Boomer] control transfer type #" + st.typeId + " -> idx=" + toIdx + " bot=" + ::CrazyBoomerConfig.IsBot(toPlayer));
    return true;
};

::CrazyBoomer.QueueControlTransfer <- function(fromPlayer,toPlayer,attempt = 0)
{
    if (toPlayer == null || !toPlayer.IsEntityValid()) return false;
    if (::CrazyBoomer.IsBoomer(toPlayer)) return ::CrazyBoomer.TransferControl(fromPlayer,toPlayer);
    if (attempt >= 5) return false;
    ::VSLib.Timers.AddTimer(0.15,false,function(data)
    {
        if (::CrazyBoomer.RoundSerial != data.epoch || ::CrazySIEvents.GetLife(data.toPlayer) != data.life) return false;
        ::CrazyBoomer.QueueControlTransfer(data.fromPlayer,data.toPlayer,data.attempt+1);
        return false;
    },{fromPlayer=fromPlayer,toPlayer=toPlayer,attempt=attempt,epoch=::CrazyBoomer.RoundSerial,life=::CrazySIEvents.GetLife(toPlayer)});
    return true;
};

::CrazyBoomer.Rescan <- function()
{
    if (!::CrazyBoomer.RoundActive || !::CrazyBoomer.ENABLED) return 0;
    local applied = 0;
    local ent = null;
    while ((ent = Entities.FindByClassname(ent,"player")) != null)
    {
        local player = ::CrazySI.SafePlayer(ent);
        if (!::CrazyBoomer.IsBoomer(player)) continue;
        local idx = player.GetIndex();
        if (idx in ::CrazyBoomer.Active && !::CrazyBoomer.SameLife(player,::CrazyBoomer.Active[idx]))
            ::CrazyBoomer.ClearBoomer(idx);
        if (!(idx in ::CrazyBoomer.Active))
        {
            ::CrazyBoomer.ApplyType(player);
            applied++;
        }
    }
    return applied;
};

::CrazyBoomer.Status <- function()
{
    if ("CrazyBoomerIntegration" in getroottable()) return ::CrazyBoomerIntegration.Print();
    ::CrazyBoomer.ConfigStatus();
    return "integration_not_loaded";
};

::CrazyBoomer.LogicReady <- true;
printl("[Crazy Boomer] logic/stat core ready.");
