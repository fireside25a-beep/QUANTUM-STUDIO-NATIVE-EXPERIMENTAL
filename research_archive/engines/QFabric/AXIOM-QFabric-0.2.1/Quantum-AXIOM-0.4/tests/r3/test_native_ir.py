#!/usr/bin/env python3
"""Independent compatibility and adversarial tests, never runtime dependencies."""
import ctypes
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import random
import struct
import subprocess
import tempfile
import time
import unittest
ROOT=Path(__file__).resolve().parents[2]
ENGINE=ROOT/'engine'
BUILD=ROOT/'build/r3'
BIN=BUILD/'axqirc.x86_64'
MACHINE=ENGINE/'native/machine/quantum_machine.x86_64'
REV=ENGINE/'native/machine/reverse_history.x86_64'
EXEC=ENGINE/'native/dense/bin/native_q_execute'
BOOT=ENGINE/'native/selfhost/anf_stage3.x86_64'
spec=importlib.util.spec_from_file_location('reference',ENGINE/'tests/native_dense_regression.py')
REF=importlib.util.module_from_spec(spec);spec.loader.exec_module(REF)
MOPS={0:'HALT',1:'H',2:'S',3:'SDG',4:'CX',5:'X',6:'Y',7:'Z',8:'ENTROPY',9:'EPHASE',16:'CALL',17:'RETURN'}
DOPS={1:'H',2:'X',3:'Y',4:'Z',5:'S',6:'SDG',7:'T',8:'TDG',9:'CX',10:'CZ',11:'MEASURE',12:'RESET',13:'IF1',14:'IF0',15:'RZ8',16:'BARRIER'}
COUNTS={}
def run(exe,raw=b'',*args):
    return subprocess.run([str(exe),*map(str,args)],input=raw,capture_output=True,timeout=20)
def dense_ir(blob):
    n,c,tag,recs=REF.decode(blob)
    lines=[f'AXQIR 1 DENSE {n} {c} {tag}']
    for op,q,q1,cb,p,_,_ in recs:
        b=q1 if op in (9,10) else cb
        lines.append(f'{DOPS[op]} {q} {b} {p}')
    return '\n'.join(lines)+'\nEND\n'
def machine_ir(blob):
    n=struct.unpack_from('<Q',blob,24)[0];fuel=struct.unpack_from('<Q',blob,32)[0]
    return f'AXQIR 1 MACHINE 32 {fuel} 0\n'+''.join(f'{MOPS[o]} {a} {b} {c}\n' for o,a,b,c in struct.iter_unpack('<QQQQ',blob[4160:4160+32*n]))+'END\n'
class NativeIR(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp=tempfile.TemporaryDirectory();cls.work=Path(cls.tmp.name)
        cls.lib=ctypes.CDLL(str(ENGINE/'native/dense/sdk/libnative_quantum_abi.so'))
        cls.lib.qvu_abi_packet_validate.argtypes=[ctypes.c_void_p,ctypes.c_uint64]
        cls.lib.qvu_abi_packet_validate.restype=ctypes.c_int
    @classmethod
    def tearDownClass(cls):cls.tmp.cleanup()
    def compile(self,text,binary=BIN):
        r=run(binary,text.encode() if isinstance(text,str) else text)
        self.assertEqual(r.returncode,0,r.stderr)
        return r.stdout
    def reject(self,text):
        r=run(BIN,text.encode() if isinstance(text,str) else text)
        self.assertEqual(r.returncode,65,(text[:100],r.stderr))
        self.assertEqual(r.stdout,b'')
        self.assertEqual(r.stderr,b'AXQIR: refused invalid input\n')
    def dense_execute(self,blob):
        self.assertEqual(self.lib.qvu_abi_packet_validate(blob,len(blob)),0)
        n,c,tag,recs=REF.decode(blob)
        rng=random.Random(761)
        draws=[rng.randrange(2**32) for r in recs if r[0] in (11,12)]
        packet=self.work/'program.qvb';packet.write_bytes(blob)
        replay=self.work/'replay';replay.write_bytes(b''.join(struct.pack('<I',x) for x in draws))
        result=run(EXEC,b'',packet,replay,'--trace');self.assertEqual(result.returncode,0,result.stderr)
        steps,gotdraws,outcomes,final,amplitudes=REF.parse_output(result.stdout.decode())
        expected,classic,norm,amps,exout=REF.oracle(n,recs,draws)
        self.assertEqual((steps,gotdraws,outcomes,final['classical'],final['norm'],amplitudes),(expected,draws,exout,classic,norm,amps))
    def test_01_dense_release_packet_identity(self):
        files=sorted((ENGINE/'native/dense').rglob('*.qvb'))
        for f in files:
            with self.subTest(file=f.name):
                blob=f.read_bytes();self.assertEqual(self.compile(dense_ir(blob)),blob)
                self.assertEqual(self.lib.qvu_abi_packet_validate(blob,len(blob)),0)
        COUNTS['dense_release_packets']=len(files)
    def test_02_machine_release_packets_and_history(self):
        files=sorted((ENGINE/'examples/Machine').glob('*.seed'))
        for f in files:
            with self.subTest(file=f.name):
                blob=f.read_bytes();self.assertEqual(self.compile(machine_ir(blob)),blob)
                result=run(MACHINE,blob);self.assertEqual(result.returncode,0)
                restored=run(REV,result.stdout,'seed');self.assertEqual(restored.returncode,0)
                self.assertEqual(restored.stdout,blob)
                reverse=run(REV,result.stdout);self.assertEqual(reverse.returncode,0)
                back=run(REV,reverse.stdout);self.assertEqual(back.returncode,0)
                self.assertEqual(back.stdout,result.stdout)
        COUNTS['machine_release_packets_and_history']=len(files)
    def test_03_native_generation_and_changed_source(self):
        source=(ENGINE/'native/selfhost/compiler.anf').read_bytes()
        previous=BOOT;generations=[]
        for i in range(3):
            result=run(previous,source);self.assertEqual(result.returncode,0)
            exe=self.work/f'anf-{i}';exe.write_bytes(result.stdout);exe.chmod(0o755)
            self.assertEqual(result.stdout,BOOT.read_bytes())
            generated=run(exe,(BUILD/'axqir.anf').read_bytes());self.assertEqual(generated.returncode,0)
            self.assertEqual(generated.stdout,BIN.read_bytes())
            generations.append(hashlib.sha256(result.stdout).hexdigest());previous=exe
        source=(BUILD/'axqir.anf').read_text()
        self.assertEqual(source.count('imm 3 20\ncmp 0 3\nja refuse'),1)
        altered=source.replace('imm 3 20\ncmp 0 3\nja refuse','imm 3 19\ncmp 0 3\nja refuse')
        r=run(previous,altered.encode());self.assertEqual(r.returncode,0)
        exe=self.work/'mutated';exe.write_bytes(r.stdout);exe.chmod(0o755)
        text=b'AXQIR 1 DENSE 20 1 0 H 19 0 0 END'
        self.assertEqual(run(BIN,text).returncode,0)
        self.assertEqual(run(exe,text).returncode,65)
        self.assertEqual(run(exe,text.replace(b'20 1',b'19 1').replace(b'H 19',b'H 18')).returncode,0)
        COUNTS['bootstrap_generations']=generations
    def test_04_random_dense_differential(self):
        rng=random.Random(0x415851)
        for case in range(80):
            nq=rng.randrange(2,7);records=[];lines=[f'AXQIR 1 DENSE {nq} 4 18446744073709551615']
            for _ in range(40):
                op=rng.randrange(1,17);q=rng.randrange(nq);b=0;p=0;c=0;q1=0
                if op in (9,10):q1=b=(q+rng.randrange(1,nq))%nq
                if op in (11,13,14):c=b=rng.randrange(4)
                if op in (13,14):p=rng.randrange(1,9)
                if op==15:p=rng.randrange(-17,18)
                if op==16:q=0
                records.append((op,q,q1,c,p,0,0));lines.append(f'{DOPS[op]} {q} {b} {p}')
            blob=self.compile('\n'.join(lines)+'\nEND\n')
            self.assertEqual(REF.decode(blob)[3],records)
            self.dense_execute(blob)
        COUNTS['dense_random_programs']=80;COUNTS['dense_random_operations']=3200
    def test_05_random_machine_direct_compiler(self):
        rng=random.Random(0x311)
        names={'H':'qh','S':'qs','SDG':'qsdg','X':'qx','Y':'qy','Z':'qz','CX':'qcx'}
        for case in range(80):
            src=['qubits32','qgas 128'];ir=['AXQIR 1 MACHINE 32 128 0']
            for _ in range(50):
                op=rng.choice(list(names));q=rng.randrange(32);b=(q+rng.randrange(1,32))%32 if op=='CX' else 0
                src.append(f'{names[op]} {q}'+(f' {b}' if op=='CX' else ''));ir.append(f'{op} {q} {b} 0')
            src.append('qhalt');ir+=['HALT 0 0 0','END']
            original=run(BOOT,'\n'.join(src).encode());self.assertEqual(original.returncode,0)
            new=self.compile('\n'.join(ir));self.assertEqual(new,original.stdout)
            result=run(MACHINE,new);self.assertEqual(result.returncode,0)
            self.assertEqual(run(REV,result.stdout,'seed').stdout,new)
        COUNTS['machine_random_programs']=80;COUNTS['machine_random_operations']=4080
    def test_06_refusal_corpus(self):
        dense='AXQIR 1 DENSE 2 2 0\n';machine='AXQIR 1 MACHINE 32 128 0\n'
        bad=['','AXQIR','AXQIR 2 DENSE 2 2 0 H 0 0 0 END',dense+'END',dense+'H 0 0 0',dense+'H 0 0 0 END H',dense+'H 0 0 END',dense+'H -1 0 0 END',dense+'H 0 0 -1 END',dense+'H 2 0 0 END',dense+'CX 1 1 0 END',dense+'MEASURE 1 2 0 END',dense+'IF1 0 0 9 END',dense+'IF0 0 0 0 END',dense+'RZ8 0 0 -65536 END',dense+'RZ8 0 0 65536 END',dense+'RZ8 0 0 18446744073709551615 END',dense+'BARRIER 0 1 0 END',dense+'HALT 0 0 0 END',dense+'T 0 0 1 END',dense+'H 0 0 0\x00END',dense+'H 0 0 0\x01END',dense+'H '+'9'*64+' 0 0 END',dense+'H 18446744073709551616 0 0 END',dense+'H +0 0 0 END',dense+'H 0x0 0 0 END',machine+'T 0 0 0 END',machine+'HALT 1 0 0 END',machine+'CALL 0 0 1 END',machine+'CALL 256 0 1 END',machine+'CALL 1 0 0 END',machine+'CALL 1 1 1 END',machine+'CALL 1 0 2 END',machine+'CALL 1 18446744073709551615 1 END',machine+'CX 0 32 0 END',machine+'ENTROPY 0 0 1 END',machine+'RETURN 0 1 0 END']
        for header in ('AXQIR 1 DENSE 0 2 0','AXQIR 1 DENSE 21 2 0','AXQIR 1 DENSE 2 0 0','AXQIR 1 DENSE 2 33 0','AXQIR 1 DENSE 2 2 -1','AXQIR 1 MACHINE 31 128 0','AXQIR 1 MACHINE 32 0 0','AXQIR 1 MACHINE 32 1025 0','AXQIR 1 MACHINE 32 128 1'):
            bad.append(header+' H 0 0 0 END')
        bad.extend([dense+'H 0 0 0\n'*4097+'END',machine+'HALT 0 0 0\n'*1025+'END','#'+'x'*131073])
        for text in bad:
            with self.subTest(source=text[:100]):self.reject(text)
        COUNTS['malformed_sources_refused']=len(bad)
    def test_07_boundaries_and_formatting(self):
        source='AXQIR 1 DENSE 20 32 18446744073709551615\nRZ8 19 0 -65535\nMEASURE 19 31 0\nIF1 19 31 8\nEND'
        blob=self.compile(source)
        self.assertEqual(self.lib.qvu_abi_packet_validate(blob,len(blob)),0)
        self.assertEqual(self.compile('# header\r\n'+source.replace(' ','\t').replace('\n',' # comment\r\n')+' # end'),blob)
        self.assertEqual(len(self.compile('AXQIR 1 DENSE 2 2 0\n'+'H 0 0 0\n'*4096+'END')),65584)
        self.assertEqual(len(self.compile('AXQIR 1 MACHINE 32 1024 0\n'+'HALT 0 0 0\n'*1024+'END')),36928)
        for value in (-65535,65535):
            self.dense_execute(self.compile(f'AXQIR 1 DENSE 2 2 0 H 0 0 0 RZ8 0 0 {value} END'))
if __name__=='__main__':
    started=time.monotonic()
    result=unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromTestCase(NativeIR))
    receipt={'status':'PASS' if result.wasSuccessful() else 'FAIL','suite':'native semantic compatibility slice','tests':result.testsRun,'seconds':time.monotonic()-started,'checks':COUNTS,'native_binary_sha256':hashlib.sha256(BIN.read_bytes()).hexdigest(),'source_sha256':{str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted((ROOT/'native').rglob('*.anf'))},'scope':'Existing G11 compatibility targets only; Q02 and P01 partial. New language self-hosting and scalable tableau not claimed.'}
    (ROOT/'evidence/r3/native_ir.json').write_text(json.dumps(receipt,indent=2)+'\n')
    raise SystemExit(not result.wasSuccessful())
