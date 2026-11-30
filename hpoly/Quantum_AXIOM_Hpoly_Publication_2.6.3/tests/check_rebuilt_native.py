"""Check newly rebuilt QVU traces against canonical, previously measured traces."""
import argparse,hashlib,json,subprocess,sys
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def sha(b):return hashlib.sha256(b).hexdigest()
def main():
 a=argparse.ArgumentParser();a.add_argument('--rebuild',required=True,type=Path);a.add_argument('--receipt',required=True,type=Path);o=a.parse_args()
 W=o.rebuild.resolve();Q=R/'studio_dependencies/r3';E=R/'evidence';rows=[]
 for q in sorted(E.rglob('*.qvb')):
  replay=q.parent/'replay.u32le'
  trace=q.parent/('qvu_trace.txt' if q.stem=='witness' else q.stem+'.trace')
  if not (trace.exists() and replay.exists()):continue
  expected=trace.read_bytes()
  p=subprocess.run([W/'dense/bin/native_q_execute',q,replay,'--trace'],capture_output=True,check=True)
  assert p.stdout==expected,(str(q),sha(p.stdout),sha(expected))
  rows.append(dict(packet=str(q.relative_to(R)),trace_sha256=sha(expected),rebuilt_trace_identical=True))
 # Verify the linked code bytes of all optional backdoor targets.
 elf_rows=[]
 for arch in ['x86_64','aarch64','riscv64']:
  orig=R/'bin'/f'backdoor-{arch}.elf';new=W/'llvm'/orig.name
  def dump(p):return subprocess.run(['readelf','-x','.text',p],capture_output=True,check=True).stdout
  assert dump(orig)==dump(new),arch
  elf_rows.append(dict(target=arch,text_identical=True,elf_identical=orig.read_bytes()==new.read_bytes(),original_sha256=sha(orig.read_bytes()),rebuilt_sha256=sha(new.read_bytes())))
 pairs=[(R/'studio_dependencies/affine/bin/affine_certificate_check.x86_64',W/'affine_certificate_check.x86_64'),(Q/'engine/native/dense/bin/native_q_execute',W/'dense/bin/native_q_execute'),(R/'studio_dependencies/non_affine/bin/libqax_frontier.so',W/'libqax_frontier.so')]
 binary_rows=[dict(path=str(x.relative_to(R)),original_sha256=sha(x.read_bytes()),rebuilt_sha256=sha(y.read_bytes()),identical=x.read_bytes()==y.read_bytes()) for x,y in pairs]
 assert binary_rows[0]['identical'] and rows
 o.receipt.write_text(json.dumps(dict(rebuilt_qvu_traces=len(rows),trace_checks=rows,optional_elf_checks=elf_rows,binary_checks=binary_rows),indent=2,sort_keys=True)+'\n')
 print('PASS',len(rows),'fresh native QVU traces and three optional ELF code-section comparisons')
if __name__=='__main__':main()
