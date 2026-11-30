"""Generate numerical tables exclusively from archived measured data."""
from common import *
D=ROOT/'docs'
def rd(p):return json.loads((E/p).read_bytes())
def ms(v):return f'{v/1e6:.3f}'
def table(name,cols,header,rows):
 text='\\begin{tabular}{'+cols+'}\\toprule\n'+header+' \\\\ \\midrule\n'+'\n'.join(' & '.join(str(i) for i in x)+' \\\\' for x in rows)+'\n\\bottomrule\\end{tabular}\n'
 (D/name).write_text(text)
s=rd('module1/timing_summary.json')
keys=['min','p05','p25','median','mean','p75','p95','p99','max','sample_stddev']
table('generator_table.tex','lrr','Statistic & Baseline (ms) & Optimized (ms)',[(k.replace('_',' '),ms(s['baseline'][k]),ms(s['optimized'][k])) for k in keys])
summ=rd('module2/deterministic_summary.json')
labels=['Benchmark','Redundant','Contradictory','Cycle A','Cycle B','Cycle contradictory']
table('rank_table.tex','lrrrrrrl','Instance & $n$ & $m$ & $r$ & $r_+$ & $d$ & $\\ell$ & Result',[(label,x['data_variables'],x['equations'],x['rank'],x['augmented_rank'],x['kernel_dimension'],x['left_kernel_dimension'],'SAT' if x['consistent'] else 'UNSAT') for label,x in zip(labels,summ['cases'])])
stage_labels={'gf2_ns':'GF(2) evidence','native_generator_ns':'Native generator','symbolic_circuit_ns':'Circuit semantics','native_tableau_ns':'Native tableau','native_independent_checker_ns':'Native checker','cadical_ns':'CaDiCaL','cake_lpr_ns':'CakeLPR'}
for group in [(0,1,2),(3,4,5)]:
 rows=[]
 for j in group:
  x=summ['cases'][j];a=rd('module2/'+x['case']+'/timing_summary.json')
  rows.append([r'\multicolumn{6}{l}{\textbf{'+labels[j]+'}}'])
  rows.extend([[stage_labels[k],ms(v['min']),ms(v['median']),ms(v['mean']),ms(v['p95']),ms(v['max'])] for k,v in a.items()])
 table('runtime_'+str(group[0])+'.tex','lrrrrr','Stage & Min & Median & Mean & P95 & Max',rows)
