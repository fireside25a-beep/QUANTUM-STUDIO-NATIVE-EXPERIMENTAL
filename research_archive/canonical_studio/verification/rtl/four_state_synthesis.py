"""Independent verification of the actual combinational transition RTL.
Four-valued event-free evaluation and a separate AIG synthesis path. This
implements the supported SystemVerilog expression subset, not an EDA suite."""
from pathlib import Path
import re,sys,itertools,json,hashlib,operator
D=Path(__file__).resolve().parent
p=Path(sys.argv[1]);s=p.read_text()
s=re.sub(r'//.*','',s)
inputs=re.findall(r'input logic ([^\n]+)',s)
names=[]
for line in inputs:
 for v in line.split(','):
  v=v.strip()
  if v:names.append(v)
assert len(names)==9,names
equations=re.findall(r'\b(\w+)\s*=\s*([^;]+);',s)
# source parser
def parse(x):
 ts=re.findall(r'\w+|&&|\|\||[!()]',x);i=0
 def atom():
  nonlocal i
  v=ts[i];i+=1
  if v=='!':return ('!',atom())
  if v=='(':
   a=orr();assert ts[i]==')';i+=1;return a
  assert v.isidentifier();return v
 def andd():
  nonlocal i
  a=atom()
  while i<len(ts) and ts[i]=='&&':
   i+=1;a=('and',a,atom())
  return a
 def orr():
  nonlocal i
  a=andd()
  while i<len(ts) and ts[i]=='||':
   i+=1;a=('or',a,andd())
  return a
 a=orr();assert i==len(ts);return a
ast=[(o,parse(x)) for o,x in equations];assert len(ast)==4
(D/'source_ast.json').write_text(json.dumps(ast,indent=2)+'\n')
# IEEE combinational logic scalar semantics: Z normalizes to X in logical ops.
def not4(a):return 1-a if a in (0,1) else 2
def and4(a,b):
 if a==0 or b==0:return 0
 if a==1 and b==1:return 1
 return 2
def or4(a,b):
 if a==1 or b==1:return 1
 if a==0 and b==0:return 0
 return 2
def evalnode(e,a):
 if isinstance(a,str):return e[a]
 if a[0]=='!':return not4(evalnode(e,a[1]))
 return (and4 if a[0]=='and' else or4)(evalnode(e,a[1]),evalnode(e,a[2]))
def simulate(values):
 e=dict(zip(names,values))
 for o,a in ast:e[o]=evalnode(e,a)
 return [e[o] for o,a in ast]
def ref(v):
 e=dict(zip(names,v));required=[e[k] for k in ['exact_profile','measured_once','width_five','operands_zero','sequence_valid','worker_alive']]
 errors=[e['worker_failed'],e['parent_reject']]
 def all1(xs):return 0 if 0 in xs else 1 if all(x==1 for x in xs) else 2
 def any1(xs):return 1 if 1 in xs else 0 if all(x==0 for x in xs) else 2
 def inv(x):return {0:1,1:0}.get(x,2)
 permit=all1(required+[inv(x) for x in errors])
 return [permit,all1([permit,e['snapshot_committed']]),all1([e['worker_alive'],any1(errors)]),inv(permit)]
# Separate 4-state simulation and reference on all inputs, including Z.
counts=[{} for _ in ast]
for v in itertools.product(range(4),repeat=9):
 a=simulate(v);b=ref(v);assert a==b,(v,a,b)
 for k,x in enumerate(a):counts[k][str(x)]=counts[k].get(str(x),0)+1
# Independent synthesis as structurally hashed AIG: input literals 2*i, XOR
# inversion LSB. No ad hoc truth-table fixture substituted for the source.
nodes=[];memo={};env={n:2*(i+1) for i,n in enumerate(names)}
def aig_and(a,b):
 if not a or not b:return 0
 if a==1:return b
 if b==1:return a
 if a==b:return a
 if a==(b^1):return 0
 pair=tuple(sorted((a,b),reverse=True))
 if pair not in memo:
  q=2*(len(names)+len(nodes)+1);memo[pair]=q;nodes.append((q,*pair))
 return memo[pair]
def lower(a):
 if isinstance(a,str):return env[a]
 if a[0]=='!':return lower(a[1])^1
 v,w=lower(a[1]),lower(a[2])
 return aig_and(v,w) if a[0]=='and' else aig_and(v^1,w^1)^1
outs=[]
for o,a in ast:env[o]=lower(a);outs.append(env[o])
txt=f'aag {len(names)+len(nodes)} {len(names)} 0 {len(outs)} {len(nodes)}\n'
txt+=''.join(f'{2*(i+1)}\n' for i in range(len(names)))+''.join(f'{o}\n' for o in outs)+''.join(' '.join(map(str,n))+'\n' for n in nodes)
txt+=''.join(f'i{i} {n}\n' for i,n in enumerate(names))+''.join(f'o{i} {o}\n' for i,(o,a) in enumerate(ast))+'c\nQuantum AXIOM measured transition contract\n'
(D/'transition.aag').write_text(txt)
# Read synthesized artifact again; execute independent gate network, all binary
# cases, against logical source and reference. Also compare four-state gates.
lines=(D/'transition.aag').read_text().splitlines();_,M,I,L,O,A=lines[0].split();I,O,A=map(int,(I,O,A));net=[tuple(map(int,l.split())) for l in lines[1+I+O:1+I+O+A]]
output=list(map(int,lines[1+I:1+I+O]))
def netsim(v):
 e={0:0,**{i+1:x for i,x in enumerate(v)}}
 def lit(i):
  v=e[i//2];return not4(v) if i&1 else v
 for y,a,b in net:e[y//2]=and4(lit(a),lit(b))
 return [lit(x) for x in output]
for v in itertools.product(range(2),repeat=9):assert netsim(v)==ref(v)==simulate(v)
# AIG simplifications may alter X propagation in general; verify this contract.
for v in itertools.product(range(4),repeat=9):assert netsim(v)==ref(v)
receipt={'source_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'four_state_cases':4**9,'source_reference_matches':4**9,'binary_netlist_cases':2**9,'four_state_netlist_cases':4**9,'and_gates':len(nodes),'outputs':counts,'scope':'combinational scalar expression subset; no timing, physical synthesis or general HDL simulator','status':'PASS'}
(D/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps(receipt),flush=True)
