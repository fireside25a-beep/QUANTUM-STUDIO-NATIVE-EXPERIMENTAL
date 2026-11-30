#!/usr/bin/env python3
"""Generate genuine 3-CNF Tseitin parity contradictions over a connected 3-regular graph.
Every graph edge is a Boolean variable occurring in TWO parity constraints.
The sum of all XOR equations is 0=1. No SAT solving or enumeration.
"""
from pathlib import Path
import random,sys,json,hashlib

def graph(v,seed):
    rng=random.Random(seed)
    for attempt in range(2000):
        stubs=[i for i in range(v) for _ in range(3)];rng.shuffle(stubs)
        edges=[];degree=[set() for _ in range(v)]
        good=True
        for a,b in zip(stubs[::2],stubs[1::2]):
            if a==b or b in degree[a]:good=False;break
            degree[a].add(b);degree[b].add(a);edges.append((a,b))
        if not good:continue
        seen={0};stack=[0]
        while stack:
            z=stack.pop()
            for u in degree[z]:
                if u not in seen:seen.add(u);stack.append(u)
        if len(seen)==v:return edges,attempt+1
    raise RuntimeError('No simple connected cubic graph')

def main(v,out):
    edges,attempts=graph(v,0x5073A7+v*997)
    inc=[[] for _ in range(v)]
    for idx,(a,b) in enumerate(edges,1):inc[a].append(idx);inc[b].append(idx)
    assert all(len(s)==3 for s in inc)
    assert len(edges)*2==v*3
    with out.open('w') as f:
        f.write(f'c Tseitin unsat connected cubic graph vertices={v} edges={len(edges)}\np cnf {len(edges)} {4*v}\n')
        for vertex,ns in enumerate(inc):
            ns=sorted(ns);b=(1 if vertex==0 else 0)
            for mask in range(8):
                if mask.bit_count()%2!=b:
                    lits=[(-x if (mask>>k)&1 else x) for k,x in enumerate(ns)]
                    f.write(' '.join(map(str,lits))+' 0\n')
    summary={'vertices':v,'variables':len(edges),'clauses':4*v,'rhs_odd':True,
             'each_variable_occurs_in_two_xor_equations':True,'attempts':attempts,
             'sha256':hashlib.sha256(out.read_bytes()).hexdigest()}
    out.with_suffix('.json').write_text(json.dumps(summary,indent=2)+'\n')
    print(json.dumps(summary))
if __name__=='__main__':
    v=int(sys.argv[1]); assert v%2==0 and v>=4
    main(v,Path(sys.argv[2]))
