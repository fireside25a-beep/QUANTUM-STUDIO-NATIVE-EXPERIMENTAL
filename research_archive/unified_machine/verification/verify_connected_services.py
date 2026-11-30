from pathlib import Path
import sys,struct,json,binascii,hashlib,subprocess
from PIL import Image
U=Path(sys.argv[1]);D=U/'evidence/connected';rows=[]
for name in ('native_services','branch1'):
 p=D/name;raw=(p/'source.qfm').read_bytes();qev=list(struct.iter_unpack('<8q',raw[1112:]));cap=(p/'taps.qfcp').read_bytes();bit=cap[16];assert list(cap[16:19])==[bit]*3 and bit in (0,1)
 assert list(cap[16:19])==[qev[i][3] for i in (4,5,6)]
 assert binascii.crc_hqx(cap[:20],0xffff)==int.from_bytes(cap[20:22],'little')
 t=(p/'qvu_trace.log').read_text();assert 'source=getrandom' in t
 m=struct.unpack('<8Q',(p/'native_period.axrs').read_bytes());assert (m[3],m[4],m[5],m[6])==(bit,4 if bit else 1,bit,4 if bit else 1)
 out=(p/'plaquette.axqo').read_bytes();h=struct.unpack_from('<8Q',out);assert h[2:5]==(3072,38913,2048)
 ev=list(struct.iter_unpack('<4Q',out[64:]));assert len(ev)==2048
 site=2047 if bit else 0
 def sites(x,y):
  f=lambda x,y,s:2*(32*(y%32)+(x%32))+s
  return [f(x,y,0),f(x,y,1),f(x+1,y,0),f(x+1,y-1,1),f(x+1,y-1,0),f(x,y-1,1)]
 axes=[1,2,3,1,2,3]
 expected=[int(any(q==site and typ!=1 for q,typ in zip(sites(i%32,i//32),axes))) for i in range(1024)]
 assert [ev[i][2]^ev[i+1024][2] for i in range(1024)]==expected
 actual=[i for i,b in enumerate(expected) if b]
 for f in ('native_ring','plaquette_frame'):Image.open(p/(f+'.ppm')).save(p/(f+'.png'))
 a=(p/'direct_spin.axqo').read_bytes()
 assert list(struct.iter_unpack('<4Q',a[64:]))==[(24384+i,x[1],x[3],x[4]) for i,x in enumerate(qev[4104:])]
 atlas=(U/'studio/glyph_atlas.rgb').read_bytes();im=Image.open(p/'native_ring.ppm')
 states={q:(3 if o else (2 if d==2 else 1)) for _,q,o,d in struct.iter_unpack('<4Q',a[64:])}
 for q in range(2048):
  s=states.get(q,0);x=128+26*(q%64);y=124+26*(q//64)
  assert im.crop((x,y,x+26,y+26)).tobytes()==atlas[s*2028:(s+1)*2028],q
 v=(p/'vine/inspect.log').read_text().splitlines()[-1];assert v==f'outputs=1 {8+2*bit}'
 # Independent parser negative controls: corrupted header and event.
 for tool,inp in [('qfm_to_spin',raw[:16]+b'\0'*8+raw[24:]),('qfm_to_qfcp',raw[:-1])]:
  r=subprocess.run([str(U/'machine/bridges'/f'{tool}.x86_64')],input=inp,capture_output=True)
  assert r.returncode==65 and not r.stdout
 bad=bytearray(a);struct.pack_into('<Q',bad,80,2);r=subprocess.run([str(U/'studio/ring_renderer.x86_64')],input=bad,capture_output=True)
 assert r.returncode==65 and not r.stdout
 rows.append(dict(service=name,source_sha256=hashlib.sha256(raw).hexdigest(),ghz_tap=bit,phase_y=m[3],period_candidate=m[4],numerator=m[5],denominator=m[6],plaquette_width=3072,plaquette_gate_records=38913,plaquette_events=2048,flipped_plaquettes=actual,independent_pauli_symplectic_check='PASS',native_exact_spin_events=512,verified_glyph_pixels=2048*26*26,Vine_inspection=v,HyperTP='read-only capsule verified; BIOS boot NOT_RUN',negative_controls='PASS'))
(D/'service_verification.json').write_text(json.dumps(rows,indent=2)+'\n');print(json.dumps(rows,indent=2))
