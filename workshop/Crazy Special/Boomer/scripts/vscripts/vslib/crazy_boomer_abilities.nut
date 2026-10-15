// ============================================================================
// Crazy Boomer - Ability Engine
// Version 3.1.0
// Boomer-only vomit/aura/death mechanics. Future SI modules use their own file.
// ============================================================================

if (!("CrazyBoomer" in getroottable()) || !::CrazyBoomer.LogicReady)
    throw "CrazyBoomer logic must load before abilities";

::CrazyBoomer.DoVomitAbility <- function(victim, boomer, kindOverride = null)
{
    if (!::CrazyBoomer.ENABLED || !::CrazyBoomer.IsSurvivor(victim) || boomer == null) return;
    local bidx = -1;
    try { bidx = boomer.GetIndex(); } catch (e) { return; }
    local st = (bidx in ::CrazyBoomer.Active) ? ::CrazyBoomer.Active[bidx] : null;
    // Explosion bile can arrive after player_death. Preserve that life briefly.
    if (st == null && bidx in ::CrazyBoomer.RecentlyDead) st = ::CrazyBoomer.RecentlyDead[bidx];
    if (st == null || !::CrazyBoomer.RoundActive || !::CrazyBoomer.SameLife(boomer,st)) return;
    local d = st.def;
    local kind = (kindOverride != null) ? kindOverride : ((d.vomit == "mirror") ? st.mirrorVomit : d.vomit);
    local p = d.power;
    local origin = null;
    try { origin = boomer.GetLocation(); } catch (e) {}
    if ("CrazyBoomerFX" in getroottable())
    {
        local fxPos = null;
        try { fxPos = victim.GetLocation() + Vector(0,0,22); } catch (e) { fxPos = origin; }
        local fxdef = clone d; fxdef.vomit = kind;
        ::CrazyBoomerFX.Emit(boomer, fxdef, "vomit", fxPos, st, victim);
    }

    if ("CrazyBoomerSuperTank" in getroottable() &&
        ::CrazyBoomerSuperTank.DoVomit(victim,boomer,kind,st)) return;
    switch (kind)
    {
        case "acid":
            ::CrazyBoomer.Hurt(victim, (3.0*p).tointeger(), DMG_POISON, boomer, 64.0);
            ::CrazyBoomer.AddDot(victim, 4.0 + p, (2.0*p).tointeger(), DMG_POISON, bidx);
            break;

        case "slow":
            ::CrazyBoomer.AddSlow(victim, 4.0 + (1.5*p), 0.72 - (0.04*p));
            break;

        case "leech":
            ::CrazyBoomer.Heal(boomer, (28.0*p).tointeger());
            ::CrazyBoomer.Hurt(victim, (2.0*p).tointeger(), DMG_POISON, boomer, 64.0);
            break;

        case "panic":
            ::CrazyBoomer.Hurt(victim, (2.5*p).tointeger(), DMG_SONIC, boomer, 64.0);
            ::CrazyBoomer.TryPanic();
            break;

        case "shock":
            ::CrazyBoomer.Hurt(victim, (3.0*p).tointeger(), DMG_SHOCK, boomer, 64.0);
            if (origin != null) ::CrazyBoomer.ForceSurvivor(victim, origin, 180.0 + 75.0*p, false, 170.0);
            break;

        case "burn":
            ::CrazyBoomer.Hurt(victim, (3.0*p).tointeger(), DMG_BURN, boomer, 64.0);
            ::CrazyBoomer.AddDot(victim, 3.0 + p, (2.0*p).tointeger(), DMG_BURN, bidx);
            break;

        case "poison":
            ::CrazyBoomer.AddDot(victim, 6.0 + (1.5*p), (2.5*p).tointeger(), DMG_POISON, bidx);
            break;

        case "area":
            if (origin != null) ::CrazyBoomer.ApplyAreaEffect(victim.GetLocation(), 220.0 + 20.0*p, 4.0, (1.4*p).tointeger(), 0.88, bidx, DMG_POISON);
            break;

        case "boost":
            st.boostUntil = Time() + 2.5 + (0.3*p);
            ::CrazyBoomer.Heal(boomer, (12.0*p).tointeger());
            ::CrazyBoomer.Hop(boomer, 150.0 + 20.0*p, 1.08);
            break;

        case "pull":
            ::CrazyBoomer.Hurt(victim, (2.0*p).tointeger(), DMG_CRUSH, boomer, 64.0);
            if (origin != null) ::CrazyBoomer.ForceSurvivor(victim, origin, 170.0 + 60.0*p, true, 70.0);
            ::CrazyBoomer.AddSlow(victim, 2.0 + p, 0.82);
            break;

        case "chainshock":
            ::CrazyBoomer.DoChainShock(victim, boomer, p);
            break;

        case "echo":
            ::CrazyBoomer.Hurt(victim, (2.0*p).tointeger(), DMG_SONIC, boomer, 64.0);
            CrazySITimers.AddTimer(0.85, false, ::CrazyBoomer.EchoHit,
            {
                victimIdx = victim.GetIndex(), attackerIdx = bidx,
                life = ::CrazySIEvents.GetLife(victim), entity = victim.GetBaseEntity(), epoch = ::CrazyBoomer.RoundSerial,
                damage = (2.0*p).tointeger(), damageType = DMG_SONIC, slow = 0.88
            });
            CrazySITimers.AddTimer(1.70, false, ::CrazyBoomer.EchoHit,
            {
                victimIdx = victim.GetIndex(), attackerIdx = bidx,
                life = ::CrazySIEvents.GetLife(victim), entity = victim.GetBaseEntity(), epoch = ::CrazyBoomer.RoundSerial,
                damage = (2.5*p).tointeger(), damageType = DMG_SHOCK, slow = 0.82
            });
            break;

        case "parasite":
            local pe = ::CrazyBoomer.GetVictimState(victim);
            pe.parasiteStacks++;
            if (pe.parasiteStacks > 5) pe.parasiteStacks = 5;
            ::CrazyBoomer.AddDot(victim, 7.0 + p, ((1.6*p) + pe.parasiteStacks).tointeger(), DMG_POISON, bidx);
            ::CrazyBoomer.AddSlow(victim, 3.0 + p, 0.88 - 0.03*pe.parasiteStacks);
            break;

        case "timestop":
            ::CrazyBoomer.Hurt(victim, (2.0*p).tointeger(), DMG_SHOCK, boomer, 64.0);
            ::CrazyBoomer.AddSlow(victim, 2.0 + 0.6*p, 0.45);
            break;

        case "beacon":
            local be = ::CrazyBoomer.GetVictimState(victim);
            be.beaconUntil = Time() + 5.0 + p;
            be.beaconRadius = 190.0 + 25.0*p;
            be.beaconDamage = (1.7*p).tointeger();
            ::CrazyBoomer.AddSlow(victim, 3.0, 0.80);
            break;

        case "corrupt":
            ::CrazyBoomer.AddDot(victim, 5.0 + p, (2.0*p).tointeger(), DMG_POISON, bidx);
            ::CrazyBoomer.AddSlow(victim, 4.0 + p, 0.70);
            if (origin != null)
                ::CrazyBoomer.ForceSurvivor(victim, origin, 220.0 + 50.0*p, (RandomInt(0,1) == 0), 130.0);
            break;

        case "chaos":
            local chaosList = ["acid", "slow", "leech", "panic", "shock", "burn", "poison", "pull", "chainshock", "timestop", "corrupt"];
            local chosen = chaosList[RandomInt(0, chaosList.len()-1)];
            ::CrazyBoomer.DoVomitAbility(victim, boomer, chosen);
            break;

        case "combo":
            ::CrazyBoomer.Hurt(victim, (3.0*p).tointeger(), DMG_SHOCK, boomer, 64.0);
            ::CrazyBoomer.AddDot(victim, 5.0 + p, (2.0*p).tointeger(), DMG_POISON, bidx);
            ::CrazyBoomer.AddSlow(victim, 3.0 + p, 0.78);
            if (origin != null) ::CrazyBoomer.ForceSurvivor(victim, origin, 150.0 + 50.0*p, false, 140.0);
            ::CrazyBoomer.Heal(boomer, (10.0*p).tointeger());
            break;
    }
};

// ------------------------------------------------------------------------
// Aura / periodic abilities
// ------------------------------------------------------------------------
::CrazyBoomer.DoAura <- function(idx, st, player, now, kindOverride = null)
{
    local d = st.def;
    local kind = (kindOverride != null) ? kindOverride : ((d.aura == "mirror") ? st.mirrorAura : d.aura);
    local p = d.power;
    local origin = st.lastPos;
    if ("CrazyBoomerFX" in getroottable())
    {
        local fxdef = clone d; fxdef.aura = kind;
        ::CrazyBoomerFX.Emit(player, fxdef, "aura", origin + Vector(0,0,24), st);
    }

    if ("CrazyBoomerSuperTank" in getroottable() &&
        ::CrazyBoomerSuperTank.DoAura(idx,st,player,now,kind)) return;
    switch (kind)
    {
        case "hop":
            ::CrazyBoomer.Hop(player, 280.0 + 40.0*p, 1.10);
            st.nextAction = now + RandomFloat(1.5, 2.5);
            break;

        case "regen":
            ::CrazyBoomer.Heal(player, (7.0*p).tointeger());
            st.nextAction = now + 1.5;
            break;

        case "phase":
            st.phaseOn = !st.phaseOn;
            if (st.phaseOn)
            {
                st.phaseUntil = now + 1.2 + (0.2*p);
                ::CrazyBoomer.SetVisual(player, d, 40);
                st.boostUntil = st.phaseUntil;
                st.nextAction = now + 1.4 + (0.2*p);
            }
            else
            {
                ::CrazyBoomer.SetVisual(player, d);
                st.nextAction = now + 2.0;
            }
            break;

        case "push":
            ::CrazyBoomer.RadialForce(origin, 210.0 + 22.0*p, 235.0 + 35.0*p, 0, false, player);
            st.nextAction = now + 3.6;
            break;

        case "pull":
            ::CrazyBoomer.RadialForce(origin, 235.0 + 25.0*p, 190.0 + 35.0*p, 0, true, player);
            st.nextAction = now + 3.2;
            break;

        case "toxic":
            ::CrazyBoomer.ApplyAreaEffect(origin, 175.0 + 18.0*p, 2.2, (1.5*p).tointeger(), 1.0, idx, (d.vomit == "burn") ? DMG_BURN : DMG_POISON);
            st.nextAction = now + 2.0;
            break;

        case "frost":
            ::CrazyBoomer.ApplyAreaEffect(origin, 200.0 + 18.0*p, 2.5, 0, 0.82 - 0.02*p, idx, DMG_GENERIC);
            st.nextAction = now + 2.2;
            break;

        case "shock":
            ::CrazyBoomer.RadialForce(origin, 210.0 + 20.0*p, 225.0 + 35.0*p, (1.8*p).tointeger(), false, player, DMG_SHOCK);
            st.nextAction = now + 3.0;
            break;

        case "berserk":
            st.berserkOn = !st.berserkOn;
            if (st.berserkOn)
            {
                st.boostUntil = now + 1.8;
                ::CrazyBoomer.Hop(player, 270.0 + 35.0*p, 1.15);
                st.nextAction = now + 1.8;
            }
            else
                st.nextAction = now + 2.3;
            break;

        case "pulse":
            st.charge++;
            local doPull = ((st.charge % 2) == 0);
            ::CrazyBoomer.RadialForce(origin, 235.0 + 22.0*p, 250.0 + 30.0*p, (1.3*p).tointeger(), doPull, player, DMG_SHOCK);
            st.nextAction = now + 2.7;
            break;

        case "reactor":
            st.charge++;
            if (st.charge >= 3)
            {
                ::CrazyBoomer.RadialForce(origin, 290.0 + 20.0*p, 330.0 + 40.0*p, (4.0*p).tointeger(), false, player, DMG_BLAST);
                st.charge = 0;
                st.nextAction = now + 3.8;
            }
            else
            {
                ::CrazyBoomer.RadialForce(origin, 180.0, 120.0 + 30.0*p, 0, false, player);
                st.nextAction = now + 1.8;
            }
            break;

        case "meteor":
            ::CrazyBoomer.Hop(player, 390.0 + 35.0*p, 1.18);
            st.meteorPending = true;
            st.meteorAirborne = false;
            st.meteorDeadline = now + 3.0;
            st.nextAction = now + 3.4;
            break;

        case "drain":
            local drained = 0;
            try
            {
                foreach (s in ::CrazySIVSLib.EasyLogic.Players.AliveSurvivors())
                {
                    if (!::CrazyBoomer.IsSurvivor(s)) continue;
                    if (::CrazyBoomer.Distance(s.GetLocation(), origin) > 210.0 + 18.0*p) continue;
                    if (!::CrazyBoomer.HasLineOfSight(origin,s)) continue;
                    local dmg = (1.8*p).tointeger();
                    if (dmg < 1) dmg = 1;
                    ::CrazyBoomer.Hurt(s, dmg, DMG_POISON, player, 64.0);
                    drained += dmg;
                }
            }
            catch (e) {}
            if (drained > 0) ::CrazyBoomer.Heal(player, drained * 2);
            st.nextAction = now + 1.8;
            break;

        case "warp":
            ::CrazyBoomer.BlinkTowardSurvivor(player, p);
            st.boostUntil = now + 1.6;
            st.nextAction = now + 4.2 - (0.35*p);
            if (st.nextAction < now + 2.3) st.nextAction = now + 2.3;
            break;

        case "countdown":
            st.charge++;
            st.boostUntil = now + 1.5;
            ::CrazyBoomer.Hop(player, 170.0 + 20.0*p, 1.08);
            if (st.charge >= 4)
            {
                ::CrazyBoomer.RadialForce(origin, 260.0 + 20.0*p, 320.0 + 35.0*p, (3.5*p).tointeger(), false, player, DMG_BLAST);
                st.detonating = true;
                player.Damage(::CrazyBoomer.GetMaxHealthSafe(player) + 1000, DMG_GENERIC, player);
            }
            st.nextAction = now + 1.7;
            break;

        case "quake":
            ::CrazyBoomer.RadialForce(origin, 275.0 + 20.0*p, 260.0 + 30.0*p, (2.0*p).tointeger(), false, player, DMG_CRUSH);
            st.nextAction = now + 2.6;
            break;

        case "cyclone":
            st.charge++;
            local pullWave = ((st.charge % 2) == 1);
            ::CrazyBoomer.RadialForce(origin, 285.0 + 18.0*p, 300.0 + 35.0*p, (1.4*p).tointeger(), pullWave, player, DMG_SHOCK);
            st.nextAction = now + 1.9;
            break;

        case "necro":
            ::CrazyBoomer.ApplyAreaEffect(origin, 235.0 + 20.0*p, 3.2, (1.6*p).tointeger(), 0.88, idx, DMG_POISON);
            if ((st.charge++ % 3) == 2) ::CrazyBoomer.TryPanic();
            st.nextAction = now + 2.5;
            break;

        case "singularity":
            st.charge++;
            ::CrazyBoomer.RadialForce(origin, 330.0 + 20.0*p, 340.0 + 40.0*p, (2.0*p).tointeger(), true, player, DMG_CRUSH);
            if ((st.charge % 2) == 0)
            {
                CrazySITimers.AddTimer(0.55, false, ::CrazyBoomer.DelayedVoidPush,
                {
                    origin = origin, epoch = ::CrazyBoomer.RoundSerial,
                    radius = 310.0 + 20.0*p,
                    force = 450.0 + 45.0*p,
                    damage = (3.2*p).tointeger()
                });
            }
            st.nextAction = now + 2.7;
            break;

        case "chaos":
            local auraList = ["hop", "regen", "phase", "push", "pull", "toxic", "frost", "shock", "berserk", "pulse", "reactor", "drain", "quake", "cyclone"];
            local chosenAura = auraList[RandomInt(0, auraList.len()-1)];
            ::CrazyBoomer.DoAura(idx, st, player, now, chosenAura);
            break;

        case "combo":
            st.charge++;
            ::CrazyBoomer.Heal(player, (5.0*p).tointeger());
            if ((st.charge % 3) == 1)
                ::CrazyBoomer.RadialForce(origin, 240.0 + 15.0*p, 210.0 + 30.0*p, (1.5*p).tointeger(), true, player, DMG_CRUSH);
            else if ((st.charge % 3) == 2)
                ::CrazyBoomer.ApplyAreaEffect(origin, 205.0 + 15.0*p, 2.5, (1.5*p).tointeger(), 0.86, idx, DMG_POISON);
            else
                ::CrazyBoomer.RadialForce(origin, 255.0 + 15.0*p, 285.0 + 35.0*p, (2.2*p).tointeger(), false, player, DMG_SHOCK);
            st.nextAction = now + 2.4;
            break;

        default:
            st.nextAction = now + 3.0;
            break;
    }
};

// ------------------------------------------------------------------------
// Death abilities
// ------------------------------------------------------------------------
::CrazyBoomer.DelayedVoidPush <- function(params)
{
    if (!("origin" in params) || !::CrazyBoomer.RoundActive) return false;
    if ("epoch" in params && params.epoch != ::CrazyBoomer.RoundSerial) return false;
    ::CrazyBoomer.RadialForce(params.origin, params.radius, params.force, params.damage, false, null, DMG_SHOCK);
    return false;
};

::CrazyBoomer.DoDeathAbility <- function(idx, attacker = null)
{
    if (!(idx in ::CrazyBoomer.Active)) return;
    local st = ::CrazyBoomer.Active[idx];
    if (st.deathDone) return;
    st.deathDone = true;

    local d = st.def;
    local p = d.power;
    local origin = st.lastPos;
    attacker = ::CrazySI.SafePlayer(st.entity); // Attribute the burst to the exploding Boomer.
    local kind = d.death;
    if ("CrazyBoomerFX" in getroottable())
        ::CrazyBoomerFX.Emit(null, d, "death", origin + Vector(0,0,18), st);

    switch (kind)
    {
        case "acid":
            ::CrazyBoomer.AddDeathField(origin, 245.0 + 20.0*p, 5.0, (2.3*p).tointeger(), 0.90, DMG_POISON);
            break;

        case "fire":
            ::CrazyBoomer.AddDeathField(origin, 245.0 + 20.0*p, 4.0, (2.6*p).tointeger(), 1.0, DMG_BURN);
            ::CrazyBoomer.RadialForce(origin, 235.0, 220.0 + 30.0*p, (2.0*p).tointeger(), false, attacker, DMG_BURN);
            break;

        case "shock":
            ::CrazyBoomer.RadialForce(origin, 275.0 + 20.0*p, 380.0 + 45.0*p, (4.0*p).tointeger(), false, attacker, DMG_SHOCK);
            break;

        case "gravity":
            ::CrazyBoomer.RadialForce(origin, 310.0 + 20.0*p, 330.0 + 35.0*p, (3.0*p).tointeger(), true, attacker, DMG_CRUSH);
            break;

        case "panic":
            ::CrazyBoomer.RadialForce(origin, 260.0 + 20.0*p, 300.0 + 35.0*p, (3.0*p).tointeger(), false, attacker, DMG_BLAST);
            ::CrazyBoomer.TryPanic();
            break;

        case "blast":
            ::CrazyBoomer.RadialForce(origin, 285.0 + 25.0*p, 420.0 + 45.0*p, (5.0*p).tointeger(), false, attacker, DMG_BLAST);
            break;

        case "toxic":
            ::CrazyBoomer.AddDeathField(origin, 285.0 + 20.0*p, 6.0, (2.7*p).tointeger(), 0.86, DMG_POISON);
            break;

        case "mega":
            ::CrazyBoomer.RadialForce(origin, 340.0 + 25.0*p, 500.0 + 55.0*p, (7.0*p).tointeger(), false, attacker, DMG_BLAST);
            ::CrazyBoomer.AddDeathField(origin, 280.0 + 15.0*p, 5.0, (2.0*p).tointeger(), 0.86, DMG_POISON);
            if (d.tier == "SSS" || d.id == 42 || d.id == 48) ::CrazyBoomer.TryPanic();
            break;

        case "void":
            ::CrazyBoomer.RadialForce(origin, 390.0 + 20.0*p, 430.0 + 50.0*p, (5.0*p).tointeger(), true, attacker, DMG_CRUSH);
            CrazySITimers.AddTimer(0.45, false, ::CrazyBoomer.DelayedVoidPush,
            {
                origin = origin, epoch = ::CrazyBoomer.RoundSerial,
                radius = 360.0 + 20.0*p,
                force = 560.0 + 60.0*p,
                damage = (8.0*p).tointeger()
            });
            ::CrazyBoomer.TryPanic();
            break;
    }
};

::CrazyBoomer.AbilitiesReady <- true;
printl("[Crazy Boomer] ability engine ready: vomit + aura + death.");
