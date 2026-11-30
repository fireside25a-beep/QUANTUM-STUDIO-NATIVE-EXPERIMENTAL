"""Compare all replayed artifacts. Raw equality first; only documented
timing fields may be excluded from JSON comparisons."""
import argparse,json,hashlib
from pathlib import Path
ALLOWED={'lower_ns','cadical_ns','cakelpr_ns','native_runtime_ns','tableau_runtime_ns',
         'qvu_runtime_ns','runtime_ns','generation_ns','compile_ns','execute_ns',
         'native_ns','elapsed_ns','reduce_ns','proof_ns','time_ns','compiler_ns',
         'llvm_ns','anf64_ns','analysis_ns','coherent_branch_runtime_ns','baseline_ns'}
def canon(v):
    if isinstance(v,dict):return {k:canon(x) for k,x in v.items() if k not in ALLOWED}
    if isinstance(v,list):return [canon(x) for x in v]
    return v
def diff(a,b,p=''):
    if type(a)!=type(b):return [p]
    if isinstance(a,dict):return sum([diff(a.get(k),b.get(k),p+'/'+k) for k in a.keys()|b.keys()],[])
    if isinstance(a,list):
        if len(a)!=len(b):return [p]
        return sum([diff(x,y,p+'/'+str(i)) for i,(x,y) in enumerate(zip(a,b))],[])
    return [] if a==b else [p]
def main():
    p=argparse.ArgumentParser();p.add_argument('original',type=Path);p.add_argument('replay',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
    fs=lambda d:{str(f.relative_to(d)):f for f in d.rglob('*') if f.is_file()}
    x,y=fs(a.original),fs(a.replay);assert x.keys()==y.keys()
    identical=[];variable=[]
    for k in sorted(x):
        u,v=x[k].read_bytes(),y[k].read_bytes()
        if u==v:identical.append({'path':k,'sha256':hashlib.sha256(u).hexdigest()});continue
        assert k.endswith('.json'),k
        j,l=json.loads(u),json.loads(v)
        changes=diff(j,l)
        assert canon(j)==canon(l),(k,changes)
        variable.append({'path':k,'changed_fields':changes,'original_sha256':hashlib.sha256(u).hexdigest(),'replay_sha256':hashlib.sha256(v).hexdigest()})
    report={'files':len(x),'byte_identical':len(identical),'timing_only_json':len(variable),'identical_files':identical,'timing_variation_files':variable}
    a.output.write_text(json.dumps(report,sort_keys=True,indent=2)+'\n')
    print({k:v for k,v in report.items() if not isinstance(v,list)})
if __name__=='__main__':main()
