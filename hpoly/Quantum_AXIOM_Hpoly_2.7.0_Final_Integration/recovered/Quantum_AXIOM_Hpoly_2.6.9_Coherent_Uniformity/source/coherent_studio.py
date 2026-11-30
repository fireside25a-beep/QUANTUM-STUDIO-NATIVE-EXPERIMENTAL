"""Marshaling only: native ANF64 emits the exact circuit encoding.
The existing Studio QVU / tableau engines execute the decoded gates."""
import argparse,sys,struct,json,subprocess,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def native(packet,exe=ROOT/'bin/coherent_generator.x86_64'):
    t=time.perf_counter_ns()
    r=subprocess.run([str(exe)],input=packet,capture_output=True,check=True)
    return r.stdout,time.perf_counter_ns()-t
def decode(raw):
    pos=0
    def unary():
        nonlocal pos
        start=pos
        while pos<len(raw) and raw[pos]==1:pos+=1
        if pos==len(raw) or raw[pos]!=0:raise ValueError('malformed unary')
        n=pos-start;pos+=1;return n
    n=unary();g=unary();gates=[]
    for _ in range(g):
        if raw[pos:pos+2]!=b'\x00\x01':raise ValueError('not H')
        pos+=2;gates.append(unary())
    readouts=[unary() for _ in range(unary())]
    if pos!=len(raw) or any(x>=n for x in gates+readouts):raise ValueError('invalid circuit')
    return n,gates,readouts
def bind(resolution,base):
    sys.path.insert(0,str(Path(resolution).resolve()/'source'))
    import studio_resolution as g
    return g,g.bind(base)
def execute(resolution,base,n,cs,dest):
    g,i=bind(resolution,base);s=i.s;dest=Path(dest);dest.mkdir(parents=True,exist_ok=True)
    packet=g.packet(n,cs);raw,ns=native(packet);assert native(packet)[0]==raw
    width,gates,readouts=decode(raw);assert width==n
    (dest/'formula.cnf').write_bytes(s.cnf(n,cs));(dest/'input.u64le').write_bytes(packet);(dest/'circuit.bits').write_bytes(raw)
    receipt=dict(width=n,H=len(gates),readouts=len(readouts),encoded_bytes=len(raw),native_ns=ns)
    if 1<=n<=2048:
        table=i.root/'affine/bin/quantum-tableau-optin'
        for val in (0,1):
            ops=[(1,j,0,0) for j in gates]+[(8,j,0,val) for j in readouts]
            p=s.axqs(n,ops);v,dt=s.require([table],p);assert v==s.require([table],p)[0]
            events=[s.unpack(v[j:j+32]) for j in range(64,len(v),32)]
            assert len(events)==n and all(q==j and bit==val for j,(step,q,bit,f) in enumerate(events))
            (dest/f'replay_{val}.axqs').write_bytes(p);(dest/f'replay_{val}.axqo').write_bytes(v)
            receipt[f'tableau_replay_{val}']=dict(events=len(events),runtime_ns=dt,flags=sorted(set(e[3] for e in events)))
    if 1<=n<=12:
        eng=i.root/'r3';ir=(f'AXQIR 1 DENSE {n} {n} 0\n'+''.join(f'H {j} 0 0\n' for j in gates)+'END\n').encode()
        comp=eng/'build/r3/axqirc.x86_64';pck,_=s.require([comp],ir)
        (dest/'circuit.axqir').write_bytes(ir);(dest/'circuit.qvb').write_bytes(pck)
        replay=dest/'empty_replay.bin';replay.write_bytes(b'')
        exe=eng/'engine/native/dense/bin/native_q_execute'
        trace,dt=s.require([exe,dest/'circuit.qvb',replay,'--trace']);assert trace==s.require([exe,dest/'circuit.qvb',replay,'--trace'])[0]
        vals=[dict(x.split('=') for x in line.split()[1:]) for line in trace.decode().splitlines() if line.startswith('QVU_AMP ')]
        assert len(vals)==1<<n and [int(x['index']) for x in vals]==list(range(1<<n))
        assert all(int(x['im'])==0 for x in vals) and len(set(int(x['re']) for x in vals))==1
        (dest/'qvu_trace.txt').write_bytes(trace)
        receipt['dense']=dict(amplitudes=len(vals),fixed_point_amplitude=int(vals[0]['re']),runtime_ns=dt)
    (dest/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');return receipt
def main():
    p=argparse.ArgumentParser();p.add_argument('--resolution',type=Path,required=True);p.add_argument('--base',type=Path,required=True)
    p.add_argument('--cnf',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    _,i=bind(a.resolution,a.base);n,cs=i.s.parse_cnf(a.cnf.read_bytes())
    print(json.dumps(execute(a.resolution,a.base,n,cs,a.output),sort_keys=True))
if __name__=='__main__':main()
