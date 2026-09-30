// CrazyBoomer 3.0 lifecycle cleanup, persistent death fields and elite phases.
// All player/damage/effect operations use FULL VSLib; no extra assets required.
::CrazyBoomer.SameLife <- function(player, state)
{
    try { return player != null && player.IsEntityValid() && player.GetBaseEntity() == state.entity && ::CrazySIEvents.GetLife(player) == state.life; }
    catch (e) { return false; }
};
::CrazyBoomer.ClearVictim <- function(idx)
{
    if (!(idx in ::CrazyBoomer.VictimEffects)) return;
    local ef = ::CrazyBoomer.VictimEffects[idx];
    local player = ::CrazySI.SafePlayer(ef.entity);
    try
    {
        // Restore only the movement value this addon actually applied.
        if (player != null && player.IsEntityValid() && abs(player.GetNetPropFloat("m_flLaggedMovementValue") - ef.lastAppliedSpeed) < 0.01)
            ::CrazyBoomer.SetMoveSpeed(player, ef.baseSpeed);
    }
    catch (e) {}
    delete ::CrazyBoomer.VictimEffects[idx];
};
::CrazyBoomer.ClearBoomer <- function(idx)
{
    if (!(idx in ::CrazyBoomer.Active)) return;
    local st = ::CrazyBoomer.Active[idx];
    if ("CrazyBoomerVomit" in getroottable() && idx in ::CrazyBoomerVomit.Casts) delete ::CrazyBoomerVomit.Casts[idx];
    local player = ::CrazySI.SafePlayer(st.entity);
    ::CrazySIFX.ClearOwner(player);
    try
    {
        if (player != null && player.IsEntityValid())
        {
            ::CrazyBoomerFX.ClearGlow(player);
            ::CrazyBoomer.SetMoveSpeed(player, st.originalSpeed);
            ::CrazyBoomer.SafeSetScale(player, 1.0);
            player.SetRenderMode(0); // Source kRenderNormal.
            player.SetColor(255,255,255,255);
        }
    }
    catch (e) {}
    delete ::CrazyBoomer.Active[idx];
};
::CrazyBoomer.ResetRound <- function(active = true)
{
    foreach (idx, st in clone ::CrazyBoomer.Active) ::CrazyBoomer.ClearBoomer(idx);
    foreach (idx, ef in clone ::CrazyBoomer.VictimEffects) ::CrazyBoomer.ClearVictim(idx);
    ::CrazyBoomer.DeathFields.clear();
    if ("CrazyBoomerVomit" in getroottable()) ::CrazyBoomerVomit.Clear();
    ::CrazySIDamage.Prune(true);
    ::CrazySIFX.ClearAll();
    ::CrazyBoomer.RecentlyDead.clear();
    ::CrazyBoomer.RoundSerial++;
    ::CrazyBoomer.RoundActive = active;
    ::CrazyBoomer.NextDiscoveryScan = 0.0;
    ::CrazyBoomer.FORCE_NEXT_TYPE = 0;
    ::CrazyBoomer.LastPanic = -9999.0;
};
::CrazyBoomer.HasLineOfSight <- function(origin, survivor)
{
    if (!::CrazyBoomerConfig.Ability_LineOfSight) return true;
    try
    {
        // Brush/movable/window/grate mask excludes player bodies at the origin.
        local ray = { start = origin + Vector(0,0,32), end = survivor.GetLocation() + Vector(0,0,32), mask = 16395, ignore = survivor.GetBaseEntity() };
        TraceLine(ray);
        return !("hit" in ray) || !ray.hit || ("fraction" in ray && ray.fraction >= 0.97);
    }
    catch (e) { return true; }
};
::CrazyBoomer.AddDeathField <- function(origin, radius, duration, damage, slow, damageType)
{
    if (!::CrazyBoomer.RoundActive) return;
    // Bound retained fields during unusually dense manual-spawn tests.
    if (::CrazyBoomer.DeathFields.len() >= 24)
    {
        local old = ::CrazyBoomer.DeathFields[0];
        if (old.fx != null) ::CrazySIFX.Remove(old.fx.GetIndex());
        ::CrazyBoomer.DeathFields.remove(0);
    }
    local fx = null;
    if (::CrazyBoomerConfig.Particle_Enable)
    {
        local effect = (damageType & DMG_BURN) != 0 ? ::CrazySIFX.Stock.fireSmall : ::CrazySIFX.Stock.acid;
        if (damage <= 0 && slow < 1.0) effect = ::CrazySIFX.Stock.steam;
        fx = ::CrazySIFX.SpawnAt(origin,effect,duration);
    }
    ::CrazyBoomer.DeathFields.append({ origin=origin, radius=radius, until=Time()+duration,
        nextTick=Time(), damage=damage, slow=slow, damageType=damageType, epoch=::CrazyBoomer.RoundSerial, fx=fx });
};
::CrazyBoomer.ProcessDeathFields <- function(now)
{
    for (local i = ::CrazyBoomer.DeathFields.len()-1; i >= 0; i--)
    {
        local field = ::CrazyBoomer.DeathFields[i];
        if (field.until <= now || field.epoch != ::CrazyBoomer.RoundSerial)
        {
            if (field.fx != null) ::CrazySIFX.Remove(field.fx.GetIndex());
            ::CrazyBoomer.DeathFields.remove(i);
            continue;
        }
        if (field.nextTick > now) continue;
        // Re-evaluate entrants every second; a cloud is not a one-time snapshot.
        ::CrazyBoomer.ApplyAreaEffect(field.origin,field.radius,1.2,field.damage,field.slow,0,field.damageType);
        field.nextTick = now + 1.0;
    }
};
::CrazyBoomer.IsElite <- function(def)
{
    return def.tier == "SSR" || def.tier == "SSS" || def.tier == "Overload" || def.tier == "Hidden";
};
::CrazyBoomer.UpdateElite <- function(player, st, now)
{
    if (!::CrazyBoomerConfig.Elite_Phases_Enable || !::CrazyBoomer.IsElite(st.def)) return;
    local maxhp = ::CrazyBoomer.GetMaxHealthSafe(player);
    local ratio = (maxhp > 0) ? ::CrazyBoomer.GetHealthSafe(player).tofloat() / maxhp : 1.0;
    local phase = (ratio <= ::CrazyBoomerConfig.Elite_Final_Health) ? 3 : ((ratio <= ::CrazyBoomerConfig.Elite_Rage_Health) ? 2 : 1);
    if (phase > st.phase)
    {
        st.phase = phase;
        st.def.power = st.basePower * ((phase == 3) ? 1.35 : 1.15);
        st.nextAction = now + 0.35;
        st.nextElite = now + 1.0;
        st.boostUntil = now + 3.0;
        if (phase == 3) st.def.color = [255,75,35,255];
        ::CrazyBoomer.SetVisual(player,st.def);
        ::CrazyBoomerFX.Emit(player,st.def,"spawn",null,st);
        if (::CrazyBoomer.ANNOUNCE_TYPE)
            ClientPrint(null,3,"[Crazy Boomer] " + st.def.name + ((phase == 3) ? " | FINAL RAGE" : " | ENRAGED"));
    }
    if (st.phase < 2 || st.nextElite > now) return;
    local power = st.def.power;
    local origin = player.GetLocation();
    // Elite casts follow the type's element rather than giving every boss one
    // identical attack. Regular vomit/aura/death abilities continue alongside it.
    if (st.def.vomit == "burn")
        ::CrazyBoomer.AddDeathField(origin,210.0+15.0*power,2.8,(1.7*power).tointeger(),1.0,DMG_BURN);
    else if (st.def.vomit == "shock" || st.def.vomit == "chainshock")
        ::CrazyBoomer.RadialForce(origin,260.0+15.0*power,300.0+25.0*power,(2.0*power).tointeger(),false,player,DMG_SHOCK);
    else if (st.def.vomit == "pull" || st.def.aura == "singularity" || st.def.death == "void")
    {
        ::CrazyBoomer.RadialForce(origin,280.0+15.0*power,300.0+25.0*power,(1.5*power).tointeger(),true,player,DMG_CRUSH);
        if (st.def.id == 51) ::CrazyBoomer.Heal(player,(maxhp*0.012).tointeger());
    }
    else
        ::CrazyBoomer.ApplyAreaEffect(origin,230.0+15.0*power,2.2,(1.7*power).tointeger(),0.82,player.GetIndex(),DMG_POISON);
    ::CrazyBoomerFX.Emit(player,st.def,"aura",origin,st);
    st.nextElite = now + ((st.phase == 3) ? 3.2 : 4.5);
};
::CrazyBoomer.ProcessMeteor <- function(player,st,now)
{
    if (!st.meteorPending) return;
    local grounded = false;
    try { grounded = ((player.GetNetPropInt("m_fFlags") & 1) != 0); } catch (e) {}
    if (!grounded) st.meteorAirborne = true;
    if (grounded && (st.meteorAirborne || now >= st.meteorDeadline - 2.2))
    {
        st.meteorPending = false;
        local power = st.def.power;
        local origin = player.GetLocation();
        ::CrazyBoomer.RadialForce(origin,260.0+18.0*power,350.0+30.0*power,(3.2*power).tointeger(),false,player,(st.def.id == 53) ? DMG_SHOCK : DMG_BLAST);
        ::CrazyBoomerFX.Emit(player,st.def,"aura",origin,st);
    }
    else if (now >= st.meteorDeadline) st.meteorPending = false;
};
::CrazyBoomer.EliteReady <- true;
