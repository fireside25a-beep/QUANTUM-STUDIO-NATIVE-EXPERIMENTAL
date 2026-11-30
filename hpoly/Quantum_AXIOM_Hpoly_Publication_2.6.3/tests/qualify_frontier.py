from qualify_affine import *
def main():
 p=argparse.ArgumentParser();p.add_argument('--root',type=Path,default=HERE/'studio_dependencies');p.add_argument('--output',type=Path,required=True);a=p.parse_args();out=a.output.resolve();out.mkdir(parents=True,exist_ok=False)
 cases=[('or3',3,[(1,2,3)]),('overlap7',7,[(1,2,-3),(-2,3,4),(-4,5,6),(-5,-6,7),(1,-4,7)]),('all_forbidden',3,[tuple(-(i+1) if v>>i&1 else i+1 for i in range(3)) for v in range(8)])]
 rng=random.Random(40261)
 for i in range(3):cases.append((f'random_{i}',8,[tuple(v if rng.randrange(2) else -v for v in rng.sample(range(1,9),3)) for _ in range(18)]))
 rec=[]
 for name,n,cs in cases:
  d=out/name;d.mkdir();r=frontier_route(a.root,n,cs,d/'frontier');assert int(r['exact_count'])==sum(sat(cs,x) for x in range(1<<n));s,t=satcheck(a.root,d,n,cs);assert s==r['status'];st=studio(a.root,n,cs,r,d/'studio');rec.append(dict(name=name,**r,cadical=s,cadical_ns=t,studio=st));print(name,r['exact_count'],flush=True)
 write(out/'receipt.json',rec);print('PASS frontier',len(rec))
if __name__=='__main__':main()
