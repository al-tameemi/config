#!/usr/bin/env python3
"""Generates Aria/widgets/tasks.svg (rounded task-button glow + indicator dots).
Run: python3 gen-tasks.py   (then re-run plasma-apply.nu, and clear ~/.cache/plasma_theme_Aria.kcache)"""
import os
M=5       # icon margin = size of the "normal" border pieces (this is what sizes the icons)
P=6       # tile inset from the button edge -> tile is (M-P) px outside the icon (negative = inside)
PX=P+5    # extra inset on the left/right only: task buttons are wider than tall, this makes the tile square
R=12      # tile corner radius
BTN_W=62  # ESTIMATED task button width in px (square tile => button is ~10px wider than the tile's height); only used so the stretched dot isn't distorted
RD=1.5    # dot radius
DOT_Y=2.5 # dot centre, px above the button's bottom edge
# (prefix, kind, tile class, tile opacity, dot class, dot opacity)
STATES=[('normal','plain',None,None,'ColorScheme-Text','0.55'),
        ('minimized','plain',None,None,'ColorScheme-Text','0.30'),
        ('focus','tile','ColorScheme-Highlight','0.55','ColorScheme-Highlight','1'),
        ('hover','tile','ColorScheme-Text','0.20','ColorScheme-Text','0.55'),
        ('attention','tile','ColorScheme-NeutralText','0.42','ColorScheme-NeutralText','1')]
SX=PX+R   # horizontal corner piece size
SY=P+R    # vertical corner piece size
def g(id_,cell,shapes):
    x,y,w,h=cell
    return f'  <g id="{id_}"><rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#000" fill-opacity="0"/>'+''.join(shapes)+'</g>\n'
def shp(d,cls,op): return f'<path class="{cls}" fill="currentColor" opacity="{op}" d="{d}"/>'
def dot(cx,cy,cls,op): return shp(f'M{cx-RD} {cy}a{RD} {RD} 0 1 0 {2*RD} 0a{RD} {RD} 0 1 0 {-2*RD} 0Z',cls,op)
def tile_state(p,oy,tc,to,dc,do):
    WB=BTN_W-2*SX   # bottom/top strip width the button actually has in this state
    x0,x1,x2=0,SX,SX+WB; y0,y1,y2=oy,oy+SY,oy+SY+WB
    r=lambda x,y,w,h:[shp(f'M{x} {y}h{w}v{h}h-{w}z',tc,to)]
    d=lambda q:[shp(q,tc,to)]
    o=''
    cx,cy=x0+SX,y0+SY; o+=g(p+'-topleft',(x0,y0,SX,SY),d(f'M{cx} {cy}L{cx} {cy-R}A{R} {R} 0 0 0 {cx-R} {cy}Z'))
    cx,cy=x2,y0+SY;    o+=g(p+'-topright',(x2,y0,SX,SY),d(f'M{cx} {cy}L{cx} {cy-R}A{R} {R} 0 0 1 {cx+R} {cy}Z'))
    cx,cy=x0+SX,y2;    o+=g(p+'-bottomleft',(x0,y2,SX,SY),d(f'M{cx} {cy}L{cx} {cy+R}A{R} {R} 0 0 1 {cx-R} {cy}Z'))
    cx,cy=x2,y2;       o+=g(p+'-bottomright',(x2,y2,SX,SY),d(f'M{cx} {cy}L{cx} {cy+R}A{R} {R} 0 0 0 {cx+R} {cy}Z'))
    o+=g(p+'-top',(x1,y0,WB,SY),r(x1,y0+P,WB,R))
    o+=g(p+'-bottom',(x1,y2,WB,SY),r(x1,y2,WB,R)+[dot(x1+WB/2,y2+SY-DOT_Y,dc,do)])
    o+=g(p+'-left',(x0,y1,SX,WB),r(x0+PX,y1,R,WB))
    o+=g(p+'-right',(x2,y1,SX,WB),r(x2,y1,R,WB))
    o+=g(p+'-center',(x1,y1,WB,WB),r(x1,y1,WB,WB))
    o+=f'  <rect id="{p}-hint-stretch-borders" x="0" y="{oy}" width="1" height="1" fill="#f0f"/>\n'
    return o,2*SY+WB
def plain_state(p,oy,dc,do):
    WB=BTN_W-2*M
    x0,x1,x2=0,M,M+WB; y0,y1,y2=oy,oy+M,oy+M+WB
    o=''
    for n,c in {'topleft':(x0,y0,M,M),'topright':(x2,y0,M,M),'bottomleft':(x0,y2,M,M),'bottomright':(x2,y2,M,M),
                'top':(x1,y0,WB,M),'left':(x0,y1,M,WB),'right':(x2,y1,M,WB),'center':(x1,y1,WB,WB)}.items():
        o+=g(p+'-'+n,c,[])
    o+=g(p+'-bottom',(x1,y2,WB,M),[dot(x1+WB/2,y2+M-DOT_Y,dc,do)])
    o+=f'  <rect id="{p}-hint-stretch-borders" x="0" y="{oy}" width="1" height="1" fill="#f0f"/>\n'
    return o,2*M+WB
body='';oy=0
for s in STATES:
    o,h=plain_state(s[0],oy,s[4],s[5]) if s[1]=='plain' else tile_state(s[0],oy,*s[2:])
    body+=o; oy+=h+4
svg=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {BTN_W+2*SX} {oy}">
  <style id="current-color-scheme" type="text/css">
    .ColorScheme-Text {{ color:#232629; }}
    .ColorScheme-Highlight {{ color:#3daee9; }}
    .ColorScheme-NeutralText {{ color:#f67400; }}
  </style>
'''+body+'</svg>\n'
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'Aria/widgets/tasks.svg'),'w').write(svg)
print('written; vertical inset',P,'horizontal inset',PX)
