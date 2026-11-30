"""Native ANF64 block contraction, marshaling and original Studio handoff."""
import argparse,json,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def bind(resolution,base):
    sys.path.insert(0,str(Path(resolution).resolve()/'source'))
    import studio_resolution as g
    return g,g.bind(base)
def execute(resolution,base,n,cs,dest,backend='anf64'):
    g,i=bind(resolution,base);s=i.s
    dest=Path(dest);dest.mkdir(parents=True,exist_ok=True)
    (dest/'formula.cnf').write_bytes(s.cnf(n,cs))
    # LLVM is an optional inherited affine execution path, not a dependency
    # of the new generator. ANF64 is the default path.
    if backend=='llvm':
        original=i.controller(n,cs,dest/'original_studio',backend='llvm')
        if original.get('complete') and original.get('status') in ('SAT','UNSAT'):
            return original
    exe=ROOT/'bin/resolution_block.x86_64'
    r,raw,out,ns=g.native_generate(n,cs,exe)
    assert g.native_generate(n,cs,exe)[2]==out
    (dest/'input.u64le').write_bytes(raw);(dest/'output.u64le').write_bytes(out)
    r['route']='native_anf64_block_contraction';r['native_runtime_ns']=ns
    if r['status']=='SAT':
        assert s.sat(cs,int(r['witness'],16))
        r['studio']=s.studio(i.root,n,cs,r,dest/'studio')
    s.write(dest/'result.json',r);return r
def main():
    p=argparse.ArgumentParser();p.add_argument('--resolution',type=Path,required=True);p.add_argument('--base',type=Path,required=True)
    p.add_argument('--cnf',type=Path,required=True);p.add_argument('--output',type=Path,required=True)
    p.add_argument('--backend',choices=['anf64','llvm'],default='anf64');a=p.parse_args()
    _,i=bind(a.resolution,a.base);n,cs=i.s.parse_cnf(a.cnf.read_bytes())
    print(json.dumps(execute(a.resolution,a.base,n,cs,a.output,a.backend),sort_keys=True))
if __name__=='__main__':main()
