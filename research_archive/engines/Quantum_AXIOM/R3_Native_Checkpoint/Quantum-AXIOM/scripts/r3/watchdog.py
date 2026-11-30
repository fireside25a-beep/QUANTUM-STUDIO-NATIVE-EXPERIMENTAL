#!/usr/bin/env python3
"""Session-local 200-second progress watchdog. Never changes source or claims completion."""
import argparse,hashlib,json,os,time
from pathlib import Path
root=Path(__file__).resolve().parents[2]
p=argparse.ArgumentParser();p.add_argument('--interval',type=int,default=200);p.add_argument('--once',action='store_true');a=p.parse_args()
assert a.interval>0
control=root/'.control';control.mkdir(exist_ok=True)
expected=json.loads((control/'pin.json').read_text())
def scan():
    changes=[]
    for base in ('native','tests/r3','evidence/r3','scripts/r3'):
        for f in sorted((root/base).rglob('*')):
            if f.is_file():changes.append((str(f.relative_to(root)),f.stat().st_mtime_ns,f.stat().st_size))
    digest=hashlib.sha256(json.dumps(changes).encode()).hexdigest()
    integrity=all(hashlib.sha256((root/n).read_bytes()).hexdigest()==h for n,h in expected.items())
    state=json.loads((control/'state.json').read_text())
    return digest,integrity,state
last=None
while True:
    digest,integrity,state=scan()
    record={'time_unix':time.time(),'pid':os.getpid(),'interval_seconds':a.interval,'plan_integrity':integrity,'progress_since_previous':None if last is None else digest!=last,'state':state,'action':'REVIEW_STALL' if last==digest else 'CONTINUE_ACTIVE_GATE'}
    if not integrity:record['action']='STOP_PIN_CHANGED'
    with (control/'watchdog.jsonl').open('a') as f:f.write(json.dumps(record,sort_keys=True)+'\n')
    print(json.dumps(record),flush=True)
    last=digest
    if a.once or not integrity or (control/'STOP').exists():break
    time.sleep(a.interval)
