"""Independent Pauli symplectic checker of native ANF64 ancilla measurement runs.
Executes actual 3072-qubit packet through opt-in tableau native executable.
"""
import subprocess,struct,pathlib,time,json
P=pathlib.Path(__file__).resolve().parents[1]
BUILD=P/'build/r4_6_1'

def f(d):
 h=14695981039346656037
 for x in d:h=((h^x)*1099511628211)&((1<<64)-1)
 return h

def sites(x,y):
 idx=lambda x,y,sub:2*(32*(y%32)+(x%32))+sub
 return [idx(x,y,0),idx(x,y,1),idx(x+1,y,0),idx(x+1,y-1,1),idx(x+1,y-1,0),idx(x,y-1,1)]

axes=[1,2,3,1,2,3]
plaquettes=[sites(i%32,i//32) for i in range(1024)]
def expected(site,axis):
 return [int(any(q==site and typ!=axis for q,typ in zip(p,axes))) for p in plaquettes]

cases=[(0,1),(0,2),(0,3),(2047,1),(2047,3),(63,2),(64,3),(1024,1)]
reports=[]
for site,axis in cases:
 t=time.monotonic()
 name=f'plaq_site{site}_axis{axis}'
 e=subprocess.run([str(BUILD/'plaquette_measure.x86_64')],input=f'SPINPLA {site} {axis} 1024\n'.encode(),capture_output=True,timeout=18)
 assert e.returncode==0 and e.stdout,(site,axis,e.stderr)
 raw=e.stdout
 head=struct.unpack_from('<7Q',raw)
 assert head[:3]==(55183137658945,2,3072),(site,axis,head)
 assert head[3]==38913 and head[4]==len(raw) and head[5]==1
 assert struct.unpack_from('<Q',raw,48)[0]==f(raw[64:])
 t1=time.monotonic()
 p=subprocess.run([str(BUILD/'plaquette_tableau.x86_64')],input=raw,capture_output=True,timeout=25)
 assert p.returncode==0,(site,axis,p.stderr,p.returncode)
 b=p.stdout
 assert len(b)==65600
 h=struct.unpack_from('<8Q',b)
 assert h[:5]==(55183070550081,2,3072,38913,2048)
 ev=[struct.unpack_from('<4Q',b,64+i*32) for i in range(2048)]
 assert all(item[1]==2048+i%1024 for i,item in enumerate(ev))
 assert all(item[2]==0 and item[3] in (1,2) for item in ev[:1024])
 want=expected(site,axis)
 assert all(ev[1024+i][2]==want[i] and ev[1024+i][3]==1 for i in range(1024))
 assert sum(want)==2,(site,axis,sum(want))
 elapsed=time.monotonic()-t
 reports.append({'fault_site':site,'fault_axis':axis,'flipped_plaquettes':[j for j,b in enumerate(want) if b], 'packet_ops':head[3],'measurement_events':len(ev),'elapsed_s':elapsed, 'emit_s':t1-t, 'readout_hash':h[5]})
 (P/'QUALIFICATION'/f'{name}.axqs').write_bytes(raw)
 (P/'QUALIFICATION'/f'{name}.axqo').write_bytes(b)
 print('PASS native ancilla pair',site,axis,'plaquettes',reports[-1]['flipped_plaquettes'],round(elapsed,3),flush=True)

bad_inputs=[b'',b'SPINPLA -1 1 1024\n',b'SPINPLA 2048 1 1024\n',b'SPINPLA 0 0 1024\n',b'SPINPLA 0 4 1024\n',b'SPINPLA 0 1 0\n',b'SPINPLA 0 1 1025\n',b'SPINPLA 0 1 10 extra\n']
for bad in bad_inputs:
 p=subprocess.run([str(BUILD/'plaquette_measure.x86_64')],input=bad,capture_output=True,timeout=15)
 assert p.returncode!=0 and not p.stdout,('bad_input_accepted',bad)

# Native symbolic plaquette consistency, including all 1024^2 commutation checks.
p=subprocess.run([str(BUILD/'plaquette_flux.x86_64')],input=b'PLAQ 1 0 1\n',capture_output=True,timeout=15)
assert p.returncode==0 and len(p.stdout)==192
assert struct.unpack_from('<8Q',p.stdout)[5]==2
assert struct.unpack_from('<Q',p.stdout,56)[0]==f(p.stdout[64:])

(P/'QUALIFICATION'/'PLAQUETTE_NATIVE_RESULT.json').write_text(json.dumps({'cases':reports,'invalid_input_refusals':len(bad_inputs),'total_events':len(reports)*2048,'independent_pauli_syndrome_agreement':True,'qualified':'native 3072-qubit tableau two-round postselected plaquette measurements, not ground-state/braiding proof'},indent=2)+'\n')
print('PASS',len(cases),'native 3072-qubit tableau circuits; total actual measurement events:',len(reports)*2048,'negative:',len(bad_inputs))
