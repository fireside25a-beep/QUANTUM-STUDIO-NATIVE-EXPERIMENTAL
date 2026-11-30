#!/usr/bin/env python3
"""Independent complete conditional-QISA opcode checks (verification only).

The ANF64 compiler and native forked runtime perform every quantum execution.
This verifier constructs expected state amplitudes independently and compares
*all eight* outputs; it does not implement or replace the AXIOM runtime.
"""
import cmath
import hashlib
import json
import math
from verify_qfabric import compile_anf, run_exe, decode, OUT

INV = 2**-0.5


def reference(gate, polarity, measured):
    a = [0j] * 8
    a[0] = 1.0
    def hadamard(q):
        mask = 1 << q
        for i in range(8):
            if not i & mask:
                u, v = a[i], a[i | mask]
                a[i], a[i | mask] = (u + v) * INV, (u - v) * INV
    hadamard(0)
    hadamard(2)
    for i in range(8):
        if ((i >> 0) & 1) != measured:
            a[i] = 0j
    if polarity == measured:
        mask = 1 << 2
        if gate == 'qx':
            for i in range(8):
                if not i & mask:
                    a[i], a[i | mask] = a[i | mask], a[i]
        elif gate == 'qz':
            for i in range(8):
                if i & mask: a[i] = -a[i]
        elif gate == 'qt':
            for i in range(8):
                if i & mask: a[i] *= cmath.exp(1j * math.pi / 4)
        elif gate == 'qtdg':
            for i in range(8):
                if i & mask: a[i] *= cmath.exp(-1j * math.pi / 4)
        elif gate == 'qh':
            hadamard(2)
        else:
            raise ValueError(gate)
    return a


def main():
    cases = []
    for measured in (0, 1):
        for polarity in (0, 1):
            for op in ('qx', 'qz', 'qt', 'qtdg', 'qh'):
                src = f'''label cpu_program
qfabric
qh Q0
qh Q2
qmeas{measured} C37 Q0
qif{polarity} C37 {op} Q2
jmp finish_cpu'''
                compiled = compile_anf(src)
                assert compiled.returncode == 0, (op, compiled.stderr)
                native, wall = run_exe(compiled.stdout)
                assert native.returncode == 0, (op, native.stderr)
                parsed = decode(native.stdout)
                assert parsed['header'][6] == (measured << 37)
                assert parsed['header'][4] == 1
                assert parsed['events'][0][2:4] == (37, measured)
                expected = reference(op, polarity, measured)
                err = max(abs(got - want) for got, want in zip(parsed['amps'], expected))
                assert err < 1e-12, (op, polarity, measured, err)
                assert abs(sum(abs(z)**2 for z in parsed['amps']) - .5) < 1e-12
                cases.append({'operation': op, 'conditional_value': polarity,
                              'measured_bit': measured, 'cbit': 37,
                              'maximum_absolute_error': err,
                              'output_sha256': hashlib.sha256(native.stdout).hexdigest(),
                              'native_wall_ms': wall})
    result={'suite':'QFabric conditional complete opcode matrix',
            'native_executions':len(cases), 'status':'PASS',
            'cases':cases}
    (OUT/'QFABRIC_CONDITIONAL_MATRIX.json').write_text(json.dumps(result,indent=2)+'\n')
    print('PASS:',len(cases),'native conditional programs, all eight amplitudes checked independently, C37 high-bit register')

if __name__ == '__main__': main()
