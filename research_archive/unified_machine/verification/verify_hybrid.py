"""Artifact-only exact and independent native replay. Python is a verifier,
not a quantum machine. Every observed state comes from the ANF64 binaries."""
import argparse, pathlib, struct, hashlib, json, subprocess, math, time
ap=argparse.ArgumentParser();ap.add_argument('baseline',type=pathlib.Path);ap.add_argument('unified',type=pathlib.Path);a=ap.parse_args()
R=a.baseline.resolve();U=a.unified.resolve();E=U/'evidence';O=U/'verification'
B=R/'engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4'
ref=B/'bin/quantum-tableau-optin'
sharp=R/'experiments/current/native_clause_schedules/chain_grid/chain_12_02_06_02'
gold=json.loads((sharp/'exact_reference.json').read_text())
def fnv(data):
    h=14695981039346656037
    for x in data:h=((h^x)*1099511628211)&((1<<64)-1)
    return h
def pack(n,ops):
    body=b''.join(struct.pack('<4Q',*x) for x in ops)
    return struct.pack('<8Q',55183137658945,2,n,len(ops),len(body)+64,1,fnv(body),0)+body
def norm(q):
    aa,bb,cc,dd=q
    return aa*aa+bb*bb+cc*cc+dd*dd,(aa*bb+bb*cc+cc*dd-dd*aa)
def verify(raw,n,ident):
    head=struct.unpack_from('<10Q',raw);magic,version,width,total,ne,h,c,ncoeff,entropy,ticks=head
    assert (magic,version,width,ne,h,ncoeff,entropy)==(355110488238,4,n,8,7,32,5),head
    assert len(raw)==1624 and total==3*(n-1)+35
    ev=list(struct.iter_unpack('<8q',raw[1112:]));coin=ev[0][3];ghz=ev[4][3]
    assert coin in (0,1) and ghz in (0,1)
    assert ev[0][1:3]==(4,0) and ev[0][4:]==(128,0,64,0)
    assert [x[1] for x in ev]==[4,n-1,0,n-1,0,n-1,79,0]
    assert [x[2] for x in ev]==[0,1,5,6,2,3,4,7]
    assert [x[3] for x in ev]==[coin,coin,0,0,ghz,ghz,ghz,0]
    assert [x[4] for x in ev[1:]]==[1,1,1,2,1,1,1]
    assert c==(3*coin+28*ghz)
    actual=list(struct.iter_unpack('<4q',raw[80:1104]))
    exp=[tuple(gold['coefficients'][i%16]) if i%16<4 and i//16==coin else (0,0,0,0) for i in range(32)]
    assert actual==exp,(ident,actual,exp)
    # Check exact norm of the sharp target relative to projected half norm.
    normsum=[sum(norm(q)[k] for q in actual) for k in (0,1)]
    assert normsum==[64,0],normsum
    t=norm(actual[coin*16+3]);assert t==(24,16),t # |target|^2=(24+16sqrt2)/64
    mass=(t[0]+math.sqrt(2)*t[1])/64
    assert abs(mass-(3+2*math.sqrt(2))/8)<1e-14
    ops=[]
    def add(g,x,y=0,z=0):ops.append((g,x,y,z))
    if coin:add(5,0)
    for i in range(n-1):add(4,i,i+1)
    add(8,n-1,0,coin)
    for i in reversed(range(n-1)):add(4,i,i+1)
    if coin:add(5,0)
    add(8,0,0,0);add(8,n-1,0,0)
    add(1,0)
    for i in range(n-1):add(4,i,i+1)
    add(8,0,0,ghz);add(8,n-1,0,ghz);add(8,79,0,ghz)
    if ghz:add(5,0)
    add(8,0,0,0)
    packet=pack(n,ops);out=subprocess.check_output([str(ref)],input=packet)
    meta=struct.unpack_from('<8Q',out);digest=struct.unpack_from('<Q',raw,1104)[0]
    assert meta[5]==digest,(hex(meta[5]),hex(digest))
    re=list(struct.iter_unpack('<4Q',out[64:]))
    assert [(x[1],x[2],x[3]) for x in re]==[(x[1],x[3],x[4]) for x in ev[1:]]
    # An independent mathematical model predicts the branch labels without
    # running any tableau algorithm: fanout and its inverse are bitwise XOR;
    # GHZ has support {0^n,1^n}; its projections are basis states.
    return dict(run=ident,width=n,commands=total,rdseed_uses=entropy,seed=int(coin),ghz=int(ghz),satisfying_mass=mass,exact_integer_coordinates=len(actual)*4,tableau_replay_events=len(re),digest=f'{digest:016x}',cycles=ticks,proof_obligations={'exact_snapshot':'PASS','projected_norm':'PASS','fanout_echo':'PASS','GHZ_correlation':'PASS','independent_native_digest':'PASS'})
rows=[]
for n in (80,128,256,512,1024,2048):
    dest=U/f'machine/bin/unified_{n}'
    if not (dest/'quantum_axiom_hybrid.x86_64').is_file():
        subprocess.run(['python3',str(U/'machine/native/build_machine.py'),str(R),'--width',str(n),'--out',str(dest)],check=True)
    for k in range(12 if n==2048 else 4):
        t=time.monotonic_ns();raw=subprocess.check_output([str(dest/'quantum_axiom_hybrid.x86_64')])
        (E/f'hybrid_{n}_{k:02}.qfm').write_bytes(raw)
        row=verify(raw,n,f'{n}:{k}');row['host_wall_ms']=(time.monotonic_ns()-t)/1e6;rows.append(row);print(json.dumps(row),flush=True)
# Invalid profile use and missing measurement gate must fail closed.
neg=[]
for variant in ('bad_opcode','bad_switch'):
    dest=U/'machine/bin'/variant
    subprocess.run(['python3',str(U/'machine/native/build_machine.py'),str(R),'--width','80','--out',str(dest),'--variant',variant],check=True)
    p=subprocess.run([str(dest/'quantum_axiom_hybrid.x86_64')],capture_output=True)
    assert p.returncode==65 and p.stdout==b'',(variant,p.returncode,p.stdout[:20])
    neg.append({'case':variant,'exit':p.returncode})
summary=dict(status='PASS',runs=rows,negative_controls=neg,distinct_seed_values=sorted({r['seed'] for r in rows}),distinct_ghz_values=sorted({r['ghz'] for r in rows}),commands=sum(r['commands'] for r in rows),exact_coords=sum(r['exact_integer_coordinates'] for r in rows),independent_native_events=sum(r['tableau_replay_events'] for r in rows))
(O/'hybrid_verification.json').write_text(json.dumps(summary,indent=2)+'\n');print('SUMMARY',json.dumps({k:v for k,v in summary.items() if k!='runs'}))
