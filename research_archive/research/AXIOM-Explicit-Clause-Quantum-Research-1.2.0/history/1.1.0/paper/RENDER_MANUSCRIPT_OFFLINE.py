from pathlib import Path
import re,html
from reportlab.pdfgen import canvas
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, KeepTogether, Table, TableStyle, Image, PageBreak
from reportlab.lib import colors
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_CENTER,TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfbase import pdfmetrics
here=Path.cwd(); src=here/'AXIOM_Explicit_Clause_Quantum_Research.md'
fontdir=Path('/usr/share/fonts/truetype/dejavu')
for k,fn in [('DejaVuSerif','DejaVuSerif.ttf'),('DejaVuSerif-Bold','DejaVuSerif-Bold.ttf'),('DejaVuSans','DejaVuSans.ttf'),('DejaVuSans-Bold','DejaVuSans-Bold.ttf')]:
 pdfmetrics.registerFont(TTFont(k,str(fontdir/fn)))
pdfmetrics.registerFontFamily('DejaVuSerif',normal='DejaVuSerif',bold='DejaVuSerif-Bold',italic='DejaVuSerif',boldItalic='DejaVuSerif-Bold')
pdfmetrics.registerFontFamily('DejaVuSans',normal='DejaVuSans',bold='DejaVuSans-Bold',italic='DejaVuSans',boldItalic='DejaVuSans-Bold')
ink=colors.HexColor('#192E43');accent=colors.HexColor('#28617A');muted=colors.HexColor('#526F88');light=colors.HexColor('#EDF4F7')
body=ParagraphStyle('Body',fontName='DejaVuSerif',fontSize=10.1,leading=14.6,textColor=ink,spaceAfter=6,allowWidows=0,allowOrphans=0)
h1=ParagraphStyle('H1',fontName='DejaVuSans-Bold',fontSize=15.3,leading=19,textColor=accent,spaceBefore=13,spaceAfter=7,keepWithNext=True)
h2=ParagraphStyle('H2',fontName='DejaVuSans-Bold',fontSize=12,leading=15.5,textColor=accent,spaceBefore=9,spaceAfter=6,keepWithNext=True)
title=ParagraphStyle('Title',fontName='DejaVuSans-Bold',fontSize=25,leading=30,textColor=ink,spaceAfter=7)
subtitle=ParagraphStyle('Subtitle',fontName='DejaVuSans',fontSize=15,leading=20,textColor=accent,spaceAfter=13)
meta=ParagraphStyle('Meta',fontName='DejaVuSans',fontSize=9,leading=13,textColor=muted,spaceAfter=12)
math=ParagraphStyle('Math',fontName='DejaVuSans',fontSize=10.5,leading=15,textColor=ink,alignment=TA_CENTER,spaceAfter=1,spaceBefore=1)
theorem=ParagraphStyle('Theorem',parent=body,leftIndent=8,borderColor=colors.HexColor('#B9CBD6'),borderWidth=0.6,borderPadding=(7,8,7,8),backColor=colors.HexColor('#F4F8FA'),spaceBefore=4,spaceAfter=7)
bullet=ParagraphStyle('Bullet',parent=body,leftIndent=13,firstLineIndent=-9,spaceAfter=5)
def fmt(t):
 s=html.escape(t)
 return re.sub(r'\*\*(.*?)\*\*',r'<b>\1</b>',s)
def p(t,style=body):return Paragraph(fmt(t),style)
from matplotlib.mathtext import math_to_image
from matplotlib.font_manager import FontProperties
import matplotlib as mpl
mpl.rcParams["savefig.transparent"]=True
from PIL import Image as PILImage
import io
formulas=[
 r'$e_C(x)=(1-a)(1-b)(1-c),\qquad E_F(x)=\sum_{C\in F} e_C(x).$',
 r'$A(y)=\frac{1}{N}\sum_x(-1)^{[E_F(x)=0]+x\cdot y},\qquad A(0)=\frac{N-2s}{N}.$',
 r'$|\psi_{F,\sigma}\rangle=\left[\prod_{j=p}^{1}e^{-i\beta_jB}e^{-i\gamma_jZ_F}\right]H^{\otimes n}|0^n\rangle.$',
 r'$W(F,\sigma)=\sum_{x:E_F(x)=0}|\langle x|\psi_{F,\sigma}\rangle|^2.$',
 r'$e^{-i\gamma Z_F}=\prod_{C\in F}e^{-i\gamma Z_C}.$',
 r'$e^{-i\beta B}=\bigotimes_i e^{-i\beta X_i}.$',
 r'$e^{-i\beta X}=e^{-i\beta}H\,\mathrm{diag}(1,e^{2i\beta})\,H.$',
 r'$F\in\mathrm{SAT}\quad\Longrightarrow\quad W(F,\sigma_F)\geq 1/Q(L).$',
 r'$\mathrm{Pr}[\mathrm{failure}]=(1-W)^R\leq e^{-RW}\leq 1/3.$'
]
def mathflow(formula):
 b=io.BytesIO()
 math_to_image(formula,b,dpi=240,format='png',color='#192E43',prop=FontProperties(size=12))
 b.seek(0)
 w,h=PILImage.open(b).size
 b.seek(0);scale=min(430/w,72/240)
 # math_to_image rasterizes at 240dpi; 72/240 points per pixel
 return Image(b,width=w*scale,height=h*scale,hAlign='CENTER')
fi=0
lines=src.read_text().splitlines();story=[]
story.extend([p(lines[0][2:],title),p(lines[1][3:],subtitle),p(lines[2],meta)])
for line in lines[3:]:
 line=line.strip()
 if not line:continue
 if line.startswith('### '):story.append(p(line[4:],h2))
 elif line.startswith('# '):story.append(p(line[2:],h1))
 elif line.startswith('$$') and line.endswith('$$'):
  story.append(Table([[mathflow(formulas[fi])]],colWidths=[462],style=TableStyle([('BACKGROUND',(0,0),(-1,-1),light),('ALIGN',(0,0),(-1,-1),'CENTER'),('LEFTPADDING',(0,0),(-1,-1),7),('RIGHTPADDING',(0,0),(-1,-1),7),('TOPPADDING',(0,0),(-1,-1),6),('BOTTOMPADDING',(0,0),(-1,-1),6)]),hAlign='CENTER'))
  story.append(Spacer(1,6));fi+=1
 elif line.startswith('**Status:') or re.match(r'^\*\*(Theorem|Lemma|Open Conjecture)',line):story.append(p(line,theorem))
 elif line.startswith('- '):story.append(p('• '+line[2:],bullet))
 else:story.append(p(line))
class NumCanvas(canvas.Canvas):
 def __init__(self,*a,**kw):canvas.Canvas.__init__(self,*a,**kw);self.pages=[]
 def showPage(self):
  self.pages.append(dict(self.__dict__));self._startPage()
 def save(self):
  N=len(self.pages)
  for state in self.pages:
   self.__dict__.update(state);self.draw_chrome(N);canvas.Canvas.showPage(self)
  canvas.Canvas.save(self)
 def draw_chrome(self,N):
  w,h=A4
  self.setStrokeColor(colors.HexColor('#B9CBD6'));self.setLineWidth(.6)
  self.line(53,h-40,w-53,h-40)
  self.setFont('DejaVuSans-Bold',8);self.setFillColor(accent);self.drawString(53,h-30,'QUANTUM AXIOM   /   OPEN RESEARCH')
  self.setFont('DejaVuSans',8);self.setFillColor(muted);self.drawRightString(w-53,h-30,'RESEARCH NOTE 1.1.0')
  self.line(53,42,w-53,42)
  self.drawString(53,29,'OPEN CONJECTURE  |  NO UNCONDITIONAL CLASS INCLUSION CLAIMED')
  self.drawRightString(w-53,29,f'{self._pageNumber} / {N}')
doc=SimpleDocTemplate(str(here/'AXIOM_Explicit_Clause_Quantum_Research.pdf'),pagesize=A4,leftMargin=59,rightMargin=59,topMargin=57,bottomMargin=57,title='Explicit-Clause Quantum Decision for 3-CNF',author='Alexandru Moraru',subject='Open mathematical research; finite-angle clause-mixer conjecture')
doc.build(story,canvasmaker=NumCanvas)
