// Ujian tingkah laku sebenar skrip dengan engine L4D2 digantikan oleh mock.
// Jalankan: squirrel tests/test_cnc_expansion.nut <laluan-vscripts>
local scriptdir=vargv.len()>0 ? vargv[0] : "workshop/CnC Super Weapon/scripts/vscripts";
::ScriptDir <- scriptdir;
::Clock <- 0.0; ::Ents <- []; ::Pending <- []; ::NextIndex <- 1;
::Aim <- null; ::WallX <- null; ::RoofZ <- null; ::Hole <- false;
::SpawnFail <- false; ::Files <- {}; ::Printed <- []; ::EventTables <- [];
::NoNav <- false; ::NavBlocked <- false; ::NavHazard <- false; ::NavHeight <- 0.0;
::NPCClip <- false; ::ClassScans <- 0; ::SphereScans <- 0; ::NativePulses <- 0;
::PI <- 3.141592653589793;
function printl(s) { ::Printed.append(s); }
function Msg(s) {}
function Time() { return ::Clock; }
function ClientPrint(p,n,s) { ::Printed.append(s); }
function PrecacheModel(s) {}
function PrecacheEntityFromTable(s) {}
function EmitSoundOn(s,e) {}
function RegisterScriptGameEventListener(s) {}
function __CollectEventCallbacks(t,a,b,c) { ::EventTables.append(t); }
function RandomInt(a,b) { return a; }
function RandomFloat(a,b) { return a; }
function UniqueString() { return "e"+(::NextIndex++); }
function FileToString(path) { return path in ::Files ? ::Files[path] : null; }
function StringToFile(path,text) { ::Files[path] <- text; return true; }

class Vec
{
    x=0.0; y=0.0; z=0.0;
    constructor(a=0,b=0,c=0) { x=a.tofloat(); y=b.tofloat(); z=c.tofloat(); }
    function _add(v) { return Vec(x+v.x,y+v.y,z+v.z); }
    function _sub(v) { return Vec(x-v.x,y-v.y,z-v.z); }
    function _mul(n) { return Scale(n); }
    function _div(n) { return Scale(1.0/n); }
    function Scale(n) { return Vec(x*n,y*n,z*n); }
    function LengthSqr() { return x*x+y*y+z*z; }
    function Length() { return sqrt(LengthSqr()); }
}
function Vector(a=0,b=0,c=0) { return Vec(a,b,c); }
class Ang
{
    pitch=0.0; yaw=0.0; roll=0.0;
    constructor(p=0,y=0,r=0) { pitch=p; yaw=y; roll=r; }
    function Forward() { return Vector(1,0,-0.1); }
    function Pitch() { return pitch; }
    function Yaw() { return yaw; }
    function _add(a) { return Ang(pitch+a.pitch,yaw+a.yaw,roll+a.roll); }
}
function QAngle(p=0,y=0,r=0) { return Ang(p,y,r); }
function Pos(v)
{
    if (typeof v!="string") return v;
    local parts=split(v," ");
    return Vector(parts[0].tofloat(),parts[1].tofloat(),parts[2].tofloat());
}
class Ent
{
    idx=0; uid=0; classname=""; alive=true; health=5000.0;
    pos=null; props=null; scope=null; name=""; model=""; bot=false;
    hits=null; thinks=null; buttons=0; velocity=null; kv=null; hurtNext=-1.0; hurtOn=false;
    buffer=0.0; bufferTime=0.0; bufferDecay=0.27; parent=null; parentOffset=null;
    constructor(cls,kv)
    {
        idx=::NextIndex++; uid=idx+1000; classname=cls; this.kv=clone kv;
        props={m_iTeamNum=0}; scope={}; scope.setdelegate(::g_ModeScript); scope.self <- this;
        hits=[]; thinks={}; velocity=Vector(); pos="origin" in kv ? Pos(kv.origin) : Vector();
        if ("targetname" in kv) name=kv.targetname;
        if ("model" in kv) model=kv.model;
    }
    function IsValid() { return alive; }
    function GetClassname() { return classname; }
    function GetOrigin() { return parent!=null && parent.IsValid() ? parent.GetOrigin()+parentOffset : pos; }
    function SetOrigin(p) { pos=Vector(p.x,p.y,p.z); if(parent!=null && parent.IsValid()) parentOffset=pos-parent.GetOrigin(); }
    function SetVelocity(v) { velocity=v; }
    function GetVelocity() { return velocity; }
    function SetModel(p) { model=p; }
    function GetName() { return name; }
    function GetEntityIndex() { return idx; }
    function GetPlayerUserId() { return uid; }
    function GetHealth() { return health; }
    function GetMaxHealth() { return "m_iMaxHealth" in props ? props.m_iMaxHealth : 100; }
    function SetHealth(n) { health=n; }
    function GetHealthBuffer() {
        local elapsed=Time()-bufferTime;
        if (elapsed<0) elapsed=0;
        local value=buffer-elapsed*bufferDecay;
        return value<0 ? 0 : value;
    }
    function SetHealthBuffer(n) { buffer=n; bufferTime=Time(); }
    function IsDead() { return health<=0; }
    function EyePosition() { return pos+Vector(0,0,64); }
    function EyeAngles() { return Ang(); }
    function GetButtonMask() { return buttons; }
    function GetAngles() { return Ang(); }
    function GetZombieType() { return "m_zombieClass" in props ? props.m_zombieClass : 3; }
    function ValidateScriptScope() { return true; }
    function GetScriptScope() { return scope; }
    function Kill() { alive=false; foreach(ent in ::Ents) if(ent.alive && ent.parent==this) ent.Kill(); }
    function TakeDamage(amount,kind,owner) { TakeDamageEx(null,owner,null,Vector(),pos,amount,kind); }
    function TakeDamageEx(inflictor,owner,weapon,force,location,amount,kind)
    {
        local data={Victim=this,Attacker=owner,Inflictor=inflictor,DamageDone=amount,DamageType=kind};
        if ("AllowTakeDamage" in ::g_ModeScript && ::g_ModeScript.AllowTakeDamage(data)==false) return;
        hits.append({amount=data.DamageDone,kind=kind,owner=owner,inflictor=inflictor,time=Time()});
        health-=data.DamageDone;
    }
}
::g_ModeScript <- {};
::g_ModeScript.setdelegate(getroottable());
::World <- Ent("worldspawn",{});
function SpawnEntityFromTable(cls,kv)
{
    if (::SpawnFail) return null;
    local e=Ent(cls,kv); ::Ents.append(e); return e;
}
function IsPlayerABot(e) { return e.bot; }
function GetPlayerFromUserID(uid)
{
    foreach (e in ::Ents) if (e.alive && e.uid==uid) return e;
    return null;
}
function PlayerInstanceFromIndex(idx)
{
    foreach (e in ::Ents) if (e.alive && e.idx==idx) return e;
    return null;
}
function AddThinkToEnt(e,fn) { e.thinks[fn] <- {callback=e.scope[fn].bindenv(e.scope),next=Time()}; }
function DoEntFire(target,input,value,delay,activator,ent)
{
    ::Pending.append({entity=ent,time=Time()+delay,input=input,value=value,activator=activator});
}
function FireIO(io)
{
    local ent=io.entity;
    if(ent==null || !ent.IsValid()) return;
    if(io.input=="Kill") ent.Kill();
    else if(io.input=="SetParent" && io.activator!=null) {
        ent.parentOffset=ent.GetOrigin()-io.activator.GetOrigin(); ent.parent=io.activator;
    }
    else if(ent.classname=="point_hurt") {
        if(io.input=="Hurt") NativeHurt(ent);
        else if(io.input=="TurnOn") { ent.hurtOn=true; ent.hurtNext=Time()+0.1; }
        else if(io.input=="TurnOff") ent.hurtOn=false;
    }
}
function NativeHurt(source)
{
    if(!source.IsValid()) return;
    ::NativePulses++;
    local radius="DamageRadius" in source.kv ? source.kv.DamageRadius : 128;
    local damage="damage" in source.kv ? source.kv.damage : 2;
    local kind="DamageType" in source.kv ? source.kv.DamageType : 0;
    foreach(ent in clone ::Ents) {
        if(!source.IsValid()) break;
        if(!ent.IsValid() || ent.health<=0) continue;
        if(ent.classname!="player" && ent.classname!="infected" && ent.classname!="witch" && ent.classname!="prop_physics") continue;
        if((ent.GetOrigin()-source.GetOrigin()).LengthSqr()>radius*radius) continue;
        local tr={start=source.GetOrigin()+Vector(0,0,36),end=ent.GetOrigin()+Vector(0,0,36),mask=16395}; TraceLine(tr);
        if(tr.hit) continue;
        ent.TakeDamageEx(source,source,null,Vector(),ent.GetOrigin(),damage,kind);
    }
}
::Entities <- {
    FindByClassname=function(previous,cls) {
        ::ClassScans++;
        local after=previous==null;
        foreach(e in ::Ents)
        {
            if (!after) { if(e==previous) after=true; continue; }
            if(e.alive && e.classname==cls) return e;
        }
        return null;
    }
};
::Entities.FindInSphere <- function(previous,pos,radius) {
    ::SphereScans++;
    local after=previous==null;
    foreach(e in ::Ents) {
        if(!after) { if(e==previous) after=true; continue; }
        if(e.alive && (e.GetOrigin()-pos).LengthSqr()<=radius*radius) return e;
    }
    return null;
};
::NetProps <- {
    GetPropInt=function(e,key) { return key in e.props ? e.props[key] : 0; },
    GetPropFloat=function(e,key) { return key in e.props ? e.props[key] : 0.0; },
    SetPropInt=function(e,key,v) { e.props[key] <- v; },
    SetPropFloat=function(e,key,v) { e.props[key] <- v; },
    SetPropVector=function(e,key,v) { e.props[key] <- v; },
    SetPropEntity=function(e,key,v) { e.props[key] <- v; },
    GetPropArraySize=function(e,key) { return "hostSize" in e.props ? e.props.hostSize : 0; },
    GetPropIntArray=function(e,key,n) { return "hostIndex" in e.props && e.props.hostIndex==n ? 1 : 0; }
};
function TraceLine(tr)
{
    if (::NPCClip && (tr.mask & 131072)!=0 && (tr.end-tr.start).Length()<1000)
    {
        tr.hit <- true; tr.pos <- tr.start; tr.enthit <- ::World; tr.startsolid <- true;
        return;
    }
    if (tr.mask!=16395 && fabs(tr.end.x-tr.start.x)>1000)
    {
        tr.hit <- ::Aim!=null; tr.pos <- ::Aim==null ? tr.end : ::Aim;
        tr.enthit <- ::Aim==null ? null : ::World; return;
    }
    local a=tr.start,b=tr.end,t=2.0;
    if (!::Hole && a.z>=0 && b.z<0) t=a.z/(a.z-b.z);
    if (::WallX!=null && fabs(b.x-a.x)>0.0001)
    {
        local n=(::WallX-a.x)/(b.x-a.x);
        if(n>0.0001 && n<=1 && n<t) t=n;
    }
    if (::RoofZ!=null && b.z>a.z && a.z< ::RoofZ && b.z>= ::RoofZ)
    {
        local n=(::RoofZ-a.z)/(b.z-a.z);
        if(n<t) t=n;
    }
    tr.hit <- t<=1;
    tr.pos <- t<=1 ? a+(b-a).Scale(t) : b;
    tr.enthit <- t<=1 ? ::World : null;
}
function IncludeScript(name,scope=null)
{
    local target=scope==null ? this : scope;
    loadfile(::ScriptDir+"/"+name.tolower()+".nut").call(target);
}
class MockNavArea
{
    function IsValid() { return !::NoNav; }
    function IsBlocked(team,flow) { return ::NavBlocked; }
    function IsDamaging() { return ::NavHazard; }
    function GetZ(position) { return ::NavHeight; }
}
::NavMesh <- { GetNavArea=function(pos,beneath) { return ::NoNav ? null : MockNavArea(); } };
IncludeScript("cncweapons",::g_ModeScript);
::E <- ::KirinCnCExt;
seterrorhandler(function(error) { if(!::SpawnFail) print("ENGINE ERROR: "+error+"\n"); });
::InitialSettings <- clone ::E.Settings;
::Passes <- 0;
function Check(ok,message) { if(!ok) throw message; }
function Near(a,b,message) { Check(fabs(a-b)<0.015,message+" actual="+a+" expected="+b); }
function Player(pos=Vector(),team=2) { local e=SpawnEntityFromTable("player",{origin=pos}); e.props.m_iTeamNum=team; return e; }
function Infected(pos,cls="infected") { return SpawnEntityFromTable(cls,{origin=pos}); }
function Reset()
{
    E.Reset(); foreach(e in ::Ents) e.Kill();
    ::Ents.clear(); ::Pending.clear(); ::Printed.clear(); ::Files.clear();
    ::Clock=0; ::Aim=Vector(500,0,0); ::WallX=null; ::RoofZ=null; ::Hole=false; ::SpawnFail=false;
    ::ClassScans=0; ::SphereScans=0; ::NativePulses=0;
    E.RoundActive=true;
    if("AllowTakeDamage" in ::g_ModeScript) delete ::g_ModeScript.AllowTakeDamage;
    E.DamageHook=null;
    foreach(k,v in ::InitialSettings) E.Settings[k]=v;
    foreach(w in E.Weapons) if(w.id+"_countdown" in E.Settings) E.Settings[w.id+"_countdown"]=0;
    E.Settings.HostOnly=0; E.Settings.Expansion_infected_damage_percent=90;
    E.EnsureDamageHook();
}
function Advance(seconds,step=0.01,includeLauncher=false)
{
    local until=Time()+seconds;
    while(Time()<until-0.000001)
    {
        ::Clock+=step;
        foreach(ent in clone ::Ents)
        {
            if(!ent.IsValid()) continue;
            foreach(name,state in clone ent.thinks)
            {
                if((!includeLauncher && (name=="CnCLauncherFunc" || name=="IntervalTimer")) || Time()+0.000001<state.next) continue;
                if(!(name in ent.scope)) { delete ent.thinks[name]; continue; }
                local interval=ent.scope[name].bindenv(ent.scope)();
                if(interval==null || interval<0.001) interval=0.1;
                state.next=Time()+interval;
            }
        }
        // Hammer I/O queues run in order; a Hurt can enqueue cleanup/actions.
        for(local i=0;i<::Pending.len();)
        {
            if(::Pending[i].time<=Time()+0.000001) { local io=::Pending[i]; ::Pending.remove(i); FireIO(io); }
            else i++;
        }
        foreach(ent in clone ::Ents)
        {
            if(!ent.IsValid() || ent.classname!="point_hurt" || !ent.hurtOn || Time()+0.000001<ent.hurtNext) continue;
            local interval="DamageDelay" in ent.kv ? ent.kv.DamageDelay : 0.1;
            ent.hurtNext=Time()+(interval>0?interval:0.1);
            NativeHurt(ent);
        }
    }
}
function Case(name,fn)
{
    Reset();
    try { fn(); foreach(msg in ::Printed) Check(msg.find("gagal")==null && msg.find("[CnC] ")==null,"runtime: "+msg); ::Passes++; print("PASS "+name+"\n"); }
    catch(error) { print("FAIL "+name+": "+error+"\n"); throw error; }
}
function Total(ent) { local total=0.0; foreach(hit in ent.hits) total+=hit.amount; return total; }
function LiveOwned() { local n=0; foreach(e in E.OwnedEntities) if(e.IsValid()) n++; return n; }

Case("fifteen launch functions and no central gameplay scheduler",function() {
    Check(E.Weapons.len()==15,"15 weapons");
    foreach(w in E.Weapons) Check(w.fn in ::g_ModeScript,"function exists: "+w.id);
    Check(!("Tick" in E) && !("Jobs" in E) && !("Controller" in E),"no central runtime");
});
Case("invalid player bot dead and invalid weapon",function() {
    Check(E.Launch(null,"Nuclear_missile")=="invalid_player","null");
    local p=Player(); p.bot=true; Check(E.Launch(p,"Nuclear_missile")=="invalid_player","bot");
    p.bot=false; p.health=0; Check(E.Launch(p,"Nuclear_missile")=="invalid_player","dead");
    p.health=5000; Check(E.Launch(p,"invalid")=="invalid_weapon","id");
});
Case("host permission retained",function() {
    local p=Player(),other=Player(),manager=SpawnEntityFromTable("terror_player_manager",{});
    manager.props.hostSize <- other.idx+2; manager.props.hostIndex <- p.idx; E.Settings.HostOnly=1;
    Check(E.Launch(other,"Nuclear_missile")=="host_only","host only");
    Check(E.Launch(p,"Nuclear_missile")=="ok","host accepted");
});
Case("disabled missing aim roof void and failed spawn do not spend cooldown",function() {
    local p=Player(); E.Settings.Nuclear_missile_enable=0;
    Check(E.Launch(p,"Nuclear_missile")=="disabled","disabled"); E.Settings.Nuclear_missile_enable=1;
    ::Aim=null; Check(E.Launch(p,"Nuclear_missile")=="no_target","aim"); ::Aim=Vector(500,0,0);
    ::RoofZ=100; Check(E.Launch(p,"Nuclear_missile")=="blocked_sky","roof"); ::RoofZ=null;
    ::Hole=true; Check(E.Launch(p,"Nuclear_missile")=="no_target","void"); ::Hole=false;
    ::SpawnFail=true; Check(E.Launch(p,"Nuclear_missile")=="spawn_failed","failed spawn"); ::SpawnFail=false;
    ::Printed.clear(); Near(::Cooldown,0,"cooldown not spent"); Check(LiveOwned()==0,"no half strike");
});
Case("all fifteen weapons use original shared Weapon_Cooldown",function() {
    local owner=Player(),z=Infected(Vector(500,0,0));
    E.Settings.Weapon_Cooldown=47;
    foreach(w in E.Weapons) {
        ::Cooldown=0;
        Check(E.Launch(owner,w.id)=="ok","launch "+w.id);
        Near(::Cooldown,47,"shared value "+w.id);
        Check(E.Launch(owner,w.id)=="cooldown_47","shared lock");
    }
});
Case("old extra cap and per weapon cooldown keys cannot restrict launches",function() {
    local owner=Player(); E.Settings.Expansion_max_active <- 1; E.Settings.Nuclear_missile_cooldown <- 600;
    for(local i=0;i<12;i++) {
        ::Cooldown=0;
        Check(E.Launch(owner,"Nuclear_missile")=="ok","repeat launch "+i);
        Near(::Cooldown,90,"original cooldown");
    }
    local launchers=0; foreach(ent in E.OwnedEntities) if(ent.GetName().find("cnc_nuclear_")==0) launchers++;
    Check(launchers==12,"12 simultaneous independent launchers");
});
Case("native point hurt retains exact fractional 90 10 and live ratio",function() {
    local owner=Player(),z=Infected(Vector(500,0,0)),witch=Infected(Vector(500,0,0),"witch"),si=Player(Vector(500,0,0),3),human=Player(Vector(500,0,0));
    local h=::KirinCnCSpawn("point_hurt",{origin=Vector(500,0,0),damage=0.5,DamageRadius=100,DamageType=4},owner);
    Check(h.GetClassname()=="point_hurt","native entity");
    DoEntFire("!self","Hurt","",0,null,h); Advance(0.01);
    Near(z.hits[0].amount,0.45,"common"); Near(witch.hits[0].amount,0.45,"witch"); Near(si.hits[0].amount,0.45,"team 3"); Near(human.hits[0].amount,0.05,"team 2");
    E.Settings.Expansion_infected_damage_percent=80;
    DoEntFire("!self","Hurt","",0,null,h); Advance(0.01);
    Near(z.hits[1].amount,0.4,"live infected ratio"); Near(human.hits[1].amount,0.1,"live survivor ratio");
});
Case("regular weapon damage and props retain prior engine behavior",function() {
    local p=Player(),z=Infected(Vector()),prop=SpawnEntityFromTable("prop_physics",{origin=Vector(500,0,0)});
    z.TakeDamage(100,2,p); Near(z.hits[0].amount,100,"ordinary damage unchanged");
    local h=::KirinCnCSpawn("point_hurt",{origin=Vector(500,0,0),damage=100,DamageRadius=100},p);
    NativeHurt(h); Near(prop.hits[0].amount,100,"prop damage unchanged");
});
Case("existing damage callback remains chained and can reject",function() {
    local p=Player(),z=Infected(Vector(500,0,0)),calls=0;
    ::g_ModeScript.AllowTakeDamage <- function(data) { calls++; data.DamageDone*=0.5; return true; };
    E.EnsureDamageHook();
    local h=::KirinCnCSpawn("point_hurt",{origin=Vector(500,0,0),damage=100,DamageRadius=100},p);
    NativeHurt(h); Near(z.hits[0].amount,45,"resistance after ratio"); Check(calls==1,"prior callback called");
    ::g_ModeScript.AllowTakeDamage <- function(data) { return false; }; E.EnsureDamageHook();
    NativeHurt(h); Check(z.hits.len()==1,"prior rejection retained");
});
Case("reused damage table and nested wrappers never double scale",function() {
    local p=Player(),z=Infected(Vector(500,0,0));
    local h=::KirinCnCSpawn("point_hurt",{origin=Vector(500,0,0),damage=100,DamageRadius=100},p);
    local prior=::g_ModeScript.AllowTakeDamage;
    ::g_ModeScript.AllowTakeDamage <- function(data) { return prior(data); }; E.EnsureDamageHook();
    local data={Inflictor=h,Victim=z,Attacker=p,DamageDone=100,DamageType=4};
    for(local i=0;i<3;i++) { data.DamageDone=100; Check(::g_ModeScript.AllowTakeDamage(data),"allowed"); Near(data.DamageDone,90,"scaled once"); Check(!("_CnCHookActive" in data),"temporary marker removed"); }
});
Case("native input timing parenting turnoff and kill retained",function() {
    local p=Player(),z=Infected(Vector(500,0,0)),parent=::KirinCnCSpawn("info_target",{origin=Vector(500,0,0)},p);
    local h=::KirinCnCSpawn("point_hurt",{origin=Vector(500,0,0),damage=10,DamageRadius=50,DamageDelay=0.2},p);
    DoEntFire("!self","SetParent","!activator",0,parent,h); DoEntFire("!self","TurnOn","",0,null,h);
    Advance(0.05); Check(z.hits.len()==0,"first native delay"); Advance(0.07); Check(z.hits.len()==1,"native first tick");
    parent.SetOrigin(Vector(1000,0,0)); Advance(0.5); Check(z.hits.len()==1,"parent moved damage");
    parent.SetOrigin(Vector(500,0,0)); DoEntFire("!self","TurnOff","",0,null,h); Advance(0.5); Check(z.hits.len()==1,"turn off");
    DoEntFire("!self","Hurt","",0.2,null,h); DoEntFire("!self","Kill","",0.1,null,h); Advance(0.4); Check(z.hits.len()==1,"killed before delayed hurt");
});
foreach(spec in [
 {id="Cryoshot",duration=30}, {id="Scud_storm",duration=35},
 {id="Vacuum_imploder",duration=40}, {id="Ion_cannon",duration=30}, {id="Lightning_storm",duration=30}
]) {
    local item=spec;
    Case("original "+item.id+" native full timeline and ratio",function() {
        local owner=Player(),point=item.id=="Scud_storm"?Vector(200,-300,0):Vector(500,0,0);
        local z=Infected(point),human=Player(point),si=Player(point,3),witch=Infected(point,"witch");
        if(item.id=="Scud_storm") E.Settings.Scud_storm_radius=300;
        Check(E.Launch(owner,item.id)=="ok","launch"); Advance(item.duration);
        Check(z.hits.len()>0 && human.hits.len()>0 && si.hits.len()>0 && witch.hits.len()>0,"all target types");
        Near(Total(z)/Total(human),9,"common ratio"); Near(Total(si)/Total(human),9,"team 3 ratio"); Near(Total(witch)/Total(human),9,"witch ratio");
        Check(::NativePulses>0,"native hurt performed damage");
    });
}
foreach(spec in [
 {id="Nuclear_missile",duration=18}, {id="Particle_cannon",duration=7},
 {id="Sonic_resonator",duration=5}, {id="Iron_curtain",duration=8},
 {id="Chronosphere",duration=4}, {id="Orbital_drop",duration=6},
 {id="EMP_field",duration=10}, {id="Plasma_incinerator",duration=12}
]) {
    local item=spec;
    Case("extra "+item.id+" native timeline ratio cleanup no script scans",function() {
        local owner=Player(),z=Infected(Vector(500,0,0)),human=Player(Vector(500,0,0)),witch=Infected(Vector(500,0,0),"witch");
        Check(E.Launch(owner,item.id)=="ok","launch"); ::ClassScans=0; ::SphereScans=0;
        Advance(item.duration);
        Check(z.hits.len()>0 && human.hits.len()>0 && witch.hits.len()>0,"targets damaged");
        Near(Total(z)/Total(human),9,"90 10 ratio"); Near(Total(witch)/Total(human),9,"witch ratio");
        Check(::NativePulses>0,"native damage"); Check(::ClassScans==0 && ::SphereScans==0,"no script entity scans for area damage");
        Check(LiveOwned()==0,"completed cleanup");
    });
}
Case("sonic hits each target once in each of three waves",function() {
    local owner=Player(),z=Infected(Vector(500,0,0)); E.Launch(owner,"Sonic_resonator"); Advance(5);
    Check(z.hits.len()==3,"one hit per wave"); foreach(hit in z.hits) Near(hit.amount,72,"wave damage");
});
Case("iron overlapping native fields do not stack in same pulse",function() {
    local owner=Player(),z=Infected(Vector(500,0,0)); E.Launch(owner,"Iron_curtain"); Advance(1.2);
    Check(z.hits.len()>=2 && z.hits.len()<=3,"one per pulse"); foreach(hit in z.hits) Near(hit.amount,49.5,"55 base");
});
Case("tesla chains with decreasing damage exactly once per target",function() {
    local owner=Player(),a=Infected(Vector(500,0,0)),b=Infected(Vector(700,0,0)),c=Infected(Vector(900,0,0));
    E.Launch(owner,"Tesla_overload"); Advance(1.5);
    Check(a.hits.len()==1 && b.hits.len()==1 && c.hits.len()==1,"unique targets");
    Near(a.hits[0].amount,216,"first"); Near(b.hits[0].amount,162,"second"); Near(c.hits[0].amount,121.5,"third");
    Check(a.hits[0].owner==owner,"native attacker credit"); Check(LiveOwned()==0,"cleanup");
});
Case("tesla uses survivor remainder and rejects lost target",function() {
    local owner=Player(),human=Player(Vector(500,0,0)); E.Launch(owner,"Tesla_overload"); Advance(1);
    Near(human.hits[0].amount,24,"survivor share");
    E.Reset(); E.RoundActive=true; ::Cooldown=0; human.Kill(); local z=Infected(Vector(500,0,0));
    E.Settings.Tesla_overload_countdown=1; E.Launch(owner,"Tesla_overload"); z.Kill(); Advance(2);
    Check(LiveOwned()==0,"lost lock cleaned");
});
Case("tesla cannot chain through walls",function() {
    local owner=Player(),a=Infected(Vector(500,0,0)),b=Infected(Vector(700,0,0)); ::WallX=600;
    E.Launch(owner,"Tesla_overload"); Advance(1.5);
    Check(a.hits.len()==1 && b.hits.len()==0,"wall blocks chain");
});
Case("nanite attaches jumps on death and keeps total lifetime",function() {
    local owner=Player(),a=Infected(Vector(500,0,0)),b=Infected(Vector(650,0,0)),c=Infected(Vector(800,0,0));
    E.Settings.Nanite_swarm_duration=3; E.Settings.Nanite_swarm_jumps=1;
    E.Launch(owner,"Nanite_swarm"); Advance(0.7); Check(a.hits.len()>0 && b.hits.len()==0,"attached first");
    a.health=0; Advance(0.7); Check(b.hits.len()>0,"jumped after death"); b.health=0; Advance(0.7); Check(c.hits.len()==0,"jump cap");
    Advance(2); Check(LiveOwned()==0,"bounded total cleanup");
});
Case("nanite survivor damage and wall restrictions",function() {
    local owner=Player(),human=Player(Vector(500,0,0)); E.Launch(owner,"Nanite_swarm"); Advance(0.2);
    Near(human.hits[0].amount,2,"survivor 10 percent");
});
Case("no enemies and disabled weapons do not charge",function() {
    local owner=Player(Vector(-500,0,0));
    Check(E.Launch(owner,"Tesla_overload")=="no_enemy","tesla needs target");
    Check(E.Launch(owner,"Nanite_swarm")=="no_enemy","nanite needs target");
    E.Settings.Chronosphere_enable=0; Check(E.Launch(owner,"Chronosphere")=="disabled","chrono toggle"); Near(::Cooldown,0,"not charged");
});
Case("all disabled random pool returns instead of recursion",function() {
    local p=Player(); foreach(w in E.Weapons) E.Settings[w.id+"_enable"]=0;
    Check(E.RandomLaunch(p)=="disabled","all disabled"); Near(::Cooldown,0,"not charged");
});
Case("random uses all fifteen before repeating",function() {
    local p=Player(); Infected(Vector(500,0,0)); local seen={};
    for(local i=0;i<15;i++) {
        ::Cooldown=0; Check(E.RandomLaunch(p)=="ok","random launch");
        local name=::Printed.top(); Check(!(name in seen),"unique bag"); seen[name] <- true;
    }
    Check(seen.len()==15,"full bag");
});
Case("config preserves original toggles numeric values and ignores obsolete limits",function() {
    ::Files["cncsuperweapons/modsetting.txt"] <- "Cryoshot_enable = 0\nWeapon_Cooldown = 31\nExpansion_max_active = 1\nExpansion_infected_damage_percent = 85\nEMP_field_interval = 0.8\nNuclear_missile_damage = invalid()\n";
    ::g_ModeScript.KirinCnCReadSettings();
    Check(E.Settings.Cryoshot_enable==0,"toggle retained"); Near(E.Settings.Weapon_Cooldown,31,"cooldown retained");
    Near(E.Settings.Expansion_infected_damage_percent,85,"ratio retained"); Near(E.Settings.EMP_field_interval,0.8,"float retained");
    Near(E.Settings.Nuclear_missile_damage,800,"invalid config not executed"); ::Printed.clear();
});
Case("round mission and map cleanup stop both original and extra attacks",function() {
    local p=Player(),z=Infected(Vector(500,0,0));
    E.Launch(p,"Scud_storm"); ::Cooldown=0; E.Launch(p,"Plasma_incinerator"); Advance(0.5);
    local count=z.hits.len(); E.Events.OnGameEvent_mission_lost({}); Advance(8);
    Check(z.hits.len()==count && LiveOwned()==0,"mission cleanup");
    Check(E.Launch(p,"EMP_field")=="round_inactive","cannot launch after round");
    E.Events.OnGameEvent_round_start_post_nav({});
    Check(E.Launch(p,"EMP_field")=="ok","round restart"); E.Events.OnGameEvent_map_transition({}); Advance(2); Check(LiveOwned()==0,"map cleanup");
});
Case("unique bootstrap and public launch bridge stay compatible",function() {
    IncludeScript("kirin_cnc_bootstrap"); Check(::KirinCnCBootstrapStatus=="ready","ready");
    local count=::Ents.len(); IncludeScript("kirin_cnc_bootstrap"); Check(::Ents.len()==count,"no duplicate launch/settings thinker");
    local p=Player(); Check(::KirinCnCLaunch(p,"EMP_field")=="ok","same API");
    Check(::KirinCnCBridgeVersion>=6,"old probe accepted");
});

foreach(id in ["Nuclear_missile","Particle_cannon","Sonic_resonator","Orbital_drop"]) {
    local weapon=id;
    Case("original movement helper remains valid on slow frames: "+weapon,function() {
        local p=Player(),z=Infected(Vector(500,0,0));
        E.Launch(p,weapon); Advance(32,0.05);
        Check(z.hits.len()>0,"attack arrives and damages on slow frames");
        if(weapon=="Sonic_resonator") Check(z.hits.len()==3,"all waves arrive");
        Check(LiveOwned()==0,"cleanup after completion");
    });
}
Case("nanite cannot jump through a wall and never extends lifetime",function() {
    local p=Player(),a=Infected(Vector(500,0,0)),b=Infected(Vector(700,0,0)); ::WallX=600;
    E.Settings.Nanite_swarm_duration=2; E.Launch(p,"Nanite_swarm"); Advance(0.2); a.health=0; Advance(2.5);
    Check(b.hits.len()==0 && LiveOwned()==0,"wall prevents transfer");
});
Case("config reload keeps a later addon damage callback",function() {
    local p=Player(),z=Infected(Vector(500,0,0)),calls=0;
    ::g_ModeScript.AllowTakeDamage <- function(data) { calls++; data.DamageDone*=0.25; return true; };
    ::g_ModeScript.KirinCnCReadSettings();
    local h=::KirinCnCSpawn("point_hurt",{origin=Vector(500,0,0),damage=100,DamageRadius=100},p);
    NativeHurt(h); Near(z.hits[0].amount,22.5,"new callback and ratio both applied"); Check(calls==1,"once");
});
Case("launch again after original cooldown expires",function() {
    local p=Player(),z=Infected(Vector(500,0,0));
    ::g_ModeScript.StartFunctionThink(); E.Settings.Weapon_Cooldown=20;
    E.Launch(p,"EMP_field"); Advance(21,0.05,true);
    Near(::Cooldown,0,"original launcher decremented cooldown");
    Check(E.Launch(p,"EMP_field")=="ok","repeat same weapon after cooldown");
});

print("RESULT: "+::Passes+" behavioral cases passed.\n");
