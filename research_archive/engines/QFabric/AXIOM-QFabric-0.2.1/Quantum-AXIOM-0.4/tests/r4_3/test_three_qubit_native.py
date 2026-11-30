#!/usr/bin/env python3
"""Test-only, independent state-vector oracle for AXIOM ANF64 CCZ/CCX.

This Python verifier is NOT part of AXIOM's compiler, core or runtime. It
intentionally evolves a state dictionary instead of using native path sums.
"""
import hashlib
import json
from pathlib import Path
import random
import struct
import subprocess
import time

ROOT=Path(__file__).resolve().parents[2]
COMP=ROOT/'build/r4/axqir_path.x86_64'
EXEC=ROOT/'build/r4/exact_paths.x86_64'
MAGIC_IN=int.from_bytes(b'AXQP03\0\0', 'little')
MAGIC_OUT=int.from_bytes(b'AXQR03\0\0', 'little')
OPCODES={'H':1,'S':2,'SDG':3,'CX':4,'X':5,'Y':6,'Z':7,
         'T':8,'TDG':9,'CZ':10,'SWAP':11,'CCZ':12,'CCX':13}
ZERO=(0,0,0,0)
MASK=(1<<64)-1

def fnv(data):
    z=14695981039346656037
    for b in data:
        z=((z^b)*1099511628211)&MASK
    return z

def source(n, ops, target):
    ones=[i for i in range(n) if target>>i&1]
    t=f'AXQIR 2 PATH {n} {len(ones)}\n'
    t+=''.join(f'TARGET {i}\n' for i in ones)
    t+=''.join(f'{g} {a} {b} {c}\n' for g,a,b,c in ops)
    return (t+'END\n').encode()

def packet(n, ops, target):
    p=b''.join(struct.pack('<4Q', OPCODES[g],a,b,c) for g,a,b,c in ops)
    p+=target.to_bytes(8*((n+63)//64), 'little')
    h=(MAGIC_IN,3,n,len(ops),64+len(p),1,fnv(p),0)
    return struct.pack('<8Q',*h)+p

def plus(x,y):
    return tuple(a+b for a,b in zip(x,y))

def phase(x,e):
    out=[0,0,0,0]
    for i,v in enumerate(x):
        j=(i+e)%8
        out[j%4]+=v*(-1 if j>=4 else 1)
    return tuple(out)

def independent_full_state(ops):
    state={0:(1,0,0,0)}
    h=0
    for gate,a,b,c in ops:
        after={}
        for basis,amp in state.items():
            ba=(basis>>a)&1
            bb=(basis>>b)&1
            bc=(basis>>c)&1
            if gate=='H':
                for y in (0,1):
                    k=(basis & ~(1<<a))|(y<<a)
                    after[k]=plus(after.get(k,ZERO),phase(amp,4 if ba*y else 0))
                continue
            k=basis; e=0
            if gate=='X': k^=1<<a
            elif gate=='Y': k^=1<<a; e=6 if ba else 2
            elif gate=='Z': e=4*ba
            elif gate=='S': e=2*ba
            elif gate=='SDG': e=6*ba
            elif gate=='T': e=ba
            elif gate=='TDG': e=7*ba
            elif gate=='CX': k^=bb*0 + ba*(1<<b)
            elif gate=='CZ': e=4*ba*bb
            elif gate=='SWAP':
                if ba!=bb: k^=(1<<a)|(1<<b)
            elif gate=='CCZ': e=4*ba*bb*bc
            elif gate=='CCX':
                if ba and bb: k^=1<<c
            else: raise ValueError(f'unhandled oracle gate {gate}')
            after[k]=plus(after.get(k,ZERO),phase(amp,e))
        state={k:v for k,v in after.items() if v!=ZERO}
        if gate=='H': h+=1
    return state,h

def run(b, binary, *, timeout=10):
    return subprocess.run([str(binary)],input=b,capture_output=True,timeout=timeout)

def verify(n,ops,target):
    src=source(n,ops,target)
    compiled=run(src,COMP)
    assert (compiled.returncode,compiled.stderr)==(0,b''), (compiled.returncode,compiled.stderr,src)
    expected_packet=packet(n,ops,target)
    assert compiled.stdout==expected_packet, 'native compiler emitted noncanonical packet'
    result=run(compiled.stdout,EXEC)
    assert (result.returncode,len(result.stdout),result.stderr)==(0,96,b''), (result.returncode,result.stderr)
    words=struct.unpack('<8Q4q',result.stdout)
    state,h=independent_full_state(ops)
    assert words[:4]==(MAGIC_OUT,3,n,len(ops)), words[:4]
    assert words[4:6]==(h,1<<h), (words[4:6],h)
    assert words[7]==fnv(compiled.stdout[64:]), 'payload identity does not roundtrip'
    assert tuple(words[8:])==state.get(target,ZERO), (n,ops,target,words[8:],state.get(target,ZERO))
    return words

def refusal(src):
    p=run(src,COMP)
    assert p.returncode==65 and not p.stdout, (src,p.returncode,p.stdout)

def refuse_packet(body):
    p=run(body,EXEC)
    assert p.returncode==65 and not p.stdout, (p.returncode,p.stdout)

def main():
    t0=time.monotonic()
    rng=random.Random(0xC0C0C020261113)
    passed=0
    # Full 3-control truth tables, both phase-sensitive and basis outputs.
    for gate in ('CCZ','CCX'):
        for inp in range(8):
            pre=[('X',b,0,0) for b in range(3) if inp>>b&1]
            ops=pre+[(gate,0,1,2)]
            state,_=independent_full_state(ops)
            for target in set((0,1,3,7,inp,*state.keys())):
                verify(3,ops,target);passed+=1
    # Entangled, interfering circuits with non-Clifford T and multi-control.
    gates=list(OPCODES)
    for n in (3,4,5,6):
        for _ in range(100):
            ops=[]
            for j in range(rng.randrange(2,23)):
                gate=rng.choice(gates)
                if j==0: gate=rng.choice(('CCZ','CCX'))
                a=rng.randrange(n)
                if gate in ('CCZ','CCX'):
                    a,b,c=rng.sample(range(n),3)
                elif gate in ('CX','CZ','SWAP'):
                    b=rng.choice([k for k in range(n) if k!=a]);c=0
                else: b=c=0
                ops.append((gate,a,b,c))
            state,_=independent_full_state(ops)
            targets={0,(1<<n)-1,rng.randrange(1<<n),*list(state)[:3]}
            for target in targets:
                verify(n,ops,target);passed+=1
    # Packed qubit boundaries, sparse states with 3-qubit gates.
    for n in (63,64,65,127,128,129,512,1024,2048):
        q=(0, min(64,n-2),n-1)
        assert len(set(q))==3
        ops=[('H',q[0],0,0),('X',q[1],0,0),('X',q[2],0,0),
             ('CCZ',*q),('CCX',q[1],q[2],q[0]),('T',q[0],0,0)]
        state,_=independent_full_state(ops)
        for tar in {0,*(state.keys()),(1<<q[1])|(1<<q[2])}:
            verify(n,ops,tar);passed+=1
    # Quasi-random order on triple operand field and no hidden left-to-right assumptions.
    for permutations in ((0,1,2),(2,1,0),(1,0,2),(0,2,1)):
        a,b,c=permutations
        for g in ('CCZ','CCX'):
            ops=[('H',0,0,0),('H',1,0,0),('H',2,0,0),('T',0,0,0),(g,a,b,c)]
            for tar in range(8):verify(3,ops,tar);passed+=1
    bad_sources=[
        b'AXQIR 2 PATH 3 0\nCCZ 0 0 2\nEND\n',
        b'AXQIR 2 PATH 3 0\nCCX 0 1 1\nEND\n',
        b'AXQIR 2 PATH 3 0\nCCZ 0 1 3\nEND\n',
        b'AXQIR 2 PATH 3 0\nCCX 3 1 2\nEND\n',
        b'AXQIR 2 PATH 3 0\nCCX 0 1 2\nCCZ 0 2 2\nEND\n',
        b'AXQIR 2 PATH 2 0\nCCZ 0 1 2\nEND\n',
        b'AXQIR 2 PATH 3 0\nCCX 0 1\nEND\n',
        b'AXQIR 2 PATH 3 0\nCCY 0 1 2\nEND\n',
    ]
    for src in bad_sources:refusal(src)
    bad_packet_cases=0
    for opcode in (12,13):
        for n,a,b,c in ((3,0,1,1),(3,0,0,2),(3,0,1,3),
                        (2,0,1,2),(3,4,1,2),(3,0,3,2)):
            p=struct.pack('<4Q',opcode,a,b,c)+struct.pack('<Q',0)
            body=struct.pack('<8Q',MAGIC_IN,3,n,1,64+len(p),1,fnv(p),0)+p
            refuse_packet(body);bad_packet_cases+=1
    # Legacy opcodes must still refuse a nonzero now-reserved 4th field.
    for opcode in range(1,12):
        p=struct.pack('<4Q',opcode,0,1 if opcode in (4,10,11) else 0,2)+struct.pack('<Q',0)
        body=struct.pack('<8Q',MAGIC_IN,3,3,1,64+len(p),1,fnv(p),0)+p
        refuse_packet(body);bad_packet_cases+=1
    report={'status':'PASS','source_to_native_to_exact_oracle_cases':passed,
            'invalid_sources_refused':len(bad_sources),
            'semantic_invalid_correct_checksum_packets_refused':bad_packet_cases,
            'gates':['CCZ','CCX'],
            'tested_max_width':2048,
            'oracle':'independent exact full-state polynomial dictionary',
            'mode':'native ANF64 path compiler+executor; test-only Python verifier',
            'compiler_sha256':hashlib.sha256(COMP.read_bytes()).hexdigest(),
            'executor_sha256':hashlib.sha256(EXEC.read_bytes()).hexdigest(),
            'duration_seconds':round(time.monotonic()-t0,3)}
    dest=ROOT/'evidence/r4_3/THREE_QUBIT_NATIVE_ORACLE.json'
    dest.write_text(json.dumps(report,indent=2,sort_keys=True)+'\n')
    print(json.dumps(report,indent=2,sort_keys=True))

if __name__=='__main__':main()
