#!/usr/bin/env python3
"""Build a readable technical PDF from the verified figure and evidence inputs."""
from pathlib import Path
import json, hashlib
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Image, PageBreak, Table, TableStyle, KeepTogether
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.enums import TA_CENTER
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.utils import ImageReader
from reportlab import rl_config
import subprocess
rl_config.invariant=1
root=Path(__file__).resolve().parents[1]
out=root/'docs/technical'
fig=out/'figures'
evidence=json.loads((root/'engine/evidence/native_machine_acceptance.json').read_text())
prov=json.loads((out/'FIGURE_PROVENANCE.json').read_text())
assert evidence['status']=='PASS' and prov['facts']['seed_history_generations']==12
for p,h in prov['source_sha256'].items():
    assert hashlib.sha256((root/p).read_bytes()).hexdigest()==h,p
for p,h in prov['evidence_sha256'].items():
    assert hashlib.sha256((root/'engine/evidence'/p).read_bytes()).hexdigest()==h,p
font='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
bold='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
pdfmetrics.registerFont(TTFont('DV',font))
pdfmetrics.registerFont(TTFont('DV-Bold',bold))
navy=colors.HexColor('#10283B'); teal=colors.HexColor('#087A76'); grey=colors.HexColor('#465D70')
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='TitleA',fontName='DV-Bold',fontSize=28,leading=34,textColor=navy,spaceAfter=16))
styles.add(ParagraphStyle(name='SubA',fontName='DV',fontSize=13,leading=19,textColor=teal,spaceAfter=15))
styles.add(ParagraphStyle(name='HeadA',fontName='DV-Bold',fontSize=17,leading=23,textColor=navy,spaceBefore=15,spaceAfter=11))
styles.add(ParagraphStyle(name='BodyA',fontName='DV',fontSize=9.5,leading=15,textColor=navy,spaceAfter=10))
styles.add(ParagraphStyle(name='SmallA',fontName='DV',fontSize=8,leading=12,textColor=grey,spaceAfter=7))
styles.add(ParagraphStyle(name='CaptionA',fontName='DV',fontSize=8.5,leading=13,textColor=grey,spaceBefore=8,spaceAfter=13))
story=[]
def P(s,style='BodyA'):story.append(Paragraph(s,styles[style]))
def H(s):P(s,'HeadA')
def figpage(number,title,caption):
    png=Path('/tmp')/f'axiom_{number}.png'
    subprocess.run(['inkscape',str(fig/f'{number}.svg'),'--export-type=png','--export-width=1500',f'--export-filename={png}'],stdout=subprocess.DEVNULL,check=True)
    story.append(Image(str(png),width=510,height=313))
    P(caption,'CaptionA')
def new():story.append(PageBreak())
P('QUANTUM AXIOM','TitleA')
P('Native compiler · digital quantum machine · recorded reversible history','SubA')
P('Engine G11 · Distribution g11.1 · Alexandru Moraru','SmallA')
P('Technical dossier', 'HeadA')
P('Quantum AXIOM comprises a native x86-64 ANF64 compiler, a digital 32 virtual qubit stabilizer machine with bounded nested guests, and a complete recorded history protocol. The release also carries a separate dense Q30 digital profile. This document maps the implementation to source files and executed evidence. Three native compiler generations, sixteen tested guest levels and twelve completely restored seed generations are recorded in the shipped reports. These are digital states executed by classical CPUs.')
P('Reading path','HeadA')
for x in ['1. Source, compiler and machine','2. Nested guest ownership','3. Complete recorded seed history','4. Executed acceptance','5. Reproduction, boundaries and distribution']:P(x)
P('Figures and the glTF architecture model are source bound. Their coordinates and apparent depth are editorial; they do not depict physical qubit placement. The generator verifies source anchors, file hashes, evidence status and seed links before drawing. See docs/technical/FIGURE_PROVENANCE.json.','SmallA')
new(); H('1. Source, compiler and machine')
P('The initial constructor establishes a transparent bootstrap. Native generations parse and compile the compiler\'s ANF64 source, then produce the quantum machine and history tool. The compiler contract is engine/docs/ANF64.md. Executable source is engine/native/selfhost/compiler.anf, driven by engine/native/selfhost/build_selfhost.py. The machine and reverse history sources reside in engine/native/machine/.')
figpage('01_source_machine_isometric','', 'Figure 1. Source to compiler, machine and journal relationships. Labels identify actual project files. Visual depth is documentary.')
P('engine/evidence/native_self_hosting.json and native_machine_acceptance.json record three self compilation generations. The acceptance report also records one hundred independent instruction encoding cases. Changed source and unseen programs exercise compiler behavior beyond image identity.','SmallA')
new();H('2. Machine contract and guest ownership')
P('A native packet carries version 1, 32 virtual stabilizer qubits, 1 to 1024 records and bounded fuel. Each instruction has four 64 bit words. The canonical state is 4,096 bytes and stores a 64 row Pauli tableau, control state and sixteen guest frames. Admission checks packet size, fields and tableau relations. engine/docs/MACHINE_ABI.md and engine/native/machine/axiom_machine.h give the exact offsets and opcodes.')
figpage('02_guest_frames_isometric','', 'Figure 2. Maximum tested depth 16. Calls transfer exclusive ownership of one digital bank; the parent suspends. The boxes do not represent separate qubit arrays.')
P('The machine ISA includes QHALT, H, S, SDG, CX, X, Y, Z, QENTROPY, QEPHASE, VMCALL and VMRETURN. Checks constrain code views, guest identities, fuel and returns. Guests have no general syscall or native pointer instruction. Arbitrary native ANF64 programs are outside this guest boundary. RDSEED supplies classical entropy input for a digital phase transition; failure returns an error without a fabricated fallback.','SmallA')
new();H('3. Complete recorded seed history')
P('The history contains the original seed and every canonical state, from admitted initial state to halted final state. Native inverse checks verify size, checksums, epochs and quantum predecessors. Saved states supply the control and entropy preimages needed to restore a recorded generation. A final state alone cannot recover discarded information. The next seed carries the final bank and the actual retained entropy word forward.')
figpage('03_seed_history_braid','', 'Figure 3. Twelve recorded generations. Each retained next seed SHA-256 matches the input SHA-256 for the next generation in engine/evidence/native_machine_acceptance.json.')
P('Two inverse traversals reproduce the original journal byte for byte. This is reversal of retained digital execution history. It does not reverse physical host time, recover unrecorded entropy or clone a physical quantum state. Packet FNV detects accidental corruption; it is not a cryptographic authenticator. The separate legacy 24 image seed record is not this twelve generation history.','SmallA')
new();H('4. Acceptance and separate execution profiles')
P('The machine acceptance record reports 51 native programs, 728 full canonical comparisons, 51 inverse round trips, 100 independent encodings, a maximum nested depth of 16 and twelve restored generations. The figure reads these values from the recorded JSON. Its rows have different units and do not measure performance or physical qubits.')
figpage('04_acceptance_evidence','', 'Figure 4. Recorded counts from engine/evidence/native_machine_acceptance.json. Bars share a count scale; units are distinct.')
P('Native machine: exact Pauli operations on a 32 virtual qubit stabilizer bank, nested ownership and complete history. Dense QVU1: a separate profile with up to 20 virtual qubits and Q30 fixed point amplitudes, non Clifford gates, measurement, reset and feedback. The native machine journal does not apply to the dense packet format. Read engine/docs/DENSE_PACKET_ABI.md and engine/docs/LANGUAGE.md.','SmallA')
new();H('5. Reproduction, boundaries and distribution')
P('Use a disposable copy of the project. Verify the signed engine with bash engine/security/VERIFY_RELEASE.sh. Run make test, regenerate the figures with python3 -B tooling/build_technical_figures.py, then run make check. The fresh extraction report records 61 byte identical rebuilt outputs. docs/technical/REPRODUCIBILITY.md maps claims to raw files and explains independent checks.')
P('Linux x86-64 is the documented target. Shipped dense tools require glibc 2.41 or newer; entropy examples require RDSEED. Windows and ARM64 are untested. Physical coherent qubits and quantum advantage have not been demonstrated. The preserved SNN subset produced a controlled source execution, not an established exact latest prior live checkpoint. A reference sanitizer run retains a host tracing blocker and is not a complete sanitizer pass. docs/technical/RELEASE_QUALITY_MATRIX.md keeps these boundaries visible.')
P('The Linux app download contains executables and operating material without repository presentation. The complete download contains editable source, tests, evidence, tools, figures and this dossier. The sealed engine remains unchanged. docs/DISTRIBUTION.md defines the archive contract. No remote publication is inferred from a local build.')
P('The companion LaTeX manuscript is docs/technical/AXIOM_TECHNICAL_PAPER.tex. Vector SVG and PDF figures are in docs/technical/figures/. The self contained docs/technical/model/axiom_architecture.gltf scene has real 3D geometry and source paths in node metadata, representing editorial architecture only.','SmallA')
def page(canvas,doc):
 canvas.saveState(); w,h=A4
 canvas.setStrokeColor(colors.HexColor('#BDD1D8'));canvas.line(43,h-43,w-43,h-43)
 canvas.setFont('DV',8);canvas.setFillColor(grey);canvas.drawString(43,h-35,'QUANTUM AXIOM  /  G11.1');canvas.drawRightString(w-43,h-35,'SOURCE LINKED TECHNICAL DOSSIER')
 canvas.drawRightString(w-43,30,str(doc.page));canvas.restoreState()
pdf=out/'AXIOM_TECHNICAL_PAPER.pdf'
SimpleDocTemplate(str(pdf),pagesize=A4,leftMargin=43,rightMargin=43,topMargin=61,bottomMargin=47,title='Quantum AXIOM G11 Technical Dossier',author='Alexandru Moraru').build(story,onFirstPage=page,onLaterPages=page)
print(pdf)
