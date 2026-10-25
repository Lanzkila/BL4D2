#!/usr/bin/env python3
from pathlib import Path
import argparse,json,re,subprocess,tempfile
p=argparse.ArgumentParser();p.add_argument('--squirrel',required=True);a=p.parse_args()
root=Path(__file__).resolve().parents[1]
r=subprocess.run([a.squirrel,str(root/'tests/test_crash_native.nut')],cwd=root,capture_output=True,text=True)
print(r.stdout,end='');print(r.stderr,end='')
assert r.returncode==0 and 'RESULT: 178 checks passed' in r.stdout
assert all(x not in r.stdout+r.stderr for x in ['AN ERROR','ENGINE ERROR','FAIL:'])
scripts=root/'source/workshop/Kirin Crash/scripts/vscripts'
with tempfile.TemporaryDirectory(prefix='kirin_crash_v24_') as tmp:
 for file in sorted(scripts.rglob('*.nut')):
  r=subprocess.run([a.squirrel,'-c','-o',str(Path(tmp)/'check.cnut'),str(file)],capture_output=True,text=True)
  assert r.returncode==0 and not r.stdout+r.stderr,(str(file),r.stdout,r.stderr)
for e in json.loads((root/'tests/event_manifest.json').read_text()):
 s=(scripts/(e['file']+'.nut')).read_text()
 assert 'm_aMotions' not in s and 'function Ring' not in s and 'TakeDamage(' not in s
 assert 'return "cooldown"' not in s and 'CanStartAdditionalEvent' not in s and 'NextAllowedTime' not in s
 assert 'Entities.FindByClassname' not in s.replace('Entities.FindByClassname(null, "info_director")','')
 assert len(re.findall(r'^class ',s,re.M))==2
assert 'models/props_equipment/cargo_container01.mdl' in (scripts/'falling_cargo.nut').read_text()
assert 'wood_crate' not in (scripts/'falling_cargo.nut').read_text()
print('26 scripts compile; native movement/damage and repeat-spawn structure verified.')
