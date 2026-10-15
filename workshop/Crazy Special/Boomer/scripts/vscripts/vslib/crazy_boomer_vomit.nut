// CrazyBoomer 3.1.0: the attack, the visible pool and its contact power share
// one cast snapshot. Native bile remains native; powers do not need player_now_it.
if (!::CrazyBoomer.AbilitiesReady) throw "Vomit contacts require Boomer abilities";
::CrazyBoomerVomit <- { Casts={}, Pools=[], Hits={}, PoolHits={}, Ready=true, Contacts=0, Deposits=0 };

::CrazyBoomerVomit.Kind <- function(st)
{
    local kind = st.def.vomit == "mirror" ? st.mirrorVomit : st.def.vomit;
    if (kind == "alchemy")
    {
        local choices=["acid","burn","shock","poison","slow","pull"];
        kind=choices[RandomInt(0,choices.len()-1)];
    }
    if (kind == "chaos")
    {
        local choices=["acid","slow","leech","panic","shock","burn","poison","pull","chainshock","timestop","corrupt"];
        kind=choices[RandomInt(0,choices.len()-1)];
    }
    return kind;
};
::CrazyBoomerVomit.Aim <- function(player)
{
    local a=player.GetEyeAngles();
    local pitch=a.x*0.01745329252, yaw=a.y*0.01745329252;
    return Vector(cos(pitch)*cos(yaw),cos(pitch)*sin(yaw),-sin(pitch));
};
::CrazyBoomerVomit.Begin <- function(player)
{
    if (!::CrazyBoomer.ENABLED || !::CrazyBoomer.RoundActive || !::CrazyBoomer.IsBoomer(player)) return false;
    local idx=player.GetIndex();
    if (!(idx in ::CrazyBoomer.Active)) return false;
    local st=::CrazyBoomer.Active[idx];
    if (!::CrazyBoomer.SameLife(player,st)) return false;
    if (idx in ::CrazyBoomerVomit.Casts && ::CrazyBoomerVomit.Casts[idx].until>Time()) return false;
    ::CrazyBoomerVomit.Casts[idx] <- { entity=st.entity, life=st.life, epoch=::CrazyBoomer.RoundSerial,
        until=Time()+1.2, nextStep=Time(), nextDeposit=Time(), deposits=0,
        kind=::CrazyBoomerVomit.Kind(st), def=clone st.def, hit={} };
    // Start immediately: short casts cannot fall between two global Thinks.
    ::CrazyBoomerVomit.CastStep(player,::CrazyBoomerVomit.Casts[idx],Time());
    return true;
};
::CrazyBoomerVomit.Hit <- function(victim,player,kind=null)
{
    if (!::CrazyBoomer.IsSurvivor(victim) || player==null || !::CrazyBoomer.ENABLED || !::CrazyBoomer.RoundActive) return false;
    local idx=player.GetIndex(), vid=victim.GetIndex();
    local key=idx+":"+::CrazySIEvents.GetLife(player)+":"+vid+":"+::CrazySIEvents.GetLife(victim);
    local cast=(idx in ::CrazyBoomerVomit.Casts)?::CrazyBoomerVomit.Casts[idx]:null;
    if (cast!=null && cast.until>Time() && ::CrazyBoomer.SameLife(player,cast))
    {
        if (key in cast.hit) return false;
        cast.hit[key] <- true;
        if (kind==null) kind=cast.kind;
    }
    // A real bile event and a geometric cast contact can arrive in either order.
    if (key in ::CrazyBoomerVomit.Hits && ::CrazyBoomerVomit.Hits[key]>Time()) return false;
    ::CrazyBoomerVomit.Hits[key] <- Time()+1.3;
    ::CrazyBoomer.DoVomitAbility(victim,player,kind);
    ::CrazyBoomerVomit.Contacts++;
    return true;
};
::CrazyBoomerVomit.Floor <- function(pos,owner)
{
    local trace={start=pos+Vector(0,0,12),end=pos-Vector(0,0,140),mask=16395,ignore=owner};
    TraceLine(trace);
    if (!("hit" in trace) || !trace.hit || !("pos" in trace)) return null;
    if ("plane_normal" in trace && trace.plane_normal.z<0.45) return null;
    return trace.pos;
};
::CrazyBoomerVomit.RemovePool <- function(i)
{
    local pool=::CrazyBoomerVomit.Pools[i];
    if (pool.fx!=null) ::CrazySIFX.Remove(pool.fx.GetIndex());
    ::CrazyBoomerVomit.Pools.remove(i);
};
::CrazyBoomerVomit.AddPool <- function(origin,cast)
{
    if (!::CrazyBoomerConfig.Vomit_Puddle_Enable || origin==null || cast.deposits>=6) return false;
    foreach (pool in ::CrazyBoomerVomit.Pools)
    {
        if (pool.owner!=cast.entity || pool.life!=cast.life || pool.kind!=cast.kind) continue;
        if ((pool.origin-origin).Length()<::CrazyBoomerConfig.Vomit_Puddle_Radius*1.2) return false;
    }
    if (::CrazyBoomerVomit.Pools.len()>=32) ::CrazyBoomerVomit.RemovePool(0);
    local d=clone cast.def; d.vomit=cast.kind;
    local fx=null;
    if (::CrazyBoomerConfig.Particle_Enable && ::CrazyBoomerConfig.GetFXLevel(d.tier)>0)
        fx=::CrazySIFX.SpawnAt(origin+Vector(0,0,2),::CrazySIFX.PickEffect(d,"vomit"),::CrazyBoomerConfig.Vomit_Puddle_Duration);
    ::CrazyBoomerVomit.Pools.append({origin=origin,owner=cast.entity,life=cast.life,epoch=cast.epoch,
        kind=cast.kind,power=d.power,radius=::CrazyBoomerConfig.Vomit_Puddle_Radius,
        until=Time()+::CrazyBoomerConfig.Vomit_Puddle_Duration,fx=fx});
    cast.deposits++; ::CrazyBoomerVomit.Deposits++;
    return true;
};
::CrazyBoomerVomit.CastStep <- function(player,cast,now)
{
    local mouth=player.GetEyePosition(), dir=::CrazyBoomerVomit.Aim(player);
    local range=::CrazyBoomerConfig.Vomit_Ability_Range;
    // Match the Boomer's forward spray. Native bile visuals/horde stay native.
    // Geometry supplies the power contact when player_now_it is absent or the
    // survivor is already biled. A survivor receives one direct proc per cast.
    foreach (victim in ::VSLib.EasyLogic.Players.AliveSurvivors())
    {
        if (!::CrazyBoomer.IsSurvivor(victim)) continue;
        local delta=victim.GetLocation()+Vector(0,0,36)-mouth;
        local length=delta.Length();
        local along=delta.x*dir.x+delta.y*dir.y+delta.z*dir.z;
        if (along<0 || length>range+18 || (length>1 && along/length<0.90)) continue;
        local sight={start=mouth,end=victim.GetLocation()+Vector(0,0,36),mask=16395,ignore=cast.entity};
        TraceLine(sight);
        if ("hit" in sight && sight.hit && sight.fraction<0.97) continue;
        ::CrazyBoomerVomit.Hit(victim,player,cast.kind);
    }
    if (now<cast.nextDeposit || !::CrazyBoomerConfig.Vomit_Puddle_Enable) return;
    cast.nextDeposit=now+0.3;
    // Project the spray onto reachable floor; a wall truncates every segment.
    foreach (fraction in [0.40,0.70,1.0])
    {
        local end=mouth+dir*(range*fraction)-Vector(0,0,65*fraction*fraction);
        local ray={start=mouth,end=end,mask=16395,ignore=cast.entity}; TraceLine(ray);
        local pos=("hit" in ray && ray.hit)?ray.pos:end;
        if ("hit" in ray && ray.hit) pos=pos-dir*4.0;
        local floor=::CrazyBoomerVomit.Floor(pos,cast.entity);
        if (floor!=null && ::CrazyBoomer.HasLineOfSight(floor,player)) ::CrazyBoomerVomit.AddPool(floor,cast);
        if ("hit" in ray && ray.hit) break;
    }
};
::CrazyBoomerVomit.PoolContact <- function(pool,victim)
{
    local owner=::CrazySI.SafePlayer(pool.owner);
    if (!::CrazyBoomer.IsBoomer(owner) || ::CrazySIEvents.GetLife(owner)!=pool.life) owner=null;
    local p=pool.power, kind=pool.kind;
    local damage=(2.0*p).tointeger(), type=DMG_POISON, slow=1.0;
    switch (kind)
    {
        case "none": damage=0; break;
        case "acid": slow=0.94; break;
        case "burn": type=DMG_BURN; break;
        case "slow": damage=0; slow=0.65; break;
        case "timestop": damage=0; slow=0.35; break;
        case "shock": case "chainshock":
            type=DMG_SHOCK;
            ::CrazyBoomer.ForceSurvivor(victim,pool.origin,120.0+35*p,false,90.0); break;
        case "pull":
            type=DMG_CRUSH; slow=0.78;
            ::CrazyBoomer.ForceSurvivor(victim,pool.origin,110.0+30*p,true,25.0); break;
        case "leech": ::CrazyBoomer.Heal(owner,damage*2); break;
        case "boost":
            damage=0;
            if (owner!=null && owner.GetIndex() in ::CrazyBoomer.Active)
                ::CrazyBoomer.Active[owner.GetIndex()].boostUntil=Time()+1.4;
            break;
        case "panic": type=DMG_SONIC; ::CrazyBoomer.TryPanic(); break;
        case "poison":
            ::CrazyBoomer.AddDot(victim,2.0,damage,DMG_POISON,owner==null?0:owner.GetIndex()); break;
        case "parasite":
            local ef=::CrazyBoomer.GetVictimState(victim);
            ef.parasiteStacks++; if (ef.parasiteStacks>5) ef.parasiteStacks=5;
            damage+=ef.parasiteStacks; slow=0.85;
            ::CrazyBoomer.AddDot(victim,2.0,damage,DMG_POISON,owner==null?0:owner.GetIndex()); break;
        case "beacon":
            local be=::CrazyBoomer.GetVictimState(victim);
            be.beaconUntil=Time()+2.0; be.beaconRadius=160.0; be.beaconDamage=damage; slow=0.80; break;
        case "echo": type=DMG_SONIC; slow=0.86; break;
        case "area": slow=0.88; break;
        case "corrupt": slow=0.70; break;
        case "wither":
            slow=0.72;
            ::CrazyBoomer.AddDot(victim,2.2,damage,DMG_POISON,owner==null?0:owner.GetIndex());
            break;
        case "combo": type=DMG_SHOCK; slow=0.72; ::CrazyBoomer.Heal(owner,damage); break;
    }
    if (damage>0) ::CrazyBoomer.Hurt(victim,damage,type,owner,pool.radius,pool.origin);
    if (slow<1.0) ::CrazyBoomer.AddSlow(victim,::CrazyBoomerConfig.Vomit_Puddle_Interval+0.3,slow);
    ::CrazyBoomerVomit.Contacts++;
};
::CrazyBoomerVomit.Think <- function(now)
{
    foreach (idx,cast in clone ::CrazyBoomerVomit.Casts)
    {
        local player=::CrazySI.SafePlayer(cast.entity);
        if (cast.until<=now || cast.epoch!=::CrazyBoomer.RoundSerial ||
            !::CrazyBoomer.IsBoomer(player) || !::CrazyBoomer.SameLife(player,cast))
        { delete ::CrazyBoomerVomit.Casts[idx]; continue; }
        if (cast.nextStep<=now) { cast.nextStep=now+0.15; ::CrazyBoomerVomit.CastStep(player,cast,now); }
    }
    for (local i=::CrazyBoomerVomit.Pools.len()-1;i>=0;i--)
    {
        local pool=::CrazyBoomerVomit.Pools[i];
        if (!::CrazyBoomerConfig.Vomit_Puddle_Enable || pool.until<=now || pool.epoch!=::CrazyBoomer.RoundSerial)
        { ::CrazyBoomerVomit.RemovePool(i); continue; }
        foreach (victim in ::VSLib.EasyLogic.Players.AliveSurvivors())
        {
            if (!::CrazyBoomer.IsSurvivor(victim)) continue;
            local pos=victim.GetLocation(), delta=pos-pool.origin;
            if (abs(delta.z)>24 || delta.x*delta.x+delta.y*delta.y>pool.radius*pool.radius ||
                (victim.GetNetPropInt("m_fFlags") & 1)==0 || !::CrazyBoomer.HasLineOfSight(pool.origin,victim)) continue;
            // Overlapping patches from the same Boomer/element form one pool
            // contact per interval, rather than accidentally multiplying damage.
            local key=pool.owner.GetEntityIndex()+":"+pool.life+":"+pool.kind+":"+victim.GetIndex()+":"+::CrazySIEvents.GetLife(victim);
            if (key in ::CrazyBoomerVomit.PoolHits && ::CrazyBoomerVomit.PoolHits[key]>now) continue;
            ::CrazyBoomerVomit.PoolHits[key] <- now+::CrazyBoomerConfig.Vomit_Puddle_Interval;
            ::CrazyBoomerVomit.PoolContact(pool,victim);
        }
    }
    foreach (key,until in clone ::CrazyBoomerVomit.Hits) if (until<=now) delete ::CrazyBoomerVomit.Hits[key];
    foreach (key,until in clone ::CrazyBoomerVomit.PoolHits) if (until<=now) delete ::CrazyBoomerVomit.PoolHits[key];
};
::CrazyBoomerVomit.Clear <- function()
{
    for (local i=::CrazyBoomerVomit.Pools.len()-1;i>=0;i--) ::CrazyBoomerVomit.RemovePool(i);
    ::CrazyBoomerVomit.Casts.clear(); ::CrazyBoomerVomit.Hits.clear(); ::CrazyBoomerVomit.PoolHits.clear();
};
::CrazyBoomer.VomitReady <- true;
