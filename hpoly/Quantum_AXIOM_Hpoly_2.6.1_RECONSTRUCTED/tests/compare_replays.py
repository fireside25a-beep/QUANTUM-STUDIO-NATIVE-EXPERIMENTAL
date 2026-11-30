"""Compare deterministic files without treating wall-clock data as invariant."""
import argparse,hashlib,json
from pathlib import Path
def variable(x):
 if isinstance(x,dict):return any(k.endswith('_ns') or k in {'hardware','timing','timings'} or variable(v) for k,v in x.items())
 if isinstance(x,list):return any(variable(v) for v in x)
 return False
def collect(base):
 stable={};excluded=[]
 for p in sorted(base.rglob('*')):
  if not p.is_file():continue
  rel=str(p.relative_to(base));b=p.read_bytes()
  if p.suffix=='.json' and (variable(json.loads(b)) or p.name in {'benchmarks.json','matrix_samples.json'}):excluded.append(rel);continue
  stable[rel]=hashlib.sha256(b).hexdigest()
 return stable,excluded
def main():
 p=argparse.ArgumentParser();p.add_argument('first',type=Path);p.add_argument('second',type=Path);p.add_argument('--receipt',type=Path,required=True);a=p.parse_args();i,e=collect(a.first);j,f=collect(a.second)
 errors=sorted(k for k in i.keys()|j.keys() if i.get(k)!=j.get(k))
 record={'canonical_files':len(i),'excluded_measurement_files':e,'mismatches':errors,'exact':not errors and e==f,'sha256':i}
 a.receipt.write_text(json.dumps(record,sort_keys=True,indent=2)+'\n');print('Canonical files',len(i),'mismatches',len(errors),'measurement files excluded',len(e));assert record['exact'],errors
if __name__=='__main__':main()
