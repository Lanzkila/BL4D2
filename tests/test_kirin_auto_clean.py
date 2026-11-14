"""Manual cleanup regression; the automatic scheduler was removed in v0.40.12.18.

Runs the production SourcePawn bodies against a simulated entity host. The
historical filename test_kirin_auto_clean.py is retained for existing runners.
"""
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SINGLE = ROOT / 'Sourcemod/Scripting/Kirin Menu 2.0.sp'
SOURCE = (SINGLE if SINGLE.exists() else ROOT / 'sourcemod/scripting/include/kirin_menu/logic_admin_infected.inc').read_text()
FUNCTIONS = ['KirinLooseCleanup_ResetLootTracking', 'KirinLooseCleanup_RememberFallenLoot',
             'KirinLooseCleanup_IsTrackedFallenLoot', 'KirinLooseCleanup_TrackItemFrame',
             'Admin_IsLooseItemClass', 'Admin_GetLooseItemParent', 'Admin_GetLooseItemCarrier',
             'Admin_IsFallenCarrier', 'Admin_IsDeadFallenCarrier', 'Admin_IsOriginalMapItem',
             'Admin_CanCleanLooseItem', 'Admin_ClearLooseDroppedItems']

def extract(name):
    match = re.search(r'(?m)^(?:public )?\w+ ' + name + r'\([^\n]*\)\s*\{', SOURCE, re.M)
    assert match, name
    end = SOURCE.index('\n}', match.end()) + 2
    body = SOURCE[match.start():end]
    body = re.sub(r'^public ', '', body)
    body = body.replace('const char[] ', 'const char* ')
    return body

HOST = r'''
#include <array>
#include <cassert>
#include <cstring>
#include <cstdio>
#include <string>
using std::string;
using any=int;
constexpr int MaxClients=4,KIRIN_LOOSE_ENTITY_LIMIT=8192,INVALID_ENT_REFERENCE=-1,PLATFORM_MAX_PATH=512;
enum PropType{Prop_Data,Prop_Send};
struct Entity{bool valid=false;string cls="weapon_first_aid_kit",model="";int parent=-1,owner=-1,hammer=0,health=100,life=0,generation=1;};
std::array<Entity,128> entities;
int g_iKirinFallenLootRefs[KIRIN_LOOSE_ENTITY_LIMIT],messages=0;
bool IsValidEntity(int e){return e>0&&e<128&&entities[e].valid;}
bool IsClientInGame(int e){return e>0&&e<=MaxClients;}
int GetMaxEntities(){return entities.size();}
void GetEntityClassname(int e,char* out,int n){std::snprintf(out,n,"%s",entities[e].cls.c_str());}
bool HasEntProp(int e,PropType,const char*){return IsValidEntity(e);}
int GetEntPropEnt(int e,PropType,const char* key){int id=string(key)=="m_hOwnerEntity"?entities[e].owner:entities[e].parent;return (id>0&&id<=MaxClients)||IsValidEntity(id)?id:-1;}
int GetEntProp(int e,PropType,const char* key){return string(key)=="m_iHealth"?entities[e].health:string(key)=="m_lifeState"?entities[e].life:entities[e].hammer;}
void GetEntPropString(int e,PropType,const char*,char* out,int n){std::snprintf(out,n,"%s",entities[e].model.c_str());}
bool StrEqual(const char* a,const char* b,bool=true){return string(a)==b;}
int StrContains(const char* a,const char* b,bool=true){auto p=string(a).find(b);return p==string::npos?-1:int(p);}
int EntIndexToEntRef(int e){return e+1000*entities[e].generation;}
int EntRefToEntIndex(int r){int e=r%1000;return e>MaxClients&&IsValidEntity(e)&&EntIndexToEntRef(e)==r?e:-1;}
bool AcceptEntityInput(int e,const char* input){assert(string(input)=="Kill");bool ok=IsValidEntity(e);entities[e].valid=false;return ok;}
void CPrintToChat(int,const char*,...){messages++;}
'''
CASES = r'''
void reset(){entities={};messages=0;KirinLooseCleanup_ResetLootTracking();}
void fallen(int id){entities[id].valid=true;entities[id].cls="infected";entities[id].model="models/infected/common_male_fallen_survivor.mdl";}
int main(){
 reset();for(int i=5;i<=14;i++)entities[i].valid=true;
 entities[5].hammer=1;entities[6].owner=1;entities[7].parent=1;fallen(8);entities[9].parent=8;
 entities[11].cls="weapon_rifle_spawn";entities[12].cls="weapon_pipe_bomb_projectile";
 entities[13].cls="weapon_gascan";entities[14].cls="prop_dynamic";
 Admin_ClearLooseDroppedItems(1);
 for(int e:{5,6,7,8,11,12,14})assert(entities[e].valid);
 for(int e:{9,10,13})assert(!entities[e].valid);
 assert(messages==1);
 reset();entities[5].valid=true;Admin_ClearLooseDroppedItems(0);assert(entities[5].valid&&messages==0);
 reset();fallen(30);entities[5].valid=true;entities[5].parent=30;
 assert(!Admin_CanCleanLooseItem(5));assert(Admin_CanCleanLooseItem(5,true));
 entities[30].health=0;assert(Admin_CanCleanLooseItem(5));
 KirinLooseCleanup_TrackItemFrame(EntIndexToEntRef(5));entities[5].parent=-1;entities[30].valid=false;entities[5].hammer=42;
 assert(Admin_CanCleanLooseItem(5));entities[5].generation++;assert(!Admin_CanCleanLooseItem(5));
 entities[5].hammer=0;fallen(30);entities[5].owner=30;entities[5].parent=1;assert(!Admin_CanCleanLooseItem(5,true));
 std::puts("PASS manual deletion, map/inventory/projectile/NPC protection, Fallen loot and reference reuse");
}
'''

class ManualCleanupTests(unittest.TestCase):
    def _cleanup_is_temporarily_disabled(self):
        return '// SEMENTARA DIMATIKAN: semua tracking, hook dan logic Clear Loose Dropped Items.' in SOURCE

    def _assert_disabled_wiring_is_commented(self):
        menu_source = (ROOT / 'sourcemod/scripting/include/kirin_menu/menus_admin_infected.inc').read_text()
        hook_source = (ROOT / 'sourcemod/scripting/include/kirin_menu/logic_safezone_world_display.inc').read_text()
        self.assertRegex(menu_source, r'(?m)^\s*//\s*menu\.AddItem\("cleanup_loose_items", "Clear Loose Dropped Items"\);')
        self.assertRegex(menu_source, r'(?m)^\s*//\s*else if \(StrEqual\(info, "cleanup_loose_items"\)\)')
        self.assertRegex(hook_source, r'(?m)^\s*//\s*KirinLooseCleanup_OnEntityCreated\(entity, classname\);')
        for name in FUNCTIONS:
            self.assertNotRegex(SOURCE, r'(?m)^(?:public )?\w+ '+re.escape(name)+r'\(', msg=name)

    def test_automatic_scheduler_is_absent(self):
        for name in ('KirinLooseCleanup_Timer', 'KirinLooseCleanup_RefreshTimer', 'Admin_CanAutoCleanLooseItem'):
            self.assertNotRegex(SOURCE, r'(?m)^(?:public )?\w+ '+name+r'\(', msg=name)
        if self._cleanup_is_temporarily_disabled():
            self._assert_disabled_wiring_is_commented()
        else:
            self.assertIn('void Admin_ClearLooseDroppedItems(int client)', SOURCE)

    def test_manual_entity_protection(self):
        if self._cleanup_is_temporarily_disabled():
            self._assert_disabled_wiring_is_commented()
            self.skipTest('Clear Loose Dropped Items is intentionally disabled with // comments')
        prototypes, bodies = [], []
        for name in FUNCTIONS:
            body = extract(name)
            header, implementation = body.split('{', 1)
            prototypes.append(header.strip()+';')
            header = header.replace('bool includeFallenCarried = false', 'bool includeFallenCarried')
            bodies.append(header+'{'+implementation)
        with tempfile.TemporaryDirectory(prefix='kirin-manual-') as temp:
            path=Path(temp)/'test.cpp';exe=Path(temp)/'test'
            path.write_text(HOST+'\n'+'\n'.join(prototypes)+'\n'+'\n'.join(bodies)+CASES)
            subprocess.run(['g++','-std=c++17','-O1',str(path),'-o',str(exe)],check=True)
            subprocess.run([str(exe)],check=True)

if __name__=='__main__':unittest.main()
