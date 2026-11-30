"""Run the complete independent separator verification on a user DIMACS formula."""
import argparse,sys,json
from pathlib import Path
R=Path(__file__).resolve().parent;sys.path.insert(0,str(R/'modules'))
from separator import read_dimacs,min_degree,save
from circuit import configure
from study import record
from extract_count import extract
def main():
 a=argparse.ArgumentParser(description=__doc__);a.add_argument('formula',type=Path);a.add_argument('--previous',required=True,type=Path);a.add_argument('--affine',required=True,type=Path);a.add_argument('--out',required=True,type=Path);a.add_argument('--order',type=Path);a=a.parse_args();assert __debug__
 assert not a.out.exists();configure(a.previous)
 n,cs=read_dimacs(a.formula.read_bytes());o=json.loads(a.order.read_text()) if a.order else min_degree(n,cs)
 r=record('verified_formula',n,cs,o,None,'external',a.out,a.previous.resolve(),a.affine.resolve())
 p=json.loads((a.out/'verified_formula/coherent_program.json').read_text());z=extract(p);assert z['count']==r['count'];save(a.out/'verified_formula/count_recovery.json',z)
 print('VERIFIED',r['count'],flush=True)
if __name__=='__main__':main()
