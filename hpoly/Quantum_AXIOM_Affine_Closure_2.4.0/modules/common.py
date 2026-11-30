"""Shared deterministic serialization and non-deterministic measurement helpers."""
from pathlib import Path
import hashlib,json,statistics,time,subprocess,os,platform,sys
ROOT=Path(__file__).resolve().parents[1]
BIN=ROOT/'bin';INPUT=ROOT/'inputs';E=ROOT/'evidence'
def sha(b):return hashlib.sha256(b).hexdigest()
def canonical(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=True)+'\n').encode()
def write_json(p,x):p.write_bytes(canonical(x))
def pretty(p,x):p.write_text(json.dumps(x,sort_keys=True,indent=2)+'\n')
def quantile(xs,p):
 v=sorted(xs);i=(len(v)-1)*p;j=int(i);return v[j]+(v[min(j+1,len(v)-1)]-v[j])*(i-j)
def stats(samples):
 assert samples
 return dict(n=len(samples),unit='ns',min=min(samples),p05=quantile(samples,.05),p25=quantile(samples,.25),median=statistics.median(samples),mean=statistics.fmean(samples),p75=quantile(samples,.75),p95=quantile(samples,.95),p99=quantile(samples,.99),max=max(samples),sample_stddev=statistics.stdev(samples) if len(samples)>1 else 0)
def timed(args,**kw):
 t=time.perf_counter_ns();p=subprocess.run([str(x) for x in args],capture_output=True,**kw)
 return p,time.perf_counter_ns()-t
def environment():
 info=dict(machine=platform.machine(),kernel=platform.release(),python=platform.python_version(),clock=time.get_clock_info('perf_counter').implementation)
 try:info['cpu_affinity']=sorted(os.sched_getaffinity(0))
 except (AttributeError,OSError):pass
 try:
  info['cpu_model']=next(x.split(':',1)[1].strip() for x in Path('/proc/cpuinfo').read_text().splitlines() if x.startswith('model name'))
 except (OSError,StopIteration):pass
 return info
def run_expect(args,input,ret=0):
 p,t=timed(args,input=input)
 assert p.returncode==ret,(args,p.returncode,p.stderr[:100])
 return p.stdout,t
