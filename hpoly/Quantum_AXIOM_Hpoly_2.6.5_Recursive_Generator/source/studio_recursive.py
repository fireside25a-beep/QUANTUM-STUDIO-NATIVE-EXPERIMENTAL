"""Recursive native generator extension to the existing Quantum AXIOM Studio.
Host marshaling only; automatic backdoor, recursion and Horn solve are ANF64.
Original Studio paths and optional LLVM affine backend remain unchanged."""
import argparse,importlib,json,struct,subprocess,sys,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MAGIC=1364346673
def packet(n,cs,prune=False):
    if not 0<=n<2**32:raise ValueError('ABI width')
    if any(len(c)>3 or any(l==0 or abs(l)>n for l in c) for c in cs):raise ValueError('3-CNF required')
    return struct.pack('<QQQ',MAGIC+int(prune),n,len(cs))+b''.join(struct.pack('<qqq',*(list(c)+[0]*(3-len(c)))) for c in cs)
def decode(raw,n,prune=False):
    if len(raw)!=8*(5+2*n+int(prune)):raise ValueError('malformed native result')
    status,width,k,leaves,sweeps,*rest=struct.unpack('<'+'Q'*(5+2*n+int(prune)),raw)
    marks=rest[:n];bits=rest[n:2*n]; free=rest[-1] if prune else k
    if status not in (0,1) or n!=width or sum(marks)!=k or any(z not in (0,1) for z in marks+bits) or not 0<=free<=k or not 1<=leaves<=2**free or not leaves<=sweeps<=(n+1)*leaves:
        raise ValueError('invalid result')
    if not status and (leaves!=2**free or any(bits)):raise ValueError('noncanonical UNSAT')
    return dict(status='SAT' if status else 'UNSAT',route='native_anf64_recursive_horn',
        complete=True,backdoor=[j for j,b in enumerate(marks) if b],free_backdoor=free,pruned=prune,leaves=leaves,sweeps=sweeps,
        witness=hex(sum(b<<j for j,b in enumerate(bits))) if status else None)
def native_generate(n,cs,exe=ROOT/'bin/recursive_generator.x86_64',prune=False):
    p=packet(n,cs,prune);t=time.perf_counter_ns();r=subprocess.run([str(exe)],input=p,capture_output=True,check=True)
    return decode(r.stdout,n,prune),p,r.stdout,time.perf_counter_ns()-t
def bind(base):
    sys.path.insert(0,str(Path(base).resolve()/'source'))
    return importlib.import_module('studio_integration')
def execute(base,n,cs,dest,backend='anf64',direct=False):
    i=bind(base);s=i.s;dest=Path(dest);dest.mkdir(parents=True,exist_ok=True)
    (dest/'formula.cnf').write_bytes(s.cnf(n,cs))
    if not direct:
        result=i.controller(n,cs,dest/'original_studio',backend=backend)
        if result.get('complete') and result.get('status') in {'SAT','UNSAT'}:
            s.write(dest/'result.json',result);return result
    result,raw,out,ns=native_generate(n,cs,prune=True)
    assert native_generate(n,cs,prune=True)[2]==out
    (dest/'input.u64le').write_bytes(raw);(dest/'output.u64le').write_bytes(out)
    if result['status']=='SAT':
        assert s.sat(cs,int(result['witness'],16))
        result['studio']=s.studio(i.root,n,cs,result,dest/'studio')
    result['native_runtime_ns']=ns
    s.write(dest/'result.json',result);return result
def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True)
    p.add_argument('--cnf',type=Path,required=True);p.add_argument('--output',type=Path,required=True)
    p.add_argument('--backend',choices=['anf64','llvm'],default='anf64')
    p.add_argument('--direct-recursive',action='store_true');a=p.parse_args()
    i=bind(a.base);n,cs=i.s.parse_cnf(a.cnf.read_bytes())
    print(json.dumps(execute(a.base,n,cs,a.output,a.backend,a.direct_recursive),sort_keys=True))
if __name__=='__main__':main()
