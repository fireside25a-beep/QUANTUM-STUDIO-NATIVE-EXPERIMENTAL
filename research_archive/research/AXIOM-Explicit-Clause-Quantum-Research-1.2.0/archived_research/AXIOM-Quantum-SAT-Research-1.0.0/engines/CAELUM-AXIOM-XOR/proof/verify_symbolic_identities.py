#!/usr/bin/env python3
"""Exact symbolic checks, separate from CAELUM's floating-point native evaluation."""
from sympy import symbols, binomial, expand, simplify, Rational
from itertools import product
u,v,w,y,n,k=symbols('u v w y n k', integer=True)
P=u*v-2*u*y-2*v*y+3*y
q=y*w+2*P
X=u+v+w-2*(u*v+u*w+v*w)+4*u*v*w
for a,b,c in product((0,1), repeat=3):
    truth=a*b*c
    assert min(int(q.subs({u:a,v:b,w:c,y:h})) for h in (0,1))==truth
    parity=(a+b+c)%2
    assert int(X.subs({u:a,v:b,w:c}))==parity
    for t in (0,1):
        assert t+(1-2*t)*parity==int(parity!=t)
assert simplify(n*k-3*binomial(k,2) - (n*k-Rational(3,2)*k*(k-1)))==0
# Expand integer falling-factorial combinations symbolically; do not rely on
# sympy's special binomial(n,3) simplification for arbitrary symbolic n.
C=lambda z: z*(z-1)*(z-2)/6
assert simplify(C(k)+C(n-k)-(C(n)-Rational(1,2)*(n-2)*k*(n-k)))==0
print('PASS: 8 exact QUBO local minima, 16 parity polynomials, two global symbolic identities')
