"""Qualification of the optimized ANF64 path against canonical baseline
packets and independently solved CNFs. Timing is excluded from byte identity."""
import argparse,json,struct,sys,time,subprocess,statistics
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'source'))
import studio_resolution as g
from qualify_resolution import paired,ternary,cadical
def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--reference',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    i=g.bind(a.base);s=i.s;d=a.output.resolve();d.mkdir(parents=True,exist_ok=False)
    exe=R/'bin/resolution_subsumed.x86_64'
    results=[]
    for path in sorted((a.reference/'cases').iterdir()):
        sub=d/'cases'/path.name;sub.mkdir(parents=True)
        raw=(path/'input.u64le').read_bytes();old=(path/'output.u64le').read_bytes()
        _,n,*_=struct.unpack('<QQQ',raw[:24])
        t=time.perf_counter_ns();new=subprocess.run([exe],input=raw,capture_output=True,check=True).stdout;ns=time.perf_counter_ns()-t
        assert subprocess.run([exe],input=raw,capture_output=True,check=True).stdout==new
        a0=g.decode(old,n);a1=g.decode(new,n)
        for key in ('status','backdoor','free_backdoor','leaves','projection_stages','witness'):
            assert a0[key]==a1[key],(path.name,key,a0,a1)
        assert a1['resolution_pairs']<=a0['resolution_pairs']
        (sub/'output.u64le').write_bytes(new)
        res=dict(name=path.name,native_ns=ns,baseline_pairs=a0['resolution_pairs'],optimized_pairs=a1['resolution_pairs'],same_witness=True)
        s.write(sub/'result.json',res);results.append(res)
    scales=[]
    for k in (16,18,32,128,1024,2046,2047):
        n,cs=paired(k);sub=d/'paired'/str(k);sub.mkdir(parents=True)
        r,raw,out,ns=g.native_generate(n,cs,exe);times=[ns]
        for _ in range(8):
            rr,_,oo,tt=g.native_generate(n,cs,exe);assert oo==out;times.append(tt)
        assert r['status']=='SAT' and r['resolution_pairs']==k and r['leaves']==1
        assert s.sat(cs,int(r['witness'],16))
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
        st,t,_=cadical(i,n,cs,sub/'independent_sat');assert st=='SAT'
        z=dict(k=k,n=n,m=len(cs),**r,times_ns=times,median_ns=statistics.median(times),mean_ns=statistics.mean(times),
            min_ns=min(times),max_ns=max(times),p95_ns=statistics.quantiles(times,n=20,method='inclusive')[18],cadical_ns=t)
        if n in (2047,2048):
            z['studio']=s.studio(i.root,n,cs,r,sub/'studio')
            assert z['studio']['tableau_readouts']==n and z['studio']['anf64_forward_inverse_exact']
        s.write(sub/'result.json',z);scales.append(z)
        print(k,r['resolution_pairs'],z['median_ns'],flush=True)
    for path in sorted((a.reference/'refusals').glob('*')):
        p=subprocess.run([exe],input=(path/'input.bin').read_bytes(),capture_output=True)
        assert p.returncode==65 and not p.stdout
    s.write(d/'summary.json',dict(cases=len(results),identical_witnesses=len(results),
        reduced_pairs=sum(r['optimized_pairs']<r['baseline_pairs'] for r in results),
        results=results,scaling=scales))
    print('PASS subsumption',len(results),flush=True)
if __name__=='__main__':main()
