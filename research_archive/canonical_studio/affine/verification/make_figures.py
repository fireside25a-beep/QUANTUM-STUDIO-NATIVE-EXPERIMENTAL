from pathlib import Path
import json,matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
A=Path(__file__).resolve().parents[1];F=A/'figures';F.mkdir(exist_ok=True)
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.labelcolor':'#193047','text.color':'#193047','axes.edgecolor':'#becbd3','savefig.bbox':'tight'})
def save(fig,name):
 fig.savefig(F/(name+'.png'),dpi=180);fig.savefig(F/(name+'.pdf'));plt.close(fig)
q=json.loads((A/'evidence/affine_optimization.json').read_text())
rows=sorted([r for r in q if r['case'].startswith('wide_')],key=lambda x:int(x['case'].split('_')[-1]))
x=np.arange(len(rows));fig,ax=plt.subplots(figsize=(8.3,3.8))
ax.bar(x-.18,[r['old_ms'] for r in rows],.35,label='Initial generator',color='#9bafb9')
ax.bar(x+.18,[r['new_ms'] for r in rows],.35,label='Packed sparse generator',color='#168878')
ax.set(xticks=x,xticklabels=[r['case'].split('_')[-1] for r in rows],xlabel='Data positions',ylabel='Median wall time (ms)')
ax.legend(frameon=False);ax.grid(axis='y',alpha=.14)
save(fig,'affine_optimization')
fig,ax=plt.subplots(figsize=(8,5.5));ax.axis('off')
nodes=[('Measured\nfabric tap',.14,.86),('Cyclic affine\ncoherent preparation',.50,.86),('Exact parity +\nBell feed-forward',.86,.86),('56-position transform\n+ QVU / IQFT',.86,.60),('Cellular\nsyndrome repair',.50,.60),('2,048-position affine\npreparation / readout',.14,.60),('Native mode decision\n+ SpinLiquid',.14,.33),('Native renderer +\nVine hardware transport',.50,.33),('HyperTP capsule\nfirmware consumer',.86,.33)]
for txt,a,b in nodes:ax.text(a,b,txt,ha='center',va='center',fontsize=10,bbox={'boxstyle':'round,pad=.55','fc':'#e6f4f0','ec':'#168878','lw':1.1},transform=ax.transAxes)
for a,b in zip(nodes,nodes[1:]):
 x,y=a[1:];u,v=b[1:];dx=u-x;dy=v-y
 ax.annotate('',xy=(u-dx*.31,v-dy*.31),xytext=(x+dx*.31,y+dy*.31),xycoords=ax.transAxes,arrowprops={'arrowstyle':'-|>','color':'#526777','lw':1.4})
ax.text(.5,.09,'Native records determine the next operation. The VM never chooses the quantum algorithm.',ha='center',transform=ax.transAxes,fontsize=9,color='#526777')
save(fig,'integrated_computation')
s=json.loads((A/'evidence/affine_qualification.json').read_text());fig,ax=plt.subplots(figsize=(7.8,3.8))
ax.bar(['Consistent state\nconstruction','Verified contradiction\ncertificate','Malformed descriptor\nrefusal'],[s['sat'],s['unsat'],len(s['malformed_refused'])],color=['#168878','#193047','#d8923f'])
for i,n in enumerate([s['sat'],s['unsat'],len(s['malformed_refused'])]):ax.text(i,n+3,str(n),ha='center',weight='bold')
ax.set(ylabel='Independent test cases',ylim=(0,185));ax.grid(axis='y',alpha=.14);save(fig,'affine_qualification')
