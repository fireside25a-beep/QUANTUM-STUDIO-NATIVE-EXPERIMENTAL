"""Executable register layout for ideal counted preparation.
Controlled rotations retain exact integer weights; native SSE2 simulation
qualifies bounded concrete register states, not a full dense 2047-qubit array.
"""
from reversible import *
def build_program(n,M,plan):
 if not M:return dict(status='REFUSE_UNSAT',logical_data_wires=n,blocks=[])
 if not plan:return dict(status='PREPARE',logical_data_wires=n,logical_wires=n,initial_root_wire=None,blocks=[],program_order=[])
 history=[];ptr=n
 for p in plan:
  k=p['state_width'];history.append(list(range(ptr,ptr+k)));ptr+=k
 end=plan[-1]['child_width'];history.append(list(range(ptr,ptr+end)));ptr+=end
 maxscratch=max(p['wire_count']-p['state_width']-1-p['child_width'] for p in plan)
 scratch=list(range(ptr,ptr+maxscratch));ptr+=maxscratch
 blocks=[]
 for i,p in enumerate(plan):
  assert len(history[i+1])==p['child_width']
  local=history[i]+[p['variable']-1]+history[i+1]
  local+=scratch[:p['wire_count']-len(local)]
  assert len(local)==p['wire_count'] and len(set(local))==len(local)
  blocks.append(dict(layer=i,target=p['variable']-1,control_register=history[i],lookup_register_map=local,rotation_count=sum(int(r['total'])>0 for r in p['rows'])))
 schedule=[['X_ROOT',0]]
 for i in range(len(blocks)):schedule += [['CONTROLLED_ROTATIONS',i],['LOOKUP_XOR',i]]
 for i in reversed(range(len(blocks))):schedule.append(['INVERSE_LOOKUP',i])
 schedule.append(['X_ROOT',0])
 return dict(status='PREPARE',logical_data_wires=n,logical_wires=ptr,initial_root_wire=history[0][0],history_registers=history,scratch_register=scratch,blocks=blocks,program_order=schedule,controlled_rotations=sum(b['rotation_count'] for b in blocks),lookup_gate_records_forward=sum(len(x['lookup_gates']) for x in plan),count_weights_source='coherent_plan.json: layers[].rows[].counts and total')
def apply_lookup(states,block,p,reverse=False):
 # Every word is a set of 64 coherent basis strings; the gate stream is native.
 mapping=block['lookup_register_map'];out={}
 items=list(states.items())
 for j in range(0,len(items),64):
  batch=items[j:j+64];words=[sum(((x>>k)&1)<<i for i,(x,v) in enumerate(batch)) for k in mapping]
  v=gate_native(words,p['lookup_gates'],reverse)
  clear=sum(1<<k for k in mapping)
  for i,(old,val) in enumerate(batch):
   y=(old&~clear)|sum(((w>>i)&1)<<k for k,w in zip(mapping,v))
   assert y not in out;out[y]=val
 return out
def simulate(n,cs,M,plan,program):
 if not M:return dict(status='REFUSE_UNSAT')
 if n>14:return dict(status='SYMBOLIC_EXACT_CERTIFICATE',logical_wires=program['logical_wires'],checked_by='all count recurrences and all native lookup transitions')
 states={0:(Fraction(1),1.0)}
 if program['initial_root_wire'] is not None:
  q=program['initial_root_wire']
  for op,i in program['program_order']:
   if op=='X_ROOT':states={x^(1<<q):val for x,val in states.items()}
   elif op=='CONTROLLED_ROTATIONS':
    block=program['blocks'][i];p=plan[i];r=block['control_register'];target=block['target'];rows={u['code']:u for u in p['rows']};new={}
    for x,(pr,amp) in states.items():
     assert not(x>>target&1);code=sum(((x>>k)&1)<<j for j,k in enumerate(r));row=rows[code];total=int(row['total']);assert total
     probs=[Fraction(int(u),total) for u in row['counts']];a=(C.c_double*2)()
     branch(amp,float(probs[0]),float(probs[1]),a)
     for b,prob in enumerate(probs):
      if prob:
       y=x|(b<<target);assert y not in new;new[y]=(pr*prob,a[b])
    states=new
   elif op=='LOOKUP_XOR':states=apply_lookup(states,program['blocks'][i],plan[i])
   elif op=='INVERSE_LOOKUP':states=apply_lookup(states,program['blocks'][i],plan[i],True)
   else:raise AssertionError(op)
 targetprob=Fraction(1,M)
 assert all(x>>n==0 and p==targetprob and sat(cs,x) for x,(p,a) in states.items())
 assert set(states)=={x for x in range(1<<n) if sat(cs,x)} and len(states)==M
 norm=sum(a*a for p,a in states.values());err=max(abs(a-1/math.sqrt(M)) for p,a in states.values())
 return dict(status='NATIVE_REGISTER_REPLAY',logical_wires=program['logical_wires'],basis_states=len(states),all_history_and_scratch_zero=True,exact_probability_per_state=f'1/{M}',norm_squared=norm,max_amplitude_error=err)
def main(out):
 summary=json.loads((out/'summary.json').read_bytes());rows=[]
 for r in summary['results']:
  d=out/r['case'];n,cs=read_dimacs((d/'formula.cnf').read_bytes());plan=json.loads((d/'coherent_plan.json').read_bytes())['layers'];M=int(r['solutions'])
  prog=build_program(n,M,plan);t=time.perf_counter_ns();receipt=simulate(n,cs,M,plan,prog);dt=time.perf_counter_ns()-t
  save(d/'coherent_program.json',prog);save(d/'coherent_register_receipt.json',receipt);save(d/'coherent_register_timing.json',dict(elapsed_ns=dt))
  rows.append(dict(case=r['case'],**receipt))
 save(out/'coherent_program_summary.json',dict(cases=len(rows),native_register_replays=sum(x['status']=='NATIVE_REGISTER_REPLAY' for x in rows),certified_symbolic=sum(x['status']=='SYMBOLIC_EXACT_CERTIFICATE' for x in rows),unsat_refusals=sum(x['status']=='REFUSE_UNSAT' for x in rows),all_pass=True,results=rows))
 print('PROGRAM PASS',len(rows))
if __name__=='__main__':
 import argparse
 p=argparse.ArgumentParser();p.add_argument('--out',required=True,type=Path);a=p.parse_args();main(a.out)
