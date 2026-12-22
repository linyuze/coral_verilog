"""Read Yosys JSON module by module and retain direct, directed bit connections."""
from collections import defaultdict, Counter
import json
from pathlib import Path

def modules():
    buf=[]
    with open('work/tree/net.json') as f:
        for line in f:
            if line.startswith('    "'):
                buf=[line]
            elif buf:
                buf.append(line)
                if line.startswith('    }'):
                    yield next(iter(json.loads('{'+''.join(buf).rstrip().rstrip(',')+'}').items()))
                    buf=[]

names={Path(p).stem for p in Path('chip.f').read_text().splitlines()}
design={}
for mod,m in modules():
    name=m['attributes'].get('hdlname',mod)
    assert name in names,name
    ports=m['ports']
    info={}
    for d in ['input','output']:
        info[d]=sum(len(p['bits']) for p in ports.values() if p['direction']==d)
    info.update(name=name,count=len(ports))
    inst={}
    nets=defaultdict(list)
    for i,c in m['cells'].items():
        typ=c['type']
        if typ.startswith('$') and not typ.startswith('$paramod'):continue
        inst[i]=typ
        for p,bits in c['connections'].items():
            direction=c['port_directions'][p]
            assert direction in ['input','output']
            for bit in set(bits):
                if isinstance(bit,int):nets[bit].append((i,p,direction))
    links=defaultdict(Counter)
    ports_used=defaultdict(lambda: [set(),set()])
    for bit,ends in nets.items():
        src=[(i,p) for i,p,d in ends if d=='output']
        dst=[(i,p) for i,p,d in ends if d=='input']
        used=set()
        for a,u in src:
            for b,v in dst:
                if a==b:continue
                ports_used[a,b][0].add(u)
                ports_used[a,b][1].add(v)
                if (a,b) in used:continue
                links[a,b][u+' → '+v]+=1
                used.add((a,b))
    info.update(inst=inst,links=[[a,b,sum(p.values()),dict(p)] for (a,b),p in sorted(links.items())])
    info['port_counts']=[[a,b,len(p),len(q)] for (a,b),(p,q) in sorted(ports_used.items())]
    design[mod]=info
for x in design.values():
    assert all(t in design for t in x['inst'].values())
for k in ['CoralM4','M4Core','SCore']:
    x=design[k]
    print(k,x['input'],x['output'],len(x['inst']),len(x['links']))
    if k!='SCore':
        for a,b,w,s in x['links']:print(a,b,w,list(s)[:2])
print(len(design),len(set(x['name'] for x in design.values())))
print(sorted([(len(x['inst']),len(x['links']),x['name']) for x in design.values()],reverse=True)[:8])
Path('dc/wires.json').write_text(json.dumps(design,ensure_ascii=False,separators=(',',':')))
