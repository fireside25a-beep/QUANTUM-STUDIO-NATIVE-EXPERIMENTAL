"""Replay the full three-module protocol in a new directory, preserving release evidence."""
import argparse,hashlib,json,os,shutil,subprocess,sys,time
from pathlib import Path
R=Path(__file__).resolve().parent
def digest(f):return hashlib.sha256(f.read_bytes()).hexdigest()
def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--workdir',required=True,help='New replay directory, outside this release')
 p.add_argument('--lean',default=shutil.which('lean'),help='Path to Lean 4.19.0; required for full formal recheck')
 p.add_argument('--lld',default=shutil.which('ld.lld'),help='Optional linker for native affine source rebuild')
 p.add_argument('--skip-figures',action='store_true',help='Skip optional Matplotlib render')
 a=p.parse_args()
 if not __debug__:raise RuntimeError('Run without Python optimization; assertions are intentional verification checks.')
 dest=Path(a.workdir).resolve()
 if dest.exists() or R==dest or R in dest.parents:raise ValueError('Choose a new directory outside the release.')
 if not a.lean:raise ValueError('Supply --lean /path/to/lean (version 4.19.0).')
 lean=Path(a.lean).resolve();version=subprocess.check_output([lean,'--version'],text=True)
 if 'version 4.19.0' not in version:raise ValueError(version)
 for line in (R/'SHA256SUMS.txt').read_text().splitlines():
  h,name=line.split('  ',1)
  if digest(R/name)!=h:raise AssertionError(name)
 shutil.copytree(R,dest)
 logs=dest/'replay_logs';logs.mkdir()
 records={}
 def run(label,cmd,env=None):
  t=time.perf_counter_ns()
  with (logs/(label+'.log')).open('wb') as f:
   subprocess.run(cmd,cwd=dest,env=env,stdout=f,stderr=subprocess.STDOUT,check=True)
  records[label]=time.perf_counter_ns()-t
  print(label,'PASS',flush=True)
 def py(label,name,*args):run(label,[sys.executable,'modules/'+name,*args])
 py('module1','module1_generation.py')
 py('module2','module2_independent.py')
 py('module3','module3_closure.py')
 py('negative_controls','negative_controls.py')
 py('tableau_source_rebuild','rebuild_tableau.py')
 if a.lld:py('affine_source_rebuild','rebuild_native.py','--lld',str(Path(a.lld).resolve()))
 env=dict(os.environ,LEAN_PATH=str(dest/'formal'))
 for src in ('AffineSemantics','VerifiedRankCertificates'):
  run('lean_'+src,[lean,'-o','formal/'+src+'.olean','formal/'+src+'.lean'],env)
 for src in ('Audit','RankAudit'):run('lean_'+src,[lean,'formal/'+src+'.lean'],env)
 if not a.skip_figures:
  py('figures','build_figures.py')
 py('tables','build_publication_tables.py')
 stable=['evidence/module1/deterministic_result.json','evidence/module1/generated.axqs','evidence/module2/deterministic_summary.json','evidence/module3/closure_result.json','formal/VerifiedRankCertificates.lean','evidence/negative_controls.json','evidence/tableau_rebuild.json']
 stable += [str(f.relative_to(R)) for f in (R/'evidence/module2').glob('*/*') if f.is_file() and not f.name.startswith('timing_')]
 for f in stable:
  if digest(R/f)!=digest(dest/f):raise AssertionError('nonidentical canonical replay: '+f)
 receipt=dict(all_pass=True,files_compared=len(stable),canonical_bytes_identical=True,stage_wall_ns=records,lean_version=version.strip(),affine_source_rebuild=bool(a.lld))
 (logs/'replay_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
 print(json.dumps(receipt,indent=2))
if __name__=='__main__':main()
