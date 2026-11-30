"""QRGEN3 Studio integration. Host marshaling only; search, projection,
reconstruction and direct validation are implemented in native ANF64."""
import argparse, importlib, json, struct, subprocess, sys, time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
MAGIC=1364346675
def packet(n,cs):
    if not 0<=n<=1073741823 or len(cs)>=2**32:raise ValueError('ABI size')
    if any(len(c)>3 or any(l==0 or abs(l)>n for l in c) for c in cs):raise ValueError('3-CNF required')
    return struct.pack('<QQQ',MAGIC,n,len(cs))+b''.join(struct.pack('<qqq',*(list(c)+[0]*(3-len(c)))) for c in cs)
def decode(raw,n):
    if len(raw)!=8*(7+2*n):raise ValueError('malformed native result')
    st,width,k,free,leaves,stages,pairs,*rest=struct.unpack('<'+'Q'*(7+2*n),raw)
    marks=rest[:n];bits=rest[n:]
    if st not in (0,1) or width!=n or sum(marks)!=k or any(v not in (0,1) for v in marks+bits) or not 0<=free<=k or not 1<=leaves<=2**free or stages>n*leaves or pairs>stages*(2*n+1)**2:
        raise ValueError('invalid native result')
    if not st and (leaves!=2**free or any(bits)):raise ValueError('noncanonical UNSAT')
    return dict(status='SAT' if st else 'UNSAT',route='native_anf64_binary_projection',complete=True,
                backdoor=[j for j,b in enumerate(marks) if b],free_backdoor=free,leaves=leaves,
                projection_stages=stages,resolution_pairs=pairs,witness=hex(sum(b<<j for j,b in enumerate(bits))) if st else None)
def native_generate(n,cs,exe=ROOT/'bin/resolution_subsumed.x86_64'):
    p=packet(n,cs); t=time.perf_counter_ns()
    r=subprocess.run([str(exe)],input=p,capture_output=True,check=True)
    return decode(r.stdout,n),p,r.stdout,time.perf_counter_ns()-t
def bind(base):
    sys.path.insert(0,str(Path(base).resolve()/'source'))
    return importlib.import_module('studio_integration')
def execute(base,n,cs,dest,backend='anf64',direct=False):
    i=bind(base);s=i.s;dest=Path(dest);dest.mkdir(parents=True,exist_ok=True)
    (dest/'formula.cnf').write_bytes(s.cnf(n,cs))
    # The existing recognized Horn/affine routes keep their original semantics.
    # Optional LLVM is used only through the original explicit backend selection.
    if not direct and any(len(c)==3 for c in cs):
        result=i.controller(n,cs,dest/'original_studio',backend=backend)
        if result.get('complete') and result.get('status') in {'SAT','UNSAT'}:
            s.write(dest/'result.json',result);return result
    r,raw,out,ns=native_generate(n,cs)
    assert native_generate(n,cs)[2]==out
    (dest/'input.u64le').write_bytes(raw);(dest/'output.u64le').write_bytes(out)
    if r['status']=='SAT':
        assert s.sat(cs,int(r['witness'],16))
        r['studio']=s.studio(i.root,n,cs,r,dest/'studio')
    r['native_runtime_ns']=ns;s.write(dest/'result.json',r);return r
def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--cnf',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True);p.add_argument('--backend',choices=['anf64','llvm'],default='anf64')
    p.add_argument('--direct-projection',action='store_true');a=p.parse_args()
    i=bind(a.base);n,cs=i.s.parse_cnf(a.cnf.read_bytes())
    print(json.dumps(execute(a.base,n,cs,a.output,a.backend,a.direct_projection),sort_keys=True))
if __name__=='__main__':main()
