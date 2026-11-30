"""Build executed, portable Jupyter notebooks from recorded experiments.
Host-side analysis only; native arithmetic remains in the preserved engines."""
import base64, contextlib, io, json, os, pathlib, uuid
ROOT=pathlib.Path(__file__).resolve().parent.parent
os.chdir(ROOT)
BASE='''from pathlib import Path
import csv, json, math, hashlib
ROOT = next(p for p in (Path.cwd(), *Path.cwd().parents)
            if (p / "provenance/original_input_index.csv").is_file())
def read(path):
    return json.loads((ROOT / path).read_text())
def table(path):
    with (ROOT / path).open() as f:
        return list(csv.DictReader(f))
'''
def nb(name, sections):
    scope={};cells=[];count=0
    for kind,source in sections:
        cell={'cell_type':kind,'id':uuid.uuid4().hex[:8],'metadata':{},'source':source.splitlines(True)}
        if kind=='code':
            count+=1;out=io.StringIO()
            with contextlib.redirect_stdout(out):exec(compile(source,name,'exec'),scope)
            cell['execution_count']=count
            cell['outputs']=[{'output_type':'stream','name':'stdout','text':out.getvalue().splitlines(True)}] if out.getvalue() else []
        cells.append(cell)
    obj={'cells':cells,'metadata':{'kernelspec':{'display_name':'Python 3','language':'python','name':'python3'},'language_info':{'name':'python','file_extension':'.py','mimetype':'text/x-python','version':'3'}},'nbformat':4,'nbformat_minor':5}
    (ROOT/'notebooks'/name).write_text(json.dumps(obj,indent=1)+'\n')
    print(name,count,'executed cells')
nb('01_Exact_Alphabet_and_Obstruction.ipynb',[
 ('markdown','# Exact alphabet and one-layer obstruction\n\nThe analytic theorem establishes a continuous upper bound 3/4 and sharp discrete bound $(3+2\\sqrt 2)/8$. This notebook independently reads the exact integer-ring sweep and checks its rational intervals. A finite sweep does not replace the analytic proof.'),
 ('code',BASE+'''base="experiments/current/chain_analysis/evidence"
s=read(base + "/summary.json")
rows=table(base+"/exact_full_alphabet.csv")
den=s["probability_denominator"]
lo=max(int(r["lower_numerator_scaled"]) for r in rows)
hi=max(int(r["upper_numerator_scaled"]) for r in rows)
bound=(3+2*math.sqrt(2))/8
assert len(rows)==16384 and s["original_schedule_count"]==65536
assert lo==s["max_lower_numerator"] and hi==s["max_upper_numerator"]
assert lo/den<=bound<=hi/den
w=next(r for r in rows if [int(r[k]) for k in ("g_unit","g_implication","b_x_mod8","b_y_mod8")]==[2,12,6,2])
assert int(w["lower_numerator_scaled"])==lo
print(f"Distinct cases: {len(rows):,}; original combinations: 65,536")
print(f"Certified interval: [{lo/den:.13f}, {hi/den:.13f}]")
print("Witness: (2, 12, 6, 2)")
print("Witness norm coordinates:", [int(w[f"norm_c{i}"]) for i in range(8)])
'''),
 ('markdown','## Tensor-product consequence\n\nFor disjoint components the circuit and initial state factor. Under one layer the maximum product bound is attained componentwise; adding components gives an exponential obstruction. This does not limit arbitrary depth.'),
 ('code','''for t in (1,2,4,8,16,32,64):
    print(f"components={t:2d}   exact alphabet upper bound={bound**t:.10e}   continuous bound={0.75**t:.10e}")
''')])
nb('02_Native_Qualification_and_Replay.ipynb',[
 ('markdown','# Native qualification and replay\n\nThe native QFabric exact and R3 Q30 lanes use distinct arithmetic. The host notebook checks receipts and re-executes the compiled exact and Q30 programs for the sharp witness. It does not implement a replacement quantum runtime.'),
 ('code',BASE+'''base="experiments/current/native_clause_schedules"
std=read(base+"/results/summary.json")
grid=read(base+"/chain_grid/summary.json")
for s in (std,grid):
    print("Cases:",s["cases"],"QFabric:",s["qfabric_pass"],"Q30:",s["r3_pass"])
    print("Maximum amplitude error:",s["max_abs_error"],"ancilla leak:",s["max_ancilla_leak"],"norm defect:",s["max_norm_defect"])
assert std["qfabric_pass"]+grid["qfabric_pass"]==4249
assert std["r3_pass"]+grid["r3_pass"]==4343
assert std["qfabric_integer_coefficients"]+grid["qfabric_integer_coefficients"]==280256
assert std["r3_data_amplitudes"]+grid["r3_data_amplitudes"]==22588
'''),
 ('code','''import subprocess, struct, platform
assert platform.machine()=="x86_64", "Native replay needs an x86-64 host"
case=ROOT/base/"chain_grid/chain_12_02_06_02"
assert abs(read(str(case.relative_to(ROOT)/"exact_reference.json"))["satisfying_mass"] - (3+2*math.sqrt(2))/8) < 1e-12
elf=case/"circuit.x86_64"
new=subprocess.check_output([str(elf)])
old=(case/"result.qfr").read_bytes()
assert len(new)==len(old)
# Structured header clock telemetry is word 9; mathematical data must agree.
assert new[:72]==old[:72] and new[80:]==old[80:]
print("Native QFabric replay: exact header and state bytes agree (cycle telemetry excluded)")
runner=ROOT/"engines/Quantum_AXIOM/R3_Native_Checkpoint/Quantum-AXIOM/engine/native/dense/bin/native_q_execute"
fresh=subprocess.check_output([str(runner),str(case/"circuit.qvb")]).decode()
arch=(case/"native_q30.log").read_text()
def amplitudes(s): return [l for l in s.splitlines() if l.startswith("QVU_AMP")]
assert amplitudes(fresh)==amplitudes(arch) and amplitudes(fresh)
print("Native R3 replay: all reported integer amplitudes agree.")
print("\\n".join(amplitudes(fresh)))
''')])
nb('03_Independent_Verification.ipynb',[
 ('markdown','# Independent verification\n\nChecked kernel components, SAT witnesses, UNSAT certificates, and combinational RTL. Blocked or missing tool paths remain explicitly unqualified.'),
 ('code',BASE+'''base="verification/current"
logs=list((ROOT/base/"trust_zero").glob("*.log"))
n=0
for p in sorted(logs):
    lines=[l for l in p.read_text().splitlines() if l.startswith("'")]
    assert "sorryAx" not in p.read_text()
    n+=len(lines)
    print(p.stem, len(lines),"audited declarations")
assert n==55
print("Total:",n)
s=read(base+"/native_certificates/evidence/results.json")
assert s["sat"]==31 and s["unsat"]==5 and s["negative_control"]=="PASS"
print("Distinct SAT/UNSAT audit:",s["distinct_formulas"],s["sat"],s["unsat"])
'''),
 ('code','''for name,expected in [("dats_m1",1048576),("axiom_flag",128)]:
    r=read(base+f"/rtl/evidence/{name}/receipt.json")
    assert r["verdict"]=="PASS" and r["binary_input_patterns"]==expected
    print(name,r["binary_input_patterns"],"patterns;",r["compared_output_bits"],"output-bit comparisons")
    print(r["scope"])
print("LeanChecker Paranoid: BLOCKED; incomplete matching library.")
print("Independent Lean export kernels: NOT QUALIFIED.")
print("No physical RTL, synthesis or four-state simulation is claimed.")
''')])
