"""Build the typeset manuscript and performance figure from source and measured data."""
from pathlib import Path
import html,re,json
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,Image,KeepTogether
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
R=Path(__file__).resolve().parents[1]
for name,font in [('Study','DejaVuSerif.ttf'),('StudyBold','DejaVuSerif-Bold.ttf'),('StudySans','DejaVuSans.ttf')]:
 pdfmetrics.registerFont(TTFont(name,'/usr/share/fonts/truetype/dejavu/'+font))
pdfmetrics.registerFontFamily('Study',normal='Study',bold='StudyBold',italic='Study',boldItalic='StudyBold')
S=getSampleStyleSheet()
S.add(ParagraphStyle(name='StudyBody',fontName='Study',fontSize=10,leading=15,spaceAfter=9,textColor=colors.HexColor('#19232b')))
S.add(ParagraphStyle(name='StudyTitle',fontName='StudyBold',fontSize=21,leading=26,spaceAfter=18,textColor=colors.HexColor('#15324a')))
S.add(ParagraphStyle(name='StudyHead',fontName='StudyBold',fontSize=14,leading=19,spaceBefore=13,spaceAfter=8,keepWithNext=True,textColor=colors.HexColor('#15324a')))
S.add(ParagraphStyle(name='StudyCaption',fontName='StudySans',fontSize=8.5,leading=12,spaceAfter=12,textColor=colors.HexColor('#415465')))
def para(txt,style='StudyBody'):
 txt=html.escape(txt);txt=re.sub(r'\*\*(.*?)\*\*',r'<b>\1</b>',txt)
 return Paragraph(txt,S[style])
p=R/'evidence/affine_and_frontier/qualification/benchmarks.json';data=json.loads(p.read_text())
fig,ax=plt.subplots(figsize=(7.0,3.1));x=[];labs=[]
for i,row in enumerate(data):
 for j,kind in enumerate(['anf64','llvm']):
  vals=[v/1e6 for v in row[kind+'_raw_ns']];x.append(vals);labs.append(('ANF64' if kind=='anf64' else 'LLVM')+' · '+row['name'].split('_')[-1])
ax.boxplot(x,labels=labs,patch_artist=True,boxprops={'facecolor':'#d7e5f0','edgecolor':'#264a66'},medianprops={'color':'#b64e30','linewidth':2});ax.set_ylabel('Elapsed time (ms)');ax.grid(axis='y',alpha=.22);fig.tight_layout();fig.savefig(R/'docs/reducer_timings.png',dpi=180);plt.close(fig)
story=[]
for block in (R/'docs/Mathematical_Study.md').read_text().strip().split('\n\n'):
 if block.startswith('# '):story.append(para(block[2:],'StudyTitle'));story.append(para('Quantum AXIOM Studio | Research Supplement 2.6.1 | Reconstructed edition','StudyCaption'))
 elif block.startswith('## '):story.append(para(block[3:],'StudyHead'))
 else:story.append(para(block.strip().replace('\n',' ')))
story.extend([para('Appendix A. Measured reducer timings','StudyHead'),Image(str(R/'docs/reducer_timings.png'),width=460,height=204),para('Fifteen measurements per backend and instance. ANF64 includes process and pipe overhead; LLVM is timed in-process. Boxplots are measured wall-clock distributions, not ISA throughput comparisons.','StudyCaption')])
for row in data:
 story.append(para(row['name']+': ANF64 median %.3f ms; LLVM median %.3f ms.'%(row['anf64']['median_ns']/1e6,row['llvm']['median_ns']/1e6)))
def footer(c,d):
 w,h=A4;c.setStrokeColor(colors.HexColor('#becbd5'));c.line(48,43,w-48,43);c.setFont('StudySans',8);c.setFillColor(colors.HexColor('#415465'));c.drawString(48,30,'QUANTUM AXIOM | RESEARCH SUPPLEMENT');c.drawRightString(w-48,30,str(d.page))
SimpleDocTemplate(str(R/'docs/Mathematical_Study.pdf'),pagesize=A4,rightMargin=48,leftMargin=48,topMargin=49,bottomMargin=56,title='Uniform Witness Generation',author='Quantum AXIOM research supplement').build(story,onFirstPage=footer,onLaterPages=footer)
