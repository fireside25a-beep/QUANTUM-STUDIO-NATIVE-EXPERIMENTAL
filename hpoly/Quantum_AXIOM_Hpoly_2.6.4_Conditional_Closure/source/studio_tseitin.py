"""Attach native Tseitin lowering to the existing Quantum AXIOM Studio.
The host only marshals the ABI; the actual clause generator is ANF64.
No alternate SAT engine is installed by this adapter."""
from pathlib import Path
import argparse, importlib, json, struct, sys, subprocess

ROOT=Path(__file__).resolve().parents[1]
MAGIC=1363235889
def packet(n,gates,out):
    return struct.pack('<'+'Q'*(4+3*len(gates)),MAGIC,n,len(gates),out,*[x for g in gates for x in g])
def decode(raw):
    if len(raw)<24 or len(raw)%24: raise ValueError('malformed native response')
    magic,n,m=struct.unpack_from('<QQQ',raw)
    if magic!=MAGIC or len(raw)!=24*(m+1):raise ValueError('invalid response header')
    cs=[]
    for j in range(m):
        row=struct.unpack_from('<qqq',raw,24*(j+1))
        c=tuple(x for x in row if x)
        if not c or any(abs(x)>n for x in c) or tuple(c)+(0,)*(3-len(c))!=row:
            raise ValueError('invalid clause record')
        cs.append(c)
    return n,cs
def native_lower(n,gates,out,exe=ROOT/'bin/tseitin.x86_64'):
    raw=packet(n,gates,out)
    p=subprocess.run([str(exe)],input=raw,capture_output=True,timeout=180,check=True)
    return decode(p.stdout),raw,p.stdout
def bind(base):
    sys.path.insert(0,str(Path(base).resolve()/'source'))
    return importlib.import_module('studio_integration')
def execute_studio(base,n,gates,out,dest,selectors=None,backend='anf64',frontier=False):
    i=bind(base)
    (w,cs),raw,result=native_lower(n,gates,out)
    dest=Path(dest);dest.mkdir(parents=True,exist_ok=True)
    (dest/'network.u64le').write_bytes(raw)
    (dest/'native_clauses.u64le').write_bytes(result)
    return i.controller(w,cs,dest/'studio',selectors=selectors,backend=backend,allow_frontier=frontier)
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--base',type=Path,required=True)
    p.add_argument('--network',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True)
    p.add_argument('--selectors',type=int,nargs='*')
    p.add_argument('--backend',choices=['anf64','llvm'],default='anf64')
    p.add_argument('--frontier-fallback',action='store_true')
    a=p.parse_args();v=json.loads(a.network.read_text())
    r=execute_studio(a.base,v['inputs'],v['gates'],v['output'],a.output,a.selectors,a.backend,a.frontier_fallback)
    print(json.dumps(r,sort_keys=True))
if __name__=='__main__':main()
