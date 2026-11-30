"""Independent validation of ANF64-native state evolution; not a runtime backend.
Checks full emitted Q30 vectors against the analytic Fourier orthogonality identity.
No Python quantum state is fed to the executable.
"""
from __future__ import annotations
import hashlib
import math
import pathlib
import random
import struct
import subprocess
import time
import json

BASE=pathlib.Path(__file__).resolve().parents[1]
BUILD=BASE/'build/r4_6_1'
EXE=BUILD/'fine_iqft.x86_64'
BRIDGE=BUILD/'iqft_bridge.x86_64'
ARITH=BASE/'build/r4_5/resonance.x86_64'
Q=1<<30

def fnv(data):
    h=14695981039346656037
    for ch in data:
        h=((h^ch)*1099511628211)&((1<<64)-1)
    return h

def run(exe,data,timeout=30):
    return subprocess.run([str(exe)],input=data,capture_output=True,timeout=timeout)

def rec(b,n,y):
    assert len(b)==120, ('bad_length',len(b),n,y)
    u=struct.unpack('<9Q2q4Q',b)
    assert u[0]==55270669003849 and u[1]==1
    assert u[2]==n and u[3]==y and u[4]==y,('wrong_sample',n,y,u[:5])
    assert u[5:9]==(n,n,n*(n-1)//2,n//2),('gate_count',n,y,u[5:9])
    assert u[-1]==fnv(b[:112]),('record_hash',n,y)
    assert abs(u[11]/(Q*Q)-1)<0.00008,('peak_probability',n,y,u[11]/(Q*Q))
    assert abs(u[12]/(Q*Q)-1)<0.00008,('total_norm',n,y,u[12]/(Q*Q))
    return u

rng=random.Random(20261113046)
small=[]
max_single_error=0
for n in range(1,13):
    ys=sorted(set([0,1,(1<<n)//2,(1<<n)-1]+[rng.randrange(1<<n) for _ in range(7)]))
    for y in ys:
        mode=f'IQFTS {n} {y}\n'.encode()
        p=run(EXE,mode)
        assert p.returncode==0 and len(p.stdout)==16*(1<<n),(n,y,p.returncode,len(p.stdout),p.stderr[:100])
        state=struct.unpack('<'+'q'*(2*(1<<n)),p.stdout)
        errors=[]
        for i in range(1<<n):
            rr,ii=state[2*i:2*i+2]
            er=abs(rr-(Q if i==y else 0))
            ei=abs(ii)
            errors.append(max(er,ei))
        m=max(errors)
        max_single_error=max(max_single_error,m)
        assert m/Q < 0.00008, ('full_state_error',n,y,m,m/Q)
        r=run(EXE,f'IQFT {n} {y}\n'.encode())
        assert r.returncode==0,(n,y,r.stderr)
        x=rec(r.stdout,n,y)
        assert x[13]==fnv(p.stdout),(n,y,'state_hash_not_matching')
        small.append((n,y,m,x[13]))
    print('PASS small width',n,'full state comparisons',len(ys),flush=True)

large=[]
for n in range(13,21):
    ys=sorted(set([0,1,1<<(n-1),(1<<n)-1]+[rng.randrange(1<<n) for _ in range(4)]))
    for y in ys:
        t=time.monotonic()
        p=run(EXE,f'IQFT {n} {y}\n'.encode(),timeout=35)
        assert p.returncode==0,(n,y,p.returncode,p.stderr)
        x=rec(p.stdout,n,y)
        large.append({'n':n,'y':y,'max_prob':x[11]/(Q*Q),'norm':x[12]/(Q*Q), 'elapsed_s':time.monotonic()-t, 'state_fnv':x[13]})
    print('PASS wide width',n,'cases',len(ys),flush=True)

period=[]
for r in (4,8,16,32,64,128,256):
    n=20
    y=(1<<n)//r
    p=run(EXE,f'IQFT {n} {y}\n'.encode(),timeout=35)
    assert p.returncode==0
    rec(p.stdout,n,y)
    b=run(BRIDGE,p.stdout)
    assert b.returncode==0,(r,b.returncode,b.stderr)
    assert len(b.stdout)==64
    z=struct.unpack('<8Q',b.stdout)
    assert z[0]==58481672607809 and z[1]==(1|(3<<8)|(n<<16))
    assert z[3]==y and z[4]==r and z[5]==1 and z[6]==r,(r,z)
    assert z[7]==fnv(b.stdout[:56])
    original=run(ARITH,f'RESONANCE 1 20 {y} 1048576\n'.encode())
    assert original.returncode==0
    a=struct.unpack('<8Q',original.stdout)
    assert z[3:7]==a[3:7],('native_CF_disagrees',r,z,a)
    period.append({'r':r,'measured_index':z[3],'period_candidate':z[4], 'CF_numerator':z[5], 'CF_denominator':z[6]})
print('PASS full 20-qubit IQFT -> native binary bridge -> ANF64 continued fractions',len(period),flush=True)

refused=[]
for bad in [b'',b'IQFT\n',b'IQFT 0 0\n',b'IQFT 21 0\n',b'IQFT 20 1048576\n',b'IQFT -1 0\n',b'IQFT 3 -1\n',b'IQFT 4 2 extra\n',b'IQFT 2 4\n',b'OTHER 3 0\n',b'IQFTS 13 1\n']:
    p=run(EXE,bad)
    assert p.returncode!=0 and len(p.stdout)==0,('invalid_accepted',bad,p.returncode,len(p.stdout))
    refused.append(bad.decode(errors='replace').strip())

valid=run(EXE,b'IQFT 8 57\n').stdout
assert len(valid)==120
mutations=[]
# All altered test packets have a matching recomputed FNV, so rejection is semantic.
for off,badvalue in [(0,1),(8,5),(16,21),(24,256),(32,55),(40,2),(48,2),(56,3),(64,0),(88,0),(96,0),(96,(1<<63)-1)]:
    b=bytearray(valid)
    struct.pack_into('<Q',b,off,badvalue)
    struct.pack_into('<Q',b,112,fnv(b[:112]))
    p=run(BRIDGE,bytes(b))
    assert p.returncode!=0 and len(p.stdout)==0,('bridge_bad_accepted',off,badvalue,p.returncode,p.stdout)
    mutations.append((off,badvalue))
for bad in (b'', valid[:50],valid+b'EXTRA',valid[:112]+b'\0'*8):
    p=run(BRIDGE,bad)
    assert p.returncode!=0 and len(p.stdout)==0,('bridge_malformed_accepted',len(bad))
print('PASS native invalid inputs and semantic packet rejects',len(refused),len(mutations)+4,flush=True)

report={'engine':'ANF64 20-qubit Q30 dense inverse QFT', 'source_to_compiled_binary':'native',
 'small_full_state_cases':len(small),'large_index_cases':len(large),'20q_period_cases':period,
 'negative_inputs':len(refused),'negative_bridge_packets':len(mutations)+4,
 'max_q30_amplitude_error_units':max_single_error,
 'worst_wide_peak_probability_error':max(abs(x['max_prob']-1) for x in large),
 'wide_median_elapsed_s': sorted(x['elapsed_s'] for x in large)[len(large)//2],
 'tested_widths':list(range(1,21)),
 'precision_contract':'Q30 signed fixed point, measured error; NOT mathematically exact phase, no cryptographic period proof',
 'arbitrary_state_input':False,'native_binary_bridge_to_CF':True}
(BASE/'QUALIFICATION'/'FINE_IQFT_RESULT.json').write_text(json.dumps(report,indent=2)+'\n')
print('PASS ALL',len(small)+len(large),'native QFT calculations with independent oracles, sampled periods, and refusal cases')
