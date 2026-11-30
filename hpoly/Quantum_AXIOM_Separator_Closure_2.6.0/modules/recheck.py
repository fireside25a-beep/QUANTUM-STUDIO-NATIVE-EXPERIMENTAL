"""Independent recheck of the predecessor's exact counts, and adversarial refusals."""
import argparse,copy,sys
from separator import *
from circuit import configure
def recheck(previous,out):
 configure(previous);rs=[]
 for d in sorted((previous/'evidence/study').iterdir()):
  if not (d/'count_certificate.json').is_file():continue
  c=json.loads((d/'count_certificate.json').read_text());n,cs=read_dimacs((d/'formula.cnf').read_bytes())
  g,_=compile(n,cs,c['order']);assert independent_certificate(g,cs)
  count=int(c['counts'][c['root']]);assert count==g['count'],d.name
  p=program(g);assert (witness(g,p,cs) is not None)==bool(count)
  rs.append(dict(case=d.name,count=str(count),width=g['width'],rows=g['product_table_rows'],logical_wires=p.get('logical_wires'),formula_sha256=sha((d/'formula.cnf').read_bytes())))
 save(out,dict(cases=len(rs),passed=True,results=rs));print('PREDECESSOR PASS',len(rs),flush=True)
def negative(out):
 g,_=compile(3,[(1,2,3)],[1,2,3]);rs={}
 def reject(name,f):
  try:f()
  except (AssertionError,ValueError,IndexError,KeyError):rs[name]='REFUSED'
  else:raise AssertionError(name)
 b=copy.deepcopy(g);b['steps'][0]['product'][0]^=1;reject('corrupt_product',lambda:independent_certificate(b,[(1,2,3)]))
 b=copy.deepcopy(g);b['steps'][0]['incoming'].append(0);reject('duplicate_factor_consumption',lambda:independent_certificate(b,[(1,2,3)]))
 b=copy.deepcopy(g);b['factors'][0]['values'][0]^=1;reject('corrupt_clause_truth_table',lambda:independent_certificate(b,[(1,2,3)]))
 b=copy.deepcopy(g);b['factors'][b['steps'][0]['message']]['values'][0]+=1;reject('corrupt_marginal',lambda:independent_certificate(b,[(1,2,3)]))
 b=copy.deepcopy(g);b['count']+=1;reject('corrupt_terminal_count',lambda:independent_certificate(b,[(1,2,3)]))
 reject('invalid_order',lambda:compile(3,[(1,2,3)],[1,1,2]))
 reject('out_of_range_literal',lambda:read_dimacs(b'p cnf 2 1\n3 0\n'))
 reject('unterminated_clause',lambda:read_dimacs(b'p cnf 2 1\n1 2\n'))
 reject('explicit_four_literal_clause',lambda:read_dimacs(b'p cnf 4 1\n1 2 3 4 0\n'))
 save(out,dict(passed=True,refusals=rs));print('NEGATIVE PASS',len(rs))
if __name__=='__main__':
 a=argparse.ArgumentParser();a.add_argument('--previous',required=True,type=Path);a.add_argument('--out',required=True,type=Path);a=a.parse_args()
 save(a.out/'native_arithmetic.json',qualifier());negative(a.out/'negative_controls.json');recheck(a.previous,a.out/'predecessor_recheck.json')
