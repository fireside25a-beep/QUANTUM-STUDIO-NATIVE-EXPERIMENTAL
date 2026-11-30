#!/usr/bin/env python3
"""HyperTP deterministic seed compiler. Build-time only; guest runtime is freestanding native instructions."""
import argparse, json, re
from pathlib import Path

OPS={'FRAME':1,'CONST':1,'ADD':2,'XOR':2,'SUB':2,'EQ':2,'TRANSFER':3}
WORD = re.compile(r'^[A-Z][A-Z0-9_]{0,15}$')

class Reject(ValueError): pass

def need(ok, reason="invalid HyperTP declaration"):
    if not ok: raise Reject(reason)

def parse(path):
    statements=[]; cells=[]; ids={}; regions={}; caps=set(); frame_limit=0; outputs=[]
    for lineno,line in enumerate(Path(path).read_text().splitlines(),1):
        line=line.partition('#')[0].strip()
        if not line: continue
        w=line.split(); statements.append((lineno,w))
        try:
            if w==['HYPERTP','1']: continue
            elif w[0]=='AUTH' and len(w)>1 and not caps:
                caps=set(w[1:]); need(caps=={'DISPLAY','TRANSFER'})
            elif w[:2]==['BOUND','FRAMES'] and len(w)==3 and not frame_limit:
                frame_limit=int(w[2]); need(1<=frame_limit<=256)
            elif w[0]=='REGION' and len(w)==3:
                need(len(regions)<2 and WORD.fullmatch(w[1]) and w[1] not in regions)
                owner=int(w[2]); need(owner==1); regions[w[1]]=owner
            elif w[0]=='CELL' and len(w)>=4:
                n,op=w[1],w[2]
                need(len(cells)<8 and WORD.fullmatch(n) and n not in ids and op in OPS)
                need(len(w)==3+OPS[op])
                if op in ('FRAME','CONST'):
                    imm=int(w[3]); need(0<=imm<=255)
                elif op=='TRANSFER':
                    need(w[3] in ids and w[4] in regions and w[5] in regions and w[4]!=w[5])
                else: need(w[3] in ids and w[4] in ids)
                ids[n]=len(cells); cells.append({'name':n,'op':op,'args':w[3:]})
            elif w[0]=='OUTPUT' and len(w)==2:
                need(w[1] in ids and not outputs); outputs.append(w[1])
            else: raise Reject('unknown declaration')
        except (AssertionError,ValueError,IndexError) as e: raise Reject(f'{path}:{lineno}: rejected {w}: {e}') from e
    if not (caps=={'DISPLAY','TRANSFER'} and frame_limit and len(regions)==2 and len(cells)==8 and len(outputs)==1):
        raise Reject('missing required complete bounded profile')
    if sum(c['op']=='TRANSFER' for c in cells)!=1: raise Reject('require exactly one transfer')
    if cells[-1]['name']!=outputs[0]: raise Reject('output must be last cell')
    return {'cells':cells,'ids':ids,'regions':regions,'caps':sorted(caps),'frames':frame_limit,'output':outputs[0]}

def asm(m):
    out=[]
    for i,c in enumerate(m['cells']):
        op,a=c['op'],c['args']; dest=2*i
        out += [f'    /* {i}: HyperTP {c["name"]} = {op} {" ".join(a)} */']
        if op=='FRAME': out += ['    movw frame,%ax',f'    addw ${int(a[0])},%ax']
        elif op=='CONST': out += [f'    movw ${int(a[0])},%ax']
        elif op in ('ADD','XOR','SUB','EQ'):
            o1,o2=2*m['ids'][a[0]],2*m['ids'][a[1]]
            out += [f'    movw node_values+{o1},%ax',f'    movw node_values+{o2},%bx']
            if op=='ADD':out+=['    addw %bx,%ax']
            if op=='SUB':out+=['    subw %bx,%ax']
            if op=='XOR':out+=['    xorw %bx,%ax']
            if op=='EQ':out+=['    cmpw %bx,%ax','    sete %al','    xorw %bx,%bx','    movb %bl,%ah']
        elif op=='TRANSFER':
            src=2*m['ids'][a[0]]
            out += [f'    movw node_values+{src},%ax', '    movw %ax,region_src_value',
                    '    movw %ax,transfer_input', '    call transfer_cell']
        out += [f'    movw %ax,node_values+{dest}']
    return '\n'.join(out)+'\n'

def replay(m):
    vals=[]; traces=[]; epoch=1; src_generation=dst_generation=1; nonce=0
    for frame in range(m['frames']):
        vals=[]
        for c in m['cells']:
            op,a=c['op'],c['args']; v=None
            if op=='FRAME':v=(frame+int(a[0]))&65535
            elif op=='CONST':v=int(a[0])
            elif op=='TRANSFER':
                need(nonce < frame+1 and src_generation and dst_generation)
                v=vals[m['ids'][a[0]]]
                src_generation+=1;dst_generation+=1;epoch+=1;nonce=frame+1
            else:
                x,y=vals[m['ids'][a[0]]],vals[m['ids'][a[1]]]
                v={'XOR':lambda:x^y,'ADD':lambda:(x+y)&65535,'SUB':lambda:(x-y)&65535,'EQ':lambda:int(x==y)}[op]()
            vals.append(v)
        traces.append({'frame':frame,'values':vals,'result':vals[-1], 'epoch':epoch,'nonce':nonce,'source_generation':src_generation,'target_generation':dst_generation})
    return traces

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('input');p.add_argument('output');a=p.parse_args()
    m=parse(a.input);out=Path(a.output);out.mkdir(parents=True,exist_ok=True)
    (out/'program_cells.inc').write_text(asm(m))
    (out/'model.json').write_text(json.dumps({k:v for k,v in m.items() if k!='ids'},indent=2))
    (out/'trace.json').write_text(json.dumps(replay(m),indent=2))
    print('HYPERTP_SEED_COMPILE_PASS:',len(m['cells']),'cells',m['frames'],'frames',len(replay(m)),'replays')
