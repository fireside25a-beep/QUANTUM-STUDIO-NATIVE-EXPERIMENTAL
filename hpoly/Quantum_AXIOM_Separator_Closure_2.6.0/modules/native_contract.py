"""Native arithmetic (LLVM-produced machine code); Python is host marshaling."""
from pathlib import Path
import ctypes as C,sys,os,time,json,hashlib
if hasattr(sys,'set_int_max_str_digits'):sys.set_int_max_str_digits(0)
ROOT=Path(__file__).resolve().parents[1]
MASK=(1<<64)-1;U=C.c_uint64;P=C.POINTER(U)
L=C.CDLL(str(ROOT/'bin/libqax_contraction.so'))
def bind(name,args):
 f=getattr(L,name);f.argtypes=args;f.restype=U;return f
mul=bind('qax_mul',[P,P,P,U]);add=bind('qax_add',[P,P,P,U])
project=bind('qax_project',[U,U]);contract=bind('qax_contract',[U,U,U,P,P,P,P,P]);marginal=bind('qax_marginal',[U,U,P,P])
def arr(values):
 a=list(values);return (U*len(a))(*a)
def words(x,k):
 assert 0<=x<1<<(64*k)
 return [(x>>(64*j))&MASK for j in range(k)]
def decode(a,k):
 assert len(a)%k==0
 return [sum(int(a[i+j])<<(64*j) for j in range(k)) for i in range(0,len(a),k)]
def op(a,b,k,fn=mul):
 v=(U*k)();rc=fn(v,arr(words(a,k)),arr(words(b,k)),k)
 assert rc==0,rc
 return decode(v,k)[0]
def native_bucket(scope,factors,limbs):
 rows=1<<len(scope);assert 1<rows<=MASK
 # A materialized addressable table must fit the unsigned native row ABI.
 # No input variable count or logical wire cutoff is imposed.
 index={v:j for j,v in enumerate(scope)}
 masks=[];offsets=[];data=[];off=0
 for f in factors:
  ss=f['scope'];vv=f['values']
  pos=[index[v] for v in ss];assert pos==sorted(pos) and len(vv)==1<<len(ss)
  masks.append(sum(1<<j for j in pos));offsets.append(off);off+=len(vv)
  data.extend(w for value in vv for w in words(value,limbs))
 out=(U*(rows*limbs))();tmp=(U*limbs)();mout=(U*((rows//2)*limbs))()
 a=arr(masks);b=arr(offsets);c=arr(data)
 start=time.perf_counter_ns()
 rc=contract(limbs,rows,len(factors),a,b,c,out,tmp);assert rc==0,rc
 rc=marginal(limbs,rows//2,out,mout);assert rc==0,rc
 ns=time.perf_counter_ns()-start
 return decode(out,limbs),decode(mout,limbs),ns
def canonical(x):return (json.dumps(x,sort_keys=True,separators=(',',':'))+'\n').encode()
def save(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(canonical(x))
def sha(b):return hashlib.sha256(b).hexdigest()
def qualifier():
 # Nontrivial carries, all-zero, all-one, overflow and multiword multiplication.
 tests=0;faults=[]
 for k in (1,2,3,8,33):
  for i in range(80):
   a=int.from_bytes(hashlib.shake_256(f'a{k}:{i}'.encode()).digest(k*8),'little')
   b=int.from_bytes(hashlib.shake_256(f'b{k}:{i}'.encode()).digest(k*8),'little')
   if i%4==0:a>>=32*k;b>>=32*k
   if i%7==0:a=0
   if i%11==0:b=1
   for f,expect in [(mul,a*b),(add,a+b)]:
    o=(U*k)();r=f(o,arr(words(a,k)),arr(words(b,k)),k)
    if expect>=1<<(64*k):assert r==66
    else:assert r==0 and decode(o,k)==[expect]
    tests+=1
 for k in range(8):
  for i in range(1<<k):
   for m in range(1<<k):
    want=sum(((i>>j)&1)<<t for t,j in enumerate(x for x in range(k) if m>>x&1))
    assert project(i,m)==want;tests+=1
 o=(U*1)();assert mul(o,arr([1]),arr([1]),0)==65
 return dict(arithmetic_and_projection_checks=tests,overflow_and_invalid_refused=True)
