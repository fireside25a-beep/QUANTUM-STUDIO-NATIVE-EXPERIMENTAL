"""Execute the Lean definitions on all small native cases and compare
the exact chosen backdoor size, visited leaves and returned witnesses."""
import argparse,json,subprocess,os
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--lean',required=True,type=Path);p.add_argument('--baseline',type=Path,required=True);p.add_argument('--pruned',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    a.output.mkdir(parents=True,exist_ok=True)
    base=json.loads((a.baseline/'lean_cases.json').read_text())
    pruned={x['name']:x for x in json.loads((a.pruned/'lean_cases.json').read_text())}
    code=['import DimacsAudit','open AXIOM.Hpoly.RecursiveGenerator','set_option maxRecDepth 4096','set_option maxHeartbeats 0']
    for row in base:
        cs='['+','.join('['+','.join(str(l) for l in c)+']' for c in row['clauses'])+']'
        code.append(f'#eval audit "{row["name"]}" {row["n"]} {cs}')
    f=(a.output/'NativeCases.lean').resolve();f.write_text('\n'.join(code)+'\n')
    proc=subprocess.run([str(a.lean.resolve()),str(f)],cwd=R/'formal',env={**os.environ,'LEAN_PATH':str(R/'formal')},capture_output=True,text=True)
    (a.output/'lean_eval.stdout').write_text(proc.stdout);(a.output/'lean_eval.stderr').write_text(proc.stderr)
    assert proc.returncode==0,proc.stdout[-3000:]
    expected={}
    w=lambda v:'U' if v is None else str(int(v,16))
    for row in base:
        r=pruned[row['name']]
        expected[row['name']]=(len(row['backdoor']),row['leaves'],w(row['witness']),r['free'],r['leaves'],w(r['witness']))
    actual={}
    for line in proc.stdout.splitlines():
        if line.startswith('AUDIT|'):
            _,name,bk,bl,bw,pk,pl,pw=line.split('|')
            actual[name]=(int(bk),int(bl),bw,int(pk),int(pl),pw)
    assert expected==actual,[(k,expected[k],actual.get(k)) for k in expected if expected[k]!=actual.get(k)][:8]
    (a.output/'receipt.json').write_text(json.dumps(dict(cases=len(expected),exact_matches=len(actual),results=actual),indent=2)+'\n')
    print('PASS Lean evaluator vs native, both modes:',len(actual))
if __name__=='__main__':main()
