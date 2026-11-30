"""Compile the optional portable LLVM path separately from ANF64."""
from pathlib import Path
import ctypes as C,subprocess,argparse
R=Path(__file__).resolve().parents[1]
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--llvm',default='/usr/lib/x86_64-linux-gnu/libLLVM.so.19.1');ap.add_argument('--lld',required=True);ap.add_argument('--destination',type=Path,default=R/'bin');a=ap.parse_args()
 L=C.CDLL(a.llvm);P=C.c_void_p;S=C.c_char_p;I=C.c_int
 def fn(n,r,args):f=getattr(L,n);f.restype=r;f.argtypes=args;return f
 for name in ['X86','AArch64','RISCV']:
  for suf in ['TargetInfo','Target','TargetMC','AsmPrinter']:fn('LLVMInitialize'+name+suf,None,[])()
 ctx=fn('LLVMContextCreate',P,[])()
 buf=fn('LLVMCreateMemoryBufferWithContentsOfFile',I,[S,C.POINTER(P),C.POINTER(S)])
 parse=fn('LLVMParseIRInContext',I,[P,P,C.POINTER(P),C.POINTER(S)])
 get=fn('LLVMGetTargetFromTriple',I,[S,C.POINTER(P),C.POINTER(S)])
 mk=fn('LLVMCreateTargetMachine',P,[P,S,S,S,I,I,I])
 settriple=fn('LLVMSetTarget',None,[P,S]);emit=fn('LLVMTargetMachineEmitToFile',I,[P,P,S,I,C.POINTER(S)])
 D=a.destination.resolve();D.mkdir(parents=True,exist_ok=True);ld=Path(a.lld).resolve()
 for name,triple,cpu,features in [('x86_64','x86_64-none-elf','x86-64',''),('aarch64','aarch64-none-elf','generic',''),('riscv64','riscv64-none-elf','generic-rv64','+m,+a,+f,+d,+c')]:
  for kind,ext in [(0,'s'),(1,'o')]:
   m=P();b=P();e=S();t=P()
   assert not buf(str(R/'native/backdoor.ll').encode(),C.byref(b),C.byref(e)),e.value
   assert not parse(ctx,b,C.byref(m),C.byref(e)),e.value
   assert not get(triple.encode(),C.byref(t),C.byref(e)),e.value
   target=mk(t,triple.encode(),cpu.encode(),features.encode(),3,2,0);assert target
   settriple(m,triple.encode())
   assert not emit(target,m,str(D/f'backdoor-{name}.{ext}').encode(),kind,C.byref(e)),e.value
  subprocess.run([ld,'-nostdlib','-static','-e','qax_dynamic_rref','--image-base=0x10000','-Ttext=0x10000',D/f'backdoor-{name}.o','-o',D/f'backdoor-{name}.elf'],check=True)
  print(name,'native assembly, object, linked callable kernel ELF',flush=True)
 subprocess.run(['ld','-shared','-soname','libqax_backdoor.so',D/'backdoor-x86_64.o','-o',D/'libqax_backdoor.so'],check=True)
if __name__=='__main__':main()
