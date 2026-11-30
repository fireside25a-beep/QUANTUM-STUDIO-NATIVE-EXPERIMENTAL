#!/usr/bin/env python3
"""Strict parser/integration checks: all quantum trace bytes came from native QVU1.
Deliberately malformed derivatives are NEGATIVE TEST INPUTS, not simulation runs.
"""
from pathlib import Path
import subprocess,struct,json
root=Path(__file__).resolve().parents[1]/'.'
Q=Path(__file__).resolve().parent
exe=root/'build/r4_5/qvu_trace.x86_64'
res=root/'build/r4_5/resonance.x86_64'
trace=(Q/'QVU_PHASE_FRESH_NATIVE_TRACE.log').read_text()
assert trace.count('QVU_MEASURE ')==2 and 'QVU_FINAL qubits=2' in trace

def run(text):return subprocess.run([str(exe)],input=text.encode(),capture_output=True,timeout=5)
valid=run('PHASE 2 32\n'+trace)
assert valid.returncode==0 and len(valid.stdout)==64
n=struct.unpack('<8Q',valid.stdout)
assert n[1]==131329 and n[3]==1 and (n[4],n[5],n[6])==(4,1,4)
direct=subprocess.run([str(res)],input=b'RESONANCE 1 2 1 32\n',capture_output=True,timeout=5)
assert direct.returncode==0 and direct.stdout==valid.stdout
bad=[
 'PHASE 3 32\n'+trace,
 'PHASE 2 0\n'+trace,
 'PHASE 21 32\n'+trace,
 'PHASE 2 32\n'+trace.replace('qubit=1','qubit=0'),
 'PHASE 2 32\n'+trace.replace('cbit=1','cbit=0'),
 'PHASE 2 32\n'+trace.replace('outcome=1','outcome=2'),
 'PHASE 2 32\n'+trace.replace('source=replay','source=fiction'),
 'PHASE 2 32\n'+trace.replace('QVU_FINAL qubits=2','QVU_FINAL qubits=3'),
 'PHASE 2 32\n'+trace.replace('QVU_MEASURE step=6','QVU_REFUSED step=6'),
 'PHASE 2 32\n'+trace.replace('QVU_MEASURE step=4','INVALID step=4'),
 'PHASE 2 32\n'+trace.replace('QVU_FINAL','NOT_FINAL'),
]
for i,test in enumerate(bad):
 p=run(test)
 assert p.returncode!=0 and not p.stdout,(i,p.returncode)
result={'real_native_qvu1_trace_linked':1,'native_period_result':{'phase_y':n[3],'period_candidate':n[4],'numerator':n[5],'denominator':n[6]},'byte_identical_to_standalone_solver':True,'malformed_traces_refused':len(bad)}
(Q/'QVU_TRACE_INTEGRATION_RESULT.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
