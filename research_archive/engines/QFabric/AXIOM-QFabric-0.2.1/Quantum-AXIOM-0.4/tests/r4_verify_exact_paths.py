#!/usr/bin/env python3
"""Independent qualification-only oracle. Not part of AXIOM compiler/runtime.

AXQP03 native executable reads binary stdin, writes a 96-byte exact amplitude
in the Z[omega] basis divided by sqrt(2)**H. Tests use independent exact
state map/ring algebra, distinct from the path enumeration kernel.
"""
import hashlib, json, os, random, struct, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NATIVE = ROOT / 'native/nonclifford_paths/exact_paths.x86_64'
SRC = ROOT / 'native/nonclifford_paths/exact_paths.anf'
FNV_START, FNV_PRIME, MASK = 14695981039346656037, 1099511628211, (1<<64)-1
OP = {'H':1,'S':2,'SDG':3,'CX':4,'X':5,'Y':6,'Z':7,'T':8,'TDG':9,'CZ':10,'SWAP':11}

def checksum(data):
    h = FNV_START
    for b in data:
        h = ((h ^ b) * FNV_PRIME) & MASK
    return h

def packet(n, operations, target, version=3, header_overrides=None):
    ops = b''.join(struct.pack('<4Q',OP[op] if isinstance(op,str) else op,a,b,0) for op,a,b in operations)
    words = (n + 63) // 64
    tgt = b''.join(struct.pack('<Q', (target >> (64*i)) & MASK) for i in range(words))
    payload = ops + tgt
    fields = [56282598955073,version,n,len(operations),64+len(payload),1,checksum(payload),0]
    if header_overrides:
        for k,v in header_overrides.items(): fields[k] = v
    return struct.pack('<8Q',*fields) + payload

def call(data, path=NATIVE, timeout=8):
    p = subprocess.run([str(path)],input=data,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=timeout)
    if p.returncode == 0:
        if len(p.stdout) != 96: raise AssertionError(f'96 byte output promised, got {len(p.stdout)}')
        x = struct.unpack('<8Q4q', p.stdout)
        if x[0] != 56282632509505 or x[1] != 3: raise AssertionError(f'bad output header {x[:2]}')
        return p.returncode, x, p.stderr
    return p.returncode, p.stdout, p.stderr

def add(a, b):
    return tuple(x+y for x,y in zip(a,b))
def phase(v, exponent):
    ex=exponent%8; j=ex%4; s=1 if ex<4 else -1
    out=[0]*4
    for i,x in enumerate(v):
        k=i+j
        out[k%4] += s*x*(1 if k<4 else -1)
    return tuple(out)

def reference(n, operations):
    """Exact non-path enumeration state dictionary; independent oracle."""
    z=(0,0,0,0); state={0:(1,0,0,0)}; count_h=0
    for op,a,b in operations:
        if op=='H':
            after={}; count_h += 1
            for key,val in state.items():
                x=(key>>a)&1
                for y in (0,1):
                    dst=(key & ~(1<<a)) | (y<<a)
                    v=phase(val,4) if (x and y) else val
                    after[dst]=add(after.get(dst,z),v)
            state={k:v for k,v in after.items() if v != z}
            continue
        after={}
        for key,val in state.items():
            x=(key>>a)&1
            dst=key; exponent=0
            if op=='S': exponent=2*x
            elif op=='SDG': exponent=6*x
            elif op=='X': dst ^= (1<<a)
            elif op=='Y': exponent=2 if x==0 else 6; dst ^= (1<<a)
            elif op=='Z': exponent=4*x
            elif op=='T': exponent=x
            elif op=='TDG': exponent=7*x
            elif op=='CX': dst ^= ((key>>a)&1)<<b
            elif op=='CZ': exponent=4*((key>>a)&1)*((key>>b)&1)
            elif op=='SWAP':
                if (key>>a)&1 != (key>>b)&1: dst ^= (1<<a)|(1<<b)
            else: raise ValueError(op)
            after[dst]=add(after.get(dst,z),phase(val,exponent))
        state={k:v for k,v in after.items() if v!=z}
    return state,count_h

def check_one(n,ops,target,expect=None):
    data=packet(n,ops,target)
    status, ans, err=call(data)
    if status != 0: raise AssertionError(f'valid circuit refused status={status}, stderr={err!r}')
    if (ans[2],ans[3],ans[7]) != (n,len(ops),checksum(data[64:])): raise AssertionError('receipt mismatch')
    oracle,h = expect if expect is not None else reference(n,ops)
    expected=oracle.get(target,(0,0,0,0))
    if ans[4]!=h or ans[5]!=(1<<h) or tuple(ans[8:])!=expected:
        raise AssertionError(f'mismatch n={n} ops={ops} target={target} native={ans[4:]} expected H={h} coeff={expected}')
    return ans

def main():
    start=time.monotonic(); cases=0; coverage={}; seed=20261113; rng=random.Random(seed)
    def verified(n,ops,target,exp=None):
        nonlocal cases
        check_one(n,ops,target,exp); cases+=1
        coverage['valid'] = coverage.get('valid',0)+1
    initial=[(1,[('T',0,0)],0),(1,[('H',0,0),('T',0,0)],1),
       (1,[('H',0,0),('T',0,0),('H',0,0)],0),
       (1,[('X',0,0),('Y',0,0)],0),
       (2,[('H',0,0),('CX',0,1)],3),
       (2,[('H',0,0),('CX',0,1),('T',1,0),('H',1,0)],1),
       (2,[('X',0,0),('SWAP',0,1)],2),
       (3,[('X',1,0),('CZ',1,2),('H',2,0),('T',1,0)],2)]
    for n,ops,t in initial: verified(n,ops,t)
    gates=list(OP)
    for n in (1,2,3,4,5):
        for j in range(25):
            ops=[]
            for i in range(rng.randrange(1,23)):
                op=rng.choice(gates)
                if n==1 and op in ('CX','CZ','SWAP'): op='T'
                a=rng.randrange(n); b=rng.randrange(n-1) if n>1 else 0
                if n>1 and b>=a: b+=1
                if op not in ('CX','CZ','SWAP'): b=0
                ops.append((op,a,b))
            if sum(op=='H' for op,_,_ in ops)>10: continue
            st,h = reference(n,ops)
            for target in set([0,(1<<n)-1,rng.randrange(1<<n), *list(st)[:3]]): verified(n,ops,target,(st,h))
    # >64 qubits using little bits at 63,64,65,127,128,2047
    for n in (33,64,65,128,129,512,1024,2048):
        for ops,target in [([('X',n-1,0)],1<<(n-1)),([('H',n-1,0),('T',n-1,0)],1<<(n-1)),
             ([('H',0,0),('CX',0,n-1)],(1<<0)|(1<<(n-1)))]:
            st,h=reference(n,ops)
            verified(n,ops,target,(st,h))
    # Interference: H 20 same bit, 2^20 exact paths (bounded runtime).
    ops=[('H',0,0)]*12 + [('T',0,0)]
    st,h=reference(1,ops); verified(1,ops,0,(st,h)); verified(1,ops,1,(st,h))
    negatives=[]
    valid=packet(2,[('H',0,0),('T',1,0)],0)
    def invalid(label,p):
        nonlocal cases
        status, out, err=call(p)
        if status != 65 or out: raise AssertionError(f'bad input {label!r} not rejected: code={status}, output={out!r}')
        negatives.append(label); cases+=1
    for k,val in [(0,0),(1,4),(2,0),(2,2049),(3,4097),(4,0),(5,2),(7,1)]:
        invalid(f'header-{k}',packet(2,[('H',0,0)],0,header_overrides={k:val}))
    invalid('payload-bitflip',valid[:-1]+bytes([valid[-1]^0x20]))
    invalid('trailing-bytes',valid+b'!')
    invalid('truncated',valid[:-1])
    invalid('unused-operand',valid[:64]+struct.pack('<4Q',8,0,1,0)+valid[96:])
    invalid('unknown-opcode',valid[:64]+struct.pack('<4Q',14,0,0,0)+valid[96:])
    invalid('out-of-range-qubit',valid[:64]+struct.pack('<4Q',8,2,0,0)+valid[96:])
    invalid('duplicate-pair',packet(2,[('CX',0,0)],0))
    invalid('target-padding',packet(65,[('X',0,0)],1<<65))
    # For hardening, require arbitrary packet length and zero-operation receipts.
    verified(65,[],0)
    rec={"status":"VERIFIED_EXACT_BOUNDED","native_language":"ANF64","core_source_sha256":hashlib.sha256(SRC.read_bytes()).hexdigest(),
         "native_elf_sha256":hashlib.sha256(NATIVE.read_bytes()).hexdigest(),"seed":seed,"cases":cases,
         "negative_tests":negatives,"valid_cases":coverage['valid'],"duration_seconds":round(time.monotonic()-start,4),
         "supported_output":"one requested exact basis amplitude with cyclotomic coefficients and H denominator",
         "limits":"max 2048 qubits, max 4096 operations, max 20 H, max 35m op-path work; not full state; no measurement/feedback"}
    dest=ROOT/'evidence/r4/EXACT_PATHS_NATIVE_ORACLE.json'; dest.parent.mkdir(parents=True,exist_ok=True)
    dest.write_text(json.dumps(rec,indent=2,sort_keys=True)+'\n')
    print(json.dumps(rec,indent=2,sort_keys=True))

if __name__=='__main__': main()
