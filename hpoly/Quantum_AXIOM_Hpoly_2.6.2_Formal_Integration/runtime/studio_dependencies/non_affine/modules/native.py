from pathlib import Path
import ctypes as C,struct,subprocess,time,hashlib,json,os,sys
if hasattr(sys,"set_int_max_str_digits"):sys.set_int_max_str_digits(0)
ROOT=Path(__file__).resolve().parents[1]
MASK=(1<<64)-1
U=C.c_uint64
P=C.POINTER(U)
L=C.CDLL(os.environ.get('QAX_NATIVE_LIBRARY',str(ROOT/'bin/libqax_frontier.so')))
def bind(name,args,out=U):
 f=getattr(L,name);f.argtypes=args;f.restype=out;return f
counts=bind('qax_counts',[U,U,P,P])
trans=bind('qax_xor_transition',[U,P,U,U,P])
gates=bind('qax_gates',[P,U,P,U,U])
branch=bind('qax_branch',[C.c_double,C.c_double,C.c_double,C.POINTER(C.c_double)],None)
def array(vals):
 a=list(vals);return (U*len(a))(*a)
def pack(vals):
 a=list(vals);return struct.pack('<'+str(len(a))+'Q',*a)
def undata(raw):
 assert len(raw)%8==0;return list(struct.unpack('<'+str(len(raw)//8)+'Q',raw))
def run(args,raw=None):
 t=time.perf_counter_ns();p=subprocess.run([str(a) for a in args],input=raw,capture_output=True);return p,time.perf_counter_ns()-t
def sha(b):return hashlib.sha256(b).hexdigest()
def canonical(x):return (json.dumps(x,sort_keys=True,separators=(',',':'))+'\n').encode()
def save(p,x):p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(canonical(x))
def gate_native(words,ops,reverse=False):
 w=array(words);g=array(z for op in ops for z in op)
 rc=gates(w,len(w),g,len(ops),int(reverse));assert rc==0,rc
 return list(w)
def _anf_packet(words,ops):
 p,t=run([ROOT/'bin/reversible64.x86_64'],pack([1262566993,len(words),len(ops),*words,*[z for op in ops for z in op]]))
 assert p.returncode==0,(p.returncode,p.stderr)
 return undata(p.stdout)
def gate_anf(words,ops):
 # Preserve the original ANF64 packet ABI while allowing arbitrary program sizes:
 # each block has a compact wire map, and its output feeds the next block.
 # The same streaming rule works when the sequence is reversed.
 if len(words)<=65536 and len(ops)<=120000 and 24+8*len(words)+32*len(ops)<=4194304:
  return _anf_packet(words,ops)
 w=list(words);block=[];used=set()
 def flush():
  nonlocal block,used
  if not block:return
  keys=sorted(used);mapping={k:i for i,k in enumerate(keys)}
  local=[]
  for op,a,b,t in block:
   local.append((op,mapping[a] if op>=2 else 0,mapping[b] if op==3 else 0,mapping[t]))
  v=_anf_packet([w[k] for k in keys],local)
  for k,x in zip(keys,v):w[k]=x
  block=[];used=set()
 for q in ops:
  op,a,b,t=q;assert op in (1,2,3)
  if op==1:assert a==b==0
  elif op==2:assert b==0 and a!=t
  else:assert len({a,b,t})==3
  ids={t}|({a} if op>=2 else set())|({b} if op==3 else set())
  assert all(0<=k<len(w) for k in ids)
  next_count=len(used)+len(ids-used)
  if block and (len(block)>=120000 or next_count>65536 or 24+8*next_count+32*(len(block)+1)>4194304):flush()
  block.append(q);used.update(ids)
 flush()
 return w
def native_counts(edges,n):
 a=array(z for e in edges for z in e);limbs=max(1,(n+64)//64)
 out=(U*(len(edges)*limbs))()
 t=time.perf_counter_ns();rc=counts(len(edges),limbs,a,out);dt=time.perf_counter_ns()-t
 assert rc==0,rc
 vals=[sum(int(out[i*limbs+j])<<(64*j) for j in range(limbs)) for i in range(len(edges))]
 return vals,a,dt

frontier_step=bind('qax_frontier_step',[U,P,P,P,P,P])
def mask_words(x,limbs):
 return array((x>>(64*j))&MASK for j in range(limbs))
def step_native(limbs,s,h,closing,after):
 out=(U*limbs)()
 res=frontier_step(limbs,mask_words(s,limbs),h,closing,after,out)
 assert res in (0,1)
 if res:return None
 return sum(int(w)<<(64*j) for j,w in enumerate(out))
