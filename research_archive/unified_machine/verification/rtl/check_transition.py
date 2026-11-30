from pathlib import Path
import sys,importlib.util,numpy as np
sys.dont_write_bytecode=True
R=Path(sys.argv[1]);O=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('rtl',R/'verification/current/rtl/verify_combinational.py')
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
def independent(e):
 fields=['exact_profile','measured_once','width_five','operands_zero','sequence_valid','worker_alive']
 n=sum(e[k] for k in fields)
 error=e['worker_failed']+e['parent_reject']
 p=(n==6)&(error==0)
 return {'permit_transition':p,'publish_ack':p&(e['snapshot_committed']==1),'must_reap':(e['worker_alive']==1)&(error>0),'reject':~p}
m.run(O/'qfm_transition_contract.sv',O/'evidence',independent)
