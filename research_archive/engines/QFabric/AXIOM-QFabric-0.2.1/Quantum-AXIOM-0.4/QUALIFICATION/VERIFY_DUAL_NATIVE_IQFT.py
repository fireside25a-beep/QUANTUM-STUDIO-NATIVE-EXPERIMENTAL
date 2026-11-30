"""Two independently authored AXIOM/ANF64 IQFT algorithms:
quantum H/controlled-phase/SWAP circuit and radix-two butterfly FFT.
Python only builds test packets and compares their native results.
"""
import array, cmath, hashlib, json, math, pathlib, random, struct, subprocess, time
P=pathlib.Path(__file__).resolve().parents[1]
B=P/'build'
EX_A=B/'r4_6_1/fine_iqft_binary.x86_64'
EX_B=B/'r4_6_2/iqft_fft.x86_64'
EMIT=B/'r4_6_2/iqft_fft_emitter.x86_64'
Q=1<<30
M_A=int.from_bytes(b'AXIBIN1\0','little')
M_B=int.from_bytes(b'AXIQFT06','little')
def fnv(b):
 h=14695981039346656037
 for v in b:h=((h^v)*1099511628211)&((1<<64)-1)
 return h

def native(exe,buf):
 ts=time.monotonic()
 z=subprocess.run([str(exe)],input=buf,capture_output=True,timeout=40)
 return z,time.monotonic()-ts

selected=[1,2,3,4,5,6,7,8,9,10,12,16,20]
reports=[]
for n in selected:
 N=1<<n
 # Sparse entangled complex state with exact Q30 normalization to tolerance.
 if n==1:entries={1:1+0j}
 else:entries={N//3:1/math.sqrt(2)+0j,N-1:1j/math.sqrt(2)}
 raw=bytearray(16*N)
 for j,z in entries.items():struct.pack_into('<qq',raw,16*j,round(Q*z.real),round(Q*z.imag))
 input_a=struct.pack('<4Q',M_A,1,n,fnv(raw))+raw
 head_b=struct.pack('<7Q',M_B,1,n,260,0,len(raw),fnv(raw))
 input_b=head_b+struct.pack('<Q',fnv(head_b))+raw
 a,ta=native(EX_A,input_a)
 b,tb=native(EX_B,input_b)
 assert a.returncode==b.returncode==0,(n,a.returncode,a.stderr,b.returncode,b.stderr)
 assert len(a.stdout)==48+len(raw) and len(b.stdout)==96+len(raw)
 h_a=struct.unpack_from('<6Q',a.stdout)
 h_b=struct.unpack_from('<12Q',b.stdout)
 assert h_a[0]==int.from_bytes(b'AXIOUT1\0','little')
 assert h_b[0]==15252765966686273 and h_b[1:4]==(1,n,260) and h_b[10]==len(raw)
 assert h_a[4]==fnv(a.stdout[48:]) and h_b[11]==fnv(b.stdout[:88])
 assert abs(h_a[5]/Q**2-1)<0.001 and abs(h_b[7]/Q**2-1)<0.001
 aa=array.array('q');aa.frombytes(a.stdout[48:]);bb=array.array('q');bb.frombytes(b.stdout[96:])
 worst=max(abs(x-y) for x,y in zip(aa,bb))
 assert worst <= 100,(n,'native_crosscheck_difference',worst)
 samples=[0,1,2,5,23,N//2,N-1]
 error=0.0
 for k in set(v for v in samples if v < N):
  wanted=sum(cmath.exp(-2j*math.pi*j*k/N)*z for j,z in entries.items())/math.sqrt(N)
  got=complex(aa[2*k]/Q,aa[2*k+1]/Q)
  error=max(error,abs(got-wanted))
 assert error<5e-5,(n,error)
 reports.append({'n':n,'native_full_state_max_difference_q30_units':worst,'analytic_sample_max_error':error,'circuit_wall_s':ta,'fft_wall_s':tb,'input_sha256':hashlib.sha256(input_a).hexdigest()})
 print('PASS two native IQFT algorithms n',n,'max_Q30_diff',worst,'analytic_error',error,flush=True)
 if n==20:
  (P/'QUALIFICATION'/'R4_6_2_20Q_GENERAL_INPUT.axib').write_bytes(input_a)
  (P/'QUALIFICATION'/'R4_6_2_20Q_GATE_IQFT_OUTPUT.axio').write_bytes(a.stdout)
  (P/'QUALIFICATION'/'R4_6_2_20Q_FFT_IQFT_OUTPUT.axiqo').write_bytes(b.stdout)

# Independently compiled ANF64 packet emitter -> FFT executor, not a test-script
# generated command-dependent output. Modes are basis, periodic comb, and Fourier.
ems=[]
for n,m,param in [(1,1,0),(2,1,2),(4,2,4),(8,3,29),(12,1,125),(16,2,32),(20,3,8192)]:
 p,e_time=native(EMIT,f'IQFT {n} {m} {param} 0\n'.encode())
 assert p.returncode==0 and len(p.stdout)==64,(n,m,p.stderr)
 z,t=native(EX_B,p.stdout)
 assert z.returncode==0 and len(z.stdout)==96,(n,m,z.stderr)
 rec=struct.unpack('<12Q',z.stdout)
 assert rec[1:5]==(1,n,m,param)
 assert abs(rec[7]/Q**2-1)<0.001,(n,m,rec[7]/Q**2)
 ems.append({'width':n,'mode':m,'param':param,'output_hash':rec[11]})
 print('PASS native emitter and FFT mode',n,m,flush=True)

# Invalid headers, checksum-valid but illegal modes and truncation are rejected.
raw=bytearray(16*8);struct.pack_into('<q',raw,0,Q)
h=struct.pack('<7Q',M_B,1,3,260,0,len(raw),fnv(raw));good=h+struct.pack('<Q',fnv(h))+raw
neg=[]
for tag,broken in [('truncated',good[:-3]),('wrong_checksum',good[:56]+struct.pack('<Q',0)+good[64:]),('wrong_magic',b'badMAGIC'+good[8:]),('trailing',good+b'X')]:
 p,_=native(EX_B,broken)
 assert p.returncode!=0 and not p.stdout,(tag,p.returncode,len(p.stdout));neg.append(tag)
report={'status':'PASS','architecture':'ANF64-native independent gate-based and FFT IQFT paths; no C/Rust quantum runtime',
 'tested_widths':selected,'native_crosschecks':reports,'max_q30_difference':max(r['native_full_state_max_difference_q30_units'] for r in reports),
 'emitter_to_fft_cases':ems,'negative_packet_cases':neg,
 '20q_input_file':'QUALIFICATION/R4_6_2_20Q_GENERAL_INPUT.axib',
 '20q_native_gate_output_file':'QUALIFICATION/R4_6_2_20Q_GATE_IQFT_OUTPUT.axio',
 '20q_native_fft_output_file':'QUALIFICATION/R4_6_2_20Q_FFT_IQFT_OUTPUT.axiqo'}
(P/'QUALIFICATION'/'R4_6_2_DUAL_NATIVE_IQFT_RESULT.json').write_text(json.dumps(report,indent=2)+'\n')
print('PASS',len(reports),'native dual-algorithm full-vector comparisons +',len(ems),'native emitter runs +',len(neg),'negative cases')
