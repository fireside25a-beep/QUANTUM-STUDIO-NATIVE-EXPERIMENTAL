#!/usr/bin/env python3
"""One persistent process per Python array backend: in-memory scaling trials.
 Cold import timing is a separate measurement, not repeated for each width.
"""
import sys,runpy,io,contextlib,json
from pathlib import Path
backend=sys.argv[1]
packets=sys.argv[2:]
path=Path(__file__).with_name('array_reference.py')
for packet in packets:
 sys.argv=[str(path),packet,'--backend',backend]
 stdout=io.StringIO()
 with contextlib.redirect_stdout(stdout):runpy.run_path(str(path),run_name='__main__')
 print(stdout.getvalue().strip(),flush=True)
