// Crazy Boomer 3.2 - SuperTank-inspired Boomer abilities.
// Types #76-83; original 75 type definitions and abilities are untouched.
// Native gameplay, no Tank spawning, item stealing or external assets.
if (!("CrazyBoomer" in getroottable()) || !::CrazyBoomer.AbilitiesReady)
    throw "CrazyBoomer base abilities must load before SuperTank pack";

::CrazyBoomerSuperTank <-
{
    VERSION = "3.2.0", READY = true, Reflects = 0, Skyfalls = 0,
    ShieldsBroken = 0, HordeCalls = 0
};

::CrazyBoomerSuperTank.Active <- function()
{
    return ::CrazyBoomer.ENABLED && ::CrazyBoomer.RoundActive &&
           ::CrazyBoomerConfig.SuperTank_Abilities_Enable;
};

::CrazyBoomerSuperTank.DoVomit <- function(victim, boomer, kind, state)
{
    if (kind != "alchemy" && kind != "wither") return false;
    if (!::CrazyBoomerSuperTank.Active()) return true;
    if (kind == "alchemy")
    {
        // One random *native Boomer* effect; do not spawn a Tank or recurse.
        local choices = ["acid","burn","shock","poison","slow","pull"];
        local choice = choices[RandomInt(0,choices.len()-1)];
        ::CrazyBoomer.DoVomitAbility(victim,boomer,choice);
        return true;
    }
    local power = state.def.power;
    local idx = boomer.GetIndex();
    ::CrazyBoomer.Hurt(victim,(2.0*power).tointeger(),DMG_POISON,boomer);
    ::CrazyBoomer.AddDot(victim,4.0+power,(1.5*power).tointeger(),DMG_POISON,idx);
    ::CrazyBoomer.AddSlow(victim,3.0+power,0.72);
    return true;
};

::CrazyBoomerSuperTank.Shield <- function(state, now, strength, duration)
{
    local ratio = ::CrazyBoomerConfig.SuperTank_Shield_Multiplier;
    local hp = (strength * state.def.power * ratio).tointeger();
    if (hp < 1) hp = 1;
    if (hp > 750) hp = 750;
    state.shieldHP = hp.tofloat();
    state.shieldUntil = now + duration;
};

::CrazyBoomerSuperTank.DoAura <- function(idx, state, player, now, kind)
{
    if (kind != "shield" && kind != "reflect" && kind != "fortress" &&
        kind != "bloodlust" && kind != "skyfall" && kind != "rally") return false;
    if (!::CrazyBoomerSuperTank.Active())
    {
        state.nextAction = now + 5.0;
        return true;
    }
    local power = state.def.power;
    switch (kind)
    {
        case "shield":
            ::CrazyBoomerSuperTank.Shield(state,now,55.0,3.5);
            state.nextAction = now + 8.0;
            break;
        case "reflect":
            state.reflectUntil = now + 3.0;
            state.nextAction = now + 8.0;
            break;
        case "fortress":
            ::CrazyBoomerSuperTank.Shield(state,now,75.0,5.0);
            state.reflectUntil = now + 3.0;
            state.nextAction = now + 11.0;
            break;
        case "bloodlust":
            ::CrazyBoomer.Heal(player,(6.0*power).tointeger());
            if (::CrazyBoomer.GetHealthSafe(player).tofloat() /
                ::CrazyBoomer.GetMaxHealthSafe(player).tofloat() <= 0.50)
                state.boostUntil = now + 2.5;
            state.nextAction = now + 2.8;
            break;
        case "skyfall":
            local options = [];
            try
            {
                foreach (victim in ::CrazySIVSLib.EasyLogic.Players.AliveSurvivors())
                    if (::CrazyBoomer.IsSurvivor(victim) &&
                        ::CrazyBoomer.Distance(victim.GetLocation(),player.GetLocation()) <= 650.0 &&
                        ::CrazyBoomer.HasLineOfSight(player.GetLocation(),victim))
                        options.append(victim);
            }
            catch (e) {}
            if (options.len() > 0)
            {
                local target = options[RandomInt(0,options.len()-1)];
                CrazySITimers.AddTimer(1.0,false,::CrazyBoomerSuperTank.SkyfallImpact,{
                    owner=state.entity, ownerLife=state.life, epoch=::CrazyBoomer.RoundSerial,
                    target=target.GetBaseEntity(), targetLife=::CrazySIEvents.GetLife(target),
                    power=power
                });
            }
            state.nextAction = now + 8.5;
            break;
        case "rally":
            if (now-::CrazyBoomer.LastPanic >= ::CrazyBoomer.PANIC_COOLDOWN)
            {
                ::CrazyBoomer.TryPanic(); // Safe Director horde, not SI/entity spam.
                ::CrazyBoomerSuperTank.HordeCalls++;
            }
            state.nextAction = now + 12.0;
            break;
    }
    return true;
};

::CrazyBoomerSuperTank.SkyfallImpact <- function(params)
{
    if (!::CrazyBoomerSuperTank.Active() ||
        params.epoch != ::CrazyBoomer.RoundSerial) return false;
    local owner = ::CrazySI.SafePlayer(params.owner);
    local victim = ::CrazySI.SafePlayer(params.target);
    if (!::CrazyBoomer.IsBoomer(owner) || !::CrazyBoomer.IsSurvivor(victim)) return false;
    if (::CrazySIEvents.GetLife(owner) != params.ownerLife ||
        ::CrazySIEvents.GetLife(victim) != params.targetLife) return false;
    local idx = owner.GetIndex();
    if (!(idx in ::CrazyBoomer.Active) ||
        !::CrazyBoomer.SameLife(owner,::CrazyBoomer.Active[idx])) return false;
    try
    {
        local pos = victim.GetLocation();
        ::CrazyBoomer.AddDeathField(pos,120.0,2.6,
            (1.8*params.power*::CrazyBoomerConfig.SuperTank_Skyfall_Damage).tointeger(),
            1.0,DMG_BURN);
        ::CrazyBoomerSuperTank.Skyfalls++;
    }
    catch (e) { ::CrazySI.Error("Boomer skyfall: "+e); }
    return false;
};

::CrazyBoomerSuperTank.ReflectHit <- function(params)
{
    if (!::CrazyBoomerSuperTank.Active() || params.epoch != ::CrazyBoomer.RoundSerial) return false;
    local owner = ::CrazySI.SafePlayer(params.owner);
    local target = ::CrazySI.SafePlayer(params.target);
    if (!::CrazyBoomer.IsBoomer(owner) || !::CrazyBoomer.IsSurvivor(target)) return false;
    if (::CrazySIEvents.GetLife(owner) != params.ownerLife ||
        ::CrazySIEvents.GetLife(target) != params.targetLife) return false;
    local idx = owner.GetIndex();
    if (!(idx in ::CrazyBoomer.Active) || !::CrazyBoomer.SameLife(owner,::CrazyBoomer.Active[idx])) return false;
    ::CrazyBoomer.Hurt(target,params.damage,DMG_SHOCK,owner);
    ::CrazyBoomerSuperTank.Reflects++;
    return false;
};

::CrazyBoomerSuperTank.IncomingDamage <- function(data, victim, state)
{
    if (!::CrazyBoomerSuperTank.Active()) return true;
    local now = Time(), damage = data.DamageDone.tofloat();
    if (damage <= 0.0) return false;
    local hitType = ("DamageType" in data) ? data.DamageType.tointeger() : 0;
    // Fortress shield can be bypassed by fire (SuperTank fortress counter).
    if (state.shieldHP > 0 && state.shieldUntil > now && (hitType & DMG_BURN) == 0)
    {
        local absorbed = (damage < state.shieldHP) ? damage : state.shieldHP;
        state.shieldHP -= absorbed;
        damage -= absorbed;
        if (state.shieldHP <= 0) ::CrazyBoomerSuperTank.ShieldsBroken++;
    }
    data.DamageDone = damage;
    if (damage > 0.0 && state.reflectUntil > now && state.nextReflect <= now &&
        ::CrazyBoomerConfig.SuperTank_Reflect_Multiplier > 0.0)
    {
        local attacker = null;
        try { if ("Attacker" in data) attacker = ::CrazySI.SafePlayer(data.Attacker); } catch (e) {}
        if (::CrazyBoomer.IsSurvivor(attacker))
        {
            local reflected = (damage * ::CrazyBoomerConfig.SuperTank_Reflect_Multiplier).tointeger();
            if (reflected < 1) reflected = 1;
            if (reflected > 15) reflected = 15;
            state.nextReflect = now + 0.55;
            CrazySITimers.AddTimer(0.05,false,::CrazyBoomerSuperTank.ReflectHit,{
                owner=state.entity,ownerLife=state.life,epoch=::CrazyBoomer.RoundSerial,
                target=attacker.GetBaseEntity(),targetLife=::CrazySIEvents.GetLife(attacker),
                damage=reflected
            });
        }
    }
    return damage > 0.0;
};

::CrazyBoomerSuperTank.Status <- function()
{
    printl("[Crazy Boomer/SuperTank] abilities=" + ::CrazyBoomerConfig.SuperTank_Abilities_Enable +
        " types=76-83 | reflect=" + ::CrazyBoomerSuperTank.Reflects +
        " | skyfall=" + ::CrazyBoomerSuperTank.Skyfalls +
        " | broken_shield=" + ::CrazyBoomerSuperTank.ShieldsBroken +
        " | horde=" + ::CrazyBoomerSuperTank.HordeCalls);
};
printl("[Crazy Boomer] SuperTank-style extensions loaded (76-83).");
