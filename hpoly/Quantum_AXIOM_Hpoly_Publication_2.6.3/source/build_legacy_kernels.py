"""Rebuild preserved optional MISA/LLVM kernels, without replacing the ANF64 runtime."""
import argparse,ctypes as C,subprocess,json,hashlib
from pathlib import Path
R=Path(__file__).resolve().parents[1]
A=R/'studio_dependencies/affine';F=R/'studio_dependencies/non_affine'
def sha(x):return hashlib.sha256(x.read_bytes()).hexdigest()
def main():
 p=argparse.ArgumentParser();p.add_argument('--lld',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args();D=a.output.resolve();D.mkdir(parents=True,exist_ok=True);ld=a.lld.resolve()
 L=C.CDLL('/usr/lib/x86_64-linux-gnu/libLLVM.so.19.1');P=C.c_void_p;S=C.c_char_p;I=C.c_int
 def fn(n,r,args):f=getattr(L,n);f.restype=r;f.argtypes=args;return f
 for name in ['X86','AArch64','RISCV']:
  for suf in ['TargetInfo','Target','TargetMC','AsmPrinter']:fn('LLVMInitialize'+name+suf,None,[])()
 ctx=fn('LLVMContextCreate',P,[])()
 buf=fn('LLVMCreateMemoryBufferWithContentsOfFile',I,[S,C.POINTER(P),C.POINTER(S)])
 parse=fn('LLVMParseIRInContext',I,[P,P,C.POINTER(P),C.POINTER(S)])
 get=fn('LLVMGetTargetFromTriple',I,[S,C.POINTER(P),C.POINTER(S)])
 mk=fn('LLVMCreateTargetMachine',P,[P,S,S,S,I,I,I])
 settriple=fn('LLVMSetTarget',None,[P,S]);emit=fn('LLVMTargetMachineEmitToFile',I,[P,P,S,I,C.POINTER(S)])
 targets=[('x86_64','x86_64-none-elf','x86-64',''),('aarch64','aarch64-none-elf','generic',''),('riscv64','riscv64-none-elf','generic-rv64','+m,+a,+f,+d,+c')]
 def compile(ir,prefix,choices):
  for name,triple,cpu,features in choices:
   for kind,ext in [(0,'s'),(1,'o')]:
    m=P();b=P();e=S();t=P()
    assert not buf(str(ir).encode(),C.byref(b),C.byref(e)),e.value
    assert not parse(ctx,b,C.byref(m),C.byref(e)),e.value
    assert not get(triple.encode(),C.byref(t),C.byref(e)),e.value
    machine=mk(t,triple.encode(),cpu.encode(),features.encode(),3,2,0);assert machine
    settriple(m,triple.encode())
    assert not emit(machine,m,str(D/f'{prefix}-{name}.{ext}').encode(),kind,C.byref(e)),e.value
 specs=[('affine',A/'source/affine.ll','qax_affine_rref',A/'source/misa'),('misa',A/'source/misa/misa.ll','qax_misa_route',A/'source/misa'),('frontier',F/'native/misa/frontier.ll','qax_counts',F/'bin/misa')]
 receipts=[]
 for prefix,ir,entry,orig in specs:
  compile(ir,prefix,targets)
  for name,*_ in targets:
   elf=D/f'{prefix}-{name}.elf';obj=D/f'{prefix}-{name}.o'
   subprocess.run([ld,'-nostdlib','-static','-e',entry,'--image-base=0x10000','-Ttext=0x10000',obj,'-o',elf],check=True)
   receipts.append(dict(kernel=prefix,target=name,sha256=sha(elf),object_identical=sha(obj)==sha(orig/obj.name),assembly_identical=sha(D/f'{prefix}-{name}.s')==sha(orig/f'{prefix}-{name}.s')))
 # Original hosted affine ABIs, baseline and optimized.
 compile(A/'source/affine_initial.ll','affine_initial',targets[:1])
 subprocess.run(['gcc','-c',A/'source/affine_bridge.S','-o',D/'affine_bridge.o'],check=True)
 checks=[]
 for name,obj in [('affine_baseline','affine_initial-x86_64.o'),('affine_optimized','affine-x86_64.o')]:
  exe=D/(name+'.x86_64');subprocess.run(['ld','-o',exe,D/'affine_bridge.o',D/obj],check=True)
  orig=A/'bin'/exe.name
  for q in sorted((R/'inputs/affine').glob('*.axaf')):
   raw=q.read_bytes();b=subprocess.run([orig],input=raw,capture_output=True);n=subprocess.run([exe],input=raw,capture_output=True)
   assert (b.returncode,b.stdout,b.stderr)==(n.returncode,n.stdout,n.stderr),(name,q,b.returncode,n.returncode)
   checks.append(dict(kernel=name,input=q.name,returncode=n.returncode,output_sha256=hashlib.sha256(n.stdout).hexdigest(),exact=True))
 (D/'legacy_rebuild_receipt.json').write_text(json.dumps(dict(optional_kernels=receipts,affine_replays=checks),indent=2,sort_keys=True)+'\n')
 print('PASS',len(receipts),'optional target builds and',len(checks),'host affine output comparisons')
if __name__=='__main__':main()
