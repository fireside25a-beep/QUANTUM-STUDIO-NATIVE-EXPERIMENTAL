"""Reproduce all new evidence in a separate directory against unchanged predecessors."""
import argparse,hashlib,os,shutil,subprocess,sys,json
from pathlib import Path
R=Path(__file__).resolve().parent
def hashfile(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def main():
 a=argparse.ArgumentParser(description=__doc__);a.add_argument('--previous',required=True,type=Path);a.add_argument('--affine',required=True,type=Path);a.add_argument('--lean',required=True,type=Path);a.add_argument('--lld',required=True,type=Path);a.add_argument('--llvm',default='/usr/lib/x86_64-linux-gnu/libLLVM.so.19.1');a.add_argument('--workdir',required=True,type=Path);a=a.parse_args()
 assert __debug__,'Run with assertions enabled'
 d=a.workdir.resolve();prev=a.previous.resolve();aff=a.affine.resolve();lean=a.lean.resolve();lld=a.lld.resolve()
 assert not d.exists() and R not in d.parents and d!=R
 for line in (R/'SHA256SUMS.txt').read_text().splitlines():
  h,p=line.split('  ',1);assert hashfile(R/p)==h,p
 assert 'version 4.19.0' in subprocess.check_output([lean,'--version'],text=True)
 d.mkdir(parents=True);logs=d/'logs';logs.mkdir()
 def run(name,args,env=None,cwd=None):
  with (logs/(name+'.log')).open('wb') as f:subprocess.run([str(x) for x in args],cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT,check=True)
  print(name,'PASS',flush=True)
 def py(name,path,*params):run(name,[sys.executable,R/'modules'/path,*params])
 def tree(a,b,exclude=()):
  fs=[p for p in a.rglob('*') if p.is_file() and p.name not in exclude]
  for p in fs:assert hashfile(p)==hashfile(b/p.relative_to(a)),str(p)
  return len(fs)
 py('native_rebuild','build_misa.py','--lld',lld,'--llvm',a.llvm,'--destination',d/'bin')
 assert tree(R/'bin',d/'bin')==10
 py('study','study.py','--previous',prev,'--affine',aff,'--out',d/'study')
 py('recheck','recheck.py','--previous',prev,'--out',d)
 py('recovery','extract_count.py','--study',d/'study','--out',d/'count_recovery')
 run('external',[sys.executable,R/'verify_formula.py',R/'tests/external.cnf','--previous',prev,'--affine',aff,'--out',d/'external'])
 e=R/'evidence';n=tree(e/'study',d/'study',('timing.json',))+tree(e/'count_recovery',d/'count_recovery')
 for f in ('native_arithmetic.json','negative_controls.json','predecessor_recheck.json'):
  assert hashfile(e/f)==hashfile(d/f);n+=1
 ext=tree(e/'external',d/'external',('timing.json',))
 f=d/'formal';f.mkdir();shutil.copyfile(R/'formal/SeparatorSemantics.lean',f/'SeparatorSemantics.lean')
 py('emit_formal','emit_formal.py','--study',d/'study','--formal',f,'--inventory',d/'formal_inventory.json')
 assert hashfile(e/'formal_inventory.json')==hashfile(d/'formal_inventory.json')
 for p in f.glob('*.lean'):assert hashfile(p)==hashfile(R/'formal'/p.name)
 env=dict(os.environ,LEAN_PATH=str(f))
 for name in ('SeparatorSemantics','FactorArithmetic'):
  run(name,[lean,'-o',name+'.olean',name+'.lean'],env,f)
 for name in ('SemanticAudit','ArithmeticAudit'):
  run(name,[lean,name+'.lean'],env,f)
 receipt=dict(all_pass=True,canonical_files_compared=n,external_files_compared=ext,native_artifacts_compared=10,formal_source_identical=True)
 (d/'receipt.json').write_text(json.dumps(receipt,indent=2)+'\n');print(receipt)
if __name__=='__main__':main()
