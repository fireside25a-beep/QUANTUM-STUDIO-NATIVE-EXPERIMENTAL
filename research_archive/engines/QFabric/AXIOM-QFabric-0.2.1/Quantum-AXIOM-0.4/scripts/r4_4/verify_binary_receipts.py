#!/usr/bin/env python3
"""Test-only byte integrity checker. No quantum state, algorithms or simulation."""
from pathlib import Path
import struct,sys

def fnv(buf):
    v=14695981039346656037
    for b in buf: v=((v^b)*1099511628211)&((1<<64)-1)
    return v

for arg in sys.argv[1:]:
    p=Path(arg); data=p.read_bytes()
    if p.suffix=='.axqp':
        assert len(data)>=72
        words=struct.unpack_from('<8Q',data)
        assert words[0]==56282598955073 and words[1]==3 and words[4]==len(data)
        assert 64+32*words[3]+8==len(data)
        assert words[6]==fnv(data[64:])
    elif p.suffix=='.axhc':
        assert len(data)==128
        words=struct.unpack('<16Q',data)
        assert words[0]==3556808840547383361 and words[14]==fnv(data[8:112])
    else:raise ValueError(f'unsupported test receipt: {p}')
    print(f'PASS binary integrity: {p.name}')
