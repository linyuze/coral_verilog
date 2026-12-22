"""Nested, port-counted block diagram. Coordinates have no electrical meaning."""
from html import escape
from urllib.parse import quote
from math import atan2,degrees
from pathlib import Path
from collections import Counter

# Indexed by depth from CoralM4. The overview and both drill-down views share these fills.
LEVELS = ['#dceafa', '#fff0cc', '#d4f5e6', '#e9defb', '#ffdfde',
          '#cff1fb', '#edf5c6', '#fbe0f3', '#dfdfff', '#ffdfc4',
          '#ccf4f1', '#f7f3bb', '#f2dafa', '#d8f4cb', '#ffdae7']

def draw(wires,lines,metrics,out):
    root='CoralM4'
    children=wires[root]['inst']
    W,H=2640,2710
    ink='#112e49';blue='#245fa0';teal='#006d67';muted='#466075';paper=LEVELS[0]
    buf=[f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="img" aria-labelledby="title">
    <title id="title">CoralM4.v 内的七个直接子模块和二十二个三级实例</title>
    <style>text{{font-family:"Noto Sans CJK SC","Microsoft YaHei",sans-serif}} .wire:hover path{{stroke-width:8}} .wire:hover text{{font-weight:900}}</style>''']
    add=buf.append
    def jump(k,a='',b=''):
        target='connections.html#'+quote(k,safe='')
        if a:target+='|'+quote(a,safe='')+'|'+quote(b,safe='')
        add(f'<a href="{escape(target)}">')
    def box(x,y,w,h,fill,stroke='none',sw=2,r=18):
        add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>')
    def text(x,y,s,sz=28,c=ink,wt=500,anchor='middle'):
        add(f'<text x="{x}" y="{y}" fill="{c}" font-weight="{wt}" text-anchor="{anchor}" font-size="{sz}">{escape(s)}</text>')
    def line(x,y,X,Y,color,sw=2):
        add(f'<path d="M{x} {y} L{X} {Y}" stroke="{color}" stroke-width="{sw}" fill="none"/>')
    def tip(point,prev,color):
        x,y=point
        deg=degrees(atan2(y-prev[1],x-prev[0]))
        add(f'<path d="M0 0 L-21 -11 L-21 11 Z" fill="{color}" transform="translate({x},{y}) rotate({deg})"/>')
    def stat(path):
        a,s,h=metrics(path)
        return f'面积 {a}   违例 {s}/{h}'
    def size(k):
        d=wires[k]
        return f'{d["count"]} 口 · 入 {d["input"]:,} / 出 {d["output"]:,} bit' 
    used=Counter()
    def link(parent,u,v,points,mid,what='',lw=0):
        d=wires[parent]
        dirs={(a,b):w for a,b,w,_ in d['links']}
        ports={(a,b):p for a,b,p,q in d['port_counts'] if p==q}
        directions=[(a,b) for a,b in ((u,v),(v,u)) if (a,b) in dirs]
        assert directions
        external=parent==root
        dual=len(directions)==2
        vertical=points[0][0]==points[1][0]
        x,y=mid
        for j,(a,b) in enumerate(directions):
            used[parent,a,b]+=1
            n=ports[a,b]
            w=dirs[a,b]
            c=(blue if external else teal) if not j else ('#52499c' if external else '#016083')
            pts=points
            cx,cy=x,y
            if dual:
                if vertical:
                    # Parallel tracks on both sides of an elbow must never cross.
                    dx=-125 if not j else 125
                    cx+=dx
                    if len(points)==2:
                        pts=[(px+dx,py) for px,py in points]
                    else:
                        dy=(-1 if points[-1][0]>points[0][0] else 1)*dx*0.44
                        pts=[(cx,points[0][1]),(cx,points[1][1]+dy),(points[-1][0],points[-1][1]+dy)]
                else:
                    dy=-35 if not j else 35
                    cy+=dy
                    pts=[(px,py+dy) for px,py in points]
            if a!=u:pts=pts[::-1]
            jump(parent,a,b)
            add(f'<g class="wire"><title>{escape(a)} → {escape(b)}   {n} 口 · {w:,} bit</title>')
            path=' L'.join(f'{px} {py}' for px,py in pts)
            add(f'<path d="M{path}" stroke="{c}" stroke-width="4" fill="none" stroke-linejoin="round"/>')
            tip(pts[-1],pts[-2],c)
            wide=(222 if vertical else 236) if dual else (lw or 278)
            tall=40 if dual else (64 if external else 80)
            fill=('#e5effd' if external else '#e2f5ef') if not j else ('#efedff' if external else '#e1f1fa')
            box(cx-wide/2,cy-tall/2,wide,tall,fill,c,1.4,10)
            if not dual:text(cx,cy-7,what,22,c)
            text(cx,cy+(8 if dual else 22),f'{n} 口 · {w:,} bit',24,c,700)
            add('</g></a>')
        if dual:
            if vertical:
                # Keep the interface caption above both width badges.
                y-=36
            text(x,y+7,what,20,muted,600)
    box(7,7,W-14,H-14,paper,ink,7,30)
    box(10,10,W-20,121,ink,r=20)
    text(57,86,'CoralM4.v',55,'white',800,'start')
    text(433,81,f'{lines[root]} 行   ·   {size(root)}   ·   {stat(root)}',30,'#cce2f6',500,'start')
    for level,label in enumerate(('一级 · 芯片顶层','二级 · 功能模块','三级 · 子实例')):
        cx=1760+level*336
        box(cx-154,38,308,64,LEVELS[level],r=14)
        text(cx,81,label,30,ink,700)
    layout={
        'host':(70,176,394,'主机 AXI'),
        'memory':(1500,176,350,'片上存储'),
        'external':(785,725,264,'片外 AXI'),
        'control':(70,1100,557,'时钟与控制'),
        'fabric':(1500,1100,557,'片上互连'),
        'debug':(785,1790,394,'调试访问'),
        'core':(785,2302,268,'计算核心')}
    placed=set()
    for i,(x,y,h,desc) in layout.items():
        k=children[i]
        box(x,y,1070,h,LEVELS[1],'#ad7017',3,22)
        jump(k)
        text(x+23,y+49,k+'.v',35,ink,750,'start')
        text(x+1046,y+47,desc,29,'#86500b',650,'end')
        text(x+23,y+89,f'{i}    ·    {lines[k]:,} 行    ·    {size(k)}    ·    {stat(root+"/"+i)}',25,muted,500,'start')
        add('</a>')
        line(x+20,y+110,x+1050,y+110,'#d7b374')
    def unit(i,id,side,y):
        x=layout[i][0]+(23 if side==0 else 677)
        k=wires[children[i]]['inst'][id]
        name=wires[k]['name']
        placed.add((i,id))
        jump(k)
        box(x,y,370,112,LEVELS[2],'#198269',2,12)
        text(x+185,y+31,name,23 if len(name)>18 else 26,ink,700)
        text(x+185,y+64,f'{id}   ·   {lines[name]:,} 行',22,muted)
        text(x+185,y+95,size(k),20,teal,600)
        add('</a>')
    def row(i,a,b,y,what='',connected=True):
        unit(i,a,0,y);unit(i,b,1,y)
        if connected:
            x=layout[i][0]
            link(children[i],a,b,[(x+393,y+56),(x+677,y+56)],(x+535,y+56),what,239 if i=="core" else 226)
    row('host','axiReadConv','readRouter',304,'读请求与应答')
    row('host','axiWriteConv','writeRouter',439,'写请求与应答')
    row('memory','bankedItcm','bankedDtcm',322,connected=False)
    text(2035,489,'指令 8 KiB     /     数据 32 KiB     ·     两个存储体无直连',25,muted)
    row('external','extArbiter','tlul2Axi',855,'总线协议转换')
    row('fabric','fetchBridge','fetchRouter',1235,'取指与返回')
    row('fabric','lsuBridge','tlulRouter',1389,'数据访存')
    unit('fabric','dmRouter',1,1523)
    text(1842,1589,'调试请求经父模块接入',26,muted)
    row('control','rst_sync','cg',1248,'复位')
    row('control','csrArbiter','csr',1508,'CSR 访问')
    link('M4Control','rst_sync','csrArbiter',[(265,1360),(265,1508)],(265,1434),'复位',193)
    link('M4Control','rst_sync','csr',[(394,1360),(394,1434),(927,1434),(927,1508)],(667,1434),'复位',193)
    unit('debug','dmReqArbiter',0,1992)
    unit('debug','dm',1,1920)
    unit('debug','inflight',1,2054)
    link('M4Debug','dmReqArbiter','dm',[(1178,2020),(1199,2020),(1199,1976),(1462,1976)],(1320,1976),'调试命令',190)
    link('M4Debug','dmReqArbiter','inflight',[(1178,2072),(1199,2072),(1199,2110),(1462,2110)],(1320,2110),'响应归属',190)
    row('core','score','rvvCore',2434,'派发、访存与写回')
    def outer(a,b,points,mid,desc):
        link(root,a,b,points,mid,desc)
    outer('host','memory',[(1140,370),(1500,370)],(1320,370),'主机读写与返回')
    outer('host','control',[(359,570),(359,1100)],(359,843),'CSR 与总线控制')
    outer('control','memory',[(716,1100),(716,630),(1845,630),(1845,526)],(1320,630),'时钟与复位')
    outer('memory','fabric',[(2293,526),(2293,1100)],(2293,842),'片上读写与返回')
    outer('control','external',[(941,1100),(941,989)],(941,1044),'时钟、复位与使能')
    outer('fabric','external',[(1693,1100),(1693,989)],(1693,1044),'片外访存与返回')
    outer('control','fabric',[(1140,1332),(1500,1332)],(1320,1332),'时钟、复位与控制')
    outer('control','debug',[(959,1657),(959,1790)],(959,1724),'调试控制与状态')
    outer('debug','fabric',[(1683,1790),(1683,1657)],(1683,1724),'调试访问与应答')
    outer('control','core',[(361,1657),(361,2439),(785,2439)],(361,2049),'启动、时钟与状态')
    outer('fabric','core',[(2291,1657),(2291,2439),(1855,2439)],(2291,2049),'取指、访存与返回')
    outer('debug','core',[(1320,2184),(1320,2302)],(1320,2243),'暂停请求与状态')
    assert placed=={(i,z) for i,k in children.items() for z in wires[k]['inst']}
    assert used==Counter((k,a,b) for k in [root,*children.values()] for a,b,w,p in wires[k]['links'])
    text(58,2631,'蓝紫线   二级模块之间',28,blue,700,'start')
    text(450,2631,'青绿线   三级实例之间',28,teal,700,'start')
    text(2580,2631,'每条箭头单独计数，从发送端指向接收端。每对相连端口计 1 口。',27,ink,600,'end')
    text(58,2678,'框内为本文件行数和完整接口。线上的 bit 数仅计直连信号，含握手、时钟和复位。面积与建立 / 保持违例栏中的横线表示缺少 DC 数据。',26,muted,500,'start')
    add('</svg>')
    image='\n'.join(buf)
    (out/'hierarchy.svg').write_text(image)
    (out/'frame.html').write_text("""<!DOCTYPE html><html lang="zh-CN"><meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>CoralM4.v · 三级嵌套框图</title>
<style>
body{margin:0;background:#e5edf4;color:white;font:16px sans-serif}
nav{position:sticky;top:0;background:#112e49;display:flex;align-items:center;gap:12px;flex-wrap:wrap;padding:10px 20px}
button{background:#e2f5ef;border:0;border-radius:8px;padding:7px 15px;color:#006d67;cursor:pointer}
main{width:100%;max-width:1800px;margin:auto}
nav a{color:#bde9e2}svg{width:100%;height:auto;display:block}
svg a:hover rect{stroke:#da8531;stroke-width:5}
</style><nav><b>Coral M4</b><button onclick="zoom(1.22)">放大</button><button onclick="zoom(.82)">缩小</button>
<button onclick="document.querySelector('main').style.cssText='max-width:none;width:100%'">适应宽度</button>
<span>点击模块名进入下级，点击连线查看端口。</span><a href="connections.html">端口明细</a><a href="hierarchy.svg">原始 SVG</a></nav>
<main>"""+image+"""</main><script>
function zoom(v){let m=document.querySelector('main');let w=m.offsetWidth;m.style.maxWidth='none';m.style.width=Math.max(520,Math.min(5200,w*v))+'px'}
</script></html>""")

    print('checked',len(placed),'instances and',len(used),'directions')
