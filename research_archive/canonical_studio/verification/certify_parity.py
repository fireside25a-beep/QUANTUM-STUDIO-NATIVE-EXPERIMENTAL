import pathlib,sys,subprocess,itertools,json
N=pathlib.Path(__file__).resolve().parents[1];D=N/'evidence/parity_certificates';D.mkdir(exist_ok=True)
cadical,cake=map(pathlib.Path,sys.argv[1:])
def invoke(cmd):
 return subprocess.run(cmd,capture_output=True)
def parity_clause(x,y,z,b):
 return [tuple((-v if t else v) for v,t in zip((x,y,z),bits)) for bits in itertools.product((0,1),repeat=3) if sum(bits)%2!=b]
res=[]
for b in (0,1):
 base=parity_clause(1,2,3,b)+parity_clause(1,3,4,1)+parity_clause(2,4,5,0)
 for flip in (False,True):
  cls=base+(parity_clause(1,2,3,1-b) if flip else [])
  name=f'branch_{b}_'+('contradiction' if flip else 'satisfiable')
  f=D/(name+'.cnf');f.write_text(f'p cnf 5 {len(cls)}\n'+''.join(' '.join(map(str,c))+' 0\n' for c in cls))
  proof=D/(name+'.drat')
  p=invoke([cadical,'--no-binary',f,proof]);(D/(name+'.cadical.log')).write_bytes(p.stdout+p.stderr)
  truth=[v for v in itertools.product((0,1),repeat=5) if all(any(v[abs(l)-1]==int(l>0) for l in c) for c in cls)]
  assert len(truth)==(0 if flip else 4) and p.returncode==(20 if flip else 10)
  if flip:
   # CakeLPR consumes LRAT. Request native CaDiCaL LRAT proof directly.
   lrat=D/(name+'.lrat')
   q=invoke([cadical,'--lrat','--no-binary',f,lrat]);assert q.returncode==20,q.stderr
   k=invoke([cake,f,lrat]);(D/(name+'.cake.log')).write_bytes(k.stdout+k.stderr)
   assert b'VERIFIED UNSAT' in k.stdout+k.stderr,(k.returncode,k.stdout,k.stderr)
  else:
   model=[int(i) for line in p.stdout.decode().splitlines() if line.startswith('v ') for i in line[2:].split() if i!='0']
   assert all(any(l in model for l in c) for c in cls)
  res.append(dict(name=name,clauses=len(cls),truth_models=len(truth),cadical_exit=p.returncode,cake_verified=flip))
(D/'receipt.json').write_text(json.dumps(res,indent=2)+'\n');print(res)
