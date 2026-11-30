#!/usr/bin/env python3
"""Verify every file in the complete Quantum AXIOM handoff by SHA256 and length."""
from pathlib import Path
import hashlib,sys
root=Path(__file__).resolve().parents[2]
manifest=Path(__file__).resolve().parent/'COMPLETE_SHA256.tsv'
seen=0
for line in manifest.read_text().splitlines():
    want,sz,path=line.split('\t',2)
    f=root/path
    if not f.is_file() or f.stat().st_size!=int(sz) or hashlib.sha256(f.read_bytes()).hexdigest()!=want:
        print('FAIL',path)
        sys.exit(1)
    seen+=1
print('PASS full archive payload SHA256, count=',seen)
