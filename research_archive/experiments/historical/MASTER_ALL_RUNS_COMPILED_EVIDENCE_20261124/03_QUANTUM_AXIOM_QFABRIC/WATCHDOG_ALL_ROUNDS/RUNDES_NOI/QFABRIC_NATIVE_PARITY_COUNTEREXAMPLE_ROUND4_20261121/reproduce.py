from pathlib import Path
import subprocess,hashlib,json,time,re,zipfile
out=Path('/mnt/data/qfabric_watchdog_round4_20261121');out.mkdir(exist_ok=True)
root=Path('/mnt/data/qwatch_r3/Quantum-AXIOM');comp=root/'build/r3/axqirc.x86_64';exe=root/'engine/native/dense/bin/native_q_execute'
base=Path('/mnt/data/qfabric_watchdog_round2/ccz_basis_0.axqir').read_text().splitlines();gate=base[1:-1]
res=[]
for family in ['duplicate','three_distinct']:
 for x in range(8):
  lines=['AXQIR 1 DENSE 3 3 20261121']+[f'X {i} 0 0' for i in range(3) if x>>i&1]
  negs=[[],[]] if family=='duplicate' else [[],[0],[1]]
  for neg in negs:
   lines += [f'X {i} 0 0' for i in neg]+gate+[f'X {i} 0 0' for i in neg]
  lines+=['END'];tag=f'{family}_{x}';src=out/(tag+'.axqir');src.write_text('\n'.join(lines)+'\n');qvb=out/(tag+'.qvb')
  c=subprocess.run([str(comp)],input=src.read_bytes(),capture_output=True);qvb.write_bytes(c.stdout)
  t=time.perf_counter();e=subprocess.run([str(exe),str(qvb)],capture_output=True,text=True) if c.returncode==0 else None;dur=time.perf_counter()-t
  raw=(e.stdout+e.stderr) if e else c.stderr.decode(errors='replace');(out/(tag+'.log')).write_text(raw)
  amps=re.findall(r'QVU_AMP index=(\d+) re=(-?\d+) im=(-?\d+)',raw)
  flags=[(x&7)==7,(x&7)==6,(x&7)==5] if family=='three_distinct' else [(x&7)==7]*2
  expected=-1 if sum(flags)%2 else 1
  ok=bool(e and e.returncode==0 and len(amps)==1 and int(amps[0][0])==x and int(amps[0][1])*expected>0 and abs(int(amps[0][2]))<=1)
  res.append(dict(family=family,x=x,expected_sign=expected,observed=amps,passed=ok,compiler_rc=c.returncode,executor_rc=e.returncode if e else None,seconds=dur,qvb_sha256=hashlib.sha256(qvb.read_bytes()).hexdigest()))
summary={'version':'Quantum AXIOM R3 native dense checkpoint 20261113 (NOT 2048 PolyCell)','experiment':'repeated CCZ parity cancellation versus three distinct falsifying assignments','results':res,'passed':sum(r['passed'] for r in res),'total':len(res),'novelty_claim':False,'finding':'Direct phase multiplication computes parity of clause violations, not OR. Duplicate clause on 111 cancels, despite being unsatisfied. Three mutually exclusive falsifying assignments give expected phase signs.'}
(out/'RESULT.json').write_text(json.dumps(summary,indent=2));(out/'README.txt').write_text('Run: python3 qfabric_watchdog_round4_run.py (script located alongside zip)\nActual first-party compiler and native executor paths recorded in script. No physical QPU measurement.\n')
with zipfile.ZipFile('/mnt/data/QFABRIC_NATIVE_PARITY_COUNTEREXAMPLE_ROUND4_20261121.zip','w',zipfile.ZIP_DEFLATED) as z:
 for p in out.iterdir():z.write(p,p.name)
 z.write('/mnt/data/qfabric_watchdog_round4_run.py','reproduce.py')
print(json.dumps({'passed':summary['passed'],'total':summary['total'],'duplicate_111':next(r for r in res if r['family']=='duplicate' and r['x']==7),'zip_sha256':hashlib.sha256(Path('/mnt/data/QFABRIC_NATIVE_PARITY_COUNTEREXAMPLE_ROUND4_20261121.zip').read_bytes()).hexdigest()},indent=2))
