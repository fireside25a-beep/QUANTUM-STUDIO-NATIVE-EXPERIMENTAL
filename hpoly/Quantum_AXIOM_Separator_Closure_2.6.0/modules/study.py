from pathlib import Path
import sys,time,json,math,argparse
from separator import *
from circuit import configure,compile_program,simulate,templates
from corpus import cases
def record(name,n,cs,order,expected,family,out,previous,affine):
 from independent import eliminate_count,solver_verify
 d=out/name;d.mkdir(parents=True,exist_ok=True);raw=dimacs(n,cs);(d/'formula.cnf').write_bytes(raw)
 t=time.perf_counter_ns();g,native_ns=compile(n,cs,order);compile_ns=time.perf_counter_ns()-t
 t=time.perf_counter_ns();independent_certificate(g,cs);cert_ns=time.perf_counter_ns()-t
 t=time.perf_counter_ns();old,w=eliminate_count(n,cs,order);old_ns=time.perf_counter_ns()-t
 assert old==g['count'] and w<=g['width']+1
 if expected is not None:assert g['count']==expected
 if n<=14:assert g['count']==sum(sat(cs,x) for x in range(1<<n))
 t=time.perf_counter_ns();p=compile_program(g);prog_ns=time.perf_counter_ns()-t
 x=witness(g,p,cs);M=g['count'];assert (x is not None)==bool(M)
 t=time.perf_counter_ns();r=simulate(g,cs,p);sim_ns=time.perf_counter_ns()-t
 sol,stdout,proof,st,pt=solver_verify(d/'formula.cnf',d/'proof.lrat',n,cs,bool(M),affine/'bin/cadical-2.1.2',affine/'bin/cake_lpr');(d/'cadical.stdout').write_bytes(stdout)
 # Qualify the original clause oracle as another independent machine interface.
 import reversible as rev
 nw,mark,ops=rev.predicate_program(n,cs)
 if n<=10:xs=list(range(1<<n))
 else:
  xs=[0,(1<<n)-1]+[int.from_bytes(hashlib.shake_256(f'{name}:{i}'.encode()).digest((n+7)//8),'little')&((1<<n)-1) for i in range(61)]
  if x is not None:xs.append(x)
 t=time.perf_counter_ns();tested=rev.predicate_check(n,cs,nw,mark,ops,xs);oracle_ns=time.perf_counter_ns()-t
 # Exact old ordered-frontier comparison only for small cases; large connected star
 # has an analytic lower bound across the declared cut, no materialization needed.
 fdata=None
 if n<=22 and (family in ('connected star','overlapping affine and nonaffine','order obstruction','automatic degree order')):
  from frontier import compile_frontier,independent_graph,count_and_witness
  t=time.perf_counter_ns();oldg=compile_frontier(n,cs,order);independent_graph(oldg,cs);vals,aa,nn,xx,tr=count_and_witness(oldg);ft=time.perf_counter_ns()-t
  assert vals[oldg['root']]==M
  fdata=dict(nodes=len(oldg['edges']),width=oldg['width'],peak=max([len(a) for a in oldg.get('nodes',[])]+[0]))
 else:ft=0
 # Preserve actual new factor and program data, with exact integer strings.
 cert=dict(g);cert['count']=str(M);cert['factors']=[dict(f,values=list(map(str,f['values']))) for f in g['factors']]
 cert['steps']=[dict(s,product=list(map(str,s['product']))) for s in g['steps']]
 save(d/'factor_certificate.json',cert);save(d/'coherent_program.json',p)
 save(d/'oracle_gates.json',dict(wires=nw,mark=mark,gates=ops));save(d/'register_replay.json',r)
 result=dict(case=name,family=family,n=n,m=len(cs),count=str(M),induced_width=g['width'],factor_count=len(g['factors']),product_rows=g['product_table_rows'],witness_hex=hex(x) if x is not None else None,oracle_assignments=tested,oracle_gates=len(ops),native_register=r,logical_wires=p.get('logical_wires'),rotations=p.get('rotations',0),unoptimized_rotations=p.get('unoptimized_rotations',0),reversible_compute=p.get('reversible_compute_records',0),old_frontier=fdata,solver=sol,count_agreement=True,closed_count_formula=str(expected) if expected is not None else None)
 save(d/'result.json',result);save(d/'timing.json',dict(compile_ns=compile_ns,native_contraction_ns=native_ns,independent_certificate_ns=cert_ns,independent_factor_ns=old_ns,program_ns=prog_ns,simulation_ns=sim_ns,solver_ns=st,proof_ns=pt,oracle_ns=oracle_ns,old_frontier_ns=ft))
 print(name,n,'SAT' if M else 'UNSAT','width',g['width'],'rows',g['product_table_rows'],'wires',p.get('logical_wires'),flush=True)
 return result
def main():
 a=argparse.ArgumentParser();a.add_argument('--previous',required=True,type=Path);a.add_argument('--affine',required=True,type=Path);a.add_argument('--out',required=True,type=Path);a=a.parse_args();configure(a.previous)
 a.out.mkdir(parents=True,exist_ok=True);res=[record(*x,a.out,a.previous.resolve(),a.affine.resolve()) for x in cases()]
 save(a.out/'summary.json',dict(cases=len(res),sat=sum(int(x['count'])>0 for x in res),unsat=sum(int(x['count'])==0 for x in res),oracle_assignments=sum(x['oracle_assignments'] for x in res),native_register_replays=sum(x['native_register']['status']=='NATIVE_REGISTER_REPLAY' for x in res),symbolic_certificates=sum(x['native_register']['status']=='EXACT_SYMBOLIC_CERTIFICATE' for x in res),templates_qualified=len(templates),template_control_assignments=sum(x['tested_control_assignments'] for x in templates.values()),all_pass=True,results=res))
 print('PASS',len(res),flush=True)
if __name__=='__main__':main()
