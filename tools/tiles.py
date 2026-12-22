"""Technical three-channel engraving mask. Red mineral, bronze and malachite."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
from math import cos, sin, pi
W,H=224,320
red,ink,jade=(255,0,0),(0,255,0),(0,0,255)
atlas=Image.new('RGB',(W*6,H*3))
def ring(x,y,r,c,width):
    d.ellipse((x-r,y-r,x+r,y+r),outline=c,width=width)
def glyph(value,x,y,size,color):
    import os
    f=None
    for name in [os.getenv("DUEL_FONT"),"simkai.ttf","msyh.ttc","simsun.ttc",
                 "/System/Library/Fonts/PingFang.ttc",
                 "/usr/share/fonts/opentype/noto/NotoSerifCJK-Regular.ttc",
                 "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc"]:
        if not name:continue
        try:
            f=ImageFont.truetype(name,size)
            break
        except OSError:pass
    if f is None:
        raise SystemExit("Set DUEL_FONT to a local Chinese .ttf/.ttc/.otf font for the tile engravings.")
    a,b,e,g=f.getbbox(value)
    d.text((x-(a+e)/2,y-(b+g)/2),value,font=f,fill=color,stroke_width=2)
def coin(x,y,r,c):
    for s in [1,.81,.52,.32]:
        ring(x,y,r*s,c,max(3,int(r*.065)))
    for i in range(12):
        a=i*pi/6
        d.line((x+.51*r*cos(a),y+.51*r*sin(a),x+.81*r*cos(a+.18),y+.81*r*sin(a+.18)),fill=c,width=max(3,int(r*.06)))
    d.ellipse((x-r*.14,y-r*.14,x+r*.14,y+r*.14),fill=red)
for i,face in enumerate(['七','八','東','一筒','二筒','鳥','九','五','南','三筒','四筒','三索','六','二','北','五筒','六筒','四索']):
    u,v=i%6*W,i//6*H
    mask=Image.new('RGB',(W,H))
    d=ImageDraw.Draw(mask)
    if face in ('東','南','北'):
        glyph(face,112,160,190,jade if face=='東' else ink)
    elif face=='鳥':
        for j in range(5):
            x=36+j*29
            d.line([(119,134),(102+j*10,184),(x,247+24*sin(j)),(x-17,258+24*sin(j))],fill=ink if j%2 else jade,width=9)
        d.ellipse((66,92,159,195),outline=jade,width=13)
        d.line([(85,159),(124,128),(140,91),(111,57),(87,71)],fill=red,width=12)
        ring(100,79,27,ink,9)
        d.polygon([(75,75),(41,94),(81,92)],red)
        ring(96,76,6,red,6)
    elif face.endswith('筒'):
        n='一二三四五六'.index(face[0])+1
        if n<4:
            for j in range(n):coin(112+(j-1)*43*(n==3),160+(j-(n-1)*.5)*[0,0,124,84][n],[0,81,54,40][n],ink)
        else:
            for y in ([67,160,253] if n==6 else [88,232]):
                for x in [65,159]:coin(x,y,36,jade if y==160 else ink)
            if n==5:coin(112,160,36,red)
    elif face.endswith('索'):
        for x,y in ([(112,93),(64,220),(160,220)] if face=='三索' else [(64,93),(160,93),(64,220),(160,220)]):
            d.rounded_rectangle((x-16,y-48,x+16,y+48),9,outline=jade,width=9)
            for t in [-32,0,32]:d.line((x-25,y+t,x+25,y+t),fill=jade,width=8)
    else:
        glyph(face,112,92,143,ink)
        glyph('萬',112,224,148,red)
    atlas.paste(mask,(u,v))
atlas.save(Path(__file__).resolve().parents[1]/'art'/'faces.png')
