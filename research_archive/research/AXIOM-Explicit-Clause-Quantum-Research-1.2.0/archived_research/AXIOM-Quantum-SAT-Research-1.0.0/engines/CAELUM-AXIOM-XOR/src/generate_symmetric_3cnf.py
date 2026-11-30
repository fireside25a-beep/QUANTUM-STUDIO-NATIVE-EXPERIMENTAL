#!/usr/bin/env python3
"""Pure generator, not solver. Enumerates the polynomial-size CLAUSES of F_n,
not the 2^n assignments. n=5,10,20 is sufficient for native comparison.
"""
import itertools, pathlib, sys
n=int(sys.argv[1]); assert 3<=n<=100
out=pathlib.Path(sys.argv[2]);m=2*n*(n-1)*(n-2)//6
with out.open('w') as f:
    f.write(f'c symmetric-3cnf generated exactly, all positive & all negative triples\np cnf {n} {m}\n')
    for a,b,c in itertools.combinations(range(1,n+1),3):
        f.write(f'{a} {b} {c} 0\n{-a} {-b} {-c} 0\n')
print(f'n={n} m={m} path={out}')
