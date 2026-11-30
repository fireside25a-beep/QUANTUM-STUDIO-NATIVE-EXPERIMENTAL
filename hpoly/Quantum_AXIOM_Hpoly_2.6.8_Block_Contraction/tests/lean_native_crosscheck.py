import argparse,json,os,subprocess
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--lean',type=Path,required=True);p.add_argument('--resolution',type=Path,required=True)
    p.add_argument('--diagonal',type=Path,required=True);p.add_argument('--qualification',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    d=a.output.resolve();d.mkdir(parents=True,exist_ok=True)
    code=['import BlockClosure','import DimacsAudit','open AXIOM.Hpoly AXIOM.Hpoly.BinaryProjection',
        'set_option maxRecDepth 4096','set_option maxHeartbeats 0',
        '''def auditBlock (name : String) (n : Nat) (cs : List (List Int)) : IO Unit := do
  match RecursiveGenerator.parseFormula n cs with
  | none => throw (IO.userError "malformed formula")
  | some f =>
    let g := generateBlock f
    IO.println s!"AUDIT|{name}|{(ternaryBackdoor f).length}|{(freeBlock f).length}|{g.leaves}|{RecursiveGenerator.witnessString g.witness}"''']
    expected={}
    for r in json.loads((a.qualification/'lean_cases.json').read_text()):
        code.append(f'#eval auditBlock "{r["name"]}" {r["n"]} '+str(r['clauses']))
        expected[r['name']]=(r['marks'],r['free'],r['leaves'],'U' if r['witness'] is None else str(int(r['witness'],16)))
    f=d/'NativeCases.lean';f.write_text('\n'.join(code)+'\n')
    env={**os.environ,'LEAN_PATH':':'.join(str(z.resolve()) for z in [R/'formal',a.resolution/'formal',a.diagonal/'formal'])}
    proc=subprocess.run([str(a.lean.resolve()),str(f)],env=env,capture_output=True,text=True)
    (d/'lean_eval.stdout').write_text(proc.stdout);(d/'lean_eval.stderr').write_text(proc.stderr)
    assert proc.returncode==0,proc.stdout[-3000:]
    actual={}
    for line in proc.stdout.splitlines():
        if line.startswith('AUDIT|'):
            _,name,k,free,leaf,w=line.split('|')
            actual[name]=(int(k),int(free),int(leaf),w)
    assert expected==actual,[(k,expected[k],actual.get(k)) for k in expected if expected[k]!=actual.get(k)][:10]
    (d/'receipt.json').write_text(json.dumps(dict(cases=len(expected),exact_matches=len(actual),results=actual),indent=2)+'\n')
    print('PASS Lean / native exact evaluation',len(actual))
if __name__=='__main__':main()
