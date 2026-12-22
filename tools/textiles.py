"""Deterministic shader data: comb direction, flock density, woven relief, edge mask.
Only uses numpy. No input images. All maps are tiled in the model's bind UVs.
"""
from pathlib import Path
import numpy as np
import struct, zlib
TAU=2*np.pi
rng=np.random.default_rng(8071)
out=Path(__file__).resolve().parents[1]/'art'
def write(name,*channels):
    a=np.round(np.clip(np.stack(channels,axis=2),0,1)*255).astype('u1')
    h,w,_=a.shape
    def chunk(t,data):
        return struct.pack('>I',len(data))+t+data+struct.pack('>I',zlib.crc32(t+data))
    header=struct.pack('>IIBBBBB',w,h,8,2,0,0,0)
    body=zlib.compress(b''.join(b'\0'+row.tobytes() for row in a),8)
    (out/(name+'.png')).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',header)+chunk(b'IDAT',body)+chunk(b'IEND',b''))
def noise(x,y,w,h):
    seeds=rng.uniform(-1,1,(h,w))
    def coord(p,n):
        v=p*n
        ix=np.floor(v).astype('i4')
        f=v-ix
        return ix%n,(ix+1)%n,f*f*(3.-2.*f)
    a,b,u=coord(x,w)
    c,d,v=coord(y,h)
    return (1-v)*((1-u)*seeds[c,a]+u*seeds[c,b])+v*((1-u)*seeds[d,a]+u*seeds[d,b])
def groom():
    y,x=np.mgrid[0:512,0:1024]/np.array([512.,1024.])[:,None,None]
    bend=.006*noise(x,y,6,3)+.003*np.sin(TAU*(2*y+3*x))
    t=x+bend
    clump=noise(t,y,17,3)
    split=noise(t+.0009*np.sin(TAU*4*y),y,73,4)
    fine=noise(t,y,497,5)
    fiber=noise(x+bend*.71,y,796,7)
    center=.54+.106*clump+.132*split+.182*fine+.079*fiber
    normal=.5+(np.roll(center,-1,1)-np.roll(center,1,1))*1.51
    write('comb',center,normal,.51+.19*clump+.19*split+.083*noise(t,y,213,12))
def damask():
    n=768
    y,x=np.mgrid[0:n,0:n]/n
    stamp=np.zeros_like(x)
    def mark(xs,ys,r):
        for px,py,rad in zip(xs,ys,np.broadcast_to(r,len(xs))):
            side=int(rad*n+2)
            xx=np.arange(-side,side+1)+round(px*n)
            yy=np.arange(-side,side+1)+round(py*n)
            d=np.sqrt((xx-px*n)**2+((yy-py*n)**2)[:,None])
            here=np.ix_(yy%n,xx%n)
            stamp[here]=np.maximum(stamp[here],np.clip(.5+rad*n-d,0.,1.))
    t=np.linspace(.0,1.,330)
    # Linked ruyi spirals and paired leaves.
    for x0,y0 in [(0,0),(.5,.5)]:
        for h in [-1,1]:
            for k in [-1,1]:
                r=.13*(1.-t)**1.23
                ang=t*TAU*1.25
                mark(x0+h*(.148+r*np.sin(ang)),y0+k*(.125+r*np.cos(ang)),.0027+.0052*(1.-t))
                for j in [0,1]:
                    a=t*np.pi
                    mark(x0+h*(t*.41),y0+k*(.32-j*.034+.093*np.cos(a)+.026*np.sin(a*2)),.003+(.003-j*.002)*np.sin(a))
                for j in [0,1,2]:
                    mark(x0+h*(.323+.034*j+.048*np.sin(t*np.pi)*np.cos(t*TAU)),y0+k*(.026+t*(.157-.026*j)),.0025+.005*np.sin(t*np.pi))
        rad=.048+.017*np.cos(t*TAU*8)
        mark(x0+rad*np.sin(t*TAU),y0+rad*np.cos(t*TAU),.005)
    stamped=stamp.copy()
    for j in range(7):
        stamped=(stamped+np.roll(stamped,2,0)+np.roll(stamped,-2,0)+np.roll(stamped,2,1)+np.roll(stamped,-2,1))*.2
    yarn=.51+.09*np.sin(160*TAU*x)*np.cos(144*TAU*y)+.07*np.cos(192*TAU*(x-y))+.074*noise(x,y,256,96)+.058*noise(x,y,39,27)
    height=.18+.41*stamped+.26*stamp+.081*noise(x,y,47,36)
    write('jacquard',height,.5+1.3*(np.roll(height,2,0)-np.roll(height,-2,0)),yarn)
def links():
    y,x=np.mgrid[0:256,0:256]/256.
    surf=np.zeros_like(x)
    for z in range(2):
        u=(x-z*.5+.5)%1-.5
        v=(y-z*.5+.5)%1-.5
        dist=np.hypot(u,v*1.28)
        surf=np.maximum(surf,np.sqrt(np.maximum(0.,1.-((dist-.378)/.088)**2))*(.8+.36*v))
    write('links',surf,.5+3.5*(np.roll(surf,1,0)-np.roll(surf,-1,0)),.5+3.5*(np.roll(surf,1,1)-np.roll(surf,-1,1)))
if __name__=='__main__':
    groom()
    damask()
    links()
