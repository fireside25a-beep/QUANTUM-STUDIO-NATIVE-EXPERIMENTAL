"""Independent exact full-state oracle for ANF64 AXQP03 amplitude execution.

This is test-only Python, not an AXIOM compiler, kernel, or runtime dependency.
The oracle evolves the *entire* small-width state by quantum gates, unlike the
ANF64 kernel's Hadamard-path enumeration. Refuses unsupported packets.
"""
import hashlib
import json
from pathlib import Path
import random
import struct
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
BINARY = ROOT / 'build/r4/exact_paths.x86_64'  # canonical source-rebuilt ANF64 kernel
FNV_SEED = 14695981039346656037
FNV_PRIME = 1099511628211
MASK = (1 << 64) - 1
MAGIC_IN = int.from_bytes(b'AXQP03\0\0', 'little')
MAGIC_OUT = int.from_bytes(b'AXQR03\0\0', 'little')


def hash_bytes(data):
    h = FNV_SEED
    for byte in data:
        h = ((h ^ byte) * FNV_PRIME) & MASK
    return h


def packet(n, ops, target, *, mutate=None):
    data = b''.join(struct.pack('<4Q', *op) for op in ops)
    data += target.to_bytes(8 * ((n + 63) // 64), 'little')
    h = [MAGIC_IN, 3, n, len(ops), len(data) + 64, 1, hash_bytes(data), 0]
    if mutate:
        mutate(h)
    return struct.pack('<8Q', *h) + data


def execute(body):
    proc = subprocess.run([str(BINARY)], input=body, capture_output=True, timeout=15)
    if proc.returncode == 0:
        assert len(proc.stdout) == 96, ('bad result size', len(proc.stdout))
        v = struct.unpack('<8Q4q', proc.stdout)
        assert v[0] == MAGIC_OUT and v[1] == 3, v
        assert not proc.stderr, proc.stderr
        return v
    assert proc.returncode == 65 and not proc.stdout, (
        'unexpected refusal', proc.returncode, proc.stdout, proc.stderr)
    return None


def rotate(coef, power):
    out = [0, 0, 0, 0]
    for i, number in enumerate(coef):
        k = (i + power) % 8
        out[k % 4] += -number if k >= 4 else number
    return tuple(out)


def add_to(state, basis, coefficient):
    prior = state.get(basis, (0, 0, 0, 0))
    state[basis] = tuple(a + b for a, b in zip(prior, coefficient))


def independent_dense_oracle(n, ops):
    # Entire exact dense vector, expressed over Z[w]/(w^4+1), denominator
    # sqrt(2)^H. No path enumeration, branch index, kernel state or ABI.
    state = {0: (1, 0, 0, 0)}
    hcount = 0
    for op, a, b, reserved in ops:
        assert reserved == 0
        nxt = {}
        for basis, coeff in state.items():
            va, vb = (basis >> a) & 1, (basis >> b) & 1 if op in (4, 10, 11) else 0
            if op == 1:
                for value in (0, 1):
                    result = (basis & ~(1 << a)) | (value << a)
                    add_to(nxt, result, rotate(coeff, 4 if (va and value) else 0))
            elif op in (2, 3, 7, 8, 9):
                phase = {2: 2, 3: 6, 7: 4, 8: 1, 9: 7}[op] if va else 0
                add_to(nxt, basis, rotate(coeff, phase))
            elif op == 5:
                add_to(nxt, basis ^ (1 << a), coeff)
            elif op == 6:
                add_to(nxt, basis ^ (1 << a), rotate(coeff, 6 if va else 2))
            elif op == 4:
                add_to(nxt, basis ^ ((1 << b) if va else 0), coeff)
            elif op == 10:
                add_to(nxt, basis, rotate(coeff, 4 if va and vb else 0))
            elif op == 11:
                add_to(nxt, basis ^ (((1 << a) | (1 << b)) if va != vb else 0), coeff)
            else:
                raise ValueError('unexpected oracle opcode')
        state = nxt
        if op == 1:
            hcount += 1
    return state, hcount


def main():
    start = time.monotonic()
    rng = random.Random(7391041)
    record = {'case_count': 0, 'amplitudes_checked': 0, 'negative_packets_refused': 0,
              'widths_tested': [], 'random_circuits': 0}
    fixed = [
        (1, [(1, 0, 0, 0), (8, 0, 0, 0), (1, 0, 0, 0)]),
        (2, [(1, 0, 0, 0), (4, 0, 1, 0), (8, 1, 0, 0), (1, 0, 0, 0)]),
        (3, [(1, 2, 0, 0), (9, 2, 0, 0), (10, 2, 1, 0), (4, 2, 0, 0), (1, 2, 0, 0)]),
        (2, [(6, 0, 0, 0), (11, 0, 1, 0), (3, 1, 0, 0), (2, 1, 0, 0)]),
    ]
    for n, ops in fixed:
        state, h = independent_dense_oracle(n, ops)
        for target in range(1 << n):
            body = packet(n, ops, target)
            result = execute(body)
            assert result is not None
            assert result[2:6] == (n, len(ops), h, 1 << h)
            assert result[7] == hash_bytes(body[64:])
            assert result[8:12] == state.get(target, (0, 0, 0, 0)), (n, ops, target, result, state)
            assert execute(body) == result
            record['amplitudes_checked'] += 1
        record['case_count'] += 1

    for i in range(140):
        n = rng.randint(1, 4)
        ops = []
        h = 0
        for _ in range(rng.randint(1, 15)):
            candidates = [1, 2, 3, 5, 6, 7, 8, 9] + ([4, 10, 11] if n > 1 else [])
            op = rng.choice(candidates)
            if op == 1 and h >= 7:
                op = 8
            a = rng.randrange(n)
            b = rng.choice([z for z in range(n) if z != a]) if op in (4, 10, 11) else 0
            ops.append((op, a, b, 0))
            h += op == 1
        state, h = independent_dense_oracle(n, ops)
        for target in range(1 << n):
            result = execute(packet(n, ops, target))
            assert result is not None, (i, ops)
            assert result[8:12] == state.get(target, (0, 0, 0, 0)), (i, n, ops, target, result, state)
            assert result[4:6] == (h, 1 << h)
            record['amplitudes_checked'] += 1
        record['random_circuits'] += 1

    for n in (5, 31, 64, 65, 128, 256, 511, 1024, 2048):
        # Non-Clifford H-T-H interference at the highest addressed site.
        q = n - 1
        ops = [(1, q, 0, 0), (8, q, 0, 0), (1, q, 0, 0)]
        for target, expect in ((0, (1, 1, 0, 0)), (1 << q, (1, -1, 0, 0))):
            result = execute(packet(n, ops, target))
            assert result is not None and result[8:12] == expect, (n, result)
            record['amplitudes_checked'] += 1
        record['widths_tested'].append(n)

    wellformed = packet(2, [(1, 0, 0, 0), (8, 0, 0, 0)], 0)
    bad = [wellformed[:-1], wellformed + b'\0', b'', b'X' + wellformed[1:]]
    for idx, value in ((1, 2), (2, 0), (2, 2049), (3, 4097), (5, 0), (7, 1)):
        bad.append(packet(2, [(1, 0, 0, 0)], 0, mutate=lambda h, idx=idx, value=value: h.__setitem__(idx, value)))
    for operations, target in (
        ([(14, 0, 0, 0)], 0), ([(8, 2, 0, 0)], 0),
        ([(4, 0, 0, 0)], 0), ([(10, 0, 2, 0)], 0),
        ([(5, 1, 1, 0)], 0), ([(5, 0, 0, 1)], 0),
        ([(1, 0, 0, 0)] * 21, 0),
        ([(1, 0, 0, 0)] * 20 + [(8, 0, 0, 0)] * 20, 0),
        ([(1, 0, 0, 0)], 4),
    ):
        bad.append(packet(2, operations, target))
    for value in bad:
        assert execute(value) is None
        record['negative_packets_refused'] += 1

    record['status'] = 'PASS'
    record['elapsed_seconds'] = round(time.monotonic() - start, 3)
    record['native_binary_sha256'] = hashlib.sha256(BINARY.read_bytes()).hexdigest()
    record['native_source_sha256'] = {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
                                     for p in sorted((ROOT / 'native/nonclifford_paths').glob('*.anf'))}
    record['oracle'] = 'independent exact dense full-state dictionary, cyclotomic ring Z[w]/(w^4+1)'
    record['runtime'] = 'ANF64-native x86-64 Linux ELF, test Python is not runtime dependency'
    dest = ROOT / 'evidence/r4/EXACT_PATHS_ORACLE.json'
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(record, indent=2, sort_keys=True) + '\n')
    print(json.dumps(record, indent=2, sort_keys=True))


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        (ROOT / 'evidence/r4/EXACT_PATHS_FAILURE.txt').write_text(f'{type(exc).__name__}: {exc}\n')
        raise
