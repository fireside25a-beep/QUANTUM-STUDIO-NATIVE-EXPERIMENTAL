#!/usr/bin/env python3
"""Independent SAT witness and LRAT checker for distinct native test formulas."""
import argparse,hashlib,subprocess,json,importlib.util,shutil
from pathlib import Path
def main():
    ap=argparse.ArgumentParser();ap.add_argument('--root',type=Path,required=True);ap.add_argument('--native',type=Path,required=True);ap.add_argument('--out',type=Path,required=True);ap.add_argument('--cadical',required=True);ap.add_argument('--cake',required=True);a=ap.parse_args()
    path=a.root/'research/AXIOM-Explicit-Clause-Quantum-Research-1.2.0/archived_research/AXIOM-Quantum-SAT-Research-1.0.0/verification/independent_check.py'
    import sys;sys.dont_write_bytecode=True
    spec=importlib.util.spec_from_file_location('priorcheck',path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    o=a.out;o.mkdir(parents=True,exist_ok=True);files={}
    for p in sorted(a.native.glob('*/formula.cnf')):
        h=hashlib.sha256(p.read_bytes()).hexdigest();files.setdefault(h,[]).append(p)
    # Independent chain-grid uses the same two clauses as this formula.
    chain=a.native.parent/'chain_grid/chain_00_00_00_00/formula.cnf'
    if chain.exists():files.setdefault(hashlib.sha256(chain.read_bytes()).hexdigest(),[]).append(chain)
    rows=[];unsat=[]
    for k,(h,ps) in enumerate(files.items()):
        stem=f'formula_{k:03d}';p=o/(stem+'.cnf');shutil.copyfile(ps[0],p)
        lines=p.read_text().splitlines();n,mcount=map(int,lines[0].split()[2:]);cs=[list(map(int,s.split()[:-1])) for s in lines[1:]];assert len(cs)==mcount and all(0<abs(v)<=n for c in cs for v in c)
        proof=o/(stem+'.lrat');r=subprocess.run([a.cadical,'--lrat=true','--binary=false',str(p),str(proof)],capture_output=True,text=True)
        (o/(stem+'.solver.log')).write_text(r.stdout+r.stderr)
        expected=any(all(any(bool(x>>(abs(v)-1)&1)==(v>0) for v in c) for c in cs) for x in range(1<<n))
        assert r.returncode==(10 if expected else 20)
        row={'formula':stem,'sha256':h,'n':n,'m':mcount,'verdict':'SAT' if expected else 'UNSAT','representative_cases':[p.parent.name for p in ps]}
        if expected:row['checked_model_variables']=m.check_model(cs,r.stdout,n)
        else:
            row['rup_inferences']=m.rup_lrat(cs,proof)
            t=subprocess.run([a.cake,str(p),str(proof)],capture_output=True,text=True)
            (o/(stem+'.cake.log')).write_text(t.stdout+t.stderr)
            assert 'VERIFIED UNSAT' in t.stdout+t.stderr
            row['cake_lpr']='PASS';unsat.append((stem,proof,cs,p))
        rows.append(row);print(json.dumps(row),flush=True)
    if unsat:
        stem,p,cs,cnf=unsat[0];bad=o/'corrupted.lrat';bad.write_text('999999 0 1 0\n')
        try:m.rup_lrat(cs,bad)
        except AssertionError:pass
        else:raise AssertionError('corrupted proof accepted')
        t=subprocess.run([a.cake,str(cnf),str(bad)],capture_output=True,text=True);(o/'corrupted.cake.log').write_text(t.stdout+t.stderr);assert 'VERIFIED UNSAT' not in t.stdout+t.stderr
    (o/'results.json').write_text(json.dumps({'distinct_formulas':len(rows),'sat':sum(x['verdict']=='SAT' for x in rows),'unsat':len(unsat),'negative_control':'PASS' if unsat else 'NOT_APPLICABLE','cases':rows},indent=2)+'\n')
if __name__=='__main__':main()
