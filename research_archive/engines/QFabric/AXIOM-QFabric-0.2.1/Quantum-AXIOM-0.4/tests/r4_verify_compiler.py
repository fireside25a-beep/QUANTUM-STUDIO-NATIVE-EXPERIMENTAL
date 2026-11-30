#!/usr/bin/env python3
"""Independent test-only corpus for ANF64 source compiler → exact ANF64 executor.
This oracle is neither a production compiler nor an execution backend.
"""
from pathlib import Path
import hashlib, importlib.util, json, random, struct, subprocess, time

ROOT=Path(__file__).resolve().parents[1]
SPEC=importlib.util.spec_from_file_location('independent_exact',Path(__file__).with_name('r4_verify_exact_paths.py'))
MODULE=importlib.util.module_from_spec(SPEC); SPEC.loader.exec_module(MODULE)
COMPILER=ROOT/'build/r4/axqir_path.x86_64'; EXEC=ROOT/'build/r4/exact_paths.x86_64'


def source(n,ops,target,bits=None):
    selected=[i for i in range(n) if (target>>i)&1] if bits is None else bits
    text=f'AXQIR 2 PATH {n} {len(selected)}\n'
    text+=''.join(f'TARGET {b}\n' for b in selected)
    text+=''.join(f'{op} {a} {b} 0\n' for op,a,b in ops)
    return (text+'END\n').encode()

def compile(sourcebytes):
    return subprocess.run([str(COMPILER)],input=sourcebytes,capture_output=True,timeout=5)

def main():
    t=time.monotonic(); rng=random.Random(0xA7C0B1); valid=0; refused=0
    def check(n,ops,target):
        nonlocal valid
        c=compile(source(n,ops,target))
        if c.returncode!=0: raise AssertionError(f'compiler refused: {c.returncode}, {c.stderr.decode()}, {ops}')
        expected=MODULE.packet(n,ops,target)
        if c.stdout!=expected: raise AssertionError(f'native compiler packet differs from independent serializer on n={n}, ops={ops}, target={target}')
        r,output,err=MODULE.call(c.stdout,path=EXEC)
        if r!=0 or tuple(output[8:])!=MODULE.reference(n,ops)[0].get(target,(0,0,0,0)):
            raise AssertionError(f'compiled code did not execute correctly {r}, {err}, {ops}')
        valid+=1
    examples=[(65,[('H',0,0),('CX',0,64),('T',64,0)],(1<<64)|1),
              (1024,[('H',1023,0),('TDG',1023,0)],1<<1023),
              (2048,[('X',2047,0),('H',2046,0)],1<<2047),
              (1,[],0), (2,[('X',0,0),('SWAP',0,1)],2)]
    for n,ops,target in examples: check(n,ops,target)
    names=list(MODULE.OP)
    for n in (1,2,3,5,9,33,64,65,127,128,129,512):
        for _ in range(14):
            ops=[]
            for i in range(rng.randrange(0,17)):
                op=rng.choice(names)
                if n==1 and op in ('CX','CZ','SWAP'): op='T'
                a=rng.randrange(n)
                b=rng.randrange(n-1) if n>1 else 0
                if b>=a and n>1: b+=1
                if op not in ('CX','CZ','SWAP'): b=0
                ops.append((op,a,b))
            target=0
            for _ in range(rng.randrange(0,4)): target|=1<<rng.randrange(n)
            check(n,ops,target)
    def bad(label,by):
        nonlocal refused
        got=compile(by)
        if got.returncode!=65 or got.stdout: raise AssertionError(f'bad {label}: return={got.returncode}, stdout={got.stdout[:30]!r}')
        refused+=1
    bads={
       'unrequested execution mode':b'AXQIR 2 DENSE 2 0\nEND\n',
       'wrong version':b'AXQIR 1 PATH 2 0\nEND\n',
       'wrong tag':b'OTHER 2 PATH 2 0\nEND\n',
       'width zero':b'AXQIR 2 PATH 0 0\nEND\n',
       'width exceeds 2048':b'AXQIR 2 PATH 2049 0\nEND\n',
       'target beyond n':b'AXQIR 2 PATH 5 1\nTARGET 5\nEND\n',
       'duplicate target':b'AXQIR 2 PATH 5 2\nTARGET 3\nTARGET 3\nEND\n',
       'targets exceed width':b'AXQIR 2 PATH 2 3\nEND\n',
       'missing target line':b'AXQIR 2 PATH 5 1\nH 0 0 0\nEND\n',
       'negative number':b'AXQIR 2 PATH -1 0\nEND\n',
       'invalid operation':b'AXQIR 2 PATH 2 0\nRANDOM 0 0 0\nEND\n',
       'out of range operand':b'AXQIR 2 PATH 2 0\nT 2 0 0\nEND\n',
       'unused operand':b'AXQIR 2 PATH 2 0\nT 0 1 0\nEND\n',
       'illegal reserved field':b'AXQIR 2 PATH 2 0\nT 0 0 1\nEND\n',
       'illegal pair':b'AXQIR 2 PATH 2 0\nCZ 1 1 0\nEND\n',
       'trailing content':b'AXQIR 2 PATH 2 0\nEND\nINJECT\n',
       'missing END':b'AXQIR 2 PATH 2 0\nH 0 0 0\n',
       'unknown keyword case':b'AXQIR 2 PATH 2 0\nh 0 0 0\nEND\n',
       'over 20 H':b'AXQIR 2 PATH 2 0\n'+b'H 0 0 0\n'*21+b'END\n',
       'resource threshold':b'AXQIR 2 PATH 2 0\n'+b'H 0 0 0\n'*20+b'T 0 0 0\n'*20+b'END\n',
    }
    for label,bytesource in bads.items(): bad(label,bytesource)
    # Token and input fuzz: deterministic, bounded, no semantically invented payload.
    for i in range(200):
        body=bytearray(source(3,[('H',0,0),('T',1,0)],0))
        for _ in range(rng.randrange(1,4)):
            pos=rng.randrange(len(body)); body[pos]=rng.randrange(256)
        p=compile(bytes(body))
        if p.returncode not in (0,65): raise AssertionError(f'fuzz crash {p.returncode} on #{i}')
        if p.returncode==0:
            r,result,err=MODULE.call(p.stdout,path=EXEC)
            if r!=0: raise AssertionError(f'compiler accepted packet not executable #{i}: {r}')
        else:
            if p.stdout: raise AssertionError('rejected source emitted bytes')
        refused += (p.returncode==65)
    # Entire pipeline independent: native compiled packet bytes are identical to
    # deliberately separate Python serializer for every valid case tested above.
    receipt={"status":"VERIFIED_EXACT_BOUNDED","native_compiler":"AXIOM ANF64", "native_executor":"AXIOM ANF64",
             "compiler_source_sha256":hashlib.sha256((ROOT/'build/r4/path_compiler.anf').read_bytes()).hexdigest(),
             "compiler_image_sha256":hashlib.sha256(COMPILER.read_bytes()).hexdigest(),
             "executor_image_sha256":hashlib.sha256(EXEC.read_bytes()).hexdigest(),
             "valid_compiled_and_executed":valid,"refused_sources_and_fuzz_inputs":refused,
             "fuzz_cases":200,"duration_seconds":round(time.monotonic()-t,4),
             "scope":"AXQIR 2 PATH opt-in exact one-target amplitude; high-level language, full wavefunction and dynamic measurement not claimed"}
    file=ROOT/'evidence/r4/NATIVE_PATH_COMPILER_ORACLE.json'
    file.parent.mkdir(parents=True,exist_ok=True); file.write_text(json.dumps(receipt,indent=2,sort_keys=True)+'\n')
    print(json.dumps(receipt,indent=2,sort_keys=True))

if __name__=='__main__': main()
