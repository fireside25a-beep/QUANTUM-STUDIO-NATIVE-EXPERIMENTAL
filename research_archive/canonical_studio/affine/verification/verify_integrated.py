from pathlib import Path
import struct,json,sys,subprocess
R=Path(sys.argv[1]).resolve();N=R/'canonical_studio';A=N/'affine'
def q(b,off):return struct.unpack_from('<Q',b,off)[0]
rows=[]
for d in sorted((N/'evidence').glob('session_0*')):
 r=struct.unpack('<9Q',(d/'session.receipt').read_bytes());tap,par,bell,hidden,phase,peak,site,residual,mode=r
 cyc=(d/'cycle.axqo').read_bytes();wide=(d/'wide.axqo').read_bytes()
 assert q(cyc,16)==7 and q(cyc,32)==4
 def events(x):return [struct.unpack_from('<4Q',x,64+i*32) for i in range(q(x,32))]
 ce=events(cyc);we=events(wide)
 assert [e[2] for e in ce]==[tap,1,0,tap^1]
 assert all(e[1]==6 and e[3]==1 for e in ce)
 assert q(wide,16)==2048 and len(we)==80
 assert [e[2] for e in we]==[i&1 for i in range(79)]+[int(site!=0)]
 assert all(e[1]==2047 and e[3]==1 for e in we)
 assert mode==(we[-1][2]^((bell^(bell>>1)^hidden)&1))
 assert residual==0 and par==ce[0][2]
 assert q((d/'next_spin.axqo').read_bytes(),32)==(2048 if mode else 512)
 rows.append(dict(session=d.name,cycle_width=7,cycle_checks=len(ce),cycle_bit=ce[0][2],wide_width=2048,wide_checks=len(we),wide_bit=we[-1][2],correction_site=site,next_mode=mode+1,wide_tableau_bytes=q(wide,56),cycle_gates=q(cyc,24),wide_gates=q(wide,24)))
assert len(rows)>=3 and {r["next_mode"] for r in rows}=={1,2}
(A/'evidence/integrated_qualification.json').write_text(json.dumps(rows,indent=2)+'\n')
print(rows)
