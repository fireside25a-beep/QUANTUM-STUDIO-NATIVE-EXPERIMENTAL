#!/usr/bin/env python3
"""Independent ANALYTICAL acceptance tests of compiled ANF64 native quantum executables.
No alternative quantum runtime; this script only assembles text test cases,
reads signed cyclotomic coefficient arrays, validates FNV/headers, and checks
hand-derived identities and measurement events.
"""
import pathlib,subprocess,struct,random,time,hashlib,json
R=pathlib.Path(__file__).resolve().parents[1]/'.'
COMP=R/'build/r4_5/state_compiler.x86_64'
ENGINE=R/'build/r4_5/exact_state.rebuilt.x86_64'
METRICS={'native_valid':0,'native_rejected':0,'opcodes_exercised':[], 'identity_cases':0, 'states_checked':0,'events_checked':0}
USED=set()
OPCODES={'H':1,'S':2,'SDG':3,'CX':4,'X':5,'Y':6,'Z':7,'T':8,'TDG':9,'CZ':10,'SWAP':11,'CCZ':12,'CCX':13,'MEASURE':14,'RESET':15,'IF1X':16,'IF0X':17,'IF1T':18,'IF0T':19,'IF1TDG':20,'IF0TDG':21,'IF1H':22,'IF0H':23,'IF1Z':24,'IF0Z':25}

def fnv(b):
 h=14695981039346656037
 for c in b:h=((h^c)*1099511628211)&((1<<64)-1)
 return h

def invoke(src,valid=True):
 lines=['AXQIR 2 STATE '+str(src[0])+' '+str(src[1])]
 for name,*rest in src[2]:
  lines.append(name+' '+' '.join(map(str,rest)))
  USED.add(name)
 lines.append('END')
 txt=('\n'.join(lines)+'\n').encode()
 p=subprocess.run([str(COMP)],input=txt,capture_output=True,timeout=4)
 if valid:
  assert p.returncode==0, (txt.decode(),p.stderr)
  packet=p.stdout
  h=struct.unpack_from('<8Q',packet)
  assert h[0]==58481571878977 and h[1]==1 and h[2]==src[0] and h[3]==src[1] and h[4]==len(src[2]) and h[5]==len(packet) and h[6]==1 and h[7]==fnv(packet[64:])
  # Confirm compiled native instruction opcodes and operands exactly match text.
  for i,(name,a,b,c) in enumerate(src[2]):assert struct.unpack_from('<4Q',packet,64+i*32)==(OPCODES[name],a,b,c)
  r=subprocess.run([str(ENGINE)],input=packet,capture_output=True,timeout=4)
  assert r.returncode==0,(txt.decode(),r.stderr,r.returncode)
  out=r.stdout
  q=struct.unpack_from('<8Q',out)
  assert q[0]==58481605433409 and q[1]==1 and q[2]==src[0] and q[3]==len(src[2]) and q[5]==2**src[0]
  assert len(out)==64+32*q[5]+64*q[6] and q[7]==fnv(out[64:])
  states=[struct.unpack_from('<4q',out,64+i*32) for i in range(q[5])]
  events=[struct.unpack_from('<8q',out,64+q[5]*32+i*64) for i in range(q[6])]
  METRICS['native_valid']+=1;METRICS['states_checked']+=len(states);METRICS['events_checked']+=len(events)
  return q,states,events,packet,out
 else:
  assert p.returncode==65, (txt.decode(),p.returncode)
  METRICS['native_rejected']+=1

def case(n,ops,expected_index,expected_coeff, h=None,events=None):
 q,states,ev,_,_=invoke((n,1,ops));assert states[expected_index]==expected_coeff,(ops,states)
 assert all(v==0 for i,row in enumerate(states) if i!=expected_index for v in row),(ops,states)
 if h is not None: assert q[4]==h,(ops,q)
 if events is not None:assert ev==events,(ops,ev,events)

case(1,[],0,(1,0,0,0),0)
case(1,[('X',0,0,0)],1,(1,0,0,0),0)
case(1,[('Y',0,0,0)],1,(0,0,1,0),0)
case(1,[('X',0,0,0),('Z',0,0,0)],1,(-1,0,0,0),0)
case(1,[('X',0,0,0),('S',0,0,0),('SDG',0,0,0)],1,(1,0,0,0),0)
case(1,[('X',0,0,0),('T',0,0,0),('TDG',0,0,0)],1,(1,0,0,0),0)
case(1,[('H',0,0,0),('H',0,0,0)],0,(2,0,0,0),2)
case(2,[('X',0,0,0),('SWAP',0,1,0)],2,(1,0,0,0),0)
case(2,[('X',0,0,0),('X',1,0,0),('CZ',0,1,0)],3,(-1,0,0,0),0)
case(3,[('X',0,0,0),('X',1,0,0),('CCX',0,1,2)],7,(1,0,0,0),0)
case(3,[('X',0,0,0),('X',1,0,0),('X',2,0,0),('CCZ',0,1,2)],7,(-1,0,0,0),0)
case(2,[('X',0,0,0),('CX',0,1,0)],3,(1,0,0,0),0)
case(2,[('X',0,0,0),('X',1,0,0),('SWAP',0,1,0)],3,(1,0,0,0),0)
case(1,[('H',0,0,0),('MEASURE',0,0,1),('IF1T',0,0,0)],1,(0,1,0,0),1,[(1,0,0,1,2,0,1,0)])
case(1,[('H',0,0,0),('MEASURE',0,0,0),('IF1T',0,0,0)],0,(1,0,0,0),1,[(1,0,0,0,2,0,1,0)])
case(1,[('H',0,0,0),('MEASURE',0,0,1),('IF1TDG',0,0,0)],1,(0,0,0,-1),1)
case(1,[('H',0,0,0),('MEASURE',0,0,0),('IF0T',0,0,0)],0,(1,0,0,0),1)
case(1,[('H',0,0,0),('MEASURE',0,0,1),('IF0TDG',0,0,0)],1,(1,0,0,0),1)
case(1,[('H',0,0,0),('MEASURE',0,0,1),('IF1H',0,0,0)],0,(1,0,0,0),2) if False else None
# Conditional H produces two nonzero amplitudes; test complete vector.
q,s,e,_,_=invoke((1,1,[('H',0,0,0),('MEASURE',0,0,1),('IF1H',0,0,0)]))
assert s==[(1,0,0,0),(-1,0,0,0)] and q[4]==2
q,s,e,_,_=invoke((1,1,[('H',0,0,0),('MEASURE',0,0,0),('IF0H',0,0,0)]))
assert s==[(1,0,0,0),(1,0,0,0)] and q[4]==2
q,s,e,_,_=invoke((1,1,[('H',0,0,0),('MEASURE',0,0,1),('IF1Z',0,0,0)]))
assert s==[(0,0,0,0),(-1,0,0,0)]
q,s,e,_,_=invoke((1,1,[('H',0,0,0),('MEASURE',0,0,0),('IF0Z',0,0,0)]))
assert s==[(1,0,0,0),(0,0,0,0)]
q,s,e,_,_=invoke((1,1,[('H',0,0,0),('RESET',0,0,1)]))
assert s==[(1,0,0,0),(0,0,0,0)] and e[0][:4]==(1,0,0,1)
q,s,e,_,_=invoke((2,1,[('H',0,0,0),('CX',0,1,0),('MEASURE',0,0,1),('MEASURE',1,0,1)]))
assert s==[(0,0,0,0),(0,0,0,0),(0,0,0,0),(1,0,0,0)] and e[0][4:]==(2,0,1,0) and e[1][4:]==(1,0,1,0)
q,s,e,_,_=invoke((1,1,[('H',0,0,0),('MEASURE',0,0,1),('IF1X',0,0,0),('MEASURE',0,0,0),('IF0X',0,0,0)]))
assert s==[(0,0,0,0),(1,0,0,0)] and len(e)==2
# Invalid measurement branch MUST fail even after independently checksum-validated source emission.
src=(2,1,[('H',0,0,0),('CX',0,1,0),('MEASURE',0,0,1),('MEASURE',1,0,0)])
p=subprocess.run([str(COMP)],input=('AXQIR 2 STATE 2 1\n'+'\n'.join(f'{a} {b} {c} {d}' for a,b,c,d in src[2])+'\nEND\n').encode(),capture_output=True)
assert p.returncode==0
r=subprocess.run([str(ENGINE)],input=p.stdout,capture_output=True)
assert r.returncode==65 and not r.stdout; METRICS['native_rejected']+=1

# Non-Clifford quantum interference: H T H yields Born weights
# P(0)=(2+sqrt(2))/4, P(1)=(2-sqrt(2))/4 exactly.
for branch,B in [(0,1),(1,-1)]:
 q,s,e,_,_=invoke((1,1,[('H',0,0,0),('T',0,0,0),('H',0,0,0),('MEASURE',0,0,branch)]))
 assert q[4]==2 and len(e)==1 and e[0]==(3,0,0,branch,4,0,2,B),(q,e)
 assert s[branch]==(1,B,0,0) and s[1-branch]==(0,0,0,0),(q,s)
# Correlated entangled measurement with independent classical bits and feedback.
q,s,e,_,_=invoke((2,2,[('H',0,0,0),('CX',0,1,0),('MEASURE',0,0,1),('MEASURE',1,1,1),('IF1TDG',1,1,0)]))
assert q[6]==2 and s[3]==(0,0,0,-1) and e[0][3]==e[1][3]==1
# Explicit compile-time malformed sources, incl unsupported operations and aliases.
bad=[('H',2,0,0),('X',0,1,0),('CCZ',0,0,1),('CCX',0,1,1),('CX',0,0,0),('SWAP',0,2,0),('MEASURE',0,1,0),('RESET',0,0,2),('IF1T',0,1,0),('IF0H',0,0,1),('NOOP',0,0,0)]
for b in bad:invoke((2,1,[b]),valid=False)
# Identity circuits: independent exact algebraic identities on 2..8 qubits.
pairs=[('H','H',1),('S','SDG',0),('T','TDG',0),('X','X',0),('Y','Y',0),('Z','Z',0)]
rng=random.Random(0xA710)
for caseid in range(64):
 n=rng.randint(2,8);op=[]; h=0
 for _ in range(rng.randint(2,8)):
  a,b,k=rng.choice(pairs); site=rng.randrange(n)
  op.extend([(a,site,0,0),(b,site,0,0)]);h+=2*k
 if n>=3:
  a,b,c=rng.sample(range(n),3);op.extend([('CCZ',a,b,c),('CCZ',a,b,c)])
 if n>=2:
  a,b=rng.sample(range(n),2);op.extend([('CX',a,b,0),('CX',a,b,0)])
 q,s,e,_,_=invoke((n,1,op))
 assert q[4]==h and s[0]==(1<<(h//2),0,0,0) and all(x==0 for st in s[1:] for x in st),(caseid,q,s[:4])
 METRICS['identity_cases']+=1
# Every opcode now exercised by an accepted packet (IF0X, IF0T already). 
q,s,e,_,_=invoke((1,1,[('IF0X',0,0,0),('IF1X',0,0,0)]))
assert s==[(0,0,0,0),(1,0,0,0)]
q,s,e,_,_=invoke((1,1,[('IF0T',0,0,0),('IF1TDG',0,0,0)]))
assert s[0]==(1,0,0,0)
METRICS['opcodes_exercised']=sorted(USED & set(OPCODES))
METRICS['invalid_names_rejected']=sorted(USED - set(OPCODES))
METRICS['missing_opcodes']=sorted(set(OPCODES)-USED)
assert not METRICS['missing_opcodes'],METRICS['missing_opcodes']
print(json.dumps(METRICS,indent=2))
(R/'QUALIFICATION/STATE_NATIVE_ANALYTICAL_TESTS.json').write_text(json.dumps(METRICS,indent=2)+'\n')
