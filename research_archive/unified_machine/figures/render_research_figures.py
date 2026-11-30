import json,math,statistics
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
U=Path(__file__).resolve().parents[1];F=U/'figures'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.titleweight':'bold','text.color':'#193047','axes.labelcolor':'#193047'})
def save(fig,name):
 for ext in ('png','pdf','svg'):fig.savefig(F/f'{name}.{ext}',dpi=180,bbox_inches='tight')
 plt.close(fig)
def get(p):return json.loads((U/p).read_text())
h=get('verification/hybrid_verification.json')
n=sorted({r['width'] for r in h['runs']})
fig,ax=plt.subplots(1,2,figsize=(11,4.2))
for i,w in enumerate(n):
 v=[r['host_wall_ms'] for r in h['runs'] if r['width']==w]
 ax[0].scatter([w]*len(v),v,c='#9cb8c7',s=13,alpha=.65)
ax[0].plot(n,[statistics.median([r['host_wall_ms'] for r in h['runs'] if r['width']==w]) for w in n],'-o',c='#087f83',lw=2,label='Median, includes replay')
ax[0].set(xscale='log',yscale='log',xlabel='Logical tableau width',ylabel='Measured elapsed time (ms)',title='Integrated native scaling')
ax[0].set_xticks(n,labels=[str(i) for i in n],rotation=30);ax[0].grid(alpha=.2,which='both');ax[0].legend(frameon=False)
ax[1].plot(n,[3*(w-1)+35 for w in n],'-o',color='#214e73',lw=2)
ax[1].set(xscale='log',yscale='log',xlabel='Logical tableau width',ylabel='Acknowledged commands',title='Full-width fanout and inverse')
ax[1].set_xticks(n,labels=[str(i) for i in n],rotation=30);ax[1].grid(alpha=.2,which='both')
fig.tight_layout();save(fig,'native_scaling')
fig,ax=plt.subplots(figsize=(8.6,4.4))
t=list(range(1,65));q=(3+2*math.sqrt(2))/8
ax.semilogy(t,[q**x for x in t],c='#c35046',lw=2.3,label='Sharp one-layer bound')
ax.semilogy(t,[.75**x for x in t],c='#ea9c31',lw=1.6,ls='--',label='Continuous one-layer bound')
ax.semilogy(t,[1 for x in t],c='#087f83',lw=2.5,label='Two-layer construction, disjoint implications')
ax.set(xlabel='Disjoint two-variable components',ylabel='Satisfying probability',title='A depth-sensitive boundary, not a complexity separation')
ax.set_ylim(1e-10,2);ax.grid(alpha=.2,which='both');ax.legend(frameon=False);fig.tight_layout();save(fig,'depth_boundary')
fig,ax=plt.subplots(figsize=(11,5.8));ax.set_xlim(0,12);ax.set_ylim(0,7);ax.axis('off')
boxes=[(0.3,5.0,3.1,1.1,'Exact clause circuit','5 qubits • cyclotomic','#168878'),(4.45,5.0,3.1,1.1,'Entropy boundary','RDSEED • classical C0','#b97a1c'),(8.6,5.0,3.1,1.1,'Packed tableau','2,048 qubits • same worker','#168878'),(8.6,3.15,3.1,1.1,'Reversible chain','all 2,048 forward / reverse','#168878'),(4.45,3.15,3.1,1.1,'SpinLiquid','512 measured sites','#168878'),(0.3,3.15,3.1,1.1,'Native journal','exact snapshot + 4,616 events','#214e73'),(0.3,0.8,3.1,1.1,'QVU + period','actual measured tap','#214e73'),(4.45,0.8,3.1,1.1,'Plaquette + Vine','3,072 positions • observation','#214e73'),(8.6,0.8,3.1,1.1,'HyperTP + display','read-only receipt • native rings','#b97a1c')]
for x,y,w,z,a,b,c in boxes:
 ax.add_patch(FancyBboxPatch((x,y),w,z,boxstyle='round,pad=.04,rounding_size=.12',fc='#f1f7f8',ec=c,lw=1.6));ax.text(x+w/2,y+.72,a,ha='center',fontweight='bold',color=c);ax.text(x+w/2,y+.29,b,ha='center',fontsize=9)
for x1,y1,x2,y2 in [(3.4,5.55,4.45,5.55),(7.55,5.55,8.6,5.55),(10.15,5,10.15,4.25),(8.6,3.7,7.55,3.7),(4.45,3.7,3.4,3.7),(1.85,3.15,1.85,1.9),(3.4,1.35,4.45,1.35),(7.55,1.35,8.6,1.35)]:
 ax.annotate('',(x2,y2),(x1,y1),arrowprops=dict(arrowstyle='-|>',color='#647d91',lw=1.5))
ax.text(.3,6.65,'One measured execution, typed interoperability boundaries',fontsize=18,fontweight='bold')
ax.text(.3,.25,'Amber: measurement or read-only boundary; blue: connected services, not an in-process quantum state migration.',fontsize=9,color='#526777')
save(fig,'native_connected_flow')
# Actual scope vs representation, mathematical byte counts, not measured RSS.
fig,ax=plt.subplots(figsize=(8.6,4.3));ns=[80,128,256,512,1024,2048,3072]
dense=[math.log10(16)+w*math.log10(2) for w in ns]
table=[math.log10((2*w+1)*(16*((w+63)//64)+8)) for w in ns]
ax.plot(ns,dense,'-o',color='#c35046',label='Dense complex128 (theoretical bytes)')
ax.plot(ns,table,'-o',color='#168878',label='Packed tableau storage (formula)')
ax.set(xlabel='Logical qubits',ylabel='log₁₀ bytes',title='Width is representation-dependent')
ax.grid(alpha=.2);ax.legend(frameon=False);fig.tight_layout();save(fig,'representation_storage')
