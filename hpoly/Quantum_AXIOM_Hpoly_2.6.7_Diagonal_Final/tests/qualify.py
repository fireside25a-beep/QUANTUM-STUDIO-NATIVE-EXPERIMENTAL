"""Exercise the already-existing native ANF64 resolver and original Studio.
The family-specific witness is derived from the four-clause construction;
generic search is never replaced with a host solver."""
import argparse, hashlib, json, pathlib, sys, time
P=pathlib.Path
R=P(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--resolution',type=P,required=True)
    p.add_argument('--base',type=P,required=True)
    p.add_argument('--output',type=P,required=True)
    a=p.parse_args(); a.output.mkdir(parents=True,exist_ok=False)
    sys.path[:0]=[str(a.resolution.resolve()/'source'),str(a.resolution.resolve()/'tests')]
    import studio_resolution as g
    from qualify_resolution import cadical
    i=g.bind(a.base);s=i.s;rows=[]
    for k in (1,2,3,4,8,10,2046):
        n=k+2
        # Same order, polarity and variable indices as the Lean family3.
        cs=[(j+3,sa*1,sb*2) for sa in (-1,1) for sb in (-1,1) for j in range(k)]
        sub=a.output/str(k);sub.mkdir()
        (sub/'formula.cnf').write_bytes(s.cnf(n,cs))
        st,ns,proof_ns=cadical(i,n,cs,sub/'independent_sat');assert st=='SAT'
        w=(1<<n)-1
        assert s.sat(cs,w)
        direct=dict(status='SAT',witness=hex(w),complete=True,route='diagonal_family3_direct')
        receipt=s.studio(i.root,n,cs,direct,sub/'direct_studio')
        assert receipt['witness_valid'] and receipt['tableau_readouts']==n and receipt['anf64_forward_inverse_exact']
        row=dict(k=k,width=n,clauses=len(cs),direct_witness=direct['witness'],direct_studio=receipt,
            cadical_ns=ns,certified_leaf_count=str(1<<k))
        if k<=10:
            result,raw,out,t=g.native_generate(n,cs)
            assert result['status']=='SAT' and result['leaves']==1<<k and result['free_backdoor']==k
            assert g.native_generate(n,cs)[2]==out
            assert s.sat(cs,int(result['witness'],16))
            (sub/'input.u64le').write_bytes(raw)
            (sub/'output.u64le').write_bytes(out)
            row['recursive_native']=result;row['native_runtime_ns']=t
        else:
            row['recursive_native']=None
            row['wide_execution']='direct family circuit; recursive leaf count proved, not executed'
        (sub/'result.json').write_text(json.dumps(row,indent=2)+'\n')
        rows.append(row)
        print(k,'width',n,'readouts',receipt['tableau_readouts'],'recursion',row['recursive_native']['leaves'] if row['recursive_native'] else 'not executed',flush=True)
    (a.output/'summary.json').write_text(json.dumps(rows,indent=2)+'\n')
if __name__=='__main__':main()
