#!/usr/bin/env python3
"""Build-time only; no guest executable is run on the host."""
from pathlib import Path
import subprocess,sys,hashlib,json
from hypertp_seed import parse
ROOT=Path(__file__).resolve().parent.parent
WORK=ROOT/'BUILD'; WORK.mkdir(exist_ok=True)
MODEL=parse(ROOT/'HYPERTP/scene.htp')

def run(argv):
    subprocess.run(argv,check=True,cwd=WORK,timeout=20)
run([sys.executable,str(ROOT/'HYPERTP/hypertp_seed.py'),str(ROOT/'HYPERTP/scene.htp'),str(WORK)])
(WORK/'monitor16.inc').write_bytes((ROOT/'CONTROL/monitor16.S').read_bytes())
run(['as','--32','--defsym=STAGE_SECTORS=17',str(ROOT/'BOOT/boot16.S'),'-o','boot.o'])
run(['ld','-m','elf_i386','--oformat=binary','-Ttext=0x7c00','-o','boot.bin','boot.o'])
run(['as','--32',f'--defsym=NODE_COUNT={len(MODEL["cells"])}',f'--defsym=FRAME_LIMIT={MODEL["frames"]}',str(ROOT/'BOOT/stage16.S'),'-o','stage.o'])
run(['ld','-m','elf_i386','-e','_stage','--oformat=binary','-Ttext=0','-o','stage.bin','stage.o'])
boot=(WORK/'boot.bin').read_bytes()
stage=(WORK/'stage.bin').read_bytes()
cap=(ROOT/'DATA/qfabric_qj1_readonly_capsule.bin').read_bytes()
assert len(boot)==512 and boot[-2:]==b'\x55\xaa'
assert len(stage)<=4096, f'Stage overflows reserved RAM slot: {len(stage)}'
assert len(cap)==24
raw=bytearray(1474560)
raw[:512]=boot
raw[512:512+len(stage)]=stage
raw[512+4096:512+4096+24]=cap
out=ROOT/'VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img'
out.write_bytes(raw)
manifest={f:{'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size} for f,p in [('boot',WORK/'boot.bin'),('stage',WORK/'stage.bin'),('capsule',ROOT/'DATA/qfabric_qj1_readonly_capsule.bin'),('raw_image',out)]}
(WORK/'machine_hashes.json').write_text(json.dumps(manifest,indent=2)+'\n')
print('BUILD_PASS: boot',len(boot),'stage',len(stage),'capsule',len(cap),'image',len(raw))
