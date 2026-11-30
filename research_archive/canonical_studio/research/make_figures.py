from pathlib import Path
import json,struct,statistics
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from PIL import Image
import numpy as np
N=Path(__file__).resolve().parents[1];E=N/'evidence';F=N/'figures';F.mkdir(exist_ok=True)
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.labelcolor':'#193047','text.color':'#193047','axes.edgecolor':'#becbd3','figure.facecolor':'white','axes.facecolor':'white','savefig.bbox':'tight'})
def save(fig,name):
 fig.savefig(F/(name+'.pdf'));fig.savefig(F/(name+'.png'),dpi=170);plt.close(fig)
fig,ax=plt.subplots(figsize=(8,3.3))
for i in range(2):
 b=(E/f'parity_{i}.qfr').read_bytes(); y=[]
 for j in range(32):
  a,c,d,e=struct.unpack_from('<4q',b,80+j*32);y.append((a*a+c*c+d*d+e*e)/2**11)
 ax.bar(np.arange(32)+(i-.5)*.34,y,width=.32,label=f'Target parity {i}',color=['#12877d','#d8923f'][i])
ax.set(xlabel='Computational basis index',ylabel='Exact probability',xticks=np.arange(0,32,4),ylim=(0,.31));ax.legend(frameon=False,ncol=2,loc='upper center');ax.grid(axis='y',alpha=.14);save(fig,'parity_support')
fig,ax=plt.subplots(figsize=(7,3.2))
j=json.loads((E/'iqft_profile.json').read_text());methods=['resonance-iqft','resonance-iqft-fft']
for k,m in enumerate(methods):
 for b in (0,1):
  v=[x['wall_seconds'] for x in j if x['branch']==b and x['implementation']==m]
  pos=b+(k-.5)*.31;ax.bar(pos,statistics.median(v),width=.28,color=['#193047','#12877d'][k],label=['Gate IQFT','FFT IQFT'][k] if b==0 else None)
  ax.scatter([pos-.04,pos,pos+.04],v,color='#dda647',s=15,zorder=4)
ax.set(xticks=[0,1],xticklabels=['Frequency 0','Frequency 262,144'],ylabel='Wall time (s)',ylim=(0,.65));ax.grid(axis='y',alpha=.15);ax.legend(frameon=False);save(fig,'iqft_timing')
fig,ax=plt.subplots(figsize=(7,3))
ax.plot([0,1,2],[0,2,0],'-o',lw=2.5,color='#12877d',markersize=8)
ax.set(xticks=[0,1,2],xticklabels=['Initial','After injection','After repair'],yticks=[0,1,2],ylim=(-.15,2.4),ylabel='Nonzero plaquette checks');ax.grid(axis='y',alpha=.2);save(fig,'cellular_repair')
fig,ax=plt.subplots(figsize=(9,5.9));ax.axis('off')
nodes=[('Native QFabric\nmeasured tap',.16,.86),('Exact nonlocal\nparity state',.50,.86),('Teleportation\nBell record',.84,.86),('Specialized 56-position\nhidden shift',.84,.61),('QVU phase / native\n20-position IQFT',.50,.61),('3,072-position\nplaquette repair',.16,.61),('Native controller\nnext spin action',.16,.32),('Native renderer\nframe output',.50,.32),('Vine hardware\nevents / snapshot',.84,.32),('HyperTP BIOS capsule\nread-only consumer',.84,.08)]
for txt,x,y in nodes:ax.text(x,y,txt,ha='center',va='center',fontsize=10,bbox={'boxstyle':'round,pad=.55','fc':'#e6f4f0','ec':'#12877d','lw':1.1},transform=ax.transAxes)
for a,b in zip(nodes,nodes[1:]):
 x,y=a[1:];u,v=b[1:];dx=u-x;dy=v-y
 ax.annotate('',xy=(u-dx*.29,v-dy*.29),xytext=(x+dx*.29,y+dy*.29),xycoords=ax.transAxes,arrowprops={'arrowstyle':'-|>','color':'#526777','lw':1.4})
save(fig,'native_flow')
d=E/'session_00'
for n in ['native_ring','plaquette','next_spin']:
 im=Image.open(d/(n+'.ppm'));im.save(F/(n+'.png'),optimize=True)
# Render the guest's actual indexed VGA plane, without inventing a text layer.
raw=(E/'guest_boot'/'guest_vga.indices').read_bytes()
if len(raw)>=64000:
 a=np.frombuffer(raw[:64000],dtype=np.uint8).reshape(200,320);Image.fromarray(a).resize((960,600),Image.Resampling.NEAREST).save(F/'guest_vga.png')
