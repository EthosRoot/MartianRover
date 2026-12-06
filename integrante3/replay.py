"""Replay a ground STRIPS plan against the supplied typed PDDL files."""
import re,sys
from pathlib import Path
def parse(src):
    stack=[[]]
    for tok in re.findall(r'\(|\)|[^\s()]+',re.sub(r';[^\n]*','',src.lower())):
        if tok=='(': stack.append([])
        elif tok==')':
            item=stack.pop()
            stack[-1].append(item)
        else: stack[-1].append(tok)
    assert len(stack)==1
    return stack[0]
def typed(items):
    result={}; pending=[]
    it=iter(items)
    for x in it:
        if x=='-':
            t=next(it);result.update(dict.fromkeys(pending,t));pending=[]
        else: pending.append(x)
    result.update(dict.fromkeys(pending,'object'))
    return result
def conj(x):return x[1:] if x[0]=='and' else [x]
def check(domain,problem,plan):
    D=parse(Path(domain).read_text())[0];P=parse(Path(problem).read_text())[0]
    ops={x[1]:x for x in D if x[0]==':action'}
    block={x[0]:x[1:] for x in P[1:]}
    types=typed(block[':objects']);state=set(map(tuple,block[':init']))
    goals=set(map(tuple,conj(block[':goal'][0])))
    steps=parse(Path(plan).read_text())
    for i,(name,*args) in enumerate(steps,1):
        a=ops[name];params=typed(a[a.index(':parameters')+1]);assert len(args)==len(params)
        sub=dict(zip(params,args));assert all(types[sub[p]]==t for p,t in params.items())
        def ground(x):return tuple(sub.get(t,t) for t in x)
        pre=set(map(ground,conj(a[a.index(':precondition')+1])))
        assert pre<=state,(i,name,pre-state)
        effects=conj(a[a.index(':effect')+1])
        state-=set(ground(e[1]) for e in effects if e[0]=='not')
        state|=set(ground(e) for e in effects if e[0]!='not')
    assert goals<=state,goals-state
    print(f'{Path(plan).name}: {len(steps)} acciones aplicables; {len(goals)}/{len(goals)} metas finales.')
    print('Posicion y bateria:',sorted(t for t in state if t[0] in ('at','battery_installed')))
if __name__=='__main__':check(*sys.argv[1:])
