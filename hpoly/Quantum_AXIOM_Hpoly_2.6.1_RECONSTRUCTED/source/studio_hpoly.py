"""Native scope-affine selector compiler; ANF64 default, LLVM optional."""
import argparse,ctypes as C,hashlib,itertools,json,os,struct,subprocess,time
from pathlib import Path
HERE=Path(__file__).resolve().parents[1];MASK=(1<<64)-1;MAGIC=1380009553
def pack(a):return struct.pack('<'+'Q'*len(a),*a)
def unpack(b):return struct.unpack('<'+'Q'*(len(b)//8),b)
def bits(a):
 while a:
  z=a&-a;yield z.bit_length()-1;a^=z
def canonical(o):return (json.dumps(o,sort_keys=True,separators=(',',':'))+'\n').encode()
def write(p,o):p.write_bytes(canonical(o))
def sha(b):return hashlib.sha256(b).hexdigest()
def run(args,raw=None):
 t=time.perf_counter_ns();p=subprocess.run(list(map(str,args)),input=raw,capture_output=True,timeout=180);return p,time.perf_counter_ns()-t
def require(args,raw=None):
 p,t=run(args,raw)
 if p.returncode:raise RuntimeError((str(args),p.returncode,p.stderr[:500]))
 return p.stdout,t
def sat(cs,x):return all(any(bool(x>>(abs(l)-1)&1)==(l>0) for l in c) for c in cs)
def cnf(n,cs):return (f'p cnf {n} {len(cs)}\n'+''.join(' '.join(map(str,c))+(' ' if c else '')+'0\n' for c in cs)).encode()
def parse_cnf(raw):
 n=m=None;cs=[];cur=[]
 for line in raw.decode('ascii').splitlines():
  if not line.strip() or line.lstrip().startswith('c'):continue
  if line.startswith('p '):
   if n is not None:raise ValueError('duplicate header')
   p,f,n,m=line.split();n=int(n);m=int(m)
   if f!='cnf' or min(n,m)<0:raise ValueError('header')
   continue
  if n is None:raise ValueError('missing header')
  for tok in line.split():
   z=int(tok)
   if z==0:cs.append(tuple(cur));cur=[]
   elif 0<abs(z)<=n:cur.append(z)
   else:raise ValueError('literal')
 if n is None or cur or len(cs)!=m or any(len(c)>3 for c in cs):raise ValueError('not explicit 3-CNF')
 return n,cs
def relation(t,allowed):
 if not allowed:return 'empty',[]
 p=min(allowed);delta={x^p for x in allowed}
 if any(x^y not in delta for x in delta for y in delta):return 'nonaffine',[]
 constraints=[(h,(h&p).bit_count()%2) for h in range(1,1<<t) if all((h&v).bit_count()%2==0 for v in delta)]
 assert {x for x in range(1<<t) if all((h&x).bit_count()%2==b for h,b in constraints)}==allowed
 return 'affine',constraints
def branch(n,cs,B,v):
 fixed={i:(v>>j)&1 for j,i in enumerate(B)};groups={}
 for cl in cs:
  values=set(cl)
  if any(-l in values for l in values):continue
  if any(abs(l)-1 in fixed and fixed[abs(l)-1]==int(l>0) for l in values):continue
  lits=tuple(sorted(l for l in values if abs(l)-1 not in fixed))
  scope=tuple(sorted(abs(l)-1 for l in lits));ix={q:j for j,q in enumerate(scope)}
  forbidden=sum((l<0)<<ix[abs(l)-1] for l in lits)
  groups.setdefault(scope,set(range(1<<len(scope)))).discard(forbidden)
 eq={(1<<i,b) for i,b in fixed.items()};nonaffine=0;empty=False
 for scope,allowed in sorted(groups.items()):
  typ,local=relation(len(scope),allowed)
  if typ=='empty':empty=True
  elif typ=='nonaffine':nonaffine+=1
  else:
   for h,b in local:eq.add((sum(1<<scope[i] for i in bits(h)),b))
 if empty:return 'empty',[(0,1)],len(groups),nonaffine
 if nonaffine:return 'unrecognized',[],len(groups),nonaffine
 return 'affine',sorted(eq),len(groups),0
def packet(n,rows):
 stride=(n+63)//64+1
 return pack([MAGIC,n,len(rows),stride]+[v for a,b in rows for v in [*((a>>(64*i))&MASK for i in range(stride-1)),b]])
def reduce_anf(n,rows):return require([HERE/'bin/backdoor-anf64.x86_64'],packet(n,rows))
def reduce_llvm(n,rows,raw=None):
 stride=(n+63)//64+1;m=len(rows);vals=unpack(packet(n,rows))[4:] if raw is None else raw
 U=C.c_uint64;P=C.POINTER(U);lib=C.CDLL(str(HERE/'bin/libqax_backdoor.so'));f=lib.qax_dynamic_rref;f.argtypes=[P,U,U,U,P,P];f.restype=U
 assert len(vals)==stride*m
 data=(U*max(1,len(vals)))(*vals);pv=(U*max(1,n))();meta=(U*2)()
 t=time.perf_counter_ns();rc=f(data,n,m,stride,pv,meta);dt=time.perf_counter_ns()-t
 if rc:return rc,dt
 return pack([*meta,*list(pv)[:meta[0]],*list(data)[:stride*m]]),dt
def basis(xs):
 b={}
 for x in xs:
  while x:
   p=x.bit_length()-1
   if p not in b:b[p]=x;break
   x^=b[p]
 return b
def contained(x,b):
 while x:
  p=x.bit_length()-1
  if p not in b:return False
  x^=b[p]
 return True
def verify(n,rows,raw):
 stride=(n+63)//64+1;v=unpack(raw);r,ok=v[:2];piv=list(v[2:2+r]);assert r<=min(n,len(rows)) and ok in (0,1) and len(v)==2+r+len(rows)*stride
 rr=[(sum(z<<(64*i) for i,z in enumerate(v[j:j+stride-1])),v[j+stride-1]) for j in range(2+r,len(v),stride)]
 assert all(a>>n==0 and b in (0,1) for a,b in rr)
 a0=basis(a for a,b in rows);ab=basis(a|(b<<n) for a,b in rows);rb=basis(a|(b<<n) for a,b in rr)
 assert len(a0)==r and len(ab)==len(rb) and all(contained(x,ab) for x in rb.values()) and all(contained(x,rb) for x in ab.values())
 assert ok==int(len(ab)==r) and piv==sorted(set(piv))
 assert all(a and (a&-a).bit_length()-1==piv[i] and all((a>>j&1)==int(i==k) for k,j in enumerate(piv)) for i,(a,b) in enumerate(rr[:r]))
 assert all(not a for a,b in rr[r:]) and ok==int(not any(b for a,b in rr[r:]))
 free=sorted(set(range(n))-set(piv));x0=sum(b<<p for p,(a,b) in zip(piv,rr))
 kernel=[(1<<f)|sum((a>>f&1)<<p for p,(a,b) in zip(piv,rr)) for f in free]
 assert len(basis(kernel))==len(free)
 for a,b in rows:
  ca=cb=0
  for j,p in enumerate(piv):
   if a>>p&1:ca^=rr[j][0];cb^=rr[j][1]
  assert ca==a and (not ok or cb==b)
 for a,b in rr[:r]:
  assert (a&x0).bit_count()%2==b
  assert all((a&z).bit_count()%2==0 for z in kernel)
 return dict(rank=r,consistent=bool(ok),pivots=piv,free=free,particular=hex(x0),kernel=[hex(k) for k in kernel],count=str(1<<len(free) if ok else 0),rref=[[hex(a),b] for a,b in rr[:r]],left_kernel_dimension=len(rows)-r,augmented_rank=len(ab))
def analyze(n,cs,B,backend='anf64',dual=False,out=None):
 if sorted(set(B))!=list(B) or any(x<0 or x>=n for x in B):raise ValueError('selector indices must be sorted, distinct, zero based')
 records=[];total=0;first=None;recognized=True;timings=[]
 for v in range(1<<len(B)):
  t=time.perf_counter_ns();typ,rows,groups,rejected=branch(n,cs,B,v);class_ns=time.perf_counter_ns()-t
  if typ=='unrecognized':
   recognized=False;records.append(dict(selector=v,status=typ,groups=groups,nonaffine_groups=rejected));continue
  if out:
   d=out/f'branch_{v:04d}';d.mkdir(parents=True,exist_ok=True);d.joinpath('input.qafr').write_bytes(packet(n,rows))
  impl=reduce_anf if backend=='anf64' else reduce_llvm
  raw,dt=impl(n,rows);alt_dt=None
  if dual:
   alt,alt_dt=(reduce_llvm if backend=='anf64' else reduce_anf)(n,rows);assert raw==alt
  assert raw==impl(n,rows)[0]
  t=time.perf_counter_ns();r=verify(n,rows,raw);vd=time.perf_counter_ns()-t
  r.update(selector=v,status=typ,groups=groups,equations=len(rows),result_sha256=sha(raw))
  timings.append(dict(selector=v,classify_ns=class_ns,primary_ns=dt,secondary_ns=alt_dt,independent_ns=vd))
  if r['consistent']:
   x=int(r['particular'],16);assert sat(cs,x)
   if first is None:first=x
  total+=int(r['count']);records.append(r)
  if out:d.joinpath('reduced.qafr').write_bytes(raw);write(d/'certificate.json',r)
 return dict(n=n,clauses=len(cs),selectors=B,complete=recognized,status=('SAT' if first is not None else 'UNSAT' if recognized else 'UNRECOGNIZED'),exact_count=str(total) if recognized else None,witness=hex(first) if first is not None else None,branches=records),timings
def fnv(b):
 h=14695981039346656037
 for x in b:h=((h^x)*1099511628211)&MASK
 return h
def axqs(width,ops):
 body=pack([x for o in ops for x in o]);return pack([55183137658945,2,width,len(ops),64+len(body),1,fnv(body),0])+body
def gates(exe,w,ops,out,tag):
 raw=pack([1262566993,len(w),len(ops),*w,*[z for o in ops for z in o]])
 val,_=require([exe],raw);assert val==require([exe],raw)[0];(out/f'{tag}.input').write_bytes(raw);(out/f'{tag}.output').write_bytes(val);return list(unpack(val))
def branch_reversible(exe,n,cs,b,out):
 out.mkdir(parents=True,exist_ok=True);free=b['free'];piv=b['pivots'];x0=int(b['particular'],16);ks=[int(k,16) for k in b['kernel']]
 sample=[i%(1<<len(free)) if len(free)<=6 else int.from_bytes(hashlib.shake_256(f'AXIOM:{len(free)}:{i}'.encode()).digest((len(free)+7)//8),'little')&((1<<len(free))-1) for i in range(64)]
 w=[0]*max(1,n)
 for j,f in enumerate(free):w[f]=sum(((v>>j)&1)<<i for i,v in enumerate(sample))
 ops=[]
 for p,(h,rhs) in zip(piv,b['rref']):
  if rhs:ops.append((1,0,0,p))
  ops.extend((2,i,0,p) for i in bits(int(h,16)^(1<<p)))
 y=gates(exe,w,ops,out,'forward');z=gates(exe,y,ops[::-1],out,'inverse');assert z==w
 for i,v in enumerate(sample):
  expected=x0
  for j in bits(v):expected^=ks[j]
  actual=sum(((a>>i)&1)<<j for j,a in enumerate(y));assert actual==expected and sat(cs,actual)
 for name,value in [('initial',w),('final',y),('restored',z)]:(out/f'{name}.u64le').write_bytes(pack(value))
 write(out/'gates.json',ops)
 return dict(selector=b['selector'],lanes=64,gates=len(ops),free_dimension=len(free),restored_sha256=sha(pack(z)),exact_inverse=True,all_lanes_satisfy_original_cnf=True)
def studio(root,n,cs,result,out):
 out.mkdir(parents=True,exist_ok=True);witness=result['witness']
 if witness is None:return {'status':'no witness to execute'}
 x=int(witness,16);gatebin=root/'non_affine/bin/reversible64.x86_64';ops=[(1,0,0,i) for i in bits(x)];w=[0]*max(1,n)
 y=gates(gatebin,w,ops,out,'forward');assert y==[MASK if x>>i&1 else 0 for i in range(max(1,n))]
 assert gates(gatebin,y,ops[::-1],out,'inverse')==w
 receipt={'anf64_forward_inverse_exact':True,'witness_valid':sat(cs,x),'witness_X_gates':len(ops)}
 receipt['native_affine_branch_replays']=[branch_reversible(gatebin,n,cs,b,out/f'affine_branch_{b["selector"]:04d}') for b in result.get('branches',[]) if b.get('consistent')]
 if 1<=n<=2048:
  tableau=root/'affine/bin/quantum-tableau-optin'
  t_ops=[(5,i,0,0) for i in bits(x)]+[(8,i,0,x>>i&1) for i in range(n)]
  p=axqs(n,t_ops);v,dt=require([tableau],p);assert v==require([tableau],p)[0]
  h=unpack(v[:64]);events=[unpack(v[j:j+32]) for j in range(64,len(v),32)]
  assert h[:5]==(55183070550081,2,n,len(t_ops),n) and len(events)==n
  assert all(q==i and b==x>>i&1 and f==1 for i,(step,q,b,f) in enumerate(events))
  (out/'witness.axqs').write_bytes(p);(out/'witness.axqo').write_bytes(v)
  receipt.update(tableau_logical_width=n,tableau_readouts=n,tableau_operations=len(t_ops),tableau_output_sha256=sha(v),tableau_runtime_ns=dt)
  if n<=20:
   eng=root/'r3';ir=(f'AXQIR 1 DENSE {n} {n} 0\n'+''.join(f'X {i} 0 0\n' for i in bits(x))+''.join(f'MEASURE {i} {i} 0\n' for i in range(n))+'END\n').encode()
   comp=eng/'build/r3/axqirc.x86_64';pck,_=require([comp],ir);assert pck==require([comp],ir)[0]
   (out/'witness.axqir').write_bytes(ir);(out/'witness.qvb').write_bytes(pck)
   replay=out/'replay.u32le';replay.write_bytes(bytes(4*n))
   exe=eng/'engine/native/dense/bin/native_q_execute';trace,td=require([exe,out/'witness.qvb',replay,'--trace']);assert trace==require([exe,out/'witness.qvb',replay,'--trace'])[0]
   lines=trace.decode().splitlines();final=next(l for l in lines if l.startswith('QVU_FINAL '))
   assert int(dict(z.split('=') for z in final.split()[1:])['classical'])==x
   assert [l for l in lines if l.startswith('QVU_AMP ')]==[f'QVU_AMP index={x} re=1073741824 im=0']
   (out/'qvu_trace.txt').write_bytes(trace);receipt.update(original_axqir_compilation_sha256=sha(pck),original_qvu_execution_sha256=sha(trace),qvu_runtime_ns=td)
  b=next((b for b in result.get('branches',[]) if b.get('consistent')),None)
  if b is not None and n<2048:
   prep=[(1,i,0,0) for i in b['free']]
   for p,(a,rhs) in zip(b['pivots'],b['rref']):
    if rhs:prep.append((5,p,0,0))
    prep.extend((4,i,p,0) for i in bits(int(a,16)^(1<<p)))
   suffix=[]
   for a,rhs in b['rref']:
    suffix.extend((4,i,n,0) for i in bits(int(a,16)));suffix.append((8,n,0,rhs))
    if rhs:suffix.append((5,n,0,0))
   if len(prep)+len(suffix)<=16384:
    p=axqs(n+1,prep+suffix);v,dt=require([tableau],p);assert v==require([tableau],p)[0]
    ev=[unpack(v[j:j+32]) for j in range(64,len(v),32)]
    assert len(ev)==len(b['rref']) and all(q==n and bit==rb and f==1 for (step,q,bit,f),(a,rb) in zip(ev,b['rref']))
    (out/'coherent_branch.axqs').write_bytes(p);(out/'coherent_branch.axqo').write_bytes(v)
    receipt.update(coherent_branch_width=n+1,coherent_branch_H=len(b['free']),coherent_branch_parity_readouts=len(ev),coherent_branch_runtime_ns=dt)
 write(out/'receipt.json',receipt);return receipt
def discover(n,cs,k):
 for size in range(k+1):
  for B in itertools.combinations(range(n),size):
   if all(branch(n,cs,B,v)[0]!='unrecognized' for v in range(1<<size)):return list(B)
 return None
def frontier_route(root,n,cs,out):
 """Recovered 2.5 exact frontier route; independent set transitions and factor elimination."""
 import sys
 sys.path.insert(0,str(root.resolve()/'non_affine/modules'))
 import frontier as f
 import independent as ind
 out.mkdir(parents=True,exist_ok=True)
 t=time.perf_counter_ns();g=f.compile_frontier(n,cs);compile_ns=time.perf_counter_ns()-t
 t=time.perf_counter_ns();f.independent_graph(g,cs);graph_ns=time.perf_counter_ns()-t
 vals,edge_words,ns,x,trace=f.count_and_witness(g)
 t=time.perf_counter_ns();count,scope=ind.eliminate_count(n,cs,g['order']);factor_ns=time.perf_counter_ns()-t
 assert count==vals[g['root']] and (x is not None)==bool(count)
 if x is not None:assert sat(cs,x)
 write(out/'frontier_graph.json',g);(out/'native_edges.u64le').write_bytes(pack(list(edge_words)))
 write(out/'node_counts.json',[str(v) for v in vals]);write(out/'witness_path.json',trace)
 r=dict(n=n,clauses=len(cs),complete=True,status='SAT' if count else 'UNSAT',exact_count=str(count),witness=hex(x) if x is not None else None,branches=[],route='recovered_frontier_2.5',width=g['width'],nodes=len(g['edges']),factor_scope=scope)
 write(out/'result.json',r);write(out/'timings.json',dict(compile_ns=compile_ns,graph_check_ns=graph_ns,native_count_ns=ns,factor_ns=factor_ns))
 return r
def main():
 p=argparse.ArgumentParser();p.add_argument('--root',type=Path,default=HERE/'studio_dependencies');p.add_argument('--cnf',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--backend',choices=['anf64','llvm'],default='anf64');p.add_argument('--dual',action='store_true');p.add_argument('--selectors',type=int,nargs='*');p.add_argument('--discover-one',action='store_true');p.add_argument('--frontier-fallback',action='store_true');a=p.parse_args();n,cs=parse_cnf(a.cnf.read_bytes());B=discover(n,cs,1) if a.discover_one else a.selectors or []
 a.output.mkdir(parents=True,exist_ok=False)
 if B is None:r={'status':'UNRECOGNIZED','exact_count':None,'witness':None};t=[]
 else:r,t=analyze(n,cs,B,a.backend,a.dual,a.output)
 if a.frontier_fallback and (B is None or not r['complete']):
  r=frontier_route(a.root,n,cs,a.output/'frontier')
 write(a.output/'result.json',r);write(a.output/'timings.json',t);studio(a.root,n,cs,r,a.output/'studio');print(r['status'],r['exact_count'],r['witness'])
if __name__=='__main__':main()
