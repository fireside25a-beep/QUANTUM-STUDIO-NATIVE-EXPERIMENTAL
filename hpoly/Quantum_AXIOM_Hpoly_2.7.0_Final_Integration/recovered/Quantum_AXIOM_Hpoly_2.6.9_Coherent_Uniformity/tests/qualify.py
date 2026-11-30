import argparse,json,struct,sys,subprocess,statistics
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'source'))
import coherent_studio as c
def packet_decode(p):
    a=struct.unpack('<'+'q'*(len(p)//8),p);_,n,m,*v=a
    return n,[tuple(x for x in v[i:i+3] if x) for i in range(0,len(v),3)]
def main():
    p=argparse.ArgumentParser();p.add_argument('--resolution',type=Path,required=True);p.add_argument('--block',type=Path,required=True)
    p.add_argument('--base',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    g,i=c.bind(a.resolution,a.base);s=i.s;d=a.output.resolve();d.mkdir(parents=True,exist_ok=False);rows=[]
    u=lambda n:b'\x01'*n+b'\x00'
    expected=lambda n:u(n)*2+b''.join(b'\x00\x01'+u(j) for j in range(n))+u(n)+b''.join(u(j) for j in range(n))
    sys.path.insert(0,str(a.resolution.resolve()/'tests'))
    from qualify_resolution import cadical
    for path in sorted((a.block/'evidence/qualification/cases').iterdir()):
        sub=d/'cases'/path.name;sub.mkdir(parents=True)
        packet=(path/'input.u64le').read_bytes();n,cs=packet_decode(packet)
        raw,ns=c.native(packet);assert raw==expected(n) and c.native(packet)[0]==raw
        assert c.decode(raw)==(n,list(range(n)),list(range(n)))
        models=sum(s.sat(cs,w) for w in range(1<<n))
        st,t,pt=cadical(i,n,cs,sub/'independent_sat');assert (st=='SAT')==bool(models)
        (sub/'input.u64le').write_bytes(packet);(sub/'circuit.bits').write_bytes(raw)
        result=dict(name=path.name,n=n,clauses=cs,models=models,tickets=1<<n,native_ns=ns,cadical_ns=t,cakelpr_ns=pt,encoded_bytes=len(raw))
        (sub/'result.json').write_text(json.dumps(result,indent=2)+'\n');rows.append(result)
    scales=[]
    for n in (1,2,3,4,6,8,10,12,128,1024,2047,2048):
        # The unique-model formula has exactly one satisfying assignment.
        cs=[(-j,) for j in range(1,n+1)]
        sub=d/'unique'/str(n)
        r=c.execute(a.resolution,a.base,n,cs,sub)
        assert r['encoded_bytes']==n*n+6*n+3
        raw=(sub/'circuit.bits').read_bytes();pkt=(sub/'input.u64le').read_bytes()
        times=[r['native_ns']]
        for _ in range(4):
            rr,t=c.native(pkt);assert rr==raw;times.append(t)
        status,dt,pt=cadical(i,n,cs,sub/'independent_sat');assert status=='SAT'
        r.update(times_ns=times,median_ns=statistics.median(times),models=1,tickets=str(1<<n),cadical_ns=dt)
        (sub/'receipt.json').write_text(json.dumps(r,indent=2)+'\n');scales.append(r)
        print(n,'width',r['H'],'gates',r['encoded_bytes'],'bytes',r['median_ns'],'ns',flush=True)
    for path in sorted((a.block/'evidence/qualification/refusals').iterdir()):
        packet=(path/'input.bin').read_bytes()
        r=subprocess.run([R/'bin/coherent_generator.x86_64'],input=packet,capture_output=True)
        assert r.returncode==65 and not r.stdout
        sub=d/'refusals'/path.name;sub.mkdir(parents=True);(sub/'input.bin').write_bytes(packet);(sub/'result.json').write_text('{"exit":65,"output_bytes":0}\n')
    summary=dict(cases=len(rows),sat=sum(bool(r['models']) for r in rows),unsat=sum(not r['models'] for r in rows),exhaustive=sum(r['tickets'] for r in rows),scaling=scales,results=rows,refusals=7)
    (d/'summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    print({k:v for k,v in summary.items() if k not in ('scaling','results')},flush=True)
if __name__=='__main__':main()
