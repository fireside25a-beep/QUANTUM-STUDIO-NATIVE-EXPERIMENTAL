"""Run the native compiler and independent checks on a user-supplied formula."""
from pathlib import Path
import sys,argparse
R=Path(__file__).resolve().parent;sys.path.insert(0,str(R/'modules'))
from study import record_case
from frontier import read_dimacs
from coherent_program import build_program,simulate
from native import save
import json
def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('formula',type=Path);p.add_argument('--affine-release',required=True,type=Path);p.add_argument('--out',required=True,type=Path);p.add_argument('--order',type=Path,help='Optional JSON array of one-based variable indices')
 a=p.parse_args();assert __debug__;dest=a.out.resolve();assert not dest.exists()
 n,cs=read_dimacs(a.formula.read_bytes());order=json.loads(a.order.read_text()) if a.order else None
 dest.mkdir(parents=True);base=a.affine_release.resolve()
 r=record_case('case',n,cs,order,'external input',dest,base/'bin/cadical-2.1.2',base/'bin/cake_lpr')
 d=dest/'case';plan=json.loads((d/'coherent_plan.json').read_bytes())['layers'];M=int(r['solutions'])
 prog=build_program(n,M,plan);sim=simulate(n,cs,M,plan,prog)
 save(d/'coherent_program.json',prog);save(d/'coherent_register_receipt.json',sim)
 print('Exact solution count:',M,'coherent status:',sim['status'])
if __name__=='__main__':main()
