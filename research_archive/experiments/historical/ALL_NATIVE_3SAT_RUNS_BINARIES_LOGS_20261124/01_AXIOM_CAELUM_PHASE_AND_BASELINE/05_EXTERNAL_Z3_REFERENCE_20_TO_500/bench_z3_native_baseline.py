#!/usr/bin/env python3
"""Reproducible external reference SAT solver benchmark; NOT a CAELUM/AXIOM SAT kernel.
Generates uniform random critical-density and planted-satisfiable 3-CNF.
Uses installed native libz3.so via the C ABI, with solver timeouts. No explicit 2^n enumeration.
"""
import argparse, ctypes as ct, json, math, os, pathlib, platform, random, time, hashlib

LIB='/lib/x86_64-linux-gnu/libz3.so.4'
Z=ct.CDLL(LIB)
P=ct.c_void_p
I=ct.c_int
U=ct.c_uint
SZ=ct.c_char_p

def declare(name,restype,*argtypes):
 f=getattr(Z,name); f.restype=restype; f.argtypes=list(argtypes); return f
mk_cfg=declare('Z3_mk_config',P)
del_cfg=declare('Z3_del_config',None,P)
mk_ctx=declare('Z3_mk_context',P,P)
del_ctx=declare('Z3_del_context',None,P)
mk_sort=declare('Z3_mk_bool_sort',P,P)
mk_sym=declare('Z3_mk_string_symbol',P,P,SZ)
mk_var=declare('Z3_mk_const',P,P,P,P)
mk_not=declare('Z3_mk_not',P,P,P)
mk_or=declare('Z3_mk_or',P,P,U,ct.POINTER(P))
mk_solver=declare('Z3_mk_solver',P,P)
solver_inc=declare('Z3_solver_inc_ref',None,P,P)
solver_dec=declare('Z3_solver_dec_ref',None,P,P)
solver_assert=declare('Z3_solver_assert',None,P,P,P)
solver_check=declare('Z3_solver_check',I,P,P)
solver_get_model=declare('Z3_solver_get_model',P,P,P)
model_inc=declare('Z3_model_inc_ref',None,P,P)
model_dec=declare('Z3_model_dec_ref',None,P,P)
model_eval=declare('Z3_model_eval',I,P,P,P,I,ct.POINTER(P))
bool_value=declare('Z3_get_bool_value',I,P,P)
mk_params=declare('Z3_mk_params',P,P)
params_inc=declare('Z3_params_inc_ref',None,P,P)
params_dec=declare('Z3_params_dec_ref',None,P,P)
params_set_uint=declare('Z3_params_set_uint',None,P,P,P,U)
solver_set_params=declare('Z3_solver_set_params',None,P,P,P)
get_version=declare('Z3_get_full_version',SZ)


def generate(n,seed,planted=False):
 rng=random.Random(seed)
 m=round(4.26*n)
 assignment=[rng.getrandbits(1) for _ in range(n)] if planted else None
 clauses=[]
 for _ in range(m):
  ids=rng.sample(range(1,n+1),3)
  lits=[j if rng.getrandbits(1) else -j for j in ids]
  if planted and not any((x>0)==bool(assignment[abs(x)-1]) for x in lits):
   k=rng.randrange(3); lits[k]*=-1
  clauses.append(lits)
 return clauses,assignment

def dimacs(n,cls):
 return f'p cnf {n} {len(cls)}\n'+''.join(' '.join(map(str,c))+' 0\n' for c in cls)

def witness_valid(clauses, bits):
 return all(any((x>0)==bool(bits[abs(x)-1]) for x in c) for c in clauses)

def solve(n,clauses,timeout_ms):
 cfg=mk_cfg()
 ctx=mk_ctx(cfg)
 del_cfg(cfg)
 try:
  sort=mk_sort(ctx)
  vars=[mk_var(ctx,mk_sym(ctx,f'x{i}'.encode()),sort) for i in range(1,n+1)]
  solver=mk_solver(ctx); solver_inc(ctx,solver)
  try:
   pars=mk_params(ctx); params_inc(ctx,pars)
   try:
    params_set_uint(ctx,pars,mk_sym(ctx,b'timeout'),timeout_ms)
    solver_set_params(ctx,solver,pars)
   finally: params_dec(ctx,pars)
   for clause in clauses:
    a=[]
    for lit in clause:
     x=vars[abs(lit)-1]
     a.append(x if lit>0 else mk_not(ctx,x))
    arr=(P*3)(*a)
    solver_assert(ctx,solver,mk_or(ctx,3,arr))
   t0=time.perf_counter_ns()
   code=solver_check(ctx,solver)
   elapsed=time.perf_counter_ns()-t0
   if code==1:
    model=solver_get_model(ctx,solver); model_inc(ctx,model)
    try:
     bits=[]
     for v in vars:
      out=P()
      if model_eval(ctx,model,v,1,ct.byref(out))==0: raise RuntimeError('model eval failed')
      b=bool_value(ctx,out)
      if b not in (-1,1): raise RuntimeError(f'undefined boolean value: {b}')
      bits.append(1 if b==1 else 0)
    finally: model_dec(ctx,model)
    return 'SAT',elapsed,bits
   if code==-1: return 'UNSAT',elapsed,None
   return 'UNKNOWN_TIMEOUT_OR_INCOMPLETE',elapsed,None
  finally: solver_dec(ctx,solver)
 finally: del_ctx(ctx)


def main():
 p=argparse.ArgumentParser()
 p.add_argument('--out',default='.')
 p.add_argument('--timeout-ms',type=int,default=3000)
 p.add_argument('--sizes',nargs='+',type=int,default=[20,50,100,200,500])
 p.add_argument('--seeds',nargs='+',type=int,default=[1207,2026])
 a=p.parse_args()
 out=pathlib.Path(a.out); out.mkdir(parents=True,exist_ok=True)
 (out/'cnf').mkdir(exist_ok=True)
 (out/'witnesses').mkdir(exist_ok=True)
 meta={'benchmark':'external native Z3 lib via ctypes (NOT CAELUM or Quantum AXIOM)', 'solver_version':get_version().decode(),'host':{'platform':platform.platform(),'machine':platform.machine(),'python':platform.python_version(),'cpu':platform.processor()}, 'timeout_ms':a.timeout_ms, 'generator':'random signed distinct-variable 3-CNF, m=round(4.26*n); planted cases flip one random literal in initially false clause', 'instances':[]}
 for n in a.sizes:
  for seed in a.seeds:
   for planted in [False,True]:
    tag=f'n{n}_s{seed}_'+('planted' if planted else 'random')
    clauses,known=generate(n,seed,planted)
    raw=dimacs(n,clauses).encode()
    (out/'cnf'/f'{tag}.cnf').write_bytes(raw)
    status,ns,found=solve(n,clauses,a.timeout_ms)
    verified=(witness_valid(clauses,found) if found is not None else None)
    if status=='SAT' and not verified: raise AssertionError(tag+' invalid witness')
    if known is not None and not witness_valid(clauses,known): raise AssertionError(tag+' bad planted assignment')
    if status=='UNSAT' and known is not None: raise AssertionError(tag+' UNSAT contradicts planted witness')
    if found is not None: (out/'witnesses'/f'{tag}.json').write_text(json.dumps({'witness':found,'valid':verified})+'\n')
    item={'case':tag,'n':n,'m':len(clauses),'seed':seed,'generator':'planted' if planted else 'uniform-random', 'dimacs_sha256':hashlib.sha256(raw).hexdigest(),'z3_result':status,'solver_wall_ms':round(ns/1e6,3),'witness_checked':verified, 'has_planted_witness':known is not None}
    meta['instances'].append(item)
    print(json.dumps(item),flush=True)
    (out/'benchmark_results.json').write_text(json.dumps(meta,indent=2)+'\n')
 (out/'benchmark_results.json').write_text(json.dumps(meta,indent=2)+'\n')
 print('done', len(meta['instances']))

if __name__=='__main__':main()
