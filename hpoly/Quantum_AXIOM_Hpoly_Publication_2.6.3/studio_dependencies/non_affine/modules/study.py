"""Complete delivered research pipeline. All deterministic bytes separated from timings."""
from reversible import *
from independent import *
from corpus import *
import argparse,csv,time,math
def record_case(name,n,cs,order,family,out,cadical,cake,full=True):
 d=out/name;d.mkdir(parents=True,exist_ok=True);raw=dimacs(n,cs);(d/'formula.cnf').write_bytes(raw)
 n,cs=read_dimacs(raw);t=time.perf_counter_ns();g=compile_frontier(n,cs,order);compile_ns=time.perf_counter_ns()-t
 t=time.perf_counter_ns();independent_graph(g,cs);graph_ns=time.perf_counter_ns()-t
 vals,a,count_ns,witness,trace=count_and_witness(g);M=vals[g['root']]
 t=time.perf_counter_ns();independent,width=eliminate_count(n,cs,g['order']);factor_ns=time.perf_counter_ns()-t
 assert M==independent
 if n<=14:assert M==sum(sat(cs,i) for i in range(1<<n))
 # Separately verify the original formula with CaDiCaL; CakeLPR checks UNSAT.
 sol,stdout,proof,solver_ns,proof_ns=solver_verify(d/'formula.cnf',d/'proof.lrat',n,cs,bool(M),cadical,cake);(d/'cadical.stdout').write_bytes(stdout)
 assert (witness is not None)==bool(M)
 if M:assert sat(cs,witness)
 # Truly reverse the native predicate on arbitrary lane states and preserve every wire.
 t=time.perf_counter_ns();nw,target,ops=predicate_program(n,cs)
 if n<=14:models=list(range(1<<n))
 else:
  models=[0,(1<<n)-1]+[int.from_bytes(hashlib.shake_256(f'{name}/{j}'.encode()).digest((n+7)//8),'little')&((1<<n)-1) for j in range(61)]
  if witness is not None:models.append(witness)
 tested=predicate_check(n,cs,nw,target,ops,models);pred_ns=time.perf_counter_ns()-t
 t=time.perf_counter_ns();plan,qual=transition_plan(g,vals,a);plan_ns=time.perf_counter_ns()-t
 t=time.perf_counter_ns();coherent=coherent_small(g,vals,cs);sim_ns=time.perf_counter_ns()-t
 # Wide exact certificate: for every positive node, branch probabilities
 # are nonnegative and sum to one; telescoping proves uniformity.
 for i,(l,r) in enumerate(g['edges'][2:],2):
  assert vals[i]==vals[l]+vals[r]
  if vals[i]:assert Fraction(vals[l],vals[i])+Fraction(vals[r],vals[i])==1
 result=dict(case=name,family=family,n=n,m=len(cs),normalized_clauses=len(g['clauses']),frontier_width=g['width'],factor_elimination_max_scope=width,root=g['root'],nodes=len(vals),peak_layer=max([len(x) for x in g.get('nodes',[])]+[0]),solutions=str(M),witness_hex=hex(witness) if M else None,all_independent_counts_agree=True,solver=sol,oracle_wires=nw,oracle_gates=len(ops),native_predicate_assignments=tested,exact_reverse=True,**qual,coherent_small=coherent)
 save(d/'result.json',result)
 save(d/'count_certificate.json',dict(order=g['order'],root=g['root'],edges=g['edges'],counts=[str(x) for x in vals],states=[[[hex(s),idx,list(ch)] for s,idx,ch in row] for row in g.get('nodes',[])],witness_trace=trace,normalized=g['clauses']))
 save(d/'reversible_predicate.json',dict(wires=nw,target=target,gates=ops))
 save(d/'coherent_plan.json',dict(root=g['root'],solution_count=str(M),layers=plan,history_uncomputation='reverse lookup gates in reverse layer order; do not invert preparation rotations'))
 save(d/'timing.json',dict(compile_ns=compile_ns,independent_graph_ns=graph_ns,native_count_ns=count_ns,independent_factor_ns=factor_ns,solver_ns=solver_ns,lrat_check_ns=proof_ns,predicate_ns=pred_ns,lookup_ns=plan_ns,coherent_replay_ns=sim_ns))
 print(name,n,'SAT' if M else 'UNSAT','width',g['width'],'nodes',len(vals),'count digits',len(str(M)),flush=True)
 return result
def main():
 ap=argparse.ArgumentParser()
 ap.add_argument('--cadical',required=True,type=Path);ap.add_argument('--cake',required=True,type=Path);ap.add_argument('--out',required=True,type=Path);ap.add_argument('--tiny-only',action='store_true')
 a=ap.parse_args();a.out.mkdir(exist_ok=True,parents=True)
 v,_=run([a.cadical,'--version']);assert v.stdout.strip()==b'2.1.2'
 cases=[] if a.tiny_only else main_cases()
 cases += [(name,n,c,None,'complete three-variable clause subsets') for name,n,c in tiny_cases()]
 results=[record_case(name,n,c,o,f,a.out,a.cadical.resolve(),a.cake.resolve()) for name,n,c,o,f in cases]
 summary=dict(cases=len(results),sat=sum(int(r['solutions'])>0 for r in results),unsat=sum(int(r['solutions'])==0 for r in results),predicate_assignments=sum(r['native_predicate_assignments'] for r in results),reversible_transition_pairs=sum(r['transition_pairs'] for r in results),anf_lookup_executions=sum(r['anf_executions'] for r in results),all_pass=True,results=results)
 save(a.out/'summary.json',summary)
 print('PASS',summary['cases'],'SAT',summary['sat'],'UNSAT',summary['unsat'],flush=True)
if __name__=='__main__':main()
