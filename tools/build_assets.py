"""Build the public game's assets offline, with no external media files."""
from pathlib import Path
import subprocess
import sys
import argparse
import numpy as np
from PIL import Image, ImageDraw

HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
ART=ROOT/'art'
STEPS=('tiles','textiles','tailor','masters','score','pressure','cascade','resonance','steel','scoring13','hits16')
MODELS=['HanLi','HanLiArmor','LiHuayuan','YunLu']
SOUNDS="""bind12 blade blossom break break12 chime chop12 clasp cleave counter dash exit explode
fall12 found fracture13 gather gathering gong grasp heavens hit ice jiao lance lock16 mirror nick
nick12 open palm12 pressure pressure13 pull13 punch rain rain16 roar13 satin silks sky13 splinter
stone strike sweep volley volt warn wind wing""".split()
FILES=([n+'.glb' for n in MODELS]+[n+'.wav' for n in SOUNDS]+
       [n+'.png' for n in ['comb','faces','jacquard','links','flowers8']]+
       [n+'.jpg' for n in ['decision','hero','hero8','sky']])

def landscapes():
    rng=np.random.default_rng(16)
    w,h=1920,1080
    x=np.arange(w)/w
    for i,name in enumerate(['sky','hero8','decision','hero']):
        top=np.array([(14,30,52),(6,18,34),(29,15,52),(12,29,44)][i])
        base=np.array([(230,178,130),(59,119,138),(172,86,130),(71,146,155)][i])
        y=np.arange(h)[:,None,None]/h
        image=Image.fromarray(np.broadcast_to((top+(base-top)*np.sin(y*np.pi*.88)**1.25).astype('uint8'),(h,w,3)).copy())
        d=ImageDraw.Draw(image,'RGBA')
        for _ in range(255):
            a,b=int(rng.random()*w),int(rng.random()*h*.51)
            d.ellipse((a,b,a+2,b+2),fill=(242,231,196,int(rng.uniform(32,191))))
        cx,cy=1415,310
        for radius in range(325,90,-5):
            d.ellipse((cx-radius,cy-radius,cx+radius,cy+radius),fill=(228,237,232,2))
        d.ellipse((cx-86,cy-86,cx+86,cy+86),fill=(252,241,212,220))
        for layer in range(7):
            ridge=.46+.075*layer+np.zeros(w)
            for j in range(1,9):
                ridge+=rng.uniform(.09,.185)*np.cos(2*np.pi*(2**j*x+rng.random()))*(.59**j)
            tint=tuple((np.array([9,20,31])+(base-14)*.47*(1-layer/6)).astype(int).tolist())
            d.polygon([(0,h)]+[(t,int(ridge[t]*h)) for t in range(w)]+[(w,h)],fill=tint)
        if name!='sky':
            for n in range(7):
                a=(n-3)*.27
                start=np.array([cx,cy+390])
                vec=np.array([np.sin(a),-np.cos(a)])
                side=np.array([-vec[1],vec[0]])
                pos=start+vec*(173+29*abs(n-3))
                col=(218,239,224,180)
                d.polygon([tuple(pos+vec*164),tuple(pos+side*6),tuple(pos-vec*31),tuple(pos-side*6)],fill=col)
                d.line([tuple(pos-vec*21+side*18),tuple(pos-vec*21-side*18)],fill=(248,203,111,230),width=5)
                d.line([tuple(pos-vec*18),tuple(pos-vec*59)],fill=(248,203,111,230),width=4)
        image.save(ART/(name+'.jpg'),quality=94,subsampling=0)
    field=Image.new('RGB',(1024,1024),(19,38,33))
    d=ImageDraw.Draw(field,'RGBA')
    for j in range(9600):
        a,b=rng.integers(0,1024,2).tolist()
        d.line((a,b,a+2,b-5),fill=(52,105,79,90),width=2)
        if j%9:continue
        for theta in np.arange(5)*np.pi*.4:
            u,v=a+4*np.cos(theta),b+4*np.sin(theta)
            d.ellipse((u-2,v-2,u+2,v+2),fill=(243,206,211,192))
        d.ellipse((a-1,b-1,a+1,b+1),fill=(246,185,90,220))
    field.save(ART/'flowers8.png')

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true',help='Only check for missing or empty files')
    args=parser.parse_args()
    if not args.check:
        ART.mkdir(exist_ok=True)
        for step in STEPS:
            print('Building',step,flush=True)
            subprocess.run([sys.executable,'-B',str(HERE/(step+'.py'))],check=True,cwd=ROOT)
        landscapes()
    missing=[name for name in FILES if not (ART/name).is_file() or (ART/name).stat().st_size<44]
    if missing:raise SystemExit('Missing or incomplete: '+', '.join(missing))
    print('OK:',len(FILES),'assets')
if __name__=='__main__':
    main()
