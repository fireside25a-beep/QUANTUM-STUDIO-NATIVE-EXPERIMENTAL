"""Host-side notebook authoring and independent evidence analysis."""
import contextlib, io, json, os, pathlib, uuid
U=pathlib.Path(__file__).resolve().parent.parent
os.chdir(U)
BASE='''from pathlib import Path
import json, math, struct, hashlib
U = next(p for p in (Path.cwd(), *Path.cwd().parents)
         if (p / "verification/hybrid_verification.json").is_file())
def read(path): return json.loads((U/path).read_text())
'''
def notebook(name, sections):
    scope={}; cells=[]; count=0
    for kind, source in sections:
        c={'cell_type':kind,'id':uuid.uuid4().hex[:8],'metadata':{},'source':source.splitlines(True)}
        if kind=='code':
            count+=1; out=io.StringIO()
            with contextlib.redirect_stdout(out): exec(compile(source,name,'exec'),scope)
            c.update(execution_count=count,outputs=[{'output_type':'stream','name':'stdout','text':out.getvalue().splitlines(True)}])
        cells.append(c)
    obj={'cells':cells,'metadata':{'kernelspec':{'display_name':'Python 3','language':'python','name':'python3'},'language_info':{'name':'python','file_extension':'.py','mimetype':'text/x-python','version':'3'}},'nbformat':4,'nbformat_minor':5}
    (U/'notebooks'/name).write_text(json.dumps(obj,indent=1)+'\n')
    print(name,count,'executed cells')
notebook('01_Constructive_Theorem.ipynb', [
 ('markdown','# Exact restricted construction\n\nThis notebook checks the integer matrix identity underlying the constructive theorem and the observed native exact-state snapshot. It is not a general SAT solver.'),
 ('code',BASE+'''def mul(a,b):
    return [[sum(a[i][k]*b[k][j] for k in range(2)) for j in range(2)] for i in range(2)]
H=[[1,1],[1,-1]]
S=[[1,0],[0,1j]]
Sd=[[1,0],[0,-1j]]
M=mul(H,mul(Sd,mul(H,mul(S,H))))
assert M==[[0,2-2j],[2+2j,0]], M
assert mul(M,M)==[[8,0],[0,8]]
print("Unnormalized gate matrix:",M)
print("Exact square = 8I; normalized square = I")
'''),
 ('markdown','## Native exact snapshot\n\nThe sharp one-layer witness remains an obstruction to depth one. The measurement of an independent coin affects which half of the 32-state snapshot is occupied, not the satisfying mass.'),
 ('code','''raw=(U/"evidence/complete_hybrid_00.qfm").read_bytes()
h=struct.unpack_from("<10Q",raw)
assert h[:6]==(355110488238,4,2048,57695,4616,7)
ev=list(struct.iter_unpack("<8q",raw[1112:]))
coin=ev[0][3]
a=list(struct.iter_unpack("<4q",raw[80:1104]))
def norm(q):
    x,y,z,w=q
    return x*x+y*y+z*z+w*w, x*y+y*z+z*w-w*x
assert [sum(norm(q)[k] for q in a) for k in (0,1)]==[64,0]
assert norm(a[coin*16+3])==(24,16)
print("Exact norm ratio:",(24+16*math.sqrt(2))/64)
assert all(x[1]==i and x[3]==1 and x[4]==1 for i,x in enumerate(ev[8:2056]))
assert all(x[1]==i and x[3]==0 and x[4]==1 for i,x in enumerate(ev[2056:4104]))
print("Forward and inverse: 2048 deterministic readouts each")
''')])
notebook('02_Wide_Native_Qualification.ipynb',[
 ('markdown','# Native machine qualification\n\nThe archived runs are independent observations of a native program. Their measurement choices need not reproduce; deterministic obligations must reproduce.'),
 ('code',BASE+'''s=read("verification/hybrid_verification.json")
assert s["status"]=="PASS" and len(s["runs"])==32
assert s["commands"]==98752 and s["exact_coords"]==4096
for width in sorted({r["width"] for r in s["runs"]}):
    runs=[r for r in s["runs"] if r["width"]==width]
    assert all(all(v=="PASS" for v in r["proof_obligations"].values()) for r in runs)
    print(width,"logical positions:",len(runs),"runs",sum(r["commands"] for r in runs),"acks")
t=read("verification/spin_integration.json")
assert len(t["runs"])==6 and len(t["negative_controls"])==3
for r in t["runs"]:
    assert r["spin_samples"]==512 and r["rdseed_uses"]==517
    print(r["run"],r["commands"],r["events"],"spin ones:",r["spin_ones"])
'''),
 ('markdown','## Fresh native replay\n\nThe following cell executes the native ELF on the original SpinLiquid input. It tests forward and inverse readouts regardless of fresh entropy.'),
 ('code','''import subprocess, platform
assert platform.machine()=="x86_64"
packet=(U/"machine/inputs/spin_2048.axqs").read_bytes()
exe=U/"machine/bin/unified_complete_2048/quantum_axiom_hybrid.x86_64"
raw=subprocess.check_output([str(exe)],input=packet)
h=struct.unpack_from("<10Q",raw)
assert h[:6]==(355110488238,4,2048,57695,4616,7) and h[8]==517
ev=list(struct.iter_unpack("<8q",raw[1112:]))
assert [(r[1],r[3],r[4]) for r in ev[8:2056]]==[(i,1,1) for i in range(2048)]
assert [(r[1],r[3],r[4]) for r in ev[2056:4104]]==[(i,0,1) for i in range(2048)]
assert len(ev[4104:])==512
print("Fresh native replay: PASS; observed seed",ev[0][3],"GHZ",ev[4][3],"spin ones",sum(r[3] for r in ev[4104:]))
''')])
notebook('03_Connected_Services_and_Proofs.ipynb',[
 ('markdown','# Connected services and independent proof obligations\n\nBoth measurement-driven branches are checked. The ancillary plaquette profile is distinct from the primary packed tableau.'),
 ('code',BASE+'''services=read("evidence/connected/service_verification.json")
assert {r["ghz_tap"] for r in services}=={0,1}
for r in services:
    assert r["independent_pauli_symplectic_check"]=="PASS"
    assert r["plaquette_width"]==3072 and r["plaquette_gate_records"]==38913
    assert r["verified_glyph_pixels"]==1384448
    print("Tap",r["ghz_tap"],"phase",r["phase_y"],"fraction",r["numerator"],"/",r["denominator"],"changed plaquettes",r["flipped_plaquettes"],"Vine",r["Vine_inspection"])
'''),
 ('code','''rtl=read("verification/rtl/evidence/receipt.json")
assert rtl["binary_input_patterns"]==512 and rtl["verdict"]=="PASS"
audit=(U/"verification/formal/audit.log").read_text()
assert "sorryAx" not in audit
decl=[l for l in audit.splitlines() if l.startswith("'")]
assert len(decl)==10
print("Lean trust-zero declarations:",len(decl))
print("RTL evaluated binary patterns:",rtl["binary_input_patterns"])
print("Certificate receipt:",read("verification/certificates/results.json"))
'''),
 ('markdown','The certified SAT and UNSAT examples validate the restricted chain construction. Neither the native qualification nor these certificates decide the general complexity-theoretic conjecture.')])
