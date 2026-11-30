"""Generate antialiased glyph atlas offline, compile actual native frame renderer.
The renderer validates the native AXQO measurement stream and composes all
2,048 glyphs at execution time. No quantum results are generated here."""
from pathlib import Path
import sys, math,subprocess,hashlib
B=Path(sys.argv[1]);O=Path(sys.argv[2]);O.mkdir(parents=True,exist_ok=True)
src=(B/'native/apps/spinliquid/spin_render.anf').read_text()
before,rest=src.split('label draw\n',1);_,after=rest.split('label write_all\n',1)
draw='''label draw
# Background: deep navy, native framebuffer. Tiles encode coverage, not state.
addr 7 frame
imm 14 2073600
label background_next
imm 0 8
store8 7 0
inc 7
imm 0 15
store8 7 0
inc 7
imm 0 29
store8 7 0
inc 7
dec 14
jnz background_next
imm 14 0
label site_loop
addr 6 states
add 6 14
load8 8 6
imm 3 2028
mul 8 3
addr 12 tile_atlas
add 12 8
mov 0 14
shr 0 6
imm 3 26
mul 0 3
imm 3 124
add 0 3
mov 9 0
mov 0 14
imm 3 63
and 0 3
imm 3 26
mul 0 3
imm 3 128
add 0 3
mov 10 0
imm 11 0
label ring_row
mov 0 9
add 0 11
imm 3 1920
mul 0 3
add 0 10
imm 3 3
mul 0 3
addr 7 frame
add 7 0
imm 15 78
label ring_byte
load8 0 12
store8 7 0
inc 12
inc 7
dec 15
jnz ring_byte
inc 11
imm 3 26
cmp 11 3
jb ring_row
inc 14
imm 3 2048
cmp 14 3
jb site_loop
addr 6 ppm_header
imm 2 17
call write_all
addr 6 frame
imm 2 6220800
call write_all
imm 0 60
imm 7 0
syscall
'''
# Offline, physically meaningless visual glyph geometry; 8x8 coverage samples
# produce smooth ring edges independently of native measurement content.
palette=[(56,74,98),(96,157,182),(38,222,204),(255,116,93)]
bg=(8,15,29);atlas=[]
for state,col in enumerate(palette):
 for y in range(26):
  for x in range(26):
   s=[0.,0.,0.]
   for sy in range(8):
    for sx in range(8):
     X=x+(sx+.5)/8-13;Y=y+(sy+.5)/8-13;d=math.hypot(X,Y)
     glow=(max(0,1-abs(d-8.5)/4.0)**2)*(.09 if state==0 else .22)
     ring=1 if (7.3 if state else 8.1)<=d<9.5 else 0
     center=.80 if state and d<2.2 else 0
     strength=max(glow,ring,center)
     highlight=max(0,(-X-Y)/21)*.18*(ring or center)
     for k in range(3):s[k]+=min(255,bg[k]+(col[k]-bg[k])*strength+highlight*25)
   atlas.extend(round(v/64) for v in s)
assert len(atlas)==8112
full=before+draw+'label write_all\n'+after
full=full.replace('bss\nlabel input','label tile_atlas\n'+''.join('db '+str(v)+'\n' for v in atlas)+'bss\nlabel input')
(O/'ring_renderer.anf').write_text(full);(O/'glyph_atlas.rgb').write_bytes(bytes(atlas))
binary=subprocess.check_output([str(B/'engine/native/selfhost/anf_stage3.x86_64')],input=full.encode())
assert binary.startswith(b'\x7fELF')
p=O/'ring_renderer.x86_64';p.write_bytes(binary);p.chmod(0o755)
print('COMPILED antialiased native renderer',len(binary),hashlib.sha256(binary).hexdigest())
