// Ujian runtime sebenar Squirrel dengan API enjin yang dimock.
::Mock <- {now=0.0,next=1,ents=[],files={},messages=[],damage=[],commands={},ticks={},hooks={},plugins=[],
    auto=true,manual=true,host=true,walls=false,noGround=false,ceiling=0.0,inputs=[],scheduled=[]};
::checks <- 0;
function Check(ok,label) { if (!ok) throw "FAIL: "+label; ++checks; print("PASS: "+label+"\n"); }
class Vec {
    x=0.0; y=0.0; z=0.0;
    constructor(a=0,b=0,c=0) { x=a.tofloat(); y=b.tofloat(); z=c.tofloat(); }
    function _add(v) { return Vec(x+v.x,y+v.y,z+v.z); }
    function _sub(v) { return Vec(x-v.x,y-v.y,z-v.z); }
    function _mul(v) { return Vec(x*v,y*v,z*v); }
    function Scale(v) { return Vec(x*v,y*v,z*v); }
    function LengthSqr() { return x*x+y*y+z*z; }
    function Forward() { return Vec(cos(y*0.01745329252),sin(y*0.01745329252),-sin(x*0.01745329252)); }
}
function Vector(a=0,b=0,c=0) { return Vec(a,b,c); }
function QAngle(a=0,b=0,c=0) { return Vec(a,b,c); }
function Time() { return Mock.now; }
function printl(s) { print(s+"\n"); }
function RandomInt(a,b) { return a; }
function RandomFloat(a,b) { return (a+b)/2.0; }
function UniqueString() { return "m"+(Mock.next++); }
function FileToString(p) { return Mock.files.rawin(p)?Mock.files[p]:null; }
function StringToFile(p,s) { Mock.files[p] <- s; return true; }
function PrecacheEntityFromTable(kv) {}
function PrecacheModel(model) {}
const TRACE_MASK_SHOT=1;
const TR_CLIENTS=1;
const DMG_BURN=8;
const DMG_BLAST=64;
const DMG_CRUSH=1;
const DMG_SHOCK=256;
const DMG_POISON=131072;
class Ent {
    id=0; classname=null; kv=null; valid=true; origin=null; team=2; ghost=0; health=100.0;
    constructor(c,k) { id=Mock.next++; classname=c; kv=k; origin=k.rawin("origin")?k.origin:Vec(); }
    function IsValid() { return valid; }
    function Kill() { valid=false; }
    function GetClassname() { return classname; }
    function GetOrigin() { return origin; }
    function SetModel(m) { kv.model <- m; }
    function GetEntityIndex() { return id; }
    function GetName() { return kv.rawin("targetname")?kv.targetname:""; }
    function __KeyValueFromInt(k,v) { kv[k] <- v; }
    function __KeyValueFromVector(k,v) { kv[k] <- v; }
    function __KeyValueFromString(k,v) { kv[k] <- v; }
    function ValidateScriptScope() { return true; }
    function IsSurvivor() { return team==2; }
    function EyeAngles() { return QAngle(0,0,0); }
    function EyePosition() { return origin+Vec(0,0,64); }
    function TakeDamage(amount,kind,owner) { Mock.damage.append({ent=this,amount=amount,kind=kind}); }
}
function SpawnEntityFromTable(c,k) { local e=Ent(c,k); Mock.ents.append(e); return e; }
function DoEntFire(target,input,value,delay,activator,ent) { Mock.scheduled.append({at=Time()+delay,ent=ent}); }
::NetProps <- {
    SetPropFloat=function(...) {}, SetPropInt=function(...) {}, SetPropVector=function(...) {},
    GetPropInt=function(e,key) { if (key=="m_iTeamNum") return e.team; if (key=="m_isGhost") return e.ghost; return 0; }
};
::Entities <- {FindByClassname=function(last,c) {
    local found=last==null;
    foreach(e in Mock.ents) {
        if (!found) { if (e==last) found=true; continue; }
        if (e.valid && e.classname==c) return e;
    }
    return null;
}};
::VSLU <- {
    sMapName="test_map", IScriptPlugin=class {},
    ScriptPluginsHelper={AddScriptPlugin=function(p) { Mock.plugins.append(p); }},
    Player={IsHost=function(p) { return p!=null && Mock.host; },
        TraceLine=function(p,tr,dist) { tr.hit <- true; tr.startsolid <- false; tr.pos <- Vec(800,0,0); }},
    RegisterOnTickFunction=function(n) { Mock.ticks[n] <- true; VSLU.aOnTickFunctions.append(MockTick(n)); },
    RemoveOnTickFunction=function(n) { delete Mock.ticks[n]; for(local i=VSLU.aOnTickFunctions.len()-1;i>=0;--i) if(VSLU.aOnTickFunctions[i].GetFunctionName()==n) VSLU.aOnTickFunctions.remove(i); },
    RegisterChatCommand=function(n,f) { Mock.commands[n] <- f; },
    RemoveChatCommand=function(n) { delete Mock.commands[n]; },
    HookEvent=function(n,f,s) { if(!Mock.hooks.rawin(n)) Mock.hooks[n] <- []; Mock.hooks[n].append({func=f,scope=s}); },
    UnhookEvent=function(n,f,s) { for(local i=Mock.hooks[n].len()-1;i>=0;--i) if(Mock.hooks[n][i].scope==s) Mock.hooks[n].remove(i); if(Mock.hooks[n].len()==0) delete Mock.hooks[n]; },
    SendMessage=function(p,s) { Mock.messages.append(s); },
    SendMessageAll=function(s) { Mock.messages.append(s); },
    AcceptEntityInput=function(e,i,v="") { Mock.inputs.append(i); },
    TeleportEntity=function(e,p,a,v) { e.origin=p; },
    IsEntityAlive=function(e) { return e.valid && e.health>0; },
    TraceLine=function(tr,a,b,mask,ignore=null) {
        local vertical=fabs(a.x-b.x)+fabs(a.y-b.y)<0.01;
        tr.startsolid <- false; tr.fraction <- 1.0; tr.hit <- false; tr.pos <- b; tr.enthit <- null;
        if (vertical && a.z>b.z && !Mock.noGround && a.z>=Mock.floor && b.z<=Mock.floor) {
            tr.hit=true; tr.pos=Vec(a.x,a.y,Mock.floor); tr.fraction=(a.z-Mock.floor)/(a.z-b.z);
        } else if (vertical && b.z>a.z && Mock.ceiling>0 && b.z>Mock.ceiling) {
            tr.hit=true; tr.fraction=0.2;
        } else if (!vertical && Mock.walls) { tr.hit=true; tr.fraction=0.2; }
    }
};
