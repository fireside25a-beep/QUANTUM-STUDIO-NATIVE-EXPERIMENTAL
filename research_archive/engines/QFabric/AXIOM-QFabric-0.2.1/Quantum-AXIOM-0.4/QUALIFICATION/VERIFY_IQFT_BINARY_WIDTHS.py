"""Analytical amplitude checks for native ANF64 IQFT at every intermediate width."""
import hashlib, json, math, pathlib, struct, subprocess, time, cmath
ROOT=pathlib.Path(__file__).resolve().parents[1]
EXE=ROOT/'build/r4_6_1/fine_iqft_binary.x86_64'
Q=1<<30
MAGIC_IN=int.from_bytes(b'AXIBIN1\0','little')
MAGIC_OUT=int.from_bytes(b'AXIOUT1\0','little')
def fnv(b):
 h=14695981039346656037
 for v in b:h=((h^v)*1099511628211)&((1<<64)-1)
 return h
reports=[]
for n in range(9,20):
 N=1<<n; idx=N//3+3
 raw=bytearray(N*16)
 struct.pack_into('<q',raw,16*idx,Q)
 data=struct.pack('<4Q',MAGIC_IN,1,n,fnv(raw))+raw
 started=time.monotonic()
 x=subprocess.run([str(EXE)],input=data,capture_output=True,timeout=30)
 assert x.returncode==0 and len(x.stdout)==48+len(raw),(n,x.returncode,len(x.stdout),x.stderr)
 hdr=struct.unpack_from('<6Q',x.stdout)
 assert hdr[:4]==(MAGIC_OUT,1,n,fnv(raw))
 out=x.stdout[48:]
 assert hdr[4]==fnv(out)
 assert abs(hdr[5]/Q**2-1)<0.001
 samples=[0,1,2,3,17,N//5,N-1]
 worst=0.0
 for k in samples:
  r,i=struct.unpack_from('<qq',out,k*16)
  got=complex(r/Q,i/Q)
  want=cmath.exp(-2j*math.pi*idx*k/N)/math.sqrt(N)
  worst=max(worst,abs(got-want))
 assert worst<0.00005,(n,worst)
 reports.append({'width':n,'source_basis':idx,'sampled_outputs':len(samples),'max_error':worst,'wall_s':time.monotonic()-started,'input_sha256':hashlib.sha256(data).hexdigest(),'output_sha256':hashlib.sha256(x.stdout).hexdigest()})
 print('PASS width',n,'input basis',idx,'max error',worst,flush=True)
(ROOT/'QUALIFICATION'/'IQFT_BINARY_WIDTHS_RESULTS.json').write_text(json.dumps(reports,indent=2)+'\n')
print('PASS all 11 intermediate widths n=9..19, with Q30 input and exact native output packets')
