"""Render the semantic research tree with actual on-disk file counts."""
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
R=Path(__file__).resolve().parents[2]
items=[
 ('research','Mathematical manuscript','Theorems • proofs • companion','#187e78'),
 ('engines','First-party native engines','Quantum AXIOM • QFabric • HIL','#187e78'),
 ('experiments','Experimental evidence','Native binaries • states • receipts','#187e78'),
 ('verification','Independent verification','Lean • SAT/LRAT • RTL • blocked audits','#b97a1c'),
 ('platforms','Preserved platform work','HyperTP • Dataflow OS • historical VM','#516e8a'),
 ('notebooks','Executed notebooks','Exact alphabet • replay • audit','#187e78'),
 ('figures','Research graphics','Architecture • error • proof boundary','#187e78'),
 ('workbench','Open mathematical work','Uniform generator • proof obligations','#b97a1c'),
 ('provenance','Source integrity','Original hashes • authenticated records','#516e8a')]
fig,ax=plt.subplots(figsize=(12,9))
fig.patch.set_facecolor('#f5f8fa')
ax.set_xlim(0,12);ax.set_ylim(0,10);ax.axis('off')
ax.text(.35,9.64,'Quantum AXIOM Research 2.0',fontsize=22,fontweight='bold',color='#193047')
ax.text(.35,9.23,'Research tree  |  scope, evidence and provenance',fontsize=12,color='#526777')
ax.plot([.64,.64],[.95,8.80],color='#afc2cf',lw=2.4)
for i,(folder,title,desc,c) in enumerate(items):
    y=8.67-i*.91
    paths=[p for p in (R/folder).rglob('*') if p.is_file()]
    # Tree output itself is excluded to avoid circular counts.
    paths=[p for p in paths if not p.name.startswith('release_tree.')]
    total=sum(p.stat().st_size for p in paths)
    ax.plot([.64,1.0],[y,y],color='#afc2cf',lw=1.8)
    ax.scatter([.64],[y],c=c,s=33,zorder=3)
    ax.add_patch(FancyBboxPatch((1.0,y-.34),10.5,.68,boxstyle='round,pad=0.02,rounding_size=.10',fc='white',ec='#d8e2e9',lw=1.1))
    ax.add_patch(FancyBboxPatch((1.0,y-.34),.11,.68,boxstyle='round,pad=0.01,rounding_size=.03',fc=c,ec=c))
    ax.text(1.25,y+.11,title,fontsize=13,color='#193047',fontweight='bold',va='center')
    ax.text(1.25,y-.15,desc,fontsize=10.5,color='#526777',va='center')
    ax.text(11.2,y+.10,f'{len(paths):,} files',fontsize=11,color=c,ha='right',fontweight='bold',va='center')
    ax.text(11.2,y-.15,f'{total/1e6:.2f} MB',fontsize=10,color='#526777',ha='right',va='center')
ax.text(.35,.43,'GREEN: qualified or documented  •  BLUE: preserved provenance  •  AMBER: open or partially blocked',fontsize=10,color='#526777')
ax.text(.35,.16,'Counts are measured before rendering the tree itself. The verification record distinguishes PASS from BLOCKED.',fontsize=9,color='#526777')
fig.tight_layout(pad=1)
for ext in ['png','pdf','svg']:
    fig.savefig(R/'figures'/('release_tree.'+ext),dpi=160,bbox_inches='tight')
