#!/usr/bin/env python3
"""Independent native-output qualification. Python is ONLY a test/oracle tool.

The executable algorithms remain entirely ANF64-native; the oracle computes
three-qubit amplitudes separately and compares every complex amplitude.
"""
import cmath
import hashlib
import json
import math
import os
from pathlib import Path
import struct
import subprocess
import tempfile
import time

HERE = Path(__file__).resolve().parent.parent
PROJECT = HERE.parent / 'Quantum-AXIOM-0.4'
COMPILER = HERE / 'build/anf_qfabric_compiler.x86_64'
RUNTIME = (HERE / 'native/qfabric_runtime.anf').read_text()
GATES = (HERE / 'native/exact_gates_qfabric.anf').read_text()
MEASURE = (HERE / 'native/exact_measurement_qfabric.anf').read_text()
STATE = (PROJECT / 'native/apps/state/storage.anf').read_text()
STORAGE = (HERE / 'native/qfabric_storage.anf').read_text()
TABLEAU = (HERE / 'native/tableau_adapted.anf').read_text()
TELEPORT = (HERE / 'native/teleport_qisa.anf').read_text()
OUT = HERE / 'evidence'
OUT.mkdir(exist_ok=True)
MAGIC = 355110488238


def proc(args, data=None, timeout=12):
    return subprocess.run(args, input=data, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, timeout=timeout)


def compile_anf(source):
    if 'label configured_width' not in source:
        source += '\nlabel configured_width\ndq 3\n'
    if 'label configured_profile' not in source:
        source += '\nlabel configured_profile\ndq 0\n'
    return proc([str(COMPILER)], (RUNTIME + '\n' + source + '\n' + GATES +
                 '\n' + MEASURE + '\n' + STATE + '\n' + TABLEAU + '\n' + STORAGE).encode())


def run_exe(b):
    with tempfile.TemporaryDirectory() as d:
        fn = Path(d) / 'qfabric.elf'
        fn.write_bytes(b)
        fn.chmod(0o755)
        started = time.perf_counter_ns()
        p = proc([str(fn)])
        elapsed = (time.perf_counter_ns() - started) / 1e6
        return p, elapsed


def decode(raw):
    assert len(raw) >= 80
    words = struct.unpack_from('<10Q', raw)
    magic, version, n, gates, events, hcount, classical, nstates, hw_entropy, tsc = words
    assert (magic, version, n, nstates) == (MAGIC, 2, 3, 8)
    assert len(raw) == 80 + nstates * 32 + events * 64
    w = cmath.exp(1j * math.pi / 4)
    divisor = math.sqrt(2) ** hcount
    amps = []
    coeffs = []
    for i in range(nstates):
        tup = struct.unpack_from('<4q', raw, 80 + 32*i)
        coeffs.append(tup)
        amps.append(sum(tup[j] * (w**j) for j in range(4)) / divisor)
    ebase = 80 + nstates*32
    evs = [struct.unpack_from('<8q', raw, ebase + 64*i) for i in range(events)]
    return dict(header=words, coeffs=coeffs, amps=amps, events=evs)


def independent_teleport(m0, m1):
    # Independent complex-array implementation, not a call to AXIOM.
    a = [0j]*8
    a[0] = 1
    inv = 1/math.sqrt(2)
    def H(q):
        mask = 1<<q
        for i in range(8):
            if not i & mask:
                u, v = a[i], a[i | mask]
                a[i], a[i | mask] = (u+v)*inv, (u-v)*inv
    def X(q):
        mask = 1<<q
        for i in range(8):
            if not i & mask:
                a[i], a[i | mask] = a[i | mask], a[i]
    def CX(c,t):
        for i in range(8):
            if (i >> c)&1 and not (i >> t)&1:
                j=i ^ (1<<t)
                a[i],a[j]=a[j],a[i]
    def Z(q):
        for i in range(8):
            if (i>>q)&1:a[i] = -a[i]
    def M(q,val):
        for i in range(8):
            if (i>>q)&1 != val: a[i] = 0j
    H(0)
    for i in range(8):
        if i & 1:a[i] *= cmath.exp(1j*math.pi/4)
    H(1); CX(1,2); CX(0,1); H(0); M(0,m0); M(1,m1)
    if m1:X(2)
    if m0:Z(2)
    return a


def validate_teleport(out, m0, m1, entropy):
    d = decode(out)
    assert d['header'][3] == 11
    assert d['header'][4] == 2
    assert d['header'][5] == 3
    assert d['header'][6] == m0+2*m1
    assert d['header'][8] == entropy
    assert d['header'][9] > 0
    assert [(e[1],e[2],e[3]) for e in d['events']] == [(0,0,m0),(1,1,m1)]
    assert [(e[4],e[5],e[6],e[7]) for e in d['events']] == [(8,0,4,0),(4,0,2,0)]
    ref=independent_teleport(m0,m1)
    diffs = [abs(v-r) for v,r in zip(d['amps'],ref)]
    assert max(diffs) < 1e-12, diffs
    assert abs(sum(abs(v)**2 for v in d['amps'])-0.25) < 1e-12
    return dict(outcome=[m0,m1], max_abs_error=max(diffs),
                output_sha256=hashlib.sha256(out).hexdigest(),
                cycles=d['header'][9])


def assert_refused(source, stage):
    c=compile_anf(source)
    if stage == 'compiler':
        assert c.returncode != 0 and not c.stdout, (c.returncode, c.stderr)
        return c.returncode
    assert c.returncode == 0, c.stderr
    p,_=run_exe(c.stdout)
    assert p.returncode == 65 and not p.stdout, (p.returncode, p.stderr)
    return p.returncode


def main():
    records = {'project':'AXIOM QFabric 0.1.0','tests':{},'failures':[]}
    original_compiler= (PROJECT/'engine/native/selfhost/anf_stage3.x86_64').read_bytes()
    orig_hash=hashlib.sha256(original_compiler).hexdigest()
    # Fresh 3 generation bootstrap: only first generation trusts G11.
    source = (HERE/'native/anf_qfabric_compiler.anf').read_bytes()
    generations=[]
    current = PROJECT/'engine/native/selfhost/anf_stage3.x86_64'
    with tempfile.TemporaryDirectory() as d:
        for i in range(4):
            p=proc([str(current)], source)
            assert p.returncode == 0 and p.stdout, p.stderr
            exe=Path(d)/f'compiler_gen{i}.elf'
            exe.write_bytes(p.stdout);exe.chmod(0o755)
            generations.append(hashlib.sha256(p.stdout).hexdigest())
            current=exe
    assert len(set(generations)) == 1, generations
    assert hashlib.sha256((PROJECT/'engine/native/selfhost/anf_stage3.x86_64').read_bytes()).hexdigest() == orig_hash
    records['tests']['compiler_bootstrap']={'passes':4,'sha256':generations[0],'identical':True}

    # 4 actual full native ELF programs with exact born-selected branches.
    branch_results=[]
    for m0 in (0,1):
        for m1 in (0,1):
            text=(TELEPORT.replace('qmeas0 C0 Q0',f'qmeas{m0} C0 Q0')
                           .replace('qmeas1 C1 Q1',f'qmeas{m1} C1 Q1'))
            c=compile_anf(text)
            assert c.returncode == 0, c.stderr
            (OUT/f'teleport_branch_{m0}{m1}.elf').write_bytes(c.stdout)
            (OUT/f'teleport_branch_{m0}{m1}.elf').chmod(0o755)
            p,ms=run_exe(c.stdout)
            assert p.returncode==0, p.stderr
            row=validate_teleport(p.stdout,m0,m1,0)
            row['wall_ms']=ms
            branch_results.append(row)
            (OUT/f'teleport_branch_{m0}{m1}.qfr').write_bytes(p.stdout)
    records['tests']['selected_branches']={'passes':4,'cases':branch_results}

    # Sampled hardware RDSEED measurements (no deterministic selection).
    entropy_source = (TELEPORT.replace('qmeas0 C0 Q0','qmeas C0 Q0')
                              .replace('qmeas1 C1 Q1','qmeas C1 Q1'))
    c=compile_anf(entropy_source)
    assert c.returncode == 0, c.stderr
    (OUT/'teleport_rdseed.elf').write_bytes(c.stdout)
    (OUT/'teleport_rdseed.elf').chmod(0o755)
    entropy_cases=[]
    for i in range(12):
        p,ms=run_exe(c.stdout)
        assert p.returncode==0, (p.returncode,p.stderr)
        h=struct.unpack_from('<10Q',p.stdout)
        m0=h[6] & 1
        m1=(h[6]>>1)&1
        row=validate_teleport(p.stdout,m0,m1,2)
        row['wall_ms']=ms
        entropy_cases.append(row)
        (OUT/f'rdseed_{i:02}.qfr').write_bytes(p.stdout)
    records['tests']['rdseed']={'passes':12, 'observed_outcomes':sorted(set(tuple(x['outcome']) for x in entropy_cases)),
                                'cases':entropy_cases}

    # Direct native CCZ+Tdagger operation, no hidden-shortcut packet.
    special = '''label cpu_program
qfabric
qh Q0
qh Q1
qh Q2
qt Q0
qccz Q0 Q1 Q2
qtdg Q0
jmp finish_cpu'''
    c=compile_anf(special)
    assert c.returncode==0,c.stderr
    p,ms=run_exe(c.stdout)
    assert p.returncode==0,p.stderr
    d=decode(p.stdout)
    assert d['header'][3]==7 and d['header'][4]==0 and d['header'][5]==3
    ideal=[(-1 if i==7 else 1)/math.sqrt(8) for i in range(8)]
    diff=max(abs(z-x) for z,x in zip(d['amps'],ideal))
    assert diff<1e-12,diff
    records['tests']['native_nonclifford_triple']={'passes':1,'max_abs_error':diff,'wall_ms':ms}
    (OUT/'ccz_t_tdg.qfr').write_bytes(p.stdout)
    (OUT/'ccz_t_tdg.elf').write_bytes(c.stdout)

    # Exact conditional non-Clifford feedforward: a measured C0 controls T.
    conditional_cases=[]
    for outcome in (0,1):
        prog=f'''label cpu_program
qfabric
qh Q0
qh Q1
qmeas{outcome} C0 Q0
qif1 C0 qt Q1
jmp finish_cpu'''
        compiled=compile_anf(prog)
        assert compiled.returncode==0, compiled.stderr
        native,ms=run_exe(compiled.stdout)
        assert native.returncode==0,native.stderr
        dd=decode(native.stdout)
        assert dd['header'][6]==outcome and dd['header'][4]==1
        phase=cmath.exp(1j*math.pi/4) if outcome else 1
        expected=[0j]*8
        expected[outcome]=0.5
        expected[outcome+2]=phase*0.5
        err=max(abs(a-b) for a,b in zip(dd['amps'],expected))
        assert err<1e-12,err
        conditional_cases.append({'measured_bit':outcome,'max_abs_error':err,'wall_ms':ms})
        (OUT/f'conditional_t_{outcome}.qfr').write_bytes(native.stdout)
    records['tests']['conditional_nonclifford']={'passes':2,'cases':conditional_cases}

    # Changed native QISA source must actually change execution semantics.
    modified=TELEPORT.replace('qif1 C0 qz Q2','qif0 C0 qz Q2')
    cm=compile_anf(modified)
    assert cm.returncode==0,cm.stderr
    p,_=run_exe(cm.stdout)
    assert p.returncode==0,p.stderr
    assert p.stdout!= (OUT/'teleport_branch_01.qfr').read_bytes()
    records['tests']['source_mutation_changes_execution']={'passes':1}

    # Runtime size is supplied by the compiled program, not hardcoded to 3.
    n8='''label cpu_program
qfabric
qx Q5
qx Q6
qh Q7
qt Q7
qccz Q5 Q6 Q7
qtdg Q7
jmp finish_cpu
label configured_width
dq 8'''
    c=compile_anf(n8)
    assert c.returncode==0,c.stderr
    p,ms=run_exe(c.stdout)
    assert p.returncode==0,p.stderr
    header=struct.unpack_from('<10Q',p.stdout)
    assert header[2]==8 and header[7]==256 and header[5]==1
    amps=[]
    for i in range(256):
        c0,c1,c2,c3=struct.unpack_from('<4q',p.stdout,80+32*i)
        amps.append(sum(cj*cmath.exp(1j*math.pi/4*j) for j,cj in enumerate((c0,c1,c2,c3))) / math.sqrt(2))
    ideal=[0j]*256
    ideal[96]=1/math.sqrt(2)
    ideal[224]=-1/math.sqrt(2)
    err=max(abs(a-b) for a,b in zip(amps,ideal))
    assert err<1e-12,err
    records['tests']['width8_ccz_q7']={'passes':1,'max_abs_error':err,'wall_ms':ms}
    (OUT/'width8_ccz_q7.qfr').write_bytes(p.stdout)
    (OUT/'width8_ccz_q7.elf').write_bytes(c.stdout)

    # Compiler refuses invalid quantum operand names; runtime rejects aliases.
    negative=[
      ('qreg_overflow', 'qh Q2048', 'compiler'),
      ('creg_overflow', 'qmeas0 C64 Q0', 'compiler'),
      ('qreg_nonnumeric', 'qh Qx', 'compiler'),
      ('unknown_gate', 'qfabric_nonexistent Q0', 'compiler'),
      ('read_before_measure', 'qif1 C0 qx Q1', 'compiler'),
      ('read_before_measure_t', 'qif0 C63 qt Q1', 'compiler'),
      ('qreg_runtime_not_backed', 'qh Q2047', 'runtime'),
      ('alias_control_target', 'qcx Q1 Q1', 'runtime'),
      ('alias_ccz', 'qccz Q0 Q1 Q1', 'runtime'),
      ('missing_hardware_branch', 'qmeas1 C0 Q0', 'runtime'),
    ]
    neg_results=[]
    for name,step,stage in negative:
        if name=='missing_hardware_branch':
            # |0> cannot select measurement one.
            bad=f'label cpu_program\nqfabric\n{step}\njmp finish_cpu'
        else:
            bad=f'label cpu_program\nqfabric\n{step}\njmp finish_cpu'
        rc=assert_refused(bad,stage)
        neg_results.append({'case':name,'stage':stage,'exit':rc})
    records['tests']['fail_closed']={'passes':len(negative),'cases':neg_results}
    # Special invalid qmeas fresh on unequal Born weights: the native
    # selected projection remains available, but entropy mode refuses.
    unequal='''label cpu_program
qfabric
qh Q0
qt Q0
qh Q0
qmeas C0 Q0
jmp finish_cpu'''
    # q0 of H T H has nonuniform probabilities, must refuse until exact sampler.
    assert_refused(unequal,'runtime')
    records['tests']['unequal_fresh_born_refusal']={'passes':1}

    records['source_identity']={
      'baseline_compiler_sha256':orig_hash,
      'original_gate_source_sha256':hashlib.sha256(GATES.encode()).hexdigest(),
      'original_measurement_source_sha256':hashlib.sha256(MEASURE.encode()).hexdigest(),
      'new_compiler_sha256':generations[0],
    }
    (OUT/'QFABRIC_NATIVE_TEST_RESULTS.json').write_text(json.dumps(records,indent=2)+'\n')
    print('PASS:',sum(v.get('passes',0) for v in records['tests'].values()),
          'native/oracle/compiler tests including four selected branches, RDSEED and negative cases')
    print('PASS: original exact-state implementation reused, signed baseline not edited')

if __name__=='__main__':
    main()
