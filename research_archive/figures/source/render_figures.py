from pathlib import Path
import json,math,collections
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
R=Path(__file__).resolve().parents[2]; F=R/'figures'
J=lambda p:json.loads((R/p).read_text())
N=R/'experiments/current/native_clause_schedules'
standard=json.loads((N/'results/results.json').read_text());chain=json.loads((N/'chain_grid/results.json').read_text())
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.titleweight':'bold','axes.labelcolor':'#24384A','text.color':'#193047','xtick.color':'#495C6E','ytick.color':'#495C6E','figure.dpi':140,'savefig.facecolor':'white'})
blue='#245981';teal='#168878';amber='#D38B2C';red='#BC4A4A';navy='#193047';gray='#607889'
def save(fig,name):
    for ex in ('pdf','svg','png'):fig.savefig(F/(name+'.'+ex),bbox_inches='tight',dpi=180)
    plt.close(fig)
def box(ax,xy,w,h,title,body,c):
    x,y=xy;p=FancyBboxPatch((x,y),w,h,boxstyle='round,pad=0.015,rounding_size=0.025',edgecolor=c,linewidth=1.5,facecolor='#F5F9FB');ax.add_patch(p)
    ax.text(x+w/2,y+h*.72,title,ha='center',va='center',weight='bold',fontsize=10,color=c)
    ax.text(x+w/2,y+h*.35,body,ha='center',va='center',fontsize=8.5,color=navy,linespacing=1.35)
def arrow(ax,a,b,c=gray):
    ax.annotate('',xy=b,xytext=a,arrowprops={'arrowstyle':'-|>','lw':1.5,'color':c,'shrinkA':2,'shrinkB':2})
fig,ax=plt.subplots(figsize=(10,5.6));ax.set_xlim(0,1);ax.set_ylim(0,1);ax.axis('off')
ax.text(.02,.96,'Native explicit-clause research architecture',fontsize=17,weight='bold')
ax.text(.02,.90,'Separate mathematical model, execution lanes and independent checking',fontsize=10,color=gray)
box(ax,(.04,.64),.24,.16,'Explicit 3-CNF','Canonical clauses\nAddressed phase schedule',blue)
box(ax,(.38,.64),.24,.16,'Gate realization','Reversible flag / phase\nUncompute / local mixers',blue)
box(ax,(.72,.64),.24,.16,'Formal model','Theorems + open bound\nFixed-angle alphabet',blue)
arrow(ax,(.28,.72),(.38,.72));arrow(ax,(.62,.72),(.72,.72))
box(ax,(.08,.34),.35,.16,'QFabric · ANF64-Q','Exact integer cyclotomic state\nNative x86-64 compiler + ELF',teal)
box(ax,(.57,.34),.35,.16,'Quantum AXIOM · AXQIR','Native Q30 execution\nDeeper finite circuits',teal)
arrow(ax,(.46,.64),(.25,.50));arrow(ax,(.54,.64),(.75,.50))
box(ax,(.06,.06),.39,.16,'Independent validation','Exact ring reference · SAT/LRAT\nLean kernel · certificate checks',blue)
box(ax,(.55,.06),.39,.16,'Companion evidence','RTL basis truth tables · HIL journal\nArchived native platform regression',blue)
arrow(ax,(.25,.34),(.25,.22));arrow(ax,(.75,.34),(.75,.22));arrow(ax,(.43,.42),(.57,.42),teal)
save(fig,'architecture')

fig,ax=plt.subplots(figsize=(9,4.9)); t=np.arange(1,129); q=(3+2*np.sqrt(2))/8
ax.plot(t,(.75)**t,color=amber,lw=2.5,label='Universal one-layer bound $(3/4)^t$')
ax.plot(t,q**t,color=teal,lw=2.5,label='Exact fixed-alphabet optimum $q_*^t$')
ax.plot(t,2.**(-2*t),color=gray,ls='--',label='Uniform distribution $4^{-t}$')
ax.set_yscale('log');ax.set_xlabel('Number of disjoint two-variable implication components');ax.set_ylabel('Satisfying-assignment probability');ax.set_title('One-layer obstruction compounds across independent components',loc='left')
ax.grid(alpha=.16,which='major');ax.legend(frameon=False,loc='upper right');fig.tight_layout();save(fig,'chain_obstruction')

fig,axs=plt.subplots(1,2,figsize=(10,4.7),gridspec_kw={'width_ratios':[1.1,1]})
a=axs[0]
labels=['QFabric exact','R3 Q30'];st=[153,247];ch=[4096,4096]
a.barh(labels,st,color=blue,label='Signed / mixed / deep suite');a.barh(labels,ch,left=st,color=teal,label='Exhaustive chain grid')
for i,(u,v) in enumerate(zip(st,ch)):a.text(u+v-60,i,f'{u+v:,}',ha='right',va='center',color='white',weight='bold')
a.set_xlim(0,4600);a.set_xlabel('Native circuits passed');a.set_title('Execution coverage',loc='left');a.legend(frameon=False,loc='lower center',bbox_to_anchor=(.5,-.35),fontsize=8)
a=axs[1]
vals=[2.4799682831005014e-7,2.91479514136217e-13,9.893996548715478e-7]
a.barh(['Amplitude error','Ancilla leakage','Norm defect'],vals,color=[blue,teal,amber]);a.set_xscale('log');a.set_xlim(1e-14,1e-3);a.set_xlabel('Largest observed absolute error');a.set_title('Q30 numerical checks',loc='left')
for i,v in enumerate(vals):a.text(v*1.2,i,f'{v:.2e}',va='center',fontsize=8)
a.grid(axis='x',alpha=.2);fig.tight_layout();save(fig,'native_validation')

fig,ax=plt.subplots(figsize=(8.7,4.7))
for rows,c,label,alpha in [(chain,teal,'4,096 chain-grid executions',.26),(standard,blue,'247 general-profile executions',.72)]:
    ax.scatter([r['r3_gates'] for r in rows],[max(r['max_abs_error'],1e-12) for r in rows],s=14 if rows is chain else 22,alpha=alpha,color=c,label=label,edgecolors='none')
ax.axhline(1e-4,color=red,ls='--',lw=1.2,label='Qualification tolerance (absolute amplitude)')
ax.set_xscale('log');ax.set_yscale('log');ax.set_xlabel('Native AXQIR gates');ax.set_ylabel('Max absolute complex-amplitude error');ax.set_title('Measured finite-precision error against the exact ring oracle',loc='left');ax.grid(alpha=.16);ax.legend(frameon=False,fontsize=8);fig.tight_layout();save(fig,'q30_precision')

fig,ax=plt.subplots(figsize=(9,4.9)); probs=np.array([r['ideal_mass'] for r in chain]);q=(3+2*np.sqrt(2))/8
ax.hist(probs,bins=np.linspace(0,.8,33),color=teal,edgecolor='white');ax.axvline(q,color=blue,ls='--',lw=2,label=f'Exact alphabet optimum {q:.6f}');ax.axvline(.75,color=amber,ls='--',lw=2,label='Continuous-angle upper bound 0.75')
ax.set_xlabel('Satisfying mass');ax.set_ylabel('Native chain-grid schedules');ax.set_title('Exhaustive one-layer fixed-even-phase grid',loc='left');ax.legend(frameon=False);fig.tight_layout();save(fig,'chain_grid_distribution')

fig,ax=plt.subplots(figsize=(10,5.2));ax.set_xlim(0,1);ax.set_ylim(0,1);ax.axis('off')
ax.text(.02,.95,'Research status and contribution routes',fontsize=17,weight='bold')
box(ax,(.05,.68),.40,.16,'Global uniform phase · REFUTED','16-fold clause duplication\nUniform mass $2^{-n}$',red)
box(ax,(.55,.68),.40,.16,'Addressed circuit realization · PROVED','Local flags + phases + mixers\nPolynomial in supplied schedule',teal)
arrow(ax,(.45,.76),(.55,.76))
box(ax,(.05,.38),.40,.16,'Depth one · PROVED OBSTRUCTION','Implication component\n$q_*^t$ bound at one layer',red)
box(ax,(.55,.38),.40,.16,'Forced literals · PROVED CASE','Exact constructive schedule\nNative finite validation',teal)
arrow(ax,(.70,.68),(.25,.54));arrow(ax,(.75,.68),(.75,.54))
box(ax,(.25,.08),.50,.16,'OQ-2 · OPEN','Uniform polynomial-depth generator\nUniversal inverse-polynomial mass',amber)
arrow(ax,(.25,.38),(.42,.24));arrow(ax,(.75,.38),(.58,.24))
save(fig,'research_status')
