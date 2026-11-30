#!/usr/bin/env python3
"""Strict 2-state interpreter for the combinational RTL subset exercised here.
Executes the actual source AST for every binary input, compares independent
semantic spec. It is not an HDL synthesis tool, event simulator or 4-state check."""
from pathlib import Path
import argparse,re,json,hashlib,numpy as np
TOK=re.compile(r"\d+'[bd][01-9]+|[A-Za-z_]\w*|==|&&|\|\||[{}(),;=!^+]")
def parse(path):
    src=re.sub(r'//[^\n]*','',path.read_text())
    header,body=src.split('always_comb',1);header=header.split('(',1)[1].split(');',1)[0]
    ports=[];kind=None
    for v in header.split(','):
        v=v.strip()
        m=re.match(r'(input|output)\s+logic\s+(\w+)$',v)
        if m:kind,name=m.groups()
        else: name=v
        assert kind and re.fullmatch(r'\w+',name),v
        ports.append((kind,name))
    t=TOK.findall(body.split('endmodule',1)[0]);i=0
    def take(s=None):
        nonlocal i
        x=t[i];i+=1
        if s is not None:assert x==s,(x,s,i)
        return x
    def peek():return t[i] if i<len(t) else None
    prec={'||':1,'^':2,'&&':3,'==':4,'+':5}
    def atom():
        v=take()
        if v=='!':return ['not',atom()]
        if v=='(':r=expr();take(')');return r
        if v=='{':
            a=[expr()]
            while peek()==',':take(',');a.append(expr())
            take('}');return ['concat',a]
        if "'" in v:
            w,s=v.split("'");return ['const',int(s[1:],2 if s[0]=='b' else 10),int(w)]
        assert re.fullmatch(r'\w+',v);return ['var',v]
    def expr(p=0):
        a=atom()
        while peek() in prec and prec[peek()]>=p:
            o=take();b=expr(prec[o]+1);a=[o,a,b]
        return a
    def statement():
        v=take()
        if v=='begin':
            res=[]
            while peek()!='end':res.append(statement())
            take('end');return ['block',res]
        if v=='if':
            take('(');c=expr();take(')');a=statement();b=None
            if peek()=='else':take('else');b=statement()
            return ['if',c,a,b]
        name=v;take('=');val=expr();take(';');return ['assign',name,val]
    ast=statement();assert i==len(t),(i,len(t),t[i:])
    return [n for k,n in ports if k=='input'],[n for k,n in ports if k=='output'],ast
def execute(ast,env,mask=True):
    def ev(x):
        k=x[0]
        if k=='const':return np.uint32(x[1])
        if k=='var':return env[x[1]]
        if k=='not':return np.uint32(ev(x[1])==0)
        if k=='concat':
            v=np.uint32(0)
            for e in x[1]:
                w=e[2] if e[0]=='const' else 1
                v=(v<<w)|ev(e)
            return v
        a,b=ev(x[1]),ev(x[2])
        if k=='+':return a+b
        if k=='^':return a^b
        if k=='==':return np.uint32(a==b)
        if k=='&&':return np.uint32((a!=0)&(b!=0))
        if k=='||':return np.uint32((a!=0)|(b!=0))
        raise ValueError(k)
    k=ast[0]
    if k=='block':
        for s in ast[1]:execute(s,env,mask)
    elif k=='assign':
        n=ast[1];env[n]=np.where(mask,ev(ast[2]),env.get(n,np.uint32(0))).astype(np.uint32)
    elif k=='if':
        c=ev(ast[1])!=0
        execute(ast[2],env,mask&c)
        if ast[3]:execute(ast[3],env,mask&~c)
    else:raise ValueError(k)
def dats_spec(E):
    def rails(prefix,kind,names):return np.stack([E[prefix+'_'+kind+'_'+s] for s in names])
    state=['negative','neutral','positive'];witness=['confirmed','incomplete','conflicting','unresolved']
    a,b,ar,br,aw,bw=[rails(p,k,n) for p,k,n in [('a','state',state),('b','state',state),('a','relation',state),('b','relation',state),('a','witness',witness),('b','witness',witness)]]
    ok=np.logical_and.reduce([x.sum(axis=0)==1 for x in (a,b,ar,br,aw,bw)])
    u,v,r,s,w,z=[x.argmax(axis=0) for x in (a,b,ar,br,aw,bw)]
    conflict=ok&(((r==0)&(s==2))|((r==2)&(s==0)))
    valid=ok&~conflict
    out={}
    for i,k in enumerate(state):
        out['out_state_'+k]=ok&(np.maximum(u,v)==i)
        out['out_relation_'+k]=valid&(np.maximum(r,s)==i)
    wp=np.maximum(w,z)
    for i,k in enumerate(witness):
        out['out_witness_'+k]=(valid&(wp==i))|((~ok) if i==3 else conflict if i==2 else False)
    out.update(transition_valid=valid,transition_conflict=conflict,transition_unresolved=~ok)
    return out
def flag_spec(E):
    # Independent truth-table using explicit literal comparisons.
    a=np.stack([E[f'x{i}'] for i in range(3)])
    b=np.stack([E[f'positive{i}'] for i in range(3)])
    v=np.all(a!=b,axis=0)
    return {'violation':v,'flag_after_compute':np.not_equal(E['flag_in'],v),'flag_after_uncompute':E['flag_in']}
def run(path,out,spec):
    ins,outs,ast=parse(path);out.mkdir(parents=True,exist_ok=True);(out/'parsed_ast.json').write_text(json.dumps({'inputs':ins,'outputs':outs,'statement':ast},indent=2))
    c={k:0 for k in outs};count=1<<len(ins)
    with (out/'binary_truth_table.bin').open('wb') as f:
        for start in range(0,count,65536):
            v=np.arange(start,min(start+65536,count),dtype=np.uint32)
            E={n:(v>>i)&1 for i,n in enumerate(ins)};expected=spec(E);actual=dict(E);execute(ast,actual)
            packed=np.zeros(len(v),dtype='<u2')
            for i,k in enumerate(outs):
                assert np.array_equal(actual[k],expected[k]),(path,k,start)
                c[k]+=int(actual[k].sum());packed|=actual[k].astype('<u2')<<i
            f.write(packed.tobytes())
    row={'source_sha256':hashlib.file_digest(path.open('rb'),'sha256').hexdigest(),'binary_input_patterns':count,'output_bits':len(outs),'compared_output_bits':count*len(outs),'output_assertions':c,'method':'parsed source AST, exhaustive binary 2-state evaluation vs independent specification','verdict':'PASS','scope':'not 4-state event simulation, synthesis, timing or physical verification'}
    (out/'receipt.json').write_text(json.dumps(row,indent=2)+'\n');print(json.dumps(row))
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--dats',type=Path,required=True);ap.add_argument('--axiom',type=Path,required=True);ap.add_argument('--out',type=Path,required=True);a=ap.parse_args()
    run(a.dats,a.out/'dats_m1',dats_spec);run(a.axiom,a.out/'axiom_flag',flag_spec)
