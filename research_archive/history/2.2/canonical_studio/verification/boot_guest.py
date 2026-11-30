"""Bounded real-mode x86 instruction interpreter for the recovered HyperTP
image. Executes fetched guest code bytes, including boot sector, BIOS disk
read, far jump, cell transfer, VGA stores and original FS-prefixed CRC.
BIOS interrupts are explicit emulated services. This is independent QA,
not the product runtime or a general PC emulator. Unsupported opcodes fail."""
from pathlib import Path
import re,subprocess,tempfile,struct,hashlib,json,sys,collections
def decode(block,lo,hi):
 with tempfile.NamedTemporaryFile() as f:
  f.write(block);f.flush()
  s=subprocess.check_output(['objdump','-D','-b','binary','-m','i8086',f'--start-address={lo}',f'--stop-address={hi}',f.name],text=True)
 out={}
 for l in s.splitlines():
  a=re.match(r'^\s*([0-9a-f]+):\s*([0-9a-f]{2}(?: [0-9a-f]{2})*)\s*\t\s*(.*)$',l)
  if not a:continue
  i,b,cmd=a.groups();i=int(i,16)
  if not cmd:continue
  m,*rest=cmd.split(None,1);args=rest[0].strip() if rest else ''
  out[i]=(bytes.fromhex(b),m,args)
 return out
class CPU:
 def __init__(self,image,code,keys):
  self.image=bytes(image);self.mem=bytearray(1<<20);self.mem[0x7c00:0x7e00]=image[:512]
  self.code=code;self.r={k:0 for k in ['ax','bx','cx','dx','si','di','sp','bp','cs','ds','ss','es','fs','gs']}
  self.r['ip']=0x7c00;self.c=self.z=0;self.keys=collections.deque(keys)
  self.disks=[];self.text=[];self.cursor=(0,0);self.vga_mode=0;self.halted=False
  self.steps=0;self.decoded_steps=0;self.reps=0;self.counts=collections.Counter()
 def reg(self,k):
  if k in self.r:return self.r[k]
  r=k[0]+'x';return (self.r[r]>>(8 if k[1]=='h' else 0))&255
 def setreg(self,k,v):
  if k in self.r:self.r[k]=v&65535;return
  r=k[0]+'x';shift=8 if k[1]=='h' else 0
  self.r[r]=(self.r[r]&~(255<<shift))|((v&255)<<shift)
 def addr(self,op):
  seg='ds'
  m=re.match(r'%([a-z]s):(.*)',op)
  if m:seg,op=m.groups()
  if '(' in op:
   m=re.fullmatch(r'([^()]*)\(([^()]*)\)',op);assert m,op
   d,regs=m.groups();v=int(d,0) if d else 0
   for r in regs.split(','):
    if r=='%bp' and seg=='ds':seg='ss'
    v+=self.reg(r[1:])
  else:v=int(op,0)
  return ((self.r[seg]<<4)+(v&65535))&0xfffff
 def read(self,op,w):
  if op.startswith('$'):return int(op[1:],0)
  if re.fullmatch(r'%[a-z]{2}',op):return self.reg(op[1:])
  a=self.addr(op);assert a+w<=len(self.mem)
  return int.from_bytes(self.mem[a:a+w],'little')
 def write(self,op,w,v):
  v &= (1<<(8*w))-1
  if re.fullmatch(r'%[a-z]{2}',op):self.setreg(op[1:],v)
  else:
   a=self.addr(op);assert a+w<=len(self.mem)
   self.mem[a:a+w]=v.to_bytes(w,'little')
 def push(self,v):
  self.r['sp']=(self.r['sp']-2)&65535;self.write('%ss:(%sp)',2,v)
 def pop(self):
  v=self.read('%ss:(%sp)',2);self.r['sp']=(self.r['sp']+2)&65535;return v
 def bios(self,n):
  ah,al=self.reg('ah'),self.reg('al')
  if n==0x13:
   assert ah==2,'non-read disk operation refused'
   sector=self.reg('cl')&63;count=al
   assert self.reg('ch')==0 and self.reg('dh')==0 and sector>=1 and sector+count<=19
   addr=(self.r['es']<<4)+self.r['bx'];b=self.image[(sector-1)*512:(sector-1+count)*512]
   assert len(b)==count*512;self.mem[addr:addr+len(b)]=b
   self.disks.append({'sector':sector,'count':count,'destination':addr,'sha256':hashlib.sha256(b).hexdigest()});self.c=0;self.setreg('ah',0)
  elif n==0x10:
   if ah==0:
    assert al==0x13;self.vga_mode=al
   elif ah==2:self.cursor=(self.reg('dh'),self.reg('dl'))
   elif ah==0x0e:
    self.text.append((self.cursor[0],self.cursor[1],chr(al)));self.cursor=(self.cursor[0],self.cursor[1]+1)
   else:raise AssertionError(('video function',ah))
  elif n==0x16:
   if ah==1:self.z=int(not self.keys)
   elif ah==0:
    assert self.keys;self.setreg('al',self.keys.popleft());self.setreg('ah',0)
   else:raise AssertionError(('keyboard',ah))
  else:raise AssertionError(('BIOS interrupt',n))
 def step(self):
  cs,ip=self.r['cs'],self.r['ip'];base=0x7c00 if cs==0 else 0
  assert cs in (0,0x1000)
  b,m,args=self.code[cs][ip-base];phys=(cs<<4)+ip
  assert self.mem[phys:phys+len(b)]==b,('instruction fetch mismatch',cs,ip)
  self.r['ip']=(ip+len(b))&65535
  self.steps+=1;self.decoded_steps+=1;self.counts[m]+=1
  ops=re.split(r',(?=[^)]*(?:\(|$))',args) if args else []
  # Every instruction executed uses the actual decoded bytes from guest image.
  def jump(t):self.r['ip']=(int(t,0)+base)&65535
  if m in ('cli','sti','cld'):return
  if m=='hlt':self.halted=True;return
  if m=='int':self.bios(int(ops[0][1:],0));return
  if m=='ljmp':
   self.r['cs']=int(ops[0][1:],0);self.r['ip']=int(ops[1][1:],0);return
  if m=='call':self.push(self.r['ip']);jump(ops[0]);return
  if m=='ret':self.r['ip']=self.pop();return
  if m=='jmp':jump(ops[0]);return
  if m in ('je','jz','jne','jnz','jb','jc','jae','jnc','ja','jbe'):
   cond={'je':self.z,'jz':self.z,'jne':not self.z,'jnz':not self.z,'jb':self.c,'jc':self.c,'jae':not self.c,'jnc':not self.c,'ja':not(self.c or self.z),'jbe':self.c or self.z}[m]
   if cond:jump(ops[0])
   return
  if m=='loop':
   cx=self.r['cx'];target=(int(ops[0],0)+base)&65535
   if target==ip:
    # Exact repeated self-loop acceleration: no flags modified, CX ends 0.
    n=cx or 65536;self.steps+=n-1;self.r['cx']=0;return
   self.r['cx']=(cx-1)&65535
   if self.r['cx']:self.r['ip']=target
   return
  if m=='rep':
   assert args.startswith('stos ')
   val=self.reg('ax' if '%ax' in args else 'al');w=2 if '%ax' in args else 1
   n=self.r['cx'];a=(self.r['es']<<4)+self.r['di'];assert a+n*w<=len(self.mem)
   self.mem[a:a+n*w]=val.to_bytes(w,'little')*n
   self.r['di']=(self.r['di']+n*w)&65535;self.r['cx']=0;self.reps+=n;return
  if m=='lods':
   self.setreg('al',self.read('%ds:(%si)',1));self.r['si']=(self.r['si']+1)&65535;return
  if m=='push':self.push(self.read(ops[0],2));return
  if m=='pop':self.write(ops[0],2,self.pop());return
  if m=='mul':
   v=self.r['ax']*self.read(ops[0],2);self.r['ax']=v&65535;self.r['dx']=v>>16;self.c=int(v>65535);return
  plain=m
  if m.endswith(('b','w')) and m[:-1] in ('mov','cmp','add','sub','xor','and','inc','dec','test','shl','rol'):
   w=1 if m[-1]=='b' else 2;plain=m[:-1]
  else:w=1 if any(re.fullmatch(r'%[abcd][hl]',x) for x in ops) else 2
  mask=(1<<(w*8))-1
  if plain=='mov':self.write(ops[1],w,self.read(ops[0],w));return
  if plain in ('inc','dec'):
   a=self.read(ops[0],w);v=a+(1 if plain=='inc' else -1)
   self.write(ops[0],w,v);self.z=int((v&mask)==0);return
  if plain in ('xor','and','add','sub','cmp','test','shl','rol'):
   a=self.read(ops[1],w);b1=self.read(ops[0],w)
   if plain=='xor':v=a^b1;self.c=0
   elif plain in ('and','test'):v=a&b1;self.c=0
   elif plain=='add':v=a+b1;self.c=int(v>mask)
   elif plain in ('sub','cmp'):v=a-b1;self.c=int(a<b1)
   elif plain=='shl':
    v=a<<b1;self.c=int(bool(v&(mask+1)))
   else:
    b1%=w*8;v=((a<<b1)|(a>>(w*8-b1)))&mask;self.c=v&1
   if plain!='rol':self.z=int((v&mask)==0)
   if plain not in ('cmp','test'):self.write(ops[1],w,v)
   return
  raise AssertionError(('unsupported instruction',cs,ip,m,args))
 def run(self):
  while not self.halted:
   self.step()
   assert self.decoded_steps<100000,'guest execution bound'
  assert self.disks and self.r['cs']==0x1000 and self.vga_mode==0x13
  return self
 def receipt(self):
  mem=self.mem;row=''.join(x[2] for x in self.text if x[0]==19)
  return {'guest_instructions_including_delay':self.steps,'decoded_steps':self.decoded_steps,
    'vga_string_operations':self.reps,'disk_reads':self.disks,'guest_capsule_valid':mem[0x1051b],
    'frame':int.from_bytes(mem[0x1029a:0x1029c],'little'),'cell_result':int.from_bytes(mem[0x10288:0x1028a],'little'),
    'guest_status_text':row,'halted':self.halted,'vga_sha256':hashlib.sha256(mem[0xa0000:0xafa00]).hexdigest()}
def qualify(image,out):
 image=bytes(image);assert image[510:512]==b'\x55\xaa'
 stage=image[512:512+17*512]
 code={0:decode(image[:512],0,0x36),0x1000:{**decode(stage,0,0x27a),**decode(stage,0x36c,0x518)}}
 good=CPU(image,code,[ord('2'),27]).run();r=good.receipt()
 assert r['guest_capsule_valid']==1 and 'QJ1 3Q 3 EVENTS = '+''.join(str(b) for b in image[4624:4627]) in r['guest_status_text'],r
 # Actual graph cell arithmetic expected at frame zero.
 assert r['cell_result']==((((7^19)+13)^7)+19),r
 # The actual VGA framebuffer is saved as index bytes. BIOS text is separate,
 # as this bounded BIOS implementation logs teletype output, not VGA font ROM.
 (out/'guest_vga.indices').write_bytes(good.mem[0xa0000:0xafa00])
 (out/'guest_text.json').write_text(json.dumps(good.text,indent=1)+'\n')
 failures=[]
 for i in range(24):
  # All eight single-bit corruptions in each of the 24 capsule bytes.
  for j in range(8):
   bad=bytearray(image);bad[4608+i]^=1<<j
   cpu=CPU(bad,code,[ord('2'),27]).run();s=cpu.receipt()
   assert s['guest_capsule_valid']==0,(i,j,s)
   failures.append({'byte':i,'bit':j,'verdict':s['guest_status_text']})
 r['malformed_capsules_refused']=len(failures);r['read_only_disk']=True
 (out/'boot_receipt.json').write_text(json.dumps({'valid':r,'negative':failures},indent=2)+'\n')
 print(json.dumps(r),flush=True)
if __name__=='__main__':
 p=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
 qualify(p.read_bytes(),out)
