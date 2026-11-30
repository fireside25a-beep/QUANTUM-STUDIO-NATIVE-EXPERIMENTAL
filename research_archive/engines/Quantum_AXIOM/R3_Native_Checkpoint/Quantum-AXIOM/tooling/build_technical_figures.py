#!/usr/bin/env python3
"""Generate documentary 3D architecture figures from signed source and evidence."""
import base64
import hashlib
import json
import math
from pathlib import Path
import struct
from html import escape

ROOT = Path(__file__).resolve().parents[1]
ENGINE = ROOT / 'engine'
OUT = ROOT / 'docs/technical'
FIG = OUT / 'figures'
MODEL = OUT / 'model'
FIG.mkdir(parents=True, exist_ok=True)
MODEL.mkdir(parents=True, exist_ok=True)

def source(path, anchor):
    data = (ROOT/path).read_bytes()
    if anchor.encode() not in data:
        raise ValueError(f'missing source anchor {path}: {anchor}')
    return hashlib.sha256(data).hexdigest()

anchors = {
    'engine/native/selfhost/compiler.anf': 'label compile_next',
    'engine/native/selfhost/build_selfhost.py': 'for generation in range(1,4)',
    'engine/native/seed/native_seed_emitter.S': 'decode:',
    'engine/native/machine/quantum_machine.anf': 'label enter_vm',
    'engine/native/machine/quantum_core.anf': 'label quantum_apply',
    'engine/native/machine/reverse_history.anf': 'label',
    'engine/docs/MACHINE_ABI.md': '4,096-byte',
}
hashes = {p: source(p, a) for p,a in anchors.items()}
machine = json.loads((ENGINE/'evidence/native_machine_acceptance.json').read_text())
selfhost = json.loads((ENGINE/'evidence/native_self_hosting.json').read_text())
summary = json.loads((ENGINE/'evidence/VERIFICATION_SUMMARY.json').read_text())
assert all(x['status']=='PASS' for x in (machine,selfhost,summary))
assert machine['selfhost_generations']==len(selfhost['native_generations'])==3
assert machine['maximum_nested_depth']==16
chain = machine['seed_generation_chain']
assert len(chain)==machine['native_seed_generations']==machine['complete_seed_history_restorations']==12
for i in range(11):
    assert chain[i]['next_seed_sha256']==chain[i+1]['seed_sha256']

NAVY='#081422'; PANEL='#10283b'; EDGE='#33516b'; WHITE='#e9f2fb'
TEAL='#52dfc4'; BLUE='#5e9df9'; AMBER='#ffc275'; MUTED='#9fb1c5'
def T(x,y,s,sz=20,color=WHITE,weight=500):
    return f'<text x="{x:.1f}" y="{y:.1f}" fill="{color}" font-family="DejaVu Sans,Arial,sans-serif" font-size="{sz}" font-weight="{weight}">{escape(str(s))}</text>'
def svg(title,desc,body,w=1400,h=860):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" role="img" aria-labelledby="title description"><title id="title">{escape(title)}</title><desc id="description">{escape(desc)}</desc><defs><linearGradient id="bg" x2="1" y2="1"><stop stop-color="#102943"/><stop offset="1" stop-color="{NAVY}"/></linearGradient><linearGradient id="face" x2="0" y2="1"><stop stop-color="#224866"/><stop offset="1" stop-color="{PANEL}"/></linearGradient><filter id="shadow"><feGaussianBlur stdDeviation="11"/></filter></defs><rect width="{w}" height="{h}" fill="url(#bg)"/>{body}</svg>\n'''
def prism(x,y,w,h,depth,color,label,sub):
    x=float(x);y=float(y);d=float(depth)
    front=f'{x},{y} {x+w},{y} {x+w},{y+h} {x},{y+h}'
    top=f'{x},{y} {x+d},{y-d*.45} {x+w+d},{y-d*.45} {x+w},{y}'
    right=f'{x+w},{y} {x+w+d},{y-d*.45} {x+w+d},{y+h-d*.45} {x+w},{y+h}'
    return (f'<rect x="{x+15}" y="{y+20}" width="{w+d}" height="{h}" fill="#000" opacity=".27" filter="url(#shadow)"/>'
            f'<polygon points="{top}" fill="{color}" opacity=".52" stroke="{color}"/>'
            f'<polygon points="{right}" fill="{color}" opacity=".26" stroke="{color}"/>'
            f'<polygon points="{front}" fill="url(#face)" stroke="{color}" stroke-width="2"/>'
            +T(x+17,y+32,label,19,color,700)+T(x+17,y+65,sub,14,MUTED))
def line(x1,y1,x2,y2,color=TEAL,width=3):
    return f'<path d="M{x1},{y1} L{x2},{y2}" stroke="{color}" stroke-width="{width}" fill="none" opacity=".8"/>'

nodes=[
 ('Source','engine/native/selfhost/compiler.anf',1,2,0,'source'),
 ('Bootstrap','engine/native/selfhost/build_selfhost.py',4,2,0,'source'),
 ('Seed emitter','engine/native/seed/native_seed_emitter.S',4,1,1,'native'),
 ('Native generations','engine/native/selfhost/anf_stage3.x86_64',7,2,1,'native'),
 ('Machine source','engine/native/machine/quantum_machine.anf',7,1,2,'source'),
 ('Machine kernel','engine/native/machine/quantum_machine.x86_64',10,1,2,'native'),
 ('History source','engine/native/machine/reverse_history.anf',7,0,3,'source'),
 ('Inverse kernel','engine/native/machine/reverse_history.x86_64',10,0,3,'native'),
 ('Recorded states','engine/evidence/nested_machine.history',13,1,3,'evidence'),
]
for _,p,*_ in nodes:assert (ROOT/p).is_file(),p
edges=[(0,1),(1,2),(2,3),(3,4),(4,5),(3,6),(6,7),(5,8),(7,8)]

body=T(66,76,'SOURCE  /  COMPILER  /  MACHINE  /  JOURNAL',29,TEAL,700)
body+=T(66,111,'Axonometric layout of verified build and execution relationships',17,MUTED)
positions=[]
for name,p,x,y,z,kind in nodes:
    sx=68+x*91-z*43;sy=620-y*165-z*34
    positions.append((sx,sy))
for a,b in edges:
    x1,y1=positions[a];x2,y2=positions[b]
    body+=line(x1+100,y1+45,x2+100,y2+45,TEAL if a in (0,1,2,3) else BLUE)
for (name,p,*_), (sx,sy) in zip(nodes,positions):
    kind=next(n[5] for n in nodes if n[0]==name)
    color={'source':TEAL,'native':BLUE,'evidence':AMBER}[kind]
    body+=prism(sx,sy,205,79,22,color,name,p.split('/')[-1])
body+=T(67,818,'Position and depth are documentary. No device topology or physical qubit geometry is implied.',16,MUTED)
(FIG/'01_source_machine_isometric.svg').write_text(svg('Source to machine architecture','Compiler, machine and journal source nodes bound to real repository files. Isometric depth is documentary.',body))

body=T(62,72,'ONE BANK, NESTED OWNERSHIP',29,TEAL,700)
body+=T(62,108,f"Measured maximum guest depth: {machine['maximum_nested_depth']}; one 32 qubit stabilizer bank",18,MUTED)
for k in range(16):
    x=90+k*69;y=210+k*21
    shade=TEAL if k==15 else BLUE
    body+=prism(x,y,158,70,15,shade,f'{k+1:02d} / FRAME',f'owner depth {k+1}')
body+=prism(850,666,400,92,30,AMBER,'PAULI BANK','64 rows / 32 virtual qubits')
body+=line(650,625,850,718,AMBER,4)
body+=T(62,819,'Each call transfers ownership. The parent suspends. Frames clear on return.',16,MUTED)
(FIG/'02_guest_frames_isometric.svg').write_text(svg('Nested machine guest ownership','Sixteen recorded guest levels and one shared 32 qubit bank. Diagram does not depict sixteen physical banks.',body))

body=T(62,73,'RECORDED SEED AND JOURNAL CHAIN',29,TEAL,700)
body+=T(62,108,'Twelve actual generations linked by retained next-seed SHA-256 identities',18,MUTED)
coords=[]
for i in range(12):
    x=93+i*103;y=247+(i%3)*136
    coords.append((x,y))
for i in range(11):
    x1,y1=coords[i];x2,y2=coords[i+1]
    body+=line(x1+51,y1+76,x2+51,y2+76,BLUE,4)
for i,(entry,(x,y)) in enumerate(zip(chain,coords)):
    body+=prism(x,y,87,74,13,TEAL if i in (0,11) else BLUE,f'{i:02d}',entry['seed_sha256'][:9])
    body+=T(x+3,y+106,'journal '+entry['history_sha256'][:7],11,AMBER)
body+=T(62,767,'The reverse traversal reads saved canonical states. Final state alone is insufficient.',17,MUTED)
body+=T(62,801,'SHA prefixes identify actual recorded files; layout is a visualization of the sequence.',15,MUTED)
(FIG/'03_seed_history_braid.svg').write_text(svg('Twelve generation seed history','Recorded seed and journal hash chain with byte-identity checks between next seed and successor.',body))

counts=summary['counts']
metrics=[('Native machine programs',machine['quantum_programs']),('Canonical comparisons',machine['full_frame_comparisons']),('Journal round trips',machine['native_inverse_roundtrips']),('Instruction encodings',machine['assembly_differential_cases']),('Nested guest levels',machine['maximum_nested_depth']),('Restored generations',machine['complete_seed_history_restorations'])]
body=T(62,73,'EXECUTED ACCEPTANCE  /  DIFFERENT UNITS',29,TEAL,700)
body+=T(62,109,'Bars share a count scale; different units make this a coverage view, not a speed benchmark.',17,MUTED)
for i,(label,value) in enumerate(metrics):
    y=171+i*101
    normalized=round(780*value/max(v for _,v in metrics))
    body+=T(62,y+25,label,19,WHITE)
    body+=f'<rect x="410" y="{y}" width="790" height="38" rx="10" fill="#152f49"/>'
    body+=f'<rect x="410" y="{y}" width="{max(9,normalized)}" height="38" rx="10" fill="{TEAL if i%2==0 else BLUE}"/>'
    body+=T(1220,y+29,value,25,AMBER,700)
body+=T(62,822,'Every value is read from engine/evidence/native_machine_acceptance.json.',15,MUTED)
(FIG/'04_acceptance_evidence.svg').write_text(svg('Executed machine acceptance','Six source-linked acceptance counts with explicit different units.',body))

# A self-contained glTF scene stores actual 3D node coordinates and source paths.
positions3=[(float(x),float(y),float(z)) for _,_,x,y,z,_ in nodes]
cube=[-1,-1,-1,1,-1,-1,1,1,-1,-1,1,-1,-1,-1,1,1,-1,1,1,1,1,-1,1,1]
faces=[0,1,2,0,2,3,4,6,5,4,7,6,0,4,5,0,5,1,1,5,6,1,6,2,2,6,7,2,7,3,3,7,4,3,4,0]
payload=bytearray(struct.pack('<24f',*cube)+struct.pack('<36H',*faces))
edge_xyz=[v for p in positions3 for v in p]
while len(payload)%4:payload.append(0)
edge_pos_offset=len(payload);payload+=struct.pack('<'+str(len(edge_xyz))+'f',*edge_xyz)
while len(payload)%4:payload.append(0)
edge_index_offset=len(payload);edge_indices=[v for e in edges for v in e];payload+=struct.pack('<'+str(len(edge_indices))+'H',*edge_indices)
gltf={'asset':{'version':'2.0','generator':'AXIOM source bound technical figure builder'},'scene':0,
 'scenes':[{'nodes':list(range(len(nodes)+1))}],
 'buffers':[{'byteLength':len(payload),'uri':'data:application/octet-stream;base64,'+base64.b64encode(payload).decode()}],
 'bufferViews':[{'buffer':0,'byteOffset':0,'byteLength':96,'target':34962},{'buffer':0,'byteOffset':96,'byteLength':72,'target':34963},{'buffer':0,'byteOffset':edge_pos_offset,'byteLength':len(edge_xyz)*4,'target':34962},{'buffer':0,'byteOffset':edge_index_offset,'byteLength':len(edge_indices)*2,'target':34963}],
 'accessors':[{'bufferView':0,'componentType':5126,'count':8,'type':'VEC3','min':[-1,-1,-1],'max':[1,1,1]}, {'bufferView':1,'componentType':5123,'count':36,'type':'SCALAR','min':[0],'max':[7]}, {'bufferView':2,'componentType':5126,'count':len(nodes),'type':'VEC3','min':[min(p[j] for p in positions3) for j in range(3)],'max':[max(p[j] for p in positions3) for j in range(3)]}, {'bufferView':3,'componentType':5123,'count':len(edge_indices),'type':'SCALAR','min':[0],'max':[len(nodes)-1]}],
 'materials':[{'name':name,'pbrMetallicRoughness':{'baseColorFactor':rgba,'metallicFactor':0.18,'roughnessFactor':0.52},'doubleSided':True} for name,rgba in [('Source',[.31,.87,.77,1]),('Native',[.36,.61,.98,1]),('Evidence',[1,.76,.46,1])]],
 'meshes':[{'primitives':[{'attributes':{'POSITION':0},'indices':1,'material':mat}]} for mat in range(3)]+[{'primitives':[{'attributes':{'POSITION':2},'indices':3,'material':0,'mode':1}]}],
 'nodes':[{'name':name,'mesh':{'source':0,'native':1,'evidence':2}[kind],'translation':[x,y,z],'scale':[.85,.28,.42],'extras':{'source_path':path,'role':kind}} for name,path,x,y,z,kind in nodes]+[{'name':'Build and execution edges','mesh':3}],
 'extras':{'semantics':'Documentary architecture only. Coordinates do not represent physical qubits or hardware layout.','source_hashes':hashes}}
(MODEL/'axiom_architecture.gltf').write_text(json.dumps(gltf,separators=(',',':'))+'\n')
provenance={'status':'SOURCE_BOUND','figure_builder':'tooling/build_technical_figures.py','source_sha256':hashes,
 'evidence_sha256':{p:hashlib.sha256((ENGINE/'evidence'/p).read_bytes()).hexdigest() for p in ('native_machine_acceptance.json','native_self_hosting.json','VERIFICATION_SUMMARY.json')},
 'facts':{'compiler_generations':3,'maximum_guest_depth':16,'virtual_stabilizer_qubits':32,'seed_history_generations':12,'native_machine_programs':machine['quantum_programs'],'canonical_comparisons':machine['full_frame_comparisons']},
 'figures':sorted(p.name for p in FIG.glob('*.svg')),'model':'model/axiom_architecture.gltf'}
(OUT/'FIGURE_PROVENANCE.json').write_text(json.dumps(provenance,indent=2)+'\n')
print('Generated 4 source-bound SVG figures and one self-contained 3D glTF model.')
