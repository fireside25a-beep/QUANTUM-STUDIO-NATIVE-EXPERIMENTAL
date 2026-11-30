"""Evaluate exact inherited amplitude semantics on the original CNF corpus."""
import argparse,json,os,subprocess
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--lean',type=Path,required=True);p.add_argument('--resolution',type=Path,required=True)
    p.add_argument('--diagonal',type=Path,required=True);p.add_argument('--block',type=Path,required=True);p.add_argument('--qualification',type=Path,required=True)
    p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    d=a.output.resolve();d.mkdir(parents=True,exist_ok=True)
    code=['import CoherentUniformity','import DimacsAudit','open AXIOM.Hpoly',
        'set_option maxRecDepth 20000','set_option maxHeartbeats 0',
        '''def auditUniform (name : String) (n : Nat) (cs : List (List Int)) : IO Unit := do
  match RecursiveGenerator.parseFormula n cs with
  | none => throw (IO.userError "malformed formula")
  | some f =>
    let c := uniformCircuit f.width
    IO.println s!"AUDIT|{name}|{c.tickets.length}|{count (verifyBits f) c.tickets}|{c.encode.length}|{c.valid}"''']
    expected={}
    for r in json.loads((a.qualification/'summary.json').read_text())['results']:
        code.append(f'#eval auditUniform "{r["name"]}" {r["n"]} '+str(r['clauses']))
        expected[r['name']]=(r['tickets'],r['models'],r['encoded_bytes'],'true')
    f=d/'NativeCases.lean';f.write_text('\n'.join(code)+'\n')
    env={**os.environ,'LEAN_PATH':':'.join(str(x.resolve()) for x in (R/'formal',a.resolution/'formal',a.diagonal/'formal',a.block/'formal'))}
    proc=subprocess.run([str(a.lean.resolve()),str(f)],env=env,capture_output=True,text=True)
    (d/'lean_eval.stdout').write_text(proc.stdout);(d/'lean_eval.stderr').write_text(proc.stderr)
    assert proc.returncode==0,proc.stdout[-3000:]
    actual={}
    for line in proc.stdout.splitlines():
        if line.startswith('AUDIT|'):
            _,name,t,m,b,v=line.split('|');actual[name]=(int(t),int(m),int(b),v)
    assert expected==actual,[(k,expected[k],actual.get(k)) for k in expected if expected[k]!=actual.get(k)][:10]
    (d/'receipt.json').write_text(json.dumps(dict(cases=len(expected),exact_matches=len(actual),results=actual),indent=2)+'\n')
    print('PASS exact Lean / native encoding and model-count evaluation',len(actual))
if __name__=='__main__':main()
