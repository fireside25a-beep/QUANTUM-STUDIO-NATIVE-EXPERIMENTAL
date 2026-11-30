"""Generate & assemble a native circuit from signed triples, without witnesses.
This is a classical build-time compiler. The emitted ANF64-Q executable
performs the actual exact gates. Non-peelable input is explicitly refused."""
import pathlib,json,sys,subprocess
N=pathlib.Path(__file__).resolve().parents[1];R=pathlib.Path(sys.argv[1]).resolve()
desc=json.loads(pathlib.Path(sys.argv[2]).read_text());out=pathlib.Path(sys.argv[3]);out.mkdir(parents=True,exist_ok=True)
n=desc['width'];blocks=[(tuple(c[:3]),c[3]) for c in desc['blocks']]
if not isinstance(n,int) or not 1<=n<=8 or any(len(set(t))!=3 or not all(isinstance(x,int) and 0<=x<n for x in t) or b not in (0,1) for t,b in blocks):
 sys.exit('REFUSAL: invalid or unsupported exact descriptor')
rem=list(blocks);rev=[]
while rem:
 deg=[sum(i in t for t,b in rem) for i in range(n)]
 found=next(((j,p) for j,(t,b) in enumerate(rem) for p in t if deg[p]==1),None)
 if found is None:sys.exit('REFUSAL: non-peelable parity component')
 j,p=found;t,b=rem.pop(j);rev.append((tuple(x for x in t if x!=p),p,b))
base=(N/'native/parity_0.full.anf').read_text()
start=base.index('label cpu_program');end=base.index('label configured_width',start)
prefix=(N/'native/parity_0.anf').read_text().split('qfabric\n',1)[0]+'qfabric\n'
prog=prefix+''.join(f'qh Q{i}\n' for i in range(n))
for (x,y),p,b in reversed(rev):
 op='qt' if b else 'qtdg'
 prog+=f'qcx Q{x} Q{p}\nqcx Q{y} Q{p}\n{op} Q{p}\n{op} Q{p}\nqcx Q{y} Q{p}\nqcx Q{x} Q{p}\nqh Q{p}\nqtdg Q{p}\nqtdg Q{p}\nqh Q{p}\n'
prog+='jmp finish_cpu\n'
tail=base[end:];tail=tail.replace('label configured_width\ndq 5',f'label configured_width\ndq {n}',1)
full=base[:start]+prog+tail
(out/'generated.anf').write_text(full)
cc=R/'engines/QFabric/AXIOM-QFabric-0.2.1/qfabric/bin/anf-qfabric.x86_64'
z=subprocess.run([cc],input=full.encode(),capture_output=True);assert z.returncode==0,z.stderr
exe=out/'generated.x86_64';exe.write_bytes(z.stdout);exe.chmod(0o755)
(out/'generation.json').write_text(json.dumps(dict(width=n,order=[[*x,p,b] for x,p,b in reversed(rev)],gate_count=n+10*len(blocks)),indent=2)+'\n')
print('Native schedule generated')
