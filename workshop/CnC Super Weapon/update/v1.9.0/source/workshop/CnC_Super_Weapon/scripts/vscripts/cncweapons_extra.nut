// CnC v1.9.0: satu fungsi dan launcher Think sendiri bagi setiap weapon.
// Corak asal Everice: setting -> template entiti -> LScope.Phase -> AddThinkToEnt.

function NuclearMissileStrike(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local top=pos+Vector(0,0,1400);
    if(CnCExtraTrace(pos+Vector(0,0,16),top).hit) return "blocked_sky";
    local Damage=CnCExtraValue("Nuclear_missile_damage",1,5000);
    local Radius=CnCExtraValue("Nuclear_missile_radius",32,1500);
    local RadDamage=CnCExtraValue("Nuclear_missile_radiation_damage",0,100);
    local RadRadius=CnCExtraValue("Nuclear_missile_radiation_radius",32,900);
    local RadDuration=CnCExtraValue("Nuclear_missile_radiation_duration",0,30);
    local RadInterval=CnCExtraValue("Nuclear_missile_radiation_interval",0.1,5);
    local launcher=CnCExtraLauncher(pos,owner,"cnc_nuclear_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Nuclear_missile_countdown",0,15);
    LScope.PhaseB <- false;
    LScope.NuclearLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        if(!LScope.PhaseB)
        {
            LScope.PhaseB=true;
            local prop=clone CnCDynamicProp;
            prop.targetname="cnc_nuclear_missile_"+UniqueString();
            prop.origin=top; prop.model="models/missiles/f18_agm65maverick.mdl";
            prop.angles="90 0 0"; prop.renderamt=255;
            local missile=::KirinCnCSpawn("prop_dynamic",prop,owner);
            NetProps.SetPropFloat(missile,"m_flModelScale",1.85);
            DoEntFire("!self","DisableCollision","",0,null,missile);
            CnCExtraParticle(top,"fire_large_01",2,owner,missile);
            EmitSoundOn("Flaregun.Fire",launcher);
            missile.GetScriptScope().CnCOnArrival <- function() {
                if(!missile.IsValid() || !::KirinCnCExt.RoundActive) return;
                CnCExtraHurt(pos,Damage,Radius,64,0.1,owner,0.2);
                CnCExtraParticle(pos,"explosion_huge",3,owner);
                CnCExtraParticle(pos,"explosion_huge_d",3,owner);
                EmitSoundOn("explode_1",missile);
                if(RadDuration>0 && RadDamage>0) {
                    CnCExtraHurt(pos,RadDamage,RadRadius,262144,RadInterval,owner,RadDuration,true);
                    CnCExtraParticle(pos,"vomit_jar_c",RadDuration,owner);
                }
                missile.Kill();
                if(launcher.IsValid()) launcher.Kill();
            };
            MoveEntityByStep(missile,pos,1.2);
            self.Kill();
        }
        return 1;
    };
    AddThinkToEnt(launcher,"NuclearLauncherThink");
    return "ok";
}

function CreateParticleCannon(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local Direction=CnCExtraDirection(owner);
    local Length=CnCExtraValue("Particle_cannon_length",100,1600);
    local start=CnCExtraGround(pos-Direction.Scale(Length*0.5));
    if(start==null || CnCExtraTrace(pos+Vector(0,0,36),start+Vector(0,0,36)).hit) return "blocked_path";
    local finish=start+Direction.Scale(Length);
    local trace=CnCExtraTrace(start+Vector(0,0,36),finish+Vector(0,0,36));
    if(trace.hit) finish=trace.pos-Vector(0,0,36);
    local Duration=CnCExtraValue("Particle_cannon_duration",1,15);
    local Damage=CnCExtraValue("Particle_cannon_damage",1,500);
    local Radius=CnCExtraValue("Particle_cannon_radius",32,300);
    local Interval=CnCExtraValue("Particle_cannon_interval",0.05,2);
    local launcher=CnCExtraLauncher(start,owner,"cnc_particle_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Particle_cannon_countdown",0,15);
    LScope.PhaseB <- false;
    LScope.ParticleLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        if(!LScope.PhaseB)
        {
            LScope.PhaseB=true;
            local target=::KirinCnCSpawn("info_target",{origin=start,targetname="cnc_particle_target_"+UniqueString()},owner);
            local hurt=CnCExtraHurt(start,Damage,Radius,8,Interval,owner,0,true);
            DoEntFire("!self","SetParent","!activator",0,target,hurt);
            local beam=CnCExtraBeam(start+Vector(0,0,1000),start,"255 80 20",24,0,owner);
            NetProps.SetPropEntity(beam,"m_hEndEntity",target);
            CnCExtraParticle(start,"fire_large_01",0,owner,target);
            target.GetScriptScope().CnCOnArrival <- function() {
                if(hurt.IsValid()) DoEntFire("!self","Hurt","",0,owner,hurt);
                if(target.IsValid()) DoEntFire("!self","Kill","",0.1,null,target);
                if(beam.IsValid()) DoEntFire("!self","Kill","",0.1,null,beam);
            };
            MoveEntityByStep(target,finish,Duration);
            self.Kill();
        }
        return 1;
    };
    AddThinkToEnt(launcher,"ParticleLauncherThink");
    return "ok";
}

function CreateSonicResonator(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local Direction=CnCExtraDirection(owner);
    local Length=CnCExtraValue("Sonic_resonator_length",100,1600);
    local start=CnCExtraGround(pos-Direction.Scale(Length*0.5));
    if(start==null || CnCExtraTrace(pos+Vector(0,0,36),start+Vector(0,0,36)).hit) return "blocked_path";
    local finish=start+Direction.Scale(Length), trace=CnCExtraTrace(start+Vector(0,0,36),start+Direction.Scale(Length)+Vector(0,0,36));
    if(trace.hit) finish=trace.pos-Vector(0,0,36);
    local Speed=CnCExtraValue("Sonic_resonator_speed",200,1200);
    local Travel=(finish-start).Length()/Speed;
    if(Travel<0.01) Travel=0.01;
    local Damage=CnCExtraValue("Sonic_resonator_damage",1,1000);
    local Radius=CnCExtraValue("Sonic_resonator_radius",32,400);
    local Interval=CnCExtraValue("Sonic_resonator_interval",0.1,3);
    local launcher=CnCExtraLauncher(start,owner,"cnc_sonic_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Sonic_resonator_countdown",0,15);
    LScope.PhaseB <- CnCExtraValue("Sonic_resonator_pulses",1,5).tointeger();
    LScope.SonicLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        if(LScope.PhaseB>0)
        {
            LScope.PhaseB--;
            local wave=::KirinCnCSpawn("info_target",{origin=start,targetname="cnc_sonic_wave_"+UniqueString()},owner);
            local group={hits={},interval=0,start=Time()};
            local hurt=CnCExtraHurt(start,Damage,Radius,512,0.05,owner,0,true,group);
            DoEntFire("!self","SetParent","!activator",0,wave,hurt);
            CnCExtraParticle(start,"tank_ground_pound",0,owner,wave);
            CnCExtraGlow(start+Vector(0,0,24),"100 190 255",2,0,owner,wave);
            wave.GetScriptScope().CnCOnArrival <- function() {
                if(hurt.IsValid()) DoEntFire("!self","Hurt","",0,owner,hurt);
                if(wave.IsValid()) DoEntFire("!self","Kill","",0.1,null,wave);
            };
            MoveEntityByStep(wave,finish,Travel);

            LScope.PhaseA=Time()+Interval;
            return Interval;
        }
        self.Kill();
        return 1;
    };
    AddThinkToEnt(launcher,"SonicLauncherThink");
    return "ok";
}

function CreateIronStorm(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local dir=CnCExtraDirection(owner), side=Vector(-dir.y,dir.x,0);
    local Radius=CnCExtraValue("Iron_curtain_radius",64,800);
    local Width=CnCExtraValue("Iron_curtain_width",32,250);
    local Damage=CnCExtraValue("Iron_curtain_damage",1,500);
    local Duration=CnCExtraValue("Iron_curtain_duration",1,15);
    local Interval=CnCExtraValue("Iron_curtain_interval",0.1,2);
    local left=pos-side.Scale(Radius), right=pos+side.Scale(Radius);
    local tr=CnCExtraTrace(pos+Vector(0,0,36),left+Vector(0,0,36));
    if(tr.hit) left=tr.pos-Vector(0,0,36);
    tr=CnCExtraTrace(pos+Vector(0,0,36),right+Vector(0,0,36));
    if(tr.hit) right=tr.pos-Vector(0,0,36);
    local launcher=CnCExtraLauncher(pos,owner,"cnc_iron_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Iron_curtain_countdown",0,15);
    LScope.IronStormThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        local group={hits={},interval=Interval,start=Time()+0.1};
        local count=ceil((right-left).Length()/(Width*1.5)).tointeger()+1;
        if(count<2) count=2;
        for(local i=0;i<count;++i)
        {
            local p=left+(right-left).Scale(i.tofloat()/(count-1));
            CnCExtraHurt(p,Damage,Width,2,Interval,owner,Duration,true,group);
            CnCExtraGlow(p+Vector(0,0,16),"255 60 60",0.65,Duration,owner);
        }
        CnCExtraBeam(left+Vector(0,0,12),right+Vector(0,0,12),"255 40 40",6,Duration,owner);
        self.Kill();
        return 1;
    };
    AddThinkToEnt(launcher,"IronStormThink");
    return "ok";
}

function CreateTeslaOverload(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local target=CnCExtraFindTarget(pos,CnCExtraValue("Tesla_overload_radius",32,400));
    if(target==null) return "no_enemy";
    local Damage=CnCExtraValue("Tesla_overload_damage",1,1500);
    local Range=CnCExtraValue("Tesla_overload_chain_radius",64,600);
    local Falloff=CnCExtraValue("Tesla_overload_falloff",0.1,1);
    local Interval=CnCExtraValue("Tesla_overload_interval",0.05,1);
    local launcher=CnCExtraLauncher(pos,owner,"cnc_tesla_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Tesla_overload_countdown",0,15);
    LScope.PhaseB <- CnCExtraValue("Tesla_overload_targets",1,8).tointeger();
    LScope.Visited <- {}; LScope.Anchor <- pos; LScope.First <- true;
    LScope.TeslaLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.05;
        if(!LScope.First) target=CnCExtraFindTarget(LScope.Anchor,Range,LScope.Visited);
        if(!CnCExtraIsTarget(target)) { self.Kill(); return 1; }
        local point=target.GetOrigin();
        if(LScope.First && ((point-pos).LengthSqr()>1200*1200 || CnCExtraTrace(pos+Vector(0,0,36),point+Vector(0,0,36)).hit))
        { self.Kill(); return 1; }
        CnCExtraBeam(LScope.Anchor+Vector(0,0,LScope.First?260:36),point+Vector(0,0,36),"110 190 255",6,0.3,owner);
        CnCExtraParticle(point+Vector(0,0,32),"electrical_arc_01_system",0.4,owner);
        LScope.Visited[target.GetEntityIndex()] <- target;
        CnCExtraDirectDamage(target,launcher,Damage,256,owner);
        if(!launcher.IsValid()) return 1;
        LScope.Anchor=point; LScope.First=false; Damage*=Falloff;
        LScope.PhaseB--; LScope.PhaseA=Time()+Interval;
        if(LScope.PhaseB<=0) self.Kill();
        return Interval;
    };
    AddThinkToEnt(launcher,"TeslaLauncherThink");
    return "ok";
}

function CreateChronoRift(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local Damage=CnCExtraValue("Chronosphere_damage",1,1500);
    local Radius=CnCExtraValue("Chronosphere_radius",64,600);
    local Interval=CnCExtraValue("Chronosphere_interval",0.1,3);
    local FinalMultiplier=CnCExtraValue("Chronosphere_final_multiplier",1,4);
    local launcher=CnCExtraLauncher(pos,owner,"cnc_chrono_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Chronosphere_countdown",0,15);
    LScope.PhaseB <- CnCExtraValue("Chronosphere_pulses",1,5).tointeger();
    LScope.ChronoRiftThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        LScope.PhaseB--;
        CnCExtraHurt(pos,Damage*(LScope.PhaseB<=0?FinalMultiplier:1),Radius,1024,0.1,owner,0.2);
        CnCExtraGlow(pos+Vector(0,0,32),"180 70 255",LScope.PhaseB<=0?4:2,0.5,owner);
        CnCExtraParticle(pos+Vector(0,0,32),"electrical_arc_01_system",0.4,owner);
        LScope.PhaseA=Time()+Interval;
        if(LScope.PhaseB<=0) self.Kill();
        return Interval;
    };
    AddThinkToEnt(launcher,"ChronoRiftThink");
    return "ok";
}

function OrbitalDropStrike(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local Damage=CnCExtraValue("Orbital_drop_damage",1,1500);
    local Radius=CnCExtraValue("Orbital_drop_radius",64,400);
    local Spread=CnCExtraValue("Orbital_drop_spread",0,600);
    local Interval=CnCExtraValue("Orbital_drop_interval",0.1,2);
    local Count=CnCExtraValue("Orbital_drop_fragments",1,8).tointeger();
    local points=[];
    for(local i=0;i<Count;++i)
    {
        local angle=(i-1)*2*PI/(Count>1?Count-1:1);
        local p=CnCExtraGround(pos+(i==0?Vector():Vector(cos(angle),sin(angle),0).Scale(Spread*0.7)));
        if(p!=null && !CnCExtraTrace(p+Vector(0,0,16),p+Vector(0,0,1400)).hit) points.append(p);
    }
    if(points.len()==0) return "blocked_sky";
    local launcher=CnCExtraLauncher(pos,owner,"cnc_orbital_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Orbital_drop_countdown",0,15);
    LScope.PhaseB <- 0;
    LScope.OrbitalLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        if(LScope.PhaseB>=points.len()) { self.Kill(); return 1; }
        local p=points[LScope.PhaseB++];
        local prop=clone CnCDynamicProp;
        prop.targetname="cnc_orbital_chunk_"+UniqueString();
        prop.origin=p+Vector(0,0,1400); prop.angles="45 30 15"; prop.renderamt=255;
        local chunk=::KirinCnCSpawn("prop_dynamic",prop,owner);
        NetProps.SetPropFloat(chunk,"m_flModelScale",2.0);
        DoEntFire("!self","DisableCollision","",0,null,chunk);
        chunk.GetScriptScope().CnCOnArrival <- function() {
            if(!chunk.IsValid() || !::KirinCnCExt.RoundActive) return;
            CnCExtraHurt(p,Damage,Radius,64,0.1,owner,0.2);
            CnCExtraParticle(p,"missile_hit1",1,owner);
            EmitSoundOn("GrenadeLauncher.Explode",chunk);
            chunk.Kill();
        };
        MoveEntityByStep(chunk,p,1.0);

        LScope.PhaseA=Time()+Interval;
        return Interval;
    };
    AddThinkToEnt(launcher,"OrbitalLauncherThink");
    return "ok";
}

function CreateNaniteSwarm(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local target=CnCExtraFindTarget(pos,CnCExtraValue("Nanite_swarm_radius",32,400));
    if(target==null) return "no_enemy";
    local Damage=CnCExtraValue("Nanite_swarm_damage",1,200);
    local Interval=CnCExtraValue("Nanite_swarm_interval",0.1,2);
    local Duration=CnCExtraValue("Nanite_swarm_duration",1,20);
    local Range=CnCExtraValue("Nanite_swarm_jump_radius",64,600);
    local MaxJumps=CnCExtraValue("Nanite_swarm_jumps",0,4).tointeger();
    local launcher=CnCExtraLauncher(pos,owner,"cnc_nanite_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Nanite_swarm_countdown",0,15);
    LScope.PhaseB <- 0; LScope.Visited <- {}; LScope.Anchor <- pos;
    LScope.Finish <- LScope.PhaseA+Duration; LScope.Sprite <- null; LScope.Started <- false;
    LScope.NaniteLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive || Time()>=LScope.Finish) {
            if(LScope.Sprite!=null && LScope.Sprite.IsValid()) LScope.Sprite.Kill();
            self.Kill(); return 1;
        }
        if(Time()<LScope.PhaseA) return 0.1;
        if(!LScope.Started) {
            if(!CnCExtraIsTarget(target) || CnCExtraTrace(pos+Vector(0,0,36),target.GetOrigin()+Vector(0,0,36)).hit)
            { self.Kill(); return 1; }
            LScope.Started=true;
        }
        if(target!=null && target.IsValid()) LScope.Anchor=target.GetOrigin();
        if(!CnCExtraIsTarget(target)) {
            if(LScope.Sprite!=null && LScope.Sprite.IsValid()) LScope.Sprite.Kill();
            if(LScope.PhaseB>=MaxJumps) { self.Kill(); return 1; }
            target=CnCExtraFindTarget(LScope.Anchor,Range,LScope.Visited);
            if(target==null) { self.Kill(); return 1; }
            CnCExtraBeam(LScope.Anchor+Vector(0,0,36),target.GetOrigin()+Vector(0,0,36),"80 255 80",3,0.3,owner);
            LScope.PhaseB++;
        }
        LScope.Visited[target.GetEntityIndex()] <- target;
        if(LScope.Sprite==null || !LScope.Sprite.IsValid())
            LScope.Sprite=CnCExtraGlow(target.GetOrigin()+Vector(0,0,48),"80 255 80",0.25,LScope.Finish-Time(),owner,target);
        CnCExtraDirectDamage(target,launcher,Damage,131072,owner);
        LScope.PhaseA=Time()+Interval;
        return Interval;
    };
    AddThinkToEnt(launcher,"NaniteLauncherThink");
    return "ok";
}

function CreateEMPOverload(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local Damage=CnCExtraValue("EMP_field_damage",1,500);
    local Radius=CnCExtraValue("EMP_field_radius",64,800);
    local Duration=CnCExtraValue("EMP_field_duration",1,20);
    local Interval=CnCExtraValue("EMP_field_interval",0.1,3);
    local launcher=CnCExtraLauncher(pos,owner,"cnc_emp_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("EMP_field_countdown",0,15);
    LScope.EMPLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        CnCExtraHurt(pos,Damage,Radius,256,Interval,owner,Duration,true);
        CnCExtraGlow(pos+Vector(0,0,32),"100 160 255",2,Duration,owner);
        CnCExtraParticle(pos+Vector(0,0,32),"electrical_arc_01_system",Duration,owner);
        self.Kill(); return 1;
    };
    AddThinkToEnt(launcher,"EMPLauncherThink");
    return "ok";
}

function CreatePlasmaIncinerator(loc,owner=null)
{
    local pos=CnCExtraGround(loc);
    if(pos==null) return "no_target";
    local Damage=CnCExtraValue("Plasma_incinerator_damage",1,500);
    local Radius=CnCExtraValue("Plasma_incinerator_radius",64,800);
    local Duration=CnCExtraValue("Plasma_incinerator_duration",1,20);
    local Interval=CnCExtraValue("Plasma_incinerator_interval",0.1,3);
    local launcher=CnCExtraLauncher(pos,owner,"cnc_plasma_");
    local LScope=launcher.GetScriptScope();
    LScope.PhaseA <- Time()+CnCExtraValue("Plasma_incinerator_countdown",0,15);
    LScope.PlasmaLauncherThink <- function()
    {
        if(!::KirinCnCExt.RoundActive) { self.Kill(); return 1; }
        if(Time()<LScope.PhaseA) return 0.1;
        CnCExtraHurt(pos,Damage,Radius,8,Interval,owner,Duration,true);
        CnCExtraParticle(pos,"fire_large_01",Duration,owner);
        CnCExtraGlow(pos+Vector(0,0,24),"255 110 20",2,Duration,owner);
        self.Kill(); return 1;
    };
    AddThinkToEnt(launcher,"PlasmaLauncherThink");
    return "ok";
}
