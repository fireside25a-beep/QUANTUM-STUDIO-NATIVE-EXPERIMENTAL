"""Independent evidence and native executable checks; no production runtime."""
import sys,pathlib,struct,subprocess,ctypes,itertools,json,random,time,signal,os,binascii,hashlib
N=pathlib.Path(__file__).resolve().parents[1]; R=pathlib.Path(sys.argv[1]).resolve()
E=N/'evidence'; B=N/'bin'
def u(b,o):return struct.unpack_from('<Q',b,o)[0]
def run(args,**kw):return subprocess.run(args,capture_output=True,**kw)
def require(cond,info):assert cond,info
sessions=[]
for d in sorted(E.glob('session_0*')):
 vals=struct.unpack('<9Q',(d/'session.receipt').read_bytes());tap,par,bell,hidden,phase,peak,site,residual,nxt=vals
 q=(d/'source.qfm').read_bytes();assert u(q,16)==2048 and u(q,24)==57695 and u(q,32)==4616
 exact=(d/'parity.qfr').read_bytes();assert u(exact,16)==5 and u(exact,56)==32
 coeff=[struct.unpack_from('<4q',exact,80+i*32) for i in range(32)]
 support=[i for i,c in enumerate(coeff) if any(c)]
 expected=[i for i in range(32) if all((((i>>x)^(i>>y)^(i>>z))&1)==b for x,y,z,b in [(0,1,2,tap),(0,2,3,1),(1,3,4,0)])]
 assert support==expected and len(support)==4
 assert all(abs(c[0])==16 and c[1]==c[3]==0 and abs(c[2])==16 for i,c in enumerate(coeff) if i in support)
 assert (d/'parity_replay.receipt').read_bytes()[:16]==b'QJREPLAY'+struct.pack('<Q',1)
 tel=(d/'teleport.qfr').read_bytes();assert u(tel,64)==2
 forced=run([B/f'teleport_replay_{par}{bell&1}{(bell>>1)&1}.x86_64'])
 assert forced.returncode==0
 # Exclude telemetry only: actual random-source count and cycle count.
 assert tel[:64]==forced.stdout[:64] and tel[80:]==forced.stdout[80:]
 assert u((d/'hidden.result').read_bytes(),104)==hidden
 assert u((d/'iqft.result').read_bytes(),72)==peak==tap*262144
 rp=(d/'repair.axqo').read_bytes(); assert u(rp,16)==3072 and u(rp,32)==3072
 rows=[struct.unpack_from('<4Q',rp,64+i*32) for i in range(3072)]
 # Original AXQO rows: instruction, qubit, bit, flags.
 assert all(x[2] in (0,1) for x in rows)
 counts=[sum(x[2] for x in rows[j:j+1024]) for j in (0,1024,2048)]
 assert counts==[0,2,0],(counts,rows[:2])
 assert residual==0 and nxt==(tap^((bell^(bell>>1)^hidden)&1))
 assert struct.unpack('<3I',(d/'vine_output.bin').read_bytes())==(nxt,1,site)
 nextq=(d/'next_spin.axqo').read_bytes(); assert u(nextq,32)==(2048 if nxt else 512)
 for p in ('native_ring.ppm','next_spin.ppm','plaquette.ppm'):
  v=(d/p).read_bytes();assert len(v)==6220817 and v[:17]==b'P6\n1920 1080\n255\n'
 img=(d/'HyperTP_readonly.img').read_bytes();assert img[4608:4632]==(d/'taps.qfcp').read_bytes()
 sessions.append(dict(name=d.name,tap=tap,parity=par,bell=bell,hidden=hidden,phase=phase,peak=peak,site=site,syndrome_counts=counts,next_mode=nxt+1,qfabric_commands=u(q,24),qfabric_events=u(q,32)))
print('Session checks PASS',sessions,flush=True)
# Execute the exact linked native MISA object in an independent assembly harness.
port=N/'ports';cases=[]
def ref(k,n,p,f):
 if n==0:return 0
 if k==1 and f<=1:
  return 1 if p==0 and n<=8 else 2 if p==1 and n<=3072 and f==0 else 3 if p==2 and n<=20 else 0
 if k==2 and p==2 and f==0 and n<=20:return 4 if n==20 else 7
 if k==3 and p==3 and f==2 and 4<=n<=56 and n%2==0:return 5
 if k==4 and n==3072 and p==1 and f==0:return 6
 return 0
for k,n,p,f in itertools.product(range(6),[*range(61),80,2048,3072,3073],range(5),range(4)):
 cases.append((k,n,p,f,ref(k,n,p,f)))
asm=['.intel_syntax noprefix','.text','.global main','main:',' push r12',' push r13',' push r14',' lea r12,[rip+cases]',' mov r13,'+str(len(cases)),'L:',' mov rdi,[r12]',' mov rsi,[r12+8]',' mov rdx,[r12+16]',' mov rcx,[r12+24]',' call qax_misa_route',' cmp rax,[r12+32]',' jne fail',' add r12,40',' dec r13',' jnz L',' xor eax,eax',' jmp end','fail:',' mov eax,1','end:',' pop r14',' pop r13',' pop r12',' ret','.section .rodata','cases:']
asm+=[' .quad '+','.join(map(str,c)) for c in cases];asm+=['.section .note.GNU-stack,"",@progbits']
src=N/'verification/misa_route_test.S';src.write_text('\n'.join(asm)+'\n')
subprocess.run(['gcc','-no-pie',src,port/'misa-x86_64.o','-o',N/'verification/misa_route_test.x86_64'],check=True)
subprocess.run([N/'verification/misa_route_test.x86_64'],check=True)
for arch in ('x86_64','aarch64','riscv64'):
 p=run(['readelf','-h','-s','-r',port/f'misa-{arch}.elf']);assert p.returncode==0 and b'qax_misa_route' in p.stdout
 (E/f'misa_{arch}_elf.log').write_bytes(p.stdout)
print('Native MISA route combinations PASS',len(cases),flush=True)
# Actual native entropy and child-process failure injection.
faults=[]
for name in ('fault_entropy_unavailable','fault_worker_early_exit','fault_entropy_exhausted'):
 p=B/(name+'.x86_64')
 if p.exists():
  start=time.monotonic();z=run([p],timeout=10);assert z.returncode==65 and not z.stdout,(name,z.returncode)
  faults.append(dict(name=name,exit=z.returncode,stdout=len(z.stdout),seconds=time.monotonic()-start))
start=time.monotonic()
z=run([B/'fault_producer_early_exit.x86_64'],timeout=10)
assert z.returncode==73 and not z.stdout
faults.append(dict(name='injected_producer_early_exit',exit=z.returncode,stdout=len(z.stdout),seconds=time.monotonic()-start,scope='inherited stdout and stderr reached EOF; worker did not retain either pipe'))
print('Native fault checks PASS',faults,flush=True)
(E/'qualification.json').write_text(json.dumps(dict(sessions=sessions,route_cases=len(cases),native_faults=faults),indent=2)+'\n')
