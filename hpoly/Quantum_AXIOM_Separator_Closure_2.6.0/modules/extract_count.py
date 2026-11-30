"""Recover the exact number of solutions solely from the emitted branch schedule.

Read no factor table or archived count during recovery. Comparison with the
certified count is done afterward by the separate study driver.
"""
import argparse, json, math
from fractions import Fraction
from pathlib import Path
from native_contract import save
def extract(p):
 if p['status']=='REFUSE_UNSAT':return dict(count='0',status='REFUSE_UNSAT',prefix_trace=[])
 assert p['status']=='PREPARE'
 x=0;product=Fraction(1);trace=[]
 for row in p['rows']:
  i=sum(((x>>(v-1))&1)<<j for j,v in enumerate(row['controls']))
  nums={r[0]:Fraction(int(r[1]),int(r[2])) for r in row['rotations']}
  one=nums.get(i,Fraction(0));assert 0<=one<=1
  b=int(one==1);q=one if b else 1-one
  assert q>0
  product*=q
  if b:x|=1<<(row['variable']-1)
  trace.append([row['variable'],b,str(q.numerator),str(q.denominator)])
 assert product.numerator==1
 return dict(count=str(product.denominator),status='PREPARE',witness_hex=hex(x),prefix_trace=trace,probability=f'1/{product.denominator}')
def main():
 a=argparse.ArgumentParser();a.add_argument('--study',required=True,type=Path);a.add_argument('--out',required=True,type=Path);a=a.parse_args();a.out.mkdir(parents=True,exist_ok=True)
 count=0;rs=[]
 from separator import read_dimacs,sat
 for d in sorted(a.study.glob('*/coherent_program.json')):
  p=json.loads(d.read_text());r=extract(p);e=json.loads((d.parent/'result.json').read_text())
  assert r['count']==e['count'],d
  if r['status']=='PREPARE':
   n,cs=read_dimacs((d.parent/'formula.cnf').read_bytes());assert sat(cs,int(r['witness_hex'],16))
  save(a.out/(d.parent.name+'.json'),r);rs.append(dict(case=d.parent.name,count=r['count'],status=r['status']));count+=1
 save(a.out/'summary.json',dict(cases=count,all_pass=True,results=rs));print('COUNT RECOVERY PASS',count)
if __name__=='__main__':main()
