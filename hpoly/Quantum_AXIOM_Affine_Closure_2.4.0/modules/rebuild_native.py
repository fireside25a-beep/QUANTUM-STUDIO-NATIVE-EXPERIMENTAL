"""Rebuild original affine IR and assembly using LLVM 19 and GNU binutils.
Does not overwrite preserved binaries; validates actual outputs on all six cases."""
from common import *
import argparse,tempfile,shutil
def main(lld):
 results=[]
 with tempfile.TemporaryDirectory() as td:
  d=Path(td)
  for label,ir in [('baseline','affine_initial.ll'),('optimized','affine.ll')]:
   t=d/label;t.mkdir()
   shutil.copy(ROOT/'source'/ir,t/'affine.ll')
   shutil.copy(ROOT/'source/build_affine.py',t/'build_affine.py')
   subprocess.run([sys.executable,t/'build_affine.py',lld],check=True)
   subprocess.run(['as','--64',ROOT/'source/affine_bridge.S','-o',t/'bridge.o'],check=True)
   exe=t/'generator'
   subprocess.run(['ld','-nostdlib','-static',t/'bridge.o',t/'affine-x86_64.o','-o',exe],check=True)
   preserved=BIN/('affine_'+label+'.x86_64')
   for state in sorted((E/'module2').glob('*/input.axaf')):
    x=state.read_bytes();p,_=timed([preserved],input=x);q,_=timed([exe],input=x)
    assert (p.returncode,p.stdout)==(q.returncode,q.stdout)
   results.append(dict(target=label,rebuilt_sha256=sha(exe.read_bytes()),binary_byte_identical=exe.read_bytes()==preserved.read_bytes(),all_six_outputs_identical=True))
  obj=d/'checker.o';exe=d/'checker'
  subprocess.run(['as','--64',ROOT/'source/affine_certificate_check.S','-o',obj],check=True)
  subprocess.run(['ld','-nostdlib','-static',obj,'-o',exe],check=True)
  for state in sorted((E/'module2').glob('*/input.axaf')):
   v=state.parent/'tableau.axqo'
   if not v.exists():v=state.parent/'contradiction.cert'
   p,_=timed([exe],input=state.read_bytes()+v.read_bytes())
   assert p.returncode==0 and p.stdout==b'AXCHECK OK\n'
  results.append(dict(target='checker',rebuilt_sha256=sha(exe.read_bytes()),binary_byte_identical=exe.read_bytes()==(BIN/'affine_certificate_check.x86_64').read_bytes(),all_six_outputs_identical=True))
 pretty(E/'native_rebuild.json',dict(all_pass=True,results=results))
 print(json.dumps(results,indent=2))
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--lld',required=True);a=p.parse_args();main(Path(a.lld).resolve())
