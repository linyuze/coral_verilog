"""Regenerate the README overview, browsable tree and per-file statistics."""
import collections
import csv
import html
import json
from pathlib import Path as P
import re
import sys

root=P(__file__).resolve().parents[1]
out=root/'reports'
dc=out/'dc'
data=(root/'index.html').read_text().split('const [tree,notes,files,orig,body]=',1)[1]
g,notes,files,_,_=json.JSONDecoder().raw_decode(data)[0]
assert set(files.values())==set((root/'chip.f').read_text().splitlines())
lines={k:len((root/f).read_bytes().splitlines()) for k,f in files.items()}
top='CoralM4'
live={k for k,f in files.items() if f.startswith('rtl/')}
spare=set(files)-live
meta={'control':'时钟、复位与控制','debug':'调试访问','core':'标量、浮点与向量执行','host':'主机 AXI 接口','fabric':'片上互连与路由','memory':'片上指令与数据存储','external':'片外 AXI 访问'}
escape=html.escape
results=(dc/'complete.tsv').exists()
areas={}
issues=collections.defaultdict(dict)
refs={}
if results:
    lib,period=(dc/'complete.tsv').read_text().strip().split('\t')
    for row in csv.DictReader((dc/'cells.tsv').open(),delimiter='\t'):
        a=row['area']
        if a: areas[row['path']]=float(a)
        refs[row['path']]=row['ref']
    for row in csv.DictReader((dc/'negative.tsv').open(),delimiter='\t'):
        key=row['check'],row['endpoint']
        slack=float(row['slack'])
        path=key[1].split('/')
        for i in range(1,len(path)):
            m=issues['/'.join(path[:i])]
            m[key]=min(slack,m.get(key,0))
    assert top in areas and areas[top]>0
def metrics(path):
    if not path:return ['不适用']*3
    if path not in areas:return ['—']*3
    ix=issues[path]
    return [f'{areas[path]:,.2f}',str(sum(k[0]=='max' for k in ix)),str(sum(k[0]=='min' for k in ix))]
def desc(path):
    a,s,h=metrics(path)
    return f'面积 {a}    建立 / 保持 {s} / {h}'
def detail(path):
    if not path:return '未接入顶层'
    if path not in areas:return '未取得 DC 数据' if not results else '无可匹配的层次'
    if not issues[path]:return '未检出负裕量终点'
    worst=min(issues[path],key=issues[path].get)
    return ('建立' if worst[0]=='max' else '保持')+f'最差裕量 {issues[path][worst]:.3f}'
# Aggregate area below the instance; file length always belongs to the definition only.
def kids(k):return list(dict.fromkeys(x for x,i in g[k] if x!=k))
def ports(k):
    s=(root/files[k]).read_text()
    s=re.sub(r'//[^\n]*|/\*.*?\*/','',s,flags=re.S)
    m=re.search(r'\bmodule\s+'+re.escape(k)+r'\s*\(',s)
    if not m:return ''
    head=s[m.end():].split(');',1)[0]
    return str(1+head.count(',')) if not any(c in head for c in '(){}') else ''
verilator=collections.Counter(P(x).stem for x in re.findall(r'^%Warning-UNOPTFLAT: ([^:]+):',(out/'verilator.txt').read_text(),re.M))
ranges=collections.Counter(P(x).stem for x in re.findall(r'^([^:\n]+):\d+: Warning: Range select out of bounds',(out/'synthesis.txt').read_text(),re.M))
def prior(k):
    return ' · '.join(filter(None,[f'组合依赖告警 {verilator[k]}' if verilator[k] else '',f'范围告警 {ranges[k]}' if ranges[k] else '','门控锁存器' if k=='ClockGate' else '']))
from diagram import render
from frame import LEVELS
render(lines,files,metrics,{p:metrics(p) for p in areas})
# Full source tree and instance table.
rows=[]
def card(k,path,anc=()):
    assert k not in anc
    child=kids(k)
    a,s,h=metrics(path)
    stats=[lines[k],ports(k) or '—',len(g[k]),a,s,h]
    labels=['本文件行数','端口','例化位置','DC 面积','建立违例','保持违例']
    rows.append([path,k,files[k],*stats,detail(path),prior(k)])
    info=''.join(f'<span>{label}<b>{value}</b></span>' for label,value in zip(labels,stats))
    header=f'<a href="../{files[k]}">{k}.v</a> <a class="jump" href="../index.html#{k}">读源码 ↗</a>'
    tag='details' if child else 'article'
    block='summary' if child else 'div'
    opening=' open' if len(anc)<1 and path else ''
    tint=f' style="background:{LEVELS[len(anc)%len(LEVELS)]}"'
    body=f'<{tag}{opening} data-key="{k.lower()}"{tint if not child else ""}><{block}{tint if child else ""}>第 {len(anc)+1} 层　{header}<small>{escape(path or "library / "+k)}</small><section>{info}</section><small>{detail(path)}　{prior(k)}</small></{block}>'
    if child:
        body+='<aside>'
        for x in child:
            for instance in dict.fromkeys(i for c,i in g[k] if c==x):
                body+=card(x,path+'/'+instance if path else '',anc+(k,))
        body+='</aside>'
    return body+f'</{tag}>'
tree=card(top,top)
libroots=spare-{x for k in spare for x in kids(k)}
extra=''.join(card(k,'') for k in sorted(libroots))
assert set(x[1] for x in rows)==set(files)
with (out/'hierarchy.csv').open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f)
    w.writerow(['源码例化路径','模块','源码','本文件行数','端口数','例化位置数','层次面积','建立负裕量终点','保持负裕量终点','DC 摘要','既有工具提示'])
    w.writerows(rows)
def folder(path):
    children=[]
    for f in sorted(path.iterdir(),key=lambda a:(not a.is_dir(),a.name.lower())):
        if f.name in ('work','__pycache__','.git'):continue
        if f.is_dir():
            children.append('<details><summary>'+escape(f.name)+'/</summary><aside>'+folder(f)+'</aside></details>')
        else:
            k=f.stem
            meta=''
            if f.suffix=='.v' and files.get(k)==str(f.relative_to(root)):
                meta=' · '+str(lines[k])+' 行'
            if f.suffix=='.html' and k in files:meta=' · 共享模块入口'
            children.append('<div><a href="../'+escape(str(f.relative_to(root)))+'">'+escape(f.name)+'</a>'+meta+'</div>')
    return ''.join(children)
page="""<!doctype html><html lang="zh-CN"><meta charset="utf-8"><title>Coral M4 文件树</title>
<style>*{box-sizing:border-box}body{font:16px/1.5 system-ui,sans-serif;background:#f2f6f8;color:#193448;max-width:1480px;margin:auto;padding:24px}nav{position:sticky;top:0;background:#123449;padding:14px;z-index:2;border-radius:12px}input,button{font:inherit;padding:6px 14px;border:none;border-radius:6px;margin:4px}button{cursor:pointer}a{color:#006e73;text-decoration:none;font:600 17px monospace;overflow-wrap:anywhere}.jump{font:14px system-ui;color:#607d8b}aside{border-left:2px solid #8fb5c0;margin-left:12px;padding-left:16px}summary,article{background:white;border-radius:9px;padding:12px 20px;margin:10px 0;border:1px solid #dce7eb}summary{cursor:pointer}small{display:block;color:#496678;overflow-wrap:anywhere;margin:4px 0}section{display:flex;gap:16px;flex-wrap:wrap}span{font-size:13px;color:#587584;min-width:94px}b{font-size:17px;display:block;color:#123449}h1{margin:0}button:hover{background:#9be5d9}</style>
<h1>Coral M4 · 例化路径与本文件统计</h1>
<p>点击卡片展开下一级。模块名打开文件，右侧入口打开带行号的源码导航。行数含空行和注释。例化位置按源码计，generate 循环只列一次。层次面积包含后代，不能将父子面积相加。<br>横线表示没有可匹配的 DC 数据。建立和保持按各自负裕量终点去重。组合依赖和范围告警来自已有 Verilator、Yosys 日志，按文件标注。</p>
<nav><a style="color:white" href="connections.html">逐层交互图</a>　<input id="q" placeholder="搜索模块名或路径"><button onclick="toggleAll(true)">全部展开</button><button onclick="toggleAll(false)">仅看一级</button><a style="color:white" href="hierarchy.csv">导出表格</a></nav>
"""+'<details><summary>查看工程文件夹和辅助文件（不含临时工作目录）</summary><aside>'+folder(root)+'</aside></details><h2>芯片例化树</h2>'+tree+'<h2>未接入的库模块及其依赖</h2>'+extra+"""
<script>
const nodes=[...document.querySelectorAll('[data-key]')], q=document.querySelector('#q');
function toggleAll(v){q.value='';nodes.forEach((n,i)=>{n.hidden=false;n.open=v||!i})}
q.oninput=()=>{const term=q.value.trim().toLowerCase();if(!term)return toggleAll(false);
for(const n of [...nodes].reverse()){const show=n.firstElementChild.textContent.toLowerCase().includes(term)||n.querySelector('aside [data-key]:not([hidden])');n.hidden=!show;n.open=!!show}}
</script></html>"""
(out/'hierarchy.html').write_text(page)
print(len(lines),'modules,',len(rows),'source paths,',sum(lines.values()),'lines')
