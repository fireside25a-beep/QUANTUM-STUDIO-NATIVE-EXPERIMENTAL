"""Generate a source-linked technical reference from the canonical, original
implementations. The reference is not a list of file names. It prints each
selected source line once and adds explicitly static code-level commentary."""
from pathlib import Path
import sys, re, hashlib, json, textwrap, collections
from reportlab.pdfgen import canvas
from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from pypdf import PdfReader, PdfWriter

R=Path(sys.argv[1]).resolve();N=R/'canonical_studio';A=N/'affine';B=A/'book'
Q=R/'engines/QFabric/AXIOM-QFabric-0.2.1';E=Q/'Quantum-AXIOM-0.4'
V=R/'platforms/AXIOM_MASTER_R02_ADDENDUM/02_VINE_VM_V2_1_FULL_TREE/02_VINE_VM_V2_1/NS_VINE_LIVE_VM'
H=R/'platforms/AXIOM_MASTER_R02_ADDENDUM/01_ORIGINAL_R02_SOURCE_AND_BOOT/QUANTUM_AXIOM_HYPERTP_NATIVE_CONTROL_R02_20261116'
J=R/'platforms/AXIOM_RECOVERY_SUPPLEMENT/QWATCH_RECOVERED_INPUTS_FROM_QFABRIC_033/qfabric/native/journal'
DF=R/'platforms/NS_NATIVE_DATAFLOW_OS_V1_5'
S=R/'engines/SAT3_HIL/AXIOM_SAT3_NATIVE_HIL_20261121'
fonts='/usr/share/fonts/truetype/dejavu/'
for name,file in [('Sans','DejaVuSans.ttf'),('SansBold','DejaVuSans-Bold.ttf'),('Mono','DejaVuSansMono.ttf')]:
 pdfmetrics.registerFont(TTFont(name,fonts+file))
groups=[]
def add(title,desc,paths):
 groups.append((title,desc,sorted(set(p for p in paths if p.is_file()))))
def glob(p,patterns):
 return [x for pat in patterns for x in p.rglob(pat)]
add('I. Native instruction synthesis and exact amplitude arithmetic',
'This subsystem distinguishes the compiler from the quantum executor. The ANF64 constructor emits native machine instructions. The exact state and path engines implement arithmetic on signed cyclotomic coefficients, including gate dispatch, phase operations, measurement and feedback. Read the code in terms of the ring arithmetic in the scientific chapters, not as a general unbounded dense representation.',
glob(E/'native/apps/state',['*.anf'])+glob(E/'native/nonclifford_paths',['*.anf'])+glob(E/'native/path_compiler',['*.anf'])+glob(E/'engine/native/selfhost',['*.anf'])+[R/'platforms/AXIOM_RECOVERY_SUPPLEMENT/R02_HASH_MATCHED_FOUNDATION_COMPONENTS/Quantum-AXIOM-0.4/engine/native/selfhost/compiler.anf'])
add('II. QFabric instruction set, shared fabric and exact/tableau services',
'QFabric uses a typed command stream and separate producer/worker control. The native runtime publishes sequence numbers, waits for acknowledgment, validates profile width, and records classical outcomes. The instruction compiler, exact gates, measurement and tableau adaptation comprise the execution path. The software fabric is not a physical quantum interconnect.',
glob(Q/'qfabric/native',['*.anf']))
add('III. Packed symplectic tableau and active cellular computation',
'The packed Clifford state uses X and Z words and a sign per row. Its validation, initialization, gates and measurement routines are linked to the lattice emitter, renderer and flux algebra. The cellular repair routine is an active consumer of the emitted measurement record. The distinction between algebraic flux, explicit selected measurement branches and later deterministic repair is preserved.',
glob(E/'native/optin_tableau_v2',['*.anf'])+glob(E/'native/apps/spinliquid',['*.anf'])+[N/'native/cellular_repair.anf'])
add('IV. QVU dense arithmetic, packet ABI and entropy',
'The original dense runtime, input compiler, packet validation and entropy seed implementation express the QVU1 fixed-point contract. These assembly functions define the concrete integer data path and its ABI. The interface header and seed source clarify the distinction between packet validation and physical entropy.',
glob(E/'engine/native/dense/source',['*.S'])+glob(E/'engine/native/dense/sdk',['*.h'])+glob(E/'engine/native/seed',['*.S']))
add('V. Resonance, inverse Fourier transform and hidden-shift computation',
'Resonance consumes trace and period records and synthesizes a numerical Fourier task. Gate-level and FFT paths are distinct algorithms with fixed-point contracts. The hidden-shift implementation exploits a declared bent-function family, and the executor validates its packet prior to the reduction. These implementations are not generic high-width state vectors.',
glob(E/'native/apps/resonance',['*.anf'])+glob(E/'native/hidden_shift_bent',['*.anf']))
add('VI. Portable MISA and native affine synthesis',
'Freestanding MISA routes requests using explicit semantics. The affine kernel performs packed row reduction, records provenance, and emits native Clifford circuits. The optimized emitter scans nonzero coefficient words by trailing-zero extraction, preserving record order. The bridge validates exact input length, returns an explicit contradiction combination, or writes the native tableau command packet.',
[N/'ports/misa.ll',A/'ports/affine.ll',A/'native/affine_bridge.S',A/'native/affine_certificate_check.S',A/'formal/AffineSemantics.lean',N/'formal/CanonicalSemantics.lean',N/'formal/PreludeProof.lean'])
add('VII. Integrated native controller, journal and presentation',
'The controller is a machine-code operation graph rather than a script-driven runtime. The measured cyclic affine bit selects the exact phase operation; the measured wide affine bit controls the post-repair spin mode. The journal seals and verifies records; the assembly console reads frames generated by the native renderer. The original hardware adapters and protocol source provide the actual interface.',
[N/'native/studio_session.S',N/'native/studio_console.S',N/'native/vine_studio.S',N/'native/parity_0.anf',N/'native/parity_1.anf',N/'native/teleport_phase_0.anf',N/'native/teleport_phase_1.anf',R/'unified_machine/machine/bridges/qfm_to_qfcp.anf',R/'unified_machine/machine/bridges/qfm_to_spin.anf']+glob(J,['*.anf'])+glob(R/'unified_machine/studio',['*.anf','*.S']))
add('VIII. HyperTP and the real-mode firmware contract',
'This section documents the original firmware consumer and monitor. The boot sector loads the next stage; the stage validates the capsule before presenting measurements. Real-mode segmented addressing, interrupt services and read-only disk semantics are not equivalent to a complete portable OS boot. Source labels identify actual native boot behavior.',
glob(H,['*.S','*.asm','*.dats','*.datsv']))
add('IX. Vine hardware dataflow, trust, placement and persistence',
'The preserved Vine v2.1 reference library implements graph representation, canonical encoding, cryptographic identity, typed hardware contracts, ring transport, memory safety, waves, native storage, micro-blueprints, paging, placement, hypervisor, live execution, event streams, snapshots, device access and presentation. These are device and hardware transport services. The quantum controller retains algorithmic decisions. Function signatures and original implementation are presented together.',
[x for p in V.iterdir() if p.is_dir() and re.match(r'^(0[1-9]|1[0-8])_',p.name) for x in glob(p,['*.c','*.h'])])
add('X. Native dataflow machine and independent SAT/HIL implementation',
'The dataflow contracts describe finite cells, timing and execution semantics. Their native implementation and hardware-description interfaces remain distinct from quantum witness generation. The standalone SAT/HIL engine includes input validation, seed processing, WalkSAT and DPLL routines; a classical search result cannot establish an efficient general quantum algorithm. The original sources support independent experiments.',
[x for x in glob(DF,['*.dats','*.datsv','*.c','*.h','*.sv']) if 'tests' not in x.parts]+glob(S/'native/anf64',['*.anf'])+glob(S/'programs',['*.anf']))
# Preserve original source identity, omit byte-for-byte duplicates across groups.
seen=set();selected=[];source_index=[]
for title,desc,paths in groups:
 unique=[]
 for p in paths:
  b=p.read_bytes()
  try:s=b.decode('utf-8')
  except UnicodeDecodeError:continue
  h=hashlib.sha256(b).hexdigest()
  if h in seen:continue
  seen.add(h);unique.append((p,s,h))
 if unique:selected.append((title,desc,unique))
base=PdfReader(str(B/'Scientific_Foundations.pdf'))
offset=len(base.pages);W,Hh=A4
c=canvas.Canvas(str(B/'Implementation_Reference.pdf'),pagesize=A4,pageCompression=1)
c.setTitle('Quantum AXIOM | Native Implementation Reference');c.setAuthor('Alexandru Moraru')
NAVY='#193047';TEAL='#168878';GRAY='#526777';LIGHT='#c6d4dc';INK='#223447'
pagenum=offset; y=0; chapter=''; entries=[]; active_module=None; openpage=False
def color(h):c.setFillColor(HexColor(h))
def newpage():
 global pagenum,y,openpage
 if openpage:c.showPage()
 openpage=True;pagenum+=1
 color(GRAY);c.setFont('Sans',8.2);c.drawString(42,Hh-28,'QUANTUM AXIOM  |  NATIVE IMPLEMENTATION REFERENCE')
 c.drawRightString(W-42,Hh-28,'ENGINEERING HANDBOOK')
 c.setStrokeColor(HexColor(LIGHT));c.line(42,Hh-36,W-42,Hh-36)
 c.line(42,32,W-42,32);c.drawString(42,20,'Alexandru Moraru  |  November 2026');c.drawRightString(W-42,20,str(pagenum))
 y=Hh-53
 if chapter:
  color(GRAY);c.setFont('Sans',8.0);c.drawString(42,y,chapter[:100]);y-=14
def ensure(n):
 global y
 if not openpage or y-n<45:newpage()
def para(s,fs=10,lead=14,indent=0,fill=INK,font='Sans'):
 global y
 for para in s.splitlines():
  maxwidth=W-84-indent
  words=para.split();line=''
  if not words:
   ensure(lead);y-=lead;continue
  for w in words:
   t=(line+' '+w).strip()
   if line and pdfmetrics.stringWidth(t,font,fs)>maxwidth:
    ensure(lead);color(fill);c.setFont(font,fs);c.drawString(42+indent,y,line);y-=lead;line=w
   else:line=t
  if line:
   ensure(lead);color(fill);c.setFont(font,fs);c.drawString(42+indent,y,line);y-=lead
def heading(s,fs=16):
 global y
 ensure(28);para(s,fs,fs+5,fill=NAVY,font='SansBold');y-=5
def annotate_anf(lines):
 # Each code label's annotation is inferred solely from the actual basic block.
 # It states syntactic effects, not unproved full-program invariants.
 notes={};idx=[i for i,l in enumerate(lines) if re.match(r'^\s*label\s+\S+',l)]
 for k,i in enumerate(idx):
  end=idx[k+1] if k+1<len(idx) else len(lines)
  seg=[l.strip() for l in lines[i+1:end] if l.strip() and not l.lstrip().startswith('#')]
  if not seg:continue
  q=[x.split() for x in seg]
  ops=[x[0] for x in q]
  if set(ops)<= {'dq','db','dw','dd','space','align','bss','data','code','str'}:continue
  calls=[x[1] for x in q if x[0]=='call' and len(x)>1]
  branches=[(x[0],x[1]) for x in q if x[0].startswith('j') and len(x)>1]
  addresses=list(dict.fromkeys(x[2] for x in q if x[0]=='addr' and len(x)>2))
  comparisons=[f'{x[0]} {x[1]} {x[2]}' for x in q if x[0] in ('cmp','test') and len(x)>2]
  io=[];cur=None
  for x in q:
   if x[0]=='imm' and len(x)>2 and x[1]=='0':
    try:cur=int(x[2],0)
    except ValueError:cur=None
   if x[0]=='syscall':io.append(cur);cur=None
  syscall={0:'read',1:'write',2:'open',3:'close',9:'mmap',11:'munmap',24:'sched_yield',39:'getpid',57:'fork',60:'exit',61:'wait4',110:'getppid',157:'prctl',318:'getrandom'}
  parts=[]
  if comparisons:parts.append('tests '+', '.join(comparisons[:3]))
  if addresses:parts.append('addresses '+', '.join(addresses[:5]))
  if calls:parts.append('calls '+', '.join(dict.fromkeys(calls)))
  if branches:parts.append('branches '+', '.join(f'{op} {t}' for op,t in branches[:5]))
  if io:parts.append('system call '+', '.join(syscall.get(v,str(v)) if v is not None else 'register-selected' for v in io))
  if 'ret' in ops:parts.append('returns to caller')
  if any(op.startswith('q') for op in ops):parts.append('QISA operations '+', '.join(dict.fromkeys(op for op in ops if op.startswith('q'))))
  # Keep descriptions compact and avoid generating generic filler.
  if parts:notes[i]='Block: '+'; '.join(parts)+'.'
 return notes
def annotate_c(lines):
 notes={}
 sig=re.compile(r'^\s*(?:static\s+)?(?:[\w*]+\s+)+([A-Za-z_]\w*)\s*\(')
 for i,l in enumerate(lines):
  m=sig.match(l)
  if not m or l.strip().startswith(('return','if','for','while','switch','typedef')):continue
  chunk=' '.join(lines[i:i+5]);j=chunk.find('{');semi=chunk.find(';')
  if j<0 or 0<=semi<j:continue
  name=m.group(1)
  body=' '.join(lines[i:min(i+60,len(lines))])
  checks=re.findall(r'\bif\s*\(([^)]{1,110})\)',body)
  calls=[x for x in re.findall(r'\b([A-Za-z_]\w*)\s*\(',body) if x not in {name,'if','for','while','switch','sizeof','return'}]
  msg='Function '+name
  if checks:msg+='; first visible conditions: '+', '.join(checks[:2])
  if calls:msg+='; visible calls: '+', '.join(dict.fromkeys(calls[:7]))
  notes[i]=msg+'.'
 return notes
def annotate_other(lines):
 notes={}
 for i,l in enumerate(lines):
  if re.match(r'^\s*define\s+',l):
   m=re.search(r'@([\w.]+)\(',l)
   if m:notes[i]='Native IR entry '+m.group(1)+'; the typed argument list below defines the calling interface.'
  elif re.match(r'^\s*(theorem|def|lemma)\s+',l):
   m=re.match(r'^\s*(theorem|def|lemma)\s+([\w.]+)',l)
   if m:notes[i]=('Formal declaration ' if m.group(1)=='theorem' else 'Definition ')+m.group(2)+'. The statement and proof/source follow.'
  elif re.match(r'^\s*\.global\s+',l):
   notes[i]='Exported machine symbol(s): '+l.split('.global',1)[1].strip()+'.'
 return notes
def module_name(p,lines):
 # Section names follow semantic function names. Source provenance hashes tie
 # exact lines to sources, while scientific prose does not enumerate paths.
 for l in lines[:12]:
  t=l.strip()
  if t.startswith('# ') and len(t)>18 and 'include' not in t and 'define' not in t:return t[2:].rstrip('.')
  if t.startswith('// ') and len(t)>18:return t[3:].rstrip('.')
  if t.startswith('; ') and len(t)>18:return t[2:].rstrip('.')
 tokens=[p.parent.name,p.stem]
 return ' / '.join(x.replace('_',' ').replace('-',' ').title() for x in tokens)
def code_line(number,line,first=True):
 global y
 # Original line text is printed completely; long lines wrap with indentation.
 line=line.expandtabs(4)
 maxcols=103
 parts=[line[i:i+maxcols] for i in range(0,len(line),maxcols)] or ['']
 for j,t in enumerate(parts):
  ensure(9.0)
  color('#8396a1');c.setFont('Mono',7.0);c.drawRightString(70,y,str(number) if j==0 else '>')
  color(TEAL if t.lstrip().startswith(('#',';','//','/*','*')) else NAVY if re.match(r'^\s*(label\s|define\s|theorem\s|\.[a-z]+)',t) else INK)
  c.setFont('Mono',7.6);c.drawString(82,y,t);y-=9.0
# Reference contents, with group names (not archive names)
newpage();heading('Native implementation reference',22);para('Complete line-level reference for the selected canonical source families. Each module includes actual implementation text and concise static control-flow annotations. The surrounding scientific chapters define the mathematical meaning and evidence boundaries.');y-=8
for title,desc,items in selected:
 heading(title,11);para(f'{len(items)} distinct source units; {sum(len(s.splitlines()) for _,s,_ in items):,} original source lines.',9,12,fill=GRAY)
# group starts
for title,desc,items in selected:
 chapter=title;newpage();entries.append((title,pagenum))
 c.bookmarkPage('group_'+str(len(entries)));c.addOutlineEntry(title,'group_'+str(len(entries)),0,False)
 heading(title,20);para(desc,11,15);y-=10
 para('The following code is part of the canonical or preserved original implementation. Branch and call summaries are generated from the actual syntax; they are not proof of complete execution coverage.',9,12,fill=GRAY);y-=12
 for p,s,h in items:
  lines=s.splitlines()
  # annotate source units with provenance + names of entries, not file enumeration
  ensure(90)
  heading(module_name(p,lines)[:160],12)
  labels=re.findall(r'^\s*label\s+(\S+)',s,re.M)
  funcs=re.findall(r'^\s*define\s+[^@]*@([\w.]+)\(',s,re.M)
  symbols=funcs or labels
  if symbols:para('Entry and internal symbols: '+', '.join(symbols[:8])+('. Further symbols are shown at their definitions.' if len(symbols)>8 else '.'),8.5,11,fill=TEAL)
  para(f'Original source: {len(lines):,} lines. SHA-256 {h[:16]}…',8,10,fill=GRAY)
  source_index.append({'source':p.relative_to(R).as_posix(),'sha256':h,'lines':len(lines),'start_page':pagenum,'section':title})
  notes=annotate_anf(lines) if p.suffix=='.anf' else annotate_c(lines) if p.suffix=='.c' else annotate_other(lines)
  for i,line in enumerate(lines):
   if i in notes:
    ensure(29)
    para(notes[i],8.1,10,indent=8,fill=TEAL,font='Sans')
   code_line(i+1,line)
  y-=13
c.save()
# Unified book: scientific sections + source-level handbook. Preserve bookmarks.
writer=PdfWriter();writer.append(str(B/'Scientific_Foundations.pdf'),outline_item='Part I | Scientific foundations and experimental consequence')
writer.append(str(B/'Implementation_Reference.pdf'),outline_item='Part II | Native implementation reference')
writer.add_metadata({'/Title':'Quantum AXIOM | Theoretical Direction and Reference Handbook','/Author':'Alexandru Moraru','/Subject':'Native quantum research, mathematical proofs, implementation and reproducible experiments'})
with open(B/'Quantum_AXIOM_Final_Research_Book.pdf','wb') as f:writer.write(f)
receipt=dict(scientific_pages=offset,reference_pages=pagenum-offset,total_pages=pagenum,source_units=len(source_index),source_lines=sum(x['lines'] for x in source_index),sections=entries)
(B/'reference_source_index.json').write_text(json.dumps(source_index,indent=2)+'\n')
(B/'book_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
print(receipt)
