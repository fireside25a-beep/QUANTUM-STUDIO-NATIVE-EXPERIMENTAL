#!/usr/bin/env python3
"""Replay the old root manifests against their version-specific payloads."""
from pathlib import Path, PurePosixPath
import argparse
import hashlib
import json
import re

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    root = ap.parse_args().root.resolve()
    audit = json.loads((root/"provenance/HISTORICAL_MANIFEST_AUDIT.json").read_bytes())
    fail = total = 0
    for item in audit:
        manifest = root/item["manifest"]
        good = bad = 0
        for line in manifest.read_text(encoding="utf8").splitlines():
            m = re.fullmatch(r"([a-fA-F0-9]{64}) [ *](.*)", line)
            if not m:
                bad += 1
                print("FAIL unparsed", item["manifest"], line[:80])
                continue
            expected, rel = m.groups()
            posix = PurePosixPath(rel)
            if posix.is_absolute() or ".." in posix.parts:
                bad += 1
                print("FAIL unsafe path", rel)
                continue
            p = manifest.parent.joinpath(*posix.parts)
            if item["manifest"] == "research_archive/SHA256SUMS.txt" and rel.startswith("canonical_studio/"):
                p = root/"research_archive/history/2.2"/rel
            if p.is_file():
                h = hashlib.sha256()
                with p.open("rb") as f:
                    for chunk in iter(lambda: f.read(1048576), b""):
                        h.update(chunk)
                match = h.hexdigest() == expected.lower()
            else:
                match = False
            if match:
                good += 1
            else:
                bad += 1
                print("FAIL", item["manifest"], rel)
        print(f"{'PASS' if not bad else 'FAIL'} {item['manifest']} : {good:,} matched, {bad:,} failed")
        fail += bad
        total += good
    print(f"{total:,} historical entries matched, {fail:,} failed")
    return bool(fail)

if __name__ == "__main__":
    raise SystemExit(main())
