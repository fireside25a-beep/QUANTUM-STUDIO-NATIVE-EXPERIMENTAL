from pathlib import Path
import sys,subprocess,importlib.util,json,hashlib
root,u,cad,cake=Path(sys.argv[1]),Path(sys.argv[2]),sys.argv[3],sys.argv[4]
p=root/'research/AXIOM-Explicit-Clause-Quantum-Research-1.2.0/archived_research/AXIOM-Quantum-SAT-Research-1.0.0/verification/independent_check.py'
sys.dont_write_bytecode=True
s=importlib.util.spec_from_file_location('independent',p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
out=u/'verification/certificates';out.mkdir(exist_ok=True)
rows=[]
for n in (2,80,2048):
 cs=[[1]]+[[-i,i+1] for i in range(1,n)]
 for unsat in (False,True):
  form=cs+([[-n]] if unsat else []);stem=f'chain_{n}_'+('unsat' if unsat else 'sat')
  cnf=out/(stem+'.cnf');proof=out/(stem+'.lrat')
  cnf.write_text(f'p cnf {n} {len(form)}\n'+''.join(' '.join(map(str,c))+' 0\n' for c in form))
  r=subprocess.run([cad,'--lrat=true','--binary=false',str(cnf),str(proof)],capture_output=True,text=True)
  (out/(stem+'.solver.log')).write_text(r.stdout+r.stderr)
  assert r.returncode==(20 if unsat else 10)
  row={'width':n,'clauses':len(form),'unsat':unsat,'solver':'PASS'}
  if unsat:
   row['rup_inferences']=m.rup_lrat(form,proof)
   t=subprocess.run([cake,str(cnf),str(proof)],capture_output=True,text=True);(out/(stem+'.cake.log')).write_text(t.stdout+t.stderr)
   assert 'VERIFIED UNSAT' in t.stdout+t.stderr;row['cake_lpr']='PASS'
  else:
   row['model_variables']=m.check_model(form,r.stdout,n)
   assert all(any(v>0 for v in c) for c in form)
  rows.append(row);print(stem,row)
(out/'results.json').write_text(json.dumps(rows,indent=2)+'\n')
