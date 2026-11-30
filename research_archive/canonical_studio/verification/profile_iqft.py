from pathlib import Path
import subprocess,time,struct,sys,json,statistics
N=Path(__file__).resolve().parents[1];R=Path(sys.argv[1]).resolve()
B=R/'engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin'
rows=[]
for b in (0,1):
 packet=(N/'evidence/session_00' if b==0 else N/'evidence/session_01')/'iqft.axiqft'
 for method in ('resonance-iqft','resonance-iqft-fft'):
  for trial in range(3):
   a=time.monotonic_ns();p=subprocess.run([B/method],input=(f'IQFT 20 {b*262144}\n'.encode() if method=='resonance-iqft' else packet.read_bytes()),capture_output=True);t=(time.monotonic_ns()-a)/1e9
   assert p.returncode==0 and len(p.stdout)==(120 if method=='resonance-iqft' else 96) and struct.unpack_from('<Q',p.stdout,32 if method=='resonance-iqft' else 72)[0]==b*262144,(method,p.returncode,len(p.stdout))
   rows.append(dict(branch=b,implementation=method,trial=trial,wall_seconds=t,peak=b*262144))
(N/'evidence/iqft_profile.json').write_text(json.dumps(rows,indent=2)+'\n')
print(rows)
