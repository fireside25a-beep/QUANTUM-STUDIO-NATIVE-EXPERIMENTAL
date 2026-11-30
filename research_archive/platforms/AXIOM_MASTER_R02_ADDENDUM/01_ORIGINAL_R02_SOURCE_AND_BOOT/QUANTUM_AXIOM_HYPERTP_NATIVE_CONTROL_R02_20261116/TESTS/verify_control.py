#!/usr/bin/env python3
from pathlib import Path
import hashlib,struct,json,subprocess,re
ROOT=Path(__file__).resolve().parent.parent
DATA=ROOT/'DATA/qfabric_qj1_readonly_capsule.bin'
checks=[]
def check(name,yes):
    checks.append({'test':name,'ok':bool(yes)})
    if not yes:print('FAIL',name)

def crc16(data):
    c=0xffff
    for b in data:
        c^=b<<8
        for _ in range(8):c=((c<<1)^0x1021 if c&0x8000 else c<<1)&0xffff
    return c

def valid(b):
    return len(b)==24 and b[:8]==b'QFCP1\0\0\0' and struct.unpack_from('<HHHH',b,8)==(1,24,3,3) and b[19]==0 and b[22:24]==b'\0\0' and all(x<=1 for x in b[16:19]) and crc16(b[:20])==struct.unpack_from('<H',b,20)[0]
cap=DATA.read_bytes()
check('capsule valid', valid(cap))
for i in range(24):
    b=bytearray(cap); b[i]^=1
    check(f'capsule one-bit mutation rejected at byte {i}', not valid(b))
check('captured event values 1 0 1',cap[16:19]==bytes([1,0,1]))
receipt=json.loads((ROOT/'DATA/capsule_receipt.json').read_text())
check('source pinned',hashlib.sha256((ROOT/receipt['source_relative']).read_bytes()).hexdigest()==receipt['source_sha256'])
check('capsule pinned',hashlib.sha256(cap).hexdigest()==receipt['capsule_sha256'])
image=(ROOT/'VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img').read_bytes()
boot=(ROOT/'BUILD/boot.bin').read_bytes()
stage=(ROOT/'BUILD/stage.bin').read_bytes()
check('full boot raw floppy size', len(image)==1474560)
check('boot signature 0x55AA', boot[-2:]==b'\x55\xaa' and len(boot)==512)
check('stage fits 4KiB',len(stage)<=4096)
check('image contains boot',image[:512]==boot)
check('image contains stage',image[512:512+len(stage)]==stage)
check('image contains capsule', image[4608:4632]==cap)
check('other floppy bytes empty',all(x==0 for x in image[4632:]))
mon=(ROOT/'CONTROL/monitor16.S').read_text()
bootstrap=(ROOT/'BOOT/boot16.S').read_text()
stage_src=(ROOT/'BOOT/stage16.S').read_text()
check('firmware disk IO read only', 'movb $0x02,%ah' in bootstrap and 'int $0x13' in bootstrap and not re.search(r'movb\s+\$0x03\s*,%ah',bootstrap))
check('monitor uses firmware display and keyboard', 'int $0x16' in mon and 'int $0x10' in mon)
check('monitor has no port IO',not re.search(r'\b(inb|outb|inw|outw|outl|inl|wrmsr|syscall|sysenter|lgdt|lidt)\b', mon))
check('stage has no host calls',not re.search(r'\b(syscall|sysenter|wrmsr|inb|outb)\b',stage_src))
check('native build has no libc linking','-lc' not in (ROOT/'HYPERTP/build_native_control.py').read_text())
check('halt + paging explicitly not claimed','NOT COMPLETE' in (ROOT/'RELEASE/NEXT_RELEASE_GATES.md').read_text())
check('legacy source preserved', (ROOT/'FOUNDATION/02_VINE_VM_V2_1.zip').exists())
# Do not check emulator: not run.
results={'passes':sum(x['ok'] for x in checks),'fails':sum(not x['ok'] for x in checks),'not_run':['QEMU guest execution','actual framebuffer capture','physical hardware boot','freestanding QFabric 64-bit gate execution'], 'checks':checks}
(ROOT/'EVIDENCE/STATIC_GATES.json').write_text(json.dumps(results,indent=2)+'\n')
print(f"PASS={results['passes']} FAIL={results['fails']} EMULATOR=NOT_RUN")
raise SystemExit(0 if not results['fails'] else 1)
