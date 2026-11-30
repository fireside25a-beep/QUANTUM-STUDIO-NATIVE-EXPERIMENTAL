#!/usr/bin/env python3
"""Independent QFabric opt-in tableau check against frozen original ANF64 binary.

All quantum execution, including the oracle being compared, is in separate
native ANF64 executables. Python only assembles test inputs and compares bytes.
"""
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import tempfile
import time

from verify_qfabric import HERE, PROJECT, COMPILER, RUNTIME, GATES, MEASURE, STATE, TABLEAU, STORAGE, OUT

REFERENCE = PROJECT / 'bin/quantum-tableau-optin'

def run_proc(exe, data=b'', timeout=18):
    return subprocess.run([str(exe)],input=data,capture_output=True,timeout=timeout)

def compile_tableau_source(source):
    src=(RUNTIME+'\n'+source+'\n'+GATES+'\n'+MEASURE+'\n'+STATE+'\n'+TABLEAU+'\n'+STORAGE).encode()
    compiled=run_proc(COMPILER,src)
    assert compiled.returncode==0,(compiled.returncode,compiled.stderr)
    return compiled.stdout

def reference_packet(width, operations):
    records=b''.join(struct.pack('<4Q',*x) for x in operations)
    hashval=14695981039346656037
    for byte in records:hashval=((hashval^byte)*1099511628211)&((1<<64)-1)
    return struct.pack('<8Q',55183137658945,2,width,len(operations),64+len(records),1,hashval,0)+records

def testcase(width, first, second, cb1=1, fresh=False):
    qlast=width-1
    kind1='qmeas' if fresh else 'qmeas'+str(first)
    kind2='qmeas' if fresh else 'qmeas'+str(second)
    body=f'''label cpu_program
rdtsc
imm 3 4294967295
and 0 3
shl 2 32
or 0 2
addr 6 cpu_tsc_start
store 6 0
qfabric
qh Q0
qcx Q0 Q{qlast}
{kind1} C0 Q0
{kind2} C{cb1} Q{qlast}
qif1 C0 qx Q{qlast}
jmp finish_cpu
label configured_width
dq {width}
label configured_profile
dq 1
'''
    native=compile_tableau_source(body)
    with tempfile.TemporaryDirectory() as tmp:
        exe=Path(tmp)/'vqpu'
        exe.write_bytes(native);exe.chmod(0o755)
        begin=time.perf_counter_ns()
        process=run_proc(exe)
        ms=(time.perf_counter_ns()-begin)/1e6
        assert process.returncode==0,(process.returncode,process.stderr)
    b=process.stdout
    assert len(b)==80+8+2*64,len(b)
    header=struct.unpack_from('<10Q',b)
    assert header[:4]==(355110488238,3,width,6),header
    assert header[4]==2 and header[7]==0
    digest=struct.unpack_from('<Q',b,80)[0]
    ev0=struct.unpack_from('<8Q',b,88)
    ev1=struct.unpack_from('<8Q',b,152)
    assert ev0[:3]==(2,0,0) and ev0[4]==2,ev0
    assert ev1[:3]==(3,qlast,cb1) and ev1[4]==1,ev1
    actual0,actual1=ev0[3],ev1[3]
    if not fresh:assert (actual0,actual1)==(first,second)
    assert actual0==actual1, (width,actual0,actual1)
    assert (header[6] & 1)==actual0
    assert ((header[6]>>cb1)&1)==actual1
    assert header[8]==(2 if fresh else 0)
    # The independent original native executor runs the same unitary and
    # selected measurement outcomes; include actual conditional X if needed.
    operations=[(1,0,0,0),(4,0,qlast,0),(8,0,0,actual0),(8,qlast,0,actual1)]
    if actual0:operations.append((5,qlast,0,0))
    packet=reference_packet(width,operations)
    ref=run_proc(REFERENCE,packet)
    assert ref.returncode==0,ref.stderr
    rh=struct.unpack_from('<8Q',ref.stdout)
    assert rh[5]==digest,(hex(rh[5]),hex(digest),width)
    assert (struct.unpack_from('<4Q',ref.stdout,64)[2:]==(actual0,2))
    assert (struct.unpack_from('<4Q',ref.stdout,96)[2:]==(actual1,1))
    return {'n':width,'measured':[actual0,actual1], 'digest_sha256':hashlib.sha256(struct.pack('<Q',digest)).hexdigest(),
            'tableau_digest':f'0x{digest:016x}','peak_events':2,'wall_ms':ms,'rdseed_events':header[8],
            'reference_bytes_equal_events':True,'source_linked_native':hashlib.sha256(native).hexdigest()}


def invalid_case(source):
    native=compile_tableau_source(source)
    with tempfile.TemporaryDirectory() as tmp:
        exe=Path(tmp)/'bad';exe.write_bytes(native);exe.chmod(0o755)
        p=run_proc(exe)
    assert p.returncode==65 and not p.stdout,(p.returncode,p.stderr)


def main():
    suite=[]
    for n in (8,64,128,512,1024,2048):
        suite.append(testcase(n,0,0))
        suite.append(testcase(n,1,1))
    suite.append(testcase(2048,0,0,cb1=63))
    for _ in range(8):suite.append(testcase(2048,0,0,fresh=True))
    invalid_case('''label cpu_program
qfabric
qt Q0
jmp finish_cpu
label configured_width
dq 2048
label configured_profile
dq 1''')
    invalid_case('''label cpu_program
qfabric
qcx Q0 Q2047
jmp finish_cpu
label configured_width
dq 64
label configured_profile
dq 1''')
    result={'passes':len(suite)+2,'comparable_runs':len(suite),'invalid_refusals':2,'runs':suite,
      'original_native_tableau_sha256':hashlib.sha256(REFERENCE.read_bytes()).hexdigest()}
    (OUT/'QFABRIC_TABLEAU_TEST_RESULTS.json').write_text(json.dumps(result,indent=2)+'\n')
    print('PASS:',len(suite),'independent native SHA/digest+measurement comparisons across widths 8..2048 + 2 refusals')
if __name__=='__main__': main()
