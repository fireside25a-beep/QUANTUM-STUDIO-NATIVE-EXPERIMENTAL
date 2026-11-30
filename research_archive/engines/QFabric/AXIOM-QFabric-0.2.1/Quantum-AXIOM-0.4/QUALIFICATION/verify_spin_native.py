#!/usr/bin/env python3
"""Validate genuine ANF64 2048-site output and native framebuffer-free PPM renderer.
No substituted physics or simulated lattice state.
"""
from pathlib import Path
import struct,subprocess,json,hashlib
R=Path(__file__).resolve().parents[1]/'.'
Q=Path(__file__).resolve().parent
EM=R/'build/r4_5/spin_emitter.x86_64';EX=R/'build/r4_5/spin_tableau.x86_64';RE=R/'build/r4_5/spin_render.x86_64'
M={'native_modes':0,'actual_measurements':0,'refused_structural_mutations':0,'pixel_checks':0,'packet_negative':0}

def run(ex,input):return subprocess.run([str(ex)],input=input,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=15)
for mode,stride,count in [(1,4,512),(2,1,2048)]:
 raw=(Q/f'spin_mode{mode}.axqs').read_bytes();out=(Q/f'spin_mode{mode}.axqo').read_bytes()
 h=struct.unpack_from('<8Q',raw)
 assert h[0]==55183137658945 and h[1]==2 and h[2]==2048 and h[3]==24384+count and h[4]==len(raw)
 oh=struct.unpack_from('<8Q',out)
 assert oh[0]==55183070550081 and oh[1]==2 and oh[2]==2048 and oh[3]==h[3] and oh[4]==count and oh[6]==1 and oh[7]==2129920
 assert len(out)==64+count*32
 for i in range(count):
  step,q,o,d=struct.unpack_from('<4Q',out,64+32*i)
  assert step==24384+i and q==stride*i and o in (0,1) and d in (1,2)
 M['actual_measurements']+=count
 assert run(EM,f'SPIN {mode} 0\n'.encode()).stdout==raw
 assert run(EX,raw).stdout==out
 pp=(Q/f'SPIN_MODE{mode}_MEASURED.PPM').read_bytes();assert pp[:17]==b'P6\n1920 1080\n255\n' and len(pp)==17+1920*1080*3
 # Validate actual RGB of 3 unselected lattice sites against mode's native event source.
 look={struct.unpack_from('<4Q',out,64+i*32)[1]:struct.unpack_from('<4Q',out,64+i*32)[2:] for i in range(count)}
 for qubit in [63,64,511,1000,2047]:
  row,col=divmod(qubit,64);x=64+24*col+5;y=64+24*row+5
  pos=17+(y*1920+x)*3
  got=tuple(pp[pos:pos+3])
  if qubit not in look:color=(0x0d,0x3b,0x4c)
  else:
   outcome,denom=look[qubit];color=(0xff,0x3b,0x30) if outcome else ((0x00,0xe5,0xff) if denom==2 else (0x0d,0x3b,0x4c))
  if row<7 and col<8 and (row in (0,6) or col in (0,7)):
   color=(0xff,0xd6,0x0a)
  assert got==color,(mode,qubit,got,color)
  M['pixel_checks']+=1
 M['native_modes']+=1
 for off,value in [(64,0),(64+8,3),(64+16,2),(64+24,3)]:
  corrupted=bytearray(out);struct.pack_into('<Q',corrupted,off,value)
  result=run(RE,bytes(corrupted));assert result.returncode==65 and not result.stdout,(mode,off,result.returncode)
  M['refused_structural_mutations']+=1
 result=run(RE,out[:-1]);assert result.returncode==65 and not result.stdout
 M['refused_structural_mutations']+=1
for bad in [b'SPIN 0 0\n',b'SPIN 3 0\n',b'SPIN 1 3\n',b'SPIN 1 0 EXTRA\n',b'SPIN -1 0\n']:
 p=run(EM,bad);assert p.returncode!=0 and not p.stdout
 M['packet_negative']+=1
print(json.dumps(M,indent=2))
(Q/'SPIN_NATIVE_QUALIFICATION.json').write_text(json.dumps(M,indent=2)+'\n')
