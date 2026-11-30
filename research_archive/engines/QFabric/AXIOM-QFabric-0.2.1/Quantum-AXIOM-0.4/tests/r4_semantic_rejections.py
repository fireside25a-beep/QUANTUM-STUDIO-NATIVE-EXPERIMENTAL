#!/usr/bin/env python3
"""Qualification-only malformed native-packet checks with correct FNV checksum."""
import hashlib, json, random, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tests'))
from r4_verify_exact_paths import packet
ENGINE=ROOT/'build/r4/exact_paths.x86_64'

def main():
    labels=[]
    def refuse(label,n,ops,target=0,changes=None):
        raw=packet(n,ops,target,header_overrides=changes)
        p=subprocess.run([str(ENGINE)],input=raw,capture_output=True,timeout=4)
        assert p.returncode == 65 and not p.stdout,(label,p.returncode,p.stdout)
        labels.append(label)
    for op,a,b in [(0,0,0),(14,0,0),(8,2,0),(4,0,0),(10,1,1),(11,0,0),(1,0,1),(9,0,1)]:
        refuse(f'opcode-{op}-a-{a}-b-{b}',2,[(op,a,b)])
    for name,k,v in [('unsupported-policy',5,2),('reserved',7,1),('count-mismatch',3,2),('length',4,4096),('version',1,100),('magic',0,555)]:
        refuse(name,2,[('H',0,0)],changes={k:v})
    refuse('padding-outside-width',65,[],1<<65)
    refuse('width-2049',2049,[])
    refuse('21-hadamards',1,[('H',0,0)]*21)
    refuse('resource-limit',1,[('H',0,0)]*20+[('T',0,0)]*20)
    rng=random.Random(20261113)
    for i in range(300):
        n=rng.choice((1,2,3,65,2048)); op=rng.choice((0,12,13,255)); q=rng.randrange(n)
        refuse(f'random-invalid-{i}',n,[(op,q,0)])
    result={'result':'PASS','invalid_semantic_packets_with_correct_checksums':len(labels),
            'native_image_sha256':hashlib.sha256(ENGINE.read_bytes()).hexdigest(),
            'first_cases':labels[:18], 'qualification_only':True}
    (ROOT/'evidence/r4/SEMANTIC_REJECTION_CORRECT_HASH.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n')
    print(json.dumps(result,sort_keys=True))

if __name__=='__main__':main()
