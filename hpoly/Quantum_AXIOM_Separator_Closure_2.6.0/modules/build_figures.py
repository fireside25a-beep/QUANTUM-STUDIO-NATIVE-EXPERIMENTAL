"""Publication figures from the delivered exact certificates and measured runtimes."""
import argparse,json,math,statistics
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
def main():
 a=argparse.ArgumentParser();a.add_argument('--study',required=True,type=Path);a.add_argument('--out',required=True,type=Path);a=a.parse_args();a.out.mkdir(parents=True,exist_ok=True)
 s=json.loads((a.study/'summary.json').read_text())['results']
 plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.labelcolor':'#193047','text.color':'#193047','font.family':'DejaVu Sans'})
 teal='#168878';navy='#193047';orange='#cb732a'
 def save(name):
  plt.tight_layout();plt.savefig(a.out/(name+'.pdf'),bbox_inches='tight');plt.savefig(a.out/(name+'.png'),dpi=170,bbox_inches='tight');plt.close()
 st=sorted([r for r in s if r['family']=='connected star'],key=lambda r:r['n'])
 fig,ax=plt.subplots(figsize=(7.2,3.4))
 ax.plot([r['n'] for r in st],[(r['n']-1)/2 for r in st],'-',color=orange,label=r'Analytic frontier lower bound: $\log_2(2^k)$')
 ax.plot([r['n'] for r in st],[math.log2(r['product_rows']) for r in st],'o-',color=teal,label='Materialized contraction rows')
 small=[r for r in st if r['old_frontier']]
 ax.scatter([r['n'] for r in small],[math.log2(r['old_frontier']['peak']) for r in small],s=36,marker='x',color=navy,label='Prior implementation, measured peak')
 ax.set_xscale('log',base=2);ax.set_yscale('log',base=2);ax.set_xlabel('Declared data wires');ax.set_ylabel('Base-2 logarithm of state / row count');ax.grid(alpha=.2);ax.legend(loc='upper left',fontsize=8);save('frontier_separation')
 fig,ax=plt.subplots(figsize=(7.2,3.4))
 kinds=[('connected star','Star'),('overlapping affine and nonaffine','Overlapping XOR / OR'),('connected ternary tree','Tree'),('cyclic connected','Cyclic windows')]
 for (family,label),color in zip(kinds,[teal,navy,orange,'#6856a6']):
  ss=sorted([r for r in s if r['family']==family],key=lambda r:r['n']);ax.plot([r['n'] for r in ss],[json.loads((a.study/r['case']/'timing.json').read_text())['native_contraction_ns']/1e6 for r in ss],'o-',label=label,color=color)
 ax.set_xscale('log',base=2);ax.set_yscale('log');ax.set_xlabel('Declared variables');ax.set_ylabel('Native contraction time (ms)');ax.grid(alpha=.2);ax.legend(fontsize=8);save('native_scaling')
 fig,axs=plt.subplots(1,2,figsize=(7.2,3.3))
 bad=sorted([r for r in s if r['family']=='order obstruction'],key=lambda r:r['n']);good=sorted([r for r in s if r['family']=='automatic degree order'],key=lambda r:r['n'])
 for ax,field,label in zip(axs,['product_rows','logical_wires'],['Product table rows','Logical wires']):
  ax.plot([r['n'] for r in bad],[r[field] for r in bad],'o-',label='Hub eliminated first',color=orange)
  ax.plot([r['n'] for r in good],[r[field] for r in good],'o-',label='Min-degree order',color=teal);ax.set_xlabel('Declared variables');ax.set_ylabel(label);ax.grid(alpha=.2)
 axs[0].set_yscale('log');axs[0].legend(fontsize=8);save('order_comparison')
if __name__=='__main__':main()
