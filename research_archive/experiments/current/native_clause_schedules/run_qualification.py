#!/usr/bin/env python3
"""Native ANF64-Q and AXQIR qualification. Host code emits source and independently
checks actual native outputs; it is not a quantum engine or a SAT decider."""
from pathlib import Path
import argparse,cmath,math,struct,json,subprocess,time,hashlib,itertools,csv,errno,shutil
from concurrent.futures import ThreadPoolExecutor

def canonical(clauses):
    return tuple(sorted(set(tuple(sorted(set(c),key=lambda x:(abs(x),x))) for c in clauses if not any(-v in c for v in c))))
def violation(x,c):return not any(bool(x>>(abs(v)-1)&1)==(v>0) for v in c)
def op(g,*q):return [(g,*q)]
def inv(seq):return [('TDG' if g=='T' else 'T' if g=='TDG' else g,*q) for g,*q in reversed(seq)]
def phase(q,r):
    r%=8
    return op('T',q)*r if r<=4 else op('TDG',q)*(8-r)
def ccz(a,b,c):return op('CCZ',a,b,c)
def ccx(a,b,c):return op('H',c)+ccz(a,b,c)+op('H',c)
def cphase(a,b,r,flag):
    r%=8
    if r==0:return []
    if r%2==0:
        s=r//2
        return phase(a,s)+phase(b,s)+op('CX',a,b)+phase(b,-s)+op('CX',a,b)
    f=ccx(a,b,flag);return f+phase(flag,r)+inv(f)
def clause_gate(c,g,n):
    r=(-g//2)%8
    if not r:return []
    q=[abs(x)-1 for x in c]; flips=sum((op('X',x-1) for x in c if x>0),[])
    if len(q)==1:s=phase(q[0],r)
    elif len(q)==2:s=cphase(*q,r,n+1)
    elif len(q)==3:
        if r==4:s=ccz(*q)
        else:
            f=ccx(q[0],q[1],n)
            s=f+cphase(n,q[2],r,n+1)+inv(f)
    else:raise ValueError('invalid clause width')
    return flips+s+flips
def schedule(n,clauses,layers):
    s=sum((op('H',i) for i in range(n)),[])
    for gs,bs in layers:
        for c,g in zip(clauses,gs):s+=clause_gate(c,g,n)
        for j,b in enumerate(bs):
            if b%8:s+=op('H',j)+phase(j,b)+op('H',j)
    return s

def lower_r3(s):
    result=[]
    for g,*q in s:
        if g!='CCZ':result.append((g,*q));continue
        a,b,c=q
        t=op('T',a)+op('T',b)+op('T',c)
        for j,k in ((a,b),(a,c),(b,c)):t+=op('CX',j,k)+op('TDG',k)+op('CX',j,k)
        result+=t+op('CX',a,c)+op('CX',b,c)+op('T',c)+op('CX',b,c)+op('CX',a,c)
    return result

# Independent direct diagonal/mixer reference in Z[w]/(w^4+1).
# No reversible compiler gate sequence is consumed here.
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def mul_w(a,r):
    out=[0]*4
    for j,v in enumerate(a):
        k=(j+r)%8
        out[k%4]+=v if k<4 else -v
    return tuple(out)
def exact(n,cs,layers):
    a=[(1,0,0,0)]*(1<<n);h=n
    for gs,bs in layers:
        a=[mul_w(v,sum(-g//2 for c,g in zip(cs,gs) if violation(x,c))) for x,v in enumerate(a)]
        for q,b in enumerate(bs):
            if not b%8:continue
            for x in range(1<<n):
                if x>>q&1:continue
                y=x|(1<<q);u,v=a[x],a[y];k=add(u,v);l=mul_w(sub(u,v),b)
                a[x],a[y]=add(k,l),sub(k,l)
            h+=2
    return a,h
W=cmath.exp(1j*math.pi/4)
def amp(a,h):return sum(v*W**j for j,v in enumerate(a))/(math.sqrt(2)**h)
def cases():
    for mask in range(8):
        cs=canonical([tuple(-(j+1) if mask>>j&1 else j+1 for j in range(3))])
        for g in range(0,16,2):
            for k,bs in enumerate([(0,0,0),(1,0,0),(5,0,7)]):
                yield f'signed_{mask:02d}_{g:02d}_{k}',3,cs,[(tuple([g]),bs)]
    for b in range(16):yield f'mixer_{b:02d}',1,(),[((),(b,))]
    for n in range(1,11):
        for mask in (0,(1<<n)-1):
            cs=canonical([(i if mask>>(i-1)&1 else -i,)*3 for i in range(1,n+1)])
            yield f'forced_{n:02d}_{mask:04x}',n,cs,[((12,)*len(cs),(2,)*n)]
    for i in range(14):
        n=3+i%4
        cs=canonical([(1,2,3),(-1,2,-3),(1,-2,3),(2,-n),(-2,),(n,)] if i!=13 else [(1,),(-1,)])
        yield f'overlap_{i:02d}',n,cs,[(tuple(2*((i+j)%8) for j in range(len(cs))),tuple((i+j)%8 for j in range(n)))]
    for p in range(2,7):
        n=5;cs=canonical([(1,2,-3),(2,4,5),(-1,-4),(-2,3,5)])
        yield f'deep_{p:02d}',n,cs,[(tuple(2*((p+j+k)%8) for j in range(len(cs))),tuple((j+k)%8 for j in range(n))) for k in range(p)]

def chain_grid():
    cs=canonical([(1,1,1),(-1,2,2)])
    for g1,g2,b1,b2 in itertools.product(range(0,16,2),range(0,16,2),range(8),range(8)):
        yield f'chain_{g1:02d}_{g2:02d}_{b1:02d}_{b2:02d}',2,cs,[((g1,g2),(b1,b2))]

def cmd(args,stdin=None):
    for attempt in range(10):
        try:
            p=subprocess.run([str(x) for x in args],input=stdin,capture_output=True,timeout=60);break
        except OSError as e:
            if e.errno!=errno.ETXTBSY or attempt==9:raise
            time.sleep(.02*(attempt+1))
    if p.returncode:raise RuntimeError((args,p.returncode,p.stderr[:500],p.stdout[:500]))
    return p.stdout
def write(p,b,mode=None):
    p.write_bytes(b)
    if mode:p.chmod(mode)
def sha(p):return hashlib.file_digest(p.open('rb'),'sha256').hexdigest()

def main():
    ap=argparse.ArgumentParser();ap.add_argument('--root',type=Path,required=True);ap.add_argument('--out',type=Path,required=True);ap.add_argument('--family',choices=['standard','chain_grid'],default='standard');ap.add_argument('--resume',action='store_true');a=ap.parse_args()
    R=a.root.resolve();O=a.out.resolve();O.mkdir(parents=True,exist_ok=a.resume)
    Q=R/'engines/QFabric/AXIOM-QFabric-0.2.1';QF=Q/'qfabric';B=Q/'Quantum-AXIOM-0.4'
    R3=R/'engines/Quantum_AXIOM/R3_Native_Checkpoint/Quantum-AXIOM'
    compiler=O/'anf-qfabric.x86_64';write(compiler,cmd([B/'engine/native/selfhost/anf_stage3.x86_64'],(QF/'native/anf_qfabric_compiler.anf').read_bytes()),0o755)
    assert compiler.read_bytes()==(QF/'bin/anf-qfabric.x86_64').read_bytes()
    axqir=O/'axqirc.x86_64'; r3_units=[R3/f'native/axqir/{p}.anf' for p in ('parse','support','machine','dense','data')];write(axqir,cmd([R3/'engine/native/selfhost/anf_stage3.x86_64'],b''.join(p.read_bytes() for p in r3_units)),0o755)
    assert axqir.read_bytes()==(R3/'build/r3/axqirc.x86_64').read_bytes()
    run3=R3/'engine/native/dense/bin/native_q_execute'
    pre=(QF/'native/qfabric_runtime.anf').read_text()
    post='\n'.join(p.read_text() for p in (QF/'native/exact_gates_qfabric.anf',QF/'native/exact_measurement_qfabric.anf',B/'native/apps/state/storage.anf',QF/'native/tableau_adapted.anf',QF/'native/qfabric_storage.anf'))
    def go(case):
        name,n,cs,layers=case; d=O/name
        if a.resume and (d/'receipt.json').exists():return json.loads((d/'receipt.json').read_text())
        if a.resume and d.exists():shutil.rmtree(d)
        d.mkdir();s=schedule(n,cs,layers);ref,rh=exact(n,cs,layers); expected=[amp(c,rh) for c in ref]
        satprob=sum(abs(v)**2 for x,v in enumerate(expected) if all(not violation(x,c) for c in cs))
        if a.family=='chain_grid':assert satprob<=0.75+1e-12,(name,satprob)
        write(d/'formula.cnf',(f'p cnf {n} {len(cs)}\n'+''.join(' '.join(map(str,c))+' 0\n' for c in cs)).encode())
        (d/'schedule.json').write_text(json.dumps({'n':n,'canonical_clauses':cs,'layers':layers,'phase_alphabet':'even clause index; arbitrary mixer index'},indent=2)+'\n')
        (d/'exact_reference.json').write_text(json.dumps({'h':rh,'coefficients':ref,'satisfying_mass':satprob})+'\n')
        hcount=sum(g=='H' for g,*q in s);row={'case':name,'data_qubits':n,'width':n+2,'clauses':len(cs),'layers':len(layers),'qfabric_hadamards':hcount,'ideal_mass':satprob}
        # QFabric's existing exact profile rejects >12 H and widths >8 in the original engine.
        # The R3 branch below executes *all* cases, including cases beyond that profile.
        if n+2<=8 and hcount<=12:
            src='label cpu_program\nqfabric\n'+''.join('q'+g.lower()+' '+' '.join('Q'+str(x) for x in q)+'\n' for g,*q in s)+'jmp finish_cpu\nlabel configured_width\ndq '+str(n+2)+'\nlabel configured_profile\ndq 0\n'
            (d/'circuit.anf').write_text(src);full=pre+'\n'+src+'\n'+post
            if a.family=='standard':(d/'circuit.full.anf').write_text(full)
            start=time.perf_counter_ns();elf=d/'circuit.x86_64';write(elf,cmd([compiler],full.encode()),0o755);raw=cmd([elf]);write(d/'result.qfr',raw)
            head=struct.unpack_from('<10Q',raw);assert head[:3]==(355110488238,2,n+2) and head[4]==0 and head[5]==hcount and head[7]==1<<(n+2) and len(raw)==80+32*head[7],(name,head)
            factor=1<<((hcount-rh)//2);assert hcount>=rh and (hcount-rh)%2==0
            actual=[struct.unpack_from('<4q',raw,80+32*i) for i in range(head[7])]
            corrected=[tuple(factor*x for x in c) for c in ref]+[(0,0,0,0)]*(head[7]-(1<<n))
            assert actual==corrected,(name,'exact mismatches',actual[:8],corrected[:8])
            row.update(qfabric='PASS',qfabric_coefficients=len(actual)*4,qfabric_ms=(time.perf_counter_ns()-start)/1e6)
        else:row.update(qfabric='PROFILE_NOT_APPLICABLE')
        t=lower_r3(s);src=f'AXQIR 1 DENSE {n+2} 1 0\n'+''.join(f'{g} {q[0]} {q[1] if len(q)>1 else 0} 0\n' for g,*q in t)+'END\n'; (d/'circuit.axqir').write_text(src)
        start=time.perf_counter_ns();pkt=d/'circuit.qvb';write(pkt,cmd([axqir],src.encode()));raw=cmd([run3,pkt]);write(d/'native_q30.log',raw)
        actual={}
        for l in raw.decode().splitlines():
            if l.startswith('QVU_AMP'):
                i,re,im=[int(x.split('=')[1]) for x in l.split()[1:]];actual[i]=complex(re,im)/(1<<30)
        assert actual,(name,'empty Q30 state')
        err=max(abs(actual.get(x,0)-v) for x,v in enumerate(expected));leak=sum(abs(v)**2 for x,v in actual.items() if x>=1<<n);norm=abs(sum(abs(v)**2 for v in actual.values())-1)
        assert err<1e-4 and leak<1e-6 and norm<1e-4,(name,err,leak,norm)
        row.update(r3='PASS',r3_gates=len(t),r3_hadamards=sum(g=='H' for g,*q in t),r3_amplitudes=1<<n,max_abs_error=err,ancilla_leak=leak,norm_defect=norm,r3_ms=(time.perf_counter_ns()-start)/1e6)
        (d/'receipt.json').write_text(json.dumps(row,indent=2)+'\n');return row
    cs=list(cases() if a.family=='standard' else chain_grid());rows=[]
    with ThreadPoolExecutor(max_workers=4) as ex:
        for r in ex.map(go,cs):rows.append(r);print(json.dumps(r),flush=True)
    (O/'results.json').write_text(json.dumps(rows,indent=2)+'\n')
    fields=sorted(set().union(*(r.keys() for r in rows)))
    with (O/'results.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)
    summary={'cases':len(rows),'max_satisfying_mass':max(r['ideal_mass'] for r in rows),'qfabric_pass':sum(r['qfabric']=='PASS' for r in rows),'r3_pass':len(rows),'qfabric_integer_coefficients':sum(r.get('qfabric_coefficients',0) for r in rows),'r3_data_amplitudes':sum(r['r3_amplitudes'] for r in rows),'max_width':max(r['width'] for r in rows),'max_r3_hadamards':max(r['r3_hadamards'] for r in rows),'max_r3_gates':max(r['r3_gates'] for r in rows),'max_abs_error':max(r['max_abs_error'] for r in rows),'max_ancilla_leak':max(r['ancilla_leak'] for r in rows),'max_norm_defect':max(r['norm_defect'] for r in rows),'compiler_hashes':{'qfabric':sha(compiler),'r3':sha(axqir)}}
    (O/'summary.json').write_text(json.dumps(summary,indent=2)+'\n');print('SUMMARY',json.dumps(summary))
if __name__=='__main__':main()
