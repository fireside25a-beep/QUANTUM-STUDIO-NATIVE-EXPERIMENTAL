#!/usr/bin/env python3
"""Build custom raw boot image from freestanding assembly, never execute it on host."""
from pathlib import Path
import subprocess, sys, hashlib, json
from hypertp_seed import parse,Reject
ROOT=Path(__file__).resolve().parent.parent
WORK=ROOT/'BUILD';WORK.mkdir(exist_ok=True)
subprocess.run([sys.executable,str(ROOT/'HYPERTP/hypertp_seed.py'),str(ROOT/'HYPERTP/scene.htp'),str(WORK)],check=True)
model=parse(ROOT/'HYPERTP/scene.htp')
sectors=17  # one-track, BIOS read only; stage payload must fit <=17*512

def run(argv):
    print('BUILD:', ' '.join(map(str,argv)))
    subprocess.run(argv,check=True,cwd=str(WORK),timeout=20)

run(['as','--32',f'--defsym=STAGE_SECTORS={sectors}',str(ROOT/'BOOT/boot16.S'),'-o','boot.o'])
run(['ld','-m','elf_i386','--oformat=binary','-Ttext=0x7c00','-o','boot.bin','boot.o'])
run(['as','--32',f'--defsym=NODE_COUNT={len(model["cells"])}',f'--defsym=FRAME_LIMIT={model["frames"]}',str(ROOT/'BOOT/stage16.S'),'-o','stage.o'])
run(['ld','-m','elf_i386','-e','_stage','--oformat=binary','-Ttext=0','-o','stage.bin','stage.o'])
boot=(WORK/'boot.bin').read_bytes();stage=(WORK/'stage.bin').read_bytes()
if len(boot)!=512 or boot[510:]!=b'\x55\xaa': raise RuntimeError('invalid boot sector')
if not 1<=len(stage)<=sectors*512: raise RuntimeError(f'unsupported stage length {len(stage)}')
image=bytearray(1474560)
image[:512]=boot
image[512:512+len(stage)]=stage
out=ROOT/'VINE_HYPERTP_NATIVE_01_READONLY_FLOPPY.img';out.write_bytes(image)
manifest={p.name:{'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in [WORK/'boot.bin',WORK/'stage.bin',out,ROOT/'ORIGINAL_UNMODIFIED/02_VINE_VM_V2_1.zip']}
(WORK/'binary_sha256.json').write_text(json.dumps(manifest,indent=2))
print('BUILD PASS:',len(boot),'boot bytes',len(stage),'stage bytes',len(image),'image bytes')
