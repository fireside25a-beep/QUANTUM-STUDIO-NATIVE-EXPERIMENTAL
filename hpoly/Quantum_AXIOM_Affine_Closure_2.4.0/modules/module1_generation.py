"""Module 1: unchanged native generators, exact bytes and paired measurements."""
from common import *
import csv,argparse
def main(trials=101,warmup=5):
 inp=(INPUT/'benchmark_2047.axaf').read_bytes()
 reference=(INPUT/'benchmark_reference.axqs').read_bytes()
 exe=[BIN/'affine_baseline.x86_64',BIN/'affine_optimized.x86_64']
 for _ in range(warmup):
  for x in exe:
   out,t=run_expect([x],inp);assert out==reference
 rows=[];samples=[[],[]]
 for i in range(trials):
  # Alternate order deterministically; no filtering of trials.
  results={}
  for k in (i%2,1-i%2):
   result,t=run_expect([exe[k]],inp);assert result==reference
   results[k]=t;samples[k].append(t)
  rows.append((i, i%2, results[0],results[1]))
 m=E/'module1';m.mkdir(parents=True,exist_ok=True)
 (m/'generated.axqs').write_bytes(reference)
 outcome=dict(input_sha256=sha(inp),baseline_sha256=sha(exe[0].read_bytes()),optimized_sha256=sha(exe[1].read_bytes()),reference_packet_sha256=sha(reference),packet_bytes=len(reference),verified_runs_per_variant=trials,warmup_per_variant=warmup,all_outputs_byte_identical=True)
 write_json(m/'deterministic_result.json',outcome)
 with (m/'timing_samples.csv').open('w',newline='') as f:
  w=csv.writer(f);w.writerow(['trial','first_variant_index','baseline_ns','optimized_ns']);w.writerows(rows)
 s=dict(baseline=stats(samples[0]),optimized=stats(samples[1]),median_ratio=statistics.median(samples[0])/statistics.median(samples[1]),environment=environment(),method='wall clock around subprocess incl startup, input, output; interleaved, no exclusions')
 pretty(m/'timing_summary.json',s)
 print(json.dumps(dict(outcome=outcome,timings=s),indent=2),flush=True)
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--trials',type=int,default=101);p.add_argument('--warmup',type=int,default=5);a=p.parse_args();assert a.trials>=2 and a.warmup>=0;main(a.trials,a.warmup)
