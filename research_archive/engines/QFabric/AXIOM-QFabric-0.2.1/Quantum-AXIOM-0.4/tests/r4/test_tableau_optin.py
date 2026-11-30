"""Independent amplitude-vector oracle for optional AXQS02 native tableau.

This test-only reference uses bounded dense complex amplitudes, not tableau
state, stabilizer row arithmetic or the kernel's measurement code.
"""
from pathlib import Path
import cmath
import hashlib
import json
import math
import random
import struct
import subprocess
import time

ROOT = Path(__file__).resolve().parents[2]
BINARY = ROOT / 'build/r4/tableau/tableau.x86_64'
MAGIC = int.from_bytes(b'AXQS02\0\0', 'little')
FNV = 14695981039346656037
P = 1099511628211
MASK = (1 << 64) - 1


def fnv(bs):
    h = FNV
    for b in bs:
        h = ((h ^ b) * P) & MASK
    return h


def packet(n, operations):
    payload = b''.join(struct.pack('<4Q', *record) for record in operations)
    return struct.pack('<8Q', MAGIC, 2, n, len(operations), 64+len(payload), 1,
                       fnv(payload), 0) + payload


def native(n, operations, timeout=20):
    p = subprocess.run([str(BINARY)], input=packet(n, operations),
                       capture_output=True, timeout=timeout)
    assert p.returncode == 0, ('native rejected', n, operations, p.stderr)
    assert len(p.stdout) >= 64 and (len(p.stdout)-64) % 32 == 0
    meta = struct.unpack('<8Q', p.stdout[:64])
    assert meta[0] == int.from_bytes(b'AXQO02\0\0', 'little')
    assert meta[1:4] == (2, n, len(operations))
    events = [struct.unpack_from('<4Q', p.stdout, 64+i*32) for i in range(meta[4])]
    assert len(events) == meta[4] and len(p.stdout) == 64 + 32 * meta[4]
    return meta, events, p.stdout


def dense_oracle(n, operations):
    state = [0j] * (1 << n)
    state[0] = 1+0j
    events = []
    for idx, (gate, a, b, coin) in enumerate(operations):
        size = len(state)
        bit = 1 << a
        if gate == 1:
            inv = 1 / math.sqrt(2)
            nxt = state[:]
            for i in range(size):
                if i & bit:
                    continue
                j = i | bit
                nxt[i] = (state[i] + state[j]) * inv
                nxt[j] = (state[i] - state[j]) * inv
            state = nxt
        elif gate in (2, 3, 7):
            phase = {2: 1j, 3: -1j, 7: -1}[gate]
            state = [amp * (phase if i & bit else 1) for i, amp in enumerate(state)]
        elif gate in (5, 6):
            nxt = [0j] * size
            for i, amp in enumerate(state):
                nxt[i ^ bit] = amp * ((1j if not (i & bit) else -1j) if gate == 6 else 1)
            state = nxt
        elif gate == 4:
            nxt = [0j] * size
            for i, amp in enumerate(state):
                target = i ^ ((1 << b) if i & bit else 0)
                nxt[target] = amp
            state = nxt
        elif gate == 8:
            p1 = sum((amp.real*amp.real + amp.imag*amp.imag)
                     for i, amp in enumerate(state) if i & bit)
            if abs(p1) < 1e-8:
                out, denom = 0, 1
            elif abs(p1-1) < 1e-8:
                out, denom = 1, 1
            else:
                assert abs(p1-0.5) < 1e-8, (n, idx, p1)
                out, denom = coin, 2
            probability = p1 if out else 1-p1
            state = [amp / math.sqrt(probability) if bool(i & bit) == bool(out) else 0j
                     for i, amp in enumerate(state)]
            events.append((idx, a, out, denom))
        else:
            raise AssertionError('unknown gate')
    return events


def main():
    start = time.monotonic()
    rng = random.Random(22171911)
    cases = 0
    checked = 0
    for n in range(1, 6):
        for ix in range(85):
            operations = []
            for _ in range(rng.randint(1, 36)):
                allowed = [1, 2, 3, 5, 6, 7, 8] + ([4] if n > 1 else [])
                gate = rng.choice(allowed)
                a = rng.randrange(n)
                b = rng.choice([q for q in range(n) if q != a]) if gate == 4 else 0
                coin = rng.randint(0, 1) if gate == 8 else 0
                operations.append((gate, a, b, coin))
            oracle = dense_oracle(n, operations)
            _, events, output = native(n, operations)
            assert events == oracle, (n, ix, operations, events, oracle)
            _, other, same = native(n, operations)
            assert same == output and other == oracle
            cases += 1
            checked += len(events)
    for n in (2, 3, 31, 32, 64, 65, 128, 256):
        # All linked qubits must share first sampled measurement outcome.
        for outcome in (0, 1):
            ops = [(1, 0, 0, 0)] + [(4, 0, q, 0) for q in range(1, n)]
            ops += [(8, 0, 0, outcome)] + [(8, q, 0, 1-outcome) for q in range(1, n)]
            meta, events, _ = native(n, ops, timeout=25)
            assert events[0] == (n, 0, outcome, 2), (n, events[:4])
            assert all(event == (n+q, q, outcome, 1) for q, event in enumerate(events[1:], 1)), (n, events[:4])
            cases += 1
            checked += len(events)
    body = packet(2, [(1,0,0,0), (4,0,1,0), (8,0,0,1), (8,1,0,0)])
    proc = subprocess.run([str(BINARY)], input=body[:-1], capture_output=True, timeout=10)
    assert proc.returncode != 0 and not proc.stdout
    record = {'status':'PASS', 'random_circuits':425, 'all_cases':cases,
              'measurement_events_checked':checked,
              'wide_ghz_widths':[2,3,31,32,64,65,128,256],
              'original_bell_defect_fixed':True,
              'exact_random_measurement_conditional_replay_only':True,
              'oracle':'test-only independent bounded dense complex state evolution',
              'elapsed_seconds':round(time.monotonic()-start,3),
              'binary_sha256':hashlib.sha256(BINARY.read_bytes()).hexdigest(),
              'source_sha256':{p.name:hashlib.sha256(p.read_bytes()).hexdigest()
                               for p in sorted((ROOT/'native/optin_tableau_v2').glob('*.anf'))}}
    dest = ROOT/'evidence/r4/OPTIONAL_TABLEAU_ORACLE.json'
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(record,indent=2,sort_keys=True)+'\n')
    print(json.dumps(record,indent=2,sort_keys=True))


if __name__ == '__main__':
    main()
