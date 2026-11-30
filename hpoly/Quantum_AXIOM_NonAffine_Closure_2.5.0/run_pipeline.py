"""Run the complete supplement against the previously released affine native machine.
The pristine release is never modified. A new destination is mandatory.
"""
import argparse,hashlib,json,os,shutil,sys,subprocess,time
from pathlib import Path
ROOT=Path(__file__).resolve().parent
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--affine-release',required=True,type=Path);ap.add_argument('--workdir',required=True,type=Path);ap.add_argument('--lean',required=True,type=Path);ap.add_argument('--skip-figures',action='store_true')
 a=ap.parse_args();assert __debug__,'Do not use optimized Python: verification assertions must remain enabled.'
 base=a.affine_release.resolve();dest=a.workdir.resolve();lean=a.lean.resolve()
 assert not dest.exists() and ROOT not in dest.parents and dest!=ROOT
 version=subprocess.check_output([lean,'--version'],text=True);assert 'version 4.19.0' in version
 for l in (ROOT/'SHA256SUMS.txt').read_text().splitlines():
  h,p=l.split('  ',1);assert digest(ROOT/p)==h,p
 shutil.copytree(ROOT,dest);logs=dest/'replay_logs';logs.mkdir()
 times={}
 base_env=dict(os.environ);base_env.pop("QAX_NATIVE_LIBRARY",None)
 def call(name,args,env=None,cwd=None):
  t=time.perf_counter_ns()
  with (logs/(name+'.log')).open('wb') as f:subprocess.run([str(x) for x in args],cwd=cwd or dest,env=env if env is not None else base_env,stdout=f,stderr=subprocess.STDOUT,check=True)
  times[name]=time.perf_counter_ns()-t;print(name,'PASS',flush=True)
 def py(label,path,*argv):call(label,[sys.executable,dest/'modules'/path,*argv])
 def compare_paths(original,replay):
  paths=[f for f in original.rglob("*") if f.is_file() and not f.name.endswith("timing.json")]
  for f in paths:assert digest(f)==digest(replay/f.relative_to(original)),str(f)
  return len(paths)
 def compare_tree(dir):return compare_paths(ROOT/dir,dest/dir)
 # Native source build is isolated and the original measured binary remains in evidence.
 call('asm',['as','--64',dest/'native/frontier.S','-o',logs/'frontier.o'])
 call('ld',['ld','-shared','-soname','libqax_frontier.so',logs/'frontier.o','-o',logs/'libqax_frontier.so'])
 assert digest(logs/'libqax_frontier.so')==digest(ROOT/'bin/libqax_frontier.so')
 anf=subprocess.run([base/'bin/anf-compiler'],input=(dest/'native/reversible64.anf').read_bytes(),capture_output=True,check=True);assert anf.stdout==(ROOT/'bin/reversible64.x86_64').read_bytes()
 print('native source rebuild PASS',flush=True)
 py('study','study.py','--cadical',base/'bin/cadical-2.1.2','--cake',base/'bin/cake_lpr','--out',dest/'evidence/study')
 py('coherent','coherent_program.py','--out',dest/'evidence/study')
 py('hybrid','hybrid_affine.py','--affine-release',base)
 py('negative','negative_controls.py','--cake',base/'bin/cake_lpr')
 py('streaming','streaming_qualification.py')
 call('external_demo',[sys.executable,dest/'verify_formula.py',dest/'tests/external_demo.cnf','--affine-release',base,'--out',logs/'external_demo'])
 native_env=dict(base_env,QAX_NATIVE_LIBRARY=str(dest/'bin/misa/libqax_misa.so'))
 call('misa_study',[sys.executable,dest/'modules/study.py','--cadical',base/'bin/cadical-2.1.2','--cake',base/'bin/cake_lpr','--out',logs/'misa'],native_env)
 call('misa_coherent',[sys.executable,dest/'modules/coherent_program.py','--out',logs/'misa'],native_env)
 misa_count=compare_paths(ROOT/'evidence/study',logs/'misa')
 py('emit_formal','emit_formal.py')
 for f in ('FiniteCertificates.lean','FiniteAudit.lean'):
  assert digest(dest/'formal'/f)==digest(ROOT/'formal'/f)
 env=dict(os.environ,LEAN_PATH=str(dest/'formal'))
 for src in ('NonAffineSemantics','FiniteCertificates'):
  call(src,[lean,'-o',src+'.olean',src+'.lean'],env,dest/'formal')
 for src in ('SemanticAudit','FiniteAudit'):
  call(src,[lean,src+'.lean'],env,dest/'formal')
 if not a.skip_figures:py('figures','build_figures.py')
 count=compare_tree('evidence/study')+compare_tree('evidence/hybrid')+compare_paths(ROOT/'evidence/external_demo',logs/'external_demo')
 assert digest(ROOT/'evidence/streaming_qualification.json')==digest(dest/'evidence/streaming_qualification.json')
 assert digest(ROOT/'evidence/negative_controls.json')==digest(dest/'evidence/negative_controls.json')
 receipt=dict(all_pass=True,canonical_files_compared=count,byte_identical=True,misa_canonical_files_compared=misa_count,lean_version=version.strip(),stage_wall_ns=times)
 (logs/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(json.dumps(receipt,indent=2))
if __name__=='__main__':main()
