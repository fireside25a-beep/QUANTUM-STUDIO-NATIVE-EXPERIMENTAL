#!/usr/bin/env python3
"""Typesetting-only long path/hash wrapping. Original Markdown, semantic bytes and ODT remain unchanged."""
from pathlib import Path
import re,sys
p=Path(sys.argv[1]); s=p.read_text(encoding='utf-8')
if '\\usepackage{seqsplit}' not in s: s=s.replace('\\begin{document}', '\\usepackage{seqsplit}\n\\begin{document}',1)
s=s.replace('\\includegraphics{DIAGRAMS/02_QISA_FEEDBACK.png}',r'\includegraphics[width=0.77\linewidth]{DIAGRAMS/02_QISA_FEEDBACK.png}')
def add_break(m):
 txt=m.group(1)
 chars=re.sub(r'\\_','_',txt)
 if len(chars)<35:return m.group(0)
 return r'\texttt{\seqsplit{'+txt+'}}'
s,n=re.subn(r'\\texttt\{((?:\\_|[^{}])*)\}',add_break,s)
p.write_text(s,encoding='utf-8')
print('typeset wrapping examined',n,'monospaced spans for',p.name)
