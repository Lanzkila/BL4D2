dofile("tests/crash_refactor_test_prefix.nut");
Mock.errors <- []; Mock.floor <- 0.0;
Mock.originWrites <- 0; Mock.characterScans <- 0; Mock.beams <- 0;
const MOVETYPE_NONE=0;
const MOVETYPE_NOCLIP=8;
const DMG_BLAST=64;
function errorl(message) { Mock.errors.append(message); print("ENGINE ERROR: "+message+"\n"); }
class MockTick {
    name=null; args=null;
    constructor(n) { name=n; args=[this]; }
    function GetFunctionName() { return name; }
    function GetCallingFunction() { return compilestring("return "+name)(); }
    function GetArguments() { return args; }
}
class MockTimer {
    m_iIdentifier=null; m_flCallTime=null; m_Function=null; m_aArgs=null;
    constructor(at,fn,args) { m_iIdentifier=Mock.next++; m_flCallTime=at; m_Function=fn; m_aArgs=[this]; m_aArgs.extend(args); }
    function GetIdentifier() { return m_iIdentifier; }
    function GetCallTime() { return m_flCallTime; }
    function GetCallingFunction() { return m_Function; }
    function GetArguments() { return m_aArgs; }
}
VSLU.aTimers <- []; VSLU.aOnTickFunctions <- [];
VSLU.ProcessHooks_Think <- function() {};
VSLU.CreateTimer <- function(delay,fn,...) {
    local timer=MockTimer(Time()+delay,fn,vargv); VSLU.aTimers.append(timer); return timer;
};
VSLU.GetPositionToGround <- function(player) { return Vector(player.GetOrigin().x,player.GetOrigin().y,Mock.floor); };

// Mock entiti enjin: gerakan dan damage native diasingkan daripada kerja skrip.
Ent.newmember("ApplyAbsVelocityImpulse",function(v) { kv.velocity <- v; });
Ent.newmember("SetOrigin",function(p) { origin=p; ++Mock.originWrites; });
Ent.newmember("SetAngles",function(a) { kv.angles <- a; });
NetProps.SetPropInt=function(e,key,value) { e.kv[key] <- value; };
local oldFind=Entities.FindByClassname;
Entities.FindByClassname=function(last,c) {
    if(c=="player" || c=="infected" || c=="witch") ++Mock.characterScans;
    return oldFind(last,c);
};
function NativeHurt(hurt,amount,kind,radius,box=false) {
    foreach(ent in Mock.ents) {
        if(!ent.valid || ent.health<=0 || (ent.classname!="player" && ent.classname!="infected" && ent.classname!="witch")) continue;
        if(ent.classname=="player" && ((ent.team!=2 && ent.team!=3) || ent.ghost!=0)) continue;
        local d=ent.origin-hurt.origin;
        if(box) {
            local lo=hurt.kv.mins, hi=hurt.kv.maxs;
            if(d.x<lo.x || d.y<lo.y || d.z<lo.z || d.x>hi.x || d.y>hi.y || d.z>hi.z) continue;
        } else if(d.LengthSqr()>radius*radius || Mock.walls) continue;
        ent.TakeDamage(amount,kind,null);
    }
}
VSLU.AcceptEntityInput=function(e,input,value="") {
    Mock.inputs.append(input);
    if(input=="SetDamage") e.kv.damage <- value.tofloat();
    if(input=="Enable" || input=="Disable") {
        e.kv.enabled <- input=="Enable";
        if(!e.kv.rawin("nativeNext")) e.kv.nativeNext <- Time()+0.5;
    }
    if(input=="Explode") NativeHurt(e,e.kv.iMagnitude,DMG_BLAST,e.kv.iRadiusOverride);
    if(input=="Hurt") NativeHurt(e,e.kv.Damage,e.kv.DamageType,e.kv.DamageRadius);
};
dofile("tests/crash_vslu_timer_driver.nut");
dofile("tests/crash_refactor_test_manifest.nut");
dofile("source/workshop/Kirin Crash/scripts/vscripts/kirin_crash_control.nut");
foreach(def in TestEvents) dofile("source/workshop/Kirin Crash/scripts/vscripts/"+def.file+".nut");
dofile("source/workshop/Kirin Crash/scripts/vscripts/kirin_crash_bridge.nut");
function Runtime(id) { foreach(def in TestEvents) if(def.id==id) return getroottable()[def.table]; return null; }
function Plugin(id) { foreach(def in TestEvents) if(def.id==id) return getroottable()[def.plugin]; return null; }
function Instances(id) { foreach(def in TestEvents) if(def.id==id) return Runtime(id)["a"+def.name]; return null; }
function Victim(c="player",team=2,ghost=0,pos=null) {
    local e=SpawnEntityFromTable(c,{origin=pos==null?Vector():pos}); e.team=team; e.ghost=ghost; return e;
}
function Hit(e) { foreach(d in Mock.damage) if(d.ent==e) return true; return false; }
function Advance(seconds) {
    local end=Time()+seconds;
    while(Time()<end) {
        local dt=0.05; Mock.now+=dt;
        foreach(ent in Mock.ents) if(ent.valid && ent.kv.rawin("movetype") && ent.kv.movetype==MOVETYPE_NOCLIP && ent.kv.rawin("velocity"))
            ent.origin=ent.origin+ent.kv.velocity.Scale(dt);
        for(local i=Mock.scheduled.len()-1;i>=0;--i) if(Mock.scheduled[i].at<=Time()) {
            Mock.scheduled[i].ent.Kill(); Mock.scheduled.remove(i);
        }
        VSLU_Think();
        foreach(ent in Mock.ents) if(ent.valid && ent.classname=="trigger_hurt" && ent.kv.rawin("enabled") && ent.kv.enabled && Time()>=ent.kv.nativeNext) {
            ent.kv.nativeNext=Time()+0.5;
            NativeHurt(ent,ent.kv.damage.tofloat()*0.5,ent.kv.damagetype,0,true);
        }
    }
}
function Fresh() {
    foreach(def in TestEvents) Plugin(def.id).OnRoundEnd();
    VSLU_Think();
    Mock.ents.clear(); Mock.scheduled.clear(); Mock.damage.clear(); Mock.inputs.clear(); Mock.files.clear();
    Mock.now=0.0; Mock.host=true; Mock.walls=false; Mock.noGround=false; Mock.ceiling=0.0; Mock.floor=0.0;
    Mock.originWrites=0; Mock.characterScans=0; Mock.beams=0;
    VSLU.sMapName="test_map";
    KirinCrashControl.AutoMapEventsEnabled=true; KirinCrashControl.ManualCommandsEnabled=true; KirinCrashControl.SettingsLoaded=true;
    foreach(def in TestEvents) { Plugin(def.id).OnRoundStartPost(); Runtime(def.id).Settings.HordeDelay=0.0; }
    SpawnEntityFromTable("info_director",{});
}
function Touch(id,index,player) { ::activator <- player; ::caller <- Runtime(id).aTriggers[index].entity; Runtime(id).OnTriggerTouch(); }
g_PluginKirinCrashControl.Load();
foreach(def in TestEvents) Plugin(def.id).Load();
Check(Mock.ticks.len()==12 && Mock.commands.len()==158 && KirinCrashBridge.IsReady(),"independent plugins and Kirin Menu bridge load");
Fresh();
Check(!("CanStartAdditionalEvent" in KirinCrashControl) && !("AdditionalAutoCount" in KirinCrashControl),"added global concurrency and per-round budget removed");
foreach(def in TestEvents) {
    Fresh(); local rt=Runtime(def.id), pos=def.id=="depot"?Vector(200,0,0):Vector();
    Victim("player",2,0,pos); Victim("infected",3,0,pos);
    Check(rt.Settings.Limit==10 && rt.Settings.ClearTime==0 && rt.Settings.WarningTime==0 && !rt.Settings.rawin("Cooldown"),def.id+" defaults follow repeat spawning style");
    Check(rt.Start(Vector(),QAngle())=="ok" && Instances(def.id)[0].m_bSequenceStarted,def.id+" starts effects immediately");
    Check(rt.Start(Vector(),QAngle())=="ok" && Instances(def.id).len()==2,def.id+" can spawn a second time in the same frame");
    Advance(22.0);
    Check(Mock.damage.len()>0,def.id+" native damage entities execute effect");
    Check(Instances(def.id).len()==2 && Instances(def.id)[0].m_bFinished && VSLU.aTimers.len()==0,def.id+" completed scenes remain without ongoing timers");
    Check(Mock.characterScans==0,def.id+" does not scan player/infected/witch lists in script");
    Runtime(def.id).ClearAll(); Advance(0.2);
    local leftover=0; foreach(ent in Mock.ents) if(ent.valid && ent.classname!="player" && ent.classname!="infected" && ent.classname!="info_director") ++leftover;
    Check(leftover==0,def.id+" clear removes its native entities");
    Fresh(); Runtime(def.id).Settings.AllowDamage=false; Victim("player",2,0,pos);
    Runtime(def.id).Start(Vector(),QAngle()); Advance(25.0);
    Check(Mock.damage.len()==0,def.id+" AllowDamage OFF disables all native damage");
}
Fresh(); local cargo=Runtime("cargo");
Check(cargo.sFallingCargoModel[0]=="models/props_equipment/cargo_container01.mdl","cargo uses actual stock cargo container model");
for(local i=0;i<10;++i) Check(cargo.Start(Vector(),QAngle())=="ok","cargo repeat spawn "+(i+1));
local containers=0,boxes=0,beams=0;
foreach(ent in Mock.ents) if(ent.valid) {
    if(ent.kv.rawin("model") && ent.kv.model=="models/props_equipment/cargo_container01.mdl") ++containers;
    if(ent.kv.rawin("model") && ent.kv.model.find("wood_crate")!=null) ++boxes;
    if(ent.classname=="beam") ++beams;
}
Check(containers==10 && boxes==0 && beams==0,"ten cargo spawns create ten containers and no crates or warning beam rings");
Advance(4.0);
Check(Mock.originWrites==10 && Mock.characterScans==0,"ten moving containers need only ten end-position writes and zero scripted damage scans");
Check(Instances("cargo").len()==10,"ten cargo scenes coexist");
local oldest=Instances("cargo")[0]; cargo.Start(Vector(),QAngle());
Check(Instances("cargo").len()==10 && oldest.m_bCleared,"Limit replaces oldest scene like originals rather than blocking spawn");
cargo.Settings.Limit=16; for(local i=0;i<6;++i) cargo.Start(Vector(),QAngle());
Check(Instances("cargo").len()==16,"config Limit can exceed three and ten without hard cap");
Fresh(); foreach(def in TestEvents) Check(Runtime(def.id).Start(Vector(),QAngle())=="ok",def.id+" can coexist across all twelve types");
Check(Mock.errors.len()==0,"multiple native sequences do not break VSLU dispatcher");

Fresh(); local survivor=Victim(), special=Victim("player",3), common=Victim("infected",3), witch=Victim("witch",3);
local spectator=Victim("player",1), ghost=Victim("player",3,1), far=Victim("infected",3,0,Vector(2000,0,0));
Runtime("tanker").Start(Vector(),QAngle()); Advance(8.0);
Check(Hit(survivor)&&Hit(special)&&Hit(common)&&Hit(witch),"native world damage reaches normal combat targets in mock engine");
Check(!Hit(spectator)&&!Hit(ghost)&&!Hit(far),"mock native damage excludes noncombat and distant targets");

Fresh(); Victim(); Runtime("toxic").Start(Vector(),QAngle()); Advance(4.0);
Check(Mock.damage.len()>0,"toxic native trigger is active");
Mock.files["kirin crash/toxic_settings.nut"]="{AllowDamage=false,DamageAmount=80}"; KirinCrashBridge.ReloadSettings("toxic");
local before=Mock.damage.len(); Advance(2.0);
Check(Mock.damage.len()==before,"live config disables existing native hurt trigger");
Mock.files["kirin crash/toxic_settings.nut"]="{AllowDamage=true,DamageAmount=80}"; KirinCrashBridge.ReloadSettings("toxic"); Advance(1.0);
Check(Mock.damage.len()>before && Mock.damage.top().amount==40.0,"live config changes native trigger damage");
Runtime("toxic").Settings.Allow=false; Advance(0.2);
Check(Instances("toxic").len()==0,"Allow OFF clears current event");

Fresh(); Runtime("tanker").Settings.HordeDelay=3.0; Runtime("tanker").Start(Vector(),QAngle()); Advance(2.5);
Check(Mock.inputs.find("ForcePanicEvent")==null,"horde waits for original-style configured delay");
Advance(1.0); local horde=0; foreach(input in Mock.inputs) if(input=="ForcePanicEvent") ++horde;
Check(horde==1,"horde fires once for one scene");
Fresh(); local player=Victim(); Mock.host=false;
Check(Runtime("cargo").Forward(player,null)=="host","chat command still checks host");
KirinCrashControl.ManualCommandsEnabled=false;
Check(KirinCrashBridge.StartForPlayer(player,"cargo",true)=="commands_off","menu obeys original manual master switch");
KirinCrashControl.ManualCommandsEnabled=true;
Check(KirinCrashBridge.StartForPlayer(player,"cargo",true)=="ok" && KirinCrashBridge.StartForPlayer(player,"cargo",true)=="ok","menu can trigger repeatedly without cooldown");
Mock.host=true; Runtime("cargo").ClearAll(); Runtime("cargo").Behind(player,null);
Check(Instances("cargo")[0].m_eAngles.y==180,"Behind keeps original orientation logic");
Runtime("cargo").ClearAll(); Runtime("cargo").Left(player,null);
Check(Instances("cargo")[0].m_eAngles.y==90,"Left keeps original orientation logic");
Runtime("cargo").ClearAll(); Runtime("cargo").Right(player,null);
Check(Instances("cargo")[0].m_eAngles.y== -90,"Right keeps original orientation logic");
Runtime("cargo").ClearAll(); Runtime("cargo").SwitchMode(player,null); Runtime("cargo").Forward(player,null);
Check(Instances("cargo")[0].m_vecOrigin.x==0,"SwitchMode keeps original near-player option"); Runtime("cargo").SwitchMode(player,null);

Fresh(); player=Victim(); Runtime("cargo").MarkForPlayer(player); Touch("cargo",0,player);
Runtime("toxic").MarkForPlayer(player); Touch("toxic",0,player);
Runtime("steam").MarkForPlayer(player); Touch("steam",0,player);
Check(Instances("cargo").len()==1 && Instances("toxic").len()==1 && Instances("steam").len()==1,"three auto triggers can run immediately without added round budget or spacing");
Runtime("generator").MarkForPlayer(player); Touch("generator",0,player);
Check(Instances("generator").len()==1,"fourth auto trigger also runs in same round");
Check(Runtime("cargo").aTriggers.len()==0,"landmark trigger consumes once like original; manual repeat spawning stays available");
Check(Runtime("cargo").Start(Vector(),QAngle())=="ok","manual repeat remains available after automatic trigger");
KirinCrashBridge.ClearPoints();
Check(Runtime("cargo").aMapPoints.len()==0 && Runtime("generator").aMapPoints.len()==0,"custom point cleanup still routes correctly");

Fresh(); Mock.files["kirin crash/cargo_settings.nut"]="{Cooldown=60,Limit=2,ClearTime=15.0,WarningTime=4.0,DamageAmount=77}";
cargo.ParseConfigFile();
Check(cargo.Settings.Limit==10 && cargo.Settings.ClearTime==0 && cargo.Settings.WarningTime==0 && cargo.Settings.DamageAmount==77 && !cargo.Settings.rawin("Cooldown"),"old forced defaults migrate automatically while custom damage remains");
Mock.files["kirin crash/cargo_settings.nut"]="{Limit=24,ClearTime=25,WarningTime=0,DamageAmount=50}"; cargo.ParseConfigFile();
Check(cargo.Settings.Limit==24 && cargo.Settings.ClearTime==25 && cargo.Settings.DamageAmount==50,"own parser preserves higher custom Limit and valid settings");
Mock.files["kirin crash/cargo_settings.nut"]="invalid ("; cargo.ParseConfigFile();
Check(cargo.Settings.Limit==10 && cargo.Settings.DamageAmount==25,"malformed config safely recovers");

foreach(def in TestEvents) {
    Fresh(); VSLU.sMapName=def.map;
    foreach(other in TestEvents) Plugin(other.id).OnRoundStartPost();
    local rt=Runtime(def.id), params=rt[def.name+"Params"][def.map];
    Check(rt.aTriggers.len()==1 && rt.aTriggers[0].entity.classname=="trigger_multiple",def.id+" owns original-style map trigger");
    Mock.floor=params.origin.z; Touch(def.id,0,Victim());
    Check(Instances(def.id).len()==1,def.id+" trigger starts matching class without cooldown");
}
Fresh(); Runtime("tanker").Start(Vector(),QAngle()); Advance(0.5);
foreach(def in TestEvents) Plugin(def.id).OnRoundEnd(); Advance(0.2);
Check(VSLU.aTimers.len()==0 && Instances("tanker").len()==0,"round end cancels model movement and impact timers");
Fresh(); Runtime("toxic").Start(Vector(),QAngle()); Advance(3.0);
foreach(hook in clone Mock.hooks.finale_escape_start) hook.func.acall([hook.scope,{}]); Advance(0.2);
Check(VSLU.aTimers.len()==0 && Instances("toxic").len()==0,"finale cleanup removes native hurt volumes");
foreach(def in TestEvents) Plugin(def.id).Unload(); g_PluginKirinCrashControl.Unload(); Advance(0.2);
Check(Mock.ticks.len()==0 && Mock.commands.len()==0 && Mock.hooks.len()==0 && VSLU.aTimers.len()==0,"all native event plugins unload cleanly");
Check(Mock.errors.len()==0,"original VSLU timer dispatcher has no watchdog errors");
print("RESULT: "+checks+" checks passed\n");
