"""Intentionally corrupt evidence and require each independent consumer to refuse."""
from common import *
from module2_independent import read_input, make_cnf, model_check, circuit_semantics
import tempfile,struct
def main():
 results=[]
 def record(name, condition, **details):
  assert condition, name
  results.append(dict(control=name,rejected=True,**details))
 sat=E/'module2/benchmark_2047';unsat=E/'module2/benchmark_contradictory'
 a=(unsat/'input.axaf').read_bytes();cert=bytearray((unsat/'contradiction.cert').read_bytes());cert[8]^=1
 p,t=timed([BIN/'affine_certificate_check.x86_64'],input=a+cert)
 record('altered contradiction row combination',p.returncode!=0 and b'AXCHECK OK' not in p.stdout,exit=p.returncode,stdout=p.stdout.decode(errors='replace'))
 with tempfile.TemporaryDirectory() as td:
  f=Path(td)/'invalid.lrat';f.write_bytes(b'')
  p,t=timed([BIN/'cake_lpr',unsat/'encoding.cnf',f])
  record('empty LRAT',b'VERIFIED UNSAT' not in p.stdout+p.stderr,exit=p.returncode,output=(p.stdout+p.stderr).decode(errors='replace'))
 packet=bytearray((sat/'generated.axqs').read_bytes());packet[-1]^=1
 p,t=timed([BIN/'quantum-tableau-optin'],input=packet)
 record('packet checksum mismatch',p.returncode!=0,exit=p.returncode)
 raw=(sat/'input.axaf').read_bytes();n,rows=read_input(raw);clauses,_=make_cnf(n,rows)
 x=(sat/'cadical.stdout').read_text();coordinate=(rows[0][0]&-rows[0][0]).bit_length()
 lines=[]
 for line in x.splitlines():
  if line.startswith('v '):line='v '+' '.join(str(-int(v)) if abs(int(v))==coordinate else v for v in line.split()[1:])
  lines.append(line)
 try:model_check(('\n'.join(lines)+'\n').encode(),n,rows,clauses)
 except AssertionError:rejected=True
 else:rejected=False
 record('SAT model with one constrained variable flipped',rejected,coordinate_one_based=coordinate)
 from module2_independent import fnv
 p=bytearray((sat/'generated.axqs').read_bytes());struct.pack_into('<Q',p,64,0xffff);struct.pack_into('<Q',p,48,fnv(p[64:]))
 try:circuit_semantics(p,n,rows,json.loads((sat/'verified_result.json').read_bytes())['rank_evidence'])
 except AssertionError:rejected=True
 else:rejected=False
 record('unsupported gate with recomputed checksum',rejected)
 write_json(E/'negative_controls.json',dict(all_rejected=True,controls=results))
 print(json.dumps(results,indent=2))
if __name__=='__main__':main()
