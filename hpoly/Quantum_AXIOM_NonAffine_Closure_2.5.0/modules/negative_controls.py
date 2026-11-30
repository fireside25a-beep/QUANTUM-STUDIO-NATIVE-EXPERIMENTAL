from reversible import *
import argparse,tempfile
def main(cake):
 tests=[]
 def test(name,cond,**details):
  assert cond,name;tests.append(dict(control=name,passed=True,**details))
 # Forward references must not enter the native DAG evaluator.
 a=array([0,0,0,0,2,1]);out=(U*3)()
 rc=counts(3,1,a,out);test('cyclic or forward edge rejected',rc==65,exit=rc)
 # Exact overflows are refused, not wrapped or saturated.
 edges=[(0,0),(0,0)]+[(i-1,i-1) for i in range(2,66)]
 a=array(z for e in edges for z in e);out=(U*len(edges))()
 rc=counts(len(edges),1,a,out);test('insufficient integer width rejected',rc==66,exit=rc)
 a=array([0,0,0,0,1,1]);d=U(123);rc=trans(3,a,2,2,C.byref(d));test('non-Boolean branch rejected without mutation',rc==65 and d.value==123,exit=rc)
 w=array([12,17,23]);orig=list(w);a=array([3,0,0,2]);rc=gates(w,3,a,1,0)
 test('aliased control rejected before modifying any wire',rc==65 and list(w)==orig,exit=rc)
 p,_=run([ROOT/'bin/reversible64.x86_64'],pack([1262566993,3,1,12,17,23,3,0,0,2]))
 test('independent ANF64 interpreter rejects aliased control',p.returncode==65 and not p.stdout,exit=p.returncode)
 p,_=run([ROOT/'bin/reversible64.x86_64'],pack([1262566993,3,1,12,17,23]))
 test('truncated gate packet rejected',p.returncode==65 and not p.stdout,exit=p.returncode)
 n=3;cs=[(1,2,3)];nw,t,ops=predicate_program(n,cs);bad=ops+[X(t)]
 try:predicate_check(n,cs,nw,t,bad,list(range(8)))
 except AssertionError:rej=True
 else:rej=False
 test('semantically incorrect reversible predicate detected',rej)
 # Native gates are reversible on arbitrary dirty wire states, not merely zero inputs.
 w=[0x1234567890abcdef,0xffff0000aaaa5555,0x1010101010101010,0x9999999999999999];ops=[X(0),CX(0,1),CCX(0,1,2),CX(2,3),X(3)]
 v=gate_native(w,ops);test('dirty-state inverse restores exact bytes',gate_native(v,ops,True)==w and gate_anf(v,ops[::-1])==w)
 with tempfile.TemporaryDirectory() as d:
  p=Path(d)/'bad.lrat';p.write_bytes(b'')
  c=ROOT/'evidence/study/pigeonhole_4_3/formula.cnf'
  v,_=run([cake,c,p]);test('empty LRAT invalid on nontrivial pigeonhole contradiction',b'VERIFIED UNSAT' not in v.stdout+v.stderr,output=(v.stdout+v.stderr).decode().strip())
 save(ROOT/'evidence/negative_controls.json',dict(all_pass=True,tests=tests))
 print('PASS',len(tests))
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--cake',required=True);a=p.parse_args();main(Path(a.cake).resolve())
