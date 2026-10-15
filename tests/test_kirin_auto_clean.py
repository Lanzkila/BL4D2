"""Run production cleanup bodies against a mocked entity/timer host.

SourcePawn syntax is adapted mechanically to C++ for this host test. These
checks cover scheduling and entity protection; they do not emulate the L4D2
engine or replace compiling/loading the SMX.
"""
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / 'sourcemod/scripting/include/kirin_menu/logic_admin_infected.inc').read_text()
FUNCTIONS = [
    'KirinLooseCleanup_ResetLootTracking', 'KirinLooseCleanup_RememberFallenLoot',
    'KirinLooseCleanup_IsTrackedFallenLoot', 'KirinLooseCleanup_TrackItemFrame',
    'Admin_IsDeadFallenCarrier', 'SpawnInfectedByModel',
    'KirinLooseCleanup_ResetPending', 'Admin_IsLooseItemClass',
    'Admin_GetLooseItemParent', 'Admin_GetLooseItemCarrier',
    'Admin_IsFallenCarrier', 'Admin_IsOriginalMapItem',
    'Admin_CanCleanLooseItem', 'Admin_CanAutoCleanLooseItem', 'Admin_ClearLooseDroppedItems',
    'KirinLooseCleanup_CountItems', 'KirinLooseCleanup_Timer',
    'KirinLooseCleanup_StopTimer', 'KirinLooseCleanup_RefreshTimer',
    'KirinFallenLoot_RefreshMode', 'KirinFallenLoot_StopTimer',
    'KirinFallenLoot_OnMapStart', 'KirinLooseCleanup_Changed',
    'KirinMenuConfig_NeedsCleanupUpgrade', 'KirinMenuConfig_BackupLegacy',
]


def extract(name):
    match = re.search(r'^(?:public )?\w+ ' + name + r'\([^\n]*\)\s*\{', SOURCE, re.M)
    assert match, name
    end = SOURCE.index('\n}', match.end()) + 2
    body = SOURCE[match.start():end]
    return body


def adapt(body):
    body = re.sub(r'^([^\n]+\))\s*\{', r'\1\n{', body, count=1)
    body = re.sub(r'^public ', '', body, flags=re.M)
    body = re.sub(r'\bnull\b', 'nullptr', body)
    body = body.replace('const char[] ', 'const char* ')
    body = body.replace('sizeof(parts[])', 'sizeof(parts[0])')
    body = body.replace('sizeof(parts), sizeof(parts[0])', '32, sizeof(parts[0])')
    body = re.sub(r'\.(BoolValue|IntValue|FloatValue|GetString|ReadLine|WriteString)\b', r'->\1', body)
    return body


HOST = r'''
#include <algorithm>
#include <array>
#include <cassert>
#include <cctype>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using std::string;
constexpr int PLATFORM_MAX_PATH=512, MaxClients=4;
constexpr int KIRIN_LOOSE_ENTITY_LIMIT=8192, INVALID_ENT_REFERENCE=-1;
constexpr const float* NULL_VECTOR=nullptr;
using any=int;
int g_iKirinFallenLootRefs[KIRIN_LOOSE_ENTITY_LIMIT];
enum Action { Plugin_Continue, Plugin_Stop };
enum PropType { Prop_Data, Prop_Send };
struct MockTimer {};
using Handle=MockTimer*;
constexpr int TIMER_REPEAT=1, TIMER_FLAG_NO_MAPCHANGE=2, _=0;
struct MockCvar {
    bool BoolValue=true;
    int IntValue=10;
    float FloatValue=30;
    string value="*";
    void GetString(char* out, size_t size) const { std::snprintf(out,size,"%s",value.c_str()); }
};
using ConVar=MockCvar*;
MockCvar mode, currentMode, enabled, threshold, delay;
ConVar g_cvKirinFallenLootModes=&mode, g_cvKirinCurrentGameMode=&currentMode;
ConVar g_cvKirinLooseCleanupAuto=&enabled, g_cvKirinLooseCleanupCount=&threshold, g_cvKirinLooseCleanupDelay=&delay;
bool g_bKirinFallenLootEnabled=true, g_bKirinLooseCleanupPending=false;
float g_fKirinLooseCleanupAt=0, now=100;
Handle g_hKirinLooseCleanupTimer=nullptr;
std::vector<string> chat, privateChat, server;
struct Entity {
    bool valid=false, dataParent=true, dataOwner=false;
    bool hasHealth=true, hasLife=true, dataHealth=true, dataLife=true;
    string cls="weapon_first_aid_kit", model="";
    int owner=-1, parent=-1, hammer=0;
    int health=100, life=0, generation=1, sequence=-1;
    std::array<float,3> origin={0,0,0};
};
std::array<Entity,128> entities;
std::vector<string> spawnOrder;
bool modelPrecached=true, createFails=false;
int createCalls=0, activateCalls=0, precacheCalls=0;
bool pickupBetweenCountAndDelete=false;
string message(const char* fmt, va_list args) { char b[1024]; std::vsnprintf(b,sizeof(b),fmt,args); return b; }
void CPrintToChatAll(const char* fmt,...) { va_list a; va_start(a,fmt); chat.push_back(message(fmt,a)); va_end(a); }
void CPrintToChat(int,const char* fmt,...) { va_list a; va_start(a,fmt); privateChat.push_back(message(fmt,a)); va_end(a); }
void PrintToServer(const char* fmt,...) { va_list a; va_start(a,fmt); server.push_back(message(fmt,a)); va_end(a); }
void LogError(const char* fmt,...) { va_list a; va_start(a,fmt); server.push_back(message(fmt,a)); va_end(a); }
int Format(char* out,size_t size,const char* fmt,...) { va_list a; va_start(a,fmt); int n=std::vsnprintf(out,size,fmt,a); va_end(a); return n; }
bool IsValidEntity(int id) { return id>0 && id<(int)entities.size() && entities[id].valid; }
bool IsClientInGame(int id) { return id>0 && id<=MaxClients; }
int GetMaxEntities() { return entities.size(); }
void GetEntityClassname(int id,char* out,size_t size) { std::snprintf(out,size,"%s",entities[id].cls.c_str()); }
string lower(string s) { std::transform(s.begin(),s.end(),s.begin(),[](unsigned char c){return std::tolower(c);}); return s; }
bool StrEqual(const char* a,const char* b,bool sensitive=true) { return sensitive ? string(a)==b : lower(a)==lower(b); }
int StrContains(const char* a,const char* b,bool sensitive=true) { auto pos=(sensitive?string(a):lower(a)).find(sensitive?string(b):lower(b)); return pos==string::npos ? -1 : (int)pos; }
bool HasEntProp(int id,PropType type,const char* name) {
    if (!IsValidEntity(id)) return false;
    if (string(name)=="m_hMoveParent") return entities[id].dataParent ? type==Prop_Data : type==Prop_Send;
    if (string(name)=="m_hOwnerEntity") return entities[id].dataOwner ? type==Prop_Data : type==Prop_Send;
    if (string(name)=="m_ModelName" || string(name)=="m_iHammerID") return type==Prop_Data;
    if (string(name)=="m_iHealth") return entities[id].hasHealth && (entities[id].dataHealth ? type==Prop_Data : type==Prop_Send);
    if (string(name)=="m_lifeState") return entities[id].hasLife && (entities[id].dataLife ? type==Prop_Data : type==Prop_Send);
    return false;
}
int GetEntPropEnt(int id,PropType,const char* name) {
    int carrier=string(name)=="m_hOwnerEntity" ? entities[id].owner : entities[id].parent;
    return IsValidEntity(carrier) || (carrier>0 && carrier<=MaxClients) ? carrier : -1;
}
int GetEntProp(int id,PropType,const char* name) {
    if(string(name)=="m_iHealth")return entities[id].health;
    if(string(name)=="m_lifeState")return entities[id].life;
    return entities[id].hammer;
}
int EntIndexToEntRef(int id) { assert(IsValidEntity(id)); return id+entities[id].generation*1000; }
int EntRefToEntIndex(int ref) {
    int id=ref%1000;
    return IsValidEntity(id) && ref==EntIndexToEntRef(id) ? id : -1;
}
void GetEntPropString(int id,PropType,const char*,char* out,size_t size) { std::snprintf(out,size,"%s",entities[id].model.c_str()); }
bool AcceptEntityInput(int id,const char* input) { assert(string(input)=="Kill"); if(!IsValidEntity(id))return false; entities[id].valid=false; return true; }
float GetGameTime() { if(pickupBetweenCountAndDelete){entities[14].owner=1; pickupBetweenCountAndDelete=false;} return now; }
int RoundToCeil(float n) { return std::ceil(n); }
void TrimString(char* s) {
    string v=s;
    auto first=v.find_first_not_of(" \t\r\n");
    v=first==string::npos ? "" : v.substr(first,v.find_last_not_of(" \t\r\n")-first+1);
    std::strcpy(s,v.c_str());
}
int ExplodeString(const char* in,const char* delim,char out[][64],int max,size_t size) {
    string v=in; size_t p=0; int n=0;
    while(n<max) { auto end=v.find(delim,p); auto part=v.substr(p,end==string::npos?end:end-p); std::snprintf(out[n++],size,"%s",part.c_str()); if(end==string::npos)break; p=end+1; }
    return n;
}
int BreakString(const char* in,char* key,size_t size) {
    string v=in; auto end=v.find_first_of(" \t");
    std::snprintf(key,size,"%s",v.substr(0,end).c_str());
    if(end==string::npos)return -1;
    auto next=v.find_first_not_of(" \t",end); return next==string::npos ? -1 : next;
}
Handle CreateTimer(float seconds,Action(*)(Handle),int,int flags) { assert(seconds==1 && flags==(TIMER_REPEAT|TIMER_FLAG_NO_MAPCHANGE)); return new MockTimer; }
struct MockFile {
    std::fstream f;
    explicit MockFile(const char* path,const char* access) { f.open(path,string(access)=="r"?std::ios::in|std::ios::binary:std::ios::out|std::ios::binary|std::ios::trunc); }
    bool ReadLine(char* out,size_t size) {
        size_t n=0; char c;
        while(n+1<size && f.get(c)) { out[n++]=c; if(c=='\n')break; }
        out[n]=0; return n>0;
    }
    bool WriteString(const char* s,bool nul) { assert(!nul); f.write(s,std::strlen(s)); return f.good(); }
};
using File=MockFile*;
File OpenFile(const char* path,const char* mode) { auto f=new MockFile(path,mode); if(f->f.is_open())return f; delete f; return nullptr; }
bool FileExists(const char* path) { return std::filesystem::exists(path); }
bool DeleteFile(const char* path) { return std::filesystem::remove(path); }
void LogBrokenModel(const char*) {}
bool IsModelPrecached(const char*) { return modelPrecached; }
int PrecacheModel(const char*,bool preload=false) { assert(!preload); precacheCalls++; return 1; }
void KirinSpawn_GetModelSpawnPosition(int,float out[3]) { spawnOrder.push_back("position"); out[0]=10;out[1]=20;out[2]=30; }
int CreateEntityByName(const char* cls) { assert(string(cls)=="infected"); createCalls++; spawnOrder.push_back("create"); if(createFails)return -1; entities[90]=Entity{}; entities[90].valid=true; entities[90].cls=cls; return 90; }
void SetEntityModel(int id,const char* model) { assert((IsValidEntity(id) && entities[id].origin==std::array<float,3>({0,0,0}))); entities[id].model=model; spawnOrder.push_back("model"); }
void TeleportEntity(int id,const float* pos,const float*,const float*) { assert(IsValidEntity(id)); std::copy(pos,pos+3,entities[id].origin.begin()); spawnOrder.push_back("origin"); }
void SetEntProp(int id,PropType type,const char* name,int value) { assert(type==Prop_Send && string(name)=="m_nSequence" && value==0); entities[id].sequence=value; spawnOrder.push_back("sequence"); }
bool DispatchSpawn(int id) {
    assert((entities[id].model.empty() && entities[id].origin==std::array<float,3>({0,0,0})));
    spawnOrder.push_back("spawn"); return true;
}
void ActivateEntity(int id) { assert(IsValidEntity(id)); activateCalls++; spawnOrder.push_back("activate"); }
'''

CASES = r'''
void addFallenLoot(int id) {
    entities[100]=Entity{}; entities[100].valid=true; entities[100].cls="infected";
    entities[100].model="models/infected/common_male_fallen_survivor.mdl";
    entities[id].valid=true; entities[id].parent=100;
    KirinLooseCleanup_TrackItemFrame(EntIndexToEntRef(id));
    entities[id].parent=-1; entities[100].valid=false;
}
void reset(int items=0) {
    if(g_hKirinLooseCleanupTimer)delete g_hKirinLooseCleanupTimer;
    g_hKirinLooseCleanupTimer=nullptr;
    entities={}; chat.clear(); privateChat.clear(); server.clear();
    g_bKirinFallenLootEnabled=true; enabled.BoolValue=true; threshold.IntValue=10; delay.FloatValue=30;
    g_bKirinLooseCleanupPending=false; g_fKirinLooseCleanupAt=0; now=100;
    mode.value="*"; currentMode.value="coop"; pickupBetweenCountAndDelete=false;
    KirinLooseCleanup_ResetLootTracking(); spawnOrder.clear();
    modelPrecached=true; createFails=false;
    createCalls=0; activateCalls=0; precacheCalls=0;
    for(int i=0;i<items;i++)entities[5+i].valid=true;
}
void tick(float t) { now=t; KirinLooseCleanup_Timer(nullptr); }
int main(int argc,char** argv) {
    assert(argc==2);
    reset(9); tick(100); assert(!g_bKirinLooseCleanupPending && chat.empty() && KirinLooseCleanup_CountItems()==9);
    addFallenLoot(14); tick(101); assert(g_bKirinLooseCleanupPending && g_fKirinLooseCleanupAt==131 && chat.size()==1 && privateChat.empty());
    tick(130); assert(KirinLooseCleanup_CountItems()==10 && chat.size()==1);
    tick(131); assert(KirinLooseCleanup_CountItems()==0 && chat.size()==2 && chat.back().find("10")!=string::npos && server.size()==1 && server.back().find("10")!=string::npos);
    tick(132); assert(chat.size()==2 && chat.back().find("Fallen")==string::npos);
    std::cout<<"PASS threshold, deadline and restored single-total chat notices\n";

    reset(10); tick(100); entities[14].owner=1; tick(110);
    assert(!g_bKirinLooseCleanupPending && KirinLooseCleanup_CountItems()==9 && chat.size()==2);
    entities[14].owner=-1; tick(120); assert(g_fKirinLooseCleanupAt==150); tick(149); assert(KirinLooseCleanup_CountItems()==10); tick(150); assert(KirinLooseCleanup_CountItems()==0);
    std::cout<<"PASS pickup cancels countdown and fresh threshold restarts it\n";

    reset(10); tick(100); pickupBetweenCountAndDelete=true; tick(130);
    assert(entities[14].valid && entities[14].owner==1 && server.back().find("9")!=string::npos && chat.size()==2 && chat.back().find("9")!=string::npos);
    std::cout<<"PASS deletion rechecks inventory after counting\n";

    reset(10); delay.FloatValue=0; tick(100); assert(KirinLooseCleanup_CountItems()==0 && chat.size()==2);
    reset(10); tick(100); enabled.BoolValue=false; assert(KirinLooseCleanup_Timer(nullptr)==Plugin_Stop && !g_bKirinLooseCleanupPending && KirinLooseCleanup_CountItems()==10);
    reset(10); tick(100); g_bKirinFallenLootEnabled=false; assert(KirinLooseCleanup_Timer(nullptr)==Plugin_Stop && !g_bKirinLooseCleanupPending);
    std::cout<<"PASS immediate delay and auto/mode disable\n";

    reset(9); tick(100); assert(!g_bKirinLooseCleanupPending && KirinLooseCleanup_CountItems()==9 && chat.empty());
    addFallenLoot(14); tick(101); assert(g_bKirinLooseCleanupPending && g_fKirinLooseCleanupAt==131);
    entities[25].valid=true; entities[25].hammer=1;
    entities[26].valid=true; entities[26].cls="weapon_rifle_spawn";
    entities[27].valid=true; entities[27].cls="weapon_pipe_bomb_projectile";
    entities[30].valid=true; entities[30].cls="infected"; entities[30].model="models/infected/common_male_fallen_survivor.mdl";
    entities[30].origin={950,425,72}; entities[30].health=250;
    entities[28].valid=true; entities[28].parent=30;
    addFallenLoot(29); entities[29].owner=1;
    tick(131);
    for(int id=5;id<=14;id++)assert(!entities[id].valid);
    for(int id=25;id<=30;id++)assert(entities[id].valid);
    assert((entities[30].origin==std::array<float,3>({950,425,72})) && entities[30].health==250);
    assert(spawnOrder.empty() && createCalls==0 && activateCalls==0);
    assert(chat.size()==2 && chat.back().find("10")!=string::npos && chat.back().find("Fallen")==string::npos && privateChat.empty() && server.size()==1 && server.back().find("10")!=string::npos && server.back().find("Fallen")==string::npos);
    std::cout<<"PASS nine extra items plus one Fallen loot trigger cleanup; original map items, NPCs and inventory survive\n";

    reset();
    entities[30].valid=true; entities[30].cls="infected"; entities[30].model="models/infected/common_male_fallen_survivor.mdl";
    entities[31].valid=true; entities[31].cls="prop_dynamic";
    entities[5].valid=true; entities[5].parent=30;
    assert(!Admin_CanCleanLooseItem(5) && Admin_CanCleanLooseItem(5,true));
    entities[5].parent=-1; assert(Admin_CanCleanLooseItem(5));
    entities[5].owner=30; entities[5].parent=1; assert(!Admin_CanCleanLooseItem(5,true));
    entities[5].owner=-1; entities[5].parent=31; assert(!Admin_CanCleanLooseItem(5,true));
    entities[5].parent=-1; entities[5].generation++; entities[5].hammer=100; assert(!Admin_CanCleanLooseItem(5,true));
    entities[5].hammer=0; entities[5].cls="weapon_rifle_spawn"; assert(!Admin_CanCleanLooseItem(5));
    entities[5].cls="molotov_projectile"; assert(!Admin_CanCleanLooseItem(5));
    entities[5].cls="weapon_pipe_bomb_projectile"; assert(!Admin_CanCleanLooseItem(5));
    entities[5].cls="weapon_first_aid_kit"; entities[5].dataParent=false; entities[5].parent=1; assert(!Admin_CanCleanLooseItem(5));
    entities[5].parent=-1; entities[5].owner=1; entities[5].dataOwner=true; assert(!Admin_CanCleanLooseItem(5)); entities[5].owner=-1;
    entities[5].parent=30; entities[30].valid=false; assert(Admin_CanCleanLooseItem(5));
    std::cout<<"PASS detached loot, carried loot, both owner/parent handles, map items and projectiles\n";

    reset(); entities[30].valid=true; entities[30].cls="infected"; entities[30].model="models/infected/common_male_fallen_survivor.mdl";
    entities[5].valid=true; entities[5].owner=30; entities[5].parent=30; entities[5].hammer=42;
    KirinLooseCleanup_TrackItemFrame(EntIndexToEntRef(5));
    assert(KirinLooseCleanup_IsTrackedFallenLoot(5) && !Admin_CanAutoCleanLooseItem(5));
    entities[30].health=0; assert(Admin_CanAutoCleanLooseItem(5));
    entities[30].health=100; entities[30].life=1; assert(Admin_CanCleanLooseItem(5));
    entities[30].dataLife=false; assert(Admin_CanCleanLooseItem(5));
    entities[30].hasHealth=false; entities[30].hasLife=false; assert(!Admin_CanCleanLooseItem(5));
    entities[30].valid=false; assert(Admin_CanAutoCleanLooseItem(5));
    entities[5].owner=1; assert(!Admin_CanAutoCleanLooseItem(5));
    entities[5].owner=-1; entities[5].parent=-1; assert(Admin_CanAutoCleanLooseItem(5));
    int stale=EntIndexToEntRef(5); entities[5].generation++;
    assert(!KirinLooseCleanup_IsTrackedFallenLoot(5) && !Admin_CanCleanLooseItem(5));
    entities[5].hammer=0; assert(Admin_CanCleanLooseItem(5) && Admin_CanAutoCleanLooseItem(5));
    KirinLooseCleanup_TrackItemFrame(stale); assert(!KirinLooseCleanup_IsTrackedFallenLoot(5));
    KirinLooseCleanup_ResetLootTracking(); assert(g_iKirinFallenLootRefs[5]==INVALID_ENT_REFERENCE);
    std::cout<<"PASS dead carrier, persistent loot identity, held loot, stale reference and reused map slot\n";

    reset(9); entities[30].valid=true; entities[30].cls="infected"; entities[30].model="models/infected/common_male_fallen_survivor_l4d1.mdl";
    entities[14].valid=true; entities[14].parent=30; entities[30].health=0;
    tick(100); assert(g_bKirinLooseCleanupPending); tick(130);
    assert(!entities[14].valid && entities[30].valid && chat.size()==2 && server.back().find("10")!=string::npos);
    std::cout<<"PASS dead-attached L4D1 Fallen loot triggers threshold and is cleaned without killing carrier\n";

    reset(); SpawnInfectedByModel(1,"common_male_fallen_survivor");
    assert(activateCalls==0 && precacheCalls==0 && spawnOrder==std::vector<string>({"create","spawn","model","position","origin","sequence"}));
    assert((entities[90].origin==std::array<float,3>({10,20,30})) && entities[90].sequence==0);
    assert(entities[90].model=="models/infected/common_male_fallen_survivor.mdl");
    reset(); modelPrecached=false; SpawnInfectedByModel(1,"common_male_fallen_survivor"); assert(precacheCalls==1 && activateCalls==0);
    reset(); createFails=true; SpawnInfectedByModel(1,"common_male_fallen_survivor"); assert(spawnOrder==std::vector<string>({"create"}) && precacheCalls==0);
    std::cout<<"PASS original menu spawn sequence, selected position, model and creation-failure behavior\n";

    reset(10); tick(100); enabled.BoolValue=false; entities[20].valid=true; entities[20].owner=1; entities[21].valid=true; entities[21].hammer=1; entities[22].valid=true;
    Admin_ClearLooseDroppedItems(1); assert(KirinLooseCleanup_CountItems()==0 && entities[20].valid && entities[21].valid && !entities[22].valid && !g_bKirinLooseCleanupPending && privateChat.size()==1 && privateChat.back().find("Fallen")==string::npos && privateChat.back().find("11")!=string::npos);
    std::cout<<"PASS manual cleanup remains available with auto OFF\n";

    reset(10); tick(100); now=110; delay.FloatValue=60; KirinLooseCleanup_Changed(&delay,"30","60");
    assert(!g_bKirinLooseCleanupPending); tick(111); assert(g_fKirinLooseCleanupAt==171);
    KirinFallenLoot_OnMapStart(); assert(!g_bKirinLooseCleanupPending && g_bKirinFallenLootEnabled);
    for(const char* name:{"coop","realism","versus","teamversus","survival","scavenge","teamscavenge","mutation19","custom_mutation"}) {
        currentMode.value=name; KirinFallenLoot_RefreshMode(); assert(g_bKirinFallenLootEnabled && g_hKirinLooseCleanupTimer);
    }
    mode.value="off"; KirinFallenLoot_RefreshMode(); assert(!g_bKirinFallenLootEnabled && !g_hKirinLooseCleanupTimer);
    mode.value="coop,survival"; currentMode.value="coop"; KirinFallenLoot_RefreshMode(); assert(g_bKirinFallenLootEnabled);
    currentMode.value="versus"; KirinFallenLoot_RefreshMode(); assert(!g_bKirinFallenLootEnabled);
    std::cout<<"PASS config/map reset, all mode names and optional explicit filter\n";

    string cfg=string(argv[1])+"/legacy.cfg";
    string contents="// kirin_loose_cleanup_count 99\nkirin_fallen_loot_modes \"survival\"\nkirin_loose_cleanup_minutes \"5\"\n";
    {std::ofstream f(cfg); f<<contents;}
    assert(KirinMenuConfig_NeedsCleanupUpgrade(cfg.c_str()));
    assert(KirinMenuConfig_BackupLegacy(cfg.c_str()));
    {std::ifstream f(cfg+".pre-item-count.bak"); string saved((std::istreambuf_iterator<char>(f)),{}); assert(saved==contents);}
    {std::ofstream f(cfg); f<<"kirin_loose_cleanup_count \"25\"\nkirin_loose_cleanup_delay \"60\"\n// kirin_loose_cleanup_minutes \"5\"\n";}
    assert(!KirinMenuConfig_NeedsCleanupUpgrade(cfg.c_str()));
    {std::ofstream f(cfg); f<<"kirin_loose_cleanup_count \"25\"\n";}
    assert(KirinMenuConfig_NeedsCleanupUpgrade(cfg.c_str()));
    std::cout<<"PASS legacy/new/partial schema detection and exact config backup\n";
}
'''

bodies = [adapt(extract(name)) for name in FUNCTIONS]
prototypes = []
for body in bodies:
    prototype = body.split('\n{', 1)[0]
    prototypes.append(prototype + ';')
    if 'bool includeFallenCarried = false' in body:
        bodies[bodies.index(body)] = body.replace('bool includeFallenCarried = false', 'bool includeFallenCarried')

with tempfile.TemporaryDirectory(prefix='kirin-cleanup-test-') as temp:
    cpp = Path(temp) / 'test.cpp'
    executable = Path(temp) / 'test'
    cpp.write_text(HOST + '\n'.join(prototypes) + '\n' + '\n\n'.join(bodies) + CASES)
    subprocess.run(['g++', '-std=c++17', '-O1', '-Wall', '-Wextra', '-Wno-unused-parameter', str(cpp), '-o', str(executable)], check=True)
    subprocess.run([str(executable), temp], check=True)
