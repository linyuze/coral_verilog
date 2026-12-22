"""Draw the source tree and direct interconnects from the elaborated port map."""
import csv
import json
from pathlib import Path
from html import escape

root=Path(__file__).resolve().parents[1]
out=root/'reports'
wires=json.loads((root/'dc/wires.json').read_text())
order=['host','memory','fabric','core','debug','control','external']
labels=dict(host='AXI 主机入口',memory='片上存储',fabric='片上互连',core='计算核心',debug='调试访问',control='时钟与控制',external='片外 AXI')
interactions=[
 ('host','memory','主机读写与存储响应'),('fabric','memory','片上读写与存储响应'),
 ('host','control','CSR、时钟与总线使能'),('fabric','external','片外访存请求与返回'),
 ('core','control','运行状态、时钟与启动'),('core','fabric','取指、访存与返回'),
 ('debug','control','调试控制、状态与复位'),('debug','fabric','调试访问与应答'),
 ('debug','core','暂停请求与调试状态'),('control','fabric','控制、时钟与复位'),
 ('control','memory','总线时钟与全局复位'),('control','external','时钟、复位与 AXI 使能')]
rules={'CoralM4':{frozenset((a,b)):s for a,b,s in interactions},
       'M4Core':{frozenset(('score','rvvCore')):'标量派发、访存数据、向量与矩阵写回'},
       'M4Host':{frozenset(('axiReadConv','readRouter')):'读地址与读返回',frozenset(('axiWriteConv','writeRouter')):'写地址、数据与响应'},
       'M4Fabric':{frozenset(('fetchBridge','fetchRouter')):'取指与返回',frozenset(('lsuBridge','tlulRouter')):'数据访存与返回'},
       'M4External':{frozenset(('extArbiter','tlul2Axi')):'片外访问与 AXI 应答'}}
def pair(k,a,b):
    ds={(u,v):w for u,v,w,_ in wires[k]['links']}
    return ds.get((a,b),0),ds.get((b,a),0)
def total(d):return d['input']+d['output']
def render(lines,files,metrics,measurements):
    k='CoralM4'
    assert set(order)==set(wires[k]['inst'])
    assert set(rules[k])=={frozenset([u,v]) for u,v,w,_ in wires[k]['links']}
    assert pair(k,'core','fabric')==(229,274)
    assert pair('M4Core','score','rvvCore')==(948,9981)
    from frame import draw, LEVELS
    draw(wires,lines,metrics,out)
    for k,v in wires.items():
        v.update(lines=lines[v['name']],file=files[v['name']])
    with (out/'connections.csv').open('w',encoding='utf-8-sig',newline='') as f:
        writer=csv.writer(f)
        writer.writerow(['父模块','参数化设计','源实例','目标实例','源端口数','接收端口数','该方向 bit','双向合计 bit','直接连接的端口对及各自 bit'])
        for k,v in wires.items():
            counts={(a,b):(i,j) for a,b,i,j in v['port_counts']}
            for a,b,w,pins in v['links']:
                assert sum(pins.values())==w
                writer.writerow([v['name'],k,a,b,*counts[a,b],w,sum(pair(k,a,b)),'; '.join(f'{p} ({s})' for p,s in pins.items())])
    payload=json.dumps([wires,[[k,a,b,s] for k,r in rules.items() for pairkey,s in r.items() for a,b in [sorted(pairkey)]],measurements],ensure_ascii=False,separators=(',',':')).replace('</','<\\/')
    (out/'connections.html').write_text((root/'dc/tree.html').read_text().replace('/*LEVELS*/',json.dumps(LEVELS)).replace('/*DATA*/',payload))
