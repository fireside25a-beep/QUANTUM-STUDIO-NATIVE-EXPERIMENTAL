from native import *
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import math
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':11,'axes.spines.top':False,'axes.spines.right':False,'axes.titleweight':'normal','axes.labelcolor':'#193047','text.color':'#193047','axes.grid':True,'grid.alpha':.2,'figure.dpi':150,'savefig.bbox':'tight'})
S=json.loads((ROOT/'evidence/study/summary.json').read_bytes());R={z['case']:z for z in S['results']};F=ROOT/'figures';D=ROOT/'docs'
def savefig(fig,name):
 fig.savefig(F/(name+'.pdf'));fig.savefig(F/(name+'.png'),dpi=180);plt.close(fig)
fig,ax=plt.subplots(figsize=(7.2,3.3))
for label,color,marker in [('window','#168878','o'),('unique','#466a94','s'),('unsat','#b85448','^')]:
 ns=[32,80,512,2047];ys=[R[f'connected_{label}_{n}']['nodes'] for n in ns]
 ax.plot(ns,ys,marker=marker,color=color,label=label.title(),lw=2)
ax.set(xlabel='Data variables',ylabel='Reachable graph nodes (log scale)',yscale='log',xscale='log');ax.set_xticks([32,80,512,2047],['32','80','512','2047']);ax.legend(frameon=False,ncol=3);savefig(fig,'connected_scaling')
fig,ax=plt.subplots(figsize=(7.2,3.5));k=[4,6,8]
ax.plot(k,[R[f'nonaffine_order_bad_{v}']['peak_layer'] for v in k],label='Separated order',color='#b85448',marker='o',lw=2.4)
ax.plot(k,[R[f'nonaffine_order_good_{v}']['peak_layer'] for v in k],label='Interleaved order',color='#168878',marker='s',lw=2.4)
ax.set(xlabel='Independent non-affine clauses',ylabel='Peak layer states (log₂ scale)',yscale='log',xticks=k);ax.set_yscale('log',base=2);ax.legend(frameon=False);savefig(fig,'order_effect')
fig,ax=plt.subplots(figsize=(7.2,4))
keys=['compile_ns','native_count_ns','independent_graph_ns','independent_factor_ns','predicate_ns','lookup_ns','solver_ns']
labels=['Frontier compilation','Native count kernel','Graph semantics','Independent factor count','Reversible predicate','Native lookup qualification','CaDiCaL']
t=json.loads((ROOT/'evidence/study/connected_window_2047/timing.json').read_bytes())
vals=[t[k]/1e6 for k in keys];bars=ax.barh(labels,vals,color=['#476c84','#168878','#476c84','#476c84','#168878','#168878','#b98c43'])
ax.invert_yaxis();ax.set_xscale('log');ax.set_xlabel('Measured wall duration (ms, log scale)');ax.set_xlim(min(vals)/2,max(vals)*3)
for b,v in zip(bars,vals):ax.text(v*1.1,b.get_y()+b.get_height()/2,f'{v:.3f}',va='center',fontsize=9)
savefig(fig,'native_stage_times')
# Actual data tables.
tab=['\\begin{tabular}{lrrrrl}\\toprule','Family & $n$ & $w$ & Nodes & Peak & $\\log_2 M$ \\\\ \\midrule']
for n in (32,80,512,2047):
 for label in ('window','unique','unsat'):
  r=R[f'connected_{label}_{n}'];M=int(r['solutions']);s=f'{math.log2(M):.3f}' if M else '---'
  tab.append(f"{label.title()} & {n} & {r['frontier_width']} & {r['nodes']} & {r['peak_layer']} & {s} \\\\")
tab.append('\\bottomrule\\end{tabular}');(D/'scaling_table.tex').write_text('\n'.join(tab)+'\n')
tab=['\\begin{tabular}{lrrrr}\\toprule','Clauses/order & Width & Nodes & Peak & Lookup gates \\\\ \\midrule']
for k in (4,6,8):
 for label in ('bad','good'):
  r=R[f'nonaffine_order_{label}_{k}'];tab.append(f"{k}, {label} & {r['frontier_width']} & {r['nodes']} & {r['peak_layer']} & {r['lookup_gates']:,} \\\\")
tab.append('\\bottomrule\\end{tabular}');(D/'order_table.tex').write_text('\n'.join(tab)+'\n')
replay=json.loads((ROOT/'evidence/full_replay_receipt.json').read_bytes())['second_run_stage_timings_ns']['connected_window_2047']
tab=['\\begin{tabular}{lrr}\\toprule','Stage & First run (ms) & Replay (ms) \\\\ \\midrule']
for k,l in zip(keys,labels):tab.append(f'{l} & {t[k]/1e6:.3f} & {replay[k]/1e6:.3f} \\\\')
tab.append('\\bottomrule\\end{tabular}');(D/'stage_table.tex').write_text('\n'.join(tab)+'\n')
