"""Continuous facial surface in bind space. Dimensions in mm until export."""
from math import exp,sin,cos,pi
# radius, fore-aft radius, offset. Jaw tapers and projects forward at the chin.
sections=[
 (578,2,3,-76),(581,13,17,-63),(587,22,35,-50),(596,32,48,-40),
 (608,38,57,-32),(622,46,68,-23),(638,54,76,-15),(654,61,84,-10),
 (671,68,91,-5),(689,70,93,-4),(712,73,94,-5),(736,77,96,-3),
 (762,78,95,-1),(784,71,83,1),(807,51,59,5),(821,27,30,9),(827,1,2,12)]
def blend(y):
    i=next((i for i in range(len(sections)-1) if y<=sections[i+1][0]),len(sections)-2)
    a,b,c,d=sections[max(i-1,0)],sections[i],sections[i+1],sections[min(i+2,len(sections)-1)]
    step=c[0]-b[0]
    u=(y-b[0])/step
    def cubic(k):
        m=(c[k]-a[k])/(c[0]-a[0])
        n=(d[k]-b[k])/(d[0]-b[0])
        return b[k]+(c[k]-b[k])*u*u*(3-2*u)+step*u*(1-u)*(m*(1-u)-n*u)
    return cubic(1),cubic(2),cubic(3)

def sculpt(u,v):
    a=2*pi*(u-.5)
    # distribute the samples around the nose, eyes and upper lip
    a-=.46*sin(a)
    y=827-249*v
    w,d,origin=blend(y)
    x=w*sin(a)
    z=origin-d*cos(a)
    if cos(a)>0:
        def lump(cx,cy,rx,ry):
            return exp(-((abs(x)-cx)/rx)**2-((y-cy)/ry)**2)
        # Eye sockets, brow ridge and eyelid volumes
        z+=5.2*lump(32,690,21,12)-3.9*lump(32,708,30,11)
        z-=1.45*lump(32,696.5,14,4.4)+0.75*lump(32,682.5,12.5,3.6)
        z+=0.65*lump(28,675.5,17,5.0)
        # Cheekbone and the hollow beneath it
        z-=2.2*lump(46,667,18,19)+1.0*lump(27,645,16,22)
        # Nose bridge, tip, nostril wings and philtrum
        z-=lump(0,677,7.4,33)*14.0+lump(0,657,8.8,10.6)*11.0
        z-=lump(9.4,652,5.4,4.6)*6.7+lump(0,649.5,2.8,6)*4.8
        z+=lump(6.5,649,2.9,1.8)*1.95
        z+=1.05*lump(0,637,2.4,8)
        # Upper lip, lower lip and the shadowed line between them
        z-=2.2*lump(0,626.5,17,5.2)+3.4*lump(0,620.5,15,4.0)+2.4*lump(7,624.5,6,5.0)
        z+=lump(0,623.3,12,1.55)*2.0
        z+=1.5*lump(0,612,11,4.0)
        # Chin and the shallow dimple above it
        z-=3.0*lump(0,599,18,10.5)+1.1*lump(0,588,9,9)
    return (x*.001,y*.001,z*.001)

def create(grid,vtx,oval,curve):
    h='Head'
    first=len(vtx)
    grid(sculpt,88,71,'f4ceb4',h,13)
    for i,row in enumerate(vtx[first:]):
        row[6]=cos(2*pi*((i%89)/88-.5))
        row[16]=.5+row[0]*5
        row[17]=(row[1]-.57)*3.8
    for k in [-1,1]:
        oval((k*.078,.677,-.004),(.012,.026,.014),'d6a18c',h,5,13,8)
        oval((k*.085,.678,-.008),(.006,.018,.011),'ad7061',h,5,10,6)
        curve([(k*.081,.663,-.013),(k*.095,.69,-.02),(k*.086,.714,.003),(k*.08,.68,.008)],.003,'e3b49f',h,5,5)
        # Soft swept fringe framing the temples with separated strands.
        for j in range(4):
            curve([(k*(.006+.003*j),.771,-.097),(k*.036,.756,-.111),(k*.071,.74,-.093),(k*(.057+.005*j),.66-.019*j,-.077)],
                  lambda v:(.0058-.001*j)*sin(pi*v)**.82+.00029,['1a1720','1c1720','151419','232026'][j],h,4,5,.54,16)
