"""Build publication PDF and figures exclusively from the included study and results."""
from pathlib import Path
import html,re,json
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,Image,Table,TableStyle,KeepTogether,PageBreak
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
R=Path(__file__).resolve().parents[1]
for name,font in [('Study','DejaVuSerif.ttf'),('StudyBold','DejaVuSerif-Bold.ttf'),('StudySans','DejaVuSans.ttf'),('StudySansBold','DejaVuSans-Bold.ttf')]:
 pdfmetrics.registerFont(TTFont(name,'/usr/share/fonts/truetype/dejavu/'+font))
pdfmetrics.registerFontFamily('Study',normal='Study',bold='StudyBold',italic='Study',boldItalic='StudyBold')
S=getSampleStyleSheet()
S.add(ParagraphStyle(name='StudyBody',fontName='Study',fontSize=10.2,leading=15.1,spaceAfter=9,textColor=colors.HexColor('#172630')))
S.add(ParagraphStyle(name='StudyTitle',fontName='StudyBold',fontSize=22,leading=28,spaceAfter=14,textColor=colors.HexColor('#183b51')))
S.add(ParagraphStyle(name='StudyHead',fontName='StudyBold',fontSize=14,leading=19,spaceBefore=13,spaceAfter=8,keepWithNext=True,textColor=colors.HexColor('#183b51')))
S.add(ParagraphStyle(name='StudyCaption',fontName='StudySans',fontSize=9,leading=13,spaceAfter=11,textColor=colors.HexColor('#445b6b')))
S.add(ParagraphStyle(name='StudyTable',fontName='StudySans',fontSize=8.1,leading=11,textColor=colors.HexColor('#172630')))
def para(txt,style='StudyBody'):
 txt=html.escape(txt);txt=re.sub(r'\*\*(.*?)\*\*',r'<b>\1</b>',txt)
 return Paragraph(txt,S[style])
b=json.loads((R/'evidence/formal_integration/benchmarks.json').read_text())
fig,ax=plt.subplots(figsize=(7.4,4.0))
labels=[x['case'].replace('_',' ') for x in b];pos=np.arange(len(b));delta=.18
for j,(key,label,col) in enumerate([('anf64','ANF64 Horn','#1f607c'),('cadical','CaDiCaL 2.1.2','#b47842')]):
 y=np.array([x[key]['median_ns']/1e6 for x in b])
 lo=y-np.array([x[key]['p05_ns']/1e6 for x in b]);hi=np.array([x[key]['p95_ns']/1e6 for x in b])-y
 ax.errorbar(pos+(j-.5)*2*delta,y,yerr=np.vstack([lo,hi]),fmt='o',markersize=5.5,capsize=3,label=label,color=col)
ax.set_yscale('log');ax.set_xticks(pos,labels,rotation=29,ha='right');ax.set_ylabel('Wall-clock time (ms), log scale');ax.grid(axis='y',alpha=.23);ax.legend(frameon=False,loc='upper left');fig.tight_layout();fig.savefig(R/'docs/native_horn_benchmarks.png',dpi=210);plt.close(fig)
rec=json.loads((R/'evidence/formal_integration/qualification/receipt.json').read_text())
# Plot measured sweep counts alongside the proved n+1 bound.
rows=[r for r in rec['results'] if r['name'] in ('chain_127','chain_2047','chain_8192','clique_64','clique_192')]
fig,ax=plt.subplots(figsize=(7.1,3.6))
labels=[r['name'].replace('_',' ') for r in rows];xs=np.arange(len(rows))
ax.bar(xs-.17,[r['horn']['sweeps'] for r in rows],.34,color='#1f607c',label='Measured sweeps')
ax.bar(xs+.17,[r['n']+1 for r in rows],.34,color='#82adb9',label='Proved upper bound n+1')
ax.set_yscale('log');ax.set_xticks(xs,labels,rotation=20,ha='right');ax.set_ylabel('Number of sweeps, log scale');ax.grid(axis='y',alpha=.22);ax.legend(frameon=False);fig.tight_layout();fig.savefig(R/'docs/sweep_bounds.png',dpi=210);plt.close(fig)
story=[]
for block in (R/'docs/Formal_Integration_Study.md').read_text().strip().split('\n\n'):
 if block.startswith('# '):
  story.append(para(block[2:],'StudyTitle'))
  story.append(para('QUANTUM AXIOM STUDIO | Research Supplement 2.6.2 | Alexandru Moraru','StudyCaption'))
 elif block.startswith('## '):story.append(para(block[3:],'StudyHead'))
 else:story.append(para(block.strip().replace('\n',' ')))
story.append(PageBreak());story.append(para('Appendix A. Audited measurements','StudyHead'))
story.append(para('Native process-to-process timing on identical admitted inputs. Fifteen repetitions per solver per instance. Whiskers show empirical 5th and 95th percentile values. This measures elapsed execution including startup and input/output, not isolated instruction throughput.','StudyCaption'))
story.append(Image(str(R/'docs/native_horn_benchmarks.png'),width=489,height=264))
head=['Instance','Variables','Clauses','ANF64 median (ms)','CaDiCaL median (ms)']
tab=[[para(x,'StudyTable') for x in head]]
for x in b:tab.append([para(x['case'].replace('_',' '),'StudyTable'),str(x['n']),str(x['clauses']),f"{x['anf64']['median_ns']/1e6:.3f}",f"{x['cadical']['median_ns']/1e6:.3f}"])
table=Table(tab,colWidths=[130,55,55,120,129],repeatRows=1)
table.setStyle(TableStyle([('FONTNAME',(0,0),(-1,-1),'StudySans'),('FONTSIZE',(0,0),(-1,-1),8),('BACKGROUND',(0,0),(-1,0),colors.HexColor('#dae8eb')),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,colors.HexColor('#f2f5f5')]),('VALIGN',(0,0),(-1,-1),'MIDDLE'),('ALIGN',(1,1),(-1,-1),'RIGHT'),('BOTTOMPADDING',(0,0),(-1,-1),6),('TOPPADDING',(0,0),(-1,-1),6),('LINEBELOW',(0,-1),(-1,-1),.6,colors.HexColor('#afc1c9'))]))
story.append(table);story.append(Spacer(1,12))
story.append(KeepTogether([para('Appendix B. Termination and resource verification','StudyHead'),Image(str(R/'docs/sweep_bounds.png'),width=489,height=248),para('Measured closure sweeps paired with the formal n+1 upper bound. The large reversed chains approach the bound; complete primal graph cases terminate after three sweeps. This demonstrates that separator width and Horn closure complexity measure distinct structural properties.','StudyCaption')]))
def footer(c,d):
 w,h=A4;c.setStrokeColor(colors.HexColor('#b9cbd1'));c.line(49,42,w-49,42);c.setFont('StudySans',8);c.setFillColor(colors.HexColor('#445b6b'));c.drawString(49,29,'QUANTUM AXIOM | FORMAL RESEARCH INTEGRATION');c.drawRightString(w-49,29,str(d.page))
SimpleDocTemplate(str(R/'docs/Formal_Integration_Study.pdf'),pagesize=A4,rightMargin=49,leftMargin=49,topMargin=50,bottomMargin=56,title='Exact Amplification and Uniform Witness Generation',author='Alexandru Moraru').build(story,onFirstPage=footer,onLaterPages=footer)
