"""Verify mixed-profile execution, replay the complete table in the preserved
native AXIOM spin executor, and independently verify the original spin circuit
from a fresh zero basis. Input/output adapter only, no replacement physics."""
from pathlib import Path
import subprocess, argparse, struct, json, hashlib, time
p=argparse.ArgumentParser();p.add_argument('baseline',type=Path);p.add_argument('unified',type=Path);a=p.parse_args()
U=a.unified.resolve();R=a.baseline.resolve()
B=R/'engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4'
sp=U/'machine/inputs/spin_2048.axqs';pkt=sp.read_bytes()
assert subprocess.check_output([str(B/'bin/spin-emitter')],input=b'SPIN 1 0\n')==pkt
orig=list(struct.iter_unpack('<4Q',pkt[64:]));assert len(orig)==24896
gold=json.loads((R/'experiments/current/native_clause_schedules/chain_grid/chain_12_02_06_02/exact_reference.json').read_text())
def fnv(b):
 h=14695981039346656037
 for x in b:h=((h^x)*1099511628211)&((1<<64)-1)
 return h
def packet(ops):
 b=b''.join(struct.pack('<4Q',*x) for x in ops)
 return struct.pack('<8Q',55183137658945,2,2048,len(ops),64+len(b),1,fnv(b),0)+b
def native(ops):
 b=packet(ops)
 out=subprocess.check_output([str(U/'verification/native_reference/spin_tableau_buffer_corrected.x86_64')],input=b)
 return b,out,list(struct.iter_unpack('<4Q',out[64:]))
def verify(raw,tag,chain=False):
 head=struct.unpack_from('<10Q',raw); assert head[:6]==(355110488238,4,2048,57695 if chain else 33119,4616 if chain else 520,7) and head[7:9]==(32,517),head
 assert len(raw)==1112+(4616 if chain else 520)*64
 ev=list(struct.iter_unpack('<8q',raw[1112:]));coin=ev[0][3];ghz=ev[4][3]
 assert [x[3] for x in ev[:8]]==[coin,coin,0,0,ghz,ghz,ghz,0]
 assert [x[4] for x in ev[1:8]]==[1,1,1,2,1,1,1]
 actual=list(struct.iter_unpack('<4q',raw[80:1104]))
 assert actual==[tuple(gold['coefficients'][i%16]) if i%16<4 and i//16==coin else (0,0,0,0) for i in range(32)]
 if chain:
  fwd=ev[8:2056];rev=ev[2056:4104]
  assert all(x[1]==i and x[3]==1 and x[4]==1 for i,x in enumerate(fwd))
  assert all(x[1]==i and x[3]==0 and x[4]==1 for i,x in enumerate(rev))
 sev=ev[4104 if chain else 8:];assert all(x[1]==4*i and x[2]==8+(i%32) and x[3] in (0,1) and x[4] in (1,2) for i,x in enumerate(sev))
 # Seed and GHZ measurement, reversible fanout, recovery to |0...0>.
 ops=[]
 def add(g,x,y=0,z=0):ops.append((g,x,y,z))
 if coin:add(5,0)
 for i in range(2047):add(4,i,i+1)
 add(8,2047,0,coin)
 for i in reversed(range(2047)):add(4,i,i+1)
 if coin:add(5,0)
 add(8,0);add(8,2047)
 add(1,0)
 for i in range(2047):add(4,i,i+1)
 add(8,0,0,ghz);add(8,2047,0,ghz);add(8,79,0,ghz)
 if ghz:add(5,0)
 add(8,0)
 if ghz:
  for i in range(1,2048):add(5,i)
 # Use the actually observed outcomes as replay inputs, never claim that
 # a replay coin is fresh entropy. Independent executor recomputes pivots.
 if chain:
  for i in range(2048):
   for g in (1,2,1,3,1):add(g,i)
  for i in range(2048):add(8,i,0,1)
  for i in reversed(range(2048)):
   for g in (1,2,1,3,1):add(g,i)
  for i in range(2048):add(8,i,0,0)
 spin=[(g,x,y,sev[(i-24384)][3] if g==8 else c) for i,(g,x,y,c) in enumerate(orig)]
 combined=ops+spin
 body,out,re=native(combined)
 digest=struct.unpack_from('<Q',raw,1104)[0]
 assert struct.unpack_from('<8Q',out)[5]==digest
 assert [(x[1],x[2],x[3]) for x in re]==[(x[1],x[3],x[4]) for x in ev[1:]]
 alone,spout,sre=native(spin)
 assert [(x[1],x[2],x[3]) for x in sre]==[(x[1],x[3],x[4]) for x in sev]
 E=U/'evidence'
 (E/(tag+'_native_full_replay.axqs')).write_bytes(body)
 (E/(tag+'_native_full_replay.axqo')).write_bytes(out)
 (E/(tag+'_standalone_spin_replay.axqs')).write_bytes(alone)
 (E/(tag+'_standalone_spin_replay.axqo')).write_bytes(spout)
 # Render the fresh measured spin outcomes through the original first-party
 # renderer. The independently checked standalone readout is exact.
 ppm=subprocess.check_output([str(B/'bin/spin-render')],input=spout)
 assert ppm.startswith(b'P6\n1920 1080\n255\n')
 (E/(tag+'_original_native_frame.ppm')).write_bytes(ppm)
 return {'run':tag,'commands':head[3],'events':head[4],'rdseed_uses':head[8],
 'seed':coin,'ghz':ghz,'chain_forward_verified':2048 if chain else 0,'chain_reverse_verified':2048 if chain else 0,'spin_samples':len(sev),'spin_ones':sum(x[3] for x in sev),
 'spin_probabilistic':sum(x[4]==2 for x in sev),'digest':f'{digest:016x}',
 'cycles':head[9],'full_native_digest':'PASS','full_native_events':'PASS','fresh_zero_spin_replay':'PASS','exact_snapshot':'PASS'}
exe=U/'machine/bin/unified_spin_2048/quantum_axiom_hybrid.x86_64'
rows=[]
for i in range(3):
 t=time.monotonic_ns();raw=subprocess.check_output([str(exe)],input=pkt)
 tag=f'spin_hybrid_{i:02d}'
 (U/'evidence'/f'{tag}.qfm').write_bytes(raw)
 r=verify(raw,tag);r['elapsed_including_replay_ms']=(time.monotonic_ns()-t)/1e6;rows.append(r);print(json.dumps(r),flush=True)
# Qualify the complete chained research and spin pipeline.
complete=U/'machine/bin/unified_complete_2048/quantum_axiom_hybrid.x86_64'
for i in range(3):
 t=time.monotonic_ns();raw=subprocess.check_output([str(complete)],input=pkt)
 tag=f'complete_hybrid_{i:02d}'
 (U/'evidence'/f'{tag}.qfm').write_bytes(raw)
 r=verify(raw,tag,chain=True);r['elapsed_including_replay_ms']=(time.monotonic_ns()-t)/1e6
 rows.append(r);print(json.dumps(r),flush=True)
neg=[]
for tag,bad in [('truncated',pkt[:-1]),('tampered',pkt[:120]+bytes([pkt[120]^1])+pkt[121:]),('trailing',pkt+b'x')]:
 r=subprocess.run([str(exe)],input=bad,capture_output=True)
 assert r.returncode==65 and r.stdout==b'',(tag,r.returncode,len(r.stdout))
 neg.append({'case':tag,'exit':r.returncode})
out={'status':'PASS','runs':rows,'negative_controls':neg,'native_spin_packet_sha256':hashlib.sha256(pkt).hexdigest()}
(U/'verification/spin_integration.json').write_text(json.dumps(out,indent=2)+'\n');print('PASS',len(rows),len(neg))
