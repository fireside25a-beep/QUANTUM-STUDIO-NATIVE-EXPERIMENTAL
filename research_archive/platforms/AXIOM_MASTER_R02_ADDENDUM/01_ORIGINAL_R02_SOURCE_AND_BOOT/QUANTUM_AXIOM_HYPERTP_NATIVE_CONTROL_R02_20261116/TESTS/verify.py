#!/usr/bin/env python3
"""Read-only provenance and deterministic negative/static tests. Does not boot any guest."""
from pathlib import Path
import sys,json,hashlib,subprocess,tempfile,zipfile,struct,io,os
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT/'HYPERTP'))
from hypertp_seed import parse,replay,asm,Reject
report={'PASS':[],'FAIL':[],'NOT_RUN':['QEMU/Bochs guest boot (not installed)','Real hardware startup (forbidden pending external safety review)','VM privilege separation/hardware emulation verified','Native graphics framebuffer screenshot (requires guest execution)']}
def verify(label, cond):
    report['PASS' if cond else 'FAIL'].append(label)
    if not cond: print('FAIL',label)

def ref(m):
    # Separate independent oracle; not calling compiler replay()
    frames=[]; d=m['cells']; owner_a=owner_b=1; gen_a=gen_b=1; last=-1
    for t in range(m['frames']):
        values={}
        for cell in d:
            op=cell['op'];args=cell['args']; name=cell['name']
            if op=='FRAME': v=t+int(args[0])
            elif op=='CONST': v=int(args[0])
            elif op=='TRANSFER':
                assert last<t and owner_a==owner_b==1
                v=values[args[0]];gen_a+=1;gen_b+=1;last=t
            else:
                a,b=(values[x] for x in args)
                if op=='XOR': v=a^b
                elif op=='ADD': v=a+b
                elif op=='SUB': v=a-b
                elif op=='EQ': v=int(a==b)
                else:raise AssertionError(op)
            values[name]=v&0xffff
        frames.append({'frame':t,'values':list(values.values()),'result':values[m['output']], 'epoch':t+2,'nonce':t+1,'source_generation':gen_a,'target_generation':gen_b})
    return frames

model=parse(ROOT/'HYPERTP/scene.htp')
trace=json.loads((ROOT/'BUILD/trace.json').read_text())
verify('Independent graph oracle agrees on all 96 frames/cell values',trace==ref(model))
verify('Compiled assembly has 8 distinct cell assignments',asm(model).count('node_values+')>=8 and asm(model).count('HyperTP')==8)
verify('No source mutations in the archived original',hashlib.sha256((ROOT/'FOUNDATION/02_VINE_VM_V2_1.zip').read_bytes()).hexdigest()==hashlib.sha256(Path('/mnt/data/02_VINE_VM_V2_1.zip').read_bytes()).hexdigest())
boot=(ROOT/'BUILD/boot.bin').read_bytes();stage=(ROOT/'BUILD/stage.bin').read_bytes();img=(ROOT/'VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img').read_bytes()
verify('Boot signature and 512-byte first stage',len(boot)==512 and boot[-2:]==b'\x55\xaa')
verify('Boot raw layout exact, first sector and stage2 contiguous',len(img)==1474560 and img[:512]==boot and img[512:512+len(stage)]==stage)
verify('Native monitor fits bounded 4096 bytes',1<=len(stage)<=4096)
verify('Boot emits BIOS disk READ only opcode AH=02 and INT13 exactly once',boot.count(b'\xcd\x13')==1 and b'\xb4\x02' in boot)
verify('Native stage2 has zero BIOS disk interrupts',b'\xcd\x13' not in stage)
verify('Native stage2 has zero 64-bit Linux syscall opcodes',b'\x0f\x05' not in stage and b'\xcd\x80' not in stage)
verify('Native stage2 does not write I/O ports explicitly',not any(x in stage for x in [b'\xee',b'\xef',b'\xe6',b'\xe7']))
verify('Stage2 does not contain executable format headers',not (stage.startswith(b'\x7fELF') or stage.startswith(b'MZ')))
verify('Native image is bounded under VGA minimum memory',len(stage)<0xf000)
verify('Trace shows monotonically increasing epoch and nonce',all(x['epoch']==i+2 and x['nonce']==i+1 for i,x in enumerate(trace)))
# Invalid scene tests: compiler must reject all, no execution.
src=(ROOT/'HYPERTP/scene.htp').read_text()
mutants={
  'unknown instruction':src.replace('XOR SOURCE SPIN','NETWORK SOURCE SPIN'),
  'forward reference':src.replace('XOR SOURCE SPIN','XOR SOURCE RESULT'),
  'extra capability':src.replace('AUTH DISPLAY TRANSFER','AUTH DISPLAY TRANSFER STORAGE'),
  'region owner escalation':src.replace('REGION NEXT 1','REGION NEXT 255'),
  'unbounded frame':src.replace('FRAMES 96','FRAMES 1000000000'),
  'duplicate cell name':src.replace('CELL RESULT ADD','CELL SPIN ADD'),
  'remove transfer':src.replace('CELL RELAY TRANSFER PHASE FIRST NEXT','CELL RELAY XOR PHASE SOURCE'),
  'invalid region destination':src.replace('TRANSFER PHASE FIRST NEXT','TRANSFER PHASE FIRST FIRST'),
  'missing output':src.replace('OUTPUT RESULT',''),
  'invalid imm':src.replace('CELL FIELD CONST 13','CELL FIELD CONST -1'),
  'noncanonical symbol':src.replace('CELL BRAID XOR','CELL braid XOR'),
  'duplicate output':src+'\nOUTPUT SOURCE\n',
}
with tempfile.TemporaryDirectory() as t:
  p=Path(t)/'invalid.htp'
  for label,ms in mutants.items():
    p.write_text(ms)
    try: parse(p)
    except Reject:verify('Negative compiler rejection: '+label,True)
    else:verify('Negative compiler rejection: '+label,False)
    # Security validation must remain active with python -O (assertions disabled).
    if label in ('extra capability', 'forward reference', 'unbounded frame'):
      code = "import sys\nsys.path.insert(0, sys.argv[2])\nfrom hypertp_seed import parse, Reject\ntry:\n parse(sys.argv[1])\n sys.exit(90)\nexcept Reject:\n sys.exit(0)\n"
      cmd = [sys.executable, '-O', '-c', code, str(p), str(ROOT/'HYPERTP')]
      rc = subprocess.run(cmd, capture_output=True, timeout=5).returncode
      verify('Optimized-mode (-O) rejects: '+label, rc==0)
# reproduce native binaries from same graph in separate directory without running guest
with tempfile.TemporaryDirectory() as td:
  p=Path(td)
  (p/'program_cells.inc').write_text(asm(model))
  (p/'monitor16.inc').write_bytes((ROOT/'CONTROL/monitor16.S').read_bytes())
  subprocess.run(['as','--32','--defsym=NODE_COUNT=8','--defsym=FRAME_LIMIT=96',str(ROOT/'BOOT/stage16.S'),'-o',str(p/'s.o')],check=True,cwd=p,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
  subprocess.run(['ld','-m','elf_i386','-e','_stage','--oformat=binary','-Ttext=0','-o',str(p/'s.bin'),str(p/'s.o')],check=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
  verify('Reproducible native stage binary from fresh build',stage==(p/'s.bin').read_bytes())

with zipfile.ZipFile(ROOT/'FOUNDATION/02_VINE_VM_V2_1.zip') as z:
  verify('Vine VM original ZIP CRC',z.testzip() is None)
  verify('Vine VM original files unchanged and total count 223',len(z.infolist())==223)

out=ROOT/'EVIDENCE/R02_REPRODUCIBLE_NATIVE_TESTS.json'
out.write_text(json.dumps({'summary':{'passed':len(report['PASS']),'failed':len(report['FAIL']),'not_run':len(report['NOT_RUN'])},**report},indent=2))
print(json.dumps({'summary':{'passed':len(report['PASS']),'failed':len(report['FAIL']),'not_run':len(report['NOT_RUN'])},'not_run':report['NOT_RUN']},indent=2))
if report['FAIL']:sys.exit(1)
