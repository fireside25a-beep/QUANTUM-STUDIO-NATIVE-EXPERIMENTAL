from common import *
import csv
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
F=ROOT/'figures'
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.labelcolor':'#193047','text.color':'#193047','axes.edgecolor':'#becbd3','savefig.bbox':'tight'})
def save(fig,n):
 fig.savefig(F/(n+'.pdf'));fig.savefig(F/(n+'.png'),dpi=180);plt.close(fig)
rows=list(csv.DictReader((E/'module1/timing_samples.csv').open()))
a=np.array([int(r['baseline_ns'])/1e6 for r in rows]);b=np.array([int(r['optimized_ns'])/1e6 for r in rows])
fig,ax=plt.subplots(figsize=(8,3.7))
for x,v,c,label in [(0,a,'#9bafb9','Baseline'),(1,b,'#168878','Optimized')]:
 ax.scatter(x+np.linspace(-.15,.15,len(v)),v,s=12,alpha=.46,color=c)
 ax.plot([x-.24,x+.24],[np.median(v)]*2,color='#193047',lw=2)
ax.set(xticks=[0,1],xticklabels=['Baseline','Optimized'],ylabel='Wall time (ms)',xlim=(-.45,1.45));ax.grid(axis='y',alpha=.15)
save(fig,'generator_trials')
# ECDF on same data, no discarded outliers.
fig,ax=plt.subplots(figsize=(8,3.5))
for v,c,label in [(a,'#526777','Baseline'),(b,'#168878','Optimized')]:
 ax.step(sorted(v),np.arange(1,len(v)+1)/len(v),where='post',label=label,color=c,lw=2)
ax.set(xlabel='Wall time (ms)',ylabel='Empirical cumulative fraction',ylim=(0,1.04));ax.legend(frameon=False);ax.grid(alpha=.12);save(fig,'generator_ecdf')
# All actual median stage times for wide input, with different logical tasks separated.
d=json.loads((E/'module2/benchmark_2047/timing_summary.json').read_text())
order=['native_generator_ns','gf2_ns','symbolic_circuit_ns','native_tableau_ns','native_independent_checker_ns','cadical_ns']
labels=['Native generator','Independent GF(2) certificate','Symbolic circuit analysis','Native tableau','Native record checker','CaDiCaL 2.1.2']
fig,ax=plt.subplots(figsize=(8,4.3));y=np.arange(len(order))
v=[d[k]['median']/1e6 for k in order];ax.barh(y,v,color=['#168878','#526777','#526777','#168878','#526777','#d8923f'])
for i,x in enumerate(v):ax.text(x+.45,i,f'{x:.3f}',va='center',fontsize=9)
ax.set(yticks=y,yticklabels=labels,xlabel='Median wall time (ms)',xlim=(0,max(v)*1.16));ax.invert_yaxis();ax.grid(axis='x',alpha=.13);save(fig,'verification_runtime')
