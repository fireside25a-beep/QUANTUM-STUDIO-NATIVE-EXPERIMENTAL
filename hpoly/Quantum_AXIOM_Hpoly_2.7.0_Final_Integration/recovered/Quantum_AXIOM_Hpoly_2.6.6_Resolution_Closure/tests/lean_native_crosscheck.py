import argparse,json,subprocess,os,struct
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--lean',type=Path,required=True);p.add_argument('--qualification',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    a.output.mkdir(parents=True,exist_ok=True)
    code=['import ResolutionAudit','open AXIOM.Hpoly.BinaryProjection','set_option maxRecDepth 4096','set_option maxHeartbeats 0']
    expected={}
    for path in sorted((a.qualification/'cases').iterdir()):
        n=path.name;result=json.loads((path/'result.json').read_text())['result']
        raw=(path/'input.u64le').read_bytes()
        _,width,m,*r=struct.unpack('<'+'q'*(len(raw)//8),raw)
        cs=[[l for l in r[i:i+3] if l] for i in range(0,3*m,3)]
        code.append(f'#eval resolutionAudit "{n}" {width} '+str(cs))
        expected[n]=(len(result['backdoor']),result['free_backdoor'],result['leaves'],'U' if result['witness'] is None else str(int(result['witness'],16)))
    f=(a.output/'NativeCases.lean').resolve();f.write_text('\n'.join(code)+'\n')
    proc=subprocess.run([str(a.lean.resolve()),str(f)],cwd=R/'formal',env={**os.environ,'LEAN_PATH':str(R/'formal')},capture_output=True,text=True)
    (a.output/'lean_eval.stdout').write_text(proc.stdout);(a.output/'lean_eval.stderr').write_text(proc.stderr)
    assert proc.returncode==0,proc.stdout[-3000:]
    actual={}
    for line in proc.stdout.splitlines():
        if line.startswith('AUDIT|'):
            _,name,back,free,leaf,w=line.split('|');actual[name]=(int(back),int(free),int(leaf),w)
    assert expected==actual,[(k,expected[k],actual.get(k)) for k in expected if expected[k]!=actual.get(k)][:10]
    (a.output/'receipt.json').write_text(json.dumps(dict(cases=len(expected),exact_matches=len(actual),results=actual),indent=2)+'\n')
    print('PASS Lean evaluator vs native:',len(actual))
if __name__=='__main__':main()
