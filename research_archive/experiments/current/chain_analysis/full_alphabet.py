#!/usr/bin/env python3
"""Independent exact Z[z]/(z^8+1) numerator analysis of the one-layer chain.
Rational outward bounds from integer square roots certify every probability.
This is an offline mathematical checker, not the native quantum runtime."""
from pathlib import Path
import argparse,csv,itertools,math,json
S=10**12
def root_bounds(n):# sqrt(n/S) scaled by S, outward
    a=math.isqrt(n*S)
    return a,a+1
s2lo,s2hi=root_bounds(2*S)
a0,a1=root_bounds(2*S+s2lo); a2,a3=root_bounds(2*S+s2hi)
b0,b1=root_bounds(2*S-s2hi); b2,b3=root_bounds(2*S-s2lo)
C=[(S,S),(a0//2,(a3+1)//2),(s2lo//2,(s2hi+1)//2),(b0//2,(b3+1)//2),(0,0),(-(b3+1)//2,-b0//2),(-(s2hi+1)//2,-s2lo//2),(-(a3+1)//2,-a0//2)]
# Explicit negative reflection, using signs of the positive interval.
for j in (5,6,7):C[j]=(-C[8-j][1],-C[8-j][0])
def z(r):
    out=[0]*8;k=r%16;out[k%8]=1 if k<8 else -1
    return tuple(out)
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def mul(a,b):
    out=[0]*8
    for j,x in enumerate(a):
        for k,y in enumerate(b):
            t=j+k;out[t%8]+=x*y*(1 if t<8 else -1)
    return tuple(out)
def conj(a):
    out=(0,)*8
    for j,x in enumerate(a):out=add(out,tuple(x*v for v in z(-j)))
    return out
def mass_bounds(a):
    v=mul(a,conj(a))
    lo=sum(x*C[j][0 if x>=0 else 1] for j,x in enumerate(v))
    hi=sum(x*C[j][1 if x>=0 else 0] for j,x in enumerate(v))
    return v,lo,hi
def one_layer(g1,g2,b1,b2):
    # bit x is least-significant; F=x AND (NOT x OR y).
    a=[z(-g1),z(-g2),z(-g1),z(0)]
    for q,b in enumerate((b1,b2)):
        for x in range(4):
            if x>>q&1:continue
            y=x|(1<<q);u,v=a[x],a[y];k=add(u,v);l=mul(sub(u,v),z(2*b))
            a[x],a[y]=add(k,l),sub(k,l)
    # 2 preparation H + 4 mixer H = denominator sqrt(2)^6 = 8.
    return a[3]
def main():
    ap=argparse.ArgumentParser();ap.add_argument('out',type=Path);args=ap.parse_args();args.out.mkdir(parents=True,exist_ok=True)
    maxlo=-1;maxhi=-1;argmax=None;maxv=None;rows=0
    with (args.out/'exact_full_alphabet.csv').open('w') as f:
        w=csv.writer(f);w.writerow(['g_unit','g_implication','b_x_mod8','b_y_mod8']+[f'norm_c{k}' for k in range(8)]+['lower_numerator_scaled','upper_numerator_scaled'])
        for g1,g2,b1,b2 in itertools.product(range(16),range(16),range(8),range(8)):
            num=one_layer(g1,g2,b1,b2);v,lo,hi=mass_bounds(num);assert hi<=48*S
            w.writerow([g1,g2,b1,b2,*v,lo,hi]);rows+=1
            if lo>maxlo:maxlo=lo;argmax=[g1,g2,b1,b2];maxv=v
            maxhi=max(maxhi,hi)
    # The quotient b mod 8 is exact because P_(2b) is periodic modulo 16;
    # the omitted global sign cannot affect measurement probabilities.
    d={'distinct_schedules':rows,'original_schedule_count':16**4,'rational_scale':S,'probability_denominator':64*S,'max_lower_numerator':maxlo,'max_upper_numerator':maxhi,'max_mass_interval':[maxlo/(64*S),maxhi/(64*S)],'argmax_witness':argmax,'norm_coefficients':maxv,'cosine_intervals_scaled':C,'all_analytic_bound_checked':True}
    (args.out/'summary.json').write_text(json.dumps(d,indent=2)+'\n');print(json.dumps(d))
if __name__=='__main__':main()
