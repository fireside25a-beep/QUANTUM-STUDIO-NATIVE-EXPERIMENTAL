#!/usr/bin/env python3
"""Verify consolidated release bytes and the original-member source mapping."""
from pathlib import Path, PurePosixPath
import argparse
import hashlib
import json
import sys

def digest(p):
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1024*1024), b""):
            h.update(chunk)
    return h.hexdigest()

def safe_path(root, name):
    p = PurePosixPath(name)
    if p.is_absolute() or ".." in p.parts:
        raise ValueError("unsafe manifest path: " + name)
    return root.joinpath(*p.parts)

def main():
    a = argparse.ArgumentParser(description=__doc__)
    a.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = a.parse_args()
    root = args.root.resolve()
    expected = {}
    errors = []
    for line in (root/"SHA256SUMS").read_text(encoding="utf8").splitlines():
        hexdigest, name = line.split("  ", 1)
        if name in expected:
            errors.append("duplicate manifest path: "+name)
        expected[name] = hexdigest
    for name, hexdigest in expected.items():
        p = safe_path(root, name)
        if not p.is_file():
            errors.append("missing file: "+name)
        elif digest(p) != hexdigest:
            errors.append("digest mismatch: "+name)
    files = dirs = 0
    with (root/"provenance/SOURCE_FILE_MAP.jsonl").open(encoding="utf8") as f:
        for line in f:
            rec = json.loads(line)
            n = rec["release_path"]
            p = safe_path(root, n)
            if rec["kind"] == "directory":
                dirs += 1
                if not p.is_dir():
                    errors.append("missing original directory: "+n)
            else:
                files += 1
                if expected.get(n) != rec["sha256"]:
                    errors.append("source/manifest mismatch: "+n)
    if errors:
        for msg in errors[:100]:
            print("FAIL", msg, file=sys.stderr)
        print(f"{len(errors)} total errors", file=sys.stderr)
        return 1
    print(f"PASS: {len(expected):,} manifest files checked by SHA-256.")
    print(f"PASS: {files:,} original file entries and {dirs:,} explicit directory entries accounted for.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
