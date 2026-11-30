"""Execute gate programs beyond a single ANF64 packet using compact native blocks."""
from reversible import *
def main():
 n=70000;w=[((i+1)*0x9E3779B97F4A7C15)&MASK for i in range(n)]
 ops=[X(i) for i in range(n)]
 for i in range(60003):
  k=i%(n-2);ops.append(CCX(k,k+1,k+2))
 t=time.perf_counter_ns();native=gate_native(w,ops);native_ns=time.perf_counter_ns()-t
 t=time.perf_counter_ns();anf=gate_anf(w,ops);anf_ns=time.perf_counter_ns()-t
 assert native==anf==gate_ref(w,ops)
 assert gate_native(native,ops,True)==w and gate_anf(anf,ops[::-1])==w
 save(ROOT/'evidence/streaming_qualification.json',dict(wires=n,gates=len(ops),output_sha256=sha(pack(anf)),initial_sha256=sha(pack(w)),byte_identical_native_and_anf=True,exact_inverse=True))
 save(ROOT/'evidence/streaming_qualification_timing.json',dict(native_ns=native_ns,anf_ns=anf_ns))
 print('STREAMING PASS',n,len(ops))
if __name__=='__main__':main()
