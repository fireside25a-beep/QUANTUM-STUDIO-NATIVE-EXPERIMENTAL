"""Measured process-to-process decision timing on identical admitted inputs."""
import sys,time,subprocess,statistics,json
from pathlib import Path
R=Path(__file__).resolve().parents[1];E=R/'evidence/formal_integration/qualification/cases';D=R/'studio_dependencies/affine/bin'
def stats(x):
 s=sorted(x);return dict(samples=len(x),median_ns=statistics.median(x),mean_ns=statistics.fmean(x),min_ns=min(x),max_ns=max(x),p05_ns=s[int(.05*(len(s)-1))],p95_ns=s[int(.95*(len(s)-1))])
def main():
 rows=[]
 for name in ['chain_127','chain_2047','chain_8192','chain_8192_unsat','clique_64','clique_192','clique_192_unsat']:
  d=E/name;raw=(d/'horn/horn_input.u64le').read_bytes();expected=(d/'horn/horn_output.u64le').read_bytes();horn=[];cad=[]
  sat=int.from_bytes(expected[:8],'little')
  for _ in range(15):
   t=time.perf_counter_ns();p=subprocess.run([R/'bin/horn_solver.x86_64'],input=raw,capture_output=True);horn.append(time.perf_counter_ns()-t)
   assert p.returncode==0 and p.stdout==expected
   t=time.perf_counter_ns();q=subprocess.run([D/'cadical-2.1.2','--quiet','--seed=0',d/'formula.cnf'],capture_output=True);cad.append(time.perf_counter_ns()-t)
   assert q.returncode==(10 if sat else 20)
  rows.append(dict(case=name,n=int.from_bytes(raw[8:16],'little'),clauses=int((d/'formula.cnf').read_text().splitlines()[0].split()[3]),anf64=stats(horn),cadical=stats(cad),anf64_raw_ns=horn,cadical_raw_ns=cad))
  print(name,round(rows[-1]['anf64']['median_ns']/1e6,3),round(rows[-1]['cadical']['median_ns']/1e6,3),flush=True)
 (R/'evidence/formal_integration/benchmarks.json').write_text(json.dumps(rows,indent=2,sort_keys=True)+'\n')
if __name__=='__main__':main()
