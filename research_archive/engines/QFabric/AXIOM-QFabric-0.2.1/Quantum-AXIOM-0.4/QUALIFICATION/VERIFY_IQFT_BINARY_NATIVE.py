"""Acceptance-only analytic oracle for a genuine ANF64-native IQFT binary.
No Python quantum executor is shipped or invoked by the native product.
Small vectors are compared with the defining DFT formula, wide outputs
with analytically computable sparse-input Fourier amplitudes.
"""
import cmath, json, math, pathlib, random, struct, subprocess, time, hashlib

ROOT=pathlib.Path(__file__).resolve().parents[1]
BIN=ROOT/'build/r4_6_1/fine_iqft_binary.x86_64'
Q=1<<30
IN=int.from_bytes(b'AXIBIN1\0','little')
OUT=int.from_bytes(b'AXIOUT1\0','little')

def fnv(b):
    h=14695981039346656037
    for v in b:
        h=((h^v)*1099511628211)&((1<<64)-1)
    return h

def packet(n, vals, *, hash_override=None):
    assert len(vals)==1<<n
    body=bytearray(len(vals)*16)
    for k,a in enumerate(vals):
        struct.pack_into('<qq',body,k*16,round(a.real*Q),round(a.imag*Q))
    return struct.pack('<4Q',IN,1,n,fnv(body) if hash_override is None else hash_override)+body

def run(p, timeout=25):
    return subprocess.run([str(BIN)], input=p, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=timeout)

def verify(n, data, expected, *, tolerance=5e-5, full=True):
    p=packet(n,data)
    t=time.monotonic()
    r=run(p)
    assert r.returncode==0,(n,r.returncode,r.stderr)
    assert len(r.stdout)==48+16*(1<<n),(n,len(r.stdout))
    magic,version,width,hashin,hashout,norm=struct.unpack_from('<6Q',r.stdout)
    assert (magic,version,width,hashin)==(OUT,1,n,fnv(p[32:]))
    raw=r.stdout[48:]
    assert hashout==fnv(raw)
    assert abs(norm/Q**2-1) < 0.001,(n,'norm',norm/Q**2)
    state=[complex(*[v/Q for v in struct.unpack_from('<qq',raw,16*k)]) for k in range(len(data))] if full else None
    if full:
        m=max(abs(z-w) for z,w in zip(state,expected))
    else:
        assert isinstance(expected,dict)
        m=max(abs(complex(*[v/Q for v in struct.unpack_from('<qq',raw,16*k)])-z) for k,z in expected.items())
    assert m<tolerance,('amplitude_mismatch',n,m)
    return {'width':n,'max_complex_error':m,'elapsed_s':time.monotonic()-t,'output_fnv':hashout,'norm':norm/Q**2}

def qft_expected(a):
    N=len(a)
    return [sum(z*cmath.exp(-2j*math.pi*j*k/N) for j,z in enumerate(a))/math.sqrt(N) for k in range(N)]

rng=random.Random(202611130462)
small=[]
for n in range(1,9):
    N=1<<n
    vectors=[]
    for j in sorted(set((0,1,N-1,N//2))):
        v=[0j]*N;v[j]=1+0j;vectors.append(v)
    for rep in range(4):
        v=[complex(rng.uniform(-1,1),rng.uniform(-1,1)) for _ in range(N)]
        norm=math.sqrt(sum(abs(z)**2 for z in v))
        vectors.append([z/norm for z in v])
    for v in vectors:
        small.append(verify(n,v,qft_expected(v),tolerance=0.00005))
    print('PASS small arbitrary complex states width',n,'cases',len(vectors),flush=True)

# 20-qubit analytic basis and entangled (2-basis) state inputs. Actual
# 16MiB source packet and full 16MiB output are read by native executable.
n=20; N=1<<n; observations=(0,1,2,3,17,255,65535,123456,N-1)
wide=[]
for entries in [ {0:1+0j}, {873421:1+0j}, {29:1/math.sqrt(2)+0j,1048519:1j/math.sqrt(2)} ]:
    v=[0j]*N
    for j,z in entries.items():v[j]=z
    expected={k:sum(z*cmath.exp(-2j*math.pi*j*k/N) for j,z in entries.items())/math.sqrt(N) for k in observations}
    wide.append(verify(n,v,expected,tolerance=0.00005,full=False))
    print('PASS genuine 20-qubit arbitrary-state source',len(entries),'nonzero basis components',flush=True)

# Same input must give exactly identical output: deterministic fixed-point execution.
p=packet(3,[1+0j]+[0j]*7)
x=run(p); y=run(p)
assert x.returncode==y.returncode==0 and x.stdout==y.stdout

neg=[]
valid=bytearray(p)
for label,broken in [
 ('empty',b''),('short_header',p[:20]),('short_vector',p[:-8]),('trailing',p+b'\0'),
 ('bad_magic',struct.pack('<Q',IN+1)+p[8:]),
 ('bad_version',p[:8]+struct.pack('<Q',2)+p[16:]),
 ('bad_width_zero',p[:16]+struct.pack('<Q',0)+p[24:]),
 ('bad_width_21',p[:16]+struct.pack('<Q',21)+p[24:]),
 ('invalid_hash',p[:24]+struct.pack('<Q',0)+p[32:]),
 ('not_normalized_zero',packet(3,[0j]*8)),
 ('not_normalized_double',packet(3,[1+0j,1+0j]+[0j]*6)),
 ('over_limit',packet(3,[2+0j]+[0j]*7))]:
    r=run(broken)
    assert r.returncode!=0 and r.stdout==b'',(label,r.returncode,len(r.stdout))
    neg.append(label)
print('PASS',len(neg),'native invalid packet/state refusals',flush=True)
report={'status':'PASS','source':'AXIOM ANF64 executable, no foreign language runtime','protocol':'AXIBIN1 to AXIOUT1','small_independent_DFT_oracle_cases':len(small),'wide_20q_sparse_analytic_cases':len(wide),'negative_cases':neg,
 'max_small_complex_error':max(x['max_complex_error'] for x in small),
 'max_wide_complex_error':max(x['max_complex_error'] for x in wide),
 'wide_runs':wide,'observed_widths':list(range(1,9))+[20],
 'native_source_path':'native/apps/resonance/fine_iqft/iqft_binary_main.anf',
 'canonical_executable_sha256':hashlib.sha256(BIN.read_bytes()).hexdigest(),
 'native_runtime':'Linux x86-64 ELF, ANF64 generated, syscalls+mmap, Q30',
 'qualification_limit':'Finite Q30 phase accuracy; a general 20-qubit dense transform is not proof of quantum advantage.'}
(ROOT/'QUALIFICATION'/'IQFT_BINARY_NATIVE_RESULTS.json').write_text(json.dumps(report,indent=2)+'\n')
print('PASS all native arbitrary-state IQFT acceptance tests',len(small)+len(wide)+len(neg))
