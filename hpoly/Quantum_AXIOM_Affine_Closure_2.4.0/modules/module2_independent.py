"""Independent rank/kernel/provenance, affine circuit semantics, native tableau,
and CaDiCaL 2.1.2 plus CakeLPR cross-verification. Timings are separate."""
from common import *
import struct,itertools,argparse,csv,tempfile
MAGIC=0x0030333246415841
AXQS=55183137658945;AXQO=55183070550081
def read_input(raw):
 assert len(raw)>=32
 magic,n,m,res=struct.unpack_from('<4Q',raw)
 assert magic==MAGIC and 1<=n<=2047 and 0<=m<=128 and res==0 and len(raw)==32+264*m
 rows=[]
 for i in range(m):
  w=struct.unpack_from('<33Q',raw,32+264*i)
  a=sum(x<<(64*j) for j,x in enumerate(w[:32]));b=w[32]
  assert a>>n==0 and b in (0,1)
  rows.append((a,b))
 return n,rows
def pack(n,rows):
 return struct.pack('<4Q',MAGIC,n,len(rows),0)+b''.join(struct.pack('<33Q',*[(a>>(64*i))&((1<<64)-1) for i in range(32)],b) for a,b in rows)
def bits(a):
 while a:
  x=a&-a;yield x.bit_length()-1;a^=x
def indices(a):return list(bits(a))
def rank_high(rows):
 """Separate rank implementation, eliminating highest nonzero pivots."""
 piv={}
 for a in rows:
  while a:
   q=a.bit_length()-1
   if q not in piv:piv[q]=a;break
   a^=piv[q]
 return len(piv)
def rref(n,rows):
 """Independent low-column RREF, with complete row-operation provenance."""
 m=len(rows);a=[x for x,b in rows];b=[b for x,b in rows];u=[1<<i for i in range(m)]
 pivots=[];k=0
 for j in range(n):
  i=next((i for i in range(k,m) if a[i]>>j&1),None)
  if i is None:continue
  for v in (a,b,u):v[k],v[i]=v[i],v[k]
  for i in range(m):
   if i!=k and a[i]>>j&1:a[i]^=a[k];b[i]^=b[k];u[i]^=u[k]
  pivots.append(j);k+=1
  if k==m:break
 assert k==rank_high(x for x,y in rows)
 aug=rank_high(x|(y<<n) for x,y in rows)
 assert aug in (k,k+1)
 free=[i for i in range(n) if i not in set(pivots)]
 kernel=[]
 for f in free:
  v=1<<f
  for i,p in enumerate(pivots):
   v|=((a[i]>>f)&1)<<p
  assert all((x&v).bit_count()%2==0 for x,y in rows)
  kernel.append(v)
 # Each kernel vector has a distinct free-coordinate unit projection.
 free_mask=sum(1<<i for i in free)
 assert len(kernel)==n-k and all(v&free_mask==1<<f for f,v in zip(free,kernel))
 assert rank_high(kernel)==n-k
 # Verify every transformed row from original inputs, not the eliminator's claims.
 for i,mask in enumerate(u):
  xx=yy=0
  for j in bits(mask):xx^=rows[j][0];yy^=rows[j][1]
  assert (xx,yy)==(a[i],b[i])
 assert rank_high(u)==m
 left=u[k:]
 assert len(left)==m-k and rank_high(left)==m-k
 leftcert=[]
 for i,v in enumerate(left,k):
  assert a[i]==0
  leftcert.append(dict(original_row_indices=indices(v),rhs_xor=b[i]))
 assert (aug==k+1)==any(b[k:])
 consistent=aug==k
 x0=sum(1<<p for i,p in enumerate(pivots) if b[i]) if consistent else None
 if consistent:assert all((x&x0).bit_count()%2==y for x,y in rows)
 exact=dict(data_variables=n,rows=m,rank=k,augmented_rank=aug,right_kernel_dimension=n-k,left_kernel_dimension=m-k,consistent=consistent,pivot_coordinates=pivots,free_coordinates=free,particular_one_coordinates=indices(x0) if consistent else None,kernel_basis=[dict(free_coordinate=f,one_coordinates=indices(v)) for f,v in zip(free,kernel)],left_dependencies=leftcert,reduced_rows=[dict(coordinates=indices(x),rhs=y,original_row_indices=indices(z)) for x,y,z in zip(a,b,u)],solution_count_power_of_two=n-k if consistent else None)
 return exact
def fnv(data):
 h=14695981039346656037
 for v in data:h=((h^v)*1099511628211)&((1<<64)-1)
 return h
def circuit_semantics(packet,n,rows,rankinfo):
 """Independent symbolic affine state proof over the actual emitted gates.
 Handles this H/X/CNOT preparation followed by deterministic parity readouts.
 No reuse of generator row reduction or simulator code."""
 assert len(packet)>=64
 magic,ver,width,num,length,profile,hashv,res=struct.unpack_from('<8Q',packet)
 assert (magic,ver,width,length,profile,res)==(AXQS,2,n+1,len(packet),1,0)
 assert length==64+32*num and num<=16384 and fnv(packet[64:])==hashv
 ops=[struct.unpack_from('<4Q',packet,64+32*i) for i in range(num)]
 # Readout suffix must accumulate each original row, measure its bit and reset.
 suffix=[]
 for a,b in rows:
  suffix += [(4,i,n,0) for i in bits(a)]
  suffix += [(8,n,0,b)]
  if b:suffix.append((5,n,0,0))
 assert len(suffix)<=len(ops)
 prep=ops[:len(ops)-len(suffix)] if suffix else ops
 assert not suffix or ops[len(prep):]==suffix
 forms=[0]*n;offsets=[0]*n;hcoords=[];started=False
 for op,a,b,c in prep:
  assert a<n and c==0
  if op==1:
   assert not started and b==0 and a not in hcoords and forms[a]==offsets[a]==0
   forms[a]=1<<len(hcoords);hcoords.append(a)
  elif op==5:
   started=True;assert b==0;offsets[a]^=1
  elif op==4:
   started=True;assert b<n and a!=b;forms[b]^=forms[a];offsets[b]^=offsets[a]
  else:raise AssertionError(('unsupported prep gate',op))
 d=len(hcoords);assert d==rankinfo['right_kernel_dimension'] and rank_high(forms)==d
 for a,b in rows:
  out=rhs=0
  for i in bits(a):out^=forms[i];rhs^=offsets[i]
  assert out==0 and rhs==b
 # Columns are an explicit independent nullspace basis, possibly different from RREF basis.
 cols=[0]*d
 for i,f in enumerate(forms):
  for j in bits(f):cols[j]|=1<<i
 assert rank_high(cols)==d
 x0=sum(v<<i for i,v in enumerate(offsets))
 assert all((a&x0).bit_count()%2==b for a,b in rows)
 assert all(all((a&v).bit_count()%2==0 for a,b in rows) for v in cols)
 # Uniform H symbols, followed by basis permutations, yield amplitude 2^(-d/2),
 # and the ancilla suffix is deterministic on every point of this affine image.
 return dict(packet_sha256=sha(packet),logical_positions=width,operation_count=num,preparation_gates=len(prep),check_gates=len(suffix),hadamard_count=d,hadamard_coordinates=hcoords,affine_map_rank=rank_high(forms),offset_one_coordinates=indices(x0),image_kernel_columns=[indices(v) for v in cols],all_original_rows_hold_symbolically=True,readout_suffix_exact=True,deterministic_checks=len(rows),coherent_support_power_of_two=d,amplitude='2^(-d/2)',postselection_required=False)
def verify_native_output(raw,n,rows,circuit):
 h=struct.unpack_from('<8Q',raw)
 assert h[0]==AXQO and h[1]==2 and h[2]==n+1 and h[3]==circuit['operation_count'] and h[4]==len(rows) and len(raw)==64+32*len(rows)
 ev=[struct.unpack_from('<4Q',raw,64+32*i) for i in range(len(rows))]
 assert all(q==n and bit==rows[i][1] and flag==1 for i,(step,q,bit,flag) in enumerate(ev))
 return dict(native_result_sha256=sha(raw),tableau_bytes=h[7],tableau_digest=h[5],events=[list(e) for e in ev])
def make_cnf(n,rows):
 clauses=[]
 for a,b in rows:
  support=indices(a)
  assert len(support)<=3, 'this explicit no-auxiliary encoding is restricted to weight <= 3'
  block=[]
  for pattern in itertools.product((0,1),repeat=len(support)):
   if sum(pattern)%2!=b:block.append(tuple(-(v+1) if x else v+1 for v,x in zip(support,pattern)))
  # Direct local truth table equivalence.
  for pattern in itertools.product((0,1),repeat=len(support)):
   val={v+1:x for v,x in zip(support,pattern)}
   assert all(any(val[abs(l)]==int(l>0) for l in c) for c in block)==(sum(pattern)%2==b)
  clauses.extend(block)
 raw=(f'p cnf {n} {len(clauses)}\n'+''.join(' '.join(map(str,c))+(' ' if c else '')+'0\n' for c in clauses)).encode()
 return clauses,raw
def model_check(raw,n,rows,clauses):
 model={}
 for line in raw.decode().splitlines():
  if line.startswith('v '):
   for a in map(int,line.split()[1:]):
    if a:
     assert 1<=abs(a)<=n
     v=abs(a);val=int(a>0)
     assert v not in model or model[v]==val
     model[v]=val
 # Require complete model, rather than silently choosing missing bits.
 assert len(model)==n
 x=sum(v<<(i-1) for i,v in model.items())
 assert all((a&x).bit_count()%2==b for a,b in rows)
 assert all(any(model[abs(l)]==int(l>0) for l in c) for c in clauses)
 return dict(one_coordinates=indices(x),model_verified_against_both_encodings=True)
def solve_once(cnf,proof,consistent,n,rows,clauses):
 p,t=timed([BIN/'cadical-2.1.2','--quiet','--seed=0','--no-binary','--lrat',cnf,proof])
 assert p.returncode==(10 if consistent else 20),(p.returncode,p.stdout,p.stderr)
 if consistent:
  assert b's SATISFIABLE' in p.stdout and not p.stderr
  m=model_check(p.stdout,n,rows,clauses)
  return dict(status='SAT',model=m,solver_stdout_sha256=sha(p.stdout)),p.stdout,b'',t,0
 assert b's UNSATISFIABLE' in p.stdout
 pr=proof.read_bytes();assert pr
 v,vt=timed([BIN/'cake_lpr',cnf,proof])
 assert b'VERIFIED UNSAT' in v.stdout+v.stderr,(v.returncode,v.stdout,v.stderr)
 return dict(status='UNSAT',lrat_sha256=sha(pr),checker_stdout_sha256=sha(v.stdout+v.stderr),checker_output=(v.stdout+v.stderr).decode().strip(),solver_stdout_sha256=sha(p.stdout)),p.stdout,pr,t,vt
def run_case(name,raw,trials):
 d=E/'module2'/name;d.mkdir(parents=True,exist_ok=True);(d/'input.axaf').write_bytes(raw)
 n,rows=read_input(raw);clauses,cnfraw=make_cnf(n,rows);cnf=d/'encoding.cnf';cnf.write_bytes(cnfraw)
 prior=None;raw_stable=None;measure=[]
 with tempfile.TemporaryDirectory() as td:
  proof=Path(td)/'proof.lrat'
  for i in range(trials):
   sample={'trial':i}
   t=time.perf_counter_ns();r=rref(n,rows);sample['gf2_ns']=time.perf_counter_ns()-t
   consistent=r['consistent']
   p,t=timed([BIN/'affine_optimized.x86_64'],input=raw);sample['native_generator_ns']=t
   assert p.returncode==(0 if consistent else 20)
   if consistent:
    packet=p.stdout
    if name=='benchmark_2047':assert packet==(E/'module1/generated.axqs').read_bytes()
    t=time.perf_counter_ns();c=circuit_semantics(packet,n,rows,r);sample['symbolic_circuit_ns']=time.perf_counter_ns()-t
    z,tt=run_expect([BIN/'quantum-tableau-optin'],packet);sample['native_tableau_ns']=tt
    native=verify_native_output(z,n,rows,c)
    check,tt=run_expect([BIN/'affine_certificate_check.x86_64'],raw+z);sample['native_independent_checker_ns']=tt
    assert check==b'AXCHECK OK\n'
    if name=='benchmark_2047':assert z==(INPUT/'benchmark_reference.axqo').read_bytes()
    payloads=(packet,z)
   else:
    cert=p.stdout;assert len(cert)==24 and cert[:8]==b'AXUNSAT\0'
    mask=int.from_bytes(cert[8:],'little');assert mask and mask>>len(rows)==0
    a=b=0
    for j in bits(mask):a^=rows[j][0];b^=rows[j][1]
    assert (a,b)==(0,1)
    check,tt=run_expect([BIN/'affine_certificate_check.x86_64'],raw+cert);sample['native_independent_checker_ns']=tt;assert check==b'AXCHECK OK\n'
    c=None;native=dict(certificate_sha256=sha(cert),contradiction_row_indices=indices(mask),coefficient_xor_zero=True,rhs_xor=1)
    payloads=(cert,b'')
   sol,stdout,lrat,st,ct=solve_once(cnf,proof,consistent,n,rows,clauses);sample['cadical_ns']=st
   if not consistent:sample['cake_lpr_ns']=ct
   deterministic=dict(case=name,input_sha256=sha(raw),cnf_sha256=sha(cnfraw),cnf_clauses=len(clauses),rank_evidence=r,circuit_evidence=c,native_evidence=native,cadical_version='2.1.2',solver_evidence=sol)
   canonical_bytes=canonical(deterministic);stable=(*payloads,stdout,lrat)
   if prior is None:
    prior=canonical_bytes;raw_stable=stable
   else:assert prior==canonical_bytes and raw_stable==stable,(name,i,'non-identical output')
   measure.append(sample)
 (d/'verified_result.json').write_bytes(prior)
 if consistent:
  (d/'generated.axqs').write_bytes(raw_stable[0]);(d/'tableau.axqo').write_bytes(raw_stable[1])
 else:
  (d/'contradiction.cert').write_bytes(raw_stable[0]);(d/'proof.lrat').write_bytes(raw_stable[3])
 (d/'cadical.stdout').write_bytes(raw_stable[2])
 summary={k:stats([x[k] for x in measure]) for k in measure[0] if k!='trial'}
 pretty(d/'timing_summary.json',summary)
 keys=list(measure[0])
 with (d/'timing_samples.csv').open('w',newline='') as f:
  w=csv.DictWriter(f,keys);w.writeheader();w.writerows(measure)
 item=dict(case=name,data_variables=n,equations=len(rows),rank=r['rank'],augmented_rank=r['augmented_rank'],kernel_dimension=r['right_kernel_dimension'],left_kernel_dimension=r['left_kernel_dimension'],left_dependencies=r['left_dependencies'],consistent=consistent,cnf_clauses=len(clauses),native_result='SAT_STATE' if consistent else 'UNSAT_CERTIFICATE',result_sha256=sha(prior),repetitions=trials,all_repeated_deterministic_bytes_identical=True)
 print(item,flush=True)
 return item
def main(trials):
 assert (BIN/'cadical-2.1.2').exists()
 z,t=run_expect([BIN/'cadical-2.1.2','--version'],b'');assert z.strip()==b'2.1.2'
 b=(INPUT/'benchmark_2047.axaf').read_bytes();n,rows=read_input(b)
 c0=(INPUT/'live_cyclic_0.axaf').read_bytes();c1=(INPUT/'live_cyclic_1.axaf').read_bytes();cn,cr=read_input(c0)
 cases=[('benchmark_2047',b),('benchmark_redundant',pack(n,rows+[rows[0]])),('benchmark_contradictory',pack(n,rows+[(rows[0][0],rows[0][1]^1)])),('cyclic_0',c0),('cyclic_1',c1),('cyclic_contradictory',pack(cn,cr[:-1]+[(cr[-1][0],cr[-1][1]^1)]))]
 out=[run_case(name,raw,trials) for name,raw in cases]
 write_json(E/'module2'/'deterministic_summary.json',dict(cases=out,repeated_results=trials*len(out),all_pass=True))
 pretty(E/'module2'/'timing_environment.json',environment())
 print('MODULE 2 PASS',len(out)*trials,flush=True)
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--trials',type=int,default=15);a=p.parse_args();assert a.trials>=2;main(a.trials)
