#!/usr/bin/env python3
"""Integrity checks only; no implementation of a quantum algorithm here."""
import hashlib
from pathlib import Path
import json
import re
import zipfile

ROOT=Path(__file__).resolve().parents[2]
FORK=ROOT/'qfabric'
LEGACY=ROOT/'Quantum-AXIOM-0.4'
ORIGINAL=Path('/mnt/data/Quantum-AXIOM-0.4-CORRECTED-BENCHMARK-FULL-VOLUME-20261113.zip')
# Original archive path is a local authority for initial development.
# For an extracted handoff, preservation remains checked through the pinned
# BASELINE_FILE_SHA256.tsv without requiring this external archive.

def sha(b):return hashlib.sha256(b).hexdigest()

def regenerate_adapter():
    base=LEGACY/'native/optin_tableau_v2'
    entry=(base/'01_entry.anf').read_text()
    core=(base/'02_tableau.anf').read_text()
    store=(base/'03_storage.anf').read_text()
    init=entry[entry.index('label validate_done\n'):entry.index('label execute_next\n')]
    init=init.replace('label validate_done\n','label qtb_init\n',1)
    init=init.replace('label initialize_done\nimm 12 0\n','label initialize_done\njmp worker_loop\n')
    helpers=entry[entry.index('label mask_for_a\n'):entry.index('# write_all:')]
    full=init+'\n'+helpers+'\n'+core+'\n'+store
    labels=re.findall(r'^label (\w+)$',full,re.M)
    for old in sorted((x for x in labels if x!='qtb_init'),key=lambda x:-len(x)):
        full=re.sub(r'\b'+old+r'\b','tb_'+old,full)
    header=('# Generated once from native/optin_tableau_v2/01_entry.anf, 02_tableau.anf, 03_storage.anf.\n'
            '# All labels scoped; actual original tableau gate and measurement code reused.\ncode\n')
    return (header+full).encode()

def main():
    regenerated=regenerate_adapter()
    actual=(FORK/'native/tableau_adapted.anf').read_bytes()
    assert regenerated==actual, 'adapter does not match unmodified source transformation'
    manifest=FORK/'provenance/BASELINE_FILE_SHA256.tsv'
    if manifest.exists():
        n=0
        for line in manifest.read_text().splitlines():
            if not line:continue
            name,size,digest=line.split('\t')
            data=(ROOT/name)
            assert data.is_file(),name
            assert data.stat().st_size==int(size),name
            assert sha(data.read_bytes())==digest,name
            n+=1
        assert n>=1500,n
        print('PASS: original archive content verified, files=',n)
    else:
        # First fork build can generate the baseline table from user archive.
        assert ORIGINAL.exists(), 'original archive not found'
        with zipfile.ZipFile(ORIGINAL) as z:
            members=[m for m in z.infolist() if not m.is_dir()]
            for m in members:
                assert sha(z.read(m))==sha((ROOT/m.filename).read_bytes()),m.filename
            print('PASS: exact original archive members=',len(members))
    print('PASS: independently regenerated, source-verified tableau adapter',sha(actual))
if __name__=='__main__': main()
