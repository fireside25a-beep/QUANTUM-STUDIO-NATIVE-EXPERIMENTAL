"""Use installed LLVM's actual targets via its C API; build-time only."""
import ctypes as C, pathlib, subprocess, sys
D=pathlib.Path(__file__).resolve().parent
L=C.CDLL('/usr/lib/x86_64-linux-gnu/libLLVM.so.19.1')
P=C.c_void_p;S=C.c_char_p;I=C.c_int
def fn(n,r,args):
 f=getattr(L,n);f.restype=r;f.argtypes=args;return f
for name in ['X86','AArch64','RISCV']:
 for suffix in ['TargetInfo','Target','TargetMC','AsmPrinter']:
  fn('LLVMInitialize'+name+suffix,None,[])()
ctx=fn('LLVMContextCreate',P,[])()
buf=fn('LLVMCreateMemoryBufferWithContentsOfFile',I,[S,C.POINTER(P),C.POINTER(S)])
parse=fn('LLVMParseIRInContext',I,[P,P,C.POINTER(P),C.POINTER(S)])
get=fn('LLVMGetTargetFromTriple',I,[S,C.POINTER(P),C.POINTER(S)])
mk=fn('LLVMCreateTargetMachine',P,[P,S,S,S,I,I,I])
settriple=fn('LLVMSetTarget',None,[P,S])
emit=fn('LLVMTargetMachineEmitToFile',I,[P,P,S,I,C.POINTER(S)])
ld=pathlib.Path(sys.argv[1]).resolve()
for name,triple,cpu,features in [('x86_64','x86_64-none-elf','x86-64',''),('aarch64','aarch64-none-elf','generic',''),('riscv64','riscv64-none-elf','generic-rv64','+m,+a,+c')]:
 for kind,ext in [(0,'s'),(1,'o')]:
  m=P();b=P();e=S();t=P()
  assert not buf(str(D/'affine.ll').encode(),C.byref(b),C.byref(e)),e.value
  assert not parse(ctx,b,C.byref(m),C.byref(e)),e.value
  assert not get(triple.encode(),C.byref(t),C.byref(e)),e.value
  target=mk(t,triple.encode(),cpu.encode(),features.encode(),3,0,0)
  assert target
  settriple(m,triple.encode())
  assert not emit(target,m,str(D/f'affine-{name}.{ext}').encode(),kind,C.byref(e)),e.value
 subprocess.run([str(ld),'-nostdlib','-static','-e','qax_affine_rref','-Ttext=0x10000',str(D/f'affine-{name}.o'),'-o',str(D/f'affine-{name}.elf')],check=True)
 print(name,'freestanding native objects and linked ELF',flush=True)
