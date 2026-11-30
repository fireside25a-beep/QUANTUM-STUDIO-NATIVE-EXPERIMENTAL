#!/usr/bin/env python3
"""Independent verification of actual ANF64 CPU -> shared ring -> native vQPU.
Python is an offline evaluator; executable quantum arithmetic remains ANF64-native.
"""
import cmath, hashlib, json, math, pathlib, struct, subprocess, tempfile, time
ROOT=pathlib.Path(__file__).resolve().parent.parent
PROJECT=ROOT.parent/'Quantum-AXIOM-0.4'
BIN=ROOT/'bin'
SRC=ROOT/'native'/'programs'
RESULTS=ROOT/'release'/'results'
RESULTS.mkdir(parents=True,exist_ok=True)
BASE='\n'.join((p.read_text() for p in (
  ROOT/'native/qfabric_runtime.anf',
)))
TAIL='\n'.join((p.read_text() for p in (
 ROOT/'native/exact_gates_qfabric.anf',
 ROOT/'native/exact_measurement_qfabric.anf',
 PROJECT/'native/apps/state/storage.anf',
 ROOT/'native/tableau_adapted.anf', ROOT/'native/qfabric_storage.anf'
)))
COMPILER=BIN/'anf-qfabric.x86_64'
W=cmath.exp(1j*math.pi/4)

def compile_source(src):
    p=subprocess.run([str(COMPILER)], input=(BASE+'\n'+src+'\n'+TAIL).encode(),capture_output=True,timeout=14)
    assert p.returncode==0 and p.stdout,(p.returncode,p.stderr[:500])
    return p.stdout

def execute(binary,timeout=12):
    with tempfile.TemporaryDirectory() as tmp:
        path=pathlib.Path(tmp)/'cpu_vqpu'
        path.write_bytes(binary);path.chmod(0o755)
        before=time.perf_counter_ns()
        run=subprocess.run([str(path)],capture_output=True,timeout=timeout)
        ms=(time.perf_counter_ns()-before)/1e6
    return run,ms

def decode(data):
    assert len(data)>=80,len(data)
    h=struct.unpack_from('<10Q',data)
    assert h[0]==355110488238 and h[1]==2 and h[2]==3 and h[7]==8,h
    assert len(data)==80+8*32+h[4]*64,(len(data),h)
    d=math.sqrt(2)**h[5]
    coeffs=[struct.unpack_from('<4q',data,80+i*32) for i in range(8)]
    amps=[sum(c[j]*W**j for j in range(4))/d for c in coeffs]
    evs=[struct.unpack_from('<8q',data,80+8*32+j*64) for j in range(h[4])]
    return h,amps,evs

def oracle(m0,m1,phase):
    a=[0j]*8;a[0]=1
    def H(q):
        mask=1<<q
        for i in range(8):
            if (i&mask)==0:
                u,v=a[i],a[i|mask]
                a[i]=(u+v)/math.sqrt(2)
                a[i|mask]=(u-v)/math.sqrt(2)
    def T(q):
        for i in range(8):
            if i&(1<<q):a[i]*=W
    def CX(c,t):
        for i in range(8):
            if (i&(1<<c)) and not (i&(1<<t)):
                j=i|(1<<t)
                a[i],a[j]=a[j],a[i]
    def X(q):
        for i in range(8):
            if not (i&(1<<q)):
                j=i|(1<<q);a[i],a[j]=a[j],a[i]
    def Z(q):
        for i in range(8):
            if i&(1<<q):a[i]=-a[i]
    H(1);CX(1,2)
    if phase:H(0);T(0)
    else:T(0);H(0)
    CX(0,1);H(0)
    for i in range(8):
        if ((i>>0)&1)!=m0 or ((i>>1)&1)!=m1:a[i]=0j
    if m1:X(2)
    if m0:Z(2)
    return a

def selectors(src,bits):
    # Only alter the measurement operand of the two explicit qsubmit calls.
    anchor='# MEASURE Q0 -> C0, Q1 -> C1, RDSEED fresh selectors = 2.'
    start=src.index(anchor)
    stop=src.index('# CPU reads actual completed measurement bits',start)
    part=src[start:stop]
    assert part.count('imm 11 2')==2
    part=part.replace('imm 11 2',f'imm 11 {bits[0]}',1).replace('imm 11 2',f'imm 11 {bits[1]}',1)
    return src[:start]+part+src[stop:]

def validate(data,phase,selected=None):
    h,amps,events=decode(data)
    assert len(events)==2,events
    assert [(x[1],x[2]) for x in events]==[(0,0),(1,1)]
    m0,m1=(events[0][3],events[1][3])
    assert m0 in (0,1) and m1 in (0,1)
    assert h[6]==m0+(m1<<1),(h,m0,m1)
    assert h[3]==9+m0+m1,(h[3],m0,m1)
    assert h[5]==3,h
    if selected is not None:assert (m0,m1)==selected
    assert h[8]==(2 if selected is None else 0),h
    assert h[9]>0
    expected=oracle(m0,m1,phase)
    error=max(abs(a-b) for a,b in zip(amps,expected))
    assert error<1e-12,error
    assert abs(sum(abs(a)**2 for a in amps)-.25)<1e-12
    # Ensure that conditional corrections actually yielded same Q2 quantum payload
    # across four outcomes, not merely correct measurement metadata.
    return dict(outcome=[m0,m1], max_abs_amplitude_error=error,
         cycles=h[9], sha256=hashlib.sha256(data).hexdigest(),
         exact_measurement_event_count=h[4], posted_microops=h[3], rdseed_count=h[8])

record={'name':'AXIOM QFabric 0.2.0 native CPU-side feedforward','cases':[],'refusals':[],'reproducible':{}}
for stem,phase in [('teleport_cpu_feedforward',False),('teleport_phase_cpu_feedforward',True)]:
    original=SRC/(stem+'.anf')
    source=original.read_text()
    rebuilt=compile_source(source)
    canonical=(BIN/(stem.replace('_','-')+'.x86_64')).read_bytes()
    assert rebuilt==canonical,(stem,'source-linked binary differs')
    record['reproducible'][stem]=hashlib.sha256(rebuilt).hexdigest()
    for a in (0,1):
      for b in (0,1):
        compiled=compile_source(selectors(source,(a,b)))
        p,ms=execute(compiled)
        assert p.returncode==0,(stem,a,b,p.returncode,p.stderr[:100])
        row=validate(p.stdout,phase,(a,b));row.update(stem=stem,mode='selected',wall_ms=ms)
        (RESULTS/f'{stem}_branch_{a}{b}.qfr').write_bytes(p.stdout)
        record['cases'].append(row)
    for i in range(16):
        p,ms=execute(rebuilt)
        assert p.returncode==0,(stem,i,p.returncode,p.stderr[:100])
        row=validate(p.stdout,phase)
        row.update(stem=stem,mode='rdseed',index=i,wall_ms=ms)
        (RESULTS/f'{stem}_rdseed_{i:02d}.qfr').write_bytes(p.stdout)
        record['cases'].append(row)
    for name,invalid in [('invalid_selector',source.replace('imm 11 2\ncall qsubmit\n# CPU reads','imm 11 3\ncall qsubmit\n# CPU reads',1)),
                         ('invalid_measurement_qubit',source.replace('imm 8 8\nimm 9 0','imm 8 8\nimm 9 9',1))]:
        assert invalid!=source
        compiled=compile_source(invalid)
        p,ms=execute(compiled)
        assert p.returncode==65 and len(p.stdout)==0,(stem,name,p.returncode,len(p.stdout))
        record['refusals'].append({'program':stem,'case':name,'exit':p.returncode,'stdout_bytes':0})
# Confirm that removing CPU-controlled X causes observable failure for C1=1.
source=(SRC/'teleport_phase_cpu_feedforward.anf').read_text()
selected=selectors(source,(0,1))
mutated=selected.replace('jz teleport_skip_x','jmp teleport_skip_x',1)
assert selected!=mutated
p,ms=execute(compile_source(mutated))
assert p.returncode==0,p.stderr
_,amps,_=decode(p.stdout)
expected=oracle(0,1,True)
error=max(abs(a-b) for a,b in zip(amps,expected))
assert error>0.1,error
record['negative_mutation']={'disable_cpu_conditional_X_changes_quantum_state':True,'max_abs_error_vs_correct_teleport':error}
record['passed_native_execution_cases']=len(record['cases'])
record['passed_invalid_cases']=len(record['refusals'])
record['success']=True
(RESULTS/'CPU_FEEDFORWARD_INDEPENDENT_RESULTS.json').write_text(json.dumps(record,indent=2)+'\n')
print('PASS:',len(record['cases']),'native CPU→shared mmap→vQPU executions; ',len(record['refusals']), 'fail-closed refusals; one feedback mutation detected; two source-linked binaries')
