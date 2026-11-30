"""Build-time geometry table and native source assembly, no runtime solver."""
import pathlib,sys,subprocess
R=pathlib.Path(sys.argv[1]).resolve();N=pathlib.Path(sys.argv[2]).resolve()
g=[[] for _ in range(2048)]
for p in range(1024):
 x,y=p%32,p//32
 f=lambda x,y,s:2*(32*(y%32)+(x%32))+s
 for q,a in zip([f(x,y,0),f(x,y,1),f(x+1,y,0),f(x+1,y-1,1),f(x+1,y-1,0),f(x,y-1,1)],(1,2,3,1,2,3)):
  if a!=1:g[q].append(p)
assert all(len(t)==2 for t in g)
text=(N/'native/cellular_repair.anf').read_text()+'\nlabel geometry\n'+''.join(f'dq {a+(b<<32)}\n' for a,b in map(sorted,g))+'bss\nlabel inp\nspace 1310881\nlabel out\nspace 1867968\nlabel syndrome\nspace 16\n'
(N/'native/cellular_repair.full.anf').write_text(text)
compiler=R/'engines/QFabric/AXIOM-QFabric-0.2.1/qfabric/bin/anf-qfabric.x86_64'
f=N/'bin/cellular_repair.x86_64'
p=subprocess.run([str(compiler)],input=text.encode(),capture_output=True);assert p.returncode==0,p.stderr
f.write_bytes(p.stdout);f.chmod(0o755)
